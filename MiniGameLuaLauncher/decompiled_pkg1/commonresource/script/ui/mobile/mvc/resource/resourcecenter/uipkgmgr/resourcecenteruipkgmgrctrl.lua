local ResourceCenterUIPkgMgrCtrl = Class("ResourceCenterUIPkgMgrCtrl", ClassList.UIBaseCtrl)

function ResourceCenterUIPkgMgrCtrl:Create(param)
  return ClassList.ResourceCenterUIPkgMgrCtrl.new(param)
end

function ResourceCenterUIPkgMgrCtrl:Init(param)
  self.define.LabelBg = {
    "label_information_green",
    "label_information_green",
    "label_information_green",
    "label_information_share",
    "label_information_download",
    "label_information_red"
  }
  self.define.SelectTypeName = {
    GetS(3820),
    GetS(33131),
    GetS(33132),
    GetS(33133)
  }
  self.define.SelectContentNum = 6
  self.define.OrderTypeName = {
    GetS(101007),
    GetS(101008)
  }
  self.define.OrderContentNum = 6
  self.define.HandleBtNum = 10
  self.define.HandleBtNames = {
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsImport",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsUpload",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsDownload",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsCancelUpload",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsTrash",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsRefresh",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsForbidden",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsActive",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsSyn",
    "ResourceCenterUIPkgMgrFooterHandleAreaBtsCopy"
  }
  self.define.HandleBtIds = {
    33143,
    33144,
    33138,
    33145,
    33148,
    33149,
    33146,
    33147,
    33180,
    903
  }
  self.define.StateHandleBt = {
    {1, 6},
    {1, 5},
    {
      1,
      4,
      3
    },
    {1, 3},
    {1, 5},
    {5},
    {
      5,
      9,
      10
    }
  }
  self.define.HandelClickName = {
    "ImportClick",
    "UploadClick",
    "DownloadClick",
    "CancelUpLoadClick",
    "TrashClick",
    "RefrsehClick",
    "ForbiddenClick",
    "ActiveClick",
    "SynClick",
    "CopyClick"
  }
  self.define.BtOffset = 20
  self.define.BtWidth = 150
  self.define.BtSpace = 10
  self.define.BtNum = 10
  self.define.pageNum = 8
  self.IsManage = false
  self.allData = {}
  self.notHaveExport = {}
  self.haveExport = {}
  self.export = {}
  self.verOut = {}
  self.notVerOut = {}
  self.IsSearch = false
  self.downloadQueue = {}
  self.uploadQueue = {}
  self.uploadData = {}
  self.InQueue = {}
  self.currentDownload = false
  self.currentUpload = false
  self.synAllData = {}
  self.syn = {}
  self.synUpload = {}
  self.haveSyn = {}
  self.define.NetState = {
    failed = 1,
    sucess = 2,
    doing = 3
  }
  self.define.ReType = {
    download = 1,
    upload = 2,
    cancelUpload = 3
  }
  self.editId = 0
  self.define.MaxExport = 15
  self.exportAlert = false
  self.IsExport = false
  self.IsSyn = false
  self.IsCopy = false
  self.UploadConfireUITransferData = {}
  self.define.isLobby = true
end

function ResourceCenterUIPkgMgrCtrl:HandleBtClick()
  local id = this:GetClientID()
  local name = self.define.HandelClickName[id]
  if name then
    if not self.model:IsTotal() and self:IsTemplateMap() and name == "SynClick" then
      ShowGameTips(GetS(301320), 3)
      return
    end
    self[name](self)
  end
  if id ~= 1 and id ~= 9 and id ~= 10 then
    self:CancelBtClick()
    self:RefreshCurPage()
  end
end

function ResourceCenterUIPkgMgrCtrl:IsTemplateMap()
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

function ResourceCenterUIPkgMgrCtrl:ImportClick()
  if self.define.isLobby == ResourceCenterOpenFrom.FromLobby then
    local function OnClose(owid)
      GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").importMap = owid
      
      GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr"):_ImportClick()
    end
    
    ResourceCenterImportUIPkg(nil, owid, nil, nil, OnClose, true)
  else
    self.importMap = GetInst("ResourceDataManager"):GetSelectMapInfo()
    self:_ImportClick()
  end
  standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "Import", "click", {
    cid = self.define.selectOwid
  })
end

