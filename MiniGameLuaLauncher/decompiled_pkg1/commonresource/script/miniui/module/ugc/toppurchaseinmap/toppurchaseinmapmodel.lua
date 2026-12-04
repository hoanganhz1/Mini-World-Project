local TopPurchaseInMapModel = Class("TopPurchaseInMapModel", ClassList.UIBaseModel)

function TopPurchaseInMapModel:Create(param)
  return ClassList.TopPurchaseInMapModel.new(param)
end

function TopPurchaseInMapModel:Init()
end

function TopPurchaseInMapModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function TopPurchaseInMapModel:GetIncomingParam()
  return self.data.incomingParam
end
