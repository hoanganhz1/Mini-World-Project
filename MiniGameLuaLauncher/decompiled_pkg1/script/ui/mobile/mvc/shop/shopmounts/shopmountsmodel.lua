local ShopMountsModel = Class("ShopMountsModel", ClassList.UIBaseModel)

function ShopMountsModel:Create(param)
  return ClassList.ShopMountsModel.new(param)
end

function ShopMountsModel:Init()
  self.data.rideHorseIdList = {}
  self.data.curSelectRideIndex = 1
  self.data.isPreviw = false
  self.data.previewLevel = nil
  self.data.SetShareOnGetItem = {AlreadyHaveHorseNum = 0, AlreadyHaveRoleNum = 0}
  self.data.levelSelect = getkv("player_mounts_select") or {}
  self.data.rideHorseTagList = {}
end

function ShopMountsModel:SetRideHorseIdList(list)
  self.data.rideHorseIdList = {}
  self.data.rideHorseIdList = list
end

function ShopMountsModel:GetRideHorseIdList()
  return self.data.rideHorseIdList
end

function ShopMountsModel:GetRideHorseId(index)
  print("ShopMountsModel:GetTabRideHorseID:", index)
  return self.data.rideHorseIdList[index]
end

function ShopMountsModel:GetIndexByRideHorseId(id)
  for i, v in pairs(self.data.rideHorseIdList) do
    if v == id then
      return i
    end
  end
  return 1
end

function ShopMountsModel:GetCurSelectRideIndex()
  return self.data.curSelectRideIndex
end

function ShopMountsModel:SetCurSelectRideIndex(index)
  self.data.curSelectRideIndex = index
end

function ShopMountsModel:IsPreviw()
  return true
end

function ShopMountsModel:SetPreviw(isPreviw)
  self.data.isPreviw = isPreviw
end

function ShopMountsModel:SetPreviewLevel(previewLevel)
  self.data.previewLevel = previewLevel
end

function ShopMountsModel:GetPreviewLevel()
  return self.data.previewLevel
end

function ShopMountsModel:SetMountLevelUse(mountId, level)
  if self.data.levelSelect then
    self.data.levelSelect[mountId] = level
  end
end

function ShopMountsModel:GetMountLevelUseToggleId(mountId)
  return self.data.levelSelect[mountId]
end

function ShopMountsModel:Reset()
  setkv("player_mounts_select", self.data.levelSelect)
end

function ShopMountsModel:SetRideHorseTagList(list)
  self.data.rideHorseTagList = {}
  self.data.rideHorseTagList = list
end

function ShopMountsModel:GetRideHorseTagList()
  return self.data.rideHorseTagList
end

function ShopMountsModel:GetFullHorseFragmentType()
  local fragmentTypeList = {}
  local fullHorseIdList = {}
  local itemIdList = {}
  local HorseIdList = self:GetRideHorseIdList()
  for key, horseId in pairs(HorseIdList) do
    local mountsIdlist = self:GetCanConvertHorseId(horseId) or {}
    if next(mountsIdlist) ~= nil then
      for j, mountsId in pairs(mountsIdlist) do
        table.insert(fullHorseIdList, mountsId)
      end
    end
  end
  local generalSum = 0
  local seniorSum = 0
  for i, newHorseID in ipairs(fullHorseIdList) do
    local storeHorseDef = DefMgr:getStoreHorseByID(newHorseID)
    if storeHorseDef and storeHorseDef.UnlockItemID then
      local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(storeHorseDef.UnlockItemID)
      local canConvert, itemDef = self:GetConvertItemInfo(storeHorseDef.UnlockItemID)
      if canConvert then
        if itemDef.ItemType == 1 then
          generalSum = generalSum + hasNum
          local cur = math.floor(generalSum / itemDef.ItemNum)
          if 0 < cur then
            fragmentTypeList[itemDef.ItemType] = cur
          end
        elseif itemDef.ItemType == 2 then
          seniorSum = seniorSum + hasNum
          local cur = math.floor(seniorSum / itemDef.ItemNum)
          if 0 < cur then
            fragmentTypeList[itemDef.ItemType] = cur
          end
        end
      end
    end
  end
  return fragmentTypeList
end

function ShopMountsModel:GetConvertItemInfo(itemId, bGetType)
  local itemDef = {}
  local canConvert = false
  local FragmentType = 0
  local account = AccountManager.account
  local account_def = account.account_def
  local ItemConvertDef = account_def.ItemConvertDef
  local luaItemDef = ItemConvertDef and ItemConvertDef[itemId] or nil
  if luaItemDef then
    FragmentType = luaItemDef.ItemType
    canConvert = true
    itemDef.ItemNum = luaItemDef.ItemNum
    itemDef.ItemID = luaItemDef.ItemID
    itemDef.FragmentID = luaItemDef.FragmentID
    itemDef.FragmentNum = luaItemDef.FragmentNum
    itemDef.ItemType = luaItemDef.ItemType
  end
  if bGetType then
    if itemId == self.define.HorseFragmetType.general or itemId == self.define.HorseFragmetType.senior then
      return itemId == self.define.HorseFragmetType.general and 1 or 2
    else
      return FragmentType
    end
  else
    return canConvert, itemDef
  end
end

function ShopMountsModel:GetCanConvertHorseId(horseId)
  local t_mountsIdList = {}
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  if level ~= -1 then
    for index = 1, level do
      local horseDef = DefMgr:getStoreHorseByID(horseId + index)
      if horseDef and horseDef.FinalUnlockItem and horseDef.FinalUnlockItem > 0 then
        table.insert(t_mountsIdList, horseId + index)
      end
    end
  end
  return t_mountsIdList
end
