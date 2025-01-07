import { message, results, createDataItemSigner } from "@permaweb/aoconnect";
import { readFileSync } from "node:fs";
import { getLlama, LlamaChatSession } from "node-llama-cpp";
import fetch from 'node-fetch';
import yaml from 'js-yaml';

if (!process.env.WALLET_PATH || !process.env.MODEL_PATH) {
  console.error('Error: WALLET_PATH and MODEL_PATH environment variables must be set');
  process.exit(1);
}

const wallet = JSON.parse(readFileSync(process.env.WALLET_PATH).toString());
const config = yaml.load(readFileSync("state-processes-llm-mock.yaml", 'utf8'));
const PROCESS_ID = config['response-mock-1'].processId;

let cleanChatHistory = null;

async function initializeLlama() {
  const modelPath = process.env.MODEL_PATH;
  const llama = await getLlama();
  const model = await llama.loadModel({
    modelPath,
    contextSize: 8192,
    seed: 67,
    temperature: 0.7,
    systemPrompt: ""
  });
  const context = await model.createContext();
  const session = new LlamaChatSession({
    contextSequence: context.getSequence(),
    maxTokens: 280
  });

  // Store the initial clean chat history
  cleanChatHistory = session.getChatHistory();

  return {
    model,
    context,
    session
  };
}

async function getLatestXReference() {
  const query = `
    query {
      transactions(
        recipients: ["${PROCESS_ID}"],
        tags: [
          {name: "Action", values: ["LLM.Offchain-Inference-Response"]}
        ],
        sort: INGESTED_AT_DESC
      ) {
        edges {
          node {
            tags {
              name
              value
            }
          }
        }
      }
    }`;

  const response = await fetch('https://arweave-search.goldsky.com/graphql', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ query })
  });

  const data = await response.json();

  const transaction = data.data.transactions.edges.find(edge =>
    edge.node.tags.some(tag => tag.name === "X-Reference")
  );

  if (transaction) {
    const xRef = transaction.node.tags.find(tag => tag.name === "X-Reference").value;
    return parseInt(xRef);
  }

  return 0;
}

function getInferenceRequests(edges, lastXRef) {
  const allInferenceMessages = edges.flatMap(edge =>
    edge.node.Messages.filter(msg =>
      msg.Tags.some(tag =>
        tag.name === "Action" && tag.value === "LLM.Offchain-Inference-Request"
      )
    )
  );

  console.log(`Found ${allInferenceMessages.length} inference messages`);

  if (!allInferenceMessages.length) {
    return [];
  }

  return allInferenceMessages
    .map(msg => {
      const reference = msg.Tags.find(tag => tag.name === "Reference")?.value;
      const originalId = msg.Tags.find(tag => tag.name === "Original-Id")?.value;

      console.log('Processing message reference:', reference);

      return {
        data: msg.Data,
        reference: reference,
        originalId: originalId
      };
    })
    .filter(req => {
      if (!req.reference) {
        console.log('Skipping request: missing reference');
        return false;
      }
      const reqRef = parseInt(req.reference);
      const shouldProcess = !isNaN(reqRef) && reqRef > lastXRef;
      console.log(`Processing reference ${reqRef} (last: ${lastXRef})`);
      return shouldProcess;
    });
}

async function getLlamaResponse(llamaState, prompt) {
  try {
    // Reset chat history to clean state before each prompt
    if (cleanChatHistory) {
      llamaState.session.setChatHistory(cleanChatHistory);
    }

    const response = await llamaState.session.prompt(prompt);

    // Check for empty or whitespace-only response
    if (!response || response.trim().length === 0) {
      throw new Error('Empty response from LLaMA');
    }

    llamaState.lastResponse = response;
    return response;
  } catch (error) {
    console.error('Error getting LLaMA response:', error);

    // If we get an error, try to recreate the context and session
    try {
      llamaState.context = await llamaState.model.createContext();
      llamaState.session = new LlamaChatSession({
        contextSequence: llamaState.context.getSequence(),
        maxTokens: 280
      });
      // Store new clean chat history after recreation
      cleanChatHistory = llamaState.session.getChatHistory();
      llamaState.lastResponse = null;

      // Try one more time with the fresh context
      const response = await llamaState.session.prompt(prompt);
      if (!response || response.trim().length === 0) {
        throw new Error('Empty response from LLaMA');
      }
      llamaState.lastResponse = response;
      return response;
    } catch (retryError) {
      console.error('Error on retry:', retryError);
      return `Error: ${retryError.message}`;
    }
  }
}

