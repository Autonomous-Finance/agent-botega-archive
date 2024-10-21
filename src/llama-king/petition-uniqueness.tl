require('llama-king.const') 
local json = require('json')
local directory = require('aoform.directory')
local petitionEmbeddingPid = directory['llm-petition-embedding']
local petitionHistoryPid = directory['main-petition-history']

local function scoreUniqueness(distance: number): number
  return 1 / (1 + distance)
end

local function recordAndScorePetition(petitionText: string): number
  local reqEmbed = ao.send({
    Target = petitionEmbeddingPid,
    Action = "LLM.Calculate-Embedding",
    Data = petitionText,
  })
  local resEmbed = reqEmbed.receive()
  local embeddingStr = resEmbed.Data

  local reqHistory = ao.send({
    Target = petitionHistoryPid,
    Action = "Text-History.Distance-And-Record",
    -- TODO
    -- Bucket = PETITION_CATEGORY,
    Data = json.encode({
      Text = petitionText,
      Embedding = embeddingStr,
    }),
  })
  local resHistory = reqHistory.receive()
  local distance = tonumber(resHistory.Tags.Distance)

  local score = scoreUniqueness(distance)
  return score
end

return {
  RecordAndScorePetition = recordAndScorePetition,
}
