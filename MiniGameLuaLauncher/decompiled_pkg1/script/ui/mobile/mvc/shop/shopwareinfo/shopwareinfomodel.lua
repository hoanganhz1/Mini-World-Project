local ShopWareInfoModel = Class("ShopWareInfoModel", ClassList.UIBaseModel)

function ShopWareInfoModel:Create(param)
  return ClassList.ShopWareInfoModel.new(param)
end

function ShopWareInfoModel:Init()
end

function ShopWareInfoModel:GetBtnType()
  local param = self:GetIncomingParam()
  local itemData = param and param.itemData or nil
  local btnType = "confirm"
  local data = {}
  if itemData then
    local accountItem = itemData.accountItem
    local itemDef = itemData.itemDef
    data.accountItem = accountItem
    data.itemDef = itemDef
    if accountItem and itemDef then
      local isRecycled = false
      local isUnLock = false
      local isUsedInWarehouse = false
      isRecycled, data.recycleDef = self:GetRecycleItemDef(itemDef.ID)
      local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
      local isConved = ShopMountsCtr and ShopMountsCtr.model:GetConvertItemInfo(itemDef.ID) or false
      if itemDef.Chip == 1 then
        local involvedDef = ItemDefCsv:get(itemDef.InvolvedID)
        if involvedDef and involvedDef.UnlockFlag > 0 and not isItemUnlockByItemId(involvedDef.ID) then
          data.involvedDef = involvedDef
          isUnLock = true
        end
      end
      if itemDef.Chip == 1 and itemDef.ShowType == 5 and itemDef.ShowId then
        local storeHorseDef = DefMgr:getStoreHorseByID(itemDef.ShowId)
        local horseBaseId = storeHorseDef and storeHorseDef.BaseHorseID or nil
        if horseBaseId then
          local level = AccountManager:getAccountData():getHorseLevel(horseBaseId)
          if level == -1 then
            isUnLock = true
          else
            for i = 1, 4 do
              storeHorseDef = DefMgr:getStoreHorseByID(horseBaseId + i)
              if storeHorseDef and storeHorseDef.UnlockItemID == itemDef.ID and i > level then
                isUnLock = true
                break
              end
            end
          end
        end
      elseif itemDef.ShowType == 2 and itemDef.ShowId then
        local storeHorseDef = DefMgr:getStoreHorseByID(itemDef.ShowId)
        local horseBaseId = storeHorseDef and storeHorseDef.BaseHorseID or nil
        if horseBaseId then
          local level = AccountManager:getAccountData():getHorseLevel(horseBaseId)
          if level == -1 or horseBaseId + level < itemDef.ShowId then
            isUnLock = true
          end
        end
      end
      if itemDef.UseTarget == 7 or itemDef.Chip == 6 or itemDef.Chip == 7 or itemDef.Chip == 8 or itemDef.Chip == 3 then
        isUsedInWarehouse = true
      end
      if isUsedInWarehouse then
        if 1 < accountItem.num then
          btnType = "alluse_use"
        else
          btnType = "use"
        end
        if itemDef.ID == 10051 then
          btnType = "use"
        end
      elseif isUnLock then
        if itemDef.Chip == 1 and itemDef.ShowType == 5 then
          btnType = "jumpToMount"
        elseif itemDef.ShowType == 2 then
          btnType = "allrecycle_jumpToMount"
        else
          btnType = "allrecycle_unlock"
        end
      elseif isRecycled then
        btnType = "allrecycle"
        if isConved then
          if param.canConvert then
            btnType = "allrecycle_convert"
          else
            btnType = "confirm"
          end
        elseif GetInst("GeniusMgr") and GetInst("GeniusMgr"):IsOpenGeniusSys() then
          if itemDef.Type == 24 then
            btnType = "allrecycle_genius"
          elseif GetInst("GeniusMgr"):CheckIsRoleItemTrans(itemDef.ID) then
            btnType = "allrecycle_allconvert"
          end
        else
          btnType = "allrecycle"
        end
      elseif ClientCurGame and ClientCurGame:isInGame() and itemDef.ID ~= 10005 and itemDef.ID ~= 24806 then
        local isHomeLandMap = IsInHomeLandMap and IsInHomeLandMap()
        if not (itemDef.Chip ~= 4 and (itemDef.Chip ~= 2 or isHomeLandMap)) or itemDef.Chip == 3 and isHomeLandMap then
          btnType = "extract"
        else
          btnType = "confirm"
        end
      else
        btnType = "confirm"
        if isConved and param.canConvert then
          btnType = "convert"
        end
      end
    end
  end
  return btnType, data
end

function ShopWareInfoModel:GetRecycleItemDef(itemId)
  local itemDef = {}
  local canRecycle = false
  local account = AccountManager.account
  local account_def = account.account_def
  local ItemReclaimDef = account_def.ItemReclaimDef
  local luaItemDef = ItemReclaimDef and ItemReclaimDef[itemId] or nil
  if luaItemDef then
    canRecycle = true
    itemDef.GetID = {}
    itemDef.GetNum = {}
    itemDef.GetID[0] = luaItemDef.GenItemID
    itemDef.GetID[1] = 10001
    itemDef.GetNum[0] = luaItemDef.GenItemNum
    itemDef.GetNum[1] = luaItemDef.TreeExp
  else
    local recycleDef = DefMgr:getRecycleDef(itemId)
    if recycleDef then
      canRecycle = true
      itemDef = recycleDef
    end
  end
  return canRecycle, itemDef
end
