local MiniUIRetrieveAccountCtrl = Class("MiniUIRetrieveAccountCtrl", ClassList.UIBaseCtrl)
local edit_passwd_state = true
local edit_passwd_again_state = true

function MiniUIRetrieveAccountCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIRetrieveAccountCtrl:Init(param)
  self.super.Init(self, param)
  self.define.ShowType = {Phone = "Phone", Email = "Email"}
  self.define.ValidateType = {
    Forget = "Forget",
    Modify = "Modify",
    Verify = "Verify"
  }
end

function MiniUIRetrieveAccountCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_send, UIEventType_Click, self.OnBtnSendClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watch_passwd, UIEventType_Click, self.OnBtnWatchPasswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_watch_passwd_again, UIEventType_Click, self.OnBtnWatchPasswdAgainClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_confirm, UIEventType_Click, self.OnBtnConfirmClick, self)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_passwd, UIEventType_LostFocus, function(obj, context)
    if obj:getText() ~= "" then
      local result = self:PasswordEdit_OnFocusLost(1)
      if result == 0 and self.view:GetPasswordAgainText() ~= "" then
        self:PasswordEdit_OnFocusLost(2)
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_passwd_again, UIEventType_LostFocus, function(obj, context)
    self:PasswordEdit_OnFocusLost(2)
  end)
end

function MiniUIRetrieveAccountCtrl:PasswordEdit_OnFocusLost(passwdType)
  local pw = self.view:GetPasswordText()
  pw = string.gsub(pw, "\r\n", "")
  local result, rule = CheckV2PasswordInvalid(pw, 8, 16)
  self.view:SetPasswordRuleText(1, rule)
  if result == 0 then
    if passwdType == 1 then
      self.model:SetPassWord("")
    else
      local pw2 = self.view:GetPasswordAgainText()
      if pw2 ~= pw then
        self.view:SetPasswordRuleText(2, 1126)
        self.model:SetPassWord("")
      elseif pw == pw2 then
        self.model:SetPassWord(pw)
        self.view:SetPasswordRuleText(2)
      end
    end
  else
    self.model:SetPassWord("")
  end
  return result
end

function MiniUIRetrieveAccountCtrl:OnBtnConfirmClick()
  self:RunnInThread(function()
    self:ResetPassword()
  end)
end

function MiniUIRetrieveAccountCtrl:RunnInThread(func)
  if not func or type(func) ~= "function" then
    return
  end
  if threadpool.running then
    func()
  else
    threadpool:work(function()
      func()
    end)
  end
end

function MiniUIRetrieveAccountCtrl:SendVerifyCode()
  local showType = self.model:GetShowType()
  local validateType = self.model:GetValidateType()
  if showType == self.define.ShowType.Phone then
    local mobile = self.view:GetPhoneText() or ""
    local myPhone = AccountSafetyManage:GetBindingPhone()
    if self.model:GetValidateType() == self.define.ValidateType.Verify and myPhone ~= mobile then
      ShowLoginTips(GetS(71037))
      return
    end
    if CheckMobileValid(mobile) then
      local result, uin = 0, 0
      ShowNoTransparentLoadLoop()
      result, uin = AccountManager:requestMobileCodeResetPassword(mobile)
      HideNoTransparentLoadLoop()
      print("MiniUIRetrieveAccountCtrl/SendVerifyCode phone = , result = , uin = ", mobile, result, uin)
      if result == ErrorCode.OK then
        self.model:SetValidateResetUin_Phone(uin)
        self.view:SetVCCodeBtnEnable(false)
        ShowLoginTips(GetS(3431))
        self:CoolTimeUpdate()
      else
        ShowLoginTips(GetS(t_ErrorCodeToString[result], result))
      end
    else
      ShowLoginTips(GetS(3419))
    end
  else
    local email = self.view:GetEmailText() or ""
    local myEmail = AccountSafetyManage:GetBindingEmail()
    if self.model:GetValidateType() == self.define.ValidateType.Verify and myEmail ~= email then
      ShowLoginTips(GetS(71038))
      return
    end
    if CheckEmailValid(email) then
      local result, uin = 0, 0
      ShowNoTransparentLoadLoop()
      result = AccountManager:email_bind_send_code(email, 5)
      HideNoTransparentLoadLoop()
      if result == ErrorCode.OK then
        self.model:SetValidateResetUin_Email(uin)
        self.view:SetVCCodeBtnEnable(false)
        ShowLoginTips(GetS(3431))
        self:CoolTimeUpdate()
      else
        ShowLoginTips(GetS(t_ErrorCodeToString[result], result))
      end
    else
      ShowLoginTips(GetS(3420))
    end
  end
end

