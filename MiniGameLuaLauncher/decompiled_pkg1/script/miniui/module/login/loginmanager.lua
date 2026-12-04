local LoginManager = Class("LoginManager")
_G.LoginManager = nil
local instance
LoginManager.EVENT_HOMEPAGE_DLG_SHOW = "EVENT_HOMEPAGE_DLG_SHOW"
LoginManager.EVENT_HOMEPAGE_LOGINBT_REFRESH = "EVENT_HOMEPAGE_LOGINBT_REFRESH"
LoginManager.EVENT_HOMEPAGE_OTHERBT_REFRESH = "EVENT_HOMEPAGE_OTHERBT_REFRESH"
LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN = "EVENT_ACCOUNT_PASSWORD_LOGIN"
LoginManager.EVENT_ACCOUNT_USERNAME_LOGIN = "EVENT_ACCOUNT_USERNAME_LOGIN"
LoginManager.EVENT_ACCOUNT_QUESTION_LOGIN = "EVENT_ACCOUNT_QUESTION_LOGIN"
LoginManager.EVENT_THIRD_PLATFORM_LOGIN = "EVENT_THIRD_PLATFORM_LOGIN"
LoginManager.EVENT_VISITOR_LOGIN = "EVENT_VISITOR_LOGIN"
LoginManager.EVENT_PHONE_VERCODE_LOGIN = "EVENT_PHONE_VERCODE_LOGIN"
LoginManager.EVENT_REGISTERED = "EVENT_REGISTERED"
LoginManager.EVENT_AUTO_LOGIN = "EVENT_AUTO_LOGIN"
LoginManager.EVENT_AUTH_AGAIN = "EVENT_AUTH_AGAIN"
LoginManager.EVENT_CHECK_LOGIN_RECORD = "EVENT_CHECK_LOGIN_RECORD"
LoginManager.EVENT_CHECK_OPEN_UPGRADE = "EVENT_CHECK_OPEN_UPGRADE"
LoginManager.EVENT_SWITCH_ACCOUNT_SUCCESS = "EVENT_SWITCH_ACCOUNT_SUCCESS"
LoginManager.EVENT_FLOATLOGIN_DLG_SHOW = "EVENT_FLOATLOGIN_DLG_SHOW"
LoginManager.EVENT_FLOATLOGIN_DLG_CLICK_SDK = "EVENT_FLOATLOGIN_DLG_CLICK_SDK"
LoginManager.EVENT_FLOATLOGIN_DLG_PWDLOGIN = "EVENT_FLOATLOGIN_DLG_PWDLOGIN"
LoginManager.EVENT_FLOATLOGIN_DLG_ACTIVATE = "EVENT_FLOATLOGIN_DLG_ACTIVATE"
LoginManager.EVENT_FLOATLOGIN_DLG_MOBILE = "EVENT_FLOATLOGIN_DLG_MOBILE"
LoginManager.EVENT_FLOATLOGIN_DLG_CONFIRM = "EVENT_FLOATLOGIN_DLG_CONFIRM"
LoginManager.EVENT_FLOATLOGIN_DLG_UPGRADE = "EVENT_FLOATLOGIN_DLG_UPGRADE"
LoginManager.EVENT_FLOATLOGIN_DLG_MOBILEBIND = "EVENT_FLOATLOGIN_DLG_MOBILEBIND"
LoginManager.EVENT_FLOATLOGIN_DLG_TIPS = "EVENT_FLOATLOGIN_DLG_TIPS"
LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER = "EVENT_FLOATLOGIN_DLG_RECOVER"
LoginManager.EVENT_FLOATLOGIN_DLG_FORGET_PASSWORD = "EVENT_FLOATLOGIN_DLG_FORGET_PASSWORD"
LoginManager.EVENT_OPEN_ACCOUNT_UPGRADE = "EVENT_OPEN_ACCOUNT_UPGRADE"
LoginManager.EVENT_ACCOUNT_UPGRADE_SET_PASSWORD = "EVENT_ACCOUNT_UPGRADE_SET_PASSWORD"
LoginManager.EVENT_ACCOUNT_UPGRADE_BIND_PHONE = "EVENT_ACCOUNT_UPGRADE_BIND_PHONE"
LoginManager.EVENT_ACCOUNT_UPGRADE_BIND_QQ_WECHAT = "EVENT_ACCOUNT_UPGRADE_BIND_QQ_WECHAT"
LoginManager.EVENT_NET_ERROR_DLG_SHOW = "EVENT_NET_ERROR_DLG_SHOW"
LoginManager.ELoginUIType = {
  Register = "Register",
  Channel = "Channel",
  Mobile_Login = "Mobile_Login",
  Pwd_Login = "Pwd_Login",
  HomePage = "HomePage"
}
LoginManager.EAccountType = {
  MiniUin = 1,
  Email = 2,
  Merge = 3,
  Mobile = 4,
  Third = 5
}
LoginManager.EAccountActionType = {
  Register = 1,
  Login = 2,
  logout = 3,
  SwitchAccount = 4
}
LoginManager.EThirdType = {
  Google = "GOOGLE",
  FaceBook = "FACEBOOK",
  Apple = "APPLE"
}
local LoginUIOpenHistory = {}
LoginManager.MergeSwitch_Cache = nil

function LoginManager:ResetMergeSwitchCache(ns_version)
  if ns_version then
    if ns_version.Merge_Switch then
      LoginManager.MergeSwitch_Cache = ns_version.Merge_Switch
    else
      DebugMergePrint("\232\175\187\229\143\150\229\144\142\229\143\176\233\133\141\231\189\174-Merge_Switch is nil")
    end
  else
    DebugMergePrint("\232\175\187\229\143\150\229\144\142\229\143\176\233\133\141\231\189\174-ns_version is nil")
  end
  if LoginManager.MergeSwitch_Cache then
    LoginManager:MergeLoginSwitchFromLua(LoginManager.MergeSwitch_Cache)
  else
    DebugMergePrint("\230\156\170\230\139\137\229\143\150\229\136\176ns_version.Merge_Switch")
    LoginManager:LoadMergeSDKSwitchFromCSV()
  end
  if EnableMergeSDK() then
    LoginManager:InitMergeService()
    if LoginManager:IsSupportMergeSDK() then
      local ui_info = LoginManager:GetLoginUIInfo(LoginManager.ELoginUIType.HomePage)
      if ui_info and GetInst("MiniUIManager"):IsShown(ui_info.UIName) then
        local homepage_ui = LoginManager:GetLoginUI(LoginManager.ELoginUIType.HomePage)
        if homepage_ui then
          homepage_ui.view:initLoginEntrence()
        end
      end
    else
      DebugMergePrint("IsSupportMergeSDK \233\133\141\231\189\174\228\184\141\230\148\175\230\140\129\232\129\154\229\144\136")
    end
  else
    DebugMergePrint("IsSupportMergeSDK module.xml\228\184\141\230\148\175\230\140\129\232\129\154\229\144\136")
  end
end

function LoginManager:GetInst()
  if not _G.LoginManager or not instance then
    instance = ClassList.LoginManager.instance()
    _G.LoginManager = instance
  end
  return _G.LoginManager
end

function LoginManager:Init()
  print("=======LoginManager:Init()=======")
  self.define = {}
  self.define.test = false
  self.data = {}
  self.data.switch = false
  self.data.getSwtichThreadID = 0
  self.data.lastAccountRecord = {}
  self.data.accountHistory = {}
  self.data.ReturnEventList = {}
  self.data.CustomSerEventList = {}
  self.data.CustomNorEventList = {}
  self:InitCustomSerEvents()
  self:InitCustomNorEvents()
  self.data.autoLoginEvent = {
    preLogicFunc = nil,
    loginLogicFunc = nil,
    successLogicFunc = nil,
    failLogicFunc = nil
  }
  self:InitAutoLoginEvent()
  self.data.loginFailMsg = {
    fail = GetS(120135)
  }
  self.data.isPopUpgrade = false
  self.data.accessAppids = {
    1,
    999,
    31
  }
  self.data.forceChannelAppids = {
    2,
    5,
    7,
    12,
    13,
    36,
    31
  }
  self.data.channelBindUin = nil
  self.data.switchAccountUin = nil
  self.eAccountType = {
    eNone = "None",
    eUin = "uin",
    eEmail = "email"
  }
  self.reportData = {
    clickTime = os.time(),
    loginType = 0,
    accountType = 1
  }
  self.uiMapper = {
    Register = {
      ResName = "main_create_user_name",
      UIName = "MiniUICreateUnameAutoGen",
      ResPath = "miniui/miniworld/AccountMgr_new"
    },
    Channel = {
      ResName = "main_register",
      UIName = "MiniUILoginAutoGen",
      ResPath = "miniui/miniworld/AccountMgr_new"
    },
    Mobile_Login = {
      ResName = "main_mobile",
      UIName = "MiniUIMobileMain"
    },
    Pwd_Login = {
      ResName = "main_account_login",
      UIName = "MiniUIAccountLoginAutoGen",
      ResPath = "miniui/miniworld/AccountMgr_new"
    },
    HomePage = {
      ResName = "main_homepage",
      UIName = "MiniUIHomepageMain"
    }
  }
  self.mergeLoginService = nil
  self.mChannelAccountData = nil
  self.mChannelSDKData = nil
  self.mChannelLoginState = 0
end

function LoginManager:GetUiMapperByType()
  if LoginService:UseLoginV2() then
    self.uiMapper = {
      Register = {
        ResName = "main_create_user_name",
        UIName = "MiniUICreateUnameAutoGen",
        ResPath = "miniui/miniworld/AccountMgr_new"
      },
      Channel = {
        ResName = "main_register",
        UIName = "MiniUILoginAutoGen",
        ResPath = "miniui/miniworld/AccountMgr_new"
      },
      Mobile_Login = {
        ResName = "main_mobile",
        UIName = "MiniUIMobileMain"
      },
      Pwd_Login = {
        ResName = "main_account_login",
        UIName = "MiniUIAccountLoginAutoGen",
        ResPath = "miniui/miniworld/AccountMgr_new"
      },
      HomePage = {
        ResName = "main_homepage",
        UIName = "MiniUIHomepageMain"
      }
    }
  else
    self.uiMapper = {
      Register = {
        ResName = "main_setpassword",
        UIName = "MiniUIActivateAccountMain"
      },
      Channel = {
        ResName = "main_channel",
        UIName = "MiniUIChannelMain"
      },
      Mobile_Login = {
        ResName = "main_mobile",
        UIName = "MiniUIMobileMain"
      },
      Pwd_Login = {
        ResName = "main_miniaccount",
        UIName = "MiniUIPwdLoginMain"
      },
      HomePage = {
        ResName = "main_homepage",
        UIName = "MiniUIHomepageMain"
      }
    }
  end
end

function LoginManager:GetMergeService()
  return self.mergeLoginService
end

function LoginManager:InitMergeService()
  if not self.mergeLoginService then
    print("\232\129\154\229\144\136\231\153\187\229\189\149 \229\136\157\229\167\139\229\140\150\232\129\154\229\144\136service")
    self.mergeLoginService = ClassList.MergeLoginService.instance()
  end
end

function LoginManager:CheckChannelLoginWay()
  local switch = {
    [GameEnum.eGameApiId.eHonor] = function()
      DebugHonorPrint("CheckChannelLoginWay self.mChannelLoginState", self.mChannelLoginState)
      DebugHonorPrint("CheckChannelLoginWay self.mChannelAccountData.Uin", self.mChannelAccountData.Uin)
      local curSelectUin = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain") and GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain"):GetCurrentSelectUin()
      DebugHonorPrint("CheckChannelLoginWay GetCurrentSelectUin", curSelectUin)
      curSelectUin = getLongUin(curSelectUin)
      DebugHonorPrint("CheckChannelLoginWay getlong curSelectUin ", curSelectUin)
      local todo_retryChannelLogin = true
      if (1 == self.mChannelLoginState or 0 == self.mChannelLoginState and todo_retryChannelLogin and self.mChannelAccountData.Uin) and self.mChannelAccountData.Uin == curSelectUin then
        DebugHonorPrint("CheckChannelLoginWay eLoginType = eToken EVENT_THIRD_PLATFORM_LOGIN")
        return GameEnum.eLoginType.eToken, LoginManager.EVENT_THIRD_PLATFORM_LOGIN
      end
      DebugHonorPrint("CheckChannelLoginWay eLoginType = ePassword EVENT_ACCOUNT_PASSWORD_LOGIN")
      return GameEnum.eLoginType.ePassword, LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN
    end
  }
  local apiid = GetClientInfo():getApiId()
  if switch[apiid] then
    return switch[apiid]()
  end
  return GameEnum.eLoginType.ePassword, LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN
end

function LoginManager:SetLoginUIInfo(name, info)
  self:GetUiMapperByType()
  self.uiMapper[name] = info
end

function LoginManager:GetLoginUIInfo(name)
  self:GetUiMapperByType()
  if self.uiMapper[name] then
    return self.uiMapper[name]
  end
  return nil
end

function LoginManager:GetLoginUI(name)
  local uiInfo = self:GetLoginUIInfo(name)
  if uiInfo then
    local uiName = uiInfo.UIName
    local ui = GetInst("MiniUIManager"):GetUI(uiName)
    return ui
  end
  return nil
end

function LoginManager:OpenLoginUI(name, param)
  local ui_info = self:GetLoginUIInfo(name)
  if ui_info then
    LoginUIOpenHistory[ui_info.UIName] = ui_info.UIName
    print("[ClearAllLoginUI]\229\142\139\229\133\165UI Name=", ui_info.UIName, LoginUIOpenHistory)
    GetInst("MiniUIManager"):OpenUI(ui_info.ResName, ui_info.ResPath or "miniui/miniworld/login", ui_info.UIName, param)
    return true
  end
  return false
end

function LoginManager:SetSwitch(bSwitch)
  bSwitch = bSwitch or false
  self.data.switch = bSwitch
end

function LoginManager:GetSwitch()
  if GetClientInfo():isPC() and GetClientInfo():getApiId() ~= 999 and type(GetClientInfo().getNewWeGameTag) == "function" and GetClientInfo():getNewWeGameTag() == 0 then
    return false
  end
  return true
end

function LoginManager:GetAccessAppid()
  local apiId = GetClientInfo():getApiId()
  for index = 1, #self.data.accessAppids do
    if apiId == self.data.accessAppids[index] then
      return true
    end
  end
  return false
end

function LoginManager:IsForceAppid()
  local apiId = GetClientInfo():getApiId()
  self:Log("ns_version.Strong_channel", ns_version.Strong_channel)
  local forceAppids = self:GetDefaultForceAppid()
  if ns_version and ns_version.Strong_channel and next(ns_version.Strong_channel) then
    forceAppids = ns_version.Strong_channel
  end
  self:Log("IsForceAppid forceAppids", forceAppids)
  for index = 1, #forceAppids do
    if apiId == forceAppids[index] then
      return true
    end
  end
  return false
end

function LoginManager:GetDefaultForceAppid()
  return self.data.forceChannelAppids
end

function LoginManager:GethasGotSwitchFlag()
  return self.data.hasGotSwitchFlag
end

function LoginManager:Log(key, value)
  print("LoginManager: " .. key, value)
end

function LoginManager:InitCustomSerEvents()
  self:RegisterCustomSerEvent(LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN, self.OnAccountPasswordLogin)
  self:RegisterCustomSerEvent(LoginManager.EVENT_ACCOUNT_USERNAME_LOGIN, self.OnV2Login)
  self:RegisterCustomSerEvent(LoginManager.EVENT_ACCOUNT_QUESTION_LOGIN, self.OnAccountQuestionLogin)
  self:RegisterCustomSerEvent(LoginManager.EVENT_THIRD_PLATFORM_LOGIN, self.OnThirdPlatformLogin)
  self:RegisterCustomSerEvent(LoginManager.EVENT_VISITOR_LOGIN, self.OnVisitorLogin)
  self:RegisterCustomSerEvent(LoginManager.EVENT_PHONE_VERCODE_LOGIN, self.OnPhoneVercodeLogin)
  self:RegisterCustomSerEvent(LoginManager.EVENT_REGISTERED, self.OnRegister)
  self:RegisterCustomSerEvent(LoginManager.EVENT_AUTO_LOGIN, self.OnAutoLogin)
  self:RegisterCustomSerEvent(LoginManager.EVENT_AUTH_AGAIN, self.OnAuthAgain)
  self:RegisterCustomSerEvent(LoginManager.EVENT_ACCOUNT_UPGRADE_BIND_QQ_WECHAT, self.BindQQOrWeChat)
  self:RegisterCustomSerEvent(LoginManager.EVENT_ACCOUNT_UPGRADE_SET_PASSWORD, self.SetPassword)
  self:RegisterCustomSerEvent(LoginManager.EVENT_ACCOUNT_UPGRADE_BIND_PHONE, self.BindPhone)
