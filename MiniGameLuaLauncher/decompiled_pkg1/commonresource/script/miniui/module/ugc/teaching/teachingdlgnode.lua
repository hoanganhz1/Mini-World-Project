local TeachingDlgNode = ClassEx("TeachingDlgNode")

function TeachingDlgNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TeachingDlgNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TeachingDlgNode:InitData()
  self.pageData = {
    stepsData = {},
    currentStep = 1,
    currentVideoTime = 1
  }
  self.baseSize = nil
  self.middleSize = TeachingDef.mediaSize.middle
  self.smallSize = TeachingDef.mediaSize.small
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.nothing
  self.backMediaSizeType = TeachingDef.mediaSize_type.nothing
end

function TeachingDlgNode:InitUI()
  self.fullScreenSize = {width = 0, height = 0}
  self.widgets = {}
  if self.root then
    self.widgets.bg = self.root:getChild("bg")
    self.widgets.stepFrame = self.root:getChild("stepFrame")
    self.widgets.closeBtn = self.root:getChild("closeBtn")
    self.widgets.middleBtn = self.root:getChild("middleBtn")
    self.widgets.videoplayer = self.root:getChild("videoplayer")
    self.widgets.pictureFrame = self.root:getChild("pictureFrame")
    self.widgets.mediaArea = self.root:getChild("mediaArea")
    self.widgets.title = self.root:getChild("title")
    self.lastPos = self.root:getPosition()
    self.baseSize = self.root:getSize()
  end
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.widgets.videoplayer
  if not self.videoplayerComponent then
    self.videoplayerComponent = ClassList.TeachingVideoplayerNode.new(param)
  end
  param.root = self.widgets.stepFrame
  if not self.stepFrameComponent then
    self.stepFrameComponent = ClassList.TeachingStepFrameNode.new(param)
  end
  param.root = self.widgets.pictureFrame
  if not self.pictureFrameComponent then
    self.pictureFrameComponent = ClassList.TeachingPictureFrameNode.new(param)
  end
  self.videoplayerComponent:HideSmallWindowCloseBtn()
  self:SetMiddleBtnStatus(false)
  self:RegisterEvents()
end

function TeachingDlgNode:OnRemove()
  self:StopVideo()
  self:UnRegisterEvents()
  if self.videoplayerComponent then
    self.videoplayerComponent:OnRemove()
  end
  if self.stepFrameComponent then
    self.stepFrameComponent:OnRemove()
  end
  if self.pictureFrameComponent then
    self.pictureFrameComponent:OnRemove()
  end
  self.inited = false
  self.widgets = {}
  self.baseSize = nil
  self.pageData = {}
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.nothing
end

function TeachingDlgNode:GetEvents()
  local events = {
    [VideoplayerDef.ui_event.show_full_screen_event] = function(...)
      self:FullScreenVideoplayer()
    end,
    [VideoplayerDef.ui_event.show_middle_frame_event] = function(...)
      self:ShowMiddleScreenVideoplayer()
    end,
    [VideoplayerDef.ui_event.show_small_frame_event] = function(...)
      self:ShowSmallWindowVideoplayer()
    end,
    [VideoplayerDef.video_event.pause_video_event] = function(...)
      if self.videoplayerComponent then
        self.pageData.currentVideoTime = self.videoplayerComponent.currentVideoTime
      end
    end
  }
  return events
end

function TeachingDlgNode:RegisterEvents()
  self.eventData = self:GetEvents()
  GetInst("VideoplayerEventHandler"):regByEventTab(self.eventData)
  if self.widgets.closeBtn then
    self.teaching_click_close_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.data_event.report_close_dlg)
      self:CloseDlg()
    end)
  end
  if self.widgets.middleBtn then
    self.teaching_click_middle_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.middleBtn, UIEventType_Click, function(obj, context)
      if self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_middle then
        self:ShowSmallWindowPictureFrame()
        return
      end
      if self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_middle then
        self:ShowSmallWindowVideoplayer()
        return
      end
      if self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_small then
        self:ShowMiddleScreenPictureFrame()
        return
      end
      if self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_small then
        self:ShowMiddleScreenVideoplayer()
        return
      end
    end)
  end
  if self.widgets.pictureFrame then
    self.teaching_click_pictureFrame_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.pictureFrame, UIEventType_Click, function(obj, context)
      if self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_full then
        return
      end
      self:FullScreenPictureFrame()
    end)
  end
