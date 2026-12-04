local DevToolsView = Class("DevToolsView", ClassList.UIBaseView)

function DevToolsView:Create(param)
  return ClassList.DevToolsView.new(param)
end

function DevToolsView:Init()
  getglobal("DevToolsTitleName"):SetText(GetS(13000))
  getglobal("DevToolsHelpBtn"):Hide()
  getglobal("DevToolsTitleBkgHelp"):Hide()
  getglobal("DevToolsTitleName"):SetAnchorOffset(30, 0)
  self.reSetBtn = getglobal("DevToolsReSetBtn")
  self.recommendBtn = getglobal("DevToolsRuleModeBtn")
end

function DevToolsView:SetNewUI()
  local wiki = getglobal("DevToolsCreatorWiki")
  if wiki then
    wiki:SetPoint("bottomleft", "DevToolsCreator", "bottomleft", 195, -24)
  end
  if self.reSetBtn then
    self.reSetBtn:SetPoint("bottomleft", "DevTools", "bottomleft", 616, -12)
  end
end

function DevToolsView:SetLeftTab(index, nameId, name)
  local TabBtnHeight = 70
  local y = 19
  local TabBtnName = name .. "Name"
  if HasUIFrame(name) then
    local btnObj = getglobal(name)
    local nameObj = getglobal(TabBtnName)
    local n = index - 1
    y = y + n * TabBtnHeight
    btnObj:SetPoint("topleft", "DevToolsTabTypeBoxPlane", "topleft", 0, y)
    nameObj:SetText(GetS(nameId))
  end
end

function DevToolsView:SelectLeftTab(index, name)
  if HasUIFrame(name) then
    getglobal(name .. "Normal"):Hide()
    getglobal(name .. "Checked"):Show()
    getglobal(name .. "Name"):SetTextColor(255, 153, 63)
    local link = self.define.linkList[index]
    if link then
      local textTitle = getglobal("DevToolsCreatorWikiRich")
      textTitle:SetText("#L" .. link.title)
      local icon = getglobal("DevToolsCreatorWikiIcon")
      icon:SetPoint("center", "DevToolsCreatorWikiRich", "left", link.iconPos.x, link.iconPos.y)
    end
  end
end

function DevToolsView:DeselectLeftTab(index, name)
  if HasUIFrame(name) then
    getglobal(name .. "Normal"):Show()
    getglobal(name .. "Checked"):Hide()
    getglobal(name .. "Name"):SetTextColor(158, 225, 231)
  end
end

function DevToolsView:SetBasicSettingsBtns(hide)
  if hide then
    self.reSetBtn:Hide()
    self.recommendBtn:Hide()
  else
    self.reSetBtn:Show()
    self.recommendBtn:Show()
  end
end

function DevToolsView:HideLeftTab(name)
  if HasUIFrame(name) then
    getglobal(name):Hide()
  end
end

function DevToolsView:SetQuickEntry(name)
  if HasUIFrame(name) then
    getglobal(name):Show()
    getglobal(name .. "Name"):SetSize(160, 27)
  end
end
