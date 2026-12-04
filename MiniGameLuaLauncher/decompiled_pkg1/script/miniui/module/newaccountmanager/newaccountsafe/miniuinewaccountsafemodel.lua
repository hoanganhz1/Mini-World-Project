local MiniUINewAccountSafeModel = Class("MiniUINewAccountSafeModel")

function MiniUINewAccountSafeModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUINewAccountSafeModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountSafeModel:getIncomingParam()
  return self.data.incomingParam
end
