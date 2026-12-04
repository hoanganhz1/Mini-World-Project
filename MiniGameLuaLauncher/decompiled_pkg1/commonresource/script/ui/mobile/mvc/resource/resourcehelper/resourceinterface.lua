ResourceIsInited = false
zip_passwd_part2 = "436"
ResourceZipUserPasswd = true

function ResourceInit()
  if not ResourceIsInited then
    ResourceIsInited = true
    GetInst("ResourceConfig"):InitCfg()
  end
end

function ResourceReset()
  GetInst("ResourceService"):ClearServerData()
  GetInst("ResourceService"):InitResShopMineData()
end

function ResetResShopZipDir()
  local def = GetInst("ResourceService"):GetDef()
  if not def then
    return
  end
  local filepath = def.zipDir .. ".zip"
  if gFunc_isStdioDirExist(def.zipDir) then
    gFunc_deleteStdioDir(def.zipDir)
  end
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  gFunc_makeStdioDir(def.zipDir .. "/")
end

function DoResShopZipAndUpload(data, callback)
  if not (data and data.skuinfo) or not data.skuinfo.src_list then
    if callback then
      callback(-1)
    end
    return
  end
  local reslist = utils.split(data.skuinfo.src_list, ",")
  for i = 1, #reslist do
    if not GetInst("ResourceDataManager"):CreateCustomResImage(reslist[i], GetInst("ResourceService"):GetGenThumbnailPath(i .. ".png")) then
      if callback then
        callback(-1)
      end
      return
    end
  end
  if not CSOWorld or not CSOWorld.zipStdioDir2File then
    return -1
  end
  local def = GetInst("ResourceService"):GetDef()
  if not def then
    if callback then
      callback(-1)
    end
    return
  end
  local filepath = def.zipDir .. ".zip"
  if not gFunc_isStdioDirExist(def.zipDir) or not gFunc_isStdioFileExist(def.zipDir .. "/1.png") then
    if callback then
      callback(-1)
    end
    return
  end
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  ret = CSOWorld:zipStdioDir2File(def.zipDir, filepath)
  if ret ~= 0 then
    print("enter here DoZipAndUpload zip dir fail")
    if callback then
      callback(ret)
    end
    return
  end
  local md5 = gFunc_getBigFileMd5(filepath)
  if not md5 or not (10 < #md5) then
    print("enter here DoZipAndUpload md5 error")
    if callback then
      callback(2)
    end
    return
  end
  if callback then
    data.md5 = md5
    callback(0, data)
  end
end

function DoPluginPreviewResZipAndUpload(data, callback)
  if not (data and data.skuinfo) or not data.skuinfo.uuid then
    if callback then
      MiniLog("[DoPluginPreviewResZipAndUpload]", "111 data.skuinfo.uuid")
      callback(-1)
    end
    return
  end
  if not CSOWorld or not CSOWorld.zipStdioDir2File then
    return -1
  end
  local def = GetInst("ResourceService"):GetDef()
  if not def then
    if callback then
      MiniLog("[DoPluginPreviewResZipAndUpload]", "222 ResourceService:GetDef()")
      callback(-1)
    end
    return
  end
  local resDir = string.format(def.previewPluginZipDir, data.skuinfo.uuid)
  local filepath = def.zipDir .. ".zip"
  if not gFunc_isStdioDirExist(resDir) then
    if callback then
      MiniLog("[DoPluginPreviewResZipAndUpload]", "333 previewPluginZipDir no?")
      callback(-1)
    end
    return
  end
  if gFunc_isStdioFileExist(filepath) then
    gFunc_deleteStdioFile(filepath)
  end
  ret = CSOWorld:zipStdioDir2File(resDir, filepath)
  if ret ~= 0 then
    print("enter here DoZipAndUpload zip dir fail")
    if callback then
      MiniLog("[DoPluginPreviewResZipAndUpload]", "444 enter here DoZipAndUpload zip dir fail", ret)
      callback(ret)
    end
    return
  end
  local md5 = gFunc_getBigFileMd5(filepath)
  if not md5 or not (10 < #md5) then
    print("enter here DoZipAndUpload md5 error")
    if callback then
      MiniLog("[DoPluginPreviewResZipAndUpload]", "555 enter here DoZipAndUpload md5 error")
      callback(2)
    end
    return
  end
  if callback then
    data.md5 = md5
    callback(0, data)
  end
end

function UpdateSkuTime(delta)
  local resourceService = GetInst("ResourceService")
  if resourceService then
    resourceService:UpdateThumbnailDownload(delta)
    resourceService:UpdateSkuDownload(delta)
  end
end

SkuDownloadStatus = {
  Download = 1,
  Downloading = 2,
  AlreadyDownload = 3,
  PauseDownload = 4
}
SkuStatus = {
  ReviewPass = 1,
  Review = 2,
  BreakRule = 3,
  ReviewFail = 4,
  Lock = 5,
  Updating = 6,
  BeModified = 7
}
SkuType = {
  model = 1,
  plugin = 2,
  bluePrint = 3
}

function GetSkuStatus(skuid)
  local status = SkuStatus.ReviewPass
  local skuInfo = GetInst("ResourceService"):GetSkuInfo(skuid)
  if not skuInfo then
    return status
  end
  if skuInfo.open_svr ~= nil then
    if skuInfo.open_svr == 0 then
      skuInfo.status = SkuStatus.Review
    elseif skuInfo.open_svr == 15 then
      skuInfo.status = SkuStatus.Updating
    elseif skuInfo.open_svr == 16 then
      skuInfo.status = SkuStatus.BeModified
    elseif skuInfo.open_svr == 10 or skuInfo.open_svr == 91 then
      skuInfo.status = SkuStatus.ReviewPass
    elseif skuInfo.open_svr == 81 or skuInfo.open_svr == 82 then
      skuInfo.status = SkuStatus.ReviewFail
    elseif skuInfo.open_svr >= 92 then
      skuInfo.status = SkuStatus.BreakRule
    end
  end
  local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
  if skuInfo.status == SkuStatus.ReviewPass and type(skuInfo.fee_type) == "number" and skuInfo.fee_type > selectCostTypeDef.free then
    local isload = 0 <= GetInst("ResourceService"):CheckIfInBuyList(skuid)
    local isSer = 0 <= GetInst("ResourceService"):CheckIfInSerBuyList(skuid)
    if not isload and not isSer then
      skuInfo.status = SkuStatus.Lock
    end
  end
  status = skuInfo.status
  return status
end

function IsBreakRuleStatus(skuid)
  local status = GetSkuStatus(skuid)
  if status == SkuStatus.BreakRule then
    return true
  end
  return false
end

function GetSkuDownloadStatus(skuid)
  local status = SkuDownloadStatus.Download
  local skuInfo = GetInst("ResourceService"):GetSkuInfo(skuid)
  if not skuInfo then
    return status
  end
  status = skuInfo.downloadstatus
  if type(status) == "number" and status ~= SkuDownloadStatus.AlreadyDownload then
    return status
  end
  status = SkuDownloadStatus.Download
  local isload = GetInst("ResourceService"):CheckIfInBuyList(skuid) >= 0
  if isload then
    local reslist = GetInst("ResourceService"):GetSkuResourceInfo(skuid)
    local checktab = GetInst("ResourceDataManager"):CheckResLocalStatus(reslist)
    local isdownload = true
    for i = 1, #reslist do
      if not checktab[reslist[i].id] then
        isdownload = false
        break
      end
    end
    if isdownload then
      status = SkuDownloadStatus.AlreadyDownload
    end
  end
  skuInfo.downloadstatus = status
  return status
end

function DoDownloadSku(skuid, userdata, callback, needUpdate)
  if not CheckUin() then
    return
  end
  local downloadstatus = GetSkuDownloadStatus(skuid)
  local status = GetSkuStatus(skuid)
  if downloadstatus == SkuDownloadStatus.Download or IsUserOuterChecker(AccountManager:getUin()) and status == SkuStatus.Review then
    GetInst("ResourceService"):StartDownload(skuid, userdata, callback)
  elseif needUpdate and downloadstatus == SkuDownloadStatus.AlreadyDownload then
    GetInst("ResourceService"):StartDownload(skuid, userdata, callback)
  end
end

function DeleteResourceCenterDownLoadTmpDir()
  local dir = "data/custommodel_download_tmp/"
  if gFunc_isStdioDirExist(dir) then
    gFunc_deleteStdioDir(dir)
  end
end

function DeleteSnapshotTmpDir()
  local dir = "data/snapshot_tmp/"
  if gFunc_isStdioDirExist(dir) then
    gFunc_deleteStdioDir(dir)
  end
end

ResourceCenterSelectFolderUIType = {SelectFolder = 1, SelectResource = 2}
ResourceCenterMoveFileUIType = {
  MoveFile = 1,
  UploadFile = 2,
  DeleteFile = 3,
  DeleteAttention = 4,
  CancelUploadFile = 5,
  CancelUploadAttention = 6,
  UploadAttention = 7,
  OldVersionFile = 8,
  LimitMove = 9
}
ResourceCenterMaxFolderLimit = 50
ResourceCenterNewVersionSwitch = true
ResourceCenterUploadTestSwitch = false
ResourceCenterAnimationTest = false

function ResourceCenterSetResIcon(type, iconUI, filename, resType)
  resType = resType or CUSTOM_MODEL_TYPE
  if resType == CUSTOM_MODEL_TYPE then
    local modelType = ResourceCenterGetModelType(type, filename)
    threadpool:work(function()
      SetModelIcon(iconUI, filename, modelType)
    end)
  elseif resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if motionData and motionData.DataType == MotionDataType.GROUP then
      iconUI:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      iconUI:SetTexUV("icon_model_pack")
    elseif motionData and motionData.DataType == MotionDataType.SINGLE then
      local singleData
      for _, value in pairs(motionData.Motion) do
        singleData = value
        break
      end
      if singleData and singleData.From == g_enum_comm.ResCenter.MotionFrom.CUSTOM_MODEL then
        iconUI:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        iconUI:SetTexUV("icon_bone")
      else
        iconUI:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        iconUI:SetTexUV("icon_model")
      end
    end
  elseif resType == CUSTOM_PIC_TYPE then
    RC_CustomPicLibSetResIcon(type, iconUI, filename, resType)
  end
end

function ResourceCenterGetModelType(menuType, filename)
  local fileType = -1
  local customModel = CustomModelMgr:getCustomModel(menuType, filename)
  if not customModel then
    local actorModelData = CustomModelMgr:findCustomActorModelData(menuType, filename)
    if actorModelData then
      fileType = ACTOR_MODEL
    else
      local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(menuType, filename, true)
      if fullyCustomModel then
        fileType = fullyCustomModel:getModelType()
      else
        local importCustomModel = ImportCustomModelMgr:findImportCustomModel(menuType, filename)
        if importCustomModel then
          return importCustomModel:getModelType()
        end
      end
    end
  else
    fileType = customModel:getModelType()
  end
  return fileType
end

function ResourceCenterGetModelAuthUin(menuType, filename)
  local authUin = 0
  local customModel = CustomModelMgr:getCustomModel(menuType, filename)
  if not customModel then
    local actorModelData = CustomModelMgr:findCustomActorModelData(menuType, filename)
    if actorModelData then
      if actorModelData.getAuthUin then
        authUin = actorModelData:getAuthUin()
      end
    else
      local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(menuType, filename, true)
      if fullyCustomModel and fullyCustomModel.getAuthUin then
        authUin = fullyCustomModel:getAuthUin()
      else
        local importCustomModel = ImportCustomModelMgr:findImportCustomModel(menuType, filename)
        if importCustomModel then
          authUin = importCustomModel:getAuthUin()
        end
      end
    end
  elseif customModel.getAuthUin then
    authUin = customModel:getAuthUin()
  end
  return authUin
end

function ResourceCenterCheckAndAddOneResource(filename, needsave, index, type, reType)
  if type == RES_MODEL_CLASS and ResourceCenter.initPublicLibResourceManifest then
    ResourceCenter:initPublicLibResourceManifest(false)
  end
  local foldersNum = ResourceCenter:getResClassNum(type, reType)
  for i = 1, foldersNum do
    local folderData = ResourceCenter:getClassInfo(type, i - 1, reType)
    if folderData then
      local modelsNum = folderData:getModelNum()
      for j = 1, modelsNum do
        if filename == folderData:getModelName(j - 1) then
          return
        end
      end
    end
  end
  ResourceCenter:addOneResToClass(filename, needsave, index, type, reType)
end

function SwitchAccountHandle()
  if ResourceCenterNewVersionSwitch then
    local ResourceCenterCtrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
    if ResourceCenterCtrl then
      ResourceCenterCtrl:ClearDownloadQueue()
      ResourceCenterCtrl:ClearUploadQueue()
      ResourceCenterCtrl:ClearCancelUploadQueue()
    end
    local ResourceCenterCustomPicMgrCtrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
    if ResourceCenterCustomPicMgrCtrl then
      ResourceCenterCustomPicMgrCtrl.model:setHasParseNetInfo(false)
    end
    GetInst("ResourceDataManager"):clearUploadQueue()
    GetInst("ResourceDataManager"):clearDownQueue()
    GetInst("ResourceService"):ResetUploadedData()
    if isAbroadEvn() then
    else
      GetInst("ResourceService"):reqPullUploadedResList()
    end
    GetInst("ResourceLibDataManager"):ClearData()
  end
end

function ResourceShopKindList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopKind"):UpdateCellInfo(tableView, index)
end

function ResourceShopKindList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceShopKind"):GetCellCount()
end

function ResourceShopKindList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopKind"):GetCellSize(index)
end

function ResourceShopKindList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceShopKind"):RecycleCell(cell)
end

function ResourceShopTopicList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopTopic"):UpdateCellInfo(tableView, index)
end

function ResourceShopTopicList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceShopTopic"):GetCellCount(tableView)
end

function ResourceShopTopicList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopTopic"):GetCellSize(tableView, index)
end

function ResourceShopTopicList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceShopTopic"):RecycleCell(cell)
end

function ResourceCenterFolderBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):FolderListUpdateCellInfo(tableView, index)
end

function ResourceCenterFolderBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):FolderListGetCellCount(tableView)
end

function ResourceCenterFolderBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):FolderListGetCellSize(tableView, index)
end

function ResourceCenterFolderBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceCenter"):FolderListRecycleCell(tableView, cell)
end

function ResourceCenterResourceListBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):ResourceListUpdateCellInfo(tableView, index)
end

function ResourceCenterResourceListBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):ResourceListGetCellCount(tableView)
end

function ResourceCenterResourceListBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):ResourceListGetCellSize(tableView, index)
end

function ResourceCenterResourceListBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceCenter"):ResourceListRecycleCell(tableView, cell)
end

function ResourceCenterSelectFolderFolderBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):FolderListUpdateCellInfo(tableView, index)
end

function ResourceCenterSelectFolderFolderBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):FolderListGetCellCount(tableView)
end

function ResourceCenterSelectFolderFolderBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):FolderListGetCellSize(tableView, index)
end

function ResourceCenterSelectFolderFolderBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):FolderListRecycleCell(tableView, cell)
end

function ResourceCenterSelectFolderResourceBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):ResourceListUpdateCellInfo(tableView, index)
end

function ResourceCenterSelectFolderResourceBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):ResourceListGetCellCount(tableView)
end

function ResourceCenterSelectFolderResourceBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):ResourceListGetCellSize(tableView, index)
end

function ResourceCenterSelectFolderResourceBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder"):ResourceListRecycleCell(tableView, cell)
end

function ResourceCenterMoveFileResourceBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterMoveFile"):ResourceListUpdateCellInfo(tableView, index)
end

function ResourceCenterMoveFileResourceBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterMoveFile"):ResourceListGetCellCount(tableView)
end

function ResourceCenterMoveFileResourceBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterMoveFile"):ResourceListGetCellSize(tableView, index)
end

function ResourceCenterMoveFileResourceBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceCenterMoveFile"):ResourceListRecycleCell(tableView, cell)
end

function ResourceCenterCreateBoardResourceBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterCreateBoard"):ResourceListUpdateCellInfo(tableView, index)
end

function ResourceCenterCreateBoardResourceBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterCreateBoard"):ResourceListGetCellCount(tableView)
end

function ResourceCenterCreateBoardResourceBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterCreateBoard"):ResourceListGetCellSize(tableView, index)
end

function ResourceCenterCreateBoardResourceBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceCenterCreateBoard"):ResourceListRecycleCell(tableView, cell)
end

function IsResourceUploading(fileName)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):IsResourceUploading(fileName)
end

function IsResourceInUploadQueue(fileName)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):IsResourceInUploadQueue(fileName)
end

