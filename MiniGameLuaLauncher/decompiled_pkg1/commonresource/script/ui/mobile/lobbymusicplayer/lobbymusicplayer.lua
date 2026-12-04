local LobbyMusicPlayerCls = Class("LobbyMusicPlayerCls")
_G.LobbyMusicPlayer = nil

function LobbyMusicPlayerCls:GetInst()
  if not _G.LobbyMusicPlayer then
    _G.LobbyMusicPlayer = ClassList.LobbyMusicPlayerCls.instance()
    _G.LobbyMusicPlayer:AfterInit()
  end
  return _G.LobbyMusicPlayer
end

LobbyMusicPlayerCls.Define_SongState = {
  loading = 0,
  playing = 1,
  paused = 2
}
LobbyMusicPlayerCls.Define_PlayerState = {
  idel = 0,
  playing = 1,
  loading = 2
}
LobbyMusicPlayerCls.Define_Failed_Max = 3

function LobbyMusicPlayerCls:Init()
end

function LobbyMusicPlayerCls:AfterInit()
  if MusicPlayerInfo then
    self.musicPlayer = MusicPlayerInfo(QQMusicLobbyCommon)
    self.playList = {token = "", listToken = ""}
    self.musicDetailInfos = {}
    self.curPlayingSongId = 0
    self.curPlayingLength = 0
    self.curPlayingRemainTime = 0
    self.curTranscodeMusicId = nil
    self.waitTranscodeInfo = nil
    self.curPlayerState = self.Define_PlayerState.idel
    self.callBackTab = {}
  end
end

function LobbyMusicPlayerCls:Tick(deltatime)
  if AudioManagerIns then
    AudioManagerIns:checkMusicOpenState(self.musicPlayer)
  end
  deltatime = deltatime or 0.05
  if self:InteriorIsPlaying() then
    local ms = deltatime
    if self.curPlayingRemainTime > 0 then
      self.curPlayingRemainTime = self.curPlayingRemainTime - ms
    end
    if self.curPlayingRemainTime <= 0 then
      self.curPlayingRemainTime = 0
      self:PlayMusicCompleteCallback()
    end
  end
end

function LobbyMusicPlayerCls:PlayMusicCompleteCallback()
  print("LobbyMusicPlayerCls:PlayMusicCompleteCallback")
  self:PlayNext()
end

function LobbyMusicPlayerCls:RefreshBkgMusic(value)
end

function LobbyMusicPlayerCls:CalculatePlayerListToken(list)
  local token = gFunc_getmd5(table_tostring(list or {}))
  return token
end

function LobbyMusicPlayerCls:PlayMusicByQQMusicIds(ids, token, listenter, songDurationLimit)
  local newListToken = self:CalculatePlayerListToken(ids)
  if token == self.playList.token and newListToken == self.playList.listToken then
    return
  end
  self:RemoveAllMusic()
  self.playList.token = token
  self.playList.listToken = newListToken
  self.playList.durationMax = nil
  if "number" == type(songDurationLimit) and 0 < songDurationLimit then
    self.playList.durationMax = songDurationLimit
  end
  for _, musicId in ipairs(ids or {}) do
    table.insert(self.playList, {song_id = musicId, failed_cnt = 0})
  end
  if token then
    self.callBackTab[token] = "function" == type(listenter) and listenter or function()
    end
  end
  threadpool:work(function()
    self:InteriorUpdateState(self.Define_PlayerState.loading)
    if #self.playList > 0 then
      self:ReqMusicListDetailSync(ids)
    end
    if newListToken == self.playList.listToken then
      self:InteriorPlayNextMusic()
    end
  end)
end

function LobbyMusicPlayerCls:CheckPlayerListToken(token)
  return self.playList.token == token
end

function LobbyMusicPlayerCls:RemoveAllMusic()
  self:StopPlay()
  self.playList = {}
end

function LobbyMusicPlayerCls:StopPlay()
  self:InteriorUpdateState(self.Define_PlayerState.idel)
  return self:InteriorStopPlayCurSong()
end

function LobbyMusicPlayerCls:PausePlayingMusic()
  if self:InteriorIsPlaying() and AudioManagerIns then
    AudioManagerIns:PauseMusicOperate(self.musicPlayer)
  end
  self:InteriorUpdateState(self.Define_PlayerState.playing, self.Define_SongState.paused, self:InteriorGetMusicDetail(self.curPlayingSongId, true))
  self.musicPlayer.isPaused = true
end

