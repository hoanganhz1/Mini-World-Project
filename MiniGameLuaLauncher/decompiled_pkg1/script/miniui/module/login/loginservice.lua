local LoginService = Class("LoginService")
_G.LoginService = nil
local instance
LoginService.RegisterType = {
  Uname = 1,
  Fast = 2,
  Auth = 3
}
LoginService.LoginType = {
  Uname = 1,
  Uin = 2,
  Email = 3,
  Question = 4,
  facebook = 5,
  hornor = 6,
  token = 7,
  quick = 8,
  apple = 9,
  google = 10
}
LoginService.LoginMode = {
  [1] = "uname",
  [2] = "uin",
  [3] = "email",
  [4] = "auth",
  [5] = "facebook",
  [6] = "honor",
  [7] = "token",
  [8] = "quick"
}
LoginService.HTTP_ENCRYPT_KEY = "#PbW9ssN6H^MxE*vGe9B5r#jX4$sJrdK"
LoginService.LoginStatus = {
  Init = "Init",
  Login = "Login",
  Logout = "Logout"
}

function LoginService:GetInst()
  if not _G.LoginService or not instance then
    instance = ClassList.LoginService.instance()
    _G.LoginService = instance
  end
  return _G.LoginService
end

if not g_enumApiId then
  g_enumApiId = {
    TestPC = 999,
    Steam = 402,
    OWPC = 410,
    OW = 310,
    Google = 303,
    IOS = 346
  }
end

function LoginService:UseLoginV2()
  local apiId = GetClientInfo():getApiId()
  if apiId == g_enumApiId.Steam then
    return false
  elseif apiId == g_enumApiId.OWPC then
    return IS_NewWeGame_Client and IS_NewWeGame_Client()
  else
    return true
  end
end

function LoginService:DebugLog(...)
  local game_env = get_game_env()
  print("LoginService:", ...)
end

function LoginService:CheckUserNameLegal(userName)
  local key = LoginService.HTTP_ENCRYPT_KEY
  local url = ClientUrl:GetUrlString("AccountRegister") .. "check/only"
  local request_id = generateRequestID()
  local sign_ver = 2
  local mode = "uname"
  local realAddress = string.format("%s?request_id=%s&sign_ver=%s&mode=%s&uname=%s", url, request_id, sign_ver, mode, userName)
  local seq = gen_gid()
  ns_http.func.rpc_sortMd5(realAddress, function(retStr, user_data)
    threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
  end, key, true, {})
  local code, retStr, user_data = threadpool:wait(seq, 5, tick)
  local ok, json = pcall(JSON.decode, JSON, retStr)
  self:DebugLog("uname\229\148\175\228\184\128\230\128\167 ret =", ok, json)
  if ok and json and json.code == 0 then
    if not json.data or not json.data.exists then
      return true, ErrorCode.OK
    else
      return false, ErrorCode.USERNAME_EXIST
    end
  end
  return false, json and json.code or ErrorCode.NONE
end

function LoginService:startLoginV2(loginParams)
  self:DebugLog("startLoginV2 - loginParams:", loginParams)
  if not loginParams then
    return
  end
  if LoginForceRealNameIns then
    LoginForceRealNameIns:PreSetAuthInfo()
  end
  BeforePlayer = GetPlayer2Model()
  AccountManager:setStashUin(AccountManager:getUin())
  if AccountManager:requestEnterGame2New(true) then
    local reqParam = {}
    reqParam.attach = g_uNameLoginCommonParam()
    local reportType = ""
    if loginParams.loginType == LoginService.LoginType.Uname then
      reqParam.mode = "uname"
      local uname = loginParams.uname or self:GetUnameFromHistory(loginParams.uin)
      reqParam.data = {
        uname = uname,
        passwd = loginParams.passwd
      }
      reportType = ETechLoginType.Login_Uname
    elseif loginParams.loginType == LoginService.LoginType.Uin then
      reqParam.mode = "uin"
      reqParam.data = {
        uin = loginParams.uin,
        passwd = loginParams.passwd
      }
      reportType = ETechLoginType.Login_PWD
    elseif loginParams.loginType == LoginService.LoginType.Email then
      reqParam.mode = "email"
      reqParam.data = {
        passwd = loginParams.passwd,
        email = loginParams.email
      }
      reportType = ETechLoginType.Login_Email
    elseif loginParams.loginType == LoginService.LoginType.Question then
      local question_key = loginParams.key
      local question_value = loginParams.value
      if type(question_key) == "string" then
        tostring(NewLoginSystem_QuestionID_switch(loginParams.key))
      end
      if not loginParams.isEncrypt then
        question_value = g_recharge_md5_related.md5sum(question_value, #question_value)
      end
      reqParam.mode = "auth"
      reqParam.data = {
        uin = loginParams.uin,
        key = question_key,
        value = question_value
      }
      reportType = ETechLoginType.Login_Question
    elseif loginParams.loginType == LoginService.LoginType.facebook then
      reqParam.mode = "facebook"
      reqParam.data = {
        user_id = loginParams.user_id,
        nickname = loginParams.nickname,
        token = loginParams.token
      }
      reportType = ETechLoginType.Login_FB
    elseif loginParams.loginType == LoginService.LoginType.hornor then
      reqParam.mode = "honor"
      reqParam.data = {
        code = loginParams.code
      }
      reportType = ETechLoginType.Login_Honor
    elseif loginParams.loginType == LoginService.LoginType.apple then
      reqParam.mode = "apple"
      reqParam.data = {
        code = loginParams.code,
        client_id = loginParams.client_id
      }
      reportType = ETechLoginType.Login_Apple
    elseif loginParams.loginType == LoginService.LoginType.google then
      reqParam.mode = "google"
      reqParam.data = {
        id_token = loginParams.id_token,
        client_id = loginParams.client_id
      }
      reportType = ETechLoginType.Login_Google
    end
    local request_id = gen_gid()
    local user_data = {request_id = request_id}
    TechRecordUtils.RecordReq("10000", reportType, {
      object_uin = loginParams.uin
    }, user_data)
    if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
      TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Uname, ETechRecordCode.Bad_Network)
      return
    end
    local ret, errorcode, isFirsLogin = self:loginV2(reqParam, user_data, nil, reportType)
    if errorcode and errorcode == ErrorCode.OK then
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
      if loginParams.fromType == "homeBtn" then
        standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "success")
      elseif loginParams.fromType == "accountBtn" then
        standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "success", {standby3 = 2})
      end
      if IsShowVerifyBox then
        local frame = GetInst("UIManager"):GetCtrl("PhoneValidate")
        if frame and frame.CloseBtn_OnClick then
          frame:CloseBtn_OnClick(true)
        end
      end
      local _msg = isFirsLogin and "first_login" or nil
      if loginParams.fromType ~= "switchAccountBtn" then
        LoginManager:InnerLoginLogic(_msg)
      else
        OnSwitchAccountSuccess(_msg)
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
      if loginParams.fromType == "homeBtn" then
        standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "success")
      elseif loginParams.fromType == "accountBtn" then
        standReportEvent("10000", "UID_LOGIN_PAGE", "Signin", "success", {standby3 = 2})
      end
      local stashUin = AccountManager:getStashUin()
      ForceSetMiniReportUIN(stashUin)
      ShowLoadLoopFrame(false)
      if errorcode then
        if errorcode == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
          if LoginManager.CountryOutofServicePopWindow then
            LoginManager:CountryOutofServicePopWindow()
          end
        elseif CheckHistoryAccountIsOutOfDate(errorcode) then
          ShowReLoginUI(errorcode)
        else
          local replace_code = errorcode == ETechRecordCode.Data_Empty and ErrorCode.FAILED or errorcode
          if not self:FilterErrorCodeTips(replace_code) then
            ShowLoginTips(GetS(t_ErrorCodeToString[replace_code], replace_code))
          end
        end
        if errorcode == ErrorCode.ACCOUNT_PASSWD_NOT_OK and ShowSwitchEnvAndMailFrame then
          ShowSwitchEnvAndMailFrame(1)
        end
        if errorcode == ErrorCode.ACCOUNT_UIN_NOT_EXIST and ShowSwitchEnvAndMailFrame then
          ShowSwitchEnvAndMailFrame(2)
        end
      end
      if LoginManager:StandAloneModeAbleErrorCode(errorcode) then
        EnterStandAloneMode(50282, nil, errorcode)
      end
      HideNoTransparentLoadLoop()
    end
  end
