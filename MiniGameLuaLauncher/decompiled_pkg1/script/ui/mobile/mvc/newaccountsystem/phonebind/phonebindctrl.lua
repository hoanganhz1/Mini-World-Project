local PhoneBindCtrl = Class("PhoneBindCtrl", ClassList.UIBaseCtrl)

function PhoneBindCtrl:Create(param)
  return ClassList.PhoneBindCtrl.new(param)
end

function PhoneBindCtrl:Init(param)
  self.super:Init(param)
  self.define.ShowType = {Phone = "Phone", Email = "Email"}
  self.define.BindType = {Bind = "Bind", UnBind = "UnBind"}
  self.data = {}
  self.data.countDownTime = 60
  self.data.coolTimerGid = 0
end

function PhoneBindCtrl:Start()
end

function PhoneBindCtrl:Refresh()
  standReportEvent("26", "MAIL_BIND_POPUP_TOP", "-", "view")
end

function PhoneBindCtrl:Reset()
  print("PhoneBindCtrl:Reset")
  self:CloseCoolTimer()
end

function PhoneBindCtrl:ShowUI(showType, bindType, callback)
  self.model:SetShowType(showType)
  self.model:SetBindType(bindType)
  self.model:SetBindCallback(callback)
  self.view:UpdateUI(showType, bindType, self.model:GetChangeBindPhoneEmail(), self.model:IsChangeBind())
  if showType == "Email" and bindType == "Bind" then
  elseif showType == "Phone" and bindType == "Bind" then
    standReportEvent("44", "PHONE_BIND_POPUP", "-", "view")
    standReportEvent("44", "PHONE_BIND_POPUP", "Close", "view")
    standReportEvent("44", "PHONE_BIND_POPUP", "Return", "view")
    standReportEvent("44", "PHONE_BIND_POPUP", "VerificationCode", "view")
    standReportEvent("44", "PHONE_BIND_POPUP", "BindButton", "view")
  end
end

function PhoneBindCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
  if self.model.data.ShowType == "Phone" and self.model.data.BindType == "Bind" then
    standReportEvent("44", "PHONE_BIND_POPUP", "Close", "click")
  elseif self.model.data.ShowType == "Email" and self.model.data.BindType == "Bind" then
    standReportEvent("26", "MAIL_BIND_POPUP_TOP", "close", "click")
  end
  local cbFunc = self.model:GetBindCallback()
  if cbFunc then
    cbFunc("close")
  end
end

function PhoneBindCtrl:ReturnBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  local cbFunc = self.model:GetBindCallback()
  if cbFunc then
    cbFunc("close")
    return
  end
  PopEventHandle()
  if self.model.data.ShowType == "Phone" and self.model.data.BindType == "Bind" then
    standReportEvent("44", "PHONE_BIND_POPUP", "Return", "click")
  elseif self.model.data.ShowType == "Email" and self.model.data.BindType == "Bind" then
    standReportEvent("26", "MAIL_BIND_POPUP_TOP", "close", "click")
  end
end

function PhoneBindCtrl:ReturnFirstPage()
  GetInst("UIManager"):Close(self.define.uiName)
  PopEventHandleToEventName(self.model:GetFallbackStep())
end

