local sqlite3 = require('lsqlite3')
local sqlschema = require('embedding-db.db.sqlschema')
local handlers = require('embedding-db.handlers')
local lsqlitevec = require("lsqlitevec")

-- Initialize database and handlers
if DB == nil then
    lsqlitevec.load()
    DB = sqlite3.open_memory()
    sqlschema.createAllTables()
end

-- Register handlers
Handlers.add(
    'Insert-Context',
    Handlers.utils.hasMatchingTag("Action", "Insert-Context"),
    handlers.insertContext
)

Handlers.add(
    'Insert-Interaction',
    Handlers.utils.hasMatchingTag("Action", "Insert-Interaction"),
    handlers.insertInteraction
)

Handlers.add(
    'Update-Response',
    Handlers.utils.hasMatchingTag("Action", "Update-Response"),
    handlers.updateResponse
)

Handlers.add(
    'Query-Similar',
    Handlers.utils.hasMatchingTag("Action", "Query-Similar"),
    handlers.querySimilar
)

Handlers.add(
    'Get-Account-History',
    Handlers.utils.hasMatchingTag("Action", "Get-Account-History"),
    handlers.getAccountHistory
)
