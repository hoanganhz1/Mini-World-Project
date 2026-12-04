local NewAccountService = Class("NewAccountService", ClassList.NewAccountBase)
local instance

function NewAccountService:GetInst()
  if not instance then
    instance = ClassList.NewAccountService.instance()
  end
  return instance
end

function NewAccountService:Init()
end

function NewAccountService:SendVerifyCode(tag, feature, subFeature, number)
  self:Log("SendVerifyCode", (tag or "") .. "," .. (feature or "") .. "," .. (subFeature or "") .. "," .. (number or ""))
  number = tostring(number or "")
  local code = ErrorCode.FAILED
  local uin
  local checkType = NewAccountHelper:GetSmsCodeCheckType(subFeature)
  local newCheckType = NewAccountHelper:GetNewSmsCodeCheckType(subFeature)
  if feature == NewAccountHelper.FEATURE_NORMAL and checkType then
    code, uin = self:SendVerifyCodeForNormal(tag, checkType, number)
  elseif feature == NewAccountHelper.FEATURE_NORMAL and subFeature == NewAccountHelper.FEATURE_SUB_VERIFY then
    if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
      code, uin = AccountManager:requestMobileCodeResetPassword(number)
    elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
      code, uin = AccountManager:send_email_verify_code(number)
    end
  elseif feature == NewAccountHelper.FEATURE_CHANGE then
    if subFeature == NewAccountHelper.FEATURE_SUB_BIND then
      if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
        code = AccountManager:change_phone_send_verify_code_bind_new(number)
      elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
        code = AccountManager:change_email_send_verify_code_bind_new(number)
      end
    elseif subFeature == NewAccountHelper.FEATURE_SUB_UNBIND then
      if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
        code = AccountManager:change_phone_send_verify_code_unbind_old()
      elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
        code = AccountManager:change_email_send_verify_code_unbind_old()
      end
    end
  elseif newCheckType then
    if AccountManager.passwd_by_code_send then
      code = AccountManager:passwd_by_code_send(number, newCheckType)
    else
      self:Log("SendVerifyCode AccountManager.passwd_by_code_send not exist!")
    end
  end
  self:Log("SendVerifyCode result", (code or "") .. "," .. (uin or ""))
  return code, uin
end

function NewAccountService:SendVerifyCodeForNormal(tag, checkType, number)
  self:Log("SendVerifyCodeForNormal", (tag or "") .. "," .. (checkType or "") .. "," .. (number or ""))
  local code = ErrorCode.FAILED
  local uin
  if checkType then
    if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
      code = AccountManager:requestMobileVerificationCode(number, checkType)
    elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
      code = AccountManager:requestEmailVerificationCode(number, checkType)
    end
  end
  return code, uin
end

function NewAccountService:ReqChangeBindStatus(tag, number)
  self:Log("ReqChangeBindStatus", (tag or "") .. "," .. (number or ""))
  local code = ErrorCode.FAILED
  local msg
  if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
    code, msg = AccountManager:phone_check(number)
  elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
    code, msg = AccountManager:email_bind_status_check(number)
  end
  self:Log("ReqChangeBindStatus", (code or "") .. "," .. (msg or ""))
  return code, msg
end

function NewAccountService:CheckChangeBindStatus(tag, number)
  self:Log("CheckChangeBindStatus", (tag or "") .. "," .. (number or ""))
  local code, msg
  local equal, equalStringID = NewAccountHelper:CheckPhoneEmailEqual(number, tag)
  local checkResult, checkStringID = NewAccountHelper:CheckPhoneEmailValid(tag, number)
  if not checkResult then
    msg = GetS(checkStringID)
  elseif equal then
    msg = GetS(equalStringID)
  else
    code, msg = NewAccountService:ReqChangeBindStatus(tag, number)
  end
  self:Log("CheckChangeBindStatus", (code or "") .. "," .. (msg or ""))
  return code, msg
end

