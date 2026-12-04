local main_hbjsModel = Class("main_hbjsModel", ClassList.UIBaseModel)

function main_hbjsModel:Create(param)
  return ClassList.main_hbjsModel.new(param)
end

function main_hbjsModel:Init(param)
  self.super:Init(param)
end
