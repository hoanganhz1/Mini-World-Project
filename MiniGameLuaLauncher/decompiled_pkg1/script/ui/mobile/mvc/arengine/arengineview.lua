local ModelType = {
  AVATAR = 0,
  SKIN = 1,
  ROLE = 2,
  MONSTER = 3
}
local AREngineView = {
  m_iInitModelViewAngle = 0,
  FCM_MODEL_ANIM_FILENAME = "ar_custom_model_standard5",
  FCM_MODEL_ANIM_BASE_PATH = "entity/custommodel/",
  FCM_MODEL_FILE_UIN = -999,
  CUSTOM_MODEL_MAP_OWID = 33621406308441,
  AVATAR_BODY_PATH = "entity/player/player12/body.omod",
  AVATAR_ID = 99,
  m_bIsSwept = false,
  m_bHasRotated = false,
  m_iActorPosX = 0,
  m_iActorPosY = 0,
  m_bIsFingerMovedVertically = false,
  m_bIsModelViewFirstClicked = true,
  m_bIsRotatingModel = false,
  m_iFirstTapTime = 0,
  m_tModelAngle = {
    agSwitch = true,
    xAngle = 0,
    yAngle = 0,
    zAngle = 0
  },
  m_fModelViewAnchorOffsetX = 0,
  m_fModelViewAnchorOffsetY = 0,
  m_fDragBtnAnchorOffsetX = 0,
  m_fDragBtnAnchorOffsetY = 0,
  m_bIsDraggingModel = false,
  m_clsModelTestingButtonsLayoutManager = nil,
  m_aFragments = {},
  MIN_MARGIN = 64,
  m_eCurModelType = ModelType.AVATAR,
  m_clsModelDragger = nil,
  m_clsModelRotator = nil
}
_G.AREngineView = AREngineView
ClassesCache:insertSuperClass(AREngineView, AbsAREngineView)

function AREngineView:init()
  self:addFragment("HWAREngineDebugView", "ARTestFrameHWDebugFrame", "ARTestFrameDebugBtn")
  self:addFragment("IOSAREngineDebugView", "ARTestFrameIOSDebugFrame", "ARTestFrameDebugBtn")
  self:addFragment("AREngineSelfTestingView", "ARTestFrameSelfTestingFrame", "ARTestFrameSelfTestingBtn")
  self:addFragment("AREngineSDKTestingView", "ARTestFrameSDKTestingFrame", "ARTestFrameSDKTestingBtn")
  self:addFragment("AREngineSkinView", "ARTestFrameSkinChoicesFrame", "ARTestFrameSkinChooseBtn")
  self:addFragment("AREngineRoleView", "ARTestFrameRoleChoicesFrame", "ARTestFrameRoleChooseBtn")
  self:addFragment("AREngineMonsterView", "ARTestFrameMonsterChoicesFrame", "ARTestFrameMonsterChooseBtn")
  self:addFragment("AREngineCustomSkinLibView", "ARTestFrameCustomSkinLibFrame", "ARTestFrameCustomSkinLibBtn")
  self:addFragment("AREngineAnimationView", "ARTestFrameSequenceIdListFrame", "ARTestFrameSequenceIdListBtn")
  self:addFragment("AREngineImitationView", "ARTestFrameAppearanceImitatedSkinChoicesFrame", "ARTestFrameAppearanceImitatedSkinChooseBtn")
end

