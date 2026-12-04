local VisualCodeTempleteCtrl = ClassEx("VisualCodeTempleteCtrl")

function VisualCodeTempleteCtrl:Init(param)
  if param then
    self.isCreateNewGroup = param.isCreateNewGroup
  else
    self.isCreateNewGroup = false
  end
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.startPos = {x = 0, y = 0}
end

function VisualCodeTempleteCtrl:Start()
  self.model:InitData()
  self.view:InitView()
  self:RegisetEvent()
end

function VisualCodeTempleteCtrl:RegisetEvent()
  self.eventKey = {}
  FuiRegEventAutoRecycle(self.view.widgets.officialBtn, UIEventType_Click, cc.handler(self, function(this)
    this:OnOfficialBtnClicked()
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.CustomBtn, UIEventType_Click, cc.handler(self, function(this)
    this:OnCustomBtnClicked()
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.closeBtn, UIEventType_Click, cc.handler(self, function(this)
    this._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCKTEMP_LIST)
  end), 101)
  self.eventKey.listRender = FuiRegCallBack(self.view.widgets.tmpList, "GList.itemRenderer", function(comp, idx, obj)
    self:ItemRender(comp, idx, obj)
  end)
  FuiRegEventAutoRecycle(self.view.widgets.btnCancel, UIEventType_Click, cc.handler(self, function(this)
    this:SelectTmpCancle()
  end), 101)
  FuiRegEventAutoRecycle(self.view.widgets.btnOK, UIEventType_Click, cc.handler(self, function(this)
    this:SelectTmpOK()
  end), 101)
end

function VisualCodeTempleteCtrl:ItemRender(comp, idx, obj)
  local dataList = self.model:GetList()
  local tempType = self.model:GetCurTemplateType()
  idx = idx + 1
  local nodeData
  if self.isCreateNewGroup and self.model:GetCurTemplateType() == VisualCodeDef.TemplateType.OFFICIAL then
    if idx == 1 then
      nodeData = {
        isCreateNew = true,
        name = GetS(300276)
      }
    else
      nodeData = dataList[idx - 1]
    end
  else
    nodeData = dataList[#dataList - idx + 1]
  end
  if nodeData then
    if tempType == VisualCodeDef.TemplateType.CUSTOM then
      nodeData.isCustom = true
    end
    obj:setCustomData(nodeData)
    self:RemoveItemEventListner(obj)
    obj.keyTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_TouchBegin, function(_, context)
      self:OnItemTouchBegin(obj, context)
    end)
    obj.keyTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_TouchEnd, function(_, context)
      self:OnItemTouchEnd(obj, context)
    end)
    local item = tolua.cast(obj, "miniui.GButton")
    self.view:ItemRender(nodeData, item)
    if not nodeData.isCreateNew then
      local icon = item:getChild("icon")
      if nodeData.isCustom then
        self:ShowCustomTempImg(nodeData, icon)
      else
        self:DownLoadImg(nodeData, icon, obj)
      end
    end
  end
end

function VisualCodeTempleteCtrl:ShowCustomTempImg(cfg, icon)
  local dir = GetInst("VisualCodeService"):GetCustomTemplatePackageDir(cfg.id)
  if dir ~= "" then
    local filePath = dir .. "icon.png"
    if gFunc_isStdioFileExist(filePath) then
      icon:setURL(filePath)
    else
      icon:setURL("ui://ugc_visualcode/triggerIcon")
    end
  end
end

local filePathRoot = "data/codeBlockTmp/"

function VisualCodeTempleteCtrl:DownLoadImg(cfg, icon, obj)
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

function VisualCodeTempleteCtrl:DownLoadBlockData(cfg, callback)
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

