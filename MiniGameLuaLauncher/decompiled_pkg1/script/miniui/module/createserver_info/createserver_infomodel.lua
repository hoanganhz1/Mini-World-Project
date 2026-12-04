local CreateServer_InfoModel = Class("CreateServer_InfoModel", ClassList.UIBaseModel)

function CreateServer_InfoModel:Create(param)
  return ClassList.CreateServer_InfoModel.new(param)
end

function CreateServer_InfoModel:Init(param)
  self.super:Init(param)
end
