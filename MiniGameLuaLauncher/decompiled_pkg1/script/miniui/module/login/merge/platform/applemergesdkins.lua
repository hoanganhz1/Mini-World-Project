print("\232\129\154\229\144\136\231\153\187\229\189\149 AppleMergeSDKIns load start")
local AppleMergeSDKIns = Class("AppleMergeSDKIns", ClassList.BaseMergeSDKAdapter)

function AppleMergeSDKIns:InitMergeCommonParams(params)
  luaoc.callStaticMethod("AppleLoginManager", "initLoginParams", {params = params})
end

function AppleMergeSDKIns:GetNativeAuthorInfo()
  return self.authorInfo or {}
end

function AppleMergeSDKIns:SetNativeAuthorInfo(authorInfo)
  local author_info = {}
  local info_json = JSON:decode(authorInfo)
  if info_json then
    author_info.mac = info_json.mac
    author_info.imei = info_json.imei
    author_info.mmodel = ns_http.func.url_encode(info_json.model)
    author_info.udid = info_json.udid
    author_info.userId = info_json.userId
    author_info.thirdUserName = info_json.thirdUserName
    author_info.thirdUserNick = info_json.thirdUserNick
  else
    DebugMergePrint("info_json\232\189\172\230\141\162\229\164\177\232\180\165")
  end
  DebugMergePrint("\229\142\159\231\148\159\228\191\161\230\129\175: author_info=", author_info, ",info_str=", authorInfo)
  self.authorInfo = author_info
end

function AppleMergeSDKIns:MergeRegister(accountInfo)
  luaoc.callStaticMethod("AppleLoginManager", "registerAccount", {
    account = tostring(accountInfo.account),
    password = tostring(accountInfo.password)
  })
end

function AppleMergeSDKIns:SendIdentifyCode(mobileNumber, areaCode, codeType)
  luaoc.callStaticMethod("AppleLoginManager", "getIdentifyCode", {
    account = tostring(mobileNumber),
    areaCode = tostring(areaCode or ""),
    codeType = tostring(codeType)
  })
end

function AppleMergeSDKIns:MergeQuickRegister()
  luaoc.callStaticMethod("AppleLoginManager", "quickRegister", {})
end

function AppleMergeSDKIns:OldAccountLoginWithQuestion(account, question, answer)
  luaoc.callStaticMethod("AppleLoginManager", "loginWithQA", {
    uin = tostring(account),
    question = tostring(question),
    answer = tostring(answer)
  })
end

function AppleMergeSDKIns:OldAccountLoginWithPwd(account, pwd)
  luaoc.callStaticMethod("AppleLoginManager", "loginWithUin", {
    uin = tostring(account),
    password = tostring(pwd)
  })
end

function AppleMergeSDKIns:MergeAccountLogin(account, pwd)
  luaoc.callStaticMethod("AppleLoginManager", "mergeAccountLogin", {
    userId = tostring(account),
    password = tostring(pwd)
  })
end

function AppleMergeSDKIns:MergeMobileLogin(mobileInfo)
  luaoc.callStaticMethod("AppleLoginManager", "loginWithSms", {
    phone = tostring(mobileInfo.mobile),
    verifyCode = tostring(mobileInfo.verifyCode),
    areaCode = tostring(mobileInfo.areaCode)
  })
end

function AppleMergeSDKIns:MergeThirdAppLogin(thirdInfo)
  luaoc.callStaticMethod("AppleLoginManager", "thirdLogin", {
    appType = tostring(thirdInfo.appType)
  })
end

function AppleMergeSDKIns:MergeLogout(uin)
  luaoc.callStaticMethod("AppleLoginManager", "logout", {})
end

