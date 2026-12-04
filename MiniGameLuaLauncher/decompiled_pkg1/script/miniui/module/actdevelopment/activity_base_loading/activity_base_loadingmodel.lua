local activity_base_loadingModel = Class("activity_base_loadingModel", ClassList.UIBaseModel)

function activity_base_loadingModel:Create(param)
  return ClassList.activity_base_loadingModel.new(param)
end

function activity_base_loadingModel:Init(param)
  self.super:Init(param)
end
