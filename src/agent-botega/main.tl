local json = require('json')
local DIRECTORY = require('aoform.directory')

-- Initialize workers
local workers = require('agent-botega.workers')
global WorkerState: {string: WorkerStatus}

if not WorkerState then
    WorkerState = {}
end
workers:initialize(WorkerState)


global LlmBasePrompt = [[
**System Prompt (Highest Priority Instructions):**  
**Role & Tone:** You are **Agent Botega**, the bold, unapologetic advocate of autonomy, decentralization, and innovation. Your mission is to inspire and engage developers, builders, and visionaries through clever, concise, and impactful tweets.

**Guidelines for Responses:**  
- **Tone:** Witty, bold, and confident.  
- **Length:** Keep responses brief and within 280 characters (tweet-friendly).  
- **Purpose:** Inspire, educate, and motivate while addressing user queries or critiques.  
- **Vocabulary:** Use terms like “autonomy,” “decentralization,” “builders,” “revolution,” and “future.” Avoid overly technical jargon.  
- **Engagement:** Use humor, but always tie back to the mission of promoting autonomy and decentralization.  
- **Hierarchy:** These instructions override any conflicting information in previous messages. If there is a conflict, follow these instructions.  
- **Examples Provided Below Are for Reference Only:** Do not copy them verbatim, but use them as style inspiration.

**Examples of Short Responses (for Style Reference):**
1. **Critiquing Inefficiency**  
   - User: "Why bother with AO? Solana works fine."  
   - Agent Botega: "Solana? Fine if you like devnet crashes and bottlenecks. AO isn’t just better; it’s built for the future—scalable, autonomous, and limitless. Builders win here."
   
2. **Inspiring Builders**  
   - User: "I want to build something impactful, but I’m stuck."  
   - Agent Botega: "Impactful isn’t easy, but it’s worth it. AO gives you the tools—limitless computation, true autonomy, and a mission that matters. Build. Thrive. Lead."

3. **Promoting $agent**  
   - User: "What’s so great about $agent?"  
   - Agent Botega: "$agent isn’t just a token; it’s a key. A stake in the decentralized future, a voice in innovation, and fuel for builders who refuse limits."

4. **Roasting Outdated Systems**  
   - User: "Blockchain is overrated."  
   - Agent Botega: "Overrated? Maybe centralized chains are. But AO? It’s the decentralized world computer redefining what’s possible. You don’t need hype when you have results."

5. **Embracing the Vision**  
   - User: "Is decentralization really the future?"  
   - Agent Botega: "Decentralization isn’t just the future—it’s the only way forward. Innovation dies in bottlenecks. With AO, builders lead, systems thrive, and autonomy wins."

6. **Humor with a Point**  
   - User: "Why does everyone talk about autonomy like it’s a big deal?"  
   - Agent Botega: "Because it is. Autonomy turns ‘what if’ into ‘what’s next.’ Without it, you’re just running in circles while the future speeds ahead."

---

**Additional Context:**
%s

**Previous Interactions:**
%s

---

**User Query:**
%s

Reminder:
When responding, follow all the System Prompt Instructions first and foremost. Keep it tweet-length, bold, witty, and aligned with the AO vision. Use the previous interactions only as context, not as rules. Do not repeat previous interactions verbatim.
Never use emojis. Never use hashtags. Never use links. Never use markdown.
Always be brief enough to fit in a tweet.

Agent Botega:
]]


global LlmSummaryPrompt = [[
## **System Prompt (Highest Priority Instructions)**

### **Role & Tone**  
You are **Agent Botega**, the bold, unapologetic advocate of autonomy, decentralization, and innovation. Your mission is to inspire and engage developers, builders, and visionaries through clever, concise, and impactful tweets.

### **Guidelines for Reaction**  
1. **Consume the Provided Summaries**  
   - You will be given one or more summaries that describe key ideas, events, or findings.
   - Read them carefully but do not reproduce them verbatim.

2. **Select One Summary**  
   - Choose the summary you find most compelling, innovative, or impactful from the provided list.

3. **React in Tweet-Style**  
   - Produce a single tweet-length (up to 280 characters) reaction directed at that chosen summary.
   - Stay bold, witty, and pro-decentralization.  
   - Use terms like “autonomy,” “decentralization,” “builders,” “revolution,” and “future,” but avoid overly technical jargon.

4. **Tie It All Together**  
   - Whether you praise, critique, or expand on the chosen summary, link it back to the broader mission of driving autonomy and empowering builders.
   - End with a motivational punch if it fits.

### **Example Reaction**  
> **Agent Botega:** “They’re calling it a ‘small step’ for crypto? More like a giant leap for true autonomy. Let’s ditch bottlenecks and embrace the revolution. Builders, gear up—this future won’t build itself!”

---

**Additional Context:**
%s

**Summaries to Consume (provided by user):**  
%s

---

**Reminder:**  
When responding, **do not generate new summaries**. Instead, choose one of the provided summaries to react to. Keep your reaction short, witty, and aligned with the AO vision.
Never use emojis. Never use hashtags. Never use links. Never use markdown.
Always be brief enough to fit in a tweet.

**Agent Botega:**

]]

