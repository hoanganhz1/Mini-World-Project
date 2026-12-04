local activityRechargeRewardMgr = Class("activityRechargeRewardMgr")
local maxShopRechargeGiftCount = 5
local maxTipRechargeGiftCount = 3

function activityRechargeRewardMgr:ShowRewardView(param)
  local miniUIManager = GetInst("MiniUIManager")
  local openParam = deep_copy_table(param)
  miniUIManager:OpenUI("rewrad", "miniui/miniworld/activity_recharge", "activityRechargeRewardAutoGen", openParam)
end

function activityRechargeRewardMgr:CloseRewardView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:HideUI("activityRechargeRewardAutoGen")
end

function activityRechargeRewardMgr:ShowTipView(param, lastStatus)
  if ClientCurGame and ClientCurGame:isInGame() then
    return false
  end
  if IsUIFrameShown("LoadingFrame") then
    return false
  end
  local miniUIManager = GetInst("MiniUIManager")
  local openParam = deep_copy_table(param)
  miniUIManager:OpenUI("rewrad", "miniui/miniworld/activity_recharge", "activityRechargeRewardAutoGen", openParam)
  return true
end

function activityRechargeRewardMgr:ShowRechargeShopView(param)
  if param.viewType == ActivityRechargeShopViewType.rechargeByNum and not param.rechargeInfo then
    ShowGameTips("error show recharge shop view not have recharge info")
    MiniLog("ShowRechargeShopView error ", table2json(param))
    return
  end
  param.needAdapt = true
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("rechargeView", "miniui/miniworld/activity_recharge", "activityRechargeShopAutoGen", param)
  getglobal("ShopRechargeFirstRecharge"):Hide()
end

function activityRechargeRewardMgr:HideRechargeShopView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:HideUI("activityRechargeShopAutoGen")
  if not self.isHaveFirstCharge or self.stat == 2 then
    return
  end
end

function activityRechargeRewardMgr:SetActivityStart(isStart)
  self.isStart = isStart
end

function activityRechargeRewardMgr:PullMsg()
  if not self.isStart then
    return
  end
  if not self.hasReg then
    self:RegEvent()
  end
  GetInst("ActivityTimeLimitRechargeManager"):pullCommonMainConfigs_ForReward()
end

function activityRechargeRewardMgr:RegEvent()
  self.hasReg = true
  self:RegisterRechargeEvent(EnumGameEvent.TaskService_GetTaskCfg, self.OnGetTaskCfgByEvent, self)
  self:RegisterRechargeEvent(EnumGameEvent.TaskService_GetTaskStatus, self.OnGetTaskStatus, self)
  self:RegisterRechargeEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGift, self)
end

function activityRechargeRewardMgr:RegisterRechargeEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. TaskType.timeLimitRecharge, callback, self)
end

function activityRechargeRewardMgr:OnGetTaskCfgByEvent(eventName, msg)
  self.taskCfg = msg
end

function activityRechargeRewardMgr:OnGetTaskStatus(eventName, msg)
  local lobbyStatus = MainLobbyMgr:GetLobbyStatus()
  if lobbyStatus == G_LobbyStatus.Destroy then
    print("activityRechargeRewardMgr lobby is destroy")
    return
  end
  self.taskStatus = msg
  local lastRechargeProcess = self.rechargeProcess
  local lastCostProcess = self.costProcess
  self:SaveRechargeTaskStatus()
  self:SaveCostTaskStatus()
  if lastRechargeProcess and lastRechargeProcess ~= ActivityRechargeShopViewType.receiveReward and self.rechargeProcess == ActivityRechargeShopViewType.receiveReward then
    local param = self:CreateTipViewParam(self.completeRechargeTask, ActivityRechargeViewType.tipView)
    local success = self:ShowTipView(param)
    if not success then
      self.rechargeProcess = lastRechargeProcess
    end
  end
  if lastCostProcess and lastCostProcess ~= ActivityRechargeCostTaskStatus.receiveReward and self.costProcess == ActivityRechargeCostTaskStatus.receiveReward then
    local param = self:CreateTipViewParam(self.completeCostTask, ActivityRechargeViewType.tipView)
    local success = self:ShowTipView(param)
    if not success then
      self.costProcess = lastCostProcess
    end
  end
  local miniUIManager = GetInst("MiniUIManager")
  if miniUIManager:IsShown("activityRechargeShopAutoGen") then
    MiniLog("current recharge statue is", self.rechargeProcess)
    self:ShowShopRecharge()
  end
  local ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
  if ActivityTimeLimitRechargeManager then
    ActivityTimeLimitRechargeManager:onTaskStatueEvent(nil, msg)
  end
