local MiniUINewAccountBindSelMain = Class("MiniUINewAccountBindSelMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountBindSelMain")

function MiniUINewAccountBindSelMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountBindSelModel:new()
  self.view = ClassList.MiniUINewAccountBindSelView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountBindSelMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  param = param or {}
  if not param.switchs then
    param.switchs = {}
  end
  if not param.subFeature then
    param.subFeature = {}
  end
  self:getRereshData(param)
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountBindSelMain:getRereshData(param)
  local phone, email = NewAccountHelper:GetBindPhoneAndEmail()
  local phoneEncrypt, emailEncrypt = NewAccountHelper:GetBindPhoneAndEmailEncrypt()
  param.numbers = {
    [NewAccountHelper.ACCOUNT_TAG_PHONE] = tostring(phone or ""),
    [NewAccountHelper.ACCOUNT_TAG_EMAIL] = tostring(email or "")
  }
  param.numberEncrypts = {
    [NewAccountHelper.ACCOUNT_TAG_PHONE] = tostring(phoneEncrypt or ""),
    [NewAccountHelper.ACCOUNT_TAG_EMAIL] = tostring(emailEncrypt or "")
  }
  param.safeVerify = {
    switch = NewAccountHelper:GetLoginSafeSwitch(),
    state = NewAccountHelper:GetLoginSafeState()
  }
end

function MiniUINewAccountBindSelMain:Refresh(param)
  local incomingData = self.model:getIncomingParam()
  self:getRereshData(incomingData)
  self.model:setIncomingParam(incomingData)
  self.view:updateView(self.model:getIncomingParam())
end

function MiniUINewAccountBindSelMain:onShow()
  self:setOperateUI(true)
  NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "-", "view")
end

function MiniUINewAccountBindSelMain:onHide()
  self:setOperateUI(false)
  g_open_accountmanagerui_source = 0
  g_from_activity_ui_open_account_manager_ui = 0
end

function MiniUINewAccountBindSelMain:onRemove()
  self:setOperateUI(false)
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountBindSelMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "Close", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "Return", "click")
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_phone, UIEventType_Click, function(obj, context)
    self:startBindEvent(NewAccountHelper.ACCOUNT_TAG_PHONE)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_email, UIEventType_Click, function(obj, context)
    self:startBindEvent(NewAccountHelper.ACCOUNT_TAG_EMAIL)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_qq, UIEventType_Click, function(obj, context)
    self:onClickButtonQQ()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_wechat, UIEventType_Click, function(obj, context)
    self:onClickButtonWeChat()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_safe, UIEventType_Click, function(obj, context)
    self:onClickButtonSafe()
  end)
end

function MiniUINewAccountBindSelMain:startBindEvent(type)
  local subFeature = self.model:getBindSubFeaure(type)
  NewAccountHelper:StartCommonUnBind(subFeature, type, NewAccountManager.DLG_ACCOUNT_BIND_SEL)
  NewAccountHelper:PushDlgOrder(self.className)
end

function MiniUINewAccountBindSelMain:onClickButtonBind(type, feature, subFeature)
  if type == NewAccountHelper.ACCOUNT_TAG_PHONE then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "PhoneBind", "click", {standby1 = 1})
  elseif type == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "EmailBind", "click", {standby1 = 1})
  end
end

function MiniUINewAccountBindSelMain:onClickButtonUnBind(type, feature, subFeature)
  local bindStandBy = 2
  if feature == NewAccountHelper.FEATURE_CHANGE then
    bindStandBy = 3
  end
  if type == NewAccountHelper.ACCOUNT_TAG_PHONE then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "PhoneBind", "click", {standby1 = bindStandBy})
  elseif type == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "EmailBind", "click", {standby1 = bindStandBy})
  end
end

function MiniUINewAccountBindSelMain:onClickButtonQQ()
  local subFeature = self.model:getBindSubFeaure(NewAccountHelper.ACCOUNT_TAG_QQ)
  if self:checkUnbindLimitForNoPassword(subFeature) then
    return
  end
  LoginManager:RunnInThread(function()
    NewAccountService:QQWechatBindOrUnBind(NewAccountHelper.ACCOUNT_TAG_QQ, subFeature, AccountManager:isLogin())
  end)
  local bindStandBy = subFeature == NewAccountHelper.FEATURE_SUB_BIND and 1 or 2
  NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "QQBind", "click", {standby1 = bindStandBy})
end

function MiniUINewAccountBindSelMain:onClickButtonWeChat()
  local subFeature = self.model:getBindSubFeaure(NewAccountHelper.ACCOUNT_TAG_WECHAT)
  if self:checkUnbindLimitForNoPassword(subFeature) then
    return
  end
  LoginManager:RunnInThread(function()
    NewAccountService:QQWechatBindOrUnBind(NewAccountHelper.ACCOUNT_TAG_WECHAT, subFeature, AccountManager:isLogin())
  end)
  local bindStandBy = subFeature == NewAccountHelper.FEATURE_SUB_BIND and 1 or 2
  NewAccountHelper:ReportNewAccountStandData("ACCOUNT_BINDING", "WeChatBind", "click", {standby1 = bindStandBy})
end

function MiniUINewAccountBindSelMain:checkUnbindLimitForNoPassword(subFeature)
  local bSure = false
  if subFeature == NewAccountHelper.FEATURE_SUB_UNBIND then
    local account_svr = AccountManager.account and AccountManager.account.Account
    local pwdChangeTime = account_svr.AccountBindTime or 0
    if pwdChangeTime <= 0 then
      ShowGameTipsWithoutFilter(GetS(32167))
      bSure = true
    end
  end
  return bSure
end

function MiniUINewAccountBindSelMain:onClickButtonSafe()
  if NewAccountHelper:IsFrequentOp() then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  if not AccountManager:isBindAccount() then
    ShowGameTipsWithoutFilter(GetS(100202))
    return
  end
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  if not bBindPhone and not bBindEmail then
    ShowGameTipsWithoutFilter(GetS(100203))
    return
  end
  NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_VERIFY, {
    type = bBindPhone and NewAccountHelper.ACCOUNT_TAG_PHONE or NewAccountHelper.ACCOUNT_TAG_EMAIL,
    feature = NewAccountHelper.FEATURE_NORMAL,
    subFeature = NewAccountHelper.FEATURE_SUB_SETSAFE,
    bSwitch = true,
    next = {
      event = NewAccountManager.DLG_ACCOUNT_BIND_SEL
    },
    cancle = {},
    back = {}
  })
  NewAccountHelper:PushDlgOrder(self.className)
end

function MiniUINewAccountBindSelMain:onClickButtonClose()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountBindSelMain:onClickButtonReturn()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end
