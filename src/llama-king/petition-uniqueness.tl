require('llama-king.const') 
local json = require('json')
local directory = require('aoform.directory')
local petitionEmbeddingPid = directory['llm-petition-embedding']
local petitionHistoryPid = directory['main-petition-history']

local function scoreUniqueness(distance: number): number
  -- distance is 0 to 2, higher is better
  -- uniqueness is 0 to 5, higher is better
  -- local uniqueness (2 / (1 + math.exp(-distance)) - 1) * 5
  local uniqueness = 5 * distance
  print("Distance: " .. distance .. ", Uniqueness: " .. uniqueness)
  return math.min(5, uniqueness)
end

local function recordAndScorePetition(petitionText: string): number
  local reqEmbed = ao.send({
    Target = petitionEmbeddingPid,
    Action = "LLM.Calculate-Embedding",
    Data = petitionText,
  })
  local resEmbed = reqEmbed.receive()
  if resEmbed.Tags.Error ~= nil then
    error("LLM.Calculate-Embedding: " .. resEmbed.Tags.Error)
  end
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
  if resHistory.Tags.Error ~= nil then
    error("Text-History.Distance-And-Record: " .. resHistory.Tags.Error)
  end
  if resHistory.Tags.Distance == "nil" then
    print("Text-History.Distance-And-Record: distance is nil, returning uniqueness of 5")
    return 5
  end

  local distance = tonumber(resHistory.Tags.Distance)
  if type(distance) ~= 'number' then
    error("Text-History.Distance-And-Record: distance is not a number")
  end

  local score = scoreUniqueness(distance)
  return score
end

return {
  RecordAndScorePetition = recordAndScorePetition,
}
