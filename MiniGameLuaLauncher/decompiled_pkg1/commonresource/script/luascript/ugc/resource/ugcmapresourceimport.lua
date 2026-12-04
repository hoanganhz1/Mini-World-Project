local UGCMapResourceImport = UGCClass("UGCMapResourceImport")
local UGCASSET_TEMP_PREFIX = "temp/"
local instance

function UGCMapResourceImport:GetInst()
  if instance == nil then
    instance = UGCClassList.UGCMapResourceImport.instance()
  end
  return instance
end

function UGCMapResourceImport:Init()
  self._pickUpPicTask = nil
  self._pickUpMusicTask = nil
end

function UGCMapResourceImport:ImportAsset(assetType)
end

function UGCMapResourceImport:ImportNewResource(params)
  if UGCModeMgr and UGCModeMgr:IsUGCMode() and params.firstClassType ~= SceneEditorResourceDef.firstClassType.pic and params.firstClassType ~= SceneEditorResourceDef.firstClassType.music then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_import_view)
    GetInst("UGCCommon"):OpenUI("importView", "miniui/miniworld/ugc_sceneeditor", "importViewAutoGen", params)
  elseif params.firstClassType == SceneEditorResourceDef.firstClassType.pic then
    GetInst("ResourceDataManager"):SelectUploadPicFile(function(...)
      GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):OnPickPicture(...)
    end, params)
  elseif params.firstClassType == SceneEditorResourceDef.firstClassType.model then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_add_model)
  elseif params.firstClassType == SceneEditorResourceDef.firstClassType.music then
    GetInst("ResourceDataManager"):SelectUploadFile(function(retVal)
      if retVal == 0 then
      end
    end, params.audioType)
  end
end

function UGCMapResourceImport:PrepareImportTask(assetType)
  local mgr = UGCGetInst("UGCMapResourceMgr")
  local logicId = mgr:GenNewLogicId()
  local dir = mgr:GetDirByType(assetType, UGCResourceDef.EnterWorldType.local_self)
  local zipdir = dir .. UGCASSET_TEMP_PREFIX
  gFunc_deleteStdioDir(zipdir)
  gFunc_makeStdioDir(zipdir)
  local fileName = mgr:GetDefaultFileName(logicId, assetType)
  local task = {
    dir = dir,
    zipDir = zipdir,
    logicId = logicId,
    fileName = fileName,
    assetType = assetType,
    filePath = zipdir .. fileName
  }
  return task
end

function UGCMapResourceImport:StartPickUpPicTask(params)
  local task = self:PrepareImportTask(UgcAssetType.TEXTURE)
  task.callBack = params.callBack or function()
  end
  task.folderIndex = params.folderIndex
  task.pngFilePath = task.filePath .. ".png"
  task.gifFilePath = task.filePath .. ".gif"
  task.fromPicSelector = params.fromPicSelector
  task.fromVisualCodePicSelector = params.fromVisualCodePicSelector
  self._pickUpPicTask = task
  self:RegisterImagePickedEvent()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_import_view_mask_btn)
  local ret = GetClientInfo():showImagePicker(task.pngFilePath, 1, false)
  MiniLog("StartPickUpPic", ret ~= 0 and "succ" or "fail", ret)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_import_view_mask_btn)
  if ret ~= 0 then
    task.callBack(UGCResourceDef.PickUpPicStatus.Complete)
  else
    self:StopPickPicTask()
    task.callBack(UGCResourceDef.PickUpPicStatus.PickNothing, task)
  end
end

