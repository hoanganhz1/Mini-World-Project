local VipContentModel = Class("VipContentModel", ClassList.UIBaseModel)

function VipContentModel:Create(param)
  return ClassList.VipContentModel.new(param)
end

function VipContentModel:Init(param)
  self.super:Init(param)
  self.call = param.call
end

function VipContentModel:RunCall(param)
  if self.call then
    self.call(param)
  end
end
