local model = Class("CompetitionLotteryModel", ClassList.UIBaseModel)
local TitleAndDescCode = 3
local TimeCode = 1

function model:Create(param)
  return ClassList[self.className].new(param)
end

function model:SaveConvertItemBg(itemBg, idx)
  if not self.itemBgTable then
    self.itemBgTable = {}
  end
  self.itemBgTable[idx] = itemBg
end

function model:GetConvertItemBg(idx)
  if not self.itemBgTable then
    return nil
  end
  return self.itemBgTable[idx]
end

function model:SetConvertSelectIndex(idx)
  self.convertSelectIndex = idx
end

function model:GetConvertSelectIndex()
  return self.convertSelectIndex or 1
end

function model:Refresh()
  self.convertSelectIndex = nil
  self.itemBgTable = {}
end

function model:GetTaskNumList()
  local allTaskCfg = self:GetWorldCupTask()
  local allTaskNumList = {}
  for k, v in pairs(allTaskCfg) do
    table.insert(allTaskNumList, v.allTaskNum)
  end
  return allTaskNumList
end

function model:GetWorldCupTask()
  local taskData = CompetitionLotteryMgr.taskCfg.data
  local taskList = {}
  for k, v in pairs(taskData) do
    local conditions = v.conditions
    local condition = conditions[tostring(UserTaskReportType.UserTaskReportType_WorldCupLottery)]
    if condition then
      for _, value in pairs(condition) do
        if value.condition_value then
          v.allTaskNum = value.condition_value
        end
      end
      table.insert(taskList, v)
    end
  end
  print("GetWorldCupTask-taskList = ", taskList)
  table.sort(taskList, function(a, b)
    return a.order_by < b.order_by
  end)
  CompetitionLotteryMgr:SetSortTaskCfg(taskList)
  return taskList
end

function model:GetLotteryTitleAndDesc()
  local langCfg = self:GetCommonCfg(TitleAndDescCode).langConfig
  if langCfg then
    local default = {theme = "", desc = ""}
    local curLang = tostring(get_game_lang())
    for i, v in ipairs(langCfg) do
      local langStr = v.lang
      if v.lang == "defalut" then
        default = v
      end
      if v.lang == curLang then
        return v.theme, v.desc
      end
    end
    return default.theme, default.desc
  end
  return ""
end

function model:GetLotteryRewardUrl()
  local picUrl = self:GetCommonCfg(TitleAndDescCode).awardPic
  return picUrl
end

function model:GetLotteryTime()
  local timeCfg = self:GetCommonCfg(TimeCode)
  if not timeCfg then
    return ""
  end
  local startTime = os.time(os.date("!*t", timeCfg.timestampStart))
  local endTime = os.time(os.date("!*t", timeCfg.timestampEnd))
  if timeCfg.localTimeSwitch == 1 then
  else
    startTime = startTime + GameZoneCsv:getTimeZone(get_game_country()) * 60
    endTime = endTime + GameZoneCsv:getTimeZone(get_game_country()) * 60
  end
  local startTimeStr = TimerApi.getLocalTime("%m/%d %H:%M", startTime)
  local endTimeStr = TimerApi.getLocalTime("%m/%d %H:%M", endTime)
  local timeStr = startTimeStr .. "-" .. endTimeStr
  return GetS(35951) .. timeStr
end

function model:GetCommonCfg(InfoNumber)
  local competitionMgr = GetInst("CommonCompetitionManager")
  if competitionMgr then
    local competitionMsg = GetInst("CommonCompetitionManager"):getPvpSubConfigData(InfoNumber)
    return competitionMsg
  end
  return {}
end
