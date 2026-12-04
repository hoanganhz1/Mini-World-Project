local ObjOperateFrameModel = Class("ObjOperateFrameModel", ClassList.UIBaseModel)

function ObjOperateFrameModel:Create(param)
  return ClassList.ObjOperateFrameModel.new(param)
end

function ObjOperateFrameModel:Init(param)
  self.super:Init(param)
end
