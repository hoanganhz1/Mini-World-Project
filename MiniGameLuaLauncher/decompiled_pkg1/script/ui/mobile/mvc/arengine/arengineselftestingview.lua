local AREngineSelfTestingView = {}
_G.AREngineSelfTestingView = AREngineSelfTestingView
ClassesCache:insertSuperClass(AREngineSelfTestingView, AbsAREngineView)

function AREngineSelfTestingView:switch()
  if self:isShown() then
    self:hide()
  else
    self:show()
  end
end

function AREngineSelfTestingView:show()
  self:getRootFrame():Show()
  self:layoutParatacticButtons(self.m_clsLayoutManager)
  self.m_clsLayoutManager:layoutAll():resetOtherPlaneSize(self.m_szUIRootFrameName)
end

function AREngineSelfTestingView:hide()
  self:getRootFrame():Hide()
end

function AREngineSelfTestingView:layout()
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
    iWidth = 220
    iHeight = 130
  else
    iMaxRow = math.floor((iScreenHeight - 8) / 54)
    iWidth = 130
    iHeight = 50
  end
  self.m_clsLayoutManager:setMaxRow(iMaxRow - 1):layoutAll():resetOtherPlaneSize("ARTestFrameSelfTestingFrame"):resetUISize(iWidth, iHeight)
end

function AREngineSelfTestingView:onFocusLost(szUIName)
  if szUIName == "ARTestFrameSelfTestingFrameAddHighlightBoneEdit" then
    self:addHighlightBone()
  else
    return false
  end
  return true
end

function AREngineSelfTestingView:onClick(szUIName)
  if szUIName == "ARTestFrameSelfTestingFrameSetIsARModeTrueBtn" then
    AbsAREngine:setARMode(true)
  elseif szUIName == "ARTestFrameSelfTestingFrameSetIsARModeFalseBtn" then
    AbsAREngine:setARMode(false)
  elseif szUIName == "ARTestFrameSelfTestingFrameStartRecordingBtn" then
    self:startRecording()
  elseif szUIName == "ARTestFrameSelfTestingFrameStopRecordingBtn" then
    self:stopRecording()
  elseif szUIName == "ARTestFrameSelfTestingFrameSetLoadingModeBtn" then
    AbsAREngine:setLoadingMode()
  elseif szUIName == "ARTestFrameSelfTestingFrameLoadBtn" then
    AbsAREngine:loadRecordedKeyFrames()
  elseif szUIName == "ARTestFrameSelfTestingFramePlayLoadingActorBodiesBtn" then
    AbsAREngine:playLoadingActorBodies()
  elseif szUIName == "ARTestFrameSelfTestingFrameSetUpperBodyARBtn" then
    AbsAREngine:setUpperBodyAR()
  elseif szUIName == "ARTestFrameSelfTestingFrameSetBodyARBtn" then
    AbsAREngine:setBodyAR()
  elseif szUIName == "ARTestFrameSelfTestingFrameLoadToCustomMotionBtn" then
    AbsAREngine:loadToCustomMotion("data/ar_keyframes/10/15991023571000002143.txt")
  else
    return false
  end
  return true
end

function AREngineSelfTestingView:addHighlightBone()
  local uiEdit = getglobal("ARTestFrameSelfTestingFrameAddHighlightBoneEdit")
  if not uiEdit then
    return
  end
  local szBoneName = uiEdit:GetText()
end

function AREngineSelfTestingView:startRecording()
  AbsAREngine:startRecording()
  local fs = getglobal("ARTestFrameRecordedTime")
  fs:Show()
  getglobal("ARTestFrameRecordedTimeBkg"):Show()
  fs:SetText("0")
end

function AREngineSelfTestingView:stopRecording()
  AbsAREngine:stopRecording()
  AbsAREngine:saveTheRecorded()
  getglobal("ARTestFrameRecordedTime"):Hide()
  getglobal("ARTestFrameRecordedTimeBkg"):Hide()
end

function AREngineSelfTestingView:onLoad()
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
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameSetIsARModeTrueBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameSetIsARModeFalseBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameStartRecordingBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameStopRecordingBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameSetLoadingModeBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameLoadBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFramePlayLoadingActorBodiesBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameSetUpperBodyARBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameSetBodyARBtn")
  clsLayoutManager:addIrregularUI("ARTestFrameSelfTestingFrameLoadToCustomMotionBtn")
  self:layout()
end
