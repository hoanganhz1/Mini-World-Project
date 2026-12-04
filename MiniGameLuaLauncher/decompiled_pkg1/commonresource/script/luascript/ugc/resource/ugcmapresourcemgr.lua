local LIB_PATH_OMOD = "data/w%s/ugcassets/omod/"
local LIB_PATH_OBJ = "data/w%s/ugcassets/obj/"
local LIB_PATH_CM = "data/w%s/ugcassets/custommodel/"
local LIB_PATH_PIC = "data/ugcassets/pic/"
local LIB_PATH_AUDIO = "data/ugcassets/audio/"
local LIB_PATH_PREFAB = "data/w%s/scenetree/prefab/"
local LIB_PATH_SCENE = "data/w%s/scenetree/scene/"
local LIB_PATH_MIDI = "data/ugcassets/midi/"
local SYNC_PATH_OMOD = "data/http/ugcassets/omod/"
local SYNC_PATH_OBJ = "data/http/ugcassets/obj/"
local SYNC_PATH_CM = "data/http/ugcassets/custommodel/"
local SYNC_PATH_PIC = "data/http/ugcassets/pic/"
local SYNC_PATH_AUDIO = "data/http/ugcassets/audio/"
local SYNC_PATH_PREFAB = "data/http/ugcassets/prefab/"
local SYNC_PATH_SCENE = "data/http/ugcassets/scene/"
local SYNC_PATH_MIDI = "data/http/ugcassets/midi/"
local ASSET_EXT_NAME = ".uasset"
local PREFAB_EXT_NAME = ".uprefab"
local SCENE_EXT_NAME = ".uscene"
local UGCASSET_TEMP_PREFIX = "temp/"
local UGCMapResourceMgr = UGCClass("UGCMapResourceMgr")
local instance

function UGCMapResourceMgr:GetInst()
  if instance == nil then
    instance = UGCClassList.UGCMapResourceMgr.instance()
  end
  return instance
end

function UGCMapResourceMgr:Init()
  self._mapList = {}
  self._curMap = nil
  self._mapType = UGCResourceDef.EnterWorldType.None
  self._loadedAllMap = false
  self._tempMap = nil
end

function UGCMapResourceMgr:GenNewLogicId()
  local uin = AccountManager:getUin()
  local ret = uin .. os.time() .. math.random(10000, 99999)
  if UgcAssetMgr and UgcAssetMgr.GenAssetId then
    ret = UgcAssetMgr:GenAssetId()
  end
  return ret
end

function UGCMapResourceMgr:LogicIdWithServerId(serverId)
  local uin = AccountManager:getUin()
  return "s_" .. uin .. "_" .. serverId
end

function UGCMapResourceMgr:GetUinFromLogicId(assetid)
  if not assetid then
    return nil
  end
  local tab = string.split(assetid, "_")
  if type(tab) ~= "table" or #tab ~= 3 or tab[1] ~= "s" then
    return nil
  end
  local temp = tab[2]
  local uin = ParseUinFromUUID(temp)
  return uin
end

function UGCMapResourceMgr:GetCurMap()
  return self._curMap
end

function UGCMapResourceMgr:GetMapResource(owid)
  return self._mapList[tonumber(owid)]
end

function UGCMapResourceMgr:EnterWorld(isServerIn)
  if self._mapType == UGCResourceDef.EnterWorldType.remote then
    return
  end
  local wdesc = AccountManager:getCurWorldDesc()
  if not wdesc then
    return
  end
  local owid = wdesc.worldid
  local fromId = wdesc.fromowid
  local selfMap = wdesc.realowneruin == AccountManager:getUin()
  self._mapType = UGCResourceDef.EnterWorldType.local_self
  if not selfMap then
    self._mapType = UGCResourceDef.EnterWorldType.local_other
  end
  if self._mapList[owid] and selfMap then
    self._curMap = self._mapList[owid]
    self:InitResourceState()
    return
  end
  local openOwid = selfMap and owid or fromId
  local newMap = UGCClassList.UGCMapResource.instance(openOwid, owid)
  newMap:SetEnterType(self._mapType)
  newMap:Load(not selfMap and "data/w" .. owid or nil)
  newMap:SetName(wdesc.worldname)
  if selfMap then
    self._mapList[owid] = newMap
  end
  self._curMap = newMap
  if not isServerIn then
    self:InitResourceState()
  end
  print("UGCMapResourceMgr EnterWorld:", self._curMap.mapId, selfMap and "selfMap" or "otherMap")
