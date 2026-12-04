local ShopFirstRechargeModel = Class("ShopFirstRechargeModel", ClassList.UIBaseModel)

function ShopFirstRechargeModel:Create(param)
  return ClassList.ShopFirstRechargeModel.new(param)
end

function ShopFirstRechargeModel:Init()
  self.data.showtype = 0
  self.data.awardData = {}
end

function ShopFirstRechargeModel:SetShowType(showtype)
  self.data.showtype = showtype
end

function ShopFirstRechargeModel:GetShowType()
  return self.data.showtype
end

function ShopFirstRechargeModel:SetAwardData(award)
  self.data.awardData = award
end

function ShopFirstRechargeModel:GetAwardData()
  return self.data.awardData
end