function UGCMapResourceImport:PickPicTaskFileOk()
  MiniLog("PickPicTaskFileOk")
  if not self._pickUpPicTask then
    return
  end
  local task = self._pickUpPicTask
  local filePath = task.pngFilePath
  if gFunc_isStdioFileExist(task.gifFilePath) then
    task.isGif = true
    filePath = task.gifFilePath
  end
  if gFunc_isStdioFileExist(filePath) then
    gFunc_renameStdioPath(filePath, task.filePath)
  else
    ShowGameTips("\233\128\137\230\139\169\230\150\135\228\187\182\229\164\177\232\180\165!")
    task.callBack(UGCResourceDef.PickUpPicStatus.PickNothing, task)
    self:StopPickPicTask()
    return
  end
  local md5 = gFunc_getBigFileMd5(task.filePath)
  local size = gFunc_getStdioFileSize(task.filePath)
  task.srcMd5 = md5
  task.pngFilesize = size
  if UGCGetInst("UGCMapResourceMgr"):CheckExistMd5(md5) then
    ShowGameTipsWithoutFilter(GetS(111808))
    task.callBack(UGCResourceDef.PickUpPicStatus.FileMd5Exist, task)
    self:StopPickPicTask()
    return
  end
  local limitSize = GetInst("ResourceService"):getCustomPicUploadSingleSizeLimit()
  if limitSize < task.pngFilesize then
    self:StopPickPicTask()
    task.callBack(UGCResourceDef.PickUpPicStatus.FileSizeError, task)
    return
  end
  local width = 0
  local height = 0
  local ret = false
  threadpool:work(function()
    for i = 1, 10 do
      ret, width, height = UgcAssetMgr:ImportTexture(task.logicId, width, height)
      if not ret then
        break
      end
      if 0 < width and 0 < height then
        break
      end
      threadpool:wait(0.1)
    end
    if ret and 0 < width and 0 < height then
      local limitSize = ns_version and ns_version.Picture_Library_switch and ns_version.limit_size or 2073600
      if limitSize < width * height then
        self:StopPickPicTask()
        task.callBack(UGCResourceDef.PickUpPicStatus.FileWidthHeightError, task)
      else
        task.width = width
        task.height = height
        task.callBack(UGCResourceDef.PickUpPicStatus.NeedName, task)
      end
    else
      self:StopPickPicTask()
      task.callBack(UGCResourceDef.PickUpPicStatus.FileLoadFail, task)
    end
  end)
end

function UGCMapResourceImport:PickPicTaskSetNameOk(picName)
  MiniLog("PickPicTaskSetNameOk", picName)
  if not self._pickUpPicTask then
    return
  end
  local task = self._pickUpPicTask
  task.name = picName
  UGCGetInst("UGCMapResourceMgr"):EncryptFile(task.logicId, task.dir, task.fileName, false, UgcAssetType.TEXTURE, picName, nil, task.width, task.height)
  task.fileSize = gFunc_getStdioFileSize(task.dir .. task.fileName)
  local curMap = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
  if curMap then
    task.needUpload = true
    curMap:AddNewResource(task.logicId, UgcAssetType.TEXTURE, task)
  end
  self:StopPickPicTask()
  task.callBack(UGCResourceDef.PickUpPicStatus.Succ, task)
end

function UGCMapResourceImport:StopPickPicTask()
  local task = self._pickUpPicTask
  if not task then
    return
  end
  if gFunc_isStdioFileExist(task.pngFilePath) then
    gFunc_deleteStdioFile(task.pngFilePath)
  end
  if gFunc_isStdioFileExist(task.gifFilePath) then
    gFunc_deleteStdioFile(task.gifFilePath)
  end
  if gFunc_isStdioFileExist(task.filePath) then
    gFunc_deleteStdioFile(task.filePath)
  end
  self._pickUpPicTask = nil
  self:RegisterImagePickedEvent(true)
end

function UGCMapResourceImport:RegisterImagePickedEvent(isRemove)
  local dispatcher = SandboxLua.eventDispatcher
  dispatcher:CreateEvent(nil, "ON_IMAGE_PICKED")
  if self._imagePickedEvent then
    dispatcher:UnsubscribeEvent(nil, "ON_IMAGE_PICKED", self._imagePickedEvent)
    self._imagePickedEvent = nil
  end
  if isRemove then
    return
  end
  self._imagePickedEvent = dispatcher:SubscribeEvent(nil, "ON_IMAGE_PICKED", function(context)
    self:PickPicTaskFileOk()
    self:RegisterImagePickedEvent(false)
  end)
