local reward_about_expireView = Class("reward_about_expireView", ClassList.UIBaseView)

function reward_about_expireView:Create(param)
  return ClassList.reward_about_expireView.new(param)
end

function reward_about_expireView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(6101)
end
