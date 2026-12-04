local GuidenMainModel = Class("GuidenMainModel", ClassList.UIBaseModel)

function GuidenMainModel:Create(param)
  return ClassList.GuidenMainModel.new(param)
end

function GuidenMainModel:Init(param)
  self.super:Init(param)
end
