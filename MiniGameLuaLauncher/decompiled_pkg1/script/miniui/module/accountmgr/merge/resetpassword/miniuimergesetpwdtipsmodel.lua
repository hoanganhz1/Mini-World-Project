local MiniUIMergeSetPwdTipsModel = Class("MiniUIMergeSetPwdTipsModel")

function MiniUIMergeSetPwdTipsModel:init(param)
  self.data = {}
  self.data.password = ""
  self.data.confirm_password = ""
  self:setIncomingParam(param)
  if param then
    self.data.password = param.password
  end
end

function MiniUIMergeSetPwdTipsModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeSetPwdTipsModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMergeSetPwdTipsModel:getPassword()
  return self.data.password
end

function MiniUIMergeSetPwdTipsModel:clearData()
end
