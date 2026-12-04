local ShopSprayPaintModel = Class("ShopSprayPaintModel", ClassList.UIBaseModel)

function ShopSprayPaintModel:Create(param)
  return ClassList.ShopSprayPaintModel.new(param)
end

function ShopSprayPaintModel:Init()
end

function ShopSprayPaintModel:SetIncomingParam(param)
end

function ShopSprayPaintModel:GetAllShopSprayPaintTbl(curPartType)
  GetInst("ShopPaintDataManager"):CheckOwnedData()
  return GetInst("ShopPaintDataManager"):GetAllShopSprayPaintTbl(curPartType)
end

function ShopSprayPaintModel:GetNotBuyShopSprayPaintTbl(curPartType)
  GetInst("ShopPaintDataManager"):CheckOwnedData()
  return GetInst("ShopPaintDataManager"):GetNotBuyShopSprayPaintTbl(curPartType)
end

function ShopSprayPaintModel:GetOwnedShopSprayPaintTbl()
  GetInst("ShopPaintDataManager"):CheckOwnedData()
  return GetInst("ShopPaintDataManager"):GetOwnedShopSprayPaintTbl()
end

return ShopSprayPaintModel
