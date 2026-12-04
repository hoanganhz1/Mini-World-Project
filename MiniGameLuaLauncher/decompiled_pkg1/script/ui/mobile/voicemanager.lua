voiceManager = {
  UIForbidOtherMemberCallback,
  IsLocalOperateMacAndSpeaker = false,
  IsSetFilterFlag = false,
  YouMeSpeechBeginTime = 0
}
local GYouMeSpeechUsageBeginTime = 0
local GYouMeIsRoomOwner = 1
local GYouMeVoiceLimitCheckHandle

function OnVoiceJoinRoom(code)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  voiceManager.YouMeSpeechBeginTime = 0
  if code ~= YOUME_EVENT_JOIN_OK then
    ShowGameTips(GetS(3675, code))
    YouMeVoiceMgr:JoinChanelFail()
  elseif ClientCurGame and ClientCurGame:isInGame() then
    YouMeVoiceMgr:JoinChanelSuccess()
    if 0 < AccountManager:getMultiPlayer() then
      if YouMeVoiceMgr and IsNationalVoice() and IsRoomOwner() then
        YouMeVoiceMgr:changeNationalRole(YOUME_USER_HOST)
      end
      SetAllForbidSpeakerBtnStatus()
      SetGVoiceBtnState()
      if not RoomInteractiveData.waitSwitchVoiceRoom then
        if RoomInteractiveData:IsSocialHallRoom() then
          ShowGameTips(GetS(55585))
        else
          ShowGameTips(GetS(3676, code))
        end
      end
      getglobal("GVoiceJoinRoomBtn"):Hide()
      RoomInteractiveData.magicVoiceIndex = 1
      if not GetClientInfo():isPC() then
        YouMeVoiceMgr:setMagicVoiceEnable(false)
      end
      RoomInteractiveData.VoiceOpenMicTimeStamp = 0
      RoomInteractiveData.VoiceOpenMicTotalTime = 0
      
      local function tick_func()
        if not checkCanOpenMicAndSpeaker() then
          if GYouMeVoiceLimitCheckHandle then
            threadpool:kick(GYouMeVoiceLimitCheckHandle)
            GYouMeVoiceLimitCheckHandle = nil
          end
          if GetIWorldConfig():getGameData("micswitch") ~= 0 then
            YouMeVoiceMgr:setMicrophoneMute(true)
          end
        end
      end
      
      local function finish_func()
        if GYouMeVoiceLimitCheckHandle then
          threadpool:kick(GYouMeVoiceLimitCheckHandle)
          GYouMeVoiceLimitCheckHandle = nil
        end
        if GetIWorldConfig():getGameData("micswitch") ~= 0 then
          YouMeVoiceMgr:setMicrophoneMute(true)
        end
      end
      
      if GYouMeVoiceLimitCheckHandle then
        threadpool:kick(GYouMeVoiceLimitCheckHandle)
        GYouMeVoiceLimitCheckHandle = nil
      end
      if ns_version and ns_version.yume_voice_limit_rule_open == 1 then
        local limitCheck = true
        local ApiID = LuaInterface:getApiId()
        if ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule then
          local apiid_no = ns_version.limit_rule_login.limit_rule.apiid_no or {}
          for i = 1, #apiid_no do
            if apiid_no[i] == ApiID then
              limitCheck = false
              break
            end
          end
        end
        if limitCheck then
          GYouMeVoiceLimitCheckHandle = threadpool:timer(2592000, 10, tick_func, finish_func)
        end
      end
    end
    statisticsGameEvent(802)
    local isRoomOw = IsRoomOwner() and 1 or 2
    GYouMeIsRoomOwner = isRoomOw
    statisticsGameEvent(53002, "%s", "MicSwitchOnClick", "%d", isRoomOw)
    GYouMeSpeechUsageBeginTime = os.time()
    voiceManager.YouMeSpeechBeginTime = os.time()
  elseif not YouMeVoiceMgr:GetIsTeam() then
    YouMeVoiceMgr:QuitAllRoom()
  end
  if getglobal("RoomUIFrameSet"):IsShown() then
    UpdateRoomSetVoiceInfo()
    RoomUIFrameSetLayout()
  end
  if RoomInteractiveData.waitSwitchVoiceRoom then
    RoomInteractiveData.waitSwitchVoiceRoom = false
  end
