function DebugRechargeActivityPrint(text, ...)
  MiniLog("r_activity " .. text, ...)
end

function DebugRechargeActivityToast(text)
end

_G.gb_EnumActivityRecharge = {
  Report = {
    Button_state = {
      Error = -1,
      DoTask = 1,
      GetAward = 2
    }
  }
}
local ActivityTimeLimitRechargeManager = Class("ActivityTimeLimitRechargeManager")
local instance

function ActivityTimeLimitRechargeManager:GetInst()
  if instance == nil then
    instance = ClassList.ActivityTimeLimitRechargeManager.instance()
  end
  return instance
end

function ActivityTimeLimitRechargeManager:Init()
  if self.isInit then
    return
  end
  self.isInit = true
  self.viewConfig = {}
  self.data = {}
end

function ActivityTimeLimitRechargeManager:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function ActivityTimeLimitRechargeManager:pullCommonMainConfigs_ForReward(callback)
  if not self.hasRigTaskEvent then
    self.hasRigTaskEvent = true
    self:addEventListener()
  end
  taskService:CreateTaskSendMsg(TaskType.timeLimitRecharge)
  self:getDynamicTask()
  taskService:SetGetTaskCfg()
  taskService:SetGetGiftInfo()
  taskService:SendTaskMsg()
end

function ActivityTimeLimitRechargeManager:getDynamicTask(callback)
  taskService.taskParam = TaskType.timeLimitRecharge
  local ret = {
    code = 200,
    data = {}
  }
  local retList = taskService:GetDynamicTaskCfg()
  self:sortByDisplayOrder(retList)
  ret.data.list = retList
  self.viewConfig = {}
  self.viewConfig.list = retList
  self:filterTaskByGroup()
  self:filterShowData()
  if callback then
    callback(ret, retList)
  end
end

function ActivityTimeLimitRechargeManager:filterTaskByGroup()
  self.showGroupInfo = {}
  for i, activityCfg in ipairs(self.viewConfig.list) do
    self.showGroupInfo[activityCfg.basicConfig.id] = activityCfg
  end
end

function ActivityTimeLimitRechargeManager:filterShowData()
  self.entryGroupInfo = {}
  for i, v in ipairs(CanViewActivity.canUseCfg) do
    local entryTaskGroup = {}
    local cfg = v.activityCfg
    local linkCode = CanViewActivity:GetCfgId(cfg)
    local linkUrl = CanViewActivity:GetCfgJumpUrl(cfg)
    if tonumber(linkCode) == CanViewEntryType.LimitRecharge and linkUrl ~= "" then
      local tempGroupIdTable = string.split(linkUrl, ",")
      for i, groupId in ipairs(tempGroupIdTable) do
        entryTaskGroup[tonumber(groupId)] = deep_copy_table(self.showGroupInfo[tonumber(groupId)])
      end
    end
    self.entryGroupInfo[cfg.id] = entryTaskGroup
  end
  for i, v in pairs(self.entryGroupInfo) do
    if not next(v) then
      self.entryGroupInfo[i] = nil
    end
  end
end

function ActivityTimeLimitRechargeManager:checkItemConfig(oneActivityCfg)
  local retItems = {}
  for i, v in ipairs(oneActivityCfg.itemConfig) do
    if self:checkActivityBasicConditionOK(v.basicCondition) then
      table.insert(retItems, v)
    end
  end
  oneActivityCfg.itemConfig = retItems
end

function ActivityTimeLimitRechargeManager:checkActivityBasicConditionOK(basicCondition, itemName)
  if not basicCondition then
    DebugRechargeActivityPrint("checkActivityBasicCondition not OK not basicCondition")
    return false
  end
  if basicCondition.taskTypeId ~= 7 then
    DebugRechargeActivityPrint("checkActivityBasicCondition not OK basicCondition.taskTypeId", basicCondition.taskTypeId)
    return false
  end
  return CanViewNoticeService:checkCanAdd({basicCondition = basicCondition}, DynamicConfigName.task_list)
end

