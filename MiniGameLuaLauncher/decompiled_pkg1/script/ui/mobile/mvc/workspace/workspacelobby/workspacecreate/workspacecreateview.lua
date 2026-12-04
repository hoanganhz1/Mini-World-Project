local WorkSpaceCreateView = Class("WorkSpaceCreateView", ClassList.UIBaseView)

function WorkSpaceCreateView:Create(param)
  return ClassList.WorkSpaceCreateView.new(param)
end

local function getName(subfix)
  local prefix = "WorkSpaceCreate"
  return prefix .. subfix
end

function WorkSpaceCreateView:Init(param)
  self.widget = {}
  self.widget.Tick = getglobal(getName("BottomAgreementTick"))
  self.widget.NameDefaultText = getglobal(getName("BodyNameDefault"))
  self.widget.NameEdit = getglobal(getName("BodyNameEdit"))
  self.widget.DescDefaultText = getglobal(getName("BodyDescBoxDescDefault"))
  self.widget.DescEdit = getglobal(getName("BodyDescBoxDescEdit"))
  self.widget.ContactDefaultText = getglobal(getName("BodyContactDefault"))
  self.widget.ContactEdit = getglobal(getName("BodyContactEdit"))
  self.widget.AgreementText = getglobal(getName("BottomAgreementName"))
  self.widget.HeadIcon = getglobal(getName("BodyHeadIconBtnIcon"))
  self.widget.HeadIconDefault = getglobal(getName("BodyHeadIconBtnIconDefault"))
  self:InitTickBtn()
end

function WorkSpaceCreateView:Refresh()
  self.widget.Tick:Hide()
  self.widget.NameDefaultText:Show()
  self.widget.NameEdit:SetText("")
  self.widget.DescDefaultText:Show()
  self.widget.DescEdit:SetText("")
  self.widget.ContactDefaultText:Show()
  self.widget.ContactEdit:SetText("")
  self.widget.HeadIcon:Hide()
  self.widget.HeadIconDefault:Show()
end

function WorkSpaceCreateView:IsSelectedHeadIcon()
  return self.widget.HeadIcon:IsShown()
end

function WorkSpaceCreateView:SetSelectedHeadIcon(path)
  self.widget.HeadIcon:Show()
  self.widget.HeadIcon:SetTexture(path, true)
  self.widget.HeadIconDefault:Hide()
end

function WorkSpaceCreateView:InitTickBtn()
  local str = "\230\136\145\229\144\140\230\132\143#L#cfa7a0f\232\191\183\228\189\160\228\184\150\231\149\140\229\183\165\228\189\156\229\174\164\232\191\144\232\144\165\232\167\132\232\140\131#n"
  self.widget.AgreementText:SetText(str, 61, 69, 70)
  self.widget.NameDefaultText:SetText(GetS(60103), 185, 185, 185)
  self.widget.DescDefaultText:SetText(GetS(60104), 185, 185, 185)
  self.widget.ContactDefaultText:SetText(GetS(60105), 185, 185, 185)
end

function WorkSpaceCreateView:UpdateTickBtn()
  if self.widget.Tick:IsShown() then
    self.widget.Tick:Hide()
  else
    self.widget.Tick:Show()
  end
end

function WorkSpaceCreateView:ResetHeadIcon()
end

function WorkSpaceCreateView:IsSelectTickBtn()
  return self.widget.Tick:IsShown()
end

function WorkSpaceCreateView:GetHeadIcon()
  return self.widget.HeadIcon
end

function WorkSpaceCreateView:NameEditOnFocusGained()
  self.widget.NameDefaultText:Hide()
end

function WorkSpaceCreateView:NameEditOnFocusLost(curtext)
  if curtext ~= "" then
    self.widget.NameDefaultText:Hide()
  else
    self.widget.NameDefaultText:Show()
  end
end

function WorkSpaceCreateView:GetNameEditContent()
  return self.widget.NameEdit:GetText()
end

function WorkSpaceCreateView:DescEditOnFocusGained()
  self.widget.DescDefaultText:Hide()
end

function WorkSpaceCreateView:DescEditOnFocusLost(curtext)
  if curtext ~= "" then
    self.widget.DescDefaultText:Hide()
  else
    self.widget.DescDefaultText:Show()
  end
end

function WorkSpaceCreateView:GetDescEditContent()
  return self.widget.DescEdit:GetText()
end

function WorkSpaceCreateView:ContactEditOnFocusGained()
  self.widget.ContactDefaultText:Hide()
end

function WorkSpaceCreateView:ContactEditOnFocusLost(curtext)
  if curtext ~= "" then
    self.widget.ContactDefaultText:Hide()
  else
    self.widget.ContactDefaultText:Show()
  end
end

function WorkSpaceCreateView:GetContactEditContent()
  return self.widget.ContactEdit:GetText()
end
