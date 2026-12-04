local ARMotionCaptureCtrl = Class("ARMotionCaptureCtrl", ClassList.UIBaseCtrl)

function ARMotionCaptureCtrl:Create(param)
  return ClassList.ARMotionCaptureCtrl.new(param)
end

function ARMotionCaptureCtrl:Init(param)
  local define = self.define
  define.AVATAR_BODY_PATH = "entity/player/player12/body.omod"
  define.AVATAR_ID = 99
  define.FCM_MODEL_ANIM_FILENAME = "ar_custom_model_standard5"
  define.FCM_MODEL_ANIM_BASE_PATH = "./data/w33621406308441/custommodel/fully/"
  define.FCM_MODEL_FILE_UIN = 402315353
  define.CUSTOM_MODEL_MAP_OWID = 33621406308441
  define.animTypeDefault = 1
  define.animTypes = {
    [1] = {
      nameID = 15260,
      id = 100100,
      staticId = 1
    },
    [2] = {
      nameID = 12520,
      id = 100105,
      staticId = 6
    },
    [3] = {
      nameID = 12518,
      id = 100103,
      staticId = 3
    },
    [4] = {
      nameID = 12516,
      id = 100101,
      staticId = 2
    },
    [5] = {
      nameID = 12522,
      id = 100107,
      staticId = 8
    },
    [6] = {
      nameID = 12517,
      id = 100102,
      staticId = 4
    },
    [7] = {
      nameID = 12519,
      id = 100104,
      staticId = 5
    }
  }
  define.DEMO_FILE_BASE_PATH = "res/ui/mobile/ar_engine_test_points/"
  define.DEMO_FILENAME = "ARjoint11"
  define.BOTTOM_TIPS_FADING_SECONDS = 3
  define.DELAY_SECONDS = 5
  define.GUIDANCE_DELAY_SECONDS = 3
  define.RECORDING_SECONDS = 10
  define.COUNTDOWN_SOUND_EFFECT_FILE_PATH = "sounds/ar/Countdown.ogg"
  define.RECORDING_SOUND_EFFECT_FILE_PATH = "sounds/ar/Record.ogg"
  define.RECORDING_SEQUENCE_ID = 1500103
  define.MAX_ANIM_TYPE_DISPLAY_COUNT = 5
  define.MAX_RECORD_GUIDANCE_PAGE = 6
  define.MAX_PREVIEW_GUIDANCE_PAGE = 4
  define.MAX_GUIDE_MOTION_PIC_COUNT = 23
  define.MAX_GUIDE_MOTION_KEYFRAME = 23
  define.TEST_CUSTOM_MOTION_FILE_PATH = "entity/custommotion/20491464901607951286.cmt"
  define.TEST_CUSTOM_MOTION_UIN = 204914649
  define.CUSTOM_MOTION_LOAD_SEQUENCE_ID = 1500104
  define.SkinType = {SkinLib = 1, CustomSkinLib = 2}
  define.Entry = {AR_FACTORY = 1, MINILOBBY = 2}
  self:Reset()
  self.m_clsRecordingTimer = TimerFactory:newUIUpdateTimer()
  self.m_clsDelayTimer = TimerFactory:newUIUpdateTimer()
  self.m_clsGuidanceDelayTimer = TimerFactory:newUIUpdateTimer()
  self.m_clsTipsFadingTimer = TimerFactory:newUIUpdateTimer()
  self.m_clsPreviewProgressTimer = TimerFactory:newUIUpdateTimer()
end

