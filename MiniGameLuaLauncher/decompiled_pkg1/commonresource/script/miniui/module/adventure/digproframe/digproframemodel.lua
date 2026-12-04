local digproFrameModel = Class("digproFrameModel", ClassList.UIBaseModel)

function digproFrameModel:Create(param)
  return ClassList.digproFrameModel.new(param)
end

function digproFrameModel:Init(param)
  self.super:Init(param)
end
