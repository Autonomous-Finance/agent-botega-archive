require('llama-king.const') 
local directory = require('aoform.directory')

local responseWorkers = require('utils.worker-pool') ({
  directory['llm-worker-response-1'],
  directory['llm-worker-response-2'],
  directory['llm-worker-response-3'],
  directory['llm-worker-response-4'],
  directory['llm-worker-response-5'],
})

local function setupWorkers()
  for _, worker in ipairs(responseWorkers.workers) do
    ao.send({
      Target = worker,
      Action = "LLM.Setup-Prompt",
      Data = PETITION_PROMPT_RESPONSE,
    })
  end
end

local function respondToPetition(petitionText: string): string
  local workerId = responseWorkers:getOrWaitAvailable();
  local req = ao.send({
    Target = workerId,
    Action = "LLM.Inference-Sentence",
    Data = petitionText,
  })
  local res = req.receive()
  local responseText = res.Data

  return responseText;
end

return {
  SetupWorkers = setupWorkers,
  RespondToPetition = respondToPetition,
}
