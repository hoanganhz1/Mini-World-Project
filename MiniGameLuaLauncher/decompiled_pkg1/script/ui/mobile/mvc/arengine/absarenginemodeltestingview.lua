local AbsAREngineModelTestingView = {
  Orientation = {LANDSCAPE = 0, PORTRAIT = 1},
  m_iCurrentOrientation = 0
}
_G.AbsAREngineModelTestingView = AbsAREngineModelTestingView
ClassesCache:insertSuperClass(AbsAREngineModelTestingView, AbsAREngineView)

function AbsAREngineModelTestingView:clearCheckState()
  if not self.m_clsLayoutManager then
    return
  end
  local aUIObjects = self.m_clsLayoutManager.m_aUIObjects
  local checked = false
  local length = #aUIObjects
  if length <= 0 then
    return
  end
  for i = 1, length do
    if aUIObjects[i].SetChecked and aUIObjects[i]:GetClientID() ~= 0 then
      aUIObjects[i]:SetChecked(checked)
    end
  end
end

function AbsAREngineModelTestingView:clearCheckStateBut(clientID)
  if not self.m_clsLayoutManager then
    return
  end
  local aUIObjects = self.m_clsLayoutManager.m_aUIObjects
  local checked = false
  local length = #aUIObjects
  if length <= 0 then
    return
  end
  for i = 1, length do
    if aUIObjects[i].SetChecked and clientID and aUIObjects[i]:GetClientID() ~= 0 and aUIObjects[i]:GetClientID() ~= clientID then
      aUIObjects[i]:SetChecked(checked)
    end
  end
end

function AbsAREngineModelTestingView:switch()
  if self:isShown() then
    self:hide()
    self.AREngineView.m_clsModelTestingButtonsLayoutManager:layoutAll()
  else
    self:show()
  end
end

function AbsAREngineModelTestingView:superShow()
  self:getRootFrame():Show()
  self.AREngineView:onHideOtherFragment(self)
  if self.firstTimeToShow then
    self:firstTimeToShow()
    self.firstTimeToShow = nil
  end
  self:layout()
end

function AbsAREngineModelTestingView:show()
  self:superShow()
end

function AbsAREngineModelTestingView:hideSwitchButton()
  if not self.m_btnSwitch and self.m_szSwitchBtnName then
    self.m_btnSwitch = getglobal(self.m_szSwitchBtnName)
  end
  if self.m_btnSwitch then
    self.m_btnSwitch:DisChecked()
    self.m_btnSwitch:Hide()
  end
end