function ARMotionCaptureCtrl:Start()
  if GetClientInfo():isPC() then
    SdkManager:createBodyAR(45)
  end
  self.m_clsRecordingTimer:setOnTimerListener(self)
  self.m_clsDelayTimer:setOnTimerListener(self)
  self.m_clsGuidanceDelayTimer:setOnTimerListener(self)
  self.m_clsTipsFadingTimer:setOnTimerListener(self)
  self.m_clsPreviewProgressTimer:setOnTimerListener(self)
  self:RegisterEvent("GE_MVC_ON_CTRL_CALLBACK")
  AbsAREngine:setAnimTypeId(self.define.animTypes[self.define.animTypeDefault].id)
  self:deriveFromView("RecordStateView")
  self:deriveFromView("PreviewStateView")
  self:deriveFromModel("RecordStateModel")
  self:deriveFromModel("PreviewStateModel")
  self:AddGameEvent()
  AbsAREngine:setGuideMotionTextures("ARMotionCaptureGuidanceMotion", 1, self.define.MAX_GUIDE_MOTION_PIC_COUNT)
end

function ARMotionCaptureCtrl:deriveFromView(szStateClassName)
  if not szStateClassName then
    return
  end
  local clsState = _G[szStateClassName]
  local clsCtrl = getmetatable(self).__index
  local clsView = getmetatable(self.view).__index
  clsCtrl[szStateClassName] = clsState
  _G[szStateClassName] = nil
  clsState.StatePatternContainer = clsCtrl
  ClassesCache:insertSuperClass(clsState, clsView)
end

function ARMotionCaptureCtrl:deriveFromModel(szStateClassName)
  if not szStateClassName then
    return
  end
  local clsState = _G[szStateClassName]
  local clsCtrl = getmetatable(self).__index
  local clsModel = getmetatable(self.model).__index
  clsCtrl[szStateClassName] = clsState
  _G[szStateClassName] = nil
  clsState.StatePatternContainer = clsCtrl
  ClassesCache:insertSuperClass(clsState, clsModel)
end

function ARMotionCaptureCtrl:switchToRecordState()
  self.view = self.RecordStateView
  self.model = self.RecordStateModel
  local clsCtrl = getmetatable(self).__index
  clsCtrl.curStateView = self.RecordStateView
  clsCtrl.curStateModel = self.RecordStateModel
end

function ARMotionCaptureCtrl:switchToPreviewState()
  self.view = self.PreviewStateView
  self.model = self.PreviewStateModel
  local clsCtrl = getmetatable(self).__index
  clsCtrl.curStateView = self.PreviewStateView
  clsCtrl.curStateModel = self.PreviewStateModel
end

function ARMotionCaptureCtrl:Refresh()
  self:switchToRecordState()
  HideMiniLobby()
  HideLobby()
  self.curStateView:Refresh()
  local skinId = self.model:GetCurSkinID()
  if 0 < skinId then
    self.view:setActingSkinModel(skinId)
  else
    self.view:setActingAvatarModel(ARMotionCaptureSeatID)
  end
  self.curStateModel:Refresh()
  self.model:setActorBody(self.view:getActorBody())
  self.view.root:setUpdateTime(0.1)
  self:onGuideNext()
end

function ARMotionCaptureCtrl:Reset()
  self:InitChangeListViewDef()
end

function ARMotionCaptureCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MvcOnCtrlCallback, function(context)
    NewEventBridgeOldEvent(GameEventType.MvcOnCtrlCallback, context)
    arg1 = GameEventType.MvcOnCtrlCallback
    self:onEvent()
  end)
end

function ARMotionCaptureCtrl:onEvent()
  local eventData = GameEventQue:getCurEvent().body
  local eventName = arg1
  if GetInst("UIManager"):DispatchCtrlCallback(self, eventName, eventData) then
  end
end

function ARMotionCaptureCtrl:onUpdate()
  local interval = arg1
  self.m_clsRecordingTimer:onUpdate(interval)
  self.m_clsDelayTimer:onUpdate(interval)
  self.m_clsGuidanceDelayTimer:onUpdate(interval)
  self.m_clsTipsFadingTimer:onUpdate(interval)
  self.m_clsPreviewProgressTimer:onUpdate(interval)
end

