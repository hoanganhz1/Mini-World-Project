local ResItemTipsMobileModel = Class("ResItemTipsMobileModel", ClassList.UIBaseModel)

function ResItemTipsMobileModel:Create(param)
  return ClassList.ResItemTipsMobileModel.new(param)
end

function ResItemTipsMobileModel:Init(param)
  self.super:Init(param)
  self:setIncomingParam(param)
end

function ResItemTipsMobileModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function ResItemTipsMobileModel:getIncomingParam()
  return self.data.incomingParam
end