function VisualCodeTempleteCtrl:OnItemClick(obj, context)
  local item = obj
  local data = item:getCustomData()
  if data then
    local nt = "#1"
    if self.isCreateNewGroup then
      nt = "#2"
    end
    local standby2 = "1"
    if data.isCreateNew then
      standby2 = standby2 .. "#1"
    else
      standby2 = standby2 .. "#2#" .. data.name
    end
    GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPTEMPLATE", "StartCreate", "click", {
      standby1 = tostring(GetInst("VisualCodeUIHelper").actorType) .. nt,
      standby2 = standby2
    })
    if data.isCreateNew then
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCKTEMP_LIST)
      local newWorkSpaceId
      local curWorkSpaceId = GetInst("VCWorkSpaceMgr"):GetMainWorkspace():GetId()
      local cmdMG = GetInst("VisualCodeCmdManager")
      local cmdList = cmdMG:NewCmdBranch()
      local actor = GetInst("VisualCodeUIHelper"):GetVCActor()
      cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
        executeFunc = function()
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
          newWorkSpaceId = GetInst("VisualCodeUIHelper"):CreateWorkSpaceAndChoose()
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.REFRESH_BEGIN_GUIDE_VISIBILITY)
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
        end,
        revokeFunc = function()
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLICK_EMPTY, {from = "eventList"})
          GetInst("VisualCodeUIHelper"):ChooseActorWorkSpace(curWorkSpaceId)
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.REFRESH_WORKSPACE)
          if not actor:DeleteWorkspace(newWorkSpaceId) then
            print("DeleteActorWorkSapce not ok!" .. newWorkSpaceId)
          else
            GetInst("VisualCodeInfoManager"):SetActorEventAndBlockCount(actor:GetId(), newWorkSpaceId, nil)
            print("DeleteActorWorkSapce ok!" .. newWorkSpaceId)
          end
          GetInst("VCWorkSpaceMgr"):ClearWorkSpaceString(newWorkSpaceId)
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.RESET_WORKSPACE)
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
        end
      }))
      cmdList:Commit()
    else
      self:ShowDetail(data)
    end
  end
end

function VisualCodeTempleteCtrl:ShowDetail(data)
  if self.model:GetCurTemplateType() == VisualCodeDef.TemplateType.CUSTOM then
    ShowLoadLoopFrame2(true, "blockTemplete", 6)
    GetInst("VisualCodeService"):DownloadedTriggerPackage(data.id, function(filePath, cfg)
      self.curTmpData = GetInst("VisualCodeDataManager"):ReadBlockTmpFile(filePath)
      if self.curTmpData then
        self.curTmpDataCfg = cfg
        self.view:ShowDetail()
        self.view:SetPreViewData(self.curTmpData, cfg)
      end
      HideLoadLoopFrame2()
    end)
  else
    self:DownLoadBlockData(data, function(filePath, cfg)
      self.curTmpData = GetInst("VisualCodeDataManager"):ReadBlockTmpFile(filePath)
      if self.curTmpData then
        self.curTmpDataCfg = cfg
        self.view:ShowDetail()
        self.view:SetPreViewData(self.curTmpData, cfg)
      end
    end)
  end
end

function VisualCodeTempleteCtrl:SelectTmpCancle()
  self.view:HideDetail()
  local nt = "#1"
  if self.isCreateNewGroup then
    nt = "#2"
  end
  local standby2 = "1#2#" .. self.curTmpDataCfg.name
  local standby3 = "2"
  GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPTEMPLATE", "StartCreate", "click", {
    standby1 = tostring(GetInst("VisualCodeUIHelper").actorType) .. nt,
    standby2 = standby2,
    standby3 = standby3
  })
end

function VisualCodeTempleteCtrl:SelectTmpOK()
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCKTEMP_LIST)
  GetInst("VisualCodeDataManager"):CreateBlockTmp(self.curTmpData, self.isCreateNewGroup)
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_EVENT_LIST)
  local nt = "#1"
  if self.isCreateNewGroup then
    nt = "#2"
  end
  local standby2 = "1#2#" .. self.curTmpDataCfg.name
  local standby3 = "1"
  GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPTEMPLATE", "StartCreate", "click", {
    standby1 = tostring(GetInst("VisualCodeUIHelper").actorType) .. nt,
    standby2 = standby2,
    standby3 = standby3
  })
end

