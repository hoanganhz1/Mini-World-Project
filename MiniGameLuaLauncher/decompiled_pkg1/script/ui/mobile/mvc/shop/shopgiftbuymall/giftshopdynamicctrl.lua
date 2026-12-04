local ctrl = Class("GiftShopDynamicCtrl")

function ctrl:GetGiftItemConfig()
  if self.normalGift then
    return self.normalGift
  end
  local normalGift = {}
  local giftConfig = ConfigLoaderMgr:GetConfig(DynamicConfigName.gift_config)
  for i, v in ipairs(giftConfig) do
    normalGift[v.id] = v
  end
  self.normalGift = normalGift
  return normalGift
end

function ctrl:GetGiftShopConfig()
  return convertTokenMallMgr:GetCfgByType(2)
end

function ctrl:IsUse()
  local giftConfig = ConfigLoaderMgr:GetConfig(DynamicConfigName.gift_config)
  if not giftConfig or #giftConfig == 0 then
    return false
  elseif not self:GetGiftShopConfig() then
    return false
  end
end

function ctrl:UpdateCellInfo(tableview, idx)
  idx = idx + 1
  local shopConfig = self:GetGiftShopConfig()
  local buyConfig = shopConfig.goodsConfig.buyConfig[idx]
  local giftConfig = self:GetGiftItemConfig()[buyConfig.name]
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "ShopGiftTableViewItem" .. uiidx, "ShopGiftItemTemplate", "ShopGiftTableView")
  else
    cell:Show()
  end
  if not giftConfig then
    cell:Hide()
    return cell
  end
  cell:Show()
  GiftShopDynamicView:UpdateItem(cell, {
    buyConfig = buyConfig,
    giftConfig = giftConfig,
    index = idx
  })
  standReportEvent("22", "SHOP_PREFERENCE_GIFTPACK", "GiftButton", "view", {
    slot = idx + 1,
    standby1 = giftConfig.id,
    standby2 = giftConfig.giftType,
    standby3 = "dynamic config"
  })
  return cell
end

function ctrl:GetCellCount()
  if self:GetGiftShopConfig() and self:GetGiftShopConfig().goodsConfig then
    local buyConfig = self:GetGiftShopConfig().goodsConfig.buyConfig
    return #buyConfig
  else
    return 0
  end
end

function ctrl:OnGiftItemClicked(cell)
  local index = cell:GetClientID() + 1
  local shopConfig = self:GetGiftShopConfig()
  local buyConfig = shopConfig.goodsConfig.buyConfig[index]
  local giftConfig = self:GetGiftItemConfig()[buyConfig.name]
  LotteryGiftDynamicCtrl:SetLotteryGiftData(buyConfig, giftConfig)
  LotteryGiftDynamicView:RenderView(giftConfig, buyConfig)
  standReportEvent("22", "SHOP_PREFERENCE_GIFTPACK", "GiftButton", "click", {
    slot = index,
    extra_id = giftConfig.id,
    standby1 = giftConfig.id,
    extra_id_type = buyConfig.quality,
    standby3 = "dynamic config"
  })
end

if not _G.GiftShopDynamicCtrl then
  _G.GiftShopDynamicCtrl = ctrl.new()
end
