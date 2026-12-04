local SceneEditorResourceItemManage = ClassEx("SceneEditorResourceItemManage")
local CheckConfig = {
  [1] = {
    key = "block",
    type = BLOCK_MOD,
    checkfunc = function(gamemod, id)
      return gamemod:GetBlockDefById(id)
    end
  },
  [2] = {
    key = "actor",
    type = ACTOR_MOD,
    checkfunc = function(gamemod, id)
      return gamemod:GetMonsterDefById(id)
    end
  },
  [3] = {
    key = "item",
    type = ITEM_MOD,
    checkfunc = function(gamemod, id)
      return gamemod:GetItemDefById(id)
    end
  },
  [6] = {
    key = "status",
    type = STATUS_MOD,
    checkfunc = function(gamemod, id)
      return gamemod:GetBuffDefById(id)
    end
  },
  [7] = {
    key = "plot",
    type = PLOT_MOD,
    checkfunc = function(gamemod, id)
      return gamemod:GetNpcPlotDefById(id)
    end
  },
  [8] = {
    key = "craft",
    type = CRAFT_MOD,
    checkfunc = function(gamemod, id)
      return gamemod:GetCraftingDefById(id)
    end
  },
  [9] = {
    key = "furnace",
    type = FURNACE_MOD,
    checkfunc = function(gamemod, id)
      return gamemod:GetFurnaceDefById(id)
    end
  }
}

function SceneEditorResourceItemManage:Create(param)
  return ClassList.SceneEditorResourceItemManage.new(param)
end

function SceneEditorResourceItemManage:Init(param)
  local root = param.view.root
  self.widgets = {}
  self.widgets.root = root:getChildByPath("manage.n21")
  root = self.widgets.root
  self.widgets.root:setVisible(false)
  self.widgets.none = root:getChild("none")
  self.widgets.backBtn = root:getChild("back")
  self.widgets.selectAll = root:getChild("selectAll")
  self.widgets.chooseTitle = root:getChild("chooseTitle")
  self.widgets.optionNodes = {}
  local cfg = {
    "move",
    "download",
    "delete",
    "reduction",
    "import",
    "sync",
    "upload",
    "unupload",
    "copy",
    "open",
    "band",
    "rename",
    "short_cut"
  }
  for idx, key in ipairs(cfg) do
    self.widgets.optionNodes[idx - 1] = root:getChild(key)
  end
  for key, itemNode in pairs(self.widgets.optionNodes) do
    GetInst("MiniUIEventDispatcher"):addEventListener(itemNode, UIEventType_Click, function(obj, context)
      self:OptionClick(key)
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.backBtn, UIEventType_Click, function(obj, context)
    self:BackClick()
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_OPERATION", "Return", "click", self.eventTab)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.selectAll, UIEventType_Click, function(obj, context)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.manage_select_all)
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_OPERATION", "Selectall", "click", self.eventTab)
  end)
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  self:ResetManageOption()
  setmetatable(self._manageData, {__mode = "v"})
  self.selectOwid, self.realuin = GetInst("ResourceDataManager"):GetSelectMapInfo()
end

function SceneEditorResourceItemManage:Refresh()
  self:refreshUI()
end

function SceneEditorResourceItemManage:Reset()
end

function SceneEditorResourceItemManage:OnRemove()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorResourceItemManage:ResetManageOption()
  self._manage = {}
  self._manageData = {}
  self._selectCount = 0
end

function SceneEditorResourceItemManage:refreshUI()
  local showList = {}
  for index = 0, 12 do
    local isShow = self._manage[index] == 1
    if self._manage[index] then
      table.insert(showList, self.widgets.optionNodes[index])
    end
    self.widgets.optionNodes[index]:setVisible(isShow)
  end
  local isShowNone = table.num_pairs(self._manage) == 0
  self.widgets.none:setVisible(isShowNone)
  local num = #showList
  if 0 < num then
    local midPox = 345
    local space = 5
    local width = self.widgets.optionNodes[1]:getWidth()
    local leftPos = midPox - ((num - 1) * space + num * width) / 2
    for _, value in ipairs(showList) do
      value:setX(leftPos)
      value:setY(17)
      leftPos = leftPos + width + space
    end
  end
  local str = clearUBBStr(GetS(101004, tostring(table.num_pairs(self._manageData))))
  if self.widgets.chooseTitle then
    self.widgets.chooseTitle:setText(str)
  end
end

function SceneEditorResourceItemManage:BackClick()
  GetInst("SceneEditorResourceUIHelp"):StopManage()
end

function SceneEditorResourceItemManage:OptionClick(option)
  print("OptionClick", option)
  local classify = GetInst("SceneEditorResourceUIHelp"):GetFirstClassify()
  if SceneEditorResourceDef.manage.move == option then
    local page = GetInst("SceneEditorResourceUIHelp"):GetPage()
    local lib = GetInst("ResourceLibDataManager"):GetLibrary()
    local selectData = self._manageData
    local param = {
      page = page,
      classifyID = classify,
      lib = lib,
      selectData = selectData
    }
    SceneEditorUIInterface:OpenUI("ResPoolMoveFolder", "miniui/miniworld/ugc_sceneeditor", "ResPoolMoveFolderAutoGen", param)
  elseif SceneEditorResourceDef.manage.download == option then
    if classify == SceneEditorResourceDef.firstClassType.modPackage then
      self:DownSelectPluginData()
    elseif classify == SceneEditorResourceDef.firstClassType.model or classify == SceneEditorResourceDef.firstClassType.motion then
      self:DownModelAndMotion()
    end
  elseif SceneEditorResourceDef.manage.delete == option or SceneEditorResourceDef.manage.reduction == option then
    self:DeleteReductionRes(SceneEditorResourceDef.manage.reduction == option)
  elseif SceneEditorResourceDef.manage.import == option then
    if classify == SceneEditorResourceDef.firstClassType.modPackage then
      self:ImportPluginPkgData()
    elseif classify == SceneEditorResourceDef.firstClassType.UI then
      self:ImportUIProject()
    elseif classify == SceneEditorResourceDef.firstClassType.blueprint then
      self:ImportBluePrint()
    elseif classify >= SceneEditorResourceDef.firstClassType.block and classify <= SceneEditorResourceDef.firstClassType.furnace then
      self:ImportPlugin2Map()
    end
  elseif SceneEditorResourceDef.manage.sync == option then
    local curlibary = GetInst("ResourceLibDataManager"):GetLibrary()
    if curlibary == 1 and self:IsTemplateMap() then
      ShowGameTips(GetS(301320), 3)
      return
    end
    if classify == SceneEditorResourceDef.firstClassType.modPackage then
      self:SyncPluginPkgData()
    elseif classify == SceneEditorResourceDef.firstClassType.blueprint then
      self:SyncBluePrint()
    else
      self:SyncUIProject()
    end
  elseif SceneEditorResourceDef.manage.upload == option then
    if classify == SceneEditorResourceDef.firstClassType.modPackage then
      self:UploadSelectPluginData()
    elseif classify == SceneEditorResourceDef.firstClassType.blueprint then
      self:UploadBluePrint()
    else
      self:UploadSelectData()
    end
  elseif SceneEditorResourceDef.manage.cancelUpload == option then
    if classify == SceneEditorResourceDef.firstClassType.modPackage then
      self:CancelUploadPluginData()
    elseif classify == SceneEditorResourceDef.firstClassType.blueprint then
      self:CancelUploadBluePrint()
    else
      self:CancelUploadSelectData()
    end
  elseif SceneEditorResourceDef.manage.copy == option then
    if classify == SceneEditorResourceDef.firstClassType.UI then
      self:CopyUIProject()
    elseif classify == SceneEditorResourceDef.firstClassType.object then
      self:CopyPrefab()
    end
  elseif SceneEditorResourceDef.manage.active == option then
    self:AcitvePluginPkg()
  elseif SceneEditorResourceDef.manage.forbidden == option then
    self:ForbiddenPluginPkg()
  elseif SceneEditorResourceDef.manage.rename == option then
    if classify == SceneEditorResourceDef.firstClassType.blueprint then
      self:RenameBluePrint()
    else
      self:RenameUIProject()
    end
  elseif SceneEditorResourceDef.manage.short_cut == option then
    self:AddToShutCut()
  end
  self:ReportEvent(option)