function ActivityTimeLimitRechargeManager:GetActivityIDString()
  if self.viewConfig.list and type(self.viewConfig.list) == "table" and #self.viewConfig.list > 0 then
    local fullStr = ""
    for index, value in ipairs(self.viewConfig.list) do
      local taskGroupID = value.basicConfig and value.basicConfig.id
      if 2 <= index then
        fullStr = fullStr .. "#"
      end
      fullStr = fullStr .. tostring(taskGroupID)
    end
    return fullStr
  end
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeManager:GetActivityIDString no self.viewConfig.list or num = 0")
  return ""
end

function ActivityTimeLimitRechargeManager:GetActivityMaxID()
  local maxid = 0
  if self.viewConfig.list and type(self.viewConfig.list) == "table" and 0 < #self.viewConfig.list then
    for index, value in ipairs(self.viewConfig.list) do
      local taskGroupID = value.basicConfig and value.basicConfig.id
      if maxid < taskGroupID then
        maxid = taskGroupID
      end
    end
    return maxid
  end
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeManager:GetActivityMaxID no self.viewConfig.list or num = 0")
  return 0
end

function ActivityTimeLimitRechargeManager:convertTimeToStamp(strDate)
  local _, _, y, m, d, _hour, _min, _sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  return timestamp
end

function ActivityTimeLimitRechargeManager:strConvertToUnixTime(strTime, timeType)
  local unix_time = self:convertTimeToStamp(strTime)
  if timeType == 0 then
    unix_time = unix_time + GameZoneCsv:getTimeZone(get_game_country()) * 60
  end
  return unix_time
end

function ActivityTimeLimitRechargeManager:timeConvertToUnixTime(utcTime)
  local my_time = utcTime + GameZoneCsv:getTimeZone(get_game_country()) * 60
  return my_time
end

function ActivityTimeLimitRechargeManager:sortByDisplayOrder(activityList)
  table.sort(activityList, function(va, vb)
    local tagOrder_a = va.basicConfig and va.basicConfig.showStyleConfig and va.basicConfig.showStyleConfig.tagOrder
    local tagOrder_b = vb.basicConfig and vb.basicConfig.showStyleConfig and vb.basicConfig.showStyleConfig.tagOrder
    if not tagOrder_a then
      return true
    end
    if not tagOrder_b then
      return false
    end
    return tagOrder_a < tagOrder_b
  end)
end

function ActivityTimeLimitRechargeManager:generateReqParam(ip, uid)
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  local reqParam = {
    channel = GetClientInfo():getApiId() or "nil",
    country = get_game_country() or "nil",
    pageNum = 1,
    pageSize = 50,
    version = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil",
    uid = uid,
    ip = ip
  }
  if isTest then
    reqParam.country = "JP"
    reqParam.channel = "0.59.8"
    reqParam.uid = 1000055435
  end
  local country = reqParam.country
  if country then
    local index_ = string.find(country, "_")
    if index_ then
      country = string.sub(country, 1, index_ - 1)
    end
  end
  reqParam.country = country
  return reqParam
end

function ActivityTimeLimitRechargeManager:ClearUserData()
  self.viewConfig = {}
end

function ActivityTimeLimitRechargeManager:ViewConfigLoadFinish()
  if self.viewConfig.list and type(self.viewConfig.list) == "table" and #self.viewConfig.list > 0 then
    return true
  end
  return false
end

function ActivityTimeLimitRechargeManager:GetViewConfig()
  return self.viewConfig
end

local activityName = "commercializationevent"

function ActivityTimeLimitRechargeManager:GetTaskInfo()
  if not self.viewConfig then
    DebugRechargeActivityPrint("GetTaskInfo not viewConfig")
    return
  end
  if self.viewConfig.list and type(self.viewConfig.list) == "table" then
    if #self.viewConfig.list > 0 then
      taskService:RefreshTaskStatus(activityName)
    else
      DebugRechargeActivityPrint("GetTaskInfo #self.viewConfig.list = 0")
    end
  else
    DebugRechargeActivityPrint("GetTaskInfo no self.viewConfig.list")
  end
end

