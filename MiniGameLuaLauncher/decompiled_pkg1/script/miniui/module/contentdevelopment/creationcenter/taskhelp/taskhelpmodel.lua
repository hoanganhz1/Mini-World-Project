local TaskHelpModel = Class("TaskHelpModel", ClassList.UIBaseModel)

function TaskHelpModel:Create(param)
  return ClassList.TaskHelpModel.new(param)
end

function TaskHelpModel:Init(param)
  self.super:Init(param)
end

function TaskHelpModel:SetIncomingParam(param)
  self.info = param.info
  self.modeType = param.modeType
end

function TaskHelpModel:GetCreatorInfo()
  return self.info
end

function TaskHelpModel:GetModeType()
  return self.modeType
end
