local VideoplayerSmallFrameNode = ClassEx("VideoplayerSmallFrameNode")

function VideoplayerSmallFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function VideoplayerSmallFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function VideoplayerSmallFrameNode:InitData()
  self.data = {}
  self.onShowScreenType = VideoplayerDef.mediaSize_type.nothing
end

function VideoplayerSmallFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.closeBtn = self.root:getChild("closeBtn")
    self.widgets.middleBtn = self.root:getChild("middleBtn")
    self.widgets.videoArea = self.root:getChild("videoArea")
    self.widgets.playControlFrame = self.root:getChild("playControlFrame")
    self.widgets.middleScreen = self.root:getChild("middleScreen")
    self.widgets.maskFrame = self.root:getChild("maskFrame")
    self.widgets.bg = self.root:getChild("bg")
    if self.widgets.maskFrame then
      self.widgets.replayBtn = self.widgets.maskFrame:getChild("replayBtn")
      if self.widgets.replayBtn then
        self.widgets.replayBtnText = self.widgets.replayBtn:getChild("text")
        if self.widgets.replayBtnText then
          self.widgets.replayBtnText:setText(GetS(300356))
        end
      end
      self.widgets.retryBtn = self.widgets.maskFrame:getChild("retryBtn")
      self.widgets.loadingFrame = self.widgets.maskFrame:getChild("loadingFrame")
    end
    local param = {
      parent = self,
      model = self.model
    }
    param.root = self.widgets.playControlFrame
    if not self.playControlSmallFrameComponent then
      self.playControlSmallFrameComponent = ClassList.VideoplayerControlFrameSmallNode.new(param)
    end
    param.root = self.widgets.middleScreen
    if not self.playControlMiddleFrameComponent then
      self.playControlMiddleFrameComponent = ClassList.VideoplayerControlFrameMiddleNode.new(param)
    end
    self.lastPos = self.root:getPosition()
    self.videoAreaLastPos = self.widgets.videoArea:getPosition()
  end
  self:RegisterEvents()
  self:HideMaskFrame()
  self:HidePlayControlFrame()
end

function VideoplayerSmallFrameNode:OnRemove()
  self:UnRegisterEvents()
  if self.playControlSmallFrameComponent then
    self.playControlSmallFrameComponent:OnRemove()
  end
  if self.playControlMiddleFrameComponent then
    self.playControlMiddleFrameComponent:OnRemove()
  end
  self.inited = false
  self.widgets = {}
end

function VideoplayerSmallFrameNode:GetEvents()
  local events = {
    [VideoplayerDef.ui_event.refresh_search_schedule] = function(...)
      self:RegSearchSchedule()
    end,
    [VideoplayerDef.ui_event.show_replay_event] = function(eventName)
      self:ShowMaskFrame(VideoplayerDef.video_status.over)
    end,
    [VideoplayerDef.ui_event.update_video_time] = function(eventName, currentTime, totalTime)
      self:UpdateVideoTime(currentTime, totalTime)
    end
  }
  return events
end

function VideoplayerSmallFrameNode:RegisterEvents()
  if self.root then
    self.click_frame_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Click, function(obj, context)
      if self.isShowMaskFrame then
        return
      end
      if self.isShowPlayControlFrame then
        self:HidePlayControlFrame()
      else
        self:ShowPlayControlFrame()
      end
    end)
  end
  if self.widgets.closeBtn then
    self.click_close_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseVideoPlayer()
    end)
  end
  if self.widgets.middleBtn then
    self.click_middle_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.middleBtn, UIEventType_Click, function(obj, context)
      if self.onShowScreenType == VideoplayerDef.mediaSize_type.video_middle then
        self:SetWindowByMediaSizeType(VideoplayerDef.mediaSize_type.video_small)
        return
      end
      if self.onShowScreenType == VideoplayerDef.mediaSize_type.video_small then
        self:SetWindowByMediaSizeType(VideoplayerDef.mediaSize_type.video_middle)
        return
      end
    end)
  end
  if self.widgets.replayBtn then
    self.click_replay_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.replayBtn, UIEventType_Click, function(obj, context)
      self:ReplayVideo()
    end)
  end
  self.eventData = self:GetEvents()
  GetInst("VideoplayerEventHandler"):regByEventTab(self.eventData)
end

