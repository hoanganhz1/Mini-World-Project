if not class then
  return
end
return class.define("Chat", {
  sendChat = function(self, content, itype, targetuin)
    if type(content) ~= "string" or content == "" then
      return ErrorCode.FAILED
    end
    content = ReplaceFilterString(content)
    itype = itype or 0
    targetuin = targetuin or 0
    if type(targetuin) ~= "number" then
      return ErrorCode.FAILED
    end
    if ClientCurGame and ClientCurGame.sendChat then
      ClientCurGame:sendChat(content, itype, targetuin)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
