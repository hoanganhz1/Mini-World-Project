local AccountBindCtrl = Class("AccountBindCtrl", ClassList.UIBaseCtrl)

function AccountBindCtrl:Create(param)
  return ClassList.AccountBindCtrl.new(param)
end

function AccountBindCtrl:Init(param)
  self.define.UIName = {
    "Mobile",
    "Email",
    "QQ",
    "WeChat",
    "FaceBook"
  }
  self.enableEscapeClose = true
end

function AccountBindCtrl:Start()
end

function AccountBindCtrl:Refresh()
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    return
  end
  local bindCount = 1
  local bindState = {}
  local UIName = self.define.UIName
  if GetChannelConfig():getVersionParamInt("EmailBinding", 1) == 1 then
    bindState[UIName[2]] = AccountManager.hasBindedEmail and AccountManager:hasBindedEmail() == 1
    bindCount = bindCount + 1
  end
  if IsOverseasVer() or isAbroadEvn() then
    if GetInst("AccountSysConfig"):GetCfgByKey("faceBookBtnCfg") and GetClientInfo():getApiId() ~= 999 then
      bindState[UIName[5]] = AccountManager.hasBindedFacebook and AccountManager:hasBindedFacebook() == 1
      bindCount = bindCount + 1
    end
  else
    if GetChannelConfig():getVersionParamInt("MobileBinding", 1) == 1 then
      bindState[UIName[1]] = AccountManager.hasBindedPhone and AccountManager:hasBindedPhone() == 1
      bindCount = bindCount + 1
    end
    local hasBindedQQ, hasBindedWeChat = GetQQAndWeChatBindState()
    if GetInst("AccountSysConfig"):GetCfgByKey("qqBindBtnCfg") then
      bindState[UIName[3]] = hasBindedQQ
      bindCount = bindCount + 1
    end
    if GetInst("AccountSysConfig"):GetCfgByKey("wxBindBtnCfg") then
      bindState[UIName[4]] = hasBindedWeChat
      bindCount = bindCount + 1
    end
  end
  local apiId = GetClientInfo():GetAppId()
  if apiId == 5 then
    bindState[UIName[2]] = true
  end
  self.view:UpdateUI(bindCount, bindState)
end

function AccountBindCtrl:Reset()
  g_open_accountmanagerui_source = 0
  g_from_activity_ui_open_account_manager_ui = 0
end

function AccountBindCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  ClearReturnEvent()
end

function AccountBindCtrl:ReturnBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  PopEventHandle()
end

function AccountBindCtrl:SafetyCheckAcountBtn_OnClick()
  self.view:ShowOrHideSafetyCheckTips()
end

function AccountBindCtrl:SafetyCheckSwitchBtn_OnClick()
  local time = os.time()
  if time - AccountSafetyUIManage.SwitchLastClickTime > AccountSafetyUIManage.SwitchClickInterval then
    AccountSafetyUIManage.SwitchLastClickTime = time
  else
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  if not AccountManager:isBindAccount() then
    ShowGameTips(GetS(100202))
    return
  end
  if AccountManager:hasBindedPhone() == 0 and AccountManager:hasBindedEmail() == 0 and AccountManager:hasBindedFacebook() == 0 then
    ShowGameTips(GetS(100203))
    return
  end
  PushReturnEvent(ReturnEventName.AccountBind)
  GetInst("UIManager"):Close(self.define.uiName)
  OpenLoginSafetyPanel("Safety")
end

function AccountBindCtrl:BindingMobileAcountBtn_OnClick()
  statisticsGameEvent(56024)
  PushReturnEvent(ReturnEventName.AccountBind)
  GetInst("UIManager"):Close(self.define.uiName)
  OpenNewAlertPhoneBindPanel("Phone", "Bind", 2)
end

function AccountBindCtrl:UnboundMobileAcountBtn_OnClick()
  PushReturnEvent(ReturnEventName.AccountBind)
  GetInst("UIManager"):Close(self.define.uiName)
  OpenPhoneBindPanel("Phone", "UnBind")
end

function AccountBindCtrl:SwitchMobileAcountBtn_OnClick()
  PushReturnEvent(ReturnEventName.AccountBind)
  GetInst("UIManager"):Close(self.define.uiName)
  if GetInst("AccountSysConfig"):GetChangeBindSwitchStatus() then
    OpenPhoneBindPanel("Phone", "UnBind", {
      ChangeUnBindCallback = function(ret, vercodeOld)
        print("SwitchMobileAcountBtn_OnClick vercodeOld", vercodeOld)
        PushReturnEvent(ReturnEventName.PhoneBind, {showType = "Phone", bindType = "UnBind"})
        OpenNewAlertPhoneBindPanel("Phone", "Bind", 1, {
          ChangeBindOldVercode = vercodeOld,
          keep = true,
          fallbackStep = 3
        })
      end
    })
  else
    OpenPhoneBindPanel("Phone", "UnBind")
  end
end