const sleep = (ms) => new Promise(resolve => setTimeout(resolve, ms));

async function getAllResults(processId, lastCursor = undefined) {
  const batchSize = 50;
  let allEdges = [];
  let hasMore = true;
  let currentCursor = lastCursor;

  while (hasMore) {
    const queryParams = {
      process: processId,
      sort: "ASC",
      limit: batchSize,
    };

    if (currentCursor) {
      queryParams.from = currentCursor;
    }

    const res = await results(queryParams);

    if (!res || !res.edges || res.edges.length === 0) {
      hasMore = false;
      continue;
    }

    allEdges = allEdges.concat(res.edges);

    currentCursor = res.edges[res.edges.length - 1].cursor;

    if (res.edges.length < batchSize) {
      hasMore = false;
    }

    console.log(`Fetched batch of ${res.edges.length} results. Total: ${allEdges.length}`);
  }

  return allEdges;
}

async function main() {
  let llamaState = await initializeLlama();
  let lastXRef = await getLatestXReference();
  let lastCursor = undefined;
  let requestCounter = 0;
  console.log('Starting from X-Reference:', lastXRef);

  while (true) {
    try {
      // Reinitialize LLaMA every 1 requests to prevent response staleness
      if (requestCounter >= 10) {
        console.log('Reinitializing LLaMA state after 10 requests');
        llamaState = await initializeLlama();
        requestCounter = 0;
      }

      const edges = await getAllResults(PROCESS_ID, lastCursor);

      if (edges && edges.length > 0) {
        console.log(`Processing ${edges.length} total edges`);
        const inferenceRequests = getInferenceRequests(edges, lastXRef);
        console.log(`Found ${inferenceRequests.length} unresponded requests`);

        for (const request of inferenceRequests) {
          console.log('Processing request:', request);

          if (!request.data || !request.reference || !request.originalId) {
            console.log('Skipping invalid request:', request);
            continue;
          }

          let attempts = 0;
          let llamaResponse;

          while (attempts < 3) {
            llamaResponse = await getLlamaResponse(llamaState, request.data);
            requestCounter++;

            // If we got a valid response, break the retry loop
            if (llamaResponse && !llamaResponse.startsWith('Error:') && llamaResponse.trim().length > 0) {
              break;
            }

            attempts++;
            if (attempts < 3) {
              console.log(`Retrying inference (attempt ${attempts + 1}/3)...`);
              await sleep(1000); // Wait a second before retrying
            }
          }

          // Skip this request if we couldn't get a valid response after retries
          if (!llamaResponse || llamaResponse.startsWith('Error:') || llamaResponse.trim().length === 0) {
            console.log('Failed to get valid response after retries, skipping request');
            continue;
          }

          const msg = await message({
            process: PROCESS_ID,
            tags: [{
              name: "Action",
              value: "LLM.Offchain-Inference-Response",
            },
            {
              name: "Response-For",
              value: request.originalId,
            },
            {
              name: "X-Reference",
              value: request.reference,
            },
            {
              name: "Reference",
              value: request.reference,
            }],
            signer: createDataItemSigner(wallet),
            data: llamaResponse,
          });

          console.log('Sent response:', msg);
          lastXRef = Math.max(lastXRef, parseInt(request.reference));
        }

        lastCursor = edges[edges.length - 1].cursor;
      }

      console.log(`Waiting 5 seconds before next check... (Last X-Reference: ${lastXRef}, Last Cursor: ${lastCursor})`);
      await sleep(5000);
    } catch (error) {
      console.error('Error in main loop:', error);
      console.log('Retrying in 5 seconds...');
      await sleep(5000);
    }
  }
}

process.on('SIGINT', async () => {
  console.log('\nGracefully shutting down...');
  process.exit(0);
});

main().catch(console.error);