end

function OnVoiceQuitRoom(code)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  if RoomInteractiveData.waitSwitchVoiceRoom then
    if code == 6 then
      if YouMeVoiceMgr and YouMeVoiceMgr:joinVoiceRoom() ~= 0 then
        RoomInteractiveData.waitSwitchVoiceRoom = false
      end
    else
      RoomInteractiveData.waitSwitchVoiceRoom = false
    end
  end
  if code == YOUME_EVENT_LEAVED_ONE or code == YOUME_EVENT_LEAVED_ALL then
    YouMeVoiceMgr:QuitChanelSuccess()
  else
    YouMeVoiceMgr:QuitChanelFail()
  end
  local isRoomOw = GYouMeIsRoomOwner
  local curtime = os.time()
  if GYouMeSpeechUsageBeginTime ~= 0 then
    statisticsGameEvent(53001, "%d", curtime - GYouMeSpeechUsageBeginTime, "%d", isRoomOw)
    GYouMeSpeechUsageBeginTime = 0
  end
  if GYouMeVoiceLimitCheckHandle then
    threadpool:kick(GYouMeVoiceLimitCheckHandle)
    GYouMeVoiceLimitCheckHandle = nil
  end
end

function OnYoumeInited(code)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  MiniLogError("=====OnYoumeInited code=====", code)
end

function OnSetSpeakerMute(code)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() or RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  print("=====OnSetSpeakerMute code=====", code)
  if code == YOUME_EVENT_LOCAL_SPEAKER_ON then
    if GetIWorldConfig():getGameData("speakerswitch") ~= 1 then
      ShowGameTips(GetS(3791, code), 3)
    end
    GetIWorldConfig():setGameData("speakerswitch", 1)
    SetVoiceTipsInfo("icon_horn")
    SetSwitchBtnState("SpeakerSwitch", GetIWorldConfig():getGameData("speakerswitch"))
  elseif code == YOUME_EVENT_LOCAL_SPEAKER_OFF then
    if GetIWorldConfig():getGameData("speakerswitch") ~= 0 then
      ShowGameTips(GetS(3792, code), 3)
    end
    GetIWorldConfig():setGameData("speakerswitch", 0)
    SetVoiceTipsInfo("icon_horn_no")
    SetSwitchBtnState("SpeakerSwitch", GetIWorldConfig():getGameData("speakerswitch"))
  elseif GetIWorldConfig():getGameData("speakerswitch") == 0 then
    GetIWorldConfig():setGameData("speakerswitch", 1)
    ShowGameTips(GetS(3788, code), 3)
  else
    GetIWorldConfig():setGameData("speakerswitch", 0)
    ShowGameTips(GetS(3787, code), 3)
  end
  UpdateSpeakerSwitchBtnTexture()
  if YouMeVoiceMgr then
    YouMeVoiceMgr:sendToHostVoice(GetIWorldConfig():getGameData("speakerswitch"), GetIWorldConfig():getGameData("micswitch"), YouMeVoiceMgr:getNationalUserRole())
  end
end

