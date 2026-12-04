local view = Class("LotteryGiftDynamicView")

function view:RenderView(giftConfig, buyConfig)
  self.m_giftBuyLotteryGiftFrame = getglobal("ShopGiftLotteryGiftFrame")
  self.m_giftBuyGiftPrizeList = getglobal("ShopGiftLotteryGiftFramePrizeList")
  self.m_giftBuyGiftPrizeListPlane = getglobal("ShopGiftLotteryGiftFramePrizeListPlane")
  local name = self:GetChild("TitleName", self.m_giftBuyLotteryGiftFrame)
  local desc = self:GetChild("Desc", self.m_giftBuyLotteryGiftFrame)
  local msg = self:GetChild("ExtraMsg", self.m_giftBuyLotteryGiftFrame)
  local buyBtn = self:GetChild("BuyBtn", self.m_giftBuyLotteryGiftFrame)
  local costIcon = self:GetChild("CoinIcon", buyBtn)
  local checked = self:GetChild("Checked", buyBtn)
  local btnPresent = self:GetChild("PresentBtn", self.m_giftBuyLotteryGiftFrame)
  self.m_Slide = getglobal("ShopGiftLotteryGiftFrameBar")
  btnPresent:Hide()
  desc:SetText("")
  name:SetText("")
  msg:SetText("")
  if giftConfig then
    local langConfig = CanViewNoticeService:getConfigByLang(giftConfig.langConfig)
    if langConfig.title then
      local height = name:GetTextExtentHeight(langConfig.title)
      name:SetSize(765, height)
      name:SetText(langConfig.title)
    end
    if langConfig.desc then
      desc:SetText(langConfig.desc)
      desc:Show()
    end
    local buyNGiveOne = buyConfig.condition and buyConfig.condition.buyNGiveOne or nil
    if buyNGiveOne then
      msg:SetText(GetS(71045, buyNGiveOne, 1))
    end
    self.m_giftBuyGiftPrizeList:Show()
    self:UpdatePrizeListView(giftConfig.giftGeneralContent.items or {})
    local iconsCfg = {
      [1] = {
        xml = "ui/mobile/texture2/common_icon.xml",
        name = "icon_coin"
      },
      [2] = {
        xml = "ui/mobile/texture2/common_icon.xml",
        name = "icon_minidou"
      }
    }
    local costInfo = iconsCfg[buyConfig.quality]
    if not costInfo then
      costIcon:Hide()
    else
      costIcon:SetTextureHuiresXml(costInfo.xml)
      costIcon:SetTexUV(costInfo.name)
    end
  end
  self.m_Slide:SetMinValue(1)
  self.m_Slide:SetMaxValue(buyConfig.onceMaxQuantity)
  self.m_Slide:SetValue(self.m_Slide:GetValueStep())
  self:updateSlideNum(self:getSlideNum(), true, giftConfig)
  self:updateGiftNumText(self:getSlideNum())
  self:updateGiftTotalCost(self:getSlideNum(), giftConfig)
  self.lotteryGiftLuckFrame = getglobal("ShopGiftLotteryGiftFrameLuckValFrame")
  self.lotteryGiftLuckFrame:Hide()
  self.m_giftBuyLotteryGiftFrame:Show()
end

function view:updateSlideNum(curNum, ignoreCost)
  if not curNum then
    return
  end
  if curNum < 1 then
    return
  end
  if LotteryGiftDynamicCtrl.buyConfig.onceMaxQuantity and curNum > LotteryGiftDynamicCtrl.buyConfig.onceMaxQuantity then
    return
  end
  self.m_Slide:SetValue(curNum * self.m_Slide:GetValueStep())
  self:updateGiftNumText(curNum)
  if not ignoreCost then
    self:updateGiftTotalCost(curNum)
  end
  self:updateSlideSize()
end

function view:updateSlideSize()
  local pro = self:GetChild("VolumeBkg1", self.m_Slide)
  local bkg = self:GetChild("VolumeBkg", self.m_Slide)
  if pro and bkg then
    local ratio = self.m_Slide:GetValue() / self.m_Slide:GetMaxValue()
    local width = math.floor(bkg:GetWidth() * ratio)
    pro:ChangeTexUVWidth(width)
    pro:SetWidth(width)
  end
end

