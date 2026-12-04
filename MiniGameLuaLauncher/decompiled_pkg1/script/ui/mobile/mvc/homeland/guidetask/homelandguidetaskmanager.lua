local HomeLandGuideTaskManager = Class("HomeLandGuideTaskManager")
local instance

function HomeLandGuideTaskManager:GetInst()
  if instance == nil then
    instance = ClassList.HomeLandGuideTaskManager.instance()
  end
  return instance
end

function HomeLandGuideTaskManager:Init()
  self.data = {}
  self.define = {}
  self.timer_gid = {}
  self.showMainState = 0
  self.define.completeType = {
    new_guide_introduce = 11,
    new_guide_farm_dialogue = 12,
    farm_buy = 13,
    farm_plant = 14,
    shop_sell = 15,
    new_guide_breed_dialogue = 16,
    breed_seed = 17,
    new_guide_pet_dialogue = 18,
    pet_get = 19,
    pet_trainning = 20,
    pet_explore_start = 21,
    new_guide_craft_dialogue = 22,
    craft_ask = 23,
    new_guide_building_dialogue = 24,
    craft_block = 25,
    building_map_edit = 26,
    building_map_save = 27,
    new_guide_end_dialogue = 28,
    farm_harvest = 50,
    shop_buy = 51,
    pet_feed = 52,
    breed_harvest = 53,
    go_other_home = 54,
    online_time = 55,
    use_pet_egg = 56,
    building_bag_buy = 57,
    pet_explore_end_by_series = 58
  }
  self:InitData()
end

function HomeLandGuideTaskManager:InitData()
  self.data.showTaskId = 0
  self.data.taskInfo = {}
  self.data.taskFinishCache = {}
  self.data.taskCommitCache = {}
  self.data.taskDailyCache = {}
end

function HomeLandGuideTaskManager:GetTaskInfo()
  return self.data.taskInfo or {}
end

function HomeLandGuideTaskManager:SetTaskChange(taskChange)
  self.data.taskInfo = {}
  for k, v in pairs(taskChange) do
    local task = {}
    task.id = v.id
    task.progress = v.progress or 0
    task.flag = v.flag or 0
    task.is_show = v.is_show or 0
    table.insert(self.data.taskInfo, task)
  end
end

function HomeLandGuideTaskManager:GetShowTaskId()
  return self.data.showTaskId or 0
end

function HomeLandGuideTaskManager:SetTaskMainState(s)
  self.showMainState = s or 0
end

function HomeLandGuideTaskManager:GetTaskMainState()
  return self.showMainState
end

function HomeLandGuideTaskManager:CallExcuteTask(taskInfo)
  if not IsInHomeLandMap() or not IsMyHomeMap() then
    return
  end
  local ctrl = GetInst("UIManager"):GetCtrl("HomeLandGuideTask")
  if ctrl then
    ctrl:ExcuteTask(taskInfo.id, taskInfo.progress)
  end
end

function HomeLandGuideTaskManager:OpenGuideTask()
  GetInst("UIManager"):Open("HomeLandGuideTask", {disableOperateUI = true})
  self.showMainState = 1
end

function HomeLandGuideTaskManager:isTaskFinish(id)
  for _, v in pairs(self.data.taskFinishCache) do
    if v == id then
      return true
    end
  end
  return false
end

function HomeLandGuideTaskManager:isTaskCommit(id)
  for _, v in pairs(self.data.taskCommitCache) do
    if v == id then
      return true
    end
  end
  return false
end

function HomeLandGuideTaskManager:CheckTaskUserItem()
  local list = {
    [16] = true
  }
  for _, v in pairs(self.data.taskInfo) do
    if not self:isTaskFinish(v.id) and not self:isTaskCommit(v.id) and list[v.id] then
      return v.id
    end
  end
  return -1
end

function HomeLandGuideTaskManager:CheckTaskBuy()
  for _, v in pairs(self.data.taskInfo) do
    if v.id == 3 then
      return true
    end
  end
  return false
