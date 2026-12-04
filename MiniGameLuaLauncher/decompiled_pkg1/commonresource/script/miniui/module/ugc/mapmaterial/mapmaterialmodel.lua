local MapMaterialModel = Class("MapMaterialModel", ClassList.UIBaseModel)

function MapMaterialModel:Create(param)
  return ClassList.MapMaterialModel.new(param)
end

function MapMaterialModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function MapMaterialModel:InitData()
  self.modsData = nil
  self.curWorldMatModDesc = nil
  self.originWorldMatModDesc = nil
  self.defaultMatModDesc = nil
  self.curWorldOwid = nil
end

function MapMaterialModel:ResetData()
  self.modsData = nil
  self.curWorldMatModDesc = nil
  self.originWorldMatModDesc = nil
  self.defaultMatModDesc = nil
  self.curWorldOwid = nil
end
