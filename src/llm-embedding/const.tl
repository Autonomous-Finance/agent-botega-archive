global PROCESS_WHITELIST: {string: boolean}

local directory = require('aoform.directory')
local agent_botega = directory['main-agent']
local agent_db = directory['main-agent-db']

PROCESS_WHITELIST = {
  [agent_botega] = true,
  [agent_db] = true
}
