local ResItemTipsModel = ClassEx("ResItemTipsModel", ClassList.UIBaseModel)

function ResItemTipsModel:Create(param)
  return ClassList.ResItemTipsModel.new(param)
end

function ResItemTipsModel:Init(param)
  self.super:Init(param)
  self:setIncomingParam(param)
end

function ResItemTipsModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function ResItemTipsModel:getIncomingParam()
  return self.data.incomingParam
end