function ResourceCenterUIPkgMgrCtrl:_ImportClick()
  self.IsExport = true
  self.allData = {}
  self.notHaveExport = {}
  self.haveExport = {}
  self.export = {}
  self.verOut = {}
  self.notVerOut = {}
  local allData, haveExport, needExport, verOut, notVerOut = self:FilterSelectData(true)
  self.notVerOut = notVerOut
  if 0 < #verOut then
    self.allData = allData
    self.verOut = verOut
    self.export = notVerOut
    self.haveExport = haveExport
    self.notHaveExport = needExport
    self.view:UIExport(verOut, #verOut, false)
  elseif 0 < #haveExport then
    self.allData = allData
    self.haveExport = haveExport
    self.notHaveExport = needExport
    self.verOut = verOut
    self.view:UIExport(haveExport, #haveExport, true)
  else
    self.notHaveExport = needExport
    self.export = allData
    self:ExportMods()
  end
end

function ResourceCenterUIPkgMgrCtrl:ExportCoverClick()
  self.export = self.notVerOut
  self:ExportMods()
end

function ResourceCenterUIPkgMgrCtrl:ExportJumpBtClick()
  self.export = self.notHaveExport
  self:ExportMods()
end

function ResourceCenterUIPkgMgrCtrl:ExportConfirmClick()
  if self.haveExport and #self.haveExport > 0 then
    self.view:UIExport(self.haveExport, #self.haveExport, true)
  else
    self:ExportMods()
  end
end

function ResourceCenterUIPkgMgrCtrl:ExportMods()
  self.view:HideUIExport()
  if self.export == nil then
    self:CancelBtClick()
    return
  end
  local num = #self.export
  if num <= 0 then
    self:CancelBtClick()
    return
  end
  local flag = false
  for index, value in ipairs(self.export) do
    if value and value.uuid and GetInst("UIEditorModelManager"):copyTotalToMap(value.uuid) then
      flag = true
    end
  end
  if flag then
    ShowGameTips(GetS(100983), 3)
  end
  self.exportAlert = false
  self:CancelBtClick()
end

function ResourceCenterUIPkgMgrCtrl:UploadClick()
  local hasFilter = false
  local datas = self:FilterSelectData(false, function(data)
    if data.redExFlag == true then
      hasFilter = true
    end
    return data.state == 2 and data.redExFlag ~= true
  end)
  if hasFilter == true then
    ShowGameTips(GetS(33207), 3)
  end
  if #datas <= 0 then
    return
  end
  self.uploadData = datas
  self.view:UIUpload(datas, #datas)
end

function ResourceCenterUIPkgMgrCtrl:DownloadClick()
  local datas = self:FilterSelectData(false, function(data)
    return data.download == 0
  end)
  MessageBox(5, GetS(33140), function(btn)
    if btn == "left" then
      for index, value in ipairs(datas) do
        if value.uuid and self.InQueue[value.uuid] ~= true then
          table.insert(self.downloadQueue, value)
          self.InQueue[value.uuid] = true
        end
      end
      self:StartDownLoad()
    end
    if btn == "right" then
    end
  end)
end

function ResourceCenterUIPkgMgrCtrl:CancelUpLoadClick()
  local datas = self:FilterSelectData(false, function(data)
    return data.state == 3 and data.download ~= 0
  end)
  for index, value in ipairs(datas) do
    self:_CancelUpload(value)
  end
end

function ResourceCenterUIPkgMgrCtrl:_CancelUpload(value, refresh, callback)
  local message = GetInst("ResourceService"):getOneUIPackageUploadedInfo(value.uuid)
  if message and message.id then
    GetInst("ResourceService"):CancelUploadUIPackageTask(message.id, value.uuid, function(error, id)
      if error == 0 then
        if refresh == false then
          if callback and type(callback) == "function" then
            callback()
          end
        else
          self.model:RefreshOneData(id, self.define.ReType.cancelUpload)
          self:RefreshCurPage()
        end
      else
        ShowGameTips(GetS(773), 3)
      end
    end)
  end
end

function ResourceCenterUIPkgMgrCtrl:TrashClick()
  local datas = self:FilterSelectData()
  if self.model:IsTotal() then
    self:MessageSet(GetS(101009), "", function(btn)
      if btn == "left" then
      end
      if btn == "right" then
        for index, value in ipairs(datas) do
          if value and value.uuid then
            GetInst("UIEditorModelManager"):delTotalModel(value.uuid)
          end
        end
        self.model:GetData()
        self:RefreshCurPage(true)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
          libraryId = RES_MODEL_CLASS + 1,
          page = 2,
          firstClassify = 5
        })
      end
    end)
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "Delete", "click", {
      cid = self.define.selectOwid
    })
  else
    self:MessageSet(GetS(101009), GetS(33152), function(btn)
      if btn == "left" then
      end
      if btn == "right" then
        for index, value in ipairs(datas) do
          if value and value.uuid then
            GetInst("UIEditorModelManager"):delMapModel(value.uuid)
          end
        end
        self.model:GetData()
        self:RefreshCurPage(true)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
          libraryId = MAP_MODEL_CLASS + 1,
          page = 2,
          firstClassify = 5
        })
      end
    end)
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Delete", "click", {
      cid = self.define.selectOwid
    })
  end
