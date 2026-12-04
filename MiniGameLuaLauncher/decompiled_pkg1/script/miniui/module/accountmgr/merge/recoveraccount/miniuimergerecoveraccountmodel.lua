local MiniUIMergeRecoverAccountModel = Class("MiniUIMergeRecoverAccountModel")

function MiniUIMergeRecoverAccountModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIMergeRecoverAccountModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeRecoverAccountModel:getIncomingParam()
  return self.data.incomingParam
end
