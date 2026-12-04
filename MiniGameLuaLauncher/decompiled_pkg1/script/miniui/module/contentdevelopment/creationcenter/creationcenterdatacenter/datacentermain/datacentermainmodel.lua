local DataCenterMainModel = Class("DataCenterMainModel", ClassList.UIBaseModel)

function DataCenterMainModel:Create(param)
  return ClassList.DataCenterMainModel.new(param)
end

function DataCenterMainModel:Init(param)
  self.super:Init(param)
  self.tabIndex = 1
  self.worksData = {}
  self.cacheNoFindWorldDesc = {}
end

function DataCenterMainModel:SetTabIndex(index)
  self.tabIndex = index
end

function DataCenterMainModel:GetTabIndex()
  return self.tabIndex
end

function DataCenterMainModel:SetWorksData(data, isClearData)
  if isClearData then
    self.worksData = {}
    self.worksData = data or {}
  else
    for _, value in pairs(data) do
      self.worksData[#self.worksData + 1] = value
    end
  end
end

function DataCenterMainModel:GetDataByIndex(index)
  if self.worksData and self.worksData[index] then
    return self.worksData[index]
  end
  return nil
end

function DataCenterMainModel:SetNoWorldDescMapInfo(mapsInfo, isClearData)
  if isClearData then
    self.cacheNoFindWorldDesc = {}
  end
  for key, value in pairs(mapsInfo) do
    local worldDesc = CreateWorldDescFromMap(value)
    self.cacheNoFindWorldDesc[worldDesc.worldid] = worldDesc
  end
end

function DataCenterMainModel:GetNoWorldDescMapInfo(mapId)
  return self.cacheNoFindWorldDesc[mapId]
end
