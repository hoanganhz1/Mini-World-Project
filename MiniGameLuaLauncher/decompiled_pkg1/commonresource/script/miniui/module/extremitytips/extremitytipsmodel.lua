local extremityTipsModel = Class("extremityTipsModel", ClassList.UIBaseModel)

function extremityTipsModel:Create(param)
  return ClassList.extremityTipsModel.new(param)
end

function extremityTipsModel:Init(param)
  self.super:Init(param)
end

return extremityTipsModel
