local taskService = Class("taskService")
local currentGetTaskRewardID = 0
local getMsgType
local g_generateCommonParamForServer = httpServer.g_generateCommonParamForServer
local oldLog = MiniLog

local function MiniLog(...)
  if GetClientInfo():getApiId() ~= 999 then
    return
  end
  oldLog(...)
end

local function getCallerWhitMyFunc(func, reqType)
  local activityTreasureService = _G.taskService
  return function(...)
    func(activityTreasureService, (...), reqType)
  end
end

function taskService:Init()
  self.taskUrl = UrlPath:GetAddress(UrlPathConf.TreasureTask)
  self.taskKey = IModuleConf:getString("", "MarketActivity.TaskKey")
  RegistMsgCode(SystemEnum.TaskService, nil, taskErrorCode)
end

function taskService:CreateTaskSendMsg(taskParam)
  self.taskParam = taskParam
  local scene_info = {
    scene_id = "",
    card_id = "",
    comp_id = "",
    event_code = "",
    cid_type = "",
    cid = ""
  }
  self.TreasureTaskMsg = {
    common_param = g_generateCommonParamForServer(scene_info, "", ""),
    actions = {}
  }
end

function taskService:SetGetTaskCfg()
  local actions = self.TreasureTaskMsg.actions
  actions.GetCfgTasks = {
    activity_name = self.taskParam
  }
end

function taskService:SetGetTaskStatue(ids)
  local actions = self.TreasureTaskMsg.actions
  actions.GetTasksStatus = {
    task_ids = ids,
    activity_name = self.taskParam,
    version = "v1"
  }
end

function taskService:SetGetGiftInfo()
  local giftIds = TaskGiftIds[self.taskParam] or {}
  if #giftIds == 0 then
    return
  end
  local actions = self.TreasureTaskMsg.actions
  actions.GetGiftsInfo = {
    gift_ids = giftIds,
    activity_name = self.taskParam
  }
end

function taskService:SetGetGiftInfoByIds(giftIds)
  if #giftIds == 0 then
    return
  end
  local actions = self.TreasureTaskMsg.actions
  actions.GetGiftsInfo = {
    gift_ids = giftIds,
    activity_name = self.taskParam
  }
end

function taskService:SetReceiveGift(taskId)
  local actions = self.TreasureTaskMsg.actions
  actions.ReceiveGifts = {
    task_id = taskId,
    nick_name = AccountManager:getNickName()
  }
  currentGetTaskRewardID = taskId
end

function taskService:SetReceiveGiftList(taskList)
  self:SetReceiveGiftListV2(taskList)
end

function taskService:SetReceiveGiftListV2(taskList)
  local actions = self.TreasureTaskMsg.actions
  actions.ReceiveGiftsBatchV2 = {
    task_id_list = taskList,
    nick_name = AccountManager:getNickName()
  }
  currentGetTaskRewardID = taskList
end

function taskService:SetTriggerTask(taskType, taskItemId, taskValue)
  local actions = self.TreasureTaskMsg.actions
  if not actions.TriggerTask or not actions.TriggerTask.target then
    actions.TriggerTask = {
      target = {}
    }
  end
  actions.TriggerTask.target[tostring(taskType)] = {
    [tostring(taskItemId)] = taskValue
  }
end

