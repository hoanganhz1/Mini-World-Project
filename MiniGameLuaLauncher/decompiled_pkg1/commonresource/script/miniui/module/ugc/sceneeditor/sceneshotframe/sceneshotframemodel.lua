local SceneShotFrameModel = Class("SceneShotFrameModel", ClassList.UIBaseModel)

function SceneShotFrameModel:Create(param)
  return ClassList.SceneShotFrameModel.new(param)
end

function SceneShotFrameModel:Init(param)
  self.super:Init(param)
end
