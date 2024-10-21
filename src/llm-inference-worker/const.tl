global WORK_MASTER_PROCESS: string
global PROCESS_WHITELIST: {string: boolean}

local directory = require('aoform.directory')

WORK_MASTER_PROCESS = directory['llama-king']
PROCESS_WHITELIST = {
  [directory['llama-king']] = true
}