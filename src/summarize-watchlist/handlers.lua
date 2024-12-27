local M = {}
local json = require("json")

-- Get Accounts
function M.getAccounts(msg)
    msg.reply({ Status = "Success", Action = "Summarize-Get-Accounts", Data = json.encode(SummarizeWatchlist) })
end

-- Insert Account
function M.insertAccounts(msg)
    -- Check if the message sender is Operator
    assert(msg.From == Operator, "Only Operator can insert accounts")

    -- Data is an array of objects with (username, user_id) fields
    local data = json.decode(msg.Data)

    -- Validate data
    assert(type(data) == "table", "Data must be an array of objects")

    for _, account in ipairs(data) do
        assert(account.username, "Username is required in Data")
        assert(account.user_id, "User ID is required in Data")
    end

    -- Insert only if the account does not exist
    for _, account in ipairs(data) do
        local exists = false
        for _, accountInDB in ipairs(SummarizeWatchlist) do
            if accountInDB.user_id == account.user_id then
                exists = true
                break
            end
        end

        if not exists then
            table.insert(SummarizeWatchlist, {
                username = account.username,
                user_id = account.user_id
            })
        end
    end

    msg.reply({ Status = "Success", Action = "Summarize-Insert-Accounts" })
end

-- Remove Account
function M.removeAccount(msg)
    -- Check if the message sender is Operator
    assert(msg.From == Operator, "Only Operator can remove accounts")

    assert(msg.Tags["User-Id"], "User-Id is required in Tags")

    local userId = msg.Tags["User-Id"]

    -- Remove account
    for i, account in ipairs(SummarizeWatchlist) do
        if account.user_id == userId then
            table.remove(SummarizeWatchlist, i)
            break
        end
    end

    msg.reply({ Status = "Success", Action = "Summarize-Remove-Account" })
end

return M