function ActivityTimeLimitRechargeManager:addEventListener()
  if TaskApi and TaskApi.RegisterEvent then
    TaskApi:SetRegisterInfo(TaskType.timeLimitRecharge, self)
    TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskStatus, self.onTaskStatueEvent)
    TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnReceiveGifts)
  end
end

function ActivityTimeLimitRechargeManager:OnReceiveGifts()
  threadpool:delay(0.2, function()
    self:SetEntryShow()
  end)
end

function ActivityTimeLimitRechargeManager:ComputeGroupRedDot(sortViewConfig)
  sortViewConfig = sortViewConfig or self.viewConfig.list
  local isNew = false
  local oldGroupDict = self:GetNativeGroupInfo(true)
  LogRedDot("\233\153\144\230\151\182\229\133\133\229\128\188-\229\136\134\231\187\132-\230\151\167\231\154\132", oldGroupDict)
  NewRedDotMgr:CancelRedDot(NewRedDotConst.E_DataType.RechargeGroupNew)
  local newGroupDict = {}
  local newCnt = 0
  for _, viewConf in ipairs(sortViewConfig) do
    local baseConfig = viewConf.basicConfig
    local groupId = tostring(baseConfig.id)
    local itemConfig = viewConf.itemConfig
    local totalRedDot = 0
    if not newGroupDict[groupId] then
      newGroupDict[groupId] = 0
    end
    newCnt = newCnt + 1
    if not oldGroupDict[groupId] or oldGroupDict[groupId] == 0 then
      isNew = true
      NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.RechargeGroupNew, groupId)
    else
      newGroupDict[groupId] = 1
    end
    for _, itemConf in ipairs(itemConfig) do
      local redDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.Recharge, itemConf.itemId)
      totalRedDot = totalRedDot + redDotData.redDotNum
    end
  end
  LogRedDot("\233\153\144\230\151\182\229\133\133\229\128\188-\229\136\134\231\187\132-\230\150\176\231\154\132", newGroupDict)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.RechargeGroupNew)
  if not isNew then
    local oldCnt = 0
    for k, v in pairs(oldGroupDict) do
      oldCnt = oldCnt + 1
    end
    if oldCnt ~= newCnt then
      isNew = true
    end
  end
  return isNew, newGroupDict
end

function ActivityTimeLimitRechargeManager:onTaskStatueEvent(eventName, msg)
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeManager:onTaskStatueEvent eventName, msg = ", eventName, msg)
  self:SetAllTaskData(msg.data)
  local getMsgType = TaskType.timeLimitRecharge
  local redDataType = NewRedDotConst.E_DataType.Recharge
  NewRedDotMgr:CancelRedDot(redDataType)
  for i, v in ipairs(msg.data) do
    if v.task_status == TaskStatueTreasureEnum.TaskCompleted then
      NewRedDotMgr:UpdateRedDotItem(redDataType, v.task_id)
    end
  end
  NewRedDotMgr:RefreshRedDot(redDataType)
  local isNew, newGroupDict = GetInst("ActivityTimeLimitRechargeManager"):ComputeGroupRedDot(self.viewConfig.list)
  GetInst("ActivityTimeLimitRechargeManager"):SetCacheNativeGroupInfo(newGroupDict)
  self:SetEntryShow()
  if GetInst("MiniUIManager"):IsShown("ActivityTimeLimitRecharge") then
    GetInst("MiniUIManager"):GetCtrl("ActivityTimeLimitRecharge"):onTaskStatueEvent(eventName, msg)
  end
end

function ActivityTimeLimitRechargeManager:SetEntryShow()
  local removeId = {}
  for i, v in ipairs(CanViewActivity.canUseCfg) do
    if v.activityCfg and v.activityCfg.properties.jump.imageLinkCode == 1085 then
      if not activityRechargeRewardMgr:CheckCanOpenRecharge(v.activityCfg.id) then
        table.insert(removeId, i)
      elseif self:CheckTaskAllComplete(v.activityCfg) then
        table.insert(removeId, i)
      end
    end
  end
  for i = #removeId, 1, -1 do
    table.remove(CanViewActivity.canUseCfg, removeId[i])
  end
  local enventMgr = GetInst("eventMgr")
  enventMgr:dispatch(EnumGameEvent.NoticeMode_DealActivityComplete)
  strongPopQueueSet:CheckPopCfgRefresh()
