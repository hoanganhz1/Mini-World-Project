local activity_rulesModel = Class("activity_rulesModel", ClassList.UIBaseModel)

function activity_rulesModel:Create(param)
  return ClassList.activity_rulesModel.new(param)
end

function activity_rulesModel:Init(param)
  self.super:Init(param)
end
