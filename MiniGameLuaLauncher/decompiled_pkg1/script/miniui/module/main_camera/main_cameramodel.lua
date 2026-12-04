local main_cameraModel = Class("main_cameraModel", ClassList.UIBaseModel)

function main_cameraModel:Create(param)
  return ClassList.main_cameraModel.new(param)
end

function main_cameraModel:Init(param)
  self.super:Init(param)
end

return main_cameraModel
