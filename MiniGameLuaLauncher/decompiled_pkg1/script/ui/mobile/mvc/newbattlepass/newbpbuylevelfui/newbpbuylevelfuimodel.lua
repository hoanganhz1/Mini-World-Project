local NewBPBuyLevelFuiModel = Class("NewBPBuyLevelFuiModel", ClassList.UIBaseModel)
local currentBuyLevel = 1

function NewBPBuyLevelFuiModel:Create(param)
  return ClassList.NewBPBuyLevelFuiModel.new(param)
end

function NewBPBuyLevelFuiModel:OnStart()
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  currentBuyLevel = currentLevel
  self:SetBuyLevelUp()
end

function NewBPBuyLevelFuiModel:SetBuyLevelUp()
  local maxLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerMaxLevel()
  if maxLevel < currentBuyLevel + 1 then
    return
  end
  currentBuyLevel = currentBuyLevel + 1
end

function NewBPBuyLevelFuiModel:SetBuyLevelDown()
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  if currentLevel >= currentBuyLevel - 1 then
    return
  end
  currentBuyLevel = currentBuyLevel - 1
end

function NewBPBuyLevelFuiModel:GetBuyLevelReward(level)
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  return self:FilterRangeReward(currentLevel, level)
end

function NewBPBuyLevelFuiModel:FilterRangeReward(nStartLevel, nEndLevel)
  local allReward = {}
  local tempReward = {}
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local id, name = BPDataMgr:GetBPSeasonInfo()
  local reward = BPDataMgr:GetBPConfRewardBySeasonId_New(id)
  for i = nStartLevel + 1, nEndLevel do
    local levelCfg = reward[i]
    if levelCfg then
      if levelCfg.LevelReward then
        local value = levelCfg.LevelReward
        self:AddRewardItem(tempReward, value, i)
      end
      if levelCfg.FreeReward then
        for key, value in pairs(levelCfg.FreeReward) do
          self:AddRewardItem(tempReward, value, i)
        end
      end
      if levelCfg.AddedReward then
        for j = 1, #levelCfg.AddedReward do
          local value = levelCfg.AddedReward[j]
          self:AddRewardItem(tempReward, value, i)
        end
      end
      if levelCfg.PayReward then
        for key, value in pairs(levelCfg.PayReward) do
          self:AddRewardItem(tempReward, value, i)
        end
      end
    end
  end
  for k, v in pairs(tempReward) do
    if v.Quality == 4 then
      v.Quality = 3
    end
    table.insert(allReward, v)
  end
  table.sort(allReward, function(a, b)
    if a.Quality ~= b.Quality then
      return a.Quality < b.Quality
    end
    return a.order < b.order
  end)
  return allReward
end

function NewBPBuyLevelFuiModel:GetItemOder(itemId)
  local sortByItemType = {
    [1] = 1,
    [3] = 3,
    [6] = 4,
    [8] = 5,
    [4] = 7
  }
  local sortByItemID = {
    [10002] = 2,
    [10040] = 8,
    [10032] = 6
  }
  local showType = ItemDefCsv:get(itemId).ShowType
  local order = sortByItemType[showType] or sortByItemID[itemId]
  return order or 10000
end

function NewBPBuyLevelFuiModel:AddRewardItem(tempReward, value, i)
  if not tempReward[value.ItemId] then
    local rewardInfo = {
      ItemNum = 0,
      Quality = value.Quality,
      ItemId = value.ItemId,
      getLevel = i,
      order = self:GetItemOder(value.ItemId)
    }
    tempReward[value.ItemId] = rewardInfo
  end
  tempReward[value.ItemId].ItemNum = tempReward[value.ItemId].ItemNum + value.ItemNum
end

function NewBPBuyLevelFuiModel:GetCurrentBuyLevel()
  return currentBuyLevel
end

function NewBPBuyLevelFuiModel:SaveBuyCardList(bigRewardList)
  local currentLevelCanGet = {}
  local currentLevelCanNotGet = {}
  for i, v in ipairs(bigRewardList) do
    if v.getLevel <= currentBuyLevel then
      table.insert(currentLevelCanGet, v)
    else
      table.insert(currentLevelCanNotGet, v)
    end
  end
  self.currentLevelCanGet = currentLevelCanGet
  self.currentLevelCanNotGet = currentLevelCanNotGet
end

function NewBPBuyLevelFuiModel:GetCurrentLevelCanGet()
  return self.currentLevelCanGet
end

function NewBPBuyLevelFuiModel:GetCurrentLevelCanNotGet()
  return self.currentLevelCanNotGet
end

function NewBPBuyLevelFuiModel:GetCurrentLevelRewardInfo()
  return self.bigReward
end

function NewBPBuyLevelFuiModel:SaveCurrentLevelReward(reward)
  self.bigReward = reward
end
