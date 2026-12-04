local MessageBoxCheckBoxModel = Class("MessageBoxCheckBoxModel", ClassList.UIBaseModel)

function MessageBoxCheckBoxModel:Create(param)
  return ClassList.MessageBoxCheckBoxModel.new(param)
end

function MessageBoxCheckBoxModel:Init(param)
  self.super:Init(param)
end
