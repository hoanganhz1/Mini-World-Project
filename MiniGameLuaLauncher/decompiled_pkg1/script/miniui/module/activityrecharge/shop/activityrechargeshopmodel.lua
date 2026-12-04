local activityRechargeShopModel = Class("activityRechargeShopModel", ClassList.UIBaseModel)

function activityRechargeShopModel:Create(param)
  return ClassList[self.className].new(param)
end

function activityRechargeShopModel:SetIncomeParam(param)
  self.data.incomingParam = param
end

function activityRechargeShopModel:GetViewType()
  return self.data.incomingParam.viewType
end

function activityRechargeShopModel:GetOpenTaskId()
  return self.data.incomingParam.task_id
end

function activityRechargeShopModel:GetRewardInfo()
  return self.data.incomingParam.rewardInfos
end
