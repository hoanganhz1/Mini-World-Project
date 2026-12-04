local ShopSubscriptionView = Class("ShopSubscriptionView", ClassList.UIBaseView)

function ShopSubscriptionView:Create(param)
  return ClassList.ShopSubscriptionView.new(param)
end

function ShopSubscriptionView:Init()
  self:InitView()
  self:InitTimeSlotView()
end

function ShopSubscriptionView:InitView()
  self.shopSubscription = getglobal("ShopSubscription")
  self.privacyPolicy = getglobal("ShopSubscriptionPrivacyPolicy")
  self.agreement = getglobal("ShopSubscriptionAgreement")
  self.privacyPolicy:SetText(GetS(70595))
  self.agreement:SetText(GetS(70596))
  self.miniGoodsInfoTab = {}
  for i = 1, #self.define.miniGoodsInfo do
    local itemData = {}
    local item = self:GetChild("Item" .. i, self.shopSubscription)
    itemData.item = item
    itemData.bg = self:GetChild("Bg", item)
    itemData.icon = self:GetChild("Icon", item)
    itemData.tagBg = self:GetChild("TagBg", item)
    itemData.tag = self:GetChild("Tag", item)
    itemData.titleBg = self:GetChild("TitleBg", item)
    itemData.handselText = self:GetChild("HandselText", item)
    itemData.handselMiniCoin = self:GetChild("HandselMiniCoin", item)
    itemData.firstSubscription = self:GetChild("FirstSubscription", item)
    itemData.firstSubscriptionText = self:GetChild("FirstSubscriptionInfo", item)
    itemData.firstSubscriptionAwardIcon = self:GetChild("FirstSubscriptionAwardIcon", item)
    itemData.firstSubscriptionAwardBtn = self:GetChild("FirstSubscriptionAward", item)
    itemData.discount = self:GetChild("Discount", item)
    itemData.subscriptionInfo = self:GetChild("Info", item)
    itemData.leftTimes = self:GetChild("InfoLeftTimes", item)
    itemData.nextTimes = self:GetChild("InfoNextTimes", item)
    itemData.endTimes = self:GetChild("InfoEndTimes", item)
    itemData.subscriptionBtn = self:GetChild("SubscriptionBtn", item)
    itemData.subscriptionBtnAmount = self:GetChild("SubscriptionBtnAmount", item)
    itemData.receiveBtn = self:GetChild("ReceiveBtn", item)
    itemData.receivedBtn = self:GetChild("ReceivedBtn", item)
    itemData.member = self:GetChild("Member", item)
    itemData.lv = self:GetChild("Lv", item)
    itemData.tips = self:GetChild("Tips", item)
    itemData.subscriptionBtn:SetClientID(i)
    itemData.receiveBtn:SetClientID(i)
    self.miniGoodsInfoTab[i] = itemData
  end
  self:InitViewData()
end

