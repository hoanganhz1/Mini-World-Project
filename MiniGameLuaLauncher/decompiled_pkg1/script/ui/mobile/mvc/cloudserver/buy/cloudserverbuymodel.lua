local CloudServerBuyModel = Class("CloudServerBuyModel", ClassList.UIBaseModel)

function CloudServerBuyModel:Create(param)
  return ClassList.CloudServerBuyModel.new(param)
end

function CloudServerBuyModel:Init()
  self.data.IsAgreed = false
  self.data.IsAutoFee = false
  self.data.BuyDays = 1
  self.data.BuyLevel = 1
  self.data.BuyCost = 0
end
