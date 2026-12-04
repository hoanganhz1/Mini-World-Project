local boat_festival_shopModel = Class("boat_festival_shopModel", ClassList.UIBaseModel)

function boat_festival_shopModel:Create(param)
  return ClassList.boat_festival_shopModel.new(param)
end

function boat_festival_shopModel:Init(param)
  self.super:Init(param)
end
