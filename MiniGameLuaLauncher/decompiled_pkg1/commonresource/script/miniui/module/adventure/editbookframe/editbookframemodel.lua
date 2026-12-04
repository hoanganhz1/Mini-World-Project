local EditBookFrameModel = Class("EditBookFrameModel", ClassList.UIBaseModel)

function EditBookFrameModel:Create(param)
  return ClassList.EditBookFrameModel.new(param)
end

function EditBookFrameModel:Init(param)
  self.super:Init(param)
end
