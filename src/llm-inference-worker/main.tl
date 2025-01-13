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
  setPrompt: function(prompt: string): boolean
  setSamplingParams: function(temp: number, top_p: number, top_k: number, top_a: number, repeat_penalty: number, repeat_penalty_range: number): boolean
  add: function(name: string): boolean
  run: function(tokens: number): string
  next: function(): string
  postProcess: function(text: string): string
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
  Llama = require(".Llama")
  Llama.load("/data/" .. ModelTxId)
end

-- if not IsInitialized then
--   Init()
--   IsInitialized = true
-- end

local function LlmInferenceSentence(msg: Message)
  -- local maxTokens = 280
  -- local maxTokensTag = msg.Tags['Max-Tokens']
  -- if maxTokensTag then
    -- maxTokens = tonumber(maxTokensTag)
  -- end
  local inference = Llama.run(280)
  inference = Llama.postProcess(inference)
  msg.reply({
    Action = "LLM.Inference-Sentence-Success",
    Status = "Success",
    Data = inference,
    Worker = ao.id,
    ['Original-Transaction'] = msg.Id
  })
end

Handlers.add(
  'LLM.Init',
  Handlers.utils.hasMatchingTag("Action", "LLM.Init"),
  function(msg: Message)
    if not IsInitialized then
      Init()
      IsInitialized = true
      ao.send({
        Target = ao.id,
        Action = "LLM.Prewarm",
      })
    end
  end
)

Handlers.add(
  'LLM.Prewarm',
  Handlers.utils.hasMatchingTag("Action", "LLM.Prewarm"),
  function(msg: Message)
    Llama.setPrompt("You are Agent Botega. A sarcastic, witty, and bold AI agent that responds to tweets.")
    Llama.run(10)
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
    if not (PROCESS_WHITELIST[msg.From] or msg.From == Owner or msg.From == ao.id) then
      return msg.reply({
        Action = "LLM.Inference-Sentence-Error",
        Status = "Error",
        Error = "Unauthorized"
      })
    end
    
    print("Resetting LLM prompt")
    print("LlmPrompt: " .. msg.Data)
    Llama.setPrompt(msg.Data)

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