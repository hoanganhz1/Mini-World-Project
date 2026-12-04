local MiniUINewAccountPWSucModel = Class("MiniUINewAccountPWSucModel")

function MiniUINewAccountPWSucModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUINewAccountPWSucModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountPWSucModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountPWSucModel:getPasswordType()
  return self.data.incomingParam.type
end