end

function UGCMapResourceMgr:EnterRemoteWorld(fromId, path)
  self._mapType = UGCResourceDef.EnterWorldType.remote
  local newMap = UGCClassList.UGCMapResource.instance(fromId)
  newMap:SetEnterType(self._mapType)
  newMap:Load(path)
  self._curMap = newMap
  MiniLog("UGCMapResourceMgr EnterRemoteWorld:", self._curMap.mapId)
end

function UGCMapResourceMgr:LoadMapResource(owid)
  if self._mapList[owid] then
    return
  end
  local worldDesc = AccountManager:findWorldDesc(owid)
  if worldDesc then
    local notMyMap = worldDesc.realowneruin ~= AccountManager:getUin()
    local mapId = notMyMap and worldDesc.fromowid or worldDesc.worldid
    local newMap = UGCClassList.UGCMapResource.instance(mapId, worldDesc.worldid)
    local mapType = UGCResourceDef.EnterWorldType.local_self
    if notMyMap then
      mapType = UGCResourceDef.EnterWorldType.local_other
    end
    newMap:SetEnterType(mapType)
    newMap:Load(notMyMap and "data/w" .. worldDesc.worldid or nil)
    if not notMyMap then
      self._mapList[owid] = newMap
    end
    return newMap
  end
end

function UGCMapResourceMgr:QuitWorld()
  self:SaveCurMap()
  self._mapType = UGCResourceDef.EnterWorldType.None
  if self._curMap and self._curMap.mapId then
    self._mapList[tonumber(self._curMap.mapId)] = nil
  end
  UGCGetInst("UGCResourceServer"):StopDownload()
  self._tempMap = nil
end

function UGCMapResourceMgr:SaveCurMap()
  if not self._curMap or self._mapType ~= UGCResourceDef.EnterWorldType.local_self then
    return
  end
  self._curMap:Save()
end

function UGCMapResourceMgr:localMapWorld()
  return self._mapType == UGCResourceDef.EnterWorldType.local_self
end

function UGCMapResourceMgr:DownCurrentMapResouce(callBack)
  if not self._curMap then
    return 0
  end
  return self._curMap:DownResourceBeforeEnterMap(callBack)
end

function UGCMapResourceMgr:LoadAllMap()
  if self._loadedAllMap then
    return
  end
  local num = AccountManager:getMyWorldList():getMyCreateWorldNum()
  for i = num, 1, -1 do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    if worldInfo and worldInfo.worldid and not self._mapList[worldInfo.worldid] then
      local newMap = UGCClassList.UGCMapResource.instance(worldInfo.worldid)
      if newMap:Load() then
        newMap:SetName(worldInfo.worldname)
        self._mapList[worldInfo.worldid] = newMap
      end
    end
  end
  self._loadedAllMap = true
end

function UGCMapResourceMgr:ForceLoadAllMap()
  self._loadedAllMap = false
  self:LoadAllMap()
end

function UGCMapResourceMgr:GetMapList()
  self:LoadAllMap()
  return self._mapList
end

function UGCMapResourceMgr:DeleteMap(owid)
  if self._mapList[owid] then
    self._mapList[owid]:DeleteMap()
    self._mapList[owid] = nil
  end
end

function UGCMapResourceMgr:GetMapResourceList(owid)
  return self._mapList[tonumber(owid)]
end

