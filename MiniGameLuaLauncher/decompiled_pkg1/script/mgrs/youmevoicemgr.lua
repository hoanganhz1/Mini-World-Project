local YouMeVoiceMgr = Class("YouMeVoiceMgr")
local instance

function YouMeVoiceMgr:GetInst()
  if not _G.YouMeVoiceMgr or not instance then
    instance = ClassList.YouMeVoiceMgr.instance()
    _G.YouMeVoiceMgr = instance
    instance:Init()
  end
  return _G.YouMeVoiceMgr
end

function YouMeVoiceMgr:Init()
  self:clearMuteList()
  self.voiceVolumeConfig = {
    [1] = 100,
    [2] = 100,
    [3] = 100,
    [4] = 100,
    [5] = 100,
    [6] = 100,
    [7] = 100,
    [8] = 100,
    [9] = 90,
    [10] = 80,
    [11] = 70,
    [12] = 60,
    [13] = 50,
    [14] = 40,
    [15] = 30,
    [16] = 20,
    [17] = 10,
    [18] = 0
  }
  self.checkTime = 1
  self.whiteList = {}
  self:ClearData()
end

function YouMeVoiceMgr:getVolumeConfig()
  if ns_data.yume_social_voice and ns_data.yume_social_voice.voiceVolumeConfig then
    return ns_data.yume_social_voice.voiceVolumeConfig
  else
    return self.voiceVolumeConfig
  end
end

function YouMeVoiceMgr:getVoiceModeConfig()
  if ns_data.yume_social_voice and ns_data.yume_social_voice.voiceMode then
    return ns_data.yume_social_voice.voiceMode == 1
  else
    return true
  end
end

function YouMeVoiceMgr:getMaxListenDistance()
  if ns_data.yume_social_voice and ns_data.yume_social_voice.voiceVolumeConfig then
    return #ns_data.yume_social_voice.voiceVolumeConfig
  else
    return 18
  end
end

function YouMeVoiceMgr:ClearData()
  self.roomPlayers = {}
  self:setCheckDistanceEnable(false)
  self.deltaTime = 0
end

function YouMeVoiceMgr:clearMuteList()
  self.muteList = {}
end

function YouMeVoiceMgr:QuitMap(isInTeamVoice)
  if not isInTeamVoice then
    self:QuitAllRoom()
    self:clearVoiceInformData()
  end
  self:setCheckDistanceEnable(false)
  self:clearMuteList()
end

function YouMeVoiceMgr:setCheckDistanceEnable(state)
  self.checkDistance = state
end

function YouMeVoiceMgr:getYoumeSocialVoiceListen()
  if ns_data.yume_social_voice and ns_data.yume_social_voice.listen then
    return ns_data.yume_social_voice.listen == 0
  else
    return true
  end
end

function YouMeVoiceMgr:JoinChanelSuccess()
  local roomId = self:getChanelID()
  if not self.muteList[roomId] then
    self.muteList[roomId] = {}
  end
  if RoomInteractiveData:IsSocialHallRoom() then
    self:setSpeakerMute(self:getYoumeSocialVoiceListen())
  else
    self:setSpeakerMute(false)
  end
  local muteList = self.muteList[roomId]
  if muteList and next(muteList) then
    for key, value in pairs(muteList) do
      if not value then
        self:setListenOtherVoice(key, false)
      end
    end
  end
end

function YouMeVoiceMgr:JoinChanelFail()
end

function YouMeVoiceMgr:QuitChanelSuccess()
end

function YouMeVoiceMgr:QuitChanelFail()
end

function YouMeVoiceMgr:JoinVoiceRoom(isTeam)
  if self:isJoinRoom() then
    self:QuitAllRoom()
  end
  local uin = AccountManager:getUin()
  local roomname = self:getChanelName(isTeam)
  self:SetIsTeam(isTeam)
  if RoomInteractiveData:IsSocialHallRoom() and not isTeam and YouMeVoiceMgr:getVoiceModeConfig() then
    self:setCheckDistanceEnable(true)
  else
    self:setCheckDistanceEnable(false)
  end
  return GYouMeVoiceMgr:joinChannelSingleMode(uin, roomname, YOUME_USER_TALKER_FREE, false)