function LobbyMusicPlayerCls:ResumePlayingMusic()
  if not self:InteriorIsPlaying() and AudioManagerIns then
    AudioManagerIns:ResumeMusicOperate(self.musicPlayer)
    AudioManagerIns:SetVolumeOperate(self.musicPlayer)
    self:RefreshBkgMusic(true)
  end
  self:InteriorUpdateState(self.Define_PlayerState.playing, self.Define_SongState.playing, self:InteriorGetMusicDetail(self.curPlayingSongId, true))
  self.musicPlayer.isPaused = false
end

function LobbyMusicPlayerCls:SetMusicVolume(volume)
  self.musicPlayer.volume = volume
  if AudioManagerIns then
    AudioManagerIns:SetVolumeOperate(self.musicPlayer)
  end
end

function LobbyMusicPlayerCls:IsMusicReady()
  if AudioManagerIns then
    AudioManagerIns:IsMusicReady(self.musicPlayer)
  end
end

function LobbyMusicPlayerCls:IsPaused()
  if self.curPlayerState == LobbyMusicPlayer.Define_PlayerState.playing then
    return self.musicPlayer.isPaused
  else
    return false
  end
end

function LobbyMusicPlayerCls:PlayNext()
  self:InteriorPlayNextMusic(self:InteriorStopPlayCurSong())
end

function LobbyMusicPlayerCls:GetPlayerState()
  return self.curPlayerState
end

function LobbyMusicPlayerCls:InteriorUpdateState(playerState, playState, detail)
  self.curPlayerState = playerState
  if playerState == self.Define_PlayerState.idel then
    for key, value in pairs(self.callBackTab) do
      if "function" == type(value) then
        value(key, playerState)
      end
    end
  elseif playerState == self.Define_PlayerState.playing then
    for key, value in pairs(self.callBackTab) do
      if "function" == type(value) then
        value(key, playerState, playState, detail)
      end
    end
  elseif playerState == self.Define_PlayerState.loading then
    for key, value in pairs(self.callBackTab) do
      if "function" == type(value) then
        value(key, playerState)
      end
    end
  end
end

function LobbyMusicPlayerCls:InteriorStopPlayCurSong()
  if AudioManagerIns then
    AudioManagerIns:StopMusicOperate(self.musicPlayer)
  end
  local musicId = self.curPlayingSongId
  self.curPlayingSongId = 0
  self.curPlayingLength = 0
  self.curPlayingRemainTime = 0
  self.musicPlayer.isPaused = false
  self:RefreshBkgMusic(false)
  return musicId
end

function LobbyMusicPlayerCls:InteriorIsPlaying()
  return self.musicPlayer and not self.musicPlayer.isPaused and self.curPlayingRemainTime > 0 and self.curPlayingSongId ~= 0
end

function LobbyMusicPlayerCls:InteriorPlayError(song_id, error_code)
  print("LobbyMusicPlayerCls:InteriorPlayError", tostring(song_id), tostring(error_code))
  for _, info in ipairs(self.playList) do
    if info.song_id == song_id then
      info.failed_cnt = info.failed_cnt + 1
      break
    end
  end
  if song_id == self.curPlayingSongId then
    self:InteriorPlayNextMusic(song_id)
  end
end

function LobbyMusicPlayerCls:InteriorPlayNextMusic(song_id)
  local firstCanUse = 0
  local findedMark = false
  local nextSong_id = 0
  for _, info in ipairs(self.playList) do
    if 0 == firstCanUse and info.failed_cnt < self.Define_Failed_Max then
      firstCanUse = info.song_id
    end
    if findedMark then
      if info.failed_cnt < self.Define_Failed_Max then
        nextSong_id = info.song_id
        break
      end
    else
      findedMark = findedMark or info.song_id == song_id
    end
  end
  if nextSong_id == 0 then
    nextSong_id = firstCanUse
  end
  if 0 < nextSong_id then
    self:InteriorPlayByQQid(nextSong_id)
  else
    self:RemoveAllMusic()
  end
end

function LobbyMusicPlayerCls:InteriorPlayByQQid(song_id, notTranscode)
  print("LobbyMusicPlayerCls:InteriorPlayByQQid", song_id)
  self.curPlayingSongId = song_id
  local detail = self:InteriorGetMusicDetail(song_id)
  if detail then
    self:InteriorPlayByDetail(detail, notTranscode)
  else
    self:InteriorUpdateState(self.Define_PlayerState.loading)
    self:ReqMusicListDetailSync(song_id)
    local token = self.playList.listToken
    local detail = self:InteriorGetMusicDetail(song_id)
    if token == self.playList.listToken then
      if detail then
        self:InteriorPlayByDetail(detail, notTranscode)
      else
        self:InteriorPlayError(song_id, "no_detail")
      end
    end
  end
