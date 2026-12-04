local BotConversationsFrameModel = Class("BotConversationsFrameModel", ClassList.UIBaseModel)

function BotConversationsFrameModel:Create(param)
  return ClassList.BotConversationsFrameModel.new(param)
end

function BotConversationsFrameModel:Init(param)
  self.super:Init(param)
end

return BotConversationsFrameModel
