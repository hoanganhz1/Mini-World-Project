local MiniUINewAccountMain = Class("MiniUINewAccountMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountMain")

function MiniUINewAccountMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountModel:new()
  self.view = ClassList.MiniUINewAccountView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  param = param or {}
  if not param.switchs then
    param.switchs = {}
  end
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountMain:Refresh(param)
end

function MiniUINewAccountMain:onShow()
  self:setOperateUI(true)
  NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "-", "view")
end

function MiniUINewAccountMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_password_manager, UIEventType_Click, function(obj, context)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_VERIFY_SEL, {})
    NewAccountHelper:PushDlgOrder(self.className, {})
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "PasswordManagement", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_retrieve_account, UIEventType_Click, function(obj, context)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_FIND_SEL, {})
    NewAccountHelper:PushDlgOrder(self.className, {})
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "RetrieveAccount", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_bind_account, UIEventType_Click, function(obj, context)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_BIND_SEL, {})
    NewAccountHelper:PushDlgOrder(self.className, {})
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "AccountBinding", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_bind_safe, UIEventType_Click, function(obj, context)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_SAFE, {})
    NewAccountHelper:PushDlgOrder(self.className, {})
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "AccountSecurity", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_switch_uin, UIEventType_Click, function(obj, context)
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_SWITCH, {})
    NewAccountHelper:PushDlgOrder(self.className, {})
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_MANAGEMENT_POPUP", "SwitchAccount", "click")
  end)
end

function MiniUINewAccountMain:onClickButtonClose()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end
