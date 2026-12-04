local UserTaskTriggerManager = Class("UserTaskTriggerManager")
local default_condition_sub_id = "default_condition_sub_id"
local default_condition_id = -1
local waitTime = 2
local maxWaitTime = waitTime + 1
local waitSeq
local isPlayThread = false
_G.UserTaskTriggerManager = nil
local triggerTime = 0

function UserTaskTriggerManager:GetInst()
  if not _G.UserTaskTriggerManager then
    _G.UserTaskTriggerManager = ClassList.UserTaskTriggerManager.instance()
  end
  return _G.UserTaskTriggerManager
end

local S_TaskData = {
  taskType = "taskType",
  taskID = 100,
  taskConditions = {},
  taskCallback = nil
}

function UserTaskTriggerManager:Init()
  if not self.define then
    self.define = {}
  end
  self.define.TaskType = {InGame = "InGame"}
  self.taskList = {}
  self.triggerInfoList = {}
  self.triggerValueDic = {}
end

function UserTaskTriggerManager:ResetUserTask()
  self.taskList = {}
end

function UserTaskTriggerManager:InitUserTask()
  if not isPlayThread then
    isPlayThread = true
    self:OnTick()
  end
end

function UserTaskTriggerManager:RegUserTask(condition_type, condition_id, taskContent, condition_sub_id, taskIndex)
  if not (condition_type and taskContent) or not taskContent.callback then
    print("UserTaskTriggerManager:RegUserTask failed!")
    return
  end
  condition_sub_id = condition_sub_id or default_condition_sub_id
  condition_id = condition_id or default_condition_id
  local task_type_dic = self.taskList[condition_type]
  if not task_type_dic then
    self.taskList[condition_type] = {}
    task_type_dic = self.taskList[condition_type]
  end
  local task_type_id_dic = task_type_dic[condition_id]
  if not task_type_id_dic then
    task_type_dic[condition_id] = {}
    task_type_id_dic = task_type_dic[condition_id]
  end
  local task_type_id_subId_list = task_type_id_dic[condition_sub_id]
  if not task_type_id_subId_list then
    task_type_id_dic[condition_sub_id] = {}
    task_type_id_subId_list = task_type_id_dic[condition_sub_id]
  end
  taskContent.KeyStr = ""
  for i, v in ipairs(task_type_id_subId_list) do
    if v.KeyStr == taskContent.KeyStr then
      return
    end
  end
  table.insert(task_type_id_subId_list, taskContent)
end

function UserTaskTriggerManager:GetTaskKey(taskContent, taskIndex)
  taskIndex = taskIndex or ""
  return string.format("%s_%s_%s", taskContent.regStr, taskContent.taskId, taskIndex)
end

