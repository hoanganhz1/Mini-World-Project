local BasicSettingView = Class("BasicSettingView", ClassList.UIBaseView)

function BasicSettingView:Create(param)
  return ClassList.BasicSettingView.new(param)
end

function BasicSettingView:Init()
  self.tabsSliding = self:GetChild("TabsSliding", self.root)
  self.tabsSlidingPlane = self:GetChild("TabsSlidingPlane", self.root)
  self.contentsSliding = self:GetChild("ContentsSliding", self.root)
  self.contentsSlidingPlane = self:GetChild("ContentsSlidingPlane", self.root)
  self.contentHeights = {}
  self.sliderHeight = self.tabsSliding:GetRealHeight()
end

function BasicSettingView:UpdateTabs(openStates, tabIndex, tabChildIndex)
  local function createTab(index)
    local typeName = "Button"
    
    local itemName = self.tabsSliding:GetName() .. "Tab" .. index
    local templateName = "BasicSettingTabTemplate"
    local tableViewName = self.tabsSliding:GetName()
    local item = self:GetChild("Tab" .. index, self.tabsSliding)
    item = item or UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
    return item
  end
  
  local function createChildTab(index, childIndex)
    local typeName = "Button"
    local itemName = self.tabsSliding:GetName() .. "Tab" .. index .. "Child" .. childIndex
    local templateName = "BasicSettingChildTabTemplate"
    local tableViewName = self.tabsSliding:GetName()
    local item = self:GetChild("Tab" .. index .. "Child" .. childIndex, self.tabsSliding)
    item = item or UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
    return item
  end
  
  local x = 171
  local y = 0
  local offsetX = 2
  local offsetY = 3
  local tabHeight = 62
  local childTabHeight = 59
  local openAngle = 90
  local closeAngle = 0
  local baseIndex = 100
  for i = 1, #self.define.tabs do
    local aTab = self.define.tabs[i]
    local aTabUI = createTab(i)
    self:GetChild("Name", aTabUI):SetText(aTab.name)
    aTabUI:SetPoint("top", self.tabsSlidingPlane:GetName(), "top", offsetX, y)
    aTabUI:SetClientID(i)
    y = y + tabHeight
    if i == tabIndex then
      self:GetChild("Dir", aTabUI):SetAngle(openAngle)
      for j = 1, #self.define.tabs[i].tabs do
        local aChildTab = self.define.tabs[i].tabs[j]
        local aChildTabUI = createChildTab(i, j)
        aChildTabUI:Show()
        aChildTabUI:SetPoint("top", self.tabsSlidingPlane:GetName(), "top", offsetX, y)
        self:GetChild("Name", aChildTabUI):SetText(aChildTab.name)
        if tabIndex == i and tabChildIndex == j then
          self:GetChild("Normal", aChildTabUI):SetBlendAlpha(1)
          self:GetChild("Checked", aChildTabUI):Show()
        else
          self:GetChild("Normal", aChildTabUI):SetBlendAlpha(0.5)
          self:GetChild("Checked", aChildTabUI):Hide()
        end
        aChildTabUI:SetClientID(i * baseIndex + j)
        y = y + childTabHeight
        if j == #self.define.tabs[i].tabs then
          y = y + offsetY
        end
      end
    else
      self:GetChild("Dir", aTabUI):SetAngle(closeAngle)
      for j = 1, #self.define.tabs[i].tabs do
        local aChildTabUI = createChildTab(i, j)
        aChildTabUI:Hide()
      end
    end
  end
  if y < self.sliderHeight then
    y = self.sliderHeight
  end
  self.tabsSlidingPlane:SetSize(x, y)
end
