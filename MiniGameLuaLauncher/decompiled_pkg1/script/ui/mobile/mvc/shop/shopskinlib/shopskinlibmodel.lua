local ShopSkinLibModel = Class("ShopSkinLibModel", ClassList.UIBaseModel)

function ShopSkinLibModel:Create(param)
  return ClassList.ShopSkinLibModel.new(param)
end

function ShopSkinLibModel:Init()
  self.data.tabOpenList = {}
  self.data.curTabType = self.define.tabType.skinLib
  self.data.isShowAll = true
  self.data.skinListData = {}
  self.data.listType = nil
  self.data.curCellIndex = 0
  self.data.curItemIndex = 0
  self.data.isDirtyData = false
end

function ShopSkinLibModel:OrganizeSkinListData()
  local listTypeDef = self.define.skinListView.listType
  self.data.isDirtyData = false
  self.data.skinListData = {}
  self.data.skinListData[listTypeDef.all] = {}
  self.data.skinListData[listTypeDef.unOwned] = {}
  self.data.skinListData[listTypeDef.owned] = {}
  
  local function isPass(listType, skinDef)
    local flag = false
    if listType == listTypeDef.all then
      if skinDef.ShowType then
        if skinDef.ShowType == 0 then
          flag = true
        end
      else
        flag = true
      end
    elseif listType == listTypeDef.unOwned then
      local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
      if skinTime == 0 then
        if skinDef.ShowType then
          if skinDef.ShowType == 0 then
            flag = true
          end
        else
          flag = true
        end
      end
    elseif listType == listTypeDef.owned then
      local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
      if skinTime ~= 0 then
        if skinDef.ShowType then
          if skinDef.ShowType == 0 then
            flag = true
          end
        else
          flag = true
        end
      end
    end
    return flag
  end
  
  local function add(listType, skinDef, curIndex, maxIndex)
    local isFull = false
    if isPass(listType, skinDef) then
      if #self.aRowSkinDefs < self.define.skinListView.cellCountOfRow then
        table.insert(self.aRowSkinDefs, skinDef)
      elseif #self.aRowSkinDefs == self.define.skinListView.cellCountOfRow then
        table.insert(self.data.skinListData[listType], self.aRowSkinDefs)
        self.aRowSkinDefs = {}
        table.insert(self.aRowSkinDefs, skinDef)
      end
    end
    if curIndex == maxIndex and #self.aRowSkinDefs > 0 then
      table.insert(self.data.skinListData[listType], self.aRowSkinDefs)
      self.aRowSkinDefs = {}
    end
  end
  
  local function organize(listType)
    if listType ~= listTypeDef.owned then
      local skinTags = GetInst("ShopConfig"):GetCfgByKey("skinTags")
      for i = 1, #skinTags do
        local aSkinTag = skinTags[i]
        local addCount = 0
        local curCount = 0
        for j = 1, #aSkinTag.id do
          local skinDef = GetInst("ShopDataManager"):GetSkinDefById(aSkinTag.id[j])
          if skinDef then
            addCount = addCount + 1
          end
        end
        if 0 < addCount then
          table.insert(self.data.skinListData[listType], aSkinTag.title)
        end
        self.aRowSkinDefs = {}
        for j = 1, #aSkinTag.id do
          local skinDef = GetInst("ShopDataManager"):GetSkinDefById(aSkinTag.id[j])
          if skinDef then
            curCount = curCount + 1
            add(listType, skinDef, curCount, addCount)
          end
        end
      end
    else
      self.aRowSkinDefs = {}
      local skinDefs = GetInst("ShopDataManager"):GetSkinDefs()
      for i = 1, #skinDefs do
        local skinDef = skinDefs[i]
        add(listType, skinDef, i, #skinDefs)
      end
    end
  end
  
  organize(listTypeDef.all)
  organize(listTypeDef.unOwned)
  organize(listTypeDef.owned)
end

function ShopSkinLibModel:GetSeriesTitleBySkinID(skinID)
  local skinTags = GetInst("ShopConfig"):GetCfgByKey("skinTags")
  for i = 1, #skinTags do
    local aSkinTag = skinTags[i]
    for j = 1, #aSkinTag.id do
      if aSkinTag.id[j] == skinID then
        return aSkinTag.title
      end
    end
  end
  return false
end

function ShopSkinLibModel:SetCurSkinIndex(cellIndex, itemIndex)
  self.data.curCellIndex = cellIndex
  self.data.curItemIndex = itemIndex
end

function ShopSkinLibModel:GetCurSkinIndex()
  return self.data.curCellIndex, self.data.curItemIndex
end

function ShopSkinLibModel:SetListType(listType)
  self.data.listType = listType
end

function ShopSkinLibModel:GetListType()
  return self.data.listType
end

function ShopSkinLibModel:GetSkinListData(listType)
  return self.data.skinListData[listType]
end

function ShopSkinLibModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function ShopSkinLibModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function ShopSkinLibModel:GetTabOpenList()
  return self.data.tabOpenList
end

function ShopSkinLibModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function ShopSkinLibModel:GetCurTabType()
  return self.data.curTabType
end

function ShopSkinLibModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function ShopSkinLibModel:SetIsShowAll(isShowAll)
  self.data.isShowAll = isShowAll
end

function ShopSkinLibModel:GetIsShowAll()
  return self.data.isShowAll
end

function ShopSkinLibModel:GetMiniPoint()
  local miniPoint = AccountManager:getAccountData():getADPoint()
  if miniPoint and 0 < miniPoint then
    return miniPoint
  end
  return 0
end

function ShopSkinLibModel:SetDataDirty(isDirty)
  if not self.data then
    return
  end
  self.data.isDirtyData = isDirty
end

function ShopSkinLibModel:CheckIsDataDirty()
  if not self.data then
    return false
  end
  return self.data.isDirtyData
end
