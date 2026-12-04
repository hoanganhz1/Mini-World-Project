local plotFrameModel = Class("plotFrameModel", ClassList.UIBaseModel)

function plotFrameModel:Create(param)
  return ClassList.plotFrameModel.new(param)
end

function plotFrameModel:Init(param)
  self.super:Init(param)
end