function AREngineView:addFragment(szFragmentName, szUIRootFrameName, szSwitchBtnName)
  clsFragmentView = _G[szFragmentName]
  self[szFragmentName] = clsFragmentView
  _G[szFragmentName] = nil
  local aFragments = self.m_aFragments
  aFragments[#aFragments + 1] = clsFragmentView
  clsFragmentView:create()
  clsFragmentView.AREngineView = self
  clsFragmentView.mCallback = self.mCallback
  clsFragmentView:setRootFrameName(szUIRootFrameName)
  clsFragmentView:setSwitchButtonName(szSwitchBtnName)
end

function AREngineView:onHideOtherFragment(clsShownFragment)
  local aFragments = self.m_aFragments
  for i = 1, #aFragments do
    if aFragments[i] ~= clsShownFragment then
      aFragments[i]:hide()
      aFragments[i]:hideSwitchButton()
    end
  end
end

function AREngineView:onClearOtherFragmentCheckState(clsFragment, clientID)
  local aFragments = self.m_aFragments
  for i = 1, #aFragments do
    if aFragments[i] ~= clsFragment then
      aFragments[i]:clearCheckState()
    end
  end
  if clsFragment then
    clsFragment:clearCheckStateBut(clientID)
  end
  if self.m_eCurModelType ~= ModelType.AVATAR then
    getglobal("ARTestFrameAvatarBtn"):SetChecked(clsFragment == nil and clientID == nil)
  end
end

function AREngineView:onARSkinBtnClick()
  local modelID = this:GetClientID()
  self.AREngineSkinView:setActingSkinModel(modelID)
  self.AREngineAnimationView.m_iCurSkinId = modelID
  self.m_eCurModelType = ModelType.SKIN
  self:onClearOtherFragmentCheckState(self.AREngineSkinView, modelID)
end

function AREngineView:onARRoleBtnClick()
  local id = this:GetClientID()
  self.m_eCurModelType = ModelType.ROLE
  self.AREngineRoleView:setActingRoleModel(id)
  self:onClearOtherFragmentCheckState(self.AREngineRoleView, id)
end

function AREngineView:onARMonsterBtnClick()
  local monsterID = this:GetClientID()
  self.m_eCurModelType = ModelType.MONSTER
  self.AREngineMonsterView:setActingMonsterModel(monsterID)
  self:onClearOtherFragmentCheckState(self.AREngineMonsterView, monsterID)
end

function AREngineView:onARSequenceIdBtnClick()
  local sequenceId = this:GetClientID()
  self.AREngineAnimationView:playAnim(sequenceId)
end

function AREngineView:onARAppearanceImitatedSkinBtnClick()
  local modelID = this:GetClientID()
  AbsAREngine:imitateSkinAppearance(modelID)
  self.AREngineImitationView:clearCheckStateBut(modelID)
  local skinDef = RoleSkinCsv:get(modelID)
  if skinDef and skinDef.ShowTimeEffect then
    getglobal("ARTestFrameModelView"):playEffect(skinDef.ShowTimeEffect, 0)
  end
end

function AREngineView:updateRecordedTime()
  local fs = getglobal("ARTestFrameRecordedTime")
end

function AREngineView:displayCurLoopPlayingRow(row)
  local uiEdit = getglobal("ARTestFrameCurLoopPlayingRowEdit")
  if not uiEdit:IsShown() then
    return
  end
  uiEdit:SetText(row .. "")
end

function AREngineView:setActingAvatarModel()
  local udActorBody = AbsAREngine:getActingAvatarActorBody(self.AVATAR_BODY_PATH, self.AVATAR_ID)
  self:attachUIModelView("ARTestFrameModelView", udActorBody)
  self.m_eCurModelType = ModelType.AVATAR
  self:onClearOtherFragmentCheckState()
end

function AREngineView:setActingFullyCustomModel()
  local szFullyCustomModelAnimPath = self.FCM_MODEL_ANIM_BASE_PATH .. self.FCM_MODEL_ANIM_FILENAME .. ".fcm"
  local udActorBody = AbsAREngine:getActingFullyCustomModelActorBody(szFullyCustomModelAnimPath, self.FCM_MODEL_ANIM_FILENAME, self.FCM_MODEL_FILE_UIN)
  self:attachUIModelView("ARTestFrameReferentialModelView", udActorBody)
end

function AREngineView:displayShowARTestFrame()
  local print = Android:Localize(Android.SITUATION.HUAWEI_AR_ENGINE)
  print("displayShowARTestFrame(): ")
  local apiId = GetClientInfo():GetAppId()
  local arApiId = apiId
  if GetClientInfo():isPC() then
    arApiId = 7
    SdkManager:createBodyAR(arApiId)
  end
  if self.loadCustomModelData then
    self:loadCustomModelData()
    self.loadCustomModelData = nil
  end
  local getglobal = getglobal
  getglobal("ARTestFrame"):Show()
  HideMiniLobby()
  local AbsAREngine = _G.AbsAREngine
  self:setActingFullyCustomModel()
  self:setActingAvatarModel()
  AbsAREngine:bindModelViewLeft("ARTestFrameModelView")
  AbsAREngine:bindModelViewRight("ARTestFrameReferentialModelView")
  if not self.m_clsModelDragger then
    self.m_clsModelDragger = ModelDraggerFactory:new():setModelView(getglobal("ARTestFrameModelView")):setDragButton(getglobal("ARTestFrameDragBtn"))
  end
  if not self.m_clsModelRotator then
    self.m_clsModelRotator = ModelRotatorFactory:new():setModelView(getglobal("ARTestFrameModelView")):setModelView2(getglobal("ARTestFrameReferentialModelView")):setRotateButton(getglobal("ARTestFrameRotateBtn"))
  end
  if self.createLoadingActorBodies then
    self:createLoadingActorBodies()
    self.createLoadingActorBodies = nil
  end
  if not GetClientInfo():isPC() then
    ARInterface:addBodyAR3DRenderer()
    AbsAREngine:setARMode(true)
    getglobal("ARTestFrameBkg"):Hide()
    self:onScreenOrientationChanged()
  else
    getglobal("ARTestFrameBkg"):Show()
    AbsAREngine:setARMode(false)
    self:displayOnConfigLandscape()
  end
  if arApiId == 1 or arApiId == 7 then
    self.AREngineDebugView = self.HWAREngineDebugView
    ARInterface:enableOrientationListener()
  elseif arApiId == 45 or arApiId == 345 or arApiId == 346 then
    self.AREngineDebugView = self.IOSAREngineDebugView
    if not GetClientInfo():isPC() then
      self.m_iCurrentOrientation = self.Orientation.PORTRAIT
      ARInterface:setPortrait()
    end
  end
  self:showDebugDatum("ARTestFrameCurLoopPlayingRowEdit", "getCurLoopPlayingRow", 0)
  self:initDebugData()
end

function AREngineView:initDebugData()
  if self.AREngineDebugView.initDebugData then
    self.AREngineDebugView:initDebugData()
    self.AREngineDebugView.initDebugData = nil
  end
end

function AREngineView:createLoadingActorBodies()
  AbsAREngine:createLoadingActorBodies(self.AVATAR_BODY_PATH, self.AVATAR_ID, self.FCM_MODEL_ANIM_FILENAME, self.FCM_MODEL_FILE_UIN)
end

function AREngineView:loadCustomModelData()
  AbsAREngine:loadMapCustomModelData(33621406308441, 1154525)
  AbsAREngine:loadMapFullyCustomModelData(33621406308441, 402315353)
  AbsAREngine:loadMapFullyCustomModelData(33621406308441, 1154525)
end

function AREngineView:hideARTestFrame()
  AbsAREngine:setARMode(false)
  ARInterface:removeRenderer()
  getglobal("ARTestFrame"):Hide()
  ShowMiniLobby()
  self:detachUIModelView("ARTestFrameModelView")
  self:detachUIModelView("ARTestFrameReferentialModelView")
  AbsAREngine:stopPlayingDemo()
  AbsAREngine:setCurLoopPlayingRow(0)
  ARInterface:disableOrientationListener()
end

function AREngineView:onARTestFrameClick()
end

function AREngineView:modelTesting()
  local btnAvatar = getglobal("ARTestFrameAvatarBtn")
  if btnAvatar:IsShown() then
    btnAvatar:Hide()
    getglobal("ARTestFrameSkinChooseBtn"):Hide()
    getglobal("ARTestFrameRoleChooseBtn"):Hide()
    getglobal("ARTestFrameMonsterChooseBtn"):Hide()
    getglobal("ARTestFrameCustomSkinLibBtn"):Hide()
    getglobal("ARTestFrameSequenceIdListBtn"):Hide()
    getglobal("ARTestFrameAppearanceImitatedSkinChooseBtn"):Hide()
    getglobal("ARTestFrameDebugBtn"):Show()
    getglobal("ARTestFrameSelfTestingBtn"):Show()
    getglobal("ARTestFrameSDKTestingBtn"):Show()
    getglobal("ARTestFrameReadDemoPointsBtn"):Show()
    getglobal("ARTestFrameLoopPlayingBtn"):Show()
    getglobal("ARTestFrameCurLoopPlayingRowEdit"):Show()
    getglobal("ARTestFrameCurLoopPlayingRowEditBkg"):Show()
  else
    btnAvatar:Show()
    getglobal("ARTestFrameSkinChooseBtn"):Show()
    getglobal("ARTestFrameRoleChooseBtn"):Show()
    getglobal("ARTestFrameMonsterChooseBtn"):Show()
    getglobal("ARTestFrameCustomSkinLibBtn"):Show()
    getglobal("ARTestFrameSequenceIdListBtn"):Show()
    getglobal("ARTestFrameAppearanceImitatedSkinChooseBtn"):Show()
    getglobal("ARTestFrameDebugBtn"):Hide()
    getglobal("ARTestFrameSelfTestingBtn"):Hide()
    getglobal("ARTestFrameSDKTestingBtn"):Hide()
    getglobal("ARTestFrameReadDemoPointsBtn"):Hide()
    getglobal("ARTestFrameLoopPlayingBtn"):Hide()
    getglobal("ARTestFrameCurLoopPlayingRowEdit"):Hide()
    getglobal("ARTestFrameCurLoopPlayingRowEditBkg"):Hide()
    getglobal("ARTestFrameSelfTestingFrame"):Hide()
    getglobal("ARTestFrameSDKTestingFrame"):Hide()
    getglobal("ARTestFrameSelfTestingBtn"):DisChecked()
    getglobal("ARTestFrameSDKTestingBtn"):DisChecked()
    self:layoutParatacticButtons(self.m_clsModelTestingButtonsLayoutManager)
    self.m_clsModelTestingButtonsLayoutManager:layoutAll()
  end
end

function AREngineView:displayOnConfigLandscape()
  self.m_iCurrentOrientation = self.Orientation.LANDSCAPE
  self:onScreenOrientationChanged()
end

function AREngineView:displayOnConfigPortrait()
  self.m_iCurrentOrientation = self.Orientation.PORTRAIT
  self:onScreenOrientationChanged()
end

function AREngineView:displayResetScreenSize()
  self:onScreenOrientationChanged()
end

function AREngineView:onScreenOrientationChanged()
  local getglobal = getglobal
  local fScale = UIFrameMgr:GetScreenScale()
  local iScreenWidth = GetScreenWidth()
  local iScreenHeight = GetScreenHeight()
  local uiModelView = getglobal("ARTestFrameModelView")
  local uiReferentialModelView = getglobal("ARTestFrameReferentialModelView")
  local uiRotateView = getglobal("ARTestFrameRotateBtn")
  uiModelView:SetPoint("bottomleft", "ARTestFrame", "bottomleft", 0, 0)
  local iModelViewWidth, iModelViewHeight, iRefModelViewWidth
  if self.m_iCurrentOrientation == self.Orientation.LANDSCAPE then
    iModelViewWidth = iScreenWidth * 0.6
    iModelViewHeight = iScreenHeight * 1
    iRefModelViewWidth = iScreenWidth * 0.35
  elseif self.m_iCurrentOrientation == self.Orientation.PORTRAIT then
    iModelViewWidth = iScreenWidth * 0.6
    iModelViewHeight = iScreenHeight * 0.55
    iRefModelViewWidth = iModelViewWidth
  else
    return
  end
  uiRotateView:SetSize(iModelViewWidth, iModelViewHeight)
  uiReferentialModelView:SetSize(iRefModelViewWidth, iModelViewHeight)
  uiReferentialModelView:SetPoint("center", "ARTestFrameModelView", "right", 128, 0)
end

function AREngineView:displayData(index, data)
  if not self.AREngineDebugView then
    return
  end
  if not self.AREngineDebugView:isShown() then
    return
  end
  self.AREngineDebugView:displayData(index, data)
end

function AREngineView:onLoad()
  self:AddGameEvent()
  self.m_clsModelTestingButtonsLayoutManager = LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setOffsetX(0):setOffsetY(0):setMarginX(-4):setMarginY(4):setFromRightToLeft():setVertical():setPoint("topright"):setRelativeTo("ARTestFrameCloseBtn"):setRelativePoint("bottomright"):addIrregularUI("ARTestFrameAvatarBtn"):addIrregularUI("ARTestFrameSkinChooseBtn"):addIrregularUI("ARTestFrameRoleChooseBtn"):addIrregularUI("ARTestFrameModelTestingBtn"):addIrregularUI("ARTestFrameMonsterChooseBtn"):addIrregularUI("ARTestFrameCustomSkinLibBtn"):addIrregularUI("ARTestFrameSequenceIdListBtn"):addIrregularUI("ARTestFrameAppearanceImitatedSkinChooseBtn")
  local aFragments = self.m_aFragments
  for i = 1, #aFragments do
    aFragments[i]:onLoad()
  end
end

function AREngineView:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.OnClick, function(context)
    NewEventBridgeOldEvent(GameEventType.OnClick, context)
    arg1 = GameEventType.OnClick
    self:onGameEvent(GameEventType.OnClick)
  end)
  SubscribeGameEvent(nil, GameEventType.OnFocusLost, function(context)
    NewEventBridgeOldEvent(GameEventType.OnFocusLost, context)
    arg1 = GameEventType.OnFocusLost
    self:onGameEvent(GameEventType.OnFocusLost)
  end)
  SubscribeGameEvent(nil, GameEventType.OnEnterPressed, function(context)
    NewEventBridgeOldEvent(GameEventType.OnEnterPressed, context)
    arg1 = GameEventType.OnEnterPressed
    self:onGameEvent(GameEventType.OnEnterPressed)
  end)
