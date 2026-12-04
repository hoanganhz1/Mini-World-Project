local ArchiveHelpView = Class("ArchiveHelpView", ClassList.UIBaseView)

function ArchiveHelpView:Create(param)
  return ClassList.ArchiveHelpView.new(param)
end

function ArchiveHelpView:Init()
  self.Content = self:GetChild("Content", self.root)
  self.btnJumpDevelopers = self:GetChild("JumpDevelopers", self.root)
end
