local VideoplayerCtrl = Class("VideoplayerCtrl", ClassList.UIBaseCtrl)

function VideoplayerCtrl:Create(param)
  return ClassList.VideoplayerCtrl.new(param)
end

function VideoplayerCtrl:Init(param)
  self.super:Init(param)
end

function VideoplayerCtrl:Start()
  self:RegisterEvents()
end

function VideoplayerCtrl:Refresh()
  self.super:Refresh()
  self.drag_event_enable = true
  self.currentVideoTime = 0
  self.totalVideoTime = 0
  self.video_status = VideoplayerDef.video_status.play
  self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.video_small
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.smallFrame
  if not self.smallFrameComponent then
    self.smallFrameComponent = ClassList.VideoplayerSmallFrameNode.new(param)
  end
  param.root = self.view.widgets.fullScreenFrame
  if not self.fullScreenFrameComponent then
    self.fullScreenFrameComponent = ClassList.VideoplayerFullScreenFrameNode.new(param)
  end
  self:PlayVideo("http://mdownload.mini1.cn/latest/huacheng/dl_jd2.mp4")
end

function VideoplayerCtrl:Reset()
  self.super:Reset()
end

function VideoplayerCtrl:onRemove()
  self:UnRegisterEvents()
  if self.smallFrameComponent then
    self.smallFrameComponent:OnRemove()
  end
  if self.fullScreenFrameComponent then
    self.fullScreenFrameComponent:OnRemove()
  end
  VideoControlMgrLua:StopVideo(VideoplayerDef.video_const_data.id)
end

function VideoplayerCtrl:GetEvents()
  local events = {
    [VideoplayerDef.ui_event.show_full_screen_event] = function(...)
      self:FullScreen()
    end,
    [VideoplayerDef.ui_event.show_small_frame_event] = function(...)
      self:ShowSmallWindow()
    end,
    [VideoplayerDef.ui_event.show_middle_frame_event] = function(...)
      self:ShowMiddleWindow()
    end,
    [VideoplayerDef.ui_event.enable_drag_event] = function(eventName, enable)
      self.drag_event_enable = enable
    end,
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

function VideoplayerCtrl:RegisterEvents()
  self.smallFrame_touch_begin_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.smallFrame, UIEventType_TouchBegin, function(obj, context)
    if not self.drag_event_enable then
      return
    end
    self.currentSmallFrameTouchPos = context:getInput():getPosition()
  end)
  self.smallFrame_touch_move_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.smallFrame, UIEventType_TouchMove, function(obj, context)
    if not self.drag_event_enable then
      return
    end
    local gPos = context:getInput():getPosition()
    if not self.isMoving and (math.abs(gPos.x - self.currentSmallFrameTouchPos.x) > 4 or 4 < math.abs(gPos.y - self.currentSmallFrameTouchPos.y)) then
      self.isMoving = true
      self:SetSmallFramePos(gPos)
      self.isMoving = false
    end
  end)
  self.smallFrame_touch_end_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.smallFrame, UIEventType_TouchEnd, function(obj, context)
    if not self.drag_event_enable then
      return
    end
    self.isMoving = false
  end)
  self.eventData = self:GetEvents()
  GetInst("VideoplayerEventHandler"):regByEventTab(self.eventData)
end

function VideoplayerCtrl:UnRegisterEvents()
  if self.view.widgets.smallFrame then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.smallFrame, self.smallFrame_touch_begin_key)
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.smallFrame, self.smallFrame_touch_move_key)
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.smallFrame, self.smallFrame_touch_end_key)
  end
  GetInst("VideoplayerEventHandler"):unregByEventTab(self.eventData)
end

function VideoplayerCtrl:SetSmallFramePos(gPos)
  if self.view.widgets.smallFrame then
    local pos = self.view.widgets.smallFrame:getPosition()
    local posN = {
      x = gPos.x - self.currentSmallFrameTouchPos.x + pos.x,
      y = gPos.y - self.currentSmallFrameTouchPos.y + pos.y
    }
    posN = self:IsOverScreen(posN)
    if posN then
      self.view.widgets.smallFrame:setPosition(posN.x, posN.y)
    end
    self.currentSmallFrameTouchPos = gPos
  end
end

function VideoplayerCtrl:IsOverScreen(gPos)
  if self.view.root and self.view.widgets.smallFrame then
    local maxSize = self.view.root:getSize()
    local smallFrameSize = self.view.widgets.smallFrame:getSize()
    if gPos.x < 0 then
      gPos.x = 0
    elseif gPos.x > maxSize.width - smallFrameSize.width then
      gPos.x = maxSize.width - smallFrameSize.width
    end
    if 0 > gPos.y then
      gPos.y = 0
    elseif gPos.y > maxSize.height - smallFrameSize.height then
      gPos.y = maxSize.height - smallFrameSize.height
    end
    return gPos
  end
  return nil
end