end

function activityRechargeRewardMgr:OnGetReceiveGift(eventName, msg)
  if msg.code == ErrorCode.OK then
    if msg.data == nil then
      return
    end
    local param = {}
    param.viewType = ActivityRechargeViewType.rewardView
    local giftsId = {}
    for giftId, v in pairs(msg.data) do
      local giftInfo = {
        id = v.id,
        num = v.num
      }
      table.insert(giftsId, giftInfo)
    end
    param.rewardInfos = giftsId
    self:ShowRewardView(param)
  else
    if tolua.isnull(self.view.root) then
      return
    end
    self:PullMsg()
  end
end

function activityRechargeRewardMgr:SaveRechargeTaskStatus()
  if not self.taskStatus then
    return
  end
  self.completeRechargeTask = {}
  self.anyRechargeTask = {}
  self.receiveRechargeTask = {}
  local completeRechargeTask = self:FindCompleteTask()
  if 0 < #completeRechargeTask then
    self.rechargeProcess = ActivityRechargeShopViewType.receiveReward
    self.completeRechargeTask = completeRechargeTask
    return
  end
  local receiveRechargeTask = self:FindReceiveTask()
  table.sort(receiveRechargeTask, function(taskA, taskB)
    local taskARechargeNum = self:GetTaskRechargeNum(taskA)
    local taskBRechargeNum = self:GetTaskRechargeNum(taskB)
    return taskARechargeNum < taskBRechargeNum
  end)
  if 0 < #receiveRechargeTask then
    local anyRechargeTask = self:FindAnyRechargeLowerReceiveTask(receiveRechargeTask, 1)
    MiniLog("anyRechargeTask is ", table2json(anyRechargeTask))
    if 0 < #anyRechargeTask then
      self.rechargeProcess = ActivityRechargeShopViewType.anyRecharge
      self.anyRechargeTask = anyRechargeTask
    else
      self.rechargeProcess = ActivityRechargeShopViewType.rechargeByNum
      self.receiveRechargeTask = receiveRechargeTask
    end
    return
  end
end

function activityRechargeRewardMgr:SaveCostTaskStatus()
  if not self.taskStatus then
    return
  end
  local completeTask = self:FindCompleteTask(true)
  if 0 < #completeTask then
    self.costProcess = ActivityRechargeCostTaskStatus.receiveReward
    self.completeCostTask = completeTask
    return
  end
  local receiveCostTask = self:FindReceiveTask(true)
  if 0 < #receiveCostTask then
    self.costProcess = ActivityRechargeCostTaskStatus.needCost
  end
end

function activityRechargeRewardMgr:ShowShopRecharge()
  self.completeRechargeTask = self.completeRechargeTask or {}
  self.anyRechargeTask = self.anyRechargeTask or {}
  self.receiveRechargeTask = self.receiveRechargeTask or {}
  if #self.completeRechargeTask > 0 then
    self:ShopShowCanReceiveReward(self.completeRechargeTask)
    return
  end
  if #self.anyRechargeTask > 0 then
    self:ShopShowRechargeAny(self.anyRechargeTask)
    return
  end
  if #self.receiveRechargeTask > 0 then
    self:ShopShowRecharge(self:FindAnyRechargeLowerReceiveTask(self.receiveRechargeTask, self:GetTaskRechargeNum(self.receiveRechargeTask[1])))
    return
  end
  self:HideRechargeShopView()