end

function SceneEditorResourceItemManage:ReportEvent(option)
  local retport = ""
  if SceneEditorResourceDef.manage.short_cut == option then
    retport = "Addtoshortcutbar"
  elseif SceneEditorResourceDef.manage.reduction == option then
    retport = "Reduction"
  elseif SceneEditorResourceDef.manage.delete == option then
    retport = "Delete"
  elseif SceneEditorResourceDef.manage.sync == option then
    retport = "Synchronization"
  elseif SceneEditorResourceDef.manage.copy == option then
    retport = "Copy"
  elseif SceneEditorResourceDef.manage.rename == option then
    retport = "Rename"
  elseif SceneEditorResourceDef.manage.forbidden == option then
    retport = "Disable"
  elseif SceneEditorResourceDef.manage.import == option then
    retport = "Import"
  elseif SceneEditorResourceDef.manage.download == option then
    retport = "Download"
  elseif SceneEditorResourceDef.manage.upload == option then
    retport = "Upload"
  elseif SceneEditorResourceDef.manage.cancelUpload == option then
    retport = "Cancelupload"
  elseif SceneEditorResourceDef.manage.active == option then
    retport = "Enable"
  elseif SceneEditorResourceDef.manage.move == option then
    retport = "Move"
  end
  GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_OPERATION", retport, "click", self.eventTab)
end

function SceneEditorResourceItemManage:DownModelAndMotion()
  if GetInst("ResourceCenterDataManager"):DownModelAndMotions(self._manageData) then
    self:BackClick()
  end
end

function SceneEditorResourceItemManage:DeleteReductionRes(isReduction)
  local curlibary = GetInst("ResourceLibDataManager"):GetLibrary()
  local classify = GetInst("SceneEditorResourceUIHelp"):GetFirstClassify()
  if classify == SceneEditorResourceDef.firstClassType.modPackage then
    if not isReduction or curlibary == 1 then
      self:RemovePluginPkgData()
    else
      self:ReductionOfficePkgData()
    end
  elseif classify >= SceneEditorResourceDef.firstClassType.block and classify <= SceneEditorResourceDef.firstClassType.furnace and classify ~= SceneEditorResourceDef.firstClassType.UI then
    self:RemovePluginData(isReduction)
  elseif classify == SceneEditorResourceDef.firstClassType.model or classify == SceneEditorResourceDef.firstClassType.motion then
    self:DeleteModelAnimation()
  elseif classify == SceneEditorResourceDef.firstClassType.UI then
    self:DeleteUIProject()
  elseif classify == SceneEditorResourceDef.firstClassType.pic then
    self:DeleteCustomPic()
  elseif classify == SceneEditorResourceDef.firstClassType.music then
    self:DeleteMusic()
  elseif classify == SceneEditorResourceDef.firstClassType.blueprint then
    self:DeleteBluePrint()
  elseif classify == SceneEditorResourceDef.firstClassType.object then
    self:DeletePrefab()
  end
end

function SceneEditorResourceItemManage:DeleteModelAnimation()
  local transData = {}
  local showTransData = {}
  local resType = SceneEditorResourceDef:FirstClassToResType(GetInst("SceneEditorResourceUIHelp"):GetFirstClassify())
  local fromType = SceneEditorResourceDef:NewLibToOldLib(GetInst("ResourceLibDataManager"):GetLibrary())
  local ResourceCenterCtrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
  for _, value in pairs(self._manageData) do
    local fromIndex = value.secondClassify
    local fileIndx = value.resourceKey
    local status = value.resourceStatus
    local fileName = value.fileName
    local resid = value.resId
    local formatData = {}
    formatData.menuType = fromType
    formatData.folderIndex = fromIndex
    formatData.fileIndex = fileIndx
    formatData.fileName = fileName
    formatData.resType = resType
    formatData.resStatus = status
    formatData.itemData = value
    formatData.manageType = SceneEditorResourceDef.manage.delete
    if fromType == 0 then
      table.insert(transData, formatData)
      table.insert(showTransData, value)
    elseif (status == CAN_UPLOAD_STATUS or status == CANNOT_UPLOAD_STATUS or status == DOWNLOAD_STATUS) and not IsResourceInUploadQueue(fileName) then
      table.insert(transData, formatData)
      table.insert(showTransData, value)
    end
  end
  
  local function delete_callback()
    threadpool:work(function()
      for i, v in ipairs(transData) do
        if v.itemData.isMapResData then
          UGCGetInst("UGCMapResourceMgr"):DeleteResource(v.itemData.resId)
        else
          ResourceCenter:removeResource(v.menuType, v.folderIndex, v.fileName, v.resType)
          if v.resType == ANIMATION_TYPE then
            ResourceCenterCtrl:RemoveAnimation(v.menuType, v.fileName)
          end
        end
      end
      self:BackClick()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.delete_resource_data, showTransData)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_list)
      GetInst("ResourceLibDataManager"):DelNoQuoteFilesInMap(transData)
    end)
  end
  
  if 0 < #transData then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.delete,
      data = showTransData,
      callBack = function()
        delete_callback()
      end
    })
  end
end

