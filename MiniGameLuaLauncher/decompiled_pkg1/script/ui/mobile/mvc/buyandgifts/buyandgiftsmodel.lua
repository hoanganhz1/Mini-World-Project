local BuyAndGiftsModel = Class("BuyAndGiftsModel", ClassList.UIBaseModel)

function BuyAndGiftsModel:Create(param)
  return ClassList.BuyAndGiftsModel.new(param)
end

function BuyAndGiftsModel:Init(param)
  self.data = {}
  self.define = param.define
end

function BuyAndGiftsModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function BuyAndGiftsModel:GetIncomingParam()
  return self.data.incomingParam
end

function BuyAndGiftsModel:Get()
  return self.data
end

function BuyAndGiftsModel:GetByKey(key)
  return self.data[key]
end

function BuyAndGiftsModel:SetByKey(key, data)
  self.data[key] = data
end
