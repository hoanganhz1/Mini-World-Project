local thermometerFrameModel = ClassEx("thermometerFrameModel", ClassList.UIBaseModel)

function thermometerFrameModel:Create(param)
  return ClassList.thermometerFrameModel.new(param)
end

function thermometerFrameModel:Init(param)
  self.super:Init(param)
end