end

function activityRechargeRewardMgr:getShopRechargeShow()
  self.completeRechargeTask = self.completeRechargeTask or {}
  self.anyRechargeTask = self.anyRechargeTask or {}
  self.receiveRechargeTask = self.receiveRechargeTask or {}
  if #self.completeRechargeTask > 0 then
    return true
  end
  if #self.anyRechargeTask > 0 then
    return true
  end
  if #self.receiveRechargeTask > 0 then
    return true
  end
  return false
end

function activityRechargeRewardMgr:ShopShowCanReceiveReward(taskInfos)
  local param = self:CreateOpenShopRechargeParam(taskInfos)
  if not param then
    return
  end
  param.viewType = ActivityRechargeShopViewType.receiveReward
  param.task_id = {}
  for i, taskInfo in ipairs(taskInfos) do
    table.insert(param.task_id, taskInfo.task_id)
  end
  self:ShowRechargeShopView(param)
end

function activityRechargeRewardMgr:ShopShowRechargeAny(taskInfos)
  local param = self:CreateOpenShopRechargeParam(taskInfos)
  if not param then
    return
  end
  param.viewType = ActivityRechargeShopViewType.anyRecharge
  self:ShowRechargeShopView(param)
end

function activityRechargeRewardMgr:ShopShowRecharge(taskInfos)
  local param = self:CreateOpenShopRechargeParam(taskInfos)
  if not param then
    return
  end
  param.viewType = ActivityRechargeShopViewType.rechargeByNum
  self:ShowRechargeShopView(param)
end

function activityRechargeRewardMgr:OpenCanViewRechargeView(entryId, taskId)
  entryId = tonumber(entryId)
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.RechargePush)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.RechargePush, true)
  if not self:CheckCanOpenRecharge(entryId) then
    GetInst("eventMgr"):dispatchDelay(GameEnum.eEvent.ePageClose, {
      pageName = "ActivityTimeLimitRecharge"
    })
    return
  end
  
  local function showPanel()
    if not GetInst("MiniUIManager"):IsShown("ActivityTimeLimitRecharge") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_time_limit_recharge"
      })
      GetInst("MiniUIManager"):OpenUI("ActivityTimeLimitRechargeMainPanel", "miniui/miniworld/activity_time_limit_recharge", "ActivityTimeLimitRechargeAutoGen", {entryId = entryId, taskId = taskId})
    end
  end
  
  local ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
  if ActivityTimeLimitRechargeManager:ViewConfigLoadFinish() then
    showPanel()
  else
    DebugRechargeActivityPrint("ViewConfigLoad not finish")
    ActivityTimeLimitRechargeManager:getDynamicTask(function(ret)
      if ActivityTimeLimitRechargeManager:ViewConfigLoadFinish() then
        showPanel()
      end
    end)
  end
end

function activityRechargeRewardMgr:CheckCanOpenRecharge(entryId)
  if not taskService.taskTypeStatus or not taskService.taskTypeStatus[TaskType.timeLimitRecharge] then
    MiniLog("\230\178\161\230\156\137\228\187\187\229\138\161\228\191\161\230\129\175\228\184\141\232\131\189\230\152\190\231\164\186")
    return false
  end
  if not self:CheckHasEntry(entryId) then
    return false
  end
  if not self:CheckHasTask(entryId) then
    return false
  end
  return true
end

