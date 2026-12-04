VerifyCode = {
  CheckType = {PHONE_SENDCHECK = 1, EMAIL_SENDCHECK = 2}
}

function PhoneVerifyCodeCheckFrame(callback, ...)
  if gIsSingleGame then
    return
  end
  if IsOverseasVer() or isAbroadEvn() then
    return
  end
  local hasBindedPhone = AccountManager:hasBindedPhone()
  if 1 ~= hasBindedPhone then
    return
  end
  GetInst("UIManager"):Open("VerifyCode")
  GetInst("UIManager"):GetCtrl("VerifyCode"):SetCheckType(VerifyCode.CheckType.PHONE_SENDCHECK)
  GetInst("UIManager"):GetCtrl("VerifyCode"):Refresh()
  GetInst("UIManager"):GetCtrl("VerifyCode"):SetCallBack(callback, ...)
end

function OverseasVerifyCodeCheckFrame()
  if gIsSingleGame then
    return
  end
  local hasBindedEmail = AccountManager:hasBindedEmail()
  if 1 ~= hasBindedEmail then
    return
  end
  GetInst("UIManager"):Open("VerifyCode")
  GetInst("UIManager"):GetCtrl("VerifyCode"):SetCheckType(VerifyCode.CheckType.EMAIL_SENDCHECK)
  GetInst("UIManager"):GetCtrl("VerifyCode"):Refresh()
  GetInst("UIManager"):GetCtrl("VerifyCode"):SetCallBack()
end
