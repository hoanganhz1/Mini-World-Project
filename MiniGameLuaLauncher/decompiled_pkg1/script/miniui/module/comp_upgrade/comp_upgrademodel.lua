local Comp_upgradeModel = Class("Comp_upgradeModel", ClassList.UIBaseModel)

function Comp_upgradeModel:Create(param)
  return ClassList.Comp_upgradeModel.new(param)
end

function Comp_upgradeModel:Init(param)
  self.super:Init(param)
end
