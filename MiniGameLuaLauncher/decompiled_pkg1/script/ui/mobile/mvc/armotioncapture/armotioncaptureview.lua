local ARMotionCaptureView = Class("ARMotionCaptureView", ClassList.UIBaseView)

function ARMotionCaptureView:Create(param)
  return ClassList.ARMotionCaptureView.new(param)
end

function ARMotionCaptureView:Init()
  self:initUIStaticFields()
  self:initModelRotation()
  self:initModelDrag()
  self:initAnimTypes()
  self:initSDKParams()
  self.IsRecording = false
end

function ARMotionCaptureView:initUIStaticFields()
  self.texBg = self:GetChild("Bg")
  self.fsTitle = self:GetChild("TopTitle")
  self.commonTipsBkg = self:GetChild("TipsBkg")
  self.commonTips = self:GetChild("Tips")
  self.frameTop = self:GetChild("Top")
  self.btnFunMenuSwitch = self:GetChild("FunMenuSwitchBtn", self.frameTop)
  self.FunMenuFrame = self:GetChild("FunMenu", self.frameTop)
  self.btnHelp = self:GetChild("HelpBtn", self.FunMenuFrame)
  self.btnSet = self:GetChild("SetBtn", self.FunMenuFrame)
  self.btnAchievement = self:GetChild("AchievementBtn", self.FunMenuFrame)
  self.btnPoseDetection = self:GetChild("PoseDetectionBtn", self.FunMenuFrame)
  self.btnDemoTest = self:GetChild("DemoTestBtn", self.frameTop)
  self.btnSDKDebugSwitch = self:GetChild("SDKDebugSwitchBtn", self.frameTop)
  self.btnUIVisibilitySwitch = self:GetChild("UIVisibilitySwitchBtn", self.frameTop)
  self.btnClose = self:GetChild("CloseBtn", self.frameTop)
  self.texBottomTipsBg = self:GetChild("BottomTipsBg")
  self.fsBottomTips = self:GetChild("BottomTips")
  self.frameBottom = self:GetChild("Bottom")
  self.frameMotionName = self:GetChild("MotionName", self.frameBottom)
  self.ebMotionName = self:GetChild("Edit", self.frameMotionName)
  self.CusActionsBtn = self:GetChild("CusActionsBtn", self.frameBottom)
  self.SaveBtn = self:GetChild("SaveBtn", self.frameBottom)
  self.SaveBtnGuideGesture = self:GetChild("GuideGesture", self.SaveBtn)
  self.sliderAnimTypes = self:GetChild("AnimTypesSlider", self.frameBottom)
  self.mvRecord = self:GetChild("Record")
  self.mvPreview = self:GetChild("Preview")
  self.mvRecord:setReverseTextureAlpha()
  self.btnModelRotate = self:GetChild("ModelRotateBtn")
  self.btnModelDrag = self:GetChild("ModelDragBtn")
  self.btnModelReplace = self:GetChild("ModelReplaceBtn")
  self.PreviewFun = self:GetChild("PreviewFun")
  self.PreviewFunPlayBtn = self:GetChild("PreviewFunPlayBtn")
  self.ProgressBar = self:GetChild("PreviewFunProgressBar")
  self.ProgressTime = self:GetChild("PreviewFunProgressBarTime")
  self.ProgressBarProgress = self:GetChild("PreviewFunProgressBarProgress")
  self.ProgressBarShade = self:GetChild("PreviewFunProgressBarShade")
  self.ProgressBarAnim = self:GetChild("PreviewFunProgressBarAnim")
  self.ProgressBarAnim:addBackgroundEffect("particles/ui_lz2_ar.ent", 0, 100, -430)
  self.TimerPanel = self:GetChild("TimerPanel")
  self.Timer = self:GetChild("TimerPanelTimer")
  local env = get_game_env()
  if env == 1 then
    self.btnSDKDebugSwitch:Show()
  else
    self.btnSDKDebugSwitch:Hide()
  end
  self.RecordBtn = self:GetChild("RecordBtn", self.frameBottom)
  self.RecordBtnBkg = self:GetChild("Bkg", self.RecordBtn)
  self.RecordCircle = self:GetChild("Circle", self.RecordBtn)
  self.RecordBtnIcon = self:GetChild("Icon", self.RecordBtn)
  self.RecordTimer = self:GetChild("Timer", self.RecordBtn)
  self.RecordBtnGuideGesture = self:GetChild("GuideGesture", self.RecordBtn)
  self.RecordLoading = {}
  for i = 1, 10 do
    table.insert(self.RecordLoading, i, self:GetChild("Anim" .. i, self.RecordBtn))
  end
  self.SettingPanel = self:GetChild("SettingPanel")
  self.frameHelp = self:GetChild("Help")
  self.ModelSelectionPanel = self:GetChild("ModelSelectionPanel")
  self.ModelSelectionPanelEmpty = self:GetChild("Empty", self.ModelSelectionPanel)
  self.skinListView = self:GetChild("ListView", self.ModelSelectionPanel)
  self.skinBtnList = {}
  self.frameGuidance = self:GetChild("Guidance")
  self.frameGuidanceMotion = self:GetChild("Motion", self.frameGuidance)
  self.aTexGuideMotions = {}
  for i = 1, self.define.MAX_GUIDE_MOTION_PIC_COUNT do
    self.aTexGuideMotions[i] = self:GetChild(tostring(i), self.frameGuidanceMotion)
  end
  self.btnGuidanceSkip = self:GetChild("SkipBtn", self.frameGuidance)
  self.frameGuidanceTips = self:GetChild("Tips", self.frameGuidance)
  self.fsGuidanceTipsTitle = self:GetChild("Title", self.frameGuidanceTips)
  self.fsGuidanceTipsContent = self:GetChild("Content", self.frameGuidanceTips)
  if GetClientInfo():isPC() and env == 1 then
    self.btnDemoTest:Show()
  else
    self.btnDemoTest:Hide()
  end
  local canEdit = true
  if checkSafetyCustomSkinEdit and not checkSafetyCustomSkinEdit() then
    canEdit = false
  end
  if self.frameMotionName then
    if canEdit then
      self.frameMotionName:Show()
    else
      self.frameMotionName:Hide()
    end
    if self.ebMotionName then
      self.ebMotionName:enableEdit(canEdit)
    end
  end