end

function TeachingDlgNode:UnRegisterEvents()
  GetInst("VideoplayerEventHandler"):unregByEventTab(self.eventData)
  if self.widgets.closeBtn and self.teaching_click_close_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.teaching_click_close_key)
    self.teaching_click_close_key = nil
  end
  if self.widgets.pictureFrame and self.teaching_click_pictureFrame_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.pictureFrame, self.teaching_click_pictureFrame_key)
    self.teaching_click_pictureFrame_key = nil
  end
  if self.widgets.middleBtn and self.teaching_click_middle_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.middleBtn, self.teaching_click_middle_key)
    self.teaching_click_middle_key = nil
  end
end

function TeachingDlgNode:SetMiddleBtnStatus(isOn)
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

function TeachingDlgNode:FullScreenVideoplayer()
  if self.root then
    self.lastPos = self.root:getPosition()
    self.root:setPosition(0, 0)
  end
  if self.widgets.bg then
    self.widgets.bg:setVisible(false)
  end
  if self.widgets.stepFrame then
    self.widgets.stepFrame:setVisible(false)
  end
  if self.widgets.title then
    self.widgets.title:setVisible(false)
  end
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(false)
  end
  if self.widgets.middleBtn then
    self.widgets.middleBtn:setVisible(false)
  end
  if self.videoplayerComponent then
    self.videoplayerComponent:FullScreen()
  end
  self:ShowVideoplayer()
  self:HidePictureFrame()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.enable_drag_event, false)
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
  self.backMediaSizeType = self.onShowMediaSizeType
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.video_full
end

function TeachingDlgNode:ShowMiddleScreenVideoplayer()
  if self.root then
    self.root:setPosition(self.lastPos.x, self.lastPos.y)
  end
  if self.widgets.bg then
    self.widgets.bg:setVisible(true)
  end
  if self.widgets.stepFrame then
    self.widgets.stepFrame:setVisible(true)
  end
  if self.widgets.title then
    self.widgets.title:setVisible(true)
  end
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(true)
  end
  if self.widgets.middleBtn then
    self.widgets.middleBtn:setVisible(true)
  end
  self:SetDlgMiddleSize()
  if self.videoplayerComponent then
    self.videoplayerComponent:ShowMiddleWindow()
  end
  self:SetMiddleBtnStatus(true)
  self:ShowVideoplayer()
  self:HidePictureFrame()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.enable_drag_event, true)
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.video_middle
end

function TeachingDlgNode:ShowSmallWindowVideoplayer()
  if self.root then
    self.root:setPosition(self.lastPos.x, self.lastPos.y)
  end
  if self.widgets.bg then
    self.widgets.bg:setVisible(true)
  end
  if self.widgets.stepFrame then
    self.widgets.stepFrame:setVisible(true)
  end
  if self.widgets.title then
    self.widgets.title:setVisible(true)
  end
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(true)
  end
  if self.widgets.middleBtn then
    self.widgets.middleBtn:setVisible(true)
  end
  self:SetDlgSmallSize()
  if self.videoplayerComponent then
    self.videoplayerComponent:ShowSmallWindow()
  end
  self:SetMiddleBtnStatus(false)
  self:ShowVideoplayer()
  self:HidePictureFrame()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.enable_drag_event, true)
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.video_small
end

function TeachingDlgNode:FullScreenPictureFrame()
  if self.root then
    self.lastPos = self.root:getPosition()
    self.root:setPosition(0, 0)
  end
  if self.widgets.bg then
    self.widgets.bg:setVisible(false)
  end
  if self.widgets.stepFrame then
    self.widgets.stepFrame:setVisible(false)
  end
  if self.widgets.title then
    self.widgets.title:setVisible(false)
  end
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(false)
  end
  if self.widgets.middleBtn then
    self.widgets.middleBtn:setVisible(false)
  end
  if self.pictureFrameComponent then
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.get_fullScreen_size)
    self.pictureFrameComponent:FullScreen(self.fullScreenSize.width, self.fullScreenSize.height)
  end
  self:HideVideoplayer()
  self:ShowPictureFrame()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.enable_drag_event, false)
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
  self.backMediaSizeType = self.onShowMediaSizeType
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.picture_full
end

