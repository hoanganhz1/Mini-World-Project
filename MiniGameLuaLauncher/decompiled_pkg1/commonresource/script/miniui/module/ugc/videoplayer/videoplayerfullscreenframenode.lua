local VideoplayerFullScreenFrameNode = ClassEx("VideoplayerFullScreenFrameNode")

function VideoplayerFullScreenFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function VideoplayerFullScreenFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function VideoplayerFullScreenFrameNode:InitData()
  self.data = {}
  self.backMediaSizeType = VideoplayerDef.mediaSize_type.video_small
end

function VideoplayerFullScreenFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.backBtn = self.root:getChild("backBtn")
    self.widgets.progressBar = self.root:getChild("progressBar")
    if self.widgets.progressBar then
      self.widgets.mask = self.widgets.progressBar:getChild("mask")
    end
    self.widgets.playBtn = self.root:getChild("playBtn")
    self.widgets.pauseBtn = self.root:getChild("pauseBtn")
    self.widgets.maskFrame = self.root:getChild("maskFrame")
    self.widgets.costTime = self.root:getChild("costTime")
    self.widgets.totalTime = self.root:getChild("totalTime")
    self.widgets.mask = self.root:getChild("mask")
    self.widgets.fullScreenBtn = self.root:getChild("fullScreenBtn")
    if self.widgets.maskFrame then
      self.widgets.replayBtn = self.widgets.maskFrame:getChild("replayBtn")
    end
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  self:ShowPlayControlUI(VideoplayerDef.video_status.play)
  self:HideMaskFrame()
  self:RegisterEvents()
end

function VideoplayerFullScreenFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
end

function VideoplayerFullScreenFrameNode:GetEvents()
  local events = {
    [VideoplayerDef.ui_event.show_replay_event] = function(eventName)
      self:ShowMaskFrame(VideoplayerDef.video_status.over)
    end,
    [VideoplayerDef.ui_event.update_video_time] = function(eventName, currentTime, totalTime)
      self:UpdateVideoTime(currentTime, totalTime)
    end
  }
  return events
end

function VideoplayerFullScreenFrameNode:RegisterEvents()
  if self.widgets.backBtn then
    self.click_back_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.backBtn, UIEventType_Click, function(obj, context)
      self:BackToSmallWindow()
      context:stopPropagation()
    end)
  end
  if self.widgets.playBtn then
    self.click_play_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.playBtn, UIEventType_Click, function(obj, context)
      self:Resume()
      context:stopPropagation()
    end)
  end
  if self.widgets.pauseBtn then
    self.click_pause_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.pauseBtn, UIEventType_Click, function(obj, context)
      self:Pause()
      context:stopPropagation()
    end)
  end
  if self.widgets.replayBtn then
    self.click_replay_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.replayBtn, UIEventType_Click, function(obj, context)
      self:Replay()
      context:stopPropagation()
    end)
  end
  if self.widgets.fullScreenBtn then
    self.click_frame_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.fullScreenBtn, UIEventType_Click, function(obj, context)
      if self.isShowMaskFrame then
        return
      end
      if self.isShowPlayControlFrame then
        self:HidePlayControlUI()
      else
        self:ShowPlayControlUI(self.video_status)
      end
      context:stopPropagation()
    end)
  end
  self.click_silder_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.progressBar, UIEventType_Changed, function(obj, context)
    local dataValue = context:getDataValue()
    if type(dataValue) ~= "boolean" or dataValue == false then
      return
    end
    GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.slider_change, obj:getValue() / 100)
    context:stopPropagation()
    self:RegSearchSchedule()
  end)
  if self.widgets.mask then
    self.click_mask_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mask, UIEventType_Click, function(obj, context)
      context:stopPropagation()
    end)
  end
  self.eventData = self:GetEvents()
  GetInst("VideoplayerEventHandler"):regByEventTab(self.eventData)
end