end

function ActivityTimeLimitRechargeManager:CheckTaskAllComplete(notice)
  if notice.properties.jump.imageLinkUrl == "" then
    return false
  end
  local groupIdTable = string.split(notice.properties.jump.imageLinkUrl, ",")
  local showGroupInfo = {}
  local showGroupIdTable = {}
  for i, v in ipairs(groupIdTable) do
    showGroupIdTable[tonumber(v)] = true
  end
  for i, activityCfg in ipairs(self.viewConfig.list) do
    if showGroupIdTable[activityCfg.basicConfig.id] then
      table.insert(showGroupInfo, activityCfg)
    end
  end
  local allComplete = true
  for i, groupInfo in ipairs(showGroupInfo) do
    for _, taskItem in ipairs(groupInfo.itemConfig) do
      local taskStatus = TaskApi:GetTasksStatus(taskItem.itemId, nil, TaskType.timeLimitRecharge)
      if taskStatus and taskStatus.task_status ~= TaskStatueTreasureEnum.TaskRewardReceived then
        allComplete = false
        return allComplete
      end
    end
  end
  return allComplete
end

function ActivityTimeLimitRechargeManager:SetCacheNativeGroupInfo(info)
  LogRedDot("\233\153\144\230\151\182\229\133\133\229\128\188-\229\136\134\231\187\132-\228\184\138\230\150\176-\229\173\152\229\130\168info=", info)
  self.mCacheNativeGroupInfo = info
end

function ActivityTimeLimitRechargeManager:GetNativeGroupInfo(isNotCache)
  if self.mCacheNativeGroupInfo and next(self.mCacheNativeGroupInfo) ~= nil and not isNotCache then
    return self.mCacheNativeGroupInfo
  end
  return getkv("LimitTimeRecharge") or {}
end

function ActivityTimeLimitRechargeManager:SetNativeGroupRead(groupId)
  if not groupId then
    return
  end
  groupId = tostring(groupId)
  if self.mCacheNativeGroupInfo[groupId] then
    self.mCacheNativeGroupInfo[groupId] = 1
  end
  LogRedDot("\233\153\144\230\151\182\229\133\133\229\128\188-\229\136\134\231\187\132-\228\184\138\230\150\176-\229\183\178\232\175\187", groupId, "-\230\155\180\230\150\176\229\144\142info=", self.mCacheNativeGroupInfo)
  setkv("LimitTimeRecharge", self.mCacheNativeGroupInfo)
end

function ActivityTimeLimitRechargeManager:SetAllTaskData(allTaskData)
  self.allTaskData = allTaskData
end

function ActivityTimeLimitRechargeManager:GetAllTaskData()
  return self.allTaskData
end

function ActivityTimeLimitRechargeManager:getTaskDataByType(type, allTaskData)
  if not type or not allTaskData then
    return {}
  end
  type = tostring(type)
  for k, task in pairs(allTaskData) do
    if task.progress and task.progress[type] then
      return task
    end
  end
  return {}
end

function ActivityTimeLimitRechargeManager:getTaskDataByTaskID(taskid, type, allTaskData)
  if not taskid or not allTaskData then
    return {}
  end
  for k, task in pairs(allTaskData) do
    if task.task_id == taskid then
      return task
    end
  end
  return {}
end

function ActivityTimeLimitRechargeManager:GetTaskStatusWord(StatusEnum)
  local str = ""
  if StatusEnum == TaskStatueTreasureEnum.TaskCompleted then
    str = "\228\187\187\229\138\161\229\183\178\229\174\140\230\136\144"
  elseif StatusEnum == TaskStatueTreasureEnum.TaskReceived then
    str = "\228\187\187\229\138\161\229\183\178\233\162\134\229\143\150"
  elseif StatusEnum == TaskStatueTreasureEnum.TaskRewardReceived then
    str = "\228\187\187\229\138\161\233\162\134\229\165\150\229\174\140\230\175\149"
  else
    str = "\228\187\187\229\138\161\230\156\170\233\162\134\229\143\150,\230\136\150\229\133\182\229\174\131"
  end
  return str
