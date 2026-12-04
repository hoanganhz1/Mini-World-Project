local CompMsgDetailFrameModel = Class("CompMsgDetailFrameModel", ClassList.UIBaseModel)

function CompMsgDetailFrameModel:Create(param)
  return ClassList.CompMsgDetailFrameModel.new(param)
end

function CompMsgDetailFrameModel:Init(param)
  self.super:Init(param)
end
