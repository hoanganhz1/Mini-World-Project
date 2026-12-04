local MiniUIConfirmModel = Class("MiniUIConfirmModel")

function MiniUIConfirmModel:init(param)
  self.data = {}
  self.data.viewType = 0
  self:setIncomingParam(param)
end

function MiniUIConfirmModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIConfirmModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIConfirmModel:getUIType()
  return self.data.incomingParam.showType
end

function MiniUIConfirmModel:getviewType()
  return self.data.viewType
end

function MiniUIConfirmModel:setviewType(viewType)
  self.data.viewType = viewType
end