function IsResourceDownloading(resId)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):IsResourceUploading(resId)
end

function IsResourceInDownloadQueue(resId)
  return GetInst("UIManager"):GetCtrl("ResourceCenter"):IsResourceInUploadQueue(resId)
end

function ResourceCenterGetAnimationFolderByClass(menuType)
  local motionFilePath = ""
  if menuType == MAP_MODEL_CLASS then
    if ClientCurGame:isInGame() then
      local curwid = WorldMgr:getWorldId()
      motionFilePath = "data/w" .. curwid .. "/custommotion/"
    end
  elseif menuType == RES_MODEL_CLASS then
    motionFilePath = "data/custommotion/"
  end
  return motionFilePath
end

function UpdateResourceGridStatus(cell, menuType, resType, resStatus, resId, fileName)
  local lw, lh = 20, 20
  local parentName = cell:GetName()
  local ui_state = getglobal(parentName .. "State")
  local ui_mask = getglobal(parentName .. "Mask")
  local ui_bkg = getglobal(parentName .. "Bkg")
  local ui_breakBkg = getglobal(parentName .. "BreakBkg")
  local ui_breakLawIcon = getglobal(parentName .. "BreakLawIcon")
  ui_bkg:SetTexUV("img_icon_lignt")
  ui_mask:Hide()
  ui_state:Show()
  ui_state:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
  ui_state:SetAngle(0)
  if ui_breakBkg then
    ui_breakBkg:Hide()
  end
  if ui_breakLawIcon then
    ui_breakLawIcon:Hide()
  end
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(fileName)
    if motionData then
      local isViolations = ARMotionCapture:MotionIsViolations(motionData)
      if isViolations then
        if ui_breakBkg then
          ui_breakBkg:Show()
        end
        if ui_breakLawIcon then
          ui_breakLawIcon:Show()
        end
        return
      end
      if motionData.AuthUin ~= AccountManager:getUin() then
        if resStatus == MAPORIGINAL_STATUS then
          ui_bkg:SetTexUV("img_icon_lignt_dark")
          ui_state:SetTexUV("icon_top_b")
          ui_state:SetAngle(180)
        else
          ui_bkg:SetTexUV("img_icon_lignt_y")
          ui_state:SetTexUV("icon_top_b")
          ui_state:SetAngle(180)
        end
        lw, lh = 14, 16
      else
        local uploaded = true
        for _, motion in pairs(motionData.Motion) do
          if motion.NeedUpload == true then
            uploaded = false
            break
          end
        end
        if uploaded then
          ui_state:SetTexUV("icon_pcserver_black")
          lw, lh = 20, 14
        else
          ui_state:Hide()
        end
      end
    else
      ui_state:Hide()
    end
    if motionData then
      for _, motion in pairs(motionData.Motion) do
        if motion.NeedDownload == true then
          ui_mask:Show()
          break
        end
      end
    end
  elseif resStatus == CANNOT_UPLOAD_STATUS then
    ui_state:SetTexUV("icon_tipoff_circle")
    lw, lh = 16, 16
  elseif resStatus == CAN_UPLOAD_STATUS and IsResourceInUploadQueue(fileName) then
    ui_state:SetTexUV("icon_uploading")
    lw, lh = 20, 14
  elseif resStatus == UPLOADED_STATUS then
    if fileName == "" or not ResourceCenter:checkUploadedResLocalStatus(menuType, fileName, resType) then
      ui_mask:Show()
      if IsResourceInDownloadQueue(resId) then
        ui_state:SetTexUV("icon_uploading")
        ui_state:SetAngle(180)
      else
        ui_state:SetTexUV("icon_pcserver_white")
      end
    else
      ui_state:SetTexUV("icon_pcserver_black")
    end
    lw, lh = 20, 14
  elseif resStatus == DOWNLOAD_STATUS then
    ui_bkg:SetTexUV("img_icon_lignt_y")
    ui_state:SetTexUV("icon_top_b")
    ui_state:SetAngle(180)
    lw, lh = 14, 16
  elseif resStatus == PUBLISHED_STATUS then
    ui_state:SetTexUV("icon_onshelves")
    if fileName == "" or not ResourceCenter:checkUploadedResLocalStatus(menuType, fileName, resType) then
      ui_mask:Show()
      if IsResourceInDownloadQueue(resId) then
        ui_state:SetTexUV("icon_uploading")
        ui_state:SetAngle(180)
      end
    end
    lw, lh = 20, 14
  elseif resStatus == MAPORIGINAL_STATUS then
    ui_bkg:SetTexUV("img_icon_lignt_dark")
    ui_state:SetTexUV("icon_top_b")
    ui_state:SetAngle(180)
    lw, lh = 14, 16
  else
    ui_state:Hide()
  end
  if IsResourceInBanResList(resId) and resType ~= ANIMATION_TYPE then
    ui_state:Show()
    ui_state:SetAngle(0)
    ui_state:SetTexUV("icon_report")
    lw, lh = 17, 14
  end
  ui_state:SetWidth(lw)
  ui_state:SetHeight(lh)
