local SpecialItemModel = Class("SpecialItemModel", ClassList.UIBaseModel)

function SpecialItemModel:Create(param)
  return ClassList.SpecialItemModel.new(param)
end

function SpecialItemModel:Init(param)
  self.super:Init(param)
end