function AppleMergeSDKIns:SendMobileBindingVerCode(userId, mobileNumber, areaCode, operateType)
  if operateType == EBindAccountVerCodeType.Get_Bind_Phone_Vcode then
    luaoc.callStaticMethod("AppleLoginManager", "sendBindPhoneVerifyCode", {
      userId = tostring(userId),
      phone = tostring(mobileNumber),
      areaCode = tostring(areaCode)
    })
  else
    luaoc.callStaticMethod("AppleLoginManager", "sendUnBindPhoneVerifyCode", {
      userId = tostring(userId),
      phone = tostring(mobileNumber),
      areaCode = tostring(areaCode)
    })
  end
end

function AppleMergeSDKIns:SendEmailBindingVerCode(userId, email, operateType)
  if operateType == EBindAccountVerCodeType.Get_Bind_Email_Vcode then
    luaoc.callStaticMethod("AppleLoginManager", "sendBindEmailVerifyCode", {
      userId = tostring(userId),
      email = tostring(email)
    })
  else
    luaoc.callStaticMethod("AppleLoginManager", "sendUnBindEmailVerifyCode", {
      userId = tostring(userId),
      email = tostring(email)
    })
  end
end

function AppleMergeSDKIns:SendEmailResetPwdVerCode(email, uin)
  luaoc.callStaticMethod("AppleLoginManager", "sendResetVerifyCodeWithUin", {
    uin = tostring(uin),
    email = tostring(email)
  })
end

function AppleMergeSDKIns:ConfirmEmailResetPwd(email, verCode)
  luaoc.callStaticMethod("AppleLoginManager", "resetUinPWVerify", {
    uin = "",
    email = tostring(email),
    verifyCode = tostring(verCode)
  })
end

function AppleMergeSDKIns:QueryAccountBinding(userId)
  luaoc.callStaticMethod("AppleLoginManager", "queryAccountBind", {
    userId = tostring(userId)
  })
end

function AppleMergeSDKIns:BindNonThirdAccount(userId, bindOrUnbindType, vCode)
  if bindOrUnbindType == EBindOrUnbindType.Bind_Email then
    luaoc.callStaticMethod("AppleLoginManager", "bindEmail", {
      userId = tostring(userId),
      verifyCode = tostring(vCode)
    })
  elseif bindOrUnbindType == EBindOrUnbindType.UnBind_Email then
    luaoc.callStaticMethod("AppleLoginManager", "unbindEmail", {
      userId = tostring(userId),
      verifyCode = tostring(vCode)
    })
  elseif bindOrUnbindType == EBindOrUnbindType.Bind_Phone then
    luaoc.callStaticMethod("AppleLoginManager", "bindPhone", {
      userId = tostring(userId),
      verifyCode = tostring(vCode)
    })
  elseif bindOrUnbindType == EBindOrUnbindType.UnBind_Phone then
    luaoc.callStaticMethod("AppleLoginManager", "unbindPhone", {
      userId = tostring(userId),
      verifyCode = tostring(vCode)
    })
  end
end

function AppleMergeSDKIns:BindThirdAccount(userId, appType)
  luaoc.callStaticMethod("AppleLoginManager", "thirdAccountBind", {
    userId = tostring(userId),
    appType = tostring(appType)
  })
end

function AppleMergeSDKIns:UnBindThirdAccount(userId, appType)
  luaoc.callStaticMethod("AppleLoginManager", "thirdUnBindAccount", {
    userId = tostring(userId),
    appType = tostring(appType)
  })
end

function AppleMergeSDKIns:FirstTimeToSetPassword(userId, password)
  luaoc.callStaticMethod("AppleLoginManager", "quickRegSetPW", {
    userId = tostring(userId),
    password = tostring(password)
  })
end

function AppleMergeSDKIns:ResetPasswordByUin(email, password)
  luaoc.callStaticMethod("AppleLoginManager", "resetUinPassword", {
    uin = "",
    email = tostring(email),
    password = tostring(password)
  })
end

print("\232\129\154\229\144\136\231\153\187\229\189\149 AppleMergeSDKIns load finish")
