HasNotCurrentAndHasHistory = false
BindingOrUnbound = 0
PCBindedResult = {platform = "", bindingOrUnBind = false}

function IsEnableNewAccountSystem()
  return true
end

function LoginMainUIInit()
  GetInst("AccountSysConfig"):Init()
end

function NewLoginSystem_FreshBindQQAndWeChatUI(bindType, result, platform)
  if result == 0 and GetInst("UIManager"):GetCtrl("AccountBind") then
    PCBindedResult.platform = platform
    PCBindedResult.bindingOrUnBind = bindType == 1
    GetInst("UIManager"):GetCtrl("AccountBind"):PCUpdateUI(bindType, platform)
  end
end

function NewLoginSystem_PCWebWeChatAndQQCallBack(platform, bindType, result, authCode)
  local LoginQQWeChatUserData = GetInst("QQWeChatLoginManager"):GetLoginQQWeChatSdkUserData()
  if LoginQQWeChatUserData.from == "Bind" or LoginQQWeChatUserData.from == "UnBind" then
    NewLoginSystem_FreshBindQQAndWeChatUI(bindType, result, platform)
  elseif LoginQQWeChatUserData.from == "BindUinAndLoginInGame" then
    if result == 0 then
      local info = {}
      if platform == "qq" then
        info.appid = "101901986"
      elseif platform == "wechat" then
        info.appid = "wx0344e7ba7bfcacaf"
      end
      info.code = authCode
      info.apiid = GetClientInfo():GetAppId()
      if LoginQQWeChatUserData.inner_from and LoginQQWeChatUserData.inner_from == 1 then
        local LoginData = GetInst("QQWeChatLoginManager"):GetBindUinAndLoginData()
        if not LoginData or not next(LoginData) then
          print("========PC BindUinAndLoginInGame OCCURS ERROR!!!===========")
          return
        end
        info.uin = tonumber(LoginData.Uin or 0)
        if LoginData.Type == "number" then
          info.passwd = LoginData.PassWord
        else
          info.key = LoginData.Question
          info.value = LoginData.PassWord
        end
        GetInst("QQWeChatLoginManager"):BindAndLogin(info, function()
          NewLoginSystem_FreshBindQQAndWeChatUI(bindType, result, platform)
        end)
      else
        GetInst("QQWeChatLoginManager"):RegisterAccountAndBindLogin(info, function()
          NewLoginSystem_FreshBindQQAndWeChatUI(bindType, result, platform)
        end)
      end
    end
  elseif LoginQQWeChatUserData.from == "BindUinAndLoginOutGame" and result == 0 then
    local info = {}
    if platform == "qq" then
      info.appid = "101901986"
    elseif platform == "wechat" then
      info.appid = "wx0344e7ba7bfcacaf"
    end
    info.code = authCode
    info.apiid = GetClientInfo():GetAppId()
    NewLoginSystem_FreshBindQQAndWeChatUI(bindType, result, platform)
    if LoginQQWeChatUserData.inner_from and LoginQQWeChatUserData.inner_from == 1 then
      local LoginData = GetInst("QQWeChatLoginManager"):GetBindUinAndLoginData()
      if not LoginData or not next(LoginData) then
        print("========PC BindUinAndLoginOutGame OCCURS ERROR!!!===========")
        return
      end
      info.uin = tonumber(LoginData.Uin or 0)
      if LoginData.Type == "number" then
        info.passwd = LoginData.PassWord
      else
        info.key = LoginData.Question
        info.value = LoginData.PassWord
      end
      GetInst("QQWeChatLoginManager"):BindAndLogin(info)
    else
      GetInst("QQWeChatLoginManager"):RegisterAccountAndBindLogin(info)
    end
  end
  GetInst("QQWeChatLoginManager"):ResetLoginQQWeChatSdkUserData()
end

function NewLoginSystem_MobileBindQQWeChatFreshUI(platform, bindType)
  if platform == 1 and isIOSShouQ() then
    local bindQQBtn = getglobal("MiniLobbyFrameTopBindQQBtn")
    if bindType then
      getShouQNickName()
      bindQQBtn:Hide()
    else
      bindQQBtn:Show()
      setIsShouQLogin(false)
    end
  end
  if GetInst("UIManager"):GetCtrl("AccountBind") then
    GetInst("UIManager"):GetCtrl("AccountBind"):MobileUpdateUI(platform, bindType)
  end
end