end

function HomeLandGuideTaskManager:CheckTaskGrow()
  for _, v in pairs(self.data.taskInfo) do
    if v.id == 4 then
      return true
    end
  end
  return false
end

function HomeLandGuideTaskManager:CheckDialogue(taskid)
  if IsUIFrameShown("HomeLandGuideTask") then
    for _, v in pairs(self.data.taskInfo) do
      if v.id == taskid then
        return not self:isTaskFinish(v.id) and not self:isTaskCommit(v.id)
      end
    end
  end
  return false
end

function HomeLandGuideTaskManager:CheckTaskSell()
  for _, v in pairs(self.data.taskInfo) do
    if v.id == 5 then
      return true
    end
  end
  return false
end

function HomeLandGuideTaskManager:CheckTaskIntroduce(taskid)
  for _, v in pairs(self.data.taskInfo) do
    if v.id == taskid then
      return taskid == 1 or taskid == 18
    end
  end
  return false
end

function HomeLandGuideTaskManager:CheckTaskGuide(id)
  local def = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTaskDef", id)
  if def and def.taskType == 1 then
    return true
  end
  return false
end

function HomeLandGuideTaskManager:CheckTaskDaily(id)
  local def = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTaskDef", id)
  if def and def.taskType == 2 then
    return true
  end
  return false
end

function HomeLandGuideTaskManager:ExitTask()
  self:InitData()
  local ctrl = GetInst("UIManager"):GetCtrl("HomeLandGuideTask")
  if ctrl then
    ctrl:ExitTask()
  end
end

function HomeLandGuideTaskManager:GetTaskCompleteNum(taskId)
  local def = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTaskDef", taskId)
  if def then
    return def.completeTimes
  end
  return 0
end

function HomeLandGuideTaskManager:IsGuide()
  local isGuide = true
  if next(self.data.taskDailyCache) then
    isGuide = false
  end
  return isGuide
end

function HomeLandGuideTaskManager:IsNeedShowCompleteNum(taskId)
  if taskId ~= 1 then
    return true
  end
  return false
end

function HomeLandGuideTaskManager:ChangeDialogueState(s)
  local ctrl = GetInst("UIManager"):GetCtrl("HomeLandGuideTask")
  if ctrl then
    ctrl:ChangeState(1)
  end
end

function HomeLandGuideTaskManager:NotifyRspTaskInfo(data)
  if data then
    self:InitData()
    if not IsInHomeLandMap() or not IsMyHomeMap() then
      return
    end
    local taskChange = data.accepted or {}
    self.data.taskCommitCache = data.committed or {}
    self.data.taskDailyCache = data.daily_task or {}
    self:SetTaskChange(taskChange)
    self:UpdateTaskChange(taskChange, data.finished, data.daily_task, true)
    if self.data.showTaskId > 0 and not IsUIFrameShown("HomeLandGuideTask") then
      self:OpenGuideTask()
    end
    self:UpdateShowGuideTask()
  end
end

function HomeLandGuideTaskManager:TaskNotify(data)
  print("TaskNotifyTaskNotify", data)
  if data then
    local taskChange = data.taskChange or {}
    local taskFinish = data.taskFinish or {}
    self:UpdateTaskChange(data.taskChange, data.taskFinish, data.taskDaily)
    self:UpdateShowGuideTask()
    if next(taskFinish) then
      self:UpdateDailyCompleteNum()
    end
  end
end

function HomeLandGuideTaskManager:UpdateTaskShowID(change, taskDaily)
  if self:IsGuide() then
    if next(change) then
      self.data.showTaskId = change[1].id or 0
    end
  elseif taskDaily and taskDaily.showid then
    self.data.showTaskId = taskDaily.showid or 0
  end
end

