local MiniUIMobileModel = Class("MiniUIMobileModel")

function MiniUIMobileModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
  self.data.curIsLoginType = true
  self.data.agreeRegistFlag = false
end

function MiniUIMobileModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMobileModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMobileModel:SetCurIsLoginType(bSure)
  self.data.curIsLoginType = bSure
end

function MiniUIMobileModel:GetCurIsLoginType()
  return self.data.curIsLoginType
end

function MiniUIMobileModel:SetAgreeRegistFlag(bSure)
  self.data.agreeRegistFlag = bSure
end

function MiniUIMobileModel:GetAgreeRegistFlag()
  return self.data.agreeRegistFlag
end