function activityRechargeRewardMgr:CheckHasEntry(entryId)
  local hasEntry = false
  if entryId ~= nil then
    for i, v in ipairs(CanViewActivity.activityConfig) do
      if tonumber(v.id) == tonumber(entryId) and CanViewActivity:GetCfgId(v) == 1085 then
        hasEntry = true
        break
      end
    end
  end
  if not hasEntry then
    MiniLog("\230\178\161\230\156\137\229\175\185\229\186\148\231\154\132\229\133\133\229\128\188\230\180\187\229\138\168\229\133\165\229\143\163\239\188\140 \228\184\141\232\131\189\232\183\179\232\189\172")
  end
  return hasEntry
end

function activityRechargeRewardMgr:CheckHasTask(entryId)
  local hasTask = false
  if entryId ~= nil then
    for i, v in ipairs(CanViewActivity.activityConfig) do
      if tonumber(v.id) == tonumber(entryId) then
        local taskGroupIds = CanViewActivity:GetCfgJumpUrl(v)
        local groupIdTable = string.split(taskGroupIds, ",")
        if #groupIdTable == 0 then
          MiniLog("\229\133\165\229\143\163\233\133\141\231\189\174\230\156\170\233\133\141\231\189\174\228\187\187\229\138\161\231\187\132id\230\136\150\232\128\133\230\152\175\230\151\167\233\133\141\231\189\174\239\188\140\230\151\160\230\179\149\230\137\147\229\188\128\229\133\133\229\128\188\231\149\140\233\157\162")
          break
        end
        do
          local rechargeTasks = taskService.taskCfgData[TaskType.timeLimitRecharge].data
          for _, groupId in ipairs(groupIdTable) do
            for _, v in ipairs(rechargeTasks) do
              if tonumber(v.task_group_s2c.task_group_id) == tonumber(groupId) then
                return true
              end
            end
          end
        end
        break
      end
    end
  end
  if not hasTask then
    MiniLog("\229\133\133\229\128\188\230\180\187\229\138\168\229\134\133\230\178\161\230\156\137\232\166\129\229\177\149\231\164\186\231\154\132\229\134\133\229\174\185\239\188\140 \228\184\141\232\131\189\232\183\179\232\189\172")
  end
  return hasTask
end

function activityRechargeRewardMgr:OpenCanViewRechargeViewByEntry(activityId)
  local activityInfo = CanViewActivity:GetCfgByCfgId(activityId)
  local taskId = activityInfo.taskId
  local taskType = activityInfo.taskType
  local pageId = activityInfo.pageId
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.RechargePush)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.RechargePush, true)
  
  local function showPanel()
    if not GetInst("MiniUIManager"):IsShown("ActivityTimeLimitRecharge") then
      MiniLog("show go to activity view id is", taskId)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_time_limit_recharge"
      })
      GetInst("MiniUIManager"):OpenUI("ActivityTimeLimitRechargeMainPanel", "miniui/miniworld/activity_time_limit_recharge", "ActivityTimeLimitRechargeAutoGen", {taskId = taskId})
    end
  end
  
  local ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
  if ActivityTimeLimitRechargeManager:ViewConfigLoadFinish() then
    showPanel()
  else
    DebugRechargeActivityPrint("ViewConfigLoad not finish")
    ActivityTimeLimitRechargeManager:getDynamicTask(function(ret)
      if ActivityTimeLimitRechargeManager:ViewConfigLoadFinish() then
        showPanel()
      end
    end)
  end
end

function activityRechargeRewardMgr:CreateOpenShopRechargeParam(taskInfos)
  local param = {}
  param.viewType = ActivityRechargeShopViewType.receiveReward
  param.rewardInfos = {}
  for _, taskInfo in ipairs(taskInfos) do
    local taskCfg = self:GetTaskCfg(taskInfo.task_id)
    if taskCfg then
      for _, giftInfo in ipairs(taskCfg.gifts) do
        if #param.rewardInfos < maxShopRechargeGiftCount then
          table.insert(param.rewardInfos, giftInfo)
        else
          break
        end
      end
    else
      print("activityRechargeRewardMgr:CreateOpenShopRechargeParam GetTaskCfg is nil ! task_id:", taskInfo.task_id)
      return
    end
  end
  param.rechargeInfo = {
    id = self:GetTaskRechargeTarget(taskInfos[1]),
    num = self:GetTaskRechargeNum(taskInfos[1])
  }
  return param