end

function LoginService:FilterErrorCodeTips(errCode)
  local FilterCode = {
    ErrorCode.PRECHECK_SMS_CLOSE_WINDOWS
  }
  for k, v in pairs(FilterCode) do
    if v == errCode then
      return true
    end
  end
  return false
end

function LoginService:doRegister(param)
  self:RunInThread(function()
    self:startRegisterV2(param)
  end)
end

function LoginService:RunInThread(func)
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

function LoginService:doGuestLogin()
  ShowNoTransparentLoadLoop()
  if LoginManager.data.lastAccountRecord then
    LoginManager.reportData.accountType = 1
  else
    LoginManager.reportData.accountType = 2
  end
  standReportEvent("10000", "tech_login_page", "", "login_active", {
    standby1 = {
      login_type = 4,
      ping = AccountManager:getSelfPing()
    }
  })
  if AccountManager:requestEnterGame2New(true) then
    isEnterGame = true
    local ApiID = LuaInterface:getApiId()
    local isPc = LuaInterface:ispc()
    local current = AccountManager:load_from_file("currentv2")
    current = current or AccountManager:load_from_file("current")
    self:DebugLog("AccountManager_login_current = ", current)
    if current then
      local user_data = {
        request_id = gen_gid()
      }
      TechRecordUtils.RecordReq("10000", ETechRecordType.Login_Quicker, nil, user_data)
      if current.Passwd and current.Passwd ~= "" then
        self:startLoginV2({
          uin = current.Uin,
          passwd = current.Passwd,
          loginType = LoginService.LoginType.Uin
        })
      elseif current.question then
        self:startLoginV2({
          uin = current.Uin,
          key = current.question[1],
          value = current.question[2],
          isEncrypt = true,
          loginType = LoginService.LoginType.Question
        })
      elseif current.authinfo then
        if current.authinfo.isV2Token then
          if current.authinfo.Uname then
            AccountManager:setUserName(current.authinfo.Uname)
          end
          self:UseAuthInfoLogin(current, user_data)
        else
          local result = self:ReqNewLoginToken(current.authinfo.token)
          if result then
            local currentV2 = AccountManager:load_from_file("currentv2")
            if currentV2.authinfo and currentV2.authinfo.isV2Token then
              if currentV2.authinfo.Uname then
                AccountManager:setUserName(currentV2.authinfo.Uname)
              end
              self:UseAuthInfoLogin(currentV2, user_data)
            end
          end
        end
      end
    else
      self:guestRegster()
    end
  end
end

function LoginService:guestRegster(passwd)
  passwd = passwd or LuaInterface:getPasswd()
  local regParam = {
    regType = LoginService.RegisterType.Fast,
    passwd = passwd
  }
  if threadpool.running then
    self:startRegisterV2(regParam)
  else
    local isCallFunc = false
    threadpool:work(function()
      if not isCallFunc then
        isCallFunc = true
        self:startRegisterV2(regParam)
      end
    end)
  end
end

