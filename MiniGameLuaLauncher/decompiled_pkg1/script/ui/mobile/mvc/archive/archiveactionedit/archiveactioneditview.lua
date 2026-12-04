local ArchiveActionEditView = Class("ArchiveActionEditView", ClassList.UIBaseView)

function ArchiveActionEditView:Create(param)
  return ClassList.ArchiveActionEditView.new(param)
end

function ArchiveActionEditView:Init()
  local title = getglobal("ArchiveActionEditTitleName")
  title:SetText(GetS(20377))
  title:SetSize(400, 30)
  getglobal("ArchiveActionEditTabBg"):SetBlendAlpha(0.5)
end

function ArchiveActionEditView:SetLeftTab(index, nameId, name)
  local TabBtnHeight = 70
  local y = 56
  local TabBtnName = name .. "Name"
  if HasUIFrame(name) then
    local btnObj = getglobal(name)
    local nameObj = getglobal(TabBtnName)
    local n = index - 1
    y = y + n * TabBtnHeight
    btnObj:SetPoint("topleft", "ArchiveActionEditTabTypeBox", "topleft", 0, y)
    nameObj:SetText(GetS(nameId))
  end
end

function ArchiveActionEditView:SelectLeftTab(index, name)
  if HasUIFrame(name) then
    getglobal(name .. "Normal"):Hide()
    getglobal(name .. "Checked"):Show()
    getglobal(name .. "Name"):SetTextColor(255, 153, 63)
  end
end

function ArchiveActionEditView:DeselectLeftTab(index, name)
  if HasUIFrame(name) then
    getglobal(name .. "Normal"):Show()
    getglobal(name .. "Checked"):Hide()
    getglobal(name .. "Name"):SetTextColor(158, 225, 231)
  end
end

function ArchiveActionEditView:SetBasicSettingsBtns(hide)
end
