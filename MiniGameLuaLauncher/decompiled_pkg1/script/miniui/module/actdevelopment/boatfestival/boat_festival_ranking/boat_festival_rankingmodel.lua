local boat_festival_rankingModel = Class("boat_festival_rankingModel", ClassList.UIBaseModel)

function boat_festival_rankingModel:Create(param)
  return ClassList.boat_festival_rankingModel.new(param)
end

function boat_festival_rankingModel:Init(param)
  self.super:Init(param)
end