function ShopSubscriptionView:InitViewData()
  for i = 1, #self.define.miniGoodsInfo do
    self.miniGoodsInfoTab[i].bg:SetTexUV(self.define.miniGoodsInfo[i].bgName)
    self.miniGoodsInfoTab[i].icon:SetTexture(self.define.miniGoodsInfo[i].iconpath)
    self.miniGoodsInfoTab[i].tagBg:Hide()
    self.miniGoodsInfoTab[i].tag:Hide()
    self.miniGoodsInfoTab[i].firstSubscription:Show()
    self.miniGoodsInfoTab[i].subscriptionInfo:Hide()
    self.miniGoodsInfoTab[i].tips:Hide()
    self.miniGoodsInfoTab[i].subscriptionBtn:Show()
    self.miniGoodsInfoTab[i].receiveBtn:Hide()
    self.miniGoodsInfoTab[i].receivedBtn:Hide()
    self.miniGoodsInfoTab[i].lv:SetText(self.define.miniGoodsInfo[i].lv)
    self.miniGoodsInfoTab[i].member:SetTexUV(self.define.miniGoodsInfo[i].member)
    self.miniGoodsInfoTab[i].titleBg:SetTexUV(self.define.miniGoodsInfo[i].titlebg)
    self.miniGoodsInfoTab[i].handselText:SetTextColor(self.define.miniGoodsInfo[i].showColor[1], self.define.miniGoodsInfo[i].showColor[2], self.define.miniGoodsInfo[i].showColor[3])
    self.miniGoodsInfoTab[i].handselMiniCoin:SetTextColor(self.define.miniGoodsInfo[i].showColor[1], self.define.miniGoodsInfo[i].showColor[2], self.define.miniGoodsInfo[i].showColor[3])
    self.miniGoodsInfoTab[i].firstSubscriptionText:SetText(GetS(70603), self.define.miniGoodsInfo[i].showColor[1], self.define.miniGoodsInfo[i].showColor[2], self.define.miniGoodsInfo[i].showColor[3])
    self.miniGoodsInfoTab[i].tips:SetTextColor(self.define.miniGoodsInfo[i].showColor[1], self.define.miniGoodsInfo[i].showColor[2], self.define.miniGoodsInfo[i].showColor[3])
    self.miniGoodsInfoTab[i].leftTimes:SetTextColor(self.define.miniGoodsInfo[i].showColor[1], self.define.miniGoodsInfo[i].showColor[2], self.define.miniGoodsInfo[i].showColor[3])
    self.miniGoodsInfoTab[i].nextTimes:SetTextColor(self.define.miniGoodsInfo[i].showColor[1], self.define.miniGoodsInfo[i].showColor[2], self.define.miniGoodsInfo[i].showColor[3])
    self.miniGoodsInfoTab[i].endTimes:SetTextColor(self.define.miniGoodsInfo[i].showColor[1], self.define.miniGoodsInfo[i].showColor[2], self.define.miniGoodsInfo[i].showColor[3])
  end
end

function ShopSubscriptionView:InitTimeSlotView()
  self.shopSubscriptionTimeSlot = getglobal("ShopSubscriptionTimeSlot")
  self.subscriptionDiscountBg = getglobal("ShopSubscriptionTimeSlotDiscountBkg")
  self.subscriptionDiscountText = getglobal("ShopSubscriptionTimeSlotDiscountContent")
  self.subscriptionTips = getglobal("ShopSubscriptionTimeSlotTips")
  self.subscriptionTimeSlotList = getglobal("ShopSubscriptionTimeSlotList")
  self.miniGoodsTimeSlotTab = {}
  for i = 1, #self.define.miniGoodsTimeSlot do
    local itemData = {}
    local item = self:GetChild("ListItem" .. i, self.shopSubscriptionTimeSlot)
    itemData.item = item
    itemData.select = self:GetChild("Select", item)
    itemData.info = self:GetChild("Info", item)
    itemData.name = self:GetChild("Name", item)
    itemData.originalCost = self:GetChild("OriginalCost", item)
    itemData.line = self:GetChild("Line", item)
    itemData.select:Hide()
    itemData.line:Hide()
    itemData.originalCost:Hide()
    itemData.info:SetText(self.define.miniGoodsTimeSlot[i].info)
    item:SetClientID(i)
    self.miniGoodsTimeSlotTab[i] = itemData
  end
end

function ShopSubscriptionView:ShowUI()
  local data = GetInst("ShopDataManager"):GetShowSinscriptionProductInfo()
  self.define.awardItemID = {}
  for i = 1, #self.define.miniGoodsInfo do
    if i <= #data then
      self.miniGoodsInfoTab[i].item:Show()
      if data[i].discount_ratio then
        self.miniGoodsInfoTab[i].discount:SetText(data[i].discount_ratio)
      end
      local minicoin = 0
      if data[i].bak_minib and data[i].free_minib then
        minicoin = data[i].bak_minib + data[i].free_minib
      end
      self.miniGoodsInfoTab[i].handselMiniCoin:SetText(minicoin)
      local itemID = 0
      if data[i].first_puchase_reward.item_id then
        itemID = data[i].first_puchase_reward.item_id
      end
      table.insert(self.define.awardItemID, itemID)
      SetItemIcon(self.miniGoodsInfoTab[i].firstSubscriptionAwardIcon, itemID)
      self.miniGoodsInfoTab[i].firstSubscriptionAwardBtn:SetClientID(itemID)
      self.miniGoodsInfoTab[i].firstSubscription:SetClientID(i)
      local price = ""
      if data[i].discount_price then
        price = GetS(70605, data[i].discount_price / 100)
      end
      self.miniGoodsInfoTab[i].subscriptionBtnAmount:SetText(price)
    else
      self.miniGoodsInfoTab[i].item:Hide()
    end
  end