end

function IsResourceInBanResList(resId)
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
  if ctrl then
    return ctrl:IsInBanResList(resId)
  end
  return false
end

function IsPluginPackageInBanResList(uuid)
  local resId
  local moddesc = ModMgr:getModDescByUUID(uuid)
  if moddesc then
    resId = moddesc.resId
  end
  return IsResourceInBanResList(resId or "")
end

function CanNotBePublishedImportModel(fileName)
  local importCustomModel = ImportCustomModelMgr:findImportCustomModel(RES_MODEL_CLASS, fileName)
  if importCustomModel and not check_apiid_ver_conditions(ns_version.resource_import_model, false) then
    return true
  end
  return false
end

function ResourceCenterPluginPackageSwitch()
  return check_apiid_ver_conditions(ns_version.resource_plugin_package_switch, false)
end

function ResourceCenterShouldShieldPluginPackage()
  local shouldShield = false
  if ResourceCenterPluginPackageSwitch() then
    if openType ~= ResourceCenterOpenFrom.FromMap then
      shouldShield = false
    elseif not (CurWorld and (CurWorld:isGameMakerMode() or CurWorld:isCreativeMode())) or not IsInOwnMap() then
      shouldShield = true
    else
      shouldShield = false
    end
  else
    shouldShield = true
  end
  return shouldShield