end

function ARMotionCaptureView:onHelpBtnClick()
  if self.frameHelp:IsShown() then
    self.frameHelp:Hide()
  else
    self.frameHelp:SetFrameLevel(10021)
    self:GetChild("Title", self.frameHelp):SetText(GetS(20362))
    self:GetChild("Content", self.frameHelp):SetText(GetS(20363))
    self.frameHelp:Show()
  end
end

function ARMotionCaptureView:onSetBtnClick()
  if self.SettingPanel:IsShown() then
    self.SettingPanel:Hide()
    return
  end
  self.SettingPanel:Show()
  local delay = getkv("DelayCaptureState")
  if delay == nil then
    delay = true
    setkv("DelayCaptureState", delay)
  end
  self:onDelayCaptureSwitch(delay)
end

function ARMotionCaptureView:onDelayCaptureSwitch(delay)
  local Dot = self:GetChild("DelayCaptureBtnPoint", self.SettingPanel)
  local Tip = self:GetChild("DelayCaptureBtnName", self.SettingPanel)
  Dot:SetGray(not delay)
  Tip:SetText(delay and GetS(21742) or GetS(21743))
  Dot:SetAnchorOffset(delay and 80 or -80, 0)
end

function ARMotionCaptureView:UpdateChangePanel()
  self.skinListView:initData(self.skinListView:GetRealWidth2(), self.skinListView:GetRealHeight2(), self.define.ListDef.cell_rows, self.define.ListDef.cell_cols, false)
end

function ARMotionCaptureView:showModelSelectionPanel(skinCount)
  if self.ModelSelectionPanel:IsShown() then
    self.ModelSelectionPanel:Hide()
  else
    if skinCount and skinCount <= 0 then
      self.ModelSelectionPanelEmpty:Show()
    else
      self.ModelSelectionPanelEmpty:Hide()
    end
    self.ModelSelectionPanel:Show()
  end
end

