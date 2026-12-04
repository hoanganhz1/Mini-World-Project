local NewBPBuyLevelFuiCtrl = Class("NewBPBuyLevelFuiCtrl", ClassList.UIBaseCtrl)

function NewBPBuyLevelFuiCtrl:init(param)
  self.model:init(param)
  self.view:init(param)
  self.define = {GPCommodityInfoUsable = false}
  self.bpCardIndex = GetInst("NewBattlePassPay").bpCardIndex
end

function NewBPBuyLevelFuiCtrl:Create(param)
  return ClassList.NewBPBuyLevelFuiCtrl.new(param)
end

function NewBPBuyLevelFuiCtrl:onShow()
  self.view.ctrl = self
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local bigReward = self.model:FilterRangeReward(currentLevel, currentLevel + 40)
  self.view:OnShow(bigReward)
  self.model:OnStart()
  self.view:SetBuyLevel(self.model:GetCurrentBuyLevel())
  self:RefreshBuyReward()
  self.view:SetBigRewardLevel()
  local havaBuyPackage = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveLevel()
  MiniLog("havaBuyPackage is ", havaBuyPackage)
  self.view:SetHasBuyPackage(havaBuyPackage)
end

function NewBPBuyLevelFuiCtrl:RegisterUIEvents()
  MiniLog("NewBPBuyLevelFuiCtrl:RegisterUIEvents invoke ")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.close_btn, UIEventType_Click, self.CloseBtn_OnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.up_more_buy_btn, UIEventType_Click, self.UpMoreBuyBtn_OnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.up_buy_btn, UIEventType_Click, self.LevelBuyBtn_OnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.level_up_btn, UIEventType_Click, self.UpBtn_OnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.level_down_btn, UIEventType_Click, self.DownBtn_OnClick, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.up_more_reward_list, "GList.itemRenderer", self.RenderUpMoreRewardList, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.up_reward_list, "GList.itemRenderer", self.RenderUpRewardList, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.up_list, "GList.itemRenderer", self.RenderUpList, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.up_more_list, "GList.itemRenderer", self.RenderUpMoreList, self)
  MiniLog("NewBPBuyLevelFuiCtrl:RegisterUIEvents invoke complete")
end

function NewBPBuyLevelFuiCtrl:Refresh()
  self.super.Refresh(self)
  self:AddEventListener()
end

function NewBPBuyLevelFuiCtrl:Reset()
  self.super.Reset(self)
  self:RemoveEventListener()
end

function NewBPBuyLevelFuiCtrl:AddEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function NewBPBuyLevelFuiCtrl:RemoveEventListener()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.BattlePass_OnImgDownLoaded, self.OnImgDownLoad, self)
end

function NewBPBuyLevelFuiCtrl:OnImgDownLoad()
  self.view:OnImgDown()
end

function NewBPBuyLevelFuiCtrl:CloseBtn_OnClick()
  MiniLog("close btn on click ")
  GetInst("MiniUIManager"):CloseUI("NewBPBuyLevelFuiAutoGen")
end

function NewBPBuyLevelFuiCtrl:UpMoreBuyBtn_OnClick()
  self:BuyPack_OnClicked()
end

function NewBPBuyLevelFuiCtrl:LevelBuyBtn_OnClick()
  self:BuyLevel_OnClicked()
end

function NewBPBuyLevelFuiCtrl:DownBtn_OnClick()
  self.model:SetBuyLevelDown()
  self:RefreshBuyReward()
end

function NewBPBuyLevelFuiCtrl:UpBtn_OnClick()
  self.model:SetBuyLevelUp()
  self:RefreshBuyReward()
end

function NewBPBuyLevelFuiCtrl:RefreshBuyReward()
  self.view:SetBuyLevel(self.model:GetCurrentBuyLevel())
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local reward = self.model:FilterRangeReward(currentLevel, self.model:GetCurrentBuyLevel())
  self.model:SaveBuyCardList(self.view.bigReward)
  self.model:SaveCurrentLevelReward(reward)
  self.view.widgets.up_reward_list:setNumItems(#reward)
  self.view.widgets.up_list:setNumItems(#self.view.bigReward)
end

function NewBPBuyLevelFuiCtrl:RenderUpRewardList(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderUpRewardList(item, idx)
end

function NewBPBuyLevelFuiCtrl:RenderUpMoreRewardList(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderUpMoreRewardList(item, idx)
end

function NewBPBuyLevelFuiCtrl:RenderUpList(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderUpList(item, idx)
end

function NewBPBuyLevelFuiCtrl:RenderUpMoreList(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderUpMoreList(item, idx)
end

function NewBPBuyLevelFuiCtrl:BuyPack_OnClicked()
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "click", {standby1 = 50, standby2 = 2})
  local getExp = self:getLevelUpAwardExp(tonumber(StringDefCsv:get(70413)))
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local beforeLevel = BPDataMgr:GetBPPlayerCurLevel()
  GetInst("NewBattlePassPay"):SetUplevelExp(getExp)
  GetInst("NewBattlePassPay"):SetChargeCallback(function()
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "purchase_succeed", {standby1 = 50, standby2 = 2})
    ShowGameTips(GetS(545))
    NewBattlePass_BuyBPCardSuccessCallBack()
    local curLevel = BPDataMgr:GetBPPlayerCurLevel()
    if curLevel > beforeLevel and not getglobal("NewBPLevelUp"):IsShown() then
      GetInst("UIManager"):Open("NewBPLevelUp")
    end
    self:CloseBtn_OnClick()
  end, function(code)
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "purchase_failed", {standby1 = 50, standby2 = 2})
    local resultStr = GetS(9287)
    if code then
      resultStr = resultStr .. "(" .. tostring(code) .. ")"
    end
    ShowGameTips(resultStr)
  end)
  if GetInst("NewBattlePassPay"):EnableCashBuy() then
    GetInst("NewBattlePassPay"):BuyPBLvPkg()
  else
    local code = GetInst("NewBattlePassPay"):BattlePassPayByMiniCoin(3)
    print("albert bp1  buy ok", code)
  end
end

function NewBPBuyLevelFuiCtrl:BuyLevel_OnClicked()
  local upLevel = self.model:GetCurrentBuyLevel() - GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local upLevelCost = upLevel * 25
  local curMinioin = AccountManager:getAccountData():getMiniCoin()
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "click", {standby1 = upLevelCost, standby2 = 3})
  if upLevelCost > curMinioin then
    ShowGameTipsWithoutFilter(StringDefCsv:get(456))
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "purchase_failed", {standby1 = upLevelCost, standby2 = 3})
    return
  end
  local getExp = self:getLevelUpAwardExp(upLevel)
  ReqBattlePassMiniCoinsPurchaseLevel(function(data)
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "purchase_succeed", {standby1 = upLevelCost, standby2 = 3})
    NewBattlePass_AddExpSuccessCallBack(getExp)
    self:CloseBtn_OnClick()
  end, upLevel, upLevelCost)
end

function NewBPBuyLevelFuiCtrl:getLevelUpAwardExp(level)
  local getExp
  local NBPDataMgr = GetInst("NewBattlePassDataManager")
  local curlevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local curLevelExp = NBPDataMgr:GetExpByLevel(NBPDataMgr:GetCurSeasonBPConfExp(), curlevel)
  local targetLevelExp = NBPDataMgr:GetExpByLevel(NBPDataMgr:GetCurSeasonBPConfExp(), curlevel + level)
  getExp = targetLevelExp - curLevelExp
  return getExp
end