end

function LoginManager:InitCustomNorEvents()
  self:RegisterCustomNorEvent(LoginManager.EVENT_HOMEPAGE_DLG_SHOW, self.ShowHomePage)
  self:RegisterCustomNorEvent(LoginManager.EVENT_HOMEPAGE_LOGINBT_REFRESH, self.RefreshLoginBtShow)
  self:RegisterCustomNorEvent(LoginManager.EVENT_HOMEPAGE_OTHERBT_REFRESH, self.RefreshOtherBtShow)
  self:RegisterCustomNorEvent(LoginManager.EVENT_OPEN_ACCOUNT_UPGRADE, self.OpenAccountUpgrade)
  self:RegisterCustomNorEvent(LoginManager.EVENT_CHECK_LOGIN_RECORD, self.OnCheckLoginRecord)
  self:RegisterCustomNorEvent(LoginManager.EVENT_CHECK_OPEN_UPGRADE, self.OnCheckOpenUpgrade)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, self.ShowFloatLoginDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_PWDLOGIN, self.ShowPwdLoginDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_ACTIVATE, self.ShowActivateAccountDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_MOBILE, self.ShowMobileDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_CONFIRM, self.ShowConfirmDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_UPGRADE, self.ShowUpgradeDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_MOBILEBIND, self.ShowMobileBindDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_TIPS, self.ShowTipsDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER, self.ShowRecoverDlg)
  self:RegisterCustomNorEvent(LoginManager.EVENT_FLOATLOGIN_DLG_FORGET_PASSWORD, self.ShowForgetPasswordDlg)
end

function LoginManager:RegisterCustomSerEvent(eventName, func)
  if self.data.CustomSerEventList[eventName] == nil then
    self.data.CustomSerEventList[eventName] = func
  end
end

function LoginManager:RegisterCustomNorEvent(eventName, func)
  if self.data.CustomNorEventList[eventName] == nil then
    self.data.CustomNorEventList[eventName] = func
  end
end

function LoginManager:NotifyCustomEvent(eventName, datas)
  local serFunc = self.data.CustomSerEventList[eventName]
  local norFunc = self.data.CustomNorEventList[eventName]
  if serFunc and type(serFunc) == "function" then
    self:Log("NotifyCustomEvent eventName, serFunc", eventName, serFunc)
    self:RunnInThread(function()
      serFunc(self, datas)
    end)
  end
  if norFunc and type(norFunc) == "function" then
    self:Log("NotifyCustomEvent eventName, norFunc", eventName, norFunc)
    norFunc(self, datas)
  end
  if datas ~= nil and datas.lastView ~= nil then
    self:PushReturnEvent(datas.lastView, datas.lastParam)
  end
end

function LoginManager:RunnInThread(func)
  self:Log("RunnInThread func", func)
  if not func or type(func) ~= "function" then
    return
  end
  if threadpool.running then
    func()
  else
    threadpool:work(function()
      func()
    end)
  end
end

function LoginManager:PushReturnEvent(panelName, param)
  table.insert(self.data.ReturnEventList, 1, {panelName = panelName, param = param})
end

function LoginManager:ClearReturnEvent()
  self.data.ReturnEventList = {}
end

function LoginManager:PopEventHandle()
  if self.data.ReturnEventList[1] then
    local event = self.data.ReturnEventList[1]
    table.remove(self.data.ReturnEventList, 1)
    local panelName = event.panelName
    local param = event.param or {}
    self:NotifyCustomEvent(panelName, param)
  end
end

function LoginManager:HideOldVersionFrame()
  local oldFrameName = "LoginScreenFrame"
  local hideFrames = {
    "AccountLoginBtn",
    "AccountManageBtn",
    "EnterGameBtn",
    "ThirdLoginBtn"
  }
  for index = 1, #hideFrames do
    getglobal(oldFrameName .. hideFrames[index]):Hide()
  end
end

function LoginManager:ShowHomePage(datas)
  ReportEventToAppsFlyerEx("10000", "tech_login_page", "-", "app_active", nil, true)
  print("ReportEventToAppsFlyerEx LoginFrame_OnLoad")
  self:HideOldVersionFrame()
  local param = {}
  param.isShowPrivatePolicy = self:CheckPrivatePolicy()
  param.isPrivatePolicyChecked = AccountManager:getNoviceGuideState("guideagreement")
  self:OpenLoginUI(LoginManager.ELoginUIType.HomePage, param)
  CanViewNoticeService:ReqNoticeInfo(TechRecordSceneIDs.Login)
end

function LoginManager:ShowFloatLoginDlg(datas)
  g_ASLog("FB_check LoginManager:ShowFloatLoginDlg")
  g_ASLog("FB_check LoginManager:ShowFloatLoginDlg IsEnableNewAccountSystem()", IsEnableNewAccountSystem())
  if IsEnableNewAccountSystem() then
    g_ASLog("FB_check LoginManager:ShowFloatLoginDlg LoginMainUIInit()")
    LoginMainUIInit()
  end
  local param = datas or {}
  self:OpenLoginUI(LoginManager.ELoginUIType.Channel, param)
  print("ShowFloatLoginDlg param = ", param)
end

function LoginManager:ShowPwdLoginDlg(datas)
  local param = datas or {}
  self:OpenLoginUI(LoginManager.ELoginUIType.Pwd_Login, param)
end

function LoginManager:ShowMobileDlg(datas)
  local param = datas or {}
  self:OpenLoginUI(LoginManager.ELoginUIType.Mobile_Login, param)
end

function LoginManager:PushHideUI(name)
  if GetInst("MiniUIManager"):IsShown(name) then
    GetInst("MiniUIManager"):HideUI(name)
  else
    return
  end
  if not self.cacheHideUIArr then
    self.cacheHideUIArr = {}
  end
  table.insert(self.cacheHideUIArr, name)
end

function LoginManager:PopHideUI()
  if not self.cacheHideUIArr then
    return
  end
  for i = #self.cacheHideUIArr, 1, -1 do
    GetInst("MiniUIManager"):ShowUI(self.cacheHideUIArr[i])
  end
  self.cacheHideUIArr = {}
end

function LoginManager:ShowActivateAccountDlg(datas)
  local param = {}
  param.showType = "MinilobbyRegister"
  if datas ~= nil then
    param.showType = datas.showType or "MinilobbyRegister"
  end
  self:PushHideUI("MiniUIPwdLoginMain")
  self:PushHideUI("MiniUIChannelMain")
  self:OpenLoginUI(LoginManager.ELoginUIType.Register, param)
end

function LoginManager:ShowConfirmDlg(datas)
  local param = datas or {}
  if param.showType == nil then
    param.showType = "Security"
  end
  if param.showType == "Security" then
    return
  end
  self:OpneUI("main_popuptips_security", "MiniUIConfirmMain", param)
end

function LoginManager:ShowUpgradeDlg(datas)
  local param = {}
  self:OpneUI("main_upgradeaccount", "MiniUIUpgradeMain", param)
end

function LoginManager:ShowMobileBindDlg(datas)
  local param = {}
  self:OpneUI("main_mobile_bind", "MiniUIMobileBindMain", param)
end

function LoginManager:ShowTipsDlg(datas)
  local param = datas or {}
  if param.showType == nil then
    param.showType = "main_popuptips_btn"
  end
  self:OpneUI(param.showType, "MiniUITipsMain", param)
end

function LoginManager:IsOpenNewAccountSwitch()
  self:Log("IsOpenNewAccountSwitch")
  local bOpen = false
  local qqBtnOption = GetInst("AccountSysConfig"):GetCfgByKey("qqLoginBtnCfg")
  local wechatBtnOption = GetInst("AccountSysConfig"):GetCfgByKey("wechatLoginBtnCfg")
  self:Log("qqBtnOption", qqBtnOption)
  self:Log("wechatBtnOption", wechatBtnOption)
  local appid = GetClientInfo():getApiId()
  if appid == 1 then
    bOpen = true
  end
  self:Log("bOpen", bOpen)
  return false
end

function LoginManager:ShowRecoverDlg(datas)
  if self:IsOpenNewAccountSwitch() then
    self:Log("ShowRecoverDlg")
    self:Log("ShowRecoverDlg find_account_link", ns_version.find_account_link)
    self:GoH5Link(ns_version.find_account_link, 3)
  else
    local param = {showType = "Email"}
    GetInst("MiniUIManager"):OpenUI("main_retrieving_account", "miniui/miniworld/AccountMgr_new", "MiniUIRetrieveAccountAutoGen", param)
  end
end

function LoginManager:ShowForgetPasswordDlg(datas)
  if self:IsOpenNewAccountSwitch() then
    self:Log("ShowForgetPasswordDlg")
    self:Log("ShowForgetPasswordDlg forgotPwd_h5link", ns_version.forgotPwd_h5link)
    self:GoH5Link(ns_version.forgotPwd_h5link, 3)
  else
    datas = datas or {}
    datas.showType = "Email"
    GetInst("MiniUIManager"):OpenUI("main_retrieving_account", "miniui/miniworld/AccountMgr_new", "MiniUIRetrieveAccountAutoGen", datas)
  end
end

function LoginManager:GoOfficialLink()
  self:Log("GoOfficialLink", ns_version.go_official_link)
  if not self:IsForceAppid() then
    return false
  end
  self:GoH5Link(ns_version.go_official_link)
  return true
end

function LoginManager:OpneUI(view, classlua, param)
  GetInst("MiniUIManager"):OpenUI(view, "miniui/miniworld/login", classlua, param)
end

function LoginManager:HideHomePage()
  print("\230\181\139\232\175\149\233\187\145\229\177\143 \229\133\179\233\151\173\231\153\187\229\189\149\233\161\181", gDebugTraceback())
  self:GetUiMapperByType()
  for k, v in pairs(self.uiMapper) do
    GetInst("MiniUIManager"):CloseUI(v.UIName)
  end
  GetInst("MiniUIManager"):CloseUI("MiniUIHomepageMain")
end

function LoginManager:GetCurUin()
  local uin = 0
  local homePageCtrl = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
  if homePageCtrl then
    uin = homePageCtrl:GetCurrentSelectUin()
  end
  return uin
end

function LoginManager:OnCheckLoginRecord(datas)
  self:Log("RefreshLoginBtShow datas", datas)
  local tempHistory = self:GetClientNeedLoginInfo()
  local bShow = self:GetMultiAccountStatus()
  local bNeedOpen = bShow and (not tempHistory or not next(tempHistory))
  self:Log("RefreshLoginBtShow bNeedOpen", bNeedOpen)
  if bNeedOpen then
    self:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW)
  end
end

function LoginManager:OnCheckOpenUpgrade(datas)
end

function LoginManager:SetSwitchAccountUin(uin)
  self.data.switchAccountUin = tonumber(uin or 0)
end

function LoginManager:GetSwitchAccountUin()
  return self.data.switchAccountUin
end

function LoginManager:GoH5Link(link, defaultType)
  self:Log("GoH5Link link", link)
  defaultType = defaultType or 2
  if link and type(link) == "string" and "" ~= link then
    open_http_link(link, "posting", defaultType)
    return true
  end
  return false
end

function LoginManager:CheckSwtichAccount(datas, func)
  self:Log("CheckSwtichAccount datas", datas)
  if not datas or not datas.Uin then
    return
  end
  local isCurLoginAccount = datas.Uin == AccountManager:getUin()
  local bInterrupt, bSetPassword = self:CheckAccountPasswordSeted(datas.Uin)
  self:Log("CheckSwtichAccount isCurLoginAccount", isCurLoginAccount)
  self:Log("CheckSwtichAccount bInterrupt", bInterrupt)
  self:Log("CheckSwtichAccount bSetPassword", bSetPassword)
  if bInterrupt then
    return
  end
  if self:IsForceAppid() then
    if not bSetPassword then
      OpenActivateAccountPanel("Activate", nil, datas.Uin)
    elseif isCurLoginAccount then
      self:CheckSwtichAccount({
        Uin = self:GetSwitchAccountUin()
      }, func)
    else
      self:GoOfficialLink()
    end
  elseif not bSetPassword and isCurLoginAccount then
    OpenActivateAccountPanel("Activate", nil, datas.Uin)
  elseif func and type(func) == "function" then
    func()
  end
end

function LoginManager:CheckAccountPasswordSeted(uin)
  self:Log("CheckAccountPasswordSeted uin", uin)
  local bSetPassword = false
  local bInterrupt = true
  if not uin or uin <= 0 then
    return bInterrupt, bSetPassword
  end
  local code, info = AccountManager:get_uin_bind_info(uin)
  self:Log("OnCheckAccountPasswordSeted code", code)
  self:Log("OnCheckAccountPasswordSeted info", info)
  if code == ErrorCode.OK then
    bInterrupt = false
    if info and info.pwd then
      bSetPassword = true
    end
  end
  return bInterrupt, bSetPassword
end

function LoginManager:CheckSwitchClickMini(datas)
  self:Log("CheckSwitchClickMini datas", datas)
  local bGoBranch = false
  if not datas or not self:IsForceAppid() then
    return bGoBranch
  end
  local selectUin = tonumber(datas.Uin or 0)
  self:Log("CheckSwitchClickMini selectUin", selectUin)
  self:Log("CheckSwitchClickMini channelUin", self.data.channelBindUin)
  if 0 < selectUin and self.data.channelBindUin and 0 < self.data.channelBindUin and self.data.channelBindUin ~= selectUin or datas.forceGo then
    bGoBranch = true
    ShowGameTips(GetS(120136), 3)
  end
  return bGoBranch
end

function LoginManager:IsShowUpgradeWarn(datas)
  self:Log("IsShowUpgradeWarn datas", datas)
  self:Log("IsShowUpgradeWarn isPopUpgrade", self.data.isPopUpgrade)
  local bShow = false
  if self.data.isPopUpgrade then
    return bShow
  end
  local showAlert = check_apiid_ver_conditions(ns_version.alert_no_pass)
  self:Log("IsShowUpgradeWarn showAlert", showAlert)
  if showAlert and AccountManager.get_uin_bind_info and datas.uin then
    local code, info = AccountManager:get_uin_bind_info(datas.uin)
    self:Log("IsShowUpgradeWarn code", code)
    self:Log("IsShowUpgradeWarn info", info)
    if code == ErrorCode.OK and info and not next(info) then
      bShow = true
    end
  end
  return bShow
end

local noABData = false

function LoginManager:CheckABResult()
  if not GetClientInfo():isPC() and noABData then
    local tempHistory = self:GetClientNeedLoginInfo()
    local bMultiAccountShow = self:GetMultiAccountStatus()
    local bHasAccountHistory = tempHistory and next(tempHistory)
    local checkab = ABTestMgr.IsABHitExpDevice("work_home_push_nologin")
    if bMultiAccountShow and IsPushEnter() and IsAutoLogin() and checkab then
      if bMultiAccountShow then
        homePageCtrl:onClickLogin(obj, context)
        local inst = GetInst("eventMgr")
        if inst then
          GetInst("eventMgr"):unRegister(GameEnum.eEvent.eGetABSuccess, self.CheckABResult, self)
        end
      else
        homePageCtrl:onClickVisitorLogin(obj, context)
        local inst = GetInst("eventMgr")
        if inst then
          GetInst("eventMgr"):unRegister(GameEnum.eEvent.eGetABSuccess, self.CheckABResult, self)
        end
      end
    end
  end
