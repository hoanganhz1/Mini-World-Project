local ChatBubbleModel = Class("ChatBubbleModel", ClassList.UIBaseModel)

function ChatBubbleModel:Create(param)
  return ClassList.ChatBubbleModel.new(param)
end

function ChatBubbleModel:Init(param)
  self.super:Init(param)
end
