local ModsLibActorShopItemDetailModel = Class("ModsLibActorShopItemDetailModel", ClassList.UIBaseModel)

function ModsLibActorShopItemDetailModel:Create(param)
  return ClassList.ModsLibActorShopItemDetailModel.new(param)
end

function ModsLibActorShopItemDetailModel:Init()
  self.data = {}
end