function taskService:SendTaskMsg()
  local configRet
  if self.TreasureTaskMsg and self.TreasureTaskMsg.actions and self.TreasureTaskMsg.actions.GetCfgTasks then
    local retTable = self:GetDynamicTaskCfg()
    configRet = TaskApi:GetServerReturnByDynamic(retTable)
    self.TreasureTaskMsg.actions.GetCfgTasks = nil
  end
  if not self.TreasureTaskMsg or not next(self.TreasureTaskMsg.actions) then
    if configRet then
      getMsgType = self.taskParam
      self:OnGetTaskCfg(configRet)
    end
    print("ERROR: \232\175\183\229\133\136\232\174\190\231\189\174\232\166\129\229\143\145\233\128\129\231\154\132\230\182\136\230\129\175")
    return
  end
  if self.TreasureTaskMsg.actions.ReceiveGifts or self.TreasureTaskMsg.actions.ReceiveGiftsBatch or self.TreasureTaskMsg.actions.ReceiveGiftsBatchV2 then
    ShowNoTransparentLoadLoop()
  end
  MiniLog("req Task msg is ", table2json(self.TreasureTaskMsg))
  local reqType = self.taskParam
  local regTime
  if AccountManager.get_account_create_time then
    regTime = "uin_ts: " .. AccountManager.get_account_create_time()
  end
  local userData = {
    reqTaskActions = self.TreasureTaskMsg.actions,
    taskParam = reqType
  }
  ns_http.func.rpc_sort_md5_do_post(self.taskUrl, getCallerWhitMyFunc(self.OnGetTaskMsg, userData), self.taskKey, table2json(self.TreasureTaskMsg), true, nil, nil, nil, regTime)
  self.TreasureTaskMsg = nil
  if configRet then
    getMsgType = self.taskParam
    self:OnGetTaskCfg(configRet)
  end
end

function taskService:GetDynamicTaskCfg()
  local taskCfg = deep_copy_table(ConfigLoaderMgr:GetConfig(DynamicConfigName.task_list))
  local canAddTask = {}
  if not taskCfg then
    return {}
  end
  for i, v in ipairs(taskCfg) do
    if CanViewNoticeService:checkCanAdd(v.basicConfig, DynamicConfigName.task_list) then
      self:CheckGroupConfig(v)
      table.insert(canAddTask, v)
    end
  end
  local retTable = {}
  for i, v in ipairs(canAddTask) do
    local typeId = TaskName2TypeID[self.taskParam]
    if v.basicConfig.basicCondition.taskTypeId == typeId then
      table.insert(retTable, v)
    end
  end
  return retTable
end

function taskService:CheckGroupConfig(groupTask)
  local retTable = {}
  local isWhiteListTask = CanViewNoticeService:checkWhiteList(groupTask.basicConfig)
  for i, v in ipairs(groupTask.itemConfig) do
    if isWhiteListTask then
      if CanViewNoticeService:checkCanAddWithOutTime(v, DynamicConfigName.task_list) then
        table.insert(retTable, v)
      end
    elseif CanViewNoticeService:checkCanAdd(v, DynamicConfigName.task_list) then
      table.insert(retTable, v)
    end
  end
  groupTask.itemConfig = retTable
end

function taskService:RefreshTaskStatus(taskParam)
  self:CreateTaskSendMsg(taskParam)
  self:SetGetTaskCfg()
  if getMsgType ~= TaskType.socialevent then
    self:SetGetGiftInfo()
  end
  self:SendTaskMsg()
end

