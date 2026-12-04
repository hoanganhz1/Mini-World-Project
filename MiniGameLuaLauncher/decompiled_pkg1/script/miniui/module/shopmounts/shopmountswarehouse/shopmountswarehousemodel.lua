local shopMountsWarehouseModel = Class("shopMountsWarehouseModel", ClassList.UIBaseModel)

function shopMountsWarehouseModel:Create(param)
  return ClassList.shopMountsWarehouseModel.new(param)
end

function shopMountsWarehouseModel:Init(param)
  self.super:Init(param)
end

function shopMountsWarehouseModel:SetMountsList()
  self.data.ItemDataList = {}
  local data = AccountManager:getAccountData():getRiderFragmentAll()
  local commonFragmentList = {}
  local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
  for key, value in pairs(data) do
    local accountItem = value
    local horseBaseId = self:getHorseBaseId(accountItem.itemId)
    local itemDef = ItemDefCsv:get(accountItem.itemId)
    local fragmentType = ShopMountsCtr and ShopMountsCtr.model:GetConvertItemInfo(accountItem.itemId, true) or 0
    if itemDef and 0 < accountItem.num then
      local node = {}
      node.accountItem = accountItem
      node.itemDef = itemDef
      node.fragmentType = fragmentType
      node.horseBaseId = horseBaseId
      if accountItem.itemId == 10031 or accountItem.itemId == 10032 then
        table.insert(commonFragmentList, node)
      else
        table.insert(self.data.ItemDataList, node)
      end
    end
  end
  for key, value in pairs(commonFragmentList) do
    table.insert(self.data.ItemDataList, key, value)
  end
end

function shopMountsWarehouseModel:GetMountsList(sortType)
  local listArr = {}
  if sortType == self.define.sortTypeTbl.general then
    for key, value in pairs(self.data.ItemDataList) do
      if value.fragmentType == self.define.horseType.general then
        table.insert(listArr, value)
      end
    end
  elseif sortType == self.define.sortTypeTbl.senior then
    for key, value in pairs(self.data.ItemDataList) do
      if value.fragmentType == self.define.horseType.senior then
        table.insert(listArr, value)
      end
    end
  elseif sortType == self.define.sortTypeTbl.number then
    listArr = copy_table(self.data.ItemDataList)
    table.sort(listArr, function(v1, v2)
      return v1.accountItem.num > v2.accountItem.num
    end)
  else
    listArr = self.data.ItemDataList
  end
  return listArr
end

function shopMountsWarehouseModel:getHorseBaseId(itemid)
  local num = DefMgr:getStoreHorseNum()
  local baseId = 0
  for i = 1, num do
    local storeHorseDef = DefMgr:getStoreHorseByIndex(i - 1)
    if storeHorseDef and storeHorseDef.UnlockItemID == itemid then
      baseId = storeHorseDef.BaseHorseID
      break
    end
  end
  return baseId
end

function shopMountsWarehouseModel:IsFullHorseFragment(horseId, itemId)
  local isUnlock = false
  local num = DefMgr:getStoreHorseNum()
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  local baseId = 0
  for i = 1, num do
    local storeHorseDef = DefMgr:getStoreHorseByIndex(i - 1)
    if storeHorseDef and storeHorseDef.UnlockItemID == itemId and storeHorseDef.FinalUnlockItem and 0 < storeHorseDef.FinalUnlockItem and level >= storeHorseDef.Level then
      isUnlock = true
      break
    end
  end
  return isUnlock
end

function shopMountsWarehouseModel:CanRevertFragment(accountItem)
  local canRevert = false
  local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
  if not ShopMountsCtr then
    return canRevert
  end
  local canConvert, itemDef = ShopMountsCtr.model:GetConvertItemInfo(accountItem.itemId)
  if canConvert then
    local cur = math.floor(accountItem.num / itemDef.ItemNum)
    if 0 < cur then
      canRevert = true
    end
  end
  return canRevert
end
