local Integral_taskModel = Class("Integral_taskModel", ClassList.UIBaseModel)

function Integral_taskModel:Create(param)
  return ClassList.Integral_taskModel.new(param)
end

function Integral_taskModel:Init(param)
  self.super:Init(param)
end

return Integral_taskModel
