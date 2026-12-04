local PhoneValidateCtrl = Class("PhoneValidateCtrl", ClassList.UIBaseCtrl)

function PhoneValidateCtrl:Create(param)
  return ClassList.PhoneValidateCtrl.new(param)
end

function PhoneValidateCtrl:Init(param)
  self.define.ShowType = {Phone = "Phone", Email = "Email"}
  self.define.ValidateType = {
    Forget = "Forget",
    Modify = "Modify",
    Verify = "Verify"
  }
  self.enableEscapeClose = true
end

function PhoneValidateCtrl:Start()
end

function PhoneValidateCtrl:Refresh()
end

function PhoneValidateCtrl:Reset()
end

function PhoneValidateCtrl:ShowUI(showType, validateType)
  self.model:SetShowType(showType)
  self.model:SetValidateType(validateType)
  self.view:UpdateUI(showType, validateType)
end

function PhoneValidateCtrl:CloseBtn_OnClick(directClose)
  IsShowVerifyBox = false
  GetInst("UIManager"):Close(self.define.uiName)
  self:SetFrameLevel()
  if not directClose then
    if self.model:GetValidateType() ~= self.define.ValidateType.Verify then
      ClearReturnEvent()
    elseif GetClientInfo():isApple() then
      g_returnToLoginFrame()
    else
      GetClientApp():GameExit(true)
    end
  end
end

function PhoneValidateCtrl:ReturnBtn_OnClick()
  IsShowVerifyBox = false
  GetInst("UIManager"):Close(self.define.uiName)
  self:SetFrameLevel()
  if self.model:GetValidateType() ~= self.define.ValidateType.Verify then
    PopEventHandle()
  elseif GetClientInfo():isApple() then
    g_returnToLoginFrame()
  else
    GetClientApp():GameExit(true)
  end
end

function PhoneValidateCtrl:RequestVCBtn_OnClick()
  local showType = self.model:GetShowType()
  local validateType = self.model:GetValidateType()
  if showType == self.define.ShowType.Phone then
    local mobile = self.view:GetPhoneEdit():GetText() or ""
    local myPhone = AccountSafetyManage:GetBindingPhone()
    if self.model:GetValidateType() == self.define.ValidateType.Verify and myPhone ~= mobile then
      ShowGameTipsWithoutFilter(GetS(71037), 3)
      return
    end
    if CheckMobileValid(mobile) then
      local result, uin = 0, 0
      result, uin = AccountManager:requestMobileCodeResetPassword(mobile)
      if result == 0 then
        self.model:SetValidateResetUin_Phone(uin)
        self.view:GetRequestVCBtn():Disable()
        self.view:GetVCBtnNormal():SetGray(true)
        ShowGameTipsWithoutFilter(GetS(3431), 3)
        self:CoolTimeUpdate()
      else
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTipsWithoutFilter(GetS(3419), 3)
    end
  else
    local email = self.view:GetEmailEdit():GetText() or ""
    local myEmail = AccountSafetyManage:GetBindingEmail()
    if self.model:GetValidateType() == self.define.ValidateType.Verify and myEmail ~= email then
      ShowGameTipsWithoutFilter(GetS(71038), 3)
      return
    end
    if CheckEmailValid(email) then
      local result, uin = 0, 0
      result, uin = AccountManager:send_email_verify_code(email)
      if result == ErrorCode.OK then
        self.model:SetValidateResetUin_Email(uin)
        self.view:GetRequestVCBtn():Disable()
        self.view:GetVCBtnNormal():SetGray(true)
        ShowGameTipsWithoutFilter(GetS(3431), 3)
        self:CoolTimeUpdate()
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end

function PhoneValidateCtrl:CoolTimeUpdate()
  local time = 60
  threadpool:work(function()
    while 0 < time do
      time = time - 1
      self.view:GetVCBtnText():SetText(GetS(3418) .. "(" .. time .. ")")
      threadpool:wait(1)
    end
    self.view:GetVCBtnText():SetText(GetS(3418))
    self.view:GetVCBtnNormal():SetGray(false)
    self.view:GetRequestVCBtn():Enable()
  end)