function TeachingDlgNode:ShowMiddleScreenPictureFrame()
  if self.root then
    self.root:setPosition(self.lastPos.x, self.lastPos.y)
  end
  if self.widgets.bg then
    self.widgets.bg:setVisible(true)
  end
  if self.widgets.stepFrame then
    self.widgets.stepFrame:setVisible(true)
  end
  if self.widgets.title then
    self.widgets.title:setVisible(true)
  end
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(true)
  end
  if self.widgets.middleBtn then
    self.widgets.middleBtn:setVisible(true)
  end
  self:SetDlgMiddleSize()
  if self.pictureFrameComponent then
    self.pictureFrameComponent:ShowMiddleWindow()
  end
  self:SetMiddleBtnStatus(true)
  self:HideVideoplayer()
  self:ShowPictureFrame()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.enable_drag_event, true)
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.picture_middle
end

function TeachingDlgNode:ShowSmallWindowPictureFrame()
  if self.root then
    self.root:setPosition(self.lastPos.x, self.lastPos.y)
  end
  if self.widgets.bg then
    self.widgets.bg:setVisible(true)
  end
  if self.widgets.stepFrame then
    self.widgets.stepFrame:setVisible(true)
  end
  if self.widgets.title then
    self.widgets.title:setVisible(true)
  end
  if self.widgets.closeBtn then
    self.widgets.closeBtn:setVisible(true)
  end
  if self.widgets.middleBtn then
    self.widgets.middleBtn:setVisible(true)
  end
  self:SetDlgSmallSize()
  if self.pictureFrameComponent then
    self.pictureFrameComponent:ShowSmallWindow()
  end
  self:SetMiddleBtnStatus(false)
  self:HideVideoplayer()
  self:ShowPictureFrame()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.enable_drag_event, true)
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  self.onShowMediaSizeType = TeachingDef.mediaSize_type.picture_small
end

function TeachingDlgNode:SetDlgMiddleSize()
  if self.root then
    self.root:setSize(self.middleSize.width + 6, self.middleSize.height + 130)
    self.baseSize = self.root:getSize()
  end
  if self.widgets.mediaArea then
    self.widgets.mediaArea:setSize(self.middleSize.width, self.middleSize.height)
  end
  self:RefreshSetpFrame()
end

function TeachingDlgNode:SetDlgSmallSize()
  if self.root then
    self.root:setSize(self.smallSize.width + 6, self.smallSize.height + 130)
    self.baseSize = self.root:getSize()
  end
  if self.widgets.mediaArea then
    self.widgets.mediaArea:setSize(self.smallSize.width, self.smallSize.height)
  end
  self:RefreshSetpFrame()
end

function TeachingDlgNode:SetFullScreenSize(width, height)
  self.fullScreenSize.width = width
  self.fullScreenSize.height = height
  if self.widgets.videoplayer then
    self.widgets.videoplayer:setSize(self.fullScreenSize.width, self.fullScreenSize.height)
  end
end

function TeachingDlgNode:HideVideoplayer()
  if self.widgets.videoplayer then
    self.widgets.videoplayer:setVisible(false)
  end
end

function TeachingDlgNode:ShowVideoplayer()
  if self.widgets.videoplayer then
    self.widgets.videoplayer:setVisible(true)
  end
end

function TeachingDlgNode:HidePictureFrame()
  if self.widgets.pictureFrame then
    self.widgets.pictureFrame:setVisible(false)
  end
end

function TeachingDlgNode:ShowPictureFrame()
  if self.widgets.pictureFrame then
    self.widgets.pictureFrame:setVisible(true)
  end
end

function TeachingDlgNode:CloseDlg()
  self:StopVideo()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_teaching_dlg)
end

function TeachingDlgNode:RefreshTeachingContent(data, dataIdx)
  if data.course[dataIdx] then
    local resType = data.course[dataIdx].type
    local url = data.course[dataIdx].url
    self.pageData.stepsData = data
    self.pageData.currentStep = dataIdx
    self.pageData.messageId = data.id
    if resType and url and type(url) == "string" and url ~= "" then
      self:StopVideo()
      self:ShowDlgWithMediaSizeTypeByResType(resType, url)
      self:SetStepFrame(data, dataIdx)
    else
      self:StopVideo()
      self:ShowSmallWindowPictureFrame()
      self:SetPictureRes(nil)
    end
  end
  self:SetTitle(data)
