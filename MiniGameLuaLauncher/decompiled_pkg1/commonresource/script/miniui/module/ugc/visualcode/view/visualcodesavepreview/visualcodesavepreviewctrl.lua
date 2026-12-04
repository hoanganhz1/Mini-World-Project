local VisualCodeSavePreviewCtrl = ClassEx("VisualCodeSavePreviewCtrl")

function VisualCodeSavePreviewCtrl:Init(param)
  if param then
    self.isCreateNewGroup = param.isCreateNewGroup
  else
    self.isCreateNewGroup = false
  end
  self.define = {}
  self.define.NetState = {
    failed = 1,
    sucess = 2,
    doing = 3
  }
  self.InQueue = {}
  self.uploadQueue = {}
  self.currentUpload = false
  self.saveData = {}
  self.curTransData = {}
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function VisualCodeSavePreviewCtrl:Start()
  self.model:InitData()
  self.view:InitView()
  self:RegisetEvent()
end

function VisualCodeSavePreviewCtrl:RegisetEvent()
  self.eventKey = {}
  FuiRegEventAutoRecycle(self.view.widgets.closeBtn, UIEventType_Click, cc.handler(self, function(this)
    this:SelectTmpCancle()
    this._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SAVETEMP_PREIVIEW)
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.okBtn, UIEventType_Click, cc.handler(self, function(this)
    this:SelectTmpOK()
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.nameEditBtn, UIEventType_Click, cc.handler(self, function(_self, context)
    _self:OnNameEditBtnClicked(context)
  end))
  FuiRegEventAutoRecycle(self.view.widgets.nameEditBtn2, UIEventType_Click, cc.handler(self, function(_self, context)
    _self:OnNameEditBtnClicked(context)
  end))
end

local filePathRoot = "data/codeBlockTmp/"

function VisualCodeSavePreviewCtrl:DownLoadImg(cfg, icon, obj)
  local path = filePathRoot .. cfg.id .. "/"
  local fileName = gFunc_getmd5(cfg.imgUrl) .. ".png"
  local filePath = path .. fileName
  icon:setCustomData(cfg.id)
  if gFunc_isStdioFileExist(filePath) then
    icon:setURL(filePath)
  else
    self.imgDownTaskList = self.imgDownTaskList or {}
    if self.imgDownTaskList[filePath] then
      return
    end
    self.imgDownTaskList[filePath] = {icon = icon}
    GetInst("ResourceDataManager"):AddCommonDownloadQueue(path, fileName, cfg.imgUrl, false, {
      id = cfg.id
    }, function(val, item)
      if val == 0 and item then
        local fp = item.path .. item.fileName
        local task = self.imgDownTaskList[fp]
        self.imgDownTaskList[fp] = nil
        if task and not tolua.isnull(task.icon) and item.extra.id == task.icon:getCustomData() and item.extra.id ~= nil then
          icon:setURL(fp)
        end
      end
    end)
  end
end

function VisualCodeSavePreviewCtrl:DownLoadBlockData(cfg, callback)
  local path = filePathRoot .. cfg.id .. "/"
  local fileName = gFunc_getmd5(cfg.url)
  local filePath = path .. fileName
  if gFunc_isStdioFileExist(filePath) then
    callback(filePath, cfg)
  else
    local function unzipFn(val, item)
      if val == 0 then
        CSOWorld:unzipFile2StdioDir(item.path .. item.fileName, item.extra.path)
        
        gFunc_deleteStdioFile(item.path .. item.fileName)
        if gFunc_isStdioFileExist(item.path .. VisualCodeDef.INZIPFILE_TEMP_NAME) then
          gFunc_renameStdioPath(item.path .. VisualCodeDef.INZIPFILE_TEMP_NAME, item.extra.filePath)
          if item.extra.callback then
            item.extra.callback(item.extra.filePath, item.extra.cfg)
          end
        end
      end
      HideLoadLoopFrame2()
    end
    
    GetInst("ResourceDataManager"):AddCommonDownloadQueue(path, fileName .. ".zip", cfg.url, false, {
      path = filePathRoot .. cfg.id,
      callback = callback,
      filePath = filePath,
      cfg = cfg
    }, unzipFn)
    ShowLoadLoopFrame2(true, "blockTemplete", 6)
  end
end

function VisualCodeSavePreviewCtrl:ShowDetail(data)
  self:DownLoadBlockData(data, function(filePath, cfg)
    self.curTmpData = GetInst("VisualCodeDataManager"):ReadBlockTmpFile(filePath)
    if self.curTmpData then
      self.curTmpDataCfg = cfg
      self.view:ShowDetail()
      self.view:SetPreViewData(self.curTmpData, cfg)
    end
  end)
end

function VisualCodeSavePreviewCtrl:SelectTmpCancle()
  self.view:HideDetail()
end

function VisualCodeSavePreviewCtrl:SelectTmpOK()
  if not self.saveData then
    return
  end
  if self.currentUpload == true then
    return
  end
  local rootDir = GetInst("VisualCodeService"):GetCustomTemplateRootDir()
  if not gFunc_isStdioDirExist(rootDir) then
    gFunc_makeStdioDir(rootDir)
  end
  local newUUid = "temp" .. VCGenUUIDBase()
  local srcPath = rootDir .. newUUid .. "/"
  if not gFunc_isStdioDirExist(srcPath) then
    gFunc_makeStdioDir(srcPath)
  end
  local curVersion = GetClientInfo():GetClientVersion()
  self.curTransData = {
    uuid = newUUid,
    name = self.view:GetName() or "",
    clientVer = GetClientInfo():clientVersionToStr(curVersion),
    objType = GetInst("VisualCodeUIHelper").actorType,
    resType = 14,
    filePath = srcPath,
    floder = "default",
    savetime = getServerTime() or os.time(),
    authorUin = AccountManager:getUin(),
    state = 0
  }
  local size = self.view.widgets.blockList:getSize()
  UIEditorMgr:SnapShot2Node(tolua.cast(self.view.widgets.blockList, "fairygui::GObject"), srcPath .. "icon.png", size.width, size.height, 0, 0)
end

function VisualCodeSavePreviewCtrl:OnSnapshotFinished()
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SAVETEMP_PREIVIEW)
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
  self:UploadData()
