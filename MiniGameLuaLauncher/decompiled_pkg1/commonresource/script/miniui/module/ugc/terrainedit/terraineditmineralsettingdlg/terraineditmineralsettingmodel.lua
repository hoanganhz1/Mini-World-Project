local TerrainEditMineralSettingModel = Class("TerrainEditMineralSettingModel", ClassList.UIBaseModel)

function TerrainEditMineralSettingModel:Create(param)
  return ClassList.TerrainEditMineralSettingModel.new(param)
end

function TerrainEditMineralSettingModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function TerrainEditMineralSettingModel:InitData()
end

function TerrainEditMineralSettingModel:ResetData()
end

function TerrainEditMineralSettingModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function TerrainEditMineralSettingModel:GetIncomingParam()
  return self.data.incomingParam
end
