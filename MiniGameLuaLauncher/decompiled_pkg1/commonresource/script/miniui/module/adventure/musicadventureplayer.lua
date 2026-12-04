local MusicAdventurePlayer = Class("MusicAdventurePlayer")
local instance, intervalKey, is_priority_merge, current_uuid, current_desc

function MusicAdventurePlayer:GetInst()
  if instance == nil then
    instance = ClassList.MusicAdventurePlayer.instance()
    instance.allPlayerInfo = {}
    instance.downloaded_table = {}
    instance.is_priority_merge = false
    instance.mergeId = 0
  end
  return instance
end

function MusicAdventurePlayer:stop()
  self:stopInterval()
  if not self.self_uin or self.allPlayerInfo[self.self_uin] == nil then
    return
  end
  if CurWorld then
    local effectMgr = CurWorld:getEffectMgr()
    effectMgr:stopLongSound3D(self.self_uin, self.allPlayerInfo[self.self_uin].path)
  end
  self.allPlayerInfo[self.self_uin] = nil
end

function MusicAdventurePlayer:startInterval(fileName, duration)
  self:stopInterval()
  self.intervalFileNme = fileName
  self.intervalKey = GetInst("MiniUIScheduler"):reg(self.intervalCall, 0.001 * duration + 0.3, 0, 0, false)
end

function MusicAdventurePlayer:stopInterval()
  if self.intervalKey then
    GetInst("MiniUIScheduler"):unreg(self.intervalKey)
    self.intervalKey = nil
    self.intervalFileNme = nil
  end
end

function MusicAdventurePlayer:intervalCall()
  if GetInst("MusicAdventurePlayer").intervalFileNme then
    GetInst("MusicAdventurePlayer"):tryPlay(GetInst("MusicAdventurePlayer").intervalFileNme)
  end
end

function MusicAdventurePlayer:tryPlay(totalPath)
  if not totalPath or totalPath == "" then
    return
  end
  if not CurMainPlayer or not CurWorld then
    return
  end
  if not self.self_uin then
    self.self_uin = CurMainPlayer:getObjId()
  end
  if self.allPlayerInfo[self.self_uin] ~= nil then
    self:stop()
  end
  self.allPlayerInfo[self.self_uin] = {}
  self.allPlayerInfo[self.self_uin].objid = self.self_uin
  self.allPlayerInfo[self.self_uin].path = totalPath
  self.allPlayerInfo[self.self_uin].uuid = self.current_uuid
  local isExist = self:checkMidiFileExist(totalPath)
  if not isExist then
    self:downloadMidiFile(totalPath, self.current_uuid, self.self_uin)
    return
  end
  if self.is_priority_merge then
    self:priorityPlay(totalPath)
  else
    self:startPlay(totalPath)
  end
end

function MusicAdventurePlayer:startPlay(fileName)
  local fileSize = gFunc_getStdioFileSize(fileName)
  if 2097152 < fileSize then
    ShowGameTipsWithoutFilter(GetS(120121, 2))
    return
  end
  local trackCode = self:getFixTrackCode(fileName)
  local instrumentCode = self:currentInstrumentCode()
  if not trackCode or not instrumentCode then
    return
  end
  local effectMgr = CurWorld:getEffectMgr()
  local longSound = self:getLongSoundObj(fileName)
  longSound.trackId = trackCode
  longSound.instrumentCode = instrumentCode
  if not self.allPlayerInfo[self.self_uin] then
    self.allPlayerInfo[self.self_uin] = {}
  end
  self.allPlayerInfo[self.self_uin].objid = self.self_uin
  self.allPlayerInfo[self.self_uin].path = fileName
  self.allPlayerInfo[self.self_uin].duration = longSound.duration
  self.allPlayerInfo[self.self_uin].startTime = longSound.startTime
  self.allPlayerInfo[self.self_uin].uuid = self.current_uuid
  effectMgr:playLongSound3DForTrack(longSound)
  self:playReport(longSound)
  self:startInterval(fileName, longSound.duration)
