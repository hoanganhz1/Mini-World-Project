local activityTreasureMainModel = Class("activityTreasureMainModel", ClassList.UIBaseModel)
local currentExchangeNum = 0
local currentExchangeIndex = 1
local exchangeItemTable = {}
local exchangeHaveNum = 0

function activityTreasureMainModel:Create(param)
  return ClassList.activityTreasureMainModel.new(param)
end

function activityTreasureMainModel:OnStart()
  currentExchangeNum = 1
end

function activityTreasureMainModel:GetActivityTime()
  local cfg = CanViewActivity:GetCfgById(28)
  local startTimeStamp, endTimeStamp = CanViewActivity:GetCfgTime(cfg)
  local startTime = TimerApi.getLocalTime("%Y/%m/%d", startTimeStamp)
  local endTime = TimerApi.getLocalTime("%Y/%m/%d", endTimeStamp)
  return string.format("%s-%s", startTime, endTime)
end

function activityTreasureMainModel:GetCurrentExchangeNum()
  return currentExchangeNum
end

function activityTreasureMainModel:SetCurrentExchangeNum(exchangeNum)
  local maxNum = 999
  local treasureMgr = activityTreasureMgr
  local currentExchangeCfg = treasureMgr.noticeModeExchangeInfo[currentExchangeIndex]
  if not currentExchangeCfg then
    return
  end
  local countData = treasureMgr.convertCountMsg
  maxNum = currentExchangeCfg.extend.totalLimit
  if not countData or not countData.data then
    return
  end
  for itemId, v in pairs(countData.data) do
    if tonumber(itemId) == tonumber(currentExchangeCfg.itemId) then
      maxNum = maxNum - v
    end
  end
  if maxNum <= 0 then
    currentExchangeNum = 0
    return
  end
  if exchangeNum and tonumber(exchangeNum) then
    local num = tonumber(exchangeNum)
    if num <= 0 then
      currentExchangeNum = 1
    elseif maxNum < num then
      currentExchangeNum = maxNum
    else
      currentExchangeNum = tonumber(exchangeNum)
    end
  end
end

function activityTreasureMainModel:SetExchangeCurrentSelectIndex(idx)
  currentExchangeIndex = idx
end

function activityTreasureMainModel:getExchangeCurrentSelectIndex()
  return currentExchangeIndex
end

function activityTreasureMainModel:SetExchangeItemInfo(item, idx)
  exchangeItemTable[idx] = item
end

function activityTreasureMainModel:GetExchangeItemByIndex(idx)
  return exchangeItemTable[idx]
end

function activityTreasureMainModel:GetExchangeItemTable()
  return exchangeItemTable
end

function activityTreasureMainModel:GetExchangeItemIndex(item)
  for i, v in pairs(exchangeItemTable) do
    if v == item then
      return i
    end
  end
end

function activityTreasureMainModel:GetExchangeCostNum()
  local treasureMgr = activityTreasureMgr
  local currentExchangeCfg = treasureMgr.noticeModeExchangeInfo[currentExchangeIndex]
  local consumeInfo = currentExchangeCfg.consumes[1]
  if not currentExchangeCfg then
    return 0
  end
  return tonumber(consumeInfo.num) * currentExchangeNum
end

function activityTreasureMainModel:GetExchangePreId()
  local treasureMgr = activityTreasureMgr
  local currentExchangeCfg = treasureMgr.noticeModeExchangeInfo[currentExchangeIndex]
  local id = currentExchangeCfg.itemId
  return id
end

function activityTreasureMainModel:GetExchangeRewardId()
  local treasureMgr = activityTreasureMgr
  local currentExchangeCfg = treasureMgr.noticeModeExchangeInfo[currentExchangeIndex]
  local award = currentExchangeCfg.awards[1]
  return award.rewardId
end

function activityTreasureMainModel:SetHaveExchangeItemNum(number)
  exchangeHaveNum = number
end

function activityTreasureMainModel:GetHaveExchangeItemNum()
  return exchangeHaveNum
end
