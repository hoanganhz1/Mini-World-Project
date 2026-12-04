local SkinItemSetFrameModel = Class("SkinItemSetFrameModel", ClassList.UIBaseModel)

function SkinItemSetFrameModel:Create(param)
  return ClassList.SkinItemSetFrameModel.new(param)
end

function SkinItemSetFrameModel:Init(param)
  self.super:Init(param)
end

function SkinItemSetFrameModel:SetOnSaveProduct(value)
  self.isOnSave = value
end

function SkinItemSetFrameModel:GetOnSaveProduct()
  return self.isOnSave or false
end
