require('llama-king.const')
require('llama-king.types')

local function sendChatLlamaFed(content: string, recipient: string | nil)
    ao.send({
      Target = CHAT_LLAMA_FED_PID,
      Action = 'ChatMessage',
      ['Author-Name'] = 'Llama King',
      Recipient = recipient,
      Data = content,
    })
end

local function sendUniqueness(uniqueness: number, petition: Petition): string
  local message = "I think I've seen this exact petition before... please try to be more unique!"

  if uniqueness < 0.9 then
    message = "This is one of the most original petitions I've ever seen!"
  elseif uniqueness < 0.8 then
    message = "This is a very unique petition!"
  elseif uniqueness < 0.5 then
    message = "This petition is somewhat unique!"
  elseif uniqueness < 0.1 then
    message = "This petition is not very unique!"
  end
  
  sendChatLlamaFed(message, petition.OriginalSender)
end

local function sendResponse(response: string, petition: Petition)
  local message = "Dear " .. petition.OriginalSenderName or petition.OriginalSender .. ", I witness my response: " .. response
  .. "... now please wait for the banker to decide upon your payout."
  sendChatLlamaFed(message, petition.OriginalSender)
end

local function sendBadGrade(grade: number, petition: Petition)
  grade = nil -- unused
  local message = "Dear " .. petition.OriginalSenderName or petition.OriginalSender .. ", I'm sorry, but your petition was so exceptional it drove me insane."
  sendChatLlamaFed(message, petition.OriginalSender)
end

return {
  SendUniqueness = sendUniqueness,
  SendResponse = sendResponse,
  SendBadGrade = sendBadGrade,
}
