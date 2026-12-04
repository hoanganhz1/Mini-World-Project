local AREngineSDKTestingView = {
  DEMO_FILE_BASE_PATH = "res/ui/mobile/ar_engine_test_points/"
}
_G.AREngineSDKTestingView = AREngineSDKTestingView
ClassesCache:insertSuperClass(AREngineSDKTestingView, AbsAREngineView)

function AREngineSDKTestingView:switch()
  if self:isShown() then
    self:hide()
  else
    self:show()
  end
end

function AREngineSDKTestingView:show()
  self:getRootFrame():Show()
  self:layout()
  getglobal("ARTestFrameSDKTestingFrameDemoFilenameEdit"):SetText(self.AREngineView.AREngineDebugView.DEMO_FILENAME)
  self:showDebugDatum("ARTestFrameSDKTestingFrameSDKPointsFittingCountEdit", "getSDKPointsFittingCount", 20)
  self:showDebugDatum("ARTestFrameSDKTestingFrameSDKPointsFittingMaxRMSEEdit", "getSDKPointsFittingMaxRMSE", 0.18)
  self:showDebugDatum("ARTestFrameCurLoopPlayingRowEdit", "getCurLoopPlayingRow", 0)
end

function AREngineSDKTestingView:hide()
  self:getRootFrame():Hide()
end

function AREngineSDKTestingView:layout()
  if not self.m_clsLayoutManager then
    return
  end
  local fScale = UIFrameMgr:GetScreenScale()
  local iScreenHeight = GetScreenHeight()
  iScreenHeight = iScreenHeight / fScale
  local iMaxRow = math.floor((iScreenHeight - 8) / 54)
  local iWidth, iHeight
  if self.m_iCurrentOrientation == self.Orientation.LANDSCAPE then
    iMaxRow = math.floor((iScreenHeight - 8) / 54)
    iWidth = 130
    iHeight = 50
  elseif self.m_iCurrentOrientation == self.Orientation.PORTRAIT then
    iMaxRow = math.floor((iScreenHeight - 8) / 80)
    iWidth = 160
    iHeight = 80
  else
    iMaxRow = math.floor((iScreenHeight - 8) / 54)
    iWidth = 130
    iHeight = 50
  end
  self.m_clsLayoutManager:setMaxRow(iMaxRow - 1):resetUISize(iWidth, iHeight):layoutAll():resetOtherPlaneSize(self.m_szUIRootFrameName)
end

function AREngineSDKTestingView:onFocusLost(szUIName)
  if szUIName == "ARTestFrameSDKTestingFrameDemoFilenameEdit" then
    self:saveDemoFilename()
  elseif szUIName == "ARTestFrameSDKTestingFrameSDKPointsFittingCountEdit" then
    self:setDebugDatum(szUIName, "getSDKPointsFittingCount", "setSDKPointsFittingCount", nil, 40)
  elseif szUIName == "ARTestFrameSDKTestingFrameSDKPointsFittingMaxRMSEEdit" then
    self:setDebugDatum(szUIName, "getSDKPointsFittingMaxRMSE", "setSDKPointsFittingMaxRMSE", nil, 0.25)
  else
    return false
  end
  return true
end

function AREngineSDKTestingView:onClick(szUIName)
  if szUIName == "ARTestFrameSDKTestingFrameAddBodyAR3DRendererBtn" then
    ARInterface:addBodyAR3DRenderer()
  elseif szUIName == "ARTestFrameSDKTestingFrameAddWorldARRendererBtn" then
    ARInterface:addWorldARRenderer()
  elseif szUIName == "ARTestFrameSDKTestingFrameAddWorldBodyARRendererBtn" then
    ARInterface:addWorldBodyARRenderer()
  elseif szUIName == "ARTestFrameSDKTestingFrameAddBodyAR3DRendererToLastBtn" then
    ARInterface:addBodyAR3DRendererToLast()
  elseif szUIName == "ARTestFrameLoopPlayingBtn" then
    self:loopPlaying()
  elseif szUIName == "ARTestFrameSDKTestingFrameResetLoopingBtn" then
    self:resetLooping()
  elseif szUIName == "ARTestFrameReadDemoPointsBtn" then
    self:readDemoPoints()
  elseif szUIName == "ARTestFrameSDKTestingFrameRemoveRendererBtn" then
    ARInterface:removeRenderer()
  elseif szUIName == "ARTestFrameSDKTestingFrameCoordinateAxesBtn" then
    self:coordinateAxes()
  elseif szUIName == "ARTestFrameSDKTestingFrameFrontCameraBtn" then
    ARInterface:setFrontCamera()
  elseif szUIName == "ARTestFrameSDKTestingFrameRearCameraBtn" then
    ARInterface:setRearCamera()
  elseif szUIName == "ARTestFrameSDKTestingFrameRead2DBtn" then
    ARInterface:set2D()
  elseif szUIName == "ARTestFrameSDKTestingFrameRead3DBtn" then
    ARInterface:set3D()
  elseif szUIName == "ARTestFrameSDKTestingFrameClearHipBoneBtn" then
    AbsAREngine:clearHipBone()
  elseif szUIName == "ARTestFrameSDKTestingFrameIncreaseSDKPointsFittingCountBtn" then
    self:increaseDebugDatum("ARTestFrameSDKTestingFrameSDKPointsFittingCountEdit", "getSDKPointsFittingCount", "setSDKPointsFittingCount", 1, 60)
  elseif szUIName == "ARTestFrameSDKTestingFrameDecreaseSDKPointsFittingCountBtn" then
    self:decreaseDebugDatum("ARTestFrameSDKTestingFrameSDKPointsFittingCountEdit", "getSDKPointsFittingCount", "setSDKPointsFittingCount", 1, 5)
  elseif szUIName == "ARTestFrameSDKTestingFrameIncreaseSDKPointsFittingMaxRMSEBtn" then
    self:increaseDebugDatum("ARTestFrameSDKTestingFrameSDKPointsFittingMaxRMSEEdit", "getSDKPointsFittingMaxRMSE", "setSDKPointsFittingMaxRMSE", 0.01, 400)
  elseif szUIName == "ARTestFrameSDKTestingFrameDecreaseSDKPointsFittingMaxRMSEBtn" then
    self:decreaseDebugDatum("ARTestFrameSDKTestingFrameSDKPointsFittingMaxRMSEEdit", "getSDKPointsFittingMaxRMSE", "setSDKPointsFittingMaxRMSE", 0.01, 0)
  elseif szUIName == "ARTestFrameSDKTestingFrameShowDebugDrawingBtn" then
    ARInterface:switchShowDebugDrawing()
  elseif szUIName == "ARTestFrameSDKTestingFrameSwitchCenterBtn" then
    AbsAREngine:switchUseWorldCenter()
  elseif szUIName == "ARTestFrameSDKTestingFrameClearWorldHipPositionBtn" then
    AbsAREngine:clearWorldHipPosition()
  elseif szUIName == "ARTestFrameSDKTestingFrameSwitchFittingSDKPointsBtn" then
    AbsAREngine:switchFittingSDKPoints()
  elseif szUIName == "ARTestFrameSDKTestingFrameSwitchSpecialBgBtn" then
    ARInterface:switchShowSpecialBg()
  elseif szUIName == "ARTestFrameSDKTestingFrameSaveSDKDataBtn" then
  else
    return false
  end
  return true