function taskService:OnGetTaskMsg(msg, userData)
  local taskParam = userData.taskParam
  local reqTaskActions = userData.reqTaskActions
  MiniLog("taskService:OnGetTaskMsg msg ", taskParam, msg)
  getMsgType = taskParam
  local tableMsg = json2table(msg)
  if tableMsg.code == ErrorCode.OK then
    if tableMsg.data.GetCfgTasks then
      self:OnGetTaskCfg(tableMsg.data.GetCfgTasks)
    end
    if tableMsg.data.GetTasksStatus then
      self:OnGetTaskStatus(tableMsg.data.GetTasksStatus)
      if tableMsg.data.GetTasksStatus.code ~= ErrorCode.OK then
        self:DispatchEvent(EnumGameEvent.TaskService_Fail .. "_" .. EnumGameEvent.TaskService_GetTaskStatus, tableMsg)
      end
    end
    if tableMsg.data.TriggerTask then
      self:OnGetTaskTrigger(tableMsg.data.TriggerTask)
    end
    if tableMsg.data.GetGiftsInfo then
      self:OnGetTaskGift(tableMsg.data.GetGiftsInfo)
    end
    if tableMsg.data.ReceiveGifts then
      HideNoTransparentLoadLoop()
      self:OnGetReceiveGift(tableMsg.data.ReceiveGifts)
      if tableMsg.data.ReceiveGifts.code ~= ErrorCode.OK then
        self:DispatchEvent(EnumGameEvent.TaskService_Fail .. "_" .. EnumGameEvent.TaskService_GetReceiveGifts, tableMsg)
      end
    end
    if tableMsg.data.ReceiveGiftsBatch then
      HideNoTransparentLoadLoop()
      self:OnGetReceiveGiftsBatch(tableMsg.data.ReceiveGiftsBatch)
    end
    if tableMsg.data.ReceiveGiftsBatchV2 then
      HideNoTransparentLoadLoop()
      self:OnGetReceiveGiftsBatchV2(tableMsg.data.ReceiveGiftsBatchV2)
    end
  else
    local failEventName = EnumGameEvent.TaskService_Fail
    if not reqTaskActions then
      return
    end
    if reqTaskActions.GetCfgTasks then
      failEventName = EnumGameEvent.TaskService_Fail .. "_" .. EnumGameEvent.TaskService_GetTaskCfg
    elseif reqTaskActions.GetTasksStatus then
      failEventName = EnumGameEvent.TaskService_Fail .. "_" .. EnumGameEvent.TaskService_GetTaskStatus
    elseif reqTaskActions.GetGiftsInfo then
      failEventName = EnumGameEvent.TaskService_Fail .. "_" .. EnumGameEvent.TaskService_GetGiftState
    elseif reqTaskActions.ReceiveGifts then
      failEventName = EnumGameEvent.TaskService_Fail .. "_" .. EnumGameEvent.TaskService_GetReceiveGifts
    elseif reqTaskActions.ReceiveGiftsBatchV2 then
      failEventName = EnumGameEvent.TaskService_Fail .. "_" .. EnumGameEvent.TaskService_GetReceiveGifts
    end
    self:DispatchEvent(failEventName, tableMsg)
  end
end

function taskService:OnGetTaskCfg(msg)
  MiniLog("taskService OnGetTaskCfg", table2json(msg))
  if msg.code == ErrorCode.OK then
    self:OnGetTaskCfgDeal(msg)
    self:DispatchEvent(EnumGameEvent.TaskService_GetTaskCfg, msg)
  else
    if msg.code == 3203 and getMsgType == TaskType.benefits then
      return
    end
    self:OnGetErrorMsg(msg)
  end
end

function taskService:OnGetTaskStatus(msg)
  if msg.code == ErrorCode.OK then
    self:OnGetTaskStatueDeal(msg)
    self:DispatchEvent(EnumGameEvent.TaskService_GetTaskStatus, self.taskTypeStatus[getMsgType])
  else
    self:OnGetErrorMsg(msg)
  end
end

function taskService:OnGetTaskTrigger(msg)
  if msg.code == ErrorCode.OK or msg.code == 3209 and msg.data then
    self:dispatchTriggerTaskInfo(msg)
  elseif msg.code == 3209 and not msg.data then
  else
    self:OnGetErrorMsg(msg)
  end
end

function taskService:OnGetReceiveGiftsBatch(msg)
  if msg.code == ErrorCode.OK then
    local retData = {}
    for i, task in pairs(msg.data) do
      for i, v in ipairs(task.data) do
        table.insert(retData, v)
      end
    end
    msg.data = retData
    self:OnGetReceiveGift(msg)
  else
    self:OnGetErrorMsg(msg)
  end
end

function taskService:OnGetReceiveGiftsBatchV2(msg)
  if msg.code ~= ErrorCode.OK then
    self:OnGetErrorMsg(msg)
  else
    self:DispatchEvent(EnumGameEvent.TaskService_GetReceiveGifts, msg)
  end
  self:RefreshTaskStatus(getMsgType)
end

