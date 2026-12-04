local ShopGiftView = Class("ShopGiftView", ClassList.UIBaseView)

function ShopGiftView:Create(param)
  return ClassList.ShopGiftView.new(param)
end

function ShopGiftView:Init()
  self.m_giftItemDescTips = getglobal("ShopGiftDescTips")
  self.m_giftTableView = getglobal("ShopGiftTableView")
  self.m_giftNull = getglobal("ShopGiftNull")
  self.m_giftBuyGiftFrame = getglobal("ShopGiftBuyGiftFrame")
  self.m_giftBuyGiftFrameList = getglobal("ShopGiftBuyGiftFrameDescList")
  self.m_giftBuyGiftFrameListPlane = getglobal("ShopGiftBuyGiftFrameDescListPlane")
  self.m_giftSelBuyGiftFrame = getglobal("ShopGiftSelBuyGiftFrame")
  self.m_giftSelSlider = getglobal("ShopGiftSelBuyGiftFrameSliderBar")
  self.m_giftSelGiftListView = getglobal("ShopGiftSelBuyGiftFrameListView")
  self.m_giftSelGiftBuyNum = getglobal("ShopGiftSelBuyGiftFrameBuyNum")
  self.m_giftSingleGiftView = getglobal("ShopGiftSelBuyGiftFrameSingleGiftFrame")
  self.m_giftSelBuyGiftFrameBg = getglobal("ShopGiftSelBuyGiftFrameBg")
  self.m_giftSelBuyGiftFrameBg2 = getglobal("ShopGiftSelBuyGiftFrameDescBg")
  self.m_giftSelGiftOwnedTips = getglobal("ShopGiftSelBuyGiftFrameOwnedTips")
  self.m_giftBuyLotteryGiftFrame = getglobal("ShopGiftLotteryGiftFrame")
  self.m_giftBuyGiftPrizeList = getglobal("ShopGiftLotteryGiftFramePrizeList")
  self.m_giftBuyGiftPrizeListPlane = getglobal("ShopGiftLotteryGiftFramePrizeListPlane")
  self.m_Slide = getglobal("ShopGiftLotteryGiftFrameBar")
  self.m_selGiftItemIndex = 1
  self.m_curSelGiftItemBuyNum = nil
  self.lotteryGiftLuckFrame = getglobal("ShopGiftLotteryGiftFrameLuckValFrame")
  self.lotteryGiftFrameTips = getglobal("ShopGiftLotteryGiftFrameLuckValFrameTips")
  self.lotteryGiftFrameTipsClickArea = getglobal("ShopGiftLotteryGiftFrameTipClickArea")
  self.lotteryGiftFrameTipsDes = getglobal("ShopGiftLotteryGiftFrameLuckValFrameTipsDes")
  self.lotteryGiftFrameTipsDes:SetText(GetS(71054))
  self.lotteryGiftFrameTipsBg = getglobal("ShopGiftLotteryGiftFrameLuckValFrameTipsTipBg")
  self.lotteryGiftFrameLuckVal = getglobal("ShopGiftLotteryGiftFrameLuckValFrameVal")
  self.lotteryGiftFrameLuckValBg = getglobal("ShopGiftLotteryGiftFrameLuckValFrameBg1")
end

function ShopGiftView:GetGiftTableView()
  return self.m_giftTableView
end

function ShopGiftView:ShowGiftNullView()
  self.m_giftTableView:Hide()
  self.m_giftNull:Show()
end

function ShopGiftView:HideGiftNullView()
  self.m_giftNull:Hide()
  self.m_giftTableView:Show()
end

function ShopGiftView:UpdateGiftListView()
  self.m_downloadUrlList = {}
  local listWidth = self.m_giftTableView:GetRealWidth2()
  local listHeight = self.m_giftTableView:GetRealHeight2()
  self.m_giftTableView:initData(listWidth, listHeight + 20, 2, 4, false)
end

function ShopGiftView:UpdateItem(item, param)
  print("ShopGiftViewExt:UpdateItem param = ", param)
  if self.m_giftNull:IsShown() then
    self:HideGiftNullView()
  end
  item:Show()
  local name = self:GetChild("Name", item)
  local icon = self:GetChild("Icon", item)
  local priceTxt = self:GetChild("Price", item)
  local priceIcon = self:GetChild("PriceIcon", item)
  local ownedBtn = self:GetChild("OwnedBtn", item)
  local priceBg = self:GetChild("PriceBg", item)
  local data = param.data
  resetLangText(data, "giftname")
  local title = ""
  if data.giftname and (type(data.giftname) == "string" or type(data.giftname) == "number") then
    title = data.giftname
  end
  name:SetText(title)
  self:UpdateGiftCost(priceIcon, priceTxt, data, priceBg)
  self:downloadIconPng(icon:GetName(), data.url)
  self:ShowMarkIcon(item, data.tag)
  self:ShowNotSoldView(item, data)
  self:ShowSoldOutView(item, data)
  self:ShowCashGfitSoldOutView(item, data.giftid, data.pricetype)
  if data.isOwnedAllGrops then
    ownedBtn:Show()
  else
    ownedBtn:Hide()
  end
