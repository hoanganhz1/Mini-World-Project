local CanViewMarketActivityMgr = Class("CanViewMarketActivityMgr")
local oldCfgs = {}

function CanViewMarketActivityMgr:PullMsg()
  if not self.hasReg then
    self:RegEvent()
  end
  MiniLog("activityRechargeRewardMgr pull Msg invoke")
  taskService:CreateTaskSendMsg(TaskType.benefits)
  taskService:SetGetTaskCfg()
  taskService:SetGetGiftInfo()
  taskService:SendTaskMsg()
end

function CanViewMarketActivityMgr:OnSwitchAccount()
  self:SaveCfg({})
  self:OnGetTaskStatus(nil, {})
end

function CanViewMarketActivityMgr:RequestReward(taskId)
  taskService:CreateTaskSendMsg(TaskType.benefits)
  taskService:SetReceiveGift(taskId)
  taskService:SendTaskMsg()
end

function CanViewMarketActivityMgr:RegEvent()
  self.hasReg = true
  self:RegisterMarketActivityEvent(EnumGameEvent.TaskService_GetTaskCfg, self.OnGetTaskCfgByEvent, self)
  self:RegisterMarketActivityEvent(EnumGameEvent.TaskService_GetTaskStatus, self.OnGetTaskStatus, self)
  self:RegisterMarketActivityEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGift, self)
end

function CanViewMarketActivityMgr:RegisterMarketActivityEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. TaskType.benefits, callback, self)
end

function CanViewMarketActivityMgr:OnGetTaskCfgByEvent(eventName, msg)
  self:SaveCfg(msg.data)
end

function CanViewMarketActivityMgr:SaveCfg(cfg)
  local count = 0
  local saveInfo = {}
  local saveKey = {}
  self.taskCfg = {}
  for i, v in ipairs(cfg) do
    if not saveInfo[v.task_group_s2c.task_group_id] then
      saveInfo[v.task_group_s2c.task_group_id] = {}
      table.insert(saveKey, v)
    end
    count = count + 1
    table.insert(saveInfo[v.task_group_s2c.task_group_id], v)
  end
  table.sort(saveKey, function(key1, key2)
    if key1.task_group_s2c.order_by ~= key2.task_group_s2c.order_by then
      return key1.task_group_s2c.order_by < key2.task_group_s2c.order_by
    end
    return key1.task_group_s2c.task_group_id > key2.task_group_s2c.task_group_id
  end)
  for i, v in ipairs(saveKey) do
    table.insert(self.taskCfg, saveInfo[v.task_group_s2c.task_group_id])
  end
  self.cfgCount = count
end

function CanViewMarketActivityMgr:SetMarketActivityCfg27AD(taskStatus)
  local server_config_ = self:GetTaskCfgById(taskStatus.task_id)
  local taskCondition = server_config_.conditions
  for key, _ in pairs(taskCondition) do
    if tonumber(key) == UserTaskReportType.UserTaskReportType_WatchADNow and taskStatus.task_status == TaskStatueTreasureEnum.TaskReceived then
      self:GetAD27Gift(server_config_)
    elseif tonumber(key) == UserTaskReportType.UserTaskReportType_WatchADNow then
      server_config_.gifts = oldCfgs[server_config_.task_id] or server_config_.gifts
    end
  end
end

function CanViewMarketActivityMgr:GetAD27Gift(server_config_)
  local gifts = {}
  if IsAdUseNewLogic(27) then
    ad_27_position_info = ad_data_new.GetAdInfoByPosId(27)
  else
    ad_27_position_info = AccountManager:ad_position_info(27)
  end
  if not ad_27_position_info then
    return
  end
  local retTable = {}
  if ad_27_position_info and ad_27_position_info.extra then
    local praseStr = ad_27_position_info.extra.reward_id
    local rewards = tostring(praseStr)
    local rewardInfo1s = string.split(rewards, "|")
    for i, rewardInfo1 in ipairs(rewardInfo1s) do
      local rewardId2s = string.split(rewardInfo1, ",")
      for i, rewardId in ipairs(rewardId2s) do
        gifts[rewardId] = true
      end
    end
    for rewardId, v in pairs(gifts) do
      table.insert(retTable, self:CreatGiftInfo(tonumber(rewardId)))
    end
  end
  if 0 < #retTable then
    oldCfgs[server_config_.task_id] = server_config_.gifts
    server_config_.gifts = retTable
  end
end

function CanViewMarketActivityMgr:CreatGiftInfo(giftId)
  local retTable = {
    expired_time = -1,
    id = giftId,
    order_by = 1,
    save_call = "account",
    type = 1
  }
  return retTable
end

function CanViewMarketActivityMgr:SortTaskCfg()
  for i, v in ipairs(self.taskCfg) do
    self.taskCfg[i] = TaskApi:SortTask(v, self.taskStatus)
  end
end

function CanViewMarketActivityMgr:GetCfgCount()
  return self.cfgCount or 0
end

function CanViewMarketActivityMgr:OnGetTaskStatus(eventName, msg)
  self.taskStatus = msg
  self:SortTaskCfg()
  if msg.data then
    for i, v in ipairs(msg.data) do
      self:SetMarketActivityCfg27AD(v)
    end
  end
  ActivityMainCtrl:CheckRedTagForWelfare(true)
  ns_ma.func.resetMAUI(ns_ma.open_cell_id)
  UpdateMarketActivityRightBtnState()
  if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() then
    ActivityMainFrame:sortTable()
  end
  GetInst("eventMgr"):dispatch(EnumGameEvent.Notice_MarketActivityTaskComplete)
