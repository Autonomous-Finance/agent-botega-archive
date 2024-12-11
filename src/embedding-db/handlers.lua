local M = {}
local directory = require('aoform.directory')

local dbUtils = require('embedding-db.db.utils')
local json = require("json")
function M.insertContext(msg)
    assert(msg.Tags.Text, "Text is required for context insertion")

    local embedding = msg.Data
    if msg.Tags['Retrieve-Embedding'] == 'true' then
        print("Retrieving embedding")
        local embeddingMsg = ao.send({
            Action = "LLM.Calculate-Embedding",
            Data = msg.Tags.Text,
            Target = directory['embedding-embedding-1']
        }).receive()
        embedding = embeddingMsg.Data
    end

    local timestamp = os.time()

    -- Insert into context table
    local context_stmt = DB:prepare([[
        INSERT INTO agent_context (created_at_ts, text)
        VALUES (:created_at_ts, :text)
        RETURNING id
    ]])

    context_stmt:bind_names({
        created_at_ts = timestamp,
        text = msg.Tags.Text
    })

    local result = dbUtils.queryOne(context_stmt)
    local context_id = result.id
    --
    -- Insert embedding
    local vec_stmt = DB:prepare([[
        INSERT INTO vec_agent_context (id, embedding)
        VALUES (:id, :embedding)
    ]])

    vec_stmt:bind_names({
        id = context_id,
        embedding = embedding
    })

    dbUtils.execute(vec_stmt)

    msg.reply({
        Action = "Insert-Context",
        Status = "Success",
        Data = json.encode(result)
    })
end

function M.insertInteraction(msg)
    assert(msg.Tags.Text, "Text is required for interaction")
    assert(msg.Tags.Account, "Account is required for interaction")
    assert(msg.Tags['Tweet-Id'], "Tweet ID is required for interaction")
    assert(msg.Tags.Response, "Response is required for interaction")

    local timestamp = os.time()
    local stmt = DB:prepare([[
        INSERT INTO agent_interactions
        (created_at_ts, text, account, agent_response, responded_at_ts, tweet_id)
        VALUES (
            :created_at_ts,
            :text,
            :account,
            CASE WHEN :response IS NOT NULL THEN :response ELSE NULL END,
            CASE WHEN :response IS NOT NULL THEN :responded_at_ts ELSE NULL END,
            :tweet_id
        )
        RETURNING id
    ]])

    if not stmt then
        print(DB:errmsg())
    end


    stmt:bind_names({
        created_at_ts = timestamp,
        text = msg.Tags.Text,
        account = msg.Tags.Account,
        response = msg.Tags.Response,
        responded_at_ts = timestamp,
        tweet_id = msg.Tags['Tweet-Id']
    })

    local result = dbUtils.queryOne(stmt)

    msg.reply({
        Action = "Insert-Interaction",
        Status = "Success",
        Data = json.encode(result)
    })
end

function M.updateResponse(msg)
    assert(msg.Tags.InteractionID, "Interaction ID is required")
    assert(msg.Tags.Response, "Response text is required")

    local timestamp = os.time()
    local stmt = DB:prepare([[
        UPDATE agent_interactions
        SET agent_response = :response,
            responded_at_ts = :responded_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = msg.Tags.InteractionID,
        response = msg.Tags.Response,
        responded_at_ts = timestamp
    })

    dbUtils.execute(stmt)

    msg.reply({
        Action = "Update-Response",
        Status = "Success"
    })
end

function M.querySimilar(msg)
    assert(msg.Data, "Embedding vector is required")

    local limit = msg.Tags.Limit or 5
    local stmt = [[
        WITH similarity_matches AS (
            SELECT
                id,
                distance
            FROM vec_agent_context
            WHERE embedding match :embedding
            ORDER BY distance ASC
            LIMIT :limit
        )
        SELECT
            c.id,
            c.text,
            c.created_at_ts,
            sm.distance
        FROM similarity_matches sm
        JOIN agent_context c ON c.id = sm.id
        ORDER BY sm.distance
    ]]

    local results = dbUtils.queryManyWithParams(stmt, {
        embedding = msg.Data,
        limit = limit
    })

    msg.reply({
        Action = "Query-Similar",
        Status = "Success",
        Data = json.encode(results)
    })
end

function M.getAccountHistory(msg)
    assert(msg.Tags.Account, "Account is required")

    local limit = msg.Tags.Limit or 10
    local stmt = DB:prepare([[
        SELECT id, created_at_ts, text, agent_response, responded_at_ts
        FROM agent_interactions
        WHERE account = :account
        ORDER BY created_at_ts DESC
        LIMIT :limit
    ]])

    stmt:bind_names({
        account = msg.Tags.Account,
        limit = limit
    })

    local results = dbUtils.queryMany(stmt)

    msg.reply({
        Action = "Get-Account-History",
        Status = "Success",
        Data = json.encode(results)
    })
end

return M
