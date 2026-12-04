local mgr = Class("CompetitionLotteryMgr")
local instance
local saveImgKey = "CompetitionLotteryBGImage"

function mgr:GetInst()
  if instance == nil then
    instance = ClassList.CompetitionLotteryMgr.instance()
  end
  return instance
end

function mgr:Init()
  self:RegEvent()
end

function mgr:OpenLotteryView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("Component1", "miniui/miniworld/worldCupLottery", "CompetitionLotteryAutoGen", {})
  CompetitionLotteryService:CreateTaskMsg()
  CompetitionLotteryService:SetGetTaskCfg()
  CompetitionLotteryService:SendTaskMsg()
end

function mgr:RegEvent()
  TaskApi:SetRegisterInfo(TaskType.worldCub, self)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskStatus, self.onGetTaskStatueByEvent)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskCfg, self.onGetTaskCfg)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetGiftState, self.onGetTaskGift)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.Competition_OnGetCommonCfg, self.onGeCompetitionCfg, self)
end

function mgr:onGeCompetitionCfg()
  local pvpCfg = GetInst("CommonCompetitionManager").currentPvpConfigs
  if pvpCfg and pvpCfg.raffle and pvpCfg.raffle.pic then
    local picUrl = pvpCfg.raffle.pic
    if not picUrl or picUrl == "" then
      self:OnDownLoadBgImgSuccess(nil, "")
    else
      local cache_file_path = "data/http/thumbs/competitionActivityBg.png"
      
      local function downLoadImg()
        ns_http.func.downloadPng(picUrl, cache_file_path, nil, nil, function()
          self:OnDownLoadBgImgSuccess(picUrl, cache_file_path)
        end)
      end
      
      if getkv(saveImgKey) == picUrl and gFunc_isStdioFileExist(cache_file_path) and gFunc_getStdioFileSize(cache_file_path) > 0 then
        self:OnDownLoadBgImgSuccess(nil, cache_file_path)
      else
        if gFunc_isStdioFileExist(cache_file_path) then
          gFunc_deleteStdioFile(cache_file_path)
        end
        downLoadImg()
      end
    end
  end
end

function mgr:OnDownLoadBgImgSuccess(fileName, filePath)
  print("invoke down load bg success")
  if gFunc_isStdioFileExist(filePath) then
    print("start set image", filePath)
    self.BgImgPath = filePath
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.Competition_OnLotteryImgDownSuccess)
    setkv(saveImgKey, fileName)
  end
end

function mgr:CloseLotteryView()
  print("invoke close lottery view ")
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("CompetitionLotteryAutoGen")
end

function mgr:setNoticeModeExchangeInfo(info)
  if info and info[1] then
    self:saveExchangeCanViewCfg(info)
  end
end

function mgr:saveExchangeCanViewCfg(info)
  local retTable = {}
  for i, v in ipairs(info) do
    if v.basicCondition.redeemType == NoticeExchangeType.worldCub then
      table.insert(retTable, v)
    end
  end
  table.sort(retTable, function(a, b)
    return a.displayOrder < b.displayOrder
  end)
  self.noticeModeExchangeInfo = retTable
  if retTable[1] then
    local convertItemInfo1 = retTable[1]
    self.noticeExchangeBasicInfo = convertItemInfo1.basicCondition
    local costId = convertItemInfo1.consumes and convertItemInfo1.consumes[1].id
    costId = costId or nil
    self.costId = costId
  end
  self:saveRewardQualityInfo()
end

function mgr:onGetTaskStatueByEvent(eventName, msg)
  self.taskStatusData = msg
end

function mgr:onGetTaskCfg(eventName, msg)
  self.taskCfg = msg
end

function mgr:GetTaskStatusByType(taskType)
  if not self.taskStatusData then
    return {}
  end
  if not taskType then
    return {}
  end
  taskType = tostring(taskType)
  local retTable
  for i, v in ipairs(self.taskStatusData.data) do
    local process = v.progress[taskType]
    if process then
      return v
    end
  end
end

function mgr:GetTaskCfgByType(taskType)
  if not self.taskCfg then
    return {}
  end
  if not taskType then
    return {}
  end
  taskType = tostring(taskType)
  local retTable = {}
  for i, v in ipairs(self.taskCfg.data) do
    local conditions = v.conditions[taskType]
    if conditions then
      table.insert(retTable, v)
    end
  end
  return retTable
end

function mgr:saveRewardQualityInfo()
  local itemInfo = {}
  for i, v in ipairs(self.noticeModeExchangeInfo) do
    local awards = v.awards
    for _, award in ipairs(awards) do
      itemInfo[tonumber(award.rewardId)] = award
    end
  end
  self.noticeModeItemInfo = itemInfo
end

function mgr:GetItemQuality(itemId)
  local itemId = itemId and tonumber(itemId) or -1
  if not self.noticeModeItemInfo then
    return 2
  end
  if not self.noticeModeItemInfo[itemId] then
    return
  end
  return self.noticeModeItemInfo[itemId].quality
end

function mgr:OpenRewardView(param)
  print("Open reward view ")
  local uiMgr = GetInst("MiniUIManager")
  uiMgr:OpenUI("get-rewards", "miniui/miniworld/activity_commonCompetition_main", "CompetitionRewardAutoGen", param)
end

function mgr:CloseRewardView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("CompetitionRewardAutoGen")
end

function mgr:onGetTaskGift(eventName, param)
  self.taskGiftData = param
  local num = 0
  if param.data then
    for i, info in pairs(param.data) do
      local giftInfo = TaskGiftIds[TaskType.worldCub]
      if tonumber(i) == giftInfo[1] then
        for _, v in pairs(info) do
          num = num + v.num
        end
      end
    end
  end
  return num
end

function mgr:ShowPopMsg(title, content)
  local uiMgr = GetInst("MiniUIManager")
  local param = {title = title, content = content}
  uiMgr:OpenUI("popUpNotification", "miniui/miniworld/activity_commonCompetition_main", "CompetitionPopMsgAutoGen", param)
end

function mgr:ClosePopMsg()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("CompetitionPopMsgAutoGen")
end

function mgr:SetSortTaskCfg(taskData)
  self.sortTaskCfg = taskData
end

function mgr:GetSortTaskCfg(index)
  return self.sortTaskCfg[index] or {}
end

function mgr:getTaskStatueById(taskId)
  if not self.taskStatusData then
    return
  end
  for i, v in ipairs(self.taskStatusData.data) do
    if v.task_id == taskId then
      return v
    end
  end
end

if not _G.CompetitionLotteryMgr then
  _G.CompetitionLotteryMgr = mgr:GetInst()
end