function OnSetMicrophoneMute(code, isNotNeed)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() or RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  print("====OnSetMicrophoneMute code======", code)
  if not MINIW__CheckHasPermission(DevicePermission_MicroPhone) then
    code = YOUME_EVENT_LOCAL_MIC_OFF
  end
  if code == YOUME_EVENT_LOCAL_MIC_ON then
    OpenFilterVoice()
    if GetIWorldConfig():getGameData("micswitch") ~= 1 then
      ShowGameTips(GetS(3789, code), 3)
    end
    GetIWorldConfig():setGameData("micswitch", 1)
    SetVoiceTipsInfo("icon_voice")
    SetSwitchBtnState("MicSwitch", GetIWorldConfig():getGameData("micswitch"))
  elseif code == YOUME_EVENT_LOCAL_MIC_OFF then
    if GetIWorldConfig():getGameData("micswitch") ~= 0 then
      ShowGameTips(GetS(3790, code), 3)
    end
    GetIWorldConfig():setGameData("micswitch", 0)
    SetVoiceTipsInfo("icon_voice_no")
    SetSwitchBtnState("MicSwitch", GetIWorldConfig():getGameData("micswitch"))
  elseif GetIWorldConfig():getGameData("micswitch") == 0 then
    GetIWorldConfig():setGameData("micswitch", 1)
    ShowGameTips(GetS(3786, code), 3)
  else
    GetIWorldConfig():setGameData("micswitch", 0)
    ShowGameTips(GetS(3785, code), 3)
  end
  UpdateMicSwitchBtnTexture()
  if not isNotNeed and YouMeVoiceMgr then
    YouMeVoiceMgr:sendToHostVoice(GetIWorldConfig():getGameData("speakerswitch"), GetIWorldConfig():getGameData("micswitch"), YouMeVoiceMgr:getNationalUserRole())
  end
end

function OnSetOtherSpeakerMute(code)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  print("=====OnSetOtherSpeakerMute code=====", code)
end

function OnSetOtherMicrophoneMute(code)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  print("====OnSetOtherMicrophoneMute code======", code)
end

function OnProcessMoreOtherEvents(code)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  print("====OnProcessMoreOtherEvents code======", code)
  if code == YOUME_EVENT_LISTEN_OTHER_ON or code == YOUME_EVENT_LISTEN_OTHER_OFF then
    voiceManager.UIForbidOtherMemberCallback()
  end
  if code == YOUME_EVENT_GRABMIC_NOTIFY_START then
  end
  if code == YOUME_EVENT_GRABMIC_NOTIFY_STOP then
  end
  if code == YOUME_EVENT_GRABMIC_NOTIFY_HASMIC then
  end
  if code == YOUME_EVENT_GRABMIC_NOTIFY_NOMIC then
  end
end

function OnGrabMicEvent(code, param1, param2)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  print("======OnGrabMicEvent=====code:", code)
  if code == YOUME_BROADCAST_GRABMIC_BROADCAST_GETMIC then
  elseif code == YOUME_BROADCAST_GRABMIC_BROADCAST_FREEMIC then
  end
end

function VoiceInfoChange()
  print("----VoiceInfoChange-----")
  if ClientCurGame and CurMainPlayer and not GetIsHost(CurMainPlayer:getUin()) and ClientCurGame:isInGame() then
    if voiceManager.IsLocalOperateMacAndSpeaker == false then
      local briefInfo = ClientCurGame:findPlayerInfoByUin(CurMainPlayer:getUin())
      if briefInfo and briefInfo.YMmicswitch == 1 and CurMainPlayer and briefInfo.uin == CurMainPlayer:getUin() then
        OnSetMicrophoneMute(YOUME_EVENT_LOCAL_MIC_ON, true)
      elseif briefInfo and briefInfo.YMmicswitch == 0 and CurMainPlayer and briefInfo.uin == CurMainPlayer:getUin() then
        OnSetMicrophoneMute(YOUME_EVENT_LOCAL_MIC_OFF, true)
      end
    else
      voiceManager.IsLocalOperateMacAndSpeaker = false
    end
  end
  if getglobal("RoomUIFrameFuncOption"):IsShown() and RoomInteractiveData.curOptionFuncBriefInfo.uin then
    UpdateFuncOptionFrame(RoomInteractiveData.curOptionFuncBriefInfo)
  end
end

function RespYMChangeRole(result)
  if result == 0 then
    if getglobal("RoomUIFrameFuncOption"):IsShown() and RoomInteractiveData.curOptionFuncBriefInfo.uin then
      UpdateFuncOptionFrame(RoomInteractiveData.curOptionFuncBriefInfo)
    end
  elseif RoomInteractiveData.waitChangeRoleResult then
    ShowGameTips(GetS(1206, result), 3)
  end
  RoomInteractiveData.waitChangeRoleResult = false
end

function isOpenFilterVoiceByServerConfig()
  return check_apiid_ver_conditions(ns_version.voice_no_audit)
end

