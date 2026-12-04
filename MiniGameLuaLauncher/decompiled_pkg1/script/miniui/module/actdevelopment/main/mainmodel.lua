local mainModel = Class("mainModel", ClassList.UIBaseModel)

function mainModel:Create(param)
  return ClassList.mainModel.new(param)
end

function mainModel:Init(param)
  self.super:Init(param)
end

return mainModel
