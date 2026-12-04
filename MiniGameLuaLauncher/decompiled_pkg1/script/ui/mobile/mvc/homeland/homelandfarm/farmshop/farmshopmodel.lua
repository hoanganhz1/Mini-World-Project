local FarmShopModel = Class("FarmShopModel", ClassList.UIBaseModel)

function FarmShopModel:Create(param)
  return ClassList.FarmShopModel.new(param)
end

function FarmShopModel:Init()
  self.data.curFirstTab = nil
  self.data.curSecondTab = nil
  self.data.curCellIndex = nil
  self.data.firstTabDataList = nil
  self.data.secondTabDataList = nil
  self.data.itemListData = nil
  self.data.specialGoods = nil
end

function FarmShopModel:Reset()
  self.data.itemListData = nil
  self.data.curFirstTab = nil
  self.data.curSecondTab = nil
  self.data.curCellIndex = nil
end

function FarmShopModel:SetCurFirstTab(value)
  self.data.curFirstTab = value
end

function FarmShopModel:GetCurFirstTab()
  return self.data.curFirstTab
end

function FarmShopModel:SetFirstTabDataList(data)
  self.data.firstTabDataList = data
end

function FarmShopModel:GetFirstTabDataList()
  return self.data.firstTabDataList
end

function FarmShopModel:GetFirstTabData(key)
  for _, v in ipairs(self.data.firstTabDataList) do
    if v.id == key then
      return v
    end
  end
  return nil
end

function FarmShopModel:SetCurSecondTab(value)
  self.data.curSecondTab = value
end

function FarmShopModel:GetCurSecondTab()
  return self.data.curSecondTab
end

function FarmShopModel:SetSecondTabDataList(key, data)
  if not self.data.secondTabDataList then
    self.data.secondTabDataList = {}
  end
  self.data.secondTabDataList[key] = data
end

function FarmShopModel:GetSecondTabDataList(key)
  return self.data.secondTabDataList[key]
end

function FarmShopModel:GetSpecialGoodsList()
  return self.data.specialGoods
end

function FarmShopModel:SetItemListData(key, list)
  self.data.itemListData = {}
  self.data.specialGoods = {}
  local temple = {}
  local templeList = {}
  for index = #list, 1, -1 do
    if list[index] and list[index].ItemID then
      local def = ItemDefCsv:get(list[index].ItemID)
      if def then
        local homeDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", list[index].ItemID, true)
        if homeDef then
          list[index].Def = def
          list[index].homeDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", list[index].ItemID)
          if list[index].up_price then
            table.insert(self.data.specialGoods, list[index])
          else
            table.insert(templeList, list[index])
          end
        else
          table.remove(list, index)
        end
      else
        table.remove(list, index)
      end
    end
  end
  
  local function comp(a, b)
    if a.ItemID == b.ItemID then
      return a.homeDef.Quality > b.homeDef.Quality
    else
      return a.ItemID > b.ItemID
    end
  end
  
  table.sort(self.data.specialGoods, comp)
  for key, value in ipairs(self.data.specialGoods) do
    if value.up_price and value.up_price_limit_num ~= 0 or value.goods_num and value.goods_num ~= 0 then
      table.insert(temple, value)
    end
  end
  table.sort(templeList, comp)
  for key, value in ipairs(templeList) do
    table.insert(temple, value)
  end
  if self.data.curFirstTab == self.define.firstTab.buyTab then
    if list and next(list) then
      local function cmp(a, b)
        local aHomeItemDef = a.homeDef or GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", a.ItemID)
        
        local bHomeItemDef = b.homeDef or GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", b.ItemID)
        if aHomeItemDef and bHomeItemDef then
          if aHomeItemDef.HomeLv == bHomeItemDef.HomeLv then
            return a.CostNum < b.CostNum
          else
            return aHomeItemDef.HomeLv < bHomeItemDef.HomeLv
          end
        else
          return false
        end
      end
      
      table.sort(list, cmp)
    end
    temple = list
  end
  self.data.itemListData[key] = temple
end

function FarmShopModel:GetItemListData(key)
  if self.data.itemListData and self.data.itemListData[key] then
    return self.data.itemListData[key]
  end
  return nil
end

function FarmShopModel:UpdateItemList(uin, key, itemid, num)
  if not self.data.itemListData or not self.data.itemListData[key] then
    return false, 0
  end
  local data = self.data.itemListData[key]
  for k, v in pairs(data) do
    if uin == GetMyUin() then
      if v.ItemID == itemid then
        v.goods_num = v.goods_num + num
        if v.up_price and v.up_price_limit_num ~= 0 then
          v.up_price_limit_num = v.up_price_limit_num + num
          if 0 > v.up_price_limit_num then
            v.up_price_limit_num = 0
          end
        end
        if 0 >= v.goods_num then
          if v.up_price and v.up_price_limit_num ~= 0 then
            return false, 0
          else
            table.remove(self.data.itemListData[key], k)
            return true, 0
          end
        else
          self.data.itemListData[key][k].goods_num = v.goods_num
          return false, v.goods_num
        end
      end
    elseif v.ItemID == itemid then
      if v.up_price and v.up_price_limit_num ~= 0 then
        v.up_price_limit_num = v.up_price_limit_num + num
        if 0 > v.up_price_limit_num then
          v.up_price_limit_num = 0
        end
      end
      if v.up_price_limit_num == 0 then
        return true, v.goods_num
      else
        return false, v.goods_num
      end
    end
  end
  return false, 0
end

function FarmShopModel:SetCurCellIndex(value)
  self.data.curCellIndex = value
end

function FarmShopModel:GetCurCellIndex()
  return self.data.curCellIndex
end