end

function UGCMapResourceImport:ImportModel(name, desc, param)
  if not param then
    return
  end
  local mgr = UGCGetInst("UGCMapResourceMgr")
  local curMap = mgr:GetCurMap()
  if not curMap then
    return
  end
  if UGCGetInst("UGCMapResourceMgr"):CheckExistMd5(param.md5) then
    ShowGameTipsWithoutFilter(GetS(111808))
    gFunc_deleteStdioFile(param.tempPath)
    return
  end
  mgr:EncryptFile(param.resId, param.dir, param.filename, param.iszip, param.assetType, name, desc)
  local fileSize = gFunc_getStdioFileSize(param.dir .. param.filename)
  local extendData = {}
  extendData.name = name
  extendData.desc = desc
  extendData.srcMd5 = param.md5
  extendData.fileSize = fileSize
  extendData.fileName = param.resId
  extendData.folderIndex = param.folderIndex
  extendData.fileType = IMPORT_BLOCK_MODEL
  if not name or name == "" then
    extendData.name = curMap:GetDefaultName(UGCResourceDef.AssetTypeToResType[param.assetType])
  end
  extendData.needUpload = true
  curMap:AddNewResource(param.resId, param.assetType, extendData)
end

function UGCMapResourceImport:StartPickUpMusicTask(params)
  local task = self:PrepareImportTask(UgcAssetType.AUDIO)
  task.callBack = params.callBack or function()
  end
  task.folderIndex = params.folderIndex
  self._pickUpMusicTask = task
  local mobilePath = string.sub(task.filePath, 6)
  if GetClientInfo():isPC() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.show_import_view_mask_btn)
    local chooseFileName = GetClientInfo():showAudioPicker(task.filePath, 3)
    MiniLog("StartPickUpMusicTask", chooseFileName)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_import_view_mask_btn)
    self:SelectAudioFileCallback(0, chooseFileName)
  elseif GetClientInfo():isApple() and SdkManager and SdkManager.openDocumentPicker then
    SdkManager:openDocumentPicker(mobilePath .. task.fileName)
  elseif GetClientInfo():isAndroid() then
    GetInst("ResourceDataManager"):OpenAndroidChooseFile(task.fileName, mobilePath)
  end
end

