local main_miniWorker_rewardView = Class("main_miniWorker_rewardView", ClassList.UIBaseView)

function main_miniWorker_rewardView:Create(param)
  return ClassList.main_miniWorker_rewardView.new(param)
end

function main_miniWorker_rewardView:Init(param)
  self.super:Init(param)
end

function main_miniWorker_rewardView:InitView()
  self.widgets.loader_reward = self.root:getChildByPath("reward.loader_reward")
  self.widgets.title_name = self.root:getChildByPath("reward.title_name")
  self.widgets.title_no = self.root:getChildByPath("reward.title_no")
end
