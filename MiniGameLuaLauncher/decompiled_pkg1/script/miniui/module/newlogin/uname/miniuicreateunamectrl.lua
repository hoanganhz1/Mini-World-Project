local MiniUICreateUnameCtrl = Class("MiniUICreateUnameCtrl", ClassList.UIBaseCtrl)
local edit_passwd_repeat_state = true
local edit_passwd_state = true
local isRemove = false
local INPUT_TYPE = {
  UNAME = 1,
  PASWD = 2,
  CONFIRMPASWD = 3
}
local PASSWD_TYPE = {
  NONE = 0,
  VERIFY = 1,
  SET = 2
}

function MiniUICreateUnameCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUICreateUnameCtrl:Init(param)
  isRemove = false
  self.super.Init(self, param)
  self.passwdType = PASSWD_TYPE.NONE
end

function MiniUICreateUnameCtrl:ShowNode(isShow)
  if self.view then
    self.view:ShowNode(isShow)
  end
end

function MiniUICreateUnameCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watch_passwd, UIEventType_Click, self.OnBtnWatchPaswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watch_passwd_repeat, UIEventType_Click, self.OnBtnWatchPaswdRepeatClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_confirm, UIEventType_Click, self.OnBtnSubmitClick, self)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_uname, UIEventType_LostFocus, function(obj, context)
    threadpool:work(function()
      local text = obj:getText()
      if text and text ~= "" then
        print("[\230\179\168\229\134\140]\232\190\147\229\133\165\231\148\168\230\136\183\229\144\141=", text)
        local filterTxt = ChangeLegalUserName(text)
        print("[\230\179\168\229\134\140]\232\191\135\230\187\164\233\157\158\230\179\149\229\173\151\231\172\166\231\148\168\230\136\183\229\144\141=", filterTxt)
        obj:setText(filterTxt)
        local result, tips
        result, tips = NewLoginSystem_CheckUserNameValid(filterTxt)
        print("[\230\179\168\229\134\140]\230\160\161\233\170\140\229\144\136\230\179\149\231\148\168\230\136\183\229\144\141=", result, tips)
        if not result then
          self:ShowInputTips(INPUT_TYPE.UNAME, true, tips)
          return
        else
          self:ShowInputTips(INPUT_TYPE.UNAME, false, " ")
        end
        result, tips = self:CheckUserNameOnly(filterTxt)
        if isRemove then
          return
        end
        if not result then
          self:ShowInputTips(INPUT_TYPE.UNAME, true, tips)
          self.model:SetUserName("")
          return
        else
          self:ShowInputTips(INPUT_TYPE.UNAME, false, " ")
          self.model:SetUserName(filterTxt)
        end
      end
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_uname, UIEventType_GainFocus, function(obj, context)
    self:ShowInputTips(INPUT_TYPE.UNAME, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_paswd, UIEventType_LostFocus, function(obj, context)
    if obj then
      local text = obj:getText()
      if self.passwdType == PASSWD_TYPE.VERIFY then
        if text == "" then
          self:ShowInputTips(INPUT_TYPE.PASWD, true, GetS(55485))
          return
        end
      elseif self.passwdType == PASSWD_TYPE.SET and text ~= "" then
        self:CheckPasswordInputSame()
        local result, tips = self:CheckPasswordInput(text)
        if result then
          self:ShowInputTips(INPUT_TYPE.PASWD, true, tips)
        else
          self:ShowInputTips(INPUT_TYPE.PASWD, false, " ")
        end
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_paswd, UIEventType_GainFocus, function(obj, context)
    self:ShowInputTips(INPUT_TYPE.PASWD, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_paswd_repeat, UIEventType_LostFocus, function(obj, context)
    if obj:isVisible() and obj:getText() ~= "" then
      self:CheckPasswordInputSame()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_paswd_repeat, UIEventType_GainFocus, function(obj, context)
    if obj:isVisible() then
      self:ShowInputTips(INPUT_TYPE.CONFIRMPASWD, false)
    end
  end)
end

function MiniUICreateUnameCtrl:CheckPasswordInputSame()
  local passwd_repeat = self.view.widgets.input_paswd_repeat:getText()
  local passwd = self.view.widgets.input_paswd:getText()
  if passwd_repeat ~= "" and passwd ~= "" then
    if passwd ~= passwd_repeat then
      self:ShowInputTips(INPUT_TYPE.CONFIRMPASWD, true, GetS(1000105))
    else
      self:ShowInputTips(INPUT_TYPE.CONFIRMPASWD, false)
    end
  end
end

function MiniUICreateUnameCtrl:CheckPasswordInput(text)
  if #text < 8 or 16 < #text then
    return true, GetS(1000090)
  end
  return CheckPasswordStandardV2(text)
end

function MiniUICreateUnameCtrl:CheckUserNameOnly(uname)
  local result, code = LoginService:CheckUserNameLegal(uname)
  if not result and code == ErrorCode.USERNAME_EXIST then
    return false, GetS(1000111)
  end
  return true
end

function MiniUICreateUnameCtrl:ShowInputTips(inputType, bShow, tips)
  if isRemove then
    print("\229\189\147\229\137\141\231\170\151\229\143\163\229\183\178\231\187\143\231\167\187\233\153\164\228\186\134", gDebugTraceback())
    return
  end
  if tips and type(tips) == "number" then
    tips = GetS(tips)
  end
  if not tips or tips == "" then
    tips = " "
    bShow = true
  end
  if inputType == INPUT_TYPE.UNAME then
    self.view.widgets.text_tips_uname:setText(tips)
    self.view.widgets.text_tips_uname:setVisible(bShow or false)
  elseif inputType == INPUT_TYPE.PASWD then
    self.view.widgets.text_tips_passwd:setVisible(bShow or false)
    self.view.widgets.text_tips_passwd:setText(tips)
  elseif inputType == INPUT_TYPE.CONFIRMPASWD then
    self.view.widgets.text_tips_passwd_repeat:setVisible(bShow or false)
    self.view.widgets.text_tips_passwd_repeat:setText(tips)
  end
end

function MiniUICreateUnameCtrl:OnBtnWatchPaswdClick()
  edit_passwd_state = not edit_passwd_state
  if self.view.widgets.input_paswd.setPassword then
    self.view.widgets.input_paswd:setPassword(edit_passwd_state)
  end
end

function MiniUICreateUnameCtrl:OnBtnWatchPaswdRepeatClick()
  edit_passwd_repeat_state = not edit_passwd_repeat_state
  if self.view.widgets.input_paswd_repeat.setPassword then
    self.view.widgets.input_paswd_repeat:setPassword(edit_passwd_repeat_state)
  end
end

function MiniUICreateUnameCtrl:OnShow()
  local incommingParam = self.model:GetOriginalIncomingParam()
  if incommingParam then
    self.model:SetShowType(incommingParam.showType)
  end
  local hasPasswd = AccountManager:isBindAccount()
  print("OnBtnTipsAgreeClick-hasPasswd = ", hasPasswd, incommingParam)
  local bfromLogin = incommingParam and incommingParam.showType == "login" or false
  if not hasPasswd or bfromLogin then
    self.passwdType = PASSWD_TYPE.SET
    self.view.widgets.text_password_title:setText(GetS(1000087))
    self.view.widgets.group_passwd_repeat:setVisible(true)
  else
    self.passwdType = PASSWD_TYPE.VERIFY
    self.view.widgets.text_password_title:setText(GetS(55484))
    self.view.widgets.group_passwd_repeat:setVisible(false)
  end
end

function MiniUICreateUnameCtrl:Refresh()
end

function MiniUICreateUnameCtrl:OnRemove()
  edit_passwd_repeat_state = true
  edit_passwd_state = true
  isRemove = true
end

function MiniUICreateUnameCtrl:OnBtnCloseClick()
  local curShowType = self.model:GetShowType()
  GetInst("MiniUIManager"):CloseUI("MiniUICreateUnameAutoGen")
  LoginPopUIMgr:ClearReturnEvent()
end

function MiniUICreateUnameCtrl:OnBtnBackClick()
  GetInst("MiniUIManager"):CloseUI("MiniUICreateUnameAutoGen")
  local incommingParam = self.model:GetOriginalIncomingParam()
  if incommingParam and incommingParam.showType == "emailBindingAward" then
    getglobal("EmailBindingAward"):Show()
    GetInst("UIManager"):GetCtrl("EmailBindingAward"):ShowCreateUserName()
  else
    LoginPopUIMgr:PopEventHandle()
  end
end

function MiniUICreateUnameCtrl:CreateUserName(userName, password)
  self:RunInThread(function()
    self:CreateUname(userName, password)
  end)
end

function MiniUICreateUnameCtrl:Register(uname, paswd)
  self.uname = uname
  self.paswd = paswd
  LoginService:doRegister({
    regType = LoginService.RegisterType.Uname,
    uname = uname,
    passwd = paswd
  })
end

function MiniUICreateUnameCtrl:SetSubmitCallback(func)
  self.model:SetSaveFuncCallback(func)
end

function MiniUICreateUnameCtrl:CallSubmitCallback(isBySaveBtn)
  local func = self.model:GetSaveFuncCallback()
  if func and type(func) == "function" then
    func(isBySaveBtn)
  end
  self.model:SetSaveFuncCallback(nil)
end

function MiniUICreateUnameCtrl:onSubmitCallback(uin_Deprecated)
  GetInst("MiniUIManager"):CloseUI("MiniUICreateUnameAutoGen")
  
  local function callback(state)
    self:CallSubmitCallback()
  end
  
  local params = {
    uin = AccountManager:getUin(),
    uname = self.uname,
    passwd = self.paswd,
    showType = "register",
    callfunc = callback
  }
  GetInst("MiniUIManager"):OpenUI("main_register_succeed", "miniui/miniworld/AccountMgr_new", "MiniUIRegisterResultAutoGen", params)
end

function MiniUICreateUnameCtrl:OnBtnSubmitClick()
  local userName = self.view:GetInputUname()
  local password = self.view:GetInputPassword()
  local confirmPassword = self.view:GetInputPasswordRepeat()
  local showType = self.model:GetShowType()
  local hasPasswd = AccountManager:isBindAccount()
  if hasPasswd and showType ~= "login" then
    if not self:CheckSubmitStatus(userName, password) then
      print("\230\156\137\229\175\134\231\160\129\230\131\133\229\134\181-\231\148\168\230\136\183\229\144\141+\229\175\134\231\160\129\230\160\161\233\170\140\229\164\177\232\180\165")
      return
    end
  elseif not self:CheckSubmitStatus(userName, password, confirmPassword) then
    print("\230\178\161\230\156\137\229\175\134\231\160\129\230\131\133\229\134\181-\231\148\168\230\136\183\229\144\141+\229\175\134\231\160\129\230\160\161\233\170\140\229\164\177\232\180\165")
    return
  end
  local saveUname = self.model:GetUserName()
  if saveUname == "" then
    return
  end
  print("OnBtnUnameSubmitClick userName,password = ", userName, password)
  if showType == "login" then
    standReportEvent("10000", "tech_login_page", "", "login_click", {
      standby1 = {login_type = 5}
    })
    self:Register(userName, password)
  else
    self:CreateUserName(userName, password)
  end
end

function MiniUICreateUnameCtrl:CreateUname(userName, password)
  ShowNoTransparentLoadLoop()
  local code = AccountManager:bindUname(userName, password)
  print("AccountManager:bindUname code = ", code)
  if code == ErrorCode.OK then
    local uin = AccountManager:getUin()
    local reqParam = {}
    reqParam.attach = g_uNameLoginCommonParam()
    reqParam.mode = "uin"
    reqParam.data = {uin = uin, passwd = password}
    local result, code = LoginService:loginV2(reqParam, nil, true)
    print("setPassword LoginV2 = ", result, code)
    HideNoTransparentLoadLoop()
    if result and code == ErrorCode.OK then
      AccountManager:setUserName(userName)
      local params = {
        uin = AccountManager:getUin(),
        uname = userName,
        passwd = password,
        showType = "createuname",
        NickName = AccountManager:getNickName()
      }
      LoginPopUIMgr:PopEventHandle()
      GetInst("MiniUIManager"):OpenUI("main_password_changed_successfully", "miniui/miniworld/AccountMgr_new", "MiniUILoginResultAutoGen", params)
      GetInst("MiniUIManager"):CloseUI("MiniUICreateUnameAutoGen")
    end
  else
    HideNoTransparentLoadLoop()
    ShowLoginTips(GetS(50242))
  end
end

function MiniUICreateUnameCtrl:RunInThread(func)
  if threadpool.running then
    func()
  else
    local isCallFnc = false
    threadpool:work(function()
      if not isCallFnc then
        isCallFnc = true
        func()
      end
    end)
  end
end

function MiniUICreateUnameCtrl:CheckSubmitStatus(uname, passwd, confirmPasswd)
  local result = true
  if uname and uname == "" then
    result = false
  end
  if passwd and passwd == "" then
    result = false
  end
  if self.passwdType == PASSWD_TYPE.SET and confirmPasswd and confirmPasswd == "" then
    result = false
  end
  local ret, tips, code = CheckUserNameInput(uname)
  if uname then
    result = ret
  end
  if self.passwdType == PASSWD_TYPE.SET then
    if passwd then
      local code, tips = CheckPasswordStandard(passwd)
      if code ~= 0 then
        result = false
      end
      tips = tips and type(tips) == "number" and GetS(tips) or tips
    end
    if passwd ~= confirmPasswd then
      result = false
    end
  end
  return result, tips, code
end
