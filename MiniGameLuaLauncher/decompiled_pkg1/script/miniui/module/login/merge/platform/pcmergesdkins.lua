print("\232\129\154\229\144\136\231\153\187\229\189\149 PCMergeSDKIns load start")
local PCMergeSDKIns = Class("PCMergeSDKIns", ClassList.BaseMergeSDKAdapter)

function PCMergeSDKIns:GetNativeAuthorInfo()
  return {
    mac = "NULL",
    mmodel = "SHARK+KSR-A0",
    unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJhY2NvdW50X251bSI6IkJMMjQ5ODY1MTU5ODc1NjE2Nzg3IiwibWVyZ2VfY2hhbm5lbF9pZCI6NzYwNjcxMSwidWRpZCI6ImNiYjQzMDljLTAwNGMtM2NkNy05NzU0LTY0NDY5N2JjMDkzMCIsImp0aSI6ImM0NTc3NzA4LWIwZWItNDc4Zi1iZjU1LWM2NzcwYTU0ODA2MSIsInN1YiI6ImtleV9zdWJqZWN0IiwiaWF0IjoxNjQ3MjMzNDI2LCJleHAiOjE2NDk5MTE4MjZ9.UzEhe7qbJu-JPnxRYTU4Uwfy6pJRDoOlLFCPVWg1WiI",
    udid = "cbb4309c-004c-3cd7-9754-644697bc0930",
    imei = "5572A99B9F6CCCF1E3D9AB6FA0261CC5",
    passwd = "BL249865159875616787",
    thirdUserNick = "penghanwo"
  }
end

function PCMergeSDKIns:MergeRegister(accountInfo)
  threadpool:work(function()
    threadpool:wait(1)
    local unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJhY2NvdW50X251bSI6IkRhMjgxMjI4OTM1MjE2NTQ1NzkzIiwibWVyZ2VfY2hhbm5lbF9pZCI6NzYwNjcxMSwidWRpZCI6IjVmMTBlZGFhLWY1YmItM2NhNS1iNjA4LWRlNGI5OGI2Y2Y5ZCIsImp0aSI6ImZjNjE1N2RlLTQ4ZDgtNDA4Ny04NTAzLWM5OTQ3OTk5NTdhMCIsInN1YiI6ImtleV9zdWJqZWN0IiwiaWF0IjoxNjUwNzg2OTkwLCJleHAiOjE2NTMzNzg5OTB9.5DojsPSwJMQBLqjPbCJqpPRvskPpX3srBwuqy_wZJnY"
    onAuthResult(MNWCode.CODE_REGISTER_ACCOUNT_SUC, unifiedToken)
    onAuthResult(0, unifiedToken)
  end)
end

function PCMergeSDKIns:SendIdentifyCode(mobileNumber, areaCode, codeType)
  threadpool:work(function()
    threadpool:wait(1)
    onAuthResult(MNWCode.CODE_PHONE_VER_CODE_SUC, "12345")
  end)
end

function PCMergeSDKIns:MergeQuickRegister()
  threadpool:work(function()
    threadpool:wait(1)
    local unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJhY2NvdW50X251bSI6IjMzNDMyMDUyMDY3MTk3NzQ3MyIsIm1lcmdlX2NoYW5uZWxfaWQiOjc2MDY3MTEsInVkaWQiOiIxNzNkMTQ1ZS1jZTRiLTNjZGQtODY2MC0wMjVlNTE3YTAzZGEiLCJqdGkiOiJkZWNkZmNiOS02NDE1LTQ4OTMtYTUzOS0xZDFmMzliMzJkNDgiLCJzdWIiOiJrZXlfc3ViamVjdCIsImlhdCI6MTY1NjkyMTU1MSwiZXhwIjoxNjU5NTk5OTUxfQ.l5jf3l1hMiv6_tOuhJrVTXwBEjUjHg742amScSKTQW4"
    local password = "c002b35c992697fba97963ab310d7c23"
    setJHPassWord(unifiedToken, "", password)
    threadpool:wait(0.5)
    onAuthResult(0, unifiedToken)
  end)
end

function PCMergeSDKIns:OldAccountLoginWithQuestion(account, question, answer)
end

