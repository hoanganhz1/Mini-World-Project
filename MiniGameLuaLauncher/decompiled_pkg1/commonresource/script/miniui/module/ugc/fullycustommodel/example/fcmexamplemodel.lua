local FCMExampleModel = Class("FCMExampleModel", ClassList.UIBaseModel)

function FCMExampleModel:Create(param)
  return ClassList.FCMExampleModel.new(param)
end

function FCMExampleModel:Init(param)
  self.super:Init(param)
end