function VideoplayerCtrl:FullScreen()
  if self.view.widgets.fullScreenFrame and self.smallFrameComponent and self.fullScreenFrameComponent then
    local screenSize = self.view.widgets.fullScreenFrame:getSize()
    self.smallFrameComponent:FullScreen(screenSize.width, screenSize.height)
    self.fullScreenFrameComponent:OnShowFullScreen(self.video_status)
    self.view:ShowFullScreenFrame()
    self.fullScreenFrameComponent:SetBackMediaSizeType(self.onShowMediaSizeType)
    self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.video_full
    GetInst("TeachingEventHandler"):dispatcher(VideoplayerDef.ui_event.enable_drag_event, false)
    if ClientCurGame then
      ClientCurGame:setOperateUI(true)
    end
  end
end

function VideoplayerCtrl:ShowMiddleWindow()
  if self.smallFrameComponent then
    self.view:HideFullScreenFrame()
    self.view:ShowSmallFrame()
    self.smallFrameComponent:ResetToMiddleWindow(self.video_status)
    self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.video_middle
    GetInst("TeachingEventHandler"):dispatcher(VideoplayerDef.ui_event.enable_drag_event, true)
    if ClientCurGame then
      ClientCurGame:setOperateUI(false)
    end
  end
end

function VideoplayerCtrl:ShowSmallWindow()
  if self.smallFrameComponent then
    self.view:HideFullScreenFrame()
    self.view:ShowSmallFrame()
    self.smallFrameComponent:ResetToSmallWindow(self.video_status)
    self.onShowMediaSizeType = VideoplayerDef.mediaSize_type.video_small
    GetInst("TeachingEventHandler"):dispatcher(VideoplayerDef.ui_event.enable_drag_event, true)
    if ClientCurGame then
      ClientCurGame:setOperateUI(false)
    end
  end
end

function VideoplayerCtrl:HideSmallWindowCloseBtn()
  if self.smallFrameComponent then
    self.smallFrameComponent:HideCloseBtn()
  end
end

function VideoplayerCtrl:PlayVideo(url)
  if self.smallFrameComponent then
    self.smallFrameComponent:PlayVideoWithURL(url)
    self.currentVideoTime = 0
    self.totalVideoTime = VideoControlMgrLua:GetVideoTotalTime(VideoplayerDef.video_const_data.id)
    self.video_status = VideoplayerDef.video_status.play
    self:OnUpdateTime(0)
    self:StartVideoTimeCount()
    self:ShowSmallWindow()
  end
end

function VideoplayerCtrl:StartVideoTimeCount()
  if self.videoSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.videoSchedulerKey)
  end
  self.videoSchedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    self:OnUpdateTime(1)
  end, 1, -1)
end

function VideoplayerCtrl:OnUpdateTime(time)
  if not time or type(time) ~= "number" then
    return
  end
  self.currentVideoTime = self.currentVideoTime + time
  if self.currentVideoTime >= self.totalVideoTime then
    self.currentVideoTime = self.totalVideoTime
    GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.show_replay_event)
    self:StopVideoTimeCount()
  elseif self.currentVideoTime < 0 then
    self.currentVideoTime = 0
  end
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.update_video_time, self.currentVideoTime, self.totalVideoTime)
end

function VideoplayerCtrl:StopVideoTimeCount()
  if self.videoSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.videoSchedulerKey)
  end
  self.videoSchedulerKey = nil
end

function VideoplayerCtrl:Pause()
  VideoControlMgrLua:PauseVideo(VideoplayerDef.video_const_data.id)
  self.video_status = VideoplayerDef.video_status.pause
  self:StopVideoTimeCount()
end

function VideoplayerCtrl:Resume()
  VideoControlMgrLua:ResumeVideo(VideoplayerDef.video_const_data.id)
  self.video_status = VideoplayerDef.video_status.play
  self:StartVideoTimeCount()
end

function VideoplayerCtrl:FastForward(time)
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
  self:StartVideoTimeCount()
end

function VideoplayerCtrl:FastBackward(time)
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
  self:StartVideoTimeCount()
end

function VideoplayerCtrl:Replay()
  VideoControlMgrLua:RePlayVideo(VideoplayerDef.video_const_data.id)
  self.video_status = VideoplayerDef.video_status.play
  self.currentVideoTime = 0
  self.totalVideoTime = VideoControlMgrLua:GetVideoTotalTime(VideoplayerDef.video_const_data.id)
  self:OnUpdateTime(0)
  self:StartVideoTimeCount()
end

function VideoplayerCtrl:StopVideoPlay()
  VideoControlMgrLua:StopVideo(VideoplayerDef.video_const_data.id)
  self.video_status = VideoplayerDef.video_status.stop
  self:StopVideoTimeCount()
end

function VideoplayerCtrl:SliderChange(progressValue)
  if type(progressValue) ~= "number" or progressValue < 0 then
    return
  end
  self.currentVideoTime = math.floor(self.totalVideoTime * progressValue)
  self:StopVideoTimeCount()
  VideoControlMgrLua:SetProgressByTime(VideoplayerDef.video_const_data.id, self.currentVideoTime)
  self:OnUpdateTime(0)
  self:StartVideoTimeCount()
end
