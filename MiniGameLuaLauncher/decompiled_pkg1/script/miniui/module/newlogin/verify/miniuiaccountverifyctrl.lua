local MiniUIAccountVerifyCtrl = Class("MiniUIAccountVerifyCtrl", ClassList.UIBaseCtrl)
local SHOW_TYPE = {
  UnBindEmail = "unbind",
  BindEmail = "bind",
  Password = "password",
  verify = "verify"
}
local OPERATE_TYPE = {
  PASSWORD = 0,
  BIND_EMAIL = 1,
  UNBIND_EMAIL = 2,
  DOUBLE_VERIFY = 3
}

function MiniUIAccountVerifyCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountVerifyCtrl:Init(param)
  self.super.Init(self, param)
  self.curShowType = -1
end

function MiniUIAccountVerifyCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_submit, UIEventType_Click, self.OnBtnSubmitClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_send, UIEventType_Click, self.OnBtnSendClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_send_2, UIEventType_Click, self.OnBtnSendClick, self)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.input_bind_email, UIEventType_LostFocus, function(obj, context)
    obj:setText(string.lower(obj:getText()))
  end, self)
end

function MiniUIAccountVerifyCtrl:OnBtnSubmitClick()
  local incommingData = self.model:GetIncomingParam()
  print("MiniUIAccountVerifyCtrl:OnBtnSubmitClick/incommingData =", incommingData)
  if incommingData.ShowType == SHOW_TYPE.Password then
    local password = self.view:GetInputPassword()
    if password and password ~= "" then
      if CheckLoginPasswordInvalid(password) == false then
        ShowLoginTips(GetS(1049))
        return
      end
      if incommingData.callFunc then
        incommingData.callFunc(false, password)
      end
    end
  elseif incommingData.ShowType == SHOW_TYPE.BindEmail then
    local fromType = incommingData.fromType
    self:RunInThread(function()
      self:BindEmail(fromType)
    end)
  elseif incommingData.ShowType == SHOW_TYPE.UnBindEmail then
    self:RunInThread(function()
      self:UnbindEmail()
    end)
  elseif incommingData.ShowType == SHOW_TYPE.verify then
    self:RunInThread(function()
      self:DoubleVerify()
    end)
  end
end

function MiniUIAccountVerifyCtrl:DoubleVerify()
  local typ = self.AthType or 4
  local email = self.view:GetBindEmailInput()
  if CheckEmailValid(email) then
    local code = self.view:GetBindEmailVCCodeText()
    if CheckVCValid(code) then
      if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
        return
      end
      if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
        return
      end
      local result = AccountManager:requestVerifyEmail(email, code, typ, true)
      if result == ErrorCode.OK then
        print("MiniUIAccountVerifyCtrl/DoubleVerify phone = , code = , typ = ", mobile, code, typ)
        if typ == 3 then
          self:OnBtnCloseClick()
        elseif typ == 4 then
          local state = AccountSafetyCheck:GetSwitchState()
          local callfunc = self.model:GetBindCallFunc()
          if callfunc then
            callfunc(state)
          end
          GetInst("MiniUIManager"):CloseUI("MiniUIAccountVerifyAutoGen")
        end
        AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Succeed
      else
        AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Failure
      end
    else
      ShowLoginTips(GetS(3421))
    end
  else
    ShowLoginTips(GetS(3420))
  end
end

function MiniUIAccountVerifyCtrl:UnbindEmail()
  local email = AccountSafetyManage:GetBindingEmail() or ""
  print("MiniUIAccountVerifyCtrl:UnBindEmail() email = ", email)
  local activateCode = self.view:GetUnBindEmailVCCodeText()
  if not activateCode or activateCode == "" then
    ShowLoginTips(GetS(3570))
    return
  end
  local result = AccountManager:requestVerifyEmail(email, activateCode, 2)
  if result == ErrorCode.OK then
    if AccountManager.data_update then
      AccountManager:data_update()
    end
    ShowLoginTips(GetS(100214), function()
      local callFunc = self.model:GetBindCallFunc()
      if callFunc then
        callFunc()
      else
        LoginPopUIMgr:PopEventHandle()
      end
      GetInst("MiniUIManager"):CloseUI("MiniUIAccountVerifyAutoGen")
    end)
  else
    ShowLoginTips(GetS(t_ErrorCodeToString[result]))
  end
end