function UserTaskTriggerManager:printTaskList()
  print("UserTaskTriggerManager:printTaskList")
  for key2, v in pairs(self.taskList) do
    for key1, v2 in pairs(v) do
      for _, v3 in pairs(v2) do
        print("v3 count is ", #v3)
      end
    end
  end
end

function UserTaskTriggerManager:RegUserTaskByTable(condition_type, condition_id, taskContent_table, condition_sub_id_table)
  for i, condition_sub_id in pairs(condition_sub_id_table) do
    self:RegUserTask(condition_type, condition_id, taskContent_table[i], condition_sub_id)
  end
end

function UserTaskTriggerManager:TriggerUserTask(condition_type, condition_id, condition_id_value, condition_sub_id_value, condition_sub_id, now)
  if tonumber(condition_type) == UserTaskReportType.UserTaskReportType_DriftBottle then
    condition_id = "-1"
  end
  if tonumber(condition_type) == UserTaskReportType.UserTaskReportType_DEAL then
    if not condition_sub_id_value then
      condition_sub_id = condition_id_value
    end
    condition_id_value = 1
  end
  self:triggerUserTaskInvoke(condition_type, condition_id, condition_id_value, condition_sub_id_value, condition_sub_id, now)
  if condition_id ~= nil and condition_id ~= default_condition_id then
    self:triggerUserTaskInvoke(condition_type, default_condition_id, condition_id_value, condition_sub_id_value, condition_sub_id, now)
  end
end

function UserTaskTriggerManager:triggerUserTaskInvoke(condition_type, condition_id, condition_id_value, condition_sub_id_value, condition_sub_id, now)
  if tonumber(condition_type) == 0 and tonumber(condition_sub_id_value) == -1 then
    return
  end
  if not condition_type then
    MiniLog("UserTaskTriggerManager:TriggerUserTask failed!", condition_type, condition_id)
    return
  end
  if condition_sub_id == -1 then
    condition_sub_id = nil
  end
  condition_sub_id = condition_sub_id or default_condition_sub_id
  condition_id = condition_id or default_condition_id
  condition_sub_id_value = condition_sub_id_value or 0
  local type_task_dic = self.taskList[condition_type]
  local id_type_task_dic = type_task_dic and type_task_dic[condition_id]
  local subId_id_type_task_list = id_type_task_dic and id_type_task_dic[condition_sub_id]
  if not subId_id_type_task_list then
    print("not have reg task", condition_type, condition_id, condition_sub_id)
    return
  end
  local trig_type_dic, trig_type_id_dic, triggerValue
  trig_type_dic = self.triggerValueDic[condition_type]
  trig_type_id_dic = trig_type_dic and trig_type_dic[condition_id]
  triggerValue = trig_type_id_dic and trig_type_id_dic[condition_sub_id]
  if triggerValue then
    local triggerType = subId_id_type_task_list[1].triggerType
    if triggerType == 1 then
      triggerValue.condition_id_value = condition_id_value + triggerValue.condition_id_value
      triggerValue.condition_sub_id_value = condition_sub_id_value + triggerValue.condition_sub_id_value
    elseif triggerType == 2 then
      triggerValue.condition_id_value = math.max(condition_id_value, triggerValue.condition_id_value)
      triggerValue.condition_sub_id_value = math.max(condition_sub_id_value, triggerValue.condition_sub_id_value)
    end
  else
    local triggerType = subId_id_type_task_list[1].triggerType
    if triggerType ~= 1 and triggerType ~= 2 then
      now = true
    end
    if not trig_type_dic then
      self.triggerValueDic[condition_type] = {}
      trig_type_dic = self.triggerValueDic[condition_type]
    end
    if not trig_type_id_dic then
      self.triggerValueDic[condition_type][condition_id] = {}
      trig_type_id_dic = self.triggerValueDic[condition_type][condition_id]
    end
    local taskValue = {}
    taskValue.condition_sub_id_value = condition_sub_id_value
    taskValue.condition_id_value = condition_id_value
    trig_type_id_dic[condition_sub_id] = taskValue
    local taskInfo = {}
    taskInfo.condition_type = condition_type
    taskInfo.condition_id = condition_id
    taskInfo.condition_sub_id = condition_sub_id
    table.insert(self.triggerInfoList, taskInfo)
  end
  if os.time() - triggerTime > maxWaitTime then
    self:OnTick()
  end
  if now then
    self:OnTick()
  end
end

function UserTaskTriggerManager:OnTick()
  triggerTime = os.time()
  local triggerTasks = {}
  for i, taskInfo in ipairs(self.triggerInfoList) do
    local trig_type_dic, trig_type_id_dic, taskTriggerValue
    trig_type_dic = self.triggerValueDic[taskInfo.condition_type]
    trig_type_id_dic = trig_type_dic and trig_type_dic[taskInfo.condition_id]
    taskTriggerValue = trig_type_id_dic and trig_type_id_dic[taskInfo.condition_sub_id]
    local reg_type_dic, reg_type_id_dic, reg_type_id_subId_list
    reg_type_dic = self.taskList[taskInfo.condition_type]
    reg_type_id_dic = reg_type_dic[taskInfo.condition_id]
    reg_type_id_subId_list = reg_type_id_dic[taskInfo.condition_sub_id]
    local triggerInfo = {
      condition_type = taskInfo.condition_type,
      condition_id = taskInfo.condition_id,
      condition_id_value = taskTriggerValue.condition_id_value
    }
    table.insert(triggerTasks, triggerInfo)
  end
  if 0 < #triggerTasks then
    TaskApi:InvokeTriggerTasks(triggerTasks)
  end
  self.triggerInfoList = {}
  self.triggerValueDic = {}
  if waitSeq then
    threadpool.kick(waitSeq)
  end
  waitSeq = threadpool:delay(waitTime, function()
    self:OnTick()
  end)
end

function UserTaskTriggerManager:UnRegUserTask(condition_type, condition_id, taskContent, condition_sub_id, taskIndex)
  if not condition_type then
    print("UserTaskTriggerManager:UnRegUserTask failed!")
    return
  end
  taskContent.KeyStr = self:GetTaskKey(taskContent, taskIndex)
  condition_id = condition_id or default_condition_id
  condition_sub_id = condition_sub_id or default_condition_sub_id
  local reg_type_dic, reg_type_id_dic, reg_type_id_subId_list
  reg_type_dic = self.taskList[condition_type]
  reg_type_id_dic = reg_type_dic and reg_type_dic[condition_id]
  reg_type_id_subId_list = reg_type_id_dic and reg_type_id_dic[condition_sub_id]
  if not reg_type_id_subId_list then
    return
  end
  if reg_type_id_subId_list then
    for i = #reg_type_id_subId_list, 1, -1 do
      local taskData = reg_type_id_subId_list[i]
      if taskData.KeyStr == taskContent.KeyStr then
        table.remove(reg_type_id_subId_list, i)
      end
    end
  end
  if not next(reg_type_id_subId_list) then
    reg_type_id_dic[condition_sub_id] = nil
  end
  if not next(reg_type_id_dic) then
    reg_type_dic[condition_id] = nil
  end
  if not next(reg_type_dic) then
    self.taskList[condition_type] = nil
  end
end

function UserTaskTriggerManager:UnRegUserTaskByType(condition_type)
  self.taskList[condition_type] = nil
end