function SceneEditorResourceItemManage:UploadSelectData()
  local transData = {}
  local invalidData = {}
  local oldVersionData = {}
  local showTransData = {}
  local showInvalidData = {}
  local showOldVersionData = {}
  local resType = SceneEditorResourceDef:FirstClassToResType(GetInst("SceneEditorResourceUIHelp"):GetFirstClassify())
  local fromType = SceneEditorResourceDef:NewLibToOldLib(GetInst("ResourceLibDataManager"):GetLibrary())
  local ResourceCenterCtrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
  for index, value in pairs(self._manageData) do
    local fromIndex = value.secondClassify
    local fileIndx = value.resourceKey
    local status = value.resourceStatus
    local fileName = value.fileName
    local formatData = {}
    formatData.menuType = fromType
    formatData.folderIndex = fromIndex
    formatData.fileIndex = fileIndx
    formatData.fileName = fileName
    formatData.resType = resType
    formatData.resStatus = status
    formatData.itemData = value
    formatData.manageType = SceneEditorResourceDef.manage.upload
    if ANIMATION_TYPE == resType then
      if ResourceCenterCtrl:canUploadAnimation(fileName, fromType) then
        table.insert(transData, formatData)
        table.insert(showTransData, value)
      end
    elseif CAN_UPLOAD_STATUS == status and fileName ~= "" and not IsResourceInUploadQueue(fileName) and ResourceCenter:checkUploadedResLocalStatus(fromType, fileName, resType) then
      if ResourceCenter:hasCustFlag(PUBLIC_LIB, fileName) then
        table.insert(transData, formatData)
        table.insert(showTransData, value)
      else
        table.insert(oldVersionData, formatData)
        table.insert(showOldVersionData, value)
      end
    elseif CANNOT_UPLOAD_STATUS == status then
      table.insert(invalidData, formatData)
      table.insert(showInvalidData, value)
    end
  end
  
  local function oldversion_callback()
    if 0 < #oldVersionData then
      self:ShowResManage({
        manageType = SceneEditorResourceDef.manage.oldVersionFile,
        data = showOldVersionData,
        callBack = function()
          self:BackClick()
        end
      })
    elseif 0 < #transData or 0 < #invalidData then
      self:BackClick()
    end
  end
  
  local function invalid_callback()
    if 0 < #invalidData then
      self:ShowResManage({
        manageType = SceneEditorResourceDef.manage.uploadAttention,
        data = showInvalidData,
        callBack = function()
          oldversion_callback()
        end
      })
    else
      oldversion_callback()
    end
  end
  
  local function upload_callback()
    threadpool:work(function()
      if ANIMATION_TYPE == resType then
        ResourceCenterCtrl:UploadAnimations(transData)
        return
      end
      ResourceCenterCtrl:ConfirmUploadResources(transData)
    end)
  end
  
  if 0 < #transData then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.upload,
      data = showTransData,
      callBack = function()
        upload_callback()
        invalid_callback()
      end
    })
  else
    invalid_callback()
  end
end

function SceneEditorResourceItemManage:UploadSelectPluginData()
  local transData = {}
  local uin = AccountManager:getUin()
  for _, value in pairs(self._manageData) do
    local uuid = value.resourceKey
    local modDesc = ModMgr:getModDescByUUID(uuid)
    if modDesc and value.resourceStatus == PluginPackageFlag.LOCAL and value.resourceAuthor == uin then
      table.insert(transData, value)
    end
  end
  
  local function cancel_upload_callback()
    GetInst("ResourceCenterDataManager"):uploadPluginPkg(transData)
    self:BackClick()
  end
  
  if 0 < #transData then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.upload,
      data = transData,
      callBack = cancel_upload_callback
    })
  end
end

function SceneEditorResourceItemManage:DownSelectPluginData()
  local transData = {}
  local uin = AccountManager:getUin()
  for _, value in pairs(self._manageData) do
    if value.needDownload and value.resourceAuthor == uin then
      table.insert(transData, value)
    end
  end
  if 0 < #transData then
    MessageBox(5, GetS(33140), function(btn)
      if btn == "left" then
        GetInst("ResourceCenterDataManager"):DownPluginDatas(transData)
        self:BackClick()
      end
      if btn == "right" then
      end
    end)
  end
end

function SceneEditorResourceItemManage:CancelUploadPluginData()
  local transData = {}
  local showTransData = {}
  local uin = AccountManager:getUin()
  for _, value in pairs(self._manageData) do
    local uuid = value.resourceKey
    local modDesc = ModMgr:getModDescByUUID(uuid)
    if modDesc and not value.needDownload and value.resourceStatus == PluginPackageFlag.UPLOADED and value.resourceAuthor == uin then
      table.insert(transData, {
        uuid = modDesc.uuid,
        itemData = value,
        manageType = SceneEditorResourceDef.manage.cancelUpload
      })
      table.insert(showTransData, value)
    end
  end
  
  local function cancel_upload_callback()
    for index, value in ipairs(transData) do
      local message = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(value.uuid)
      if message and message.id then
        GetInst("ResourceService"):CancelUploadPluginPackageTask(message.id, value.uuid, function(error, id)
          if error == 0 then
            GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_pluginpkg_status_update, value)
          else
            ShowGameTips(GetS(773), 3)
          end
        end)
      else
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_pluginpkg_status_update, value)
      end
    end
    self:BackClick()
  end
  
  if 0 < #transData then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.cancelUpload,
      data = showTransData,
      callBack = function()
        cancel_upload_callback()
      end
    })
  end
end

function SceneEditorResourceItemManage:SyncPluginPkgData()
  local syncList = {}
  local syncShowList = {}
  local uploadList = {}
  local uploadShowList = {}
  local curlibary = GetInst("ResourceLibDataManager"):GetLibrary()
  for index, value in pairs(self._manageData) do
    if value then
      local desc = ModMgr:getMapModDescByUUID(value.resourceKey)
      if desc then
        local data = {
          uuid = desc.uuid,
          rootDir = desc.rootDir
        }
        table.insert(syncList, data)
        table.insert(syncShowList, value)
        if value.resourceStatus == PluginPackageFlag.UPLOADED or value.resourceStatus == PluginPackageFlag.PUBLISHED then
          table.insert(uploadList, value)
          table.insert(uploadShowList, value)
        end
      end
    end
  end
  
  local function syncCallBack(needUpload)
    GetInst("ResourceCenterDataManager"):SyncPluginPkg(curlibary, syncList, needUpload and uploadList or {})
    self:BackClick()
  end
  
  local function upload_callback()
    if 0 < #uploadShowList then
      self:ShowResSync({
        manageType = SceneEditorResourceDef.manage.syncUploadAttention,
        data = uploadShowList,
        callBack = function()
          syncCallBack(false)
        end,
        callBack2 = function()
          syncCallBack(true)
        end
      })
    else
      syncCallBack(false)
    end
  end
  
  if 0 < #syncShowList then
    self:ShowResSync({
      manageType = SceneEditorResourceDef.manage.sync,
      data = syncShowList,
      resType = PLUGIN_PACKAGE_TYPE,
      callBack = upload_callback
    })
  end
end

function SceneEditorResourceItemManage:ImportPluginPkgData()
  local importList = {}
  local showImportList = {}
  local coverList = {}
  local showCoverList = {}
  for _, value in pairs(self._manageData) do
    if value then
      local desc = ModMgr:getModDescByUUID(value.resourceKey)
      if desc then
        local data = {
          uuid = desc.uuid,
          rootDir = desc.rootDir
        }
        if ModMgr:getMapModDescByUUID(value.resourceKey) then
          table.insert(coverList, data)
          table.insert(showCoverList, value)
        else
          table.insert(importList, data)
          table.insert(showImportList, value)
        end
      end
    end
  end
  
  local function importPkg(datas)
    local success = false
    local curwid = WorldMgr:getWorldId()
    for k, v in pairs(datas) do
      if curwid and ModMgr:copyModFromLibraryToWorld(v.uuid, curwid) == true then
        success = true
        GetInst("Triggers2BlocksMgr"):ConvertImportRes(curwid, v.uuid)
      end
    end
    return success
  end
  
  local succ1 = false
  local succ2 = false
  
  local function endFunc()
    if succ1 or succ2 then
      self:BackClick()
      MessageBox(MessageBoxType.pluginForce, GetS(33153), function(btn)
        if ClientCurGame:isInGame() then
          EnterMainMenuInfo.ReLoadGame = {}
          EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
          HideUI2GoMainMenu()
          GetClientGameManagerPtr():gotoGame("MainMenuStage")
        end
      end)
    end
  end
  
  local function coverFunc()
    if 0 < #coverList then
      self:ShowResSync({
        manageType = SceneEditorResourceDef.manage.importCoverAttention,
        data = showCoverList,
        resType = PLUGIN_PACKAGE_TYPE,
        callBack = function()
          succ2 = importPkg(coverList)
          endFunc()
        end,
        callBack2 = function()
          endFunc()
        end,
        closeCallBack = function()
          endFunc()
        end
      })
    else
      endFunc()
    end
  end
  
  if 0 < #importList then
    self:ShowResSync({
      manageType = SceneEditorResourceDef.manage.import,
      data = showImportList,
      resType = PLUGIN_PACKAGE_TYPE,
      callBack = function()
        succ1 = importPkg(importList)
        coverFunc()
      end
    })
  else
    coverFunc()
  end