function MiniUIAccountVerifyCtrl:BindEmail(fromType)
  local email = self.view:GetBindEmailInput()
  local activateCode = self.view:GetBindEmailVCCodeText()
  if not activateCode or activateCode == "" then
    ShowLoginTips(GetS(3570))
    return
  end
  if not email then
    ShowLoginTips(GetS(6087))
    return
  end
  ShowNoTransparentLoadLoop()
  local result = AccountManager:bindEmailv2(email, activateCode, false)
  HideNoTransparentLoadLoop()
  if result == ErrorCode.OK then
    if fromType ~= "register" and AccountManager.data_update then
      AccountManager:data_update()
    end
    local uin = getShortUin(AccountManager:getUin())
    GetInst("MiniUIManager"):CloseUI("MiniUIAccountVerifyAutoGen")
    ShowLoginTips(string.format(GetS(120154), tostring(uin)), function()
      local cbFunc = self.model:GetBindCallFunc()
      if cbFunc then
        cbFunc()
      else
        LoginPopUIMgr:PopEventHandle()
      end
    end)
  else
    ShowLoginTips(GetS(t_ErrorCodeToString[result]))
  end
end

function MiniUIAccountVerifyCtrl:OnBtnSendClick()
  self:RunInThread(function()
    local email = ""
    if self.curShowType == OPERATE_TYPE.UNBIND_EMAIL then
      email = AccountSafetyManage:GetBindingEmail() or ""
    elseif self.curShowType == OPERATE_TYPE.BIND_EMAIL then
      email = self.view:GetBindEmailInput() or ""
    elseif self.curShowType == OPERATE_TYPE.DOUBLE_VERIFY then
      email = self.view:GetBindEmailInput() or ""
    end
    self:SendVerifyCode(email, self.curShowType)
  end)
end

function MiniUIAccountVerifyCtrl:SendVerifyCode(email, operateType)
  if CheckEmailValid(email) then
    local result, uin = 0, 0
    ShowNoTransparentLoadLoop()
    if operateType == OPERATE_TYPE.UNBIND_EMAIL then
      result = AccountManager:requestEmailVerificationCode(email, 2)
    elseif operateType == OPERATE_TYPE.BIND_EMAIL then
      result = AccountManager:email_bind_send_code(email, 1)
    elseif operateType == OPERATE_TYPE.DOUBLE_VERIFY then
      result = AccountManager:requestEmailVerificationCode(email, 4)
    end
    HideNoTransparentLoadLoop()
    if result == ErrorCode.OK then
      self.view:SetVCCodeBtnEnable(false)
      ShowLoginTips(GetS(3431))
      self:CoolTimeUpdate()
    else
      ShowLoginTips(GetS(t_ErrorCodeToString[result]))
    end
  else
    ShowLoginTips(GetS(3420))
  end
end

function MiniUIAccountVerifyCtrl:RunInThread(func)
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

local time = 0

function MiniUIAccountVerifyCtrl:CoolTimeUpdate()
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

function MiniUIAccountVerifyCtrl:OnShow()
  local incommingData = self.model:GetIncomingParam()
  if incommingData.ShowType == SHOW_TYPE.Password then
    self.view:ShowSelectPage(2)
    self.curShowType = OPERATE_TYPE.PASSWORD
    if incommingData.callFunc then
      self.model:SetBindCallFunc(incommingData.callFunc)
    end
  elseif incommingData.ShowType == SHOW_TYPE.BindEmail then
    self.view:ShowSelectPage(1)
    self.curShowType = OPERATE_TYPE.BIND_EMAIL
    if incommingData.callFunc then
      self.model:SetBindCallFunc(incommingData.callFunc)
    end
  elseif incommingData.ShowType == SHOW_TYPE.UnBindEmail then
    self.view:ShowSelectPage(0)
    self.curShowType = OPERATE_TYPE.UNBIND_EMAIL
    if incommingData.callFunc then
      self.model:SetBindCallFunc(incommingData.callFunc)
    end
  elseif incommingData.ShowType == SHOW_TYPE.verify then
    AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Show
    self.view:ShowSelectPage(1)
    self.curShowType = OPERATE_TYPE.DOUBLE_VERIFY
    if incommingData.callFunc then
      self.model:SetBindCallFunc(incommingData.callFunc)
    end
    if incommingData.AthType then
      self.AthType = incommingData.AthType
    end
    self.view:UpdateUI(GetS(50601), GetS(100206))
  end
end

function MiniUIAccountVerifyCtrl:Refresh()
end

function MiniUIAccountVerifyCtrl:OnRemove()
  time = 0
  local incommingData = self.model:GetIncomingParam()
  if incommingData.ShowType == SHOW_TYPE.verify then
    AccountSafetyCheck.VCCheckState = LoginSafetyCheck.State.Hide
  end
end

function MiniUIAccountVerifyCtrl:OnBtnCloseClick()
  local cbFunc = self.model:GetBindCallFunc()
  if cbFunc then
    cbFunc()
  else
    local incommingData = self.model:GetIncomingParam()
    if incommingData.ShowType ~= SHOW_TYPE.verify then
      LoginPopUIMgr:PopEventHandle()
    end
  end
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountVerifyAutoGen")
end
