local ResourceCenterAddFolderView = Class("ResourceCenterAddFolderView", ClassList.UIBaseView)

function ResourceCenterAddFolderView:Create(param)
  return ClassList.ResourceCenterAddFolderView.new(param)
end

function ResourceCenterAddFolderView:Init()
  self.Content = self:GetChild("Content", self.root)
  self.NameEdit = self:GetChild("NameEdit", self.Content)
end

function ResourceCenterAddFolderView:GetEditText()
  return self.NameEdit:GetText()
end

function ResourceCenterAddFolderView:SetEditText(str)
  self.NameEdit:SetText(str)
end
