require("llm-embedding.const")
require(".Llama")

global Llama: LlamaType

-- "eZFVj31sV6Ou8FRWqMVEQ4r-9vQqp4B3U-u2tisg_PM" // all-MiniLM-L6-v2.Q4_0.gguf
-- "kI8VWHU-5aFGKY6JXxxFYFx8PZy4p_kXczdOZdGK7vg" // nomic-embed-text-v1.5.Q4_0.gguf
-- "flDEjvddFftn_2VoXBYPz44jeNoWgcQrVirBlmuARX4" // mxbai-embed-large-v1-f16.gguf

global ModelTxId = "flDEjvddFftn_2VoXBYPz44jeNoWgcQrVirBlmuARX4" -- mxbai-embed-large-v1-f16.gguf

global function Init()
  Llama = require(".Llama")
  Llama.load("/data/" .. ModelTxId)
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

    local embedding = Llama.embed(msg.Data)
    msg.reply({
      Action = "LLM.Calculate-Embedding",
      Status = "Success",
      Data = embedding
    })
  end
)