function LoginService:startRegisterV2(regParams)
  ShowNoTransparentLoadLoop()
  local request_id = gen_gid()
  local user_data = {request_id = request_id}
  local reqParam = {}
  local data = {}
  reqParam.attach = g_uNameLoginCommonParam()
  local reportType = ""
  if regParams.regType == LoginService.RegisterType.Uname then
    reqParam.mode = "uname"
    reqParam.data = {
      uname = regParams.uname,
      passwd = regParams.passwd
    }
    reportType = ETechRecordType.Reg_Uname
  elseif regParams.regType == LoginService.RegisterType.Fast then
    reqParam.mode = "fast"
    reqParam.data = {
      passwd = regParams.passwd
    }
    data.quickReg = true
    reportType = ETechRecordType.Reg_Quicker
  elseif regParams.regType == LoginService.RegisterType.Auth then
    reqParam.mode = "auth"
    reqParam.data = {
      passwd = regParams.passwd,
      key1 = tostring(NewLoginSystem_QuestionID_switch(regParams.Question1)),
      value1 = regParams.Answer1,
      key2 = tostring(NewLoginSystem_QuestionID_switch(regParams.Question2)),
      value2 = regParams.Answer2
    }
    reportType = ETechRecordType.Reg_Question
  end
  local ok, svrNeedInfo = pcall(JSON.encode, JSON, reqParam)
  self:DebugLog("startRegisterV2 svrNeedInfo == ", svrNeedInfo)
  TechRecordUtils.RecordReq("10000", reportType, nil, user_data)
  if not ok then
    return
  end
  if not LoginManager:InnerLoginPreDoing() or false == LoginManager:InnerLoginPreDoing() then
    return
  end
  local error_code, http_data, http_code, http_url
  code, result, msg, info, error_code, http_code = self:registerV2(svrNeedInfo, user_data, reportType)
  if nil ~= error_code then
    local record_msg = {}
    if error_code ~= ETechRecordCode.OK and info and type(info) == "string" then
      record_msg.detail = info
    else
    end
  end
  self:DebugLog("startRegisterV2 regParams", regParams)
  self:DebugLog("startRegisterV2 code", code)
  self:DebugLog("startRegisterV2 result", result)
  self:DebugLog("startRegisterV2 msg", msg)
  self:DebugLog("startRegisterV2 info", info)
  self:DebugLog("startRegisterV2 error_code", error_code)
  self:OnRegisterResult(data, code, result, msg, info, reportType)
end

function LoginService:ReqNewLoginToken(oldToken, isFacebook)
  self:SetLoginStatus(LoginService.LoginStatus.Init)
  local key = LoginService.HTTP_ENCRYPT_KEY
  self:DebugLog("ReqNewLoginToken:url = ", url)
  local userData = {
    request_id = gen_gid()
  }
  TechRecordUtils.RecordReq("10000", ETechRecordType.Login_ReqNewToken, nil, userData)
  local request_id = generateRequestID()
  local reqParam = {}
  reqParam.attach = g_uNameLoginCommonParam()
  reqParam.mode = "token"
  reqParam.data = {
    token = oldToken or AccountManager:getLoginToken()
  }
  local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/login"
  local sign_ver = 2
  url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
  local https_header = AccountManager:appendHttpHeader("Content-Type:application/json", true)
  local mini_payload = g_GetMiniPayload()
  self:DebugLog("ReqNewLoginToken url = ", url)
  self:DebugLog("ReqNewLoginToken reqParams = ", JSON:encode(reqParam))
  local seq = gen_gid()
  ns_http.func.rpc_sort_md5_do_post(url, function(_retStr, _http_code, _user_data, _curl_code)
    if not _http_code or _http_code == -1 then
      threadpool:work(function()
        threadpool:wait(0)
        threadpool:notify(seq, ETechRecordCode.Bad_Network, _retStr, _http_code, _user_data, _curl_code)
      end)
    elseif _http_code == 0 then
      threadpool:notify(seq, ETechRecordCode.Bad_HTTP, _retStr, _http_code, _user_data, _curl_code)
    else
      threadpool:notify(seq, ErrorCode.OK, _retStr, _http_code, _user_data, _curl_code)
    end
  end, key, JSON:encode(reqParam), true, userData, nil, nil, https_header, nil, nil, mini_payload, 30, 45)
  local retCode, ret, http_code, user_data, curl_code = threadpool:wait(seq, 60, tick)
  self:DebugLog("ReqNewLoginToken ret ==== ", ret)
  if retCode ~= ErrorCode.OK then
    TechRecordUtils.RecordResp("10000", ETechRecordType.Login_ReqNewToken, retCode, nil, {
      http_code = http_code,
      http_url = url,
      curl_code = curl_code
    }, user_data)
    EnterStandAloneMode(50282)
    HideNoTransparentLoadLoop()
    return
  end
  local ok, jsontb = pcall(JSON.decode, JSON, ret)
  if not ok or not jsontb then
    if not ret then
      TechRecordUtils.RecordResp("10000", ETechRecordType.Login_ReqNewToken, ETechRecordCode.Data_Empty, nil, {http_code = http_code, http_url = url}, user_data)
    else
      TechRecordUtils.RecordResp("10000", ETechRecordType.Login_ReqNewToken, ETechRecordCode.Data_ERROR, nil, {http_code = http_code, http_url = url}, user_data)
    end
    EnterStandAloneMode(50282)
    HideNoTransparentLoadLoop()
    return
  end
  if jsontb.code == ErrorCode.OK then
    local Uin = 0
    if jsontb.data.authinfo and jsontb.data.authinfo.Uin then
      Uin = tonumber(jsontb.data.authinfo.Uin)
      self:DebugLog("token\230\155\191\230\141\162\230\136\144\229\138\159-\233\128\143\228\188\160\229\159\139\231\130\185 Uin=", Uin)
      ReportMgr:setLoginUid(Uin)
    end
    TechRecordUtils.RecordResp("10000", ETechRecordType.Login_ReqNewToken, ETechRecordCode.OK, nil, {
      http_code = http_code,
      http_url = url,
      curl_code = curl_code
    }, user_data)
    AccountManager:setV2Token(jsontb.data.mini_auth)
    self:SetLoginStatus(LoginService.LoginStatus.Login, Uin)
    self:SetOrUpdateMiniAuth("token", Uin, jsontb.data)
    return true
  else
    if jsontb.code == ErrorCode.AUTH_TS_TIMEOUT or jsontb.code == ErrorCode.PASSWD_TOKEN_TS_ERR or jsontb.code == ErrorCode.AUTH_TOKEN_UNBIND or jsontb.code == ErrorCode.ACCOUNT_AUTHINFO_NOT_OK or jsontb.code == ErrorCode.KICK_OFF then
      if isFacebook then
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
      else
        LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_PWDLOGIN, {})
      end
    end
    TechRecordUtils.RecordResp("10000", ETechRecordType.Login_ReqNewToken, jsontb.code, nil, {http_code = http_code, http_url = url}, user_data)
    ShowLoginTips(GetS(t_ErrorCodeToString[jsontb.code]))
    return false
  end
