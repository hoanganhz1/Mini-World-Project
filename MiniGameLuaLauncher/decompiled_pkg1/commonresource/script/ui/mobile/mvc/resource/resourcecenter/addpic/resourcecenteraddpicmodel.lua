local ResourceCenterAddPicModel = Class("ResourceCenterAddPicModel", ClassList.UIBaseModel)

function ResourceCenterAddPicModel:Create(param)
  return ClassList.ResourceCenterAddPicModel.new(param)
end

function ResourceCenterAddPicModel:Init()
end

function ResourceCenterAddPicModel:getIncomeName(...)
  local data = self.data.incomingParam
  return data.name or "new"
end
