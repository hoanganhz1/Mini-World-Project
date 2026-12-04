local WorkSpaceInviteView = Class("WorkSpaceInviteView", ClassList.UIBaseView)

function WorkSpaceInviteView:Create(param)
  return ClassList.WorkSpaceInviteView.new(param)
end

function WorkSpaceInviteView:Init()
  self.widget = {}
  self.widget.idedit = self:GetChild("IDEdit")
  self.widget.idRichtext = self:GetChild("IDEditContent")
  self.widget.idRichtext:AddText(GetS(60047), 162, 162, 162)
  self.widget.content = self:GetChild("ContentBoxContentEdit")
  self.widget.contentSlider = self:GetChild("ContentBox")
  self.widget.contentPlane = self:GetChild("ContentBoxPlane")
  self.widget.contentRichtext = self:GetChild("ContentBoxContent")
  self.widget.contentRichtext:AddText(GetS(60112), 162, 162, 162)
end

function WorkSpaceInviteView:RefreshUI(id, content, maxchar)
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(id, maxchar)
  self:SetIDText(text_final)
  local text_final2, length2 = GetInst("ShareArchiveInterface"):GetStringLength(content, maxchar)
  self:SetContentText(text_final2)
end

function WorkSpaceInviteView:SetIDText(text)
  self.widget.idedit:SetText(text)
  if "" == text then
    self.widget.idRichtext:Show()
  else
    self.widget.idRichtext:Hide()
  end
end

function WorkSpaceInviteView:OnFocusIDEdit()
  self.widget.idRichtext:Hide()
end

function WorkSpaceInviteView:SetContentText(text)
  self.widget.content:SetText(text)
  self.widget.contentRichtext:SetText(text)
  local lines = self.widget.contentRichtext:GetTextLines()
  if 4 < lines then
    self.widget.contentSlider:setDealMsg(true)
  else
    self.widget.contentSlider:setDealMsg(false)
    lines = 4
  end
  local height = lines * 28
  self.widget.contentPlane:SetSize(1050, height)
  if "" == text then
    self.widget.contentRichtext:Show()
    self.widget.contentRichtext:AddText(GetS(60112), 162, 162, 162)
  else
    self.widget.contentRichtext:Hide()
  end
end

function WorkSpaceInviteView:OnFocusContenEdit()
  self.widget.contentRichtext:Hide()
end

function WorkSpaceInviteView:GetInputUIN()
  return self.widget.idedit:GetText()
end

function WorkSpaceInviteView:GetInputContent()
  return self.widget.content:GetText()
end
