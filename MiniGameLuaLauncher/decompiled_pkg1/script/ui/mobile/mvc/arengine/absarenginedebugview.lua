local AbsAREngineDebugView = {
  m_aBoneNames = {}
}
_G.AbsAREngineDebugView = AbsAREngineDebugView
ClassesCache:insertSuperClass(AbsAREngineDebugView, AbsAREngineView)

function AbsAREngineDebugView:create()
  self.super.super.create(self)
  self.m_clsBoneNameLayoutManager = nil
  self.m_clsDataNameLayoutManager = nil
  self.m_clsDataLayoutManager = nil
  self.m_bFirstTimeToShow = true
end

function AbsAREngineDebugView:onGameEvent(szGameEvent)
  local ge = GameEventQue:getCurEvent()
  if szGameEvent == "GE_SHOW_AR_SKELETON_DATA" then
    local skeletonData = ge.body.arSkeletonPointInfo
    self:displayData(skeletonData.index, skeletonData.value)
  elseif self:superOnGameEvent(szGameEvent) then
  else
    return false
  end
  return true
end

function AbsAREngineDebugView:onClick(szUIName)
  return false
end

function AbsAREngineDebugView:displayData(index, data)
end

function AbsAREngineDebugView:switch()
  if self:isShown() then
    self:hide()
  else
    self:show()
  end
end

function AbsAREngineDebugView:show()
  if self.m_bFirstTimeToShow then
    self.m_bFirstTimeToShow = false
    self:firstTimeToShow()
  end
  self:layout()
  self:getRootFrame():Show()
  AbsAREngine:setShowSDKData(true)
end

function AbsAREngineDebugView:hide()
  self:getRootFrame():Hide()
  AbsAREngine:setShowSDKData(false)
end

function AbsAREngineDebugView:layout()
  local boneCount = self:getBoneCount()
  local sdkDataTypeCount = self:getSdkDataTypeCount()
  local szUIRootFrameName = self.m_szUIRootFrameName
  local marginX, marginY
  local fScale = UIFrameMgr:GetScreenScale()
  local iScreenWidth = GetScreenWidth()
  local iScreenHeight = GetScreenHeight()
  iScreenWidth = iScreenWidth / fScale
  iScreenHeight = iScreenHeight / fScale
  local iWidth, iHeight
  local iMaxLayoutColumn = 5 < sdkDataTypeCount and 5 or sdkDataTypeCount
  local iMaxLayoutRow = 16 < boneCount and 16 or boneCount
  if self.m_iCurrentOrientation == self.Orientation.LANDSCAPE then
    iMaxLayoutRow = 16 < boneCount and 16 or boneCount
    marginX = 2
    marginY = 2
    iWidth = math.floor(iScreenWidth * 0.8 / iMaxLayoutColumn) - marginX
    iHeight = math.floor(iScreenHeight * 1 / iMaxLayoutRow) - marginY
    iFontSize = 20
  elseif self.m_iCurrentOrientation == self.Orientation.PORTRAIT then
    iMaxLayoutRow = 36 < boneCount and 36 or boneCount
    marginX = 2
    marginY = 2
    iWidth = math.floor(iScreenWidth * 0.85 / iMaxLayoutColumn) - marginX
    iHeight = math.floor(iScreenHeight * boneCount / 36 / iMaxLayoutRow) - marginY
    iFontSize = 46
  else
    return
  end
  if not self.m_clsBoneNameLayoutManager then
    self.m_clsBoneNameLayoutManager = LayoutManagerFactory:newLinearLayoutManager():setPoint("topleft"):setRelativePoint("topleft"):setRelativeTo(szUIRootFrameName .. "Plane"):addRegularUICount(szUIRootFrameName .. "BoneName", boneCount):setMarginX(marginX):setMarginY(marginY):setMaxRow(boneCount):setVertical()
  end
  self.m_clsBoneNameLayoutManager:setOffsetX(0):setOffsetY(iHeight):layoutAll()
  if not self.m_clsDataNameLayoutManager then
    self.m_clsDataNameLayoutManager = LayoutManagerFactory:newLinearLayoutManager():setPoint("topleft"):setRelativePoint("topleft"):setRelativeTo(szUIRootFrameName .. "Plane"):addRegularUICount(szUIRootFrameName .. "DataName", sdkDataTypeCount):setMarginX(marginX):setMarginY(marginY):setHorizontal()
  end
  self.m_clsDataNameLayoutManager:setOffsetX(iWidth):setOffsetY(0):layoutAll()
  if not self.m_clsDataLayoutManager then
    self.m_clsDataLayoutManager = LayoutManagerFactory:newRelativeOffsetGridLayoutManager():setPoint("topleft"):setRelativePoint("topleft"):setRelativeTo(szUIRootFrameName .. "Plane"):addRegularUICount(szUIRootFrameName .. "Data", boneCount * sdkDataTypeCount):setMarginX(marginX):setMarginY(marginY):setMaxRow(boneCount):setVertical()
  end
  self.m_clsDataLayoutManager:setOffsetX(iWidth):setOffsetY(iHeight):layoutAll():resetPlaneWithMinimalSize((sdkDataTypeCount + 1) * iWidth + sdkDataTypeCount * marginX, (boneCount + 1) * iHeight + boneCount * marginY)
  self.m_clsBoneNameLayoutManager:resetUISize(iWidth, iHeight):resetUIFontSize(iFontSize)
  self.m_clsDataNameLayoutManager:resetUISize(iWidth, iHeight):resetUIFontSize(iFontSize)
  self.m_clsDataLayoutManager:resetUISize(iWidth, iHeight):resetUIFontSize(iFontSize)
  local btnSwitchDataType = self:getSwitchDataTypeButton()
  btnSwitchDataType:SetSize(iWidth, iHeight)
end

function AbsAREngineDebugView:getSwitchDataTypeButton()
  return nil
end

function AbsAREngineDebugView:getBoneCount()
  return #self.m_aBoneNames
end

function AbsAREngineDebugView:getSdkDataTypeCount()
  return 0
end

function AbsAREngineDebugView:firstTimeToShow()
  local boneNames = self.m_aBoneNames
  local boneCount = #boneNames
  local sdkDataTypeCount = self:getSdkDataTypeCount()
  local szUIRootFrameName = self.m_szUIRootFrameName
  for i = 1, boneCount do
    getglobal(szUIRootFrameName .. "BoneName" .. i):SetText(boneNames[i])
  end
  self:layout()
end

function AbsAREngineDebugView:initDebugData()
end