function taskService:OnGetTaskGift(msg)
  if msg.code == ErrorCode.OK then
    self:DispatchEvent(EnumGameEvent.TaskService_GetGiftState, msg)
  elseif msg.code == 3701 then
    msg.code = 0
    msg.data = {}
    if not getMsgType then
      return
    end
    local giftIds = TaskGiftIds[getMsgType] or {}
    for _, id in pairs(giftIds) do
      msg.data[id] = {
        {num = 0}
      }
    end
    self:DispatchEvent(EnumGameEvent.TaskService_GetGiftState, msg)
  else
    self:OnGetErrorMsg(msg)
  end
end

function taskService:OnGetReceiveGift(msg)
  if msg.code ~= ErrorCode.OK then
    self:OnGetErrorMsg(msg)
  else
    self:DispatchEvent(EnumGameEvent.TaskService_GetReceiveGifts, msg)
  end
  if getMsgType == TaskType.timeLimitRecharge and msg.code == 3203 then
    local errorTip = GetS(55464)
    ShowGameTips(errorTip)
  end
  self:RefreshTaskStatus(getMsgType)
end

function taskService:DispatchEvent(eventName, msg)
  local eventMgr = GetInst("eventMgr")
  if msg.data then
    local dispatchEventName = eventName .. "_" .. getMsgType
    eventMgr:dispatch(dispatchEventName, msg)
  end
end

function taskService:OnGetErrorMsg(msg)
  local errorTip = msg.code
  ShowMsgCodeTips(SystemEnum.TaskService, errorTip, {addCode = true})
end

function taskService:OnGetTaskCfgDeal(msg)
  local msgData = msg.data
  if not msgData.task_list then
    return
  end
  MiniLog("OnGetTaskCfgDeal start")
  for i = #msgData.task_list, 1, -1 do
    local cfg = msgData.task_list[i]
    if not self:CheckWhiteList(cfg, msgData.white_list) then
      table.remove(msgData.task_list, i)
      i = i - 1
    else
      self:DealCfgInfo(cfg)
    end
  end
  msg.data = msg.data.task_list
  MiniLog("OnGetTaskCfgDeal check complete")
  if not self.taskCfgData then
    self.taskCfgData = {}
  end
  self:RemoveNotShowTask(msg)
  if not msg.data or #msg.data == 0 then
    return
  end
  self.taskCfgData[getMsgType] = msg
  local reqStatueIdTable = {}
  if getMsgType ~= TaskType.timeLimitRecharge then
    for i, taskCfg in ipairs(msg.data) do
      table.insert(reqStatueIdTable, taskCfg.task_id)
    end
  else
    local ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
    for _, entryGroup in pairs(ActivityTimeLimitRechargeManager.entryGroupInfo) do
      for i, taskCfg in pairs(entryGroup) do
        if taskCfg.itemConfig then
          for i, itemCfg in pairs(taskCfg.itemConfig) do
            table.insert(reqStatueIdTable, itemCfg.itemId)
          end
        end
      end
    end
  end
  self:CreateTaskSendMsg(getMsgType)
  self:SetGetTaskStatue(reqStatueIdTable)
  self:SendTaskMsg()
end

function taskService:CheckWhiteList(cfg, writeList_info)
  local uin = AccountManager:getUin() or get_default_uin()
  if writeList_info then
    local groupId = cfg.task_group_s2c.task_group_id
    local writeListCfg = writeList_info[tostring(groupId)]
    if tonumber(writeListCfg.WhiteListStatus) == 1 then
      if not writeListCfg.Whitelist then
        return false
      end
      for i, v in ipairs(writeListCfg.Whitelist) do
        if v == uin then
          return true
        end
      end
      return false
    end
  end
  return true
end

function taskService:DealCfgInfo(cfg)
  local titleInfo = cfg.task_title
  if not titleInfo then
    return
  end
  local defaultDes = ""
  for i, v in ipairs(titleInfo) do
    if v.default_desc and v.default_desc ~= "" then
      defaultDes = v.default_desc
    end
    if tonumber(v.languageId) == tonumber(get_game_lang()) then
      if v.desc == nil or v.desc == " " then
        MiniLog("v.desc is nil", table2json(v))
      end
      cfg.task_title = v.desc
      return
    end
  end
  if defaultDes == nil or defaultDes == "" then
    MiniLog("v.desc is nil", table2json(titleInfo))
  end
  cfg.task_title = defaultDes