function ARMotionCaptureView:UpdateCellTitle(cell, titleInfo)
  local title = self:GetChild("Title", cell)
  title:SetText(GetS(titleInfo))
  title:Show()
end

function ARMotionCaptureView:UpdateCellContent(cell, skinInfo)
  for i = 1, 4 do
    local btn = self:GetChild(string.format("Cell%d", i), cell)
    btn:SetAnchorOffset(225 * (i - 1) + 45, 0)
    if skinInfo[i] then
      self:GetChild("Bg", btn):Show()
      local img = self:GetChild("Normal", btn)
      img:SetTexture(skinInfo[i].img or "", true)
      img:Show()
      btn:SetClientID(skinInfo[i].skinId)
      btn:Show()
      table.insert(self.skinBtnList, btn)
    end
  end
end

function ARMotionCaptureView:HideAllCellSelected()
  for i = 1, #self.skinBtnList do
    self:GetChild("Selected", self.skinBtnList[i]):Hide()
  end
end

function ARMotionCaptureView:onUpdateModelSelection(this, skinId)
  local selected = self:GetChild("Selected", this)
  if selected and selected:IsShown() then
    self:setActingAvatarModel(ARMotionCaptureSeatID)
    selected:Hide()
  else
    self:setActingSkinModel(skinId)
    for i = 1, #self.skinBtnList do
      local temp = self:GetChild("Selected", self.skinBtnList[i])
      local tempSkinId = self.skinBtnList[i]:GetClientID()
      if temp:IsShown() then
        temp:Hide()
      elseif tempSkinId == skinId then
        temp:Show()
      end
    end
  end
end

function ARMotionCaptureChangePanelListView_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("ARMotionCapture"):tableCellAtIndex(tableView, idx)
end

function ARMotionCaptureChangePanelListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ARMotionCapture"):numberOfCellsInTableView(tableView)
end

function ARMotionCaptureChangePanelListView_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("ARMotionCapture"):tableCellSizeForIndex(tableView, idx)
end

function ARMotionCaptureChangePanelListView_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ARMotionCapture"):tableCellWillRecycle(tableView, cell)
end

function ARMotionCaptureView:getMotionName()
  return self.ebMotionName:GetText() or ""
end

function ARMotionCaptureView:isUIVisible()
  return self.frameBottom:IsShown()
end

function ARMotionCaptureView:onAnimTypeBtnClick(btn, lastAnimTypeIndex)
  local animTypeIndex = btn:GetClientID()
  if lastAnimTypeIndex == animTypeIndex then
    return
  end
  local fScale = UIFrameMgr:GetScreenScale()
  local iScreenWidth = GetScreenWidth() / fScale
  local iScreenHeight = GetScreenHeight() / fScale
  local count = self.define.MAX_ANIM_TYPE_DISPLAY_COUNT
  local iBtnWidth = btn:GetRealWidth2()
  local iMarginX = math.ceil((iScreenWidth - count * iBtnWidth) / (count - 1))
  local iCurOffsetX = (animTypeIndex - 1) * (iMarginX + iBtnWidth)
  self.sliderAnimTypes:setCurOffsetX(-iCurOffsetX)
  local fs = self:GetChild("Name", btn)
  fs:SetTextColor(16, 199, 255)
  if 1 <= lastAnimTypeIndex and lastAnimTypeIndex <= #self.define.animTypes then
    fs = self:GetChild("TypeBtn" .. lastAnimTypeIndex .. "Name", self.sliderAnimTypes)
    fs:SetTextColor(255, 255, 255)
  end
  self:setAnimTypeIndex(animTypeIndex)
end

function ARMotionCaptureView:UpdateCommonTips(szTips)
  self.commonTips:SetText(szTips)
end

function ARMotionCaptureView:SetCommonTipsVisible(isShow)
  if isShow then
    self.commonTips:Show()
    self.commonTipsBkg:Show()
  else
    self.commonTips:Hide()
    self.commonTipsBkg:Hide()
  end
end

function ARMotionCaptureView:IsBottomTipsVisible()
  return self.fsBottomTips:IsShown()
end

