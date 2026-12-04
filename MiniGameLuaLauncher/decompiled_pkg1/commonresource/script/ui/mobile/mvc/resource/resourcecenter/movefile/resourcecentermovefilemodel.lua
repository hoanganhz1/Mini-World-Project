local ResourceCenterMoveFileModel = Class("ResourceCenterMoveFileModel", ClassList.UIBaseModel)

function ResourceCenterMoveFileModel:Create(param)
  return ClassList.ResourceCenterMoveFileModel.new(param)
end

function ResourceCenterMoveFileModel:Init()
end

function ResourceCenterMoveFileModel:ReloadResources(...)
  self.define.current_show_resources = self.data.incomingParam.resourceData
end
