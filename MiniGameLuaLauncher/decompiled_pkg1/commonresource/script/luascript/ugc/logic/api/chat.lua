if not class then
  return
end
return class.define("ApiChat", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  sendChat = function(self, content, targetuin)
    targetuin = targetuin or 0
    return self.Mini.chat.sendChat(content, 0, targetuin)
  end,
  sendSystemMsg = function(self, content, targetuin)
    targetuin = targetuin or 0
    return self.Mini.chat.sendChat(content, 1, targetuin)
  end
}, class.Base)
