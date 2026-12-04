local BindConfirmCtrl = Class("BindConfirmCtrl", ClassList.UIBaseCtrl)

function BindConfirmCtrl:Create(param)
  return ClassList.BindConfirmCtrl.new(param)
end

function BindConfirmCtrl:Init(param)
  self.super:Init(param)
  self.define.ShowType = {Phone = "Phone", Email = "Email"}
  self.enableEscapeClose = true
end

function BindConfirmCtrl:Start()
end

function BindConfirmCtrl:Refresh()
  self.view:UpdateUI(self.model:GetShowType(), self.model:GetSrcType())
end

function BindConfirmCtrl:Reset()
end

function BindConfirmCtrl:CloseBtn_OnClick(isAuto)
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
  local cbFunc = self.model:GetIncommonCallFunc()
  if cbFunc and not isAuto then
    cbFunc("close")
  end
end

function BindConfirmCtrl:ReturnBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  PopEventHandle()
  local cbFunc = self.model:GetIncommonCallFunc()
  if cbFunc then
    cbFunc("close")
  end
end

function BindConfirmCtrl:NextBtn_OnClick()
  local showType = self.model:GetShowType()
  local srcType = self.model:GetSrcType()
  local sureCallback = self.model:GetSureCallback()
  print("NextBtn_OnClick showType", showType)
  print("NextBtn_OnClick srcType", srcType)
  print("NextBtn_OnClick sureCallback", sureCallback)
  if showType == self.define.ShowType.Phone then
    local mobile = self.view:GetPhoneEdit():GetText()
    if self:CheckPhoneEmailEqual(mobile, showType) then
      ShowGameTips(GetS(120156), 3)
    elseif CheckMobileValid(mobile) then
      ShowNoTransparentLoadLoop()
      local errorcode, msg = AccountManager:phone_check(mobile)
      print("NextBtn_OnClick1 errorcode ", errorcode)
      print("NextBtn_OnClick1 msg ", msg)
      if errorcode and errorcode == ErrorCode.OK then
        GetInst("UIManager"):Close(self.define.uiName)
        if sureCallback then
          sureCallback(mobile)
        end
      elseif errorcode and errorcode == ErrorCode.PRECHECK_SMS_PHONENUM_HAS_ALREADY_BEAN_BOUND then
        self:ShowAlertDlg()
      elseif errorcode and errorcode ~= ErrorCode.OK then
        ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
      elseif msg and type(msg) == "string" then
        ShowGameTips(tostring(msg), 3)
      end
      HideNoTransparentLoadLoop()
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif showType == self.define.ShowType.Email then
    local email = self.view:GetEmailEdit():GetText()
    if self:CheckPhoneEmailEqual(email, showType) then
      ShowGameTips(GetS(120157), 3)
    elseif CheckEmailValid(email) then
      ShowNoTransparentLoadLoop()
      local errorcode, result, msg
      if LoginService:UseLoginV2() then
        errorcode, result, msg = AccountManager:email_bind_status_check_v2(email)
        if errorcode == ErrorCode.OK then
          if result then
            if sureCallback then
              sureCallback(email)
              self:CloseBtn_OnClick(true)
            end
          else
            ShowGameTips(GetS(120142), 3)
          end
        else
          ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
        end
      else
        errorcode, result, msg = AccountManager:email_bind_status_check(email)
        print("NextBtn_OnClick2 errorcode ", errorcode)
        print("NextBtn_OnClick2 msg ", msg)
        if errorcode and errorcode == ErrorCode.PRECHECK_EMAIL_NOT_BOUND then
          GetInst("UIManager"):Close(self.define.uiName)
          if sureCallback then
            sureCallback(email)
          end
        elseif errorcode and errorcode == ErrorCode.OK then
          ShowGameTips(GetS(120142), 3)
        elseif errorcode and errorcode == ErrorCode.PRECHECK_EMAIL_HAS_ALREADY_BEAN_BOUND then
          self:ShowAlertDlg()
        elseif errorcode and errorcode ~= ErrorCode.OK then
          ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
        elseif msg and type(msg) == "string" then
          ShowGameTips(tostring(msg), 3)
        end
      end
      HideNoTransparentLoadLoop()
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end

function BindConfirmCtrl:CheckPhoneEmailEqual(numberStr, showType)
  if not numberStr then
    return false
  end
  if showType == self.define.ShowType.Phone and AccountManager:hasBindedPhone() == 1 then
    return numberStr == tostring(AccountSafetyManage:GetBindingPhone())
  elseif showType == self.define.ShowType.Email and AccountManager:hasBindedEmail() == 1 then
    return numberStr == tostring(AccountSafetyManage:GetBindingEmail())
  end
  return false
end

function BindConfirmCtrl:GetEditPhoneEmail()
  local showType = self.model:GetShowType()
  local phoneEmail = ""
  if showType == self.define.ShowType.Phone then
    phoneEmail = self.view:GetPhoneEdit():GetText()
  elseif showType == self.define.ShowType.Email then
    phoneEmail = self.view:GetEmailEdit():GetText()
  end
  return phoneEmail
end

function BindConfirmCtrl:ShowAlertDlg()
  local showType = self.model:GetShowType()
  local tips = ""
  local content = ""
  if showType == self.define.ShowType.Phone then
    tips = GetS(120147)
    content = GetS(120148)
  elseif showType == self.define.ShowType.Email then
    tips = GetS(120152)
    content = GetS(120149)
  end
  self.view:ShowAlertDlg(tips, content)
end

function BindConfirmCtrl:AlertCancle_Clicked()
  self.view:HideAlertDlg()
end

function BindConfirmCtrl:AlertContinue_Clicked()
  self.view:HideAlertDlg()
  GetInst("UIManager"):Close(self.define.uiName)
  local sureCallback = self.model:GetSureCallback()
  local phoneEmail = self:GetEditPhoneEmail()
  print("AlertContinue_Clicked phoneEmail", phoneEmail)
  if sureCallback then
    sureCallback(phoneEmail)
  end
end
