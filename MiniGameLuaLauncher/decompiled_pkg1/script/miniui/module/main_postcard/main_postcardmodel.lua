local main_postcardModel = Class("main_postcardModel", ClassList.UIBaseModel)

function main_postcardModel:Create(param)
  return ClassList.main_postcardModel.new(param)
end

function main_postcardModel:Init(param)
  self.super:Init(param)
end
