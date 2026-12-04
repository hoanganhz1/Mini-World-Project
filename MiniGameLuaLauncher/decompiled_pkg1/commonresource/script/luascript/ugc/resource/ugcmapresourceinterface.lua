if not SandboxClass then
  assert(false)
  return
end
local UGCMapResourceInterface = SandboxClass:Class("UGCMapResourceInterface")

function UGCMapResourceInterface:GetFileNameByLogicId(logicId)
  return UGCGetInst("UGCMapResourceMgr"):GetFileNameByLogicId(logicId) or ""
end

function UGCMapResourceInterface:GetFilePathByLogicId(logicId)
  local ret = UGCGetInst("UGCMapResourceMgr"):GetFilePathByLogicid(logicId) or ""
  return ret
end

function UGCMapResourceInterface:GetAssetProveKey(logicId)
  local mapresource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
  local info = mapresource:GetResourceInfo(logicId)
  if not info then
    return ""
  end
  return info:GetProveKey()
end

function UGCMapResourceInterface:GetAssetTypeByLogicId(logicId)
  local mapresource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
  local info = mapresource:GetResourceInfo(logicId)
  if not info then
    return UgcAssetType.UNKOWN
  end
  return info.Type or UgcAssetType.UNKOWN
end

function UGCMapResourceInterface:DownAssetByLogicId(logicId, filePath)
  local function callBack(isSucc)
    MiniLog("UgcAssetMgr:OnDownloadAssetCallback", logicId, isSucc)
    
    UgcAssetMgr:OnDownloadAssetCallback(logicId, isSucc)
  end
  
  UGCGetInst("UGCResourceServer"):DownAssetByLogicid(logicId, callBack)
end

function UGCMapResourceInterface:DownAssetByDisplayBoard(logicId)
end

function UGCMapResourceInterface:SavePrefabEndCallBack(logicId, filePath, fileName, assetType)
  local mapresource = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
  if mapresource then
    local fileSize = gFunc_getStdioFileSize(filePath)
    local extendData = {}
    extendData.name = ""
    extendData.desc = ""
    extendData.fileSize = fileSize
    extendData.fileName = fileName
    extendData.folderIndex = 119
    local basePrefab = GetInst("SceneProjectMgr"):FindProject(logicId)
    if basePrefab and assetType == UgcAssetType.PREFAB then
      local prefab = GetInst("SceneProjectMgr"):GetCurProject()
      if not prefab or prefab.uuid ~= logicId then
        prefab = basePrefab
      end
      extendData.name = prefab.name
      local prefabRoot = prefab:GetRoot()
      if prefabRoot then
        extendData.name = prefabRoot.name or extendData.name
      end
    end
    local resInfo = mapresource:AddNewResource(logicId, assetType, extendData)
  end
end

function UGCMapResourceInterface:UploadFileToCloudEnd(ret, filePath, strCloudId)
  UGCGetInst("UGCResourceServer"):UploadFileToCloudFinsh(ret == 0, filePath, strCloudId)
end

_G.UGCMapResourceInterface = SandboxClass.UGCMapResourceInterface:new()