function NewLoginSystem_SDKLoginCallBack(type, appId, authCode, result)
  print("=====type,appId,authCode,result======", type, appId, authCode, result)
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  GetInst("QQWeChatLoginManager"):OrganizeLoginSdkUserData(type)
  if type == 3 then
    GetInst("QQWeChatLoginManager"):OrganizeInfoData_kuaishou({authCode = authCode})
    local kuaiShouOpenData = GetInst("QQWeChatLoginManager"):GetKuaishouOpenData()
    if kuaiShouOpenData and kuaiShouOpenData.game_name == "\230\184\184\229\174\162" then
      return
    end
  end
  local LoginQQWeChatUserData = GetInst("QQWeChatLoginManager"):GetLoginQQWeChatSdkUserData()
  if LoginQQWeChatUserData.from == "Login" then
    local function LoginFailedCallBack()
      local appid = ""
      
      if type == 1 then
        appid = "qq"
      elseif type == 2 then
        appid = "wechat"
      elseif type == 3 then
        if not check_apiid_ver_conditions(ns_version.kuaishou_bind) or ns_version.kuaishou_bind.Loginshow ~= 1 then
          return
        end
        if GetClientInfo():GetAppId() == 37 then
          return
        end
        appid = "kuaishou"
      end
      if LoginQQWeChatUserData.isInGame ~= 0 then
        GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData(appid, "BindUinAndLoginInGame", LoginQQWeChatUserData.isInGame)
      else
        GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData(appid, "BindUinAndLoginOutGame", LoginQQWeChatUserData.isInGame)
      end
      GetInst("BrowserReferenceHandle"):SetQQWeChatLoginCode(appid)
      GetInst("UIManager"):Open("QQWechatLoginEntry")
    end
    
    if result == 0 then
      if type == 1 then
        GetInst("QQWeChatLoginManager"):QQWeChatLogin(appId, "", "", authCode, LoginFailedCallBack, type)
      elseif type == 2 then
        GetInst("QQWeChatLoginManager"):QQWeChatLogin(appId, authCode, "", "", LoginFailedCallBack, type)
      elseif type == 3 then
        GetInst("QQWeChatLoginManager"):KuaiShouLogin(appId, authCode, LoginFailedCallBack)
      end
    end
    return
  elseif LoginQQWeChatUserData.from == "Bind" or LoginQQWeChatUserData.from == "UnBind" then
    threadpool:wait(0)
    threadpool:work(function()
      local info = {}
      info.appid = appId
      if type == 1 then
        info.access_token = authCode
      elseif type == 2 then
        info.code = authCode
      end
      info.source = bind_source
      if BindingOrUnbound == 1 then
        if result == 0 then
          if AccountManager.bind_unionid then
            ShowLoadLoopFrame(true, "file:AccountSysInterface -- func:NewLoginSystem_SDKLoginCallBack 1")
            local ret = AccountManager:bind_unionid(info)
            if ret and ret.code == "OK" then
              ShowLoadLoopFrame(false)
              NewLoginSystem_MobileBindQQWeChatFreshUI(type, true)
              if ret.msg and ret.msg ~= "" then
                ShowGameTipsWithoutFilter(ret.msg)
              end
            else
              ShowLoadLoopFrame(false)
              if ret and ret.msg and ret.msg ~= "" then
                ShowGameTipsWithoutFilter(ret.msg)
              else
                ShowGameTipsWithoutFilter(GetS(3436))
              end
            end
          end
        else
          ShowGameTipsWithoutFilter(GetS(3436))
        end
      elseif BindingOrUnbound == 2 then
        if result == 0 then
          if AccountManager.unbind_unionid then
            ShowLoadLoopFrame(true, "file:AccountSysInterface -- func:NewLoginSystem_SDKLoginCallBack 2")
            local ret = AccountManager:unbind_unionid(info)
            if ret and ret.code == "OK" then
              ShowLoadLoopFrame(false)
              NewLoginSystem_MobileBindQQWeChatFreshUI(type, false)
              if ret.msg and ret.msg ~= "" then
                ShowGameTipsWithoutFilter(ret.msg)
              end
            else
              ShowLoadLoopFrame(false)
              if ret and ret.msg and ret.msg ~= "" then
                ShowGameTipsWithoutFilter(ret.msg)
              else
                ShowGameTipsWithoutFilter(GetS(22043))
              end
            end
          end
        else
          ShowGameTipsWithoutFilter(GetS(3436))
        end
      end
    end)
  elseif LoginQQWeChatUserData.from == "BindUinAndLoginInGame" then
    if result == 0 then
      local info = {}
      info.appid = appId
      if type == 1 then
        info.access_token = authCode
      elseif type == 2 then
        info.code = authCode
      else
        info.authCode = authCode
      end
      info.apiid = GetClientInfo():GetAppId()
      info.source = bind_source
      if LoginQQWeChatUserData.inner_from and LoginQQWeChatUserData.inner_from == 1 then
        local LoginData = GetInst("QQWeChatLoginManager"):GetBindUinAndLoginData()
        if not LoginData or not next(LoginData) then
          print("========PC BindUinAndLoginInGame OCCURS ERROR!!!===========")
          return
        end
        info.uin = tonumber(LoginData.Uin or 0)
        if LoginData.Type == "number" then
          info.passwd = LoginData.PassWord
        else
          info.key = LoginData.Question
          info.value = LoginData.PassWord
        end
        if type == 3 then
          GetInst("QQWeChatLoginManager"):BindAndLogin_kuaishou(info)
        else
          GetInst("QQWeChatLoginManager"):BindAndLogin(info, function()
            NewLoginSystem_MobileBindQQWeChatFreshUI(type, true)
          end)
        end
      elseif LoginQQWeChatUserData.inner_from and LoginQQWeChatUserData.inner_from == 2 then
        if type == 3 then
          GetInst("QQWeChatLoginManager"):RegisterAccountAndBindLogin_kuaishou(info)
        else
          GetInst("QQWeChatLoginManager"):RegisterAccountAndBindLogin(info, function()
            NewLoginSystem_MobileBindQQWeChatFreshUI(type, true)
          end)
        end
      end
    else
      ShowGameTipsWithoutFilter(GetS(3436))
      print("=======LoginQQWeChatUserData.from == BindUinAndLoginInGame 222222")
    end
  elseif LoginQQWeChatUserData.from == "BindUinAndLoginOutGame" then
    if result == 0 then
      local info = {}
      info.appid = appId
      if type == 1 then
        info.access_token = authCode
      elseif type == 2 then
        info.code = authCode
      else
        info.authCode = authCode
      end
      info.apiid = GetClientInfo():GetAppId()
      info.source = bind_source
      if LoginQQWeChatUserData.inner_from and LoginQQWeChatUserData.inner_from == 1 then
        local LoginData = GetInst("QQWeChatLoginManager"):GetBindUinAndLoginData()
        if not LoginData or not next(LoginData) then
          print("========Mobile BindUinAndLoginOutGame OCCURS ERROR!!!===========")
          return
        end
        info.uin = tonumber(LoginData.Uin or 0)
        if LoginData.Type == "number" then
          info.passwd = LoginData.PassWord
        else
          info.key = LoginData.Question
          info.value = LoginData.PassWord
        end
        if type == 3 then
          GetInst("QQWeChatLoginManager"):BindAndLogin_kuaishou(info)
        else
          GetInst("QQWeChatLoginManager"):BindAndLogin(info)
        end
      elseif LoginQQWeChatUserData.inner_from and LoginQQWeChatUserData.inner_from == 2 then
        if type == 3 then
          GetInst("QQWeChatLoginManager"):RegisterAccountAndBindLogin_kuaishou(info)
        else
          GetInst("QQWeChatLoginManager"):RegisterAccountAndBindLogin(info)
        end
      end
    else
      ShowGameTipsWithoutFilter(GetS(3436))
    end
  end
  GetInst("QQWeChatLoginManager"):ResetLoginQQWeChatSdkUserData()
