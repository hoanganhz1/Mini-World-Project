local VerifyCodeCtrl = Class("VerifyCodeCtrl", ClassList.UIBaseCtrl)

function VerifyCodeCtrl:Create(param)
  return ClassList.VerifyCodeCtrl.new(param)
end

function VerifyCodeCtrl:Init(param)
  self.define.UIConfig = {
    [VerifyCode.CheckType.PHONE_SENDCHECK] = {
      Type = VerifyCode.CheckType.PHONE_SENDCHECK,
      FrameName = "SendAndCheck",
      TitleStr = GetS(3562),
      TipsStr = GetS(10645),
      Edit1TitleStr = GetS(658),
      Edit2TitleStr = GetS(3564),
      ConfirmBtnName = GetS(969)
    },
    [VerifyCode.CheckType.EMAIL_SENDCHECK] = {
      Type = VerifyCode.CheckType.EMAIL_SENDCHECK,
      FrameName = "SendAndCheck",
      TitleStr = GetS(6084),
      TipsStr = "",
      Edit1TitleStr = GetS(3414),
      Edit2TitleStr = GetS(3564),
      ConfirmBtnName = GetS(969)
    }
  }
end

function VerifyCodeCtrl:Start()
end

function VerifyCodeCtrl:Refresh()
  self.view:Refresh(self.define.UIConfig[self.model.data.CheckType])
end

function VerifyCodeCtrl:SetCheckType(ct)
  self.model:SetCheckType(ct)
end

function VerifyCodeCtrl:SetCallBack(fun, ...)
  self.model:SetCallBack(fun, ...)
end

function VerifyCodeCtrl:CloseBtnClicked()
  self.view:Close(self.model.data.CheckType)
  GetInst("UIManager"):Close("VerifyCode")
end

function VerifyCodeCtrl:PS_Edit1OnEnterPressed()
  SetCurEditBox("VerifyCodeSendAndCheckEdit2")
end

function VerifyCodeCtrl:PS_Edit1OnTabPressed()
  SetCurEditBox("VerifyCodeSendAndCheckEdit2")
end

function VerifyCodeCtrl:PS_Edit2OnEnterPressed()
  SetCurEditBox("VerifyCodeSendAndCheckEdit1")
end

function VerifyCodeCtrl:PS_Edit2OnTabPressed()
  SetCurEditBox("VerifyCodeSendAndCheckEdit1")
end

function VerifyCodeCtrl:PS_Edit1CoderBtnClicked()
  local sendAndCheck = self.view:GetFrameObj(self.model.data.CheckType)
  local Edit1 = self.view:GetChild("Edit1", sendAndCheck)
  local Edit1Coder = self.view:GetChild("Edit1CoderBtn", sendAndCheck)
  TemplateEditBoxCoderBtn_OnClick(Edit1, Edit1Coder)
end

function VerifyCodeCtrl:PS_Edit2CoderBtnClicked()
  local sendAndCheck = self.view:GetFrameObj(self.model.data.CheckType)
  local Edit2 = self.view:GetChild("Edit2", sendAndCheck)
  local Edit2Coder = self.view:GetChild("Edit2CoderBtn", sendAndCheck)
  TemplateEditBoxCoderBtn_OnClick(Edit2, Edit2Coder)
end

function VerifyCodeCtrl:PS_RequestVCBtnClicked()
  local sendAndCheck = self.view:GetFrameObj(self.model.data.CheckType)
  local edit1 = self.view:GetChild("Edit1", sendAndCheck)
  local edit1Text = edit1:GetText()
  if VerifyCode.CheckType.PHONE_SENDCHECK == self.model.data.CheckType then
    if CheckMobileValid(edit1Text) then
      local result = AccountManager:requestMobileVerificationCode(edit1Text, 6)
      if result == ErrorCode.OK then
        local sendAndCheck = self.view:GetFrameObj(self.model.data.CheckType)
        local reqVCBtn = self.view:GetChild("RequestVCBtn", sendAndCheck)
        local reqVCBtnNor = self.view:GetChild("RequestVCBtnNormal", sendAndCheck)
        reqVCBtn:Disable()
        reqVCBtnNor:SetGray(true)
        ShowGameTips(GetS(3431), 3)
        self:PS_CoolTimeUpdate()
      else
        ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
      end
    else
      ShowGameTips(GetS(3419), 3)
    end
  elseif VerifyCode.CheckType.EMAIL_SENDCHECK == self.model.data.CheckType then
  end
end

function VerifyCodeCtrl:PS_ConfirmBtnClicked()
  local sendAndCheck = self.view:GetFrameObj(self.model.data.CheckType)
  local edit1 = self.view:GetChild("Edit1", sendAndCheck)
  local str1 = edit1:GetText()
  if edit1.IsCoderEditMethod and edit1:IsCoderEditMethod() then
    str1 = edit1:GetPassWord()
  end
  if CheckMobileValid(str1) then
    local edit2 = self.view:GetChild("Edit2", sendAndCheck)
    local str2 = edit2:GetText()
    if edit2.IsCoderEditMethod and edit2:IsCoderEditMethod() then
      str2 = vcEdit:GetPassWord()
    end
    if CheckVCValid(str2) then
      local code = AccountManager:requestMobileVerifyCode(str1, str2, 6)
      if code == ErrorCode.OK then
        self:CloseBtnClicked()
        if self.model.data.CallBack then
          self.model.data.CallBack(self.model.data.Param)
        end
        self.model:SetCallBack(nil, nil)
      elseif t_ErrorCodeToString then
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      else
        ShowGameTips(GetS(3421), 3)
      end
      if AccountManager.data_update then
        AccountManager:data_update()
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function VerifyCodeCtrl:PS_CoolTimeUpdate()
  local time = 60
  local sendAndCheck = self.view:GetFrameObj(self.model.data.CheckType)
  local sendBtn = self.view:GetChild("RequestVCBtn", sendAndCheck)
  local sendBtnName = self.view:GetChild("RequestVCBtnText", sendAndCheck)
  local sendBtnNor = self.view:GetChild("RequestVCBtnNormal", sendAndCheck)
  threadpool:work(function()
    while 0 < time do
      time = time - 1
      sendBtnName:SetText(GetS(3430) .. "(" .. time .. ")")
      threadpool:wait(1)
    end
    sendBtnName:SetText(GetS(3430))
    sendBtn:Enable()
    sendBtnNor:SetGray(false)
  end)
end