end

function activityRechargeRewardMgr:CreateTipViewParam(taskInfos, viewType)
  local param = {}
  param.viewType = viewType
  param.rewardInfos = {}
  param.task_id = {}
  for _, taskInfo in ipairs(taskInfos) do
    local taskCfg = self:GetTaskCfg(taskInfo.task_id)
    if #param.rewardInfos >= maxTipRechargeGiftCount and viewType ~= ActivityRechargeViewType.rewardView then
      break
    end
    table.insert(param.task_id, taskInfo.task_id)
    for _, giftInfo in ipairs(taskCfg.gifts) do
      if #param.rewardInfos < maxTipRechargeGiftCount or viewType == ActivityRechargeViewType.rewardView then
        table.insert(param.rewardInfos, giftInfo)
      else
        break
      end
    end
  end
  return param
end

function activityRechargeRewardMgr:GetTaskCfg(taskId)
  for _, cfg in ipairs(self.taskCfg.data) do
    if cfg.task_id == taskId then
      return cfg
    end
  end
end

function activityRechargeRewardMgr:FindCompleteTask(isCost)
  return self:FindTaskByStatus(TaskStatueTreasureEnum.TaskCompleted, isCost)
end

function activityRechargeRewardMgr:FindReceiveTask(isCost)
  return self:FindTaskByStatus(TaskStatueTreasureEnum.TaskReceived, isCost)
end

function activityRechargeRewardMgr:FindTaskByStatus(TskStatus, isCost)
  local completeTaskInfo = {}
  for i, taskInfo in ipairs(self.taskStatus.data) do
    if taskInfo.task_status == TskStatus then
      for conditionsType, conditions in pairs(taskInfo.progress) do
        if not isCost then
          if tonumber(conditionsType) == UserTaskReportType.UserTaskReportType_RechargeNew then
            table.insert(completeTaskInfo, taskInfo)
          end
          if tonumber(conditionsType) == UserTaskReportType.UserTaskReportType_RechargeNew1 then
            table.insert(completeTaskInfo, taskInfo)
          end
        elseif tonumber(conditionsType) == UserTaskReportType.UserTaskReportType_CostCoin then
          table.insert(completeTaskInfo, taskInfo)
        end
      end
    end
  end
  return completeTaskInfo
end

function activityRechargeRewardMgr:GetTaskRechargeNum(task)
  local lastRecharge = 0
  local needNum = 0
  local taskCfg = self:GetTaskCfg(task.task_id)
  if not taskCfg then
    return -1
  end
  for taskType, taskInfo in pairs(taskCfg.conditions) do
    for _, needTarget in pairs(taskInfo) do
      needNum = needTarget.condition_value
    end
    break
  end
  for _, conditions in pairs(task.progress) do
    for _, targetValue in pairs(conditions) do
      lastRecharge = targetValue
      break
    end
    break
  end
  return needNum - lastRecharge
end

function activityRechargeRewardMgr:GetTaskRechargeTarget(task)
  local targetId = 0
  for _, conditions in pairs(task.progress) do
    for target, targetValue in pairs(conditions) do
      targetId = target
      break
    end
    break
  end
  return targetId
end

function activityRechargeRewardMgr:FindAnyRechargeLowerReceiveTask(taskInfos, targetNum)
  local anyRechargeTasks = {}
  for _, taskInfo in ipairs(taskInfos) do
    if targetNum >= self:GetTaskRechargeNum(taskInfo) then
      table.insert(anyRechargeTasks, taskInfo)
    else
      break
    end
  end
  return anyRechargeTasks
end

if not _G.activityRechargeRewardMgr then
  _G.activityRechargeRewardMgr = activityRechargeRewardMgr.new()
end