end

function GetQQAndWeChatBindState()
  local hasBindedQQ, hasBindedWeChat
  if AccountManager.isbindopenid then
    hasBindedQQ = AccountManager:isbindopenid("qq")
    hasBindedWeChat = AccountManager:isbindopenid("wechat")
    if GetClientInfo():isPC() then
      if PCBindedResult.platform == "qq" then
        hasBindedQQ = PCBindedResult.bindingOrUnBind
      elseif PCBindedResult.platform == "wechat" then
        hasBindedWeChat = PCBindedResult.bindingOrUnBind
      end
    end
  elseif GetClientInfo():isPC() then
    if PCBindedResult.platform == "qq" then
      hasBindedQQ = PCBindedResult.bindingOrUnBind
    elseif PCBindedResult.platform == "wechat" then
      hasBindedWeChat = PCBindedResult.bindingOrUnBind
    end
  end
  return hasBindedQQ, hasBindedWeChat
end

function NewLoginSystem_SetLoginSafetyCheckSwitchState()
  local time = os.time()
  if time - AccountSafetyUIManage.SwitchLastClickTime > AccountSafetyUIManage.SwitchClickInterval then
    AccountSafetyUIManage.SwitchLastClickTime = time
  else
    ShowGameTipsWithoutFilter(GetS(31028))
    return false
  end
  if not AccountManager:isBindAccount() then
    ShowGameTips(GetS(100202))
    return false
  end
  if AccountManager:hasBindedPhone() == 0 and AccountManager:hasBindedEmail() == 0 and AccountManager:hasBindedFacebook() == 0 then
    ShowGameTips(GetS(100203))
    return false
  end
  OpenLoginSafetyPanel("Safety")
end

ReturnEventNotHandle = 0
ReturnEventList = {}
ReturnEventName = {
  AccountManage = "AccountManage",
  AccountBind = "AccountBind",
  CommonAccount = "CommonAccount",
  LoginSafety = "LoginSafety",
  LoginOut = "LoginOut",
  SwitchAccount = "SwitchAccountUI",
  LoginUI = "LoginUI",
  PhoneBind = "PhoneBind",
  BindConfirm = "BindConfirm"
}

function PushReturnEvent(panelName, param)
  table.insert(ReturnEventList, 1, {panelName = panelName, param = param})
end

function ClearReturnEvent()
  ReturnEventList = {}
end

function ClearAllDlgAndReturnEvent()
  for k, v in pairs(ReturnEventList) do
    if v.panelName then
      if IsUIFrameShown(v.panelName) then
        GetInst("UIManager"):Close(v.panelName)
      end
      if v.param and v.param.uiName and IsUIFrameShown(v.param.uiName) then
        GetInst("UIManager"):Close(v.param.uiName)
      end
    end
  end
  if IsUIFrameShown("LoginUI") then
    GetInst("UIManager"):Close("LoginUI")
  end
  if IsUIFrameShown("SwitchAccountUI") then
    GetInst("UIManager"):Close("SwitchAccountUI")
  end
  ReturnEventList = {}
end

function PopEventHandle()
  if ReturnEventList[1] then
    local event = ReturnEventList[1]
    table.remove(ReturnEventList, 1)
    ShowEventHandlePanel(event)
  end
end

function ShowEventHandlePanel(event)
  if not event or not next(event) then
    return
  end
  local panelName = event.panelName
  local param = event.param or {}
  print("ShowEventHandlePanel panelName", panelName)
  print("ShowEventHandlePanel param", param)
  if panelName == ReturnEventName.AccountManage then
    OpenAccountManagePanel(param.showType)
  elseif panelName == ReturnEventName.AccountBind then
    GetInst("UIManager"):Open("AccountBind")
  elseif panelName == ReturnEventName.CommonAccount then
    OpenCommonAccountPanel(param.showType)
  elseif panelName == ReturnEventName.LoginSafety then
    OpenLoginSafetyPanel(param.safetyType)
  elseif panelName == ReturnEventName.SwitchAccount then
    GetInst("UIManager"):Open(ReturnEventName.SwitchAccount)
  elseif panelName == ReturnEventName.LoginUI then
    GetInst("UIManager"):Open(ReturnEventName.LoginUI)
  elseif panelName == ReturnEventName.PhoneBind then
    OpenPhoneBindPanel(param.showType, param.bindType, {keep = true})
  elseif panelName == ReturnEventName.BindConfirm then
    OpenBindConfirmPanel(param)
  end
