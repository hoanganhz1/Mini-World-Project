local OrderSwitchModel = Class("OrderSwitchModel", ClassList.UIBaseModel)

function OrderSwitchModel:Create(param)
  return ClassList.OrderSwitchModel.new(param)
end

function OrderSwitchModel:Init(param)
  self.super:Init(param)
  self.bSubInit = false
  self.bVipInit = false
end

function OrderSwitchModel:SetSubInit()
  self.bSubInit = true
end

function OrderSwitchModel:GetSubInit()
  return self.bSubInit
end

function OrderSwitchModel:AddVipInit()
  self.bVipInit = true
end

function OrderSwitchModel:GetVipInit()
  return self.bVipInit
end