end

function ShopGiftView:GetLocalPayNumber()
  if not GetClientInfo():isAndroid() or not IsUseGooglePlayGoods() then
    return
  end
  local info = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("GetGoogleGoodsLocalPrice"):setSignature("()Ljava/lang/String;"):build():invokeStatic():getString()
  local ok, info = pcall(JSON.decode, JSON, info)
  if not ok or info == nil or info == "" or info == "{}" then
    return nil
  end
  self.define.GPCommodityInfoUsable = true
  return info
end

function ShopGiftView:ShowCashGfitSoldOutView(item, giftId, priceType)
  if priceType ~= self.define.costStyle.DirectBuy then
    return
  end
  local soldOutView = self:GetChild("SoldOut", item)
  local timeTips = self:GetChild("TimeTips", soldOutView)
  local timeBg = self:GetChild("TimeBg", soldOutView)
  soldOutView:Hide()
  timeTips:Hide()
  timeBg:Hide()
  GetInst("ShopService"):ReqShopGiftLimitPurcharseStatus(function(data)
    for k, v in pairs(data) do
      if v == giftId then
        soldOutView:Show()
        break
      end
    end
  end)
end

function ShopGiftView:ShowMarkIcon(item, typeId)
  local tag = self:GetChild("Tag", item)
  tag:Hide()
  if typeId and self.define.skinTag[typeId] then
    local tagBg = self:GetChild("Bg", tag)
    local tagName = self:GetChild("Name", tag)
    local skinTag = self.define.skinTag[typeId]
    tagBg:SetTexUV(skinTag.pic)
    tagName:SetText(GetS(skinTag.nameId))
    tag:Show()
  end
end

function ShopGiftView:ShowBuyLimitTips(item, param)
  local limitTips = self:GetChild("LimitTips", item)
  if param and param.limittime and param.limittime > 0 then
    local tips = ""
    local buyTime = param.limit - param.limitUsed
    if param.limittime then
      local str = ""
      local formatids = {
        30061,
        30062,
        30063,
        30060
      }
      str = GetS(formatids[param.limittime], param.limit)
      tips = string.format("%s\239\188\136%d/%d\239\188\137", str, buyTime, param.limit)
    end
    limitTips:SetText(tips)
    limitTips:Show()
  else
    limitTips:Hide()
  end
end

function ShopGiftView:ShowNotSoldView(item, data)
  local notSoldView = self:GetChild("NotSold", item)
  local timeTips = self:GetChild("TimeTips", notSoldView)
  local tag = data.tag
  local endTime = data.offline
  if tag and endTime and tag == 2 then
    local curTime = os.time()
    local time = endTime - curTime
    local tips = ""
    local isShow = true
    if 86400 < time then
      local days = math.ceil(time / 86400)
      tips = GetS(30067, days)
    elseif 0 < time then
      local hours = math.ceil(time / 3600)
      tips = GetS(30068, hours)
    else
      isShow = false
    end
    if isShow then
      timeTips:SetText(tips)
      notSoldView:Show()
    else
      notSoldView:Hide()
    end
  else
    notSoldView:Hide()
  end
end

function ShopGiftView:ShowSoldOutView(item, param)
  local soldOutView = self:GetChild("SoldOut", item)
  local timeTips = self:GetChild("TimeTips", soldOutView)
  local timeBg = self:GetChild("TimeBg", soldOutView)
  soldOutView:Hide()
  if param.limittime and param.limittime > 0 then
    if param.limitUsed < param.limit then
      soldOutView:Hide()
    else
      local tips = ""
      local isShow = true
      if param.refreshTime then
        local time = param.refreshTime - os.time()
        if 86400 < time then
          local days = math.ceil(time / 86400)
          tips = GetS(30065, days)
        elseif 0 < time then
          local hours = math.ceil(time / 3600)
          tips = GetS(30066, hours)
        else
          isShow = false
        end
      end
      if isShow then
        timeTips:SetText(tips)
        if tips == "" then
          timeBg:Hide()
        else
          timeBg:Show()
        end
        soldOutView:Show()
      else
        soldOutView:Hide()
      end
    end
  end
end

