local MiniUIMergeResetPasswordModel = Class("MiniUIMergeResetPasswordModel")

function MiniUIMergeResetPasswordModel:init(param)
  self:clearData()
  if param then
    self.data.bind_email = param.cur_bind_email
    self.data.is_in_game = param.is_in_game or false
  end
  self:setIncomingParam(param)
end

function MiniUIMergeResetPasswordModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeResetPasswordModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMergeResetPasswordModel:setPassword(password)
  self.data.password = password
end

function MiniUIMergeResetPasswordModel:getPassword()
  return self.data.password
end

function MiniUIMergeResetPasswordModel:setConfirmPassword(password)
  self.data.confirm_password = password
end

function MiniUIMergeResetPasswordModel:getConfirmPassword()
  return self.data.confirm_password
end

function MiniUIMergeResetPasswordModel:getBindEmail()
  return self.data.bind_email
end

function MiniUIMergeResetPasswordModel:getIsInGame()
  return self.data.is_in_game
end

function MiniUIMergeResetPasswordModel:clearData()
  self.data = {}
  self.data.password = ""
  self.data.confirm_password = ""
  self.data.bind_email = ""
  self.data.is_in_game = false
end
