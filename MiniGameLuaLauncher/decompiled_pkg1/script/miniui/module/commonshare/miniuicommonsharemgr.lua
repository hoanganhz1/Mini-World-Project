local MiniUICommonShareMgr = Class("MiniUICommonShareMgr")
local isJumpSocialApp = false
local isShareActiveSuccess = false
local isDailyShareFinish = false
local instance

function MiniUICommonShareMgr:GetInst()
  if instance == nil then
    instance = ClassList.MiniUICommonShareMgr.instance()
  end
  return instance
end

function MiniUICommonShareMgr:setJumpSocialAppState(state)
  isJumpSocialApp = state
end

function MiniUICommonShareMgr:shareActive()
  if GetClientInfo():isPC() then
    return
  end
  if isJumpSocialApp then
    isShareActiveSuccess = true
  end
  MiniLog("MiniUICommonShareMgr:shareActive", isJumpSocialApp, isShareActiveSuccess)
end

function MiniUICommonShareMgr:shareFinish()
  if GetClientInfo():isPC() then
    return
  end
  MiniLog("MiniUICommonShareMgr:shareFinish", isJumpSocialApp)
  if isJumpSocialApp then
    local taskMgr = GetInst("UserTaskTriggerManager")
    taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WorldCupShare, -1, 1, nil, nil, true)
    MiniLog("MiniUICommonShareMgr:shareFinish done.")
  end
end

function MiniUICommonShareMgr:addEventListener()
  if TaskApi and TaskApi.RegisterEvent then
    TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskStatus, self.onTaskStatueEvent)
  end
end

function MiniUICommonShareMgr:onTaskStatueEvent(eventName, msg)
  print("MiniUICommonShareMgr:onTaskStatueEvent eventName, msg = ", eventName, msg)
  local taskType = tostring(UserTaskReportType.UserTaskReportType_WorldCupShare)
  local shareTaskData = instance:getTaskDataByType(taskType, msg.data)
  local task_id = shareTaskData.task_id
  MiniLog("shareTaskData =", shareTaskData)
  if shareTaskData.task_status == TaskStatueTreasureEnum.TaskCompleted then
    CompetitionLotteryService:CreateTaskMsg()
    CompetitionLotteryService:SetReceiveGift(task_id)
    CompetitionLotteryService:SendTaskMsg()
  end
end

function MiniUICommonShareMgr:getTaskDataByType(type, allTaskData)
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

function MiniUICommonShareMgr:reportEvent(compId, event_code, sharePlatform)
  if self.reportData then
    sharePlatform = sharePlatform or ""
    local act_id = self.reportData.act_id
    local sceneId = self.reportData.reportSceneId
    MiniLog("MiniUICommonShareMgr:reportEvent:", compId, event_code, sharePlatform)
    standReportEvent(sceneId, "SHARE_PAGE", compId, event_code, {act_id = act_id, standby1 = sharePlatform})
  end
end

function MiniUICommonShareMgr:setReportData(data)
  self.reportData = data
end