function UGCMapResourceMgr:ImportFromMap(resouceinfos, targetFolderIdx)
  local curMap = self:GetCurMap()
  if not curMap then
    return
  end
  local needUpload = {}
  local importList = {}
  for _, itemData in ipairs(resouceinfos) do
    local logicId = itemData.info.id
    if itemData.info:NeedUpload() ~= UGCResourceDef.ResUploadState.None then
      table.insert(needUpload, itemData.info)
    elseif not curMap:GetResourceInfo(logicId) then
      table.insert(importList, itemData.info)
    end
  end
  
  local function importInfos(infoList)
    local resType
    local hasChange = false
    local Mgr = GetInst("SceneProjectMgr")
    local prefabLib = Mgr:GenMapPrefabDir(UGCGetInst("UGCMgr"):GetCurOwid())
    for _, info in ipairs(infoList) do
      local newInfo = UGCClassList.UGCResourceInfo.instance()
      newInfo:ImportFromOther(info)
      newInfo:SetFolderIdx(targetFolderIdx)
      newInfo:SetOwnerMap(curMap)
      curMap:ImportResource(newInfo)
      local srcFilePath = info:GetFilePath()
      local destFilePath = newInfo:GetFilePath()
      if srcFilePath ~= destFilePath then
        local dir = newInfo:GetFileDir()
        if not gFunc_isStdioDirExist(dir) then
          gFunc_makeStdioDir(dir)
        end
        if gFunc_copyWritePathFileOrDir then
          gFunc_copyWritePathFileOrDir(srcFilePath, destFilePath)
        end
      end
      if resType == nil then
        resType = newInfo:GetResType()
      end
      if resType == SceneEditorResourceDef.firstClassType.object then
        Mgr:ImportProject(info.id, UgcAssetType.PREFAB, prefabLib)
        local srcPicPath = info:GetThumbnailPath()
        local destPicPath = newInfo:GetThumbnailPath()
        if srcPicPath ~= destPicPath and gFunc_isStdioFileExist(srcPicPath) and gFunc_copyWritePathFileOrDir then
          gFunc_copyWritePathFileOrDir(srcPicPath, destPicPath)
        end
      end
      hasChange = true
    end
    if hasChange then
      curMap:RefreshCenterData(resType)
      curMap:Save()
      if resType == SceneEditorResourceDef.firstClassType.model then
        GetInst("UGCCommon"):UGCStandReportEvent("5004", "MODEL_PAGE", "ImportModel1", "success")
      end
    end
  end
  
  importInfos(importList)
  if 0 < #needUpload then
    local count = #needUpload
    local succList = {}
    UGCGetInst("UGCResourceServer"):UploadResources(needUpload, 1, function(isSucc, task)
      count = count - 1
      if isSucc then
        table.insert(succList, task.info)
        task.info.OwnMap:DelaySave(0.5)
      end
      if count == 0 and 0 < #succList then
        importInfos(succList)
      end
    end)
  end
end

function UGCMapResourceMgr:DeleteResource(logicIdList)
  if not self._curMap or not logicIdList then
    return
  end
  if type(logicIdList) ~= "table" then
    logicIdList = {logicIdList}
  end
  self._curMap:RemoveResourceInfo(logicIdList)
end

function UGCMapResourceMgr:CreateWithCopy(logicId)
end

function UGCMapResourceMgr:EncryptFile(resId, dir, fileName, iszip, assetType, name, desc, width, height)
  local infoTab = {
    id = resId,
    name = name,
    desc = desc,
    type = assetType,
    owner = AccountManager:getUin(),
    author = AccountManager:getNickName(),
    cver = GetClientInfo():clientVersion(),
    mapid = UGCGetInst("UGCMgr"):GetCurOwid(),
    cTime = os.time(),
    width = width,
    height = height
  }
  local jsonFile = JSON:encode(infoTab)
  local zipPath = ""
  local ret = false
  ret, zipPath = UgcAssetMgr:ZipAssets(jsonFile, fileName, dir, iszip, zipPath)
  MiniLog("UGCMapResourceMgr:EncryptFile zipPath", ret, zipPath)
end

