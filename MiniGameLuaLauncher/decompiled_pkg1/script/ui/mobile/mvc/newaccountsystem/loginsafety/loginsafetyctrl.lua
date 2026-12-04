local LoginSafetyCtrl = Class("LoginSafetyCtrl", ClassList.UIBaseCtrl)

function LoginSafetyCtrl:Create(param)
  return ClassList.LoginSafetyCtrl.new(param)
end

function LoginSafetyCtrl:Init(param)
  self.define.ShowType = {Phone = "Phone", Email = "Email"}
  self.define.SafetyType = {
    Safety = "Safety",
    LoginSafety = "LoginSafety"
  }
end

function LoginSafetyCtrl:Start()
  if isAbroadEvn() then
    self:Oversea_ShowEmail_only()
  end
end

function LoginSafetyCtrl:Refresh()
end

function LoginSafetyCtrl:Reset()
  local saftyType = self.model:GetSafetyType()
  if saftyType == self.define.SafetyType and isEnterGame then
    isEnterGame = false
  end
end

function LoginSafetyCtrl:ShowUI(showType, safetyType)
  self.model:SetShowType(showType)
  self.model:SetSafetyType(safetyType)
  self.view:UpdateUI(showType, safetyType)
end

function LoginSafetyCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
end

function LoginSafetyCtrl:ReturnBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  PopEventHandle()
end

function LoginSafetyCtrl:RequestVCBtn_OnClick()
  local showType = self.model:GetShowType()
  local safetyType = self.model:GetSafetyType()
  local typ = safetyType == self.define.SafetyType.Safety and 4 or 3
  if showType == self.define.ShowType.Phone then
    local mobile = self.view:GetPhoneEdit():GetText() or ""
    if CheckMobileValid(mobile) then
      local result = AccountManager:requestMobileVerificationCode(mobile, typ)
      print("LoginSafetyCtrl/RequestVCBtn_OnClick phone = , result = , typ = ", mobile, result, typ)
      if result == 0 then
        self.view:GetRequestVCBtn():Disable()
        self.view:GetVCBtnNormal():SetGray(true)
        ShowGameTipsWithoutFilter(GetS(3431), 3)
        self:CoolTimeUpdate()
      elseif result == ErrorCode.PRECHECK_SMS_PHONENUM_BINDED_DIFF then
        ShowGameTips(GetS(3419), 3)
      else
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTipsWithoutFilter(GetS(3419), 3)
    end
  else
    local email = self.view:GetEmailEdit():GetText() or ""
    if CheckEmailValid(email) then
      local result = AccountManager:requestEmailVerificationCode(email, typ)
      print("LoginSafetyCtrl/RequestVCBtn_OnClick email = , result = , typ = ", email, result, typ)
      if result == ErrorCode.OK then
        self.view:GetRequestVCBtn():Disable()
        self.view:GetVCBtnNormal():SetGray(true)
        ShowGameTipsWithoutFilter(GetS(3431), 3)
        self:CoolTimeUpdate()
      elseif result == ErrorCode.PRECHECK_SMS_PHONENUM_BINDED_DIFF then
        ShowGameTips(GetS(3420), 3)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end

function LoginSafetyCtrl:CoolTimeUpdate()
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

function LoginSafetyCtrl:SwitchBtn_OnClick()
  local showType = self.model:GetShowType()
  local safetyType = self.model:GetSafetyType()
  if showType == self.define.ShowType.Phone then
    showType = self.define.ShowType.Email
  elseif showType == self.define.ShowType.Email then
    showType = self.define.ShowType.Phone
  end
  self.model:SetShowType(showType, safetyType)
  self.view:UpdateUI(showType, safetyType)
end

function LoginSafetyCtrl:Oversea_ShowEmail_only()
  local showType = self.define.ShowType.Email
  local safetyType = self.model:GetSafetyType()
  self.model:SetShowType(showType, safetyType)
  self.view:UpdateUI(showType, safetyType)
  self.view.Switch:Hide()
end

function LoginSafetyCtrl:OKBtn_OnClick()
  local showType = self.model:GetShowType()
  local safetyType = self.model:GetSafetyType()
  local typ = safetyType == self.define.SafetyType.Safety and 4 or 3
  if showType == self.define.ShowType.Phone then
    local mobile = self.view:GetPhoneEdit():GetText()
    if CheckMobileValid(mobile) then
      local code = self.view:GetVCEdit():GetText()
      if CheckVCValid(code) then
        if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
          return
        end
        if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
          return
        end
        local result = AccountManager:requestMobileVerifyCode(mobile, code, typ)
        if result == ErrorCode.OK then
          print("LoginSafetyCtrl/OKBtn_OnClick phone = , code = , typ = ", mobile, code, typ)
          if typ == 3 then
            self:CloseBtn_OnClick()
          elseif typ == 4 then
            local state = AccountSafetyCheck:GetSwitchState()
            SetSwitchBtnState("AccountBindSafetyCheckSwitch", state and 1 or 0)
            self:ReturnBtn_OnClick()
          end
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Succeed
        else
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Failure
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif showType == self.define.ShowType.Email then
    local email = self.view:GetEmailEdit():GetText()
    if CheckEmailValid(email) then
      local code = self.view:GetVCEdit():GetText()
      if CheckVCValid(code) then
        if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
          return
        end
        if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
          return
        end
        local result = AccountManager:requestVerifyEmail(email, code, typ)
        if result == ErrorCode.OK then
          print("LoginSafetyCtrl/OKBtn_OnClick phone = , code = , typ = ", mobile, code, typ)
          if typ == 3 then
            self:CloseBtn_OnClick()
          elseif typ == 4 then
            local state = AccountSafetyCheck:GetSwitchState()
            SetSwitchBtnState("AccountBindSafetyCheckSwitch", state and 1 or 0)
            self:ReturnBtn_OnClick()
          end
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Succeed
        else
          AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Failure
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end