function PCMergeSDKIns:OldAccountLoginWithPwd(account, pwd)
  threadpool:work(function()
    threadpool:wait(1)
    local unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJhY2NvdW50X251bSI6IjI5NDU3MzY2NDg5MzczMDgxNiIsIm1lcmdlX2NoYW5uZWxfaWQiOjc2MDY3MTEsInVkaWQiOiIxNzNkMTQ1ZS1jZTRiLTNjZGQtODY2MC0wMjVlNTE3YTAzZGEiLCJqdGkiOiJiYTQ0MWRiMi04MTRlLTQ1YmItYWI3Zi02YjkzN2ZlMDkwZGMiLCJzdWIiOiJrZXlfc3ViamVjdCIsImlhdCI6MTY1MjE3NzUzMSwiZXhwIjoxNjU0ODU1OTMxfQ.yH_cPF5-ysYFYQjYDkb15rrGUaZFzDkxdyTagfQJkt8"
    onAuthResult(0, unifiedToken)
  end)
end

function PCMergeSDKIns:MergeAccountLogin(account, pwd)
  threadpool:work(function()
    threadpool:wait(1)
    local unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJhY2NvdW50X251bSI6IkExMjM0NTY3ODkwIiwibWVyZ2VfY2hhbm5lbF9pZCI6NzYwNjcxMSwidWRpZCI6IjE3M2QxNDVlLWNlNGItM2NkZC04NjYwLTAyNWU1MTdhMDNkYSIsImp0aSI6IjQ3YmRlOTFkLTMwNmQtNGJlYi1hMGM1LWMzMGI0ZWY1ZGM5MSIsInN1YiI6ImtleV9zdWJqZWN0IiwiaWF0IjoxNjUyNDA5MjYxLCJleHAiOjE2NTUwODc2NjF9.wUs9_2tkjZVnkyrsxS3SpnjaAE2rXd2JdZPIBE-0lhk"
    onAuthResult(0, unifiedToken)
  end)
end

function PCMergeSDKIns:MergeMobileLogin(mobileInfo)
  threadpool:work(function()
    threadpool:wait(1)
    local unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJhY2NvdW50X251bSI6IjI5NjcxODEyNDg4NDc3OTAxMCIsIm1lcmdlX2NoYW5uZWxfaWQiOjc2MDY3MTEsInVkaWQiOiIxNzNkMTQ1ZS1jZTRiLTNjZGQtODY2MC0wMjVlNTE3YTAzZGEiLCJqdGkiOiIwNjZlZmI3Yi03ZjNjLTRkZjQtYjkwZi1iYjAxZTBkMDlhNzIiLCJzdWIiOiJrZXlfc3ViamVjdCIsImlhdCI6MTY1MjQxODM4MywiZXhwIjoxNjU1MDk2NzgzfQ.mzPLIm7gWOeuGTnwKbAfx2Hqqf_E4UQ3auImzQmrmQo"
    onAuthResult(0, unifiedToken)
  end)
end

function PCMergeSDKIns:MergeThirdAppLogin(thirdInfo)
  threadpool:work(function()
    threadpool:wait(1)
    local unifiedToken = ""
    if thirdInfo.appType == LoginManager.EThirdType.Google then
      unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJhY2NvdW50X251bSI6IjIwMTY0MDAzMDEyNTUzOTMyOSIsIm1lcmdlX2NoYW5uZWxfaWQiOjc2MDY3MTIsInVkaWQiOiIxNzNkMTQ1ZS1jZTRiLTNjZGQtODY2MC0wMjVlNTE3YTAzZGEiLCJqdGkiOiI1NDYyZmYzZi0wNTBmLTQ3MjktOTIxZS04OGRmNzUyOWVkY2UiLCJzdWIiOiJrZXlfc3ViamVjdCIsImlhdCI6MTY1NjY2OTYwMiwiZXhwIjoxNjU5MzQ4MDAyfQ.Jf_oSmnF-tbdinCu9Axf_De4o3gF1LUTZeribtDP2Uo"
    else
      unifiedToken = "eyJhbGciOiJIUzI1NiJ9.eyJhY2NvdW50X251bSI6IjEyNjM3ODI5NTk5NDI2MTUxNCIsIm1lcmdlX2NoYW5uZWxfaWQiOjc2MDY3MTAsInVkaWQiOiI1ZjEwZWRhYS1mNWJiLTNjYTUtYjYwOC1kZTRiOThiNmNmOWQiLCJqdGkiOiI0YzQ1Nzg0OS02NTM1LTRmOWQtYTUwMC1iODllNDYwOWUwYzAiLCJzdWIiOiJrZXlfc3ViamVjdCIsImlhdCI6MTY1MDc4NzA5NSwiZXhwIjoxNjUzMzc5MDk1fQ.5tS3zleFXTPqPCWJr-w5Ijo1K0wAtyBcPGmc7swHYFg"
    end
    onAuthResult(0, unifiedToken)
  end)
