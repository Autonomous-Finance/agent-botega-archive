global PROCESS_WHITELIST: {string: boolean}

local directory = require('aoform.directory')
local llama_king = directory['main-llama-king']

PROCESS_WHITELIST = {
  [llama_king] = true
}