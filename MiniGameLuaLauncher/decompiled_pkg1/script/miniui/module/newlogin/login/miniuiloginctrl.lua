local MiniUILoginCtrl = Class("MiniUILoginCtrl", ClassList.UIBaseCtrl)

function MiniUILoginCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUILoginCtrl:Init(param)
  self.super.Init(self, param)
end

function MiniUILoginCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_guest, UIEventType_Click, self.OnBtnGuestClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_login, UIEventType_Click, self.OnBtnLoginClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_register, UIEventType_Click, self.OnBtnRegisterClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_facebook, UIEventType_Click, self.OnBtnFacebookClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_apple, UIEventType_Click, self.OnBtnAppleClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_google, UIEventType_Click, self.OnBtnGoogleClick, self)
end

function MiniUILoginCtrl:OnBtnGuestClick()
  LoginManager.reportData.clickTime = os.time()
  LoginManager.reportData.loginType = 4
  standReportEvent("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 4}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "Guest", "click")
  LoginManager:doLogin()
end

function MiniUILoginCtrl:OnBtnLoginClick()
  standReportEvent("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 2}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "UidLogin", "click")
  GetInst("MiniUIManager"):CloseUI("MiniUILoginAutoGen")
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.Login, {})
  GetInst("MiniUIManager"):OpenUI("main_account_login", "miniui/miniworld/AccountMgr_new", "MiniUIAccountLoginAutoGen")
end

function MiniUILoginCtrl:OnBtnRegisterClick()
  standReportEvent("10000", "SIGN_IN_PAGE", "Register", "click")
  local param = {showType = "login"}
  GetInst("MiniUIManager"):OpenUI("main_create_user_name", "miniui/miniworld/AccountMgr_new", "MiniUICreateUnameAutoGen", param)
  GetInst("MiniUIManager"):CloseUI("MiniUILoginAutoGen")
  local _MiniUICreateUnameAutoGen = GetInst("MiniUIManager"):GetUI("MiniUICreateUnameAutoGen")
  if _MiniUICreateUnameAutoGen then
    _MiniUICreateUnameAutoGen:ShowDelay(0.1)
  end
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.Login, {})
end

function MiniUILoginCtrl:OnBtnFacebookClick()
  standReportEvent("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 3}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "FacebookLogin", "click")
  LoginManager:RunnInThread(function()
    AccountLoginFrameFaceBookLoginBtn_OnClick()
  end)
end

function MiniUILoginCtrl:OnBtnAppleClick()
  LoginManager:RunnInThread(function()
    AccountLoginFrameAppleLoginBtn_OnClick()
  end)
end

function MiniUILoginCtrl:OnBtnGoogleClick()
  LoginManager:RunnInThread(function()
    AccountLoginFrameGoogleLoginBtn_OnClick()
  end)
end

function MiniUILoginCtrl:OnShow()
  standReportEvent("10000", "SIGN_IN_PAGE", "-", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "Guest", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "UidLogin", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "Register", "view")
  if GetFacebookEntranceConfig() then
    standReportEvent("10000", "SIGN_IN_PAGE", "FacebookLogin", "view")
    self.view.widgets.btn_facebook:setVisible(true)
  else
    self.view.widgets.btn_facebook:setVisible(false)
  end
  if GetAppleEntranceConfig() then
    self.view.widgets.btn_apple:setVisible(true)
  else
    self.view.widgets.btn_apple:setVisible(false)
  end
  if GetGoogleEntranceConfig() then
    self.view.widgets.btn_google:setVisible(true)
  else
    self.view.widgets.btn_google:setVisible(false)
  end
  local pos = self.view.widgets.btn_right_line:getPosition()
  local btns = {
    self.view.widgets.btn_facebook,
    self.view.widgets.btn_apple,
    self.view.widgets.btn_google
  }
  local btnWidth = self.view.widgets.btn_facebook:getWidth()
  local interval = (self.view.widgets.btn_right_line:getWidth() - btnWidth * #btns) / #btns
  local x1 = pos.x + self.view.widgets.btn_right_line:getWidth() - btnWidth - interval / 2
  local y = self.view.widgets.btn_facebook:getPosition().y
  local i = 0
  for k, v in pairs(btns) do
    if v:isVisible() then
      local x = x1 - (btnWidth + interval) * i
      v:setPosition(x, y)
      i = i + 1
    end
  end
end

function MiniUILoginCtrl:Refresh()
end

function MiniUILoginCtrl:OnRemove()
end

function MiniUILoginCtrl:onHide()
end

function MiniUILoginCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUILoginAutoGen")
end