function HomeLandGuideTaskManager:UpdateTaskChange(change, finish, taskDaily, init)
  print("UpdateTaskChangeUpdateTaskChange", change, finish, taskDaily, self.showMainState)
  local taskChange = change or {}
  local taskTempChange = change or {}
  local taskFinish = finish or {}
  for _, v in pairs(taskFinish) do
    table.insert(self.data.taskFinishCache, v)
    table.insert(taskTempChange, {
      id = v,
      progress = self:GetTaskCompleteNum(v)
    })
  end
  self:UpdateTaskShowID(taskTempChange, taskDaily)
  if self:IsGuide() then
    if next(taskTempChange) then
      self:SetTaskChange(taskTempChange)
    end
  else
    if taskDaily and taskDaily.showid then
      standReportEvent("631", "MINI_MY_HOMELAND_DAILYTASK", "TaskList", "view", {
        standby1 = self.data.showTaskId
      })
    end
    local taskInfo = self:GetTaskInfo()
    for k, v in pairs(taskInfo) do
      v.is_show = 0
      if v.id == self.data.showTaskId then
        v.is_show = 1
      end
      for _, _val in pairs(taskChange) do
        if v.id == _val.id then
          v.progress = _val.progress
          break
        end
      end
    end
  end
  if IsMyHomeMap() then
    threadpool:delay(0.2, function()
      for k, v in pairs(taskFinish) do
        GetInst("HomeLandService"):ReqTaskCommit(v)
      end
    end)
  end
end

function HomeLandGuideTaskManager:NotifyRspTaskCommit(data, userdata)
  print("NotifyRspTaskCommitNotifyRspTaskCommit", data)
  GetInst("HomeLandService"):ProcessNetworkRespData(data)
  local id = userdata.id or 0
  
  local function removeTaskCache()
    for k, v in pairs(self.data.taskFinishCache) do
      if v == id then
        table.remove(self.data.taskFinishCache, k)
        break
      end
    end
    for k, v in pairs(self.data.taskInfo) do
      if v.id == id then
        table.remove(self.data.taskInfo, k)
        break
      end
    end
    for k, v in pairs(self.timer_gid) do
      if v.id == id then
        table.remove(self.timer_gid, k)
        break
      end
    end
  end
  
  removeTaskCache()
  if not next(self.timer_gid) then
    threadpool:notify("EnterTimeHome", ErrorCode.FAILED)
  end
  table.insert(self.data.taskCommitCache, id)
  if id == 18 then
    self:ExitTask()
    threadpool:delay(2, function()
      GetInst("HomeLandService"):ReqTaskInfo()
    end)
    return
  end
  if data and next(data) and self:CheckTaskDaily(id) then
    local taskMain = GetInst("MiniUIManager"):GetUI("MiniUITaskMain")
    if taskMain then
      taskMain:updateTaskInfo()
    end
    if self.data.showTaskId == 0 then
      ShowGameTipsWithoutFilter(GetS(101104), 3)
      GetInst("MiniUIManager"):CloseUI("MiniUITaskMain")
    end
    if not IsUIFrameShown("HomeLandGuideTask") then
      self:OpenGuideTask()
    end
    local ctrl = GetInst("UIManager"):GetCtrl("HomeLandGuideTask")
    if ctrl then
      ctrl:ShowReward(id)
    end
  end
end

function HomeLandGuideTaskManager:IsGiveup(id)
  for _, v in pairs(self.data.taskInfo) do
    if v.id == id and v.flag == 1 then
      return true
    end
  end
  return false
end

function HomeLandGuideTaskManager:IsComplete(id)
  if self:isTaskFinish(id) or self:isTaskCommit(id) then
    return true
  end
  return false
end

function HomeLandGuideTaskManager:GetTaskByData(id)
  for _, v in pairs(self.data.taskInfo) do
    if v.id == id then
      return v
    end
  end
  return nil
end