end

function LoginManager:RefreshLoginBtShow(datas)
  local tempHistory = self:GetClientNeedLoginInfo()
  g_ASLog("----LoginManager:RefreshLoginBtShow---->1--->", tempHistory)
  local homePageUI = GetInst("MiniUIManager"):IsShown("MiniUIHomepageMain")
  local homePageCtrl = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
  print("LoginManager:RefreshLoginBtShow homePageUI,homePageCtrl:", homePageUI, homePageCtrl)
  if not homePageUI or not homePageCtrl then
    return
  end
  GetInst("eventMgr"):register(GameEnum.eEvent.eGetABSuccess, self.CheckABResult, self)
  g_ASLog("----LoginManager:RefreshLoginBtShow---->2--->", datas)
  local bMultiAccountShow = self:GetMultiAccountStatus()
  local openstring = SdkManager:getTpLoginAccountParams()
  local appid = GetClientInfo():getApiId()
  local bHasAccountHistory = tempHistory and next(tempHistory)
  self:Log("RefreshLoginBtShow bMultiAccountShow", bMultiAccountShow)
  self:Log("RefreshLoginBtShow openstring", openstring)
  self:Log("RefreshLoginBtShow appid", appid)
  self:Log("RefreshLoginBtShow bHasAccountHistory", bHasAccountHistory)
  g_ASLog("----LoginManager:RefreshLoginBtShow---->3--->", datas)
  if bHasAccountHistory then
    homePageCtrl:RefreshLoginBtShow(tempHistory)
  end
  g_ASLog("----LoginManager:RefreshLoginBtShow---->4--->", bMultiAccountShow)
  if bMultiAccountShow then
    g_ASLog("----LoginManager:RefreshLoginBtShow---->5--->", bHasAccountHistory)
    if bHasAccountHistory then
      g_ASLog("----LoginManager:RefreshLoginBtShow---->6--->", bHasAccountHistory)
      homePageCtrl:SetAccountDropShow(true)
      homePageCtrl:SetVisitorLoginBtShow(false)
      homePageCtrl:SetLoginBtShow(true)
      local checkab = ABTestMgr.IsABHitExpDevice("work_home_push_nologin")
      if IsPushEnter() and IsAutoLogin() and checkab then
        homePageCtrl:onClickLogin(obj, context)
        GetInst("eventMgr"):unRegister(GameEnum.eEvent.eGetABSuccess, self.CheckABResult, self)
      end
    else
      g_ASLog("----LoginManager:RefreshLoginBtShow---->7--->", bHasAccountHistory)
      homePageCtrl:SetAccountDropShow(false)
      homePageCtrl:SetLoginBtShow(false)
      homePageCtrl:SetVisitorLoginBtShow(true)
      local checkab = ABTestMgr.IsABHitExpDevice("work_home_push_nologin")
      if IsPushEnter() and IsAutoLogin() and checkab then
        homePageCtrl:onClickVisitorLogin(obj, context)
        GetInst("eventMgr"):unRegister(GameEnum.eEvent.eGetABSuccess, self.CheckABResult, self)
      end
    end
    if ABTestMgr and ABTestMgr.HasABTestDataDevice() then
      noABData = true
    else
      noABData = false
    end
  else
    g_ASLog("----LoginManager:RefreshLoginBtShow---->8--->", bHasAccountHistory)
    homePageCtrl:SetAccountDropShow(false)
    homePageCtrl:SetLoginBtShow(true)
    homePageCtrl:SetVisitorLoginBtShow(false)
  end
end

function LoginManager:RefreshOtherBtShow(datas)
  self:Log("RefreshOtherBtShow datas", datas)
  local homePageCtrl = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
  if not homePageCtrl then
    return
  end
  if ns_version.btn and ns_version.btn.langbtn and ns_version.btn.langbtn == 1 then
    homePageCtrl:SetLanguageBtShow(true)
  else
    homePageCtrl:SetLanguageBtShow(false)
  end
  local bNeedUpdateShow = CheckCanShowUpdateBtn()
  self:Log("RefreshOtherBtShow bNeedUpdateShow", bNeedUpdateShow)
  homePageCtrl:SetUpdateBtShow(bNeedUpdateShow or false)
  local bAccountBtShow = self:GetMultiAccountStatus()
  self:Log("RefreshOtherBtShow bShow", bAccountBtShow)
  homePageCtrl:SetAccountManageBtShow(bAccountBtShow)
end

function LoginManager:GetClientNeedLoginInfo()
  HasNotCurrentAndHasHistory = false
  self:GetLoginInfo()
  local tempHistory = {}
  if self.data.accountHistory and next(self.data.accountHistory) then
    local currentUin = 0
    if self.data.lastAccountRecord and next(self.data.lastAccountRecord) then
      currentUin = self.data.lastAccountRecord.Uin
      tempHistory[#tempHistory + 1] = self.data.lastAccountRecord
    else
      HasNotCurrentAndHasHistory = true
    end
    for index = 1, #self.data.accountHistory do
      if currentUin ~= self.data.accountHistory[index].Uin then
        tempHistory[#tempHistory + 1] = self.data.accountHistory[index]
      elseif tempHistory[1].Uin == self.data.accountHistory[index].Uin then
        tempHistory[1] = self.data.accountHistory[index]
      end
    end
  end
  if GetClientInfo():isAndroid() and GetClientInfo():getApiId() == GameEnum.eGameApiId.eHonor and self.mChannelAccountData then
    local isFind = false
    for index = 1, #tempHistory do
      if tempHistory[index].Uin == self.mChannelAccountData.Uin then
        isFind = true
        tempHistory[index].Uin = self.mChannelAccountData.Uin
        tempHistory[index].token = self.mChannelAccountData.token
        tempHistory[index].sign = self.mChannelAccountData.sign
        break
      end
    end
    if not isFind then
      tempHistory[#tempHistory + 1] = {
        Uin = self.mChannelAccountData.Uin,
        token = self.mChannelAccountData.token,
        sign = self.mChannelAccountData.sign,
        loginType = GameEnum.eLoginType.eHonorChannel
      }
    end
  end
  self:Log("GetClientNeedLoginInfo tempHistory", tempHistory)
  return tempHistory
end

function LoginManager:GetMultiAccountStatus()
  self:Log("GetMultiAccountStatus")
  self:Log("GetMultiAccountStatus login_btn_new", ns_version.login_btn_new)
  local bShow = self:GetDefaultMultiAccountStatus()
  if ns_version and ns_version.login_btn_new and next(ns_version.login_btn_new) then
    bShow = check_apiid_ver_conditions(ns_version.login_btn_new)
  end
  return bShow
end

function LoginManager:GetDefaultMultiAccountStatus()
  self:Log("GetDefaultMultiAccountStatus")
  local bShow = true
  if self:IsForceAppid() then
    bShow = false
  end
  return bShow
end

function LoginManager:OpenAccountUpgrade(datas)
  self:Log("OpenAccountUpgrade datas = ", datas)
  if not datas then
    return
  end
  local param = {}
  if datas.mainType and datas.mainType ~= 0 then
    param.showType = datas.subType
    if param.bBack then
      param.lastView = LoginManager.EVENT_FLOATLOGIN_DLG_UPGRADE
    end
    if datas.mainType == 1 then
      self:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_ACTIVATE, param)
    elseif datas.mainType == 2 then
      self:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_MOBILEBIND, param)
    end
  else
    self:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_UPGRADE)
  end
end

function LoginManager:OnV2Login(datas)
  print("OnV2Login_data:", datas)
  ShowNoTransparentLoadLoop()
  self:RunnInThread(function()
    LoginService:startLoginV2(datas)
  end)
end

function LoginManager:OnAccountPasswordLogin(datas)
  self:Log("OnAccountPasswordLogin datas = ", datas)
  if not datas then
    return
  end
  self:GetLoginInfo()
  local uin = tonumber(datas.Uin)
  if uin then
    datas.Uin = tonumber(datas.Uin or 0)
    if datas.Uin > 0 then
      datas.Uin = getLongUin(datas.Uin)
      datas = self:getAccountAndPwdByAccountInfo(datas)
      if LoginService:UseLoginV2() then
        self:Log("OnAccountPasswordLogin getAccountAndPwdByAccountInfo datas = ", datas)
        if datas.loginType == GameEnum.eLoginType.eFacebook or datas.authinfo then
          if datas.authinfo.isV2Token then
            if datas.authinfo.Uname then
              AccountManager:setUserName(datas.authinfo.Uname)
            end
            AccountManager:setV2Token(datas.authinfo.token)
            LoginService:UseAuthInfoLogin(datas)
          else
            local bFacebook = datas.loginType == GameEnum.eLoginType.eFacebook
            local result = LoginService:ReqNewLoginToken(datas.authinfo.token, bFacebook)
            if result then
              local current = AccountManager:load_from_file("currentv2")
              self:OnAccountPasswordLogin(current)
            end
          end
        elseif datas.saveMode == LoginService.LoginType.Uname or datas.saveMode == LoginService.LoginType.Uin then
          local loginParam = {
            uin = datas.Uin,
            uname = datas.Uname,
            passwd = datas.Passwd,
            loginType = datas.saveMode,
            fromType = datas.fromType
          }
          self:OnV2Login(loginParam)
        elseif datas.saveMode == LoginService.LoginType.Question then
          local loginParam = {
            uin = datas.Uin,
            key = datas.question[1],
            value = datas.question[2],
            isEncrypt = true,
            loginType = LoginService.LoginType.Question,
            fromType = datas.fromType
          }
          self:OnV2Login(loginParam)
        elseif datas.Passwd then
          local loginParam = {
            uin = datas.Uin,
            uname = datas.Uname,
            passwd = datas.Passwd,
            loginType = LoginService.LoginType.Uin,
            fromType = datas.fromType
          }
          self:OnV2Login(loginParam)
        elseif datas.question then
          local loginParam = {
            uin = datas.Uin,
            key = datas.question[1],
            value = datas.question[2],
            isEncrypt = true,
            loginType = LoginService.LoginType.Question,
            fromType = datas.fromType
          }
          self:OnV2Login(loginParam)
        else
          local currentInfo = AccountManager:findCurrentInfoByUin(datas.Uin)
          if currentInfo and (currentInfo.Passwd or currentInfo.question or currentInfo.authinfo) then
            self:OnAccountPasswordLogin(currentInfo)
          else
            self:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW)
          end
          print("not found login type")
        end
      else
        self:StartLogin(datas)
      end
    else
      self:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW)
    end
  else
    datas = self:getAccountAndPwdByAccountInfo(datas)
    if LoginService:UseLoginV2() then
      if string.match(datas.Uin, "[A-Za-z0-9%_%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") == datas.Uin then
        local loginParam = {
          email = datas.Uin,
          passwd = datas.Passwd,
          loginType = LoginService.LoginType.Email,
          fromType = datas.fromType
        }
        self:OnV2Login(loginParam)
      end
    else
      self:StartLogin(datas)
    end
  end
end

function LoginManager:OnAccountQuestionLogin(datas)
  self:Log("OnAccountQuestionLogin datas = ", datas)
  if not datas or not datas.Uin then
    return
  end
  self:GetLoginInfo()
  local uin = tonumber(datas.Uin)
  if uin then
    local needLoginUin = tonumber(datas.Uin)
    if 0 < needLoginUin then
      if datas.question and type(datas.question) == "table" and #datas.question >= 2 then
        datas.loginType = GameEnum.eLoginType.eQuestion
        if LoginService:UseLoginV2() then
          if NewLoginSystem_CheckMinihaoValid(datas.Uin) then
            datas.Uin = getLongUin(datas.Uin)
          end
          local loginParam = {
            uin = datas.Uin,
            key = datas.question[1],
            value = datas.question[2],
            fromType = "AccountBtn",
            loginType = LoginService.LoginType.Question
          }
          self:OnV2Login(loginParam)
        else
          self:StartLogin(datas)
        end
      else
        datas = self:getAccountAndPwdByAccountInfo(datas)
        self:StartLogin(datas)
      end
    end
  else
    datas = self:getAccountAndPwdByAccountInfo(datas)
    self:StartLogin(datas)
  end
end

function LoginManager:OnThirdPlatformLogin(datas)
  self:Log("OnThirdPlatformLogin datas = ", datas)
  DebugHonorPrint("OnThirdPlatformLogin data", datas)
  if not datas or not datas.loginType then
    return
  end
  self:StartLogin({
    loginType = datas.loginType
  })
end

function LoginManager:OnVisitorLogin(datas)
  self:Log("OnVisitorLogin datas = ", datas)
end

function LoginManager:OnPhoneVercodeLogin(datas)
  self:Log("OnPhoneVercodeLogin datas = ", datas)
  if not (datas and datas.mobile) or not datas.verfyCode then
    return
  end
  datas.phone = datas.mobile
  datas.loginType = GameEnum.eLoginType.ePhone
  self:StartLogin(datas)
end

function LoginManager:StartLogin(curLoginData)
  self:Log("StartLogin curLoginData = ", curLoginData)
  if self:InterruptPrivatePolicyCheck() then
    return
  end
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    EnterStandAloneMode(50282, nil, ETechRecordCode.Bad_Network)
    return
  end
  if LoginForceRealNameIns then
    LoginForceRealNameIns:PreSetAuthInfo()
  end
  if curLoginData.MergeType and curLoginData.MergeType == "Merge" or curLoginData.loginType and curLoginData.loginType == "Merge" then
    local merge_service = self:GetMergeService()
    if merge_service then
      local ui = self:GetLoginUI(LoginManager.ELoginUIType.HomePage)
      if ui then
        local accountInfo = ui:GetCurrentAccountFromFile()
        merge_service:MergeLogin(accountInfo)
      end
      return
    end
  end
  local isSkipFBSDK = false
  AccountManager:setStashUin(AccountManager:getUin())
  local curLoginUin = type(curLoginData.Uin) == "number" and curLoginData.Uin or 0
  ForceSetMiniReportUIN(curLoginUin)
  local bUseRecordUinLogin = self.data.lastAccountRecord and next(self.data.lastAccountRecord) and self.data.lastAccountRecord.Uin == curLoginData.Uin
  self:Log("StartLogin bUseRecordUinLogin = ", bUseRecordUinLogin)
  if curLoginData.loginType == GameEnum.eLoginType.ePassword then
    if curLoginData.fromType == "homeBtn" then
      standReportEvent("10000", "tech_login_page", "", "login_active", {
        standby1 = {
          login_type = 6,
          ping = AccountManager:getSelfPing()
        }
      })
    else
      standReportEvent("10000", "tech_login_page", "", "login_active", {
        standby1 = {
          login_type = 2,
          ping = AccountManager:getSelfPing()
        }
      })
    end
    NewLoginSystem_RequestLoginAccount(curLoginData.Uin, curLoginData.Passwd, "", curLoginData.fromType)
  elseif curLoginData.loginType == GameEnum.eLoginType.eQuestion and not bUseRecordUinLogin then
    if curLoginData.fromType == "homeBtn" then
      standReportEvent("10000", "tech_login_page", "", "login_active", {
        standby1 = {
          login_type = 6,
          ping = AccountManager:getSelfPing()
        }
      })
    else
      standReportEvent("10000", "tech_login_page", "", "login_active", {
        standby1 = {
          login_type = 2,
          ping = AccountManager:getSelfPing()
        }
      })
    end
    local shouldNotMd5 = true
    if curLoginData.shouldNotMd5 and curLoginData.shouldNotMd5 == 0 then
      shouldNotMd5 = false
    end
    NewLoginSystem_RequestLoginAccount1(curLoginData.Uin, curLoginData.question[1], curLoginData.question[2], "", shouldNotMd5, curLoginData.fromType)
  elseif curLoginData.loginType == GameEnum.eLoginType.eWechat or curLoginData.loginType == GameEnum.eLoginType.eQQ then
    if curLoginData.authinfo and next(curLoginData.authinfo) then
      local srcType = 1
      if curLoginData.loginType == GameEnum.eLoginType.eWechat then
        srcType = 2
      end
      GetInst("QQWeChatLoginManager"):QQWeChatLogin(nil, nil, nil, nil, function()
      end, srcType)
    else
      self:NotifyCustomEvent(LoginManager.EVENT_AUTH_AGAIN, {
        loginType = curLoginData.loginType
      })
    end
  elseif curLoginData.loginType == GameEnum.eLoginType.eKuaishou then
    if curLoginData.authinfo and next(curLoginData.authinfo) then
      GetInst("QQWeChatLoginManager"):KuaiShouLogin(nil, nil, nil, AccountManager:getUin())
    else
      self:NotifyCustomEvent(LoginManager.EVENT_AUTH_AGAIN, {
        loginType = curLoginData.loginType
      })
    end
  elseif curLoginData.loginType == GameEnum.eLoginType.eFacebook then
    if LoginService:UseLoginV2() then
      self:StartCurrentLogin(curLoginData)
      print("v2 facebook login curLoginData = ", JSON:encode(curLoginData))
    else
      isSkipFBSDK = not NewLoginSystem_OverseaFaceBookLogin()
    end
  elseif curLoginData.loginType == GameEnum.eLoginType.ePhone then
    self:StartPhoneLogin(curLoginData)
  elseif curLoginData.loginType == GameEnum.eLoginType.eChannel then
    self:StartChannelLogin(curLoginData)
  elseif curLoginData.loginType == GameEnum.eLoginType.eToken then
    self:StartChannelLogin(curLoginData)
  else
    self:StartCurrentLogin(curLoginData)
  end
  if isSkipFBSDK then
    self:StartCurrentLogin(curLoginData)
  end
