require('llama-king.const') 
local directory = require('aoform.directory')

local gradeWorkerIds = {}
for i = 1, WORKER_COUNT_LLM_GRADE do
  table.insert(gradeWorkerIds, directory['llm-worker-grade-' .. i])
end

local gradeWorkers = require('utils.worker-pool') (
  'llm-worker-grade',
  gradeWorkerIds
)

local function setupWorkers()
  for _, worker in ipairs(gradeWorkers.workers) do
    ao.send({
      Target = worker,
      Action = "LLM.Setup-Prompt",
      Data = PETITION_PROMPT_GRADE,
    })
  end
end

local function gradeResponse(responseText: string): (boolean, number)
  local workerId = gradeWorkers:getOrWaitAvailable();
  local req = ao.send({
    Target = workerId,
    Action = "LLM.Inference-Sentence",
    ['Max-Tokens'] = '10',
    Data = responseText,
  })
  local res = req.receive()
  if res.Tags.Error ~= nil then
    error("Grade LLM.Inference-Sentence: " .. res.Tags.Error)
  end

  -- Should be a number between 0 and 9
  local gradeText = res.Data
  if type(gradeText) ~= 'string' then
    print("Grade LLM.Inference-Sentence: gradeText is not a string")
    return false, 0
  end
  if gradeText:len() < 1 then
    print("Grade LLM.Inference-Sentence: gradeText is empty")
    return false, 0
  end
  -- Find the first digit
  local gradeDigit = gradeText:match('%d')
  local gradeNumber = tonumber(gradeDigit)

  if type(gradeNumber) ~= 'number' then
    print("Grade LLM.Inference-Sentence: gradeNumber is not a number")
    return false, 0
  end

  -- clamp negatives
  if gradeNumber < 0 then
    gradeNumber = 0
  end
  
  -- grades above 9 should be an error
  if gradeNumber > 9 then
    return false, gradeNumber
  end

  return true, gradeNumber
end

return {
  SetupWorkers = setupWorkers,
  GradeResponse = gradeResponse,
}