end

function AREngineView:onGameEvent(szGameEvent)
  local aFragments = self.m_aFragments
  for i = 1, #aFragments do
    if aFragments[i]:onGameEvent(szGameEvent) then
      return
    end
  end
  local ge = GameEventQue:getCurEvent()
  if szGameEvent == "GE_ON_CLICK" then
    self:onClick(ge.body.onUIEvent.szUIName)
  elseif szGameEvent == "GE_ON_FOCUS_LOST" then
    self:onFocusLost(ge.body.onUIEvent.szUIName)
  elseif szGameEvent == "GE_ON_ENTER_PRESSED" then
    self:onEnterPressed(ge.body.onUIEvent.szUIName)
  end
end

function AREngineView:onUpdate()
  self:updateRecordedTime()
  local aFragments = self.m_aFragments
  for i = 1, #aFragments do
    aFragments[i]:onUpdate()
  end
end

function AREngineView:onFocusLost(szUIName)
  if szUIName == "ARTestFrameCurLoopPlayingRowEdit" then
    self:setDebugDatum("ARTestFrameCurLoopPlayingRowEdit", "getCurLoopPlayingRow", "setCurLoopPlayingRow", nil, 0)
  else
    return false
  end
  return true
end

function AREngineView:onModelViewMouseDown()
  if self.AREngineDebugView:isShown() then
    return
  end
  self.m_clsModelRotator:onRotateBtnMouseDown(arg1, arg2, arg3, arg4)
