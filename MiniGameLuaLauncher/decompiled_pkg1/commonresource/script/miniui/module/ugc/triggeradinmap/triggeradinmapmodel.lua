local TriggerAdInMapModel = Class("TriggerAdInMapModel", ClassList.UIBaseModel)

function TriggerAdInMapModel:Create(param)
  return ClassList.TriggerAdInMapModel.new(param)
end

function TriggerAdInMapModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function TriggerAdInMapModel:InitData()
  self.data.timeVal = 0
  self.data.timeSwitch = true
  self.define.timeOut = 15
end

function TriggerAdInMapModel:ResetData()
  self.data.timeVal = 0
  self.data.timeSwitch = true
end

function TriggerAdInMapModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function TriggerAdInMapModel:GetIncomingParam()
  return self.data.incomingParam
end

function TriggerAdInMapModel:GetTimeVal()
  return self.data.timeVal
end

function TriggerAdInMapModel:SetTimeVal(val)
  self.data.timeVal = val
end

function TriggerAdInMapModel:IsTimeSwitchOn()
  return self.data.timeSwitch
end

function TriggerAdInMapModel:SetTimeSwitchOn(switch)
  self.data.timeSwitch = switch
end

function TriggerAdInMapModel:GetDefaultTimeOut()
  return self.define.timeOut
end
