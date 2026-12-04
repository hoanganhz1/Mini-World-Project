local CustomModelModel = Class("CustomModelModel", ClassList.UIBaseModel)

function CustomModelModel:Create(param)
  return ClassList.CustomModelModel.new(param)
end

function CustomModelModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function CustomModelModel:InitData()
  self.customModelType = {tab = 1, noTab = 2}
  self.tabType = {
    weapon = 1,
    gun = 2,
    projectile = 3,
    bow = 4
  }
  self.tabListData = {
    [1] = {nameID = "3756", type = 1},
    [2] = {nameID = "4488", type = 2},
    [3] = {nameID = "8508", type = 3},
    [4] = {nameID = "4485", type = 4}
  }
  self.pluginListData = {}
  self.resBlockId = 11823
end

function CustomModelModel:ResetData()
  self.pluginListData = {}
end

function CustomModelModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function CustomModelModel:GetIncomingParam()
  return self.data.incomingParam
end

function CustomModelModel:GetPluginListData()
  self.pluginListData = nil
  self.pluginListData = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemdef = ItemDefCsv:get(itemId)
    if itemId == self.resBlockId and itemdef then
      table.insert(self.pluginListData, grid_index)
    end
  end
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemdef = ItemDefCsv:get(itemId)
    if itemId == self.resBlockId and itemdef then
      table.insert(self.pluginListData, grid_index)
    end
  end
  return self.pluginListData
end
