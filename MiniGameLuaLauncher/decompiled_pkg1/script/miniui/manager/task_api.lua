local TaskApi = Class("TaskApi")
local hasRegEvent = false

function TaskApi:SortTask(taskCfgTable, taskStatus)
  local tempCfg = {}
  local completeTask = self:getStatusTaskByStatus(taskCfgTable, taskStatus, TaskStatueTreasureEnum.TaskCompleted)
  local receivedTask = self:getStatusTaskByStatus(taskCfgTable, taskStatus, TaskStatueTreasureEnum.TaskReceived)
  local getRewardedTask = self:getStatusTaskByStatus(taskCfgTable, taskStatus, TaskStatueTreasureEnum.TaskRewardReceived)
  for i, v in ipairs(completeTask) do
    table.insert(tempCfg, v)
  end
  for i, v in ipairs(receivedTask) do
    table.insert(tempCfg, v)
  end
  for i, v in ipairs(getRewardedTask) do
    table.insert(tempCfg, v)
  end
  return tempCfg
end

function TaskApi:getStatusTaskByStatus(taskCfgTable, taskStatus, status)
  local ret = {}
  for _, cfg in ipairs(taskCfgTable) do
    local statusInfo = self:GetTasksStatus(cfg.task_id, taskStatus)
    if statusInfo.task_status == status then
      table.insert(ret, cfg)
    end
  end
  table.sort(ret, function(a, b)
    if a.order_by ~= b.order_by then
      return a.order_by < b.order_by
    end
    return a.task_id > b.task_id
  end)
  return ret
end

function TaskApi:GetTaskProcess(taskStatus)
  for _, info in pairs(taskStatus.progress) do
    for _, value in pairs(info) do
      return value
    end
  end
end

function TaskApi:GetTaskLimitType(taskCfg)
  for _, taskInfo in pairs(taskCfg.conditions) do
    for itemId, value in pairs(taskInfo) do
      return value.calculation_type
    end
  end
end

function TaskApi:GetTaskConditionLimit(taskCfg)
  for _, taskInfo in pairs(taskCfg.conditions) do
    for itemId, value in pairs(taskInfo) do
      return value.condition_value
    end
  end
end

function TaskApi:SetRegisterInfo(taskType, taskCaller)
  self.taskType = taskType
  self.taskCaller = taskCaller
end

function TaskApi:RegisterEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. self.taskType, callback, self.taskCaller)
end

function TaskApi:UnRegisterEvent(eventName)
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(eventName .. "_" .. self.taskType, nil, self.taskCaller)
end

function TaskApi:getTaskCfgById(taskId, msgType)
  local currentMsgType = msgType
  for i, v in ipairs(taskService.taskCfgData[currentMsgType].data) do
    if v.task_id == taskId then
      return v
    end
  end
end

function TaskApi:GetTasksStatus(taskId, taskStatus, taskType)
  if (not taskStatus or not taskStatus.data) and taskType then
    taskStatus = taskService.taskTypeStatus[taskType]
  end
  if not taskStatus or not taskStatus.data then
    return {}
  end
  for i, v in ipairs(taskStatus.data) do
    if tonumber(v.task_id) == tonumber(taskId) then
      return v
    end
  end
end

function TaskApi:InvokeTriggerTasks(taskInfos)
  MiniLog("InvokeTriggerTasks", table2json(taskInfos))
  taskService:CreateTaskSendMsg("all")
  for i, v in ipairs(taskInfos) do
    local condition_type = v.condition_type
    local condition_id = v.condition_id
    local condition_id_value = v.condition_id_value
    taskService:SetTriggerTask(condition_type, condition_id, condition_id_value)
  end
  taskService:SendTaskMsg()
end

function TaskApi:SetRefreshAction(taskAction)
  if not taskService.taskTypeStatus then
    return
  end
  if not self.refreshAction then
    self.refreshAction = {}
    self.refreshSetTime = os.time()
  end
  self.refreshAction[taskAction] = true
end

function TaskApi:StartRefresh()
  if self.isWaitingRefresh then
    return
  end
  self.refreshAccount = AccountManager:getUin()
  threadpool:work(function()
    self.isWaitingRefresh = true
    local refreshStatusList = {}
    threadpool:wait(1)
    for taskAction, _ in pairs(self.refreshAction) do
      self:GetRefreshList(taskAction, refreshStatusList)
    end
    self.refreshAction = {}
    self.isWaitingRefresh = false
    for taskType, taskStatus in pairs(refreshStatusList) do
      if taskService.taskTypeStatus[taskType] then
        if AccountManager:getUin() ~= self.refreshAccount then
          return
        end
        taskService:CreateTaskSendMsg(taskType)
        taskService:SetGetTaskStatue(taskStatus)
        taskService:SendTaskMsg()
        threadpool:wait(0.1)
      end
    end
  end)
end

function TaskApi:GetRefreshList(taskAction, refreshStatusList)
  if taskService.taskTypeStatus then
    for taskType, taskStatus in pairs(taskService.taskTypeStatus) do
      for i, v in pairs(taskStatus.data) do
        if v.progress[tostring(taskAction)] and v.task_status == TaskStatueTreasureEnum.TaskReceived then
          if not refreshStatusList[taskType] then
            refreshStatusList[taskType] = {}
          end
          table.insert(refreshStatusList[taskType], v.task_id)
        end
      end
    end
  end