function OpenFilterVoice()
  local is_developer = false
  if g_DeveloperInfo == nil then
    is_developer = AccountManager and AccountManager:my_developerflag()
  else
    is_developer = true
  end
  if is_developer or get_game_env() >= 10 or YouMeVoiceMgr and YouMeVoiceMgr:isSetFilter() ~= 0 or isOpenFilterVoiceByServerConfig() then
    return
  end
  local engine = ""
  local returnAllText = false
  local callbackUrl = ""
  print("ns_version is: ", ns_version.punisher.voice)
  if ns_version and ns_version.punisher and ns_version.punisher.voice then
    engine = ns_version.punisher.voice.Engine or "yitu"
    if ns_version.punisher.voice.returnAllText then
      returnAllText = ns_version.punisher.voice.returnAllText
    end
    if ns_version.punisher.voice.callback and next(ns_version.punisher.voice.callback) then
      local num = #ns_version.punisher.voice.callback
      local idx = AccountManager:getUin() % num + 1
      print("Idx is: ", idx)
      callbackUrl = ns_version.punisher.voice.callback[idx]
    end
  end
  local key = table.concat({
    "act=punisher_voice",
    "&apiid=",
    GetClientInfo():GetAppId(),
    "&engine=",
    engine,
    "&time=",
    tostring(os.time()),
    "&ver=",
    GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
  })
  print("YouMe MD5 key: ", key)
  local auth = gFunc_getmd5(key .. "763f86ba71a337e1681872f12e23b411")
  local body = table.concat({
    callbackUrl,
    "server/punisher?",
    key,
    "&auth=",
    auth
  })
  print("YouMe Callback: ", body)
  local cache = AllRoomManager.RoomsCache[AllRoomManager.CurrentChooseRoomIdx]
  print("Youme Room Cache: ", cache)
  local roomType = 3
  print("Yome Room type: ", AllRoomManager.RoomType.CloudServer)
  if cache ~= nil and AllRoomManager.RoomType.CloudServer == cache.type then
    local roomInfo = AllRoomManager.CSRoomsList[cache.roomid]
    print("Yome Room info: ", roomInfo)
    if roomInfo then
      roomType = roomInfo.isServer and 2 or 1
    end
  end
  local requestBody = {
    RoomID = 0,
    UserId = AccountManager:getUin(),
    clientInfo = {
      userId = AccountManager:getUin(),
      roomId = 0,
      userNick = roomType,
      mac = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()),
      imei = GetClientInfo():GetAppId(),
      imsi = "",
      umid = "",
      uip = "",
      deviceId = ClientCurGame:getHostUin() == AccountManager:getUin() and 1 or 0
    },
    data = {
      audioId = "",
      returnAllText = returnAllText,
      returnBeforeText = false
    },
    Forward = true,
    Callback = body,
    Engine = engine
  }
  if YouMeVoiceMgr then
    requestBody.RoomID = YouMeVoiceMgr:getChanelID()
    requestBody.clientInfo.roomId = YouMeVoiceMgr:getChanelID()
  end
  print("YouMe Body: ", requestBody)
  local str = JSON:encode(requestBody) or ""
  if YouMeVoiceMgr then
    YouMeVoiceMgr:requestRestApi("set_room_audio_mix_with_green", str, 1)
  end
end

function UploadVoicePre(cb_)
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    local key = table.concat({
      "act=upload_pre_voice",
      "&apiid=",
      GetClientInfo():GetAppId(),
      "&time=",
      tostring(os.time()),
      "&ver=",
      GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
    })
    local auth = gFunc_getmd5(key .. "763f86ba71a337e1681872f12e23b411")
    local url_ = g_http_root_voice .. "server/punisher?" .. key .. "&auth=" .. auth .. "&uin=" .. uin_
    Log(url_)
    ns_http.func.rpc_string_raw(url_, cb_)
  else
    Log("water can not get uin_=" .. (uin_ or "nil"))
    ns_http.func.tipsNoUin()
  end
end

function ShowRecordAlertCallBack()
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  MINIW__setSoundState(1)
  YouMeVoiceMgr:JoinVoiceRoom()
end