end

function ShopSubscriptionView:ShowTimeSlot(isshow, index)
  if isshow then
    self.shopSubscriptionTimeSlot:Show()
    local timeSlotData = GetInst("ShopDataManager"):GetTimeSlotProductInfo()
    if index then
      self:ShowTimeSlotData(index)
      local curData = timeSlotData[index]
      local count = #curData or 3
      if count == 3 then
        standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "MonthlyCard", "view", {standby1 = index})
        standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "QuarterlyCard", "view", {standby1 = index})
        standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "HalfYearCard", "view", {standby1 = index})
      elseif count == 2 then
        standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "MonthlyCard", "view", {standby1 = index})
        standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "QuarterlyCard", "view", {standby1 = index})
      elseif count == 1 then
        standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "MonthlyCard", "view", {standby1 = index})
      end
      standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "-", "view", {standby1 = index})
      standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "Sure", "view", {standby1 = index})
      standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "Close", "view", {standby1 = index})
    end
  else
    self.shopSubscriptionTimeSlot:Hide()
  end
end

function ShopSubscriptionView:ShowTimeSlotData(index)
  local timeSlotData = GetInst("ShopDataManager"):GetTimeSlotProductInfo()
  if index then
    local curData = timeSlotData[index]
    local count = #curData or 3
    local width = 245 * count
    self.subscriptionTimeSlotList:SetSize(width, 140)
    self:UpdateTimeSlotStatus(self.define.curSelectedSlot)
    local showCount = #curData
    local minicoin = 0
    local showDiscountTips = false
    if next(curData) then
      if curData[1].bak_minib and curData[1].free_minib then
        minicoin = curData[1].bak_minib + curData[1].free_minib
      end
      for i = 1, showCount do
        if curData[i].discount_price ~= curData[i].fee_price then
          showDiscountTips = true
          break
        end
      end
    end
    if showDiscountTips then
      self.subscriptionDiscountBg:Show()
      self.subscriptionDiscountText:Show()
    else
      self.subscriptionDiscountBg:Hide()
      self.subscriptionDiscountText:Hide()
    end
    self.subscriptionTips:SetText(GetS(70611, minicoin))
    for i = 1, #self.define.miniGoodsTimeSlot do
      if showCount >= i then
        self.miniGoodsTimeSlotTab[i].item:Show()
        local id = self.define.miniGoodsTimeSlot[i].priceStringID
        local price = curData[i].discount_price / 100 or 0
        self.miniGoodsTimeSlotTab[i].name:SetText(GetS(id, price))
        if curData[i].discount_price == curData[i].fee_price then
          self.miniGoodsTimeSlotTab[i].line:Hide()
          self.miniGoodsTimeSlotTab[i].originalCost:Hide()
        else
          self.miniGoodsTimeSlotTab[i].line:Show()
          self.miniGoodsTimeSlotTab[i].originalCost:Show()
          local originalPrice = curData[i].fee_price / 100 or 0
          if self.define.miniGoodsTimeSlot[i].originalPriceID then
            self.miniGoodsTimeSlotTab[i].originalCost:SetText(GetS(self.define.miniGoodsTimeSlot[i].originalPriceID, originalPrice))
          end
        end
      else
        self.miniGoodsTimeSlotTab[i].item:Hide()
      end
    end
  end
