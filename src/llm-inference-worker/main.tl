require('utils.patch-reply')


global WORK_MASTER_PROCESS: string
global PROCESS_WHITELIST: {string: boolean}

local directory = require('aoform.directory')
local agent_main = directory['main-agent']

WORK_MASTER_PROCESS = agent_main
PROCESS_WHITELIST = {
  [agent_main] = true
}


local type LlamaType2 = record 
  load: function(path: string): boolean
  embed: function(text: string): string
  set_prompt: function(prompt: string): boolean
  add: function(name: string): boolean
  run: function(tokens: number): string
  next: function(): string
end
global Llama: LlamaType2
global Owner: string

global ModelTxId = "gyxsYaH_0hvhtZki475W0iHbV5GLtjngv_LhDGui-rk" -- starcannon
global LlmPrompt: string
LlmPrompt = LlmPrompt or ""

global IsInitialized: boolean
IsInitialized = IsInitialized or false

global function Init()
  print("Initializing LLM Inference Worker")
  Llama = require("llama")
  Llama.load("/data/" .. ModelTxId)
end

-- if not IsInitialized then
--   Init()
--   IsInitialized = true
-- end


local function InferSentence(maxTokens: number): (string, string)
  print("InferSentence: maxTokens=" .. maxTokens)

  local stringBuild = ""
  for i = 1, maxTokens do
    local token = Llama.next()
    if token == nil then
      print("Token " .. i ..  " is <nil>")
      break
    end
    stringBuild = stringBuild .. token
  end

  print("InferSentence: stringBuild=" .. stringBuild)
  -- remove surrounding whitespace and newlines
  stringBuild = stringBuild:gsub("^%s*", ""):gsub("%s*$", "")
  -- remove trailing punctuation
  stringBuild = stringBuild:gsub("[%.!%?%s]*$", "")

  print("InferSentence result: " .. stringBuild)

  return stringBuild
end

local function LlmInferenceSentence(msg: Message)
  -- local maxTokens = 280
  -- local maxTokensTag = msg.Tags['Max-Tokens']
  -- if maxTokensTag then
    -- maxTokens = tonumber(maxTokensTag)
  -- end
  local inference = InferSentence(280)

  msg.reply({
    Action = "LLM.Inference-Sentence-Success",
    Status = "Success",
    Data = inference
  })
end

Handlers.add(
  'LLM.Init',
  Handlers.utils.hasMatchingTag("Action", "LLM.Init"),
  function(msg: Message)
    if not IsInitialized then
      Init()
      IsInitialized = true
    end
  end
)

Handlers.add(
  'LLM.Inference-Sentence',
  Handlers.utils.hasMatchingTag("Action", "LLM.Inference-Sentence"),
  function(msg: Message): any
    if not (PROCESS_WHITELIST[msg.From] or msg.From == Owner or msg.From == ao.id) then
      return msg.reply({
        Action = "LLM.Inference-Sentence-Error",
        Status = "Error",
        Error = "Unauthorized"
      })
    end
    
    print("Resetting LLM prompt")
    print("LlmPrompt: " .. msg.Data)
    Llama.set_prompt(msg.Data)

    local success: boolean
    success = pcall(LlmInferenceSentence, msg)
    if not success then
      msg.reply({
        Action = "LLM.Inference-Sentence-Error",
        Status = "Error",
      })
    end

    ao.send({
      Target = WORK_MASTER_PROCESS,
      Action = "Worker-Pool.Ready",
    })
  end
)

ao.send({
  Action = "LLM.Init",
  Target = ao.id
})