local ToolBoxFrameModel = Class("ToolBoxFrameModel", ClassList.UIBaseModel)

function ToolBoxFrameModel:Create(param)
  return ClassList.ToolBoxFrameModel.new(param)
end

function ToolBoxFrameModel:Init(param)
  self.super:Init(param)
end