function NewAccountService:StartVerify(tag, feature, subFeature, number, verifyCode, verifyCode2)
  self:Log("StartVerify", (tag or "") .. "," .. (feature or "") .. "," .. (subFeature or "") .. "," .. (number or "") .. "," .. (verifyCode or "") .. "," .. (verifyCode2 or ""))
  number = tostring(number or "")
  local code = ErrorCode.FAILED
  local uin
  local bNeedRefresh = true
  local checkType = NewAccountHelper:GetSmsCodeCheckType(subFeature)
  local newCheckType = NewAccountHelper:GetNewSmsCodeCheckType(subFeature)
  if feature == NewAccountHelper.FEATURE_NORMAL and checkType then
    code = self:StartVerifyForNormal(tag, subFeature, verifyCode, number)
  elseif feature == NewAccountHelper.FEATURE_NORMAL and subFeature == NewAccountHelper.FEATURE_SUB_VERIFY then
    if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
      local result = AccountManager:checkResetPasswordCode(number, verifyCode)
      if result then
        code = ErrorCode.OK
      end
    elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
      local result = AccountManager:check_email_verify_code(number, verifyCode)
      if result then
        code = ErrorCode.OK
      end
    end
  elseif feature == NewAccountHelper.FEATURE_CHANGE then
    if subFeature == NewAccountHelper.FEATURE_SUB_BIND then
      if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
        if verifyCode2 then
          code = AccountManager:change_bind_phone(verifyCode2, number, verifyCode)
        else
          code = AccountManager:bind_phone_new(number, verifyCode)
        end
      elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
        if verifyCode2 then
          code = AccountManager:change_bind_email(verifyCode2, number, verifyCode)
        else
          code = AccountManager:bind_email_new(number, verifyCode)
        end
      end
    elseif subFeature == NewAccountHelper.FEATURE_SUB_UNBIND then
      if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
        code = AccountManager:change_phone_verify_code(number, verifyCode)
      elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
        code = AccountManager:change_email_verify_code(number, verifyCode)
      end
    end
  elseif subFeature == NewAccountHelper.FEATURE_SUB_FIND or subFeature == NewAccountHelper.FEATURE_SUB_PASSWORD and newCheckType then
    if AccountManager.passwd_by_code_verify then
      code, uin = AccountManager:passwd_by_code_verify(number, verifyCode, newCheckType)
    else
      self:Log("StartVerify AccountManager.passwd_by_code_verify not exist!")
    end
    bNeedRefresh = false
  end
  if code == ErrorCode.OK and bNeedRefresh and AccountManager.data_update then
    AccountManager:data_update()
  end
  self:Log("StartVerify result", (code or "") .. "," .. (uin or ""))
  return code, uin
end

function NewAccountService:StartVerifyForNormal(tag, subFeature, verifyCode, number)
  self:Log("StartVerifyForNormal", (tag or "") .. "," .. (subFeature or "") .. "," .. (verifyCode or "") .. "," .. (number or ""))
  local code = ErrorCode.FAILED
  local checkType = NewAccountHelper:GetSmsCodeCheckType(subFeature)
  if checkType and type(checkType) == "number" then
    if tag == NewAccountHelper.ACCOUNT_TAG_PHONE then
      code = AccountManager:requestMobileVerifyCode(number, verifyCode, checkType)
    elseif tag == NewAccountHelper.ACCOUNT_TAG_EMAIL then
      code = AccountManager:requestVerifyEmail(number, verifyCode, checkType)
    end
  end
  return code
end

