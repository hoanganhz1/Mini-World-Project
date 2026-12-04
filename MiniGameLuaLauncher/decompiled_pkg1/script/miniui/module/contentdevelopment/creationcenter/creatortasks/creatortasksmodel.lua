local CreatorTasksModel = Class("CreatorTasksModel", ClassList.UIBaseModel)

function CreatorTasksModel:Create(param)
  return ClassList.CreatorTasksModel.new(param)
end

function CreatorTasksModel:Init(param)
  self.super:Init(param)
end

function CreatorTasksModel:SetIncomingParam(param)
  self.creatorInfo = param.info
  self.taskInfoData = param.taskData
  self.wkGiftData = param.wkGiftData
end

function CreatorTasksModel:GetCreatorInfo()
  return self.creatorInfo
end

function CreatorTasksModel:GetTaskInfoData()
  return self.taskInfoData
end

function CreatorTasksModel:GetTaskInfoDataByIdx(idx)
  return self.taskInfoData[idx] or {}
end

function CreatorTasksModel:GetWkGiftData()
  return self.wkGiftData
end