end

function ShopSubscriptionView:UpdateTimeSlotStatus(index)
  for i = 1, #self.define.miniGoodsTimeSlot do
    if i == index then
      self.miniGoodsTimeSlotTab[i].select:Show()
    else
      self.miniGoodsTimeSlotTab[i].select:Hide()
    end
  end
end

function ShopSubscriptionView:GetTimeSlotContent(index)
  return self.miniGoodsTimeSlotTab[index].name:GetText()
end

function ShopSubscriptionView:UpdateSubscriptionTagStatus(data)
  for i = 1, #data do
    local status = data[i]
    if status == self.define.subscriptStatus.tag.expired then
      self.miniGoodsInfoTab[i].tagBg:Hide()
      self.miniGoodsInfoTab[i].tag:Hide()
    elseif status == self.define.subscriptStatus.tag.subscribing then
      self.miniGoodsInfoTab[i].tagBg:SetTexUV("label_subscribe_green")
      self.miniGoodsInfoTab[i].tagBg:Show()
      self.miniGoodsInfoTab[i].tag:SetText(GetS(70597))
      self.miniGoodsInfoTab[i].tag:Show()
    elseif status == self.define.subscriptStatus.tag.unsubscribe then
      self.miniGoodsInfoTab[i].tagBg:SetTexUV("label_subscribe_gray")
      self.miniGoodsInfoTab[i].tagBg:Show()
      self.miniGoodsInfoTab[i].tag:SetText(GetS(70598))
      self.miniGoodsInfoTab[i].tag:Show()
    end
  end
end

function ShopSubscriptionView:UpdateSubscriptionBtnStatus(data)
  for i = 1, #data do
    local status = data[i]
    if status == self.define.subscriptStatus.btn.subscribe then
      self.miniGoodsInfoTab[i].subscriptionBtn:Show()
      self.miniGoodsInfoTab[i].receiveBtn:Hide()
      self.miniGoodsInfoTab[i].receivedBtn:Hide()
    elseif status == self.define.subscriptStatus.btn.receive then
      self.miniGoodsInfoTab[i].receiveBtn:Show()
      self.miniGoodsInfoTab[i].subscriptionBtn:Hide()
      self.miniGoodsInfoTab[i].receivedBtn:Hide()
    elseif status == self.define.subscriptStatus.btn.notreceive then
      self.miniGoodsInfoTab[i].receivedBtn:Show()
      self.miniGoodsInfoTab[i].subscriptionBtn:Hide()
      self.miniGoodsInfoTab[i].receiveBtn:Hide()
    end
  end
end

function ShopSubscriptionView:UpdateReceiveRewardStatus(data)
  for i = 1, #data do
    local status = data[i].status
    if status == self.define.subscriptStatus.receiveReward.firstreward then
      self.miniGoodsInfoTab[i].firstSubscription:Show()
      self.miniGoodsInfoTab[i].subscriptionInfo:Hide()
      self.miniGoodsInfoTab[i].tips:Hide()
    elseif status == self.define.subscriptStatus.receiveReward.showtime then
      self.miniGoodsInfoTab[i].subscriptionInfo:Show()
      self.miniGoodsInfoTab[i].firstSubscription:Hide()
      self.miniGoodsInfoTab[i].tips:Hide()
      self.miniGoodsInfoTab[i].leftTimes:SetText(GetS(70600, data[i].receiveNum))
      self.miniGoodsInfoTab[i].nextTimes:SetText(GetS(70601, os.date("%Y.%m.%d", data[i].nextReceiveRewardTime)))
      self.miniGoodsInfoTab[i].endTimes:SetText(GetS(70602, os.date("%Y.%m.%d", data[i].validPeriod)))
    elseif status == self.define.subscriptStatus.receiveReward.discount then
      self.miniGoodsInfoTab[i].tips:Show()
      self.miniGoodsInfoTab[i].subscriptionInfo:Hide()
      self.miniGoodsInfoTab[i].firstSubscription:Hide()
    end
  end
end
