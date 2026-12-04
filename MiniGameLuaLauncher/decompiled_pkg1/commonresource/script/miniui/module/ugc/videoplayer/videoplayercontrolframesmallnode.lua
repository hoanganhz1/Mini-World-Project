local VideoplayerControlFrameSmallNode = ClassEx("VideoplayerControlFrameSmallNode")

function VideoplayerControlFrameSmallNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function VideoplayerControlFrameSmallNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function VideoplayerControlFrameSmallNode:InitData()
  self.data = {}
end

function VideoplayerControlFrameSmallNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.fastBackwardBtn = self.root:getChild("fastBackwardBtn")
    self.widgets.playBtn = self.root:getChild("playBtn")
    self.widgets.pauseBtn = self.root:getChild("pauseBtn")
    self.widgets.fastForwardBtn = self.root:getChild("fastForwardBtn")
    self.widgets.progressBar = self.root:getChild("progressBar")
    self.widgets.fullScreenBtn = self.root:getChild("fullScreenBtn")
  end
  self:RegisterEvents()
  self:HidePlayBtn()
  self:ShowPauseBtn()
end

function VideoplayerControlFrameSmallNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
end

function VideoplayerControlFrameSmallNode:RegisterEvents()
  if self.widgets.playBtn then
    self.click_play_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.playBtn, UIEventType_Click, function(obj, context)
      self:Resume()
      context:stopPropagation()
      GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.refresh_search_schedule)
    end)
  end
  if self.widgets.pauseBtn then
    self.click_pause_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.pauseBtn, UIEventType_Click, function(obj, context)
      self:Pause()
      context:stopPropagation()
      GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.refresh_search_schedule)
    end)
  end
  if self.widgets.fastBackwardBtn then
    self.click_fastBackward_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.fastBackwardBtn, UIEventType_Click, function(obj, context)
      self:FastBackward(VideoplayerDef.video_const_data.time)
      context:stopPropagation()
      GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.refresh_search_schedule)
    end)
  end
  if self.widgets.fastForwardBtn then
    self.click_fastForward_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.fastForwardBtn, UIEventType_Click, function(obj, context)
      self:FastForward(VideoplayerDef.video_const_data.time)
      context:stopPropagation()
      GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.refresh_search_schedule)
    end)
  end
  if self.widgets.fullScreenBtn then
    self.click_fullScreenBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.fullScreenBtn, UIEventType_Click, function(obj, context)
      self:FullScreen()
      context:stopPropagation()
      GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.refresh_search_schedule)
    end)
  end
end

function VideoplayerControlFrameSmallNode:UnRegisterEvents()
  if self.widgets.playBtn and self.click_play_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.playBtn, self.click_play_key)
  end
  if self.widgets.pauseBtn and self.click_pause_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.pauseBtn, self.click_pause_key)
  end
  if self.widgets.fastBackwardBtn and self.click_fastBackward_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.fastBackwardBtn, self.click_fastBackward_key)
  end
  if self.widgets.fastForwardBtn and self.click_fastForward_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.fastForwardBtn, self.click_fastForward_key)
  end
  if self.widgets.fullScreenBtn and self.click_fullScreenBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.fullScreenBtn, self.click_fullScreenBtn_key)
  end
end

function VideoplayerControlFrameSmallNode:FullScreen()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.show_full_screen_event)
end

function VideoplayerControlFrameSmallNode:Pause()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.pause_video_event)
  self:HidePauseBtn()
  self:ShowPlayBtn()
end

function VideoplayerControlFrameSmallNode:Resume()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.resume_video_event)
  self:HidePlayBtn()
  self:ShowPauseBtn()
end

function VideoplayerControlFrameSmallNode:FastBackward(time)
  if not time or type(time) ~= "number" or time < 0 then
    return
  end
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.fast_backward, time)
end

function VideoplayerControlFrameSmallNode:FastForward(time)
  if not time or type(time) ~= "number" or time < 0 then
    return
  end
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.fast_forward, time)
end

function VideoplayerControlFrameSmallNode:ShowPlayBtn()
  if self.widgets.playBtn then
    self.widgets.playBtn:setVisible(true)
  end
end

function VideoplayerControlFrameSmallNode:HidePlayBtn()
  if self.widgets.playBtn then
    self.widgets.playBtn:setVisible(false)
  end
end

function VideoplayerControlFrameSmallNode:ShowPauseBtn()
  if self.widgets.pauseBtn then
    self.widgets.pauseBtn:setVisible(true)
  end
end

function VideoplayerControlFrameSmallNode:HidePauseBtn()
  if self.widgets.pauseBtn then
    self.widgets.pauseBtn:setVisible(false)
  end
end

function VideoplayerControlFrameSmallNode:SetProgressBarValue(currentTime, totalTime)
  if type(currentTime) ~= "number" or currentTime < 0 or type(totalTime) ~= "number" or totalTime < 0 then
    return
  end
  self.currentTime = currentTime
  self.totalTime = totalTime
  local value = 0
  if totalTime == 0 then
    value = 100
  else
    value = math.floor(currentTime / totalTime * 100)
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