end

PluginPackageFlag = {
  OFFICIAL = 1,
  LOCAL = 2,
  UPLOADED = 3,
  PUBLISHED = 4,
  DOWNLOAD = 5,
  BAN = 6,
  RECREATION = 7
}
PluginPackageType = {
  ALL = 1,
  LOCAL = 2,
  PURCHASE = 3,
  OFFICAL = 4
}
PluginPackageErrorCode = {
  OK = 0,
  DIR_NOT_EXIT = 1,
  GET_UPLOAD_URL_FAIL = 2,
  ZIP_FILE_ERROR = 3,
  ZIP_FUNC_ERROR = 4,
  NO_ZIP_FILE = 5,
  UPLOAD_SIZE_LIMIT = 6,
  MD5_ERROR = 7,
  UPLOADING_ERROR = 8,
  ADD_UPLOAD_AUTHOR_ERROR = 9,
  CANCEL_UPLOAD_ERROR = 10,
  GET_UPLOADED_INFO_ERROR = 11,
  NO_NET = 12,
  DOWNLOADING_ERROR = 13,
  UPLOADING_PROGRESS = 14,
  DOWNING_PROGRESS = 15
}
PluginPreviewType = {
  block = 1,
  actor = 2,
  item = 3,
  crafting = 4,
  furnace = 5,
  plot = 6,
  status = 7
}
PluginResMaxCount = 5

