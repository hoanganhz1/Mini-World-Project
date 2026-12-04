local importFromMapModel = Class("importFromMapModel", ClassList.UIBaseModel)

function importFromMapModel:Create(param)
  return ClassList.importFromMapModel.new(param)
end

function importFromMapModel:Init(param)
  self.super:Init(param)
  self.data.searchText = ""
  self.data.showMapId = 0
  self.data.showMapName = GetS(23047)
  self.data.mapNameList = {}
  self.data.mapResourceTable = {}
end

function importFromMapModel:SetIncomingParam(param)
  param = param or {}
  self.data.resType = param.resType
  self.data.folderIndex = param.folderIndex
  self.data.showMapId = param.showMapId or self.data.showMapId
  self:InitMapData()
end

function importFromMapModel:InitMapData()
  local mgr = UGCGetInst("UGCMapResourceMgr")
  self.data.mapNameList = {
    {
      owid = 0,
      name = GetS(23047)
    }
  }
  self.data.mapResourceTable = {}
  self.data.mapResourceTable[0] = {}
  local curmap = mgr:GetCurMap()
  local curOwid = curmap and tonumber(curmap.mapId)
  local mapList = mgr:GetMapList()
  for owid, mapResource in pairs(mapList) do
    if owid ~= curOwid then
      local resinfoList = mapResource:GetInfosByResType(self.data.resType) or {}
      local tmpResources = {}
      for _, resinfo in ipairs(resinfoList) do
        local info = resinfo:ConverToLibdef()
        if info.visible then
          info.owid = owid
          table.insert(tmpResources, info)
          table.insert(self.data.mapResourceTable[0], info)
        end
      end
      if 0 < #tmpResources then
        table.insert(self.data.mapNameList, {
          owid = owid,
          name = mapResource.mapName
        })
      end
      self.data.mapResourceTable[owid] = tmpResources
    end
  end
  print("InitMapData", self.data.mapNameList)
  self.data.resTypeName = SceneEditorResourceDef.firstClassName[self.data.resType]
end

function importFromMapModel:RefreshData()
  local orginalData = self.data.mapResourceTable[self.data.showMapId]
  if self.data.searchText == nil or self.data.searchText == "" then
    self.data.listData = orginalData
    return
  end
  self.data.listData = {}
  for _, info in ipairs(orginalData) do
    if info.resourceName and string.find(info.resourceName, self.data.searchText) then
      table.insert(self.data.listData, info)
    end
  end
end

function importFromMapModel:SetSearchText(text)
  self.data.searchText = text or ""
end

function importFromMapModel:SetCurMapOwid(owid)
  self.data.showMapId = owid or 0
  self.data.showMapName = GetS(23047)
  if self.data.showMapId ~= 0 then
    for _, info in ipairs(self.data.mapNameList) do
      if info.owid == self.data.showMapId then
        self.data.showMapName = info.name
      end
    end
  end
end

function importFromMapModel:ClearAllSelect()
  local data = self.data.listData
  for _, info in ipairs(data) do
    info.beMultiSelect = false
  end
end

function importFromMapModel:GetSelectResouceList()
  local data = self.data.listData
  local ret = {}
  for _, info in ipairs(data) do
    if info.beMultiSelect then
      table.insert(ret, {
        owid = info.owid,
        logicId = info.resId,
        info = info.orignal
      })
    end
  end
  return ret
end