function ShopGiftView:ShowBuyGiftFrame(isShow, param)
  if isShow and param then
    self.curGiftData = param
    self.m_giftTableView:setDealMsg(false)
    self.buy_can_add = param.moreadd or 0
    self.buy_add = 1
    self:calCanBuyMaxNum(param)
    self:UpdateBuyPrizeFrame(param)
    self.m_giftBuyLotteryGiftFrame:Show()
  else
    self.m_giftTableView:setDealMsg(true)
    self.m_giftBuyGiftFrame:Hide()
    self.m_giftBuyLotteryGiftFrame:Hide()
    self.m_giftSelBuyGiftFrame:Hide()
    self.lotteryGiftFrameTips:Hide()
    self.lotteryGiftFrameTipsClickArea:Hide()
  end
end

function ShopGiftView:UpdateBuyPrizeFrame(param)
  local name = self:GetChild("TitleName", self.m_giftBuyLotteryGiftFrame)
  local desc = self:GetChild("Desc", self.m_giftBuyLotteryGiftFrame)
  local msg = self:GetChild("ExtraMsg", self.m_giftBuyLotteryGiftFrame)
  local buyBtn = self:GetChild("BuyBtn", self.m_giftBuyLotteryGiftFrame)
  local costTxt = self:GetChild("CoinNum", buyBtn)
  local costIcon = self:GetChild("CoinIcon", buyBtn)
  local checked = self:GetChild("Checked", buyBtn)
  local btnPresent = self:GetChild("PresentBtn", self.m_giftBuyLotteryGiftFrame)
  local giftIcon = self:GetChild("GiftIcon", btnPresent)
  local txtPresent = self:GetChild("Text", btnPresent)
  btnPresent:Hide()
  desc:SetText("")
  name:SetText("")
  msg:SetText("")
  if param then
    if param.giftname then
      local height = name:GetTextExtentHeight(param.giftname)
      name:SetSize(765, height)
      name:SetText(param.giftname)
    end
    if param.description then
      desc:SetText(param.description)
      desc:Show()
    end
    if param.moreadd and param.moreadd > 0 then
      msg:SetText(GetS(71045, param.moreadd, 1))
    end
    if param.detail then
      self.m_giftBuyGiftFrameList:Hide()
      self.m_giftBuyGiftPrizeList:Show()
      self:UpdatePrizeListView(param.propData or {})
    end
    local costStyleDef = GetInst("UIManager"):GetCtrl("ShopGift").define.costStyle
    local iconsCfg = {
      [costStyleDef.MiniCoin] = {
        xml = "ui/mobile/texture2/common_icon.xml",
        name = "icon_coin"
      },
      [costStyleDef.MiniBean] = {
        xml = "ui/mobile/texture2/common_icon.xml",
        name = "icon_minidou"
      }
    }
    if param.pricetype == costStyleDef.DirectBuy then
      costIcon:Hide()
    else
      costIcon:SetTextureHuiresXml(iconsCfg[param.pricetype].xml)
      costIcon:SetTexUV(iconsCfg[param.pricetype].name)
    end
  end
  self.m_Slide:SetValue(self.m_Slide:GetValueStep())
  self:updateSlideNum(self:getSlideNum(), true, param)
  self:updateGiftNumText(self:getSlideNum())
  self:updateGiftTotalCost(self:getSlideNum(), param)
  self:updateShopLotteryGiftLuckVal(param)
  self:updateShopLotteryGiftLuckDesc(param)
  do return end
  self:showShopLotteryGiftFragments(param)
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT", "-", "view", {
    standby1 = itemStr,
    standby2 = param.ID
  })
  self:adjustTwoNodePosition(giftIcon, txtPresent, "right", "left", "ShopGiftLotteryGiftFramePresentBtn", "center", 4, 0)
end

function ShopGiftView:updateShopLotteryGiftLuckDesc(param)
  local height = 60
  local width = 288
  local desc
  if param.luckydescription then
    desc = param.luckydescription
    height = self.lotteryGiftFrameTipsDes:GetTextExtentHeight(desc) / UIFrameMgr:GetScreenScaleX()
    width = self.lotteryGiftFrameTipsDes:GetTextExtentWidth(desc) / UIFrameMgr:GetScreenScaleY()
  else
    height = 60
    width = 288
    desc = GetS(71054)
  end
  self.lotteryGiftFrameTipsDes:SetSize(width, height)
  self.lotteryGiftFrameTipsBg:SetSize(width + 12, height + 27)
  self.lotteryGiftFrameTipsDes:SetText(desc)
end

function ShopGiftView:GetSelGiftItemProp()
  return self.selGiftItemProp
end

