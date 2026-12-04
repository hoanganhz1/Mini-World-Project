local TeachingMessageModel = Class("TeachingMessageModel", ClassList.UIBaseModel)

function TeachingMessageModel:Create(param)
  return ClassList.TeachingMessageModel.new(param)
end

function TeachingMessageModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function TeachingMessageModel:InitData()
  self.messagesOut = {}
end

function TeachingMessageModel:ResetData()
end

function TeachingMessageModel:GetMessages()
  return self.messagesOut
end
