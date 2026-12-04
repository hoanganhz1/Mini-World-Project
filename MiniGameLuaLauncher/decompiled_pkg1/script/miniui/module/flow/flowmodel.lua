local flowModel = Class("flowModel", ClassList.UIBaseModel)

function flowModel:Create(param)
  return ClassList.flowModel.new(param)
end

function flowModel:Init(param)
  self.super:Init(param)
end

return flowModel
