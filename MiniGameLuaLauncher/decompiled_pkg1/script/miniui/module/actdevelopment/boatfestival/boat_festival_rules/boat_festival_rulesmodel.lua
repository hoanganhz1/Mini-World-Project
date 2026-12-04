local boat_festival_rulesModel = Class("boat_festival_rulesModel", ClassList.UIBaseModel)

function boat_festival_rulesModel:Create(param)
  return ClassList.boat_festival_rulesModel.new(param)
end

function boat_festival_rulesModel:Init(param)
  self.super:Init(param)
end
