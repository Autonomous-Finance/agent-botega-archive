local sqlite = require("lsqlite3")
local lsqlitevec = require("lsqlitevec")

global TextHistoryDb: DB

if TextHistoryDb == nil then
  lsqlitevec.load()
  TextHistoryDb = sqlite.open_memory()
  TextHistoryDb:exec[[
CREATE TABLE IF NOT EXISTS Text(
  ID INTEGER PRIMARY KEY AUTOINCREMENT,
  TimestampCreated INTEGER NOT NULL,
  Text TEXT UNIQUE
);
]]
  TextHistoryDb:exec[[
CREATE VIRTUAL TABLE VecText USING vec0(
  ID INTEGER PRIMARY KEY,
  TextEmbedding FLOAT[1024]
);
]]
end

local function insertText(text: string, embeddingCsv: string): number
  -- insert into Text and VecText tables in a single transaction
  local stmt = TextHistoryDb:prepare[[
INSERT INTO Text(TimestampCreated, Text)
VALUES(?, ?);
INSERT INTO VecText(ID, TextEmbedding)
VALUES(last_insert_rowid(), '[?]');
]]

  if stmt == nil then
    error("Failed to prepare statement")
  end

  local timestamp = os.time()
  stmt:bind_values(
    timestamp,
    text,
    embeddingCsv
  )
  local textStep = stmt:step()
  if textStep ~= sqlite.DONE then
    return textStep
  end
  return stmt:finalize()
end

local function searchEmbeddingDistances(embeddingCsv: string, limit: number): {number}
  local stmt = TextHistoryDb:prepare[[
select
  Id,
  distance
from VecText
where TextEmbedding match '[?]'
order by distance
limit ?;
]]
  if stmt == nil then
    error("Failed to prepare statement")
  end
  stmt:bind_values(embeddingCsv, limit)
  
  local distances = {}
  while stmt:step() == sqlite.ROW do
    table.insert(distances, stmt:get_value(0) as number)
  end
  stmt:finalize()

  return distances
end

return {
  InsertText = insertText,
  SearchEmbeddingDistances = searchEmbeddingDistances
}
