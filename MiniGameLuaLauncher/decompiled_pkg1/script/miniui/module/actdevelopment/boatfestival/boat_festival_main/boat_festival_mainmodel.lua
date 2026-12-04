local boat_festival_mainModel = Class("boat_festival_mainModel", ClassList.UIBaseModel)

function boat_festival_mainModel:Create(param)
  return ClassList.boat_festival_mainModel.new(param)
end

function boat_festival_mainModel:Init(param)
  self.super:Init(param)
end
