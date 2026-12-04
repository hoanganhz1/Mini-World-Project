local NewBPBuyLevelModel = Class("NewBPBuyLevelModel", ClassList.UIBaseModel)

function NewBPBuyLevelModel:Create(param)
  return ClassList.NewBPBuyLevelModel.new(param)
end

function NewBPBuyLevelModel:Init(param)
  self.data.UpLevel = 1
  self.data.hasBuyLevelPack = false
  self.data.CurLevel = 1
  self.data.LevelCost = 25
end

function NewBPBuyLevelModel:Refresh()
  self.data.hasBuyLevelPack = false
  self.data.UpLevel = 1
  self.data.CurLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  self.data.Reward = self:GetAllSeasonReward()
  self.data.PackLevel = tonumber(StringDefCsv:get(70413))
end

function NewBPBuyLevelModel:GetAllSeasonReward()
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local id, name = BPDataMgr:GetBPSeasonInfo()
  local reward = BPDataMgr:GetBPConfRewardBySeasonId_New(id)
  return reward
end

function NewBPBuyLevelModel:FilterRangeReward(nStartLevel, nRange)
  local nEndLevel = nStartLevel + nRange
  local allReward = {}
  local tempReward = {}
  local reward = self.data.Reward
  for i = nStartLevel + 1, nEndLevel do
    local levelCfg = reward[i]
    if levelCfg then
      if levelCfg.LevelReward then
        if not tempReward[levelCfg.LevelReward.ItemId] then
          tempReward[levelCfg.LevelReward.ItemId] = 0
        end
        tempReward[levelCfg.LevelReward.ItemId] = tempReward[levelCfg.LevelReward.ItemId] + levelCfg.LevelReward.ItemNum
      end
      if levelCfg.FreeReward then
        for key, value in pairs(levelCfg.FreeReward) do
          if not tempReward[value.ItemId] then
            tempReward[value.ItemId] = 0
          end
          tempReward[value.ItemId] = tempReward[value.ItemId] + value.ItemNum
        end
      end
      if levelCfg.AddedReward then
        for j = 1, #levelCfg.AddedReward do
          if not tempReward[levelCfg.AddedReward[j].ItemId] then
            tempReward[levelCfg.AddedReward[j].ItemId] = 0
          end
          tempReward[levelCfg.AddedReward[j].ItemId] = tempReward[levelCfg.AddedReward[j].ItemId] + levelCfg.AddedReward[j].ItemNum
        end
      end
      if levelCfg.PayReward then
        for key, value in pairs(levelCfg.PayReward) do
          if not tempReward[value.ItemId] then
            tempReward[value.ItemId] = 0
          end
          tempReward[value.ItemId] = tempReward[value.ItemId] + value.ItemNum
        end
      end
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

function NewBPBuyLevelModel:GetHasBuyLevelPack()
  return self.data.hasBuyLevelPack
end

function NewBPBuyLevelModel:GetCurrentLevel()
  return self.data.CurLevel
end

function NewBPBuyLevelModel:GetUpLevel()
  return self.data.UpLevel
end

function NewBPBuyLevelModel:UpLevelSub()
  if self.data.UpLevel <= 1 then
    return
  end
  self.data.UpLevel = self.data.UpLevel - 1
end

function NewBPBuyLevelModel:UpLevelAdd()
  self.data.UpLevel = self.data.UpLevel + 1
end

function NewBPBuyLevelModel:GetLevelCost()
  return self.data.LevelCost
end

function NewBPBuyLevelModel:GetPackLevel()
  return self.data.PackLevel
end

function NewBPBuyLevelModel:GetBuyCardRoleTextureName()
  local setting = GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
  if setting then
    return setting
  end
  return nil
end
