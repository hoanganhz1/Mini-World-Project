local activity_rewardView = Class("activity_rewardView", ClassList.UIBaseView)

function activity_rewardView:Create(param)
  return ClassList.activity_rewardView.new(param)
end

function activity_rewardView:Init(param)
  self.bg = self.root:getChild("boaed_pop_ups")
  self.bg:setURL("ui/mobile/texture0/bigtex/boaed_pop_ups.png")
end
