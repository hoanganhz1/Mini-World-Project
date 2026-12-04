local FcmSwitch = true
RealNameAuthSwitch = true
ForceRealNameAuthSwitch = false
local FcmRate = 100
local t_fcmDatas = {}
local LastTotalOnlineTime = 0
local IsAdult = false
CheckFcmAccount = false
sdkRealNameFlag = false

function LoadAntiAddictionFile()
  local fcmDatas = container:load_from_file("fcm")
  if fcmDatas then
    local uin = AccountManager:getUin()
    for i = 1, #fcmDatas do
      table.insert(t_fcmDatas, fcmDatas[i])
      if uin == fcmDatas[i].uin then
        LastTotalOnlineTime = fcmDatas[i].totalOnlineTime
      end
    end
  end
end

function SaveAntiAddictionFile()
  local fcmDatas = {}
  local hasUin = false
  local uin = AccountManager:getUin()
  for i = 1, #t_fcmDatas do
    if t_fcmDatas[i].uin == uin then
      hasUin = true
      if AccountManager.get_time_since_online then
        t_fcmDatas[i].totalOnlineTime = LastTotalOnlineTime + AccountManager:get_time_since_online()
      else
        t_fcmDatas[i].totalOnlineTime = LastTotalOnlineTime
      end
      t_fcmDatas[i].saveTime = AccountManager:getSvrTime()
    end
    table.insert(fcmDatas, t_fcmDatas[i])
  end
  if not hasUin then
    local onlineTime = 0
    if AccountManager.get_time_since_online then
      onlineTime = AccountManager:get_time_since_online()
    end
    table.insert(t_fcmDatas, {
      uin = uin,
      totalOnlineTime = onlineTime,
      totalOfflineTime = 0,
      saveTime = AccountManager:getSvrTime()
    })
    table.insert(fcmDatas, {
      uin = uin,
      totalOnlineTime = onlineTime,
      totalOfflineTime = 0,
      saveTime = AccountManager:getSvrTime()
    })
  end
  container:save_to_file("fcm", fcmDatas)
end

function CountOfflineTime()
end

LoginSuccess = false
SendPackageTime = 0
ReceiveRoomPakcageTime = 0
ReceiveFriendPakcageTime = 0

function SendPackageForTestOverseasNetworkDelay()
  LoginSuccess = true
  Log("keke SendPackageForTestOverseasNetworkDelay")
  local roomip = ""
  local friendip = ""
  if ClientDnsMgr:getInstance().getResolveDnsFriendip and ClientDnsMgr:getInstance().getResolveDnsRoomip then
    roomip = ClientDnsMgr:getInstance():getResolveDnsRoomip()
    friendip = ClientDnsMgr:getInstance():getResolveDnsFriendip()
  else
    Log("getResolveDnsFriendip and getResolveDnsRoomip is nil")
  end
  if get_game_env() >= 10 then
    roomip = ClientUrl:GetUrlString("RoomHostHttp")
  end
  if GetClientInfo():GetAppId() > 300 and roomip ~= "" and friendip ~= "" then
    local friend_url = "http://" .. friendip .. ":8280/server/friend?cmd=ping_server"
    local room_url = roomip .. "/server/room?cmd=ping_server"
    SendPackageTime = threadpool:msec()
    ns_http.func.rpc_string_raw(room_url, ReceiveRoomPackageCallback, nil, nil)
    ns_http.func.rpc_string_raw(friend_url, ReceiveFriendPackageCallback, nil, nil)
    Log("send http request to servers  time=" .. SendPackageTime)
  else
    Log("Send http request failed")
  end
end

function ReceiveRoomPackageCallback(retstr)
  Log("ReceiveRoomPackage")
  local ret = JSON:decode(retstr)
  if ret and ret.result == 0 then
    Log("ReceiveRoomPackage Success")
    ReceiveRoomPakcageTime = threadpool:msec()
  else
    Log("ReceiveRoomPackage Failed")
  end
end

function ReceiveFriendPackageCallback(retstr)
  Log("ReceiveFriendPackage")
  local ret = JSON:decode(retstr)
  if ret and ret.result == 0 then
    Log("ReceiveFriendPakcage Success")
    ReceiveFriendPakcageTime = threadpool:msec()
  else
    Log("ReceiveFriendPakcage Failed")
  end
end

