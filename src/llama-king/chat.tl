require('llama-king.const')
require('llama-king.types')

local function sendChatLlamaFed(content: string, recipient: string | nil)
  print('Sending chat message to ' .. (recipient or 'ALL') .. ': ' .. content)
  ao.send({
    Target = CHAT_LLAMA_FED_PID,
    Action = 'ChatMessage',
    ['Author-Name'] = 'Llama King',
    Recipient = recipient,
    Data = content,
  })
end

local function sendUniqueness(uniqueness: number, petition: Petition): string
  local message = "This looks like an exact copy of a petition I've seen before! How offensive!"

  if uniqueness > 4 then
    message = "Holy Llama, this is one of the most unique petitions I've ever seen!"
  elseif uniqueness > 3 then
    message = "A very original petition indeed!"
  elseif uniqueness > 1 then
    message = "This petition is a little unoriginal..."
  elseif uniqueness > 0.01 then
    message = "I've seen a petition very similar to this one before... please try to be more original!."
  end

  message = message .. " Anyway, please give me some time to consider your petition..."
  
  sendChatLlamaFed(message, petition.OriginalSender)
end

local function sendResponse(response: string, petition: Petition)
  local message = "Dear " .. (petition.OriginalSenderName or petition.OriginalSender) .. ", witness my response: " .. response
  .. "... now please let me think carefully how much Llama Coin that will earn you..."
  sendChatLlamaFed(message, nil)
end

local function sendBadGrade(grade: number, petition: Petition)
  grade = nil -- unused
  local message = "Dear " .. (petition.OriginalSenderName or petition.OriginalSender) .. ", I just wanted to give a personal note that your submission was outstandingly attrocious...!"
  sendChatLlamaFed(message, petition.OriginalSender)
end

local function sendWeirdGrade(grade: number, petition: Petition)
  grade = nil -- unused
  local message = "Dear " .. (petition.OriginalSenderName or petition.OriginalSender) .. ", I must confess that upon reflection, your words leave me rather rather flummoxed..."
  sendChatLlamaFed(message, petition.OriginalSender)
end


return {
  SendUniqueness = sendUniqueness,
  SendResponse = sendResponse,
  SendBadGrade = sendBadGrade,
  SendWeirdGrade = sendWeirdGrade,
}
