local TeamupMainModel = Class("TeamupMainModel", ClassList.UIBaseModel)

function TeamupMainModel:Create(param)
  return ClassList.TeamupMainModel.new(param)
end

function TeamupMainModel:Init(param)
  self.super:Init(param)
end
