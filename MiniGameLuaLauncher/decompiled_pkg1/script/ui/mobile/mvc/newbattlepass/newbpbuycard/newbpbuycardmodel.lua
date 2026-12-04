local NewBPBuyCardModel = Class("NewBPBuyCardModel", ClassList.UIBaseModel)

function NewBPBuyCardModel:Create(param)
  return ClassList.NewBPBuyCardModel.new(param)
end

function NewBPBuyCardModel:Init(param)
  self.data.UpLevel = 1
  self.data.hasBuyLevelPack = false
  self.data.CurLevel = 1
end

function NewBPBuyCardModel:Refresh()
  self.data.hasBuyLevelPack = false
  self.data.UpLevel = 1
  self.data.CurLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  self.data.Reward = self:GetAllSeasonReward()
end

function NewBPBuyCardModel:GetAllSeasonReward()
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local id, name = BPDataMgr:GetBPSeasonInfo()
  local reward = BPDataMgr:GetBPConfRewardBySeasonId_New(id)
  return reward
end

function NewBPBuyCardModel:FilterRangeReward(nStartLevel, nRange)
  local nEndLevel = nStartLevel + nRange
  local allReward = {}
  local tempReward = {}
  local reward = self.data.Reward
  for i = nStartLevel + 1, nEndLevel do
    if not tempReward[reward[i].LevelReward.ItemId] then
      tempReward[reward[i].LevelReward.ItemId] = 0
    end
    tempReward[reward[i].LevelReward.ItemId] = tempReward[reward[i].LevelReward.ItemId] + 1
    for j = 1, #reward[i].AddedReward do
      if not tempReward[reward[i].AddedReward[j].ItemId] then
        tempReward[reward[i].AddedReward[j].ItemId] = 0
      end
      tempReward[reward[i].AddedReward[j].ItemId] = tempReward[reward[i].AddedReward[j].ItemId] + 1
    end
  end
  for k, v in pairs(tempReward) do
    table.insert(allReward, {ItemId = k, ItemNum = v})
  end
  table.sort(allReward, function(a, b)
    return a.ItemId < b.ItemId
  end)
  return allReward
end

function NewBPBuyCardModel:GetHasBuyLevelPack()
  return self.data.hasBuyLevelPack
end

function NewBPBuyCardModel:GetCurrentLevel()
  return self.data.CurLevel
end

function NewBPBuyCardModel:GetUpLevel()
  return self.data.UpLevel
end

function NewBPBuyCardModel:UpLevelSub()
  if self.data.UpLevel <= 1 then
    return
  end
  self.data.UpLevel = self.data.UpLevel - 1
end

function NewBPBuyCardModel:UpLevelAdd()
  self.data.UpLevel = self.data.UpLevel + 1
end

function NewBPBuyCardModel:GetBuyCardRoleTextureName()
  local setting = GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
  if setting then
    return setting
  end
  return nil
end
