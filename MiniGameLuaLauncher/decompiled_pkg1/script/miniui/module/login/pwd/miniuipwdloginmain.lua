local MiniUIPwdLoginMain = Class("MiniUIPwdLoginMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIPwdLoginMain")

function MiniUIPwdLoginMain:onLoad()
  if not self.rootNode then
    return
  end
  self.enableEscapeClose = true
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIPwdLoginModel:new()
  self.view = ClassList.MiniUIPwdLoginView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIPwdLoginMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  self.define.LoginType = {password = 0, question = 1}
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIPwdLoginMain:onShow()
  standReportEvent("10000", "UID_LOGIN_PAGE", "-", "view")
  standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "view", {standby3 = 1})
  standReportEvent("10000", "UID_LOGIN_PAGE", "Register", "view")
  standReportEvent("10000", "UID_LOGIN_PAGE", "PasswordReserve", "view")
  self:ShowLoginTypeByConfig()
  self:setOperateUI(true)
  if self.view:getSelectMode() == 0 then
    self.view.pannel_pwd:setVisible(IS_NewWeGame_Client())
    self.view.btn_rememberPwd_check:setSelected(getkv("account_login_rememberpwd", nil, 0) == true)
  end
end

function MiniUIPwdLoginMain:ShowLoginTypeByConfig()
  local bShowQuestionLogin = LoginService:GetQuestionLoginSwitch()
  if bShowQuestionLogin == false then
    self.view.btn_title_question:setVisible(false)
  end
end

function MiniUIPwdLoginMain:onHide()
  self:setOperateUI(false)
end

function MiniUIPwdLoginMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIPwdLoginMain:unRegister()
end

function MiniUIPwdLoginMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.c1Controller, UIEventType_Changed, function(obj, context)
    self:onControllerChange()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onBtnReturnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_register, UIEventType_Click, function(obj, context)
    self:onClickButtonRegister()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_findPwd, UIEventType_Click, function(obj, context)
    self:onClickButtonFindPwd()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agree, UIEventType_Click, function(obj, context)
    self:OnClickAgreeLogin()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_question_1, UIEventType_Changed, function(obj, context)
    self:onCheckButtonChanged(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_rememberPwd_check, UIEventType_Changed, function(obj, context)
    self:onClickButtonRememberPwdCheck(obj, context)
  end)
end

function MiniUIPwdLoginMain:onClickButtonRememberPwdCheck(obj, context)
  if self.view.btn_rememberPwd_check:isSelected() then
    self.view.btn_rememberPwd_check:setSelected(true)
    setkv("account_login_rememberpwd", true, nil, 0)
  else
    self.view.btn_rememberPwd_check:setSelected(false)
    setkv("account_login_rememberpwd", false, nil, 0)
  end
end

function MiniUIPwdLoginMain:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIPwdLoginMain")
end

function MiniUIPwdLoginMain:onBtnReturnClick(obj, context)
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUIPwdLoginMain")
end

function MiniUIPwdLoginMain:onControllerChange(obj, context)
  if self.view:getSelectMode() == 0 then
    standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "view", {standby3 = 1})
    self.view.pannel_pwd:setVisible(IS_NewWeGame_Client())
    self.view.btn_rememberPwd_check:setSelected(getkv("account_login_rememberpwd", nil, 0) == true)
  else
    standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "view", {standby3 = 2})
  end
  self.view.input_pwd:setText("")
  self.view.input_answer:setText("")
end

function MiniUIPwdLoginMain:onCheckButtonChanged(obj, context)
  local selected = obj:isSelected()
  if selected then
    local IDList = GetQuestionIDList()
    
    local function callback(obj, context)
      local question = obj:getText()
      self.model:setQuestion(question)
      self.view.btn_question_1:setText(question)
      self.view.btn_question_1:setTitleColor({
        r = 70,
        g = 71,
        b = 80
      })
    end
    
    self.view:showPopupMenu(obj, context, IDList, callback)
  end
end

function MiniUIPwdLoginMain:onClickButtonRegister(obj, context)
  standReportEvent("10000", "UID_LOGIN_PAGE", "Register", "click")
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_ACTIVATE, param)
end