function ARMotionCaptureCtrl:onTimerUpdateSecond(Timer, iCurSeconds)
  if Timer == self.m_clsRecordingTimer then
    self:onUpdateRecordingProgress(iCurSeconds)
  elseif Timer == self.m_clsDelayTimer then
    self:onUpdateDelayProgress(iCurSeconds)
  elseif Timer == self.m_clsGuidanceDelayTimer then
    self:onUpdateGuidanceDelayProgress(iCurSeconds)
  end
end

function ARMotionCaptureCtrl:onTimerUpdate(Timer, percentage)
  if Timer == self.m_clsRecordingTimer then
    self.curStateView:UpdateRecordBtnBkg(percentage)
  elseif Timer == self.m_clsTipsFadingTimer then
  else
    if Timer == self.m_clsPreviewProgressTimer then
      self:onUpdatePreviewProgress(percentage)
    else
    end
  end
end

function ARMotionCaptureCtrl:onTimerFinish(Timer)
  if Timer == self.m_clsRecordingTimer then
    self:onRecordFinish()
  elseif Timer == self.m_clsDelayTimer then
    self:onDelayFinish()
  elseif Timer == self.m_clsGuidanceDelayTimer then
    GetMusicManager():PlaySound2D(self.define.RECORDING_SOUND_EFFECT_FILE_PATH, 1)
    self:onGuideNext()
  elseif Timer == self.m_clsTipsFadingTimer then
    self.view:setBottomTipsVisibility(false)
  elseif Timer == self.m_clsPreviewProgressTimer then
    self:onPreviewFinish()
  end
end

function ARMotionCaptureCtrl:onUpdateRecordingProgress(iCurSeconds)
  self.curStateView:UpdateRecordBtn(self.define.RECORDING_SECONDS - iCurSeconds)
end

function ARMotionCaptureCtrl:onRecordFinish()
  self.curStateView:onRecordFinish()
  self.curStateModel:onRecordFinish()
  AbsAREngine:stopPlayingDemo()
  AbsAREngine:stopRecording()
  local ticks = AbsAREngine:getRecordedTicks()
  self.model.data.RecordTime = ticks / 1000
  self.model:statisticsCaptureTime()
  self:switchToPreviewState()
  self.curStateView:Refresh()
  if self.view:IsBottomTipsVisible() then
    self.view:setAnimTypeIndex(self.model:getAnimTypeIndex())
  end
  local skinId = self.model:GetCurSkinID()
  if 0 < skinId then
    self.view:setActingSkinModel(skinId)
  else
    self.view:setActingAvatarModel(ARMotionCaptureSeatID)
  end
  self.curStateModel:Refresh()
  self:onPreviewFunPlayBtnClick()
  self:onGuideNext()
end

function ARMotionCaptureCtrl:onUpdateDelayProgress(iCurSeconds)
  self.curStateView:UpdateDelayTimer(self.define.DELAY_SECONDS - iCurSeconds)
end

function ARMotionCaptureCtrl:onUpdateGuidanceDelayProgress(iCurSeconds)
  self.curStateView:UpdateDelayTimer(self.define.GUIDANCE_DELAY_SECONDS - iCurSeconds)
end

function ARMotionCaptureCtrl:onDelayFinish()
  self.curStateView:setDelayTimerVisibility(false)
  self:startRecording()
end

function ARMotionCaptureCtrl:onUpdatePreviewProgress(percentage)
  local recordTime = self.model:GetRecordTime()
  self.curStateView:UpdatePlayProgress(percentage * 100, recordTime)
  self.model:SetPauseTime(recordTime * percentage)
end

function ARMotionCaptureCtrl:onUpdateGuideMotion()
  local index = self.curStateModel:getGuideMotionIndex()
  self.curStateView:onUpdateGuideMotion(index)
  self.curStateModel:incrementGuideMotionIndex()
end

