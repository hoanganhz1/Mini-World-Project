local ShopSubscriptionModel = Class("ShopSubscriptionModel", ClassList.UIBaseModel)

function ShopSubscriptionModel:Create(param)
  return ClassList.ShopSubscriptionModel.new(param)
end

function ShopSubscriptionModel:Init()
  self.data.statusData = {}
end

function ShopSubscriptionModel:SetStatusData(data)
  self.data.statusData = {}
  if data then
    self.data.statusData = data
  end
end

function ShopSubscriptionModel:GetStatusData()
  return self.data.statusData
end
