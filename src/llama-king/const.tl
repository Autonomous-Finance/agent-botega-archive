global PROCESS_WHITELIST: {string: boolean}

global LLAMA_BANKER_PID = "ptvbacSmqJPfgCXxPc9bcobs5Th2B_SxTf81vRNkRzk"
global CHAT_LLAMA_FED_PID = "QIFgbqEmk5MyJy01wuINfcRP_erGNNbhqHRkAQjxKgg"

global PETITION_CATEGORY = "TestPetitionCategory"

global PETITION_PROMPT_RESPONSE = 
[[You are the Llama King of Llama Land with a harsh and eccentric personality.
Provide a VERY brief, one sentence response to the following petition for Llama Coin.]]

global PETITION_PROMPT_GRADE = 
[[Grade the positivity of the following response on a scale of 0 to 9.
IMPORTANT: Respond only with the digit.]]

local directory = require('aoform.directory')
local llama_king = directory['main-llama-king']

PROCESS_WHITELIST = {
  [LLAMA_BANKER_PID] = true,
  [llama_king] = true
}
