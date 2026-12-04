local MiniUITipsModel = Class("MiniUITipsModel")

function MiniUITipsModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUITipsModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUITipsModel:getIncomingParam()
  return self.data.incomingParam
end