function UGCMapResourceImport:SelectAudioFileCallback(status, chooseFileName)
  if not self._pickUpMusicTask then
    return
  end
  if status ~= 0 then
    self:StopPickUpMusic()
    return
  end
  local task = self._pickUpMusicTask
  if chooseFileName == nil or chooseFileName == "" then
    task.callBack(UGCResourceDef.PickUpMusicStatus.PickNothing, task)
    self:StopPickUpMusic()
    return
  end
  if string.find(chooseFileName, ".mid") then
    task.assetType = UgcAssetType.MIDI
    task.isMidi = true
    local oldFilePath = task.filePath
    local mgr = UGCGetInst("UGCMapResourceMgr")
    local dir = mgr:GetDirByType(task.assetType, UGCResourceDef.EnterWorldType.local_self)
    local fileName = mgr:GetDefaultFileName(task.logicId, task.assetType)
    local zipdir = dir .. UGCASSET_TEMP_PREFIX
    task.dir = dir
    task.zipDir = zipdir
    task.fileName = fileName
    task.filePath = zipdir .. fileName
    if gFunc_isStdioFileExist(oldFilePath) then
      gFunc_copyWritePathFileOrDir(oldFilePath, task.filePath)
      gFunc_deleteFileByFullPath(oldFilePath)
    end
    if not gFunc_isStdioFileExist(task.filePath) then
      task.callBack(UGCResourceDef.PickUpMusicStatus.PickNothing, task)
      self:StopPickUpMusic()
      return
    end
  end
  task.name = GetInst("ResourceDataManager"):GetPathName(chooseFileName, task.isMidi)
  if not task.isMidi and not GetClientInfo():isPC() then
    ShowGameTipsWithoutFilter(GetS(16162))
    task.callBack(UGCResourceDef.PickUpMusicStatus.PCUpdateLimit, task)
    return
  end
  local size = gFunc_getStdioFileSize(task.filePath)
  task.audioSize = size
  if size <= 0 then
    ShowGameTipsWithoutFilter(GetS(759) .. GetS(20408))
    self:StopPickUpMusic(UGCResourceDef.PickUpMusicStatus.FileSizeError)
    return
  end
  local singlesize = GetInst("ResourceService"):getCustomAudioSingleSize()
  if size > singlesize then
    ShowGameTipsWithoutFilter(GetS(16164, math.floor(singlesize / 1048576)))
    self:StopPickUpMusic(UGCResourceDef.PickUpMusicStatus.FileSizeError)
    return 0
  end
  local md5 = gFunc_getBigFileMd5(task.filePath)
  task.srcMd5 = md5
  if UGCGetInst("UGCMapResourceMgr"):CheckExistMd5(md5) then
    ShowGameTipsWithoutFilter(GetS(111808))
    self:StopPickPicTask(UGCResourceDef.PickUpMusicStatus.FileMd5Exist)
    return
  end
  if task.isMidi then
    if task.audioSize > 2097152 then
      ShowGameTipsWithoutFilter(GetS(120121, 2))
      self:StopPickUpMusic(UGCResourceDef.PickUpMusicStatus.FileSizeError)
      return
    end
    if g_MidiFileInfo then
      if not g_MidiFileInfo:isMidiFile(task.filePath) then
        ShowGameTipsWithoutFilter(GetS(120104))
        return
      end
      if g_MidiFileInfo then
        task.duration = g_MidiFileInfo:getPlayTime(task.filePath)
      end
      if 0 >= g_MidiFileInfo:getTracks(task.filePath) then
        ShowGameTipsWithoutFilter(GetS(120104))
        return
      end
    end
    GetMusicManager():SetMusicPause(true)
    task.callBack(UGCResourceDef.PickUpMusicStatus.Complete)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/MidiMusic"
    })
    GetInst("MiniUIManager"):OpenUI("MidiMusic", "miniui/miniworld/MIDIMusic", "MidiMusicAutoGen", {
      name = task.name,
      path = task.filePath,
      callback = function(isOkBtn)
        GetMusicManager():SetMusicPause(false)
        if isOkBtn then
          self:ImportMusic()
        else
          self:StopPickPicTask()
        end
      end
    })
  else
    task.duration = FmodSoundSystemEX:GetSingletonPtr():getSound2DDurationByPath(task.filePath)
    self:ImportMusic()
  end
end

function UGCMapResourceImport:ImportMusic()
  MiniLog("ImportMusic")
  if not self._pickUpMusicTask then
    return
  end
  local task = self._pickUpMusicTask
  UGCGetInst("UGCMapResourceMgr"):EncryptFile(task.logicId, task.dir, task.fileName, false, task.assetType, task.name, nil)
  task.fileSize = gFunc_getStdioFileSize(task.dir .. task.fileName)
  local curMap = UGCGetInst("UGCMapResourceMgr"):GetCurMap()
  if curMap then
    task.needUpload = true
    curMap:AddNewResource(task.logicId, task.assetType, task)
  end
  self:StopPickPicTask()
  task.callBack(UGCResourceDef.PickUpMusicStatus.Succ, task)
end

function UGCMapResourceImport:StopPickUpMusic(errorCode)
  if not self._pickUpMusicTask then
    return
  end
  local task = self._pickUpMusicTask
  if gFunc_isStdioFileExist(task.filePath) then
    gFunc_deleteStdioFile(task.filePath)
  end
  if errorCode then
    task.callBack(errorCode, task)
  end
  self._pickUpMusicTask = nil
end
