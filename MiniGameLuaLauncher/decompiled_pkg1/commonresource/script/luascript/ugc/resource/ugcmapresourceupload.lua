local UGCMapResourceUpload = UGCClass("UGCMapResourceUpload")
local instance

function UGCMapResourceUpload:GetInst()
  if instance == nil then
    instance = UGCClassList.UGCMapResourceUpload.instance()
  end
  return instance
end

function UGCMapResourceUpload:Init()
  self._uploadMapList = {}
  self._uploadRecord = {}
end

function UGCMapResourceUpload:CheckMapResoucePrepare(owid)
  local mgr = UGCGetInst("UGCMapResourceMgr")
  local mapResource = mgr:GetMapResource(owid)
  if not mapResource then
    mgr:LoadMapResource(owid)
    mapResource = mgr:GetMapResource(owid)
  end
  if not mapResource then
    MiniLog("error! load mapResource fail!")
    return
  end
  return mapResource
end

function UGCMapResourceUpload:UploadAssetWithResourceList(owid, callBack)
  local mapResource = self:CheckMapResoucePrepare(owid)
  if not mapResource or mapResource:GetEnterType() ~= UGCResourceDef.EnterWorldType.local_self then
    return
  end
  local infoList = {}
  local infos = mapResource:GetAllResource() or {}
  for logicId, info in pairs(infos) do
    if logicId ~= UGCResourceDef.ResourceMapInfoKey and (info:GetResType() == SceneEditorResourceDef.firstClassType.pic or info:GetResType() == SceneEditorResourceDef.firstClassType.model or info:GetResType() == SceneEditorResourceDef.firstClassType.music) and info:NeedUpload() ~= UGCResourceDef.ResUploadState.None then
      table.insert(infoList, info)
    end
  end
  MiniLog("UploadAssetWithResourceList needUploadNum:", #infoList)
  if 0 < #infoList then
    self._uploadRecord[owid] = 1
    self._uploadMapList[owid] = {
      ids = infoList,
      succCount = 0,
      failCount = 0,
      callBack = callBack,
      totalNum = #infoList
    }
    UGCGetInst("UGCResourceServer"):UploadResources(infoList, owid, function(isSucc, task)
      self:UploadCallBack(owid, isSucc, task)
    end)
    return true
  end
  return false
end

function UGCMapResourceUpload:UploadCallBack(owid, succ, task)
  MiniLog("UploadCallBack", owid, succ, task and task.info and task.info.id)
  local mgr = UGCGetInst("UGCMapResourceMgr")
  local mapResource = mgr:GetMapResource(owid)
  local info = self._uploadMapList[owid]
  if succ then
    info.succCount = info.succCount + 1
    if mapResource then
      mapResource:DelaySave(0.5)
    end
  else
    info.failCount = info.failCount + 1
  end
  if info.succCount + info.failCount >= info.totalNum then
    if mapResource then
      mapResource:Save()
    end
    local uploadMapInfo = self._uploadMapList[owid]
    if uploadMapInfo and uploadMapInfo.callBack then
      uploadMapInfo.callBack()
    end
    self._uploadMapList[owid] = nil
  end
  local content = MNSandbox.SandboxContext()
  content:SetData_Number("owid", owid)
  content:SetData_Number("fromowid", 0)
  SandboxLua.eventDispatcher:Emit(nil, GameEventType.WorldChange, content)
end

function UGCMapResourceUpload:GetMapProgress(owid)
  local task = self._uploadMapList[owid]
  if not task then
    return nil
  end
  local progress = math.ceil((task.succCount + task.failCount) / task.totalNum * 100)
  progress = 100 < progress and 100 or progress
  MiniLog("GetMapProgress", progress)
  return progress
end

function UGCMapResourceUpload:IsUploadedResouceList(owid)
  return self._uploadRecord[owid] ~= nil
end

function UGCMapResourceUpload:GetPrefabFileList(owid)
  local mapResource = self:CheckMapResoucePrepare(owid)
  if not mapResource then
    return
  end
  local mgr = UGCGetInst("UGCMapResourceMgr")
  local fileList = {}
  local infos = mapResource:GetAllResource() or {}
  for logicId, info in pairs(infos) do
    if logicId ~= UGCResourceDef.ResourceMapInfoKey and info:GetAssetType() == UgcAssetType.PREFAB then
      table.insert(fileList, mgr:GetFilePathByLogicid(logicId))
    end
  end
  return fileList
end