end

function ResourceCenterUIPkgMgrCtrl:RefrsehClick()
  local datas = self:FilterSelectData(false, function(data)
    return data.download ~= 0 and data.state == UIPackageType.OFFICIAL
  end)
  self:MessageSet(GetS(101009), GetS(33151), function(btn)
    if btn == "left" then
    end
    if btn == "right" then
      for index, value in ipairs(datas) do
        if value and value.uuid and value.rootDir then
          ModMgr:requestDeleteModByPath(value.rootDir)
          if value.type == UIPackageType.OFFICAL then
            ModMgr:restoreOfficalMod(value.uuid)
          end
        end
      end
      ModMgr:updateModList(true)
      self.model:GetData()
      self:RefreshCurPage()
    end
  end)
end

function ResourceCenterUIPkgMgrCtrl:ForbiddenClick()
  local datas = self:FilterSelectData()
  for index, value in ipairs(datas) do
    if value and value.uuid then
      modData = ModMgr:getMapModByUUID(value.uuid)
      modData:resetEnableFlag(false)
      self.model:ChangeModEnable(value.uuid, false)
    end
  end
  ResourceCenterUIPkgEnterGame(33188, true, self.importMap)
end

function ResourceCenterUIPkgMgrCtrl:ActiveClick()
  local haveBan = false
  local datas = self:FilterSelectData(false, function(data)
    if data.state2 == UIPackageFlag.BAN then
      haveBan = true
      return false
    else
      return true
    end
  end)
  if haveBan == true then
    ShowGameTips(GetS(33214), 3)
  end
  if #datas <= 0 then
    return
  end
  for index, value in ipairs(datas) do
    if value and value.uuid then
      modData = ModMgr:getMapModByUUID(value.uuid)
      modData:resetEnableFlag(true)
      self.model:ChangeModEnable(value.uuid, true)
    end
  end
  ResourceCenterUIPkgEnterGame(33187, true, self.importMap)
end

function ResourceCenterUIPkgMgrCtrl:CreateClick()
  local gameEventType = 1
  self:EmptyClick(gameEventType)
end

function ResourceCenterUIPkgMgrCtrl:SynClick()
  self.synAllData = {}
  self.syn = {}
  self.synUpload = {}
  self.haveSyn = {}
  self.IsSyn = true
  local datas = self:FilterSelectData(false)
  print("my_debug...num:" .. #datas)
  local haveSyn = {}
  local synUpload = {}
  local syn = {}
  for index, value in ipairs(datas) do
    if value.uuid and self.model:IsSyn(value.uuid) == true then
      table.insert(haveSyn, value)
    end
  end
  self.synAllData = datas
  self.synUpload = synUpload
  self.haveSyn = haveSyn
  self:UICoverSyn()
  standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Synchronize", "click", {
    cid = self.define.selectOwid
  })
end

function ResourceCenterUIPkgMgrCtrl:UICoverSyn()
  self.view:UISyn(self.synAllData, #self.synAllData, false)
end

function ResourceCenterUIPkgMgrCtrl:UISynUpload()
  if #self.synUpload > 0 then
    self.view:UISyn(self.synUpload, #self.synUpload, true)
  else
    self:UISyn()
  end
end

function ResourceCenterUIPkgMgrCtrl:UISyn()
  self.view:HideUISyn()
  if self.syn and #self.syn > 0 then
    for index, value in ipairs(self.syn) do
      if value and value.uuid then
        GetInst("UIEditorModelManager"):copyMapToTotal(value.uuid)
      end
    end
  end
  self:CancelBtClick()
end

function ResourceCenterUIPkgMgrCtrl:CopyClick()
  MessageBox(28, GetS(100984), function(btn)
    if btn == "left" then
      self.IsCopy = true
      local datas = self:FilterSelectData(false)
      local flag = false
      local libType = self.model:IsTotal() and UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL or UIEditorDef.UIEDITOR_LIB_TYPE.MAP
      for index, value in ipairs(datas) do
        if value and value.uuid and GetInst("UIEditorModelManager"):copyProject(libType, value.uuid) then
          flag = true
        end
      end
      if flag then
        self.model:GetData()
        self.model:SetPage(1)
        self:RefreshCurPage(true)
        ShowGameTips(GetS(13061))
      end
      self.IsCopy = false
      self:CancelBtClick()
    elseif btn == "right" then
      self:CancelBtClick()
    end
  end)
  standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Copy", "click", {
    cid = self.define.selectOwid
  })
end