end

function PopEventHandleToEventName(fallbackStep)
  if not fallbackStep or fallbackStep <= 0 then
    return
  end
  print("PopEventHandleToEventName fallbackStep", fallbackStep)
  print("PopEventHandleToEventName ReturnEventList", ReturnEventList)
  local ReturnEventListTemp = {}
  if fallbackStep <= #ReturnEventList then
    for k, v in pairs(ReturnEventList) do
      if k == fallbackStep then
        ReturnEventListTemp = {}
      end
      ReturnEventListTemp[#ReturnEventListTemp + 1] = v
    end
  end
  print("PopEventHandleToEventName ReturnEventListTemp", ReturnEventListTemp)
  ReturnEventList = ReturnEventListTemp
  PopEventHandle()
end

function OpenLoginSafetyPanel(safetyType)
  if LoginManager:IsSupportMergeSDK() then
    local ath_type = -1
    if safetyType == "Safety" then
      ath_type = 4
    elseif safetyType == "LoginSafety" then
      ath_type = 3
    end
    if 0 < ath_type then
      local param = {}
      param.keep = true
      param.safe_email_ath_type = ath_type
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_login"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_accountmgr"
      })
      GetInst("MergeAccountMgr"):OpenMergeAccountUI(EMergeAccountUIType.MergeEmailAthOfPwd, param)
      return
    end
  end
  GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {ShowType = "verify", AthType = ath_type})
end

function OpenPhoneValidatePanel(showType, validateType)
  GetInst("UIManager"):Open("PhoneValidate")
  GetInst("UIManager"):GetCtrl("PhoneValidate"):ShowUI(showType, validateType)
end

function OpenPhoneBindPanel(showType, bindType, params, callback)
  GetInst("UIManager"):Open("PhoneBind", params)
  GetInst("UIManager"):GetCtrl("PhoneBind"):ShowUI(showType, bindType, callback)
end

function OpenNewAlertPhoneBindPanel(showType, bindType, srcType, paras, callback)
  showType = showType or "Phone"
  bindType = bindType or "Bind"
  if GetInst("AccountSysConfig"):GetChangeBindSwitchStatus() then
    srcType = srcType or 2
    paras = paras or {fallbackStep = 2}
    OpenBindConfirmPanel({
      ShowType = showType,
      SrcType = srcType,
      SureCallback = function(phoneEmail)
        PushReturnEvent(ReturnEventName.BindConfirm, {
          ShowType = showType,
          SrcType = srcType,
          keep = true
        })
        paras.PhoneEmail = phoneEmail
        paras.End = true
        OpenPhoneBindPanel(showType, bindType, paras, callback)
      end,
      cbFunc = callback
    })
  else
    OpenPhoneBindPanel(showType, bindType, nil, callback)
  end
end

function OpenAccountManagePanel(showType)
  if showType == "MinilobbyAccountManage" and LoginManager:IsSupportMergeSDK() then
    GetInst("MergeAccountMgr"):OpenAccountMain()
    return
  end
  if LoginService:UseLoginV2() then
    if isUseOldSkin then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/login"
      })
      GetInst("MiniUIManager"):OpenUI("AccountManage", "miniui/miniworld/AccountManage", "MiniUIAccountManageAutoGen", {
        ShowType = "MinilobbyAccountManage"
      })
    else
      local param = {
        ShowType = "MinilobbyAccountManage"
      }
      GetInst("MiniUIManager"):OpenUI("main_account_management", "miniui/miniworld/AccountMgr_new", "MiniUIAccountAutoGen", param)
    end
  else
    GetInst("UIManager"):Open("AccountManage")
    GetInst("UIManager"):GetCtrl("AccountManage"):ShowUI(showType)
  end
end

function OpenCommonAccountPanel(showType)
  GetInst("UIManager"):Open("CommonAccountPlane")
  GetInst("UIManager"):GetCtrl("CommonAccountPlane"):ShowUI(showType)
end

function OpenActivateAccountPanel(showType, code, uin, callback)
  if LoginService and LoginService:UseLoginV2() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/AccountManage"
    })
    GetInst("MiniUIManager"):OpenUI("SetPassword", "miniui/miniworld/SetPassword", "MiniUISetPasswordAutoGen", {
      ShowType = showType,
      code = code,
      uin = uin,
      cbfunc = callback
    })
  else
    print("OpenActivateAccountPanel showType", showType)
    GetInst("UIManager"):Open("ActivateAccount")
    GetInst("UIManager"):GetCtrl("ActivateAccount"):ShowUI(showType, code, uin)
  end
end

function OpenBindConfirmPanel(params)
  GetInst("UIManager"):Open("BindConfirm", params)
end

function GetQuestionIDList()
  if get_game_env() == 10 then
    return {
      9028,
      9029,
      9030,
      9031,
      9032,
      9033
    }
  end
  return {
    9018,
    9019,
    9020,
    9021,
    9022,
    9023
  }
end

function NewLoginSystem_QuestionID_switch(question)
  local switch = {}
  local questionID = 0
  local env_ = get_game_env()
  if env_ == 10 then
    switch = {
      [GetS(9028)] = function()
        questionID = 9028
      end,
      [GetS(9029)] = function()
        questionID = 9029
      end,
      [GetS(9030)] = function()
        questionID = 9030
      end,
      [GetS(9031)] = function()
        questionID = 9031
      end,
      [GetS(9032)] = function()
        questionID = 9032
      end,
      [GetS(9033)] = function()
        questionID = 9033
      end
    }
  else
    switch = {
      [GetS(9018)] = function()
        questionID = 9018
      end,
      [GetS(9019)] = function()
        questionID = 9019
      end,
      [GetS(9020)] = function()
        questionID = 9020
      end,
      [GetS(9021)] = function()
        questionID = 9021
      end,
      [GetS(9022)] = function()
        questionID = 9022
      end,
      [GetS(9023)] = function()
        questionID = 9023
      end
    }
  end
  local question_switch = switch[question]
  if question_switch then
    question_switch()
  end
  return questionID
