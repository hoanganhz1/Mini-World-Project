local ArchiveNotEnoughView = Class("ArchiveNotEnoughView", ClassList.UIBaseView)

function ArchiveNotEnoughView:Create(param)
  return ClassList.ArchiveNotEnoughView.new(param)
end

function ArchiveNotEnoughView:Init()
  self.Desc = self:GetChild("Desc", self.root)
  self.Desc1 = self:GetChild("Desc1", self.root)
  self.Desc2 = self:GetChild("Desc2", self.root)
end
