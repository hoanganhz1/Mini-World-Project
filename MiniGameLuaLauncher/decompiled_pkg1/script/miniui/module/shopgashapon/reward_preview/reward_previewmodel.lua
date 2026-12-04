local Reward_PreviewModel = Class("Reward_PreviewModel", ClassList.UIBaseModel)

function Reward_PreviewModel:Create(param)
  return ClassList.Reward_PreviewModel.new(param)
end

function Reward_PreviewModel:Init(param)
  self.super:Init(param)
  self.data.CheapList = {}
  self.data.ExpensiveList = {}
  self.define.RewardType = {
    cheap = 1,
    expensive = 2,
    other = 3
  }
  self.modid = 0
end

function Reward_PreviewModel:LoadRewardList()
  self.data.CheapList = {}
  self.data.ExpensiveList = {}
  if ns_business_config.gift_mall then
    local mallData = ns_business_config.gift_mall.welfare_lottery_mall_show
    for k, v in pairs(mallData or {}) do
      if v.interface == 2 then
        if v.type == self.define.RewardType.cheap then
          table.insert(self.data.CheapList, v)
        elseif v.type == self.define.RewardType.expensive then
          table.insert(self.data.ExpensiveList, v)
        end
        self.modid = v.modid
      end
    end
  end
end

function Reward_PreviewModel:GetDefaultModelId()
  return self.modid
end

function Reward_PreviewModel:GetRewardData(RewardType)
  if RewardType == self.define.RewardType.cheap then
    return self.data.CheapList[1]
  elseif RewardType == self.define.RewardType.expensive then
    return self.data.ExpensiveList[1]
  end
end
