local VipContent2Model = Class("VipContent2Model", ClassList.UIBaseModel)

function VipContent2Model:Create(param)
  return ClassList.VipContent2Model.new(param)
end

function VipContent2Model:Init(param)
  self.super:Init(param)
  self.call = param.call
end

function VipContent2Model:RunCall(param)
  if self.call then
    self.call(param)
  end
end