end

function LoginService:loginV2(reqParams, userData, notSwitchAcc, reportType)
  self:SetLoginStatus(LoginService.LoginStatus.Init)
  if not reqParams then
    return
  end
  local reqParamsStr = JSON:encode(reqParams)
  local key = LoginService.HTTP_ENCRYPT_KEY
  local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/login"
  local sign_ver = 2
  url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
  local https_header = AccountManager:appendHttpHeader("Content-Type:application/json", true)
  local mini_payload = g_GetMiniPayload()
  self:DebugLog("loginV2 https_header = ", https_header)
  self:DebugLog("loginV2 url = ", url)
  self:DebugLog("loginV2 reqParams = ", reqParams)
  self:DebugLog("loginV2 reqParamsStr = ", reqParamsStr)
  if reqParams and reqParams.data and reqParams.data.uin then
    self:SetRequestUin(reqParams.data.uin)
  end
  local cost_time = os.time()
  local seq = gen_gid()
  ns_http.func.rpc_sort_md5_do_post(url, function(_retStr, _http_code, _user_data, _curl_code)
    if not _http_code or _http_code == -1 then
      threadpool:work(function()
        threadpool:wait(0)
        threadpool:notify(seq, ETechRecordCode.Bad_Network, _retStr, _http_code, _user_data, _curl_code)
      end)
    elseif _http_code == 0 then
      threadpool:notify(seq, ETechRecordCode.Bad_HTTP, _retStr, _http_code, _user_data, _curl_code)
    else
      threadpool:notify(seq, ErrorCode.OK, _retStr, _http_code, _user_data, _curl_code)
    end
  end, key, reqParamsStr, true, userData, nil, nil, https_header, nil, nil, mini_payload, 30, 45)
  local retCode, ret, http_code, user_data, curl_code = threadpool:wait(seq, 60, tick)
  self:DebugLog("loginV2 \232\191\148\229\155\158: cost_time=", os.time() - cost_time, ",ret=", ret)
  self:DebugLog("loginV2 auth/login post retCode:", retCode)
  self:DebugLog("loginV2 auth/login post http_code:", http_code)
  self:DebugLog("loginV2 auth/login post user_data:", user_data)
  self:DebugLog("loginV2 auth/login post curl_code:", curl_code)
  if retCode ~= ErrorCode.OK then
    TechRecordUtils.RecordResp("10000", reportType, retCode, nil, {
      http_code = http_code,
      http_url = url,
      curl_code = curl_code
    }, user_data)
    return
  end
  local ok, jsontb = pcall(JSON.decode, JSON, ret)
  if not ok then
    if not ret then
      TechRecordUtils.RecordResp("10000", reportType, ETechRecordCode.Data_Empty, nil, {http_code = http_code, http_url = url}, user_data)
    else
      TechRecordUtils.RecordResp("10000", reportType, ETechRecordCode.Data_ERROR, nil, {http_code = http_code, http_url = url}, user_data)
    end
    return
  end
  if jsontb and jsontb.code == ErrorCode.OK then
    local Uin = 0
    if jsontb.data and jsontb.data.baseinfo and jsontb.data.baseinfo.Uin then
      Uin = tonumber(jsontb.data.baseinfo.Uin)
      self:DebugLog("\231\153\187\229\189\149\230\136\144\229\138\159-\233\128\143\228\188\160\229\159\139\231\130\185 Uin=", Uin)
      ReportMgr:setLoginUid(Uin)
    end
    TechRecordUtils.RecordResp("10000", reportType, ETechRecordCode.OK, {}, {
      http_code = http_code,
      http_url = url,
      curl_code = curl_code
    }, user_data)
    local loginInfo = jsontb.data
    local baseinfo = loginInfo.baseinfo
    if loginInfo.authinfo then
      if gFunc_setCountry then
        gFunc_setCountry(loginInfo.authinfo.country)
      end
      self:SetAuthTmp(loginInfo.authinfo.auth_tmp)
    end
    local uin = loginInfo.baseinfo and loginInfo.baseinfo.Uin or 0
    if notSwitchAcc then
      self:SetOrUpdateMiniAuth(reqParams.mode, uin, loginInfo)
      self:DebugLog("loginv2 notSwitchAcc UpdaateMiniAuth Succ", reqParams.mode, uin, loginInfo)
    end
    AccountManager:setV2Token(loginInfo.mini_auth)
    self:SetLoginStatus(LoginService.LoginStatus.Login, Uin)
    local user_data_auth = {
      request_id = gen_gid()
    }
    local authReportType = reportType and reportType .. "_Auth"
    TechRecordUtils.RecordReq("10000", authReportType, nil, user_data_auth)
    local state, errorcode, isFirsLogin = AccountManager:loginV2ByAuthInfo(loginInfo.authinfo, loginInfo.mini_auth, notSwitchAcc)
    TechRecordUtils.RecordResp("10000", authReportType, errorcode, nil, nil, user_data_auth)
    self:DebugLog("loginV2ByAuthInfo ret===", state, errorcode, isFirsLogin)
    if state and not notSwitchAcc then
      self:SetOrUpdateMiniAuth(reqParams.mode, uin, loginInfo)
      self:IOSSaveLoginInfo(uin, reqParams)
    end
    self:SetBindData(baseinfo.bind or {})
    return state, errorcode, isFirsLogin
  else
    HideNoTransparentLoadLoop()
    if jsontb then
      self:DebugLog("AccountManager loginV2 code errorMsg = ", jsontb.code, jsontb.msg)
      TechRecordUtils.RecordResp("10000", reportType, jsontb.code, nil, {http_code = http_code, http_url = url}, user_data)
      return false, jsontb.code, false
    end
    return nil
  end
end

