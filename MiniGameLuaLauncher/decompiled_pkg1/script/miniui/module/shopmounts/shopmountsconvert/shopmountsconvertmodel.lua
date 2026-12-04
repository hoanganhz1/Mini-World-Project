local shopMountsConvertModel = Class("shopMountsConvertModel", ClassList.UIBaseModel)

function shopMountsConvertModel:Create(param)
  return ClassList.shopMountsConvertModel.new(param)
end

function shopMountsConvertModel:Init(param)
  self.super:Init(param)
end

function shopMountsConvertModel:SetRideHorseIdList(list)
  self.data.rideHorseIdList = {}
  self.data.rideHorseIdList = list
end

function shopMountsConvertModel:GetRideHorseIdList()
  return self.data.rideHorseIdList
end

function shopMountsConvertModel:SetAllFullhorseId()
  local fullHorseIdList = {}
  local itemIdList = {}
  self.data.middleFragmentList = {}
  self.data.highFragmentList = {}
  local HorseIdList = self:GetRideHorseIdList()
  local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
  for key, horseId in pairs(HorseIdList) do
    local mountsIdlist = ShopMountsCtr and ShopMountsCtr.model:GetCanConvertHorseId(horseId) or {}
    if next(mountsIdlist) ~= nil then
      for j, mountsId in pairs(mountsIdlist) do
        table.insert(fullHorseIdList, mountsId)
      end
    end
  end
  for i, newHorseID in ipairs(fullHorseIdList) do
    local storeHorseDef = DefMgr:getStoreHorseByID(newHorseID)
    if storeHorseDef and storeHorseDef.UnlockItemID then
      local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(storeHorseDef.UnlockItemID)
      if 0 < hasNum then
        itemIdList[storeHorseDef.UnlockItemID] = {itemNum = hasNum, horseId = newHorseID}
      end
    end
  end
  for horseFragmentId, horseInfo in pairs(itemIdList) do
    local item = {
      itemId = horseFragmentId,
      itemNum = horseInfo.itemNum,
      horseId = horseInfo.horseId
    }
    if ShopMountsCtr then
      local anConvert, itemDef = ShopMountsCtr.model:GetConvertItemInfo(horseFragmentId)
      if anConvert then
        if itemDef.ItemType == 1 then
          table.insert(self.data.middleFragmentList, item)
        else
          table.insert(self.data.highFragmentList, item)
        end
      end
    end
  end
  local generalFragmentNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(10031) or 0
  if 0 < generalFragmentNum then
    local generalItem = {
      itemId = 10031,
      itemNum = generalFragmentNum,
      horseId = 0
    }
    table.insert(self.data.highFragmentList, generalItem)
  end
end

function shopMountsConvertModel:GetAllFullhorseId()
  local param = self:GetIncomingParam()
  if param.type == 1 then
    return self.data.middleFragmentList
  else
    return self.data.highFragmentList
  end
end
