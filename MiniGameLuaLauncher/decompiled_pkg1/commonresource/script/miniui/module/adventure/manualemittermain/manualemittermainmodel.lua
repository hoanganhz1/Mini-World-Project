local ManualEmitterMainModel = Class("ManualEmitterMainModel", ClassList.UIBaseModel)

function ManualEmitterMainModel:Create(param)
  return ClassList.ManualEmitterMainModel.new(param)
end

function ManualEmitterMainModel:Init(param)
  self.super:Init(param)
end