function MiniUIRetrieveAccountCtrl:ResetPassword()
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowLoginTips(GetS(161))
    return
  end
  local email = self.view:GetEmailText()
  if not email or email == "" then
    ShowLoginTips(GetS(6087))
    return
  end
  if not CheckEmailValid(email) then
    ShowLoginTips(GetS(3420))
    return
  end
  local activateCode = self.view:GetVCCodeText()
  if not activateCode or activateCode == "" then
    ShowLoginTips(GetS(3570))
    return
  end
  local password = self.view:GetPasswordText()
  local code, tipId = CheckPasswordStandard(password)
  if code ~= 0 then
    self.view:SetPasswordRuleText(1, tipId)
    return
  end
  local passwd2 = self.view:GetPasswordAgainText()
  if passwd2 ~= password then
    self.view:SetPasswordRuleText(2, 1126)
    return
  end
  local beforeLogin = true
  if AccountManager.account and AccountManager.account.islogin then
    beforeLogin = false
  end
  ShowNoTransparentLoadLoop()
  local result, uin, bindNickName, uname = AccountManager:email_set_password_v2(email, activateCode, password, nil, beforeLogin)
  local saveData = {
    Password = password,
    Uin = uin,
    NickName = bindNickName,
    Uname = uname
  }
  print("reset_passwd_by_email result,bindNickName = ", uname, result, bindNickName, password)
  HideNoTransparentLoadLoop()
  local TextIDList = {
    3103,
    3107,
    3108,
    3109,
    3110,
    3111,
    3112,
    3113
  }
  local text = ""
  if not result or result == -1 then
    result = ErrorCode.TIMEOUT
    text = GetS(t_ErrorCodeToString[result], result)
  elseif 0 <= result and result <= 7 then
    text = GetS(TextIDList[result + 1])
  else
    text = GetS(t_ErrorCodeToString[result], result)
    if GetClientInfo():GetAppId() == 110 and AccountManager:isBindAccount() then
      text = GetS(3103)
      self:finish(true)
    end
  end
  
  local function checkNewLoginFunc()
    if not IsEnableNewLogin or IsEnableNewLogin() then
    end
  end
  
  if ErrorCode.OK == result then
    self.model:SetSaveData(saveData)
    local keyName = "GuideMap_" .. tostring(uin)
    setkv(keyName, 1)
    local params = {
      uin = uin,
      passwd = password,
      showType = "modifyPaswd",
      Uname = uname,
      NickName = bindNickName
    }
    print("resetpaswdxxx0", params)
    self:OnBtnCloseClick()
    GetInst("MiniUIManager"):OpenUI("main_password_changed_successfully", "miniui/miniworld/AccountMgr_new", "MiniUILoginResultAutoGen", params)
  else
    ShowLoginTips(text)
  end
  ShowPhtoneBindingAwardFrame()
end

function MiniUIRetrieveAccountCtrl:OnBtnSendClick()
  self:RunnInThread(function()
    self:SendVerifyCode()
  end)
end

local time = 0

function MiniUIRetrieveAccountCtrl:CoolTimeUpdate()
  time = 60
  threadpool:work(function()
    while 0 < time do
      time = time - 1
      self.view:SetCountDownTime(time)
      threadpool:wait(1)
    end
    self.view:SetVCCodeBtnEnable(true)
    self.view:SetCountDownTime(-1)
  end)
end

function MiniUIRetrieveAccountCtrl:OnBtnWatchPasswdClick()
  edit_passwd_state = not edit_passwd_state
  if self.view.widgets.edit_passwd.setPassword then
    self.view.widgets.edit_passwd:setPassword(edit_passwd_state)
  end
end

function MiniUIRetrieveAccountCtrl:OnBtnWatchPasswdAgainClick()
  edit_passwd_again_state = not edit_passwd_again_state
  if self.view.widgets.edit_passwd_again.setPassword then
    self.view.widgets.edit_passwd_again:setPassword(edit_passwd_again_state)
  end
end

function MiniUIRetrieveAccountCtrl:OnShow()
  local incommingData = self.model:GetIncomingParam()
  local showType = incommingData.showType
  local validateType = incommingData.validateType
  self.model:SetShowType(showType)
  self.model:SetValidateType(validateType)
  self.view:UpdateUI(showType, validateType)
end

function MiniUIRetrieveAccountCtrl:Refresh()
end

function MiniUIRetrieveAccountCtrl:OnRemove()
  time = 0
  edit_passwd_state = true
  edit_passwd_again_state = true
end

function MiniUIRetrieveAccountCtrl:OnBtnBackClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIRetrieveAccountAutoGen")
  LoginPopUIMgr:PopEventHandle()
end

function MiniUIRetrieveAccountCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIRetrieveAccountAutoGen")
  LoginPopUIMgr:PopEventHandle()
end

function MiniUIRetrieveAccountCtrl:SavePassword2File(uin, bindNickName, saveData, saveType)
  local uin = uin or GetMyUin()
  local nickName = bindNickName or AccountManager:getNickName() or ""
  if nickName ~= "" then
    nickName = nickName .. " "
  end
  local saveData = saveData or self.model:GetSaveData()
  if GetClientInfo():isPC() then
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local fileName = "MiniPassword"
      local path = prefix .. "/" .. fileName .. ".txt"
      local content = self:GetSaveFileContent(uin, nickName, saveData)
      print("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        print("OK")
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
    end
    self:finish(true)
  elseif not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
    local content = self:GetSaveFileContent(uin, nickName, saveData)
    GetClientInfo():clickCopy(content)
    ShowLoginTips(GetS(50626))
    self:finish(true)
  else
    SetSnapshottypeValue(100)
    SnapshotForShare:requestSaveSnapshot()
    local i = 1
    while i < 10 do
      if SnapshotForShare:isSnapshotFinished() then
        self:finish(true)
        return
      end
      i = i + 1
      threadpool:wait(0.1)
    end
  end
end

function MiniUIRetrieveAccountCtrl:GetSaveFileContent(uin, nickName, saveData)
  local digital_pw = GetS(3073)
  local Password = saveData and saveData.Password or ""
  local title = nickName .. GetS(9167)
  local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. Password .. "\n"
  print("GetSaveFileContent content = ", content)
  return content
end

function MiniUIRetrieveAccountCtrl:finish(bNeedRefreshParent)
  self:OnBtnCloseClick()
end
