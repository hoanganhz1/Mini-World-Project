local main_treasureboxModel = Class("main_treasureboxModel", ClassList.UIBaseModel)

function main_treasureboxModel:Create(param)
  return ClassList.main_treasureboxModel.new(param)
end

function main_treasureboxModel:Init(param)
  self.super:Init(param)
end
