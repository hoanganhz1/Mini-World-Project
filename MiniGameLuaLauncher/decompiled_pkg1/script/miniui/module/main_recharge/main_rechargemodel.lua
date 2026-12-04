local main_RechargeModel = Class("main_RechargeModel", ClassList.UIBaseModel)

function main_RechargeModel:Create(param)
  return ClassList.main_RechargeModel.new(param)
end

function main_RechargeModel:Init(param)
  self.super:Init(param)
  self.data.miniCoinList = {}
end

function main_RechargeModel:SetRechargeData(data)
  self.data.miniCoinList = data
end

function main_RechargeModel:GetRechargeData()
  return self.data.miniCoinList
end
