local TeachingVideoplayerNode = ClassEx("TeachingVideoplayerNode")

function TeachingVideoplayerNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TeachingVideoplayerNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TeachingVideoplayerNode:InitData()
  self.currentVideoTime = 0
  self.totalVideoTime = 0
  self.video_status = VideoplayerDef.video_status.play
  self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.nothing
end

function TeachingVideoplayerNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.smallFrame = self.root:getChild("smallWindow")
    self.widgets.fullScreenFrame = self.root:getChild("fullScreenFrame")
    local param = {
      parent = self,
      model = self.model
    }
    param.root = self.widgets.smallFrame
    if not self.smallFrameComponent then
      self.smallFrameComponent = ClassList.VideoplayerSmallFrameNode.new(param)
    end
    param.root = self.widgets.fullScreenFrame
    if not self.fullScreenFrameComponent then
      self.fullScreenFrameComponent = ClassList.VideoplayerFullScreenFrameNode.new(param)
    end
    self:ShowSmallFrame()
    self:HideFullScreenFrame()
  end
  self:RegisterEvents()
end

function TeachingVideoplayerNode:OnRemove()
  self:UnRegisterEvents()
  if self.smallFrameComponent then
    self.smallFrameComponent:OnRemove()
  end
  if self.fullScreenFrameComponent then
    self.fullScreenFrameComponent:OnRemove()
  end
  VideoControlMgrLua:StopVideo(VideoplayerDef.video_const_data.id)
  self.inited = false
  self.widgets = {}
  self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.video_small
end

function TeachingVideoplayerNode:GetEvents()
  local events = {
    [VideoplayerDef.video_event.resume_video_event] = function(...)
      self:Resume()
    end,
    [VideoplayerDef.video_event.pause_video_event] = function(...)
      self:Pause()
    end,
    [VideoplayerDef.video_event.fast_backward] = function(eventName, time)
      self:FastBackward(time)
    end,
    [VideoplayerDef.video_event.fast_forward] = function(eventName, time)
      self:FastForward(time)
    end,
    [VideoplayerDef.video_event.slider_change] = function(eventName, progressValue)
      self:SliderChange(progressValue)
    end,
    [VideoplayerDef.video_event.reset_play] = function(eventName)
      self:Replay()
    end,
    [VideoplayerDef.ui_event.show_replay_event] = function(eventName)
      self.video_status = VideoplayerDef.video_status.over
    end,
    [VideoplayerDef.ui_event.show_loading_event] = function(eventName)
      self.video_status = VideoplayerDef.video_status.loading
    end,
    [VideoplayerDef.ui_event.show_network_error_event] = function(eventName)
      self.video_status = VideoplayerDef.video_status.network_error
    end
  }
  return events
end

function TeachingVideoplayerNode:RegisterEvents()
  self.eventData = self:GetEvents()
  GetInst("VideoplayerEventHandler"):regByEventTab(self.eventData)
end

function TeachingVideoplayerNode:UnRegisterEvents()
  self:StopVideoTimeCount()
  GetInst("VideoplayerEventHandler"):unregByEventTab(self.eventData)
end

function TeachingVideoplayerNode:ShowSmallFrame()
  if self.widgets.smallFrame then
    self.widgets.smallFrame:setVisible(true)
  end
end

function TeachingVideoplayerNode:HideSmallFrame()
  if self.widgets.smallFrame then
    self.widgets.smallFrame:setVisible(false)
  end
end

function TeachingVideoplayerNode:ShowFullScreenFrame()
  if self.widgets.fullScreenFrame then
    self.widgets.fullScreenFrame:setVisible(true)
  end
end

function TeachingVideoplayerNode:HideFullScreenFrame()
  if self.widgets.fullScreenFrame then
    self.widgets.fullScreenFrame:setVisible(false)
  end
end

function TeachingVideoplayerNode:FullScreen()
  if self.widgets.fullScreenFrame and self.smallFrameComponent and self.fullScreenFrameComponent then
    local screenSize = self.widgets.fullScreenFrame:getSize()
    self.smallFrameComponent:FullScreen(screenSize.width, screenSize.height)
    self.fullScreenFrameComponent:OnShowFullScreen(self.video_status)
    self.fullScreenFrameComponent:SetBackMediaSizeType(self.onShowMediaSizeType)
    self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.video_full
    self:ShowFullScreenFrame()
  end
end

function TeachingVideoplayerNode:ShowMiddleWindow()
  if self.smallFrameComponent then
    self:HideFullScreenFrame()
    self:ShowSmallFrame()
    self.smallFrameComponent:ResetToMiddleWindow(self.video_status)
    self.smallFrameComponent:HideCloseBtn()
    self.smallFrameComponent:HideMiddleBtn()
    self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.video_middle
  end
end

function TeachingVideoplayerNode:ShowSmallWindow()
  if self.smallFrameComponent then
    self:HideFullScreenFrame()
    self:ShowSmallFrame()
    self.smallFrameComponent:ResetToSmallWindow(self.video_status)
    self.smallFrameComponent:HideCloseBtn()
    self.smallFrameComponent:HideMiddleBtn()
    self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.video_small
  end
