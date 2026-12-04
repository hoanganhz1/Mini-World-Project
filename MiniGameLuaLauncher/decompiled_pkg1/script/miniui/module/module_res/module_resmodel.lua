local module_resModel = Class("module_resModel", ClassList.UIBaseModel)

function module_resModel:Create(param)
  return ClassList.module_resModel.new(param)
end

function module_resModel:Init(param)
  self.super:Init(param)
end
