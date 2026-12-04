local ActivityTimeLimitRechargeCommonModel = Class("ActivityTimeLimitRechargeCommonModel")

function ActivityTimeLimitRechargeCommonModel:Create(param)
  return ClassList.ActivityTimeLimitRechargeCommonModel.new(param)
end

function ActivityTimeLimitRechargeCommonModel:Init(param)
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
end

function ActivityTimeLimitRechargeCommonModel:Start(param)
end

function ActivityTimeLimitRechargeCommonModel:SetActivityCfg(cfg)
  self.activityCfg = cfg
  self.taskConfig = self.activityCfg and self.activityCfg.itemConfig
end

function ActivityTimeLimitRechargeCommonModel:checkActivityOK()
  if not self.activityCfg then
    return false
  end
  local basicCondition = self.activityCfg.basicConfig and self.activityCfg.basicConfig.basicCondition
  if self.ActivityTimeLimitRechargeManager:checkActivityBasicConditionOK(basicCondition) then
    return true
  end
  return false
end

function ActivityTimeLimitRechargeCommonModel:GetRemainTime()
  if not self.activityCfg then
    return "0"
  end
  self.activityEndTime = self.activityCfg.basicConfig.basicCondition.timestampEnd
  if self.activityCfg.basicConfig.basicCondition.localTimeSwitch == 1 then
    self.activityEndTime = self.activityEndTime - GameZoneCsv:getTimeZone(get_game_country()) * 60
  end
  local activityEndTime = self.activityEndTime
  local remainTime = activityEndTime - getServerTime()
  local playTimeStr
  if remainTime <= 0 then
    playTimeStr = GetS(103362)
  elseif remainTime < 60 then
    playTimeStr = "0" .. GetS(4975) .. tostring(remainTime) .. GetS(70439)
  elseif remainTime < 3600 then
    playTimeStr = tostring(math.floor(remainTime / 60)) .. GetS(4975) .. tostring(remainTime % 60) .. GetS(70439)
  elseif remainTime < 86400 then
    playTimeStr = tostring(math.floor(remainTime / 60 / 60)) .. GetS(55443) .. tostring(math.floor(remainTime % 3600 / 60)) .. GetS(4975)
  else
    playTimeStr = tostring(math.floor(remainTime / 60 / 60 / 24)) .. GetS(70436) .. tostring(math.floor(remainTime % 86400 / 3600)) .. GetS(55443)
  end
  return playTimeStr
end

function ActivityTimeLimitRechargeCommonModel:CheckTaskConditionIsSame()
  if not self.taskConfig then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:GetTaskGroupMainTargetID no self.taskConfig")
    return
  end
  if not self.taskConfig[1] then
    DebugRechargeActivityPrint("TimeLimitAddUpConsumeModel:GetTaskGroupMainTargetID no Config[index]", index)
    return
  end
  local conditionNum, conditionId
  for index, value in ipairs(self.taskConfig) do
    local conditions = value.conditions
    local conditionTypeId = conditions and conditions[1] and conditions[1].conditionTypeId
  end
  return conditionTypeId
end

function ActivityTimeLimitRechargeCommonModel:GetMaxNeedQuantity()
  if not self.taskConfig then
    DebugRechargeActivityPrint("ActivityTimeLimitRechargeCommonModel:GetProgressMax no self.taskConfig")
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
