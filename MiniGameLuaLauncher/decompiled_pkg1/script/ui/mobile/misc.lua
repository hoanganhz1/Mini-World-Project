local antiAddictionState = 0
local LastSaveFileTime = 0

function UpdateAntiAddiction()
  if GetTimeOnline == nil then
    return
  end
  local t = GetTimeOnline()
  local hour = 3600
  if not UseTpRealNameAuth() then
    if LastSaveFileTime == 0 then
      LastSaveFileTime = os.time()
    end
    if 0 < t and os.time() - LastSaveFileTime > 5 then
      UpdateAdultState()
      LastSaveFileTime = os.time()
      SaveAntiAddictionFile()
      if isSdkRealName() then
        SdkManager:sdkRealNameAuth()
      end
    end
  end
  if antiAddictionState == 0 then
    if t > 1 * hour then
      ShowAntiAddictionMsg(GetS(3690))
      antiAddictionState = 1
    end
  elseif antiAddictionState == 1 then
    if t > 2 * hour then
      ShowAntiAddictionMsg(GetS(4521))
      antiAddictionState = 2
    end
  elseif antiAddictionState == 2 then
    if t > 3 * hour then
      ShowAntiAddictionMsg(GetS(3691))
      antiAddictionState = 3
    end
  elseif antiAddictionState == 3 then
    if t > 3 * hour + 20 then
      ShowAntiAddictionMsg(GetS(3692))
      antiAddictionState = 4
      SetFcmRate(0)
    end
  elseif 4 <= antiAddictionState and t > 3 * hour + 20 + (antiAddictionState - 3) * 15 * 60 then
    ShowAntiAddictionMsg(GetS(3692))
    antiAddictionState = antiAddictionState + 1
  end
end

function ShowAntiAddictionMsg(msg)
  do return end
  if gIsSingleGame then
    return
  end
  local isSdkRealName = isSdkRealName()
  if isSdkRealName then
    SdkManager:sdkRealNameAuth()
    if not sdkRealNameFlag then
      return
    end
  end
  getglobal("AntiAddictMsgFrame"):Show()
  getglobal("AntiAddictMsgFrameDesc"):SetText(msg, 61, 69, 70)
end

function AntiAddictMsgFrameCenterBtn_OnClick()
  getglobal("AntiAddictMsgFrame"):Hide()
end

function AntiAddictMsgFrame_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("AntiAddictMsgFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function AntiAddictMsgFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("AntiAddictMsgFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end
