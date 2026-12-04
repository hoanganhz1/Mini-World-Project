local UGCMapResource = UGCClass("UGCMapResource")
local Mgr = UGCGetInst("UGCMapResourceMgr")

function UGCMapResource:Init(mapId, localOwid)
  self.SerializeMembers = {
    "mapId",
    "resouceInfos",
    "resFolderInfo"
  }
  self.mapId = "" .. mapId
  self.resouceInfos = {}
  self.resFolderInfo = {}
  self.allInfos = {}
  self.mapName = ""
  self.enterType = true
  self.workFolder = (localOwid or mapId) .. ""
  self.fileDir = "data/w" .. self.mapId
  self.bEncrypt = true
  self:initMusicFolder()
end

function UGCMapResource:SetName(name)
  self.mapName = name
end

function UGCMapResource:SetEnterType(val)
  self.enterType = val
end

function UGCMapResource:GetEnterType()
  return self.enterType
end

function UGCMapResource:GetFullPath()
  return self.fileDir .. "/resourceList.data"
end

function UGCMapResource:Save()
  if not self.bEncrypt then
    for _, info in ipairs(self.resouceInfos) do
      info.SerializeMembers = info.SerializeMemberIdxs
    end
  end
  local json = GetInst("AIFileManager"):SerializeToJson(self)
  if not json or json == "" then
    print("Save:Failed!")
    return false
  end
  if not self.bEncrypt then
    for _, info in ipairs(self.resouceInfos) do
      info.SerializeMembers = nil
    end
  end
  local fullPath = self:GetFullPath()
  if not (UgcAssetMgr and UgcAssetMgr.CheckResourceMapOk) or not self.bEncrypt then
    GetInst("UgcFileSystem"):SaveFile(fullPath, json)
  else
    local data = xxtea.encrypt(json, string.len(json), "b64")
    GetInst("UgcFileSystem"):SaveFile(fullPath, data)
    g_DevEncrypt:EncryptFileA(fullPath, fullPath, 1, "")
  end
  return true
end

function UGCMapResource:DelaySave(delayTime)
  if self._saveing then
    return
  end
  delayTime = delayTime or 0.1
  threadpool:work(function()
    self._saveing = true
    threadpool:wait(delayTime)
    self:Save()
    self._saveing = false
  end)
end

function UGCMapResource:Load(path)
  MiniLog("UGCMapResource:Load", self.mapId, path)
  self.fileDir = path or self.fileDir
  local fullPath = self:GetFullPath()
  if not gFunc_isStdioFileExist(fullPath) then
    MiniLog("not file the file", fullPath)
    return true
  end
  local luaTable
  local content = GetInst("UgcFileSystem"):ReadFile(fullPath)
  if content and string.sub(content, 1, 1) == "{" then
    luaTable = GetInst("AIFileManager"):UnSerializeFileToTable(fullPath)
    if not luaTable or not self:CanLoad(luaTable.mapId) then
      return false
    end
  else
    local content = UgcAssetMgr:CheckResourceMapOk(fullPath, "" .. self.mapId)
    if (not content or content == "") and self.enterType == UGCResourceDef.EnterWorldType.local_self then
      MiniLog("UGCMapResource:Load error!", self.mapId)
      if fullPath and fullPath ~= "" and gFunc_isStdioFileExist(fullPath) then
        local backupPath = fullPath .. "." .. os.time() .. "UgcBak"
        gFunc_copyWritePathFileOrDir(fullPath, backupPath)
      end
      return false
    end
    luaTable = json2table(content)
  end
  self:InitFromTable(luaTable)
  return true
end

function UGCMapResource:CanLoad(fileMapId)
  if fileMapId .. "" == self.mapId .. "" then
    return true
  end
  return false
end

function UGCMapResource:GetMapId()
  return self.mapId
end

function UGCMapResource:GetWorkFolder()
  return self.workFolder .. ""
end

function UGCMapResource:InitFromTable(luaTable)
  if not luaTable then
    return
  end
  for _, value in pairs(luaTable.resouceInfos or {}) do
    local newInfo = UGCClassList.UGCResourceInfo.instance(value[1] or value.id)
    newInfo:InitFromTable(value)
    newInfo:SetOwnerMap(self)
    table.insert(self.resouceInfos, newInfo)
    self.allInfos[newInfo.id] = newInfo
  end
  for resType, value in pairs(luaTable.resFolderInfo or {}) do
    local newInfo = UGCClassList.UGCResourceFolder.instance(resType)
    newInfo:InitFromTable(value)
    self.resFolderInfo[resType] = newInfo
  end
  if self.resFolderInfo[SceneEditorResourceDef.firstClassType.music] == nil then
    self:initMusicFolder()
  end
