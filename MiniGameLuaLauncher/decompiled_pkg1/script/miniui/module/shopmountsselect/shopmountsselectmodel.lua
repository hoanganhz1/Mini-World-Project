local shopMountsSelectModel = Class("shopMountsSelectModel", ClassList.UIBaseModel)

function shopMountsSelectModel:Create(param)
  return ClassList.shopMountsSelectModel.new(param)
end

function shopMountsSelectModel:Init(param)
  self.super:Init(param)
end

function shopMountsSelectModel:GetCurSelectRideIndex()
  return self.data.curSelectRideIndex or 1
end

function shopMountsSelectModel:SetCurSelectRideIndex(index)
  self.data.curSelectRideIndex = index
end

function shopMountsSelectModel:SetSortRideList(list)
  self.data.mountsList = {}
  self.data.mountsList = list
end

function shopMountsSelectModel:GetSortRideList()
  return self.data.mountsList
end