end

function LobbyMusicPlayerCls:InteriorGetFormat(url)
  local ret = string.find(url or "", ".m4a?", 1, true)
  if ret then
    return ".m4a"
  end
  return ".mp3"
end

function LobbyMusicPlayerCls:InteriorGetM4aPath(song_id)
  local savePath = "data/http/qqmusic/" .. tostring(song_id)
  local oggPath = savePath .. ".ogg"
  local m4aPath = savePath .. ".m4a"
  return m4aPath, oggPath, savePath
end

function LobbyMusicPlayerCls:InteriorPlayByDetail(detail, notTranscode)
  local format = self:InteriorGetFormat(detail.song_play_url)
  if format == ".mp3" then
    self:InteriorUpdateState(self.Define_PlayerState.playing, self.Define_SongState.playing, detail)
    self:InteriorPlayMp3MusicOperate(detail)
  elseif format == ".m4a" then
    self:InteriorUpdateState(self.Define_PlayerState.playing, self.Define_SongState.loading, detail)
    local m4aPath, oggPath, savePath = self:InteriorGetM4aPath(detail.song_id)
    local existM4aFile = gFunc_isStdioFileExist(m4aPath)
    if not existM4aFile and gFunc_isStdioFileExist(oggPath) then
      self:InteriorUpdateState(self.Define_PlayerState.playing, self.Define_SongState.playing, detail)
      self:InteriorPlayM4aMusicOperate(detail)
    elseif not notTranscode then
      if existM4aFile then
        self:InteriorTransCodeM4aMusic(savePath, detail.song_id)
      else
        local function _callback(data, val)
          if val == 0 and data and data.savePath then
            self:InteriorTransCodeM4aMusic(data.savePath, detail.song_id)
          else
            self:InteriorPlayError(detail.song_id, "download_failed")
          end
        end
        
        GetInst("QQMusicPlayerManager"):DownloadQQMusic(detail.song_id, detail.song_play_url, _callback)
      end
    else
      self:InteriorPlayError(detail.song_id, "not_transcode")
    end
  end
end

function LobbyMusicPlayerCls:InteriorPlayMp3MusicOperate(detail)
  print("LobbyMusicPlayerCls:InteriorPlayMp3MusicOperate", detail.song_id, detail.song_play_url)
  if AudioManagerIns then
    self:RefreshBkgMusic(true)
    self.musicPlayer:setUrl(detail.song_play_url)
    self.musicPlayer.playType = QQPT_MP3
    self.musicPlayer.loop = false
    self.musicPlayer.playTime = 0
    self.curPlayingRemainTime = detail.song_play_time
    if self.playList.durationMax and 0 < self.playList.durationMax and detail.song_play_time > self.playList.durationMax then
      self.curPlayingRemainTime = self.playList.durationMax
    end
    self.curPlayingLength = self.curPlayingRemainTime
    AudioManagerIns:PlayMusicOperate(self.musicPlayer)
    AudioManagerIns:SetVolumeOperate(self.musicPlayer)
  end
end

function LobbyMusicPlayerCls:InteriorPlayM4aMusicOperate(detail)
  print("LobbyMusicPlayerCls:InteriorPlayM4aMusicOperate", detail.song_id, detail.song_play_url)
  if AudioManagerIns then
    self:RefreshBkgMusic(true)
    local _, oggpath = self:InteriorGetM4aPath(detail.song_id)
    self.musicPlayer:setUrl(oggpath)
    self.musicPlayer.playType = QQPT_M4A
    self.musicPlayer.loop = false
    self.musicPlayer.playTime = 0
    self.curPlayingLength = detail.song_play_time
    self.curPlayingRemainTime = detail.song_play_time
    if self.playList.durationMax and 0 < self.playList.durationMax and detail.song_play_time > self.playList.durationMax then
      self.curPlayingRemainTime = self.playList.durationMax
    end
    self.curPlayingLength = self.curPlayingRemainTime
    AudioManagerIns:PlayMusicOperate(self.musicPlayer)
    AudioManagerIns:SetVolumeOperate(self.musicPlayer)
    if self.musicPlayer.isPaused then
      self:PausePlayingMusic()
    end
  end
end