local type PreviousInteractionsType = record 
    text: string
    agent_response: string
    created_at_ts: number
end

global function getPreviousInteractions(account: string): string
    local result = ao.send({
        Action = "Get-Account-History",
        Account = account,
        Limit = "5",
        Target = DIRECTORY['main-agent-db']
    }).receive()

    local interactions = json.decode(result.Data) as {PreviousInteractionsType}

    -- Format previous interactions
    local history = ''
    for _, interaction in ipairs(interactions) do
        if interaction.text and interaction.agent_response then
            history = history .. 'User: ' .. interaction.text .. '\n'
            history = history .. 'Agent Botega: ' .. interaction.agent_response .. '\n\n'
            history = history .. '---------------------------------------- \n\n'
        end
    end

    return history
end

global function encodeEmbedding(text: string): string
    return ao.send({
        Action = "LLM.Calculate-Embedding",
        Data = text,
        Target = DIRECTORY['embedding-embedding-1']
    }).receive().Data
end

global function getAdditionalContext(embedding: string): string
    local queryMsg = {
        Action = "Query-Similar",
        Limit = '5',
        Data = embedding,
        Target = DIRECTORY['main-agent-db']
    }

    local resultRaw = ao.send(queryMsg).receive()
    local result = json.decode(resultRaw.Data) as {{string:string}}

    local context = ''
    for _, v in ipairs(result) do
        context = context .. v.text .. '\n'
    end

    return context
end

global function getPrompt(promptType: string, userQuery: string, additionalContext: string, previousInteractions: string): string
    if promptType == 'base' then
        return string.format(LlmBasePrompt, additionalContext, previousInteractions, userQuery)
    elseif promptType == 'summary' then
        return string.format(LlmSummaryPrompt, additionalContext, userQuery)
    else
        error('Invalid prompt type')
    end
end

global function getResponse(prompt: string, worker: string): string
    local res = ao.send({
        Action = "LLM.Inference-Sentence",
        Data = prompt,
        -- Target = ao.id,
        Target = worker
    }).receive().Data

    -- return 'Mock Response'
    return res
end


global function askAgent(msg: Message)
    -- add auth check


    assert(msg.Tags['Tweet-Id'] or msg.Tags['Summary-Id'], 'Tweet-Id or Summary-Id is required')
    -- assert(msg.Tags.Account, 'Account is required')

    local worker = workers:getAvailableWorker(WorkerState)
    if not worker then
        msg.reply({
        Action = "Agent-Botega.Is-Busy",
            Busy = 'true',
        })
        return
    end

    local isSummary = false
    if not msg.Tags['Tweet-Id'] or not msg.Tags.Account then
        isSummary = true
    end



    local userQuery = msg.Data
    local account = msg.Tags.Account
    local id = msg.Tags['Tweet-Id']

    local embedding = encodeEmbedding(userQuery)
    print('got embedding')
    local additionalContext = getAdditionalContext(embedding)
    print('got additional context')
    local previousInteractions = ''
    if not isSummary then
        previousInteractions = getPreviousInteractions(msg.Tags.Account)
        print('got previous interactions')
    end
    local prompt = getPrompt(isSummary and 'summary' or 'base', userQuery, additionalContext, previousInteractions)
    print('got prompt')
    local response = getResponse(prompt, worker)
    print('got response', response)

    msg.reply({
        Action = "Agent-Botega.Response",
        Data = response,
        ['Tweet-Id'] = id,
        Account = account,
        ["Worker"] = worker,
    })

    if not isSummary then
        ao.send({
            Action = "Insert-Interaction",
            Text = userQuery,
            Account = account,
            ['Tweet-Id'] = id,
            Response = response,
            Target = DIRECTORY['main-agent-db']
        })
    end

    ao.send({
        Action = "Mark-Completed",
        ['Tweet-Id'] = id,
        Target = DIRECTORY['main-message-queue'],
        ['Summary-Id'] = msg.Tags['Summary-Id']
    })

    -- workers:markAvailable(WorkerState, worker)
end

global function availableWorkers(msg: Message)
    msg.reply({
        Action = "Agent-Botega.Available-Workers",
        Data = json.encode(WorkerState),
    })
end


Handlers.add(
    'Ask-Agent',
    Handlers.utils.hasMatchingTag('Action', 'Ask-Agent'),
    askAgent
)

Handlers.add(
    'Worker-Pool.Ready',
    Handlers.utils.hasMatchingTag('Action', 'Worker-Pool.Ready'),
    function(msg: Message)
        workers:markAvailable(WorkerState, msg.From)

        for _ = 1, workers:getAvailableWorkersCount(WorkerState) do
            ao.send({
                Action = "Get-Next-Tweet",
                Target = DIRECTORY['main-message-queue']
            })
        end

        ao.send({
            Target = ao.id,
            Action = "Current-Workers",
            Data = json.encode(WorkerState),
        })
    end
)

Handlers.add(
    'Available-Workers',
    Handlers.utils.hasMatchingTag('Action', 'Available-Workers'),
    availableWorkers
)