local NewBPBuyCardCtrl = Class("NewBPBuyCardCtrl", ClassList.UIBaseCtrl)

function NewBPBuyCardCtrl:Create(param)
  return ClassList.NewBPBuyCardCtrl.new(param)
end

function NewBPBuyCardCtrl:Init(param)
  self.define.GPCommodityInfoUsable = false
  self.bpCardIndex = GetInst("NewBattlePassPay").bpCardIndex
end

function NewBPBuyCardCtrl:Start()
end

function NewBPBuyCardCtrl:Refresh()
  local bHasCard = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveCard()
  if bHasCard then
    self:BuyBPCardSucc()
    return
  end
  self:SetRoleTexture()
  self:SetViewText()
  self.view:Refresh()
  standReportEvent("55", "NEW_BP_BUYBP", "-", "view", {standby1 = 0})
  standReportEvent("55", "NEW_BP_BUYBP", "Close", "view", {standby1 = 0})
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "view", {standby1 = 18, standby2 = 0})
  standReportEvent("55", "NEW_BP_BUYBP", "Price", "view", {standby1 = 68, standby2 = 1})
end

function NewBPBuyCardCtrl:Reset()
end

function NewBPBuyCardCtrl:RegisterEvent(eventName)
end

function NewBPBuyCardCtrl:UnRegisterEvent(eventName)
end

function NewBPBuyCardCtrl:HandleEvent()
end

function NewBPBuyCardCtrl:CloseBtn_OnClick()
  standReportEvent("55", "NEW_BP_BUYBP", "Close", "click", {standby1 = 0})
  self:CloseBPCard()
end

function NewBPBuyCardCtrl:SetRoleTexture()
  local textureName = self.model:GetBuyCardRoleTextureName()
  self.view:SetLeftRoleTexture(textureName.BuyCardPic)
  local textureName = self.model:GetBuyCardRoleTextureName()
  self.view:SetRightRoleTexture(textureName.BuyCardPic2)
end

function NewBPBuyCardCtrl:SetViewText()
  local textureName = self.model:GetBuyCardRoleTextureName()
  self.view:SetViewText(textureName)
end

function NewBPBuyCardCtrl:LevelSub_OnClicked()
  self.model:UpLevelSub()
  self:UpdateViewContent()
end

function NewBPBuyCardCtrl:LevelAdd_OnClicked()
  self.model:UpLevelAdd()
  self:UpdateViewContent()
end

function NewBPBuyCardCtrl:UpdateViewContent()
  self.view:SetBuyCountText(self.model:GetUpLevel())
  self.view:SetBuyLevelContentTextCurLevelText(self.model:GetCurrentLevel(), self.model:GetUpLevel())
  local listData = self.model:FilterRangeReward(self.model:GetCurrentLevel(), self.model:GetUpLevel())
  self.view:RefreshLevelList(listData)
end

function NewBPBuyCardCtrl:BuyBPCardSucc()
  ShowGameTips(GetS(545))
  NewBattlePass_BuyBPCardSuccessCallBack()
  self:CloseBPCard()
end

function NewBPBuyCardCtrl:BuyCardLevel_OnClicked()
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
    local code = GetInst("NewBattlePassPay"):BattlePassPayByMiniCoin(self.bpCardIndex.BP_AND_LEVEL_UP)
    print("albert bp1  buy ok", code)
  end
end

function NewBPBuyCardCtrl:BuyCard_OnClicked()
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
    local code = GetInst("NewBattlePassPay"):BattlePassPayByMiniCoin(self.bpCardIndex.BASE_BP_CARD)
    print("albert bp1  buy ok", code)
  end
end

function NewBPBuyCardCtrl:CloseBPCard()
  GetInst("UIManager"):Close(self.define.uiName)
end

function NewBPBuyCardCtrl:AskForCardLevel_OnClicked()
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

function NewBPBuyCardCtrl:AskForCard_OnClicked()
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

function NewBPBuyCardCtrl:BuyBPCardFail(code)
  local resultStr = GetS(9287)
  if code then
    resultStr = resultStr .. "(" .. tostring(code) .. ")"
  end
  ShowGameTips(resultStr)
end