end

function AREngineView:onModelViewMouseUp()
  if self.AREngineDebugView:isShown() then
    return
  end
  self.m_clsModelRotator:onRotateBtnMouseUp(arg1, arg2)
  if os.time() - self.m_iFirstTapTime <= 0 then
    self:autoShowDragButton()
  end
end

function AREngineView:onModelViewMouseMove()
  if self.AREngineDebugView:isShown() then
    return
  end
  if self.m_clsModelDragger:isDragging() then
    return
  end
  self.m_clsModelRotator:onRotateBtnMouseMove(arg1, arg2, arg3, arg4)
  if not self.m_clsModelRotator.m_bIsModelViewFirstClicked then
    getglobal("ARTestFrameDragBtn"):Hide()
  end
end

function AREngineView:onDragBtnMouseDown()
  if self.AREngineDebugView:isShown() then
    return
  end
  self.m_clsModelDragger:onDragBtnMouseDown(arg1, arg2, arg3, arg4)
end

function AREngineView:onDragBtnMouseUp()
  if self.AREngineDebugView:isShown() then
    return
  end
  self.m_clsModelDragger:onDragBtnMouseUp(arg1, arg2)
end

function AREngineView:onDragBtnHide()
  if self.AREngineDebugView:isShown() then
    return
  end
  self.m_clsModelDragger:onDragBtnHide()