function ResourceCenterUIPkgMgrCtrl:PackDeveloperModPacket(uuidStr)
  if not SSMainManager then
    print("SS ERROR! pack developer mod packet failed\239\188\129 SSMainManager is nil\239\188\129")
    return
  end
  SSMainManager:SyncToGlobal(uuidStr)
end

function ResourceCenterUIPkgMgrCtrl:SynCoverClick()
  self.syn = self.synAllData
  self:UISynUpload()
end

function ResourceCenterUIPkgMgrCtrl:SynCancelBtClick()
  self.view:HideUISyn()
end

function ResourceCenterUIPkgMgrCtrl:SynBtClick()
  self.synUpload = {}
  self:UISyn()
end

function ResourceCenterUIPkgMgrCtrl:SynUploadClick()
  self:UISyn()
end

function ResourceCenterUIPkgMgrCtrl:UISynItemMove()
end

function ResourceCenterUIPkgMgrCtrl:UISynItemMoveFinished()
end

function ResourceCenterUIPkgMgrCtrl:IsBeyondPkgExport(num)
  local mapCount = ModMgr:getMapModCount() - 1
  if num > self.define.MaxExport - mapCount then
    return true
  end
  return false
end

function ResourceCenterUIPkgMgrCtrl:UnCheckBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local tid = self:GetTrueId(id)
  local pos = self:GetItemPos(id)
  self.model:SelectAddId(tid)
  self.view:ItemCheck(id)
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  if self.model:AddBtCheckNum(data) then
    self:ShowBts()
  end
  self.view:UpdateCheckNum(self.model:GetSelectNum())
end

function ResourceCenterUIPkgMgrCtrl:CheckBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local tid = self:GetTrueId(id)
  local pos = self:GetItemPos(id)
  self.model:CancelSelect(tid)
  self.view:ItemUnCheck(id)
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  if self.model:ReduceBtCheckNum(data) then
    self:ShowBts()
  end
  self.view:UpdateCheckNum(self.model:GetSelectNum())
end

function ResourceCenterUIPkgMgrCtrl:CancelBtClick2()
  self:CancelBtClick()
  if self.model:IsTotal() == false then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Cancel", "click", {
      cid = self.define.selectOwid
    })
  else
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "Cancel", "click", {
      cid = self.define.selectOwid
    })
  end
end

function ResourceCenterUIPkgMgrCtrl:CancelBtClick()
  self.view:CancelBtClick()
  self.IsManage = false
  self.IsSyn = false
  self.IsExport = false
  self.IsCopy = false
  self.model:ClearSelect()
end

function ResourceCenterUIPkgMgrCtrl:SelectAllBtClick()
  local datas = self.model:FilterData()
  for index, value in ipairs(datas) do
    if value.uuid then
      self.model:SelectAddId(value.uuid)
      self.model:AddBtCheckNum(value)
    end
  end
  self:UpdateItemCheckState(datas)
  self:ShowBts()
  self.view:UpdateCheckNum(self.model:GetSelectNum())
  if self.model:IsTotal() == false then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "SelectAll", "click", {
      cid = self.define.selectOwid
    })
  else
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "SelectAll", "click", {
      cid = self.define.selectOwid
    })
  end
end

function ResourceCenterUIPkgMgrCtrl:ManageBtClick()
  if self.model:IsTotal() == false then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Manage", "click", {
      cid = self.define.selectOwid
    })
  else
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "Manage", "click", {
      cid = self.define.selectOwid
    })
  end
  if ClientCurGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3738))
    return
  end
  self.view:ManageBtClick()
  self.IsManage = true
  self:ShowBts()
  self.view:UpdateCheckNum(self.model:GetSelectNum())
end

function ResourceCenterUIPkgMgrCtrl:OnFocusLost()
  if GetClientInfo():isMobile() then
    self:UpdateSearchInput()
  end
  local text = self.view:GetSearchInputText()
  if text == nil or text == "" then
    self.view:SetDelBtnState(false)
  else
    self.view:SetDelBtnState(true)
  end
end

function ResourceCenterUIPkgMgrCtrl:OnFocusGained()
  self.view:SetDelBtnState(true)
end

function ResourceCenterUIPkgMgrCtrl:OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:UpdateSearchInput()
end

function ResourceCenterUIPkgMgrCtrl:SearchInputBtn_OnClick()
  self:UpdateSearchInput()
  if self.model:IsTotal() == false then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Search", "click", {
      cid = self.define.selectOwid
    })
  else
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "Search", "click", {
      cid = self.define.selectOwid
    })
  end
end

