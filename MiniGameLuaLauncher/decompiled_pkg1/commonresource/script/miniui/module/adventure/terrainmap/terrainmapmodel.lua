local TerrainMapModel = Class("TerrainMapModel", ClassList.UIBaseModel)

function TerrainMapModel:Create(param)
  return ClassList.TerrainMapModel.new(param)
end

function TerrainMapModel:Init(param)
  self.super:Init(param)
end
