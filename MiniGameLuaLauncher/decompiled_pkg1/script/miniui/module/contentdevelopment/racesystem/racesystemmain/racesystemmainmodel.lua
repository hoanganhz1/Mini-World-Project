local RaceSystemMainModel = Class("RaceSystemMainModel", ClassList.UIBaseModel)

function RaceSystemMainModel:Create(param)
  return ClassList.RaceSystemMainModel.new(param)
end

function RaceSystemMainModel:Init(param)
  self.super:Init(param)
end