function LobbyMusicPlayerCls:InteriorTransCodeM4aMusic(savePath, song_id, waitNext)
  if waitNext == nil then
    waitNext = true
  end
  if not self.curTranscodeMusicId then
    self.curTranscodeMusicId = song_id
    local thisobj = self
    local result = GetInst("QQMusicPlayerManager"):TransCodeAndPlayMusic(savePath, ".m4a", song_id, function(...)
      thisobj:InteriorOnEncodeResult(...)
    end)
    if result ~= 0 then
      self.curTranscodeMusicId = nil
      self:InteriorDoNextTranscodeM4a()
      self:InteriorPlayError(song_id, "transcode_busy")
    end
  elseif waitNext then
    self.waitTranscodeInfo = {song_id = song_id, savePath = savePath}
  end
end

function LobbyMusicPlayerCls:InteriorDoNextTranscodeM4a()
  if not self.curTranscodeMusicId and self.waitTranscodeInfo then
    local obj = self.waitTranscodeInfo
    self.waitTranscodeInfo = nil
    self:InteriorTransCodeM4aMusic(obj.savePath, obj.song_id, false)
  end
end

function LobbyMusicPlayerCls:InteriorOnEncodeResult(iRet, song_id, destPath)
  print("LobbyMusicPlayerCls:InteriorOnEncodeResult", iRet, song_id)
  if self.curTranscodeMusicId == song_id then
    self.curTranscodeMusicId = nil
    self:InteriorDoNextTranscodeM4a()
    if self.curPlayingSongId == song_id then
      if iRet == 0 and gFunc_isStdioFileExist(destPath) then
        self:InteriorPlayByQQid(song_id, true)
      else
        self:InteriorPlayError(song_id, "transcode_failed")
      end
    end
  end
end

function LobbyMusicPlayerCls:InteriorGetMusicDetail(id, force)
  local musicDetailInfo = self.musicDetailInfos[id]
  if musicDetailInfo and musicDetailInfo.song_play_url and (force or self:InteriorDetailCheckUseful(musicDetailInfo.expire_time)) and musicDetailInfo.playable == 1 then
    return musicDetailInfo
  end
  return nil
end

function LobbyMusicPlayerCls:InteriorDetailCheckUseful(expire_time)
  expire_time = expire_time or 0
  return getServerTime() < expire_time - 900
end

function LobbyMusicPlayerCls:GetSearchList(str, count)
  if GetInst("QQMusicPlayerManager") then
    count = count or 20
    local page = math.ceil(count / 20)
    page = 0 < page and page or 1
    GetInst("QQMusicPlayerManager"):GetMusicSearch(str, page, 20, function(ret)
      self:respSearchList(ret)
    end, {plugin_from = 4, sub_from = 4})
  end
end

function LobbyMusicPlayerCls:respSearchList(ret)
  local tt = ret
  print(string.format("respSearchList : %s", table_tostring(ret)))
end

function LobbyMusicPlayerCls:ReqMusicListDetail(id_or_list)
  if GetInst("QQMusicPlayerManager") and id_or_list then
    local addVal = 2
    local typename = type(id_or_list)
    if typename ~= "table" then
      id_or_list = {id_or_list}
    end
    GetInst("QQMusicPlayerManager"):GetMusicDetail(id_or_list, function(ret)
      self:RespMusicListDetail(ret)
    end, {
      plugin_from = 4,
      add = addVal,
      sub_from = 4
    })
  end
end

function LobbyMusicPlayerCls:ReqMusicListDetailSync(id_or_list, timeout)
  local ret
  if GetInst("QQMusicPlayerManager") and id_or_list then
    local typename = type(id_or_list)
    if typename ~= "table" then
      id_or_list = {id_or_list}
    end
    local gid = gen_gid()
    local timeout = timeout or 3
    local bNeedWaiting = true
    local code = 0
    
    local function _callback(_ret)
      print("LobbyMusicPlayerCls:ReqMusicListDetailSync:_callback:")
      bNeedWaiting = false
      ret = _ret
      threadpool:notify(gid, ErrorCode.OK, _ret)
    end
    
    GetInst("QQMusicPlayerManager"):GetMusicDetail(id_or_list, function(ret)
      _callback(ret)
    end, {
      plugin_from = 4,
      add = 2,
      sub_from = 4
    })
    if bNeedWaiting then
      code, _ret = threadpool:wait(gid, timeout)
    end
  end
  self:RespMusicListDetail(ret)
  return ret
end

function LobbyMusicPlayerCls:RespMusicListDetail(ret)
  local tt = ret
  print(string.format("RespMusicListDetail : %s", table_tostring(ret or {})))
  if "table" == type(ret) and "table" == type(ret.data) and "table" == type(ret.data.list) then
    for _, detail in pairs(ret.data.list) do
      self.musicDetailInfos[detail.song_id] = detail
    end
  end
end

LobbyMusicPlayerCls:GetInst()
