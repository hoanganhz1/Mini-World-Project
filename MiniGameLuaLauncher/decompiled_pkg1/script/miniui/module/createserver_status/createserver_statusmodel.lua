local CreateServer_StatusModel = Class("CreateServer_StatusModel", ClassList.UIBaseModel)

function CreateServer_StatusModel:Create(param)
  return ClassList.CreateServer_StatusModel.new(param)
end

function CreateServer_StatusModel:Init(param)
  self.super:Init(param)
end
