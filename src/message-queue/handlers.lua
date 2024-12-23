local M = {}
local directory = require('aoform.directory')
local dbUtils = require('message-queue.db.utils')
local json = require("json")

-- Tweet Operations
function M.insertTweet(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Tweet ID is required in Data")
    assert(data.user_id, "User ID is required in Data")
    assert(data.username, "Username is required in Data")
    assert(data.text, "Tweet text is required in Data")
    assert(data.timestamp, "Timestamp is required in Data")

    local stmt = DB:prepare([[
        INSERT INTO tweets (
            id, timestamp, user_id, username, text,
            likes, bookmark_count, replies, retweets,
            is_quoted, is_reply, is_retweet, views,
            mentions, created_at_ts
        ) VALUES (
            :id, :timestamp, :user_id, :username, :text,
            :likes, :bookmark_count, :replies, :retweets,
            :is_quoted, :is_reply, :is_retweet, :views,
            :mentions, :created_at_ts
        )
    ]])

    stmt:bind_names({
        id = data.id,
        timestamp = data.timestamp,
        user_id = data.user_id,
        username = data.username,
        text = data.text,
        likes = data.likes or 0,
        bookmark_count = data.bookmark_count or 0,
        replies = data.replies or 0,
        retweets = data.retweets or 0,
        is_quoted = data.is_quoted or false,
        is_reply = data.is_reply or false,
        is_retweet = data.is_retweet or false,
        views = data.views or 0,
        mentions = data.mentions and json.encode(data.mentions) or '[]',
        created_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Insert-Tweet" })
end

function M.updateTweetSubmitted(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Tweet ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE tweets
        SET submitted_at_ts = :submitted_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = data.id,
        submitted_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Update-Tweet-Submitted" })
end

function M.updateTweetCompleted(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Tweet ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE tweets
        SET completed_at_ts = :completed_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = data.id,
        completed_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Update-Tweet-Completed" })
end

-- Summary Operations
function M.insertSummary(msg)
    local data = json.decode(msg.Data)
    assert(data.timestamp, "Timestamp is required in Data")
    assert(data.summary, "Summary text is required in Data")
    assert(data.tweet_metadata, "Tweet metadata is required in Data")

    local stmt = DB:prepare([[
        INSERT INTO summaries (
            timestamp, summary, tweet_metadata, created_at_ts
        ) VALUES (
            :timestamp, :summary, :tweet_metadata, :created_at_ts
        )
        RETURNING id
    ]])

    stmt:bind_names({
        timestamp = data.timestamp,
        summary = data.summary,
        tweet_metadata = json.encode(data.tweet_metadata),
        created_at_ts = os.time()
    })

    local result = dbUtils.queryOne(stmt)
    msg.reply({ Status = "Success", Action = "Insert-Summary", Data = json.encode(result) })
end

function M.updateSummarySubmitted(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Summary ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE summaries
        SET submitted_at_ts = :submitted_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = data.id,
        submitted_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Update-Summary-Submitted" })
end

function M.updateSummaryCompleted(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Summary ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE summaries
        SET completed_at_ts = :completed_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = data.id,
        completed_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Update-Summary-Completed" })
end

-- Response Operations
function M.insertResponse(msg)
    local data = json.decode(msg.Data)
    assert(data.tweet_id, "Tweet ID is required in Data")
    assert(data.response_text, "Response text is required in Data")
    assert(data.metadata, "Metadata is required in Data")

    local stmt = DB:prepare([[
        INSERT INTO responses (
            tweet_id, response_text, created_at_ts, metadata
        ) VALUES (
            :tweet_id, :response_text, :created_at_ts, :metadata
        )
        RETURNING id
    ]])

    stmt:bind_names({
        tweet_id = data.tweet_id,
        response_text = data.response_text,
        created_at_ts = os.time(),
        metadata = json.encode(data.metadata)
    })

    local result = dbUtils.queryOne(stmt)
    msg.reply({ Status = "Success", Action = "Insert-Response", Data = json.encode(result) })
end

function M.updateResponseSubmitted(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Response ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE responses
        SET submitted_at_ts = :submitted_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = data.id,
        submitted_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Update-Response-Submitted" })
end

function M.updateResponseCompleted(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Response ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE responses
        SET completed_at_ts = :completed_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = data.id,
        completed_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Update-Response-Completed" })
end

-- Statement Operations
function M.insertStatement(msg)
    local data = json.decode(msg.Data)
    assert(data.summary_id, "Summary ID is required in Data")
    assert(data.statement_text, "Statement text is required in Data")
    assert(data.metadata, "Metadata is required in Data")

    local stmt = DB:prepare([[
        INSERT INTO statements (
            summary_id, statement_text, created_at_ts, metadata
        ) VALUES (
            :summary_id, :statement_text, :created_at_ts, :metadata
        )
        RETURNING id
    ]])

    stmt:bind_names({
        summary_id = data.summary_id,
        statement_text = data.statement_text,
        created_at_ts = os.time(),
        metadata = json.encode(data.metadata)
    })

    local result = dbUtils.queryOne(stmt)
    msg.reply({ Status = "Success", Action = "Insert-Statement", Data = json.encode(result) })
end

function M.updateStatementSubmitted(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Statement ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE statements
        SET submitted_at_ts = :submitted_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = data.id,
        submitted_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Update-Statement-Submitted" })
end

function M.updateStatementCompleted(msg)
    local data = json.decode(msg.Data)
    assert(data.id, "Statement ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE statements
        SET completed_at_ts = :completed_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = data.id,
        completed_at_ts = os.time()
    })

    dbUtils.execute(stmt)
    msg.reply({ Status = "Success", Action = "Update-Statement-Completed" })
end

return M
