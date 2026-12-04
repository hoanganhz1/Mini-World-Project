local VideoplayerControlFrameMiddleNode = ClassEx("VideoplayerControlFrameMiddleNode")

function VideoplayerControlFrameMiddleNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function VideoplayerControlFrameMiddleNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function VideoplayerControlFrameMiddleNode:InitData()
  self.data = {}
end

function VideoplayerControlFrameMiddleNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.playBtn = self.root:getChild("playBtn")
    self.widgets.pauseBtn = self.root:getChild("pauseBtn")
    self.widgets.progressBar = self.root:getChild("progressBar")
    if self.widgets.progressBar then
      self.widgets.mask = self.widgets.progressBar:getChild("mask")
    end
    self.widgets.fullScreenBtn = self.root:getChild("fullScreenBtn")
    self.widgets.costTime = self.root:getChild("costTime")
    self.widgets.totalTime = self.root:getChild("totalTime")
  end
  self:RegisterEvents()
  self:HidePlayBtn()
  self:ShowPauseBtn()
end

function VideoplayerControlFrameMiddleNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
end

function VideoplayerControlFrameMiddleNode:RegisterEvents()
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
  if self.widgets.fullScreenBtn then
    self.click_fullScreenBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.fullScreenBtn, UIEventType_Click, function(obj, context)
      self:FullScreen()
      context:stopPropagation()
      GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.refresh_search_schedule)
    end)
  end
  self.click_silder_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.progressBar, UIEventType_Changed, function(obj, context)
    local dataValue = context:getDataValue()
    if type(dataValue) ~= "boolean" or dataValue == false then
      return
    end
    GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.slider_change, obj:getValue() / 100)
    context:stopPropagation()
    GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.refresh_search_schedule)
  end)
  if self.widgets.mask then
    self.click_mask_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mask, UIEventType_Click, function(obj, context)
      context:stopPropagation()
    end)
  end
end

function VideoplayerControlFrameMiddleNode:UnRegisterEvents()
  if self.widgets.playBtn and self.click_play_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.playBtn, self.click_play_key)
    self.click_play_key = nil
  end
  if self.widgets.pauseBtn and self.click_pause_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.pauseBtn, self.click_pause_key)
    self.click_pause_key = nil
  end
  if self.widgets.fullScreenBtn and self.click_fullScreenBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.fullScreenBtn, self.click_fullScreenBtn_key)
    self.click_fullScreenBtn_key = nil
  end
  if self.widgets.progressBar and self.click_silder_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.progressBar, self.click_silder_key)
    self.click_silder_key = nil
  end
  if self.widgets.mask and self.click_mask_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.mask, self.click_mask_key)
    self.click_mask_key = nil
  end
end

function VideoplayerControlFrameMiddleNode:FullScreen()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.ui_event.show_full_screen_event)
end

function VideoplayerControlFrameMiddleNode:Pause()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.pause_video_event)
  self:HidePauseBtn()
  self:ShowPlayBtn()
end

function VideoplayerControlFrameMiddleNode:Resume()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.resume_video_event)
  self:HidePlayBtn()
  self:ShowPauseBtn()
end

function VideoplayerControlFrameMiddleNode:ShowPlayBtn()
  if self.widgets.playBtn then
    self.widgets.playBtn:setVisible(true)
  end
end

function VideoplayerControlFrameMiddleNode:HidePlayBtn()
  if self.widgets.playBtn then
    self.widgets.playBtn:setVisible(false)
  end
end

function VideoplayerControlFrameMiddleNode:ShowPauseBtn()
  if self.widgets.pauseBtn then
    self.widgets.pauseBtn:setVisible(true)
  end
end

function VideoplayerControlFrameMiddleNode:HidePauseBtn()
  if self.widgets.pauseBtn then
    self.widgets.pauseBtn:setVisible(false)
  end
end

function VideoplayerControlFrameMiddleNode:UpdateVideoTime(currentTime, totalTime)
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

function VideoplayerControlFrameMiddleNode:SetProgressBarValue(value)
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

function VideoplayerControlFrameMiddleNode:ChangeSecondTimeToString(time)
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

function VideoplayerControlFrameMiddleNode:TimeToString(time)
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
