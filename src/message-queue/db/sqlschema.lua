local dbutils = require("embedding-db.db.utils")

local sqlschema = {}

-- ==================== TABLES & VIES ==================== --

sqlschema.createTweetsTable = [[
CREATE TABLE IF NOT EXISTS tweets (
    id TEXT PRIMARY KEY,
    timestamp INTEGER NOT NULL,
    user_id TEXT NOT NULL,
    username TEXT NOT NULL,
    text TEXT NOT NULL,
    likes INTEGER DEFAULT 0,
    bookmark_count INTEGER DEFAULT 0,
    replies INTEGER DEFAULT 0,
    retweets INTEGER DEFAULT 0,
    is_quoted BOOLEAN DEFAULT 0,
    is_reply BOOLEAN DEFAULT 0,
    is_retweet BOOLEAN DEFAULT 0,
    views INTEGER DEFAULT 0,
    mentions JSON,
    created_at_ts INTEGER DEFAULT (strftime('%s', 'now')),
    submitted_at_ts INTEGER,
    completed_at_ts INTEGER
);
]]

sqlschema.createSummariesTable = [[
CREATE TABLE IF NOT EXISTS summaries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    timestamp INTEGER NOT NULL,
    summary TEXT NOT NULL,
    tweet_metadata JSON NOT NULL,
    created_at_ts INTEGER DEFAULT (strftime('%s', 'now')),
    submitted_at_ts INTEGER,
    completed_at_ts INTEGER
);
]]

sqlschema.createResponsesTable = [[
CREATE TABLE IF NOT EXISTS responses (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tweet_id TEXT NOT NULL,
    response_text TEXT NOT NULL,
    created_at_ts INTEGER DEFAULT (strftime('%s', 'now')),
    submitted_at_ts INTEGER,
    completed_at_ts INTEGER,
    metadata JSON,
    FOREIGN KEY(tweet_id) REFERENCES tweets(id)
);
]]

sqlschema.createStatementsTable = [[
CREATE TABLE IF NOT EXISTS statements (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    summary_id INTEGER NOT NULL,
    statement_text TEXT NOT NULL,
    created_at_ts INTEGER DEFAULT (strftime('%s', 'now')),
    submitted_at_ts INTEGER,
    completed_at_ts INTEGER,
    metadata JSON,
    FOREIGN KEY(summary_id) REFERENCES summaries(id)
);
]]

function sqlschema.createAllTables()
    dbutils.execute(DB:prepare(sqlschema.createTweetsTable), "createTweetsTable")
    dbutils.execute(DB:prepare(sqlschema.createSummariesTable), "createSummariesTable")
    dbutils.execute(DB:prepare(sqlschema.createResponsesTable), "createResponsesTable")
    dbutils.execute(DB:prepare(sqlschema.createStatementsTable), "createStatementsTable")
end

return sqlschema