end

function LoginManager:StartPhoneLogin(datas)
  self:Log("StartPhoneLogin datas = ", datas)
  if not datas or not datas.phone then
    return
  end
  if self:InnerLoginPreDoing() then
    local result, errorcode, msg
    if datas.verfyCode then
      result, errorcode, msg = AccountManager:phone_verifycode_login({
        phonenum = datas.phone,
        verify_code = datas.verfyCode
      })
    else
      result, errorcode, msg = AccountManager:switchAccountByPhoneAndAuthInfo(datas.phone, datas.authinfo)
      if errorcode and (errorcode == ErrorCode.ACCOUNT_AUTHINFO_NOT_OK or errorcode == ErrorCode.UNAUTHED_MSG) then
        self:NotifyCustomEvent(LoginManager.EVENT_AUTH_AGAIN, {
          loginType = datas.loginType
        })
      end
    end
    self:Log("StartPhoneLogin result", result)
    self:Log("StartPhoneLogin errorcode", errorcode)
    self:Log("StartPhoneLogin msg", msg)
    if result then
      self:InnerLoginLogic(msg)
    elseif type(msg) == "table" and msg.msg and type(msg.msg) == "string" then
      ShowGameTips(tostring(msg.msg), 3)
    elseif errorcode and errorcode ~= ErrorCode.OK then
      ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
      EnterStandAloneMode(50282, nil, errorcode)
    elseif msg and type(msg) == "string" then
      ShowGameTips(tostring(msg), 3)
    end
    HideNoTransparentLoadLoop()
  end
end

function LoginManager:StartCurrentLogin(datas)
  self:Log("StartCurrentLogin datas = ", datas)
  local filename = AccountManager:getHistoryFileName()
  local history = AccountManager:load_from_file(filename)
  print("hanwo>>history count=", filename, history and #history or 0)
  AccountManager:setStashUin(AccountManager:getUin())
  local curLoginUin = datas and datas.Uin or 0
  ForceSetMiniReportUIN(curLoginUin)
  standReportEvent("10000", "tech_login_page", "", "login_active", {
    standby1 = {
      login_type = 6,
      ping = AccountManager:getSelfPing()
    }
  })
  local historyType = ETechRecordType.Login_Histroy_UnClassify
  if datas.authinfo and datas.authinfo.token then
    historyType = ETechRecordType.Login_Histroy_Token_Auth
  elseif datas.Passwd then
    historyType = ETechRecordType.Login_Histroy_PWD
  elseif datas.question then
    historyType = ETechRecordType.Login_Histroy_Question
  end
  print("LoginManager:StartCurrentLogin  historyType", historyType)
  if self:InnerLoginPreDoing() then
    local curLoginUin = datas and datas.Uin or 0
    ForceSetMiniReportUIN(curLoginUin)
    local request_id = gen_gid()
    local user_data = {request_id = request_id}
    TechRecordUtils.RecordReq("10000", historyType, nil, user_data)
    local errorcode, msg, is_sdk_login, error_code, extra_data = AccountManager:requestEnterGame({request_id = request_id})
    print("AccountManager:requestEnterGame result", errorcode, msg, is_sdk_login, error_code, extra_data)
    if msg and msg == "" then
      msg = nil
    end
    local http_data = {}
    if extra_data then
      http_data.http_code = extra_data.http_code
      http_data.http_url = extra_data.http_url
      user_data = extra_data.user_data
    end
    self:Log("StartCurrentLogin errorcode", errorcode)
    self:Log("StartCurrentLogin msg", msg)
    self:Log("StartCurrentLogin is_sdk_login", is_sdk_login)
    if errorcode and errorcode == ErrorCode.OK then
      TechRecordUtils.RecordResp("10000", historyType, errorcode, nil, http_data, user_data)
      local time = os.time() - LoginManager.reportData.clickTime
      standReportEvent("10000", "tech_login_page", "", "login_success", {
        standby1 = {
          sec_dur = time,
          login_type = LoginManager.reportData.loginType,
          login_account_type = LoginManager.reportData.accountType,
          ping = AccountManager:getSelfPing()
        }
      })
      ReportEventToAppsFlyerEx("10000", "tech_login_page", "", "login_success", nil, true)
      if gFunc_reportServerSingleMode then
        gFunc_reportServerSingleMode(false)
      end
      self:InnerLoginLogic(msg)
    elseif datas and datas.loginType == GameEnum.eLoginType.ePhone and errorcode and (errorcode == ErrorCode.ACCOUNT_AUTHINFO_NOT_OK or errorcode == ErrorCode.UNAUTHED_MSG) then
      self:NotifyCustomEvent(LoginManager.EVENT_AUTH_AGAIN, {
        loginType = datas.loginType
      })
    elseif type(msg) == "table" and msg.msg and type(msg.msg) == "string" then
      TechRecordUtils.RecordResp("10000", historyType, errorcode, {
        detail = msg.msg
      }, http_data, user_data)
      ShowGameTips(tostring(msg.msg), 3)
    elseif errorcode and errorcode ~= ErrorCode.OK and errorcode ~= ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
      TechRecordUtils.RecordResp("10000", historyType, errorcode, nil, http_data, user_data)
      if errorcode == ErrorCode.ACCOUNT_PASSWD_NOT_OK then
        SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeLoginFail", MNSandbox.SandboxContext())
      end
      if CheckHistoryAccountIsOutOfDate(errorcode) then
        ShowReLoginUI(errorcode)
      else
        if IS_NewWeGame_Client and IS_NewWeGame_Client() and (not datas.Passwd or datas.Passwd == "") then
          if GetInst("MiniUIManager"):GetCtrl("MiniUIPwdLoginMain") then
            return
          end
          GetInst("MiniUIManager"):OpenUI("main_miniaccount", "miniui/miniworld/login", "MiniUIPwdLoginMain", {
            Uin = tostring(getShortUin(curLoginUin)) or ""
          })
          ShowGameTips(GetS(3105))
        else
          ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
          if errorcode == ErrorCode.AUTH_TS_TIMEOUT or errorcode == ErrorCode.PASSWD_TOKEN_TS_ERR or errorcode == ErrorCode.ACCOUNT_AUTHINFO_NOT_OK or errorcode == ErrorCode.AUTH_TOKEN_UNBIND then
            if GetInst("MiniUIManager"):IsShown("MiniUIAccountAutoGen") then
              GetInst("UIManager"):Open("LoginUI", {
                from = "switch_account"
              })
              return
            end
            if datas.loginType == GameEnum.eLoginType.eFacebook then
              LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
            else
              LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_PWDLOGIN, {})
            end
            ShowLoginTips(GetS(t_ErrorCodeToString[errorcode]))
          end
          if LoginManager:StandAloneModeAbleErrorCode(errorcode) then
            EnterStandAloneMode(50282, nil, errorcode)
          end
        end
        HideNoTransparentLoadLoop()
        return
      end
    elseif msg and type(msg) == "string" then
      TechRecordUtils.RecordResp("10000", historyType, ETechRecordCode.Data_ERROR, {detail = msg}, http_data, user_data)
      ShowGameTips(tostring(msg), 3)
    end
    if not errorcode or errorcode ~= ErrorCode.OK then
      local time = os.time() - LoginManager.reportData.clickTime
      standReportEvent("10000", "tech_login_page", "", "login_failed", {
        standby1 = {
          sec_dur = time,
          login_type = LoginManager.reportData.loginType,
          login_account_type = LoginManager.reportData.accountType,
          fail_msg = errorcode
        }
      })
      local stashUin = AccountManager:getStashUin()
      ForceSetMiniReportUIN(stashUin)
    end
    HideNoTransparentLoadLoop()
  end
end

function LoginManager:StartChannelLogin(datas)
  self:Log("StartChannelLogin datas = ", datas)
  
  local function error(errorcode, msg)
    self:Log("StartChannelLogin errorcode", errorcode)
    self:Log("StartChannelLogin msg", msg)
    if errorcode == ErrorCode.OK then
      self:InnerLoginLogic(msg)
      self.data.channelBindUin = AccountManager:getUin()
    elseif errorcode == ErrorCode.CHANNEL_AUTH_GET_NIL or errorcode == ErrorCode.CHANNEL_AUTH_ERROR then
      self:CallJavaChannelLogin()
    elseif type(msg) == "table" and msg.msg and type(msg.msg) == "string" then
      ShowGameTips(tostring(msg.msg), 3)
      EnterStandAloneMode(50282, nil, errorcode, tostring(msg.msg))
    elseif errorcode and errorcode ~= ErrorCode.OK then
      ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
    elseif msg and type(msg) == "string" then
      ShowGameTips(tostring(msg), 3)
    end
    HideNoTransparentLoadLoop()
  end
  
  if datas.loginType == GameEnum.eLoginType.eToken then
    local code, msg, regInfo = AccountManager:token_auth_logingame(self.mChannelAccountData)
    error(code, msg)
  elseif AccountManager.channel_login and self:InnerLoginPreDoing() then
    local errorcode, msg = AccountManager:channel_login()
    error(errorcode, msg)
  else
    self:Log("StartChannelLogin dont has channel_login function ")
  end
end

function LoginManager:InnerLoginPreDoing()
  self:Log("InnerLoginPreDoing")
  ShowNoTransparentLoadLoop()
  if AccountManager:requestEnterGame2New() then
    self:Log("InnerLoginPreDoing requestEnterGame2New success!")
    return true
  end
  local text = DefMgr:getStringDef(158)
  MessageBox(4, text)
  getglobal("MessageBoxFrame"):SetClientString(GetS(120138))
  if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
    t_autojump_service.play_together.OnRespPlayTogether("storage_not_enough")
  end
  HideNoTransparentLoadLoop()
  return false
end

function LoginManager:InnerLoginLogic(msg)
  UpdateServerLang()
  self:Log("InnerLoginLogic msg2=", msg or "nil", gDebugTraceback())
  local uin = AccountManager:getUin()
  local nickName = AccountManager:getNickName()
  self:Log("InnerLoginLogic uin", uin)
  self:Log("InnerLoginLogic nickName", nickName)
  if "" == nickName then
    DebugGuideLog("\230\139\191\228\184\141\229\136\176 AccountManager \231\154\132\230\152\181\231\167\176")
    local info = AccountManager:getCurrentInfo()
    if info and info.Uin then
      local newNickName
      if uin == 0 or uin == 1 or info.Uin == uin then
        local authinfo = info.authinfo
        if authinfo and authinfo.NickName then
          newNickName = authinfo.NickName
        elseif info.NickName then
          newNickName = info.NickName
        end
        if uin == 0 or uin == 1 then
          uin = info.Uin
        end
        if newNickName then
          if newNickName == "" then
            DebugGuideLog("\232\180\166\229\143\183\230\156\141\230\156\170\232\191\148\229\155\158,\232\181\176\229\136\155\232\167\146")
          else
            DebugGuideLog("getNickName\230\142\165\229\143\163\229\173\152\229\156\168\230\151\182\233\151\180\229\183\174 newNickName=", newNickName)
          end
          nickName = newNickName
        end
      end
    end
  end
  GetClientInfo():setAccount(uin, nickName)
  AccountManager:enterGame2New()
  AccountManager:accountDirty()
  DebugGuideLog("QA\230\179\168\229\134\140\231\153\187\229\189\149\229\155\158\232\176\131")
  if ReportMgr and ReportMgr.setUinRegTime then
    local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
    ReportMgr:setUinRegTime(createTime)
  end
  if not AccountManager:getNoviceGuideState("guideagreement") then
    AccountManager:setNoviceGuideState("guideagreement", true)
  end
  setkv("googlePlayPrivacyConfirm", 1, nil, 1)
  threadpool:work(function()
    while true do
      if not IsShowLoadLoopFrame2() then
        ShowNoTransparentLoadLoop()
      end
      if GameLoadingSystem.loadLuafinish then
        break
      end
      pcall(gFunc_LogTimeStamp, "login success wait lua load")
      threadpool:wait(0)
    end
    ReqMapConfig()
    local data = getkv("CreateRoleData", "standmode", 1)
    if not data then
      HideMiniLobby()
      if getglobal("lobbyMapArchiveList") and getglobal("lobbyMapArchiveList"):IsShown() then
        getglobal("lobbyMapArchiveList"):Hide()
      end
      self:FirstLoginProcess(msg, nickName, uin)
    else
      ShowMiniLobby()
      GetInst("MiniUIManager"):CloseUI("MiniUIHomepageMain")
      getglobal("LoginScreenFrame"):Hide()
      threadpool:work(function()
        CreateRoleByStandData()
      end)
    end
    HideNoTransparentLoadLoop()
  end)
  self:ContinueUpLoadGameLog()
end

function LoginManager:InitAutoLoginEvent()
  local apiId = GetClientInfo():getApiId()
  self.data.autoLoginEvent = {
    preLogicFunc = nil,
    loginLogicFunc = nil,
    successLogicFunc = nil,
    failLogicFunc = nil
  }
  if isDouyinCloudPlatform and isDouyinCloudPlatform() then
    self.data.autoLoginEvent.preLogicFunc = self.AutoDouyinLoginPreUpdateView
    self.data.autoLoginEvent.loginLogicFunc = self.AutoDouyinLoginLogic
    self.data.autoLoginEvent.failLogicFunc = self.AutoDouyinLoginFailUpdateView
  elseif apiId == 57 or apiId == 37 then
    self.data.autoLoginEvent.preLogicFunc = self.AutoKuaiShouLoginPreUpdateView
    self.data.autoLoginEvent.loginLogicFunc = self.AutoKuiShouLoginLogic
    self.data.autoLoginEvent.failLogicFunc = self.AutoKuaishouLoginFailUpdateView
  end
end

function LoginManager:OnAutoLogin(data)
  self:Log("OnAutoLogin data", data)
  self:Log("OnAutoLogin autoLoginEvent", self.data.autoLoginEvent)
  if LoginForceRealNameIns then
    LoginForceRealNameIns:PreSetAuthInfo()
  end
  if self.data.autoLoginEvent and next(self.data.autoLoginEvent) then
    local autoLoginEvent = self.data.autoLoginEvent
    if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
      self:CallAutoLoginFailFunc()
      return
    end
    if autoLoginEvent.preLogicFunc and type(autoLoginEvent.preLogicFunc) == "function" then
      autoLoginEvent.preLogicFunc(self)
    end
    if autoLoginEvent.loginLogicFunc and type(autoLoginEvent.loginLogicFunc) == "function" then
      autoLoginEvent.loginLogicFunc(self)
    end
  end
end

