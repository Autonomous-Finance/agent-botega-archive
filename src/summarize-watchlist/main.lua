local handlers = require('summarize-watchlist.handlers')

-- Initialize operator
Operator = Operator or "yqRGaljOLb2IvKkYVa87Wdcc8m_4w6FI58Gej05gorA"

-- Initialize DB
SummarizeWatchlist = SummarizeWatchlist or {
    {
        username = "BTC_JackSparrow",
        user_id = "380546370"
    },
    {
        username = "BladeDefi",
        user_id = "1037440948215705614"
    },
    {
        username = "DeFiMidas",
        user_id = "1659146112823971841"
    },
    {
        username = "PizzinoMichael",
        user_id = "1395565196421132291"
    },
    {
        username = "saylor",
        user_id = "244647486"
    },
    {
        username = "CryptoYoda1338",
        user_id = "852256178021294080"
    },
    {
        username = "Pentosh1",
        user_id = "1138993163706753029"
    },
    {
        username = "rektcapital",
        user_id = "918122676195090433"
    },
    {
        username = "Ashcryptoreal",
        user_id = "3185716686"
    },
    {
        username = "MDBitcoin",
        user_id = "992650901470044160"
    },
    {
        username = "danieleripoll",
        user_id = "12692912"
    },
    {
        username = "danheld",
        user_id = "1598709350"
    },
    {
        username = "mattkratter",
        user_id = "1142932716"
    }
}

-- Handlers
Handlers.add(
    'Summarize-Get-Accounts',
    Handlers.utils.hasMatchingTag("Action", "Summarize-Get-Accounts"),
    handlers.getAccounts
)

Handlers.add(
    'Summarize-Insert-Accounts',
    Handlers.utils.hasMatchingTag("Action", "Summarize-Insert-Accounts"),
    handlers.insertAccounts
)

Handlers.add(
    'Summarize-Remove-Account',
    Handlers.utils.hasMatchingTag("Action", "Summarize-Remove-Account"),
    handlers.removeAccount
)
