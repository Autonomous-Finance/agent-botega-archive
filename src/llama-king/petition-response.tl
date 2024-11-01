require('llama-king.const') 
local directory = require('aoform.directory')

local ressponseWorkerIds = {}
for i = 1, WORKER_COUNT_LLM_RESPONSE do
  table.insert(ressponseWorkerIds, directory['llm-worker-response-' .. i])
end

local responseWorkers = require('utils.worker-pool') (
  'llm-worker-response', 
  ressponseWorkerIds
)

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
    ['Max-Tokens'] = '50',
    Data = petitionText,
  })
  local res = req.receive()
  if res.Tags.Error ~= nil then
    error("Response LLM.Inference-Sentence: " .. res.Tags.Error)
  end
  local responseText = res.Data

  if res.Tags.FoundEnd == "false" then
    responseText = responseText .. "... *rambles incoherently*"
  end

  return responseText;
end

return {
  SetupWorkers = setupWorkers,
  RespondToPetition = respondToPetition,
}