end

function VisualCodeSavePreviewCtrl:OnShow(param)
  self.saveData = param.saveData
  self.view:ShowDetail()
  self.view:SetPreViewData(param.saveData)
end

function VisualCodeSavePreviewCtrl:OnHide()
  self.view:HideAll()
end

function VisualCodeSavePreviewCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.SHOW_SAVETEMP_PREIVIEW] = function(eventName, param)
      self:OnShow(param)
      self._msgHandler:dispatcher(VisualCodeDef.msg.HIDE_BEGIN_GUIDE)
    end,
    [VisualCodeDef.msg.CLOSE_SAVETEMP_PREIVIEW] = function()
      self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BEGIN_GUIDE)
      self:OnHide()
    end,
    [VisualCodeDef.msg.SAVE_SNAPSHOT_FINISHED] = function()
      self:OnSnapshotFinished()
    end
  }
  return switch
end

function VisualCodeSavePreviewCtrl:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self:UnRegisetEvent()
  self.imgDownTaskList = {}
end

function VisualCodeSavePreviewCtrl:UnRegisetEvent()
  if self.view.widgets.tmpList and self.eventKey.listRender then
    FuiUnRegCallBack(self.view.widgets.tmpList, self.eventKey.listRender)
    self.eventKey.listRender = nil
  end
end

function VisualCodeSavePreviewCtrl:OnNameEditBtnClicked(context)
  local param = {
    maxCharLen = 30,
    emptyTips = GetS(305102)
  }
  param.oldText = self.view.widgets.nameEditBtn:getText()
  
  function param.callBack(text)
    self.view:ChangeName(text)
    return true
  end
  
  GetInst("UGCCommon"):InputTextView(param)
end

function VisualCodeSavePreviewCtrl:UploadData()
  if not self.saveData then
    return
  end
  if not self.curTransData then
    return
  end
  local jsonStr = JSON:encode(self.saveData)
  local srcPath = self.curTransData.filePath
  if not gFunc_isStdioDirExist(srcPath) then
    gFunc_makeStdioDir(srcPath)
  end
  local datafile = srcPath .. "upload"
  GetInst("VCBlockMgr"):SaveFile(datafile, jsonStr)
  local transdata = self.curTransData
  if transdata.uuid and self.InQueue[transdata.uuid] ~= true then
    table.insert(self.uploadQueue, transdata)
    self.InQueue[transdata.uuid] = true
  end
  self:StartUpLoad()
end

function VisualCodeSavePreviewCtrl:StartUpLoad()
  if self.currentUpload == false then
    self:StartOneUploadTask()
  end
end

function VisualCodeSavePreviewCtrl:StartOneUploadTask()
  local data = self.uploadQueue[1]
  if data == nil then
    self.currentUpload = false
    return
  end
  self.currentUpload = true
  GetInst("VisualCodeService"):ReqPreUploadCdnUrlForTriggerTemplate(data.filePath, data, function(error, data, progress)
    self:UploadCompleteCallBack(error, data, progress)
  end)
end

function VisualCodeSavePreviewCtrl:UploadCompleteCallBack(error, transdata, progress)
  local state = 0
  local id = transdata.uuid
  if error == 0 then
    state = self.define.NetState.sucess
    self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_SAVETEMP_TIP)
  elseif error == PluginPackageErrorCode.UPLOADING_PROGRESS then
    state = self.define.NetState.doing
  else
    state = self.define.NetState.failed
    ShowGameTips(GetS(16123), 3)
  end
  if state ~= self.define.NetState.doing then
    table.remove(self.uploadQueue, 1)
    self.InQueue[id] = false
    self:StartOneUploadTask()
  end
end

function UISnapshotFinished()
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SAVE_SNAPSHOT_FINISHED)
end