function ResourceCenterUIPkgMgrCtrl:UpdateSearchInput(page)
  local text = self.view:GetSearchInputText()
  if text == nil or text == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  if not isPureNumber(text) and DefMgr:checkFilterString(text) then
    ShowGameTipsWithoutFilter(GetS(9200101), 3)
    getglobal("ResourceCenterUIPkgMgrTopSearchEdit"):Clear()
    return
  end
  self.IsSearch = true
  local datas = self.model:FilterName(text)
  page = page or 1
  self.model:SetPage(page)
  self:UpdatePage(datas)
end

function ResourceCenterUIPkgMgrCtrl:DelBtnClick()
  getglobal("ResourceCenterUIPkgMgrTopSearchEdit"):Clear()
  self:SelectItemClick(self.model:GetCurSelectType())
  self.view:SetDelBtnState(false)
end

function ResourceCenterUIPkgMgrCtrl:SelectClick()
  self.view:UpdateSelectContent(self.model:GetCurSelectType())
end

function ResourceCenterUIPkgMgrCtrl:SelectItemClick(id, force)
  if this ~= nil and not id then
    id = this:GetClientID()
  end
  self.IsSearch = false
  self.model:SetCurSelectType(id)
  if self.view:UpdateSelectTop(id) == true then
    self.view:UpdateSelectContent(id, true)
    local datas = self.model:FilterData(true)
    self.model:SetPage(1)
    self:UpdatePage(datas)
  end
end

function ResourceCenterUIPkgMgrCtrl:SelectItemEnter()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  if id ~= self.model:GetCurSelectType() then
    self.view:SelectLeave(self.model:GetCurSelectType())
  end
  self.view:SelectEnter(id)
end

function ResourceCenterUIPkgMgrCtrl:SelectItemLeave()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  self.view:SelectLeave(id)
end

function ResourceCenterUIPkgMgrCtrl:OrderClick()
  self.view:UpdateOrderContent(self.model:GetCurOrderType())
  if self.model:IsTotal() == false then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "General", "click", {
      cid = self.define.selectOwid
    })
  else
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "General", "click", {
      cid = self.define.selectOwid
    })
  end
end

function ResourceCenterUIPkgMgrCtrl:OrderItemClick(id, force)
  if this ~= nil and not id then
    id = this:GetClientID()
  end
  self.IsSearch = false
  self.model:SetCurOrderType(id)
  if self.view:UpdateOrderTop(id) == true then
    self.view:UpdateOrderContent(id, true)
    self.model:SortAllDatas()
    local datas = self.model:FilterData() or {}
    self:UpdatePage(datas)
  end
end

function ResourceCenterUIPkgMgrCtrl:OrderItemEnter()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  if id ~= self.model:GetCurOrderType() then
    self.view:OrderLeave(self.model:GetCurOrderType())
  end
  self.view:OrderEnter(id)
end

function ResourceCenterUIPkgMgrCtrl:OrderItemLeave()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  self.view:OrderLeave(id)
end

function ResourceCenterUIPkgMgrCtrl:GetPageNum()
  local pageNum = self.model:IsTotal() and self.define.pageNum or self.define.pageNum - 1
  return pageNum or 8
end

function ResourceCenterUIPkgMgrCtrl:GetTrueId(id)
  if self.model:IsTotal() == false then
    id = id - 1
  end
  local pos = self:GetPageNum() * (self.model:GetPage() - 1) + id
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  return data.uuid
end

function ResourceCenterUIPkgMgrCtrl:GetDataToItemId(id)
  if self.model:IsTotal() == false then
    id = id - 1
  end
  local pos = self:GetPageNum() * (self.model:GetPage() - 1) + id
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  return data
end

function ResourceCenterUIPkgMgrCtrl:GetItemPos(id)
  local pos = self:GetPageNum() * (self.model:GetPage() - 1) + id
  if self.model:IsTotal() == false then
    pos = pos - 1
  end
  return pos
end

function ResourceCenterUIPkgMgrCtrl:GetMaxPage()
  local pageNum = self:GetPageNum()
  local curTypeDataSize = 0
  if self.IsSearch then
    curTypeDataSize = #self.model:GetSearchData()
  else
    curTypeDataSize = self.model:GetCurTypeItemNum()
  end
  local maxPage = math.ceil(curTypeDataSize / pageNum)
  if maxPage == 0 then
    maxPage = 1
  end
  return maxPage
end

function ResourceCenterUIPkgMgrCtrl:LeftBtClick()
  if self.model:IsTotal() == false then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Turnpage", "click", {
      cid = self.define.selectOwid
    })
  else
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "Turnpage", "click", {
      cid = self.define.selectOwid
    })
  end
  local page = self.model:GetPage()
  if page == 1 then
    return
  end
  page = page - 1
  if page < 1 then
    page = 1
  end
  if self.IsSearch then
    self:UpdateSearchInput(page)
  else
    self.model:SetPage(page)
    local datas = self.model:FilterData() or {}
    self:UpdatePage(datas)
  end
