local NewBPBuyLevelCtrl = Class("NewBPBuyLevelCtrl", ClassList.UIBaseCtrl)

function NewBPBuyLevelCtrl:Create(param)
  return ClassList.NewBPBuyLevelCtrl.new(param)
end

function NewBPBuyLevelCtrl:Init(param)
end

function NewBPBuyLevelCtrl:Start()
end

function NewBPBuyLevelCtrl:Refresh()
  self:SetRoleTexture()
  self.model:Refresh()
  local bPurchase_level = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveLevel()
  self.view:RefreshView(bPurchase_level)
  local listData = {
    pack = self.model:FilterRangeReward(self.model:GetCurrentLevel(), self.model:GetPackLevel()),
    level = self.model:FilterRangeReward(self.model:GetCurrentLevel(), 1)
  }
  self.view:RefreshList(listData)
  self.view:SetBuyPackContentTextCurLevelText(self.model:GetCurrentLevel(), self.model:GetPackLevel())
  self.view:SetBuyLevelContentTextCurLevelText(self.model:GetCurrentLevel(), 1)
  self.view:SetBuyCountText(1)
  local upCost = 1 * self.model:GetLevelCost()
  self.view:SetLevelBtnText(upCost)
  self.view:Refresh()
  standReportEvent("55", "NEW_BP_BUYBP", "-", "view", {standby1 = 1})
  standReportEvent("55", "NEW_BP_BUYBP", "Close", "view", {standby1 = 1})
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "view", {standby1 = 25, standby2 = 3})
  if not bPurchase_level then
    standReportEvent("55", "NEW_BP_BUYBP", "Price", "view", {standby1 = 50, standby2 = 2})
  end
  self.bpCardIndex = GetInst("NewBattlePassPay").bpCardIndex
end

function NewBPBuyLevelCtrl:Reset()
end

function NewBPBuyLevelCtrl:RegisterEvent(eventName)
end

function NewBPBuyLevelCtrl:UnRegisterEvent(eventName)
end

function NewBPBuyLevelCtrl:HandleEvent()
end

function NewBPBuyLevelCtrl:CloseBtn_OnClick()
  standReportEvent("55", "NEW_BP_BUYBP", "Close", "click", {standby1 = 1})
  self:CloseBPLevel()
end

function NewBPBuyLevelCtrl:SetRoleTexture()
  local textureName = self.model:GetBuyCardRoleTextureName()
  self.view:SetRoleTexture(textureName.BuyExpPic)
end

function NewBPBuyLevelCtrl:LevelSub_OnClicked()
  if self.model:GetUpLevel() <= 1 then
    return
  end
  self.model:UpLevelSub()
  self:UpdateViewContent()
end

function NewBPBuyLevelCtrl:LevelAdd_OnClicked()
  self.model:UpLevelAdd()
  self:UpdateViewContent()
end

function NewBPBuyLevelCtrl:UpdateViewContent()
  self.view:SetBuyCountText(self.model:GetUpLevel())
  local upCost = self.model:GetUpLevel() * self.model:GetLevelCost()
  self.view:SetLevelBtnText(upCost)
  self.view:SetBuyLevelContentTextCurLevelText(self.model:GetCurrentLevel(), self.model:GetUpLevel())
  local listData = self.model:FilterRangeReward(self.model:GetCurrentLevel(), self.model:GetUpLevel())
  self.view:RefreshLevelList(listData)
end

function NewBPBuyLevelCtrl:BuyPack_OnClicked()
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
    self:CloseBPLevel()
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
    local code = GetInst("NewBattlePassPay"):BattlePassPayByMiniCoin(self.bpCardIndex.BP_LEVEL_UP)
    print("albert bp1  buy ok", code)
  end
end

function NewBPBuyLevelCtrl:BuyLevel_OnClicked()
  local upLevel = self.model:GetUpLevel()
  local upLevelCost = self.model:GetUpLevel() * self.model:GetLevelCost()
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
    self:CloseBPLevel()
  end, upLevel, upLevelCost)
end

function NewBPBuyLevelCtrl:getLevelUpAwardExp(level)
  local getExp
  local NBPDataMgr = GetInst("NewBattlePassDataManager")
  local curlevel = self.model:GetCurrentLevel()
  local curLevelExp = NBPDataMgr:GetExpByLevel(NBPDataMgr:GetCurSeasonBPConfExp(), curlevel)
  local targetLevelExp = NBPDataMgr:GetExpByLevel(NBPDataMgr:GetCurSeasonBPConfExp(), curlevel + level)
  getExp = targetLevelExp - curLevelExp
  return getExp
end

function NewBPBuyLevelCtrl:CloseBPLevel()
  GetInst("UIManager"):Close(self.define.uiName)
end

function NewBPBuyLevelCtrl:AskForLvPkg_OnClicked()
  local pbInfo = GetInst("NewBattlePassPay"):GetBPLvPkgCfg()
  GetInst("UIManager"):Open("ShopAskForGift", {
    itemId = pbInfo.itemId,
    itemName = pbInfo.name,
    Cost = pbInfo.price,
    code = pbInfo.code
  })
  standReportEvent("55", "NEW_BP_BUYBP", "Friend_pay", "click", {
    standby1 = pbInfo.price,
    standby2 = 2
  })
end
