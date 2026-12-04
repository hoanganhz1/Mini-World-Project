local main_letterModel = Class("main_letterModel", ClassList.UIBaseModel)

function main_letterModel:Create(param)
  return ClassList.main_letterModel.new(param)
end

function main_letterModel:Init(param)
  self.super:Init(param)
end