function AccountBindCtrl:BindingEmailAcountBtn_OnClick()
  PushReturnEvent(ReturnEventName.AccountBind)
  GetInst("UIManager"):Close(self.define.uiName)
  OpenNewAlertPhoneBindPanel("Email", "Bind", 2)
end

function AccountBindCtrl:UnboundEmailAcountBtn_OnClick()
  PushReturnEvent(ReturnEventName.AccountBind)
  GetInst("UIManager"):Close(self.define.uiName)
  OpenPhoneBindPanel("Email", "UnBind")
end

function AccountBindCtrl:SwitchEmailAcountBtn_OnClick()
  PushReturnEvent(ReturnEventName.AccountBind)
  GetInst("UIManager"):Close(self.define.uiName)
  if GetInst("AccountSysConfig"):GetChangeBindSwitchStatus() then
    OpenPhoneBindPanel("Email", "UnBind", {
      ChangeUnBindCallback = function(ret, vercodeOld)
        print("SwitchEmailAcountBtn_OnClick vercodeOld", vercodeOld)
        PushReturnEvent(ReturnEventName.PhoneBind, {showType = "Email", bindType = "UnBind"})
        OpenNewAlertPhoneBindPanel("Email", "Bind", 1, {
          ChangeBindOldVercode = vercodeOld,
          keep = true,
          fallbackStep = 3
        })
      end
    })
  else
    OpenPhoneBindPanel("Email", "UnBind")
  end
end

function AccountBindCtrl:BindingWeChatBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(32169))
    return
  end
  BindingOrUnbound = 1
  if GetClientInfo():isPC() then
    local bind_source = 0
    if g_open_accountmanagerui_source == 3 then
      bind_source = 3
    elseif g_from_activity_ui_open_account_manager_ui == 1 then
      bind_source = 2
    else
      bind_source = 1
    end
    local param = {
      method = "bind",
      type = "wechat",
      op = 1,
      bindfrom = "bind",
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(2)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("wechat", "Bind", 1)
end

function AccountBindCtrl:UnboundWeChatBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(32169))
    return
  end
  local account_svr = AccountManager.account and AccountManager.account.Account
  local pwdChangeTime = account_svr.AccountBindTime or 0
  if pwdChangeTime <= 0 then
    ShowGameTipsWithoutFilter(GetS(32167))
    return
  end
  BindingOrUnbound = 2
  if GetClientInfo():isPC() then
    local bind_source = 0
    if g_open_accountmanagerui_source == 3 then
      bind_source = 3
    elseif g_from_activity_ui_open_account_manager_ui == 1 then
      bind_source = 2
    else
      bind_source = 1
    end
    local param = {
      method = "bind",
      type = "wechat",
      op = 0,
      bindfrom = "bind",
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(2)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("wechat", "UnBind", 1)
end

function AccountBindCtrl:BindingQQBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(32169))
    return
  end
  BindingOrUnbound = 1
  if GetClientInfo():isPC() then
    local bind_source = 0
    if g_open_accountmanagerui_source == 3 then
      bind_source = 3
    elseif g_from_activity_ui_open_account_manager_ui == 1 then
      bind_source = 2
    else
      bind_source = 1
    end
    local param = {
      method = "bind",
      type = "qq",
      op = 1,
      bindfrom = "bind",
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(1)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("qq", "Bind", 1)
end

function AccountBindCtrl:UnboundQQBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTipsWithoutFilter(GetS(32169))
    return
  end
  local account_svr = AccountManager.account and AccountManager.account.Account
  local pwdChangeTime = account_svr.AccountBindTime or 0
  if pwdChangeTime <= 0 then
    ShowGameTipsWithoutFilter(GetS(32167))
    return
  end
  BindingOrUnbound = 2
  if GetClientInfo():isPC() then
    local bind_source = 0
    if g_open_accountmanagerui_source == 3 then
      bind_source = 3
    elseif g_from_activity_ui_open_account_manager_ui == 1 then
      bind_source = 2
    else
      bind_source = 1
    end
    local param = {
      method = "bind",
      type = "qq",
      op = 0,
      bindfrom = "bind",
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(1)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData("qq", "UnBind", 1)
end

function AccountBindCtrl:PCUpdateUI(bindType, platform)
  local UIName = self.define.UIName
  print("PCUpdateUI bindType = %d", bindType)
  self.view:BindOrUnBindUI(platform == "qq" and UIName[3] or UIName[4], bindType == 1)
end

function AccountBindCtrl:MobileUpdateUI(platform, bindType)
  local UIName = self.define.UIName
  print("MobileUpdateUI bindType = %d", bindType)
  self.view:BindOrUnBindUI(platform == 1 and UIName[3] or UIName[4], bindType)
end

function AccountBindCtrl:FaceBookBingingAndUnBinding_OnClick()
  if NewLoginSystem_IsProtectMode() then
    ShowGameTips(GetS(20211), 3)
    return
  end
  ConstructorFacebookAccountInfo(1)
  SdkManager:sdkAccountBinding(1)
  EmailBindingAwardClass.enterBindFaceBookFlag = false
end
