local InspectorMainModel = Class("InspectorMainModel", ClassList.UIBaseModel)

function InspectorMainModel:Create(param)
  return ClassList.InspectorMainModel.new(param)
end

function InspectorMainModel:Init(param)
  self.super:Init(param)
end
