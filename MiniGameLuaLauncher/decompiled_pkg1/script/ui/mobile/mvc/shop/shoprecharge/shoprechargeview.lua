local ShopRechargeView = Class("ShopRechargeView", ClassList.UIBaseView)

function ShopRechargeView:Create(param)
  return ClassList.ShopRechargeView.new(param)
end

function ShopRechargeView:Init(param)
  self.param = param
  self.shopRechargeFrame = getglobal("ShopRecharge")
  self.shopRechargeDescTips1 = getglobal("ShopRechargeDescTips1")
  self.shopRechargeAccountBtn = getglobal("ShopRechargeAccountBtn")
  self.shopRechargeChargeVipBtn = getglobal("ShopRechargeChargeVipBtn")
  self.shopRechargeChargeVipBtnNormal = getglobal("ShopRechargeChargeVipBtnNormal")
  self.shopRechargeChargeVipBtnPushedBG = getglobal("ShopRechargeChargeVipBtnPushedBG")
  self.shopRecharge7k7kTextTip = getglobal("ShopRecharge7k7kTextTip")
  self.shopRechargeChargeBtn = getglobal("ShopRechargeChargeBtn")
  self.shopRechargeBlockarkVetThaiPayBtn = getglobal("ShopRechargeBlockarkVetThaiPayBtn")
  self.shopRechargeBlockarkVetThaiPayTips = getglobal("ShopRechargeBlockarkVetThaiPayTips")
  self.shopRechargeBlockarkOthersPayBkg = getglobal("ShopRechargeBlockarkOthersPayBkg")
  self.shopRechargeBlockarkOthersPayDesc = getglobal("ShopRechargeBlockarkOthersPayDesc")
  self.shopRechargeFirstRecharge = getglobal("ShopRechargeFirstRecharge")
  self.ShopRechargeFirstRechargeTitle = getglobal("ShopRechargeFirstRechargeTitle")
  self.ShopRechargeFirstRechargeIcon = getglobal("ShopRechargeFirstRechargeIcon")
  self.ShopRechargeFirstRechargeGetBtn = getglobal("ShopRechargeFirstRechargeGetBtn")
  self.ShopRechargeRechargeLimit = getglobal("ShopRechargeRechargeLimit")
  getglobal("ShopRechargeConsumeTips2"):SetText(GetS(30179), 61, 69, 70)
  self.ShopRechargeNewFirstRecharge = getglobal("ShopRechargeNewFirstRecharge")
  self.ShopRechargeNewFirstRechargeTitle = getglobal("ShopRechargeNewFirstRechargeTitle")
  self.ShopRechargeNewFirstRechargeIcon = getglobal("ShopRechargeNewFirstRechargeIcon")
  self.ShopRechargeNewFirstRechargeBtn = getglobal("ShopRechargeNewFirstRechargeRechargeBtn")
  self.ShopRechargeNewFirstGetAwardBtn = getglobal("ShopRechargeNewFirstRechargeGetAwardBtn")
  self.ShopRechargeNewFirstRechargeBtnName = getglobal("ShopRechargeNewFirstRechargeRechargeBtnName")
  self.ShopRechargeNewFirstGetAwardBtnName = getglobal("ShopRechargeNewFirstRechargeGetAwardBtnName")
  self.ShopRechargeNewFirstRechargeBtnName:SetText(GetS(70557))
  self.ShopRechargeNewFirstGetAwardBtnName:SetText(GetS(70558))
end

function ShopRechargeView:UpdateListViewViewHeight(height)
  if not self.rechargeListView then
    self.rechargeListView = self:GetChild("ListView", self.shopRechargeFrame)
  end
  if not self.rechargeListViewPanel then
    self.rechargeListViewPanel = self:GetChild("Plane", self.rechargeListView)
  end
  self.rechargeListView:SetHeight(height)
  self.rechargeListViewPanel:SetHeight(height)
end

