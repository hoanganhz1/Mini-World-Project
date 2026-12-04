local MessageBoxModel = Class("MessageBoxModel", ClassList.UIBaseModel)

function MessageBoxModel:Create(param)
  return ClassList.MessageBoxModel.new(param)
end

function MessageBoxModel:Init(param)
  self.super:Init(param)
end
