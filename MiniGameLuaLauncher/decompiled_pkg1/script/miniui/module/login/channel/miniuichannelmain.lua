local MiniUIChannelMain = Class("MiniUIChannelMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIChannelMain")

function MiniUIChannelMain:onLoad()
  if not self.rootNode then
    return
  end
  self.enableEscapeClose = true
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIChannelModel:new()
  self.view = ClassList.MiniUIChannelView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIChannelMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIChannelMain:onShow()
  standReportEvent("10000", "SIGN_IN_PAGE", "-", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "Guest", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "UidLogin", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "Register", "view")
  self:setOperateUI(true)
  if GetFacebookEntranceConfig() then
    standReportEvent("10000", "SIGN_IN_PAGE", "FacebookLogin", "view")
    self.view.btn_login_fb:setVisible(true)
  else
    self.view.btn_login_fb:setVisible(false)
  end
end

function MiniUIChannelMain:onHide()
  self:setOperateUI(false)
end

function MiniUIChannelMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIChannelMain:unRegister()
end

function MiniUIChannelMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_close, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIChannelMain")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_login_mobile, UIEventType_Click, function(obj, context)
    self:onClickMobileLogin()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_login_mini, UIEventType_Click, function(obj, context)
    self:onClickMiniLogin()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_login_visitor, UIEventType_Click, function(obj, context)
    self:onClickVisitorLogin()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_login_fb, UIEventType_Click, function(obj, context)
    self:onClickFBLogin()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_register, UIEventType_Click, function(obj, context)
    self:onClickRegisterAccount()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_login_find, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIChannelMain")
    local param = {}
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER, param)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_login_qq, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIChannelMain")
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_THIRD_PLATFORM_LOGIN, {
      loginType = GameEnum.eLoginType.eQQ
    })
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_login_weixin, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIChannelMain")
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_THIRD_PLATFORM_LOGIN, {
      loginType = GameEnum.eLoginType.eWechat
    })
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_login_ios, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("MiniUIChannelMain")
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_THIRD_PLATFORM_LOGIN, {
      loginType = GameEnum.eLoginType.eIOS
    })
  end)
end

function MiniUIChannelMain:onClickMobileLogin()
  GetInst("MiniUIManager"):OpenUI("main_mobile", "miniui/miniworld/login", "MiniUIMobileMain", param)
end

function MiniUIChannelMain:onClickMiniLogin()
  standReportEvent("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 2}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "UidLogin", "click")
  GetInst("MiniUIManager"):OpenUI("main_miniaccount", "miniui/miniworld/login", "MiniUIPwdLoginMain", param)
end

function MiniUIChannelMain:onClickVisitorLogin()
  LoginManager.reportData.clickTime = os.time()
  LoginManager.reportData.loginType = 4
  standReportEvent("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 4}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "Guest", "click")
  LoginManager:doLogin()
end

function MiniUIChannelMain:onClickFBLogin()
  standReportEvent("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 3}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "FacebookLogin", "click")
  LoginManager:RunnInThread(function()
    AccountLoginFrameFaceBookLoginBtn_OnClick()
  end)
end

function MiniUIChannelMain:onClickRegisterAccount()
  standReportEvent("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 5}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "Register", "click")
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_ACTIVATE, param)
end
