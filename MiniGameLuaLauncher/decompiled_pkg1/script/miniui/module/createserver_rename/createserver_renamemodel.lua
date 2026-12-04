local CreateServer_RenameModel = Class("CreateServer_RenameModel", ClassList.UIBaseModel)

function CreateServer_RenameModel:Create(param)
  return ClassList.CreateServer_RenameModel.new(param)
end

function CreateServer_RenameModel:Init(param)
  self.super:Init(param)
end
