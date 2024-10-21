require('llama-king.types')

local function validateArweaveId(address: string): boolean
  if not address or type(address) ~= 'string' then
		return false
	end
	return string.match(address, "^[%w%-_]+$") ~= nil and #address == 43
end

local function ValidatePetition(msg: Message): (boolean, Petition | string)
	local originalMessageId = msg.Tags['Original-Message-Id']
	if not originalMessageId then
		return false, "Original message id is required"
	end
	if not validateArweaveId(originalMessageId) then
		return false, "Invalid original message id"
	end

	local originalSender = msg.Tags['Original-Sender']
	if not originalSender then
		return false, "Original sender is required"
	end
	if not validateArweaveId(originalSender) then
		return false, "Invalid original sender"
	end

	local originalSenderName = msg.Tags['Original-Sender-Name']
	if not originalSenderName then
		return false, "Original sender name is required"
	end

	local timestamp = msg.Timestamp

	local content = msg.Data
	if not content then
		return false, "Content is required"
	end

	return true, {
		OriginalMessageId = originalMessageId,
		OriginalSender = originalSender,
		OriginalSenderName = originalSenderName,
		Timestamp = timestamp,
		Content = content
	}
end

return {
  ValidateArweaveId = validateArweaveId,
	ValidatePetition = ValidatePetition,
}