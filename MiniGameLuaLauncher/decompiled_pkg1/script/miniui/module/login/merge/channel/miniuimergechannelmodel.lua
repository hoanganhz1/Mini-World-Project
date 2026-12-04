local MiniUIMergeChannelModel = Class("MiniUIMergeChannelModel")

function MiniUIMergeChannelModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIMergeChannelModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeChannelModel:getIncomingParam()
  return self.data.incomingParam
end
