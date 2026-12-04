local MiniUINewAccountModel = Class("MiniUINewAccountModel")

function MiniUINewAccountModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUINewAccountModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountModel:getIncomingParam()
  return self.data.incomingParam
end
