local HomeLevelView = Class("HomeLevelView", ClassList.UIBaseView)

function HomeLevelView:Create(param)
  return ClassList.HomeLevelView.new(param)
end

function HomeLevelView:Init()
  self.HomeLevel = getglobal("HomeLevel")
  self.Title = self:GetChild("Title", self.HomeLevel)
  self.HomeLevelPanel = self:GetChild("Panel", self.HomeLevel)
  self.CurLevel = self:GetChild("CurLevel", self.HomeLevelPanel)
  self.NextLevel = self:GetChild("NextLevel", self.HomeLevelPanel)
  self.RewardText = self:GetChild("RewardText", self.HomeLevelPanel)
  self.Title:SetText(GetS(41106))
  self.Title:SetTextColor(77, 112, 116)
end

function HomeLevelView:UpdateUI(level, nextLevelInfo)
  self.CurLevel:SetText(GetS(41107) .. level)
  self.NextLevel:SetText(GetS(41107) .. nextLevelInfo.HomeLv)
end
