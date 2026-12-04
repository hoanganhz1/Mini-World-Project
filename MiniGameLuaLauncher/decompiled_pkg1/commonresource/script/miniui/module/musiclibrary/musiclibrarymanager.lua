local musicLibraryManager = Class("musicLibraryManager")
local instance

function musicLibraryManager:GetInst()
  if instance == nil then
    instance = ClassList.musicLibraryManager.instance()
  end
  return instance
end

function musicLibraryManager:Init()
  self.m_CurPlayingMusicId = 0
  self.m_CurVolume = 0
  self.m_CurIsLoop = false
  self.m_CurState = 0
  self.isPlaying = false
  self.isLoading = false
  self.userData = self:ReadUserData()
end

function musicLibraryManager:setLoading(loading, playing)
  self.isLoading = loading
  if self.loadingCallback then
    self.loadingCallback(loading, playing)
    if loading == false then
      self.loadingCallback = nil
    end
  end
end

function musicLibraryManager:OnPause()
  if self.isPlaying and QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():PauseMusicOperate()
  end
end

function musicLibraryManager:OnResume()
  if self.isPlaying and self.m_CurPlayingMusicId ~= 0 and QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():ResumeMusicOperate()
  end
end

function musicLibraryManager:PlayQQMusic(musicId, volume, isLoop, callback)
  self.loadingCallback = callback
  self.isPlaying = false
  self.m_CurPlayingMusicId = musicId
  self.m_CurVolume = volume
  self.m_CurIsLoop = isLoop
  self.m_CurState = 1
  self:setLoading(true)
  GetInst("QQMusicPlayerManager"):GetMusicDetailById(musicId, function(song_id, detail)
    if detail and self.m_CurPlayingMusicId == song_id then
      detail.song_id = tonumber(detail.song_id)
      if GetClientInfo():isPC() then
        self:PlayMuiscPC(detail)
      else
        self:PlayMusicOperate(detail.song_play_url, 0, volume, isLoop)
      end
    else
      self:setLoading(false)
    end
  end, {plugin_from = 2})
end

function musicLibraryManager:PauseQQMusic()
  self.m_CurState = 2
  if self.isPlaying then
    self:PauseMusicOperate()
  end
end

function musicLibraryManager:ResumeQQMusic()
  self.m_CurState = 1
  if not self.isPlaying then
    self:ResumeMusicOperate()
  end
end

function musicLibraryManager:StopQQMusic()
  self.m_CurState = 0
  self.m_CurPlayingMusicId = 0
  self.m_CurVolume = 0
  self.m_CurIsLoop = false
  self.loadingCallback = nil
  self:StopMusicOperate()
end

function musicLibraryManager:GetFormat(url)
  local ret = string.find(url or "", ".m4a?", 1, true)
  if ret then
    return ".m4a"
  end
  return ".mp3"
end

function musicLibraryManager:PlayMuiscPC(detail)
  if detail == nil then
    return
  end
  local url = detail.song_play_url
  if url == nil or url == "" then
    return
  end
  local format = self:GetFormat(detail.song_play_url)
  if format == ".mp3" then
    self:PlayMusicOperate(detail.song_play_url, 0, self.m_CurVolume, self.m_CurIsLoop)
    return
  elseif format == ".m4a" then
    local savePath = "data/http/qqmusic/" .. tostring(detail.song_id)
    local oggPath = savePath .. ".ogg"
    local m4aPath = savePath .. ".m4a"
    local existM4aFile = gFunc_isStdioFileExist(m4aPath)
    if not existM4aFile and gFunc_isStdioFileExist(oggPath) then
      self:PlayMusicOperate(oggPath, 1, self.m_CurVolume, self.m_CurIsLoop)
      return
    end
    if existM4aFile then
      self:TransCodeAndPlayMusic(savePath, format, detail.song_id)
      return
    end
    
    local function _callback(data, val)
      if val == 0 and data and data.savePath and self.m_CurPlayingMusicId == detail.song_id then
        self:TransCodeAndPlayMusic(data.savePath, data.fileFormat, detail.song_id)
      else
        self:setLoading(false)
      end
    end
    
    GetInst("QQMusicPlayerManager"):DownloadQQMusic(detail.song_id, url, _callback)
  end
end