end

function taskService:RemoveNotShowTask(msg)
  for i = #msg.data, 1, -1 do
    local taskCfg = msg.data[i]
    if not taskCfg.show_in_list then
      table.remove(self.taskCfgData[getMsgType].data, i)
    end
  end
end

function taskService:OnGetTaskStatueDeal(msg)
  self:SaveTaskStatusInfo(msg)
  self.taskStatusData = self.taskTypeStatus[getMsgType]
  self:regTask()
end

function taskService:SaveTaskStatusInfo(msg)
  if not self.taskTypeStatus then
    self.taskTypeStatus = {}
  end
  if not self.taskTypeStatus[getMsgType] then
    self.taskTypeStatus[getMsgType] = msg
  else
    local statusTable = {}
    for i, v in ipairs(msg.data) do
      statusTable[v.task_id] = {info = v, hasStatus = false}
    end
    for i, v in ipairs(self.taskTypeStatus[getMsgType].data) do
      if statusTable[v.task_id] then
        self.taskTypeStatus[getMsgType].data[i] = statusTable[v.task_id].info
        statusTable[v.task_id].hasStatus = true
      end
    end
    for i, v in pairs(statusTable) do
      if not v.hasStatus then
        table.insert(self.taskTypeStatus[getMsgType].data, v.info)
      end
    end
  end
end

function taskService:regTask()
  for i, taskInfo in ipairs(self.taskStatusData.data) do
    if taskInfo.task_status == TaskStatueTreasureEnum.TaskReceived then
      for conditionsType, conditions in pairs(taskInfo.progress) do
        for conditionsId, progress in pairs(conditions) do
          local taskCfg = TaskApi:getTaskCfgById(taskInfo.task_id, getMsgType)
          local taskAction = {}
          
          function taskAction.callback(...)
            self:onTriggerTask(...)
          end
          
          taskAction.regStr = getMsgType
          taskAction.taskId = taskInfo.task_id
          taskAction.extParam = getMsgType
          taskAction.triggerType = TaskApi:GetTaskLimitType(taskCfg)
          if tonumber(conditionsType) then
            conditionsType = tonumber(conditionsType)
          end
          if tonumber(conditionsId) then
            conditionsId = tonumber(conditionsId)
          end
          MiniLog("reg task ", conditionsType, conditionsId)
          UserTaskTriggerManager:RegUserTask(conditionsType, conditionsId, taskAction)
        end
      end
    end
  end
end

function taskService:onTriggerTask(taskInfo, taskValue, taskAction)
  self:CreateTaskSendMsg(taskAction.extParam)
  self:SetTriggerTask(taskInfo.condition_type, taskInfo.condition_id, taskValue.condition_id_value)
  self:SendTaskMsg()
end

function taskService:OnSwitchAccount()
  self.taskTypeStatus = {}
end

function taskService:dispatchTriggerTaskInfo(msg)
  self:DispatchEvent(EnumGameEvent.TaskService_GetTaskTrigger, msg)
  local changeStatueTable = {}
  for i, v in ipairs(msg.data) do
    changeStatueTable[tonumber(v.task_id)] = v
  end
  local changeTypeTable = {}
  for taskType, taskStatus in pairs(self.taskTypeStatus) do
    for taskIndex, taskStatue in ipairs(taskStatus.data) do
      if changeStatueTable[tonumber(taskStatue.task_id)] then
        taskStatus.data[taskIndex] = changeStatueTable[tonumber(taskStatue.task_id)]
        changeTypeTable[taskType] = true
      end
    end
  end
  for taskType, _ in pairs(changeTypeTable) do
    getMsgType = taskType
    self.taskStatusData = self.taskTypeStatus[taskType]
    self:regTask()
    self:DispatchEvent(EnumGameEvent.TaskService_GetTaskStatus, self.taskStatusData)
  end
end

if not _G.taskService then
  _G.taskService = taskService.new()
end
