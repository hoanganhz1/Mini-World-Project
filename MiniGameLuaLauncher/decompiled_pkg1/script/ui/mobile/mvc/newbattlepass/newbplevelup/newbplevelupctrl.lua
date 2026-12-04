local NewBPLevelUpCtrl = Class("NewBPLevelUpCtrl", ClassList.UIBaseCtrl)

function NewBPLevelUpCtrl:Create(param)
  return ClassList.NewBPLevelUpCtrl.new(param)
end

function NewBPLevelUpCtrl:Init(param)
  self.enableEscapeClose = true
end

function NewBPLevelUpCtrl:Start()
end

function NewBPLevelUpCtrl:Refresh()
  self.model:Refresh()
  self.view:SetLevelText(self.model:getLevel())
  self.view:Refresh()
  local bPurchase_card = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveCard()
  GetMusicManager():PlaySound2D("sounds/ui/info/shop_unlock.ogg", 1)
  local stdby1 = bPurchase_card and 1 or 0
  local stdby2 = self.model:getLevel()
  standReportEvent("55", "NEW_BP_UPGRADE", "", "view", {standby1 = stdby1, standby2 = stdby2})
  standReportEvent("55", "NEW_BP_UPGRADE", "GoToReceive", "view")
  standReportEvent("55", "NEW_BP_UPGRADE", "Return", "view")
end

function NewBPLevelUpCtrl:Reset()
  self.view:HideLightEffect()
end

function NewBPLevelUpCtrl:RegisterEvent(eventName)
end

function NewBPLevelUpCtrl:UnRegisterEvent(eventName)
end

function NewBPLevelUpCtrl:HandleEvent()
end

function NewBPLevelUpCtrl:CloseBtn_OnClick()
  standReportEvent("55", "NEW_BP_UPGRADE", "Return", "click")
  self:CloseBPLevel()
end

function NewBPLevelUpCtrl:ToAwardBtn_OnClick()
  standReportEvent("55", "NEW_BP_UPGRADE", "GoToReceive", "click")
  GetInst("UIManager"):GetCtrl("NewBattlePass"):SwitchTabBtn_OnClicked(4)
  self:CloseBPLevel()
end

function NewBPLevelUpCtrl:CloseBPLevel()
  GetInst("UIManager"):Close(self.define.uiName)
end