function HomeLandGuideTaskManager:CheckPetEnterFriendHome()
  local isTest, data = self:IsTest(self.define.completeType.go_other_home)
  if isTest then
    local allpet = GetInst("HomeLandDataManager"):GetAllPetData()
    local hasAnyIdlePet = false
    for _, v in ipairs(allpet) do
      local state = GetStateByServerId(v.pet_server_id, v)
      if tonumber(state) == 3 then
        hasAnyIdlePet = true
        break
      end
    end
    if hasAnyIdlePet then
      for _, v in pairs(data) do
        GetInst("HomeLandService"):ReqTaskFinishInfo(v.id)
      end
    end
    return hasAnyIdlePet
  end
  return false
end

function HomeLandGuideTaskManager:IsTest(type)
  local data = {}
  for _, v in pairs(self.data.taskInfo) do
    if v.flag == 0 then
      local def = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTaskDef", v.id)
      if def and def.completeType == type then
        if self:IsGuide() then
          table.insert(data, v)
        elseif not self:IsDailyComplete() and not self:IsComplete(v.id) then
          table.insert(data, v)
        end
      end
    end
  end
  if next(data) then
    return true, data
  end
  return false, {}
end

function HomeLandGuideTaskManager:CheckEnterFriendHome()
  local isTest, data = self:IsTest(self.define.completeType.go_other_home)
  if isTest then
    for _, v in pairs(data) do
      GetInst("HomeLandService"):ReqTaskFinishInfo(v.id)
    end
  end
  return isTest
end

function HomeLandGuideTaskManager:CheckBuildingMapSave()
  local isTest, data = self:IsTest(self.define.completeType.building_map_save)
  if isTest then
    for _, v in pairs(data) do
      GetInst("HomeLandService"):ReqTaskFinishInfo(v.id)
    end
  end
  return isTest
end

function HomeLandGuideTaskManager:CheckBuildingMapEdit()
  local isTest, data = self:IsTest(self.define.completeType.building_map_edit)
  if isTest then
    for _, v in pairs(data) do
      GetInst("HomeLandService"):ReqTaskFinishInfo(v.id)
    end
  end
  return isTest
end

function HomeLandGuideTaskManager:IsTaskGiveUp(taskid)
  local taskInfo = self:GetTaskInfo()
  for k, v in pairs(taskInfo) do
    if v.id == taskid and v.flag == 1 then
      return true
    end
  end
  return false
end

function HomeLandGuideTaskManager:StopEnterTimeHome(isReq)
  for k, v in pairs(self.timer_gid) do
    if isReq then
      self:ReqTaskEnterTimeHome(v)
    end
  end
  if threadpool:notify("EnterTimeHome", ErrorCode.FAILED) == false then
    print("EnterTimeHome fail")
  else
    print("EnterTimeHomeEnterTimeHome success")
  end
  self.timer_gid = {}
end

function HomeLandGuideTaskManager:ReqTaskEnterTimeHome(timer)
  if not timer then
    return
  end
  if self:IsTaskGiveUp(timer.id) or self:IsComplete(timer.id) then
    return
  end
  local nowTime = AccountManager:getSvrTime()
  local endtime = math.max(math.abs(nowTime - timer.nowTime), 2)
  timer.nowTime = nowTime
  GetInst("HomeLandService"):ReqTaskFinishInfo(timer.id, endtime + 2)
end

