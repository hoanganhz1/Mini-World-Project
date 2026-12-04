local MiniUIShopCommendModel = Class("MiniUIShopCommendModel", ClassList.UIBaseModel)

function MiniUIShopCommendModel:Create(param)
  return ClassList.MiniUIShopCommendModel.new(param)
end

function MiniUIShopCommendModel:Init(param)
  self.super:Init(param)
  self.data.curPicIndex = 0
  self.data.curGroupIndex = 0
  self.data.curSeatIndex = 0
end

function MiniUIShopCommendModel:GetCurPicIndex()
  return self.data.curPicIndex
end

function MiniUIShopCommendModel:SetCurPicIndex(picIndex)
  self.data.curPicIndex = picIndex
end

function MiniUIShopCommendModel:GetCurGroupIndex()
  return self.data.curGroupIndex
end

function MiniUIShopCommendModel:SetCurGroupIndex(groupIndex)
  self.data.curGroupIndex = groupIndex
end

function MiniUIShopCommendModel:GetCurSeatIndex()
  return self.data.curSeatIndex
end

function MiniUIShopCommendModel:SetCurSeatIndex(seatIndex)
  self.data.curSeatIndex = seatIndex
end
