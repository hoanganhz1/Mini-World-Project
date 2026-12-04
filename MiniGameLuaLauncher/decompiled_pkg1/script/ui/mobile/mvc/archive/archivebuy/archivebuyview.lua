local ArchiveBuyView = Class("ArchiveBuyView", ClassList.UIBaseView)

function ArchiveBuyView:Create(param)
  return ClassList.ArchiveBuyView.new(param)
end

function ArchiveBuyView:Init()
  self.content1 = self:GetChild("Content1", self.root)
  self.content2 = self:GetChild("Content2", self.root)
  self.content3 = self:GetChild("Content3", self.root)
  self.buyBtnTitle = self:GetChild("BuyBtnTitle", self.root)
  self.titleHasMiniNum = self:GetChild("TitleHasMiniNum", self.root)
end