function UGCMapResourceMgr:SaveContent(resId, assetType, content, unzip)
  local dir = self:GetDirByType(assetType)
  local infoTab = {
    id = resId,
    type = assetType,
    owner = AccountManager:getUin(),
    author = AccountManager:getNickName(),
    cver = GetClientInfo():clientVersion(),
    mapid = UGCGetInst("UGCMgr"):GetCurOwid(),
    cTime = os.time()
  }
  if type(unzip) ~= "boolean" then
    unzip = false
  end
  local jsonFile = JSON:encode(infoTab)
  local zipPath = ""
  local ret = false
  local fileName = self:GetDefaultFileName(resId, assetType)
  UgcAssetMgr:ZipContentAsync(jsonFile, fileName, dir, content, assetType, resId, unzip)
end

function UGCMapResourceMgr:ReadContent(resId, assetType)
  local ret = false
  local content = ""
  ret, content = UgcAssetMgr:ReadContent(resId, assetType, content)
  if not ret or content == nil or content == "" then
    local filePath = self:GetFilePathByLogicid(resId)
    if filePath and filePath ~= "" and gFunc_isStdioFileExist(filePath) then
      local backupPath = filePath .. "." .. os.time() .. "UgcBak"
      gFunc_copyWritePathFileOrDir(filePath, backupPath)
    end
  end
  return ret, content
end

function UGCMapResourceMgr:DeleteAsset(resId, assetType)
  self:DeleteResource(resId)
  return UgcAssetMgr:DeleteAsset(resId, assetType)
end

function UGCMapResourceMgr:ImportPicTo(fromPath)
  local resType = UgcAssetType.TEXTURE
  return self:ImportFileTo(fromPath, resType)
end

function UGCMapResourceMgr:ImportFileTo(fromPath, resType)
  local resId = self:GenNewLogicId()
  local dir = self:GetDirByType(resType)
  local tempdir = dir .. UGCASSET_TEMP_PREFIX
  gFunc_deleteStdioDir(tempdir)
  gFunc_makeStdioDir(tempdir)
  local fileName = self:GetDefaultFileName(resId, resType)
  local ret = gFunc_copyPkgFile(fromPath, tempdir .. fileName)
  return ret, resId, fileName, dir, false
end

function UGCMapResourceMgr:ImportZipFileTo(fromPath, resType)
  local resId = self:GenNewLogicId()
  local dir = self:GetDirByType(resType)
  local tempdir = dir .. UGCASSET_TEMP_PREFIX
  gFunc_deleteStdioDir(tempdir)
  gFunc_makeStdioDir(tempdir)
  local fileName = self:GetDefaultFileName(resId, resType)
  local ret = gFunc_copyPkgFile(fromPath, tempdir .. fileName)
  return ret, resId, fileName, dir, true
end

function UGCMapResourceMgr:UseNewImport()
  return true
end

function UGCMapResourceMgr:GetFileExtension(assetType)
  if assetType == UgcAssetType.PREFAB then
    return PREFAB_EXT_NAME
  elseif assetType == UgcAssetType.SCENE then
    return SCENE_EXT_NAME
  end
  return ASSET_EXT_NAME
end

function UGCMapResourceMgr:GetDefaultFileName(resId, assetType)
  return resId .. self:GetFileExtension(assetType)
end