end

function YouMeVoiceMgr:joinTeamVoiceRoom()
  local ret = self:JoinVoiceRoom(true)
  self:SetAllplayerVolum()
  return ret
end

function YouMeVoiceMgr:Update(deltatime)
  if self.checkDistance and self:isJoinRoom() and not self:GetIsTeam() then
    self.deltaTime = self.deltaTime + deltatime
    if self.deltaTime > self.checkTime then
      self.deltaTime = 0
      self:CheckDistance()
    end
  end
end

function YouMeVoiceMgr:SetAllplayerVolum()
  for key, value in pairs(self.roomPlayers) do
    self:setOtherMicVolume(key, 100)
  end
end

function YouMeVoiceMgr:setPlayerDistance(pUserID, dis)
  self.roomPlayers[pUserID] = dis
end

function YouMeVoiceMgr:getPlayerDistance(pUserID)
  return self.roomPlayers[pUserID] or 0
end

function YouMeVoiceMgr:getAllPlayerDistance()
  return self.roomPlayers
end

function YouMeVoiceMgr:addWhiteList(pUserID)
  table.insert(self.whiteList, pUserID)
end

function YouMeVoiceMgr:clearWhiteList()
  self.whiteList = {}
end

function YouMeVoiceMgr:IsBlackList(pUserID)
  local roomId = self:getChanelID()
  if not self.muteList[roomId] then
    return false
  end
  return self.muteList[roomId][pUserID]
end

function YouMeVoiceMgr:IsBlackListByChanel(isTeam, pUserID)
  local roomId = self:getChanelName(isTeam)
  if not self.muteList[roomId] then
    return false
  end
  return self.muteList[roomId][pUserID]
end

function YouMeVoiceMgr:getRoomPlayers()
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local data = {}
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    table.insert(data, briefInfo)
  end
  return data
end

function YouMeVoiceMgr:CheckDistance()
  if ClientCurGame then
    self:clearWhiteList()
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      local uin = briefInfo.uin
      local player = WorldMgr:getPlayerByUin(uin)
      if player then
        if not self:IsBlackList(uin) then
          local curPos = CurMainPlayer:getPosition()
          local otherPos = player:getPosition()
          local dis = math.sqrt((curPos.x - otherPos.x) * (curPos.x - otherPos.x) + (curPos.y - otherPos.y) * (curPos.y - otherPos.y) + (curPos.z - otherPos.z) * (curPos.z - otherPos.z))
          local blockCount = math.floor(dis / 100 + 0.5)
          self:setPlayerDistance(uin, blockCount)
          if blockCount < self:getMaxListenDistance() then
            self:addWhiteList(uin)
            local volumeConfig = self:getVolumeConfig()
            local volume = volumeConfig[blockCount]
            self:setOtherMicVolume(uin, volume or 100)
          else
            self:setOtherMicVolume(uin, 0)
          end
        else
          self:setOtherMicVolume(uin, 0)
        end
      end
    end
  end
end

function YouMeVoiceMgr:configIsOpen()
  local isOpen = false
  if ns_data.yume_social_voice and ns_data.yume_social_voice.open == 1 then
    isOpen = check_apiid_ver_conditions(ns_data.yume_social_voice)
  end
  return isOpen
end

function YouMeVoiceMgr:getChanelName(isTeam)
  local key
  if isTeam then
    key = string.format("MINIW_teamvoice_%d", GTeamVoiceGetTeamId())
  else
    local roomType, id, hostUin
    if WorldMgr and ClientCurGame then
      id = WorldMgr:getWorldId()
      hostUin = ClientCurGame:getHostUin()
    end
    if GetGameInfo():GetRoomHostType() == ROOM_BY_PLAYER then
      roomType = "PLAYER"
    elseif GetGameInfo():GetRoomHostType() == ROOM_SERVER_RENT then
      roomType = "CLOUD"
      id = RentPermitCtrl:GetRentRoomID()
    elseif GetGameInfo():GetRoomHostType() == ROOM_SERVER_OFFICIAL then
      roomType = "OFFICIAL"
    end
    key = string.format("MINIW_%s_%s_%d", roomType, id or 0, hostUin or 0)
  end
  return key