function GetChangeM(size)
  if size then
    local num = size / 1048576
    return tonumber(string.format("%0.2f", num))
  end
  return 0
end

PluginPackageLocalStatus = {
  old = -1,
  same = 0,
  new = 1
}

function IsLocalPluginPackageNew(uuid, savetime)
  local moddesc = ModMgr:getModDescByUUID(uuid)
  if moddesc and savetime and tonumber(savetime) then
    if tonumber(savetime) > moddesc.timeStamp then
      return PluginPackageLocalStatus.old
    elseif tonumber(savetime) < moddesc.timeStamp then
      return PluginPackageLocalStatus.new
    end
  end
  return PluginPackageLocalStatus.same
end

function IsLocalPluginPackageLatestUploaded(uuid)
  local moddesc = ModMgr:getModDescByUUID(uuid)
  if moddesc then
    local info = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(uuid)
    if info and info.savetime and tonumber(info.savetime) == moddesc.timeStamp then
      return true
    end
  end
  return false
end

function HandleCoverClipping(parent)
  local width = parent:GetWidth()
  local height = parent:GetHeight()
  local realWidth = parent:getRelWidth()
  local realHeight = parent:getRelHeight()
  local ratio = width / height
  local w = math.floor(realHeight * ratio)
  local u = math.floor((realWidth - w) / 2)
  parent:SetTexUV(u, 0, w, realHeight)
end

function IsInOwnMap()
  local wdesc = AccountManager:getCurWorldDesc()
  local mapOwnerUin = wdesc and wdesc.realowneruin or nil
  local uin = AccountManager:getUin()
  return uin == mapOwnerUin
end

function ResourceCenterInitResLib()
  ResourceCenter:initPublicLibResourceManifest(false)
  ResourceCenter:loadPublicLibRes()
end

function ResourceCenterCurrentSelectMapInitRes(owid)
  if not owid then
    return
  end
  ResourceCenter:loadMapModelData(owid)
  ARMotionCapture:LoadLocalMapMotionData(owid)
end

function ResourceCenterLeaveCurrentSelectMap()
  ResourceCenter:clearMapModelData()
  ARMotionCapture:ClearMapMotionData()
end

function ResourceCenterCurrentSelectMapInitMods(owid)
  if not owid then
    return
  end
  ResourceCenterCurrentClearMods(owid)
  ModMgr:loadWorldMods(owid, -1)
end

function ResourceCenterCurrentClearMods(owid)
  ModMgr:unLoadCurMods(owid, false)
end