end

function CanViewMarketActivityMgr:GetTaskStatusById()
end

function CanViewMarketActivityMgr:GetTaskCfgById(taskId)
  for i, v in ipairs(self.taskCfg) do
    for _, cfg in ipairs(v) do
      if tonumber(cfg.task_id) == tonumber(taskId) then
        return cfg
      end
    end
  end
end

function CanViewMarketActivityMgr:OnGetReceiveGift(eventName, msg)
  if msg.code == ErrorCode.OK then
    if msg.data == nil then
      return
    end
    local giftsId = {}
    for giftId, v in pairs(msg.data) do
      local giftInfo = {
        id = v.id,
        num = v.num
      }
      table.insert(giftsId, giftInfo)
    end
    SetGameRewardFrameInfo(GetS(3403), giftsId, GetS(4891))
  else
    if tolua.isnull(self.view.root) then
      return
    end
    self:PullMsg()
  end
end

function CanViewMarketActivityMgr:GetTimeRange(itemCfg)
  local time_limit = itemCfg.task_limit.time_limit
  local startTime, endTime = CanViewActivity:GetCfgTimeByTimestamp(time_limit.start_time, time_limit.end_time, time_limit.local_time_switch and 1 or 0)
  local startTimeStr = TimerApi.getLocalTime("%m/%d", startTime) or ""
  local endTimeStr = TimerApi.getLocalTime("%m/%d", endTime) or ""
  return startTimeStr .. "-" .. endTimeStr
end

function CanViewMarketActivityMgr:GetTakGroupName(task_group_s2c)
  local currentLangCode = CanViewNotice_lang[get_game_lang()]
  local defaultLang = ""
  for i, v in ipairs(task_group_s2c.lang_config) do
    if v.lang == currentLangCode then
      return v.labelName
    end
    if v.lang == "default" then
      defaultLang = v.labelName
    end
  end
  return defaultLang
end

local function cb_requestAward_ad_got27()
  Log("call cb_requestAward_ad_got")
  local position_id = 27
  
  local function triggerTask()
    local taskMgr = GetInst("UserTaskTriggerManager")
    taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WatchADNow, nil, 1)
  end
  
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
      StatisticsADNew(ad_show == "showad27" and "againfinish" or "finish", position_id, ad_info)
      ad_data_new.SetAdInfoByPosId(position_id, ad_info)
      local _, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      local code, result = AccountManager:ad_finish(position_id, {platform_id = id})
      local list = {}
      local index = 1
      if result then
        for i, v in ipairs(result) do
          list[index] = {
            id = v[1],
            num = v[2]
          }
          index = index + 1
        end
      end
      triggerTask()
    end)
  else
    if ad_show == "showad27" then
      StatisticsAD("againfinish", 27)
    else
      StatisticsAD("finish", 27)
    end
    local _, id = t_ad_data.getWatchADIDAndType(27)
    local adPlatform = {platform_id = id}
    local code, result = AccountManager:ad_finish(27, adPlatform)
    local list = {}
    local index = 1
    if result then
      for i, v in ipairs(result) do
        list[index] = {
          id = v[1],
          num = v[2]
        }
        index = index + 1
      end
    end
    triggerTask()
  end
end

function CanViewMarketActivityMgr:WatchAD27()
  MiniLog("has_ad27 pressed")
  local position_id = 27
  if IsAdUseNewLogic(position_id) then
    local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
    if curWatchADType then
      StatisticsADNew(ad_show == "showad27" and "againonclick" or "onclick", position_id)
      MiniLog("27\229\143\183\229\185\191\229\145\138curWatchADType === " .. curWatchADType .. ", id=" .. id)
      ad_data_new.curADCallBack = cb_requestAward_ad_got27
      GetInst("AdService"):Ad_StartPlay(position_id, function()
        MiniLog("Advertisement:request start")
        Advertisement:request(curWatchADType, id, position_id)
      end)
    else
      MiniLog("no curWatchADType")
      MiniLog("9\229\143\183\229\185\191\229\145\138curWatchADType === false-\230\151\160\229\185\191\229\145\138")
    end
  else
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(position_id)
    if curWatchADType then
      Log("curWatchADType=" .. curWatchADType .. ", id=" .. id)
      MiniLog("27\229\143\183\229\185\191\229\145\138curWatchADType === " .. curWatchADType .. ", id=" .. id)
      t_ad_data.curADCallBack = cb_requestAward_ad_got27
      if ad_show == "showad27" then
        StatisticsAD("againonclick", position_id)
      else
        StatisticsAD("onclick", position_id)
      end
      Advertisement:request(curWatchADType, id, position_id)
    else
      MiniLog("no curWatchADType")
      MiniLog("27\229\143\183\229\185\191\229\145\138curWatchADType === false-\230\151\160\229\185\191\229\145\138")
    end
  end
end

if not _G.CanViewMarketActivityMgr then
  _G.CanViewMarketActivityMgr = CanViewMarketActivityMgr.new()
end
