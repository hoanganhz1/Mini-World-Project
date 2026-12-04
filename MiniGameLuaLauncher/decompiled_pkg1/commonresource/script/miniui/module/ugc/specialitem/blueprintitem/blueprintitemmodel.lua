local BlueprintItemModel = Class("BlueprintItemModel", ClassList.UIBaseModel)

function BlueprintItemModel:Create(param)
  return ClassList.BlueprintItemModel.new(param)
end

function BlueprintItemModel:Init(param)
  self.super:Init(param)
end
