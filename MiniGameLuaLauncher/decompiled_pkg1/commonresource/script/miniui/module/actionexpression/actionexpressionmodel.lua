local actionExpressionModel = Class("actionExpressionModel", ClassList.UIBaseModel)

function actionExpressionModel:Create(param)
  return ClassList.actionExpressionModel.new(param)
end

function actionExpressionModel:Init(param)
  self.super:Init(param)
end

return actionExpressionModel
