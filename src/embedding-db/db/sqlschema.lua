local dbutils = require("embedding-db.db.utils")

local sqlschema = {}

-- ==================== TABLES & VIES ==================== --

sqlschema.createContextTable = [[
CREATE TABLE IF NOT EXISTS agent_context (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    created_at_ts INTEGER NOT NULL,
    text TEXT
);
]]

sqlschema.createInteractionsTable = [[
CREATE TABLE IF NOT EXISTS agent_interactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  created_at_ts INTEGER NOT NULL,
  text TEXT,
  account TEXT,
  agent_response TEXT,
  responded_at_ts INTEGER,
  tweet_id TEXT
);
]]

sqlschema.createVecTable = [[
CREATE VIRTUAL TABLE IF NOT EXISTS vec_agent_context USING vec0(
    id INTEGER PRIMARY KEY,
    embedding FLOAT[1024]
);
]]


function sqlschema.createAllTables()
    dbutils.execute(DB:prepare(sqlschema.createContextTable), "createContextTable")
    dbutils.execute(DB:prepare(sqlschema.createInteractionsTable), "createInteractionsTable")
    dbutils.execute(DB:prepare(sqlschema.createVecTable), "createVecTable")
end

return sqlschema
