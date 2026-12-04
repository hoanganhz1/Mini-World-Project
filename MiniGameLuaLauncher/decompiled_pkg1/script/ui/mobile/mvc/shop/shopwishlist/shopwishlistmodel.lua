local ShopWishListModel = Class("ShopWishListModel", ClassList.UIBaseModel)

function ShopWishListModel:Create(param)
  return ClassList.ShopWishListModel.new(param)
end

function ShopWishListModel:Init()
  self.data.curPartIndex = nil
end

function ShopWishListModel:GetCurPartIndex()
  return self.data.curPartIndex
end

function ShopWishListModel:SetCurPartIndex(curPartIndex)
  self.data.curPartIndex = curPartIndex
end