function view:updateGiftTotalCost(curNum)
  local buyBtn = self:GetChild("BuyBtn", self.m_giftBuyLotteryGiftFrame)
  local priceTxt = self:GetChild("CoinNum", buyBtn)
  local discountDesc = self:GetChild("DiscountDesc", buyBtn)
  local price = self:getSingleGiftPrice()
  local str = tostring(price * curNum) .. " " .. GetS(3045)
  priceTxt:SetText(str)
  local priceIcon = self:GetChild("CoinIcon", buyBtn)
  local absWdith = priceTxt:GetTextExtentWidth(priceTxt:GetText())
  local scale = UIFrameMgr:GetScreenScale()
  local txtWidth = absWdith / scale
  local iconWidth = priceIcon:GetWidth()
  local parentWidth = buyBtn:GetWidth()
  local interval = 4
  local offsetX = (parentWidth - iconWidth - txtWidth - interval) / 2
  if offsetX < 0 then
    offsetX = 0
  end
  priceIcon:SetPoint("left", "ShopGiftLotteryGiftFrameBuyBtn", "left", offsetX, 0)
  priceTxt:SetPoint("left", "ShopGiftLotteryGiftFrameBuyBtnCoinIcon", "right", interval, 0)
  print("curnum===", curNum)
  self:UpdateDiscountPriceNum(curNum, discountDesc)
end

function view:UpdateDiscountPriceNum(curNum, discountDesc)
  local singlePrice = self:getSingleGiftPrice()
  local totalPrice = LotteryGiftDynamicCtrl.buyConfig.unitPrice
  if singlePrice ~= totalPrice then
    local discDescTxt = string.format("(%s-%s)", totalPrice * curNum, singlePrice * curNum)
    discountDesc:SetText(discDescTxt)
  else
    discountDesc:SetText("")
  end
end

function view:getSlideNum()
  local value = self.m_Slide:GetValue()
  local step = self.m_Slide:GetValueStep()
  local num = value / step
  return math.floor(num)
end

function view:getSingleGiftPrice()
  if tonumber(LotteryGiftDynamicCtrl.giftConfig.giftType) == 1 then
    local allGiftInfo = LotteryGiftDynamicCtrl.giftConfig.giftGeneralContent.items
    local giftDiscount = LotteryGiftDynamicCtrl.giftConfig.giftGeneralContent.discount
    local sellPrice = LotteryGiftDynamicCtrl.buyConfig.unitPrice
    for i, v in ipairs(allGiftInfo) do
      local itemId = v.id
      local itemDef = ItemDefCsv:get(itemId)
      local isOwned = LotteryGiftDynamicCtrl:CheckItemOwned(itemDef)
      if isOwned then
        sellPrice = giftDiscount - v.price * giftDiscount
      end
    end
    if sellPrice < 0 then
      sellPrice = 0
    end
    return sellPrice
  else
    return LotteryGiftDynamicCtrl.buyConfig.unitPrice
  end
end

function view:updateGiftNumText(text)
  local num = self:GetChild("Num", self.m_giftBuyLotteryGiftFrame)
  num:SetText(GetS(71043, text))
  self:updateNumMsgPosition()
end

function view:updateNumMsgPosition()
  local num = self:GetChild("Num", self.m_giftBuyLotteryGiftFrame)
  local extraNum = self:GetChild("ExtraNum", self.m_giftBuyLotteryGiftFrame)
  if self.buy_can_add and self.buy_can_add > 0 and self.buy_add then
    extraNum:SetText(GetS(71044, self:GetLotteryGiftExtraNum()))
  else
    extraNum:SetText("")
  end
  local wid1 = num:GetTextExtentWidth(num:GetText())
  local wid2 = extraNum:GetTextExtentWidth(extraNum:GetText())
  num:SetPoint("bottomright", "ShopGiftLotteryGiftFrameBar", "top", -wid2 / 2 + wid1 / 2 - 2, -9)
  extraNum:SetPoint("bottomleft", "ShopGiftLotteryGiftFrameBar", "top", wid1 / 2 - wid2 / 2 + 2, -9)
  self:adjustTwoNodePosition(num, extraNum, "bottomright", "bottomleft", "ShopGiftLotteryGiftFrameBar", "top", 4, -9)
end