end

function YouMeVoiceMgr:checkAbleEnterVoiceRoom(errorCode)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:checkAbleEnterVoiceRoom(errorCode)
  end
end

function YouMeVoiceMgr:isInit()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:isInit()
  end
end

function YouMeVoiceMgr:UnInit()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:unInit()
  end
end

function YouMeVoiceMgr:isJoinRoom()
  if GYouMeVoiceMgr and GYouMeVoiceMgr.isJoinRoom then
    return GYouMeVoiceMgr:isJoinRoom()
  end
end

function YouMeVoiceMgr:SetIsTeam(isTeam)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:SetIsTeam(isTeam)
  end
end

function YouMeVoiceMgr:GetIsTeam()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:GetIsTeam()
  end
end

function YouMeVoiceMgr:QuitAllRoom()
  if GYouMeVoiceMgr and GYouMeVoiceMgr.quitRoom then
    self:ClearData()
    return GYouMeVoiceMgr:quitRoom()
  end
end

function YouMeVoiceMgr:setWhiteUserList(strChannelID, strWhiteUserList)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setWhiteUserList(strChannelID, strWhiteUserList)
  end
end

function YouMeVoiceMgr:setOutputToSpeaker(bOutputToSpeaker)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setOutputToSpeaker(bOutputToSpeaker)
  end
end

function YouMeVoiceMgr:setSpeakerMute(mute)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setSpeakerMute(mute)
  end
end

function YouMeVoiceMgr:getSpeakerMute()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getSpeakerMute()
  end
end

function YouMeVoiceMgr:setMicrophoneMute(mute)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setMicrophoneMute(mute)
  end
end

function YouMeVoiceMgr:getMicrophoneMute()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getMicrophoneMute()
  end
end

function YouMeVoiceMgr:setAutoSendStatus(bAutoSend)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setAutoSendStatus(bAutoSend)
  end
end

function YouMeVoiceMgr:setVolume(uiVolume)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setVolume(uiVolume)
  end
end

function YouMeVoiceMgr:getVolume()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getVolume()
  end
end

function YouMeVoiceMgr:setUseMobileNetworkEnabled(bEnabled)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setUseMobileNetworkEnabled(bEnabled)
  end
end

function YouMeVoiceMgr:getUseMobileNetworkEnabled()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getUseMobileNetworkEnabled()
  end
end

function YouMeVoiceMgr:setOtherMicMute(pUserID, mute)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setOtherMicMute(pUserID, mute)
  end
end

function YouMeVoiceMgr:setOtherMicVolume(pUserID, volume)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setOtherMicVolume(pUserID, volume)
  end
end

function YouMeVoiceMgr:setOtherSpeakerMute(pUserID, mute)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setOtherSpeakerMute(pUserID, mute)
  end
end

function YouMeVoiceMgr:setListenOtherVoiceByChanel(isTeam, pUserID, on)
  if GYouMeVoiceMgr then
    on = on or false
    local roomId = self:getChanelName(isTeam)
    local currentChanel = self:getChanelID()
    if not self.muteList[roomId] then
      self.muteList[roomId] = {}
    end
    local result = YOUME_SUCCESS
    if currentChanel == roomId then
      result = GYouMeVoiceMgr:setListenOtherVoice(pUserID, on)
    end
    if result == YOUME_SUCCESS then
      self.muteList[roomId][pUserID] = not on
    end
    return result
  end
end

function YouMeVoiceMgr:setListenOtherVoice(pUserID, on)
  if GYouMeVoiceMgr then
    local roomId = self:getChanelID()
    if not self.muteList[roomId] then
      self.muteList[roomId] = {}
    end
    local result = GYouMeVoiceMgr:setListenOtherVoice(pUserID, on)
    if result == YOUME_SUCCESS then
      self.muteList[roomId][pUserID] = not on
    end
    return result
  end
end