end

function NewLoginSystem_CheckMinihaoValid(minihao)
  local tmpUin = string.match(minihao, "[0-9]+")
  return tmpUin == minihao
end

function NewLoginSystem_CheckEmailValid(email)
  return string.match(email, "[A-Za-z0-9%_%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") == email
end

function NewLoginSystem_CheckUserNameValid(uname)
  local code = ErrorCode.OK
  local ret = true
  if #uname < 6 or 16 < #uname then
    code = ErrorCode.REG_UNAME_LENGTH
    ret = false
  elseif string.match(uname, "^%a[%w_]*$") ~= uname then
    code = ErrorCode.REG_UNAME_INVALID
    ret = false
  end
  return ret, GetS(t_ErrorCodeToString[code]), code
end

local facebookAccountInfo = {
  faceBook_LoginType = 1,
  is_facebook_login = false,
  facebook_id = nil,
  facebook_token = nil,
  facebook_nickname = nil
}

function NewLoginSystem_ConstructorFacebookAccountInfo(loginType)
  facebookAccountInfo.faceBook_LoginType = loginType
end

function NewLoginSystem_DestructFacebookAccountInfo()
  facebookAccountInfo.faceBook_LoginType = -1
end

function NewLoginSystem_LoginImpl()
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  if GetInst("UIManager"):GetCtrl("LoginUI") then
    GetInst("UIManager"):GetCtrl("LoginUI"):LoginEnsuredImpl()
  end
end

function NewLoginSystem_RequestLoginAccount(mini, password, code, fromType)
  Log("NewLoginSystem_RequestLoginAccount:")
  if NewLoginSystem_CheckMinihaoValid(mini) then
    mini = getLongUin(mini)
  end
  local isEmail = type(mini) == "string" and mini:match("@")
  local etechType = isEmail and ETechRecordType.Login_Email or ETechRecordType.Login_PWD
  local curLoginUin = not isEmail and mini or 0
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    TechRecordUtils.RecordResp("10000", etechType, ETechRecordCode.Bad_Network)
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    TechRecordUtils.RecordResp("10000", etechType, ETechRecordCode.No_Method)
    return
  end
  BeforePlayer = GetPlayer2Model()
  local lastLoginRecord = AccountManager:load_from_file("current")
  local bNeedLoginResult = lastLoginRecord and next(lastLoginRecord) and getLongUin(lastLoginRecord.Uin) == mini
  if IS_NewWeGame_Client and IS_NewWeGame_Client() then
    if not bNeedLoginResult then
      if not password or password == "" then
        if GetInst("MiniUIManager"):GetCtrl("MiniUIPwdLoginMain") then
          return
        end
        GetInst("MiniUIManager"):OpenUI("main_miniaccount", "miniui/miniworld/login", "MiniUIPwdLoginMain", {
          Uin = tostring(getShortUin(curLoginUin)) or ""
        })
        ShowGameTips(GetS(3105))
        if GetInst("UIManager"):GetCtrl("SwitchAccountUI") then
          GetInst("UIManager"):GetCtrl("SwitchAccountUI"):SwitchCloseEvent()
        end
        return
      end
    elseif fromType == "switchAccountBtn" then
      return
    end
  end
  if AccountManager.setAccountPasswd and AccountManager:requestEnterGame2New() then
    if IsEnableNewLogin and IsEnableNewLogin() then
      ForceSetMiniReportUIN(curLoginUin)
      TechRecordUtils.RecordReq("10000", etechType)
      local result, errorcode, msg, wcCode = AccountManager:setAccountPasswd(mini, password, code, fromType)
      print("NewLoginSystem_RequestLoginAccount result", result)
      print("NewLoginSystem_RequestLoginAccount errorcode", errorcode)
      print("NewLoginSystem_RequestLoginAccount msg", msg)
      if errorcode and errorcode == ErrorCode.OK then
        TechRecordUtils.RecordResp("10000", etechType, ETechRecordCode.OK, nil, wcCode)
        UpdateMiniReporUIN()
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
        if fromType == "homeBtn" then
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "success")
        elseif fromType == "accountBtn" then
          standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "success", {standby3 = 1})
        end
        if IsShowVerifyBox then
          local frame = GetInst("UIManager"):GetCtrl("PhoneValidate")
          if frame and frame.CloseBtn_OnClick then
            frame:CloseBtn_OnClick(true)
          end
        end
        if isIOSShouQ() then
          setIsShouQLogin(false)
          gResetFriendFirstShow()
        end
        if fromType ~= "switchAccountBtn" then
          LoginManager:InnerLoginLogic(msg)
        else
          OnSwitchAccountSuccess(msg)
        end
      else
        local time = os.time() - LoginManager.reportData.clickTime
        standReportEvent("10000", "tech_login_page", "", "login_failed", {
          standby1 = {
            sec_dur = time,
            login_type = LoginManager.reportData.loginType,
            login_account_type = LoginManager.reportData.accountType,
            fail_msg = errorcode
          }
        })
        if fromType == "homeBtn" then
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "success")
        elseif fromType == "accountBtn" then
          standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "failed", {standby3 = 1})
        end
        ShowLoadLoopFrame(false)
        if errorcode then
          TechRecordUtils.RecordResp("10000", etechType, errorcode)
          if errorcode == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
            if LoginManager.CountryOutofServicePopWindow then
              LoginManager:CountryOutofServicePopWindow()
            end
          elseif CheckHistoryAccountIsOutOfDate(errorcode) then
            ShowReLoginUI(errorcode)
          else
            local replace_code = errorcode == ETechRecordCode.Data_Empty and ErrorCode.FAILED or errorcode
            ShowGameTips(GetS(t_ErrorCodeToString[replace_code]), 3)
          end
          if errorcode == ErrorCode.ACCOUNT_PASSWD_NOT_OK and ShowSwitchEnvAndMailFrame then
            ShowSwitchEnvAndMailFrame(1)
          end
          if errorcode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and ShowSwitchEnvAndMailFrame then
            ShowSwitchEnvAndMailFrame(2)
          end
        elseif msg and type(msg) == "string" then
          ShowGameTips(tostring(msg), 3)
          TechRecordUtils.RecordResp("10000", etechType, ETechRecordCode.Data_ERROR, {detail = msg})
        else
          TechRecordUtils.RecordResp("10000", etechType, ETechRecordCode.Data_Code_Empty)
        end
        local stashUin = AccountManager:getStashUin()
        ForceSetMiniReportUIN(stashUin)
        if LoginManager:StandAloneModeAbleErrorCode(errorcode) then
          EnterStandAloneMode(50282, nil, errorcode)
        end
      end
    else
      local result, errorcode = AccountManager:setAccountPasswd(mini, password, code)
      print("NewLoginSystem_RequestLoginAccount result", result)
      print("NewLoginSystem_RequestLoginAccount errorcode", errorcode)
      if errorcode and errorcode == ErrorCode.OK then
        if IsShowVerifyBox then
          local frame = GetInst("UIManager"):GetCtrl("PhoneValidate")
          if frame and frame.CloseBtn_OnClick then
            frame:CloseBtn_OnClick(true)
          end
        end
        AccountManager:enterGame2New()
        AccountManager:accountDirty()
        if isIOSShouQ() then
          setIsShouQLogin(false)
          gResetFriendFirstShow()
        end
      end
      if not result then
        print("NewLoginSystem_RequestLoginAccount:result = false")
        ShowLoadLoopFrame(false)
        if errorcode and errorcode == ErrorCode.ACCOUNT_PASSWD_NOT_OK and ShowSwitchEnvAndMailFrame then
          ShowSwitchEnvAndMailFrame(1)
        end
        if errorcode and errorcode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and ShowSwitchEnvAndMailFrame then
          ShowSwitchEnvAndMailFrame(2)
        end
      end
    end
  end
