local activityRechargeRewardModel = Class("activityRechargeRewardModel", ClassList.UIBaseModel)

function activityRechargeRewardModel:Create(param)
  return ClassList.activityRechargeRewardModel.new(param)
end

function activityRechargeRewardModel:GetViewType()
  return self.data.incomingParam.viewType
end

function activityRechargeRewardModel:GetOpenTaskId()
  return self.data.incomingParam.task_id
end

function activityRechargeRewardModel:GetRewardInfo()
  return self.data.incomingParam.rewardInfos
end