function ShopGiftView:SetOperaMenuVisible(bVisible)
  local subBtn = self:GetChild("SubBtn", self.m_giftSelBuyGiftFrame)
  local addBtn = self:GetChild("AddBtn", self.m_giftSelBuyGiftFrame)
  local maxBtn = self:GetChild("MaxBtn", self.m_giftSelBuyGiftFrame)
  local buyBtn = self:GetChild("BuyBtn", self.m_giftSelBuyGiftFrame)
  local sliderBg = self:GetChild("SliderBkg", self.m_giftSelBuyGiftFrame)
  local costTips = self:GetChild("CostTips", self.m_giftSelBuyGiftFrame)
  local buyNum = self:GetChild("BuyNum", self.m_giftSelBuyGiftFrame)
  local costTip2 = self:GetChild("CostTips2", self.m_giftSelBuyGiftFrame)
  if bVisible then
    subBtn:Show()
    addBtn:Show()
    maxBtn:Show()
    sliderBg:Show()
    costTips:Show()
    buyNum:Show()
    costTip2:Show()
    buyBtn:Show()
    self.m_giftSelSlider:Show()
  else
    subBtn:Hide()
    addBtn:Hide()
    maxBtn:Hide()
    sliderBg:Hide()
    costTips:Hide()
    buyNum:Hide()
    costTip2:Hide()
    buyBtn:Hide()
    self.m_giftSelSlider:Hide()
  end
end

function ShopGiftView:SelectGiftItem(giftData, itemSelIndex)
  local itemProp = giftData and giftData.propData[itemSelIndex]
  if not itemProp then
    return
  end
  self.m_selGiftItemIndex = itemSelIndex
  self.selGiftItemProp = itemProp
  self.m_giftSelSlider:SetValueStep(itemProp.min)
  self.m_giftSelSlider:SetMinValue(itemProp.min)
  self.m_giftSelSlider:SetMaxValue(itemProp.max)
  self.m_giftSelSlider:SetValue(self.m_giftSelSlider:GetValueStep())
  self:UpdateSelGiftSliderNum(self:GetSelGiftSlideNum(), giftData)
  if itemProp.isOwned then
    self:SetOperaMenuVisible(false)
    self.m_giftSelGiftOwnedTips:Show()
  else
    self:SetOperaMenuVisible(true)
    self.m_giftSelGiftOwnedTips:Hide()
  end
  for i = 1, #giftData.propData do
    local cell = self.m_giftSelGiftListView:cellAtIndex(i - 1)
    local check = self:GetChild("Check", cell)
    local buyNum = self:GetChild("BuyNum", cell)
    if cell and #giftData.propData > 1 and itemSelIndex == i then
      check:Show()
      buyNum:Show()
      buyNum:SetText("+" .. self:GetSliderRealNum())
      self.m_curSelGiftItemBuyNum = buyNum
    elseif cell and itemSelIndex ~= i then
      buyNum:Hide()
      check:Hide()
    end
  end
end

function ShopGiftView:UpdateSelGiftTotalCost(curNum, price)
  local buyBtn = self:GetChild("BuyBtn", self.m_giftSelBuyGiftFrame)
  local priceTxt = self:GetChild("CoinNum", buyBtn)
  if priceTxt then
    price = price or self.price
    local str = tostring(price * curNum) .. " " .. GetS(3045)
    priceTxt:SetText(str)
  end
  local priceIcon = self:GetChild("CoinIcon", buyBtn)
  self:adjustTwoNodePosition(priceIcon, priceTxt, "right", "left", "ShopGiftSelBuyGiftFrameBuyBtn", "center", 4, 0)
end

function ShopGiftView:GetSelGiftDefaultIndex(propData)
  local index = 1
  for i = 1, #propData do
    local prop = propData[i]
    if not prop.isOwned then
      return i
    elseif prop.isOwned and propData[i + 1] then
      index = i + 1
    end
  end
  return index
end

function ShopGiftView:UpdatePrizeListView(data)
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

function ShopGiftView:UpdateSelGiftListView(data)
  local listWidth = self.m_giftSelGiftListView:GetRealWidth2()
  local listHeight = self.m_giftSelGiftListView:GetRealHeight2()
  self.m_giftSelGiftListView:initData(listWidth, listHeight + 80, 0, self.define.ListView.cellCountOfRow, false)
end

function ShopGiftView:UpdateSingleGiftView(giftdata)
  local itemProp = giftdata.propData[1]
  local name = self:GetChild("Name", self.m_giftSingleGiftView)
  local icon = self:GetChild("Icon", self.m_giftSingleGiftView)
  local ownNumTxt = self:GetChild("OwnNum", self.m_giftSingleGiftView)
  local buyNumTxt = self:GetChild("BuyNum", self.m_giftSingleGiftView)
  self.m_curSelGiftItemBuyNum = buyNumTxt
  SetItemIcon(icon, itemProp.id)
  self.selGiftItemProp = itemProp
  local itemDef = ItemDefCsv:get(itemProp.id)
  local hasNum = AccountManager:getAccountData():getAccountItemNum(itemProp.id)
  if itemDef then
    name:SetText(itemDef.Name)
    ownNumTxt:SetText(GetS(30276) .. "\239\188\154" .. hasNum)
    buyNumTxt:SetText("+" .. self:GetSliderRealNum())
  else
    itemDef:SetText("error")
  end
  standReportEvent("22", "SHOP_PREFERENCE_OPTIONALGIFT", "Choice", "view", {
    slot = 1,
    standby1 = string.format("%d_%d", itemProp.id, hasNum),
    standby2 = "0",
    standby3 = giftdata.giftid
  })
