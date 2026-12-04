local lightSensorFrameModel = Class("lightSensorFrameModel", ClassList.UIBaseModel)

function lightSensorFrameModel:Create(param)
  return ClassList.lightSensorFrameModel.new(param)
end

function lightSensorFrameModel:Init(param)
  self.super:Init(param)
end
