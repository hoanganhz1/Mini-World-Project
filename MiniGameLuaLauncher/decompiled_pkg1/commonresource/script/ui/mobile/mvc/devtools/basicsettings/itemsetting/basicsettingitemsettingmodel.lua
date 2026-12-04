local BasicSettingItemSettingModel = Class("BasicSettingItemSettingModel", ClassList.UIBaseModel)

function BasicSettingItemSettingModel:Create(param)
  return ClassList.BasicSettingItemSettingModel.new(param)
end

function BasicSettingItemSettingModel:Init()
  self.data.itemType = 0
  self.data.tabIndex = 1
  self.data.itemDef = {}
  self.data.subTypeDef = {}
  self.data.backpackList = {}
  self.data.shortBarList = {}
end

function BasicSettingItemSettingModel:GetItemType()
  return self.data.itemType
end

function BasicSettingItemSettingModel:SetItemType(Type)
  self.data.itemType = Type
end

function BasicSettingItemSettingModel:GetTabIndex()
  return self.data.tabIndex
end

function BasicSettingItemSettingModel:SetTabIndex(index)
  self.data.tabIndex = index
end

function BasicSettingItemSettingModel:GetShortBarList()
  return self.data.shortBarList
end

function BasicSettingItemSettingModel:SetShortBarList(list)
  self.data.shortBarList = list
end

function BasicSettingItemSettingModel:GetBackpackList()
  return self.data.backpackList
end

function BasicSettingItemSettingModel:SetBackpackList(list)
  self.data.backpackList = list
end
