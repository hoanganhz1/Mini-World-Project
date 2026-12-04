local MiniUINewAccountTipsModel = Class("MiniUINewAccountTipsModel")

function MiniUINewAccountTipsModel:init(param, define)
  self.define = define
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUINewAccountTipsModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountTipsModel:getIncomingParam()
  return self.data.incomingParam
end
