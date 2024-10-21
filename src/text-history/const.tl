global PROCESS_WHITELIST: {string: boolean}

PROCESS_WHITELIST = {
  [require('aoform.directory')['llama-king']] = true
}