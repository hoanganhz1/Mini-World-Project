local MaskModel = Class("MaskModel", ClassList.UIBaseModel)

function MaskModel:Create(param)
  return ClassList.MaskModel.new(param)
end

function MaskModel:Init(param)
  self.super:Init(param)
end