function musicLibraryManager:TransCodeAndPlayMusic(savePath, fileFormat, song_id)
  GetInst("QQMusicPlayerManager"):TransCodeAndPlayMusic(savePath, fileFormat, song_id, function(iRet, song_id, destPath)
    if not (self.m_CurPlayingMusicId == song_id and iRet == 0 and gFunc_isStdioFileExist(destPath)) or self.m_CurState == 0 then
    elseif self.m_CurState == 1 then
      self:PlayMusicOperate(destPath, 1, self.m_CurVolume, self.m_CurIsLoop)
    elseif self.m_CurState == 2 then
      self:PlayMusicOperate(destPath, 1, self.m_CurVolume, self.m_CurIsLoop)
      self:PauseMusicOperate()
    end
    self:setLoading(false)
  end)
end

function musicLibraryManager:PlayQQMusic4Trigger(musicId, volume, isLoop)
  print("musicLibraryManager:PlayQQMusic4Trigger", musicId, volume, isLoop)
  self:PlayQQMusic(musicId, volume, isLoop)
end

function musicLibraryManager:OperateQQMusic4Trigger(operate)
  if operate == QQMUSICOP.PAUSE then
    self:PauseQQMusic()
  elseif operate == QQMUSICOP.RESUME then
    self:ResumeQQMusic()
  elseif operate == QQMUSICOP.STOP then
    self:StopQQMusic()
  end
end

function musicLibraryManager:PlayMusicOperate(url, playType, volume, isLoop)
  self.isPlaying = true
  self:setLoading(false, true)
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():PlayMusicOperate(url, playType, volume, isLoop)
    local waitTime, delay, maxWait = 0, 0.25, 5
    threadpool:work(function()
      print("musicLibraryManager:PlayMusicOperate", 1)
      while not QQMusicPlayer4Trigger:GetSingletonPtr():IsMusicReady() do
        print("musicLibraryManager:PlayMusicOperate", 2)
        waitTime = waitTime + delay
        threadpool:wait(delay)
        if waitTime >= maxWait then
          break
        end
      end
      print("musicLibraryManager:PlayMusicOperate", 3)
      if self.m_CurState == 2 then
        self:PauseMusicOperate()
      elseif self.m_CurState == 0 then
        self:StopMusicOperate()
      end
    end)
  end
end

function musicLibraryManager:PauseMusicOperate()
  self.isPlaying = false
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():PauseMusicOperate()
  end
end

function musicLibraryManager:ResumeMusicOperate()
  self.isPlaying = true
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():ResumeMusicOperate()
  end
end

function musicLibraryManager:StopMusicOperate()
  self.isPlaying = false
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():StopMusicOperate()
  end
end

function musicLibraryManager:ReleaseMusicOperate()
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():Release()
  end
end

function musicLibraryManager:PostTriggerEvent(eventType, musicId, objid)
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():PostTriggerEvent(eventType, musicId, objid)
  end
end

function musicLibraryManager:GetPlayMode()
  return self.userData.playMode
end

function musicLibraryManager:SetPlayMode(mode)
  self.userData.playMode = mode
end

function musicLibraryManager:GetCanChooseSong()
  return self.userData.bCanChooseSong
end

function musicLibraryManager:SetCanChooseSong(bl)
  self.userData.bCanChooseSong = bl
end

function musicLibraryManager:GetPresetSongList()
  return self.userData.presetSongList or {}
end

function musicLibraryManager:SetPresetSongList(list)
  self.userData.presetSongList = list
end

function musicLibraryManager:ResetUserData()
  self.userData = table.clone(self:ReadUserData())
end

function musicLibraryManager:GetDataKey()
  return "musicLibraryData"
end

function musicLibraryManager:SaveUserData()
  local key = self:GetDataKey()
  if key then
    local data = {}
    data.playMode = self.userData.playMode
    data.bCanChooseSong = self.userData.bCanChooseSong
    data.presetSongList = self.userData.presetSongList
    WorldMgr:getGameMakerManager():UpdateWGlobalExt(key, data)
    WorldMgr:getGameMakerManager():saveWGlobalExtToFile(CurWorld:getOWID())
  end
end

function musicLibraryManager:ReadUserData()
  local key = self:GetDataKey()
  if key then
    return WorldMgr:getGameMakerManager():GetWGlobalExtValue(key) or {}
  end
  return {}
end

function musicLibraryManager:isOpen()
  if ns_version and ns_version.presetmusic_config then
    return check_apiid_ver_conditions2(ns_version.presetmusic_config)
  end
  return false
end
