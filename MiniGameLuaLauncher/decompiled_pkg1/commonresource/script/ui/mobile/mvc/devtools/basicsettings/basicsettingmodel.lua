local BasicSettingModel = Class("BasicSettingModel", ClassList.UIBaseModel)

function BasicSettingModel:Create(param)
  return ClassList.BasicSettingModel.new(param)
end

function BasicSettingModel:Init()
  self.define.lastSelectTab = {tabIndex = 1, childIndex = 1}
  self.define.lastWorldId = CurWorld:getOWID()
  self.data.tabIndex = -1
  self.data.tabChildIndex = -1
  self:Reset()
  self.openPage = nil
end

function BasicSettingModel:Reset()
  self.data.tabIndex = -1
  self.data.tabChildIndex = -1
  self.data.tabOpenStates = {}
  for i = 1, #self.define.tabs do
    if i == 1 then
      self.data.tabOpenStates[i] = true
    else
      self.data.tabOpenStates[i] = false
    end
  end
end

function BasicSettingModel:GetTabIndex()
  return self.data.tabIndex, self.data.tabChildIndex
end

function BasicSettingModel:SetTabIndex(tabIndex, tabChildIndex)
  if tabIndex then
    self.data.tabIndex = tabIndex
  end
  if tabChildIndex then
    self.data.tabChildIndex = tabChildIndex
  end
end

function BasicSettingModel:GetTabOpenStates()
  return self.data.tabOpenStates
end

function BasicSettingModel:GetTabOpenState(tabIndex)
  return self.data.tabOpenStates[tabIndex]
end

function BasicSettingModel:SetTabOpenState(tabIndex, state)
  self.data.tabOpenStates[tabIndex] = state
end

function BasicSettingModel:GetLastSelectTab()
  return self.define.lastSelectTab
end

function BasicSettingModel:SetLastSelectTab(tabId, childId)
  self.define.lastSelectTab.tabIndex = tabId or 1
  self.define.lastSelectTab.childIndex = childId or 1
end

function BasicSettingModel:GetWorldId()
  return self.define.lastWorldId
end

function BasicSettingModel:ResetWorldId()
  self.define.lastWorldId = CurWorld:getOWID()
end
