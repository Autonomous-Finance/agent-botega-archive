require('llama-king.const')
local parse = require('llama-king.parse')
local pu = require('llama-king.petition-uniqueness')
local pr = require('llama-king.petition-response')
local pg = require('llama-king.petition-grade')
local chat = require('llama-king.chat')

local function info(msg: Message): any
  msg.reply({
    Protocol = "Llama-King",
  })
end

local function petition(msg: Message): any
  if not PROCESS_WHITELIST[msg.From] then
    print("Unauthorized petition from " .. msg.From)
    return
  end

  local isValid, petitionOrErrorMessage = parse.ValidatePetition(msg)
  if not isValid then
    print("Petition validation failed: " .. petitionOrErrorMessage as string)
    return
  end
  local validPetition = petitionOrErrorMessage as Petition

  -- Uniqueness 0-5
  local uniqueness = pu.RecordAndScorePetition(validPetition.Content)
  chat.SendUniqueness(uniqueness, validPetition)

  -- Response
  local response = pr.RespondToPetition(validPetition.Content)

  local grade: number = 1
  if not response or response:len() <= 3 then
    chat.SendBadResponse(validPetition)
  else
    chat.SendResponse(response, validPetition)

    -- Grade
    local isGradeSuccess, maybeGrade = pg.GradeResponse(response)
    if not isGradeSuccess then
      chat.SendWeirdGrade(maybeGrade, validPetition)
      grade = maybeGrade or 1
    else
      grade = maybeGrade
    end
  end

  print("Unique: " .. uniqueness .. ", Grade: " .. grade)
  
  ao.send({
    Target = LLAMA_BANKER_PID,
    Action = 'Grade-Petition',
    Grade = tostring(grade),
    Uniqueness = tostring(uniqueness),
    ['Original-Message'] = validPetition.OriginalMessageId,
    ['Original-Sender'] = validPetition.OriginalSender,
    ['Original-Sender-Name'] = validPetition.OriginalSenderName,
  })
end

return {
  Info = info,
  Petition = petition,
}