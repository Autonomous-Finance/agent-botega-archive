require('llama-king.const') 
local directory = require('aoform.directory')

local responseWorkers = require('utils.worker-pool') ({
  directory['response-worker-1'],
  directory['response-worker-2'],
  directory['response-worker-3'],
  directory['response-worker-4'],
  directory['response-worker-5'],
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
    Action = "LLM.Inference",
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