function VideoplayerSmallFrameNode:UnRegisterEvents()
  if self.widgets.closeBtn and self.click_close_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.click_close_key)
    self.click_close_key = nil
  end
  if self.widgets.middleBtn and self.click_middle_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.middleBtn, self.click_middle_key)
    self.click_middle_key = nil
  end
  if self.root and self.click_frame_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.root, self.click_frame_key)
    self.click_frame_key = nil
  end
  if self.widgets.replayBtn and self.click_replay_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.replayBtn, self.click_replay_key)
    self.click_replay_key = nil
  end
  GetInst("VideoplayerEventHandler"):unregByEventTab(self.eventData)
  self:UnRegSearchSchedule()
end

function VideoplayerSmallFrameNode:SetMiddleBtnStatus(isOn)
  if self.widgets.middleBtn then
    local toBigIcon = self.widgets.middleBtn:getChild("enlarge")
    local toSmallIcon = self.widgets.middleBtn:getChild("narrow")
    if toBigIcon and toSmallIcon then
      if isOn then
        toBigIcon:setVisible(false)
        toSmallIcon:setVisible(true)
      else
        toBigIcon:setVisible(true)
        toSmallIcon:setVisible(false)
      end
    end
  end
end

function VideoplayerSmallFrameNode:CloseVideoPlayer()
  GetInst("MiniUIManager"):CloseUI("VideoplayerAutoGen")
end

function VideoplayerSmallFrameNode:ShowPlayControlFrame()
  if self.onShowScreenType == VideoplayerDef.mediaSize_type.video_middle then
    self:ShowMiddleScreenFrame()
  elseif self.onShowScreenType == VideoplayerDef.mediaSize_type.video_small then
    self:ShowSmallScreenFrame()
  end
end

function VideoplayerSmallFrameNode:ShowSmallScreenFrame()
  if self.widgets.playControlFrame then
    self.widgets.playControlFrame:setVisible(true)
  end
  if self.widgets.middleScreen then
    self.widgets.middleScreen:setVisible(false)
  end
  self:HideMaskFrame()
  self.isShowPlayControlFrame = true
  self:RegSearchSchedule()
end

function VideoplayerSmallFrameNode:ShowMiddleScreenFrame()
  if self.widgets.middleScreen then
    self.widgets.middleScreen:setVisible(true)
  end
  if self.widgets.playControlFrame then
    self.widgets.playControlFrame:setVisible(false)
  end
  self:HideMaskFrame()
  self.isShowPlayControlFrame = true
  self:RegSearchSchedule()
end

function VideoplayerSmallFrameNode:UnRegSearchSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function VideoplayerSmallFrameNode:RegSearchSchedule()
  self:UnRegSearchSchedule()
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    self:HidePlayControlFrame()
  end, 5, 0, 0, false)
end

function VideoplayerSmallFrameNode:HidePlayControlFrame()
  self:HideSmallScreenFrame()
  self:HideMiddleScreenFrame()
  self.isShowPlayControlFrame = false
  self:UnRegSearchSchedule()
end

function VideoplayerSmallFrameNode:HideSmallScreenFrame()
  if self.widgets.playControlFrame then
    self.widgets.playControlFrame:setVisible(false)
  end
end

function VideoplayerSmallFrameNode:HideMiddleScreenFrame()
  if self.widgets.middleScreen then
    self.widgets.middleScreen:setVisible(false)
  end
end

function VideoplayerSmallFrameNode:ShowCloseBtn()
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(true)
  end
end

function VideoplayerSmallFrameNode:HideCloseBtn()
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(false)
  end
end

function VideoplayerSmallFrameNode:ShowMiddleBtn()
  if self.widgets.middleBtn then
    self.widgets.middleBtn:setVisible(true)
  end
end

function VideoplayerSmallFrameNode:HideMiddleBtn()
  if self.widgets.middleBtn then
    self.widgets.middleBtn:setVisible(false)
  end
end

