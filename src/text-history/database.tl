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
  Text TEXT
);
]]
  TextHistoryDb:exec[[
CREATE VIRTUAL TABLE VecText USING vec0(
  ID INTEGER PRIMARY KEY,
  TextEmbedding FLOAT[1024]
);
]]
end

local function insertText(text: string, embeddingCsv: string): (number, number)
  -- insert into Text and VecText tables in a single transaction
  local stmt1 = TextHistoryDb:prepare[[
INSERT INTO Text(TimestampCreated, Text)
VALUES(?, ?);
]]

  if stmt1 == nil then
    error("Failed to prepare stmt1")
  end

  local timestamp = os.time()
  stmt1:bind_values(
    timestamp,
    text
  )
  local textStep = stmt1:step()
  if textStep ~= sqlite.DONE then
    error(textStep)
  end
  local fin1 = stmt1:finalize()

  local stmt2 = TextHistoryDb:prepare[[
INSERT INTO VecText(ID, TextEmbedding)
VALUES(last_insert_rowid(), ?);
]]
  if stmt2 == nil then
    error("Failed to prepare stmt2")
  end
  stmt2:bind_values(
    '[' .. embeddingCsv .. ']'
  )
  local vecStep = stmt2:step()
  if vecStep ~= sqlite.DONE then
    error(vecStep)
  end
  local fin2 = stmt2:finalize()

  return fin1, fin2
end

local function searchEmbeddingDistances(embeddingCsv: string, limit: number): {number}
  local stmt = TextHistoryDb:prepare[[
select
  Id,
  distance
from VecText
where TextEmbedding match ?
order by distance
limit ?;
]]
  if stmt == nil then
    error("Failed to prepare statement")
  end
  stmt:bind_values(
    '[' .. embeddingCsv .. ']',
    limit
  )
  
  local distances = {}
  while stmt:step() == sqlite.ROW do
    table.insert(distances, stmt:get_value(1) as number)
  end
  stmt:finalize()

  return distances
end

return {
  InsertText = insertText,
  SearchEmbeddingDistances = searchEmbeddingDistances
}