end

function ShopGiftView:BuyGiftLayout(num)
  for i = 1, num do
    local prop = self:GetChild("Prop" .. i, self.m_giftBuyGiftFrameList)
    prop:SetPoint("topright", "ShopGiftBuyGiftFrameDescListPlane", "topright", 2, 90 * (i - 1))
  end
  self.m_BuyGiftListWidth = self.m_giftBuyGiftFrameList:GetRealWidth2()
  self.m_BuyGiftListHeight = self.m_giftBuyGiftFrameList:GetRealHeight2()
  self.m_giftBuyGiftFrameListPlane:SetSize(self.m_BuyGiftListWidth, self.m_BuyGiftListHeight)
end

function ShopGiftView:UpdateBuyGiftPlaneHeight(num)
  local plane = self.m_giftBuyGiftFrameListPlane
  if num == 0 then
    plane:SetSize(self.m_BuyGiftListWidth, self.m_BuyGiftListHeight)
    return
  end
  if plane ~= nil and num ~= 0 then
    plane:SetSize(self.m_BuyGiftListWidth, num * 90)
  end
  self.m_giftBuyGiftFrameList:resetOffsetPos()
end

function ShopGiftView:UpdatePropItem(propList)
  if not propList or #propList == 0 then
    return
  end
  self:UpdateBuyGiftPlaneHeight(#propList)
  for i = 1, self.define.propMaxNum do
    local prop = self:GetChild("Prop" .. i, self.m_giftBuyGiftFrameList)
    if i <= #propList then
      prop:Show()
      prop:SetClientUserData(0, i)
      local data = propList[i]
      local icon = self:GetChild("Icon", prop)
      local name = self:GetChild("Name", prop)
      local nameStr = "\233\129\147\229\133\183\229\144\141\231\167\176"
      local itemDef = ItemDefCsv:get(data.propId)
      if itemDef then
        SetItemIcon(icon, data.propId)
        nameStr = itemDef.Name
      end
      if data.isOwned then
        name:SetText(string.format("%s X%d (%s)", nameStr, data.num, GetS(9206)))
        name:SetTextColor(1, 196, 16)
      else
        name:SetText(string.format("%s X%d", nameStr, data.num))
        name:SetTextColor(224, 220, 202)
      end
      icon:Show()
      name:Show()
    else
      prop:Hide()
    end
  end
end

function ShopGiftView:UpdateGiftCost(icon, costText, param, priceBg)
  local costType = param.pricetype
  local cost = param.price
  if param.disCountPrice then
    cost = param.disCountPrice
  end
  local costTypeDef = GetInst("UIManager"):GetCtrl("ShopGift").define.costType
  local costStyleDef = self.define.costStyle
  local iconsCfg = {
    [costTypeDef.coin] = {
      xml = "ui/mobile/texture2/common_icon.xml",
      name = "icon_coin"
    },
    [costTypeDef.bean] = {
      xml = "ui/mobile/texture2/common_icon.xml",
      name = "icon_minidou"
    }
  }
  if costType == self.define.costStyle.DirectBuy then
    print("testGfitDirectBuy param = ", param)
    local default_cost = "US$" .. string.format("%.2f", param.disCountPrice / 100)
    local gpInfo = self:GetLocalPayNumber()
    if self.define.GPCommodityInfoUsable and gpInfo.minicoin_15 then
      cost = gpInfo.minicoin_15
    else
      cost = default_cost
    end
    icon:Hide()
    if priceBg then
      costText:SetPoint("center", priceBg:GetName(), "center", 0, 0)
    end
  else
    icon:SetTextureHuiresXml(iconsCfg[costType].xml)
    icon:SetTexUV(iconsCfg[costType].name)
  end
  costText:SetText(cost)
end

function ShopGiftView:downloadIconPng(iconName, url)
  local szFilepath = g_download_root .. "shopgift_" .. ns_advert.func.trimUrlFile(url) .. "_"
  getglobal(iconName):Hide()
  
  local function downloadPng_cb(global_name)
    print("ShopGiftView:downloadIconPng finish", global_name, szFilepath)
    if self.m_downloadUrlList[global_name] then
      getglobal(global_name):SetTexture(szFilepath, true)
      getglobal(global_name):Show()
      self.m_downloadUrlList[global_name] = nil
    end
  end
  
  if not self.m_downloadUrlList then
    self.m_downloadUrlList = {}
  end
  self.m_downloadUrlList[iconName] = url
  ns_http.func.downloadPng(url, szFilepath, nil, iconName, downloadPng_cb)
end

function ShopGiftView:getSlideNum()
  local value = self.m_Slide:GetValue()
  local step = self.m_Slide:GetValueStep()
  local num = value / step
  return math.floor(num)
end

function ShopGiftView:GetSliderRealNum()
  return self.m_giftSelSlider:GetValue()
end

function ShopGiftView:GetSelGiftSlideNum()
  local value = self.m_giftSelSlider:GetValue()
  local step = self.m_giftSelSlider:GetValueStep()
  local num = value / step
  return math.floor(num)
end

function ShopGiftView:updateSlideNum(curNum, ignoreCost, param)
  if self.curGiftData then
    param = self.curGiftData
  end
  if not curNum then
    return
  end
  if curNum < 1 or curNum > self.maxBuyNum then
    return
  end
  self.m_Slide:SetValue(curNum * self.m_Slide:GetValueStep())
  self:updateGiftNumText(curNum)
  if not ignoreCost then
    self:updateGiftTotalCost(curNum, param)
  end
  self:updateSlideSize()
end

function ShopGiftView:updateGiftNumText(text)
  local num = self:GetChild("Num", self.m_giftBuyLotteryGiftFrame)
  num:SetText(GetS(71043, text))
  self:updateNumMsgPosition()
end

function ShopGiftView:GetLotteryGiftExtraNum()
  if self.buy_can_add and self.buy_can_add > 0 then
    return math.floor(self:getSlideNum() / self.buy_can_add) * self.buy_add
  else
    return 0
  end
end

function ShopGiftView:updateNumMsgPosition()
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

function ShopGiftView:ShowAdFrame(ad_position)
  ad_position = ad_position or self.define.adFrame.adPosition
  local giftAdFrame = getglobal("ShopGiftAdFrame")
  local desc = self:GetChild("Desc", giftAdFrame)
  desc:SetText(GetS(30098), 224, 220, 202)
  local actorView = self:GetChild("View", giftAdFrame)
  actorView:playActorAnim(self.define.adFrame.animId, 0)
  actorView:stopEffect(self.define.adFrame.effect.stopId, 0)
  actorView:addBackgroundEffect(self.define.adFrame.effect.path, self.define.adFrame.effect.posX, self.define.adFrame.effect.posY, self.define.adFrame.effect.posZ)
  GetMusicManager():PlaySound2D(self.define.adFrame.sound, 1)
  giftAdFrame:Show()
  local _, id = t_ad_data.getWatchADIDAndType(ad_position)
  statisticsGameEventNew(1300, id or "", ad_position, "", "", "", GetCurrentCSRoomId())
  AD_StandReportEventShow("0", ad_position)
end

function ShopGiftView:HideAdFrame()
  getglobal("ShopGiftAdFrame"):Hide()
end

function ShopGiftView:updateGiftTotalCost(curNum, param)
  local buyBtn = self:GetChild("BuyBtn", self.m_giftBuyLotteryGiftFrame)
  local priceTxt = self:GetChild("CoinNum", buyBtn)
  local discountDesc = self:GetChild("DiscountDesc", buyBtn)
  local price = self.price
  if param and param.disCountPrice then
    price = param.disCountPrice
    self.price = price
  end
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
  print("testGfitDirectBuy show price center", self.define.costStyle)
  if param and self.define.costStyle.DirectBuy == param.pricetype then
    priceIcon:Hide()
    local costStr = string.format("US$%.2f%s", price * curNum / 100, GetS(3045))
    local gpInfo = self:GetLocalPayNumber()
    if gpInfo and IsUseGooglePlayGoods() and gpInfo.minicoin_15 then
      costStr = string.format("%s%s", gpInfo.minicoin_15, GetS(3045))
    end
    priceTxt:SetText(costStr)
    absWdith = priceTxt:GetTextExtentWidth(priceTxt:GetText())
    scale = UIFrameMgr:GetScreenScale()
    txtWidth = absWdith / scale
    offsetX = (parentWidth - txtWidth - interval) / 2
    priceTxt:SetPoint("left", "ShopGiftLotteryGiftFrameBuyBtn", "left", offsetX, 0)
  end
  print("curnum===", curNum)
  if param and param.discountNum then
    self.discountNum = param.discountNum
    self.totalPrice = param.price
    self:UpdateDiscountPriceNum(param.price, param.discountNum, curNum, discountDesc)
  elseif self.price and self.totalPrice then
    self:UpdateDiscountPriceNum(self.totalPrice, self.discountNum, curNum, discountDesc)
  end
end

function ShopGiftView:UpdateDiscountPriceNum(totalPrice, discountNum, curNum, discountDesc)
  local discDescTxt = string.format("(%s-%s)", totalPrice * curNum, discountNum * curNum)
  if 0 < discountNum then
    discountDesc:SetText(discDescTxt)
  else
    discountDesc:SetText("")
  end
end

function ShopGiftView:updatePrizeCell(tableview, idx, data)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "ShopGiftLotteryGiftFramePrizeListItem" .. uiidx, "LotteryPrizeTemplate", "ShopGiftLotteryGiftFramePrizeList")
  else
    cell:Show()
  end
  cell:Show()
  self:updatePrizeItem(cell, idx + 1, data)
  return cell
