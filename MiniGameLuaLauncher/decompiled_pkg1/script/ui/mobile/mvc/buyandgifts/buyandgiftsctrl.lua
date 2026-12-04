local BuyAndGiftsCtrl = Class("BuyAndGiftsCtrl", ClassList.UIBaseCtrl)

function BuyAndGiftsCtrl:Create(param)
  return ClassList.BuyAndGiftsCtrl.new(param)
end

function BuyAndGiftsCtrl:Init(param)
  self.param = param
  self.define = {}
  self.define.uiName = string.gsub(self.className, "Ctrl", "")
  self.event = {}
  local gamblingItemDef = ItemDefCsv:get(12751)
  local fruitItemDef = ItemDefCsv:get(12752)
  local paramCfg = {
    firework_gambling = {
      head_title = GetS(30222),
      center_miniIcon = "items/icon12751.png",
      center_tipsIcon = "items/icon10010.png",
      center_name = gamblingItemDef.Name,
      center_tips = GetS(30212),
      center_desc = gamblingItemDef.Desc,
      autobuyText = GetS(30213),
      tips = GetS(30215),
      price = 20,
      buyMoreTimes = 5,
      itemid = 12751,
      giftItemid = 10010
    },
    firework_fruit = {
      head_title = GetS(30223),
      center_miniIcon = "items/icon12752.png",
      center_tipsIcon = "items/icon10012.png",
      center_name = fruitItemDef.Name,
      center_tips = GetS(30219),
      center_desc = fruitItemDef.Desc,
      autobuyText = GetS(30220),
      tips = GetS(30221),
      price = 20,
      buyMoreTimes = 10,
      itemid = 12752,
      giftItemid = 10012
    }
  }
  self.paramCfg = paramCfg
end

function BuyAndGiftsCtrl:Start()
  self.model:SetIncomingParam(self.param)
  self:AddGameEvent()
end

function BuyAndGiftsCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
end

function BuyAndGiftsCtrl:HandleEvent()
  local eventName = arg1
  if eventName == "GIE_MINICOIN_CHANGE" and self.view.root:IsShown() then
    local num = AccountManager:getAccountData():getMiniCoin()
    self.view.hasMiniNum:SetText("\195\151" .. num)
  end
end

function BuyAndGiftsCtrl:Refresh()
  local switchTickVisible = false
  local frameType = self.model:GetIncomingParam()
  if frameType == "firework_gambling" then
    if getkv("autoBuyFireworkGambling") == 1 then
      switchTickVisible = true
    end
  elseif frameType == "firework_fruit" and getkv("autoBuyFireworkFruit") == 1 then
    switchTickVisible = true
  end
  self.view:RefreshFrame(self.paramCfg[frameType], switchTickVisible, frameType)
end

function BuyAndGiftsCtrl:Reset()
end

function BuyAndGiftsCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function BuyAndGiftsCtrl:CenterFrameClicked()
end

function BuyAndGiftsCtrl:BuyOneBtnClicked()
  local frameType = self.model:GetIncomingParam()
  if frameType == "firework_gambling" then
    standReportEvent(22, "SHOP_FIREWORKS_BUY", "Buy1Time", "click")
  elseif frameType == "firework_fruit" then
  end
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local cfg = self.paramCfg[frameType]
  local needMini = cfg.price
  local itemid = cfg.itemid
  local itemName = ItemDefCsv:get(itemid).Name
  local giftItemid = cfg.giftItemid
  local giftName = ItemDefCsv:get(giftItemid).Name
  if minicoinNum >= needMini then
    if AccountManager:getAccountData():notifyServerConvertMiniItem(needMini, itemid) == 0 then
      ShowGameTips(GetS(30224, itemName .. "\195\151 1", giftName .. "\195\151 1"), 3)
      if frameType == "firework_gambling" then
        standReportEvent(22, "SHOP_FIREWORKS_BUY", "Buy1Time", "purchase_succeed")
        ActivityTriggerReportEvent(2002, 1)
      elseif frameType == "firework_fruit" then
        ActivityTriggerReportEvent(3002, 1)
      end
    elseif frameType == "firework_gambling" then
      standReportEvent(22, "SHOP_FIREWORKS_BUY", "Buy1Time", "purchase_failed")
    elseif frameType == "firework_fruit" then
    end
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(3597, lackNum)
    StoreMsgBox(1, text, GetS(456), -1, lackNum, needMini)
    if RechargeSrc ~= nil and RechargeStr ~= nil then
      SetOpenStoreMsgBoxSrc(RechargeSrc, RechargeStr)
      RechargeSrc = nil
      RechargeStr = nil
    end
    getglobal("StoreMsgboxFrame"):SetClientUserData(0, cost)
    getglobal("StoreMsgboxFrame"):SetClientString("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
  end
end

function BuyAndGiftsCtrl:BuyMoreBtnClicked()
  local frameType = self.model:GetIncomingParam()
  if frameType == "firework_gambling" then
    standReportEvent(22, "SHOP_FIREWORKS_BUY", "Buy5Times", "click")
  elseif frameType == "firework_fruit" then
  end
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local cfg = self.paramCfg[frameType]
  local needMini = cfg.price * cfg.buyMoreTimes
  local itemid = cfg.itemid
  local itemName = ItemDefCsv:get(itemid).Name
  local giftItemid = cfg.giftItemid
  local giftName = ItemDefCsv:get(giftItemid).Name
  if minicoinNum >= needMini then
    if AccountManager:getAccountData():notifyServerConvertMiniItem(needMini, itemid) == 0 then
      ShowGameTips(GetS(30224, itemName .. "\195\151 " .. cfg.buyMoreTimes, giftName .. "\195\151 " .. cfg.buyMoreTimes), 3)
      if frameType == "firework_gambling" then
        standReportEvent(22, "SHOP_FIREWORKS_BUY", "Buy5Times", "purchase_succeed")
        ActivityTriggerReportEvent(2002, 5)
      elseif frameType == "firework_fruit" then
        ActivityTriggerReportEvent(3002, 5)
      end
    elseif frameType == "firework_gambling" then
      standReportEvent(22, "SHOP_FIREWORKS_BUY", "Buy5Times", "purchase_failed")
    elseif frameType == "firework_fruit" then
    end
  else
    local lackNum = needMini - minicoinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(3597, lackNum)
    StoreMsgBox(1, text, GetS(456), -1, lackNum, needMini)
    if RechargeSrc ~= nil and RechargeStr ~= nil then
      SetOpenStoreMsgBoxSrc(RechargeSrc, RechargeStr)
      RechargeSrc = nil
      RechargeStr = nil
    end
    getglobal("StoreMsgboxFrame"):SetClientUserData(0, cost)
    getglobal("StoreMsgboxFrame"):SetClientString("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
  end
end

function BuyAndGiftsCtrl:AutoBuySwitch()
  local tick = getglobal(this:GetName() .. "Tick")
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
  local frameType = self.model:GetIncomingParam()
  if tick:IsShown() then
    if frameType == "firework_gambling" then
      setkv("autoBuyFireworkGambling", 1)
      standReportEvent(22, "SHOP_FIREWORKS_BUY", "AutoPurchase", "click", {standby1 = 1})
    elseif frameType == "firework_fruit" then
      setkv("autoBuyFireworkFruit", 1)
    end
  elseif frameType == "firework_gambling" then
    setkv("autoBuyFireworkGambling", 0)
    standReportEvent(22, "SHOP_FIREWORKS_BUY", "AutoPurchase", "click", {standby1 = 0})
  elseif frameType == "firework_fruit" then
    setkv("autoBuyFireworkFruit", 0)
  end
end
