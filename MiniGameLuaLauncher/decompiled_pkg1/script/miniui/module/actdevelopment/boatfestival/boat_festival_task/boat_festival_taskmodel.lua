local boat_festival_taskModel = Class("boat_festival_taskModel", ClassList.UIBaseModel)

function boat_festival_taskModel:Create(param)
  return ClassList.boat_festival_taskModel.new(param)
end

function boat_festival_taskModel:Init(param)
  self.super:Init(param)
end
