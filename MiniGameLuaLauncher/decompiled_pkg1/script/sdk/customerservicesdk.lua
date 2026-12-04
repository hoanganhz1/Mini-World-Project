local CustomerServiceSDK = Class("CustomerServiceSDK")

function CustomerServiceSDK:GetInst()
  if not _G.CustomerServiceSDK then
    _G.CustomerServiceSDK = ClassList.CustomerServiceSDK.instance()
  end
  return _G.CustomerServiceSDK
end

function CustomerServiceSDK:getUserInfo()
  local uin = AccountManager:getUin()
  print("we have uin is ", uin)
  if uin == nil or uin == "" or tonumber(uin) <= 0 then
    return self:getUserInfoBeforeLogin()
  else
    if IS_NewWeGame_Client and IS_NewWeGame_Client() and not SdkManager.account then
      return self:getUserInfoBeforeLogin()
    end
    return self:getUserInfoAfterLogin()
  end
end

function CustomerServiceSDK:getUserInfoBeforeLogin()
  local loginBeforeData = {
    DeviceLang = get_game_lang_str(GetClientInfo():getMobileLang()),
    GameVersion = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil",
    GameNumVersion = GetClientInfo():GetClientVersion() or 0,
    SandboxVersion = "SandboxVersion_temp",
    EngineVersion = GetClientInfo():getApiId(),
    showConversationType = _G.g_OverseaCusEnum.AiHelpSdkShowConversation.FAQ,
    hasLogin = false
  }
  return loginBeforeData
end

function CustomerServiceSDK:getUserInfoAfterLogin()
  local usertags = {}
  usertags.FBLinked = AccountManager:hasBindedFacebook() == 1
  usertags.EmailLinked = AccountManager:hasBindedEmail() == 1
  usertags.PhoneLinked = AccountManager:hasBindedPhone() == 1
  usertags.UserType = tonumber(self:getRechargeCount()) or 0
  usertags.Sociallinked = false
  local customData = {}
  customData.AllRecharge = tonumber(self:getRechargeCount()) or 0
  customData.MiniBean = AccountManager:getAccountData():getMiniBean()
  customData.MiniGold = AccountManager:getAccountData():getMiniCoin()
  customData.RegTime = self:getRegisterTime()
  customData.DeviceLang = get_game_lang_str(GetClientInfo():getMobileLang())
  customData.GameVersion = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  customData.GameNumVersion = GetClientInfo():GetClientVersion() or 0
  customData.SandboxVersion = "SandboxVersion_temp"
  customData.EngineVersion = GetClientInfo():getApiId()
  local loginAfterData = {}
  loginAfterData.userName = AccountManager:getNickName()
  loginAfterData.userid = tonumber(AccountManager:getUin()) or 0
  loginAfterData.serverid = AccountManager:get_country_code()
  loginAfterData.usertags = usertags
  loginAfterData.customData = customData
  loginAfterData.hasLogin = true
  loginAfterData.lang = get_game_lang()
  loginAfterData.showConversationType = _G.g_OverseaCusEnum.AiHelpSdkShowConversation.FAQ
  return loginAfterData
end

function CustomerServiceSDK:getRechargeCount()
  local displace = policyAgeControlConfig and policyAgeControlConfig.policyAgeControlurl and policyAgeControlConfig.policyAgeControlurl.displace or 10
  local account = SdkManager.account
  local money = account:recharge_minimoney_total() / displace
  return money
end

function CustomerServiceSDK:getRegisterTime()
  local registTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  return os.date("%Y-%m-%d %H:%M:%S", registTime)
end

function CustomerServiceSDK:SetSDKData()
  if SdkManager then
    local userInfo = table2json(self:getUserInfo())
    print("CustomerServiceSDK we well get UserInfo is", userInfo)
    if SdkManager.SetLuaCommmonData then
      SdkManager:SetLuaCommmonData(JsBridgeLuaSaveType.CustomerServiceData, userInfo)
    end
    if SdkManager.UpdateSdkUserInfo then
      SdkManager:UpdateSdkUserInfo()
    end
  end
end

function CustomerServiceSDK:FeedBackBtn_Click()
  getglobal("SetMenuFrame"):Hide()
  self:InvokeSDKFunc()
end

function CustomerServiceSDK:GetABTestResult(useCallBack, failCallBack)
  local function ReqFeedBack()
    if ABTestMgr.IsABHitExpAccount("work_home_sdk_data") then
      useCallBack()
    else
      failCallBack()
    end
  end
  
  ReqFeedBack()
end

function CustomerServiceSDK:InvokeSDKFunc()
  print("CustomerServiceSDK:InvokeSDKFunc()")
  if GetClientInfo():isPC() then
    local pcUrl = self:GetPCUrl()
    open_http_link(pcUrl)
  end
  local showType = _G.g_OverseaCusEnum.AiHelpSdkShowConversation.FAQ
  local level = 51
  if SdkManager and SdkManager.ShowConversationNative then
    SdkManager:ShowConversationNative(level, showType)
  end
end

function CustomerServiceSDK:GetPCUrl()
  local url = ClientUrl:GetUrlString("CustomerService")
  print("get url is ", url)
  local userInfo = table2json(self:getUserInfo())
  print("parse userInfo is ", userInfo)
  url = url .. "?param=" .. url_encode(userInfo)
  return url
end

CustomerServiceSDK = CustomerServiceSDK:GetInst()
