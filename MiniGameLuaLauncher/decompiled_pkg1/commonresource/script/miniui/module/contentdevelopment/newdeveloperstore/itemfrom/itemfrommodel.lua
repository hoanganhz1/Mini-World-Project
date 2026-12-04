local ItemFromModel = Class("ItemFromModel", ClassList.UIBaseModel)

function ItemFromModel:Create(param)
  return ClassList.ItemFromModel.new(param)
end

function ItemFromModel:Init(param)
  self.super:Init(param)
end

function ItemFromModel:GetItemId()
  return self.data.incomingParam.itemid
end