function YouMeVoiceMgr:teamVocieSetListenOtherVoice(uin, on)
  if GYouMeVoiceMgr then
    self:setOtherMicVolume(uin, on and 100 or 0)
    return GYouMeVoiceMgr:setListenOtherVoice(uin, on)
  end
end

function YouMeVoiceMgr:setReleaseMicWhenMute(enabled)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setReleaseMicWhenMute(enabled)
  end
end

function YouMeVoiceMgr:setExitCommModeWhenHeadsetPlugin(enabled)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setExitCommModeWhenHeadsetPlugin(enabled)
  end
end

function YouMeVoiceMgr:releaseMicSync()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:releaseMicSync()
  end
end

function YouMeVoiceMgr:resumeMicSync()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:resumeMicSync()
  end
end

function YouMeVoiceMgr:pauseChannel()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:pauseChannel()
  end
end

function YouMeVoiceMgr:resumeChannel()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:resumeChannel()
  end
end

function YouMeVoiceMgr:setVadCallbackEnabled(enabled)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setVadCallbackEnabled(enabled)
  end
end

function YouMeVoiceMgr:talk_SetMicLevelCallback(maxLevel)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:talk_SetMicLevelCallback(maxLevel)
  end
end

function YouMeVoiceMgr:playBackgroundMusic(pFilePath, bRepeat)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:playBackgroundMusic(pFilePath, bRepeat)
  end
end

function YouMeVoiceMgr:stopBackgroundMusic()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:stopBackgroundMusic()
  end
end

function YouMeVoiceMgr:setBackgroundMusicVolume(vol)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setBackgroundMusicVolume(vol)
  end
end

function YouMeVoiceMgr:setHeadsetMonitorOn(micEnabled, bgmEnabled)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setHeadsetMonitorOn(micEnabled, bgmEnabled)
  end
end

function YouMeVoiceMgr:setSoundtouchPitchSemiTones(fPitchSemiTones)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setSoundtouchPitchSemiTones(fPitchSemiTones)
  end
end

function YouMeVoiceMgr:getSoundtouchPitchSemiTones()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getSoundtouchPitchSemiTones()
  end
end

function YouMeVoiceMgr:setReverbEnabled()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setReverbEnabled()
  end
end

function YouMeVoiceMgr:setRecordingTimeMs(timeMs)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setRecordingTimeMs(timeMs)
  end
end

function YouMeVoiceMgr:setPlayingTimeMs(timeMs)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setPlayingTimeMs(timeMs)
  end
end

function YouMeVoiceMgr:sendMessage(pChannelID, pContent, requestID)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:sendMessage(pChannelID, pContent, requestID)
  end
end

function YouMeVoiceMgr:kickOtherFromChannel(pUserID, pChannelID, lastTime)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:kickOtherFromChannel(pUserID, pChannelID, lastTime)
  end
end

function YouMeVoiceMgr:getNationalUserRole()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getNationalUserRole()
  end
end

function YouMeVoiceMgr:setGrabMicOption(mode, maxAllowCount, maxTalkTime, voteTime)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setGrabMicOption(mode, maxAllowCount, maxTalkTime, voteTime)
  end
end

function YouMeVoiceMgr:startGrabMicAction(pContent)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:startGrabMicAction(pContent)
  end
end

function YouMeVoiceMgr:stopGrabMicAction(pContent)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:stopGrabMicAction(pContent)
  end
end

function YouMeVoiceMgr:requestGrabMic(score, isAutoOpenMic, pContent)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:requestGrabMic(score, isAutoOpenMic, pContent)
  end
end

function YouMeVoiceMgr:releaseGrabMic()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:releaseGrabMic()
  end
end

function YouMeVoiceMgr:isInChannel(pChannelID)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:isInChannel(pChannelID)
  end
end

function YouMeVoiceMgr:getChanelID()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getRoomID()
  end
end

function YouMeVoiceMgr:requestRestApi(strCommand, strQueryBody, requestID)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:requestRestApi(strCommand, strQueryBody, requestID)
  end
end

function YouMeVoiceMgr:isSetFilter()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:isSetFilter()
  end
end

