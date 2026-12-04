local NewBattlePassRewardModel = Class("NewBattlePassRewardModel", ClassList.UIBaseModel)

function NewBattlePassRewardModel:Create(param)
  return ClassList.NewBattlePassRewardModel.new(param)
end

function NewBattlePassRewardModel:Init(param)
end

function NewBattlePassRewardModel:Refresh()
  self.data.SelectRewardInfo = {
    level = 0,
    id = 0,
    cell = nil
  }
  self.data.ReceiveRewardInfo = {
    level = 0,
    id = 0,
    cell = nil
  }
end

function NewBattlePassRewardModel:GetPlayerCurLevel()
  GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
end

function NewBattlePassRewardModel:SetSelectRewardInfo(level, id, cell)
  self.data.SelectRewardInfo = {
    level = level,
    id = id,
    cell = cell
  }
end

function NewBattlePassRewardModel:GetSelectRewardInfo()
  return self.data.SelectRewardInfo
end

function NewBattlePassRewardModel:SetReceiveRewardInfo(level, id, cell, reward)
  self.data.ReceiveRewardInfo = {
    level = level,
    id = id,
    cell = cell,
    itemId = reward.ItemId,
    itemNum = reward.ItemNum
  }
end

function NewBattlePassRewardModel:GetReceiveRewardInfo()
  return self.data.ReceiveRewardInfo
end