end

function SceneEditorResourceItemManage:ImportPlugin2Map()
  local uuid = ModMgr:getUserDefaultModUUID()
  local modData = ModMgr:findModFromLibrary(uuid)
  local modDesc = ModMgr:getModDescByUUID(uuid)
  if modData and modDesc then
  else
    return
  end
  local snycdata = {}
  local showList = {}
  for index, value in pairs(self._manageData) do
    local cfg = CheckConfig[value.firstClassify]
    if value.firstClassify and cfg then
      local ok, def = pcall(cfg.checkfunc, modData, value.resourceID)
      if def then
        table.insert(snycdata, {
          firstClassify = value.firstClassify,
          secondClassify = value.secondClassify,
          page = value.page,
          key = cfg.key,
          type = cfg.type,
          ID = def.ID,
          EnglishName = def.EnglishName,
          copyid = def.CopyID
        })
        table.insert(showList, value)
      end
    end
  end
  
  local function import_callback()
    self:BackClick()
    GetInst("ResourceCenterDataManager"):SyncPlugin2Map(snycdata)
    ShowGameTips(GetS(33227))
  end
  
  if 0 < #showList then
    self:ShowResSync({
      manageType = SceneEditorResourceDef.manage.import,
      data = showList,
      callBack = import_callback
    })
  end
end

function SceneEditorResourceItemManage:RemovePluginPkgData()
  local showList = {}
  local snycdata = {}
  local curlibary = GetInst("ResourceLibDataManager"):GetLibrary()
  for _, value in pairs(self._manageData) do
    local desc
    local uuid = value.resourceKey
    if curlibary == 1 then
      desc = ModMgr:getMapModDescByUUID(uuid)
    else
      desc = ModMgr:getModDescByUUID(uuid)
    end
    if desc and (curlibary == 1 or value.resourceStatus ~= PluginPackageFlag.OFFICIAL) then
      local data = {
        firstClassify = value.firstClassify,
        secondClassify = value.secondClassify,
        page = value.page,
        uuid = desc.uuid,
        rootDir = desc.rootDir
      }
      table.insert(snycdata, data)
      table.insert(showList, value)
    end
  end
  
  local function cancel_upload_callback()
    local curlibary = GetInst("ResourceLibDataManager"):GetLibrary()
    GetInst("ResourceCenterDataManager"):DeletePlginPkg(curlibary, snycdata)
    if curlibary == 2 then
      self:BackClick()
      local param = {
        page = GetInst("SceneEditorResourceUIHelp"):GetPage(),
        libraryId = GetInst("ResourceLibDataManager"):GetLibrary(),
        firstClassify = SceneEditorResourceDef.firstClassType.modPackage
      }
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, param)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_list)
    end
  end
  
  if 0 < #showList then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.delete,
      data = showList,
      callBack = cancel_upload_callback
    })
  end
end

function SceneEditorResourceItemManage:ReductionOfficePkgData()
  local showList = {}
  local snycdata = {}
  for _, value in pairs(self._manageData) do
    local uuid = value.resourceKey
    local desc = ModMgr:getModDescByUUID(uuid)
    if desc and value.resourceStatus == PluginPackageFlag.OFFICIAL then
      local data = {
        firstClassify = value.firstClassify,
        secondClassify = value.secondClassify,
        page = value.page,
        uuid = desc.uuid,
        rootDir = desc.rootDir
      }
      table.insert(snycdata, data)
      table.insert(showList, value)
    end
  end
  MessageBox(31, GetS(33150) .. "\n" .. GetS(33151), function(btn)
    if btn == "left" then
    end
    if btn == "right" then
      for _, value in ipairs(snycdata) do
        if value and value.uuid and value.rootDir then
          ModMgr:requestDeleteModByPath(value.rootDir)
          ModMgr:restoreOfficalMod(value.uuid)
        end
      end
      ModMgr:updateModList(true)
      self:BackClick()
      local param = {
        page = GetInst("SceneEditorResourceUIHelp"):GetPage(),
        libraryId = GetInst("ResourceLibDataManager"):GetLibrary(),
        firstClassify = SceneEditorResourceDef.firstClassType.modPackage
      }
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, param)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_list)
    end
  end)
end

function SceneEditorResourceItemManage:RemovePluginData(isReduction)
  local curlibary = GetInst("ResourceLibDataManager"):GetLibrary()
  local modData, modDesc
  if curlibary == 2 then
    local uuid = ModMgr:getUserDefaultModUUID()
    modData = ModMgr:findModFromLibrary(uuid)
    modDesc = ModMgr:getModDescByUUID(uuid)
  else
    local uuid = ModMgr:getMapDefaultModUUID()
    modData = ModMgr:getMapModByUUID(uuid)
    modDesc = ModMgr:getMapModDescByUUID(uuid)
  end
  if modData and modDesc then
    if curlibary == 1 then
      ModEditorMgr:requestEditMod(modDesc, modData)
    end
  else
    return
  end
  local showList = {}
  local delcdata = {}
  local transData = {}
  local showTransData = {}
  for index, value in pairs(self._manageData) do
    if value and value.firstClassify and CheckConfig[value.firstClassify] then
      local id = value.resourceID
      if curlibary == 1 and CheckConfig[value.firstClassify].key == "actor" then
        id = value.InvolvedID
      end
      local ok, def = pcall(CheckConfig[value.firstClassify].checkfunc, modData, id)
      if def then
        table.insert(delcdata, {
          firstClassify = value.firstClassify,
          secondClassify = value.secondClassify,
          page = value.page,
          key = CheckConfig[value.firstClassify].key,
          type = CheckConfig[value.firstClassify].type,
          ID = def.ID,
          ResID = value.resourceID,
          EnglishName = def.EnglishName,
          copyid = def.CopyID
        })
        table.insert(showList, value)
      end
      if value.isModel then
        local fromIndex = value.fromIndex
        local fileName = value.fileName
        local formatData = {}
        formatData.menuType = MAP_MODEL_CLASS
        formatData.folderIndex = fromIndex
        formatData.fileName = fileName
        formatData.resType = SceneEditorResourceDef:FirstClassToResType(11)
        table.insert(transData, formatData)
        table.insert(showList, value)
        table.insert(showTransData, value)
      end
    end
  end
  
  local function delete_callback()
    self:BackClick()
    if 0 < #transData then
      for _, v in ipairs(transData) do
        ResourceCenter:removeResource(v.menuType, v.folderIndex, v.fileName, v.resType)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.delete_resource_data, showTransData)
    end
    if 0 < #delcdata then
      GetInst("ResourceCenterDataManager"):DeleteSlotPlgin(delcdata, curlibary)
      if isReduction then
        ShowGameTips(GetS(4018))
      else
        ShowGameTips(GetS(3992))
      end
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_list, showList)
  end
  
  if 0 < #delcdata or 0 < #transData then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.delete,
      data = showList,
      callBack = delete_callback
    })
  elseif next(self._manageData) then
    ShowGameTips(GetS(300054), 3)
  end