end

function NewLoginSystem_RequestLoginAccount1(mini, questionID, answer, code, is_need_md5, fromType)
  print("NewLoginSystem_RequestLoginAccount1:")
  local request_id = gen_gid()
  local user_data = {request_id = request_id}
  TechRecordUtils.RecordReq("10000", ETechRecordType.Login_Question, nil, user_data)
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Question, ETechRecordCode.Bad_Network, nil, user_data)
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Question, ETechRecordCode.No_Method, nil, user_data)
    return
  end
  if questionID == 0 then
    print("questionID:" .. questionID)
    TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Question, ETechRecordCode.Param_Error, nil, user_data)
    return
  end
  print("NewLoginSystem_RequestLoginAccount1:")
  BeforePlayer = GetPlayer2Model()
  if NewLoginSystem_CheckMinihaoValid(mini) then
    mini = getLongUin(mini)
  end
  if AccountManager.question_login and AccountManager:requestEnterGame2New() then
    if IsEnableNewLogin and IsEnableNewLogin() then
      local http_code, http_url
      local user_data = {request_id = request_id}
      local result, errorcode, msg, extra_data = AccountManager:question_login(tonumber(mini), tostring(questionID), tostring(answer), is_need_md5, user_data)
      request_id = nil
      user_data = nil
      local http_data = {}
      if extra_data then
        http_data.http_code = extra_data.http_code
        http_data.http_url = extra_data.http_url
        user_data = extra_data.user_data
      end
      print("NewLoginSystem_RequestLoginAccount1 result", result)
      print("NewLoginSystem_RequestLoginAccount1 errorcode", errorcode)
      print("NewLoginSystem_RequestLoginAccount1 msg", msg)
      if errorcode and errorcode == ErrorCode.OK then
        UpdateMiniReporUIN()
        TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Question, ETechRecordCode.OK, nil, http_data, user_data)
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
        if fromType == "homeBtn" then
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "success")
        elseif fromType == "accountBtn" then
          standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "success", {standby3 = 2})
        end
        if IsShowVerifyBox then
          local frame = GetInst("UIManager"):GetCtrl("PhoneValidate")
          if frame and frame.CloseBtn_OnClick then
            frame:CloseBtn_OnClick(true)
          end
        end
        if isIOSShouQ() then
          setIsShouQLogin(false)
          gResetFriendFirstShow()
        end
        if fromType ~= "switchAccountBtn" then
          LoginManager:InnerLoginLogic(msg)
        else
          OnSwitchAccountSuccess(msg)
        end
      else
        local time = os.time() - LoginManager.reportData.clickTime
        standReportEvent("10000", "tech_login_page", "", "login_failed", {
          standby1 = {
            sec_dur = time,
            login_type = LoginManager.reportData.loginType,
            login_account_type = LoginManager.reportData.accountType,
            fail_msg = errorcode
          }
        })
        if fromType == "homeBtn" then
          standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "success")
        elseif fromType == "accountBtn" then
          standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "success", {standby3 = 2})
        end
        local stashUin = AccountManager:getStashUin()
        ForceSetMiniReportUIN(stashUin)
        ShowLoadLoopFrame(false)
        if errorcode then
          TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Question, errorcode, nil, http_data, user_data)
          if errorcode == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
            if LoginManager.CountryOutofServicePopWindow then
              LoginManager:CountryOutofServicePopWindow()
            end
          elseif CheckHistoryAccountIsOutOfDate(errorcode) then
            ShowReLoginUI(errorcode)
          else
            local replace_code = errorcode == ETechRecordCode.Data_Empty and ErrorCode.FAILED or errorcode
            ShowGameTips(GetS(t_ErrorCodeToString[replace_code]), 3)
          end
          if errorcode == ErrorCode.ACCOUNT_PASSWD_NOT_OK and ShowSwitchEnvAndMailFrame then
            ShowSwitchEnvAndMailFrame(1)
          end
          if errorcode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and ShowSwitchEnvAndMailFrame then
            ShowSwitchEnvAndMailFrame(2)
          end
        elseif msg and type(msg) == "string" then
          TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Question, ETechRecordCode.Data_ERROR, {detail = msg}, http_data, user_data)
          ShowGameTips(tostring(msg), 3)
        else
          TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Question, ETechRecordCode.Data_Empty, {detail = http_url}, http_data, user_data)
        end
        if LoginManager:StandAloneModeAbleErrorCode(errorcode) then
          EnterStandAloneMode(50282, nil, errorcode)
        end
      end
    else
      local result, errorcode = AccountManager:question_login(tonumber(mini), tostring(questionID), tostring(answer), is_need_md5)
      print("eddor:", errorcode)
      ShowLoadLoopFrame(false)
      if errorcode and errorcode == ErrorCode.OK then
        if IsShowVerifyBox then
          local frame = GetInst("UIManager"):GetCtrl("PhoneValidate")
          if frame and frame.CloseBtn_OnClick then
            frame:CloseBtn_OnClick(true)
          end
        end
        AccountManager:enterGame2New()
        AccountManager:accountDirty()
        getglobal("LoginScreenFrame"):Hide()
        if isIOSShouQ() then
          setIsShouQLogin(false)
          gResetFriendFirstShow()
        end
      elseif errorcode then
        if t_ErrorCodeToString and t_ErrorCodeToString[errorcode] and errorcode ~= ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
          ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
        else
          ShowGameTips(GetS(3271), 3)
        end
      end
      if not result then
        print("NewLoginSystem_RequestLoginAccount1:result = false")
        if errorcode and errorcode == ErrorCode.QUESTION_NOT_MATCH and ShowSwitchEnvAndMailFrame then
          ShowSwitchEnvAndMailFrame(1)
          ShowGameTips(GetS(3115))
        end
        if errorcode and errorcode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and ShowSwitchEnvAndMailFrame then
          ShowSwitchEnvAndMailFrame(2)
        end
        if errorcode and errorcode == ErrorCode.ACCOUNT_DB_NOT_FOUND and ShowSwitchEnvAndMailFrame then
          ShowSwitchEnvAndMailFrame(2)
        end
      end
      ShowLoadLoopFrame(false)
    end
  end
