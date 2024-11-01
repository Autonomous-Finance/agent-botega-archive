require('llama-king.const') 
local directory = require('aoform.directory')

local gradeWorkers = require('utils.worker-pool') ({
  directory['llm-worker-grade-1'],
  directory['llm-worker-grade-2'],
  directory['llm-worker-grade-3'],
  directory['llm-worker-grade-4'],
  directory['llm-worker-grade-5'],
})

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
    Data = responseText,
  })
  local res = req.receive()

  -- Should be a number between 0 and 9
  local gradeText = res.Data
  local gradeNumber = tonumber(gradeText)

  if type(gradeNumber) ~= 'number' then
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