function VideoplayerSmallFrameNode:ShowMaskFrame(videoStatus)
  if type(videoStatus) ~= "number" or self.onShowScreenType == VideoplayerDef.mediaSize_type.video_full then
    return
  end
  if self.widgets.maskFrame then
    self:SetMaskFrameSize()
    self.widgets.maskFrame:setVisible(true)
  end
  if videoStatus == VideoplayerDef.video_status.over then
    if self.widgets.replayBtn then
      self.widgets.replayBtn:setVisible(true)
    end
    if self.widgets.retryBtn then
      self.widgets.retryBtn:setVisible(false)
    end
    if self.widgets.loadingFrame then
      self.widgets.loadingFrame:setVisible(false)
    end
  elseif videoStatus == VideoplayerDef.video_status.loading then
    if self.widgets.replayBtn then
      self.widgets.replayBtn:setVisible(false)
    end
    if self.widgets.retryBtn then
      self.widgets.retryBtn:setVisible(false)
    end
    if self.widgets.loadingFrame then
      self.widgets.loadingFrame:setVisible(true)
    end
  elseif videoStatus == VideoplayerDef.video_status.network_error then
    if self.widgets.replayBtn then
      self.widgets.replayBtn:setVisible(false)
    end
    if self.widgets.retryBtn then
      self.widgets.retryBtn:setVisible(false)
    end
    if self.widgets.loadingFrame then
      self.widgets.loadingFrame:setVisible(false)
    end
  end
  self.isShowMaskFrame = true
  self:HidePlayControlFrame()
end

function VideoplayerSmallFrameNode:SetMaskFrameSize()
  if self.widgets.maskFrame then
    if self.onShowScreenType == VideoplayerDef.mediaSize_type.video_middle then
      self.widgets.maskFrame:setSize(VideoplayerDef.mediaSize.middle.width + 6, VideoplayerDef.mediaSize.middle.height + 48)
      if self.widgets.replayBtn then
        self.widgets.replayBtn:setScale(1.5, 1.5)
      end
    elseif self.onShowScreenType == VideoplayerDef.mediaSize_type.video_small then
      self.widgets.maskFrame:setSize(VideoplayerDef.mediaSize.small.width + 6, VideoplayerDef.mediaSize.small.height + 48)
      if self.widgets.replayBtn then
        self.widgets.replayBtn:setScale(1, 1)
      end
    end
  end
end

function VideoplayerSmallFrameNode:HideMaskFrame()
  if self.widgets.maskFrame then
    self.widgets.maskFrame:setVisible(false)
  end
  self.isShowMaskFrame = false
end

function VideoplayerSmallFrameNode:FullScreen(width, height)
  self.onShowScreenType = VideoplayerDef.mediaSize_type.video_full
  if self.root then
    self.lastPos = self.root:getPosition()
    self.root:setPosition(0, 0)
  end
  self:HideCloseBtn()
  self:HideMiddleBtn()
  self:HidePlayControlFrame()
  self:HideMaskFrame()
  if self.widgets.videoArea then
    self.widgets.videoArea:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.videoAreaLastPos = self.widgets.videoArea:getPosition()
    self.widgets.videoArea:setPosition(0, 0)
    self.widgets.videoArea:setSize(width, height)
    self.widgets.videoArea:setVisible(true)
    self.widgets.videoArea:setFill(1)
    if self.widgets.bg then
      self.widgets.bg:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
      self.widgets.bg:setPosition(0, 0)
      self.widgets.bg:setSize(width, height)
      self.widgets.bg:setVisible(true)
      local mask = self.widgets.bg:getChild("mask")
      if mask then
        mask:setVisible(true)
      end
      local loading = self.widgets.bg:getChild("n1")
      if loading then
        loading:setVisible(true)
      end
    end
  end
end