end

function OnSwitchAccountSuccess()
  local function onEnterLobby()
    threadpool:work(function()
      threadpool:wait(0)
      
      print("\232\180\166\229\143\183\229\136\135\230\141\162\229\174\140\230\136\144")
      g_DelayedTaskMgr:PushTask(RefreshMapLobbyAbResult, "RefreshMapLobbyAbResult", g_DelayedTaskMgr.highTaskPriority)
      HideMiniLobby()
      DebugGuideLog("\232\180\166\229\143\183\229\136\135\230\141\162\227\128\139\227\128\139\229\164\132\231\144\134\229\188\149\229\175\188\233\133\141\231\189\174")
      GetInst("MiniUIGuideMgr"):ResetGuideData()
      ShowMiniLobby(true)
      if MiniLobbyFrame_RoleNickNameProtect then
        MiniLobbyFrame_RoleNickNameProtect()
      end
      if SetRoleInfo then
        SetRoleInfo()
      end
      if AfterSetRoleInfo then
        AfterSetRoleInfo()
      end
      if MiniLobbyFrame_TryToDressUpCreateRoleGift then
        MiniLobbyFrame_TryToDressUpCreateRoleGift()
      end
      g_HttpMergeData = {}
    end)
  end
  
  if LoginService and LoginService:UseLoginV2() then
    local nickName = AccountManager:getNickName()
    local info = AccountManager:getCurrentInfo()
    if info and info.NickName then
      DebugGuideLog("[OnSwitchAccountSuccess]getCurrentInfo.NickName=", info.NickName)
    end
    if "" == nickName then
      DebugGuideLog("[OnSwitchAccountSuccess]\230\139\191\228\184\141\229\136\176\230\152\181\231\167\176")
      if info and info.Uin and info.Uin == uin and info.NickName then
        nickName = info.NickName
        if nickName == "" then
          DebugGuideLog("\232\180\166\229\143\183\230\156\141\230\156\170\232\191\148\229\155\158,\232\181\176\229\136\155\232\167\146")
        else
          DebugGuideLog("getNickName\230\142\165\229\143\163\229\173\152\229\156\168\230\151\182\233\151\180\229\183\174")
        end
      end
    end
    if string.len(nickName) ~= 0 then
      onEnterLobby()
    else
      EnterCreateRoleView()
    end
  end
end

