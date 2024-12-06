require("llm-embedding.const")
local json = require("json")

local type LlamaType1 = record 
  load: function(path: string): boolean
  embed: function(text: string): string
  setPrompt: function(prompt: string): boolean
  add: function(name: string): boolean
  run: function(tokens: number): string
  next: function(): string
end
global LlamaE: LlamaType1

-- "eZFVj31sV6Ou8FRWqMVEQ4r-9vQqp4B3U-u2tisg_PM" // all-MiniLM-L6-v2.Q4_0.gguf
-- "kI8VWHU-5aFGKY6JXxxFYFx8PZy4p_kXczdOZdGK7vg" // nomic-embed-text-v1.5.Q4_0.gguf
-- "flDEjvddFftn_2VoXBYPz44jeNoWgcQrVirBlmuARX4" // mxbai-embed-large-v1-f16.gguf

global ModelTxId = "flDEjvddFftn_2VoXBYPz44jeNoWgcQrVirBlmuARX4" -- mxbai-embed-large-v1-f16.gguf

global IsInitialized: boolean
IsInitialized = IsInitialized or false

global function Init()
  print("Initializing LLM Embedding")
  LlamaE = require(".Llama")
  LlamaE.load("/data/" .. ModelTxId)
end

if not IsInitialized then
  Init()
  IsInitialized = true
end

Handlers.add(
  'LLM.Calculate-Embedding',
  Handlers.utils.hasMatchingTag("Action", "LLM.Calculate-Embedding"),
  function(msg: Message): any
    if not PROCESS_WHITELIST[msg.From] then
      return msg.reply({
        Action = "LLM.Calculate-Embedding",
        Status = "Error",
        Error = "Unauthorized"
      })
    end

    local embeddingString = LlamaE.embed(msg.Data)
    local embeddingTable = {}
    for number in string.gmatch(embeddingString, "([^,]+)") do
      table.insert(embeddingTable, tonumber(number))
    end

    -- Encode the table as a JSON array
    local embeddingJson = json.encode(embeddingTable)
    msg.reply({
      Action = "LLM.Calculate-Embedding",
      Status = "Success",
      Data = embeddingJson
    })
  end
)
