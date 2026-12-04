local DeveloperModeSetView = Class("DeveloperModeSetView", ClassList.UIBaseView)

function DeveloperModeSetView:Create(param)
  return ClassList.DeveloperModeSetView.new(param)
end

function DeveloperModeSetView:Init()
  self.tabs = self:GetChild("Tabs")
end

function DeveloperModeSetView:InitTitle()
  self:GetChild("TitleName"):SetText(GetS(13000))
  self:GetChild("HelpBtn"):Hide()
  self:GetChild("TitleBkgHelp"):Hide()
  self:GetChild("TitleName"):SetAnchorOffset(30, 0)
end

function DeveloperModeSetView:InitTabs()
  local function createTab(index)
    local typeName = "Button"
    
    local widgetName = self.tabs:GetName() .. "Tab" .. index
    local templateName = "DeveloperModeSetTabBtnTemplate"
    local parentName = self.tabs:GetName()
    local widget = self:GetChild("Tab" .. index, self.tabs)
    widget = widget or UIFrameMgr:CreateFrameByTemplate(typeName, widgetName, templateName, parentName)
    self:GetChild("Tab" .. index .. "Normal", self.tabs):Hide()
    self:GetChild("Tab" .. index .. "Checked", self.tabs):Show()
    self:GetChild("Tab" .. index .. "Name", self.tabs):SetTextColor(255, 153, 63)
    self:GetChild("Tab" .. index .. "Name", self.tabs):SetFontSize(28)
    self:GetChild("Tab" .. index .. "Name", self.tabs):SetPoint("center", parentName .. "Tab" .. index, "center", 0, 0)
    return widget
  end
  
  for i = 1, #self.define.tabs do
    local aTabDef = self.define.tabs[i]
    local aTab = createTab(i)
    aTab:SetClientID(self.define.tabs[i].clientID)
    self:GetChild("Name", aTab):SetText(self.define.tabs[i].title)
  end
  self:GetChild("CreatorWikiRich"):SetText("#L" .. GetS(20127))
end

function DeveloperModeSetView:UpdateTabs(TabType)
end