end

function UGCMapResource:AddNewResource(logicId, assetType, info)
  if logicId and self.allInfos[logicId] then
    if info and info.fileSize then
      self.allInfos[logicId]:SetFileSize(info and info.fileSize)
    end
    if info and info.name then
      self.allInfos[logicId]:SetName(info.name)
    end
    self:RefreshCenterData(UGCResourceDef.AssetTypeToResType[assetType])
    return self.allInfos[logicId]
  end
  local newId = logicId or Mgr:GenNewLogicId()
  local newInfo = UGCClassList.UGCResourceInfo.instance(newId, assetType)
  newInfo:SetName(info and info.name)
  newInfo:SetFolderIdx(info and info.folderIndex)
  newInfo:SetSrcMd5(info and info.srcMd5)
  newInfo:SetOwnerMap(self)
  if assetType == UgcAssetType.TEXTURE then
    local sizeStr = GetS(33117) .. GetInst("SceneEditorResourceUIHelp"):GetFileSizeString(info.fileSize)
    local DPIStr = GetS(25754) .. "\239\188\154" .. info.width .. "x" .. info.height
    newInfo:SetDesc(sizeStr .. "\n" .. DPIStr)
  else
    newInfo:SetDesc(info and info.desc)
  end
  if info and info.width and info.height then
    newInfo:SetSize(info.width, info.height)
  end
  newInfo:SetFileSize(info and info.fileSize)
  if info and info.duration then
    newInfo:SetDuration(info.duration)
  end
  if info and info.fileName then
    newInfo:SetFileName(info.fileName)
  end
  if info and info.fileType then
    newInfo:SetFileType(info.fileType)
  end
  print("AddNewResource", newId, assetType, info)
  table.insert(self.resouceInfos, newInfo)
  self.allInfos[newId] = newInfo
  if not info.needUpload then
    self:RefreshCenterData(UGCResourceDef.AssetTypeToResType[assetType])
    self:Save()
  else
    newInfo:SetVisibleFlg(0)
    local filePath = newInfo:GetFilePath()
    UGCGetInst("UGCResourceServer"):UploadResource(newInfo, self.mapId, function(isSucc)
      if not isSucc then
        self:RemoveResourceInfo({newId})
        self:RemoveResourceInfo({
          newInfo.id
        })
        if gFunc_isStdioFileExist(filePath) then
          gFunc_deleteStdioFile(filePath)
        end
        return
      end
      newInfo:SetVisibleFlg(1)
      local newFilePath = newInfo:GetFilePath()
      if gFunc_isStdioFileExist(filePath) then
        gFunc_renameStdioPath(filePath, newFilePath)
      else
        MiniLog("not find the oldFile!!", filePath)
      end
      if not gFunc_isStdioFileExist(newFilePath) then
        MiniLog("not find the newFile!!", newFilePath)
        self:RemoveResourceInfo({newId})
        self:RemoveResourceInfo({
          newInfo.id
        })
        return
      end
      self.allInfos[newId] = nil
      self.allInfos[newInfo.id] = newInfo
      self:RefreshCenterData(UGCResourceDef.AssetTypeToResType[assetType])
      self:Save()
      if 1 <= assetType and assetType <= 4 then
        GetInst("UGCCommon"):UGCStandReportEvent("5004", "MODEL_PAGE", "ImportModel2", "success")
      end
    end)
  end
  return newInfo
end

function UGCMapResource:ImportResource(info)
  table.insert(self.resouceInfos, info)
  self.allInfos[info.id] = info
end

function UGCMapResource:GetAllResource()
  return self.allInfos
end

function UGCMapResource:GetResourceInfo(logicId)
  return self.allInfos[logicId]
end

function UGCMapResource:DeleteMap()
  for _, info in pairs(self.resouceInfos) do
    info:BeDelete()
  end
  self.allInfos = {}
  self.resouceInfos = {}
end

function UGCMapResource:RemoveResourceInfo(logicIdList)
  local resType
  for _, logicId in ipairs(logicIdList) do
    for idx, info in pairs(self.resouceInfos) do
      if info.id == logicId then
        resType = info.resType
        table.remove(self.resouceInfos, idx)
        break
      end
    end
    if self.allInfos[logicId] then
      self.allInfos[logicId]:BeDelete()
      self.allInfos[logicId] = nil
    end
  end
  if resType then
    self:RefreshCenterData(resType)
  end
  self:DelaySave()
end

function UGCMapResource:RefreshCenterData(resType)
  GetInst("ResourceLibDataManager"):ReloadMapResData({resType = resType})
end

