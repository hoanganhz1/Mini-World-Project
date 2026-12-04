local AccountManageCtrl = Class("AccountManageCtrl", ClassList.UIBaseCtrl)

function AccountManageCtrl:Create(param)
  return ClassList.AccountManageCtrl.new(param)
end

function AccountManageCtrl:Init(param)
  self.define.ShowType = {
    LoginAccountManage = "LoginAccountManage",
    MinilobbyAccountManage = "MinilobbyAccountManage"
  }
  self.enableEscapeClose = true
end

function AccountManageCtrl:Start()
  self.view:SetTitle(GetS(35557))
  self.view:SetTipsText(GetS(32112))
  self:SetMiniAccount()
end

function AccountManageCtrl:Refresh()
  self:SetMiniAccount()
  g_open_accountmanagerui_source = 0
  if IsUIFrameShown("LoginScreenFrame") then
    g_open_accountmanagerui_source = 3
  else
    g_open_accountmanagerui_source = 1
  end
  print("=======AccountManageCtrl:Refresh g_open_accountmanagerui_source======", g_open_accountmanagerui_source)
end

function AccountManageCtrl:Reset()
end

function AccountManageCtrl:ShowUI(showType)
  self.model:SetShowType(showType)
  self.view:ShowAccountManageUIPlane(showType, AccountManager:isBindAccount())
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "-", "view")
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "Close", "view")
end

function AccountManageCtrl:SetMiniAccount()
  local Uin = AccountManager:getDisplayUin() or 0
  local current = AccountManager:load_from_file("current")
  currentUin = current and current.Uin or 0
  if IsUIFrameShown("LoginScreenFrame") then
    if current then
      Uin = current.Uin or Uin
    end
  else
    Uin = Uin or current and current.Uin
  end
  if Uin == 0 then
    self.view.miniID:Hide()
  else
    Uin = getShortUin(Uin)
    local accountText = table.concat({
      GetS(32127),
      ": ",
      Uin
    })
    self.view:SetAccountID(accountText)
    self.view.miniID:Show()
  end
end

function G_MergeLogout(data)
  g_ASLog("MergeSDK logout start")
  local apiId = GetClientInfo():getApiId()
  g_ASLog("MergeSDK logout start, apiId = ", apiId)
  
  local function goToLoginFn(isOK)
    g_ASLog("MergeSDK logout goToLoginFn", tostring(isOK))
    if not isOK then
      print("logout fail")
      g_ASLog("logout fail")
      return
    end
    g_ASLog("MergeSDK logout do logout")
    g_DelayedTaskMgr:ClearTask()
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      merge_service:SetSwitchAccountFlag(true)
    end
    AccountManager:logout(true)
    if GetClientInfo() and GetClientInfo().logout then
      GetClientInfo():logout()
    end
    if data then
      if data.isOldUI then
        GetInst("UIManager"):Close(data.uiName)
      else
        GetInst("MiniUIManager"):CloseUI(data.uiName)
      end
    end
    if IsUIFrameShown("LobbyFrame") then
      getglobal("LobbyFrame"):Hide()
    end
    HideMiniLobby()
    g_ASLog("MergeSDK logout logout ok g_returnToLoginFrame")
    g_returnToLoginFrame()
    AccountManager:trigger("postSetAccount", 100, "")
    g_ASLog("MergeSDK logout logout ok finish")
  end
  
  g_ASLog("MergeSDK logout SetLogoutCallbackFn")
  if LoginManager:IsSupportMergeSDK() then
    local merge_service = LoginManager:GetMergeService()
    merge_service:SetLogoutCallbackFn(goToLoginFn)
    merge_service:MergeLogout()
    g_ASLog("MergeSDK logout MergeLogout")
  end
end

function AccountManageCtrl:SwitchAccountBtnOnClick()
  if LoginManager:IsSupportMergeSDK() then
    G_MergeLogout({
      isOldUI = true,
      uiName = self.define.uiName
    })
  else
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "SwitchAccount", "click")
    if IsEnableNewLogin and IsEnableNewLogin() then
      if not GetInst("AccountSysConfig"):GetNewAccountSwtichStatus() then
        ShowGameTips(GetS(778), 3)
        return
      end
    elseif GetChannelConfig():getVersionParamInt("AccSwitch", 1) ~= 1 then
      ShowGameTips(GetS(778), 3)
      return
    end
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "-", "view")
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "Close", "view")
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "Return", "view")
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "MoreLogInType", "view")
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "LogIn", "view")
    GetInst("UIManager"):Open("SwitchAccountUI")
    PushReturnEvent(ReturnEventName.AccountManage, {
      showType = self.model:GetShowType()
    })
    GetInst("UIManager"):Close(self.define.uiName)
  end
end

function AccountManageCtrl:RetrieveAccountBtnOnClick()
  repeat
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "RetrieveAccount", "click")
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER, {})
    do return end
    do break end -- pseudo-goto
    if GetChannelConfig():getVersionParamInt("AccSwitch", 1) ~= 1 then
      ShowGameTips(GetS(35577), 3)
      return
    end
  until true
  OpenCommonAccountPanel("RrtrieveAccount")
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = self.model:GetShowType()
  })
  GetInst("UIManager"):Close(self.define.uiName)
end

function AccountManageCtrl:AccountSafeBtnOnClick()
  standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountsafe", "click")
  OpenCommonAccountPanel("AccountSafe")
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = self.model:GetShowType()
  })
  GetInst("UIManager"):Close(self.define.uiName)
end

function AccountManageCtrl:CloseBtnOnClick()
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "Close", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
end

function AccountManageCtrl:SetPasswordBtnOnClick()
  if GetChannelConfig():getVersionParamInt("AccEncode", 1) ~= 1 then
    ShowGameTips(GetS(779), 3)
    return
  end
  OpenActivateAccountPanel("Activate")
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = self.model:GetShowType()
  })
  GetInst("UIManager"):Close(self.define.uiName)
end

function AccountManageCtrl:ModifyPasswordBtnOnClick()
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
    showType = self.model:GetShowType()
  })
  GetInst("UIManager"):Close(self.define.uiName)
end

function AccountManageCtrl:BindMailBtnOnClick()
  OpenNewAlertPhoneBindPanel("Email", "Bind", 2)
end