function LoginService:IOSSaveLoginInfo(uin, reqParams)
  if not reqParams or not uin then
    return
  end
  self:DebugLog("IOSSaveLoginInfo uin,reqParams", uin, reqParams)
  local data
  if reqParams.mode == "auth" or reqParams.data.key and reqParams.data.value then
    data = {
      Uin = uin,
      question = {
        reqParams.data.key,
        reqParams.data.value
      }
    }
  elseif reqParams.data and reqParams.data.passwd then
    data = {
      Uin = uin,
      Passwd = reqParams.data.passwd
    }
  end
  if data then
    AccountManager:save_paswd_to_ios_keychain(data)
    self:DebugLog("IOSSaveLoginInfo data", data)
  end
end

function LoginService:UpdateAuthParams(params)
  if not params or type(params) ~= "table" then
    return
  end
  local validIdx = 0
  local current = AccountManager:load_from_file("currentv2")
  if current and current.authinfo then
    for key, value in pairs(params) do
      value = value or false
      if current.authinfo then
        current.authinfo[key] = value
        validIdx = validIdx + 1
        self:DebugLog("[UpdateAuthParams]\230\155\180\230\150\176key=", key, ",value=", value)
      end
    end
  end
  if 0 < validIdx then
    AccountManager:save_to_file_v2("currentv2", current)
  end
end

function LoginService:SetOrUpdateMiniAuth(loginMode, uin, loginInfo)
  local loginType
  for k, v in pairs(LoginService.LoginMode) do
    if v == loginMode then
      loginType = k
      break
    end
  end
  local authinfo = loginInfo.authinfo
  local mini_auth = loginInfo.mini_auth
  local baseinfo = loginInfo.baseinfo
  authinfo.token = mini_auth
  authinfo.isV2Token = true
  local nickName = ""
  if baseinfo then
    if baseinfo.RoleInfo then
      nickName = loginInfo.baseinfo.RoleInfo.NickName or ""
      authinfo.NickName = nickName
      DebugGuideLog("[SetOrUpdateMiniAuth]\232\191\148\229\155\158\230\152\181\231\167\176 nickName=", nickName)
    end
    if baseinfo.CreateTime then
      local createTime = baseinfo.CreateTime
      authinfo.CreateTime = createTime
      DebugGuideLog("[SetOrUpdateMiniAuth]\232\191\148\229\155\158\230\179\168\229\134\140\230\151\182\233\151\180 CreateTime=", createTime)
      DebugGuideLog("[SetOrUpdateMiniAuth]\233\135\141\231\189\174account\231\154\132\230\179\168\229\134\140\230\151\182\233\151\180=", createTime)
      ResetAccountRegiterTime(createTime)
    else
    end
  end
  if loginInfo.baseinfo and loginInfo.baseinfo.bind and loginInfo.baseinfo.bind.uname then
    authinfo.Uname = loginInfo.baseinfo.bind.uname
  end
  AccountManager:save_to_file_v2("currentv2", {
    Uin = uin,
    saveMode = loginType,
    authinfo = authinfo,
    v2LoginType = "token"
  })
end

function LoginService:registerV2(svrNeedInfo, userData, reportType)
  self:SetLoginStatus(LoginService.LoginStatus.Init)
  local key = LoginService.HTTP_ENCRYPT_KEY
  local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/reg"
  local sign_ver = 2
  url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
  local mini_payload = g_GetMiniPayload()
  local httpUtils, https_header = ns_http.func:clearHeader():appendHeader_json():appendHeader_payload()
  self:DebugLog("registerV2 https_header = ", https_header)
  self:DebugLog("registerV2 url = ", url, svrNeedInfo)
  local cost_time = os.time()
  local seq = gen_gid()
  httpUtils.rpc_sort_md5_do_post(url, function(_retStr, _http_code, _user_data, _curl_code)
    if not _http_code or _http_code == -1 then
      threadpool:work(function()
        threadpool:wait(0)
        threadpool:notify(seq, ETechRecordCode.Bad_Network, _retStr, _http_code, _user_data, _curl_code)
      end)
    elseif _http_code == 0 then
      threadpool:notify(seq, ETechRecordCode.Bad_HTTP, _retStr, _http_code, _user_data, _curl_code)
    else
      threadpool:notify(seq, ErrorCode.OK, _retStr, _http_code, _user_data, _curl_code)
    end
  end, key, svrNeedInfo, true, userData, nil, nil, https_header, nil, nil, mini_payload, 30, 45)
  local retCode, ret, http_code, user_data, curl_code = threadpool:wait(seq, 60, tick)
  self:DebugLog("registerV2 \232\191\148\229\155\158: cost_time=", os.time() - cost_time, ",ret=", ret)
  self:DebugLog("registerV2 auth/reg post retCode:", retCode)
  self:DebugLog("registerV2 auth/reg post http_code:", http_code)
  self:DebugLog("registerV2 auth/reg post user_data:", user_data)
  self:DebugLog("registerV2 auth/reg post curl_code:", curl_code)
  if retCode ~= ErrorCode.OK then
    TechRecordUtils.RecordResp("10000", reportType, retCode, nil, {
      http_code = http_code,
      http_url = url,
      curl_code = curl_code
    }, user_data)
    return
  end
  local ok, jsonstr = pcall(JSON.decode, JSON, ret)
  if not ok then
    if not ret then
      TechRecordUtils.RecordResp("10000", reportType, ETechRecordCode.Data_Empty, nil, {http_code = http_code, http_url = url}, user_data)
    else
      TechRecordUtils.RecordResp("10000", reportType, ETechRecordCode.Data_ERROR, nil, {http_code = http_code, http_url = url}, user_data)
    end
    return
  end
  local code = jsonstr and jsonstr.code
  regInfo = jsonstr and jsonstr.data
  local errorCode = 0
  self:DebugLog("registerV2\230\179\168\229\134\140\232\191\148\229\155\158 ", regInfo)
  local Uin = 0
  if code and code == ErrorCode.OK and regInfo and regInfo.baseinfo and regInfo.baseinfo.Uin then
    Uin = tonumber(regInfo.baseinfo.Uin)
    self:DebugLog("\230\179\168\229\134\140\230\136\144\229\138\159-\233\128\143\228\188\160\229\159\139\231\130\185 Uin=", Uin)
    ReportMgr:setLoginUid(Uin)
  end
  TechRecordUtils.RecordResp("10000", reportType, code, nil, {
    http_code = http_code,
    http_url = url,
    curl_code = curl_code
  }, user_data)
  if not code then
    errorCode = 10
    code = ErrorCode.TIMEOUT
  end
  if code and code ~= ErrorCode.OK then
    errorCode = code
    if code == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
      MessageBox(4, GetS(t_ErrorCodeToString[code]), function(btn)
        if btn == "center" then
          _G.IgnoreEsc = false
          if GameExit then
            return GameExit()
          else
            return GetClientInfo():gameExit()
          end
        end
      end)
    end
    if code == ErrorCode.PRECHECK_APIID_NOT_OK and jsonstr and jsonstr.ApiID and ShowTipsLoginFailByApiId then
      ShowTipsLoginFailByApiId(info.ApiID)
    end
    if code == ErrorCode.PRECHECK_ACCOUNT_IS_WRONGPWD_LOCK then
      ShowLoginTips(GetS(t_ErrorCodeToString[code]))
    end
    if code == ErrorCode.QUESTION_NOT_MATCH then
      ShowLoginTips(GetS(t_ErrorCodeToString[code]))
    end
    return code, nil, nil, regInfo, errorCode, http_code
  end
  if regInfo and type(regInfo.authinfo) ~= "table" or not regInfo.authinfo then
    return ErrorCode.FAILED, nil, nil, regInfo, 11, http_code
  end
  local authinfo = regInfo.authinfo
  if authinfo then
    if authinfo.country and gFunc_setCountry then
      gFunc_setCountry(authinfo.country)
    end
    self:SetAuthTmp(authinfo.auth_tmp)
  end
  AccountManager:setV2Token(regInfo.mini_auth)
  local bind = regInfo.baseinfo.bind or {}
  local reqParam = JSON:decode(svrNeedInfo)
  self:SetOrUpdateMiniAuth("quick", regInfo.baseinfo.Uin, regInfo)
  self:IOSSaveLoginInfo(regInfo.baseinfo.Uin, reqParam)
  local code, result = AccountManager:get_account_info(regInfo.baseinfo.Uin)
  self:SetLoginStatus(LoginService.LoginStatus.Login, tonumber(regInfo.baseinfo.Uin))
  AccountManager.account:OnBuddyDirty()
  AccountManager.account:OnAccountDirty()
  BuddyManager:on_switch_account()
  return code, result, "first_login", regInfo, 0, http_code