end

local type_recharge = 13013
local type_consume = 10

function ActivityTimeLimitRechargeManager:GetTaskStatusByTaskID(taskid)
  local allTaskData = self:GetAllTaskData()
  local shareTaskData = self:getTaskDataByTaskID(taskid, nil, allTaskData)
  local task_status = shareTaskData and shareTaskData.task_status
  if next(shareTaskData) == nil then
    DebugRechargeActivityPrint("GetTaskStatusByTaskID task_status = empty !!! id =", taskid)
  else
    DebugRechargeActivityPrint("taskid: ", taskid, " status:", self:GetTaskStatusWord(task_status))
  end
  return task_status
end

function ActivityTimeLimitRechargeManager:CheckActivityOKByTaskID(taskid)
  local viewConfigS = self:GetViewConfig()
  for _, activityConfig in ipairs(viewConfigS.list) do
    if activityConfig.itemConfig then
      for index, taskItem in ipairs(activityConfig.itemConfig) do
        if taskid == taskItem.itemId then
          local basicCondition = activityConfig.basicConfig and activityConfig.basicConfig.basicCondition
          if self:checkActivityBasicConditionOK(basicCondition) then
            return true
          else
            return false
          end
        end
      end
    end
  end
  return false
end

function ActivityTimeLimitRechargeManager:GetTaskProgressByTaskID(taskid)
  local allTaskData = self:GetAllTaskData()
  local shareTaskData = self:getTaskDataByTaskID(taskid, nil, allTaskData)
  local progress = self:getTastProgress(shareTaskData.progress)
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeManager:GetTaskProgressByTaskID :", taskid, "progress", progress)
  return progress
end

function ActivityTimeLimitRechargeManager:GetTaskTargetValueByTaskID(taskid)
  local viewConfigS = self:GetViewConfig()
  for _, config in ipairs(viewConfigS) do
    if taskid == config.itemId then
      local tastTarget = config.conditions
      local quantity = tastTarget and tastTarget[1] and tastTarget[1].quantity or 0
      local targetID = tastTarget and tastTarget[1] and tastTarget[1].relateId or 0
      return quantity, targetID
    end
  end
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeManager:GetTaskTargetValueByTaskID fail id :", taskid)
  return 0, 0
end

function ActivityTimeLimitRechargeManager:GetTaskRemainByTaskID(taskid)
  local curProgress = self:GetTaskProgressByTaskID(taskid)
  local targetValue, targetID = self:GetTaskTargetValueByTaskID(taskid)
  local remain = targetValue - curProgress
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeManager:GetTaskRemainByTaskID :", taskid, "remain", remain)
  return remain, targetID
end

function ActivityTimeLimitRechargeManager:getTastProgress(progress)
  if progress then
    for key, typeData in pairs(progress) do
      for key, targetData in pairs(typeData) do
        return targetData
      end
    end
  end
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:getTastProgress fail")
  return 0
end

function ActivityTimeLimitRechargeManager:GoToRechargeMinimunCoin()
  local apiId = GetClientInfo():getApiId()
  if apiId == 999 then
  else
    if apiId == 410 then
      if ns_version.yn_pay_url then
        open_pay_link(ns_version.yn_pay_url, "posting")
      end
      return
    else
    end
  end
  threadpool:work(function()
    threadpool:wait(0)
    local chargeData = self:GetMinimunChargeLevel()
    print("GoToRechargeMinimunCoin", table.tostring(chargeData))
    ChargeMiniCoins(chargeData.Name, chargeData.Cost, chargeData.ID)
  end)
end

function ActivityTimeLimitRechargeManager:CheckWhichTaskIsCompletedByTaskCfg(taskConfig)
  local taskList = {}
  for index, oneTask in ipairs(taskConfig) do
    local status = self:GetTaskStatusByTaskID(oneTask.itemId)
    if status == TaskStatueTreasureEnum.TaskCompleted then
      table.insert(taskList, oneTask.itemId)
    end
  end
  return taskList
