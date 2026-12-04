local main_inviteView = Class("main_inviteView", ClassList.UIBaseView)

function main_inviteView:Create(param)
  return ClassList.main_inviteView.new(param)
end

function main_inviteView:Init(param)
  self.super:Init(param)
end

function main_inviteView:InitView()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1000)
  self.root:setClickPass(true)
end
