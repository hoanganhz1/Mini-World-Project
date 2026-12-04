local TimeLimitAddUpRechargeModel = Class("TimeLimitAddUpRechargeModel", ClassList.UIBaseModel)

function TimeLimitAddUpRechargeModel:Create(param)
  return ClassList.TimeLimitAddUpRechargeModel.new(param)
end

function TimeLimitAddUpRechargeModel:Init(param)
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
end

function TimeLimitAddUpRechargeModel:Start()
  if not self.CommonModel then
    self.CommonModel = ClassList.ActivityTimeLimitRechargeCommonModel.new()
  end
  self.mapData = {}
  local param = self:GetIncomingParam()
  local activityCfg = param.activityCfg
  self.CommonModel:SetActivityCfg(activityCfg)
end

function TimeLimitAddUpRechargeModel:SetTaskConfig(cfg)
  self.taskConfig = cfg
end

function TimeLimitAddUpRechargeModel:GetTaskConfig()
  return self.taskConfig
end

function TimeLimitAddUpRechargeModel:GetIndexInPanel()
  local param = self:GetIncomingParam()
  return param.index
end

function TimeLimitAddUpRechargeModel:GetActivityID()
  local param = self:GetIncomingParam()
  local activityCfg = param.activityCfg
  local activityID = activityCfg.basicConfig and activityCfg.basicConfig.id
  return activityID
end

function TimeLimitAddUpRechargeModel:GetTaskString()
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

function TimeLimitAddUpRechargeModel:GetProgressMax()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetProgressMax no self.taskConfig")
    return
  end
  local maxNeedQuantity = 0
  for taskIndex, oneTask in ipairs(self.taskConfig) do
    if oneTask.conditions and oneTask.conditions[1] then
      local quantity = oneTask.conditions[1].quantity or 0
      if maxNeedQuantity < quantity then
        maxNeedQuantity = oneTask.conditions[1].quantity
      end
    end
  end
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetProgressMax maxNeedQuantity = ", maxNeedQuantity)
  return maxNeedQuantity
end

function TimeLimitAddUpRechargeModel:GetProgressGranularity(taskGroupData)
  local Granularity = 1
  if taskGroupData and taskGroupData.basicConfig and taskGroupData.basicConfig.showStyleConfig and taskGroupData.basicConfig.showStyleConfig.barLength then
    Granularity = taskGroupData.basicConfig.showStyleConfig.barLength
  end
  return Granularity
end

function TimeLimitAddUpRechargeModel:GiftListData()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GiftListData no self.taskConfig")
    return
  end
  local taskGiftList = {}
  local targetItem = self:GetTaskTargetItemID()
  for taskIndex, oneTask in ipairs(self.taskConfig) do
    local maxNeedQuantity = 0
    if oneTask.conditions and oneTask.conditions[1] and oneTask.conditions[1].quantity then
      maxNeedQuantity = oneTask.conditions[1].quantity
    end
    if oneTask.awards[1] then
      table.insert(taskGiftList, {
        awardid = oneTask.awards[1].awardId,
        awardNum = oneTask.awards[1].quantity,
        progressPos = maxNeedQuantity,
        taskid = oneTask.itemId,
        targetItem = targetItem
      })
    end
  end
  return taskGiftList
end

function TimeLimitAddUpRechargeModel:GetTaskTargetItemID()
  local index = 1
  if not self.taskConfig or not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return -1
  end
  local tastTarget = self.taskConfig[index].conditions
  local targetID = tastTarget and tastTarget[1] and tastTarget[1].relateId or 0
  return targetID
end

function TimeLimitAddUpRechargeModel:GetTaskTargetItemQuantity()
  local index = 1
  if not self.taskConfig or not self.taskConfig[index] then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  local tastTarget = self.taskConfig[index].conditions
  local quantity = tastTarget and tastTarget[1] and tastTarget[1].quantity or 0
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID tastTarget", table.tostring(tastTarget))
  return quantity
end

local type_recharge = 13013
local type_consume = 10

function TimeLimitAddUpRechargeModel:GetTaskProgress()
  local index = 1
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  index = #self.taskConfig
  local taskid = self.taskConfig[index].itemId
  local progress = self.ActivityTimeLimitRechargeManager:GetTaskProgressByTaskID(taskid)
  return progress
end

function TimeLimitAddUpRechargeModel:GetTaskGroupStatus()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  local taskGroupStatus = GetInst("ActivityTimeLimitRechargeManager"):GetTaskGroupStatus(self.taskConfig)
  return taskGroupStatus
end

function TimeLimitAddUpRechargeModel:GetTaskGroupMainTargetID()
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

function TimeLimitAddUpRechargeModel:getAlreadyChargeNum()
end

function TimeLimitAddUpRechargeModel:getRemainChargeNum(currentNum)
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeModel:GetTaskTargetItemID no self.taskConfig")
    return
  end
  local remain = -1
  local targetIndex = 0
  for _, config in ipairs(self.taskConfig) do
    local tastTarget = config.conditions
    local quantity = tastTarget and tastTarget[1] and tastTarget[1].quantity or 0
    local range = quantity - currentNum
    if 0 < range and (remain > range or remain < 0) then
      remain = range
    end
  end
  if remain < 0 then
    remain = 0
  end
  return remain, targetIndex
end

function TimeLimitAddUpRechargeModel:GetAdImageAmount()
  local param = self:GetIncomingParam()
  local activityCfg = param.activityCfg
  local langcfg = GetInst("ActivityTimeLimitRechargeManager"):GetLangConfigFromList(activityCfg.basicConfig and activityCfg.basicConfig.langConfig)
  if langcfg and langcfg.pics then
    local adAmount = #langcfg.pics
    return adAmount
  end
  return 0
end
