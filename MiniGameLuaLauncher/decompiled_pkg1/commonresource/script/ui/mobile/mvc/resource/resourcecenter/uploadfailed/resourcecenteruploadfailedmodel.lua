local ResourceCenterUploadFailedModel = Class("ResourceCenterUploadFailedModel", ClassList.UIBaseModel)

function ResourceCenterUploadFailedModel:Create(param)
  return ClassList.ResourceCenterUploadFailedModel.new(param)
end

function ResourceCenterUploadFailedModel:Init()
end

function ResourceCenterUploadFailedModel:getIncomeName(...)
  local data = self.data.incomingParam
  return data.name or "new"
end
