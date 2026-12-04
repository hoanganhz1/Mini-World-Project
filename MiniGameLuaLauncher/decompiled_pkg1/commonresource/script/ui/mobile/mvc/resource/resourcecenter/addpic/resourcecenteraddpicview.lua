local ResourceCenterAddPicView = Class("ResourceCenterAddPicView", ClassList.UIBaseView)

function ResourceCenterAddPicView:Create(param)
  return ClassList.ResourceCenterAddPicView.new(param)
end

function ResourceCenterAddPicView:Init()
  self.Content = self:GetChild("Content", self.root)
  self.NameEdit = self:GetChild("NameEdit", self.Content)
  self.OkBtn = self:GetChild("OkBtn", self.Content)
  self.CloseBtn = self:GetChild("CloseBtn", self.Content)
end

function ResourceCenterAddPicView:GetEditText()
  return self.NameEdit:GetText()
end

function ResourceCenterAddPicView:SetEditText(str)
  self.NameEdit:SetText(str)
end
