local ToolsBarModel = Class("ToolsBarModel", ClassList.UIBaseModel)

function ToolsBarModel:Create(param)
  return ClassList.ToolsBarModel.new(param)
end

function ToolsBarModel:Init(param)
  self.super:Init(param)
end