end

function PCMergeSDKIns:FirstTimeToSetPassword(userId, password)
  threadpool:work(function()
    threadpool:wait(1)
    onAuthResult(MNWCode.CODE_REST_PASSWORD_SUC, "")
  end)
end

function PCMergeSDKIns:ResetPasswordByUin(email, password)
  threadpool:work(function()
    threadpool:wait(1)
    onAuthResult(MNWCode.CODE_REST_PASSWORD_SUC, "")
  end)
end

function PCMergeSDKIns:ConfirmEmailResetPwd(email, verCode)
  threadpool:work(function()
    threadpool:wait(0.5)
    onAuthResult(MNWCode.CODE_VERIFY_CODE_SUC, "")
  end)
end

function PCMergeSDKIns:MergeLogout(uin)
  threadpool:work(function()
    threadpool:wait(0.5)
    onAuthResult(MNWCode.CODE_LOGOUT_SUCCESS, "")
    onLogoutResult("success")
  end)
end

function PCMergeSDKIns:SendMobileBindingVerCode(userId, mobileNumber, areaCode, operateType)
  threadpool:work(function()
    threadpool:wait(1)
    onAuthResult(MNWCode.CODE_PHONE_VER_CODE_SUC, "12345")
  end)
end

function PCMergeSDKIns:SendEmailBindingVerCode(userId, email, operateType)
  threadpool:work(function()
    threadpool:wait(1)
    onAuthResult(MNWCode.CODE_PHONE_VER_CODE_SUC, "12345")
  end)
end

function PCMergeSDKIns:SendEmailResetPwdVerCode(email, uin)
  threadpool:work(function()
    threadpool:wait(1)
    onAuthResult(MNWCode.CODE_PHONE_VER_CODE_SUC, "12345")
  end)
end

function PCMergeSDKIns:BindNonThirdAccount(userId, bindOrUnbindType, vCode)
  local code = -1
  if EBindOrUnbindType.Bind_Email == bindOrUnbindType then
    code = MNWCode.CODE_EMAIL_BIND_SUC
  elseif EBindOrUnbindType.UnBind_Email == bindOrUnbindType then
    code = MNWCode.CODE_EMAIL_UNBIND_SUC
  elseif EBindOrUnbindType.Bind_Phone == bindOrUnbindType then
    code = MNWCode.CODE_PHONE_BIND_SUC
  elseif EBindOrUnbindType.UnBind_Phone == bindOrUnbindType then
    code = MNWCode.CODE_PHONE_UNBIND_SUC
  end
  threadpool:work(function()
    threadpool:wait(0.5)
    onAuthResult(code, "")
  end)
end

function PCMergeSDKIns:BindThirdAccount(userId, appType)
  threadpool:work(function()
    threadpool:wait(0.5)
    onAuthResult(MNWCode.CODE_BIND_SUC, "")
  end)
end

function PCMergeSDKIns:UnBindThirdAccount(userId, appType)
  threadpool:work(function()
    threadpool:wait(0.5)
    onAuthResult(MNWCode.CODE_UNBIND_SUC, "")
  end)
end

function PCMergeSDKIns:QueryAccountBinding(userId)
  do return end
  threadpool:work(function()
    threadpool:wait(0.5)
    local resultMsg = {
      setThirdInfos = false,
      thirdInfos = {
        {
          mergeChannelId = -2,
          isBind = true,
          accountNum = "296718124884779010",
          thirdUserName = "852#142536"
        }
      }
    }
    local data = {
      resultMsg = JSON:encode(resultMsg)
    }
    local result = JSON:encode(data)
    onAuthResult(MNWCode.CODE_QUERY_ACCOUNT_BIND_SUC, result)
  end)
end

print("\232\129\154\229\144\136\231\153\187\229\189\149 PCMergeSDKIns load finish")
