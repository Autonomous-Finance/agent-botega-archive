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
    ao.send({
        Target = ao.id,
        Action = "Get-Next-Tweet",
    })
end

function M._updateTweetSubmitted(tweetId, success)
    assert(tweetId, "Tweet ID is required in Data")
    success = success or true

    local stmt = DB:prepare([[
        UPDATE tweets
        SET submitted_at_ts = :submitted_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = tweetId,
        submitted_at_ts = success and os.time() or nil
    })

    return dbUtils.execute(stmt)
end

function M._updateTweetCompleted(tweetId)
    local stmt = DB:prepare([[
        UPDATE tweets
        SET completed_at_ts = :completed_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = tweetId,
        completed_at_ts = os.time()
    })

    return dbUtils.execute(stmt)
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
    ao.send({
        Target = ao.id,
        Action = "Get-Next-Tweet",
    })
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

function M._updateSummaryCompleted(summaryId)
    assert(summaryId, "Summary ID is required in Data")

    local stmt = DB:prepare([[
        UPDATE summaries
        SET completed_at_ts = :completed_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = summaryId,
        completed_at_ts = os.time()
    })

    return dbUtils.execute(stmt)
end

function M._updateSummarySubmitted(summaryId, success)
    assert(summaryId, "Summary ID is required in Data")
    success = success or true

    local stmt = DB:prepare([[
        UPDATE summaries
        SET submitted_at_ts = :submitted_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = summaryId,
        submitted_at_ts = success and os.time() or nil
    })

    return dbUtils.execute(stmt)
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

-- Get Best Tweet to Reply
function M._getBestTweetToReply()
    local stmt = DB:prepare([[
        SELECT id, timestamp, user_id, username, text,
               likes, bookmark_count, replies, retweets, views, mentions,
               (likes * 2 + bookmark_count * 3 + replies * 4 + views * 0.01 +
                CASE
                    WHEN mentions != '[]' THEN json_array_length(mentions) * 2
                    ELSE 0
                END) as engagement_score
        FROM tweets
        WHERE submitted_at_ts IS NULL
        AND completed_at_ts IS NULL
        AND timestamp >= :min_timestamp
        ORDER BY engagement_score DESC
        LIMIT 1
    ]])

    local min_timestamp = os.time() / 1000 - (24 * 60 * 60)

    stmt:bind_names({
        min_timestamp = min_timestamp
    })

    local result = dbUtils.queryOne(stmt)
    if result then
        return result
    else
        return nil
    end
end

-- Get Most Recent Summary
function M._getMostRecentSummary()
    local stmt = DB:prepare([[
        SELECT id, timestamp, summary, tweet_metadata
        FROM summaries
        WHERE submitted_at_ts IS NULL
        AND completed_at_ts IS NULL
        ORDER BY timestamp DESC
        LIMIT 1
    ]])

    return dbUtils.queryOne(stmt)
end

-- Chain Tweet Processing
function M.getNextTweet(msg)
    local completedTweetId = msg.Tags['Completed-Tweet-Id']

    -- If a completed tweet ID is provided, mark it as completed
    if completedTweetId then
        M._updateTweetCompleted(completedTweetId)
    end

    -- Get the best tweet to reply to next
    local nextTweet = M._getBestTweetToReply()

    if nextTweet and nextTweet.id then
        -- Mark the next tweet as submitted
        M._updateTweetSubmitted(nextTweet.id)

        local agentResponse = ao.send({
            Target = directory['main-agent'],
            Action = "Ask-Agent",
            ['Tweet-Id'] = nextTweet.id,
            Account = nextTweet.username,
            Data = nextTweet.text
        }).receive()

        print('agentResponse', json.encode(agentResponse))

        if agentResponse.Tags['Agent-Botega.Is-Busy'] then
            M._updateTweetSubmitted(nextTweet.id, false)

            msg.reply({
                Status = "Fail",
                Action = "Chain-Tweet-Processing",
                Data = json.encode({
                    completed_tweet_id = completedTweetId,
                    next_tweet = nil,
                    message = "Agent is busy"
                })
            })
        end
    else
        -- If no tweets to process, try to get the most recent summary
        local recentSummary = M._getMostRecentSummary()

        if recentSummary then
            local agentResponse = ao.send({
                Target = directory['main-agent'],
                Action = "Ask-Agent",
                ['Summary-Id'] = tostring(recentSummary.id),
                Data = recentSummary.summary
            }).receive()

            if agentResponse.Tags['Agent-Botega.Is-Busy'] then
                M._updateSummarySubmitted(recentSummary.id, false)

                msg.reply({
                    Status = "Fail",
                    Action = "Chain-Tweet-Processing",
                    Data = json.encode({
                        completed_tweet_id = completedTweetId,
                        next_tweet = nil,
                        message = "Agent is busy"
                    })
                })
            end
        else
            msg.reply({
                Status = "Fail",
                Action = "Chain-Tweet-Processing",
                Data = json.encode({
                    completed_tweet_id = completedTweetId,
                    next_tweet = nil,
                    message = "No unprocessed tweets or summaries found"
                })
            })
        end
    end
end

-- Insert Mock Tweet for Testing
function M._insertMockTweet(msg)
    local data = json.decode(msg.Data or '{}')
    local mockTweet = {
        id = data.id or tostring(os.time()) .. "_mock",
        timestamp = os.time(),
        user_id = data.user_id or "mock_user_" .. os.time(),
        username = data.username or "mock_user",
        text = data.text or "This is a mock tweet for testing purposes #test",
        likes = data.likes or math.random(0, 100),
        bookmark_count = data.bookmark_count or math.random(0, 50),
        replies = data.replies or math.random(0, 30),
        retweets = data.retweets or math.random(0, 40),
        views = data.views or math.random(100, 1000),
        is_quoted = data.is_quoted or false,
        is_reply = data.is_reply or false,
        is_retweet = data.is_retweet or false,
        mentions = data.mentions or {},
        created_at_ts = os.time()
    }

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
        RETURNING id
    ]])

    stmt:bind_names({
        id = mockTweet.id,
        timestamp = mockTweet.timestamp,
        user_id = mockTweet.user_id,
        username = mockTweet.username,
        text = mockTweet.text,
        likes = mockTweet.likes,
        bookmark_count = mockTweet.bookmark_count,
        replies = mockTweet.replies,
        retweets = mockTweet.retweets,
        is_quoted = mockTweet.is_quoted,
        is_reply = mockTweet.is_reply,
        is_retweet = mockTweet.is_retweet,
        views = mockTweet.views,
        mentions = json.encode(mockTweet.mentions),
        created_at_ts = mockTweet.created_at_ts
    })

    local result = dbUtils.queryOne(stmt)

    -- Trigger getNextTweet after successful insertion
    M.getNextTweet(msg)

    return result
end

-- Get Queue Length
function M.getQueueLength(msg)
    local tweetStmt = DB:prepare([[
        SELECT COUNT(*) as count
        FROM tweets
        WHERE submitted_at_ts IS NULL
        AND completed_at_ts IS NULL
        AND timestamp >= :min_timestamp
    ]])

    -- Calculate timestamp for 24 hours ago (24 * 60 * 60 * 1000 milliseconds)
    local min_timestamp = os.time() - (24 * 60 * 60 * 1000)
    tweetStmt:bind_names({ min_timestamp = min_timestamp })
    local tweetResult = dbUtils.queryOne(tweetStmt)
    local tweetCount = tweetResult and tweetResult.count or 0

    local summaryStmt = DB:prepare([[
        SELECT COUNT(*) as count
        FROM summaries
        WHERE submitted_at_ts IS NULL
        AND completed_at_ts IS NULL
    ]])
    local summaryResult = dbUtils.queryOne(summaryStmt)
    local summaryCount = summaryResult and summaryResult.count or 0

    local responseData = {
        pending_tweets = tonumber(tweetCount),
        pending_summaries = tonumber(summaryCount),
        total_pending = tonumber(tweetCount) + tonumber(summaryCount)
    }
    print('responseData:' .. json.encode(responseData))

    msg.reply({
        Action = "Get-Queue-Length-Response",
        Data = json.encode(responseData)
    })
end

-- Reset stale submitted tweets
function M.resetStaleSubmittedTweets()
    local stmt = DB:prepare([[
        UPDATE tweets
        SET submitted_at_ts = NULL
        WHERE submitted_at_ts IS NOT NULL
        AND completed_at_ts IS NULL
        AND submitted_at_ts < :stale_threshold
        RETURNING id
    ]])

    local stale_threshold = os.time() - (6 * 60 * 60 * 1000)
    stmt:bind_names({ stale_threshold = stale_threshold })

    local result = dbUtils.queryMany(stmt)
    local reset_ids = {}
    for _, row in ipairs(result) do
        table.insert(reset_ids, row.id)
    end
end

function M.markCompleted(msg)
    local tweetId = msg.Tags['Tweet-Id']
    local summaryId = msg.Tags['Summary-Id']
    M._updateTweetCompleted(tweetId)
    M._updateSummaryCompleted(summaryId)
    M.resetStaleSubmittedTweets()
end

return M