end

function AREngineSDKTestingView:setAllConfidence()
  local bAllConfidence = AbsAREngine:areAllConfidence()
  if not bAllConfidence then
    AbsAREngine:setAllConfidence(true)
  end
end

function AREngineSDKTestingView:setEachConfidence()
  local bAllConfidence = AbsAREngine:areAllConfidence()
  if bAllConfidence then
    AbsAREngine:setAllConfidence(false)
  end
end

function AREngineSDKTestingView:readDemoPoints()
  AbsAREngine:loopReadingDemoPoints()
end

function AREngineSDKTestingView:saveDemoFilename()
  local uiEdit = getglobal("ARTestFrameSDKTestingFrameDemoFilenameEdit")
  if not uiEdit then
    return
  end
  self.AREngineView.AREngineDebugView.DEMO_FILENAME = uiEdit:GetText()
end

function AREngineSDKTestingView:loopPlaying()
  AbsAREngine:switchPlayingDemo(self.DEMO_FILE_BASE_PATH .. self.AREngineView.AREngineDebugView.DEMO_FILENAME .. ".txt")
end

function AREngineSDKTestingView:resetLooping()
  ShowGameTips("\195\164\194\187\197\189\195\165\194\164\194\180\195\166\226\128\153\194\173\195\166\226\128\157\194\190")
  AbsAREngine:resetPlayDemo()
end

function AREngineSDKTestingView:coordinateAxes()
  local uiXAxis = getglobal("ARTestFrameXAxis")
  local uiYAxis = getglobal("ARTestFrameYAxis")
  if not uiYAxis or not uiYAxis then
    return
  end
  if uiXAxis:IsShown() or uiYAxis:IsShown() then
    uiXAxis:Hide()
    uiYAxis:Hide()
  else
    uiXAxis:Show()
    uiYAxis:Show()
  end
end

function AREngineSDKTestingView:onLoad()
  local clsLayoutManager = LayoutManagerFactory:newRelativeOffsetGridLayoutManager()
  self.m_clsLayoutManager = clsLayoutManager
  clsLayoutManager:setOffsetX(0)
  clsLayoutManager:setOffsetY(0)
  clsLayoutManager:setMarginX(-4)
  clsLayoutManager:setMarginY(4)
  clsLayoutManager:setFromRightToLeft()
  clsLayoutManager:setVertical()
  clsLayoutManager:setPoint("topright")
  clsLayoutManager:setRelativeTo("ARTestFrameCloseBtn")
  clsLayoutManager:setRelativePoint("bottomright")
  clsLayoutManager:addIrregularUI("ARTestFrameDebugBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameModelTestingBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameReadDemoPointsBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameLoopPlayingBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameReadHipBoneBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameCurLoopPlayingRowEdit")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameClearHipBoneBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameAddBodyAR3DRendererBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameAddWorldARRendererBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameAddWorldBodyARRendererBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameAddBodyAR3DRendererToLastBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameRemoveRendererBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameDemoFilenameEdit")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameResetLoopingBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameReadDemoPoints2Btn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameFrontCameraBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameRearCameraBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameRead2DBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameRead3DBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameCoordinateAxesBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameShowDebugDrawingBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameSwitchCenterBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameSwitchFittingSDKPointsBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameSDKPointsFittingCountEdit")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameIncreaseSDKPointsFittingCountBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameDecreaseSDKPointsFittingCountBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameSDKPointsFittingMaxRMSEEdit")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameIncreaseSDKPointsFittingMaxRMSEBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameDecreaseSDKPointsFittingMaxRMSEBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameSwitchSpecialBgBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSDKTestingFrameSaveSDKDataBtn")
end