end

function ActivityTimeLimitRechargeManager:GetWhichTaskIsFitByTaskCfgAndStatus(taskConfig, taskStatusType)
  local taskList = {}
  for index, oneTask in ipairs(taskConfig) do
    local status = self:GetTaskStatusByTaskID(oneTask.itemId)
    if status == taskStatusType then
      table.insert(taskList, oneTask.itemId)
    end
  end
  return taskList
end

function ActivityTimeLimitRechargeManager:GetAllAwardByTaskID(taskList)
  taskService:CreateTaskSendMsg(TaskType.timeLimitRecharge)
  taskService:SetReceiveGiftList(taskList)
  taskService:SendTaskMsg()
end

function ActivityTimeLimitRechargeManager:FinishTaskAndReceiveGift(task_id)
  taskService:CreateTaskSendMsg(TaskType.timeLimitRecharge)
  taskService:SetReceiveGift(task_id)
  taskService:SendTaskMsg()
  DebugRechargeActivityPrint("\233\162\134\229\143\150\228\184\128\228\184\170\228\187\187\229\138\161\231\154\132\229\165\150\229\138\177 id: ", task_id)
end

function ActivityTimeLimitRechargeManager:GetLangConfigFromList(dataList)
  local langStr = CanViewNotice_lang[get_game_lang()]
  local targetCfg, defaultCfg
  for _, cfg in ipairs(dataList) do
    if cfg.lang == langStr then
      targetCfg = cfg
      break
    end
    if cfg.lang == "default" then
      defaultCfg = cfg
    end
  end
  if targetCfg == nil then
    targetCfg = defaultCfg
  end
  return targetCfg
end

function ActivityTimeLimitRechargeManager:GetTaskGroupStatus(taskConfigList)
  local totalAmount = #taskConfigList
  local ableToGet = false
  local finishCount = 0
  for taskIndex, oneTask in ipairs(taskConfigList) do
    local taskid = oneTask.itemId
    local status = self:GetTaskStatusByTaskID(taskid)
    if status == TaskStatueTreasureEnum.TaskCompleted then
      ableToGet = true
      return TaskStatueTreasureEnum.TaskCompleted
    else
      if status == TaskStatueTreasureEnum.TaskRewardReceived then
        finishCount = finishCount + 1
      else
      end
    end
  end
  if finishCount == totalAmount then
    return TaskStatueTreasureEnum.TaskRewardReceived
  end
  return TaskStatueTreasureEnum.TaskReceived
end

function ActivityTimeLimitRechargeManager:GoToShop()
  GetInst("MiniUIManager"):CloseUI("ActivityTimeLimitRechargeAutoGen", true)
  JumpToShop()
end

function ActivityTimeLimitRechargeManager:GoToRecharge()
  GetInst("MiniUIManager"):CloseUI("ActivityTimeLimitRechargeAutoGen", true)
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge)
end

function ActivityTimeLimitRechargeManager:JumpToUIAndCloseActivityPanel(viewCode, param)
  GetInst("MiniUIManager"):CloseUI("ActivityTimeLimitRechargeAutoGen", true)
  threadpool:work(function()
    global_jump_ui(tonumber(viewCode), param)
  end)
end

function ActivityTimeLimitRechargeManager:GetButtonCodeByActivityCfg(activityCfg)
  local basicConfig = activityCfg and activityCfg.basicConfig
  local pageConfig = basicConfig and basicConfig.pageConfig
  if pageConfig and pageConfig.buttonCode then
    return pageConfig.buttonCode, pageConfig.buttonUrl
  end
end

function ActivityTimeLimitRechargeManager:GetLinkCodeByActivityCfg(activityCfg)
  local basicConfig = activityCfg and activityCfg.basicConfig
  local pageConfig = basicConfig and basicConfig.pageConfig
  if pageConfig and pageConfig.linkCode then
    return pageConfig.linkCode, pageConfig.linkUrl
  end
end

