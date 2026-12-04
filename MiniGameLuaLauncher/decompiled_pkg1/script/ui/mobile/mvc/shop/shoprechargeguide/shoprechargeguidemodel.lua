local ShopRechargeGuideModel = Class("ShopRechargeGuideModel", ClassList.UIBaseModel)

function ShopRechargeGuideModel:Create(param)
  return ClassList.ShopRechargeGuideModel.new(param)
end

function ShopRechargeGuideModel:Init()
  self.data.incomingParam = {}
  self.data.incomingParam.monthRechargeData = nil
end

function ShopRechargeGuideModel:GetRechargeItemList()
  return self.data.incomingParam.rechargeItemList
end

function ShopRechargeGuideModel:GetMonthRechargeData()
  return self.data.incomingParam.monthRechargeData
end
