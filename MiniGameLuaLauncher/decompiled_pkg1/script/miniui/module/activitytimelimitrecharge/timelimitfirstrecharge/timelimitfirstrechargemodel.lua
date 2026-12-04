local TimeLimitFirstRechargeModel = Class("TimeLimitFirstRechargeModel", ClassList.UIBaseModel)

function TimeLimitFirstRechargeModel:Create(param)
  return ClassList.TimeLimitFirstRechargeModel.new(param)
end

function TimeLimitFirstRechargeModel:Init(param)
  self.mapData = {}
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
end

function TimeLimitFirstRechargeModel:Start()
  if not self.CommonModel then
    self.CommonModel = ClassList.ActivityTimeLimitRechargeCommonModel.new()
  end
  local param = self:GetIncomingParam()
  local activityCfg = param.activityCfg
  self.CommonModel:SetActivityCfg(activityCfg)
end

function TimeLimitFirstRechargeModel:SetTaskConfig(cfg)
  self.taskConfig = cfg
end

function TimeLimitFirstRechargeModel:GetTaskConfig()
  return self.taskConfig
end

function TimeLimitFirstRechargeModel:GetIndexInPanel()
  local param = self:GetIncomingParam()
  return param.index
end

function TimeLimitFirstRechargeModel:GetActivityID()
  local param = self:GetIncomingParam()
  local activityCfg = param.activityCfg
  local activityID = activityCfg.basicConfig and activityCfg.basicConfig.id
  return activityID
end

function TimeLimitFirstRechargeModel:GetTaskID()
  local index = 1
  if not self.taskConfig or not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitFirstRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return 0
  end
  local taskid = self.taskConfig[index].itemId
  return taskid
end

function TimeLimitFirstRechargeModel:GetTaskStatus()
  local index = 1
  if not self.taskConfig or not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitFirstRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  local taskid = self.taskConfig[index].itemId
  local taskStatus = self.ActivityTimeLimitRechargeManager:GetTaskStatusByTaskID(taskid)
  return taskStatus
end

function TimeLimitFirstRechargeModel:GetTaskProgress()
  local index = 1
  if not self.taskConfig or not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitFirstRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  local taskid = self.taskConfig[index].itemId
  local progress = self.ActivityTimeLimitRechargeManager:GetTaskProgressByTaskID(taskid)
  return progress
end

function TimeLimitFirstRechargeModel:GetTaskGroupMainTargetID()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitFirstRechargeModel:GetTaskGroupMainTargetID no self.taskConfig")
    return
  end
  if not self.taskConfig[1] then
    DebugRechargeActivityPrint("TimeLimitFirstRechargeModel:GetTaskGroupMainTargetID no Config[index]", index)
    return
  end
  local conditions = self.taskConfig[1].conditions
  local conditionTypeId = conditions and conditions[1] and conditions[1].conditionTypeId
  return conditionTypeId
end

function TimeLimitFirstRechargeModel:GetTaskGroupMainRelateId()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitFirstRechargeModel:GetTaskGroupMainTargetID no self.taskConfig")
    return
  end
  if not self.taskConfig[1] then
    DebugRechargeActivityPrint("TimeLimitFirstRechargeModel:GetTaskGroupMainTargetID no Config[index]", index)
    return
  end
  local conditions = self.taskConfig[1].conditions
  local relateId = conditions and conditions[1] and conditions[1].relateId
  return relateId
end
