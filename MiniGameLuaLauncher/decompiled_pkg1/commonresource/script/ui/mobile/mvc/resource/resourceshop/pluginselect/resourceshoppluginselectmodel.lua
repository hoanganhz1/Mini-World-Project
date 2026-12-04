local ResourceShopPluginSelectModel = Class("ResourceShopPluginSelectModel", ClassList.UIBaseModel)

function ResourceShopPluginSelectModel:Create(param)
  return ClassList.ResourceShopPluginSelectModel.new(param)
end

function ResourceShopPluginSelectModel:Init()
  self.data.list = {}
end

function ResourceShopPluginSelectModel:LoadDataList()
  local list = GetInst("ResourceDataManager"):GetPluginPackageListForShopItem() or {}
  self.data.list = list
end

function ResourceShopPluginSelectModel:GetDataList()
  return self.data.list
end

function ResourceShopPluginSelectModel:GetDataByIndex(index)
  return self.data.list[index]
end
