local AdRevenueModel = Class("AdRevenueModel")

function AdRevenueModel:Init()
  self.data = {}
end

function AdRevenueModel:SetIncomingParam(param)
  if not self.data then
    self.data = {}
  end
  self.data.incomingParam = param
end

function AdRevenueModel:GetIncomingParam()
  if not self.data then
    return nil
  end
  return self.data.incomingParam
end