end

function LoginService:PrintCurrentFile()
  local current = AccountManager:load_from_file("current")
  local currentv2 = AccountManager:load_from_file("currentv2")
  self:DebugLog("PrintCurrentFile-current:", current)
  self:DebugLog("PrintCurrentFile-currentv2:", currentv2)
end

function LoginService:SetBindData(bindData)
  self:DebugLog("LoginService.SetBindData = ", bindData)
  if not bindData then
    return
  end
  if AccountManager and AccountManager.setUserName then
    AccountManager:setUserName(bindData.uname)
  end
end

function LoginService:GetQuestionLoginSwitch()
  local config = ns_version.text_password
  local appid = GetClientInfo():GetAppId()
  if not config or not config[appid] then
    return true
  end
  if config[appid].btn == 1 then
    return check_apiid_ver_conditions_shop(config[appid])
  elseif config[appid].btn == 0 then
    return false
  end
  return true
end

function LoginService:AfterLogin(code, result, msg, authinfo, isBySaveBtn, reportType)
  ShowNoTransparentLoadLoop()
  local user_data = {
    request_id = gen_gid()
  }
  if TechRecordUtils and reportType then
    TechRecordUtils.RecordReq("10000", reportType .. "_Auth", nil, user_data)
  end
  local _, loginMsg, _, errorCode = AccountManager:requestEnterGameWithAuthInfo(authinfo, true)
  self:DebugLog("[AfterLogin]loginCode=", errorCode, "code=", code, ",loginMsg=", loginMsg, gDebugTraceback())
  if not errorCode then
    if TechRecordUtils and reportType then
      errorCode = ETechRecordCode.Bad_Network
      TechRecordUtils.RecordResp("10000", reportType .. "_Auth", errorCode, nil, nil, user_data)
    end
  elseif TechRecordUtils and reportType then
    TechRecordUtils.RecordResp("10000", reportType .. "_Auth", errorCode, nil, nil, user_data)
  end
  if errorCode == ErrorCode.OK then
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
    if isBySaveBtn then
      standReportEvent("10000", "REGISTER_PAGE", "Save", "success")
    else
      standReportEvent("10000", "REGISTER_PAGE", "NoSave", "success")
    end
    MiniLobbyFrame_FirstShow = true
    LoginManager:InnerLoginLogic(loginMsg)
    local bind = info.baseinfo.bind or {}
    self:SetBindData(bind)
  else
    local time = os.time() - LoginManager.reportData.clickTime
    standReportEvent("10000", "tech_login_page", "", "login_failed", {
      standby1 = {
        sec_dur = time,
        login_type = LoginManager.reportData.loginType,
        login_account_type = LoginManager.reportData.accountType,
        fail_msg = errorCode
      }
    })
    if isBySaveBtn then
      standReportEvent("10000", "REGISTER_PAGE", "Save", "failed")
    else
      standReportEvent("10000", "REGISTER_PAGE", "NoSave", "failed")
    end
    HideNoTransparentLoadLoop()
    EnterStandAloneMode(50282)
  end
end

function LoginService:SaveRegisterData(code, result, msg, authinfo, isBySaveBtn, mini_auth, reportType)
  self.reg_data = {
    code = code,
    result = result,
    msg = msg,
    authinfo = authinfo,
    isBySaveBtn = isBySaveBtn,
    mini_auth = mini_auth,
    reportType = reportType
  }
end

function LoginService:GetRegisterData()
  return self.reg_data.code, self.reg_data.result, self.reg_data.msg, self.reg_data.authinfo, self.reg_data.isBySaveBtn, self.reg_data.mini_auth, self.reg_data.reportType
