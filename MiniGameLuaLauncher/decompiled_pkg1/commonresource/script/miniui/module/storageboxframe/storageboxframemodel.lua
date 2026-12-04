local storageBoxFrameModel = Class("storageBoxFrameModel", ClassList.UIBaseModel)

function storageBoxFrameModel:Create(param)
  return ClassList.storageBoxFrameModel.new(param)
end

function storageBoxFrameModel:Init(param)
  self.super:Init(param)
end
