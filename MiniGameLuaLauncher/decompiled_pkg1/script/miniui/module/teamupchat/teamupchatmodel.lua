local TeamupChatModel = Class("TeamupChatModel", ClassList.UIBaseModel)

function TeamupChatModel:Create(param)
  return ClassList.TeamupChatModel.new(param)
end

function TeamupChatModel:Init(param)
  self.super:Init(param)
end
