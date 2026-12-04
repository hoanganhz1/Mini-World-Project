local RoleFrameModel = Class("RoleFrameModel", ClassList.UIBaseModel)

function RoleFrameModel:Create(param)
  return ClassList.RoleFrameModel.new(param)
end

function RoleFrameModel:Init(param)
  self.super:Init(param)
end

function RoleFrameModel:InitData()
  self.curCategoryType = 1
  self.curBaseAttrGroupIndex = 0
  self.curBaseAttrItemIndex = 0
  self.backpackGridIndex = {}
  self:UpdateBackpackGridIndex()
end

function RoleFrameModel:SetCurCategorytype(categoryType)
  self.curCategoryType = categoryType
end

function RoleFrameModel:GetCurCategoryType()
  return self.curCategoryType
end

function RoleFrameModel:SetCurBaseAttrGroupIndex(idx)
  self.curBaseAttrGroupIndex = idx
end

function RoleFrameModel:GetCurBaseAttrGroupIndex()
  return self.curBaseAttrGroupIndex
end

function RoleFrameModel:SetCurBaseAttrItemIndex(idx)
  self.curBaseAttrItemIndex = idx
end

function RoleFrameModel:GetCurBaseAttrItemIndex()
  return self.curBaseAttrItemIndex
end

function RoleFrameModel:UpdateBackpackGridIndex()
  local showIdxTab = {}
  if self.curCategoryType == 1 then
    for i = 1, self.define.BackpackGridMaxNum do
      local grid_index = i + BACKPACK_START_INDEX - 1
      table.insert(showIdxTab, grid_index)
    end
  else
    local realCurType = self.curCategoryType - 1
    for i = 1, self.define.BackpackGridMaxNum do
      local grid_index = i + BACKPACK_START_INDEX - 1
      local itemId = ClientBackpack:getGridItem(grid_index)
      local itemDef = ItemDefCsv:get(itemId)
      if itemId ~= 0 and itemDef ~= nil and (realCurType == 0 or itemDef.FilterType == realCurType) then
        table.insert(showIdxTab, grid_index)
      end
    end
  end
  self.backpackGridIndex = showIdxTab
end

function RoleFrameModel:GetBackpackGridIndex(idx)
  return self.backpackGridIndex[idx + 1]
end

return RoleFrameModel
