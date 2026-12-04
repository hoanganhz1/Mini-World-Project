local TransferBoxModel = Class("TransferBoxModel", ClassList.UIBaseModel)

function TransferBoxModel:Create(param)
  return ClassList.TransferBoxModel.new(param)
end

function TransferBoxModel:Init(param)
  self.super:Init(param)
end

function TransferBoxModel:RefreshData()
  local mapService = GetInst("CloudPortalInterface")
  if mapService then
    self.mapInfo = mapService:GetMapInfo()
  end
end

function TransferBoxModel:GetMapId()
  return self.mapInfo.mapId
end

function TransferBoxModel:GetMapName()
  return self.mapInfo.mapName
end
