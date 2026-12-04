local MiniUIMergeEmailAthOfPwdModel = Class("MiniUIMergeEmailAthOfPwdModel")

function MiniUIMergeEmailAthOfPwdModel:init(param)
  self.data = {}
  self.data.email = ""
  self.data.verCode = ""
  self:setIncomingParam(param)
  if param then
    self.data.is_in_game = param.is_in_game or false
    self.data.safe_email_ath_type = param.safe_email_ath_type or -1
  end
end

function MiniUIMergeEmailAthOfPwdModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeEmailAthOfPwdModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMergeEmailAthOfPwdModel:setEmail(val)
  self.data.email = string_trim(val)
  DebugMergePrint("\232\174\190\231\189\174\229\175\134\231\160\129-\233\130\174\231\174\177 val=", val)
end

function MiniUIMergeEmailAthOfPwdModel:getEmail()
  return self.data.email
end

function MiniUIMergeEmailAthOfPwdModel:setVerCode(val)
  self.data.verCode = string_trim(val)
  DebugMergePrint("\232\174\190\231\189\174\229\175\134\231\160\129-\233\130\174\231\174\177\233\170\140\232\175\129\231\160\129 val=", val)
end

function MiniUIMergeEmailAthOfPwdModel:getVerCode()
  return self.data.verCode
end

function MiniUIMergeEmailAthOfPwdModel:isInGame()
  return self.data.is_in_game
end

function MiniUIMergeEmailAthOfPwdModel:getSafeEmailAthType()
  return self.data.safe_email_ath_type
end
