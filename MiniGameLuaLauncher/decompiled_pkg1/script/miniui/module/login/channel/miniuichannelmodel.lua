local MiniUIChannelModel = Class("MiniUIChannelModel")

function MiniUIChannelModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIChannelModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIChannelModel:getIncomingParam()
  return self.data.incomingParam
end
