print("\232\129\154\229\144\136\231\153\187\229\189\149 BaseMergeSDKAdapter load start")
local BaseMergeSDKAdapter = Class("BaseMergeSDKAdapter")

function BaseMergeSDKAdapter:GetNativeAuthorInfo()
end

function BaseMergeSDKAdapter:MergeRegister(accountInfo)
end

function BaseMergeSDKAdapter:MergeLogin(accountInfo)
  if not accountInfo then
    return
  end
  if not accountInfo.accountType then
    accountInfo.accountType = LoginManager.EAccountType.MiniUin
  end
  local pwdType = accountInfo.password and 0 or 1
  local accountType = accountInfo.accountType
  if accountType == LoginManager.EAccountType.MiniUin or accountType == LoginManager.EAccountType.Email then
    if pwdType == 0 then
      DebugMergePrint("\232\191\183\228\189\160\229\143\183/\233\130\174\231\174\177-\229\175\134\231\160\129\231\153\187\229\189\149", accountInfo)
      self:OldAccountLoginWithPwd(accountInfo.account, accountInfo.password)
    else
      DebugMergePrint("\232\191\183\228\189\160\229\143\183/\233\130\174\231\174\177-\233\151\174\233\162\152\231\173\148\230\161\136\231\153\187\229\189\149", accountInfo)
      self:OldAccountLoginWithQuestion(accountInfo.account, accountInfo.question.questionId, accountInfo.question.answer)
    end
  elseif accountType == LoginManager.EAccountType.Merge then
    if pwdType == 0 then
      DebugMergePrint("\232\129\154\229\144\136\232\180\166\229\143\183-\229\175\134\231\160\129\231\153\187\229\189\149", accountInfo)
      self:MergeAccountLogin(accountInfo.account, accountInfo.password)
    else
      self:MergeAccountLogin(accountInfo.account, "xxxxxx")
    end
  elseif accountType == LoginManager.EAccountType.Mobile then
    DebugMergePrint("\230\137\139\230\156\186-\233\170\140\232\175\129\231\160\129\231\153\187\229\189\149", accountInfo.mobileInfo)
    self:MergeMobileLogin(accountInfo.mobileInfo)
  elseif accountType == LoginManager.EAccountType.Third then
    DebugMergePrint("\231\172\172\228\184\137\230\150\185-\230\142\136\230\157\131\231\153\187\229\189\149", accountInfo.thirdAppInfo)
    self:MergeThirdAppLogin(accountInfo.thirdAppInfo)
  end
end

function BaseMergeSDKAdapter:SendIdentifyCode(mobileNumber, areaCode, codeType)
end

function BaseMergeSDKAdapter:MergeQuickRegister()
end

function BaseMergeSDKAdapter:OldAccountLoginWithQuestion(account, question, answer)
end

function BaseMergeSDKAdapter:OldAccountLoginWithPwd(account, pwd)
end

function BaseMergeSDKAdapter:MergeAccountLogin(account, pwd)
end

function BaseMergeSDKAdapter:MergeMobileLogin(mobileInfo)
end

function BaseMergeSDKAdapter:MergeThirdAppLogin(thirdAppInfo)
end

function BaseMergeSDKAdapter:MergeLogout(uin)
  DebugMergePrint("\231\153\187\229\135\186uin=", uin)
end

function BaseMergeSDKAdapter:SendMobileBindingVerCode(userId, mobileNumber, areaCode, operateType)
end

function BaseMergeSDKAdapter:SendEmailBindingVerCode(userId, email, operateType)
end

function BaseMergeSDKAdapter:SendEmailResetPwdVerCode(email, uin)
end

function BaseMergeSDKAdapter:ConfirmEmailResetPwd(email, verCode)
end

function BaseMergeSDKAdapter:QueryAccountBinding(userId)
end

function BaseMergeSDKAdapter:BindNonThirdAccount(userId, bindOrUnbindType, vCode)
end

function BaseMergeSDKAdapter:BindThirdAccount(userId)
end

function BaseMergeSDKAdapter:UnBindThirdAccount(userId)
end

function BaseMergeSDKAdapter:FirstTimeToSetPassword(userId, password)
end

function BaseMergeSDKAdapter:ResetPasswordByUin(email, password)
end

function BaseMergeSDKAdapter:InitMergeCommonParams(params)
end

print("\232\129\154\229\144\136\231\153\187\229\189\149 BaseMergeSDKAdapter load finish")
