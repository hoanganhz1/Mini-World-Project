print("\232\129\154\229\144\136\231\153\187\229\189\149 AndroidMergeSDKIns load start")
local AndroidMergeSDKIns = Class("AndroidMergeSDKIns", ClassList.BaseMergeSDKAdapter)

function AndroidMergeSDKIns:GetNativeAuthorInfo()
  local author_info = {}
  local filePath, method
  local apiId = GetClientInfo():getApiId()
  if apiId == 310 then
    filePath = "org/appplay/platformsdk/TMobileSDK"
    method = "sendRealNameData"
  elseif apiId == 303 then
    filePath = "org/appplay/platformsdk/GoogleSDK"
    method = "sendRealNameData"
  else
    DebugMergePrint("wrong apiId:" .. apiId)
  end
  local info_str = InvocationBuilder():setClassName(filePath):setMethodName(method):setSignature("()Ljava/lang/String;"):build():invokeStatic():getString()
  if info_str then
    local info_json = JSON:decode(info_str)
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
  end
  return author_info
end

function AndroidMergeSDKIns:MergeRegister(accountInfo)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "registerAccount"
  InvocationBuilder():setClassName(filePath):setMethodName(method):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):addString(tostring(accountInfo.account)):addString(tostring(accountInfo.password)):build():invokeStatic()
end

function AndroidMergeSDKIns:SendIdentifyCode(mobileNumber, areaCode, codeType)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "getIdentifyCode"
  InvocationBuilder():setClassName(filePath):setMethodName(method):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):addString(tostring(mobileNumber)):addString(tostring(areaCode or "")):addString(tostring(codeType)):build():invokeStatic()
end

function AndroidMergeSDKIns:MergeQuickRegister()
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "quickRegister"
  InvocationBuilder():setClassName(filePath):setMethodName(method):setSignature("()V"):build():invokeStatic()
end

function AndroidMergeSDKIns:OldAccountLoginWithQuestion(account, question, answer)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "loginOldAccountByWord"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(account)):addString(tostring(question)):addString(tostring(answer)):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:OldAccountLoginWithPwd(account, pwd)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "loginOldAccountByPwd"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(account)):addString(tostring(pwd)):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:MergeAccountLogin(account, pwd)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "accountLogin"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(account)):addString(tostring(pwd)):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:MergeMobileLogin(mobileInfo)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "mobileLogin"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(mobileInfo.mobile)):addString(tostring(mobileInfo.verifyCode)):addString(tostring(mobileInfo.areaCode)):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:MergeThirdAppLogin(thirdInfo)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "thirdLogin"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(thirdInfo.appType)):setSignature("(Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:MergeLogout(uin)
  DebugMergePrint("\231\153\187\229\135\186uin=", uin)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "Logout"
  InvocationBuilder():setClassName(filePath):setMethodName(method):setSignature("()V"):build():invokeStatic()
end

function AndroidMergeSDKIns:SendMobileBindingVerCode(userId, mobileNumber, areaCode, operateType)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "getBindAccountVercode"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(userId)):addString(operateType):addString(tostring(mobileNumber)):addString(tostring(areaCode)):addString(""):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:SendEmailBindingVerCode(userId, email, operateType)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "getBindAccountVercode"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(userId)):addString(operateType):addString(""):addString(""):addString(tostring(email)):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:SendEmailResetPwdVerCode(email, uin)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "sendResetByUinVCode"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(uin):addString(email):addString(2):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:ConfirmEmailResetPwd(email, verCode)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "resetUinPWVerify"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(""):addString(email):addString(verCode):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:QueryAccountBinding(userId)
  DebugMergePrint("QueryAccountBinding userId=", userId)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "queryAccountBind"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(userId)):setSignature("(Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:BindNonThirdAccount(userId, bindOrUnbindType, vCode)
  DebugMergePrint("userId=", userId, "bindOrUnbindType=", bindOrUnbindType, ",vCode=", vCode)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "bindOrUnbindAccount"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(userId)):addString(tostring(bindOrUnbindType)):addString(tostring(vCode)):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:BindThirdAccount(userId, appType)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "thirdAccountBind"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(appType)):addString(tostring(userId)):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:UnBindThirdAccount(userId, appType)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "thirdUnBindAccount"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(appType)):addString(tostring(userId)):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:FirstTimeToSetPassword(userId, password)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "quickRegSetPW"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(tostring(userId)):addString(tostring(password)):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:ResetPasswordByUin(email, password)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "resetUinPassword"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(""):addString(email):addString(password):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):build():invokeStatic()
end

function AndroidMergeSDKIns:InitMergeCommonParams(params)
  local filePath = "org/appplay/lib/GameBaseActivity"
  local method = "initMergeCommonParams"
  InvocationBuilder():setClassName(filePath):setMethodName(method):addString(params):setSignature("(Ljava/lang/String;)V"):build():invokeStatic()
end

print("\232\129\154\229\144\136\231\153\187\229\189\149 AndroidMergeSDKIns load finish")
