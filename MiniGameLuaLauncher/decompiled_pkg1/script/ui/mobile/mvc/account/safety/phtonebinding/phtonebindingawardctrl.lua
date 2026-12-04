local PhtoneBindingAwardCtrl = Class("PhtoneBindingAwardCtrl", ClassList.UIBaseCtrl)

function PhtoneBindingAwardCtrl:Create(param)
  return ClassList.PhtoneBindingAwardCtrl.new(param)
end

function PhtoneBindingAwardCtrl:Init(param)
  self.define.ActivityCfg = nil
end

function PhtoneBindingAwardCtrl:Start()
end

function PhtoneBindingAwardCtrl:Refresh()
  self.view:Refresh()
end

function PhtoneBindingAwardCtrl:CheckBtnClicked()
  local phoneEdit = self.view.FunPhoneNumEdit
  local mobile = phoneEdit:GetText()
  if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
    mobile = phoneEdit:GetPassWord()
  end
  if CheckMobileValid(mobile) then
    local vcEdit = self.view.FunCodeEdit
    local vc = vcEdit:GetText()
    if vcEdit.IsCoderEditMethod and vcEdit:IsCoderEditMethod() then
      vc = vcEdit:GetPassWord()
    end
    if CheckVCValid(vc) then
      local code = AccountManager:requestMobileVerifyCode(mobile, vc, 1)
      if code == ErrorCode.OK then
        HidePhtoneBindingAwardFrame()
        ShowGameTips(GetS(3428), 3)
        BpReportEventOnHold("authphone")
      elseif t_ErrorCodeToString then
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      else
        ShowGameTips(GetS(3421), 3)
      end
    else
      ShowGameTips(GetS(3421), 3)
    end
    if PhtoneBindingAwardClass then
      PhtoneBindingAwardClass:UpdatePhtoneBindingRedTag()
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
  if AccountManager.data_update then
    AccountManager:data_update()
  end
end

function PhtoneBindingAwardCtrl:ToEmailBindingBtnClicked()
  HidePhtoneBindingAwardFrame()
  OpenNewAlertPhoneBindPanel("Email", "Bind")
end

function PhtoneBindingAwardCtrl:IdentityNameAuthFrameNameEdit_OnTabPressed()
  SetCurEditBox("PhtoneBindingAwardFunCertificateEdit")
end

function PhtoneBindingAwardCtrl:IdentityNameAuthCertificateEdit_OnTabPressed()
  SetCurEditBox("PhtoneBindingAwardFunNameEdit")
end

function PhtoneBindingAwardCtrl:SendCodeBtnClicked()
  local phoneEdit = self.view.FunPhoneNumEdit
  local mobile = phoneEdit:GetText()
  if phoneEdit.IsCoderEditMethod and phoneEdit:IsCoderEditMethod() then
    mobile = phoneEdit:GetPassWord()
  end
  if CheckMobileValid(mobile) then
    local result = AccountManager:requestMobileVerificationCode(mobile, 1)
    if result == ErrorCode.OK then
      self.view.FunSendCodeBtn:Disable()
      self.view.FunSendCodeBtnNor:SetGray(true)
      ShowGameTips(GetS(3431), 3)
      self:CoolTimeUpdate()
    else
      ShowGameTips(GetS(t_ErrorCodeToString[result]), 3)
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function PhtoneBindingAwardCtrl:CoolTimeUpdate()
  local time = 60
  threadpool:work(function()
    while 0 < time do
      time = time - 1
      self.view.FunSendCodeBtnName:SetText(GetS(3430) .. "(" .. time .. ")")
      threadpool:wait(1)
    end
    self.view.FunSendCodeBtnName:SetText(GetS(3430))
    self.view.FunSendCodeBtn:Enable()
    self.view.FunSendCodeBtnNor:SetGray(false)
  end)
end

function PhtoneBindingAwardCtrl:PhtoneBindingAwardPhtoneEdit_OnTabPressed()
  SetCurEditBox("PhtoneBindingAwardFunCodeEdit")
end

function PhtoneBindingAwardCtrl:PhtoneBindingAwardCertificateEdit_OnTabPressed()
  SetCurEditBox("PhtoneBindingAwardFunPhoneNumEdit")
end
