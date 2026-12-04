local importViewCtrl = Class("importViewCtrl", ClassList.UIBaseCtrl)

function importViewCtrl:Create(param)
  return ClassList.importViewCtrl.new(param)
end

function importViewCtrl:Init(param)
  self.super:Init(param)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self.define = {}
  self.define.buttonMode = {
    New = 1,
    ImportFromOtherMap = 2,
    ImportExternal = 3
  }
end

function importViewCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function importViewCtrl:Refresh()
  self.super:Refresh()
  self:UpdateContentByFirstClassType()
  self:RegisterEvents()
end

function importViewCtrl:Reset()
  self.super:Reset()
end

function importViewCtrl:Remove()
  self.super:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function importViewCtrl:FGUIHandleEvent(eventName)
end

function importViewCtrl:UpdateContentByFirstClassType()
  local firstClassType = self.model.data.firstClassType
  local def = self.define.buttonMode
  local btnNum = 2
  local btnMode = {}
  if firstClassType == SceneEditorResourceDef.firstClassType.object then
    btnNum = 1
    btnMode = {
      def.ImportFromOtherMap
    }
  elseif firstClassType == SceneEditorResourceDef.firstClassType.model then
    btnNum = 1
    btnMode = {
      def.New
    }
    if GetClientInfo():isPC() and check_apiid_ver_conditions(ns_version.resource_import_model, false) then
      btnNum = 3
      btnMode = {
        def.New,
        def.ImportFromOtherMap,
        def.ImportExternal
      }
    end
  elseif firstClassType == SceneEditorResourceDef.firstClassType.pic then
    btnNum = 2
    btnMode = {
      def.ImportExternal,
      def.ImportFromOtherMap
    }
  elseif firstClassType == SceneEditorResourceDef.firstClassType.music then
    btnNum = 2
    btnMode = {
      def.ImportExternal,
      def.ImportFromOtherMap
    }
  end
  self.view:ShowThreeBtn(btnNum)
  self.view:RefreshButton(btnMode, def)
  self.btnMode = btnMode
  if self.model.data.fromPicSelector or self.model.data.fromVisualCodePicSelector then
    self.view.widgets.mask2:setVisible(true)
  end
end

function importViewCtrl:RegisterEvents()
  local widgets = self.view.widgets
  local callBacks = {
    [self.define.buttonMode.New] = self.NewResType,
    [self.define.buttonMode.ImportFromOtherMap] = self.ImportFromOtherMap,
    [self.define.buttonMode.ImportExternal] = self.ImportExternal
  }
  widgets.button1:addEventListener(UIEventType_Click, function(context)
    callBacks[self.btnMode[1]](self)
  end, 101)
  widgets.button2:addEventListener(UIEventType_Click, function(context)
    callBacks[self.btnMode[2]](self)
  end, 101)
  widgets.button3:addEventListener(UIEventType_Click, function(context)
    callBacks[self.btnMode[3]](self)
  end, 101)
  widgets.buttonClose:addEventListener(UIEventType_Click, function(context)
    self:OnButtonClose()
  end, 101)
end

function importViewCtrl:OnButtonClose()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_import_view)
  GetInst("MiniUIManager"):CloseUI("importViewAutoGen")
end

function importViewCtrl:NewResType()
  if self.model.data.firstClassType == SceneEditorResourceDef.firstClassType.model then
    self:OnButtonClose()
    self.msgHandler:dispatcher(SceneEditorUIDef.common.show_add_model)
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5004", "MODEL_PAGE", "CreateModel", "click")
end

function importViewCtrl:ImportFromOtherMap()
  self:OnButtonClose()
  local data = {
    resType = self.model.data.firstClassType,
    folderIndex = self.model.data.folderIndex
  }
  GetInst("UGCCommon"):OpenUI("importFromMap", "miniui/miniworld/ugc_sceneeditor", "importFromMapAutoGen", data)
  GetInst("UGCCommon"):UGCStandReportEvent("5004", "MODEL_PAGE", "ImportModel1", "click")
end

