local dailyPageCDKeyNodeCtrl = Class("dailyPageCDKeyNodeCtrl", ClassList.activityMainPageNodeCtrl)
local instance

function dailyPageCDKeyNodeCtrl:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageCDKeyNodeCtrl.instance()
  end
  return instance
end

function dailyPageCDKeyNodeCtrl:CreateObj()
  local dailyObject = UIPackage:createObject("activity_center_daily", "contentCDKey")
  dailyObject:setName("contentCDKey")
  local viewClass = ClassList.dailyPageCDKeyNodeView:GetInst()
  local modelClass = ClassList.dailyPageCDKeyNodeModel:GetInst()
  self:RemoveEvent()
  self:AddEvent()
  return dailyObject, viewClass, modelClass
end

function dailyPageCDKeyNodeCtrl:AddClickEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnActivate, UIEventType_Click, cc.handler(self, self.ActivationBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnShop, UIEventType_Click, cc.handler(self, self.ActivationCodeStoreGNBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnBox, UIEventType_Click, cc.handler(self, self.ActivationCodeStashBtn_OnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.editCode, UIEventType_KeyReturn, cc.handler(self, self.ActivationCodeEdit_OnEnterPressed))
end

function dailyPageCDKeyNodeCtrl:Refresh()
  self.view.widgets.editCode:setText("")
  standReportEvent("21", "AVTIVITY__CONTENT", "gift_code_page", "view")
end

function dailyPageCDKeyNodeCtrl:ActivationCodeEdit_OnEnterPressed()
  self:ActivationBtn_OnClick()
end

local isClickActivationCode = false

function dailyPageCDKeyNodeCtrl:ActivationBtn_OnClick()
  isClickActivationCode = true
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips()
    return
  end
  local cdkey = self.view.widgets.editCode:getText()
  if cdkey == "" then
    ShowGameTips(GetS(281), 3)
    return
  end
  CDKeyEditor:parseQRCode(cdkey)
  standReportEvent("21", "AVTIVITY__CONTENT", "gift_code_active", "click", {
    standby1 = {cide_id = cdkey}
  })
  self:StandbyCodeConfirm()
end

function dailyPageCDKeyNodeCtrl:ActivationCodeStoreGNBtn_OnClick()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("activityCenterMainPageAutoGen")
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.commend)
end

function dailyPageCDKeyNodeCtrl:ActivationCodeStashBtn_OnClick()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("activityCenterMainPageAutoGen")
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.warehouse)
end

function dailyPageCDKeyNodeCtrl:ActivationCodeParseFail(cdkey, errcode)
  if isClickActivationCode then
    standReportEvent("21", "AVTIVITY__CONTENT", "gift_code_active", "failed", {
      standby1 = {cide_id = cdkey},
      fail_msg = errcode
    })
    isClickActivationCode = false
  end
end

function dailyPageCDKeyNodeCtrl:ActivationCodeParseSucc(cdkey, gitId)
  if isClickActivationCode then
    standReportEvent("21", "AVTIVITY__CONTENT", "gift_code_active", "success", {
      standby1 = {cide_id = cdkey},
      gift_id = gitId
    })
    isClickActivationCode = false
  end
end

function dailyPageCDKeyNodeCtrl:AddEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.CDKEY_FAILED, self.ActivationCodeParseFail, self)
  eventMgr:register(EnumGameEvent.CDKEY_SUCCESS, self.ActivationCodeParseSucc, self)
end

function dailyPageCDKeyNodeCtrl:RemoveEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.CDKEY_FAILED, self.ActivationCodeParseFail, self)
  eventMgr:unRegister(EnumGameEvent.CDKEY_SUCCESS, self.ActivationCodeParseSucc, self)
end

function dailyPageCDKeyNodeCtrl:StandbyCodeConfirm()
  local extra_id = self.view.widgets.editCode:getText()
  local extra_id_type = "exchange_code"
  local reportInfo = {
    act_id = 5,
    extra_id = extra_id,
    extra_id_type = extra_id_type
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "CodeConfirm", "click", reportInfo)
end