function ActivityTimeLimitRechargeManager:GetMiniCoinDataByIndex(index)
  if GetClientInfo():getApiId() == 5 then
    index = index + 13
  end
  return DefMgr:getMiniCoinDefByIndex(index)
end

function ActivityTimeLimitRechargeManager:CanLoadMiniCoin(miniCoinDef)
  if miniCoinDef == nil then
    return false
  end
  local alreadyNum = AccountManager:getAccountData():getAlreadyBuyNum(miniCoinDef.PurchaseLimitID)
  if miniCoinDef.IsHide then
    return false
  end
  if miniCoinDef.PurchaseLimitID > 0 and alreadyNum >= miniCoinDef.BuyNum then
    return false
  end
  if GetClientInfo():getApiId() ~= 6 and GetClientInfo():getApiId() ~= 5 and not SdkManager:hasTPPay() and miniCoinDef.Cost > 30 then
    return false
  end
  return true
end

function ActivityTimeLimitRechargeManager:InsertMiniCoinData(miniCoinDef)
  if self:CanLoadMiniCoin(miniCoinDef) then
    if miniCoinDef.Order and miniCoinDef.Order > 0 then
      local orderIndex = 0
      for idx = 1, miniCoinDef.Order do
        local index = miniCoinDef.Order + 1 - idx
        if self.data.miniCoinList[index] and 0 < self.data.miniCoinList[index].Order then
          orderIndex = index + 1
          break
        end
      end
      if orderIndex == 0 then
        if self.data.miniCoinList[1] and 0 < self.data.miniCoinList[1].Order then
          table.insert(self.data.miniCoinList, miniCoinDef.Order, miniCoinDef)
        else
          table.insert(self.data.miniCoinList, 1, miniCoinDef)
        end
      elseif 0 < orderIndex then
        table.insert(self.data.miniCoinList, orderIndex, miniCoinDef)
      else
        table.insert(self.data.miniCoinList, miniCoinDef)
      end
    else
      table.insert(self.data.miniCoinList, miniCoinDef)
    end
  end
end

function ActivityTimeLimitRechargeManager:LoadMiniCoinList()
  self.data.miniCoinList = {}
  local num = DefMgr:getMiniCoinNum()
  for i = 1, num do
    local miniCoinDef = self:GetMiniCoinDataByIndex(i - 1)
    self:InsertMiniCoinData(miniCoinDef)
  end
  local chargeLevelData = {}
  for index, value in ipairs(self.data.miniCoinList) do
    local copyData = {
      ID = value.ID,
      Name = value.Name,
      IconId = value.IconId,
      Num = value.Num,
      Cost = value.Cost,
      Desc = value.Desc,
      IsHide = value.IsHide,
      Tag = value.Tag
    }
    table.insert(chargeLevelData, copyData)
  end
  return chargeLevelData
end

function ActivityTimeLimitRechargeManager:GetMinimunChargeLevel()
  if not self.chargeLevelData then
    self.chargeLevelData = self:LoadMiniCoinList()
  end
  local miniLevelData, tData
  local chargeNum = -1
  for index, value in ipairs(self.chargeLevelData) do
    if chargeNum > value.Cost or chargeNum < 0 then
      chargeNum = value.Cost
      tData = value
    end
  end
  miniLevelData = deep_copy_table(tData)
  return miniLevelData
end

function ActivityTimeLimitRechargeManager:CheckActivityPassWhiteList(activityId)
  local viewConfigS = self:GetViewConfig()
  if not viewConfigS then
    return
  end
  for _, activityConfig in ipairs(viewConfigS.list) do
    local basicCondition = activityConfig.basicConfig and activityConfig.basicConfig.basicCondition
    if basicCondition.id == activityId then
      if basicCondition.whiteListStatus == 1 then
        if basicCondition.whitelist then
          for index, value in ipairs(basicCondition.whitelist) do
            local uid = AccountManager:getUin()
            if uid == value then
              return true
            end
          end
        end
        return false
      else
        return true
      end
    end
  end
  return false
end

