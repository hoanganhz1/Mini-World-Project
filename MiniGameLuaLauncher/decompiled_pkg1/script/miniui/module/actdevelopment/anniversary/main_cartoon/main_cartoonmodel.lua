local main_cartoonModel = Class("main_cartoonModel", ClassList.UIBaseModel)

function main_cartoonModel:Create(param)
  return ClassList.main_cartoonModel.new(param)
end

function main_cartoonModel:Init(param)
  self.super:Init(param)
end
