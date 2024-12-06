global PROCESS_WHITELIST: {string: boolean}

local directory = require('aoform.directory')
local agent_botega = directory['main-agent']

PROCESS_WHITELIST = {
  [agent_botega] = true
}