function NewLoginSystem_RequestLoginAuthInfo(authinfo)
  print("NewLoginSystem_RequestLoginAuthInfo: authinfo", authinfo)
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return
  end
  BeforePlayer = GetPlayer2Model()
  if AccountManager.switchAccountByAuthInfo and AccountManager:requestEnterGame2New() then
    local result, errorcode, msg = AccountManager:switchAccountByAuthInfo(authinfo)
    print("NewLoginSystem_RequestLoginAuthInfo: errorcode", errorcode)
    print("NewLoginSystem_RequestLoginAuthInfo: msg", msg)
    ShowLoadLoopFrame(false)
    if errorcode and errorcode == ErrorCode.OK then
      if IsShowVerifyBox then
        local frame = GetInst("UIManager"):GetCtrl("PhoneValidate")
        if frame and frame.CloseBtn_OnClick then
          frame:CloseBtn_OnClick(true)
        end
      end
      AccountManager:enterGame2New()
      AccountManager:accountDirty()
      if isIOSShouQ() then
        setIsShouQLogin(false)
        gResetFriendFirstShow()
      end
      GetInst("UIManager"):Close("LoginUI")
    elseif errorcode then
      if t_ErrorCodeToString and t_ErrorCodeToString[errorcode] and errorcode ~= ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
        ShowGameTips(GetS(t_ErrorCodeToString[errorcode]), 3)
      else
        ShowGameTips(GetS(3271), 3)
      end
    end
    if not result then
      print("NewLoginSystem_RequestLoginAuthInfo:result = false")
      if errorcode and errorcode == ErrorCode.QUESTION_NOT_MATCH and ShowSwitchEnvAndMailFrame then
        ShowSwitchEnvAndMailFrame(1)
        ShowGameTips(GetS(3115))
      end
      if errorcode and errorcode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and ShowSwitchEnvAndMailFrame then
        ShowSwitchEnvAndMailFrame(2)
      end
      if errorcode and errorcode == ErrorCode.ACCOUNT_DB_NOT_FOUND and ShowSwitchEnvAndMailFrame then
        ShowSwitchEnvAndMailFrame(2)
      end
    end
    ShowLoadLoopFrame(false)
  end
end

function NewLoginSystem_IsProtectMode()
  if not isAbroadEvn() and GetClientInfo():getApiId() ~= 999 and not IsAndroidBlockark() and not IsPlayerAgeMoreThen13() then
    Log("IsProtectMode: In Protected Mode!!!")
    return true
  else
    Log("IsProtectMode: Not In Protected Mode!!!")
    return false
  end
end

function NewLoginSystem_OverseaFaceBookLogin()
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return false
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    return false
  end
  if GetClientInfo():GetAppId() == 303 or GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 then
    NewLoginSystem_DestructFacebookAccountInfo()
    if NewLoginSystem_IsProtectMode() then
      ShowGameTips(GetS(20211), 3)
      return false
    end
    ConstructorFacebookAccountInfo(2)
    MessageBox(7, GetS(6558))
    getglobal("MessageBoxFrame"):SetClientString("\230\181\183\229\164\150\229\136\135\230\141\162\229\184\144\229\143\183\228\186\140\231\186\167\231\161\174\229\174\154")
    return true
  else
    return false
  end
end

function NewLoginSystem_DeleteHistoryBtnOption()
  return check_apiid_ver_conditions(ns_version.delete_history_btn_option)
end

function SwitchAccountUIContentHistoryListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("SwitchAccountUI"):UpdateHistoryUinCell(tableView, index)
end

function SwitchAccountUIContentHistoryListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("SwitchAccountUI"):GetHistoryUinCellCount()
end

function SwitchAccountUIContentHistoryListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("SwitchAccountUI"):GatHistoryUinCellSize(index)
end

function SwitchAccountUIContentHistoryListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function SwitchAccountUI_EnsuredDeletedItemCallBack()
  if LoginManager:IsSupportMergeSDK() then
    local ui_info = LoginManager:GetLoginUIInfo(LoginManager.ELoginUIType.HomePage)
    if ui_info and GetInst("MiniUIManager"):IsShown(ui_info.UIName) then
      local homepage_ui = LoginManager:GetLoginUI(LoginManager.ELoginUIType.HomePage)
      if homepage_ui then
        homepage_ui:onDeleteAccount()
      end
    end
  else
    return GetInst("UIManager"):GetCtrl("SwitchAccountUI"):EnsuredDeletedItemCallBack()
  end
end

function ShowVerifyBox()
  IsShowVerifyBox = true
  local hasBindPhone = AccountManager:hasBindedPhone() == 1
  local hasBindEmail = AccountManager:hasBindedEmail() == 1
  if IsOverseasVer() or isAbroadEvn() then
    return
  elseif hasBindPhone then
    OpenPhoneValidatePanel("Phone", "Verify")
    GetInst("UIManager"):GetCtrl("PhoneValidate"):SetFrameLevel(4000)
  elseif hasBindEmail then
    OpenPhoneValidatePanel("Email", "Verify")
    GetInst("UIManager"):GetCtrl("PhoneValidate"):SetFrameLevel(4000)
  else
    standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "-", "view")
    standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ConfirmButton_1", "view")
    standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ChangePasswordButton", "view")
    MessageBox(53, GetS(71012), function(btn)
      if btn == "left" then
        standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ChangePasswordButton", "click")
        if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
          OpenActivateAccountPanel("Activate")
        end
      elseif btn == "right" then
        standReportEvent("9902", "POPUP_WINDOW_LOGIN_EXCEPTION", "ConfirmButton_1", "click")
      end
    end)
    return
  end
end
