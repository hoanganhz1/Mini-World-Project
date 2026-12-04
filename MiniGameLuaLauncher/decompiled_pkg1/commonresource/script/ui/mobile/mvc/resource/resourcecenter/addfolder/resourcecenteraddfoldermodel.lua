local ResourceCenterAddFolderModel = Class("ResourceCenterAddFolderModel", ClassList.UIBaseModel)

function ResourceCenterAddFolderModel:Create(param)
  return ClassList.ResourceCenterAddFolderModel.new(param)
end

function ResourceCenterAddFolderModel:Init()
end

function ResourceCenterAddFolderModel:getIncomeName(...)
  local data = self.data.incomingParam
  return data.name or "new"
end
