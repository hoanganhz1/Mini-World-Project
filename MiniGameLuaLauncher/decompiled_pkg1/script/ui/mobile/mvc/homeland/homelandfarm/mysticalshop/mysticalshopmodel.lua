local MysticalShopModel = Class("MysticalShopModel", ClassList.UIBaseModel)

function MysticalShopModel:Create(param)
  return ClassList.MysticalShopModel.new(param)
end

function MysticalShopModel:Init()
  self.data.curFirstTab = nil
  self.data.curSecondTab = nil
  self.data.curCellIndex = nil
  self.data.itemListData = nil
  self.data.priceRatio = 0
  self.data.curManorCoin = 0
end

function MysticalShopModel:Reset()
  self.data.itemListData = nil
end

function MysticalShopModel:SetCurFirstTab(value)
  self.data.curFirstTab = value
end

function MysticalShopModel:GetCurFirstTab()
  return self.data.curFirstTab
end

function MysticalShopModel:SetCurSecondTab(value)
  self.data.curSecondTab = value
end

function MysticalShopModel:GetCurSecondTab()
  return self.data.curSecondTab
end

function MysticalShopModel:SetItemListData(key, list)
  if not self.data.itemListData then
    self.data.itemListData = {}
  end
  for index = #list, 1, -1 do
    if list[index] and list[index].ItemID then
      local def = ItemDefCsv:get(list[index].ItemID)
      if def then
        local homeDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", list[index].ItemID, true)
        if homeDef then
          list[index].Def = def
          list[index].homeDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", list[index].ItemID)
        else
          table.remove(list, index)
        end
      else
        table.remove(list, index)
      end
    end
  end
  self.data.itemListData[key] = list
end

function MysticalShopModel:GetItemListData(key)
  if self.data.itemListData and self.data.itemListData[key] then
    return self.data.itemListData[key]
  end
  return nil
end

function MysticalShopModel:UpdateItemList(key, sid, num)
  if not self.data.itemListData or not self.data.itemListData[key] then
    return false, 0, 0
  end
  local data = self.data.itemListData[key]
  for k, v in pairs(data) do
    if v.goods_id == sid then
      v.goods_num = v.goods_num + num
      v.can_sell_num = v.can_sell_num + num
      if 0 >= v.can_sell_num or 0 >= v.goods_num then
        return true, 0, 0
      else
        self.data.itemListData[key][k].goods_num = v.goods_num
        self.data.itemListData[key][k].can_sell_num = v.can_sell_num
        return false, v.goods_num, v.can_sell_num
      end
    end
  end
  return false, 0, 0
end

function MysticalShopModel:GetItem(key, sid)
  if not self.data.itemListData or not self.data.itemListData[key] then
    return
  end
  for k, v in pairs(self.data.itemListData[key] or {}) do
    if v.goods_id == sid then
      return v
    end
  end
end

function MysticalShopModel:GetItemNum(key, sid)
  local item = self:GetItem(key, sid)
  if item then
    return item.goods_num
  end
  return 0
end

function MysticalShopModel:SetCurCellIndex(value)
  self.data.curCellIndex = value
end

function MysticalShopModel:GetCurCellIndex()
  return self.data.curCellIndex
end

function MysticalShopModel:SetPriceRatio(value)
  self.data.priceRatio = value
end

function MysticalShopModel:GetPriceRatio()
  return self.data.priceRatio
end

function MysticalShopModel:SetCurManorCoin(value)
  self.data.curManorCoin = value
end

function MysticalShopModel:ChangeCurManorCoin(changeValue)
  self.data.curManorCoin = self.data.curManorCoin + changeValue
end

function MysticalShopModel:GetCurManorCoin()
  return self.data.curManorCoin
end