function ARMotionCaptureCtrl:onPreviewFinish()
  self.curStateModel:onPreviewFinish()
  self.curStateView:onPreviewFinish()
  local recordTime = self.model:GetRecordTime()
  self.curStateView:UpdatePlayProgress(0, recordTime)
end

function ARMotionCaptureCtrl:onModelRotateBtnMouseDown()
  self.view:onModelRotateBtnMouseDown(arg1, arg2, arg3, arg4)
end

function ARMotionCaptureCtrl:onModelRotateBtnMouseUp()
  self.view:onModelRotateBtnMouseUp(arg1, arg2)
end

function ARMotionCaptureCtrl:onModelRotateBtnMouseMove()
  self.view:onModelRotateBtnMouseMove(arg1, arg2, arg3, arg4)
end

function ARMotionCaptureCtrl:onModelDragBtnMouseDown()
  self.view:onModelDragBtnMouseDown(arg1, arg2, arg3, arg4)
end

function ARMotionCaptureCtrl:onModelDragBtnMouseUp()
  self.view:onModelDragBtnMouseUp(arg1, arg2)
end

function ARMotionCaptureCtrl:onModelDragBtnHide()
  self.view:onModelDragBtnHide(arg1, arg2)
end

function ARMotionCaptureCtrl:onModelDragBtnMouseMove()
  self.view:onModelDragBtnMouseMove(arg1, arg2, arg3, arg4)
end

function ARMotionCaptureCtrl:onGuidanceClick()
  local guideIndex = self.curStateModel:getGuideIndex()
  if self.curStateModel == self.RecordStateModel and guideIndex == 3 then
    return
  end
  self:onGuideNext()
end

function ARMotionCaptureCtrl:onGuideNext()
  if not self.curStateModel:onGuideNext() then
    self.curStateView:onGuidanceSkip()
    self.m_clsGuidanceDelayTimer:cancel()
    AbsAREngine:setGuideMotionVisibility(false)
    return
  end
  guideIndex = self.curStateModel:getGuideIndex()
  AbsAREngine:setGuideMotionVisibility(self.curStateModel == self.RecordStateModel and (guideIndex == 1 or guideIndex == 2 or guideIndex == 3 or guideIndex == 4))
  if self.curStateModel == self.RecordStateModel and guideIndex == 4 then
    self.curStateView:setDelayTimerVisibility(true)
    self.m_clsGuidanceDelayTimer:start(self.define.GUIDANCE_DELAY_SECONDS)
  else
    self.curStateView:setDelayTimerVisibility(false)
    self.m_clsGuidanceDelayTimer:cancel()
  end
  self.curStateView:onGuidePage(guideIndex)
  local guideIndex = self.curStateModel:getGuideIndex()
  if self.curStateModel == self.RecordStateModel then
    statisticsGameEventNew(50015, guideIndex)
  else
    statisticsGameEventNew(50015, guideIndex + 6)
  end
end

function ARMotionCaptureCtrl:onGuidanceSkip()
  self.curStateModel:onGuidanceSkip()
  self.curStateView:onGuidanceSkip()
  self.m_clsGuidanceDelayTimer:cancel()
  AbsAREngine:setGuideMotionVisibility(false)
  local guideIndex = self.curStateModel:getGuideIndex()
  if self.curStateModel == self.RecordStateModel then
    statisticsGameEventNew(50016, guideIndex)
  else
    statisticsGameEventNew(50016, guideIndex + 6)
  end
end

function ARMotionCaptureCtrl:onHelpBtnClick()
  if self.model:isUnderGuidance() then
    self:onGuideNext()
    return
  end
  self.view:onHelpBtnClick()
end

function ARMotionCaptureCtrl:onSetBtnClick()
  self.view:onSetBtnClick()
end

function ARMotionCaptureCtrl:onModelSelect()
  local skinId = this:GetClientID()
  self.view:onUpdateModelSelection(this, skinId)
  self.model:SetCurSkinID(skinId)
  local udActorBody = AbsAREngine:getSkinActorBody(skinId)
  self.model:setActorBody(udActorBody)
