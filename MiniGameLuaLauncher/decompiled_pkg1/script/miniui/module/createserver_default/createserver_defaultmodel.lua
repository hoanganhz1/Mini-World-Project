local CreateServer_DefaultModel = Class("CreateServer_DefaultModel", ClassList.UIBaseModel)

function CreateServer_DefaultModel:Create(param)
  return ClassList.CreateServer_DefaultModel.new(param)
end

function CreateServer_DefaultModel:Init(param)
  self.super:Init(param)
end
