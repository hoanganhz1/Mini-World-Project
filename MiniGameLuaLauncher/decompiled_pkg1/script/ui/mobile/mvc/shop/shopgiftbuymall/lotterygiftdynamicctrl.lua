local ctrl = Class("LotteryGiftDynamicCtrl")

function ctrl:SetLotteryGiftData(buyConfig, giftConfig)
  self.buyConfig = buyConfig
  self.giftConfig = giftConfig
end

function ctrl:UpdatePrizeCellInfo(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Button", "ShopGiftLotteryGiftFramePrizeListItem" .. uiidx, "LotteryPrizeTemplate", "ShopGiftLotteryGiftFramePrizeList")
  cell:Show()
  idx = idx + 1
  LotteryGiftDynamicView:UpdatePrizeCellInfo(cell, idx)
  return cell
end

function ctrl:GetRenderNum()
  if tonumber(self.giftConfig.giftType) == 1 then
    return #self.giftConfig.giftGeneralContent.items
  else
    return 0
  end
end

function ctrl:OnItemClicked(tableview, cell)
  local itemStr = ""
  for i, v in ipairs(self.giftConfig.giftGeneralContent.items) do
    if v.id then
      itemStr = itemStr .. string.format("%d_%d", v.id, v.num)
    end
  end
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT", "Drag", "click", {standby1 = itemStr})
end

function ctrl:CheckItemOwned(itemDef)
  local itemType = itemDef.ShowType
  if 0 < itemType and itemType < 7 then
    if itemType == 1 then
      return self:CheckSkinOwned(itemDef)
    elseif itemType == 2 then
      return self:CheckRiderOwned(itemDef)
    elseif itemType == 3 then
      return self:CheckAvatarOwned(itemDef)
    elseif itemType == 6 then
      return self:CheckWeaponOwned(itemDef)
    end
  end
  return false
end

function ctrl:CheckSkinOwned(itemDef)
  local skinTime = AccountManager:getAccountData():getSkinTime(itemDef.ShowId)
  return skinTime < 0
end

function ctrl:CheckRiderOwned(itemDef)
  local riderInfo = AccountManager:getAccountData():getHorseLevel_all(itemDef.ShowId)
  if riderInfo and next(riderInfo) and riderInfo[1].ExpireTime and riderInfo[1].ExpireTime == 0 then
    local level = AccountManager:getAccountData():getHorseLevel(itemDef.ShowId)
    return level ~= -1
  end
  return false
end

function ctrl:CheckAvatarOwned(itemDef)
  local owned = ItemUseSkinDefTools:isAvatarItem(itemDef.ID) and ItemUseSkinDefTools:checkAvatarOwned(itemDef.ID, true)
  return owned
end

function ctrl:CheckWeaponOwned(itemDef)
  local skinId = itemDef.ShowId
  local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(skinId)
  if weaponSkinTime < 0 then
    return true
  end
  return false
end

function ctrl:BuyGift()
  local num = LotteryGiftDynamicView:getSlideNum()
  convertTokenMallMgr:BuyGift(self.buyConfig, GiftShopDynamicCtrl:GetGiftShopConfig(), num)
end

if not _G.LotteryGiftDynamicCtrl then
  _G.LotteryGiftDynamicCtrl = ctrl.new()
end