end

function ARMotionCaptureCtrl:onChangeBtnClick()
  self.view:showModelSelectionPanel(self.model:GetSkinCount())
end

function ARMotionCaptureCtrl:onDelayCaptureSwitch()
  local delay = self.model:onDelayCaptureSwitch()
  self.view:onDelayCaptureSwitch(delay)
end

function ARMotionCaptureCtrl:onCloseBtnClick()
  if self.model == self.RecordStateModel then
    self:close()
    self.model:statisticsCaptureTime()
  else
    self:restart()
  end
end

function ARMotionCaptureCtrl:onSaveBtnClick()
  self:save()
  self:close()
end

function ARMotionCaptureCtrl:close()
  if self.m_clsRecordingTimer:hasStarted() then
    AbsAREngine:stopRecording()
  end
  self.m_clsRecordingTimer:cancel()
  self.m_clsDelayTimer:cancel()
  self.m_clsGuidanceDelayTimer:cancel()
  self.m_clsTipsFadingTimer:cancel()
  self.m_clsPreviewProgressTimer:cancel()
  AbsAREngine:setGuideMotionVisibility(false)
  self.view:close()
  self.curStateView:onGuidanceSkip()
  self.curStateModel:onGuidanceSkip()
  AbsAREngine:stopPlayingDemo()
  GetInst("UIManager"):Close(self.define.uiName)
  local Entry = self.define.Entry
  local entryType = self.param.entryType
  if entryType == Entry.AR_FACTORY then
    JumpToShop()
    GetInst("UIManager"):Open("ShopARFactory", {entryType = 1})
  elseif entryType == Entry.MINILOBBY then
    ShowMiniLobby()
  else
    ShowMiniLobby()
  end
end

function ARMotionCaptureCtrl:save()
  ShowGameTips(GetS(20380))
  AbsAREngine:setAnimName(self.view:getMotionName())
  AbsAREngine:saveRecordedData()
end

function ARMotionCaptureCtrl:restart()
  self:stopPlayingPreviewData()
  self:Refresh()
  if self.view:IsBottomTipsVisible() then
    self.view:setAnimTypeIndex(self.model:getAnimTypeIndex())
  end
end

function ARMotionCaptureCtrl:FunMenuSwitchBtnClick()
  self.view:FunMenuSwitchBtnClick()
end

function ARMotionCaptureCtrl:onUIVisibilitySwitch()
  self.curStateView:switchUIVisibility()
end

function ARMotionCaptureCtrl:onSDKDebugSwitch()
  ARInterface:switchShowDebugDrawing()
end

function ARMotionCaptureCtrl:onRecordBtnClick()
  if self.model:isUnderGuidance() then
    self:onGuideNext()
    return
  end
  if self.m_clsRecordingTimer:hasStarted() then
    self:stopRecording()
    return
  end
  if not self.curStateModel:isSomebodyThere() then
    ShowGameTips("\230\145\132\229\131\143\229\140\186\230\151\160\228\186\186")
    return
  end
  if getkv("DelayCaptureState") then
    self.curStateView:setDelayTimerVisibility(true)
    self.m_clsDelayTimer:start(self.define.DELAY_SECONDS + 1)
  else
    self:startRecording()
  end
end

function ARMotionCaptureCtrl:startRecording()
  self.m_clsRecordingTimer:start(self.define.RECORDING_SECONDS)
  local animTypeIndex = self.model:getAnimTypeIndex()
  self.curStateView:startRecording()
  if self.view:IsBottomTipsVisible() then
    self.view:setAnimTypeIndex(self.model:getAnimTypeIndex())
  end
  AbsAREngine:startRecording()
  self.curStateModel:startRecording()
  statisticsGameEventNew(50013, self.define.animTypes[animTypeIndex].staticId)
end

