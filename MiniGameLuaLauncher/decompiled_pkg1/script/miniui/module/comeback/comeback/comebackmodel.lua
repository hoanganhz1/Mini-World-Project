local ComeBackModel = Class("ComeBackModel", ClassList.UIBaseModel)

function ComeBackModel:Create(param)
  return ClassList.ComeBackModel.new(param)
end

function ComeBackModel:Init(param)
  self.super:Init(param)
end