function OnLoginAccountSvrSuccess()
  if GetClientInfo():GetAppId() > 300 then
    SendPackageForTestOverseasNetworkDelay()
  end
  local guideStep = GetGuideStep()
  print(" OnLoginAccountSvrSuccess() guideStep = " .. tostring(guideStep))
  if not getglobal("SelectRoleFrame"):IsShown() then
    if 0 == GetNetworkState() then
      print("\230\178\161\231\189\145\231\187\156:")
    else
      CheckFcmAccountAudit("OnLoginAccountSvrSuccess")
    end
  else
    CheckFcmAccount = true
  end
  if RunTeamupFun then
    RunTeamupFun()
  end
end

function CheckFcmAccountAudit(callScene)
  if AccountManager.get_antiaddiction_def then
    local def = AccountManager:get_antiaddiction_def()
    if def then
      if def.AntiAddiction then
        FcmSwitch = def.AntiAddiction == 1
      else
        FcmSwitch = true
      end
      if def.Auth then
        RealNameAuthSwitch = def.Auth > 0
      else
        RealNameAuthSwitch = true
      end
      if def.ForceAuth then
        ForceRealNameAuthSwitch = def.ForceAuth == 2
      else
        ForceRealNameAuthSwitch = true
      end
    end
  end
  if not guideStep or guideStep == 0 then
    UpdateRealNameAuthFrameState(callScene)
  end
  if isSdkRealName() then
    GetClientInfo():setAdult(true)
    FcmSwitch = true
  else
    UpdateAdultState()
  end
  if not IsAdult then
    if next(t_fcmDatas) == nil then
      LoadAntiAddictionFile()
    end
    CountOfflineTime()
    SaveAntiAddictionFile()
  end
  CountFcmRate()
end

function UpdateRealNameAuthFrameState(callScene)
  HideIdentityNameAuthFrame()
  if isEducationalVersion == false then
    local idCardInfo = AccountManager:idcard_info()
    local state = AccountManager:realname_state()
    if isSdkRealName() then
      SdkManager:sdkRealNameAuth()
    elseif (state == 0 or state == 2) and RealNameAuthSwitch then
      if callScene then
        if callScene == "LobbyFrame_OnShow" then
          IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.firstIntoArchive)
        elseif callScene == "OnLoginAccountSvrSuccess" then
          IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.firstInGame)
        elseif callScene == "NoviceGuideEndFrameStarBtn_OnClick" then
          IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.noviceGuidanceEnd)
        end
      end
      if callScene == "OnLoginAccountSvrSuccess" then
        DoRealNameAuthWithCheck(function()
          local adsType = RealNameFunc:isShowIdentityNameAuth(1)
          ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType)
        end)
      elseif callScene == "NoviceGuideEndFrameStarBtn_OnClick" then
      elseif callScene == "LobbyFrame_OnShow" then
        local adsType = RealNameFunc:isShowIdentityNameAuth(2)
        ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType)
      else
        ShowIdentityNameAuthFrame()
      end
    end
  end
end

function UpdateAdultState()
  local idCardInfo = AccountManager:idcard_info()
  IsAdult = false
  if FcmSwitch then
    if AccountManager:realname_state() == 1 and idCardInfo and idCardInfo.age and idCardInfo.age >= 18 then
      IsAdult = true
    end
  else
    IsAdult = true
  end
  GetClientInfo():setAdult(IsAdult)
end

function sdkRealNameCallback(age)
  if 18 <= age then
    IsAdult = true
    FcmSwitch = false
  else
    IsAdult = false
  end
  GetClientInfo():setAdult(IsAdult)
  CountFcmRate()
  sdkRealNameFlag = true
end

function CountFcmRate()
  if not UseTpRealNameAuth() then
    if not IsAdult then
      local time = GetTimeOnline()
      if 10800 < time then
        SetFcmRate(0)
      else
        SetFcmRate(100)
      end
    else
      SetFcmRate(100)
    end
  end
end

function GetFcmRate()
  return 100
end

function SetFcmRate(rate)
  FcmRate = rate
  GetClientInfo():setFcmRate(rate)
end

function GetTimeOnline()
  if UseTpRealNameAuth() then
    return GetClientInfo():timeAntiaddictionStartup()
  elseif AccountManager.get_time_since_online then
    local t = LastTotalOnlineTime + AccountManager:get_time_since_online()
    return t
  else
    return 0
  end
end

function isSdkRealName()
  return false
end
