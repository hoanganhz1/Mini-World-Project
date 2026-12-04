local actionLibraryModel = Class("actionLibraryModel", ClassList.UIBaseModel)

function actionLibraryModel:Create(param)
  return ClassList.actionLibraryModel.new(param)
end

function actionLibraryModel:Init(param)
  self.super:Init(param)
end

return actionLibraryModel
