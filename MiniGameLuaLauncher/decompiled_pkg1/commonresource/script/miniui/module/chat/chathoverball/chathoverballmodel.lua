local ChatHoverBallModel = Class("ChatHoverBallModel", ClassList.UIBaseModel)

function ChatHoverBallModel:Create(param)
  return ClassList.ChatHoverBallModel.new(param)
end

function ChatHoverBallModel:Init(param)
  self.super:Init(param)
end