function VideoplayerSmallFrameNode:SetWindowByMediaSizeType(mediaSizeType)
  self.onShowScreenType = mediaSizeType
  if self.widgets.videoArea then
    self.widgets.videoArea:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets.videoArea:setPosition(self.videoAreaLastPos.x, self.videoAreaLastPos.y)
    self.widgets.videoArea:setVisible(true)
    self.widgets.videoArea:setFill(1)
    if self.widgets.bg then
      self.widgets.bg:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
      self.widgets.bg:setPosition(self.videoAreaLastPos.x, self.videoAreaLastPos.y)
      self.widgets.bg:setVisible(true)
      local mask = self.widgets.bg:getChild("mask")
      if mask then
        mask:setVisible(true)
      end
      local loading = self.widgets.bg:getChild("n1")
      if loading then
        loading:setVisible(true)
      end
    end
  end
  if self.onShowScreenType == VideoplayerDef.mediaSize_type.video_middle then
    if self.root then
      self.root:setPosition(self.lastPos.x, self.lastPos.y)
    end
    self:ShowCloseBtn()
    self:ShowMiddleBtn()
    if self.widgets.videoArea then
      self.widgets.videoArea:setSize(VideoplayerDef.mediaSize.middle.width, VideoplayerDef.mediaSize.middle.height)
    end
    if self.widgets.bg then
      self.widgets.bg:setSize(VideoplayerDef.mediaSize.middle.width, VideoplayerDef.mediaSize.middle.height)
    end
    self:SetMiddleBtnStatus(true)
  elseif self.onShowScreenType == VideoplayerDef.mediaSize_type.video_small then
    if self.root then
      self.root:setPosition(self.lastPos.x, self.lastPos.y)
    end
    self:ShowCloseBtn()
    self:ShowMiddleBtn()
    if self.widgets.videoArea then
      self.widgets.videoArea:setSize(VideoplayerDef.mediaSize.small.width, VideoplayerDef.mediaSize.small.height)
    end
    if self.widgets.bg then
      self.widgets.bg:setSize(VideoplayerDef.mediaSize.small.width, VideoplayerDef.mediaSize.small.height)
    end
    self:SetMiddleBtnStatus(false)
  end
  self:SetMaskFrameSize()
  if self.isShowPlayControlFrame then
    self:ShowPlayControlFrame()
  end
end

function VideoplayerSmallFrameNode:ResetToMiddleWindow(videoStatus)
  self.onShowScreenType = VideoplayerDef.mediaSize_type.video_middle
  if self.root then
    self.root:setPosition(self.lastPos.x, self.lastPos.y)
  end
  self:ShowCloseBtn()
  self:ShowMiddleBtn()
  if self.widgets.videoArea then
    self.widgets.videoArea:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets.videoArea:setPosition(self.videoAreaLastPos.x, self.videoAreaLastPos.y)
    self.widgets.videoArea:setSize(VideoplayerDef.mediaSize.middle.width, VideoplayerDef.mediaSize.middle.height)
    self.widgets.videoArea:setVisible(true)
    self.widgets.videoArea:setFill(1)
    if self.widgets.bg then
      self.widgets.bg:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
      self.widgets.bg:setPosition(self.videoAreaLastPos.x, self.videoAreaLastPos.y)
      self.widgets.bg:setSize(VideoplayerDef.mediaSize.middle.width, VideoplayerDef.mediaSize.middle.height)
      self.widgets.bg:setVisible(true)
      local mask = self.widgets.bg:getChild("mask")
      if mask then
        mask:setVisible(true)
      end
      local loading = self.widgets.bg:getChild("n1")
      if loading then
        loading:setVisible(true)
      end
    end
  end
  if videoStatus == VideoplayerDef.video_status.network_error or videoStatus == VideoplayerDef.video_status.loading or videoStatus == VideoplayerDef.video_status.over then
    self:ShowMaskFrame(videoStatus)
  else
    self:HideMaskFrame()
  end
  if videoStatus == VideoplayerDef.video_status.play then
    if self.playControlSmallFrameComponent then
      self.playControlSmallFrameComponent:HidePlayBtn()
      self.playControlSmallFrameComponent:ShowPauseBtn()
    end
    if self.playControlMiddleFrameComponent then
      self.playControlMiddleFrameComponent:HidePlayBtn()
      self.playControlMiddleFrameComponent:ShowPauseBtn()
    end
  elseif videoStatus == VideoplayerDef.video_status.pause then
    if self.playControlSmallFrameComponent then
      self.playControlSmallFrameComponent:HidePauseBtn()
      self.playControlSmallFrameComponent:ShowPlayBtn()
    end
    if self.playControlMiddleFrameComponent then
      self.playControlMiddleFrameComponent:HidePauseBtn()
      self.playControlMiddleFrameComponent:ShowPlayBtn()
    end
  end
  if self.isShowPlayControlFrame then
    self:ShowPlayControlFrame()
  end
end

