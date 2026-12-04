local MapUploadDetailsModel = Class("MapUploadDetailsModel", ClassList.UIBaseModel)

function MapUploadDetailsModel:Create(param)
  return ClassList.MapUploadDetailsModel.new(param)
end

function MapUploadDetailsModel:Init(param)
  self.fromIndex = 1
  self.mapInfo = {}
end

function MapUploadDetailsModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self:FormatParam(param)
end

function MapUploadDetailsModel:FormatParam(param)
  for idx, data in ipairs(self.define.TAB_CLASSIFY) do
    if param.filterType == data.key then
      self.fromIndex = idx
    end
  end
end

function MapUploadDetailsModel:RefreshMapInfo(idx, key)
  local getDataFunc = self.data.incomingParam.getDataFunc
  if getDataFunc then
    local listMapInfo = getDataFunc(key)
    local listData = {}
    for _, mapInfo in ipairs(listMapInfo) do
      local mapDesc = AccountManager:findWorldDesc(mapInfo.worldid)
      if mapDesc.openpushtype ~= 3 and not IsNewbieWorld(mapInfo.worldid) and not GetInst("CloudArchiveService"):IsMyCloudArchive(mapInfo.worldid) then
        table.insert(listData, mapInfo)
      end
    end
    self.mapInfo[idx] = listData
  end
end

function MapUploadDetailsModel:GetFromIndex()
  return self.fromIndex
end

function MapUploadDetailsModel:GetMapInfo(pageIdx)
  return self.mapInfo[pageIdx]
end