end

function LoginService:ClearRegisterData()
  self.reg_data = nil
end

function LoginService:EnterCreateRole()
  if self.reg_data then
    local code, result, msg, authinfo, isBySaveBtn, mini_auth, reportType = self:GetRegisterData()
    self:AfterLogin(code, result, msg, authinfo, isBySaveBtn, reportType)
    self:ClearRegisterData()
  end
end

function LoginService:OnRegisterResult(data, code, result, msg, info, reportType)
  if code ~= ErrorCode.OK then
    self:SetLoginStatus(LoginService.LoginStatus.Init)
  end
  if code == ErrorCode.OK and info and info.authinfo and type(info.authinfo) == "table" then
    local uin = info.authinfo.Uin
    if info.authinfo and info.authinfo.isnewuser then
      local keyName = "GuideMap_" .. tostring(uin)
      setkv(keyName, 1)
    end
    LoginManager:DeleteRegTempData(uin)
    UpdateMiniReporUIN()
    self:SaveRegisterData(code, result, msg, info.authinfo, isBySaveBtn, info.mini_auth, reportType)
    if data and data.phone or data.quickReg then
      self:AfterLogin(code, result, msg, info.authinfo, nil, reportType)
    else
      if gFunc_reportServerSingleMode then
        gFunc_reportServerSingleMode(false)
      end
      local MiniUICreateUnameCtrl = GetInst("MiniUIManager"):GetCtrl("MiniUICreateUname")
      if MiniUICreateUnameCtrl then
        MiniUICreateUnameCtrl:SetSubmitCallback(function(isBySaveBtn)
          threadpool:work(function()
            threadpool:wait(0)
            self:AfterLogin(code, result, msg, info.authinfo, isBySaveBtn, reportType)
          end)
        end)
        MiniUICreateUnameCtrl:onSubmitCallback()
      end
    end
  elseif code == ErrorCode.OK then
    ShowLoginTips(GetS(120135))
  elseif type(result) == "table" and result.msg and type(result.msg) == "string" then
    ShowLoginTips(tostring(result.msg))
  elseif code then
    if code == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
      LoginManager:CountryOutofServicePopWindow()
    else
      local ui_info = LoginManager:GetLoginUIInfo(LoginManager.ELoginUIType.Register)
      if (not ui_info or not GetInst("MiniUIManager"):IsShown(ui_info.UIName)) and LoginManager:StandAloneModeAbleErrorCode(code) then
        EnterStandAloneMode(50282, nil, code, GetS(t_ErrorCodeToString[code]))
      end
      ShowLoginTips(GetS(t_ErrorCodeToString[code], code))
    end
  else
    EnterStandAloneMode(50282)
  end
  HideNoTransparentLoadLoop()
end

function LoginService:SetRequestUin(uin)
  self:DebugLog("\232\174\190\231\189\174\232\175\183\230\177\130uin=", uin)
  self.requestUin = uin
end

function LoginService:GetRequestUin()
  return self.requestUin or ""
end

function LoginService:UseAuthInfoLogin(datas, userData)
  self:SetLoginStatus(LoginService.LoginStatus.Init)
  if not ifNetworkStateOK(true) then
    HideNoTransparentLoadLoop()
    EnterStandAloneMode(50282)
    return
  end
  ShowNoTransparentLoadLoop()
  self:DebugLog("UseAuthInfoLogin datas = ", datas)
  AccountManager:setStashUin(AccountManager:getUin())
  local curLoginUin = datas and datas.Uin or 0
  ForceSetMiniReportUIN(curLoginUin)
  standReportEvent("10000", "tech_login_page", "", "login_active", {
    standby1 = {
      login_type = 6,
      ping = AccountManager:getSelfPing()
    }
  })
  local historyType = ETechRecordType.Login_Histroy_Token_Auth
  self:DebugLog("LoginService:UseAuthInfoLogin  historyType", historyType)
  if LoginManager:InnerLoginPreDoing() then
    local curLoginUin = datas and datas.Uin or 0
    ForceSetMiniReportUIN(curLoginUin)
    local user_data = {
      request_id = gen_gid()
    }
    TechRecordUtils.RecordReq("10000", historyType, nil, user_data)
    LoginService:SetRequestUin(datas.authinfo.Uin)
    if datas.authinfo then
      self:SetAuthTmp(datas.authinfo.auth_tmp)
    end
    local state, errorcode, isFirsLogin = AccountManager:loginV2ByAuthInfo(datas.authinfo, datas.authinfo.token)
    self:DebugLog("UseAuthInfoLogin loginV2ByAuthInfo", state, errorcode, isFirsLogin)
    local http_data = {}
    if extra_data then
      http_data.http_code = extra_data.http_code
      http_data.http_url = extra_data.http_url
      user_data = extra_data.user_data
    end
    self:DebugLog("StartCurrentLogin errorcode", errorcode)
    self:DebugLog("StartCurrentLogin is_sdk_login", isFirsLogin)
    if state and errorcode and errorcode == ErrorCode.OK then
      local Uin = tonumber(datas.Uin)
      self:SetLoginStatus(LoginService.LoginStatus.Login, Uin, datas)
      self:DebugLog("token\231\153\187\229\189\149\230\136\144\229\138\159-\233\128\143\228\188\160\229\159\139\231\130\185 Uin=", Uin)
      ReportMgr:setLoginUid(Uin)
      TechRecordUtils.RecordResp("10000", historyType, errorcode, nil, http_data, user_data)
      if userData then
        TechRecordUtils.RecordResp("10000", ETechRecordType.Login_Quicker, errorcode, nil, http_data, userData)
      end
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
      local newToken = AccountManager:getV2Token()
      datas.authinfo.token = newToken
      if datas.NickName then
        datas.authinfo.NickName = datas.NickName
      end
      if datas.authinfo and datas.authinfo.CreateTime then
        local createTime = datas.authinfo.CreateTime
        DebugGuideLog("[UseAuthInfoLogin]\233\135\141\231\189\174account\231\154\132\230\179\168\229\134\140\230\151\182\233\151\180=", createTime)
        ResetAccountRegiterTime(createTime)
      end
      AccountManager:save_to_file_v2("currentv2", {
        Uin = datas.Uin,
        saveMode = datas.saveMode,
        authinfo = datas.authinfo,
        v2LoginType = "token"
      })
      local _msg = isFirsLogin and "first_login" or nil
      DebugGuideLog("UseAuthInfoLogin isFirsLogin=", isFirsLogin, ",_msg =", _msg)
      LoginManager:InnerLoginLogic(_msg)
    elseif errorcode and errorcode ~= ErrorCode.OK and errorcode ~= ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
      TechRecordUtils.RecordResp("10000", historyType, errorcode, nil, http_data, user_data)
      if errorcode == ErrorCode.ACCOUNT_PASSWD_NOT_OK then
        SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeLoginFail", MNSandbox.SandboxContext())
      end
      if CheckHistoryAccountIsOutOfDate(errorcode) then
        ShowReLoginUI(errorcode, datas.saveMode and datas.saveMode == LoginService.LoginType.facebook)
      else
        if IS_NewWeGame_Client and IS_NewWeGame_Client() and (not datas.Passwd or datas.Passwd == "") then
          if GetInst("MiniUIManager"):GetCtrl("MiniUIAccountLoginAutoGen") then
            return
          end
          LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_PWDLOGIN, {
            Uin = tostring(getShortUin(curLoginUin)) or ""
          })
          ShowLoginTips(GetS(3105))
        else
          if errorcode == ErrorCode.AUTH_TS_TIMEOUT or errorcode == ErrorCode.PASSWD_TOKEN_TS_ERR or errorcode == ErrorCode.AUTH_TOKEN_UNBIND or errorcode == ErrorCode.ACCOUNT_AUTHINFO_NOT_OK or errorcode == ErrorCode.KICK_OFF then
            if datas.saveMode and datas.saveMode == LoginService.LoginType.facebook then
              LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
            else
              LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_PWDLOGIN, {})
            end
            ShowLoginTips(GetS(t_ErrorCodeToString[errorcode], errorcode))
          end
          if LoginManager:StandAloneModeAbleErrorCode(errorcode) then
            EnterStandAloneMode(50282, nil, errorcode)
          end
        end
        HideNoTransparentLoadLoop()
        return
      end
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