function MiniUIPwdLoginMain:onClickButtonFindPwd(obj, context)
  standReportEvent("10000", "UID_LOGIN_PAGE", "PasswordReserve", "click")
  local param = {}
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_FORGET_PASSWORD, param)
  GetInst("MiniUIManager"):CloseUI("MiniUIPwdLoginMain")
end

function MiniUIPwdLoginMain:CheckEmailValid(email)
  return string.match(email, "[A-Za-z0-9%_%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") == email
end

function MiniUIPwdLoginMain:CheckUserNameValid(name)
  local bNumber = string.match(name, "[0-9]+") == name
  local bLetter = string.match(name, "[a-z]+") == name
  if not bNumber and not bLetter then
    return string.match(name, "[a-z0-9]+") == name
  end
  return false
end

function MiniUIPwdLoginMain:CheckMinihaoValid(minihao)
  return string.match(minihao, "[0-9]+") == minihao
end

function MiniUIPwdLoginMain:CheckAccount(account)
  local bRight = true
  local accountType = ""
  if account == "" then
    bRight = false
    ShowGameTips(GetS(3104), 3)
  elseif self:CheckMinihaoValid(account) then
    account = getLongUin(account)
  else
    bRight = false
    ShowGameTips(GetS(50589), 3)
  end
  return bRight, account
end

function MiniUIPwdLoginMain:CheckAccountAndPassword()
  local bRight = false
  local param = {}
  if self.view:getSelectMode() == self.define.LoginType.password then
    param.miniAccount = self.view:getMiniAccountText()
    param.miniPwd = self.view:getPassWordText()
    param.loginMode = "account"
    bRight = self:CheckEmailValid(param.miniAccount)
    if not bRight and self:CheckUserNameValid(param.miniAccount) then
      param.loginMode = "username"
      bRight = true
    end
    if not bRight then
      bRight, param.miniAccount = self:CheckAccount(param.miniAccount)
    end
    if bRight then
      if param.miniPwd == "" then
        ShowGameTips(GetS(3105), 3)
        bRight = false
      elseif param.miniPwd == "0" then
        ShowGameTips(GetS(9035))
        bRight = false
      else
        bRight = true
      end
    end
  else
    param.miniAccount = self.view:getMiniAccountText_Question()
    param.question = self.model:getQuestion()
    param.answer = self.view:getAnswerText()
    bRight, param.miniAccount = self:CheckAccount(param.miniAccount)
    if bRight then
      if param.question == "" then
        ShowGameTips(GetS(9016), 3)
      elseif param.answer == "" then
        ShowGameTips(GetS(9017), 3)
      else
        bRight = true
      end
    end
  end
  return bRight, param
end

function MiniUIPwdLoginMain:OnClickAgreeLogin()
  if self.view:getSelectMode() == 0 then
    standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "click", {standby3 = 1})
  else
    standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "click", {standby3 = 2})
  end
  local bRight, param = self:CheckAccountAndPassword()
  if not bRight then
    return
  end
  self.model:setLoginData(param)
  if not GetClientInfo():isPC() then
    LoginManager:CallCheckCode()
  else
    self:OnLogin()
  end
end

function MiniUIPwdLoginMain:OnLogin()
  local param = self.model:getLoginData()
  self:showLoginReconfirm(param)
end

function MiniUIPwdLoginMain:showLoginReconfirm(param)
  local function callback()
    LoginManager.reportData.clickTime = os.time()
    
    LoginManager.reportData.loginType = 2
    LoginManager.reportData.accountType = 1
    if self.view:getSelectMode() == self.define.LoginType.password then
      if param.loginMode == "account" then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN, {
          Uin = param.miniAccount,
          Passwd = param.miniPwd,
          fromType = "AccountBtn"
        })
      elseif param.loginMode == "username" then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_USERNAME_LOGIN, {
          uname = param.miniAccount,
          passwd = param.miniPwd,
          loginType = LoginService.LoginType.Uname
        })
      end
    else
      local questionId = NewLoginSystem_QuestionID_switch(param.question)
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_QUESTION_LOGIN, {
        Uin = param.miniAccount,
        question = {
          questionId,
          param.answer
        },
        shouldNotMd5 = 0,
        fromType = "AccountBtn"
      })
    end
  end
  
  local param = {}
  param.showType = "main_popuptips_btn"
  param.callback_o = callback
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_TIPS, param)
end