function ARMotionCaptureView:setAnimTypeIndex(index)
  print(gDebugTraceback())
  print("setAnimTypeIndex(): index = ", index)
  local animTypeName = GetS(self.define.animTypes[index].nameID)
  local tips = GetS(self:getBottomTipsId(), animTypeName)
  self.fsBottomTips:SetText(tips)
  self:onBottomTipsAlphaChange(1)
  self:setBottomTipsVisibility(true)
end

function ARMotionCaptureView:setBottomTipsVisibility(visible)
  if visible then
    self.fsBottomTips:Show()
    self.texBottomTipsBg:Show()
  else
    self.fsBottomTips:Hide()
    self.texBottomTipsBg:Hide()
  end
end

function ARMotionCaptureView:onBottomTipsAlphaChange(alpha)
  self.fsBottomTips:SetBlendAlpha(alpha)
  self.texBottomTipsBg:SetBlendAlpha(alpha)
end

function ARMotionCaptureView:close()
  self:detachUIModelView(self.mvRecord)
  self:detachUIModelView(self.mvPreview)
  self:SetCommonTipsVisible(false)
  self:setBottomTipsVisibility(false)
  self:HideAllCellSelected()
  if ARInterface:isSupportable() then
    ARInterface:removeRenderer()
  end
  ARInterface:disableOrientationListener()
  ARInterface:setShowSpecialBg(false)
end

function ARMotionCaptureView:FunMenuSwitchBtnClick()
  if self.FunMenuFrame:IsShown() then
    self.FunMenuFrame:Hide()
  else
    self.FunMenuFrame:Show()
  end
end

function ARMotionCaptureView:worldBodyAR()
  local apiId = GetClientInfo():GetAppId()
  if ARInterface:isSupportable() then
    ARInterface:setShowSpecialBg(false)
    ARInterface:addWorldBodyARRenderer()
    AbsAREngine:setARMode(true)
    self.texBg:Show()
  else
    self.texBg:Show()
    if GetClientInfo():isPC() then
      self:onResetScreenSize()
    end
  end
  if not GetClientInfo():isPC() then
    ARInterface:setPortrait()
    ARInterface:setShowDebugDrawing(false)
  end
end

function ARMotionCaptureView:onResetScreenSize(iScreenWidth, iScreenHeight)
  local fScale = UIFrameMgr:GetScreenScale()
  iScreenWidth = iScreenWidth or GetScreenWidth()
  iScreenHeight = iScreenHeight or GetScreenHeight()
  iScreenWidth = iScreenWidth / fScale
  iScreenHeight = iScreenHeight / fScale
  self.m_iOptionButtonsMinMargin = 0
  local iTopMenuBgWidth = iScreenWidth
  local iTopMenuBgHeight = iScreenHeight * 0.1
  local iBottomWidth = iScreenWidth
  local iBottomHeight = iScreenHeight * 0.2
  self.btnModelRotate:SetSize(self.mvRecord:GetRealWidth(), self.mvRecord:GetRealHeight())
  self.btnModelReplace:SetSize(138, 138)
  self.btnModelDrag:SetSize(138, 138)
  self.sliderAnimTypes:SetPoint("top", self.frameBottom:GetName(), "top", 0, 15)
  self.mvRecord:SetPoint("bottomleft", self.frameBottom:GetName(), "topleft", 0, 0)
  self.RecordBtn:SetPoint("center", self.frameBottom:GetName(), "center", 0, 50)
  self:setOptionButtonsPosition()
  local btn
  local iBtnWidth = 144 / fScale
  local iBtnHeight = iBottomHeight * 0.2
  for i = 1, #self.define.animTypes do
    btn = self:GetChild("TypeBtn" .. i, self.sliderAnimTypes)
    local fs = self:GetChild("Name", btn)
    btn:SetSize(iBtnWidth, iBtnHeight)
  end
  self.sliderAnimTypes:SetSize(iBottomWidth, iBtnHeight + 20)
  local count = self.define.MAX_ANIM_TYPE_DISPLAY_COUNT
  local iMarginX = (iScreenWidth - count * iBtnWidth) / (count - 1)
  self.m_clsAnimTypeBtnsLayoutManager:setOffsetX((iMarginX + iBtnWidth) * 2):setMarginX(iMarginX):layoutAll()
  self.RecordBtnGuideGesture:SetSize(145 / fScale, 135 / fScale)
  self.SaveBtnGuideGesture:SetSize(145 / fScale, 135 / fScale)
  self.frameGuidanceTips:SetSize(512 / fScale, 242 / fScale)
