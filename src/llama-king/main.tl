local index = require('llama-king.index')
local handlers = require('llama-king.handlers')

global IsInitialized: boolean;
IsInitialized = IsInitialized or false;

if not IsInitialized then
  index.InitializeDb()
end

Handlers.add(
  "Info",
  Handlers.utils.hasMatchingTag("Action", "Info"),
  handlers.Info
)

Handlers.add(
  "llama-king.Get-Wallet",
  Handlers.utils.hasMatchingTag("Action", "llama-king.Get-Wallet"),
  handlers.GetWallet
)

Handlers.add(
  "llama-king.Create-Custody",
  Handlers.utils.hasMatchingTag("Action", "llama-king.Create-Custody"),
  handlers.CreateCustody
)
