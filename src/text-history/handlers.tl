require('text-history.const')
require('text-history.types')
local json = require('json')
-- local parse = require('text-history.parse')
local database = require('text-history.database')

local function handleInfo(msg: Message): any
  return msg.reply({
    Protocol = "Text-History",
  })
end

local function distance(msg: Message): any
  local data = json.decode(msg.Data) as DistanceRequestData
  local embeddingCsv = data.Embedding
  
  local distances = database.SearchEmbeddingDistances(embeddingCsv, 1)
  
  return msg.reply({
    Action = "Text-History.Distance",
    Status = "Success",
    Distance = tostring(distances[1]),
  })
end

local function distanceAndRecordAtomic(msg: Message): any
  if not PROCESS_WHITELIST[msg.From] then
    return msg.reply({
      Action = "Text-History.Distance-And-Record",
      Status = "Error",
      Error = "Unauthorized"
    })
  end

  local data = json.decode(msg.Data) as DistanceAndRecordRequestData
  local embeddingCsv = data.Embedding
  local text = data.Text

  local distances = database.SearchEmbeddingDistances(embeddingCsv, 1)
  database.InsertText(text, embeddingCsv)

  return msg.reply({
    Action = "Text-History.Distance-And-Record",
    Status = "Success",
    Distance = tostring(distances[1]),
  })
end

return {
  Info = handleInfo,
  Distance = distance,
  DistanceAndRecordAtomic = distanceAndRecordAtomic,
}