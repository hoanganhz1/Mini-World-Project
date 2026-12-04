local ShopCommendModel = Class("ShopCommendModel", ClassList.UIBaseModel)

function ShopCommendModel:Create(param)
  return ClassList.ShopCommendModel.new(param)
end

function ShopCommendModel:Init()
  self.data.curPicIndex = 0
  self.data.curGroupIndex = 0
  self.data.curSeatIndex = 0
end

function ShopCommendModel:GetCurPicIndex()
  return self.data.curPicIndex
end

function ShopCommendModel:SetCurPicIndex(picIndex)
  self.data.curPicIndex = picIndex
end

function ShopCommendModel:GetCurGroupIndex()
  return self.data.curGroupIndex
end

function ShopCommendModel:SetCurGroupIndex(groupIndex)
  self.data.curGroupIndex = groupIndex
end

function ShopCommendModel:GetCurSeatIndex()
  return self.data.curSeatIndex
end

function ShopCommendModel:SetCurSeatIndex(seatIndex)
  self.data.curSeatIndex = seatIndex
end
