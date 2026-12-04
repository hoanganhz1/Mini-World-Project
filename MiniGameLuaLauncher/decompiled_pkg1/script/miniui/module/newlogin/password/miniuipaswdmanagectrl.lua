local MiniUIPaswdManageCtrl = Class("MiniUIPaswdManageCtrl", ClassList.UIBaseCtrl)

function MiniUIPaswdManageCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIPaswdManageCtrl:Init(param)
  self.super.Init(self, param)
  print("MiniUIPaswdManageCtrl Init", param)
end

function MiniUIPaswdManageCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_changePaswd, UIEventType_Click, self.OnBtnChangePasswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_findUid, UIEventType_Click, self.OnBtnFindUidClick, self)
end

function MiniUIPaswdManageCtrl:OnBtnChangePasswdClick()
  local hasPassword = AccountManager:isBindAccount()
  if hasPassword then
    self:ChangePassword()
  else
    self:SetPassword()
  end
end

function MiniUIPaswdManageCtrl:SetPassword()
  GetInst("MiniUIManager"):OpenUI("main_create_user_name", "miniui/miniworld/AccountMgr_new", "MiniUICreateUnameAutoGen")
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.PasswdManager, {})
  GetInst("MiniUIManager"):CloseUI("MiniUIPaswdManageAutoGen")
end

function MiniUIPaswdManageCtrl:ChangePassword()
  if GetChannelConfig():getVersionParamInt("AccEncode", 1) ~= 1 then
    ShowGameTips(GetS(779), 3)
    return
  end
  local hasBindPhone = AccountManager:hasBindedPhone() == 1
  local hasBindEmail = AccountManager:hasBindedEmail() == 1
  if IsOverseasVer() or isAbroadEvn() then
    if hasBindEmail then
      local param = {showType = "Email", validateType = "Modify"}
      GetInst("MiniUIManager"):OpenUI("main_change_password", "miniui/miniworld/AccountMgr_new", "MiniUIModifyPasswordAutoGen", param)
      LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.PasswdManager, {})
      GetInst("MiniUIManager"):CloseUI("MiniUIPaswdManageAutoGen")
      return
    else
      ShowLoginTips(GetS(32113))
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
end

function MiniUIPaswdManageCtrl:OnBtnFindUidClick()
  local param = {showType = "Email"}
  GetInst("MiniUIManager"):OpenUI("main_retrieving_account", "miniui/miniworld/AccountMgr_new", "MiniUIRetrieveAccountAutoGen", param)
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.PasswdManager, {})
  GetInst("MiniUIManager"):CloseUI("MiniUIPaswdManageAutoGen")
end

function MiniUIPaswdManageCtrl:OnShow()
end

function MiniUIPaswdManageCtrl:Refresh()
  local hasPassword = AccountManager:isBindAccount()
  local btnStr = ""
  if hasPassword then
    btnStr = GetS(32121)
  else
    btnStr = GetS(3071)
  end
  self.view:ShowBtnChangePaswdText(btnStr)
end

function MiniUIPaswdManageCtrl:OnRemove()
end

function MiniUIPaswdManageCtrl:OnBtnBackClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIPaswdManageAutoGen")
  LoginPopUIMgr:PopEventHandle()
end

function MiniUIPaswdManageCtrl:OnBtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIPaswdManageAutoGen")
  LoginPopUIMgr:ClearReturnEvent()
end