function NewAccountService:SwitchAccountLogin(curData, switchData)
  self:Log("SwitchAccountLogin curData", curData)
  self:Log("SwitchAccountLogin switchData", switchData)
  local bContinue = true
  if not switchData or not curData then
    bContinue = false
    return bContinue
  end
  if IsEnableNewLogin and IsEnableNewLogin() and switchData then
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN, switchData)
  else
    if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
      bContinue = false
      return bContinue
    end
    if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
      bContinue = false
      return bContinue
    end
    if curData and next(curData) and curData.Uin == switchData.Uin then
      if switchData.loginType == "Passwd" then
        NewLoginSystem_RequestLoginAccount(switchData.Uin, switchData.Passwd, "", false)
      elseif switchData.loginType == "question" then
        NewLoginSystem_RequestLoginAccount1(switchData.Uin, switchData.question[1], switchData.question[2], "", true)
      elseif switchData.loginType == "wechat" then
        GetInst("QQWeChatLoginManager"):QQWeChatLogin()
      elseif switchData.loginType == "qq" then
        GetInst("QQWeChatLoginManager"):QQWeChatLogin()
      elseif switchData.loginType == "kuaishou" then
        GetInst("QQWeChatLoginManager"):KuaiShouLogin(nil, nil, nil, AccountManager:getUin())
      elseif switchData.loginType == "facebook" then
        NewLoginSystem_OverseaFaceBookLogin()
      elseif switchData.loginType == "phone" or switchData.loginType == "channel" then
        NewLoginSystem_RequestLoginAuthInfo(switchData.authinfo)
      end
    elseif switchData.loginType == "Passwd" then
      NewLoginSystem_RequestLoginAccount(switchData.Uin, switchData.Passwd, "", false)
    elseif switchData.loginType == "question" then
      NewLoginSystem_RequestLoginAccount1(switchData.Uin, switchData.question[1], switchData.question[2], "", true)
    elseif switchData.loginType == "wechat" then
      AccountLoginFrameWeChatLogin_OnClick()
    elseif switchData.loginType == "qq" then
      AccountLoginFrameQQLogin_OnClick()
    elseif switchData.loginType == "kuaishou" then
      AccountLoginFrameKuaishouLogin_OnClick()
    elseif switchData.loginType == "facebook" then
      NewLoginSystem_OverseaFaceBookLogin()
    elseif switchData.loginType == "phone" or switchData.loginType == "channel" then
      NewLoginSystem_RequestLoginAuthInfo(switchData.authinfo)
    end
    LoginScreenFrameShowLoginBtn()
  end
  bContinue = true
  self:Log("SwitchAccountLogin bContinue", bContinue)
  return bContinue
end

function NewAccountService:SwitchAccountInputLogin(type, uin, password, key)
  self:Log("SwitchAccountInputLogin", (type or "") .. "," .. (uin or "") .. "," .. (password or "") .. "," .. (key or ""))
  local bContinue = true
  if not (type and uin) or not password then
    bContinue = false
    return bContinue
  end
  if type == NewAccountHelper.PASSWORD_TAG_NUMBER then
    if IsEnableNewLogin and IsEnableNewLogin() then
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN, {
        Uin = uin,
        Passwd = password,
        handInput = true,
        loginType = "Passwd"
      })
    else
      NewLoginSystem_RequestLoginAccount(uin, password, "", true)
    end
  elseif type == NewAccountHelper.PASSWORD_TAG_QUESTION then
    if IsEnableNewLogin and IsEnableNewLogin() then
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_QUESTION_LOGIN, {
        Uin = uin,
        question = {key, password},
        shouldNotMd5 = 0,
        handInput = true,
        loginType = "question"
      })
    else
      NewLoginSystem_RequestLoginAccount1(uin, key, password, "", nil, true)
    end
  end
  bContinue = true
  self:Log("SwitchAccountLogin bContinue", bContinue)
  return bContinue
end

function NewAccountService:GetLogoutStatus(func)
  self:Log("GetLogoutStatus func", func)
  
  local function resp(ret)
    self:Log("GetLogoutStatus ret", ret)
    local result = {
      safeSt = false,
      bindSt = false,
      balanceSt = false
    }
    if ret then
      local ret1, ret2 = NewAccountHelper:CheckIfCanLogout()
      result.safeSt = ret1 ~= 1
      result.bindSt = #ret2 ~= 0
      result.balanceSt = ret.ret == 1
      result.isDeveloper = ret.isdeveloper
    end
    self:Log("GetLogoutStatus result", result)
    if func then
      func(result)
    end
  end
  
  ReqDeveloperBalance(resp)
end