end

function AREngineView:onDragBtnMouseMove()
  if self.AREngineDebugView:isShown() then
    return
  end
  self.m_clsModelDragger:onDragBtnMouseMove(arg1, arg2, arg3, arg4)
end

function AREngineView:onEnterPressed(szUIName)
  return false
end

function AREngineView:onClick(szUIName)
  if szUIName == "MiniLobbyFrameTopHuaweiARTestBtn" then
    self:displayShowARTestFrame()
  elseif self:onClickInMainFrame(szUIName) then
  elseif self:onClickInModelTestingFrame(szUIName) then
  else
    return false
  end
  return true
end

function AREngineView:onClickInMainFrame(szUIName)
  if szUIName == "ARTestFrameCloseBtn" then
    self:hideARTestFrame()
  elseif szUIName == "ARTestFrameDebugBtn" then
    self.AREngineDebugView:switch()
  elseif szUIName == "ARTestFrameSelfTestingBtn" then
    self.AREngineSelfTestingView:switch()
  elseif szUIName == "ARTestFrameSDKTestingBtn" then
    self.AREngineSDKTestingView:switch()
  elseif szUIName == "ARTestFrameModelTestingBtn" then
    self:modelTesting()
  elseif szUIName == "ARTestFrame" then
    self:onARTestFrameClick()
  else
    return false
  end
  return true
end