end

function MusicAdventurePlayer:playReport(longSound)
  if CurWorld then
    local beginIndex, endIndex = string.find(longSound.path, "sounds/PlayMusical")
    local standby1 = beginIndex and 1 or 2
    local standby2 = self:currentInstrumentCode()
    local standby3 = longSound.soundPos > 0 and 1 or 2
    standReportEvent("1003", "MINI_TOOL_BAR", "UseInstrumentProps", "click", {
      standby1 = standby1,
      standby2 = standby2,
      standby3 = standby3
    })
  end
end

function MusicAdventurePlayer:priorityPlay(fileName)
  if not CurMainPlayer or not CurWorld then
    return
  end
  if not self.self_uin then
    self.self_uin = CurMainPlayer:getObjId()
  end
  local canMerge = false
  local nowTime = getServerNow() * 1000
  for key, value in pairs(self.allPlayerInfo) do
    if value.objid ~= self.self_uin and nowTime < value.duration + value.startTime and self:checkPos(value) and self:checkLeardedAndDownLoad(value) then
      canMerge = true
      break
    end
  end
  if not canMerge then
    self:startPlay(fileName)
  end
end

function MusicAdventurePlayer:checkLeardedAndDownLoad(longSound)
  local beginIndex, endIndex = string.find(longSound.path, "sounds/PlayMusical")
  if beginIndex then
    self:startPlay(longSound.path)
    return true
  end
  local learned_list = GetInst("ResourceDataManager"):GetMidiList()
  if not learned_list then
    return false
  end
  local flag = false
  for key, val in pairs(learned_list) do
    local fileName = GetInst("ResourceDataManager"):GetCustomAudioPathById(val.md5)
    if fileName == longSound.path or longSound.url and val.desc and longSound.url == val.desc then
      self.current_uuid = val.id
      self.current_desc = val.desc
      if self:checkMidiFileExist(fileName) then
        self:startPlay(fileName)
      else
        self:downloadMidiFile(fileName, self.current_uuid, self.self_uin)
      end
      flag = true
      break
    end
  end
  return flag
end

function MusicAdventurePlayer:getLongSoundObj(fileName)
  local longSound = LongSound()
  longSound.objid = self.self_uin
  longSound.duration = g_MidiFileInfo:getPlayTime(fileName)
  longSound.type = SOUND_TYPE_MID
  longSound.worldId = CurWorld:getCurMapID()
  longSound:setPath(fileName)
  if self.current_desc then
    longSound:setUrl(self.current_desc)
  else
    longSound:setUrl("")
  end
  if self.current_uuid then
    longSound:setExtraStr(self.current_uuid)
  else
    longSound:setExtraStr("")
  end
  local lengthOfTime = longSound.duration
  local startTime = getServerNow() * 1000
  local nowTime = getServerNow() * 1000
  local soundPos = 0
  local mergeId
  for key, value in pairs(self.allPlayerInfo) do
    if value.objid ~= self.self_uin and (fileName == value.path or self.current_desc and value.url and self.current_desc == value.url) and nowTime < lengthOfTime + value.startTime and self:checkPos(value) then
      startTime = value.startTime
      mergeId = value.mergeId
      soundPos = nowTime - startTime
      break
    end
  end
  longSound.startTime = startTime
  longSound.soundPos = soundPos
  if not mergeId then
    longSound.mergeId = string.format("%d_%d", self.self_uin, self.mergeId)
    self.mergeId = self.mergeId + 1
  else
    longSound.mergeId = mergeId
  end
  return longSound
end

function MusicAdventurePlayer:checkPos(longSound)
  local range = 20 * BLOCK_SIZE
  local distance = range + 1
  local player = self:getPlayerByUin(longSound.objid)
  if player ~= nil then
    local x, y, z = player:getPosition(0, 0, 0)
    distance = CurMainPlayer:getDistanceToPos(x, y, z)
  else
    GetInst("MusicAdventurePlayer").allPlayerInfo[longSound.objid] = nil
  end
  if range > distance then
    return true
  else
    return false
  end