function NewAccountService:ReqLogout(func, type, key, password)
  self:Log("ReqLogout", (type or "") .. "," .. (password or "") .. "," .. (key or ""))
  if AccountManager.write_off then
    local info = {}
    if AccountManager:isBindAccount() then
      if type == NewAccountHelper.LOGIN_OFF_PW_NUMBER then
        info.type = 1
        info.pwd = password
      else
        info.type = 2
        info.question, info.answer = tostring(key), password
      end
    end
    local code = AccountManager:write_off(info)
    if code == ErrorCode.OK then
      if func then
        func(true)
      end
    elseif func then
      func(false)
    end
  end
end

function NewAccountService:DelAccountData(selUin, funcSuc, funcFail)
  self:Log("DelAccountData selUin", selUin)
  local stringID = 773
  local env = get_game_env()
  if env == 10 then
  elseif NewLoginSystem_CheckMinihaoValid(tostring(selUin)) then
    selUin = getLongUin(selUin)
  else
    stringID = 6561
    if funcFail then
      funcFail(stringID)
    end
    return false
  end
  if AccountManager and AccountManager.del_uin_history then
    AccountManager:del_uin_history(selUin)
  end
  stringID = 3992
  local current, history = NewAccountHelper:GetLocalAccountData()
  if funcSuc then
    funcSuc(stringID, current, history)
  end
  self:Log("DelAccountData current", current)
  self:Log("DelAccountData history", history)
end

function NewAccountService:QQWechatBindOrUnBind(tag, feature, isInGame)
  self:Log("QQWechatBindOrUnBind", (tag or "") .. "," .. (feature or ""))
  local method = ""
  local bindType = ""
  local op = 1
  local bindfrom = ""
  local sdkLoginType = 1
  local from = ""
  isInGame = isInGame and 1 or 0
  if tag == NewAccountHelper.ACCOUNT_TAG_QQ then
    bindType = "qq"
    sdkLoginType = 1
  elseif tag == NewAccountHelper.ACCOUNT_TAG_WECHAT then
    bindType = "wechat"
    sdkLoginType = 2
  end
  if feature == NewAccountHelper.FEATURE_SUB_BIND then
    BindingOrUnbound = 1
    method = "bind"
    op = 1
    bindfrom = "bind"
    from = "Bind"
  elseif feature == NewAccountHelper.FEATURE_SUB_UNBIND then
    BindingOrUnbound = 2
    method = "bind"
    op = 0
    bindfrom = "bind"
    from = "UnBind"
  end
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
      method = method,
      type = bindType,
      op = op,
      bindfrom = bindfrom,
      source_open = bind_source
    }
    GetInst("UIManager"):Open("QQWeChatLoginPC", param)
  else
    SdkManager:sdkLogin(sdkLoginType)
  end
  GetInst("QQWeChatLoginManager"):SetLoginQQWeChatSdkUserData(method, from, isInGame)
  self:Log("QQWechatBindOrUnBind", (method or "") .. "," .. (bindType or "") .. "," .. tostring(op or 1) .. "," .. (bindfrom or "") .. "," .. tostring(sdkLoginType or 1) .. "," .. (from or "") .. "," .. tostring(isInGame or 0))
end

function NewAccountService:ModifyPassword(bFirst, infos)
  self:Log("ModifyPassword bFirst", bFirst)
  self:Log("ModifyPassword infos", infos)
  local code = ErrorCode.FAILED
  if not infos or not infos.uin then
    return code
  end
  infos.passwd = infos.passwd or ""
  if infos.value then
    infos.value = g_recharge_md5_related.md5sum(infos.value, #infos.value)
  end
  if bFirst then
    if AccountManager.passwd_set then
      code = AccountManager:passwd_set(infos.passwd, infos.key, infos.value)
    else
      self:Log("ModifyPassword AccountManager.passwd_set not exist!")
    end
  elseif AccountManager.passwd_by_code then
    code = AccountManager:passwd_by_code(infos.uin, infos.phone_or_email, infos.verify_code, infos.passwd, infos.key, infos.value)
  else
    self:Log("ModifyPassword AccountManager.passwd_by_code not exist!")
  end
  self:Log("ModifyPassword code", code or "")
  return code
end

_G.NewAccountService = NewAccountService:GetInst()
