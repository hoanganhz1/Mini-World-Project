local AdventurePanelModel = Class("AdventurePanelModel", ClassList.UIBaseModel)

function AdventurePanelModel:Create(param)
  return ClassList.AdventurePanelModel.new(param)
end

function AdventurePanelModel:Init()
  self.data.CurTabIndex = 1
  self.data.ViewRewordIndex = 0
  self.data.ShowRewordList = 0
  self.data.SelectRewordCellIndex = 0
  self.data.Score = 0
  self.data.TotalScore = 0
  self.data.ProgressInfo = nil
  self.data.BonusInfo = nil
  self.data.MissionInfo = nil
  self.data.MissionIndex = {}
  self.data.ExchangeRecord = nil
  self.data.ExchangeIndex = 0
  self.data.ExchangeCell = nil
  self.data.MissionTime = 0
  self.data.MissionTimerId = 0
  self.data.RefreshRewardTimerId = 0
end

function AdventurePanelModel:SetCurTabIndex(index)
  self.data.CurTabIndex = index
end

function AdventurePanelModel:GetCurTabIndex()
  return self.data.CurTabIndex
end

function AdventurePanelModel:SetShowRewordList(index)
  self.data.ShowRewordList = index
end

function AdventurePanelModel:GetShowRewordList()
  return self.data.ShowRewordList
end

function AdventurePanelModel:SetViewRewordIndex(index)
  self.data.ViewRewordIndex = index
end

function AdventurePanelModel:GetViewRewordIndex()
  return self.data.ViewRewordIndex
end

function AdventurePanelModel:SetSelectRewordCellIndex(index)
  self.data.SelectRewordCellIndex = index
end

function AdventurePanelModel:GetSelectRewordCellIndex()
  return self.data.SelectRewordCellIndex
end

function AdventurePanelModel:SetExchangeIndex(index)
  self.data.ExchangeIndex = index
end

function AdventurePanelModel:GetExchangeIndex()
  return self.data.ExchangeIndex
end

function AdventurePanelModel:SetExchangeCell(cell)
  self.data.ExchangeCell = cell
end

function AdventurePanelModel:GetExchangeCell()
  return self.data.ExchangeCell
end

function AdventurePanelModel:SetScoreInfo(score, totalScore)
  if score then
    self.data.Score = score
  end
  if totalScore then
    self.data.TotalScore = totalScore
  end
end

function AdventurePanelModel:GetCurScore()
  return self.data.Score
end

function AdventurePanelModel:GetTotalScore()
  return self.data.TotalScore
end

function AdventurePanelModel:SetProgressInfo(info)
  self.data.ProgressInfo = info
end

function AdventurePanelModel:GetProgressInfo()
  return self.data.ProgressInfo
end

function AdventurePanelModel:GetStaticProgressInfo()
  return comeback_config.progress
end

function AdventurePanelModel:GetStaticProgressInfoByIndex(index)
  if comeback_config.progress then
    return comeback_config.progress[index]
  end
  return {}
end

function AdventurePanelModel:GetProgressCellCount(index)
  local progress = self:GetStaticProgressInfoByIndex(index)
  if progress and progress.option then
    return #progress.option
  end
  return 0
end

function AdventurePanelModel:GetCurRewardStatus(index)
  local totalScore = self:GetTotalScore()
  local curProgress = self:GetStaticProgressInfoByIndex(index)
  return totalScore < curProgress.price
end

function AdventurePanelModel:SetBonusInfo(info)
  self.data.BonusInfo = info
end

function AdventurePanelModel:GetBonusInfo()
  return self.data.BonusInfo
end

function AdventurePanelModel:GetStaticBonusInfo()
  return comeback_config.bonus
end

function AdventurePanelModel:GetRewardPanelCellCount()
  return #comeback_config.bonus
end

function AdventurePanelModel:SetMissionInfo(info)
  self.data.MissionInfo = info
  self:InitMissionIndex()
end

function AdventurePanelModel:GetMissionInfo()
  return self.data.MissionInfo
end

function AdventurePanelModel:GetStaticMissionInfo()
  return comeback_config.mission
end

function AdventurePanelModel:GetTaskPanelCellCount()
  if self.data.MissionIndex then
    return #self.data.MissionIndex
  end
  return 0
end

function AdventurePanelModel:InitMissionIndex()
  self.data.MissionIndex = {}
  if self.data.MissionInfo then
    local len = 0
    for k, v in pairs(self.data.MissionInfo) do
      len = len + 1
      self.data.MissionIndex[len] = k
    end
    table.sort(self.data.MissionIndex)
  end
end

function AdventurePanelModel:GetMissionIndex()
  return self.data.MissionIndex
end

function AdventurePanelModel:SetExchangeRecord(info)
  local temp = {}
  local info = info or {}
  self.data.ExchangeRecord = {}
  for i = 1, #info do
    temp = split(info[i], "_")
    self.data.ExchangeRecord[i] = {
      itemId = temp[1],
      price = temp[2],
      num = temp[3],
      item = temp[4]
    }
  end
end

function AdventurePanelModel:GetExchangeRecord()
  return self.data.ExchangeRecord
end

function AdventurePanelModel:GetRecordPanelCellCount()
  if self.data.ExchangeRecord then
    return #self.data.ExchangeRecord
  end
  return 0
end

function AdventurePanelModel:SetComeBackMissionTime(interval)
  self.data.MissionTime = interval or 0
end

function AdventurePanelModel:GetComeBackMissionTime()
  return self.data.MissionTime or 0
end

function AdventurePanelModel:SetMissionTimerId(timerId)
  self.data.MissionTimerId = timerId
end

function AdventurePanelModel:GetMissionTimerId()
  return self.data.MissionTimerId
end

function AdventurePanelModel:SetRefreshRewardTimerId(timerId)
  self.data.RefreshRewardTimerId = timerId
end

function AdventurePanelModel:GetRefreshRewardTimerId()
  return self.data.RefreshRewardTimerId
end