end

function SceneEditorResourceItemManage:CancelUploadSelectData()
  local transData = {}
  local invalidData = {}
  local showTransData = {}
  local showInvaliData = {}
  local resType = SceneEditorResourceDef:FirstClassToResType(GetInst("SceneEditorResourceUIHelp"):GetFirstClassify())
  local fromType = SceneEditorResourceDef:NewLibToOldLib(GetInst("ResourceLibDataManager"):GetLibrary())
  local ResourceCenterCtrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
  for _, value in pairs(self._manageData or {}) do
    local fromIndex = value.secondClassify
    local fileName = value.fileName
    local fileIndx = value.resourceKey
    local status = value.resourceStatus
    local resid = value.resId
    local formatData = {}
    formatData.menuType = fromType
    formatData.folderIndex = fromIndex
    formatData.fileIndex = fileIndx
    formatData.fileName = fileName
    formatData.resType = resType
    formatData.resStatus = status
    formatData.resId = resid
    formatData.itemData = value
    formatData.manageType = SceneEditorResourceDef.manage.cancelUpload
    if ANIMATION_TYPE == resType then
      if ResourceCenterCtrl:canCancelUploadAnimation(fileName, fromType) then
        table.insert(transData, formatData)
        table.insert(showTransData, value)
      end
    elseif UPLOADED_STATUS == status and fileName ~= "" and ResourceCenter:checkUploadedResLocalStatus(fromType, fileName, resType) then
      table.insert(transData, formatData)
      table.insert(showTransData, value)
    elseif PUBLISHED_STATUS == status and fileName ~= "" and ResourceCenter:checkUploadedResLocalStatus(fromType, fileName, resType) then
      table.insert(invalidData, formatData)
      table.insert(showInvaliData, value)
    end
  end
  
  local function invalid_callback()
    if 0 < #invalidData then
      self:ShowResManage({
        manageType = SceneEditorResourceDef.manage.cancelUploadAttention,
        data = showInvaliData,
        callBack = function()
          self:BackClick()
        end
      })
    elseif 0 < #transData then
      self:BackClick()
    end
  end
  
  local function cancel_upload_callback()
    if ANIMATION_TYPE == resType then
      ResourceCenterCtrl:CancelUploadAnimations(transData)
      self:BackClick()
      return
    end
    ResourceCenterCtrl:ConfirmCancelUploadResources(transData)
  end
  
  if 0 < #transData then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.cancelUpload,
      data = showTransData,
      callBack = function()
        threadpool:work(function()
          cancel_upload_callback()
          invalid_callback()
        end)
      end
    })
  else
    invalid_callback()
  end
end

function SceneEditorResourceItemManage:ForbiddenPluginPkg()
  if table.num_pairs(self._manageData) <= 0 then
    return
  end
  local hasBan = false
  for _, value in pairs(self._manageData) do
    if value and value.resourceKey and not value.isBan then
      local modData = ModMgr:getMapModByUUID(value.resourceKey)
      modData:resetEnableFlag(false)
      value.isBan = true
      hasBan = true
    end
  end
  if hasBan then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.list_recode_history)
    self:BackClick()
    ResourceCenterPluginPkgEnterGame(33188, true, self.selectMap)
  end
end

function SceneEditorResourceItemManage:AcitvePluginPkg()
  local datas = {}
  local haveBan = false
  for index, value in pairs(self._manageData) do
    if value.Status ~= PluginPackageFlag.BAN then
      if value.isBan then
        table.insert(datas, value)
      end
    else
      haveBan = true
    end
  end
  if haveBan then
    ShowGameTips(GetS(33214), 3)
  end
  if #datas <= 0 then
    return
  end
  for _, value in ipairs(datas) do
    if value and value.resourceKey then
      local modData = ModMgr:getMapModByUUID(value.resourceKey)
      modData:resetEnableFlag(true)
      value.isBan = false
    end
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.list_recode_history)
  self:BackClick()
  ResourceCenterPluginPkgEnterGame(33187, true, self.selectMap)
end

function SceneEditorResourceItemManage:CopyUIProject()
  local datas = {}
  for index, value in pairs(self._manageData) do
    table.insert(datas, {
      uuid = value.resourceID
    })
  end
  if #datas <= 0 then
    return
  end
  local flag = false
  local lib = GetInst("ResourceLibDataManager"):GetLibrary()
  local libType = lib == 2 and UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL or UIEditorDef.UIEDITOR_LIB_TYPE.MAP
  for index, value in ipairs(datas) do
    if value and value.uuid and GetInst("UIEditorModelManager"):copyProject(libType, value.uuid) then
      flag = true
    end
  end
  if flag then
    ShowGameTips(GetS(13061))
    GetInst("UIEditorModelManager"):initMapLibrary()
  end
  self:BackClick()
  GetInst("ResourceLibDataManager"):LoadUIProject(1)
  standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Copy", "click", {
    cid = self.selectOwid
  })
end

function SceneEditorResourceItemManage:SyncUIProject()
  local dataList = {}
  for _, value in pairs(self._manageData) do
    table.insert(dataList, value)
  end
  
  local function syncUI()
    for _, value in ipairs(dataList) do
      if value and value.resourceID then
        GetInst("UIEditorModelManager"):copyMapToTotal(value.resourceID)
      end
    end
    ShowGameTips(GetS(300025))
    self:BackClick()
    GetInst("UIEditorModelManager"):initTotalLibrary()
    GetInst("ResourceLibDataManager"):LoadUIProject(2)
  end
  
  if #dataList then
    self:ShowResSync({
      manageType = SceneEditorResourceDef.manage.sync,
      data = dataList,
      callBack = function()
        syncUI()
      end
    })
  end
end

function SceneEditorResourceItemManage:ImportUIProject()
  local transData = {}
  local importedList = {}
  for _, value in pairs(self._manageData) do
    if GetInst("UIEditorModelManager"):findModelFromMapByTotalUUid(value.resourceID) then
      table.insert(importedList, value)
    else
      table.insert(transData, value)
    end
  end
  
  local function import_call_back(dataList)
    local flg = false
    for _, value in ipairs(dataList) do
      if value and value.resourceID then
        flg = GetInst("UIEditorModelManager"):copyTotalToMap(value.resourceID)
      end
    end
    if flg then
      ShowGameTips(GetS(100983), 3)
      GetInst("UIEditorModelManager"):initMapLibrary()
      GetInst("ResourceLibDataManager"):LoadUIProject()
      for _, value in ipairs(dataList) do
        if value and value.resourceID then
          GetInst("Triggers2BlocksMgr"):ConvertImportRes(CurWorld:getOWID(), value.resourceID)
        end
      end
    end
  end
  
  local function tips_imported()
    if 0 < #importedList then
      self:ShowResSync({
        manageType = SceneEditorResourceDef.manage.importCoverAttention,
        data = importedList,
        callBack = function()
          import_call_back(importedList)
          GetInst("SceneEditorResourceUIHelp"):StopManage()
        end
      })
    elseif 0 < #transData then
      GetInst("SceneEditorResourceUIHelp"):StopManage()
    end
  end
  
  if 0 < #transData then
    self:ShowResSync({
      manageType = SceneEditorResourceDef.manage.import,
      data = transData,
      callBack = function()
        import_call_back(transData)
        tips_imported()
      end
    })
  else
    tips_imported()
  end