end

function ShopGiftView:updatePrizeItem(cell, idx, data)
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
    if data.count then
      nameStr = nameStr .. "*" .. data.count
    end
    name:SetText(nameStr)
  else
    itemDef:SetText("error")
  end
  if data.tag and 0 < data.tag then
    flagBkg:Show()
    flagText:Show()
    flagBkg:SetTexUV(self.define.tagCfg[data.tag].back or "")
    flagText:SetText(self.define.tagCfg[data.tag].text or "")
  else
    flagBkg:Hide()
    flagText:Hide()
  end
  if data.isOwned then
    ownBkg:Show()
    ownText:Show()
  else
    ownBkg:Hide()
    ownText:Hide()
  end
end

function ShopGiftView:calCanBuyMaxNum(giftData)
  local MAX_LIMIT_NUM = 20
  if giftData.limittime and giftData.limittime > 0 then
    MAX_LIMIT_NUM = giftData.limit - giftData.limitUsed
    MAX_LIMIT_NUM = 20 < MAX_LIMIT_NUM and 20 or MAX_LIMIT_NUM
  end
  self.price = giftData.price
  if giftData.disCountPrice then
    self.price = giftData.disCountPrice
  end
  if 0 < giftData.price then
    self.maxBuyNum = MAX_LIMIT_NUM
    self.m_Slide:SetValueStep(1)
    self.m_Slide:SetMinValue(0)
    self.m_Slide:SetMaxValue(self.maxBuyNum)
  else
    self.m_Slide:SetMinValue(0)
    self.maxBuyNum = 0
    self.m_Slide:SetValueStep(1000)
  end
