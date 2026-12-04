local ShopKillEffectModel = Class("ShopKillEffectModel", ClassList.UIBaseModel)

function ShopKillEffectModel:Create(param)
  return ClassList.ShopKillEffectModel.new(param)
end

function ShopKillEffectModel:Init(param)
  self.super:Init(param)
end