function VisualCodeTempleteCtrl:RefreshListView()
  self:FreshTabBtn()
  self.view:ShowTempList()
  local data = self.model:GetList()
  if self.model:GetCurTemplateType() == VisualCodeDef.TemplateType.CUSTOM then
    if #data <= 0 then
      self.view:ShowEmptyView()
    end
    self.view.widgets.tmpList:setNumItems(#data)
  else
    self.view.widgets.tmpList:setNumItems(#data + 1)
  end
end

function VisualCodeTempleteCtrl:OnShow(param)
  if param then
    self.isCreateNewGroup = param.isCreateNewGroup
    if param.tabIndex == VisualCodeDef.TemplateType.CUSTOM then
      self.model:SetCurTemplateType(VisualCodeDef.TemplateType.CUSTOM)
    end
  end
  self:FreshTabBtn()
  self.view:ShowTempList()
  local data = self.model:GetList()
  if self.model:GetCurTemplateType() == VisualCodeDef.TemplateType.CUSTOM and #data <= 0 then
    self.view:ShowEmptyView()
  end
  if self.isCreateNewGroup and self.model:GetCurTemplateType() == VisualCodeDef.TemplateType.OFFICIAL then
    self.view.widgets.tmpList:setNumItems(#data + 1)
  else
    self.view.widgets.tmpList:setNumItems(#data)
  end
  self.view:Show()
  local nt = "#1"
  if self.isCreateNewGroup then
    nt = "#2"
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5011", "MINI_CODEGROUP_GROUPTEMPLATE", "StartCreate", "view", {
    standby1 = tostring(GetInst("VisualCodeUIHelper").actorType) .. nt
  })
end

function VisualCodeTempleteCtrl:OnHide()
  self.view:HideAll()
end

function VisualCodeTempleteCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.SHOW_BLOCKTEMP_LIST] = function(eventName, param)
      self:OnShow(param)
      self._msgHandler:dispatcher(VisualCodeDef.msg.HIDE_BEGIN_GUIDE)
    end,
    [VisualCodeDef.msg.CLOSE_BLOCKTEMP_LIST] = function()
      self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BEGIN_GUIDE)
      self:OnHide()
    end,
    [VisualCodeDef.msg.SCREEN_SIZE_CHANGE] = function(eventName, param)
      self.view:SetListSize()
    end
  }
  return switch
end

function VisualCodeTempleteCtrl:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self:UnRegisetEvent()
  self.imgDownTaskList = {}
end

function VisualCodeTempleteCtrl:UnRegisetEvent()
  if self.view.widgets.tmpList and self.eventKey.listRender then
    FuiUnRegCallBack(self.view.widgets.tmpList, self.eventKey.listRender)
    self.eventKey.listRender = nil
  end
end

function VisualCodeTempleteCtrl:OnOfficialBtnClicked()
  self.model:SetCurTemplateType(VisualCodeDef.TemplateType.OFFICIAL)
  self:RefreshListView()
end

function VisualCodeTempleteCtrl:OnCustomBtnClicked()
  self.model:SetCurTemplateType(VisualCodeDef.TemplateType.CUSTOM)
  self:RefreshListView()
end

function VisualCodeTempleteCtrl:OnItemTouchBegin(obj, context)
  self.touchBegin = true
  self.touchTime = os.time()
  self.startPos = context:getInput():getPosition()
  context:captureTouch()
end

function VisualCodeTempleteCtrl:OnItemTouchEnd(obj, context)
  local endPos = context:getInput():getPosition()
  local offsetx = math.abs(endPos.x - self.startPos.x)
  local offsety = math.abs(endPos.y - self.startPos.y)
  if 10 < offsetx or 10 < offsety then
    return
  end
  if self.touchBegin == true then
    local isRightClick = context:getInput():getButton() == 1
    if isRightClick then
      self:OnDeleteItem(obj)
      return
    end
    local curTime = os.time()
    if 1 <= curTime - self.touchTime and self.model:GetCurTemplateType() == VisualCodeDef.TemplateType.CUSTOM then
      self:OnDeleteItem(obj)
    else
      self:OnItemClick(obj)
    end
  end
  self.touchBegin = false
end

function VisualCodeTempleteCtrl:OnDeleteItem(obj)
  local data = obj:getCustomData()
  if not data.isCustom then
    return
  end
  local param = {
    text = GetS(305096),
    callBack = function()
      GetInst("VisualCodeService"):CancelUploadTriggerPackageTask(data.id, data, function()
        self:RefreshListView()
      end)
    end
  }
  GetInst("VisualCodeInterface"):OpenConfirmTip(param)
end

function VisualCodeTempleteCtrl:RemoveItemEventListner(obj)
  if obj.keyTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, obj.keyTouchBegin)
  end
  if obj.keyTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, obj.keyTouchEnd)
  end
end

function VisualCodeTempleteCtrl:FreshTabBtn()
  if self.model:GetCurTemplateType() == VisualCodeDef.TemplateType.CUSTOM then
    self.view.widgets.officialBtn:getChild("icon"):setVisible(false)
    self.view.widgets.CustomBtn:getChild("icon"):setVisible(true)
  else
    self.view.widgets.officialBtn:getChild("icon"):setVisible(true)
    self.view.widgets.CustomBtn:getChild("icon"):setVisible(false)
  end
end
