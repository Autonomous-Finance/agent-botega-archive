require('utils.patch-reply')
require('llm-inference-worker.const')
local type LlamaType2 = record 
  load: function(path: string): boolean
  embed: function(text: string): string
  setPrompt: function(prompt: string): boolean
  add: function(name: string): boolean
  run: function(tokens: number): string
  next: function(): string
end
global Llama: LlamaType2

-- "dx3GrOQPV5Mwc1c-4HTsyq0s1TNugMf7XfIKJkyVQt8", // Random NFT metadata (1.7kb of JSON)
-- "XOJ8FBxa6sGLwChnxhF2L71WkKLSKq1aU5Yn5WnFLrY", // GPT-2 117M model.
-- "M-OzkyjxWhSvWYF87p0kvmkuAEEkvOzIj4nMNoSIydc", // GPT-2-XL 4-bit quantized model.
-- "kd34P4974oqZf2Db-hFTUiCipsU6CzbR6t-iJoQhKIo", // Phi-2 
-- "ISrbGzQot05rs_HKC08O_SmkipYQnqgB1yC3mjZZeEo", // Phi-3 Mini 4k Instruct
-- "sKqjvBbhqKvgzZT4ojP1FNvt4r_30cqjuIIQIr-3088", // CodeQwen 1.5 7B Chat q3
-- "Pr2YVrxd7VwNdg6ekC0NXWNKXxJbfTlHhhlrKbAd1dA", // Llama3 8B Instruct q4
-- "jbx-H6aq7b3BbNCHlK50Jz9L-6pz9qmldrYXMwjqQVI", // Llama3 8B Instruct q8

global ModelTxId = "ISrbGzQot05rs_HKC08O_SmkipYQnqgB1yC3mjZZeEo" -- Phi-3 Mini 4k Instruct
global LlmPrompt: string
LlmPrompt = LlmPrompt or ""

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

-- #region Microsoft Phi3

global function GenerateStage1PromptPhi(systemPrompt: string): string
  print("GenerateStage1PromptPhi: systemPrompt=" .. systemPrompt)
  local stage1Prompt = [[<|system|>
]] .. systemPrompt ..  [[<|end|>
<|user|>
]]
  print("GenerateStage1PromptPhi result: [[" .. stage1Prompt .. "]]")
  return stage1Prompt
end

global function GenerateStage2PromptPhi(userPrompt: string): string
  print("GenerateStage2PromptPhi: userPrompt=" .. userPrompt)
  local stage2Prompt = userPrompt .. [[<|end|>
<|assistant|>
]]
  print("GenerateStage2PromptPhi result: [[" .. stage2Prompt .. "]]")
  return stage2Prompt
end

-- #endregion

-- #region Meta Llama3

global function GenerateStage1PromptL3(systemPrompt: string): string
  print("GenerateStage1PromptL3: systemPrompt=" .. systemPrompt)
  local stage1Prompt = [[<|begin_of_text|><|start_header_id|>system<|end_header_id|>

]] .. systemPrompt ..  [[<|eot_id|><|start_header_id|>user<|end_header_id|>

]]
  print("GenerateStage1PromptL3 result: [[" .. stage1Prompt .. "]]")
  return stage1Prompt
end

global function GenerateStage2PromptL3(userPrompt: string): string
  print("GenerateStage2PromptL3: userPrompt=" .. userPrompt)
  local stage2Prompt = userPrompt .. [[<|eot_id|><|start_header_id|>assistant<|end_header_id|>

]]
  print("GenerateStage2PromptL3 result: [[" .. stage2Prompt .. "]]")
  return stage2Prompt
end

-- #endregion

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

    print("Setting LlmPrompt to: " .. msg.Data)
    LlmPrompt = msg.Data
    Llama.setPrompt(GenerateStage1PromptPhi(LlmPrompt))

    msg.reply({
      Action = "LLM.Setup-Prompt",
      Status = "Success"
    })
  end
)

local endMatches = {
  '<|end|>',
  '%a%.%s',
  '%a!%s',
  '%a%?%s',
  '%a%.\n',
  '%a!\n',
  '%a%."%s',
  '%a!"%s',
  '%a%?"%s',
  '%a%."\n',
  '%a!"\n',
  '%a%?"\n',
  -- '%a\n',
  -- '<|eot_id|>',
}

local function InferSentence(maxTokens: number): (string, string)
  print("InferSentence: maxTokens=" .. maxTokens)

  local foundEndMatch: string | nil = nil
  local stringBuild = ""
  for i = 1, maxTokens do
    local token = Llama.next()
    if token == nil then
      print("Token " .. i ..  " is <nil>")
      break
    end
    stringBuild = stringBuild .. token
    for _, endMatch in ipairs(endMatches) do
      local matchEnd = stringBuild:find(endMatch)
      if matchEnd then
        foundEndMatch = endMatch
        print ("Token " .. i .. "(" .. token .. "): matched end '" .. foundEndMatch .. "'' at pos " .. matchEnd)
        break
      end
    end
    if foundEndMatch then
      break
    end
  end

  print("InferSentence: foundEndMatch=" .. (foundEndMatch or "nil"))
  print("InferSentence: stringBuild=" .. stringBuild)

  if foundEndMatch == '<|end|>' then
    -- capture before '<|end|>'
    stringBuild = stringBuild:match("^(.*)" .. "<|end|>" .. ".*") or stringBuild
  end
  -- if there's an '<|assistant|>', capture after it
  stringBuild = stringBuild:match(".*" .. "<|assistant|>" .. "(.*)$") or stringBuild
  -- remove surrounding whitespace and newlines
  stringBuild = stringBuild:match("^%s*(.-)%s*$") or stringBuild
  -- remove trailing punctuation
  stringBuild = stringBuild:gsub("[%.!%?%s]*$", "")

  print("InferSentence result: " .. stringBuild)

  return foundEndMatch, stringBuild
end

local function LlmInferenceSentence(msg: Message)
  print("Adding stage 2 prompt")
    Llama.add(GenerateStage2PromptPhi(msg.Data))
    
    -- get from msg.Tags['Max-Tokens'], otherwise default to 100
    local maxTokens = 100
    local maxTokensTag = msg.Tags['Max-Tokens']
    if maxTokensTag then
      maxTokens = tonumber(maxTokensTag)
    end
    local foundEndMatch, inference = InferSentence(maxTokens)

    msg.reply({
      Action = "LLM.Inference-Sentence",
      Status = "Success",
      FoundEnd = foundEndMatch and "true" or "false",
      Data = inference
    })
end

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

    local success: boolean
    -- local err: any
    success = pcall(LlmInferenceSentence, msg)
    if not success then
      -- print("LLM.Inference-Sentence error: " .. err)
      msg.reply({
        Action = "LLM.Inference-Sentence",
        Status = "Error",
        -- Error = err
      })
    end

    ao.send({
      Target = ao.id,
      Action = "LLM.Reset",
    })
  end
)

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
    print("Resetting LLM prompt")
    Llama.setPrompt(GenerateStage1PromptPhi(LlmPrompt))

    ao.send({
      Target = WORK_MASTER_PROCESS,
      Action = "Worker-Pool.Ready",
    })
  end
)
