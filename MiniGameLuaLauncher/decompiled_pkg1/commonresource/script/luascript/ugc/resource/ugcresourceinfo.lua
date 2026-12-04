local UGCResourceInfo = UGCClass("UGCResourceInfo")
local Mgr = UGCGetInst("UGCMapResourceMgr")

function UGCResourceInfo:Init(id, type)
  self.SerializeMemberIdxs = {
    "id",
    "Name",
    "Type",
    "sId",
    "Vec",
    "CreateTime",
    "ModifyTime",
    "changeFlg",
    "FolderIdx",
    "w",
    "h",
    "author",
    "Desc",
    "fSize",
    "fileName",
    "fileType",
    "sMd5",
    "visible",
    "prove",
    "duration"
  }
  self.id = id
  self.sId = nil
  self.Name = nil
  self.Desc = nil
  self.Type = type
  self.changeFlg = nil
  self.ModifyTime = nil
  self.Vec = nil
  self.CreateTime = getServerTime()
  self.FolderIdx = nil
  self.w = nil
  self.h = nil
  self.fSize = nil
  self.fileName = ""
  self.fileType = 0
  self.sMd5 = nil
  self.author = nil
  self.visible = 1
  self.duration = nil
  self.resType = UGCResourceDef.AssetTypeToResType[type]
  self.resourceAuthor = self.author or AccountManager:getUin()
  self.Status = 91
  self.bEncrypt = true
  self.resUrl = nil
  self.OwnMap = nil
end

function UGCResourceInfo:SerializeSelf()
end

function UGCResourceInfo:InitFromTable(json)
  local len = #self.SerializeMemberIdxs
  for i = 1, len do
    local key = self.SerializeMemberIdxs[i]
    self[key] = json[i] or json[key]
  end
  self.resType = UGCResourceDef.AssetTypeToResType[self.Type]
  self.resourceAuthor = self.author or AccountManager:getUin()
  self.Status = 91
  if self.w and self.h then
    self.picSize = self.w .. "x" .. self.h
  end
end

function UGCResourceInfo:SetOwnerMap(map)
  self.OwnMap = map
end

function UGCResourceInfo:ImportFromOther(other)
  self:InitFromTable(other)
end

function UGCResourceInfo:SetFileSize(size)
  self.fSize = size
end

function UGCResourceInfo:SetSize(w, h)
  self.w = w
  self.h = h
  if w and h then
    self.picSize = self.w .. "x" .. self.h
  end
end

function UGCResourceInfo:SetAuthor(uin)
  self.author = uin
  self.resourceAuthor = self.author
end

function UGCResourceInfo:SetName(name)
  self.Name = name
end

function UGCResourceInfo:GetName()
  return self.Name
end

function UGCResourceInfo:SetDesc(desc)
  self.Desc = desc
end

function UGCResourceInfo:SetFolderIdx(idx)
  self.FolderIdx = idx
end

function UGCResourceInfo:GetFolderIdx()
  return self.FolderIdx or 0
end

function UGCResourceInfo:SetFileName(fileName)
  self.fileName = fileName
end

function UGCResourceInfo:SetFileType(fileType)
  self.fileType = fileType
end

function UGCResourceInfo:SetServerId(sId)
  self.sId = sId
end

function UGCResourceInfo:GetServerId()
  return self.sId and self.sId .. ""
end

function UGCResourceInfo:GetOpenStatus()
  return self.Status
end

function UGCResourceInfo:GetResType()
  return self.resType
end

function UGCResourceInfo:SetSrcMd5(md5)
  self.sMd5 = md5
end

function UGCResourceInfo:GetAssetType()
  return self.Type
end

function UGCResourceInfo:SetDuration(val)
  self.duration = val
end

function UGCResourceInfo:GetDuration()
  return self.duration
end

function UGCResourceInfo:UpdateModifyTime()
  self.modifyTime = os.time()
  self.changeFlg = 1
end

function UGCResourceInfo:GetModifyTime()
  return self.ModifyTime
end

function UGCResourceInfo:GetCreateTime()
  return self.CreateTime
end

function UGCResourceInfo:IsMidi()
  return self.isMidi
end

function UGCResourceInfo:HasChange()
  return self.changeFlg == 1
end

function UGCResourceInfo:SetVisibleFlg(val)
  self.visible = val
end

function UGCResourceInfo:GetProveKey()
  return self.prove
end

function UGCResourceInfo:GetVisible()
  return self.visible == 1 or self.visible == true or self.visible == nil
end

function UGCResourceInfo:UploadEnd(strServerId, strVec)
  self.sId = strServerId
  self.Vec = strVec
  self.changeFlg = 0
  if strServerId and (self.resType == SceneEditorResourceDef.firstClassType.model or self.resType == SceneEditorResourceDef.firstClassType.pic or self.resType == SceneEditorResourceDef.firstClassType.music) then
    self.prove = self.id
    self.id = UGCGetInst("UGCMapResourceMgr"):LogicIdWithServerId(strServerId)
    self.fileName = self.id
  end
