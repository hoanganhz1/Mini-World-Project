local BuyAndGiftsView = Class("BuyAndGiftsView", ClassList.UIBaseView)

function BuyAndGiftsView:Create(param)
  return ClassList.BuyAndGiftsView.new(param)
end

function BuyAndGiftsView:Init(param)
  self.root = getglobal(param.define.uiName)
  self.define = param.define
  self.hasMiniNum = getglobal("BuyAndGiftsHasMiniNum")
  self.tips = getglobal("BuyAndGiftsTips")
  self.autoBuyText = getglobal("BuyAndGiftsAutoUseCoinTitle")
  self.autoBuySwitchTick = getglobal("BuyAndGiftsAutoBuySwitchTick")
  self.headTitle = getglobal("BuyAndGiftsHeadTitle")
  self.centerFrameMiniIcon = getglobal("BuyAndGiftsCenterFrameMiniIcon")
  self.centerFrameTipsIcon = getglobal("BuyAndGiftsCenterFrameTipsIcon")
  self.centerFrameName = getglobal("BuyAndGiftsCenterFrameName")
  self.centerFrameTips = getglobal("BuyAndGiftsCenterFrameTips")
  self.centerFrameDesc = getglobal("BuyAndGiftsCenterFrameDesc1")
  self.centerFrameIcon = getglobal("BuyAndGiftsCenterFrameIcon")
  self.centerFrameTag = getglobal("BuyAndGiftsCenterFrameTag")
  self.centerFrameTagName = getglobal("BuyAndGiftsCenterFrameTagName")
  self.centerFrameCurrencyIcon = getglobal("BuyAndGiftsCenterFrameCurrencyIcon")
  self.centerFrameCost = getglobal("BuyAndGiftsCenterFrameCost")
  self.buyAndGiftsBuyOneBtnCost = getglobal("BuyAndGiftsBuyOneBtnCost")
  self.buyAndGiftsBuyMoreBtnCost = getglobal("BuyAndGiftsBuyMoreBtnCost")
  self.buyAndGiftsBuyMoreBtnText = getglobal("BuyAndGiftsBuyMoreBtnText")
end

function BuyAndGiftsView:RefreshFrame(param, swichTickVisible, frameType)
  self.headTitle:SetText(param.head_title)
  self.centerFrameMiniIcon:SetTexture(param.center_miniIcon, true)
  self.centerFrameTipsIcon:SetTexture(param.center_tipsIcon, true)
  self.centerFrameName:SetText(param.center_name)
  self.centerFrameName:SetPoint("topleft", "BuyAndGiftsCenterFrame", "top", -195, 20)
  self.centerFrameTips:SetText(param.center_tips)
  self.centerFrameDesc:SetText(param.center_desc, 255, 253, 233)
  self.centerFrameIcon:Hide()
  self.centerFrameTag:Hide()
  self.centerFrameTagName:Hide()
  self.centerFrameCurrencyIcon:Hide()
  self.centerFrameCost:Hide()
  self.hasMiniNum:SetText("\195\151" .. AccountManager:getAccountData():getMiniCoin())
  self.autoBuyText:SetText(param.autobuyText)
  self.tips:SetText(param.tips)
  if ClientCurGame and ClientCurGame:isInGame() then
    self.tips:Hide()
  else
    self.tips:Show()
  end
  if swichTickVisible then
    self.autoBuySwitchTick:Show()
  else
    self.autoBuySwitchTick:Hide()
  end
  self.buyAndGiftsBuyOneBtnCost:SetText(param.price)
  self.buyAndGiftsBuyMoreBtnCost:SetText(param.price * param.buyMoreTimes)
  self.buyAndGiftsBuyMoreBtnText:SetText(GetS(30214, param.buyMoreTimes))
  if frameType == "firework_gambling" then
    standReportEvent(22, "SHOP_FIREWORKS_BUY", "-", "view")
    standReportEvent(22, "SHOP_FIREWORKS_BUY", "AutoPurchase", "view")
    standReportEvent(22, "SHOP_FIREWORKS_BUY", "Buy1Time", "view")
    standReportEvent(22, "SHOP_FIREWORKS_BUY", "Buy5Times", "view")
  elseif frameType == "firework_fruit" then
  end
end
