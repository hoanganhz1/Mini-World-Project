local activity_home_patModel = Class("activity_home_patModel", ClassList.UIBaseModel)

function activity_home_patModel:Create(param)
  return ClassList.activity_home_patModel.new(param)
end

function activity_home_patModel:Init(param)
  self.super:Init(param)
end
