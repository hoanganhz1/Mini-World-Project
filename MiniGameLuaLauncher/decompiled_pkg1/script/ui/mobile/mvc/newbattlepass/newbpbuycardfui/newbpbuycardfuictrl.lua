local NewBPBuyCardFuiCtrl = Class("NewBPBuyCardFuiCtrl", ClassList.UIBaseCtrl)

function NewBPBuyCardFuiCtrl:init(param)
  self.model:init(param)
  self.view:init(param)
  self.define = {GPCommodityInfoUsable = false}
  self.bpCardIndex = GetInst("NewBattlePassPay").bpCardIndex
end

function NewBPBuyCardFuiCtrl:Create(param)
  return ClassList.NewBPBuyCardFuiCtrl.new(param)
end

function NewBPBuyCardFuiCtrl:onShow()
  local bHasCard = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveCard()
  if bHasCard then
    self:BuyBPCardSucc()
    return
  end
  self.view:Refresh()
  standReportEvent("55", "NEW_BP_BUYBP", "-", "view", {standby1 = 0})
  standReportEvent("55", "NEW_BP_BUYBP", "Close", "view", {standby1 = 0})
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "view", {standby1 = 18, standby2 = 0})
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "view", {standby1 = 68, standby2 = 1})
end

function NewBPBuyCardFuiCtrl:Refresh()
  self.super.Refresh(self)
  self:AddEventListener()
end

function NewBPBuyCardFuiCtrl:Reset()
  self.super.Reset(self)
  self:RemoveEventListener()
end

function NewBPBuyCardFuiCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.close_btn, UIEventType_Click, self.CloseBtn_OnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.buy_btn, UIEventType_Click, self.BuyCard_OnClicked, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.level_up_buy_btn, UIEventType_Click, self.BuyCardLevel_OnClicked, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.level_up_reward_list, UIEventType_ClickItem, self.LevelUpRewardItemClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.buy_reward_list, UIEventType_ClickItem, self.BuyRewardItemClick, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.buy_get_list, "GList.itemRenderer", self.RenderBuyGetItem, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.buy_reward_list, "GList.itemRenderer", self.RenderBuyRewardItem, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.level_up_get_list, "GList.itemRenderer", self.RenderLevelUpGetItem, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.level_up_reward_list, "GList.itemRenderer", self.RenderLevelUpRewardItem, self)
end

function NewBPBuyCardFuiCtrl:CloseBtn_OnClick()
  standReportEvent("55", "NEW_BP_BUYBP", "Close", "click", {standby1 = 0})
  self:CloseBPCard()
end

function NewBPBuyCardFuiCtrl:BuyCardLevel_OnClicked()
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "click", {standby1 = 68, standby2 = 1})
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  GetInst("NewBattlePassPay"):SetChargeCallback(function(pbCardCfg)
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "purchase_succeed", {standby1 = 68, standby2 = 1})
    self:BuyBPCardSucc()
  end, function(code)
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "purchase_failed", {standby1 = 68, standby2 = 1})
    self:BuyBPCardFail(code)
  end)
  if GetInst("NewBattlePassPay"):EnableCashBuy() then
    GetInst("NewBattlePassPay"):BuyPBCardAndLvPkg()
  else
    local code = GetInst("NewBattlePassPay"):BattlePassPayByMiniCoin(2)
    print("albert bp1  buy ok", code)
  end
end

function NewBPBuyCardFuiCtrl:BuyBPCardSucc()
  ShowGameTips(GetS(545))
  NewBattlePass_BuyBPCardSuccessCallBack()
  self:CloseBPCard()
end

function NewBPBuyCardFuiCtrl:BuyBPCardFail(code)
  local resultStr = GetS(9287)
  if code then
    resultStr = resultStr .. "(" .. tostring(code) .. ")"
  end
  ShowGameTips(resultStr)
end

function NewBPBuyCardFuiCtrl:BuyCard_OnClicked()
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "click", {standby1 = 18, standby2 = 0})
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  GetInst("NewBattlePassPay"):SetChargeCallback(function(pbCardCfg)
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "purchase_succeed", {standby1 = 18, standby2 = 0})
    self:BuyBPCardSucc()
  end, function(code)
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "purchase_failed", {standby1 = 18, standby2 = 0})
    self:BuyBPCardFail(code)
  end)
  if GetInst("NewBattlePassPay"):EnableCashBuy() then
    GetInst("NewBattlePassPay"):BuyPBCardOnly()
  else
    local code = GetInst("NewBattlePassPay"):BattlePassPayByMiniCoin(1)
    print("albert bp1  buy ok", code)
  end
end

function NewBPBuyCardFuiCtrl:CloseBPCard()
  GetInst("MiniUIManager"):CloseUI("NewBPBuyCardFuiAutoGen")
end

function NewBPBuyCardFuiCtrl:RenderBuyRewardItem(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderBuyRewardItem(item, idx)
end

function NewBPBuyCardFuiCtrl:RenderBuyGetItem(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderBuyGetItem(item, idx)
end

function NewBPBuyCardFuiCtrl:RenderLevelUpRewardItem(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderLevelUpRewardItem(item, idx)
end

function NewBPBuyCardFuiCtrl:RenderLevelUpGetItem(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderLevelUpGetItem(item, idx)
end

function NewBPBuyCardFuiCtrl:LevelUpRewardItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
end

function NewBPBuyCardFuiCtrl:BuyRewardItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
end

function NewBPBuyCardFuiCtrl:AddEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function NewBPBuyCardFuiCtrl:RemoveEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function NewBPBuyCardFuiCtrl:OnImgDownLoad()
  self.view:OnImgDown()
end

function BP_AskForCardLevel_OnClicked()
  local pbInfo = GetInst("NewBattlePassPay"):GetBPCardAndLvPkgCfg()
  GetInst("UIManager"):Open("ShopAskForGift", {
    itemId = pbInfo.itemId,
    itemName = pbInfo.name,
    Cost = pbInfo.price,
    code = pbInfo.code
  })
  standReportEvent("55", "NEW_BP_BUYBP", "Friend_pay", "click", {
    standby1 = pbInfo.price,
    standby2 = 1
  })
end

function BP_AskForCard_OnClicked()
  local pbInfo = GetInst("NewBattlePassPay"):GetBPCardCfg()
  GetInst("UIManager"):Open("ShopAskForGift", {
    itemId = pbInfo.itemId,
    itemName = pbInfo.name,
    Cost = pbInfo.price,
    code = pbInfo.code
  })
  standReportEvent("55", "NEW_BP_BUYBP", "Friend_pay", "click", {
    standby1 = pbInfo.price,
    standby2 = 0
  })
end

local rewardCfg = {
  Payment_gear = 1,
  GoodsItem = 27203,
  Count = 1,
  sort = 1,
  SeasonId = 18
}
