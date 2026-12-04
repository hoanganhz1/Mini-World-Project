local DeveloperStoreItemSetModel = Class("DeveloperStoreItemSetModel", ClassList.UIBaseModel)

function DeveloperStoreItemSetModel:Create(param)
  return ClassList.DeveloperStoreItemSetModel.new(param)
end

function DeveloperStoreItemSetModel:Init(param)
  self.super:Init(param)
end

return DeveloperStoreItemSetModel
