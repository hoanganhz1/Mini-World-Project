local VehicleAssemblyModel = Class("VehicleAssemblyModel", ClassList.UIBaseModel)

function VehicleAssemblyModel:Create(param)
  return ClassList.VehicleAssemblyModel.new(param)
end

function VehicleAssemblyModel:Init(param)
  self.super:Init(param)
  self.labelInfo = {
    GetS(12003),
    GetS(12004)
  }
  self.VEHICLE_GRID_MAX = 30
end