end

function ShopGiftView:updateSlideSize()
  local pro = self:GetChild("VolumeBkg1", self.m_Slide)
  local bkg = self:GetChild("VolumeBkg", self.m_Slide)
  if pro and bkg then
    local ratio = self.m_Slide:GetValue() / self.m_Slide:GetMaxValue()
    local width = math.floor(bkg:GetWidth() * ratio)
    pro:ChangeTexUVWidth(width)
    pro:SetWidth(width)
  end
end

function ShopGiftView:adjustTwoNodePosition(n1, n2, a1, a2, parentName, pa, pid, yOffset)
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

function ShopGiftView:MaxSelGiftSlideNum(data, max)
  self:UpdateSelGiftSliderNum(max, data)
end

function ShopGiftView:UpdateSelGiftSliderNum(curNum, data)
  if not curNum then
    return
  end
  local stepNum = self.m_giftSelSlider:GetValueStep()
  local realItemNum = curNum * stepNum
  if realItemNum < 1 or realItemNum > self.m_giftSelSlider:GetMaxValue() then
    return
  end
  self.m_giftSelSlider:SetValue(realItemNum)
  local price = data.propData[self.m_selGiftItemIndex].price
  self:UpdateSelGiftNumText(realItemNum)
  self:UpdateSelGiftTotalCost(realItemNum, price)
  if self.m_curSelGiftItemBuyNum then
    self.m_curSelGiftItemBuyNum:SetText("+" .. realItemNum)
  end
end

function ShopGiftView:UpdateSelGiftNumText(text)
  self.m_giftSelGiftBuyNum:SetText(tostring(text))
end

function ShopGiftView:UpdateSelGiftCell(tableview, idx, data)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.m_giftSelGiftListView:GetName() .. "Item" .. uiidx
    local templateName = "ShopSelGiftPropTemplate"
    local tableViewName = self.m_giftSelGiftListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  else
    cell:Show()
  end
  cell:Show()
  self:updateSelGiftItem(cell, idx + 1, data)
  return cell
end

