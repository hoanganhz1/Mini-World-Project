local TimeLimitAddUpConsumeModel = Class("TimeLimitAddUpConsumeModel", ClassList.UIBaseModel)

function TimeLimitAddUpConsumeModel:Create(param)
  return ClassList.TimeLimitAddUpConsumeModel.new(param)
end

function TimeLimitAddUpConsumeModel:Init(param)
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
end

function TimeLimitAddUpConsumeModel:Start()
  if not self.CommonModel then
    self.CommonModel = ClassList.ActivityTimeLimitRechargeCommonModel.new()
  end
  self.mapData = {}
  local param = self:GetIncomingParam()
  local activityCfg = param.activityCfg
  self.CommonModel:SetActivityCfg(activityCfg)
end

function TimeLimitAddUpConsumeModel:MakeSingleLineTaskData(index)
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:MakeSingleLineTaskData no self.taskConfig")
    return
  end
  if not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:MakeSingleLineTaskData no Config[index]", index)
    return
  end
  local taskViewData = {}
  taskViewData.taskName = self.taskConfig[index].langsDesc[tostring(get_game_lang())] or self.taskConfig[index].defaultLangDesc or "---"
  taskViewData.taskGiftList = {}
  for idx, value in ipairs(self.taskConfig[index].awards) do
    table.insert(taskViewData.taskGiftList, {
      id = value.awardId,
      num = value.quantity
    })
  end
  local taskTarget = self.taskConfig[index].conditions
  taskViewData.taskTarget = taskTarget
  taskViewData.taskid = self.taskConfig[index].itemId
  taskViewData.taskStatus = self:GetTaskStatusByIndex(index)
  taskViewData.taskProgress = self:GetTaskProgress(index)
  taskViewData.jumpPosition = self.taskConfig[index].jumpPosition
  taskViewData.jumpPositionId = self.taskConfig[index].jumpPositionId
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:MakeSingleLineTaskData taskViewData", table.tostring(taskViewData))
  return taskViewData
end

function TimeLimitAddUpConsumeModel:SetTaskConfig(cfg)
  self.taskConfig = cfg
end

function TimeLimitAddUpConsumeModel:GetTaskConfig()
  return self.taskConfig
end

function TimeLimitAddUpConsumeModel:GetIndexInPanel()
  local param = self:GetIncomingParam()
  return param.index
end

function TimeLimitAddUpConsumeModel:GetActivityID()
  local param = self:GetIncomingParam()
  local activityCfg = param.activityCfg
  local activityID = activityCfg.basicConfig and activityCfg.basicConfig.id
  return activityID
end

function TimeLimitAddUpConsumeModel:GetTaskString()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitFirstRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return 0
  end
  local fullStr = ""
  for index, value in ipairs(self.taskConfig) do
    local taskid = self.taskConfig[index].itemId
    if 2 <= index then
      fullStr = fullStr .. "#"
    end
    fullStr = fullStr .. tostring(taskid)
  end
  return fullStr
end

function TimeLimitAddUpConsumeModel:GetTaskStatusByIndex(index)
  if not self.taskConfig or not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  local taskid = self.taskConfig[index].itemId
  local taskStatus = self.ActivityTimeLimitRechargeManager:GetTaskStatusByTaskID(taskid)
  return taskStatus
end

function TimeLimitAddUpConsumeModel:GetTaskProgress(index)
  if not self.taskConfig or not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  local taskid = self.taskConfig[index].itemId
  local progress = self.ActivityTimeLimitRechargeManager:GetTaskProgressByTaskID(taskid)
  return progress
end

function TimeLimitAddUpConsumeModel:GetTaskGroupStatus()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  local taskGroupStatus = GetInst("ActivityTimeLimitRechargeManager"):GetTaskGroupStatus(self.taskConfig)
  return taskGroupStatus
end

function TimeLimitAddUpConsumeModel:GetTaskGroupMainTargetID()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:GetTaskGroupMainTargetID no self.taskConfig")
    return
  end
  if not self.taskConfig[1] then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:GetTaskGroupMainTargetID no Config[index]", index)
    return
  end
  local conditions = self.taskConfig[1].conditions
  local conditionTypeId = conditions and conditions[1] and conditions[1].conditionTypeId
  return conditionTypeId
end

function TimeLimitAddUpConsumeModel:GetTaskGroupMainRelateId()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:GetTaskGroupMainTargetID no self.taskConfig")
    return
  end
  if not self.taskConfig[1] then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:GetTaskGroupMainTargetID no Config[index]", index)
    return
  end
  local conditions = self.taskConfig[1].conditions
  local conditionTypeId = conditions and conditions[1] and conditions[1].relateId
  return conditionTypeId
end

function TimeLimitAddUpConsumeModel:GetTaskGroupMainJumpPositionCfg()
  local index = 1
  if not self.taskConfig or not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:MakeSingleLineTaskData no self.taskConfig")
    return
  end
  local taskViewData = {}
  taskViewData.jumpPosition = self.taskConfig[index].jumpPosition
  taskViewData.jumpPositionId = self.taskConfig[index].jumpPositionId
  return taskViewData
end
