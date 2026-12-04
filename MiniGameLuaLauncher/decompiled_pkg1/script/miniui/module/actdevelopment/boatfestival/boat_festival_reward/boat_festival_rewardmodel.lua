local boat_festival_rewardModel = Class("boat_festival_rewardModel", ClassList.UIBaseModel)

function boat_festival_rewardModel:Create(param)
  return ClassList.boat_festival_rewardModel.new(param)
end

function boat_festival_rewardModel:Init(param)
  self.super:Init(param)
end
