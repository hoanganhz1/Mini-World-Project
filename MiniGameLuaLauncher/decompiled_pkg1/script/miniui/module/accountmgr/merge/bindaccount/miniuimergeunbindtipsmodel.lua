local MiniUIMergeUnbindTipsModel = Class("MiniUIMergeUnbindTipsModel")

function MiniUIMergeUnbindTipsModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIMergeUnbindTipsModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeUnbindTipsModel:getIncomingParam()
  return self.data.incomingParam
end
