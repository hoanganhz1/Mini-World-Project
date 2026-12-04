local gameSetAdvancedModel = Class("gameSetAdvancedModel", ClassList.UIBaseModel)

function gameSetAdvancedModel:Create(param)
  return ClassList.gameSetAdvancedModel.new(param)
end

function gameSetAdvancedModel:Init(param)
  self.super:Init(param)
end

return gameSetAdvancedModel