function ShopRechargeView:UpdateFirstRechargeFrame()
  activityRechargeRewardMgr.stat = self.define.firstRechargeData.stat
  activityRechargeRewardMgr.isHaveFirstCharge = self.define.isHaveFirstCharge
  if not self.define.isHaveFirstCharge or self.define.firstRechargeData.stat == 2 then
    self.shopRechargeFirstRecharge:Hide()
  else
    local itemId = self.define.firstRechargeData.giftId
    local itemText = ItemDefCsv:get(itemId).Name
    self.ShopRechargeFirstRechargeTitle:SetText(GetS(30205, itemText))
    g_SetItemTexture(self.ShopRechargeFirstRechargeIcon, itemId)
    if self.define.firstRechargeData.stat == 1 then
      self.ShopRechargeFirstRechargeGetBtn:Enable()
    else
      self.ShopRechargeFirstRechargeGetBtn:Disable()
    end
    local miniUIManager = GetInst("MiniUIManager")
    if miniUIManager:IsShown("activityRechargeShop") then
      return
    end
    self.shopRechargeFirstRecharge:Show()
  end
end

function ShopRechargeView:UpdateShopRechargeUIShowInfo(monthRechargeData)
  local apiId = GetClientInfo():getApiId()
  if AccountManager:isBindAccount() or apiId == 3 or IsInIosSpecialReview() then
    self.shopRechargeDescTips1:Hide()
    self.shopRechargeAccountBtn:Hide()
  else
    self.shopRechargeDescTips1:Show()
    self.shopRechargeAccountBtn:Show()
  end
  if isQQGame() then
    self.shopRechargeAccountBtn:Hide()
    self.shopRechargeDescTips1:Hide()
  end
  if GetChannelConfig():getVersionParamInt("AccountOpBtn", 1) == 0 then
    self.shopRechargeAccountBtn:Hide()
    self.shopRechargeDescTips1:Hide()
  end
  if isQQGame() then
    self.shopRechargeChargeVipBtn:Show()
    self.shopRechargeChargeVipBtnNormal:SetTexUV("gztq_xflz")
    self.shopRechargeChargeVipBtnPushedBG:SetTexUV("gztq_xflz")
  elseif apiId == 109 then
    self.shopRechargeChargeVipBtn:Show()
    self.shopRechargeChargeVipBtnNormal:SetTexUV("gztq_xfhz")
    self.shopRechargeChargeVipBtnPushedBG:SetTexUV("gztq_xfhz")
  else
    self.shopRechargeChargeVipBtn:Hide()
  end
  if apiId == 122 then
    local TextTipFor7k7k = self.shopRecharge7k7kTextTip
    TextTipFor7k7k:Show()
    TextTipFor7k7k:SetText(GetS(5210), 98, 65, 48)
    self.shopRechargeChargeBtn:Show()
  end
  local blockarkVetThaiPayBtn = self.shopRechargeBlockarkVetThaiPayBtn
  if apiId == 310 or apiId == 410 or apiId == 411 then
    if not self.rechargeListView then
      self.rechargeListView = self:GetChild("ListView", self.shopRechargeFrame)
    end
    self.rechargeListView:Hide()
    local cur_lang = get_game_lang()
    if cur_lang == 2 or cur_lang == 3 or cur_lang == 4 or cur_lang == 5 or cur_lang == 10 then
      blockarkVetThaiPayBtn:Show()
      self.shopRechargeBlockarkVetThaiPayTips:Show()
      self.shopRechargeBlockarkOthersPayBkg:Hide()
      self.shopRechargeBlockarkOthersPayDesc:Hide()
    elseif apiId == 310 and cur_lang == 0 then
      self.rechargeListView:Show()
    elseif apiId == 410 and cur_lang == 0 then
      self.rechargeListView:Show()
    else
      blockarkVetThaiPayBtn:Hide()
      self.shopRechargeBlockarkVetThaiPayTips:Hide()
      self.shopRechargeBlockarkOthersPayBkg:Show()
      self.shopRechargeBlockarkOthersPayDesc:Show()
    end
  else
    blockarkVetThaiPayBtn:Hide()
    self.shopRechargeBlockarkVetThaiPayTips:Hide()
    self.shopRechargeBlockarkOthersPayBkg:Hide()
    self.shopRechargeBlockarkOthersPayDesc:Hide()
  end
  if monthRechargeData then
    self.ShopRechargeRechargeLimit:Show()
    self.ShopRechargeRechargeLimit:SetText(GetS(30302, monthRechargeData.total, monthRechargeData.limit), 61, 69, 70)
  else
    self.ShopRechargeRechargeLimit:Hide()
  end