function HomeLandGuideTaskManager:CheckEnterTimeHome()
  local isTest, data = self:IsTest(self.define.completeType.online_time)
  if isTest then
    self:StopEnterTimeHome()
    for k, v in pairs(data) do
      local def = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTaskDef", v.id)
      if def then
        local progress = v.progress or 0
        local time = math.max(def.completeTimes - progress, 0)
        if 0 < time then
          table.insert(self.timer_gid, {
            id = v.id,
            time = time,
            flag = false,
            nowTime = AccountManager:getSvrTime()
          })
        end
      end
    end
    if next(self.timer_gid) then
      local timeinterval = 60
      local timeTemp = 0
      threadpool:work(function()
        while true do
          local code = threadpool:wait("EnterTimeHome", 10)
          if code == ErrorCode.TIMEOUT then
            timeTemp = timeTemp + 10
            local isReported = false
            for k, v in pairs(self.timer_gid) do
              local isReq = true
              if self:IsTaskGiveUp(v.id) or self:IsComplete(v.id) then
                isReq = false
              end
              if isReq then
                v.time = v.time - 10
                if not v.flag then
                  if v.time <= 0 then
                    v.flag = true
                    self:ReqTaskEnterTimeHome(v)
                  elseif timeTemp >= timeinterval then
                    isReported = true
                    self:ReqTaskEnterTimeHome(v)
                  end
                end
              end
            end
            if isReported then
              timeTemp = 0
            end
          else
            break
          end
        end
      end)
    end
  end
  return isTest
end

function HomeLandGuideTaskManager:ShowGiveupMessage(id)
  if id == 0 then
    return
  end
  MessageBox(5, GetS(101098), function(btn)
    if btn == "left" then
      GetInst("HomeLandService"):ReqHomelandTaskGiveup(id)
    end
  end)
end

function HomeLandGuideTaskManager:GetDailyTaskNum(id)
  return #self.data.taskInfo or 0
end

function HomeLandGuideTaskManager:UpdateDailyCompleteNum()
  local data = self.data.taskDailyCache
  if next(data) and data.task_completed_num then
    data.task_completed_num = data.task_completed_num + 1
    data.task_completed_num = math.min(data.task_completed_num, data.can_complete_num)
  end
end

function HomeLandGuideTaskManager:IsDailyComplete()
  local data = self.data.taskDailyCache
  if next(data) and data.task_completed_num then
    return data.task_completed_num >= data.can_complete_num
  end
  return false
end

function HomeLandGuideTaskManager:UpdateDailySetDaily(taskId)
  local taskInfo = self:GetTaskInfo()
  for k, v in pairs(taskInfo) do
    v.is_show = 0
    if v.id == taskId then
      v.is_show = 1
      self.data.showTaskId = taskId
      self:CallExcuteTask(v)
    end
  end
end

function HomeLandGuideTaskManager:UpdateDailyGiveupNum(taskId)
  local taskInfo = self:GetTaskInfo()
  for k, v in pairs(taskInfo) do
    if v.id == taskId then
      v.flag = 1
      break
    end
  end
  for k, v in pairs(self.timer_gid) do
    if v.id == taskId then
      table.remove(self.timer_gid, k)
      break
    end
  end
  if not next(self.timer_gid) then
    threadpool:notify("EnterTimeHome", ErrorCode.FAILED)
  end
  local data = self.data.taskDailyCache
  if next(data) and data.task_giveuped_num then
    data.task_giveuped_num = data.task_giveuped_num + 1
    data.task_giveuped_num = math.min(data.task_giveuped_num, data.can_giveup_num)
  end
end

function HomeLandGuideTaskManager:UpdateShowGuideTask()
  print("UpdateShowGuideTask", self.data.showTaskId)
  if self.showMainState == 0 then
    return
  end
  local taskInfo = self:GetTaskInfo()
  for k, v in pairs(taskInfo) do
    if v.id == self.data.showTaskId then
      self:CallExcuteTask(v)
      return
    end
  end
  self:ExitTask()
end

function HomeLandGuideTaskManager:GetTaskDailyData()
  return self.data.taskDailyCache or {}
end

function HomeLandGuideTaskManager:GetTaskFinishData()
  return self.data.taskFinishCache or {}
end

function HomeLandGuideTaskManager:GetTaskCommitData()
  return self.data.taskCommitCache or {}
end

function HomeLandGuideTaskManager:NotifyRspTaskFinish(data, userdata)
  print("NotifyRspTaskFinishNotifyRspTaskFinish", data)
  if data.msg == "success" then
  end
end
