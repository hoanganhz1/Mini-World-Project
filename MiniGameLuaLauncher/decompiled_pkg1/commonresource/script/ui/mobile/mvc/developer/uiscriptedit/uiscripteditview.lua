local uiScriptEditView = Class("uiScriptEditView", ClassList.UIBaseView)

function uiScriptEditView:Create(param)
  return ClassList.uiScriptEditView.new(param)
end

function uiScriptEditView:Init()
  getglobal("uiScriptEditTitleName"):SetText(GetS(100999))
  getglobal("uiScriptEditHelpBtn"):Hide()
  getglobal("uiScriptEditTitleBkgHelp"):Hide()
  getglobal("uiScriptEditTitleName"):SetAnchorOffset(30, 0)
  self.reSetBtn = getglobal("uiScriptEditReSetBtn")
  self.recommendBtn = getglobal("uiScriptEditRuleModeBtn")
end

function uiScriptEditView:SetLeftTab(index, nameId, name)
  local TabBtnHeight = 70
  local y = 19
  local TabBtnName = name .. "Name"
  if HasUIFrame(name) then
    local btnObj = getglobal(name)
    local nameObj = getglobal(TabBtnName)
    local n = index - 1
    y = y + n * TabBtnHeight
    btnObj:SetPoint("topleft", "uiScriptEditTabTypeBoxPlane", "topleft", 0, y)
    nameObj:SetText(GetS(nameId))
  end
end

function uiScriptEditView:SelectLeftTab(index, name)
  if HasUIFrame(name) then
    getglobal(name .. "Normal"):Hide()
    getglobal(name .. "Checked"):Show()
    getglobal(name .. "Name"):SetTextColor(255, 153, 63)
    getglobal(name .. "Name"):SetFontSize(28)
  end
  if index == 2 then
    getglobal("uiScriptEditVarLibBtn"):Hide()
  else
    getglobal("uiScriptEditVarLibBtn"):Show()
  end
end

function uiScriptEditView:DeselectLeftTab(index, name)
  if HasUIFrame(name) then
    getglobal(name .. "Normal"):Show()
    getglobal(name .. "Checked"):Hide()
    getglobal(name .. "Name"):SetTextColor(158, 225, 231)
    getglobal(name .. "Name"):SetFontSize(24)
  end
end

function uiScriptEditView:SetBasicSettingsBtns(hide)
  if hide then
    self.reSetBtn:Hide()
    self.recommendBtn:Hide()
  else
    self.reSetBtn:Show()
    self.recommendBtn:Show()
  end
end

function uiScriptEditView:SetTriggerTabVisible(visible)
  local btnTrigger = getglobal("uiScriptEditTabTypeBoxDevEditTrigger")
  local btnScript = getglobal("uiScriptEditTabTypeBoxScript")
  local y = 19
  if btnTrigger and btnScript then
    if visible then
      btnTrigger:Show()
    else
      btnTrigger:Hide()
      btnScript:SetPoint("topleft", "uiScriptEditTabTypeBoxPlane", "topleft", 0, y)
    end
  end
end