function PhoneBindCtrl:RequestVCBtn_OnClick()
  local showType = self.model:GetShowType()
  local bindType = self.model:GetBindType()
  local bind = bindType == self.define.BindType.UnBind and 2 or 1
  local changeUnBindCallback = self.model:GetChangeUnBindCallback()
  print("RequestVCBtn_OnClick showType", showType)
  print("RequestVCBtn_OnClick bindType", bindType)
  print("RequestVCBtn_OnClick bind", bind)
  print("RequestVCBtn_OnClick changeUnBindCallback", changeUnBindCallback)
  if self.model.data.ShowType == "Phone" and self.model.data.BindType == "Bind" then
    standReportEvent("44", "PHONE_BIND_POPUP", "VerificationCode", "click")
  end
  if showType == self.define.ShowType.Phone then
    local mobile = ""
    if bind == 1 then
      mobile = self.view:GetPhoneEdit():GetText() or ""
    else
      mobile = self.view.UnBindPhone
    end
    if CheckMobileValid(mobile) then
      local result = ErrorCode.FAILED
      if bind == 2 then
        if changeUnBindCallback then
          result = AccountManager:change_phone_send_verify_code_unbind_old()
        else
          result = AccountManager:requestMobileVerificationCode(mobile, bind)
        end
      else
        result = AccountManager:change_phone_send_verify_code_bind_new(mobile)
      end
      print("PhoneBindCtrl/RequestVCBtn_OnClick phone = , bind = , result = ", mobile, bind, result)
      if result == ErrorCode.OK then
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
    local email = ""
    if bind == 1 then
      email = self.view:GetEmailEdit():GetText() or ""
    else
      email = self.view.UnBindMail
    end
    if CheckEmailValid(email) then
      local result = ErrorCode.FAILED
      if bind == 2 then
        if changeUnBindCallback then
          result = AccountManager:change_email_send_verify_code_unbind_old()
        else
          result = AccountManager:requestEmailVerificationCode(email, bind)
        end
      elseif LoginService:UseLoginV2() then
        result = AccountManager:email_bind_send_code(email, 1)
      else
        result = AccountManager:change_email_send_verify_code_bind_new(email)
      end
      print("PhoneBindCtrl/RequestVCBtn_OnClick email = , bind = , result = ", email, bind, result)
      if result == ErrorCode.OK then
        self.view:GetRequestVCBtn():Disable()
        self.view:GetVCBtnNormal():SetGray(true)
        ShowGameTipsWithoutFilter(GetS(3431), 3)
        self:CoolTimeUpdate()
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(6087), 3)
    end
  end
end

function PhoneBindCtrl:CloseCoolTimer()
  print("self.data.coolTimerGid", self.data.coolTimerGid)
  if self.data.coolTimerGid > 0 then
    threadpool:kick(self.data.coolTimerGid)
    self.data.coolTimerGid = 0
    self.view:GetVCBtnText():SetText(GetS(3418))
    self.view:GetVCBtnNormal():SetGray(false)
    self.view:GetRequestVCBtn():Enable()
  end
end

function PhoneBindCtrl:CoolTimeUpdate()
  local time = self.data.countDownTime
  self:CloseCoolTimer()
  self.data.coolTimerGid = threadpool:timer(self.data.countDownTime, 1, function()
    time = time - 1
    self.view:GetVCBtnText():SetText(GetS(3418) .. "(" .. time .. ")")
    if time <= 0 then
      self.view:GetVCBtnText():SetText(GetS(3418))
      self.view:GetVCBtnNormal():SetGray(false)
      self.view:GetRequestVCBtn():Enable()
    end
  end, nil)
end

