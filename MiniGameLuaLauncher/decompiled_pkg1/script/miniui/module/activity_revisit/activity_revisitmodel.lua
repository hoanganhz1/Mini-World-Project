local activity_revisitModel = Class("activity_revisitModel", ClassList.UIBaseModel)

function activity_revisitModel:Create(param)
  return ClassList.activity_revisitModel.new(param)
end

function activity_revisitModel:Init(param)
  self.super:Init(param)
end
