local MiniUIBattlePassModel = Class("MiniUIBattlePassModel")

function MiniUIBattlePassModel:onLoad(_param)
  self.TabDefine = {
    [1] = {
      tabName = GetS(460),
      openPanel = "NewBattlePassExchange",
      reportName = "Exchange"
    },
    [2] = {
      tabName = GetS(70422),
      openPanel = "NewBattlePassMission",
      reportName = "Challenge"
    },
    [3] = {
      tabName = GetS(70006),
      openPanel = "NewBattlePassMission",
      reportName = "Task"
    },
    [4] = {
      tabName = GetS(70005),
      openPanel = "NewBattlePassReward",
      reportName = "Reward"
    }
  }
end

function MiniUIBattlePassModel:init(_param)
end

function MiniUIBattlePassModel:SetRewardInfo(data)
  self.rewardInfo = data
end

function MiniUIBattlePassModel:GetRewardInfoByIndex(index)
  if self.rewardInfo and next(self.rewardInfo) then
    if index > #self.rewardInfo then
      return self.rewardInfo[#self.rewardInfo]
    end
    return self.rewardInfo[index]
  end
end

function MiniUIBattlePassModel:GetMaxLevel()
  return self.rewardInfo and #self.rewardInfo or 0
end
