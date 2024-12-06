local dbUtils = require('embedding-db.db.utils')

local M = {}

-- Insert context with its embedding
function M.insertContext(text, embedding)
    local timestamp = os.time()

    -- Insert into context table
    local context_stmt = DB:prepare([[
        INSERT INTO agent_context (created_at_ts, text)
        VALUES (:created_at_ts, :text)
        RETURNING id
    ]])

    context_stmt:bind_names({
        created_at_ts = timestamp,
        text = text
    })

    local result = dbUtils.queryOne(context_stmt)
    local context_id = result.id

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
    return context_id
end

-- Insert interaction
function M.insertInteraction(text, account)
    local timestamp = os.time()
    local stmt = DB:prepare([[
        INSERT INTO agent_interactions
        (created_at_ts, text, account)
        VALUES (:created_at_ts, :text, :account)
        RETURNING id
    ]])

    stmt:bind_names({
        created_at_ts = timestamp,
        text = text,
        account = account
    })

    local result = dbUtils.queryOne(stmt)
    return result.id
end

-- Update interaction with response
function M.updateInteractionResponse(interaction_id, response)
    local timestamp = os.time()
    local stmt = DB:prepare([[
        UPDATE agent_interactions
        SET agent_response = :response,
            responded_at_ts = :responded_at_ts
        WHERE id = :id
    ]])

    stmt:bind_names({
        id = interaction_id,
        response = response,
        responded_at_ts = timestamp
    })

    dbUtils.execute(stmt)
end

-- Query context by similarity
function M.querySimilarContext(embedding, limit)
    limit = limit or 5
    local stmt = DB:prepare([[
        SELECT c.id, c.text, c.created_at_ts
        FROM agent_context c
        JOIN vec_agent_context v ON c.id = v.id
        ORDER BY vec_cosine_similarity(v.embedding, :embedding) DESC
        LIMIT :limit
    ]])

    stmt:bind_names({
        embedding = embedding,
        limit = limit
    })

    return dbUtils.queryMany(stmt)
end

-- Query interactions by account
function M.getAccountInteractions(account, limit)
    limit = limit or 10
    local stmt = DB:prepare([[
        SELECT id, created_at_ts, text, agent_response, responded_at_ts
        FROM agent_interactions
        WHERE account = :account
        ORDER BY created_at_ts DESC
        LIMIT :limit
    ]])

    stmt:bind_names({
        account = account,
        limit = limit
    })

    return dbUtils.queryMany(stmt)
end

return M