end

function ARMotionCaptureView:adjustGradientBottom()
  local iScreenHeight = GetScreenHeight()
  local iBottomTop = self.frameBottom:GetTop()
  local fMaxGradientBottom = iBottomTop / iScreenHeight
  ARInterface:setMaxGradientBottom(fMaxGradientBottom)
end

function ARMotionCaptureView:initModelRotation()
  self.m_iFirstTapTime = 0
  self.m_clsModelRotator = ModelRotatorFactory:new():setModelView(self.mvRecord):setRotateButton(self.btnModelRotate)
end

function ARMotionCaptureView:initModelDrag()
  self.m_iOptionButtonsMinMargin = 0
  self.m_clsModelDragger = ModelDraggerFactory:new():setModelView(self.mvRecord):setDragButton(self.btnModelDrag)
end

function ARMotionCaptureView:initAnimTypes()
  local count = self.define.MAX_ANIM_TYPE_DISPLAY_COUNT
  local animTypes = self.define.animTypes
  local fsTypeBtnName
  for i = 1, #animTypes do
    fsTypeBtnName = self:GetChild("TypeBtn" .. i .. "Name", self.sliderAnimTypes)
    local name = GetS(animTypes[i].nameID)
    fsTypeBtnName:SetText(name)
    if i == self.define.animTypeDefault then
      fsTypeBtnName:SetTextColor(16, 199, 255)
    end
  end
  local btn = self:GetChild("TypeBtn1", self.sliderAnimTypes)
  local fScale = UIFrameMgr:GetScreenScale()
  local iScreenWidth = GetScreenWidth() / fScale
  local iBtnWidth = btn:GetRealWidth2()
  local iMarginX = math.ceil((iScreenWidth - count * iBtnWidth) / (count - 1))
  self.m_clsAnimTypeBtnsLayoutManager = LayoutManagerFactory:newLinearLayoutManager():setPoint("left"):setRelativePoint("left"):setRelativeTo(self.sliderAnimTypes:GetName() .. "Plane"):addRegularUICount(self.sliderAnimTypes:GetName() .. "TypeBtn", #animTypes):setOffsetX((iMarginX + iBtnWidth) * 2):setMarginX(iMarginX):setMaxColumn(99):setHorizontal():layoutAll()
end

function ARMotionCaptureView:initSDKParams()
  local apiId = GetClientInfo():GetAppId()
  local AbsAREngine = _G.AbsAREngine
  if apiId == 1 or apiId == 7 then
    AbsAREngine:setUseWorldCenter(true)
    AbsAREngine:setUseSDKPointsFitting(true)
    AbsAREngine:setSDKPointsFittingCount(20)
    AbsAREngine:setSDKPointsFittingMaxRMSE(0.25)
  elseif apiId == 45 or apiId == 345 or apiId == 346 then
    AbsAREngine:setUseWorldCenter(false)
    AbsAREngine:setUseSDKPointsFitting(true)
    AbsAREngine:setSDKPointsFittingCount(40)
    AbsAREngine:setSDKPointsFittingMaxRMSE(0.25)
  end
end

function ARMotionCaptureView:onModelRotateBtnMouseDown(iKey, szFlag, iPressedDownX, iPressedDownY)
  self.m_iFirstTapTime = os.time()
  self.m_clsModelRotator:onRotateBtnMouseDown(iKey, szFlag, iPressedDownX, iPressedDownY)
end

function ARMotionCaptureView:onModelRotateBtnMouseUp(iKey, szFlag)
  self.m_clsModelRotator:onRotateBtnMouseUp(iKey, szFlag)
  if self.RecordBtn:IsShown() and os.time() - self.m_iFirstTapTime <= 0 then
    self:autoAdjustActorBodyOptionButtons()
  end
end

function ARMotionCaptureView:onModelRotateBtnMouseMove(iPressedDownX, iPressedDownY, iMouseX, iMouseY)
  if self.m_clsModelDragger:isDragging() then
    return
  end
  self.m_clsModelRotator:onRotateBtnMouseMove(iPressedDownX, iPressedDownY, iMouseX, iMouseY)
  if not self.m_clsModelRotator.m_bIsModelViewFirstClicked then
    self.btnModelDrag:Hide()
    self.btnModelReplace:Hide()
  end
end

function ARMotionCaptureView:onModelDragBtnMouseDown(iKey, szFlag, iPressedDownX, iPressedDownY)
  self.m_clsModelDragger:onDragBtnMouseDown(iKey, szFlag, iPressedDownX, iPressedDownY)
end

function ARMotionCaptureView:onModelDragBtnMouseUp(iKey, szFlag)
  self.m_clsModelDragger:onDragBtnMouseUp(iKey, szFlag)
end

function ARMotionCaptureView:onModelDragBtnHide()
  self.m_clsModelDragger:onDragBtnHide(iKey, szFlag)
end

function ARMotionCaptureView:onModelDragBtnMouseMove(iPressedDownX, iPressedDownY, iMouseX, iMouseY)
  self.m_clsModelDragger:onDragBtnMouseMove(iPressedDownX, iPressedDownY, iMouseX, iMouseY)
  if self:checkCloseToScreenEdge() then
    self:setOptionButtonsPosition()
  end
end

function ARMotionCaptureView:autoAdjustActorBodyOptionButtons()
  local btnDrag = self.btnModelDrag
  local btnReplace = self.btnModelReplace
  if not btnDrag then
    return
  end
  if not btnReplace then
    return
  end
  if btnDrag:IsShown() then
    btnDrag:Hide()
    btnReplace:Hide()
  else
    btnDrag:Show()
    btnReplace:Show()
    self:setOptionButtonsPosition()
  end
end

function ARMotionCaptureView:checkCloseToScreenEdge()
  local print = Android:Localize(Android.SITUATION.AR_MOTION_CAPTURE)
  local btnDrag = self.btnModelDrag
  local btnReplace = self.btnModelReplace
  if not btnDrag then
    return false
  end
  if not btnReplace then
    return false
  end
  if not btnDrag:IsShown() then
    return false
  end
  local fScale = UIFrameMgr:GetScreenScale()
  local iScreenWidth = GetScreenWidth()
  local iScreenHeight = GetScreenHeight()
  local iLeft = btnDrag:GetLeft()
  local iRight = btnDrag:GetRight()
  local iTop = btnReplace:GetTop()
  local iBottom = btnDrag:GetBottom()
  local minMargin = self.m_iOptionButtonsMinMargin
  local isCloseTo = false
  print("checkCloseToScreenEdge(): btn = ", iLeft, iTop, iRight, iBottom, "| screen = ", iScreenWidth, iScreenHeight, fScale)
  if minMargin > iScreenWidth - iRight then
    isCloseTo = true
  elseif iLeft < minMargin then
    isCloseTo = true
  end
  if iTop < minMargin then
    isCloseTo = true
  elseif minMargin > iScreenHeight - iBottom then
    isCloseTo = true
  end
  return isCloseTo
end

function ARMotionCaptureView:setOptionButtonsPosition()
  local btnDrag = self.btnModelDrag
  local btnReplace = self.btnModelReplace
  if not btnDrag then
    return
  end
  if not btnReplace then
    return
  end
  local szModelViewName = self.m_clsModelRotator.mv:GetName()
  if not btnDrag:IsShown() then
    return
  end
  local fScale = UIFrameMgr:GetScreenScale()
  local iScreenWidth = GetScreenWidth()
  local iScreenHeight = GetScreenHeight()
  local iLeft = btnDrag:GetLeft()
  local iRight = btnDrag:GetRight()
  local iTop = btnReplace:GetTop()
  local iBottom = btnDrag:GetBottom()
  local szPoint = btnDrag:GetPoint()
  local szRelativePoint = btnDrag:GetRelativePoint()
  local minMargin = self.m_iOptionButtonsMinMargin
  if minMargin > iScreenWidth - iRight then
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
  elseif iLeft < minMargin then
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
  if iTop < minMargin then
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
  elseif minMargin > iScreenHeight - iBottom then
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

function ARMotionCaptureView:setActingAvatarModel(seatid)
  local udActorBody = AbsAREngine:getActingAvatarActorBody(self.define.AVATAR_BODY_PATH, self.define.AVATAR_ID)
  if 0 ~= seatid then
    local seatInfo = deep_copy_table(GetInst("ShopDataManager"):GetSkinSeatInfo(ARMotionCaptureSeatID).def)
    SeatInfoSetAvatarBody(udActorBody, seatInfo)
  end
  local modelView = self:getModelView()
  self:attachUIModelView(modelView, udActorBody)
end

function ARMotionCaptureView:setActingSkinModel(nModelID)
  local udActorBody = AbsAREngine:getSkinActorBody(nModelID)
  local modelView = self:getModelView()
  self:attachUIModelView(modelView, udActorBody)
end

function ARMotionCaptureView:setActingFullyCustomModel()
  local szFullyCustomModelAnimPath = self.define.FCM_MODEL_ANIM_BASE_PATH .. self.define.FCM_MODEL_ANIM_FILENAME .. ".fcm"
  local udActorBody = AbsAREngine:getActingFullyCustomModelActorBody(szFullyCustomModelAnimPath, self.define.FCM_MODEL_ANIM_FILENAME, self.define.FCM_MODEL_FILE_UIN)
  local modelView = self:getModelView()
  self:attachUIModelView(modelView, udActorBody)
end

function ARMotionCaptureView:getActorBody()
  local uiModelView = self:getModelView()
  if not uiModelView then
    return nil
  end
  local body = uiModelView:getActorBody()
  body = tolua.cast(body, "ActorBody")
  return body
end

function ARMotionCaptureView:attachUIModelView(uiModelView, udActorBody)
  if not uiModelView then
    return
  end
  if not udActorBody then
    return
  end
  local udOldActorBody = uiModelView:getActorBody()
  udOldActorBody = tolua.cast(udOldActorBody, "ActorBody")
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody)
    else
      udOldActorBody:detachUIModelView(uiModelView)
    end
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udActorBody)
  else
    udActorBody:attachUIModelView(uiModelView)
  end