function view:adjustTwoNodePosition(n1, n2, a1, a2, parentName, pa, pid, yOffset)
  local wid1 = ""
  local wid2 = ""
  local t1 = tolua.type(n1)
  local t2 = tolua.type(n2)
  if t1 == "FontString" then
    wid1 = n1:GetTextExtentWidth(n1:GetText())
  else
    wid1 = n1:GetWidth()
  end
  if t2 == "FontString" then
    wid2 = n2:GetTextExtentWidth(n2:GetText())
  else
    wid2 = n2:GetWidth()
  end
  n1:SetPoint(a1, parentName, pa, -wid2 / 2 + wid1 / 2 - 2, yOffset)
  n2:SetPoint(a2, parentName, pa, wid1 / 2 - wid2 / 2 + 2, yOffset)
end

function view:GetLotteryGiftExtraNum()
  local buyConfig = LotteryGiftDynamicCtrl.buyConfig
  local buyNGiveOne = buyConfig.condition and buyConfig.condition.buyNGiveOne or nil
  if buyNGiveOne and tonumber(buyNGiveOne) and tonumber(buyNGiveOne) > 0 then
    buyNGiveOne = tonumber(buyNGiveOne)
    return math.floor(self:getSlideNum() / buyNGiveOne)
  else
    return 0
  end
end

function view:UpdatePrizeListView(data)
  local listWidth = self.m_giftBuyGiftPrizeList:GetRealWidth2()
  local listHeight = self.m_giftBuyGiftPrizeList:GetRealHeight2()
  self.m_giftBuyGiftPrizeList:Show()
  self.m_giftBuyGiftPrizeList:initData(listWidth, listHeight, 1, #data, false)
  local planeWidth = #data * 202
  local listWidth = 875 < planeWidth and 875 or planeWidth
  self.m_giftBuyGiftPrizeList:SetWidth(listWidth)
  self.m_giftBuyGiftPrizeListPlane:SetWidth(planeWidth)
  self.m_giftBuyGiftPrizeList:setDealMsg(4 < #data)
end

function view:UpdatePrizeCellInfo(cell, idx)
  local data = LotteryGiftDynamicCtrl.giftConfig.giftGeneralContent.items[idx]
  if not (cell and data) or idx < 0 then
    return
  end
  local icon = self:GetChild("PrizeIcon", cell)
  local name = self:GetChild("PrizeMsgText", cell)
  local flagBkg = self:GetChild("PrizeFlagBkg", cell)
  local flagText = self:GetChild("PrizeFlagText", cell)
  local ownBkg = self:GetChild("OwnBkg", cell)
  local ownText = self:GetChild("OwnText", cell)
  SetItemIcon(icon, data.id)
  local itemDef = ItemDefCsv:get(data.id)
  if itemDef then
    local nameStr = itemDef.Name
    if data.num then
      nameStr = nameStr .. "*" .. data.num
    end
    name:SetText(nameStr)
  else
    itemDef:SetText("error")
  end
  local quality = itemDef.ShowQuality + 1
  if 0 < quality and quality < 5 then
    flagBkg:Show()
    flagText:Show()
    local tagCfg = {
      {
        back = "label_information_green",
        text = GetS(41005)
      },
      {
        back = "label_share_download2",
        text = GetS(41006)
      },
      {
        back = "label_share_purple2",
        text = GetS(41007)
      },
      {
        back = "label_information_share",
        text = GetS(41008)
      },
      {
        back = "label_information_purple",
        text = GetS(71047)
      },
      {
        back = "label_information_download",
        text = GetS(71048)
      },
      {
        back = "label_information_red",
        text = GetS(71046)
      }
    }
    flagBkg:SetTexUV(tagCfg[quality].back or "")
    flagText:SetText(tagCfg[quality].text or "")
  else
    flagBkg:Hide()
    flagText:Hide()
  end
  local isOwned = LotteryGiftDynamicCtrl:CheckItemOwned(itemDef)
  if isOwned then
    ownBkg:Show()
    ownText:Show()
  else
    ownBkg:Hide()
    ownText:Hide()
  end
end

function view:GetChild(childName, node)
  local node = node or self.root
  local selfName = node:GetName()
  local childFullName = selfName .. childName
  return getglobal(childFullName)
end

if not _G.LotteryGiftDynamicView then
  _G.LotteryGiftDynamicView = view.new()
end