function importViewCtrl:ImportExternal()
  if self.model.data.firstClassType == SceneEditorResourceDef.firstClassType.pic then
    UGCGetInst("UGCMapResourceImport"):StartPickUpPicTask({
      folderIndex = self.model.data.folderIndex,
      fromPicSelector = self.model.data.fromPicSelector,
      fromVisualCodePicSelector = self.model.data.fromVisualCodePicSelector,
      callBack = function(statusCode, params)
        self:PickUpPicCallBack(statusCode, params)
      end
    })
  elseif self.model.data.firstClassType == SceneEditorResourceDef.firstClassType.model then
    local filePath = gFuncGetOpenFileName(2)
    if filePath ~= "" then
      local assetType = UgcAssetMgr:GetModelZipFileResType(filePath)
      if assetType == -1 then
        ShowGameTips(GetS(33228))
        return
      end
      self:OnButtonClose()
      local ret, resId, filename, dir, iszip = UGCGetInst("UGCMapResourceMgr"):ImportZipFileTo(filePath, assetType)
      if not ret then
        ShowGameTips(GetS(33228))
        return
      end
      GetInst("OpenRCImportModelViewMgr"):OpenUI({
        folderIndex = self.model.data.folderIndex,
        fromUGCLib = true,
        assetType = assetType,
        resId = resId,
        filename = filename,
        dir = dir,
        iszip = iszip,
        tempPath = dir .. "temp/" .. filename,
        md5 = gFunc_getBigFileMd5(dir .. "temp/" .. filename)
      })
    end
  elseif self.model.data.firstClassType == SceneEditorResourceDef.firstClassType.music then
    UGCGetInst("UGCMapResourceImport"):StartPickUpMusicTask({
      folderIndex = self.model.data.folderIndex,
      callBack = function(statusCode, params)
        self:PickUpMusicCallBack(statusCode, params)
      end
    })
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5004", "MODEL_PAGE", "ImportModel2", "click")
end

function importViewCtrl:PickUpPicCallBack(statusCode, task)
  MiniLog("PickUpPicCallBack", statusCode)
  if statusCode == UGCResourceDef.PickUpPicStatus.Succ then
    ShowGameTips(GetS(16172))
    GetInst("UgcMsgHandler"):GetUIEditor():dispatcher(UIEditorMsg.UIEDITOR_MSG.refresh_pic_selector)
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.AFTER_SELECTOR_UPLOAD_CUSTOMPIC)
    self:OnButtonClose()
  elseif UGCResourceDef.PickUpPicStatus.FileSizeError == statusCode or UGCResourceDef.PickUpPicStatus.FileWidthHeightError == statusCode or UGCResourceDef.PickUpPicStatus.FileLoadFail == statusCode then
    self.view.widgets.mask:setVisible(false)
    GetInst("UIManager"):Open("ResourceCenterUploadFailed", {})
  elseif UGCResourceDef.PickUpPicStatus.NeedName == statusCode then
    local fromPicSelector = false
    local fromVisualCodePicSelector = false
    if task then
      fromPicSelector = task.fromPicSelector
      fromVisualCodePicSelector = task.fromVisualCodePicSelector
    end
    GetInst("UIManager"):Open("ResourceCenterAddPic", {
      opType = "add",
      fromPicSelector = fromPicSelector,
      fromVisualCodePicSelector = fromVisualCodePicSelector,
      callback = function(name)
        UGCGetInst("UGCMapResourceImport"):PickPicTaskSetNameOk(name)
      end,
      name = UGCGetInst("UGCMapResourceMgr"):GetCurMap():GetDefaultName(self.model.data.firstClassType)
    })
    self:OnButtonClose()
  end
end

function importViewCtrl:PickUpMusicCallBack(statusCode, task)
  if statusCode == UGCResourceDef.PickUpMusicStatus.Complete then
    self:OnButtonClose()
  elseif statusCode == UGCResourceDef.PickUpMusicStatus.Succ then
    self:OnButtonClose()
  end
end

function importViewCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.show_import_view_mask_btn] = function(eventName, params)
      self.view.widgets.mask:setVisible(true)
    end,
    [SceneEditorUIDef.common.close_import_view_mask_btn] = function(eventName, params)
      self.view.widgets.mask:setVisible(false)
    end
  }
  return switch
end
