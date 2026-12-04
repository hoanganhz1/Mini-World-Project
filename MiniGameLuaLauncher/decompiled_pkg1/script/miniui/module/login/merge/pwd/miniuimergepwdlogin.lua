local MiniUIMergePwdLogin = Class("MiniUIMergePwdLogin", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergePwdLogin")

function MiniUIMergePwdLogin:onLoad()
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

function MiniUIMergePwdLogin:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  self.define.LoginType = {password = 0, question = 1}
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
  print("\232\129\154\229\144\136\231\153\187\229\189\149 \230\137\147\229\188\128\232\180\166\229\143\183\229\175\134\231\160\129\231\153\187\229\189\149\233\161\181\233\157\162")
end

function MiniUIMergePwdLogin:onShow()
  standReportEvent("10000", "UID_LOGIN_PAGE", "-", "view")
  standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "view", {standby3 = 1})
  standReportEvent("10000", "UID_LOGIN_PAGE", "Register", "view")
  standReportEvent("10000", "UID_LOGIN_PAGE", "PasswordReserve", "view")
  self:setOperateUI(true)
end

function MiniUIMergePwdLogin:onHide()
  self:setOperateUI(false)
end

function MiniUIMergePwdLogin:onRemove()
  self:setOperateUI(false)
end

function MiniUIMergePwdLogin:unRegister()
end

function MiniUIMergePwdLogin:registerEventCallbacks()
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
end

function MiniUIMergePwdLogin:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergePwdLogin")
end

function MiniUIMergePwdLogin:onBtnReturnClick(obj, context)
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergePwdLogin")
end

function MiniUIMergePwdLogin:onControllerChange(obj, context)
  if self.view:getSelectMode() == 0 then
    standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "view", {standby3 = 1})
  else
    standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "view", {standby3 = 2})
  end
  self.view.input_pwd:setText("")
  self.view.input_answer:setText("")
end

function MiniUIMergePwdLogin:onCheckButtonChanged(obj, context)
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

function MiniUIMergePwdLogin:onClickButtonRegister(obj, context)
  standReportEvent("10000", "UID_LOGIN_PAGE", "Register", "click")
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_ACTIVATE, param)
end

function MiniUIMergePwdLogin:onClickButtonFindPwd(obj, context)
  standReportEvent("10000", "UID_LOGIN_PAGE", "PasswordReserve", "click")
  if LoginManager:IsSupportMergeSDK() then
    local merge_service = LoginManager:GetMergeService()
    local param = {}
    param.keep = true
    param.is_in_game = false
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_login"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_accountmgr"
    })
    GetInst("MergeAccountMgr"):OpenMergeAccountUI(EMergeAccountUIType.MergeEmailAthOfPwd, param)
  else
    local param = {}
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_FORGET_PASSWORD, param)
  end
  GetInst("MiniUIManager"):CloseUI("MiniUIMergePwdLogin")
end

function MiniUIMergePwdLogin:CheckAccountAndPassword()
  local bRight = false
  local param = {}
  if self.view:getSelectMode() == self.define.LoginType.password then
    param.miniAccount = self.view:getMiniAccountText()
    param.miniPwd = self.view:getPassWordText()
    if not param.miniAccount or #param.miniAccount == 0 then
      ShowGameTips(GetS(3104), 3)
      return false, param
    end
    bRight = true
    local accountType = LoginManager:GetPwdAccountType(param.miniAccount)
    if accountType == LoginManager.EAccountType.MiniUin then
      param.miniAccount = getLongUin(param.miniAccount)
    elseif accountType == LoginManager.EAccountType.Email then
    elseif accountType == LoginManager.EAccountType.Merge then
    else
      bRight = false
      ShowGameTips(GetS(1000090))
    end
    if bRight then
      param.accountType = accountType
      if param.miniPwd == "" then
        ShowGameTips(GetS(3105), 3)
      elseif param.miniPwd == "0" then
        ShowGameTips(GetS(9035))
      else
        bRight = true
      end
    end
  else
    param.miniAccount = self.view:getMiniAccountText_Question()
    param.question = self.model:getQuestion()
    param.answer = self.view:getAnswerText()
    bRight = true
    local accountType = LoginManager:GetPwdAccountType(param.miniAccount)
    if accountType == LoginManager.EAccountType.MiniUin then
      param.miniAccount = getLongUin(param.miniAccount)
    elseif accountType == LoginManager.EAccountType.Email then
    elseif accountType == LoginManager.EAccountType.Merge then
    else
      bRight = false
    end
    if bRight then
      param.accountType = accountType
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

function MiniUIMergePwdLogin:OnClickAgreeLogin()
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

function MiniUIMergePwdLogin:OnLogin()
  local param = self.model:getLoginData()
  self:showLoginReconfirm(param)
end

function MiniUIMergePwdLogin:showLoginReconfirm(param)
  local function callback()
    LoginManager.reportData.clickTime = os.time()
    
    LoginManager.reportData.loginType = 2
    LoginManager.reportData.accountType = 1
    local isPasswordLogin = self.view:getSelectMode() == self.define.LoginType.password
    local accountInfo = {}
    accountInfo.account = param.miniAccount
    if isPasswordLogin then
      accountInfo.password = param.miniPwd
    else
      local questionId = NewLoginSystem_QuestionID_switch(param.question)
      accountInfo.question = {
        questionId = questionId,
        answer = g_recharge_md5_related.md5sum(param.answer, #param.answer)
      }
    end
    accountInfo.accountType = param.accountType
    DebugMergePrint("\231\153\187\229\189\149\228\186\140\230\172\161\231\161\174\232\174\164 accountInfo=", accountInfo)
    local merge_service = LoginManager:GetMergeService()
    merge_service:MergeLogin(accountInfo)
  end
  
  local param = {}
  param.showType = "main_popuptips_btn"
  param.callback_o = callback
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_TIPS, param)
end