function VideoplayerSmallFrameNode:ResetToSmallWindow(videoStatus)
  self.onShowScreenType = VideoplayerDef.mediaSize_type.video_small
  if self.root then
    self.root:setPosition(self.lastPos.x, self.lastPos.y)
  end
  self:ShowCloseBtn()
  self:ShowMiddleBtn()
  if self.widgets.videoArea then
    self.widgets.videoArea:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.widgets.videoArea:setPosition(self.videoAreaLastPos.x, self.videoAreaLastPos.y)
    self.widgets.videoArea:setSize(VideoplayerDef.mediaSize.small.width, VideoplayerDef.mediaSize.small.height)
    self.widgets.videoArea:setVisible(true)
    self.widgets.videoArea:setFill(1)
    if self.widgets.bg then
      self.widgets.bg:removeRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
      self.widgets.bg:setPosition(self.videoAreaLastPos.x, self.videoAreaLastPos.y)
      self.widgets.bg:setSize(VideoplayerDef.mediaSize.small.width, VideoplayerDef.mediaSize.small.height)
      self.widgets.bg:setVisible(true)
      local mask = self.widgets.bg:getChild("mask")
      if mask then
        mask:setVisible(true)
      end
      local loading = self.widgets.bg:getChild("n1")
      if loading then
        loading:setVisible(true)
      end
    end
  end
  if videoStatus == VideoplayerDef.video_status.network_error or videoStatus == VideoplayerDef.video_status.loading or videoStatus == VideoplayerDef.video_status.over then
    self:ShowMaskFrame(videoStatus)
  else
    self:HideMaskFrame()
  end
  if videoStatus == VideoplayerDef.video_status.play then
    if self.playControlSmallFrameComponent then
      self.playControlSmallFrameComponent:HidePlayBtn()
      self.playControlSmallFrameComponent:ShowPauseBtn()
    end
    if self.playControlMiddleFrameComponent then
      self.playControlMiddleFrameComponent:HidePlayBtn()
      self.playControlMiddleFrameComponent:ShowPauseBtn()
    end
  elseif videoStatus == VideoplayerDef.video_status.pause then
    if self.playControlSmallFrameComponent then
      self.playControlSmallFrameComponent:HidePauseBtn()
      self.playControlSmallFrameComponent:ShowPlayBtn()
    end
    if self.playControlMiddleFrameComponent then
      self.playControlMiddleFrameComponent:HidePauseBtn()
      self.playControlMiddleFrameComponent:ShowPlayBtn()
    end
  end
  if self.isShowPlayControlFrame then
    self:ShowPlayControlFrame()
  end
end

function VideoplayerSmallFrameNode:SetVideoAreaLayout(x, y, width, height)
  if self.widgets.videoArea then
    self.widgets.videoArea:setPosition(x, y)
    self.widgets.videoArea:setSize(width, height)
  end
  if self.widgets.maskFrame then
    self.widgets.maskFrame:setPosition(x, y)
    self.widgets.maskFrame:setSize(width, height)
  end
  if self.widgets.bg then
    self.widgets.bg:setPosition(x, y)
    self.widgets.bg:setSize(width, height)
  end
end

function VideoplayerSmallFrameNode:PlayVideoWithURL(url)
  if not url or type(url) ~= "string" or string.len(url) < 4 then
    return
  end
  local formatStr = string.sub(url, #url - 3, -1)
  if formatStr ~= ".mp4" then
    return
  end
  if self.widgets.videoArea then
    VideoControlMgrLua:PlayInGLoader(self.widgets.videoArea, url, VideoplayerDef.video_const_data.id, false)
  end
end

function VideoplayerSmallFrameNode:ReplayVideo()
  GetInst("VideoplayerEventHandler"):dispatcher(VideoplayerDef.video_event.reset_play)
  self:ShowPlayControlFrame()
  if self.playControlSmallFrameComponent then
    self.playControlSmallFrameComponent:HidePlayBtn()
    self.playControlSmallFrameComponent:ShowPauseBtn()
  end
  if self.playControlMiddleFrameComponent then
    self.playControlMiddleFrameComponent:HidePlayBtn()
    self.playControlMiddleFrameComponent:ShowPauseBtn()
  end
  self:HideMaskFrame()
end

function VideoplayerSmallFrameNode:UpdateVideoTime(currentTime, totalTime)
  if self.playControlSmallFrameComponent then
    self.playControlSmallFrameComponent:SetProgressBarValue(currentTime, totalTime)
  end
  if self.playControlMiddleFrameComponent then
    self.playControlMiddleFrameComponent:UpdateVideoTime(currentTime, totalTime)
  end
end