end

function TaskApi:RegServerTask()
  if hasRegEvent then
    return
  end
  hasRegEvent = true
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MiniLobby_On_Switch_Account, self.OnSwitchAccount, self)
end

function TaskApi:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == GameEventType.MiniCoinChange then
    self:SetRefreshAction(UserTaskReportType.UserTaskReportType_RechargeNew)
    self:SetRefreshAction(UserTaskReportType.UserTaskReportType_RechargeNew1)
    self:SetRefreshAction(UserTaskReportType.UserTaskReportType_CostCoin)
    self:SetRefreshAction(UserTaskReportType.UserTaskReportType_RechargeOnce)
    self:StartRefresh()
  elseif eventName == GameEventType.MiniBeanChange then
    self:SetRefreshAction(UserTaskReportType.UserTaskReportType_RechargeNew)
    self:SetRefreshAction(UserTaskReportType.UserTaskReportType_RechargeNew1)
    self:SetRefreshAction(UserTaskReportType.UserTaskReportType_CostCoin)
    self:SetRefreshAction(UserTaskReportType.UserTaskReportType_RechargeOnce)
    self:StartRefresh()
  end
end

function TaskApi:OnSwitchAccount()
  taskService:OnSwitchAccount()
end

function TaskApi:GetServerReturnByDynamic(dynamicConfigs)
  local task_list = {}
  local white_list = {}
  local ret = {
    code = 0,
    data = {task_list = task_list, white_list = white_list},
    msg = "\230\136\144\229\138\159"
  }
  for _, dynamicConfig in ipairs(dynamicConfigs) do
    local taskTable = self:DynamicToConfig(dynamicConfig)
    for _, taskItem in ipairs(taskTable) do
      table.insert(task_list, taskItem)
    end
  end
  for i, dynamicConfig in ipairs(dynamicConfigs) do
    local groupId, whiteInfo = self:GetWhiteListFromConfig(dynamicConfig.basicConfig)
    white_list[tostring(groupId)] = whiteInfo
  end
  return ret
end

function TaskApi:DynamicToConfig(dynamicConfig)
  local task_list = {}
  local task_group_s2c = self:GetDynamicTaskGroup(dynamicConfig.basicConfig)
  for i, v in ipairs(dynamicConfig.itemConfig) do
    local taskItem = self:GetTaskItem(v, task_group_s2c)
    table.insert(task_list, taskItem)
  end
  return task_list
end

function TaskApi:GetTaskItem(itemConfig, task_group_s2c)
  local configItem = {
    task_id = itemConfig.itemId,
    task_title = self:GetTaskItemTitle(itemConfig),
    gifts = self:GetGiftFromDynamic(itemConfig),
    task_group_s2c = task_group_s2c,
    conditions = self:GetTaskConditionByConfig(itemConfig),
    action = {
      action_go = itemConfig.jumpPosition,
      action_value = itemConfig.jumpPositionId
    },
    order_by = itemConfig.displayOrder,
    show_in_list = itemConfig.showInList == 1,
    task_limit = {
      time_limit = {
        end_time = itemConfig.basicCondition.timestampEnd,
        start_time = itemConfig.basicCondition.timestampStart,
        close_time = itemConfig.timestampClose,
        local_time_switch = itemConfig.basicCondition.localTimeSwitch == 1
      }
    }
  }
  return configItem
end

function TaskApi:GetWhiteListFromConfig(basicConfig)
  return basicConfig.id, {
    Whitelist = basicConfig.whitelist,
    WhiteListStatus = basicConfig.whiteListStatus
  }
end

function TaskApi:GetGiftFromDynamic(itemConfig)
  local giftTable = {}
  for i, v in ipairs(itemConfig.awards) do
    local giftItem = {
      id = v.awardId,
      num = v.quantity,
      expired_time = v.timeExpire,
      save_call = v.saveCall,
      type = v.awardTypeId
    }
    table.insert(giftTable, giftItem)
  end
  return giftTable
end

function TaskApi:GetTaskItemTitle(itemConfig)
  local langDesc = itemConfig.langsDesc
  local ret = {}
  if langDesc then
    for i, v in pairs(langDesc) do
      local langItem = {
        default_desc = itemConfig.defaultLangDesc,
        languageId = i,
        desc = v
      }
      table.insert(ret, langItem)
    end
  end
  if #ret == 0 then
    table.insert(ret, {
      default_desc = itemConfig.defaultLangDesc,
      languageId = -1,
      desc = nil
    })
  end
  return ret
end

function TaskApi:GetDynamicTaskGroup(basicConfig)
  local groupInfo = {}
  groupInfo.task_group_name = basicConfig.taskName
  groupInfo.task_group_desc = basicConfig.taskDesc
  groupInfo.task_group_id = basicConfig.id
  groupInfo.order_by = nil
  groupInfo.lang_config = basicConfig.langConfig
  return groupInfo
end

function TaskApi:GetTaskConditionByConfig(itemConfig)
  local ret = {}
  local condition = itemConfig.conditions
  for i, v in ipairs(condition) do
    ret[tostring(v.conditionTypeId)] = {
      [tostring(v.relateId)] = {
        calculation_type = v.calculation_type or 0,
        condition_value = v.quantity or 0
      }
    }
  end
  return ret
end

if not _G.TaskApi then
  _G.TaskApi = TaskApi.new()
end
