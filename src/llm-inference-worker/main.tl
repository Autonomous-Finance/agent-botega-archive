require('llm-inference-worker.const')
global type LlamaType = record 
  load: function(path: string): boolean
  embed: function(text: string): string
  set_prompt: function(prompt: string): boolean
  add: function(name: string): boolean
  run: function(tokens: number): string
  next: function(): string
end
global Llama: LlamaType

-- "dx3GrOQPV5Mwc1c-4HTsyq0s1TNugMf7XfIKJkyVQt8", // Random NFT metadata (1.7kb of JSON)
-- "XOJ8FBxa6sGLwChnxhF2L71WkKLSKq1aU5Yn5WnFLrY", // GPT-2 117M model.
-- "M-OzkyjxWhSvWYF87p0kvmkuAEEkvOzIj4nMNoSIydc", // GPT-2-XL 4-bit quantized model.
-- "kd34P4974oqZf2Db-hFTUiCipsU6CzbR6t-iJoQhKIo", // Phi-2 
-- "ISrbGzQot05rs_HKC08O_SmkipYQnqgB1yC3mjZZeEo", // Phi-3 Mini 4k Instruct
-- "sKqjvBbhqKvgzZT4ojP1FNvt4r_30cqjuIIQIr-3088", // CodeQwen 1.5 7B Chat q3
-- "Pr2YVrxd7VwNdg6ekC0NXWNKXxJbfTlHhhlrKbAd1dA", // Llama3 8B Instruct q4
-- "jbx-H6aq7b3BbNCHlK50Jz9L-6pz9qmldrYXMwjqQVI", // Llama3 8B Instruct q8

global ModelTxId = "ISrbGzQot05rs_HKC08O_SmkipYQnqgB1yC3mjZZeEo" -- Phi-3 Mini 4k Instruct
global LlmPrompt = ""

global IsInitialized: boolean
IsInitialized = IsInitialized or false

global function Init()
  print("Initializing LLM Inference Worker")
  Llama = require("llama")
  Llama.load("/data/" .. ModelTxId)
end

if not IsInitialized then
  Init()
  IsInitialized = true
end

Handlers.add(
  'LLM.Setup-Prompt',
  Handlers.utils.hasMatchingTag("Action", "LLM.Setup-Prompt"),
  function(msg: Message): any
    if not PROCESS_WHITELIST[msg.From] then
      return msg.reply({
        Action = "LLM.Setup-Prompt",
        Status = "Error",
        Error = "Unauthorized"
      })
    end

    LlmPrompt = msg.Data
    Llama.set_prompt(LlmPrompt)
    msg.reply({
      Action = "LLM.Setup-Prompt",
      Status = "Success"
    })
  end
)

local endMatches = {
  '. ',
  '! ',
  '? ',
  '\n',
  '<|'
}

local function InferSentence(maxTokens: number): (boolean, string)
  local foundEnd = false
  local stringBuild = ""
  for _ = 1, maxTokens do
    stringBuild = stringBuild .. Llama.next()
    for _, endMatch in ipairs(endMatches) do
      local matchEnd = stringBuild:find(endMatch)
      if matchEnd then
        foundEnd = true
        break
      end
    end
  end

  return foundEnd, stringBuild
end

Handlers.add(
  'LLM.Reset',
  Handlers.utils.hasMatchingTag("Action", "LLM.Reset"),
  function(msg: Message): any
    if msg.From ~= ao.id then
      return msg.reply({
        Action = "LLM.Reset",
        Status = "Error",
        Error = "Unauthorized"
      })
    end
    -- reset prompt
    Llama.set_prompt(LlmPrompt)
    ao.send({
      Target = WORK_MASTER_PROCESS,
      Action = "Worker-Pool.Ready",
    })
  end
)

Handlers.add(
  'LLM.Inference-Sentence',
  Handlers.utils.hasMatchingTag("Action", "LLM.Inference-Sentence"),
  function(msg: Message): any
    if not PROCESS_WHITELIST[msg.From] then
      return msg.reply({
        Action = "LLM.Inference-Sentence",
        Status = "Error",
        Error = "Unauthorized"
      })
    end

    Llama.add(msg.Data)
    
    -- get from msg.Tags['Max-Tokens'], otherwise default to 100
    local maxTokensTag = msg.Tags['Max-Tokens']
    local maxTokens = maxTokensTag and tonumber(maxTokensTag) or 100
    local _, inference = InferSentence(maxTokens)

    msg.reply({
      Action = "LLM.Inference-Sentence",
      Status = "Success",
      Data = inference
    })

    ao.send({
      Target = ao.id,
      Action = "LLM.Reset",
    })
  end
)
