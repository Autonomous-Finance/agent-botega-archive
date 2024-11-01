local function patchReply(msg: Message)
  if not msg.reply then
    msg.reply = function(replyMsg: {string: string}): Message
      replyMsg.Target = msg.Tags["Reply-To"] or (replyMsg.Target or msg.From)
      replyMsg["X-Reference"] = msg.Tags["X-Reference"] or msg.Tags.Reference or ""
      replyMsg["X-Origin"] = msg.Tags["X-Origin"] or ""
      return ao.send(replyMsg)
    end
  end
end
Handlers.prepend("_patch_reply", function(): string return "continue" end, patchReply)
