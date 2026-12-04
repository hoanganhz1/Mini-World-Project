local NewCreateClassModel = Class("NewCreateClassModel", ClassList.UIBaseModel)

function NewCreateClassModel:Create(param)
  return ClassList.NewCreateClassModel.new(param)
end

function NewCreateClassModel:Init(param)
  self.super:Init(param)
end