end

function TeachingDlgNode:SetTitle(data)
  if self.widgets.title then
    if data.title and type(data.title) == "string" then
      self.widgets.title:setText(data.title)
    else
      self.widgets.title:setText("")
    end
    if self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_full or self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_full then
      self.widgets.title:setVisible(false)
    else
      self.widgets.title:setVisible(true)
    end
  end
end

function TeachingDlgNode:ShowDlgWithMediaSizeTypeByResType(resType, url)
  if resType == TeachingDef.ui_type.video then
    if self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_small or self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_small then
      self:ShowSmallWindowVideoplayer()
    elseif self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_middle or self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_middle then
      self:ShowMiddleScreenVideoplayer()
    else
      self:ShowSmallWindowVideoplayer()
    end
    self:SetVideoRes(url)
  elseif resType == TeachingDef.ui_type.image then
    if self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_small or self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_small then
      self:ShowSmallWindowPictureFrame()
    elseif self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_middle or self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_middle then
      self:ShowMiddleScreenPictureFrame()
    else
      self:ShowSmallWindowPictureFrame()
    end
    self:SetPictureRes(url)
  elseif resType == TeachingDef.ui_type.gift then
    if self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_small or self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_small then
      self:ShowSmallWindowPictureFrame()
    elseif self.onShowMediaSizeType == TeachingDef.mediaSize_type.picture_middle or self.onShowMediaSizeType == TeachingDef.mediaSize_type.video_middle then
      self:ShowMiddleScreenPictureFrame()
    else
      self:ShowSmallWindowPictureFrame()
    end
    self:SetGiftRes(url)
  else
    self:ShowSmallWindowPictureFrame()
    self:SetPictureRes(url)
  end
end

function TeachingDlgNode:SetVideoRes(url)
  if self.videoplayerComponent then
    self.videoplayerComponent:PlayVideo(url)
  end
end

function TeachingDlgNode:SetPictureRes(url)
  if self.pictureFrameComponent then
    self.pictureFrameComponent:SetPicture(url)
  end
end

function TeachingDlgNode:SetGiftRes(url)
  if self.pictureFrameComponent then
    self.pictureFrameComponent:SetGift(url)
  end
end

function TeachingDlgNode:SetStepFrame(data, index)
  if self.stepFrameComponent then
    self.stepFrameComponent:RefreshStepFrame(data, index)
  end
end

function TeachingDlgNode:RefreshSetpFrame()
  if self.stepFrameComponent then
    self.stepFrameComponent:ChangeStepPage(0)
  end
end

function TeachingDlgNode:StopVideo()
  if self.videoplayerComponent then
    self.videoplayerComponent:StopVideoPlay()
  end
end

function TeachingDlgNode:UpdateLastPos()
  if self.root then
    self.lastPos = self.root:getPosition()
  end
end

function TeachingDlgNode:GetPageData()
  return self.pageData
end

function TeachingDlgNode:GetVideoData()
  if self.videoplayerComponent then
    self.pageData.currentVideoTime = self.videoplayerComponent.currentVideoTime
    self.pageData.totalVideoTime = self.videoplayerComponent.totalVideoTime
  end
  return self.pageData
end

function TeachingDlgNode:ChangeDlgSize(offsetSize)
  if self.root and self.baseSize then
    self.root:setSize(self.baseSize.width + offsetSize.width, self.baseSize.height + offsetSize.height)
  end
end

function TeachingDlgNode:CancelFullScreen()
  if self.backMediaSizeType == TeachingDef.mediaSize_type.picture_middle then
    self:ShowMiddleScreenPictureFrame()
    return
  end
  if self.backMediaSizeType == TeachingDef.mediaSize_type.video_middle then
    self:ShowMiddleScreenVideoplayer()
    return
  end
  if self.backMediaSizeType == TeachingDef.mediaSize_type.picture_small then
    self:ShowSmallWindowPictureFrame()
    return
  end
  if self.backMediaSizeType == TeachingDef.mediaSize_type.video_small then
    self:ShowSmallWindowVideoplayer()
    return
  end
end

function TeachingDlgNode:GetOnShowMediaSizeType()
  return self.onShowMediaSizeType
end

function TeachingDlgNode:SetOnShowMediaSizeType(sizeType)
  self.onShowMediaSizeType = sizeType
end
