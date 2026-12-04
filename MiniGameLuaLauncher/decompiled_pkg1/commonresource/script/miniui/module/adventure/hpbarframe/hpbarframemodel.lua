local HpBarFrameModel = Class("HpBarFrameModel", ClassList.UIBaseModel)

function HpBarFrameModel:Create(param)
  return ClassList.HpBarFrameModel.new(param)
end

function HpBarFrameModel:Init(param)
  self.super:Init(param)
end
