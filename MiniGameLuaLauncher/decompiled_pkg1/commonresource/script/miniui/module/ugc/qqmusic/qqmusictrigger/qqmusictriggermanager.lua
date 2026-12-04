local QQMusicTriggerManager = Class("QQMusicTriggerManager")
local instance

function QQMusicTriggerManager:GetInst()
  if instance == nil then
    instance = ClassList.QQMusicTriggerManager.instance()
  end
  return instance
end

function QQMusicTriggerManager:Init()
  self.m_CurPlayingMusicId = 0
  self.m_CurVolume = 0
  self.m_CurIsLoop = false
  self.m_CurState = 0
  self.isPlaying = false
  self.isLoading = false
end

function QQMusicTriggerManager:setLoading(loading, playing)
  self.isLoading = loading
  if self.loadingCallback then
    self.loadingCallback(loading, playing)
    if loading == false then
      self.loadingCallback = nil
    end
  end
end

function QQMusicTriggerManager:OnPause()
  if self.isPlaying and QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():PauseMusicOperate()
  end
end

function QQMusicTriggerManager:OnResume()
  if self.isPlaying and self.m_CurPlayingMusicId ~= 0 and QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():ResumeMusicOperate()
  end
end

function QQMusicTriggerManager:PlayQQMusic(musicId, volume, isLoop, callback)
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

function QQMusicTriggerManager:PauseQQMusic()
  self.m_CurState = 2
  if self.isPlaying then
    self:PauseMusicOperate()
  end
end

function QQMusicTriggerManager:ResumeQQMusic()
  self.m_CurState = 1
  if not self.isPlaying then
    self:ResumeMusicOperate()
  end
end

function QQMusicTriggerManager:StopQQMusic()
  self.m_CurState = 0
  self.m_CurPlayingMusicId = 0
  self.m_CurVolume = 0
  self.m_CurIsLoop = false
  self.loadingCallback = nil
  self:StopMusicOperate()
end

function QQMusicTriggerManager:GetFormat(url)
  local ret = string.find(url or "", ".m4a?", 1, true)
  if ret then
    return ".m4a"
  end
  return ".mp3"
end

function QQMusicTriggerManager:PlayMuiscPC(detail)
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

function QQMusicTriggerManager:TransCodeAndPlayMusic(savePath, fileFormat, song_id)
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

function QQMusicTriggerManager:PlayQQMusic4Trigger(musicId, volume, isLoop)
  print("QQMusicTriggerManager:PlayQQMusic4Trigger", musicId, volume, isLoop)
  self:PlayQQMusic(musicId, volume, isLoop)
end

function QQMusicTriggerManager:OperateQQMusic4Trigger(operate)
  if operate == QQMUSICOP.PAUSE then
    self:PauseQQMusic()
  elseif operate == QQMUSICOP.RESUME then
    self:ResumeQQMusic()
  elseif operate == QQMUSICOP.STOP then
    self:StopQQMusic()
  end
end

function QQMusicTriggerManager:PlayMusicOperate(url, playType, volume, isLoop)
  self.isPlaying = true
  self:setLoading(false, true)
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():PlayMusicOperate(url, playType, volume, isLoop)
    local waitTime, delay, maxWait = 0, 0.25, 5
    threadpool:work(function()
      print("QQMusicTriggerManager:PlayMusicOperate", 1)
      while not QQMusicPlayer4Trigger:GetSingletonPtr():IsMusicReady() do
        print("QQMusicTriggerManager:PlayMusicOperate", 2)
        waitTime = waitTime + delay
        threadpool:wait(delay)
        if waitTime >= maxWait then
          break
        end
      end
      print("QQMusicTriggerManager:PlayMusicOperate", 3)
      if self.m_CurState == 2 then
        self:PauseMusicOperate()
      elseif self.m_CurState == 0 then
        self:StopMusicOperate()
      end
    end)
  end
end

function QQMusicTriggerManager:PauseMusicOperate()
  self.isPlaying = false
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():PauseMusicOperate()
  end
end

function QQMusicTriggerManager:ResumeMusicOperate()
  self.isPlaying = true
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():ResumeMusicOperate()
  end
end

function QQMusicTriggerManager:StopMusicOperate()
  self.isPlaying = false
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():StopMusicOperate()
  end
end

function QQMusicTriggerManager:ReleaseMusicOperate()
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():Release()
  end
end

function QQMusicTriggerManager:PostTriggerEvent(eventType, musicId, objid)
  if QQMusicPlayer4Trigger and QQMusicPlayer4Trigger:GetSingletonPtr() then
    QQMusicPlayer4Trigger:GetSingletonPtr():PostTriggerEvent(eventType, musicId, objid)
  end
end