function YouMeVoiceMgr:setReportBufferTime(nTimeSec)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setReportBufferTime(nTimeSec)
  end
end

function YouMeVoiceMgr:clearVoiceInformData()
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:clearVoiceInformData()
  end
end

function YouMeVoiceMgr:notifyVoiceInformToHost(uin)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:notifyVoiceInformToHost(uin)
  end
end

function YouMeVoiceMgr:notifyVoiceInformToClient(uin)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:notifyVoiceInformToClient(uin)
  end
end

function YouMeVoiceMgr:notifyVoiceInformToClient(uin)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:notifyVoiceInformToClient(uin)
  end
end

function YouMeVoiceMgr:setUploadVoiceParam(node, dir)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setUploadVoiceParam(node, dir)
  end
end

function YouMeVoiceMgr:reportAudio(uin)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:reportAudio(uin)
  end
end

function YouMeVoiceMgr:sendMsgToReported(uin)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:sendMsgToReported(uin)
  end
end

function YouMeVoiceMgr:setMagicVoiceEnable(enabled)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setMagicVoiceEnable(enabled)
  end
end

function YouMeVoiceMgr:setMagicVoiceInfo(effectInfo)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setMagicVoiceInfo(effectInfo)
  end
end

function YouMeVoiceMgr:setMagicVoiceAdjust(dFS, dSemitones)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setMagicVoiceAdjust(dFS, dSemitones)
  end
end

function YouMeVoiceMgr:getMagicVoiceEffectEnabled()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getMagicVoiceEffectEnabled()
  end
end

function YouMeVoiceMgr:joinChannelMultiMode(pUserID, pChannelID)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:joinChannelMultiMode(pUserID, pChannelID)
  end
end

function YouMeVoiceMgr:speakToChannel(pChannelID)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:speakToChannel(pChannelID)
  end
end

function YouMeVoiceMgr:setServerRegion(regionId, extRegionName, bAppend)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:setServerRegion(regionId, extRegionName, bAppend)
  end
end

function YouMeVoiceMgr:getBgmDuration()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getBgmDuration()
  end
end

function YouMeVoiceMgr:getBgmProgress()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getBgmProgress()
  end
end

function YouMeVoiceMgr:setBgmProgress(uiProgress)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setBgmProgress(uiProgress)
  end
end

function YouMeVoiceMgr:getMicVolume()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getMicVolume()
  end
end

function YouMeVoiceMgr:setMicVolume(uiVolume)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setMicVolume(uiVolume)
  end
end

function YouMeVoiceMgr:joinChannelSingleMode(pUserID, pChannelID, eUserRole, bCheckRoomExist)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:joinChannelSingleMode(pUserID, pChannelID, eUserRole, bCheckRoomExist)
  end
end

function YouMeVoiceMgr:leaveChannelMultiMode(pChannelID)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:leaveChannelMultiMode(pChannelID)
  end
end

function YouMeVoiceMgr:getChannelUserList(channelID, maxCount, notifyMemChange)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:getChannelUserList(channelID, maxCount, notifyMemChange)
  end
end

function YouMeVoiceMgr:setToken(pToken, uTimeStamp)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:setToken(pToken, uTimeStamp)
  end
end

function YouMeVoiceMgr:showRecordAlert(title, message, okBtnText, cancleBtnText)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:showRecordAlert(title, message, okBtnText, cancleBtnText)
  end
end

function YouMeVoiceMgr:changeNationalRole(roletype)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:changeNationalRole(roletype)
  end
end

function YouMeVoiceMgr:sendToHostVoice(speakerswitch, micswitch, roletype)
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:sendToHostVoice(speakerswitch, micswitch, roletype)
  end
end

function YouMeVoiceMgr:sendToClientChangeRole(uin, roletype)
  if GYouMeVoiceMgr then
    GYouMeVoiceMgr:sendToClientChangeRole(uin, roletype)
  end
end

function YouMeVoiceMgr:isNationalVoice()
  if GYouMeVoiceMgr then
    return GYouMeVoiceMgr:isNationalVoice()
  end
end

YouMeVoiceMgr:GetInst()
