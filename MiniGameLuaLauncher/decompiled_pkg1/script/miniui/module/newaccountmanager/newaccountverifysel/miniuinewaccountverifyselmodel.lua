local MiniUINewAccountVerifySelModel = Class("MiniUINewAccountVerifySelModel")

function MiniUINewAccountVerifySelModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUINewAccountVerifySelModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountVerifySelModel:getIncomingParam()
  return self.data.incomingParam
end
