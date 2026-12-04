local TaskAwardModel = Class("TaskAwardModel", ClassList.UIBaseModel)

function TaskAwardModel:Create(param)
  return ClassList.TaskAwardModel.new(param)
end

function TaskAwardModel:Init(param)
  self.super:Init(param)
end

function TaskAwardModel:SetIncomingParam(param)
  self.awardInfo = param.awardInfo
  self.getAwardType = param.getType
  self.actGiftType = param.actGiftType
end

function TaskAwardModel:GetAwardInfo()
  return self.awardInfo
end

function TaskAwardModel:GetAwardByIdx(idx)
  return self.awardInfo[idx]
end

function TaskAwardModel:GetAwardType()
  return self.getAwardType
end

function TaskAwardModel:GetActGiftType()
  return self.actGiftType or 0
end