end

function UGCResourceInfo:GetVersion()
  return self.Vec or 1
end

function UGCResourceInfo:NeedUpload()
  if self.resType == SceneEditorResourceDef.firstClassType.object then
    return UGCResourceDef.ResUploadState.None
  end
  if self.sId and self.changeFlg == 1 then
    return UGCResourceDef.ResUploadState.NeedUpdate
  elseif not self.sId then
    return UGCResourceDef.ResUploadState.NeedUpload
  end
  return UGCResourceDef.ResUploadState.None
end

function UGCResourceInfo:ConverToLibdef()
  local ret = {}
  ret.resId = self.id
  ret.resourceName = self.Name
  ret.isMapResData = true
  ret.isSingleSelect = false
  ret.firstClassify = self.resType
  ret.secondClassify = self.FolderIdx
  ret.resourceID = self.id
  ret.manage = {1}
  ret.editAble = 0
  ret.editType = 0
  ret.resType = self.resType
  ret.justSignleSelect = true
  ret.importFromMap = true
  ret.fileName = self.id
  ret.fileType = self.fileType
  ret.visible = self:GetVisible()
  if self.OwnMap then
    ret.fileNameEx = self.fileName .. "&" .. self.OwnMap:GetMapId()
  end
  ret.orignal = self
  return ret
end

function UGCResourceInfo:GetFilePath()
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  local assetType = self:GetAssetType()
  local dir = Mgr:GetDirByType(assetType, self.OwnMap:GetEnterType(), self.OwnMap:GetWorkFolder())
  local fileName = self:GetFileName()
  local filePath = dir .. fileName
  return filePath
end

function UGCResourceInfo:GetFileDir()
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  local assetType = self:GetAssetType()
  return Mgr:GetDirByType(assetType, self.OwnMap:GetEnterType(), self.OwnMap:GetWorkFolder())
end

function UGCResourceInfo:GetFileName()
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  local ext = Mgr:GetFileExtension(self.Type)
  if self.Vec then
    return self.id .. "_" .. self.Vec .. ext
  elseif self:HasChange() and self:GetModifyTime() ~= nil then
    return self.id .. "_" .. self:GetModifyTime() .. ext
  end
  return Mgr:GetDefaultFileName(self.id, self.Type)
end

function UGCResourceInfo:BeDelete()
  local filePath = self:GetFilePath()
  if gFunc_isStdioFileExist(filePath) then
    gFunc_deleteStdioFile(filePath)
  end
  local picPath = self:GetThumbnailPath()
  if gFunc_isStdioFileExist(picPath) then
    gFunc_deleteStdioFile(picPath)
  end
  MiniLog("UGCResourceInfo:BeDelete", filePath)
end

function UGCResourceInfo:GetResUrl()
  return self.resUrl
end

function UGCResourceInfo:SetResUrl(url)
  self.resUrl = url
end

function UGCResourceInfo:UpdateWithServerInfo(serverResouceInfo)
  self.resUrl = serverResouceInfo.resUrl
  self.Status = serverResouceInfo.Status
  if self.Type == nil then
    self.Type = serverResouceInfo.type3
  end
  UgcAssetMgr:SetAssetStatus(self.id, self.Status)
end

function UGCResourceInfo:ConverToResourceServerType1()
  local cfg = {
    [UgcAssetType.OMOD] = 1,
    [UgcAssetType.OBJ] = 1,
    [UgcAssetType.FCM] = 1,
    [UgcAssetType.CM] = 1,
    [UgcAssetType.TEXTURE] = 4,
    [UgcAssetType.AUDIO] = 3,
    [UgcAssetType.MIDI] = 3
  }
  return cfg[self.Type] or 1
end

function UGCResourceInfo:ConverToResourceServerType2()
  local cfg = {
    [UgcAssetType.OMOD] = 1,
    [UgcAssetType.OBJ] = 2,
    [UgcAssetType.FCM] = 3,
    [UgcAssetType.CM] = 4,
    [UgcAssetType.TEXTURE] = 1,
    [UgcAssetType.AUDIO] = 2,
    [UgcAssetType.MIDI] = 2
  }
  return cfg[self.Type] or 1
end

function UGCResourceInfo:ConverToResourceServerType3()
  return self.Type
end

function UGCResourceInfo:GetThumbnailPath()
  local ext = Mgr:GetFileExtension(self.Type)
  local filePath = self:GetFilePath()
  return string.gsub(filePath, ext, ".png_")
end

function UGCResourceInfo:SetGloderIcon(gloader)
  if not gloader then
    return
  end
  local pngFile = self:GetThumbnailPath()
  if gFunc_isStdioFileExist(pngFile) then
    gloader:setForceIcon(pngFile)
  else
    gloader:setIcon("ui://ugc_icon/prefabCommon")
  end
end