end

function PhoneValidateCtrl:SwitchBtn_OnClick()
  local showType = self.model:GetShowType()
  local validateType = self.model:GetValidateType()
  local phone = AccountSafetyManage:GetBindingPhone()
  local email = AccountSafetyManage:GetBindingEmail()
  if showType == self.define.ShowType.Phone then
    if validateType == self.define.ValidateType.Modify or validateType == self.define.ValidateType.Verify and AccountManager:hasBindedEmail() == 0 then
      ShowGameTipsWithoutFilter(GetS(32126))
      return
    end
    showType = self.define.ShowType.Email
  elseif showType == self.define.ShowType.Email then
    if validateType == self.define.ValidateType.Modify or validateType == self.define.ValidateType.Verify and AccountManager:hasBindedPhone() == 0 then
      ShowGameTipsWithoutFilter(GetS(32125))
      return
    end
    showType = self.define.ShowType.Phone
  end
  self.model:SetShowType(showType, validateType)
  self.view:UpdateUI(showType, validateType)
end

function PhoneValidateCtrl:OKBtn_OnClick()
  local showType = self.model:GetShowType()
  local validateType = self.model:GetValidateType()
  if showType == self.define.ShowType.Phone then
    local mobile = self.view:GetPhoneEdit():GetText()
    if CheckMobileValid(mobile) then
      local code = self.view:GetVCEdit():GetText()
      if CheckVCValid(code) then
        if AccountManager:checkResetPasswordCode(mobile, code) then
          local uin = self.model:GetValidateResetUin_Phone()
          if uin == 0 then
            ShowGameTips(GetS(6217), 3)
          elseif self.define.ValidateType.Verify == validateType then
            GetInst("UIManager"):Close(self.define.uiName)
            IsShowVerifyBox = false
            standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "-", "view")
            standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ConfirmButton_1", "view")
            standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ChangePasswordButton", "view")
            MessageBox(53, GetS(71012), function(btn)
              if btn == "left" then
                standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ChangePasswordButton", "click")
                ShowGameTips(GetS(3575), 3)
                OpenActivateAccountPanel("Mobile", code, uin)
              elseif btn == "right" then
                standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ConfirmButton_1", "click")
              end
            end)
          else
            ShowGameTips(GetS(3575), 3)
            OpenActivateAccountPanel("Mobile", code, uin)
            GetInst("UIManager"):Close(self.define.uiName)
          end
        else
          ShowGameTips(GetS(3421), 3)
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTipsWithoutFilter(GetS(3419), 3)
    end
  elseif showType == self.define.ShowType.Email then
    local email = self.view:GetEmailEdit():GetText()
    if CheckEmailValid(email) then
      local code = self.view:GetVCEdit():GetText()
      if CheckVCValid(code) then
        if AccountManager:check_email_verify_code(email, code) then
          local uin = self.model:GetValidateResetUin_Email()
          if uin == 0 then
            ShowGameTips(GetS(6217), 3)
          elseif self.define.ValidateType.Verify == validateType then
            GetInst("UIManager"):Close(self.define.uiName)
            IsShowVerifyBox = false
            standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "-", "view")
            standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ConfirmButton_1", "view")
            standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ChangePasswordButton", "view")
            MessageBox(53, GetS(71012), function(btn)
              if btn == "left" then
                standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ChangePasswordButton", "click")
                ShowGameTips(GetS(3575), 3)
                OpenActivateAccountPanel("Email", code, uin)
              elseif btn == "right" then
                standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ConfirmButton_1", "click")
              end
            end)
          else
            ShowGameTips(GetS(3575), 3)
            OpenActivateAccountPanel("Email", code, uin)
            GetInst("UIManager"):Close(self.define.uiName)
          end
        else
          ShowGameTips(GetS(3421), 3)
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(6087), 3)
    end
  end
end

function PhoneValidateCtrl:SwitchUser_OnClick()
  GetInst("UIManager"):Open("SwitchAccountUI")
end

function PhoneValidateCtrl:SetFrameLevel(level)
  self.view:SetFrameLevel(level)
end