function LoginManager:CallAutoLoginFailFunc()
  HideNoTransparentLoadLoop()
  if self.data.autoLoginEvent and next(self.data.autoLoginEvent) then
    local autoLoginEvent = self.data.autoLoginEvent
    if autoLoginEvent.failLogicFunc and type(autoLoginEvent.failLogicFunc) == "function" then
      autoLoginEvent.failLogicFunc(self)
    end
  end
end

function LoginManager:InterruptPrivatePolicyCheck()
  return false
end

function LoginManager:CheckPrivatePolicy()
  return false
end

function LoginManager:IsPlayerCheckPrivatePolicy()
  local isChecked = false
  local homePageCtrl = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
  if homePageCtrl then
    isChecked = homePageCtrl:isPrivatePolicyCheck()
  else
    isChecked = AccountManager:getNoviceGuideState("guideagreement")
  end
  if not isChecked then
    ShowGameTips(GetS(2035), 3)
  end
  self:Log("IsPlayerCheckPrivatePolicy isChecked", isChecked)
  return isChecked
end

function LoginManager:AutoDouyinLoginPreUpdateView()
  local homePageCtrl = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
  if homePageCtrl then
    homePageCtrl:RefreshLoginBtShow(false)
    homePageCtrl:SetAccountManageBtShow(false)
    homePageCtrl:SetAccountDropShow(false)
    homePageCtrl:SetAgreementShow(false)
  end
end

function LoginManager:AutoDouyinLoginLogic()
  local douyinPkgName = "com.minitech.miniworld.douyincloud"
  local douyinToken = "douyinToken"
  if self:InnerLoginPreDoing() then
    local loginRet = false
    douyinToken = SdkManager:getTpLoginAccountParams()
    local info = {token = douyinToken, package_name = douyinPkgName}
    local seq = gen_gid()
    threadpool:work(function()
      loginRet = AccountManager:unionid_bind_login_dycloud({token = douyinToken, package_name = douyinPkgName})
      threadpool:notify(seq, ErrorCode.OK)
    end)
    local code = threadpool:wait(seq, 4)
    if code ~= ErrorCode.OK then
      ShowGameTipsWithoutFilter(GetS(120137))
      self:CallAutoLoginFailFunc()
    end
    if loginRet == true then
      self:InnerLoginLogic()
    else
      self:CallAutoLoginFailFunc()
    end
    HideNoTransparentLoadLoop()
  else
    self:CallAutoLoginFailFunc()
  end
end

function LoginManager:AutoDouyinLoginFailUpdateView()
end

function LoginManager:AutoKuaiShouLoginPreUpdateView()
  local homePageCtrl = GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
  if homePageCtrl then
    homePageCtrl:RefreshLoginBtShow(false)
    homePageCtrl:SetAccountManageBtShow(false)
    homePageCtrl:SetAccountDropShow(false)
    homePageCtrl:SetAgreementShow(false)
  end
end

function LoginManager:AutoKuiShouLoginLogic()
  SdkManager:sdkLogin()
end

function LoginManager:AutoKuaishouLoginFailUpdateView()
end

function LoginManager:AutoPopLoginWindow()
  local tempHistory = self:GetClientNeedLoginInfo()
  local bMultiAccountShow = self:GetMultiAccountStatus()
  local openstring = SdkManager:getTpLoginAccountParams()
  local bHasAccountHistory = tempHistory and next(tempHistory)
  if bMultiAccountShow and bHasAccountHistory then
  elseif LoginService:UseLoginV2() then
    if ns_version and ns_version.facebook_btn then
      print("version_test LoginManager:AutoPopLoginWindow v2")
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
    end
  elseif ns_version and ns_version.facebook_bind_btn then
    print("version_test LoginManager:AutoPopLoginWindow")
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
  end
end

function LoginManager:OnAuthAgain(data)
  self:Log("OnAuthAgain data", data)
  if not data or not data.loginType then
    return
  end
  if data.loginType == GameEnum.eLoginType.eQQ then
    AccountLoginFrameQQLogin_OnClick()
  elseif data.loginType == GameEnum.eLoginType.eWechat then
    AccountLoginFrameWeChatLogin_OnClick()
  elseif data.loginType == GameEnum.eLoginType.eKuaishou then
    AccountLoginFrameKuaishouLogin_OnClick()
  elseif data.loginType == GameEnum.eLoginType.ePhone then
    self:ShowMobileDlg({
      lastView = LoginManager.EVENT_FLOATLOGIN_DLG_SHOW
    })
  end
end

function LoginManager:_checkSameAccount(uin)
  accountInfo = AccountManager:uin_history()
  for key1, oreVar in ipairs(accountInfo.history) do
    if (uin == oreVar.Uin or uin == getLongUin(oreVar.Uin) or uin == getShortUin(oreVar.Uin)) and oreVar.NickName ~= "" then
      return true
    end
  end
  return false
end

function LoginManager:GetLoginInfo()
  self.data.lastAccountRecord = {}
  self.data.accountHistory = {}
  if AccountManager.uin_history then
    local accountInfo = AccountManager:uin_history()
    self:Log("GetLoginInfo accountInfo", accountInfo)
    if accountInfo and accountInfo.last_login then
      self.data.lastAccountRecord = accountInfo.last_login or {}
    end
    if accountInfo and accountInfo.history then
      self.data.accountHistory = accountInfo.history or {}
      if type(self.data.accountHistory) == "table" then
        for i, v in ipairs(self.data.accountHistory) do
          if self.data.lastAccountRecord and self.data.lastAccountRecord.Uin and tostring(v.Uin) == tostring(self.data.lastAccountRecord.Uin) and v.NickName and v.NickName ~= "" and self.data.lastAccountRecord.authinfo and self.data.lastAccountRecord.authinfo.isnewuser then
            self.data.lastAccountRecord.authinfo.isnewuser = fasle
          end
        end
      end
    end
    for k, v in pairs(self.data.accountHistory) do
      if v.Uin == self.data.lastAccountRecord.Uin then
        if self.data.lastAccountRecord.authinfo and self.data.lastAccountRecord.authinfo.openid_type and v.loginType == self.data.lastAccountRecord.authinfo.openid_type then
          self.data.lastAccountRecord.loginType = v.loginType
        elseif self.data.lastAccountRecord.phone == v.phone and v.phone and v.loginType then
          self.data.lastAccountRecord.loginType = v.loginType
        end
      end
    end
  end
  self:Log("current", self.data.lastAccountRecord)
  self:Log("history", self.data.accountHistory)
end

function LoginManager:ClearRecordByUin(uin)
  if self.data.lastAccountRecord and self.data.lastAccountRecord.Uin == uin then
    self.data.lastAccountRecord = {}
  end
  local history = self.data.accountHistory
  if history then
    for i = #history, 1, -1 do
      if history[i].Uin == uin then
        table.remove(history, i)
      end
    end
  end
  self.data.accountHistory = history
  if history and next(history) then
    self.data.lastAccountRecord = history[1]
  end
  DebugMergePrint("ClearRecordByUin history=", self.data.accountHistory)
end

function LoginManager:OnRegister(data)
  self:Log("OnRegister data", data)
  if not data then
    return
  end
  local request_id = gen_gid()
  local user_data = {request_id = request_id}
  local record_login_type = data.phone and ETechRecordType.Login_Mobile or ETechRecordType.Reg_Question
  TechRecordUtils.RecordReq("10000", record_login_type, nil, user_data)
  if self:InterruptPrivatePolicyCheck() then
    return
  end
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    if TechRecordUtils then
      TechRecordUtils.RecordResp("10000", record_login_type, ETechRecordCode.Bad_Network, nil, user_data)
    end
    return
  end
  if LoginForceRealNameIns then
    LoginForceRealNameIns:PreSetAuthInfo()
  end
  standReportEvent("10000", "tech_login_page", "", "login_active", {
    standby1 = {
      login_type = 5,
      ping = AccountManager:getSelfPing()
    }
  })
  if not self:InnerLoginPreDoing() or false == self:InnerLoginPreDoing() then
    return
  end
  local svrNeedData = {}
  if g_generateCommonParamForServer then
    local scene_info = {
      scene_id = "10000",
      card_id = "tech_login_page",
      comp_id = "",
      event_code = "login_active",
      cid_type = "",
      cid = ""
    }
    svrNeedData = g_generateCommonParamForServer(scene_info, "", "user")
  end
  local code, result, msg, info, error_code
  if data.phone then
    svrNeedData.phonenum = data.phone or 0
    svrNeedData.verify_code = data.verfyCode or 0
    code, result, msg, info = AccountManager:phone_verifycode_reg(svrNeedData)
  else
    svrNeedData.passwd = data.Password
    svrNeedData.key1 = tostring(NewLoginSystem_QuestionID_switch(data.Question1))
    svrNeedData.value1 = data.Answer1
    svrNeedData.key2 = tostring(NewLoginSystem_QuestionID_switch(data.Question2))
    svrNeedData.value2 = data.Answer2
    local error_code, http_data, http_code, http_url, request_id
    code, result, msg, info, error_code, http_data = AccountManager:question_reg(svrNeedData, user_data)
    if error_code then
      local record_msg = {}
      if error_code ~= ETechRecordCode.OK then
        if info and type(info) == "string" then
          record_msg.detail = info
        end
      elseif info and info.baseinfo and info.baseinfo.CreateTime then
        DebugGuideLog("[OnRegister]\233\135\141\231\189\174account\231\154\132\230\179\168\229\134\140\230\151\182\233\151\180=", info.baseinfo.CreateTime)
        ResetAccountRegiterTime(info.baseinfo.CreateTime)
      end
      if TechRecordUtils then
        if http_data then
          http_code = http_data.http_code or 0
          http_url = http_data.http_url or ""
          user_data = http_data.user_data
        end
        TechRecordUtils.RecordResp("10000", ETechRecordType.Reg_Question, error_code, record_msg, {http_code = http_code, http_url = http_url}, user_data)
      end
    end
  end
  self:Log("OnRegister svrNeedData", svrNeedData)
  self:Log("OnRegister code", code)
  self:Log("OnRegister result", result)
  self:Log("OnRegister msg", msg)
  self:Log("OnRegister info", info)
  self:OnRegisterResult(data, code, result, msg, info)
end

function LoginManager:OnRegisterResult(data, code, result, msg, info)
  local function AfterLogin(code, result, msg, authinfo, isBySaveBtn)
    ShowNoTransparentLoadLoop()
    
    if TechRecordUtils then
      TechRecordUtils.RecordReq("10000", ETechRecordType.Login_After_Reg_Question)
    end
    local loginCode, loginMsg = AccountManager:requestEnterGameWithAuthInfo(authinfo)
    if not loginCode then
      if TechRecordUtils then
        local is_bad_network = IsBadNetWork and IsBadNetWork() or false
        loginCode = is_bad_network and ETechRecordCode.Bad_Network or ETechRecordCode.Data_ERROR
        TechRecordUtils.RecordResp("10000", ETechRecordType.Login_After_Reg_Question, loginCode)
      end
    elseif TechRecordUtils then
      TechRecordUtils.RecordResp("10000", ETechRecordType.Login_After_Reg_Question, loginCode)
    end
    if loginCode == ErrorCode.OK then
      if isBySaveBtn then
        standReportEvent("10000", "REGISTER_PAGE", "Save", "success")
      else
        standReportEvent("10000", "REGISTER_PAGE", "NoSave", "success")
      end
      self:InnerLoginLogic(loginMsg)
    else
      if isBySaveBtn then
        standReportEvent("10000", "REGISTER_PAGE", "Save", "failed")
      else
        standReportEvent("10000", "REGISTER_PAGE", "NoSave", "failed")
      end
      HideNoTransparentLoadLoop()
      ShowGameTips(self.data.loginFailMsg.fail, 3)
    end
  end
  
  if code == ErrorCode.OK and info and info.authinfo and type(info.authinfo) == "table" then
    local uin = info.authinfo.Uin
    local keyName = "GuideMap_" .. tostring(uin)
    setkv(keyName, 1)
    self:DeleteRegTempData(uin)
    UpdateMiniReporUIN()
    if data and data.phone or data.quickReg then
      AfterLogin(code, result, msg, info.authinfo)
    else
      local time = os.time() - LoginManager.reportData.clickTime
      standReportEvent("10000", "tech_login_page", "", "login_success", {
        standby1 = {
          sec_dur = time,
          login_type = LoginManager.reportData.loginType,
          login_account_type = LoginManager.reportData.accountType,
          ping = AccountManager:getSelfPing()
        }
      })
      ReportEventToAppsFlyerEx("10000", "tech_login_page", "", "login_success", nil, true)
      if gFunc_reportServerSingleMode then
        gFunc_reportServerSingleMode(false)
      end
      local ActivateAccounCtrl = self:GetLoginUI(LoginManager.ELoginUIType.Register)
      if ActivateAccounCtrl then
        ActivateAccounCtrl:SetSubmitCallback(function(isBySaveBtn)
          AfterLogin(code, result, msg, info.authinfo, isBySaveBtn, info.mini_auth)
        end)
        ActivateAccounCtrl:onSubmitCallback()
      end
    end
  elseif code == ErrorCode.OK then
    ShowGameTips(self.data.loginFailMsg.fail, 3)
  elseif type(result) == "table" and result.msg and type(result.msg) == "string" then
    ShowGameTips(tostring(result.msg), 3)
  elseif code then
    if code == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
      self:CountryOutofServicePopWindow()
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code], code), 3)
      local ui_info = self:GetLoginUIInfo(LoginManager.ELoginUIType.Register)
      if not ui_info or not GetInst("MiniUIManager"):IsShown(ui_info.UIName) then
        EnterStandAloneMode(50282, nil, code, GetS(t_ErrorCodeToString[code]))
      end
    end
  else
    ShowGameTips(self.data.loginFailMsg.fail, 3)
  end
  if code ~= ErrorCode.OK then
    local time = os.time() - LoginManager.reportData.clickTime
    standReportEvent("10000", "tech_login_page", "", "login_failed", {
      standby1 = {
        sec_dur = time,
        login_type = LoginManager.reportData.loginType,
        login_account_type = LoginManager.reportData.accountType,
        fail_msg = code
      }
    })
  end
  HideNoTransparentLoadLoop()
end

function LoginManager:OnCheckPhoneBind(phone_num)
  return AccountManager:phone_check(tonumber(phone_num))
end

function LoginManager:OnPhoneVerifyCodeNew(phone_num, send_type)
  local result = AccountManager:request_send_sms_verifycode(phone_num, send_type)
  return result
end

function LoginManager:OnPhoneVerifyCode(phone_num, send_type)
  local result = AccountManager:requestMobileVerificationCode(phone_num, send_type)
  return result
end

function LoginManager:OnPhoneBind(phone_num, verifycode)
  local result = AccountManager:requestBindingMobile(phone_num, verifycode)
  return result
end

function LoginManager:OnPhoneUnBind(phone_num, verifycode)
  local result = AccountManager:phone_unbind(phone_num, verifycode)
  return result
end

function LoginManager:SetPassword(data)
  self:Log("SetPassword data", data)
  if not (data and data.Question1 and data.Question2) or not data.Password then
    return
  end
  local question1ID = NewLoginSystem_QuestionID_switch(data.Question1)
  local question2ID = NewLoginSystem_QuestionID_switch(data.Question2)
  local password = data.Password
  local answer1 = data.Answer1
  local answer2 = data.Answer2
  local result
  if AccountManager.auth_set and question1ID ~= 0 and question2ID ~= 0 then
    result = AccountManager:auth_set({
      {0, password},
      {
        1,
        tostring(question1ID),
        tostring(answer1)
      },
      {
        2,
        tostring(question2ID),
        tostring(answer2)
      }
    })
  end
  self:Log("SetPassword result", result)
  if result then
    local TextIDList = {
      3103,
      3107,
      3108,
      3109,
      3110,
      3111,
      3112,
      3113
    }
    local text = ""
    if result == -1 then
      return
    elseif 0 <= result and result <= 7 then
      text = GetS(TextIDList[result + 1])
    elseif GetClientInfo():getApiId() == 110 and AccountManager:isBindAccount() then
      text = GetS(3103)
    end
    ShowGameTips(text, 3)
    if result == 0 then
      local ActivateAccounCtrl = self:GetLoginUI(LoginManager.ELoginUIType.Register)
      if ActivateAccounCtrl then
        ActivateAccounCtrl:SetSubmitCallback(function()
          GetInst("MiniUIManager"):CloseUI("MiniUIUpgradeMain")
        end)
        ActivateAccounCtrl:onSubmitCallback()
      end
    end
  end