end

function ResourceCenterUIPkgMgrCtrl:RightBtClick()
  if self.model:IsTotal() == false then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Turnpage", "click", {
      cid = self.define.selectOwid
    })
  else
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "Turnpage", "click", {
      cid = self.define.selectOwid
    })
  end
  local page = self.model:GetPage()
  local maxPage = self:GetMaxPage()
  if page == maxPage then
    return
  end
  page = page + 1
  if maxPage < page then
    page = maxPage
  end
  if self.IsSearch then
    self:UpdateSearchInput(page)
  else
    self.model:SetPage(page)
    local datas = self.model:FilterData() or {}
    self:UpdatePage(datas)
  end
end

function ResourceCenterUIPkgMgrCtrl:UpdateItemCheckState(datas)
  if datas == nil then
    datas = self.model:FilterData() or {}
  end
  local index = (self.model:GetPage() - 1) * self:GetPageNum() + 1
  local start = self.model:IsTotal() and 1 or 2
  for i = start, self.define.pageNum do
    local data = datas[index]
    if data ~= nil then
      self.view:ShowCheckMask(i, self.model:IsSelect(data.uuid))
    end
    index = index + 1
  end
end

function ResourceCenterUIPkgMgrCtrl:Refresh(param)
  if type(param) == "table" and param.IsTotal ~= nil then
    self.model:SetIncomingParam(param)
  end
  self.clickLock = false
  self.define.isLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  self.define.selectOwid, self.define.realuin = GetInst("ResourceDataManager"):GetSelectMapInfo()
  self.define.selectOwid = self.define.selectOwid and tostring(self.define.selectOwid)
  self.IsSearch = false
  self.model:SetPage(1)
  self.model:GetData()
  self:SelectItemClick(1, true)
  self:OrderItemClick(1, true)
  self:CancelBtClick()
  if self.define.isLobby == ResourceCenterOpenFrom.FromLobby then
    self.define.selectOwid = nil
  end
  if self.define.isLobby == ResourceCenterOpenFrom.FromMap then
    self.define.StateHandleBt[7] = {
      5,
      9,
      10
    }
    self.define.StateHandleBt[2] = {1, 5}
    self.define.selectOwid = tostring(G_GetFromMapid())
  else
    self.define.StateHandleBt[7] = {5}
    self.define.StateHandleBt[2] = {5}
  end
  self.importMap = nil
  getglobal("ResourceCenterUIPkgMgrTopSearchEdit"):Clear()
  self.view:SetDelBtnState(false)
end

function ResourceCenterUIPkgMgrCtrl:MessageSet(text1, text2, callback)
  self.view:SetMessageText1(text1)
  self.view:SetMessageText2(text2)
  self.callback = callback
  self.view:MessageBoxShow()
end

function ResourceCenterUIPkgMgrCtrl:MessageCancelOnClick()
  if self.callback then
    self.callback("left")
  end
  self.view:MessageBoxHide()
end

function ResourceCenterUIPkgMgrCtrl:MessageOkOnClick()
  if self.callback then
    self.callback("right")
  end
  self.view:MessageBoxHide()
end

function ResourceCenterUIPkgMgrCtrl:ShowBts()
  self.view:ShowBts(self.model:HandleBtState())
end

function ResourceCenterUIPkgMgrCtrl:FilterSelectData(export, filter)
  local datas = {}
  local haveExport = {}
  local notHaveExport = {}
  local timeOut = {}
  local notHaveTimeOut = {}
  local origin = self.model:SelectData()
  for id, value in pairs(origin) do
    if value == true and self.model:IsInPage(id) == true then
      local data = self.model:GetItemDataToId(id)
      if not filter or filter(data) == true then
        table.insert(datas, data)
        if export then
          if self.model:IsExport(id) then
            table.insert(haveExport, data)
          else
            table.insert(notHaveExport, data)
          end
          table.insert(notHaveTimeOut, data)
        end
      end
    end
  end
  return datas, haveExport, notHaveExport, timeOut, notHaveTimeOut
end

function ResourceCenterUIPkgMgrCtrl:RenameUILibBtClick()
  print("RenameUILibBtClick")
  getglobal("UILibRenameFrame"):Show()
  getglobal("UILibRenameFrameSearchEdit"):SetText("")
  local index = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  getglobal("UILibRenameFrameSearchEdit"):SetClientUserData(0, index)
  if self.model:IsTotal() == false then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Rename", "click", {
      cid = self.define.selectOwid
    })
  else
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "Rename", "click", {
      cid = self.define.selectOwid
    })
  end
end

function ResourceCenterUIPkgMgrCtrl:RenameUILibCloseClick()
  print("RenameUILibCloseClick")
  getglobal("UILibRenameFrame"):Hide()
