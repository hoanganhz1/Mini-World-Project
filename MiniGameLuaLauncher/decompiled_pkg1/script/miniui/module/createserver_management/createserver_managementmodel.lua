local CreateServer_ManagementModel = Class("CreateServer_ManagementModel", ClassList.UIBaseModel)

function CreateServer_ManagementModel:Create(param)
  return ClassList.CreateServer_ManagementModel.new(param)
end

function CreateServer_ManagementModel:Init(param)
  self.super:Init(param)
end