function UGCMapResourceMgr:GetDirByType(assetType, mapType, owid)
  owid = owid or UGCGetInst("UGCMgr"):GetCurOwid()
  if not owid then
    return
  end
  mapType = mapType or self._mapType
  if assetType == UgcAssetType.OMOD or assetType == UgcAssetType.OBJ or assetType == UgcAssetType.PREFAB or assetType == UgcAssetType.SCENE then
    if mapType == UGCResourceDef.EnterWorldType.remote then
      if assetType == UgcAssetType.OMOD then
        return SYNC_PATH_OMOD
      elseif assetType == UgcAssetType.OBJ then
        return SYNC_PATH_OBJ
      elseif assetType == UgcAssetType.PREFAB then
        return SYNC_PATH_PREFAB
      elseif assetType == UgcAssetType.SCENE then
        return SYNC_PATH_SCENE
      end
    elseif assetType == UgcAssetType.OMOD then
      return string.format(LIB_PATH_OMOD, owid)
    elseif assetType == UgcAssetType.OBJ then
      return string.format(LIB_PATH_OBJ, owid)
    elseif assetType == UgcAssetType.PREFAB then
      return string.format(LIB_PATH_PREFAB, owid)
    elseif assetType == UgcAssetType.SCENE then
      return string.format(LIB_PATH_SCENE, owid)
    end
  end
  if mapType == UGCResourceDef.EnterWorldType.local_self then
    if assetType == UgcAssetType.TEXTURE then
      return LIB_PATH_PIC
    elseif assetType == UgcAssetType.AUDIO then
      return LIB_PATH_AUDIO
    elseif assetType == UgcAssetType.MIDI then
      return LIB_PATH_MIDI
    end
    return "data/http/ugcassets/"
  end
  if assetType == UgcAssetType.TEXTURE then
    return SYNC_PATH_PIC
  elseif assetType == UgcAssetType.AUDIO then
    return SYNC_PATH_AUDIO
  elseif assetType == UgcAssetType.MIDI then
    return SYNC_PATH_MIDI
  end
  return "data/http/ugcassets/"
end

function UGCMapResourceMgr:GetZipdirByAssetType(assetType)
  return self:GetDirByType(assetType) .. UGCASSET_TEMP_PREFIX
end

function UGCMapResourceMgr:GetFileNameByLogicId(logicId)
  local info = self:GetResourceInfo(logicId)
  if not info then
    return ""
  end
  return info:GetFileName()
end

function UGCMapResourceMgr:GetFilePathByLogicid(logicId)
  local info = self:GetResourceInfo(logicId)
  if not info then
    return "data/http/ugcassets/" .. logicId .. ASSET_EXT_NAME
  end
  return info:GetFilePath()
end

function UGCMapResourceMgr:GetResourceInfo(logicId)
  if not logicId then
    return
  end
  local owid
  if string.find(logicId, "&") then
    local strs = string.split(logicId, "&")
    logicId = strs[1]
    owid = strs[2]
  end
  local chooseMap
  if not owid then
    if not self._curMap then
      self:EnterWorld()
    end
    chooseMap = self._curMap
  else
    chooseMap = self:GetMapResourceList(owid)
  end
  if chooseMap then
    local info = chooseMap:GetResourceInfo(logicId)
    if not info then
      return
    end
    return info
  end
end

function UGCMapResourceMgr:CheckExistMd5(md5)
  if not self._curMap then
    MiniLog("error!! no map loaded")
    return
  end
  return self._curMap:CheckExistMd5(md5)
end

function UGCMapResourceMgr:getFilenameNoExtension(path)
  if path == nil then
    return ""
  end
  local fileName = string.match(path, "([^/]*)$")
  local idx = fileName:match(".+()%.%w+$")
  if idx then
    fileName = fileName:sub(1, idx - 1)
  end
  return fileName
end

function UGCMapResourceMgr:InitResourceState()
  if not self._curMap then
    MiniLog("not map load")
    return
  end
  threadpool:work(function()
    threadpool:wait(5)
    self._curMap:InitResourceState()
    self:DownCurrentMapResouce()
  end)
end

function UGCMapResourceMgr:CreateResourceInfo(logicId)
  local idList = string.split(logicId, "_")
  if #idList ~= 3 then
    return nil
  end
  MiniLog("UGCMapResourceMgr:CreateResourceInfo", logicId)
  if not self._tempMap then
    local newMap = UGCClassList.UGCMapResource.instance(0)
    newMap:SetEnterType(UGCResourceDef.EnterWorldType.local_other)
    newMap:Load("data/w0000")
    self._tempMap = newMap
  end
  if not self._tempMap:GetResourceInfo(logicId) then
    local newInfo = UGCClassList.UGCResourceInfo.instance(logicId)
    newInfo:SetOwnerMap(self._tempMap)
    newInfo.sId = idList[3]
    newInfo.Type = UgcAssetType.UNKOWN
    self._tempMap:ImportResource(newInfo)
  end
  return self._tempMap:GetResourceInfo(logicId)
end