end

function LoginManager:BindPhone(data)
  self:Log("BindPhone data", data)
end

function LoginManager:BindQQOrWeChat(data)
  self:Log("BindQQOrWeChat data", data)
  if not data or not data.bindType then
    return
  end
  if data.bindType == "wechat" then
    if BindingWeChatBtn_OnClick then
      BindingWeChatBtn_OnClick()
    end
  elseif data.bindType == "qq" and BindingQQBtn_OnClick then
    BindingQQBtn_OnClick()
  end
end

function LoginManager:CallJavaSwitch()
  if not self:GetAccessAppid() then
    return
  end
  local ok = false
  if not GetClientInfo():isPC() then
    if GetClientInfo():isApple() then
      local PwdLoginLayer = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountLogin")
      PwdLoginLayer:OnLogin()
    else
      ok = true
    end
  else
    ok = true
  end
  if self.define.test then
    ok = true
  end
  self.data.switch = ok
  self:Log("CallJavaSwitch switch", self.data.switch)
end

function LoginManager:CallCheckCode()
  if not GetClientInfo():isPC() then
    self:ReportSignCheckStandData("-", "view")
    self:ReportSignCheckStandData("Back", "view")
    if GetClientInfo():isApple() then
      local PwdLoginLayer = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountLogin")
      PwdLoginLayer:OnLogin()
    else
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("luaShowCaptchaDialog"):setSignature("()V"):build():invokeStatic()
    end
  else
  end
end

function LoginManager:CheckCodeCallback(clickType, ret)
  local PwdLoginLayer = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountLogin")
  if PwdLoginLayer then
    if clickType == 0 then
      PwdLoginLayer:onClickButtonClose()
    elseif clickType == 1 then
    else
      if clickType == 2 and ret == 0 then
        PwdLoginLayer:OnLogin()
      else
      end
    end
  end
  self:ReportSignCheckStandData("CheckSuccess", "click", {standby1 = clickType, standby2 = ret})
end

function LoginManager:CallJavaChannelLogin()
  repeat
    if GetClientInfo():isPC() or GetClientInfo():isApple() then
    else
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getMergeLogin"):setSignature("()V"):build():invokeStatic()
      break -- pseudo-goto
    end
  until true
end

function LoginManager:ReportSignCheckStandData(oID, evCode)
end

function LoginManager:doLogin()
  threadpool:work(function()
    threadpool:wait(0)
    if LoginService:UseLoginV2() then
      LoginService:doGuestLogin()
    else
      self:doOldLogin()
    end
  end)
end

function LoginManager:doOldLogin()
  if self.data.lastAccountRecord then
    LoginManager.reportData.accountType = 1
  else
    LoginManager.reportData.accountType = 2
  end
  DebugGuideLog("doOldLogin")
  standReportEvent("10000", "tech_login_page", "", "login_active", {
    standby1 = {
      login_type = 4,
      ping = AccountManager:getSelfPing()
    }
  })
  TechRecordUtils.RecordReq("10000", ETechRecordType.Reg_Quicker)
  if AccountManager:requestEnterGame2New() then
    isEnterGame = true
    ShowNoTransparentLoadLoop()
    local code, msg, is_sdk_login, error_code = AccountManager:requestEnterGame()
    isEnterGame = false
    if AccountManager.check_written_off and AccountManager:check_written_off() then
      local cur_uin = AccountManager:getUin()
      if is_sdk_login then
        MessageBox(4, GetS(35518, cur_uin), function(btn)
          if btn == "center" then
            GetClientApp():GameExit(false)
          end
        end)
      else
        local isIos = GetClientInfo():isApple()
        MessageBox(isIos and 47 or 46, GetS(35522, cur_uin), function(btn)
          if btn == "left" then
            GetClientApp():GameExit(false)
          elseif btn == "right" or btn == "center" then
            self:DeleteRegTempData(cur_uin)
            if isIos then
              GetClientInfo():saveUserAccountInfo({
                data = {},
                url = LuaInterface:geturl()
              })
            end
            doLogin()
          end
        end)
      end
      return
    end
    if code == ErrorCode.OK then
      local conn = AccountManager.conn
      if TechRecordUtils then
        if conn and conn.isnewuser or msg and msg == "first_login" or nickName and nickName == "" then
          TechRecordUtils.RecordResp("10000", ETechRecordType.Reg_Quicker, error_code)
        else
          TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Quicker, error_code)
        end
      end
      if conn and conn.errorinfo and conn.errorinfo.reg_time then
        DebugGuideLog("[doOldLogin]\233\135\141\231\189\174account\231\154\132\230\179\168\229\134\140\230\151\182\233\151\180=", conn.errorinfo.reg_time)
        ResetAccountRegiterTime(conn.errorinfo.reg_time)
      end
      if LoginForceRealNameIns then
        LoginForceRealNameIns:CheckRealNameSuccess(true)
      end
      CreateRoleByStandData()
      if LoginForceRealNameIns then
        LoginForceRealNameIns:CheckRealNameSuccess(true)
      end
      isInMainGame = true
      if GetClientInfo().getApiId and StatisticsTools.appsFlyer then
        local apiId = GetClientInfo():getApiId()
        if apiId == 345 or apiId == 346 or apiId == 303 or apiId == 307 or apiId == 310 or apiId == 313 or apiId == 336 or apiId == 399 then
          StatisticsTools:appsFlyer("login")
        end
      end
      if not AccountManager:getNoviceGuideState("guideagreement") then
        AccountManager:setNoviceGuideState("guideagreement", true)
      end
      setkv("googlePlayPrivacyConfirm", 1, nil, 1)
      AccountManager:enterGame2New()
      AccountManager:accountDirty()
      UpdateMiniReporUIN()
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      local createtime = GetInst("GuideStatus"):GetAccountCreateTime()
      local now = AccountManager:getSvrTime() or os.time()
      if now - createtime <= 86400 then
        local keyName = "GuideMap_" .. tostring(uin)
        setkv(keyName, 1)
      end
      if AccountGameModeClass and AccountGameModeClass.ResetGameMode then
        AccountGameModeClass:ResetGameMode()
        if AccountGameModeClass.VisitorModeShowAuth then
          AccountGameModeClass:VisitorModeShowAuth()
        end
      elseif GameModeClass and GameModeClass.ResetGameMode then
        GameModeClass:ResetGameMode()
      end
      if msg == "first_login" or nickName == "" then
        DebugGuideLog("\230\184\184\229\174\162\230\179\168\229\134\140\229\136\155\232\167\146 msg=", msg, ",nickName=", nickName, ",createtime=", createtime)
        local time = os.time() - LoginManager.reportData.clickTime
        standReportEvent("10000", "tech_login_page", "", "login_success", {
          standby1 = {
            sec_dur = time,
            login_type = LoginManager.reportData.loginType,
            login_account_type = 2,
            ping = AccountManager:getSelfPing()
          }
        })
        ReportEventToAppsFlyerEx("10000", "tech_login_page", "", "login_success", nil, true)
        if gFunc_reportServerSingleMode then
          gFunc_reportServerSingleMode(false)
        end
        if IsInIosSpecialReview and IsInIosSpecialReview() then
          getglobal("LoginScreenFrame"):Hide()
          CreateRoleForIosReview()
        elseif NewbieGuideManager then
          getglobal("LoginScreenFrame"):Hide()
          NewbieGuideManager:InitFirstNoviceFlag()
          NewbieGuideManager:StartCreateRole()
        elseif not IsStandAloneMode() then
          EnterCreateRoleView(function()
            getglobal("LoginScreenFrame"):Hide()
          end)
        end
        if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
          t_autojump_service.play_together.OnRespPlayTogether("frist_login")
        end
      else
        threadpool:work(function()
          self:OnLoginOldQuickRegAccount(msg)
        end)
      end
    else
      local time = os.time() - LoginManager.reportData.clickTime
      standReportEvent("10000", "tech_login_page", "", "login_failed", {
        standby1 = {
          sec_dur = time,
          login_type = LoginManager.reportData.loginType,
          login_account_type = LoginManager.reportData.accountType,
          fail_msg = code
        }
      })
      if code and code ~= ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
        if CheckHistoryAccountIsOutOfDate(code) then
          ShowReLoginUI(code)
        end
        if code == ErrorCode.FAILED then
          local realNetWorkCode = error_code or 1001
          if realNetWorkCode ~= ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
            if IS_NewWeGame_Client and IS_NewWeGame_Client() then
              return
            end
            EnterStandAloneMode(50282, nil, realNetWorkCode)
          end
          g_ASLog("realNetWorkCode = ", tostring(realNetWorkCode))
          if realNetWorkCode and t_ErrorCodeToString[realNetWorkCode] then
            ShowGameTips(GetS(t_ErrorCodeToString[realNetWorkCode]) .. tostring(realNetWorkCode), 3)
          end
          if TechRecordUtils then
            local conn = AccountManager.conn
            if conn and conn.isnewuser or msg and msg == "first_login" or nickName and nickName == "" then
              TechRecordUtils.RecordResp("10000", ETechRecordType.Reg_Quicker, realNetWorkCode)
            else
              TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Quicker, realNetWorkCode)
            end
          end
        end
      end
      if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
        t_autojump_service.play_together.OnRespPlayTogether("login_fail")
      end
    end
    HideNoTransparentLoadLoop()
  else
    if TechRecordUtils then
      TechRecordUtils.RecordResp("10000", ETechRecordType.Reg_Quicker, ETechRecordCode.Storage_Not_Enough)
    end
    MessageBox(4, DefMgr:getStringDef(158))
    getglobal("MessageBoxFrame"):SetClientString("\229\173\152\229\130\168\231\169\186\233\151\180\228\184\141\229\164\159")
    if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
      t_autojump_service.play_together.OnRespPlayTogether("storage_not_enough")
    end
  end
end

function LoginManager:OnLoginOldQuickRegAccount(msg)
  if not getglobal("LoginScreenFrame"):IsShown() then
    getglobal("LoginScreenFrame"):Show()
  end
  ShowLoadLoopFrame(true, "OnLoginOldQuickRegAccount")
  local uin = AccountManager:getUin()
  local nickName = AccountManager:getNickName()
  ReqMapConfig()
  DebugABTest("\230\184\184\229\174\162\232\180\166\229\143\183\230\137\190\229\155\158\232\180\166\229\143\183\232\176\131\231\148\168ABTest\229\146\140\230\150\176\232\128\129\232\174\190\229\164\135")
  ABTestMgr.LoadABTestAccount(true)
  local time = os.time() - LoginManager.reportData.clickTime
  standReportEvent("10000", "tech_login_page", "", "login_success", {
    standby1 = {
      sec_dur = time,
      login_type = LoginManager.reportData.loginType,
      login_account_type = 1,
      ping = AccountManager:getSelfPing()
    }
  })
  ReportEventToAppsFlyerEx("10000", "tech_login_page", "", "login_success", nil, true)
  if gFunc_reportServerSingleMode then
    gFunc_reportServerSingleMode(false)
  end
  if NewbieGuideManagerExt then
    NewbieGuideManagerExt:InitAbTestFlag()
    NewbieGuideManagerExt:InitPlayerNoviceFlagData()
  end
  BuddyManager:getOfflineChat()
  if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
    if IsInIosSpecialReview and IsInIosSpecialReview() then
      if ShowLobby then
        ShowLobby()
      else
        getglobal("LobbyFrame"):Show()
      end
    else
      if NewbieGuideManager and NewbieGuideManager:IsSwitch() and GetGuideStep then
        local guideStep = GetGuideStep()
        if guideStep == nil then
          enterGuideAgain = true
          NewbieGuideManager:StartGoInGame()
        elseif guideStep == 1 then
          enterGuideAgain = true
          NewbieGuideManager:StartGoInGame()
        elseif guideStep and guideStep == 2 then
          local worldInfo = AccountManager:getMyWorldList():getWorldDesc(0)
          if worldInfo then
            AccountManager:requestEnterWorld(worldInfo.worldid, false)
            ShowLoadingFrame()
            GameUIGuideStep = 1
          end
        else
          if guideStep == 3 then
            GameUIGuideStep = 1
          elseif guideStep == 4 then
            GameUIGuideStep = 2
          elseif guideStep == 5 then
            GameUIGuideStep = 3
          elseif guideStep == 6 then
            GameUIGuideStep = 4
          elseif guideStep == 7 then
            if CloseMiniLobbyGuide then
              CloseMiniLobbyGuide()
            else
              MiniLobbyFrameGuideContentCloseBtn_OnClick()
            end
          end
          if gIsSingleGame then
            if ShowLobby then
              ShowLobby()
            else
              getglobal("LobbyFrame"):Show()
            end
          elseif ShowMiniLobby then
            ShowMiniLobby()
          else
            getglobal("MiniLobbyFrame"):Show()
          end
        end
      elseif gIsSingleGame then
        if ShowLobby then
          ShowLobby()
        else
          getglobal("LobbyFrame"):Show()
        end
      elseif ShowMiniLobby then
        ShowMiniLobby(true)
      else
        getglobal("MiniLobbyFrame"):Show()
      end
      if OnLoginAccountSvrSuccess and type(OnLoginAccountSvrSuccess) == "function" then
        OnLoginAccountSvrSuccess()
      end
    end
    self:HideHomePage()
    threadpool:work(function()
      threadpool:wait(1)
      if getglobal("LoginScreenFrame"):IsShown() then
        getglobal("LoginScreenFrame"):Hide()
      end
    end)
  end
  if FriendServiceRefreshOnLogin then
    FriendServiceRefreshOnLogin()
  end
  if 1 < uin and GetClientInfo():getApiId() == 15 then
    local coinNum = AccountManager:getAccountData():getMiniCoin()
    SdkManager:setSdkRoleInfo(nickName, "createRole", uin, coinNum)
  end
  if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
    HideNoTransparentLoadLoop()
    if AccountManager:isLogin() then
      print("kekeke AutoJoinRoom login roomserver")
      if login2JoinRoom then
        login2JoinRoom()
      else
        t_autojump_service.play_together.LoginRoomServer()
      end
    else
      t_autojump_service.play_together.OnRespPlayTogether("login_fail")
    end
  end
  ShowLoadLoopFrame(false, "OnLoginOldQuickRegAccount")
end

function LoginManager:getAccountAndPwdByAccountInfo(accountInfo)
  local fromType = accountInfo.fromType
  if accountInfo.Passwd then
    accountInfo.loginType = GameEnum.eLoginType.ePassword
  elseif self.data.lastAccountRecord.Uin == accountInfo.Uin then
    accountInfo = self.data.lastAccountRecord
  else
    for index = 1, #self.data.accountHistory do
      if accountInfo.Uin == self.data.accountHistory[index].Uin then
        accountInfo = self.data.accountHistory[index]
        break
      end
    end
  end
  accountInfo.fromType = fromType
  return accountInfo
end

function LoginManager:getAccountAndAnswerByAccountInfo(accountInfo)
  if accountInfo.question and type(accountInfo.question) == "table" and #accountInfo.question >= 2 then
    accountInfo.loginType = GameEnum.eLoginType.eQuestion
  elseif self.data.lastAccountRecord.Uin == accountInfo.Uin then
    accountInfo = self.data.lastAccountRecord
  else
    for index = 1, #self.data.accountHistory do
      if accountInfo.Uin == self.data.accountHistory[index].Uin and self.data.accountHistory[index].question[1] == accountInfo.question[1] and self.data.accountHistory[index].question[2] == accountInfo.question[2] then
        accountInfo = self.data.accountHistory[index]
        break
      end
    end
  end
  return accountInfo
end

