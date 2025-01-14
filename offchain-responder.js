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
    maxTokens: 280,
    temperature: 0.7,
    chatFormat: "chatml"
  });

  // Initialize with empty chat history
  session.setChatHistory([]);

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

async function getTransactionData(txId) {
  try {
    const response = await fetch(`https://arweave.net/${txId}`);
    if (!response.ok) {
      throw new Error(`Failed to fetch transaction data: ${response.statusText}`);
    }
    const data = await response.text();
    return data;
  } catch (error) {
    console.error(`Error fetching transaction data for ${txId}:`, error);
    throw error;
  }
}

async function getInferenceRequests(lastXRef) {
  const query = `
    query {
      transactions(
        recipients: ["${PROCESS_ID}"],
        tags: [
          {name: "Action", values: ["LLM.Offchain-Inference-Request"]},
          {name: "Original-Id"}
        ],
        sort: INGESTED_AT_DESC,
        first: 25
      ) {
        edges {
          node {
            id
            tags {
              name
              value
            }
            data {
              size
              type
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
  const edges = data.data.transactions.edges;

  console.log(`Found ${edges.length} recent inference request messages`);

  if (!edges.length) {
    return [];
  }

  // Check which requests have already been responded to
  const responseQuery = `
    query {
      transactions(
        recipients: ["${PROCESS_ID}"],
        tags: [
          {name: "Action", values: ["LLM.Offchain-Inference-Response"]},
          {name: "Response-For"}
        ],
        sort: INGESTED_AT_DESC,
        first: 100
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

  const responseData = await fetch('https://arweave-search.goldsky.com/graphql', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ query: responseQuery })
  }).then(res => res.json());

  const respondedToIds = new Set(
    responseData.data.transactions.edges.map(edge =>
      edge.node.tags.find(tag => tag.name === "Response-For")?.value
    ).filter(Boolean)
  );

  // Process only requests that haven't been responded to yet
  const unrespondedRequests = edges
    .map(async edge => {
      const originalId = edge.node.tags.find(tag => tag.name === "Original-Id")?.value;
      const reference = edge.node.tags.find(tag => tag.name === "Reference")?.value || edge.node.id;

      try {
        const promptData = await getTransactionData(edge.node.id);
        return {
          data: promptData,
          reference: reference,
          originalId: originalId
        };
      } catch (error) {
        console.error(`Skipping request ${edge.node.id} due to data fetch error`);
        return null;
      }
    });

  // Wait for all data fetches to complete and filter out failed requests
  const resolvedRequests = await Promise.all(unrespondedRequests);
  const validRequests = resolvedRequests
    .filter(req => req !== null && req.data)
    .filter(req => {
      if (!req.originalId || respondedToIds.has(req.originalId)) {
        console.log('Skipping request: already responded or missing originalId');
        return false;
      }
      const reqRef = parseInt(req.reference);
      const shouldProcess = !isNaN(reqRef) && reqRef > lastXRef;
      console.log(`Processing reference ${reqRef} (last: ${lastXRef})`);
      return shouldProcess;
    });

  console.log(`Found ${validRequests.length} valid unresponded requests out of ${edges.length} recent messages`);
  return validRequests;
}

async function getLlamaResponse(llamaState, prompt) {
  try {
    // Create fresh context and session for each request
    llamaState.context = await llamaState.model.createContext();
    llamaState.session = new LlamaChatSession({
      contextSequence: llamaState.context.getSequence(),
      maxTokens: 280,
      temperature: 0.7,
      chatFormat: "chatml"
    });

    // Ensure prompt is a string
    const cleanPrompt = String(prompt).trim();
    if (!cleanPrompt) {
      throw new Error('Empty prompt received');
    }

    let response = await llamaState.session.prompt(cleanPrompt);

    // Check for empty or whitespace-only response
    if (!response || response.trim().length === 0) {
      throw new Error('Empty response from LLaMA');
    }

    // Enforce token limit by truncating if necessary
    const tokens = await llamaState.context.encode(response);
    if (tokens.length > 280) {
      console.log(`Response exceeded 280 tokens (${tokens.length}), truncating...`);
      // Decode only the first 280 tokens
      response = await llamaState.context.decode(tokens.slice(0, 280));
      // Ensure we don't cut in the middle of a word/sentence
      response = response.trim().replace(/[^.!?]+[.!?]?$/, '');
    }

    llamaState.lastResponse = response;
    return response;
  } catch (error) {
    console.error('Error getting LLaMA response:', error);
    // If we get an error, try one more time with a fresh context
    try {
      llamaState.context = await llamaState.model.createContext();
      llamaState.session = new LlamaChatSession({
        contextSequence: llamaState.context.getSequence(),
        maxTokens: 280,
        temperature: 0.7,
        chatFormat: "chatml"
      });

      let response = await llamaState.session.prompt(prompt);
      if (!response || response.trim().length === 0) {
        throw new Error('Empty response from LLaMA');
      }

      // Apply the same token limit enforcement to the retry
      const tokens = await llamaState.context.encode(response);
      if (tokens.length > 280) {
        console.log(`Retry response exceeded 280 tokens (${tokens.length}), truncating...`);
        response = await llamaState.context.decode(tokens.slice(0, 280));
        response = response.trim().replace(/[^.!?]+[.!?]?$/, '');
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
  let requestCounter = 0;
  console.log('Starting from X-Reference:', lastXRef);

  while (true) {
    try {
      // Reinitialize LLaMA every 10 requests to prevent response staleness
      if (requestCounter >= 10) {
        console.log('Reinitializing LLaMA state after 10 requests');
        llamaState = await initializeLlama();
        requestCounter = 0;
      }

      const inferenceRequests = await getInferenceRequests(lastXRef);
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

      console.log(`Waiting 5 seconds before next check... (Last X-Reference: ${lastXRef})`);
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