function AREngineView:onClickInModelTestingFrame(szUIName)
  if szUIName == "ARTestFrameSkinChooseBtn" then
    self.AREngineSkinView:switch()
  elseif szUIName == "ARTestFrameRoleChooseBtn" then
    self.AREngineRoleView:switch()
  elseif szUIName == "ARTestFrameMonsterChooseBtn" then
    self.AREngineMonsterView:switch()
  elseif szUIName == "ARTestFrameCustomSkinLibBtn" then
    self.AREngineCustomSkinLibView:switch()
  elseif szUIName == "ARTestFrameSequenceIdListBtn" then
    self.AREngineAnimationView:switch()
  elseif szUIName == "ARTestFrameAppearanceImitatedSkinChooseBtn" then
    self.AREngineImitationView:switch()
  elseif szUIName == "ARTestFrameAvatarBtn" then
    self:setActingAvatarModel()
  else
    return false
  end
  return true
end

function AREngineView:autoShowDragButton()
  local btnDrag = getglobal("ARTestFrameDragBtn")
  if btnDrag then
    if btnDrag:IsShown() then
      btnDrag:Hide()
    else
      btnDrag:Show()
      self:setDragButtonPosition()
    end
  end
end

function AREngineView:setDragButtonPosition()
  local btnDrag = getglobal("ARTestFrameDragBtn")
  if not btnDrag then
    return
  end
  local szModelViewName = "ARTestFrameModelView"
  if not btnDrag:IsShown() then
    return
  end
  local fScale = UIFrameMgr:GetScreenScale()
  local iScreenWidth = GetScreenWidth()
  local iScreenHeight = GetScreenHeight()
  local iLeft = btnDrag:GetLeft()
  local iRight = btnDrag:GetRight()
  local iTop = btnDrag:GetTop()
  local iBottom = btnDrag:GetBottom()
  local szPoint = btnDrag:GetPoint()
  local szRelativePoint = btnDrag:GetRelativePoint()
  local MIN_MARGIN = self.MIN_MARGIN
  if MIN_MARGIN > iScreenWidth - iRight then
    if szPoint == "topleft" then
      szPoint = "topright"
    elseif szPoint == "left" then
      szPoint = "right"
    elseif szPoint == "bottomleft" then
      szPoint = "bottomright"
    end
    if szRelativePoint == "topright" then
      szRelativePoint = "topleft"
    elseif szRelativePoint == "right" then
      szRelativePoint = "left"
    elseif szRelativePoint == "bottomright" then
      szRelativePoint = "bottomleft"
    end
  elseif iLeft < MIN_MARGIN then
    if szPoint == "topright" then
      szPoint = "topleft"
    elseif szPoint == "right" then
      szPoint = "left"
    elseif szPoint == "bottomright" then
      szPoint = "bottomleft"
    end
    if szRelativePoint == "topleft" then
      szRelativePoint = "topright"
    elseif szRelativePoint == "left" then
      szRelativePoint = "right"
    elseif szRelativePoint == "bottomleft" then
      szRelativePoint = "bottomright"
    end
  end
  if iTop < MIN_MARGIN then
    if szPoint == "topright" then
      szPoint = "right"
    elseif szPoint == "right" then
      szPoint = "bottomright"
    elseif szPoint == "topleft" then
      szPoint = "left"
    elseif szPoint == "left" then
      szPoint = "bottomleft"
    end
    if szRelativePoint == "topright" then
      szRelativePoint = "right"
    elseif szRelativePoint == "right" then
      szRelativePoint = "bottomright"
    elseif szRelativePoint == "topleft" then
      szRelativePoint = "left"
    elseif szRelativePoint == "left" then
      szRelativePoint = "bottomleft"
    end
  elseif MIN_MARGIN > iScreenHeight - iBottom then
    if szPoint == "bottomright" then
      szPoint = "right"
    elseif szPoint == "right" then
      szPoint = "topright"
    elseif szPoint == "bottomleft" then
      szPoint = "left"
    elseif szPoint == "left" then
      szPoint = "topleft"
    end
    if szRelativePoint == "bottomright" then
      szRelativePoint = "right"
    elseif szRelativePoint == "right" then
      szRelativePoint = "topright"
    elseif szRelativePoint == "bottomleft" then
      szRelativePoint = "left"
    elseif szRelativePoint == "left" then
      szRelativePoint = "topleft"
    end
  end
  btnDrag:SetPoint(szPoint, szModelViewName, szRelativePoint, 0, 0)
end