function LoginService:GetUnameFromHistory(Uin)
  if not Uin then
    return
  end
  local history = AccountManager:load_from_file("historyv2")
  if history then
    for k, v in pairs(history) do
      if v.Uin == Uin and v.Uname then
        return v.Uname
      end
    end
  end
  return nil
end

function LoginService:GetLoginStatus()
  return self.loginStatus or LoginService.LoginStatus.Init
end

function LoginService:IsLoginStatus()
  return self.loginStatus == LoginService.LoginStatus.Login
end

function LoginService:SetLoginStatus(status, uin, datas)
  if not LoginService.LoginStatus[status] then
    print("\232\174\190\231\189\174\233\157\158\230\179\149\231\138\182\230\128\129 status=", status, gDebugTraceback())
    return
  end
  print("\232\174\190\231\189\174\231\153\187\229\189\149\231\138\182\230\128\129 status=", status, gDebugTraceback())
  if self.loginStatus ~= status then
    AccountManager:setLoginStatus(status)
    if status == LoginService.LoginStatus.Logout then
      print("\233\128\143\228\188\160\229\159\139\231\130\185-\230\184\133\231\169\186UID \229\142\159UID=", self:GetCurrentUin())
      ReportMgr:setLoginUid(0)
      AccountManager:setUin(0)
      AccountManager.conn.sign = ""
    end
    self.loginStatus = status
    if self.loginStatus == LoginService.LoginStatus.Login then
      AccountManager:setUin(uin)
      self.tempUin = uin
      if tostring(AccountManager:getUin()) ~= tostring(uin) then
        print("account\229\143\175\232\131\189\230\156\170\229\136\155\229\187\186\230\136\150\232\128\133\229\136\135\229\143\183 AccountManager:getUin=", AccountManager:getUin(), ",newUin=", uin)
      end
      gRegisterServiceListeners()
      friendservice:initOfflineMsgList(friendservice.msgTag.Chat)
      friendservice:initOfflineMsgList(friendservice.msgTag.Group)
      DebugABTest("\231\153\187\229\189\149\231\138\182\230\128\129-\232\175\183\230\177\130\232\180\166\229\143\183ABTest uin=", self:GetCurrentUin())
      ABTestMgr.LoadABTestAccount(true, function(isOK, retData)
        DebugABTest("[LoadABTestAccount]", "\229\155\158\232\176\131\239\188\154\232\175\183\230\177\130\231\187\147\230\158\156isOK=", isOK, ",retData=", retData)
      end, {MaxTryCount = 5})
    elseif self.loginStatus == LoginService.LoginStatus.Logout then
      DebugABTest("\231\153\187\229\135\186\231\138\182\230\128\129-\230\184\133\231\169\186\232\180\166\229\143\183ABtest")
      ABTestMgr.ClearABTestAccount()
      if SetShopIsInited then
        SetShopIsInited(false)
      end
    end
  end
end

function LoginService:GetCurrentUin()
  if self.loginStatus == LoginService.LoginStatus.Logout then
    return 0
  end
  if self.tempUin then
    if tostring(self.tempUin) ~= tostring(AccountManager:getUin()) then
      return self.tempUin
    else
      self.tempUin = nil
    end
  end
  if tostring(AccountManager:getUin()) ~= "0" then
    return AccountManager:getUin()
  end
  return 0
end

function LoginService:SetAuthTmp(enable)
  enable = enable or false
  print("\229\174\137\229\133\168\232\174\164\232\175\129-\232\174\190\231\189\174\228\184\180\230\151\182\229\175\134\231\160\129\231\153\187\229\189\149=", enable)
  self.isAuthTmp = enable
end

function LoginService:GetAuthTmp()
  return self.isAuthTmp or false
end

LoginService:GetInst()
