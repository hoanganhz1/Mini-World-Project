local ArchiveAppealView = Class("ArchiveAppealView", ClassList.UIBaseView)

function ArchiveAppealView:Create(param)
  return ClassList.ArchiveAppealView.new(param)
end

function ArchiveAppealView:Init()
  self.ReasonEdit = self:GetChild("ReasonEdit", self.root)
  self.ReasonDefault = self:GetChild("Default", self.root)
  local str = GetS(10628)
  if IsOverseasVer() or isAbroadEvn() then
    str = GetS(10632)
  end
  self.ReasonDefault:SetText(str)
end

function ArchiveAppealView:Reset()
  self.ReasonEdit:SetText("")
end

function ArchiveAppealView:GetReasonText()
  return self.ReasonEdit:GetText()
end

function ArchiveAppealView:ShowReasonDefault(bShow)
  if bShow then
    self.ReasonDefault:Show()
  else
    self.ReasonDefault:Hide()
  end
end
