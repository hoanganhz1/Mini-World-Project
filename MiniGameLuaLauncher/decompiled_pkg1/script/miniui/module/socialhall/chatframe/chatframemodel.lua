local ChatFrameModel = Class("ChatFrameModel", ClassList.UIBaseModel)

function ChatFrameModel:Create(param)
  return ClassList.ChatFrameModel.new(param)
end

function ChatFrameModel:Init(param)
  self.super:Init(param)
end
