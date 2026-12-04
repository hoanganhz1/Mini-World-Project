local TeachingModel = Class("TeachingModel", ClassList.UIBaseModel)

function TeachingModel:Create(param)
  return ClassList.TeachingModel.new(param)
end

function TeachingModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function TeachingModel:InitData()
  self.messagesOut = {}
end

function TeachingModel:ResetData()
end

function TeachingModel:GetMessages()
  return self.messagesOut
end