function LoginManager:LoadMergeSDKSwitchFromCSV()
  if false == EnableMergeSDK() then
    DebugMergePrint("LoginManager-CSV-EnableMergeSDK==false")
    return
  end
  local curLang = get_game_lang()
  local curApiId = LuaInterface:getApiId()
  DebugMergePrint("LoginManager-CSV-\232\175\187\229\143\150MergeLoginSwitch\233\133\141\231\189\174 ", curApiId, curLang)
  if not MergeLoginSwitchCsv then
    DebugMergePrint("LoginManager--CSV-MergeLoginSwitchCsv is nil")
    return
  end
  local num = MergeLoginSwitchCsv:getNum()
  if not num then
    DebugMergePrint("LoginManager-CSV-num==0")
    return
  end
  self.MergeSDKConfig = nil
  for i = 1, num do
    local c_MergeLoginSwitchDef = MergeLoginSwitchCsv:get(i)
    if c_MergeLoginSwitchDef and curApiId == c_MergeLoginSwitchDef.apiid and c_MergeLoginSwitchDef.Language and c_MergeLoginSwitchDef.Language[curLang] and c_MergeLoginSwitchDef.Language[curLang] == 1 then
      self.MergeSDKConfig = {}
      self.MergeSDKConfig.IsSupport = true
      self.MergeSDKConfig.OutterConfigs = {}
      for idx = 1, 3 do
        table.insert(self.MergeSDKConfig.OutterConfigs, c_MergeLoginSwitchDef.out_[idx - 1] or 0)
      end
      self.MergeSDKConfig.InnerConfigs = {}
      for idx = 1, 3 do
        table.insert(self.MergeSDKConfig.InnerConfigs, c_MergeLoginSwitchDef.in_[idx - 1] or 0)
      end
      break
    end
  end
  if self.MergeSDKConfig then
    DebugMergePrint("LoginManager-CSV-\229\133\165\229\143\163\233\133\141\231\189\174\229\138\160\232\189\189\229\174\140\230\136\144", self.MergeSDKConfig)
  else
    DebugMergePrint("LoginManager-CSV-MergeSDKConfig is nil")
  end
end

function LoginManager:MergeLoginSwitchFromLua(Merge_Switch)
  if false == EnableMergeSDK() then
    DebugMergePrint("LoginManager-EnableMergeSDK==false")
    return
  end
  local curLang = get_game_lang()
  local curApiId = LuaInterface:getApiId()
  DebugMergePrint("LoginManager-\232\175\187\229\143\150MergeLoginSwitch\233\133\141\231\189\174 ", curApiId, curLang)
  local configList = Merge_Switch
  if type(configList) ~= "table" or next(configList) == 0 then
    DebugMergePrint("LoginManager-num==0")
    return
  end
  self.MergeSDKConfig = nil
  local config = configList["APIID_" .. curApiId]
  if not config then
    DebugMergePrint("LoginManager-config==nil curApiId=", curApiId)
    return
  end
  DebugMergePrint("LoginManager-config=", config)
  local outterCfg = config.Outter
  local innerCfg = config.Inner
  local language = config.Language
  if language and type(language) == "table" then
    for i = 1, #language do
      if i == curLang + 1 and language[i] == 1 then
        self.MergeSDKConfig = {}
        self.MergeSDKConfig.IsSupport = true
        self.MergeSDKConfig.OutterConfigs = {}
        if outterCfg and type(outterCfg) == "table" then
          for oi = 1, #outterCfg do
            table.insert(self.MergeSDKConfig.OutterConfigs, outterCfg[oi])
          end
        end
        self.MergeSDKConfig.InnerConfigs = {}
        if innerCfg and type(innerCfg) == "table" then
          for oi = 1, #innerCfg do
            table.insert(self.MergeSDKConfig.InnerConfigs, innerCfg[oi])
          end
        end
        break
      end
    end
  end
  if self.MergeSDKConfig then
    DebugMergePrint("LoginManager-\229\133\165\229\143\163\233\133\141\231\189\174\229\138\160\232\189\189\229\174\140\230\136\144", self.MergeSDKConfig)
  else
    DebugMergePrint("LoginManager-MergeSDKConfig is nil")
  end
end

function LoginManager:GetMergeSDKConfig()
  return self.MergeSDKConfig
end

function LoginManager:IsSupportMergeSDK()
  if not self.MergeSDKConfig then
    DebugMergePrint("LoginManager-IsSupportMergeSDK \233\133\141\231\189\174\230\156\170\229\138\160\232\189\189\230\136\150\230\138\128\230\156\175\229\188\128\229\133\179\230\156\170\230\137\147\229\188\128")
    return false
  end
  if self.MergeSDKConfig.IsSupport then
    return true
  else
    DebugMergePrint("LoginManager-IsSupportMergeSDK \228\184\141\230\148\175\230\140\129\232\129\154\229\144\136SDK")
    return false
  end
end

function LoginManager:GetPwdAccountType(account)
  if self:CheckMinihaoValid(account) then
    return LoginManager.EAccountType.MiniUin
  elseif self:CheckEmailValid(account) then
    return LoginManager.EAccountType.Email
  elseif 0 == self:CheckMergeAccountValid(account) then
    return LoginManager.EAccountType.Merge
  end
  return -1
end

function LoginManager:CheckMergeAccountValid(account)
  if not account or #account < 8 or 16 < #account then
    return -4, 50396, "\230\138\177\230\173\137\239\188\140\229\184\144\229\143\183\228\187\133\230\148\175\230\140\1298~16\228\189\141\229\173\151\231\172\166\239\188\140\232\175\183\233\135\141\230\150\176\232\190\147\229\133\165"
  end
  local hasChar = false
  local hasNumber = false
  for i = 1, #account do
    local charcode = tonumber(string.byte(account, i, i))
    if 48 <= charcode and charcode <= 57 then
      hasNumber = true
    elseif 65 <= charcode and charcode <= 90 then
      hasChar = true
    elseif 97 <= charcode and charcode <= 122 then
      hasChar = true
    end
  end
  if hasChar and hasNumber then
    return 0
  else
    return -4, 50396, "\230\138\177\230\173\137\239\188\140\229\184\144\229\143\183\228\187\133\230\148\175\230\140\1298~16\228\189\141\229\173\151\231\172\166\239\188\140\232\175\183\233\135\141\230\150\176\232\190\147\229\133\165"
  end
end

function LoginManager:CheckPasswordValid(password)
  local havenum = false
  local haveyinwenb = false
  local haveyinwend = false
  local havefuhao = false
  local havecount = 0
  for i = 1, #password do
    local charcode = tonumber(string.byte(password, i, i))
    if 48 <= charcode and charcode <= 57 then
      havenum = true
    elseif 65 <= charcode and charcode <= 90 then
      haveyinwenb = true
    elseif 97 <= charcode and charcode <= 122 then
      haveyinwend = true
    elseif charcode ~= 32 and charcode < 127 then
      havefuhao = true
    else
      havecount = -5
      break
    end
  end
  if havenum then
    havecount = havecount + 1
  end
  if haveyinwenb then
    havecount = havecount + 1
  end
  if haveyinwend then
    havecount = havecount + 1
  end
  if havefuhao then
    havecount = havecount + 1
  end
  if #password <= 0 then
    return -1, 32116
  end
  if havecount < 3 and haveyinwenb and haveyinwend or havecount < 2 then
    return -2, 1000104
  end
  if #password < 8 then
    return -3, 32117
  end
  if 16 < #password then
    return -4, 32117
  end
  if password and 8 <= #password and #password <= 16 and 2 <= havecount then
    if havecount == 2 then
      return 0, 32118
    else
      return 0, 32119
    end
  end
end

function LoginManager:CheckEmailValid(email)
  email = string_trim(email)
  return string.match(email, "[A-Za-z0-9%_%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") == email
end

function LoginManager:CheckMinihaoValid(minihao)
  return string.match(minihao, "[0-9]+") == minihao
end

function LoginManager:LoginResultProcess(loginMode, loginCode, msg, info, extData)
  local processCode = 0
  processCode = self:LoginResultPreProcess(loginMode, loginCode, msg, info, extData)
  if processCode ~= 0 then
    local msg = GetS(35518, AccountManager:getUin())
    self:MarkMergeLoginAction(false, false, msg)
    return false, msg
  end
  self:LoginFinishReport(loginMode, loginCode, msg, info, extData)
  local isSuccess = false
  local return_msg = ""
  if loginCode == ErrorCode.OK then
    isSuccess = true
    self:LoginSuccessProcess(loginMode, loginCode, msg, info, extData)
  else
    isSuccess = false
    return_msg = self:LoginFailProcess(loginMode, loginCode, msg, info, extData)
  end
  self:LoginFinishTips(loginMode, loginCode, msg, info, extData)
  return isSuccess, return_msg
end

function LoginManager:LoginResultPreProcess(loginMode, loginCode, msg, info, extData)
  isEnterGame = false
  if AccountManager.check_written_off and AccountManager:check_written_off() then
    local cur_uin = AccountManager:getUin()
    is_sdk_login = loginMode == g_enumLoginMode.FB_LOGIN or loginMode == g_enumLoginMode.GOOGLE_LOGIN
    if is_sdk_login then
      MessageBox(4, GetS(35518, cur_uin), function(btn)
        if btn == "center" then
          GetClientApp():GameExit(false)
        end
      end)
    else
      local isIos = GetClientInfo():isApple()
      MessageBox(isIos and 47 or 46, GetS(35522, cur_uin), function(btn)
        if btn == "left" then
          GetClientInfo():gameExit(false)
        elseif btn == "right" or btn == "center" then
          self:DeleteRegTempData(cur_uin)
          if isIos then
            GetClientInfo():saveUserAccountInfo({
              data = {},
              url = LuaInterface:geturl()
            })
          end
          local merge_service = self:GetMergeService()
          if merge_service then
            merge_service:StopWaitingMsg()
          end
          if LoginManager:IsSupportMergeSDK() then
            merge_service:MergeQuickRegister()
          end
        end
      end)
    end
    return 1
  end
  return 0
end

function LoginManager:LoginFinishReport(loginMode, loginCode, msg, info, extData)
end

function LoginManager:LoginFinishTips(loginMode, loginCode, msg, info, extData)
  if loginCode then
    if loginCode == ErrorCode.OK then
    else
      if loginMode == g_enumLoginMode.PASSWORD_REGISTERED_LOGIN then
        ShowGameTips(self.data.loginFailMsg.fail, 3)
      elseif loginMode == g_enumLoginMode.FB_LOGIN then
        ShowGameTips(GetS(t_ErrorCodeToString[loginCode]), 3)
      elseif loginMode == g_enumLoginMode.PHONE then
        ShowGameTips(GetS(t_ErrorCodeToString[loginCode]), 3)
      end
      if loginCode ~= ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE and loginMode == g_enumLoginMode.PASSWORD_LOGIN then
        ShowGameTips(GetS(t_ErrorCodeToString[loginCode]), 3)
      end
    end
  elseif type(msg) == "string" then
    if loginMode == g_enumLoginMode.PASSWORD_LOGIN or loginMode == g_enumLoginMode.QUESTION_LOGIN or loginMode == g_enumLoginMode.PHONE then
      ShowGameTips(tostring(msg), 3)
    end
  elseif type(msg) == "table" and type(msg.msg) == "string" and loginMode == g_enumLoginMode.PHONE then
    ShowGameTips(tostring(msg), 3)
  end
end

function LoginManager:LoginSuccessProcess(loginMode, code, msg, info, extData)
  if not AccountManager:getNoviceGuideState("guideagreement") then
    AccountManager:setNoviceGuideState("guideagreement", true)
  end
  if GetClientInfo():getApiId() == 303 then
    setkv("googlePlayPrivacyConfirm", 1, nil, 1)
  end
  local uin = AccountManager:getUin()
  local nickName = AccountManager:getNickName()
  GetClientInfo():setAccount(uin, nickName)
  AccountManager:enterGame2New()
  AccountManager:accountDirty()
  if loginMode == g_enumLoginMode.GUEST_LOGIN then
    self:DoSomethingAfterGuestLoginSuccess(code, msg, is_sdk_login)
  elseif loginMode == g_enumLoginMode.PASSWORD_REGISTERED_LOGIN and LoginForceRealNameIns then
    LoginForceRealNameIns:CheckRealNameSuccess(true)
  end
  local nickName = AccountManager:getNickName()
  local isFirstLogin = msg == "first_login" or nickName == ""
  threadpool:work(function()
    threadpool:wait(1)
    local merge_service = self:GetMergeService()
    if merge_service.StopWaitingMsg then
      merge_service:StopWaitingMsg()
    end
    if merge_service:GetSwitchAccountFlag() then
      AccountManager:trigger("postSetAccount", 0, "")
    end
    merge_service:SetSwitchAccountFlag(false)
  end)
  if isFirstLogin then
    self:MarkMergeLoginAction(true, true)
    self:DoSomeThingAfterLoginSuccess_FirstTime(loginMode, code, msg, info, extData)
    HideMiniLobby()
  else
    self:MarkMergeLoginAction(true, false)
    self:DoSomeThingAfterLoginSuccess_NotFirstTime(loginMode, code, msg, info, extData)
  end
end

function LoginManager:MarkMergeLoginAction(isSuccess, isFirstLogin, faildMsg)
  local merge_service = self:GetMergeService()
  if merge_service and merge_service.MarkMergeAction then
    if isSuccess then
      merge_service:MarkMergeAction({isSuccess = true, isFirstLogin = isFirstLogin})
    else
      merge_service:MarkMergeAction({isSuccess = false, msg = faildMsg})
    end
  end
end

function LoginManager:LoginFailProcess(loginMode, loginCode, msg, info, extData)
  if loginMode == g_enumLoginMode.GUEST_LOGIN then
    self:DoSomethingAfterGuestLoginFail(loginCode, msg, is_sdk_login)
  end
  if loginCode == ErrorCode.ACCOUNT_PASSWD_NOT_OK then
    if (loginMode == g_enumLoginMode.PASSWORD_LOGIN or loginMode == g_enumLoginMode.QUESTION_LOGIN) and ShowSwitchEnvAndMailFrame then
      ShowSwitchEnvAndMailFrame(1)
    end
  elseif loginCode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and (loginMode == g_enumLoginMode.PASSWORD_LOGIN or loginMode == g_enumLoginMode.QUESTION_LOGIN) and ShowSwitchEnvAndMailFrame then
    ShowSwitchEnvAndMailFrame(2)
  end
  local msg = t_ErrorCodeToString[loginCode] or ""
  self:MarkMergeLoginAction(false, false, msg)
  return msg
end

function LoginManager:DoSomethingAfterGuestLoginSuccess(code, msg, is_sdk_login)
  if LoginForceRealNameIns then
    LoginForceRealNameIns:CheckRealNameSuccess(true)
  end
  CreateRoleByStandData()
  if LoginForceRealNameIns then
    LoginForceRealNameIns:CheckRealNameSuccess(true)
  end
  isInMainGame = true
  if GetClientInfo().getApiId and StatisticsTools.appsFlyer then
    local apiId = GetClientInfo():getApiId()
    if apiId == 345 or apiId == 346 or apiId == 303 or apiId == 307 or apiId == 310 or apiId == 313 or apiId == 336 or apiId == 399 then
      StatisticsTools:appsFlyer("login")
    end
  end
  if AccountGameModeClass and AccountGameModeClass.ResetGameMode then
    AccountGameModeClass:ResetGameMode()
    if AccountGameModeClass.VisitorModeShowAuth then
      AccountGameModeClass:VisitorModeShowAuth()
    end
  elseif GameModeClass and GameModeClass.ResetGameMode then
    GameModeClass:ResetGameMode()
  end
end

function LoginManager:DoSomethingAfterGuestLoginFail(code, msg, is_sdk_login)
  if code and code ~= ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
    ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
  end
  if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
    t_autojump_service.play_together.OnRespPlayTogether("login_fail")
  end
end

function LoginManager:DoSomeThingAfterLoginSuccess_FirstTime(loginMode, code, msg, info, extData)
  if IsInIosSpecialReview and IsInIosSpecialReview() then
    getglobal("LoginScreenFrame"):Hide()
    CreateRoleForIosReview()
  elseif NewbieGuideManager then
    getglobal("LoginScreenFrame"):Hide()
    NewbieGuideManager:InitFirstNoviceFlag()
    NewbieGuideManager:StartCreateRole()
  else
    EnterCreateRoleView(function()
      getglobal("LoginScreenFrame"):Hide()
    end)
  end
  if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
    t_autojump_service.play_together.OnRespPlayTogether("frist_login")
  end