end

function ARMotionCaptureView:detachUIModelView(uiModelView)
  if not uiModelView then
    return
  end
  local udActorBody = uiModelView:getActorBody()
  udActorBody = tolua.cast(udActorBody, "ActorBody")
  if not udActorBody then
    return
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:detachActorBody(udActorBody)
  else
    udActorBody:detachUIModelView(uiModelView)
  end
end

function ARMotionCaptureView:onBodyCapture()
end

function ARMotionCaptureView:onBodyLost()
end

function ARMotionCaptureView:onRecordFinish()
end

function ARMotionCaptureView:onPreviewFinish()
end

function ARMotionCaptureView:startRecording()
end

function ARMotionCaptureView:startPlayingPreviewData()
end

function ARMotionCaptureView:switchUIVisibility(visible)
  if visible == nil then
    visible = not self:isUIVisible()
  end
  if visible then
    self.frameBottom:Show()
    self.btnFunMenuSwitch:Show()
  else
    self.frameBottom:Hide()
    self.btnFunMenuSwitch:Hide()
    self.FunMenuFrame:Hide()
  end
end

function ARMotionCaptureView:Refresh()
end

function ARMotionCaptureView:OnValueChanged(this, totalTime)
end

function ARMotionCaptureView:UpdatePlayProgress(value)
end

function ARMotionCaptureView:UpdateDelayTimer(index)
end

function ARMotionCaptureView:UpdateRecordBtnBkg(percentage)
end

function ARMotionCaptureView:UpdateRecordBtn(state)
end

function ARMotionCaptureView:restart()
end

function ARMotionCaptureView:setDelayTimerVisibility(visible)
end

function ARMotionCaptureView:onGuidePage(index)
end

function ARMotionCaptureView:onGuidanceSkip()
end

function ARMotionCaptureView:getBottomTipsId()
  return 20358
end

function ARMotionCaptureView:getModelView()
  return nil
end
