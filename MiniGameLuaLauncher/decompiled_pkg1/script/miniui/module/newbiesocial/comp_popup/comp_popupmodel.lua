local Comp_PopupModel = Class("Comp_PopupModel", ClassList.UIBaseModel)

function Comp_PopupModel:Create(param)
  return ClassList.Comp_PopupModel.new(param)
end

function Comp_PopupModel:Init(param)
  self.super:Init(param)
end
