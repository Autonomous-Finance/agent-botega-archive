local handlers = require('llama-king.handlers')

global IsInitialized: boolean;
IsInitialized = IsInitialized or false;

Handlers.add(
  "Info",
  Handlers.utils.hasMatchingTag("Action", "Info"),
  handlers.Info
)

Handlers.add(
  "Llama-King.Petition",
  Handlers.utils.hasMatchingTag("Action", "Llama-King.Petition"),
  handlers.Petition
)