end

function SceneEditorResourceItemManage:RenameUIProject()
  if table.num_pairs(self._manageData) == 1 then
    GetInst("MINIUIMessageBox"):ShowRenameBox(self, function(self, text)
      if text and text ~= "" then
        local data = self._manageData[next(self._manageData)]
        if data and data.resourceID then
          local lib = GetInst("ResourceLibDataManager"):GetLibrary()
          GetInst("UIEditorModelManager"):changeUIName(data.resourceID, text, lib == 2)
          data.resourceName = text
          self:BackClick()
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.refish_single_itemview, data)
        end
      end
    end)
  else
    print("RenameUIProject has select num:", table.num_pairs(self._manageData))
  end
end

function SceneEditorResourceItemManage:DeleteUIProject()
  MessageBox(28, GetS(101009), function(btn)
    if btn == "left" then
      local showList = {}
      local lib = GetInst("ResourceLibDataManager"):GetLibrary()
      for _, value in pairs(self._manageData or {}) do
        if value and value.resourceID then
          if lib == 2 then
            GetInst("UIEditorModelManager"):delTotalModel(value.resourceID)
          else
            GetInst("UIEditorModelManager"):delMapModel(value.resourceID)
          end
          table.insert(showList, value)
        end
      end
      ShowGameTips(GetS(3992))
      self:BackClick()
      GetInst("ResourceLibDataManager"):LoadUIProject()
    elseif btn == "right" then
    end
  end)
end

function SceneEditorResourceItemManage:DeleteCustomPic()
  local function delete_callback()
    local idlist = {}
    
    local deletedlist = {}
    for key, value in pairs(self._manageData) do
      table.insert(idlist, {
        id = value.resId,
        folderIndex = value.secondClassify,
        isMapRes = value.isMapResData
      })
      table.insert(deletedlist, value)
    end
    local successNum = 0
    local delOneByOne
    
    function delOneByOne(list, idx, cb)
      local curlibary = GetInst("ResourceLibDataManager"):GetLibrary() - 1
      if idx > #list then
        if cb then
          cb(successNum)
        end
        return
      end
      local item = list[idx]
      local id = item.id
      if curlibary == PUBLIC_LIB then
        GetInst("ResourceService"):DelCustomPic(id, function(ret)
          if ret == 0 then
            GetInst("ResourceService"):DelUploadedCustomPic(id, item.folderIndex, curlibary)
            local filePath = GetInst("ResourceDataManager"):picDownloadPath(string.gsub(id, "_", ""))
            if gFunc_isStdioFileExist(filePath) then
              gFunc_deleteStdioFile(filePath)
            end
            successNum = successNum + 1
          end
          delOneByOne(list, idx + 1, cb)
        end)
      else
        if item.isMapRes then
          UGCGetInst("UGCMapResourceMgr"):DeleteResource(id)
        else
          GetInst("ResourceService"):DelUploadedCustomPic(id, item.folderIndex, curlibary)
        end
        successNum = successNum + 1
        delOneByOne(list, idx + 1, cb)
      end
    end
    
    delOneByOne(idlist, 1, function(num)
      GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):OnDeletePicEnd()
      if 0 < num then
        ShowGameTips(GetS(3992))
        self:BackClick()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.delete_resource_data, deletedlist)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_list)
      end
    end)
  end
  
  local showList = {}
  for key, value in pairs(self._manageData) do
    table.insert(showList, value)
  end
  if 0 < #showList then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.delete,
      data = showList,
      callBack = function()
        delete_callback()
      end
    })
  end
end

function SceneEditorResourceItemManage:DeleteMusic()
  local ResourceDataManager = GetInst("ResourceDataManager")
  local showList = {}
  local midiList = {}
  local audioList = {}
  local midifileNameList = {}
  local audiofileNameList = {}
  local mapResList = {}
  local itemv
  for key, value in pairs(self._manageData) do
    local uuid = value.resId
    local isMidi = value.secondClassify == 102
    if value.isMapResData then
      table.insert(mapResList, value.resourceID)
    elseif isMidi then
      uuid = value.resourceID
      table.insert(midiList, uuid)
      itemv = ResourceDataManager:GetMidiItemById(uuid)
      table.insert(midifileNameList, ResourceDataManager:GetAudioFileName(itemv, true))
    else
      if uuid == "0" or uuid == "" then
        uuid = value.resourceID
      end
      table.insert(audioList, uuid)
      itemv = ResourceDataManager:GetCustomAudioItemById(uuid)
      table.insert(audiofileNameList, ResourceDataManager:GetAudioFileName(itemv, false))
    end
    table.insert(showList, value)
  end
  
  local function delete_callback()
    if 0 < #mapResList then
      UGCGetInst("UGCMapResourceMgr"):DeleteResource(mapResList)
    end
    if 0 < #midiList then
      GetInst("ResourceDataManager"):DeleteMidiList(midiList, function(successNum)
        if successNum and 0 < successNum then
          local fpath
          for k, v in ipairs(midifileNameList) do
            fpath = GetInst("ResourceDataManager"):GetMidiPathById(v)
            if fpath and GetInst("ResourceDataManager"):IsAudioFileExist(fpath) then
              gFunc_deleteStdioFile(fpath)
            end
          end
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.update_audio_resource, {audioType = 2})
        end
      end)
    end
    if 0 < #audioList then
      GetInst("ResourceDataManager"):DeleteCustomAudioList(audioList, function(successNum)
        if successNum and 0 < successNum then
          local fpath
          for k, v in ipairs(audiofileNameList) do
            fpath = GetInst("ResourceDataManager"):GetCustomAudioPathById(v)
            if fpath and GetInst("ResourceDataManager"):IsAudioFileExist(fpath) then
              gFunc_deleteStdioFile(fpath)
            end
          end
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.update_audio_resource, {audioType = 1})
        end
      end)
    end
    ShowGameTips(GetS(3992))
    self:BackClick()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.delete_resource_data, showList)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_list)
  end
  
  if 0 < #showList then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.delete,
      data = showList,
      callBack = delete_callback
    })
  end
end

function SceneEditorResourceItemManage:SyncBluePrint()
  local dataList = {}
  for _, value in pairs(self._manageData) do
    table.insert(dataList, value)
  end
  if GetInst("UgcBluePrintDataManager"):GetResFromResById() + #dataList > GetInst("UgcBluePrintDataManager"):BluePrintMaxCount() then
    ShowGameTips(GetS(15049))
    return
  end
  
  local function syncUI()
    local isCopy = false
    for _, value in ipairs(dataList) do
      if value and value.resourceID then
        local info, idx = GetInst("UgcBluePrintDataManager"):GetInfoFromMapById(value.resourceID)
        if info and UGCBluePrintMgrIns:CopyBluePrint(CustomBluePrint, idx - 1, ResBluePrint) and GetInst("UgcBluePrintListDesc"):CopyBluePrint(CustomBluePrint, idx, ResBluePrint) then
          isCopy = true
        end
      end
    end
    if isCopy then
      GetInst("UgcBluePrintListDesc"):Save(ResBluePrint)
    end
    ShowGameTips(GetS(300025))
    self:BackClick()
    UGCBluePrintMgrIns:SortBluePrints(ResBluePrint)
    GetInst("ResourceLibDataManager"):LoadBluePrint(2)
  end
  
  if #dataList then
    self:ShowResSync({
      manageType = SceneEditorResourceDef.manage.sync,
      data = dataList,
      callBack = function()
        syncUI()
      end
    })
  end