function PhoneBindCtrl:OKBtn_OnClick()
  local showType = self.model:GetShowType()
  local bindType = self.model:GetBindType()
  local bind = bindType == self.define.BindType.UnBind and 2 or 1
  local changeUnBindCallback = self.model:GetChangeUnBindCallback()
  local ChangeBindOldVercode = self.model:GetChangeBindOldVercode()
  local isEnd = self.model:IsBindPhoneEnd()
  print("OKBtn_OnClick showType", showType)
  print("OKBtn_OnClick bindType", bindType)
  print("OKBtn_OnClick bind", bind)
  print("OKBtn_OnClick changeUnBindCallback", changeUnBindCallback)
  print("OKBtn_OnClick ChangeBindOldVercode", ChangeBindOldVercode)
  print("OKBtn_OnClick isEnd", isEnd)
  if self.model.data.ShowType == "Phone" and self.model.data.BindType == "Bind" then
    standReportEvent("44", "PHONE_BIND_POPUP", "BindButton", "click")
  end
  if showType == self.define.ShowType.Phone then
    local mobile = ""
    if bind == 2 then
      mobile = self.view.UnBindPhone
    else
      mobile = self.view:GetPhoneEdit():GetText()
    end
    if CheckMobileValid(mobile) then
      local code = self.view:GetVCEdit():GetText()
      if CheckVCValid(code) then
        local result = ErrorCode.FAILED
        if bind == 2 then
          if changeUnBindCallback then
            result = AccountManager:change_phone_verify_code(mobile, code)
          else
            result = AccountManager:requestMobileVerifyCode(mobile, code, bind)
          end
        elseif ChangeBindOldVercode then
          result = AccountManager:change_bind_phone(ChangeBindOldVercode, mobile, code)
        else
          result = AccountManager:bind_phone_new(mobile, code)
        end
        print("OKBtn_OnClick 1-result", result)
        if result == ErrorCode.OK then
          if changeUnBindCallback and bind == 2 then
            GetInst("UIManager"):Close(self.define.uiName)
            changeUnBindCallback(true, code)
          else
            if bind == 2 then
              ShowGameTips(GetS(100214), 3)
            elseif ChangeBindOldVercode then
              ShowGameTipsWithoutFilter(string.format(GetS(120151), tostring(AccountManager:getUin())), 3)
            else
              ShowGameTipsWithoutFilter(string.format(GetS(120150), tostring(AccountManager:getUin())), 3)
            end
            if AccountManager.data_update then
              AccountManager:data_update()
            end
            if isEnd then
              self:ReturnFirstPage()
            else
              self:ReturnBtn_OnClick()
            end
            if bind == 1 then
              BpReportEventOnHold("authphone")
            end
          end
        elseif t_ErrorCodeToString then
          ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
        else
          ShowGameTips(GetS(3421), 3)
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif showType == self.define.ShowType.Email then
    local email = ""
    if bind == 2 then
      email = self.view.UnBindMail
    else
      email = self.view:GetEmailEdit():GetText()
    end
    if CheckEmailValid(email) then
      local code = self.view:GetVCEdit():GetText()
      if CheckVCValid(code) then
        local scene_info = {
          scene_id = "27",
          card_id = "MAIL_BIND_POPUP_TOP",
          comp_id = "",
          event_code = "click",
          cid_type = "",
          cid = ""
        }
        local extraParams = {
          scene_info = scene_info,
          exp_ids = "",
          resson = "user"
        }
        local result = ErrorCode.FAILED
        if bind == 2 then
          if changeUnBindCallback then
            result = AccountManager:change_email_verify_code(email, code)
          else
            result = AccountManager:requestVerifyEmail(email, code, bind)
          end
        elseif LoginService:UseLoginV2() then
          result = AccountManager:bindEmailv2(email, code)
        elseif ChangeBindOldVercode then
          result = AccountManager:change_bind_email(ChangeBindOldVercode, email, code, extraParams)
        else
          result = AccountManager:bind_email_new(email, code, extraParams)
        end
        print("OKBtn_OnClick 2-result", result)
        if result == ErrorCode.OK then
          local cbFunc = self.model:GetBindCallback()
          if cbFunc then
            cbFunc("bind")
          end
          if changeUnBindCallback and bind == 2 then
            GetInst("UIManager"):Close(self.define.uiName)
            changeUnBindCallback(true, code)
          else
            if bind == 2 then
              ShowGameTips(GetS(100214), 3)
            else
              local uin = getShortUin(AccountManager:getUin())
              if ChangeBindOldVercode then
                ShowGameTipsWithoutFilter(string.format(GetS(120155), tostring(uin)), 3)
              else
                ShowGameTipsWithoutFilter(string.format(GetS(120154), tostring(uin)), 3)
              end
            end
            if AccountManager.data_update then
              AccountManager:data_update()
            end
            if isEnd then
              self:ReturnFirstPage()
            else
              self:ReturnBtn_OnClick()
            end
            if bind == 1 then
              BpReportEventOnHold("authmail")
            end
          end
        elseif t_ErrorCodeToString then
          ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
        else
          ShowGameTips(GetS(3421), 3)
        end
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3420), 3)
    end
  end
end