function ActivityTimeLimitRechargeManager:CheckBasicConditionPassWhiteList(basicCondition)
  if basicCondition.whiteListStatus == 1 then
    if basicCondition.whitelist then
      for index, value in ipairs(basicCondition.whitelist) do
        local uid = AccountManager:getUin()
        if uid == value then
          DebugRechargeActivityPrint("CheckBasicConditionPassWhiteList uin ok")
          return true
        end
      end
    end
    DebugRechargeActivityPrint("CheckBasicConditionPassWhiteList uin error")
    return false
  else
    DebugRechargeActivityPrint("CheckBasicConditionPassWhiteList not filte")
    return true
  end
end

function ActivityTimeLimitRechargeManager:decodeConfigFile()
  local function decodeAction(filename)
    local filePath = LuaInterface:getStdioRoot() .. "data/pvpactivity/" .. filename
    
    local savePath = LuaInterface:getStdioRoot() .. "data/pvpactivity/decode_" .. filename
    if gFunc_isStdioFileExist(filePath) then
      local f = io.open(filePath, "r")
      if f then
        local ss = f:read("*a")
        f:close()
        local pkgdata = xxtea.decrypt(ss, string.len(ss), "b64")
        if gFunc_isStdioFileExist(savePath) then
          gFunc_deleteStdioFile(savePath)
        end
        local w = io.open(savePath, "w+")
        if w then
          w:write(pkgdata)
          w:close()
        end
      end
    end
  end
  
  decodeAction("thfile1")
  decodeAction("thfile2")
end

function ActivityTimeLimitRechargeManager:GetTestRemoteCfg()
  local data = {
    basicConfig = {
      basicCondition = {
        channelExcl = {},
        channels = {},
        countryExcl = {},
        countrys = {},
        localTimeSwitch = 0,
        taskTypeId = 0,
        taskTypeName = "",
        taskTypeTag = "",
        timeEnd = "",
        timeStart = "",
        timestampEnd = 0,
        timestampStart = 0,
        versionMax = 0,
        versionMin = 0,
        zoneExcl = {},
        zones = {}
      },
      extendJson = "",
      id = 0,
      langConfig = {
        {
          buttonName = "",
          desc = "",
          lableName = "",
          lang = "",
          pics = {},
          title = ""
        }
      },
      langs = {},
      pageConfig = {
        buttonCode = "",
        buttonUrl = "",
        linkCode = "",
        linkUrl = ""
      },
      showStyleConfig = {
        barLength = 0,
        pageStyle = 0,
        tagOrder = 0
      },
      taskDesc = "",
      taskName = "",
      whiteListStatus = 0,
      whitelist = {}
    },
    itemConfig = {
      {
        awards = {
          {
            awardId = 0,
            awardTypeId = 0,
            orderNum = 0,
            quantity = 0,
            saveCall = "",
            timeExpire = "",
            timestampExpire = 0
          }
        },
        basicCondition = {
          channelExcl = {},
          channels = {},
          countryExcl = {},
          countrys = {},
          localTimeSwitch = 0,
          taskTypeId = 0,
          taskTypeName = "",
          taskTypeTag = "",
          timeEnd = "",
          timeStart = "",
          timestampEnd = 0,
          timestampStart = 0,
          versionMax = 0,
          versionMin = 0,
          zoneExcl = {},
          zones = {}
        },
        conditions = {
          {
            behaviorType = 0,
            conditionTypeId = 0,
            quantity = 0,
            relateCondition = 0,
            relateId = 0
          }
        },
        defaultLangDesc = "",
        displayOrder = 0,
        itemId = 0,
        itemName = "",
        jumpPosition = 0,
        jumpPositionId = "",
        langExcl = {},
        langs = {},
        langsDesc = {},
        refreshNumber = 0,
        refreshRate = 0,
        refreshRateUnit = 0,
        repeatable = 0,
        showInList = 0,
        stackable = 0,
        stackableAwards = {
          {
            awardId = 0,
            awardTypeId = 0,
            orderNum = 0,
            quantity = 0,
            saveCall = "",
            timeExpire = "",
            timestampExpire = 0
          }
        },
        stackableTimes = 0,
        timeClose = "",
        timestampClose = 0
      }
    }
  }
  return data
end
