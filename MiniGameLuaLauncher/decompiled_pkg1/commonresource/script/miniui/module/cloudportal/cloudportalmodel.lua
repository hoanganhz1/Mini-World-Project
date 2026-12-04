local CloudPortalModel = Class("CloudPortalModel", ClassList.UIBaseModel)

function CloudPortalModel:Create(param)
  return ClassList.CloudPortalModel.new(param)
end

function CloudPortalModel:Init(param)
  self.super:Init(param)
  self.mapInfo = {}
end

function CloudPortalModel:RefreshData()
  local PortalInst = GetInst("CloudPortalInterface")
  if PortalInst then
    self.mapInfo = PortalInst:GetMapInfo()
    self.blockPos = PortalInst:GetBlockPos()
  end
end

function CloudPortalModel:SetMapId(mapIdText)
  self.mapInfo.mapId = mapIdText
end

function CloudPortalModel:SetMapName(mapNameText)
  self.mapInfo.mapName = mapNameText
end

function CloudPortalModel:SetMapPos(mapPosText)
  local arrpos = utils.split(mapPosText, ",")
  if next(arrpos) then
    arrpos[1] = arrpos[1] and tonumber(arrpos[1]) or 0
    arrpos[2] = arrpos[2] and tonumber(arrpos[2]) or 7
    arrpos[3] = arrpos[3] and tonumber(arrpos[3]) or 0
  end
  self.mapInfo.mapPos = arrpos
end

function CloudPortalModel:GetBlockPos()
  return self.blockPos.x, self.blockPos.y, self.blockPos.z
end

function CloudPortalModel:GetMapId()
  return self.mapInfo.mapId
end

function CloudPortalModel:GetMapInfo()
  return self.mapInfo
end

function CloudPortalModel:GetStrInfo()
  local ok, json = pcall(JSON.encode, JSON, self.mapInfo)
  if ok then
    return json
  end
  local strInfo = self.mapInfo.mapId .. "-" .. self.mapInfo.mapName
  return strInfo
end