end

function ResourceCenterUIPkgMgrCtrl:RenameUILibClick()
  print("RenameUILibClick")
  local name = getglobal("UILibRenameFrameSearchEdit"):GetText()
  if name and name ~= "" then
    local id = getglobal("UILibRenameFrameSearchEdit"):GetClientUserData(0)
    local data = self:GetDataToItemId(id)
    if data and data.uuid then
      GetInst("UIEditorModelManager"):changeUIName(data.uuid, name, self.model:IsTotal())
      data.name = name
      self:RefreshCurPage()
      getglobal("UILibRenameFrame"):Hide()
    end
  end
end

function ResourceCenterUIPkgMgrCtrl:UIClick()
  standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "Change", "click", {
    cid = self.define.selectOwid
  })
  if ClientCurGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3738))
    return
  end
  if self.model:IsTotal() then
    ShowGameTips(GetS(101010))
    return
  end
  local id = this:GetParentFrame():GetClientID()
  local data = self:GetDataToItemId(id)
  self.editId = data.uuid
  local param = {
    callback = function()
      self.model:GetData()
      self:RefreshCurPage()
    end,
    uiid = data.uuid
  }
  UIEditorDef:ui_editor_open_ui_project(param)
end

function ResourceCenterUIPkgMgrCtrl:UnlockClick()
  self.clickLock = false
end

function ResourceCenterUIPkgMgrCtrl:EmptyClick(gameEventType)
  if self.clickLock == true then
    return
  end
  self.clickLock = true
  standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "New", "click", {
    cid = self.define.selectOwid
  })
  if self.define.isLobby == ResourceCenterOpenFrom.FromArchive then
    ShowGameTips(GetS(101011))
    return
  end
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3738))
    return
  end
  if CurWorld and CurWorld:isCreativeMode() then
    ShowGameTips(GetS(101012))
    return
  end
  local param = {
    callback = function()
      self.model:GetData()
      self:RefreshCurPage()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
        libraryId = MAP_MODEL_CLASS + 1,
        page = 2,
        firstClassify = 5,
        notfresh = true
      })
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
        libraryId = RES_MODEL_CLASS + 1,
        page = 2,
        firstClassify = 5
      })
    end
  }
  UIEditorDef:ui_editor_create_ui_project(param)
end

function ResourceCenterUIPkgMgrCtrl:RefreshCurPage(needUpdate)
  local datas
  if self.IsSearch then
    datas = self.model:GetSearchData()
  else
    datas = self.model:FilterData(needUpdate) or {}
  end
  self:UpdatePage(datas)
end

function ResourceCenterUIPkgMgrCtrl:UpdatePage(datas)
  if datas == nil then
    return
  end
  if self.model:GetPage() > self:GetMaxPage() then
    self.model:SetPage(1)
  end
  self.view:UpdatePage(datas, self.model:GetPage(), self.model:IsTotal(), self:GetPageNum(), self.model:GetCurSelectType(), self:GetMaxPage())
  if self.IsManage then
    self:UpdateItemCheckState(datas)
    self:ShowBts()
  end
end

function ResourceCenterUIPkgMgrCtrl:EditRefresh()
  self.model:RefreshCurPageData(self.editId)
  self:RefreshCurPage()
end

function ResourceCenterUIPkgMgrCtrl:Reset()
  self:CancelBtClick()
end

function UIsExportContentBottomListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:UpdatePartCell(tableView, index + 1, "Export")
end

function UIsExportContentBottomListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:GetPartCellCount()
end

function UIsExportContentBottomListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:ExportGetPartCellSize(index)
end

function UIsExportContentBottomListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResourceCenterUIPkgMgrCtrl:DealTipsOnClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(3838),
    textContent = GetS(16137)
  })
end

function ResourceCenterUIPkgMgrCtrl:UploadConfirmClick()
  if not self.UploadConfireUITransferData or not next(self.UploadConfireUITransferData) then
    self.view:HideUploadExport()
    self:UploadData(self.uploadData)
  else
    local uuid = self.UploadConfireUITransferData.id
    local isPublished = self.UploadConfireUITransferData.is_published
    self.view:HideUploadExport()
    GetInst("ModsLibPkgManager"):UploadConfirm(uuid, isPublished)
    self.UploadConfireUITransferData = {}
  end
end

function ResourceCenterUIPkgMgrCtrl:UploadData(datas)
  if datas and 0 < #datas then
    for index, value in ipairs(datas) do
      if value.uuid and self.InQueue[value.uuid] ~= true then
        table.insert(self.uploadQueue, value)
        self.InQueue[value.uuid] = true
      end
    end
    self:StartUpLoad()
  end