function VideoplayerFullScreenFrameNode:UnRegisterEvents()
  if self.widgets.backBtn and self.click_back_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.backBtn, self.click_back_key)
    self.click_back_key = nil
  end
  if self.widgets.playBtn and self.click_play_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.playBtn, self.click_play_key)
    self.click_play_key = nil
  end
  if self.widgets.pauseBtn and self.click_pause_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.pauseBtn, self.click_pause_key)
    self.click_pause_key = nil
  end
  if self.widgets.replayBtn and self.click_replay_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.replayBtn, self.click_replay_key)
    self.click_replay_key = nil
  end
  if self.widgets.fullScreenBtn and self.click_frame_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.fullScreenBtn, self.click_frame_key)
    self.click_frame_key = nil
  end
  if self.widgets.progressBar and self.click_silder_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.progressBar, self.click_silder_key)
    self.click_silder_key = nil
  end
  if self.widgets.mask and self.click_mask_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.mask, self.click_mask_key)
    self.click_mask_key = nil
  end
  GetInst("VideoplayerEventHandler"):unregByEventTab(self.eventData)
  self:UnRegSearchSchedule()
end

function VideoplayerFullScreenFrameNode:BackToSmallWindow()
  if self.backMediaSizeType == VideoplayerDef.mediaSize_type.video_middle then
    GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.show_middle_frame_event)
  elseif self.backMediaSizeType == VideoplayerDef.mediaSize_type.video_small then
    GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.show_small_frame_event)
  else
    GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.show_small_frame_event)
  end
end

function VideoplayerFullScreenFrameNode:ShowPlayBtn()
  if self.widgets.playBtn then
    self.widgets.playBtn:setVisible(true)
  end
end

function VideoplayerFullScreenFrameNode:HidePlayBtn()
  if self.widgets.playBtn then
    self.widgets.playBtn:setVisible(false)
  end
end

function VideoplayerFullScreenFrameNode:ShowPauseBtn()
  if self.widgets.pauseBtn then
    self.widgets.pauseBtn:setVisible(true)
  end
end

function VideoplayerFullScreenFrameNode:HidePauseBtn()
  if self.widgets.pauseBtn then
    self.widgets.pauseBtn:setVisible(false)
  end
end

function VideoplayerFullScreenFrameNode:ShowMaskFrame(videoStatus)
  if type(videoStatus) ~= "number" then
    return
  end
  if self.widgets.maskFrame then
    self.widgets.maskFrame:setVisible(true)
  end
  self:ShowPlayControlUI(VideoplayerDef.video_status.pause)
  if videoStatus == VideoplayerDef.video_status.over then
  elseif videoStatus == VideoplayerDef.video_status.loading then
  elseif videoStatus == VideoplayerDef.video_status.network_error then
  end
  self.isShowMaskFrame = true
end

function VideoplayerFullScreenFrameNode:HideMaskFrame()
  if self.widgets.maskFrame then
    self.widgets.maskFrame:setVisible(false)
  end
  self.isShowMaskFrame = false
end

function VideoplayerFullScreenFrameNode:UnRegSearchSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function VideoplayerFullScreenFrameNode:RegSearchSchedule()
  self:UnRegSearchSchedule()
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    self:HidePlayControlUI()
  end, 5, 0, 0, false)
end

function VideoplayerFullScreenFrameNode:ShowPlayControlUI(videoStatus)
  if type(videoStatus) ~= "number" then
    return
  end
  if videoStatus == VideoplayerDef.video_status.play then
    self:HidePlayBtn()
    self:ShowPauseBtn()
  elseif videoStatus == VideoplayerDef.video_status.pause then
    self:ShowPlayBtn()
    self:HidePauseBtn()
  end
  if self.widgets.costTime then
    self.widgets.costTime:setVisible(true)
  end
  if self.widgets.totalTime then
    self.widgets.totalTime:setVisible(true)
  end
  if self.widgets.progressBar then
    self.widgets.progressBar:setVisible(true)
  end
  if self.widgets.mask then
    self.widgets.mask:setVisible(true)
  end
  self.isShowPlayControlFrame = true
  self:RegSearchSchedule()
  self.video_status = videoStatus
end