end

function LoginManager:DoSomeThingAfterLoginSuccess_NotFirstTime(loginMode, code, msg, info, extData)
  uin = AccountManager:getUin()
  if NewbieGuideManagerExt then
    NewbieGuideManagerExt:InitAbTestFlag()
    NewbieGuideManagerExt:InitPlayerNoviceFlagData()
  end
  if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
    getglobal("LoginScreenFrame"):Hide()
  end
  BuddyManager:getOfflineChat()
  if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
    Login_PreEnterLobby()
  end
  if FriendServiceRefreshOnLogin then
    FriendServiceRefreshOnLogin()
  end
  if uin > 1 and GetClientInfo():getApiId() == 15 then
    local coinNum = AccountManager:getAccountData():getMiniCoin()
    SdkManager:setSdkRoleInfo(nickName, "createRole", uin, coinNum)
  end
  if t_autojump_service and t_autojump_service.play_together.anchorUin > 0 then
    if AccountManager:isLogin() then
      print("kekeke AutoJoinRoom login roomserver")
      if login2JoinRoom then
        login2JoinRoom()
      else
        t_autojump_service.play_together.LoginRoomServer()
      end
    else
      t_autojump_service.play_together.OnRespPlayTogether("login_fail")
    end
  end
end

function Login_PreEnterLobby(callFrom)
  if IsInIosSpecialReview and IsInIosSpecialReview() then
    EnterGameLobby(true)
  else
    if NewbieGuideManager and NewbieGuideManager:IsSwitch() and GetGuideStep then
      local guideStep = GetGuideStep()
      if guideStep == nil then
        enterGuideAgain = true
        NewbieGuideManager:StartGoInGame()
      elseif guideStep == 1 then
        enterGuideAgain = true
        NewbieGuideManager:StartGoInGame()
      elseif guideStep and guideStep == 2 then
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(0)
        if worldInfo then
          AccountManager:requestEnterWorld(worldInfo.worldid, false)
          ShowLoadingFrame()
          GameUIGuideStep = 1
        end
      else
        if guideStep == 3 then
          GameUIGuideStep = 1
        elseif guideStep == 4 then
          GameUIGuideStep = 2
        elseif guideStep == 5 then
          GameUIGuideStep = 3
        elseif guideStep == 6 then
          GameUIGuideStep = 4
        elseif guideStep == 7 then
          if CloseMiniLobbyGuide then
            CloseMiniLobbyGuide()
          else
            MiniLobbyFrameGuideContentCloseBtn_OnClick()
          end
        end
        EnterGameLobby()
      end
    else
      EnterGameLobby()
    end
    if OnLoginAccountSvrSuccess and type(OnLoginAccountSvrSuccess) == "function" then
      g_DelayedTaskMgr:PushTask(OnLoginAccountSvrSuccess, "OnLoginAccountSvrSuccess")
    end
  end
end

function LoginManager:DeleteRegTempData(cur_uin)
  AccountManager:save_to_file("current", {})
  AccountManager:delete_file("current")
  AccountManager:delete_file("tmp1")
  AccountManager:delete_file(string.format("account_%d", cur_uin))
  os.remove(string.format("./data/u%d.acc", cur_uin))
end

function LoginManager:setChannelSDKData(data)
  self.mChannelSDKData = data
end

function DebugHonorPrint(text, ...)
  if GetClientInfo():isPC() then
    print("Honor_Debug " .. text, ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("Honor_Debug " .. text, ...)
  end
end

function LoginManager:requsetUinByHonorCode()
  if not self.mChannelSDKData.code then
    return
  end
  local url = ClientUrl:GetUrlString("HonorChannelLogin") .. "/honor/login"
  url = url .. "?code=" .. ns_http.func.url_encode(self.mChannelSDKData.code)
  url = url .. "&cltversion=" .. LuaInterface:getCltVersion()
  url = url .. "&DeviceID=" .. GetClientInfo():getDeviceID()
  DebugHonorPrint("requsetUinByHonorCode mChannelSDKData =", self.mChannelSDKData)
  ns_http.func.rpc_string(url, function(ret)
    local ok, ret = pcall(JSON.decode, JSON, ret)
    DebugHonorPrint("requsetUinByHonorCode ret =", ret)
    if ret and ret.code == 0 then
      self.mChannelAccountData = {
        Uin = ret.data.authinfo.Uin,
        token = ret.data.authinfo.token,
        sign = ret.data.authinfo.sign
      }
      self.mChannelLoginState = 1
      print("requsetUinByHonorCodeTest mChannelLoginState = 1")
      self:RefreshLoginBtShow()
    end
  end, nil, nil)
end

function LoginManager:deleteHonorChannelAccount()
  InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("ThirdPlatformLogout"):setSignature("()V"):build():invokeStatic()
end

function LoginManager:ChannelAgreementState()
  if GetClientInfo():isAndroid() and GetClientInfo():getApiId() == GameEnum.eGameApiId.eHonor then
    local filePath = "org/appplay/lib/ClientMethodCommonApi"
    local method = "channelAgreementState"
    local code = InvocationBuilder():setClassName(filePath):setMethodName(method):setSignature("()Z"):build():invokeStatic():getBoolean()
    if not code then
      return false
    end
  end
  return true
end

function LoginManager:CountryOutofServicePopWindow()
  MessageBox(4, GetS(t_ErrorCodeToString[ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE]), function(btn)
    if btn == "center" then
      _G.IgnoreEsc = false
      if GameExit then
        return GameExit()
      else
        return GetClientApp():GameExit()
      end
    end
  end)
end

function LoginManager:StandAloneModeAbleErrorCode(resultCode)
  local notAlbeCode = {
    [ErrorCode.ACCOUNT_PASSWD_NOT_OK] = 1,
    [ErrorCode.ACCOUNT_UIN_NOT_EXIST] = 1,
    [ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE] = 1,
    [ErrorCode.PRECHECK_ACCOUNT_IS_WRONGPWD_LOCK] = 1,
    [ErrorCode.QUESTION_NOT_MATCH] = 1,
    [ErrorCode.QUESTION_NOT_SET] = 1,
    [ErrorCode.ACCOUNT_CAN_NOT_GET_UIN] = 1,
    [ErrorCode.ACCOUNT_DB_NOT_FOUND] = 1,
    [ErrorCode.PRECHECK_ACCOUNT_IS_FREEZED] = 1,
    [ErrorCode.REG_IS_FREEZED] = 1,
    [ErrorCode.LOGIN_DEVICE_LIMIT] = 1,
    [ErrorCode.REG_DEVICE_LIMIT] = 1,
    [ErrorCode.LOGIN_IP_LIMIT] = 1,
    [ErrorCode.REG_IP_LIMITT] = 1,
    [ErrorCode.AUTH_TS_TIMEOUT] = 1,
    [ErrorCode.AUTH_TOKEN_UNBIND] = 1,
    [ErrorCode.PASSWD_TOKEN_TS_ERR] = 1,
    [ErrorCode.ACCOUNT_AUTHINFO_NOT_OK] = 1,
    [ErrorCode.PRECHECK_EMAIL_NOT_BOUND] = 1,
    [ErrorCode.DEVICEID_REG_MAX_TODAY] = 1,
    [ErrorCode.DEVICEID_REG_MAX_TOTAL] = 1,
    [ErrorCode.PRECHECK_ACCOUNT_IS_WRITTEN_OFF] = 1,
    [ErrorCode.KICK_OFF] = 1,
    [ErrorCode.PRECHECK_SMS_CLOSE_WINDOWS] = 1
  }
  if notAlbeCode[resultCode] then
    return false
  end
  return true
end

function NeedResizeFontByLanguage()
  local size = origin_size
  local lang = get_game_lang()
  if lang == 1 then
    return true
  end
  return false
end

function ResetAccountRegiterTime(createTime)
  GetInst("GuideStatus"):SetAccountCreateTime(createTime)
  local account = AccountManager.account
  if account and account.Account then
    if account.Account.AccountCreateTime <= 1489409996 then
      account.Account.AccountCreateTime = createTime
    else
      DebugGuideLog("\230\151\160\233\156\128\233\135\141\231\189\174 AccountCreateTime=", account.Account.AccountCreateTime)
    end
  else
    DebugGuideLog("Account is nil")
  end
end

function ClearAllLoginUI()
  for uiName, uiInfo in pairs(LoginUIOpenHistory) do
    if GetInst("MiniUIManager"):GetUI(uiName) then
      print("\229\133\179\233\151\173-", uiNmae)
      GetInst("MiniUIManager"):CloseUI(uiName)
    end
  end
  LoginUIOpenHistory = {}
  if GetInst("MiniUIManager"):GetUI("MiniUIAccountLoginAutoGen") then
    print("\229\133\179\233\151\173-MiniUIAccountLoginAutoGen")
    GetInst("MiniUIManager"):CloseUI("MiniUIAccountLoginAutoGen")
  end
  if GetInst("MiniUIManager"):GetUI("MiniUICreateUnameAutoGen") then
    print("\229\133\179\233\151\173-MiniUICreateUnameAutoGen")
    GetInst("MiniUIManager"):CloseUI("MiniUICreateUnameAutoGen")
  end
  if GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain") then
    print("\229\133\179\233\151\173-MiniUIHomepageMain")
    GetInst("MiniUIManager"):CloseUI("MiniUIHomepageMain")
  end
  if GetInst("MiniUIManager"):GetUI("MiniUIAccountAutoGen") then
    print("\229\133\179\233\151\173-MiniUIAccountAutoGen")
    GetInst("MiniUIManager"):CloseUI("MiniUIAccountAutoGen")
  end
  if GetInst("MiniUIManager"):GetUI("MessageBoxAutoGen") then
    print("\229\133\179\233\151\173-MessageBoxAutoGen")
    GetInst("MiniUIManager"):CloseUI("MessageBoxAutoGen")
  end
end

LoginManager:GetInst()

function LoginManager:StartCfgDownload()
end

function LoginManager:FirstLoginProcess(msg, nickName, uin)
  if LoginForceRealNameIns then
    LoginForceRealNameIns:CheckRealNameSuccess(true)
  end
  if not AccountManager:getNoviceGuideState("guideagreement") then
    AccountManager:setNoviceGuideState("guideagreement", true)
  end
  if msg == "first_login" or nickName == "" then
    local createtime = GetInst("GuideStatus"):GetAccountCreateTime()
    DebugGuideLog("\229\175\134\231\160\129\230\179\168\229\134\140\229\136\155\232\167\146 msg=", msg, ",nickName=", nickName, ",createtime=", createtime, gDebugTraceback())
    getglobal("LoginScreenFrame"):Hide()
    local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
    if IsInIosSpecialReview and IsInIosSpecialReview() then
      if CltVersion and 67328 <= CltVersion then
        NewbieGuideManager:InitAbTestFlag(true, function()
          CreateRoleForIosReview()
        end)
      else
        CreateRoleForIosReview()
      end
    elseif not ClassList.MiniUIGuideMgr and NewbieGuideManagerExt then
      if CltVersion and 67328 <= CltVersion then
        NewbieGuideManagerExt:InitAbTestFlag(true, function()
          NewbieGuideManagerExt:InitFirstNoviceFlag()
          NewbieGuideManagerExt:StartCreateRole()
        end)
      else
        NewbieGuideManagerExt:InitAbTestFlag()
        NewbieGuideManagerExt:InitFirstNoviceFlag()
        NewbieGuideManagerExt:StartCreateRole()
      end
    else
      EnterCreateRoleView(function()
        getglobal("LoginScreenFrame"):Hide()
      end)
    end
    if t_autojump_service and 0 < t_autojump_service.play_together.anchorUin then
      t_autojump_service.play_together.OnRespPlayTogether("frist_login")
    end
  else
    if NewbieGuideManagerExt then
      NewbieGuideManagerExt:InitAbTestFlag()
      NewbieGuideManagerExt:InitPlayerNoviceFlagData()
    end
    if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
      getglobal("LoginScreenFrame"):Hide()
    end
    BuddyManager:getOfflineChat()
    if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
      if IsInIosSpecialReview and IsInIosSpecialReview() then
        ShowLobby()
      else
        if NewbieGuideManagerExt and NewbieGuideManagerExt:IsSwitch() and GetGuideStep then
          local guideStep = GetGuideStep()
          if guideStep == nil then
            enterGuideAgain = true
            NewbieGuideManagerExt:StartGoInGame()
          elseif guideStep == 1 then
            enterGuideAgain = true
            NewbieGuideManagerExt:StartGoInGame()
          elseif guideStep and guideStep == 2 then
            local worldInfo = AccountManager:getMyWorldList():getWorldDesc(0)
            if worldInfo then
              AccountManager:requestEnterWorld(worldInfo.worldid, false)
              ShowLoadingFrame()
              GameUIGuideStep = 1
            end
          else
            if guideStep == 3 then
              GameUIGuideStep = 1
            elseif guideStep == 4 then
              GameUIGuideStep = 2
            elseif guideStep == 5 then
              GameUIGuideStep = 3
            elseif guideStep == 6 then
              GameUIGuideStep = 4
            elseif guideStep == 7 then
              CloseMiniLobbyGuide()
            end
            if gIsSingleGame then
              ShowLobby()
            else
              ShowMiniLobby()
            end
          end
        elseif gIsSingleGame then
          ShowLobby()
        else
          ShowMiniLobby(true)
          LoginManager:HideHomePage()
        end
        if OnLoginAccountSvrSuccess and type(OnLoginAccountSvrSuccess) == "function" then
          OnLoginAccountSvrSuccess()
        end
      end
    end
    if 1 < uin and GetClientInfo():GetAppId() == 15 then
      local coinNum = AccountManager:getAccountData():getMiniCoin()
      SdkManager:setSdkRoleInfo(nickName, "createRole", uin, coinNum)
    end
    if t_autojump_service and 0 < t_autojump_service.play_together.anchorUin then
      HideNoTransparentLoadLoop()
      if AccountManager:isLogin() then
        print("kekeke AutoJoinRoom login roomserver")
        if login2JoinRoom then
          login2JoinRoom()
        else
          t_autojump_service.play_together.LoginRoomServer()
        end
      else
        t_autojump_service.play_together.OnRespPlayTogether("login_fail")
      end
    end
  end
  if not GetInst("MainV2Config"):isUseMainV2() and FriendServiceRefreshOnLogin then
    g_DelayedTaskMgr:PushTask(FriendServiceRefreshOnLogin, "FriendServiceRefreshOnLogin", g_DelayedTaskMgr.lowTaskPriority)
  end
  ClearAllDlgAndReturnEvent()
  if NewAccountHelper then
    NewAccountHelper:ClearDlgOrder()
  end
end

function LoginManager:NotifyUploadGameLog(datas)
  self:GetUploadMgr():ProtectExcute(function()
    local log_file_name = "GameApp.log"
    local params = {
      file_format = "GameApp_%s_%s.log",
      file_suffix = ".log",
      file_real_path = self:GetUploadMgr():GetWritableRootPath(),
      file_src_path = log_file_name
    }
    if self:GetUploadMgr():IsPC() then
      params.file_real_path = self:GetUploadMgr():GetRunPath() .. "/"
    elseif self:GetUploadMgr():IsAndroid() then
      params.file_real_path = self:GetUploadMgr():GetRootByDirType("STORAGE_B")
      params.file_src_path = "../" .. log_file_name
    end
    self:GetUploadMgr():Log("NotifyUploadGameLog", params)
    self:GetUploadMgr():StartUploadFile(datas, params)
  end)
end

function LoginManager:ContinueUpLoadGameLog()
  threadpool:delay(0.1, function()
    self:GetUploadMgr():ProtectExcute(function()
      self:GetUploadMgr():StartUploadTask()
    end)
  end)
end

function LoginManager:GetUploadMgr()
  return GetInst("LoginUploadMgr")
end
