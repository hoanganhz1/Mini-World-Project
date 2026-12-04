local SkinMainModel = Class("SkinMainModel", ClassList.UIBaseModel)

function SkinMainModel:Create(param)
  return ClassList.SkinMainModel.new(param)
end

function SkinMainModel:Init(param)
  self.super:Init(param)
end