end

function ShopRechargeView:RationalConsumptionMessageBox()
  if AccountManager.recharge_minicoin_total and AccountManager.check_adult and GetClientInfo():getApiId() < 300 and AccountManager:recharge_minicoin_total() > 300 then
    local t_curTable = {valueint = 0}
    t_curTable.valueint = math.modf(AccountManager:recharge_minicoin_total() / 300)
    if not AccountManager:load_from_file("HaveChargeTips") then
      if AccountManager:check_adult() then
        MessageBox(4, GetS(3796), nil, nil, true)
      else
        MessageBox(4, GetS(3797), nil, nil, true)
      end
      AccountManager:save_to_file("HaveChargeTips", t_curTable)
    else
      local value = AccountManager:load_from_file("HaveChargeTips")
      if t_curTable.valueint > value.valueint then
        if AccountManager:check_adult() then
          MessageBox(4, GetS(3796), nil, nil, true)
        else
          MessageBox(4, GetS(3797), nil, nil, true)
        end
        AccountManager:save_to_file("HaveChargeTips", t_curTable)
      end
    end
  end
end

function ShopRechargeView:ShowNewRecharge()
  local charge_status = newfirstrecharge_status or {}
  local showtype = charge_status.rechargeType or 0
  local cur_charge_status, awardItemID
  self:UpdateListViewViewHeight(535)
  if charge_status.rechargeType == nil then
    self.ShopRechargeNewFirstRecharge:Hide()
    return
  end
  if not charge_status.isShowRenew then
    self.ShopRechargeNewFirstRecharge:Hide()
    return
  end
  if charge_status.rechargeType == 0 and charge_status.first_charge_status == 2 then
    showtype = 1
  end
  self.ShopRechargeNewFirstRecharge:Show()
  if showtype == 0 then
    self.ShopRechargeNewFirstRechargeTitle:SetText(GetS(70554))
    cur_charge_status = charge_status.first_charge_status or 0
    if ns_shop_config2.recharge_reward and ns_shop_config2.recharge_reward.first then
      awardItemID = ns_shop_config2.recharge_reward.first.ShowItemIcon
    end
  elseif showtype == 1 then
    if charge_status.amount >= self.define.renewAmountlimit then
      charge_status.amount = self.define.renewAmountlimit
    end
    self.ShopRechargeNewFirstRechargeTitle:SetText(GetS(70555, charge_status.amount, self.define.renewAmountlimit))
    cur_charge_status = charge_status.second_charge_status or 0
    if ns_shop_config2.recharge_reward and ns_shop_config2.recharge_reward.second then
      awardItemID = ns_shop_config2.recharge_reward.second.ShowItemIcon
    end
  end
  if awardItemID ~= nil then
    SetItemIcon(self.ShopRechargeNewFirstRechargeIcon, awardItemID)
  end
  if cur_charge_status == 0 then
    self.ShopRechargeNewFirstRechargeBtn:Show()
    self.ShopRechargeNewFirstGetAwardBtn:Hide()
    standReportEvent("22", "SHOP_RECHARGE", "RechargeImmediately", "view")
  elseif cur_charge_status == 1 then
    self.ShopRechargeNewFirstGetAwardBtn:Show()
    self.ShopRechargeNewFirstRechargeBtn:Hide()
  elseif cur_charge_status == 2 then
    self.ShopRechargeNewFirstRecharge:Hide()
  end
  if self.ShopRechargeNewFirstRecharge:IsShown() then
    self:UpdateListViewViewHeight(452)
  else
    self:UpdateListViewViewHeight(535)
  end