end

function UIsUploadContentBottomListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:UpdatePartCell(tableView, index + 1, "Upload")
end

function UIsUploadContentBottomListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:GetPartCellCount()
end

function UIsUploadContentBottomListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:UploadGetPartCellSize(index)
end

function UIsExportContentBottomListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResourceCenterUIPkgMgrCtrl:AgreentBtOnClick()
  self.view:AgreentBtOnClick()
end

function ResourceCenterUIPkgMgrCtrl:StartUpLoad()
  if self.currentUpload == false then
    self:StartOneUploadTask()
  end
end

function ResourceCenterUIPkgMgrCtrl:StartOneUploadTask()
  local data = self.uploadQueue[1]
  if data == nil then
    self.currentUpload = false
    return
  end
  self.currentUpload = true
  local modData = ModMgr:findModFromLibrary(data.uuid)
  local fileName = modData:getModDirTolua()
  GetInst("ResourceService"):ReqPreUploadCdnUrlForUIPackage(fileName, {
    uuid = data.uuid,
    state = data.state,
    resType = PLUGIN_PACKAGE_TYPE
  }, function(error, data, progress)
    self:UploadCompleteCallBack(error, data, progress)
  end)
  if self.model:RefreshOneData(data.uuid, self.define.ReType.upload, self.define.NetState.doing) then
    self:RefreshCurPage()
  end
end

function ResourceCenterUIPkgMgrCtrl:UploadCompleteCallBack(error, transdata, progress)
  local state = 0
  local id = transdata.uuid
  if error == 0 then
    state = self.define.NetState.sucess
    ShowGameTips(GetS(33208), 3)
    if transdata.state == UIPackageFlag.PUBLISHED then
      MessageBox(31, GetS(33190), function(btn)
        if btn == "left" then
        elseif btn == "right" then
          GetInst("ResourceService"):UpdateUIPackageShopItemResource(id)
        end
      end, nil, nil, nil, true)
    end
  elseif error == UIPackageErrorCode.UPLOADING_PROGRESS then
    state = self.define.NetState.doing
  else
    state = self.define.NetState.failed
    ShowGameTips(GetS(16123), 3)
  end
  if self.model:RefreshOneData(id, self.define.ReType.upload, state) then
    self:RefreshCurPage()
  end
  if state ~= self.define.NetState.doing then
    table.remove(self.uploadQueue, 1)
    self.InQueue[id] = false
    self:StartOneUploadTask()
  end
end

function ResourceCenterUIPkgMgrCtrl:UploadOneData(id, transdata)
  if id == nil then
    return
  end
  self.UploadConfireUITransferData = transdata
  local data = self.model:InitOneData(id)
  local datas = {data}
  self.uploadData = datas
  self.view:UIUpload(datas, 1)
end

function ResourceCenterUIPkgMgrCtrl:StartDownLoad()
  if self.currentDownload == false then
    self:StartOneDownloadTask()
  end
end

function ResourceCenterUIPkgMgrCtrl:StartOneDownloadTask()
  local data = self.downloadQueue[1]
  self.currentDownload = true
  if data == nil then
    self.currentDownload = false
    return
  end
  local message = GetInst("ResourceService"):getOneUIPackageUploadedInfo(data.uuid)
  if message then
    GetInst("ResourceService"):reqDownLoadOneUIPackageRes(message, data.uuid, function(error, data, progress)
      self:DownloadCompleteCallBack(error, data, progress)
    end)
    if self.model:RefreshOneData(data.uuid, self.define.ReType.download, self.define.NetState.doing) then
      self:RefreshCurPage()
    end
  else
    self:StartNextTask(data.uuid)
  end
end

function ResourceCenterUIPkgMgrCtrl:DownloadCompleteCallBack(error, id, progress)
  local state = 0
  if error == 0 then
    state = self.define.NetState.sucess
  elseif error == UIPackageErrorCode.UPLOADING_PROGRESS then
    state = self.define.NetState.doing
  else
    state = self.define.NetState.failed
  end
  if self.model:RefreshOneData(id, self.define.ReType.download, state) then
    self:RefreshCurPage()
  end
  if state ~= self.define.NetState.doing then
    self:StartNextTask(id)
  end
end

function ResourceCenterUIPkgMgrCtrl:StartNextTask(id)
  table.remove(self.downloadQueue, 1)
  self.InQueue[id] = false
  self:StartOneDownloadTask()
end

function UIsSynContentBottomListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:UpdatePartCell(tableView, index + 1, "Syn")
end

function UIsSynContentBottomListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:GetPartCellCount()
end

function UIsSynContentBottomListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterUIPkgMgr").view:SynGetPartCellSize(index)
end

function UIsSynContentBottomListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