end

function MusicAdventurePlayer:getPlayerByUin(objid)
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(objid)
  elseif CurWorld and CurWorld:getActorMgr() then
    player = CurWorld:getActorMgr():findPlayerByUin(objid)
  end
  return player
end

function MusicAdventurePlayer:getFixTrackCode(fileName)
  local curInstrumentCode = self:currentInstrumentCode()
  local hasUsedTrack = {}
  for key, value in pairs(self.allPlayerInfo) do
    if value.objid ~= self.self_uin and value.path == fileName then
      local lengthOfTime = value.duration
      local startTime = value.startTime
      local nowTime = getServerNow() * 1000
      if nowTime < lengthOfTime + startTime and self:checkPos(value) then
        hasUsedTrack[value.trackId] = true
      end
    end
  end
  local mainTrackID = g_MidiFileInfo:getThemeTrackID(fileName)
  if mainTrackID and hasUsedTrack[mainTrackID] == nil then
    return mainTrackID
  end
  local tracks = g_MidiFileInfo:getTracks(fileName)
  local instrumentCode, trackCode
  local minCode = mainTrackID or 0
  if tracks and 0 < tracks then
    for i = 0, tracks - 1 do
      if not hasUsedTrack[i] then
        minCode = minCode or i
        instrumentCode = g_MidiFileInfo:getInstrumentCode(fileName, i)
        if instrumentCode == curInstrumentCode then
          trackCode = i
          break
        end
      end
    end
  end
  return trackCode or minCode
end

function MusicAdventurePlayer:currentInstrumentCode()
  local itemid = CurMainPlayer:getCurToolID()
  local musiceDef = DefMgr:getMusicalDef(itemid)
  if musiceDef and musiceDef.Midinumber then
    return musiceDef.Midinumber
  end
  return nil
end

function MusicAdventurePlayer:checkNearMusicPlayer(centerX, centerY, centerZ, objid)
  local range = 20 * BLOCK_SIZE
  local distance = range + 1
  local nowTime = getServerNow() * 1000
  for key, value in pairs(GetInst("MusicAdventurePlayer").allPlayerInfo) do
    if value.duration and value.startTime and nowTime < value.duration + value.startTime then
      local player = GetInst("MusicAdventurePlayer"):getPlayerByUin(value.objid)
      if player and value.objid == objid then
        distance = player:getDistanceToPos(centerX, centerY, centerZ)
        if range > distance then
          break
        end
      end
    end
  end
  if range > distance then
    return true
  else
    return false
  end
end

function MusicAdventurePlayer:checkMidiFileExist(totalPath)
  local beginIndex, endIndex = string.find(totalPath, "sounds/PlayMusical")
  if not beginIndex then
    return gFunc_isStdioFileExist(totalPath)
  end
  return true
end

function MusicAdventurePlayer:downloadMidiFile(totalPath, uuid, uin)
  if not (uuid and uin) or self:checkMidiFileExist(totalPath) then
    return
  end
  GetInst("ResourceService"):ReqMidiResURLById(uuid, function(loadUrl, res)
    if res and res.ret and res.ret == 0 and res.data and res.data.id and res.data.md5 then
      GetInst("ResourceDataManager"):AddDownloadCustomAudioQueue(res.data.id, res.data.md5, function(userdata, val)
        if not CurMainPlayer or not CurWorld then
          return
        end
        if val == 0 and userdata and userdata.uuid and userdata.fileName then
          if GetInst("MusicAdventurePlayer").downloaded_table[userdata.fileName] then
            return
          end
          GetInst("MusicAdventurePlayer").downloaded_table[userdata.fileName] = true
          local fileName = GetInst("ResourceDataManager"):GetCustomAudioPathById(userdata.fileName)
          for key, value in pairs(GetInst("MusicAdventurePlayer").allPlayerInfo) do
            if value.path == fileName and GetInst("MusicAdventurePlayer"):getPlayerByUin(value.objid) then
              if value.objid == GetInst("MusicAdventurePlayer").self_uin then
                if GetInst("MusicAdventurePlayer").current_uuid then
                  GetInst("MusicAdventurePlayer"):tryPlay(fileName)
                end
              else
                local longSound = GetInst("MusicAdventurePlayer"):getLongSoundByPlayerInfo(value)
                if longSound then
                  local effectMgr = CurWorld:getEffectMgr()
                  effectMgr:doPlayLongSound3D(longSound)
                end
              end
            end
          end
        end
      end, loadUrl, true)
    end
  end, uin)
