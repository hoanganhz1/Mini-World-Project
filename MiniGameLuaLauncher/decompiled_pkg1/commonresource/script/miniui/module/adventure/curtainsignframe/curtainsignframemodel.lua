local curtainSignFrameModel = ClassEx("curtainSignFrameModel", ClassList.UIBaseModel)

function curtainSignFrameModel:Create(param)
  return ClassList.curtainSignFrameModel.new(param)
end

function curtainSignFrameModel:Init(param)
  self.super:Init(param)
end
