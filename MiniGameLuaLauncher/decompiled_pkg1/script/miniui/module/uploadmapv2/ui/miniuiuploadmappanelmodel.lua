local MiniUIUploadMapPanelModel = Class("MiniUIUploadMapPanelModel")

function MiniUIUploadMapPanelModel:init()
  self.mapList = GetInst("UploadMapMgr"):GetNeedUpLoadMapList(true)
  self.uiDataList = {}
end

function MiniUIUploadMapPanelModel:getMapList()
  local tb = {}
  for i, v in ipairs(self.mapList) do
    local worldDesc = AccountManager:findWorldDesc(v.worldId)
    if worldDesc and (not worldDesc.iCloudArchive or worldDesc.iCloudArchive ~= 1) then
      local status = GetInst("UploadMapMgr"):GetUploadStatus(v.worldId)
      if status == EUploadMapStatus.Ready or status == EUploadMapStatus.Pause or status == EUploadMapStatus.Upload then
        DebugUploadMap("MiniUIUploadMapPanelModel:getMapList worldId=", v.worldId, ",status=", status)
        table.insert(tb, v)
      end
    end
  end
  return tb
end

function MiniUIUploadMapPanelModel:addUIData(_worldId)
  self.uiDataList[_worldId] = true
end

function MiniUIUploadMapPanelModel:removeUIData(_worldId)
  self.uiDataList[_worldId] = false
end

function MiniUIUploadMapPanelModel:getUIData(_worldId)
  return self.uiDataList[_worldId]
end