end

function MusicAdventurePlayer:getLongSoundByPlayerInfo(playInfo)
  if not (playInfo and playInfo.duration) or not playInfo.startTime then
    return nil
  end
  local nowTime = getServerNow() * 1000
  if nowTime > playInfo.duration + playInfo.startTime then
    return nil
  end
  local longSound = LongSound()
  longSound.objid = playInfo.objid
  longSound.duration = playInfo.duration
  longSound.startTime = playInfo.startTime
  longSound.trackId = playInfo.trackId
  longSound.instrumentCode = playInfo.instrumentCode
  longSound.type = SOUND_TYPE_MID
  longSound.worldId = CurWorld:getCurMapID()
  longSound:setPath(playInfo.path)
  longSound:setUrl(playInfo.url)
  longSound:setExtraStr("")
  longSound.soundPos = nowTime - playInfo.startTime
  longSound.mergeId = playInfo.mergeId
  return longSound
end

function MusicAdventurePlayer:getOriInfoByPath(path)
  local beginIndex, endIndex = string.find(path, "sounds/PlayMusical")
  if beginIndex then
    self.current_uuid = nil
    self.current_desc = nil
    return path
  end
  local _, _, desc, uuid, md5 = string.find(path, "(.+)_(%d+)_(.+)")
  self.current_uuid = tonumber(uuid)
  self.current_desc = desc
  return GetInst("ResourceDataManager"):GetCustomAudioPathById(md5)
end

function MusicAdventurePlayer:changeAccount()
  self.current_uuid = nil
  self.current_desc = nil
  self:stop()
  self.self_uin = nil
end

function musicAdventure_received_longSound(longSound, ret)
  local playInfo = {}
  playInfo.objid = longSound.objid
  playInfo.duration = longSound.duration
  playInfo.startTime = longSound.startTime
  playInfo.path = longSound.path
  playInfo.url = longSound.url
  playInfo.trackId = longSound.trackId
  playInfo.instrumentCode = longSound.instrumentCode
  playInfo.soundPos = longSound.soundPos
  playInfo.uuid = tonumber(longSound.extraStr)
  playInfo.mergeId = longSound.mergeId
  GetInst("MusicAdventurePlayer").allPlayerInfo[playInfo.objid] = playInfo
  if not ret then
    GetInst("MusicAdventurePlayer"):downloadMidiFile(playInfo.path, playInfo.uuid, playInfo.objid)
  end
end

function musicAdventure_stoped_longSound(longSound)
  if longSound and longSound.objid then
    GetInst("MusicAdventurePlayer").allPlayerInfo[longSound.objid] = nil
  end
end

function PlayerCallPlay(res)
  local fileName = GetInst("MusicAdventurePlayer"):getOriInfoByPath(res)
  GetInst("MusicAdventurePlayer"):tryPlay(fileName)
end

function PlayerCallPlayStop()
  GetInst("MusicAdventurePlayer").current_uuid = nil
  GetInst("MusicAdventurePlayer").current_desc = nil
  GetInst("MusicAdventurePlayer"):stop()
end