function UGCMapResource:GetInfosByResType(resType)
  local ret = {}
  local assetlist = UGCResourceDef.ResTypeToAssetType[resType] or {}
  local assetTab = GetInst("UIEditorFunction"):ListToTab(assetlist)
  for key, info in pairs(self.resouceInfos) do
    if assetTab[info.Type] and info:GetVisible() then
      table.insert(ret, info)
    end
  end
  return ret
end

function UGCMapResource:GetInfosByAssetType(assetType)
  local ret = {}
  local assetTab = GetInst("UIEditorFunction"):ListToTab({assetType})
  for key, info in pairs(self.resouceInfos) do
    if assetTab[info.Type] and info:GetVisible() then
      table.insert(ret, info)
    end
  end
  return ret
end

function UGCMapResource:GetResFolderInfo(resType)
  return self.resFolderInfo[resType]
end

function UGCMapResource:SetResFolderInfo(resType, folderNameList)
  if folderNameList == nil or #folderNameList == 0 then
    self.resFolderInfo[resType] = nil
    return
  end
  if self.resFolderInfo[resType] then
    self.resFolderInfo[resType]:Update(folderNameList)
  else
    self.resFolderInfo[resType] = UGCClassList.UGCResourceFolder.instance(resType, folderNameList)
  end
end

function UGCMapResource:GetInfosByFolderIdx(resType, folderIdx)
  local ret = {}
  local assetlist = UGCResourceDef.ResTypeToAssetType[resType] or {}
  local assetTab = GetInst("UIEditorFunction"):ListToTab(assetlist)
  for _, info in pairs(self.resouceInfos) do
    if assetTab[info.Type] and info:GetFolderIdx() == folderIdx then
      table.insert(ret, info)
    end
  end
  return ret
end

function UGCMapResource:GetDefaultName(resType)
  if resType == SceneEditorResourceDef.firstClassType.pic then
    return GetS(16105) .. 1
  elseif resType == SceneEditorResourceDef.firstClassType.model then
    return GetS(16102) .. 1
  elseif resType == SceneEditorResourceDef.firstClassType.music then
    return GetS(16107) .. 1
  elseif resType == SceneEditorResourceDef.firstClassType.object then
    return GetS(16176) .. 1
  end
end

function UGCMapResource:initMusicFolder()
  local classType = SceneEditorResourceDef.firstClassType.music
  self.resFolderInfo[classType] = UGCClassList.UGCResourceFolder.instance(classType, {
    GetS(300007)
  })
end

function UGCMapResource:CheckExistMd5(md5)
  for _, info in pairs(self.allInfos) do
    if info.sMd5 == md5 then
      return info.id
    end
  end
end

function UGCMapResource:InitResourceState(justPass, callBack)
  MiniLog("UGCMapResource:InitResourceState", self.mapId)
  local tmp = {
    {}
  }
  local tmpIdx = 1
  local batchMaxNum = 100
  for logicId, info in pairs(self.allInfos) do
    if (info:GetResType() == SceneEditorResourceDef.firstClassType.pic or info:GetResType() == SceneEditorResourceDef.firstClassType.model or info:GetResType() == SceneEditorResourceDef.firstClassType.music) and info:GetServerId() then
      table.insert(tmp[tmpIdx], info)
      if batchMaxNum <= #tmp[tmpIdx] then
        tmpIdx = tmpIdx + 1
        tmp[tmpIdx] = tmp[tmpIdx] or {}
      end
    end
  end
  if #tmp[1] == 0 then
    return 0
  end
  local totalnumber = #tmp
  for index = 1, totalnumber do
    UGCGetInst("UGCResourceServer"):GetServerInfoByResInfos(tmp[index], justPass, function()
      MiniLog("InitResourceState batch ok", index)
      if callBack then
        callBack(tmp[index])
      end
    end)
  end
  return totalnumber
end

function UGCMapResource:DownResourceBeforeEnterMap(callBack)
  local infoList = {}
  for logicId, info in pairs(self.allInfos) do
    if (info:GetResType() == SceneEditorResourceDef.firstClassType.pic or info:GetResType() == SceneEditorResourceDef.firstClassType.model or info:GetResType() == SceneEditorResourceDef.firstClassType.music) and info:GetServerId() then
      table.insert(infoList, info)
    end
  end
  MiniLog("DownResourceBeforeEnterMap needDown:", #infoList)
  if 0 < #infoList then
    UGCGetInst("UGCResourceServer"):DownloadAssets(infoList, function(isSucc, task)
      MiniLog("DownResourceBeforeEnterMap down ret:", isSucc, task and task.info.id)
      if callBack then
        callBack(isSucc, task)
      end
    end)
  end
  return #infoList
end
