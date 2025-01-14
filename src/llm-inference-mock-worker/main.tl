require('utils.patch-reply')


global WORK_MASTER_PROCESS: string
global PROCESS_WHITELIST: {string: boolean}

local directory = require('aoform.directory')
local agent_main = directory['main-agent']

WORK_MASTER_PROCESS = agent_main
PROCESS_WHITELIST = {
  [agent_main] = true
}

global Owner: string

global ModelTxId = "gyxsYaH_0hvhtZki475W0iHbV5GLtjngv_LhDGui-rk" -- starcannon
global LlmPrompt: string
LlmPrompt = LlmPrompt or ""

global IsInitialized: boolean
IsInitialized = IsInitialized or false

global function Init()
  print("Initializing LLM Inference Worker")
  ao.send({
    Target = WORK_MASTER_PROCESS,
    Action = "Worker-Pool.Ready",
  })
end

Init()

global MockPrompt = ''

Handlers.add(
  'LLM.Inference-Sentence',
  Handlers.utils.hasMatchingTag("Action", "LLM.Inference-Sentence"),
  function(msg: Message): any
    -- if not (PROCESS_WHITELIST[msg.From] or msg.From == Owner or msg.From == ao.id) then
    --   return msg.reply({
    --     Action = "LLM.Inference-Sentence-Error",
    --     Status = "Error",
    --     Error = "Unauthorized"
    --   })
    -- end
    print('12345678')
    ao.send({
      Target = ao.id,
      Action = "LLM.Offchain-Inference-Request",
      Data = msg.Data,
      ['Original-Id'] = msg.Id
    })

    local inference = Receive(function(m: Message): boolean
      print(m.Tags)
      return m.Tags.Action == "LLM.Offchain-Inference-Response" and m.Tags['Response-For'] == msg.Id
    end)    
    print(inference)
    -- local inference = Receive({
    --   Action = "LLM.Offchain-Inference-Response",
    --   ['Response-For'] = msg.Id
    -- })
    
    print('Inference Response: ' .. inference.Data)
    msg.reply({
      Action = "LLM.Inference-Sentence-Success",
      Status = "Success",
      Data = inference.Data,
      Worker = ao.id,
      ['Original-Transaction'] = msg.Id
    })

    ao.send({
      Target = WORK_MASTER_PROCESS,
      Action = "Worker-Pool.Ready",
    })
  end
)
