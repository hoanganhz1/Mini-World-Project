local CommonAccountPlaneCtrl = Class("CommonAccountPlaneCtrl", ClassList.UIBaseCtrl)

function CommonAccountPlaneCtrl:Create(param)
  return ClassList.CommonAccountPlaneCtrl.new(param)
end

function CommonAccountPlaneCtrl:Init(param)
  self.define.ShowType = {
    RrtrieveAccount = "RrtrieveAccount",
    VerificationMode = "VerificationMode",
    AccountSafe = "AccountSafe"
  }
  self.enableEscapeClose = true
end

function CommonAccountPlaneCtrl:Start()
end

function CommonAccountPlaneCtrl:Refresh()
end

function CommonAccountPlaneCtrl:Reset()
end

function CommonAccountPlaneCtrl:ShowUI(showType)
  self.model:SetShowType(showType)
  self.view:ShowCommonAccountPlaneUIPlane(showType)
end

function CommonAccountPlaneCtrl:RetrievePasswordByMobilePhoneOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  OpenPhoneValidatePanel("Phone", "Forget")
  PushReturnEvent(ReturnEventName.CommonAccount, {
    showType = self.model:GetShowType()
  })
end

function CommonAccountPlaneCtrl:RetrievePasswordByEmailOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  OpenPhoneValidatePanel("Email", "Forget")
  PushReturnEvent(ReturnEventName.CommonAccount, {
    showType = self.model:GetShowType()
  })
end

function CommonAccountPlaneCtrl:MobilePhoneVerificationOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  OpenPhoneValidatePanel("Phone", "Forget")
  PushReturnEvent(ReturnEventName.CommonAccount, {
    showType = self.model:GetShowType()
  })
end

function CommonAccountPlaneCtrl:EmailVerificationOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  OpenPhoneValidatePanel("Email", "Forget")
  PushReturnEvent(ReturnEventName.CommonAccount, {
    showType = self.model:GetShowType()
  })
end

function CommonAccountPlaneCtrl:AccountBindOnClick()
  standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountlink", "click")
  if GetChannelConfig():getVersionParamInt("SecurityBinding", 1) ~= 1 then
    ShowGameTips(GetS(35576), 3)
    return
  end
  statisticsGameEvent(56023)
  GetInst("UIManager"):Close(self.define.uiName)
  GetInst("UIManager"):Open("AccountBind")
  PushReturnEvent(ReturnEventName.CommonAccount, {
    showType = self.model:GetShowType()
  })
end

function CommonAccountPlaneCtrl:AccountlogoutOnClick()
  standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountdelete", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  GetInst("UIManager"):Open("Logout", {frameType = 1})
  PushReturnEvent(ReturnEventName.CommonAccount, {
    showType = self.model:GetShowType()
  })
  GetClientInfo():logout()
end

function CommonAccountPlaneCtrl:CloseBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
end

function CommonAccountPlaneCtrl:ReturnBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  PopEventHandle()
end

function CommonAccountPlaneCtrl:AccountModifyPasswordOnClick()
  local isHasPassword = AccountManager:isBindAccount()
  local isBindMail = AccountManager:hasBindedEmail() == 1
  if isHasPassword then
    if isBindMail then
      self:ModifyPassword()
    else
      ShowGameTipsWithoutFilter(GetS(32113))
      return
    end
  else
    self:SetPassword()
  end
  GetInst("UIManager"):Close(self.define.uiName)
  PushReturnEvent(ReturnEventName.CommonAccount, {
    showType = self.model:GetShowType()
  })
end

function CommonAccountPlaneCtrl:SetPassword()
  if GetChannelConfig():getVersionParamInt("AccEncode", 1) ~= 1 then
    ShowGameTips(GetS(779), 3)
    return
  end
  OpenActivateAccountPanel("Activate")
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = "MinilobbyAccountManage"
  })
  GetInst("UIManager"):Close(self.define.uiName)
end

function CommonAccountPlaneCtrl:ModifyPassword()
  if GetChannelConfig():getVersionParamInt("AccEncode", 1) ~= 1 then
    ShowGameTips(GetS(779), 3)
    return
  end
  local hasBindPhone = AccountManager:hasBindedPhone() == 1
  local hasBindEmail = AccountManager:hasBindedEmail() == 1
  if IsOverseasVer() or isAbroadEvn() then
    if hasBindEmail then
      OpenPhoneValidatePanel("Email", "Modify")
    else
      ShowGameTipsWithoutFilter(GetS(32113))
      return
    end
  elseif hasBindPhone and hasBindEmail then
    OpenCommonAccountPanel("RrtrieveAccount")
  elseif hasBindEmail then
    OpenPhoneValidatePanel("Email", "Modify")
  elseif hasBindPhone then
    OpenPhoneValidatePanel("Phone", "Modify")
  else
    ShowGameTipsWithoutFilter(GetS(32113))
    return
  end
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = "MinilobbyAccountManage"
  })
  GetInst("UIManager"):Close(self.define.uiName)
end
