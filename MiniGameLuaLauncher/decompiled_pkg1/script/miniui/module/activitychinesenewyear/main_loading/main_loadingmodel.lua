local main_loadingModel = Class("main_loadingModel", ClassList.UIBaseModel)

function main_loadingModel:Create(param)
  return ClassList.main_loadingModel.new(param)
end

function main_loadingModel:Init(param)
  self.super:Init(param)
end
