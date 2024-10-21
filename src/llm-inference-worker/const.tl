global WORK_MASTER_PROCESS: string
global PROCESS_WHITELIST: {string: boolean}

local directory = require('aoform.directory')
local llama_king = directory['main-llama-king']

WORK_MASTER_PROCESS = llama_king
PROCESS_WHITELIST = {
  [llama_king] = true
}