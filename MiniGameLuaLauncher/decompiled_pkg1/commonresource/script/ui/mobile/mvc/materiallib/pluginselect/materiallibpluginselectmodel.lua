local MaterialLibPluginSelectModel = Class("MaterialLibPluginSelectModel", ClassList.UIBaseModel)

function MaterialLibPluginSelectModel:Create(param)
  return ClassList.MaterialLibPluginSelectModel.new(param)
end

function MaterialLibPluginSelectModel:Init()
  self.data.list = {}
end

function MaterialLibPluginSelectModel:LoadDataList()
  local list = GetInst("ResourceDataManager"):GetPluginPackageListForShopItem() or {}
  self.data.list = list
end

function MaterialLibPluginSelectModel:GetDataList()
  return self.data.list
end

function MaterialLibPluginSelectModel:GetDataByIndex(index)
  return self.data.list[index]
end
