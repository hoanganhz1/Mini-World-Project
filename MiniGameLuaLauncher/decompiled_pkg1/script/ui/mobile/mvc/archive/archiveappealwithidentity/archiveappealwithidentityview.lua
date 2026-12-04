local ArchiveAppealWithIdentityView = Class("ArchiveAppealWithIdentityView", ClassList.UIBaseView)

function ArchiveAppealWithIdentityView:Create(param)
  return ClassList.ArchiveAppealWithIdentityView.new(param)
end

function ArchiveAppealWithIdentityView:Init()
  self.NameEdit = self:GetChild("NameEdit", self.root)
  self.IdentityNumEdit = self:GetChild("IdentityNumEdit", self.root)
  self.PhoneNumEdit = self:GetChild("PhoneNumEdit", self.root)
  self.ReasonEdit = self:GetChild("ReasonEdit", self.root)
  self.ReasonDefault = self:GetChild("Default", self.root)
  self.TitleName = self:GetChild("TitleName", self.root)
  self.TitleName:SetText(GetS(10615))
end

function ArchiveAppealWithIdentityView:Reset()
  self.NameEdit:SetText("")
  self.IdentityNumEdit:SetText("")
  self.PhoneNumEdit:SetText("")
  self.ReasonEdit:SetText("")
  self:ShowReasonDefault(true)
end

function ArchiveAppealWithIdentityView:GetNameText()
  return self.NameEdit:GetText()
end

function ArchiveAppealWithIdentityView:GetIdentityNumText()
  return self.IdentityNumEdit:GetText()
end

function ArchiveAppealWithIdentityView:GetPhoneNumText()
  return self.PhoneNumEdit:GetText()
end

function ArchiveAppealWithIdentityView:GetReasonText()
  return self.ReasonEdit:GetText()
end

function ArchiveAppealWithIdentityView:ShowReasonDefault(bShow)
  if bShow then
    self.ReasonDefault:Show()
  else
    self.ReasonDefault:Hide()
  end
end
