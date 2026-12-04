local main_anniversary_rewardModel = Class("main_anniversary_rewardModel", ClassList.UIBaseModel)

function main_anniversary_rewardModel:Create(param)
  return ClassList.main_anniversary_rewardModel.new(param)
end

function main_anniversary_rewardModel:Init(param)
  self.super:Init(param)
end