end

function TeachingVideoplayerNode:HideSmallWindowCloseBtn()
  if self.smallFrameComponent then
    self.smallFrameComponent:HideCloseBtn()
  end
end

function TeachingVideoplayerNode:PlayVideo(url)
  if self.smallFrameComponent then
    self.video_status = VideoplayerDef.video_status.play
    self.smallFrameComponent:PlayVideoWithURL(url)
    self.currentVideoTime = 0
    self.totalVideoTime = VideoControlMgrLua:GetVideoTotalTime(VideoplayerDef.video_const_data.id)
    self:OnUpdateTime(0)
    self:StartVideoTimeCount()
  end
end

function TeachingVideoplayerNode:StartVideoTimeCount()
  if self.videoSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.videoSchedulerKey)
  end
  self.videoSchedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    self:OnUpdateTime(1)
  end, 1, -1)
end

function TeachingVideoplayerNode:OnUpdateTime(time)
  if not time or type(time) ~= "number" then
    return
  end
  self.currentVideoTime = self.currentVideoTime + time
  if self.currentVideoTime >= self.totalVideoTime then
    self.currentVideoTime = self.totalVideoTime
    if self.video_status == VideoplayerDef.video_status.play or self.video_status == VideoplayerDef.video_status.pause then
      GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.show_replay_event)
    end
    self:StopVideoTimeCount()
  elseif self.currentVideoTime < 0 then
    self.currentVideoTime = 0
  end
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.update_video_time, self.currentVideoTime, self.totalVideoTime)
end

function TeachingVideoplayerNode:StopVideoTimeCount()
  if self.videoSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.videoSchedulerKey)
  end
  self.videoSchedulerKey = nil
end

function TeachingVideoplayerNode:Pause()
  VideoControlMgrLua:PauseVideo(VideoplayerDef.video_const_data.id)
  self.video_status = VideoplayerDef.video_status.pause
  self:StopVideoTimeCount()
end

function TeachingVideoplayerNode:Resume()
  VideoControlMgrLua:ResumeVideo(VideoplayerDef.video_const_data.id)
  self.video_status = VideoplayerDef.video_status.play
  self:StartVideoTimeCount()
end

function TeachingVideoplayerNode:FastForward(time)
  if type(time) ~= "number" or time < 0 then
    return
  end
  self:StopVideoTimeCount()
  self.currentVideoTime = self.currentVideoTime + time
  if self.currentVideoTime >= self.totalVideoTime then
    self.currentVideoTime = self.totalVideoTime
  elseif 0 > self.currentVideoTime then
    self.currentVideoTime = 0
  end
  VideoControlMgrLua:SetProgressByTime(VideoplayerDef.video_const_data.id, self.currentVideoTime)
  self:OnUpdateTime(0)
  if self.video_status == VideoplayerDef.video_status.play then
    self:StartVideoTimeCount()
  end
end

function TeachingVideoplayerNode:FastBackward(time)
  if type(time) ~= "number" or time < 0 then
    return
  end
  self:StopVideoTimeCount()
  self.currentVideoTime = self.currentVideoTime - time
  if self.currentVideoTime >= self.totalVideoTime then
    self.currentVideoTime = self.totalVideoTime
  elseif 0 > self.currentVideoTime then
    self.currentVideoTime = 0
  end
  VideoControlMgrLua:SetProgressByTime(VideoplayerDef.video_const_data.id, self.currentVideoTime)
  self:OnUpdateTime(0)
  if self.video_status == VideoplayerDef.video_status.play then
    self:StartVideoTimeCount()
  end
end

function TeachingVideoplayerNode:Replay()
  VideoControlMgrLua:RePlayVideo(VideoplayerDef.video_const_data.id)
  self.video_status = VideoplayerDef.video_status.play
  self.currentVideoTime = 0
  self.totalVideoTime = VideoControlMgrLua:GetVideoTotalTime(VideoplayerDef.video_const_data.id)
  self:OnUpdateTime(0)
  self:StartVideoTimeCount()
end

function TeachingVideoplayerNode:StopVideoPlay()
  VideoControlMgrLua:StopVideo(VideoplayerDef.video_const_data.id)
  self.video_status = VideoplayerDef.video_status.stop
  self:StopVideoTimeCount()
end

function TeachingVideoplayerNode:SliderChange(progressValue)
  if type(progressValue) ~= "number" or progressValue < 0 then
    return
  end
  self.currentVideoTime = math.floor(self.totalVideoTime * progressValue)
  self:StopVideoTimeCount()
  VideoControlMgrLua:SetProgressByTime(VideoplayerDef.video_const_data.id, self.currentVideoTime)
  self:OnUpdateTime(0)
  if self.video_status == VideoplayerDef.video_status.play then
    self:StartVideoTimeCount()
  end
end