end

function SceneEditorResourceItemManage:ImportBluePrint()
  local transData = {}
  local importedList = {}
  for _, value in pairs(self._manageData) do
    if GetInst("UgcBluePrintDataManager"):GetInfoFromMapById(value.resourceID) then
      table.insert(importedList, value)
    else
      table.insert(transData, value)
    end
  end
  if GetInst("UgcBluePrintDataManager"):GetMapBluePrintCount() + #transData > GetInst("UgcBluePrintDataManager"):BluePrintMaxCount() then
    ShowGameTips(GetS(15049))
    return
  end
  
  local function import_call_back(dataList)
    local flg = false
    for _, value in ipairs(dataList) do
      if value and value.resourceID then
        local _, idx = GetInst("UgcBluePrintDataManager"):GetInfoFromResById(value.resourceID)
        if idx then
          flg = true
          if UGCBluePrintMgrIns:CopyBluePrint(ResBluePrint, idx - 1, CustomBluePrint) and GetInst("UgcBluePrintListDesc"):CopyBluePrint(ResBluePrint, idx, CustomBluePrint) then
            isCopy = true
          end
        end
      end
    end
    if isCopy then
      GetInst("UgcBluePrintListDesc"):Save(CustomBluePrint)
    end
    if flg then
      ShowGameTips(GetS(100983), 3)
      UGCBluePrintMgrIns:SortBluePrints(CustomBluePrint)
      GetInst("ResourceLibDataManager"):LoadBluePrint(1)
    end
  end
  
  local function tips_imported()
    if 0 < #importedList then
      self:ShowResSync({
        manageType = SceneEditorResourceDef.manage.importCoverAttention,
        data = importedList,
        callBack = function()
          import_call_back(importedList)
          GetInst("SceneEditorResourceUIHelp"):StopManage()
        end
      })
    elseif 0 < #transData then
      GetInst("SceneEditorResourceUIHelp"):StopManage()
    end
  end
  
  if 0 < #transData then
    self:ShowResSync({
      manageType = SceneEditorResourceDef.manage.import,
      data = transData,
      callBack = function()
        import_call_back(transData)
        tips_imported()
      end
    })
  else
    tips_imported()
  end
end

function SceneEditorResourceItemManage:DeleteBluePrint()
  local function delete_callback()
    local idlist = {}
    
    local deletedlist = {}
    for key, value in pairs(self._manageData) do
      table.insert(idlist, {
        id = value.resourceID,
        folderIndex = value.secondClassify
      })
      table.insert(deletedlist, value)
    end
    local successNum = 0
    local delOneByOne
    local curlibary = GetInst("ResourceLibDataManager"):GetLibrary() - 1
    
    function delOneByOne(list, idx, cb)
      if idx > #list then
        if cb then
          cb(successNum)
        end
        return
      end
      local item = list[idx]
      if curlibary == PUBLIC_LIB then
        local _, idx = GetInst("UgcBluePrintDataManager"):GetInfoFromResById(item.resourceID)
        if idx and UGCBluePrintMgrIns:DeleteBluePrint(ResBluePrint, idx - 1) then
          successNum = successNum + 1
          if GetInst("UgcBluePrintListDesc"):DeleteBluePrint(ResBluePrint, idx) then
            GetInst("UgcBluePrintListDesc"):Save(ResBluePrint)
          end
        end
      else
        local _, idx = GetInst("UgcBluePrintDataManager"):GetInfoFromMapById(item.resourceID)
        if idx and UGCBluePrintMgrIns:DeleteBluePrint(CustomBluePrint, idx - 1) then
          successNum = successNum + 1
          if GetInst("UgcBluePrintListDesc"):DeleteBluePrint(CustomBluePrint, idx) then
            GetInst("UgcBluePrintListDesc"):Save(CustomBluePrint)
          end
        end
      end
      delOneByOne(list, idx + 1, cb)
    end
    
    delOneByOne(deletedlist, 1, function(num)
      if 0 < num then
        ShowGameTips(GetS(3992))
        self:BackClick()
        if curlibary == PUBLIC_LIB then
          UGCBluePrintMgrIns:SortBluePrints(ResBluePrint)
          GetInst("ResourceLibDataManager"):LoadBluePrint(2)
        else
          UGCBluePrintMgrIns:SortBluePrints(CustomBluePrint)
          GetInst("ResourceLibDataManager"):LoadBluePrint(1)
        end
      end
    end)
  end
  
  local showList = {}
  for key, value in pairs(self._manageData) do
    table.insert(showList, value)
  end
  if 0 < #showList then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.delete,
      data = showList,
      callBack = function()
        delete_callback()
      end
    })
  end
end

function SceneEditorResourceItemManage:UploadBluePrint()
  local transData = {}
  local showTransData = {}
  local blueprintService = GetInst("UgcBluePrintService")
  for index, value in pairs(self._manageData) do
    local formatData = {}
    formatData.itemData = value
    formatData.manageType = SceneEditorResourceDef.manage.upload
    local localId = value.resourceID
    if not blueprintService:IsInUploading(localId) and not blueprintService:GetUploadInfoById(localId) then
      table.insert(showTransData, value)
      table.insert(transData, formatData)
    end
  end
  
  local function upload_callback()
    for i, value in ipairs(showTransData) do
      blueprintService:ReqPreUpload(value.resourceID, transData[i])
    end
    self:BackClick()
  end
  
  if 0 < #transData then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.upload,
      data = showTransData,
      callBack = function()
        upload_callback()
      end
    })
  end
end

function SceneEditorResourceItemManage:CancelUploadBluePrint()
  local transData = {}
  local showTransData = {}
  local blueprintService = GetInst("UgcBluePrintService")
  for index, value in pairs(self._manageData) do
    local formatData = {}
    formatData.itemData = value
    formatData.manageType = SceneEditorResourceDef.manage.cancelUpload
    if blueprintService:GetUploadInfoById(value.resourceID) then
      table.insert(showTransData, value)
      table.insert(transData, formatData)
    end
  end
  
  local function upload_callback()
    for i, value in ipairs(showTransData) do
      blueprintService:CancelUploadRemoteBluePrint(value.resourceID, transData[i])
    end
    self:BackClick()
  end
  
  if 0 < #transData then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.cancelUpload,
      data = showTransData,
      callBack = function()
        upload_callback()
      end
    })
  end
end

function SceneEditorResourceItemManage:RenameBluePrint()
  if table.num_pairs(self._manageData) == 1 then
    GetInst("MINIUIMessageBox"):ShowRenameBox(self, function(self, text)
      if text and text ~= "" then
        local data = self._manageData[next(self._manageData)]
        if data and data.resourceID then
          local lib = GetInst("ResourceLibDataManager"):GetLibrary()
          local info, index = GetInst("UgcBluePrintDataManager"):GetBluePrintById(lib, data.resourceID)
          if info then
            local blueType = lib == 1 and CustomBluePrint or ResBluePrint
            if UGCBluePrintMgrIns:RenameBluePrint(blueType, index - 1, text) then
              data.resourceName = text
              if GetInst("UgcBluePrintListDesc"):RenameBluePrint(blueType, index, text) then
                GetInst("UgcBluePrintListDesc"):Save(blueType)
              end
            end
          end
          self:BackClick()
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.refish_single_itemview, data)
        end
      end
    end)
  else
    print("RenameUIProject has select num:", table.num_pairs(self._manageData))
  end
