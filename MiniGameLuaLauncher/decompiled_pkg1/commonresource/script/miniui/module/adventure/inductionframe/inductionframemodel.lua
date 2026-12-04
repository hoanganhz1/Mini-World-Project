local inductionFrameModel = Class("inductionFrameModel", ClassList.UIBaseModel)

function inductionFrameModel:Create(param)
  return ClassList.inductionFrameModel.new(param)
end

function inductionFrameModel:Init(param)
  self.super:Init(param)
end