end

function ShopRechargeView:HideNewRecharge()
  self.ShopRechargeNewFirstRecharge:Hide()
end

function ShopRechargeView:InitRechargeListView(itemNum)
  itemNum = itemNum or 0
  if not self.rechargeListView then
    self.rechargeListView = self:GetChild("ListView", self.shopRechargeFrame)
  end
  local col = 2
  local row = math.ceil(itemNum / 2)
  local w = self.define.listvSize.w
  local h = row * (self.define.cellSize.height + self.define.cellSize.interval)
  local minHeight = self.define.listvSize.h
  if h < minHeight then
    h = minHeight
  end
  self.rechargeListView:initData(w, h, 0, col, false)
end

function ShopRechargeView:ShopRecharge_TableCellAtIndex(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local tableViewName = self.shopRechargeFrame:GetName() .. "ListView"
    local itemName = tableViewName .. "Item" .. uiidx
    local templateName = "ShopRechargeBoxTemplate"
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  else
    cell:Show()
  end
  cell:Show()
  self:UpdateRechargeCell(cell, index)
  return cell
end

function ShopRechargeView:UpdateRechargeCell(cell, cellIndex)
  local i = cellIndex + 1
  local item = cell
  local miniCoinList = self.define.miniCoinList
  item:Show()
  if miniCoinList[i].Tag == 5 then
    self:UpdateUnlimitedCell(cell, cellIndex)
    return
  end
  local bkg = self:GetChild("Bkg", item)
  local icon = self:GetChild("Icon", item)
  local name = self:GetChild("Name", item)
  local cost = self:GetChild("Cost", item)
  local desc = self:GetChild("Desc", item)
  local tag = self:GetChild("Tag", item)
  local tagName = self:GetChild("TagName", item)
  local vipIcon = self:GetChild("VipIcon", item)
  local vipCost = self:GetChild("VipCost", item)
  local chip = self:GetChild("Chip", item)
  local redTag = self:GetChild("RedTag", item)
  local miniIcon = self:GetChild("MiniIcon", item)
  local rightNum = self:GetChild("RightNum", item)
  local currencyIcon = self:GetChild("CurrencyIcon", item)
  local unlimitedUse = self:GetChild("UnlimitedUse", item)
  unlimitedUse:Hide()
  icon:Hide()
  chip:Hide()
  redTag:Hide()
  miniIcon:Show()
  rightNum:Hide()
  currencyIcon:Hide()
  cost:Show()
  tag:Show()
  tagName:Show()
  item:SetClientUserData(0, i)
  SetItemIcon(miniIcon, miniCoinList[i].IconId)
  name:SetText(miniCoinList[i].Name)
  if GetClientInfo():getApiId() >= 300 then
    if GetClientInfo():getApiId() == 307 and GetHuaweiLoginFlag() then
      local prices = GetHuaweiPricesInfo()
      if prices then
        cost:SetText(prices[miniCoinList[i].ID])
      end
    elseif GetClientInfo():getApiId() == 336 then
      local rate = vivoGetCurrencyRate()
      local code = vivoGetCurrencyCode()
      cost:SetText(code .. " " .. string.format("%.2f", miniCoinList[i].Cost * rate))
    elseif IsUseGooglePlayGoods() and self.define.GPCommodityInfoUsable then
      cost:SetText(miniCoinList[i].GPCost)
    else
      cost:SetText(GetS(457) .. string.format("%.2f", miniCoinList[i].Cost))
    end
  else
    cost:SetText(string.format("%.2f", miniCoinList[i].Cost) .. GetS(454))
  end
  if isQQGame() then
    vipCost:Show()
    vipCost:SetText(miniCoinList[i].Cost * 0.8 .. GetS(454))
    local vipCostW = vipCost:GetTextExtentWidth(vipCost:GetText()) / UIFrameMgr:GetScreenScale() + 3
    vipIcon:Show()
    vipIcon:SetTexUV("vip_qq_blue_0_x34")
    vipIcon:SetPoint("right", vipCost:GetName(), "right", -vipCostW, 0)
  elseif GetClientInfo():getApiId() == 109 then
    vipCost:Show()
    vipCost:SetText(miniCoinList[i].Cost * 0.8 .. GetS(454))
    local vipCostW = vipCost:GetTextExtentWidth(vipCost:GetText()) / UIFrameMgr:GetScreenScale() + 3
    vipIcon:Show()
    vipIcon:SetTexUV("vip_qq_yellow_0_x34")
    vipIcon:SetPoint("right", vipCost:GetName(), "right", -vipCostW, 0)
  else
    vipCost:Hide()
    vipIcon:Hide()
  end
  desc:SetText(miniCoinList[i].Desc, 254, 249, 209)
  if miniCoinList[i].Tag > 0 then
    if miniCoinList[i].Tag == self.define.buyItemTag.recommand then
      tag:Show()
      tagName:SetText(GetS(191))
      bkg:SetTextureHuiresXml("ui/mobile/texture0/homechest.xml")
      bkg:SetTexUV("board_shop_recharge_p.png")
    elseif miniCoinList[i].Tag == self.define.buyItemTag.discount then
      tag:Show()
      tagName:SetText(GetS(626))
      bkg:SetTextureHuiresXml("ui/mobile/texture0/homechest.xml")
      bkg:SetTexUV("board_shop_recharge_p.png")
    elseif miniCoinList[i].Tag == self.define.buyItemTag.subscription then
      tag:Hide()
      tagName:Hide()
      bkg:SetTextureHuiresXml("ui/mobile/texture0/homechest.xml")
      bkg:SetTexUV("board_shop_recharge_blue.png")
      desc:SetText(miniCoinList[i].Desc, 95, 255, 25)
    elseif miniCoinList[i].Tag == self.define.buyItemTag.askfor then
      bkg:SetTextureHuiresXml("ui/mobile/texture0/homechest.xml")
      bkg:SetTexUV("board_shop_recharge_green.png")
      tag:Hide()
      tagName:Hide()
      cost:Hide()
      vipCost:Hide()
      vipIcon:Hide()
      standReportEvent("22", "SHOP_RECHARGE", "MinicoinAsk", "view")
    end
  else
    tag:Hide()
    tagName:Hide()
    bkg:SetTextureHuiresXml("ui/mobile/texture0/homechest.xml")
    bkg:SetTexUV("board_shop_recharge_y.png")
  end
  local reprot = miniCoinList[i].Tag == self.define.buyItemTag.subscription and 1 or 0
  if not self.param.define.isFirstEnter then
    standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "view", {
      standby1 = miniCoinList[i].Num,
      standby2 = reprot
    })
  end
end

function ShopRechargeView:UpdateUnlimitedCell(cell, cellIndex)
  local i = cellIndex + 1
  local item = cell
  local miniCoinList = self.define.miniCoinList
  local bkg = self:GetChild("Bkg", item)
  local unlimitedUse = self:GetChild("UnlimitedUse", item)
  unlimitedUse:Show()
  item:SetClientUserData(0, i)
  local otherWidget = {
    MiniIcon = self:GetChild("MiniIcon", item),
    Tag = self:GetChild("Tag", item),
    Desc = self:GetChild("Desc", item)
  }
  otherWidget.Tag:Hide()
  otherWidget.MiniIcon:Hide()
  otherWidget.Desc:SetText("")
  standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "view", {standby1 = 0, standby2 = 2})
end