function VideoplayerFullScreenFrameNode:HidePlayControlUI()
  self:HidePauseBtn()
  self:HidePlayBtn()
  if self.widgets.costTime then
    self.widgets.costTime:setVisible(false)
  end
  if self.widgets.totalTime then
    self.widgets.totalTime:setVisible(false)
  end
  if self.widgets.progressBar then
    self.widgets.progressBar:setVisible(false)
  end
  if self.widgets.mask then
    self.widgets.mask:setVisible(false)
  end
  self.isShowPlayControlFrame = false
  self:UnRegSearchSchedule()
end

function VideoplayerFullScreenFrameNode:UpdateVideoTime(currentTime, totalTime)
  if not (currentTime and totalTime) or type(currentTime) ~= "number" or currentTime < 0 or type(totalTime) ~= "number" or totalTime < 0 then
    return
  end
  local totalTimeString = self:ChangeSecondTimeToString(totalTime)
  if self.widgets.totalTime then
    self.widgets.totalTime:setText(totalTimeString)
  end
  local currentTimeString = self:ChangeSecondTimeToString(currentTime)
  if self.widgets.costTime then
    self.widgets.costTime:setText(currentTimeString)
  end
  if totalTime == 0 then
    self:SetProgressBarValue(100)
    return
  end
  self:SetProgressBarValue(math.floor(currentTime / totalTime * 100))
end

function VideoplayerFullScreenFrameNode:SetProgressBarValue(value)
  if not value or type(value) ~= "number" then
    return
  end
  if value < 0 then
    value = 0
  end
  if 100 < value then
    value = 100
  end
  if self.widgets.progressBar then
    self.widgets.progressBar:setValue(value)
  end
end

function VideoplayerFullScreenFrameNode:ChangeSecondTimeToString(time)
  local timeString = "00:00"
  if not time or type(time) ~= "number" then
    return timeString
  end
  local hour, min, second = 0
  hour, min = math.modf(time / 3600)
  min = time - hour * 3600
  min, second = math.modf(min / 60)
  second = time - min * 60
  if hour <= 0 then
    timeString = self:TimeToString(min) .. ":" .. self:TimeToString(second)
  else
    timeString = self:TimeToString(hour) .. ":" .. self:TimeToString(min) .. ":" .. self:TimeToString(second)
  end
  return timeString
end

function VideoplayerFullScreenFrameNode:TimeToString(time)
  local timeString = "00"
  if not time or type(time) ~= "number" or time <= 0 then
    return timeString
  end
  if time < 10 then
    timeString = string.format("0%d", time)
  else
    timeString = string.format("%d", time)
  end
  return timeString
end

function VideoplayerFullScreenFrameNode:Pause()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.pause_video_event)
  self:HideMaskFrame()
  self:ShowPlayControlUI(VideoplayerDef.video_status.pause)
end

function VideoplayerFullScreenFrameNode:Resume()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.resume_video_event)
  self:HideMaskFrame()
  self:ShowPlayControlUI(VideoplayerDef.video_status.play)
end

function VideoplayerFullScreenFrameNode:Replay()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.reset_play)
  self:ShowPlayControlUI(VideoplayerDef.video_status.play)
  self:HideMaskFrame()
end

function VideoplayerFullScreenFrameNode:OnShowFullScreen(videoStatus)
  if type(videoStatus) ~= "number" then
    return
  end
  self.video_status = videoStatus
  if videoStatus == VideoplayerDef.video_status.network_error or videoStatus == VideoplayerDef.video_status.loading or videoStatus == VideoplayerDef.video_status.over then
    self:ShowMaskFrame(videoStatus)
  else
    self:HideMaskFrame()
  end
  if videoStatus == VideoplayerDef.video_status.play or videoStatus == VideoplayerDef.video_status.pause then
    self:ShowPlayControlUI(videoStatus)
  end
end

function VideoplayerFullScreenFrameNode:SetBackMediaSizeType(mediaSizeType)
  self.backMediaSizeType = mediaSizeType
end

function VideoplayerFullScreenFrameNode:GetBackMediaSizeType()
  return self.backMediaSizeType
end
