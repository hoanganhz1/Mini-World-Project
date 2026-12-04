local MiniUIMergeEmailBindingModel = Class("MiniUIMergeEmailBindingModel")

function MiniUIMergeEmailBindingModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
  self.data.is_goto_bind = true
  self.data.email = ""
  self.data.verCode = ""
  if param then
    self.data.is_goto_bind = param.is_goto_bind and true or false
    if param.cur_bind_email and "" ~= param.cur_bind_email then
      self.data.email = param.cur_bind_email
    end
  end
end

function MiniUIMergeEmailBindingModel:IsGotoBind()
  return self.data.is_goto_bind
end

function MiniUIMergeEmailBindingModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeEmailBindingModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMergeEmailBindingModel:setEmail(email)
  self.data.email = string_trim(email)
  g_ASLog("hanwo>>\232\174\190\231\189\174\230\173\163\231\161\174\233\130\174\231\174\177 email=", email)
end

function MiniUIMergeEmailBindingModel:getEmail()
  g_ASLog("hanwo>>\232\142\183\229\143\150\233\130\174\231\174\177 email=", self.data.email)
  return self.data.email
end

function MiniUIMergeEmailBindingModel:setVerCode(number)
  self.data.verCode = string_trim(number)
  g_ASLog("hanwo>>\232\174\190\231\189\174\230\173\163\231\161\174\233\170\140\232\175\129\231\160\129 number=", number)
end

function MiniUIMergeEmailBindingModel:getVerCode()
  g_ASLog("hanwo>>\232\142\183\229\143\150\233\170\140\232\175\129\231\160\129 number=", self.data.verCode)
  return self.data.verCode
end