function ShopGiftView:updateSelGiftItem(cell, idx, data)
  if not (cell and data) or idx < 0 then
    return
  end
  local icon = self:GetChild("Icon", cell)
  local name = self:GetChild("Name", cell)
  local ownTxt = self:GetChild("OwnNum", cell)
  SetItemIcon(icon, data.propId)
  local itemDef = ItemDefCsv:get(data.propId)
  if itemDef then
    local hasNum = AccountManager:getAccountData():getAccountItemNum(data.propId)
    name:SetText(itemDef.Name)
    ownTxt:SetText(GetS(30276) .. "\239\188\154" .. hasNum)
  else
    itemDef:SetText("error")
  end
end

function ShopGiftView:showShopLotteryGiftFragments(param)
  local fragmentsNum = self:GetChild("FragmentsNum", self.m_giftBuyLotteryGiftFrame)
  if param.Progress and next(param.Progress) then
    local fragmentsType = tonumber(param.Progress[1])
    local fragmentsID = tonumber(param.Progress[2])
    local fragmentsItemID = tonumber(param.Progress[3])
    local fragmentsHorselevel = {}
    if fragmentsType == 2 and param.Progress[4] then
      local fragmentslevelData = split(param.Progress[4], "_")
      for k, v in ipairs(fragmentslevelData) do
        table.insert(fragmentsHorselevel, k, tonumber(v))
      end
    end
    local showText = ""
    if fragmentsType and fragmentsID then
      fragmentsNum:Show()
      if fragmentsType == 1 then
        local skinTime = AccountManager:getAccountData():getSkinTime(fragmentsID)
        local skinDef = GetInst("ShopDataManager"):GetSkinDefById(fragmentsID)
        if skinDef then
          if skinTime == -1 then
            showText = table.concat({
              skinDef.Name,
              ": #ce8671b",
              GetS(8008),
              "#n"
            })
          else
            local hasNum = AccountManager:getAccountData():getAccountItemNum(fragmentsItemID)
            local unlockNum = skinDef.Price[2] or 0
            local curNum = table.concat({
              hasNum,
              "#n/",
              unlockNum
            })
            showText = table.concat({
              skinDef.Name,
              ": #ce8671b",
              curNum
            })
          end
        end
      elseif fragmentsType == 2 then
        local level = AccountManager:getAccountData():getHorseLevel(fragmentsID)
        if level == -1 then
          level = 0
        end
        if next(fragmentsHorselevel) and fragmentsHorselevel[1] and fragmentsHorselevel[2] then
          local nextLevel = level + 1
          if nextLevel < fragmentsHorselevel[1] then
            showText = GetS(71051)
          elseif nextLevel > fragmentsHorselevel[2] then
            local monsterDef = MonsterCsv:get(fragmentsID + level)
            if monsterDef then
              showText = table.concat({
                monsterDef.Name,
                ": #ce8671b",
                GetS(8008),
                "#n"
              })
            end
          else
            local monsterDef = MonsterCsv:get(fragmentsID + nextLevel)
            local hasNum = AccountManager:getAccountData():getAccountItemNum(fragmentsItemID)
            local unlockNum = 0
            local horseDef = DefMgr:getStoreHorseByID(fragmentsID + nextLevel)
            if horseDef then
              unlockNum = horseDef.UnlockNum
            end
            local curNum = table.concat({
              hasNum,
              "#n/",
              unlockNum
            })
            if monsterDef then
              showText = table.concat({
                monsterDef.Name,
                ": #ce8671b",
                curNum
              })
            end
          end
        end
      end
      fragmentsNum:SetText(showText)
    else
      fragmentsNum:Hide()
    end
  else
    fragmentsNum:Hide()
  end
end

function ShopGiftView:updateShopLotteryGiftLuckVal(param)
  local giftID = param.giftid
  local islucky = param.showluck
  local luckyValMax = 0
  if param.detail and param.detail.luckylimit then
    luckyValMax = param.detail.luckylimit[2] or 100
  end
  local luckyVal = GetInst("ShopDataManager"):GetUserLotteryGiftLucky(giftID)
  if islucky == 0 then
    self.lotteryGiftLuckFrame:Hide()
  elseif luckyVal and type(luckyVal) == "number" then
    luckyVal = luckyValMax < luckyVal and luckyValMax or luckyVal
    self.lotteryGiftLuckFrame:Show()
    self.lotteryGiftFrameLuckVal:SetText(luckyVal)
    local percent = luckyVal / luckyValMax
    local width = percent * 190
    self.lotteryGiftFrameLuckValBg:SetWidth(width)
  else
    self.lotteryGiftLuckFrame:Hide()
  end
end

function ShopGiftView:showShopLotteryGiftLuckValTips()
  self.lotteryGiftFrameTips:Show()
  self.lotteryGiftFrameTipsClickArea:Show()
end

function ShopGiftView:hideShopLotteryGiftLuckValTips()
  self.lotteryGiftFrameTips:Hide()
  self.lotteryGiftFrameTipsClickArea:Hide()
end
