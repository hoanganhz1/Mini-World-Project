local main_blueprintModel = Class("main_blueprintModel", ClassList.UIBaseModel)

function main_blueprintModel:Create(param)
  return ClassList.main_blueprintModel.new(param)
end

function main_blueprintModel:Init(param)
  self.super:Init(param)
end
