local sqlite3 = require('lsqlite3')
local sqlschema = require('message-queue.db.sqlschema')
local handlers = require('message-queue.handlers')

-- Initialize database
if DB == nil then
    DB = sqlite3.open_memory()
    sqlschema.createAllTables()
end

-- Tweet Handlers
Handlers.add(
    'Insert-Tweet',
    Handlers.utils.hasMatchingTag("Action", "Insert-Tweet"),
    handlers.insertTweet
)

Handlers.add(
    'Update-Tweet-Submitted',
    Handlers.utils.hasMatchingTag("Action", "Update-Tweet-Submitted"),
    handlers.updateTweetSubmitted
)

Handlers.add(
    'Update-Tweet-Completed',
    Handlers.utils.hasMatchingTag("Action", "Update-Tweet-Completed"),
    handlers.updateTweetCompleted
)

-- Summary Handlers
Handlers.add(
    'Insert-Summary',
    Handlers.utils.hasMatchingTag("Action", "Insert-Summary"),
    handlers.insertSummary
)

Handlers.add(
    'Update-Summary-Submitted',
    Handlers.utils.hasMatchingTag("Action", "Update-Summary-Submitted"),
    handlers.updateSummarySubmitted
)

Handlers.add(
    'Update-Summary-Completed',
    Handlers.utils.hasMatchingTag("Action", "Update-Summary-Completed"),
    handlers.updateSummaryCompleted
)

-- Response Handlers
Handlers.add(
    'Insert-Response',
    Handlers.utils.hasMatchingTag("Action", "Insert-Response"),
    handlers.insertResponse
)

Handlers.add(
    'Update-Response-Submitted',
    Handlers.utils.hasMatchingTag("Action", "Update-Response-Submitted"),
    handlers.updateResponseSubmitted
)

Handlers.add(
    'Update-Response-Completed',
    Handlers.utils.hasMatchingTag("Action", "Update-Response-Completed"),
    handlers.updateResponseCompleted
)

-- Statement Handlers
Handlers.add(
    'Insert-Statement',
    Handlers.utils.hasMatchingTag("Action", "Insert-Statement"),
    handlers.insertStatement
)

Handlers.add(
    'Update-Statement-Submitted',
    Handlers.utils.hasMatchingTag("Action", "Update-Statement-Submitted"),
    handlers.updateStatementSubmitted
)

Handlers.add(
    'Update-Statement-Completed',
    Handlers.utils.hasMatchingTag("Action", "Update-Statement-Completed"),
    handlers.updateStatementCompleted
)

Handlers.add(
    'Get-Next-Tweet',
    Handlers.utils.hasMatchingTag("Action", "Get-Next-Tweet"),
    handlers.getNextTweet
)

Handlers.add(
    'Get-Queue-Length',
    Handlers.utils.hasMatchingTag("Action", "Get-Queue-Length"),
    handlers.getQueueLength
)

Handlers.add(
    'Mark-Completed',
    Handlers.utils.hasMatchingTag("Action", "Mark-Completed"),
    handlers.markCompleted
)
