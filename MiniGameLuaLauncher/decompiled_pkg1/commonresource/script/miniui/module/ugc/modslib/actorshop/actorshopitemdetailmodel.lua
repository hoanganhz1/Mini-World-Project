local ActorShopItemDetailModel = ClassEx("ActorShopItemDetailModel", ClassList.UIBaseModel)

function ActorShopItemDetailModel:Create(param)
  return ClassList.ActorShopItemDetailModel.new(param)
end

function ActorShopItemDetailModel:Init()
  self.data = {}
end
