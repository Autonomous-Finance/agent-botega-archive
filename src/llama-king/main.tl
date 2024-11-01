local pr = require('llama-king.petition-response')
local pg = require('llama-king.petition-grade')
local handlers = require('llama-king.handlers')

global IsInitialized: boolean;
IsInitialized = IsInitialized or false;

global function SetupLlmWorkers()
  print("Setting up LLM Workers")
  pr.SetupWorkers()
  pg.SetupWorkers()
end

global function Init()
  if IsInitialized then
    print("Already initialized")
    return
  end
  SetupLlmWorkers()
  IsInitialized = true
end

Handlers.add(
  "Info",
  Handlers.utils.hasMatchingTag("Action", "Info"),
  handlers.Info
)

Handlers.add(
  "Llama-King.Petition",
  Handlers.utils.hasMatchingTag("Action", "Llama-King.Petition"),
  handlers.Petition
)