function CommonSort(sort_table, rule_list)
  local function sort_func(first_info, second_info)
    for index, v in ipairs(rule_list) do
      if not first_info[v.key] or not second_info[v.key] then
        return false
      end
      if first_info[v.key] < second_info[v.key] then
        if not v.revert then
          return true
        else
          return false
        end
      end
      if first_info[v.key] > second_info[v.key] then
        if not v.revert then
          return false
        else
          return true
        end
      end
    end
    return false
  end
  
  table.sort(sort_table, sort_func)
end

function IsResourceInOriginal(menuType, resType, filename, downuin)
  if not filename then
    return false
  end
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if motionData and motionData.AuthUin ~= AccountManager:getUin() then
      return true
    end
  elseif resType == CUSTOM_MODEL_TYPE then
    local authuin = ResourceCenterGetModelAuthUin(menuType, filename)
    if 0 < downuin and downuin ~= AccountManager:getUin() then
      return true
    elseif 0 < authuin and AccountManager:getUin() ~= authuin and downuin == 0 then
      return true
    end
  end
  return false
end

ResourceCenterOpenFrom = {
  FromLobby = 1,
  FromArchive = 2,
  FromMap = 3,
  IceField = 4
}

function ResourceCenterArchiveSelectOwid()
  local IsLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  local owid
  if IsLobby == ResourceCenterOpenFrom.FromArchive then
    owid, _ = GetInst("ResourceDataManager"):GetSelectMapInfo()
  elseif IsLobby == ResourceCenterOpenFrom.FromLobby then
    owid = GetInst("ResourceDataManager"):GetResourceCenterMapSelect()
  else
    owid = CurWorld and CurWorld:getOWID() or 0
  end
  if type(owid) ~= "number" then
    owid = 0
  end
  return owid
end

function ResourceCenterGetCurMapDesc()
  if ClientCurGame and AccountManager then
    if ClientCurGame:isInGame() then
      return AccountManager:getCurWorldDesc()
    else
      local owid = ResourceCenterArchiveSelectOwid()
      return AccountManager:findWorldDesc(owid)
    end
  end
end

function ResourceCenterIsInMap()
  local IsLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  if IsLobby ~= ResourceCenterOpenFrom.FromMap then
    return false
  else
    return true
  end
end

function ResourceCenterIsInArchive()
  local IsLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  if IsLobby ~= ResourceCenterOpenFrom.FromArchive then
    return false
  else
    return true
  end
end

UIPackageFlag = {
  OFFICIAL = 1,
  LOCAL = 2,
  UPLOADED = 3,
  PUBLISHED = 4,
  DOWNLOAD = 5,
  BAN = 6,
  RECREATION = 7
}
UIPackageType = {
  ALL = 1,
  LOCAL = 2,
  PURCHASE = 3,
  OFFICAL = 4
}
UIPackageErrorCode = PluginPackageErrorCode
UIPackageLocalStatus = PluginPackageLocalStatus
IsUIPackageInBanResList = IsPluginPackageInBanResList

function MiniuiSetCustomPicIcon(gloader, id)
  gloader = tolua.cast(gloader, "miniui.GLoader")
  GetInst("ResourceDataManager"):SetGloaderIconCustomPic(gloader, id)
end

function DisplayBoardDownCustomPic(strId, uiid)
  local function func()
    if not TriggerObjLibMgr then
      return
    end
    local boardmgr = TriggerObjLibMgr:getDisplayBoardMgr()
    if boardmgr then
      boardmgr:DownloadTextureCb(strId, uiid)
    end
  end
  
  ResourceDownCustomPic(strId, func)
end

function ResourceDownCustomPic(strId, func)
  if string.find(strId, "/") or string.find(strId, "\\") then
    func()
    return
  end
  local _, _, sType, sId = string.find(strId, "(%w+)_([%w-_]+)")
  if tonumber(sType) ~= DEVUI_ICONRES_TYPE_CUSTOMPIC then
    func()
    return
  end
  GetInst("ResourceDataManager"):DownCustomPicByStrId(sId, func)
end