end

function SceneEditorResourceItemManage:AddToShutCut()
  local datas = {}
  for _, value in pairs(self._manageData) do
    table.insert(datas, value)
  end
  table.sort(datas, function(a, b)
    return a.manageIdx < b.manageIdx
  end)
  local items = {}
  for _, value in pairs(datas) do
    if type(value.resourceID) == "number" and value.resourceID ~= 0 then
      table.insert(items, value.resourceID)
    elseif value.firstClassify == 11 and value.fileName and value.resType and value.resId then
      local id = GetInst("ResourceCenterDataManager"):GetResourceItemId(value.fileName, value.resType, value.resId, value.secondClassify, false)
      if 0 < id then
        table.insert(items, id)
      end
    end
  end
  local num = #items
  if num == 0 then
    return
  end
  if 8 < num then
    ShowGameTips(GetS(300051))
    for i = 9, num do
      items[i] = nil
    end
  else
    ShowGameTips(GetS(300053))
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.add_items_to_short_cut, items)
  self:BackClick()
end

function SceneEditorResourceItemManage:CopyPrefab()
  local mgr = UGCGetInst("UGCMapResourceMgr")
  local mapresource = mgr:GetCurMap()
  if not mapresource then
    return false
  end
  local projectmgr = GetInst("SceneProjectMgr")
  if not projectmgr then
    return false
  end
  for index, value in pairs(self._manageData) do
    local logicId = value.resourceID
    local newProject = projectmgr:CopyProjectByUUID(logicId)
    local srcInfo = mapresource:GetResourceInfo(logicId)
    if srcInfo and newProject then
      local newLogicId = newProject.uuid
      local srcPicPath = srcInfo:GetThumbnailPath()
      local destPicPath = string.gsub(srcPicPath, logicId, newLogicId)
      if srcPicPath ~= destPicPath and gFunc_isStdioFileExist(srcPicPath) and gFunc_copyWritePathFileOrDir then
        gFunc_copyWritePathFileOrDir(srcPicPath, destPicPath)
      end
    end
  end
  if table.num_pairs(self._manageData) > 0 then
    ShowGameTips(GetS(13061))
  end
  self:BackClick()
  GetInst("ResourceLibDataManager"):SetReloadResourceDataState(true)
  standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Copy", "click", {
    cid = self.selectOwid
  })
end

function SceneEditorResourceItemManage:DeletePrefab()
  local function delete_callback()
    local Mgr = GetInst("SceneProjectMgr")
    
    local prefabLib = Mgr:GenMapPrefabDir(UGCGetInst("UGCMgr"):GetCurOwid())
    local needDeleteList = {}
    for index, value in pairs(self._manageData) do
      local flg = Mgr:DeleteProject(prefabLib, value.resourceID)
      if not flg then
        table.insert(needDeleteList, value.resourceID)
      end
    end
    if 0 < #needDeleteList then
      local resourceMgr = UGCGetInst("UGCMapResourceMgr")
      resourceMgr:DeleteResource(needDeleteList)
    end
    GetInst("ResourceLibDataManager"):SetReloadResourceDataState(true)
    GetInst("ResourceLibDataManager"):ReloadSidebarData()
    self:BackClick()
  end
  
  local data = {}
  for index, value in pairs(self._manageData) do
    table.insert(data, value)
  end
  if 0 < #data then
    self:ShowResManage({
      manageType = SceneEditorResourceDef.manage.delete,
      data = data,
      callBack = delete_callback
    })
  end
end

function SceneEditorResourceItemManage:ShowResManage(param)
  SceneEditorUIInterface:OpenUI("ResPoolManageRes", "miniui/miniworld/ugc_sceneeditor", "ResPoolManageResAutoGen", param)
end

function SceneEditorResourceItemManage:ShowResSync(param)
  SceneEditorUIInterface:OpenUI("ResPoolSyncRes", "miniui/miniworld/ugc_sceneeditor", "ResPoolSyncResAutoGen", param)
end

function SceneEditorResourceItemManage:SelectData(param)
  if not param.data.mainListIdx then
    return
  end
  local data = param.data
  if not data.beMultiSelect then
    data.manageIdx = nil
    self._manageData[data.mainListIdx] = nil
    self:StatisticsManageOption()
  else
    if self._manageData[data.mainListIdx] then
      assert("select again?")
    end
    self._selectCount = self._selectCount + 1
    data.manageIdx = self._selectCount
    self._manageData[data.mainListIdx] = data
    for _, option in ipairs(data.manage) do
      self._manage[option] = 1
    end
    self:AdjustmentManage()
    self:refreshUI()
  end
end

function SceneEditorResourceItemManage:StatisticsManageOption()
  self._manage = {}
  for key, value in pairs(self._manageData or {}) do
    for _, option in ipairs(value.manage) do
      self._manage[option] = 1
    end
  end
  self:AdjustmentManage()
  self:refreshUI()
end

function SceneEditorResourceItemManage:AdjustmentManage()
  if self._manage[SceneEditorResourceDef.manage.cancelUpload] then
    self._manage[SceneEditorResourceDef.manage.delete] = false
  end
  if self._manage[SceneEditorResourceDef.manage.unDelete] then
    self._manage[SceneEditorResourceDef.manage.delete] = false
  end
  if self._manage[SceneEditorResourceDef.manage.delete] then
    self._manage[SceneEditorResourceDef.manage.reduction] = false
  end
  local num = table.num_pairs(self._manageData)
  if 1 < num then
    self._manage[SceneEditorResourceDef.manage.rename] = false
  end
end

function SceneEditorResourceItemManage:EventTab()
  local switch = {
    [SceneEditorResourceDef.event.open_manager_model] = function(eventName, param)
      self.widgets.root:setVisible(true)
      GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_OPERATION", "-", "view")
      local classify = GetInst("SceneEditorResourceUIHelp"):GetFirstClassify()
      local lib = GetInst("ResourceLibDataManager"):GetLibrary()
      self.eventTab = {standby1 = classify, standby2 = lib}
      self:ResetManageOption()
      self:refreshUI()
    end,
    [SceneEditorResourceDef.event.close_manager_model] = function(eventName, param)
      self.widgets.root:setVisible(false)
      for _, value in pairs(self._manageData) do
        value.manageIdx = nil
        value.beMultiSelect = false
      end
      self:ResetManageOption()
      self:refreshUI()
    end,
    [SceneEditorResourceDef.event.manage_select_data] = function(eventName, param)
      self:SelectData(param)
    end,
    [SceneEditorResourceDef.event.refish_single_itemview] = function(eventName, data)
      if data and data.mainListIdx and self._manageData[data.mainListIdx] then
        self:StatisticsManageOption()
      end
    end
  }
  return switch
end

function SceneEditorResourceItemManage:IsTemplateMap()
  local owid
  if WorldMgr and WorldMgr.getFromWorldID then
    owid = WorldMgr:getFromWorldID()
  end
  if owid then
    local wdesc = AccountManager:findWorldDesc(owid)
    if wdesc and (wdesc.gwid > 0 or 0 < wdesc.pwid) and wdesc.TempType == 1 then
      return true
    end
  end
  return false
end
