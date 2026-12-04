local SkinItemDetailFrameModel = Class("SkinItemDetailFrameModel", ClassList.UIBaseModel)

function SkinItemDetailFrameModel:Create(param)
  return ClassList.SkinItemDetailFrameModel.new(param)
end

function SkinItemDetailFrameModel:Init(param)
  self.super:Init(param)
end