function ARMotionCaptureCtrl:stopRecording()
  self.m_clsRecordingTimer:stop()
end

function ARMotionCaptureCtrl:onBodyCapture()
  self.curStateModel:onBodyCapture()
  self.curStateView:onBodyCapture()
end

function ARMotionCaptureCtrl:onBodyLost()
  self.curStateModel:onBodyLost()
  self.curStateView:onBodyLost()
end

function ARMotionCaptureCtrl:onResetScreenSize(iScreenWidth, iScreenHeight)
  self.view:onResetScreenSize(iScreenWidth, iScreenHeight)
end

function ARMotionCaptureCtrl:onAddModelBtnClick()
  self.view:setActingSkinModel(41)
end

function ARMotionCaptureCtrl:onPreviewFunPlayBtnClick()
  if self.m_clsPreviewProgressTimer:hasStarted() then
    self:stopPlayingPreviewData()
  else
    self:startPlayingPreviewData()
  end
end

function ARMotionCaptureCtrl:startPlayingPreviewData()
  self.curStateModel:startPlayingPreviewData()
  self.curStateView:startPlayingPreviewData()
  local recordTime = self.model:GetRecordTime()
  if 0 < recordTime then
    self.m_clsPreviewProgressTimer:start(recordTime)
  end
end

function ARMotionCaptureCtrl:stopPlayingPreviewData()
  self.m_clsPreviewProgressTimer:stop()
end

function ARMotionCaptureCtrl:onAnimTypeBtnClick()
  local lastAnimTypeIndex = self.model:getAnimTypeIndex()
  self.view:onAnimTypeBtnClick(this, lastAnimTypeIndex)
  local index = this:GetClientID()
  self.model:setAnimTypeIndex(index)
  AbsAREngine:setAnimTypeId(self.define.animTypes[index].id)
  self.m_clsTipsFadingTimer:start(self.define.BOTTOM_TIPS_FADING_SECONDS)
end

function ARMotionCaptureCtrl:onDemoTestBtnClick()
  AbsAREngine:switchPlayingDemo(self.define.DEMO_FILE_BASE_PATH .. self.define.DEMO_FILENAME .. ".txt")
end

function ARMotionCaptureCtrl:InitChangeListViewDef()
  self.define.ListDef = {
    list_width = 500,
    list_height = 650,
    cell_rows = 1,
    cell_cols = 1,
    title_width = 270,
    title_height = 80,
    cell_width = 500,
    cell_height = 200
  }
end

function ARMotionCaptureCtrl:tableCellAtIndex(tableView, idx)
  local view_name = "ARMotionCaptureChangePanelListView"
  local templateName = "CellGroupTemplate"
  local skin = self.model:GetSkinByIndex(idx + 1)
  if type(skin) ~= "table" then
    templateName = "TitleTemplate"
  end
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, templateName, view_name)
  end
  cell:Show()
  if type(skin) ~= "table" then
    self.view:UpdateCellTitle(cell, skin)
  else
    self.view:UpdateCellContent(cell, skin)
  end
  return cell
end

function ARMotionCaptureCtrl:numberOfCellsInTableView(tableView)
  return self.model:GetSkinCount()
end

function ARMotionCaptureCtrl:tableCellSizeForIndex(tableView, idx)
  local skinInfo = self.model:GetSkinByIndex(idx + 1)
  local width = tableView:GetRealWidth2()
  local ListDef = self.define.ListDef
  local cellWidth, cellHeight = ListDef.cell_width, ListDef.cell_height
  if type(skinInfo) ~= "table" then
    cellWidth = ListDef.title_width
    cellHeight = ListDef.title_height
  end
  return 0, 30, cellWidth, cellHeight
end

function ARMotionCaptureCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ARMotionCaptureCtrl:OnValueChanged()
  local totalTime = self.model.data.RecordTime
  self.view:OnValueChanged(this, totalTime)
end
