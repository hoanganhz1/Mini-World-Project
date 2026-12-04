local ResourceCenterPluginPkgMgrCtrl = Class("ResourceCenterPluginPkgMgrCtrl", ClassList.UIBaseCtrl)

function ResourceCenterPluginPkgMgrCtrl:Create(param)
  return ClassList.ResourceCenterPluginPkgMgrCtrl.new(param)
end

function ResourceCenterPluginPkgMgrCtrl:Init(param)
  self.define.LabelIds = {
    GetS(33133),
    GetS(33133),
    GetS(33136),
    GetS(33137),
    GetS(33138),
    GetS(3635)
  }
  self.define.PluginState = {
    "\229\174\152\230\150\185",
    "\229\143\175\228\184\138\228\188\160",
    "\229\183\178\228\184\138\228\188\160",
    "\229\183\178\228\184\138\230\158\182",
    "\228\184\139\232\189\189",
    "\232\191\157\232\167\132"
  }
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
  self.define.HandleBtNum = 9
  self.define.HandleBtNames = {
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsImport",
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsUpload",
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsDownload",
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsCancelUpload",
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsTrash",
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsRefresh",
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsForbidden",
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsActive",
    "ResourceCenterPluginPkgMgrFooterHandleAreaBtsSyn"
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
    38
  }
  self.define.StateHandleBt = {
    {1, 6},
    {
      1,
      2,
      5
    },
    {
      1,
      4,
      3
    },
    {1, 3},
    {1, 5},
    {5},
    {
      7,
      8,
      5,
      9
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
    "SynClick"
  }
  self.define.BtOffset = 20
  self.define.BtWidth = 150
  self.define.BtSpace = 10
  self.define.BtNum = 9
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
  self.UploadConfireUITransferData = {}
  self.define.isLobby = true
end

function ResourceCenterPluginPkgMgrCtrl:HandleBtClick()
  local id = this:GetClientID()
  local name = self.define.HandelClickName[id]
  if name then
    if not self.model:IsTotal() and self:IsTemplateMap() and name == "SynClick" then
      ShowGameTips(GetS(301320), 3)
      return
    end
    self[name](self)
  end
  if id ~= 1 and id ~= 9 then
    self:CancelBtClick()
    self:RefreshCurPage()
  end
end

function ResourceCenterPluginPkgMgrCtrl:IsTemplateMap()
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

function ResourceCenterPluginPkgMgrCtrl:ImportClick()
  if self.define.isLobby == ResourceCenterOpenFrom.FromLobby then
    local function OnClose(owid)
      GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").importMap = owid
      
      GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr"):_ImportClick()
    end
    
    ResourceCenterImportPluginPkg(nil, owid, nil, nil, OnClose, true)
  else
    self.importMap = GetInst("ResourceDataManager"):GetSelectMapInfo()
    self:_ImportClick()
  end
end

function ResourceCenterPluginPkgMgrCtrl:_ImportClick()
  self.IsExport = true
  self.allData = {}
  self.notHaveExport = {}
  self.haveExport = {}
  self.export = {}
  self.verOut = {}
  self.notVerOut = {}
  local allData, haveExport, needExport, verOut, notVerOut = self:FilterSelectData(true, function(data)
    return data.download ~= 0
  end)
  self.notVerOut = notVerOut
  if 0 < #verOut then
    self.allData = allData
    self.verOut = verOut
    self.export = notVerOut
    self.haveExport = haveExport
    self.notHaveExport = needExport
    self.view:PluginExport(verOut, #verOut, false)
  elseif 0 < #haveExport then
    self.allData = allData
    self.haveExport = haveExport
    self.notHaveExport = needExport
    self.verOut = verOut
    self.view:PluginExport(haveExport, #haveExport, true)
  else
    self.notHaveExport = needExport
    self.export = allData
    self:ExportMods()
  end
end

function ResourceCenterPluginPkgMgrCtrl:ExportCoverClick()
  self.export = self.notVerOut
  self:ExportMods()
end

function ResourceCenterPluginPkgMgrCtrl:ExportJumpBtClick()
  self.export = self.notHaveExport
  self:ExportMods()
end

function ResourceCenterPluginPkgMgrCtrl:ExportConfirmClick()
  if self.haveExport and #self.haveExport > 0 then
    self.view:PluginExport(self.haveExport, #self.haveExport, true)
  else
    self:ExportMods()
  end
end

function ResourceCenterPluginPkgMgrCtrl:ExportMods()
  self.view:HidePluginExport()
  if self.export == nil then
    self:CancelBtClick()
    return
  end
  local num = #self.export
  if num <= 0 then
    self:CancelBtClick()
    return
  end
  if self.notHaveExport and ResourceCenterPluginPkgIsBeyondPkgExport(#self.notHaveExport, self.importMap) then
    ShowGameTips(GetS(33195), 3)
    return
  end
  local curwid
  if self.define.isLobby == ResourceCenterOpenFrom.FromMap then
    if ClientCurGame and ClientCurGame:isInGame() and WorldMgr then
      curwid = WorldMgr:getWorldId()
    end
  else
    curwid = self.importMap
  end
  self.exportAlert = false
  self:CancelBtClick()
  local pluginInfo
  if curwid and self.export ~= nil and 0 < num then
    local serverTime = getServerTime()
    for index, value in ipairs(self.export) do
      if value and value.uuid then
        ModMgr:modifyModTimeStamp(value.uuid, value.rootDir, serverTime)
        ModMgr:copyModFromLibraryToWorld(value.uuid, curwid)
        local pluginNum = ModMgr:getModNumByUUID(value.uuid)
        if index == 1 then
          pluginInfo = value.uuid .. "_" .. tostring(pluginNum)
        else
          pluginInfo = pluginInfo .. "," .. value.uuid .. "_" .. tostring(pluginNum)
        end
      end
    end
    ImportPluginPkgReport(num, pluginInfo)
  end
  ResourceCenterPluginPkgEnterGame(33153, true, self.importMap)
end

function ResourceCenterPluginPkgMgrCtrl:UploadClick()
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
  self.view:PluginUpload(datas, #datas)
end

function ResourceCenterPluginPkgMgrCtrl:DownloadClick()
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

function ResourceCenterPluginPkgMgrCtrl:CancelUpLoadClick()
  local datas = self:FilterSelectData(false, function(data)
    return data.state == 3 and data.download ~= 0
  end)
  for index, value in ipairs(datas) do
    self:_CancelUpload(value)
  end
end

function ResourceCenterPluginPkgMgrCtrl:_CancelUpload(value, refresh, callback)
  local message = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(value.uuid)
  if message and message.id then
    GetInst("ResourceService"):CancelUploadPluginPackageTask(message.id, value.uuid, function(error, id)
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

function ResourceCenterPluginPkgMgrCtrl:TrashClick()
  local datas = self:FilterSelectData(false, function(data)
    if self.model:IsTotal() then
      return data.download ~= 0 and (data.state ~= 3 and data.state ~= 4 or data.state2 == PluginPackageFlag.BAN)
    else
      return data.download ~= 0
    end
  end)
  if self.model:IsTotal() then
    self:MessageSet(GetS(33150), GetS(33151), function(btn)
      if btn == "left" then
      end
      if btn == "right" then
        for index, value in ipairs(datas) do
          if value and value.uuid and value.rootDir then
            if value.type == PluginPackageType.OFFICAL then
              ModMgr:restoreOfficalMod(value.uuid)
            elseif value.state2 == PluginPackageFlag.BAN then
              if value.state == PluginPackageFlag.PUBLISHED then
                ShowGameTips(GetS(33229), 3)
              else
                local dir = value.rootDir
                
                local function callback()
                  ModMgr:requestDeleteModByPath(dir)
                  ModMgr:updateModList(true)
                  GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").model:GetData()
                  GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr"):RefreshCurPage(true)
                end
                
                if value.state == PluginPackageFlag.UPLOADED then
                  self:_CancelUpload(value, false, callback)
                end
              end
            else
              ModMgr:requestDeleteModByPath(value.rootDir)
            end
          end
        end
        ModMgr:updateModList(true)
        self.model:GetData()
        self:RefreshCurPage(true)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
          libraryId = RES_MODEL_CLASS + 1,
          page = 2,
          firstClassify = 10
        })
      end
    end)
  else
    self:MessageSet(GetS(33150), GetS(33152), function(btn)
      if btn == "left" then
      end
      if btn == "right" then
        for index, value in ipairs(datas) do
          if value and value.uuid and value.rootDir then
            local uuid = value.uuid
            ModMgr:requestDeleteModByPath(value.rootDir)
            if self.define.isLobby ~= ResourceCenterOpenFrom.FromMap and ClientCurGame and not ClientCurGame:isInGame() then
              ModMgr:deleteCurrMapModByUUID(uuid)
            end
          end
        end
        if self.define.isLobby ~= ResourceCenterOpenFrom.FromMap and ClientCurGame and not ClientCurGame:isInGame() then
          self.model:GetData()
          self:RefreshCurPage(true)
        else
          ResourceCenterPluginPkgEnterGame(33186, true, self.importMap)
        end
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
          libraryId = MAP_MODEL_CLASS + 1,
          page = 2,
          firstClassify = 10
        })
      end
    end)
  end
end

function ResourceCenterPluginPkgMgrCtrl:RefrsehClick()
  local datas = self:FilterSelectData(false, function(data)
    return data.download ~= 0 and data.state == PluginPackageType.OFFICIAL
  end)
  self:MessageSet(GetS(33150), GetS(33151), function(btn)
    if btn == "left" then
    end
    if btn == "right" then
      for index, value in ipairs(datas) do
        if value and value.uuid and value.rootDir then
          ModMgr:requestDeleteModByPath(value.rootDir)
          if value.type == PluginPackageType.OFFICAL then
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

function ResourceCenterPluginPkgMgrCtrl:ForbiddenClick()
  local datas = self:FilterSelectData()
  for index, value in ipairs(datas) do
    if value and value.uuid then
      modData = ModMgr:getMapModByUUID(value.uuid)
      modData:resetEnableFlag(false)
      self.model:ChangeModEnable(value.uuid, false)
    end
  end
  ResourceCenterPluginPkgEnterGame(33188, true, self.importMap)
end

function ResourceCenterPluginPkgMgrCtrl:ActiveClick()
  local haveBan = false
  local datas = self:FilterSelectData(false, function(data)
    if data.state2 == PluginPackageFlag.BAN then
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
  ResourceCenterPluginPkgEnterGame(33187, true, self.importMap)
end

function ResourceCenterPluginPkgMgrCtrl:CreateClick()
  local gameEventType = 1
  self:EmptyClick(gameEventType)
end

function ResourceCenterPluginPkgMgrCtrl:SynClick()
  self.synAllData = {}
  self.Syn = {}
  self.synUpload = {}
  self.haveSyn = {}
  self.IsSyn = true
  local datas = self:FilterSelectData(false)
  print("my_debug...num:" .. #datas)
  local haveSyn = {}
  local synUpload = {}
  local syn = {}
  for index, value in ipairs(datas) do
    if value.uuid then
      if self.model:IsSyn(value.uuid) == true then
        table.insert(haveSyn, value)
      end
      if value.state == PluginPackageFlag.UPLOADED or value.state == PluginPackageFlag.PUBLISHED then
        table.insert(synUpload, value)
      end
    end
  end
  self.synAllData = datas
  self.synUpload = synUpload
  self.haveSyn = haveSyn
  self:PluginCoverSyn()
end

function ResourceCenterPluginPkgMgrCtrl:PluginCoverSyn()
  if #self.haveSyn > 0 then
    self.view:PluginSyn(self.haveSyn, #self.haveSyn, false)
  else
    self.syn = self.synAllData
    self:PluginSynUpload()
  end
end

function ResourceCenterPluginPkgMgrCtrl:PluginSynUpload()
  if #self.synUpload > 0 then
    self.view:PluginSyn(self.synUpload, #self.synUpload, true)
  else
    self:PluginSyn()
  end
end

function ResourceCenterPluginPkgMgrCtrl:PluginSyn()
  self.view:HidePluginSyn()
  local curwid = WorldMgr:getWorldId()
  local serverTime = getServerTime()
  if curwid and self.syn and #self.syn > 0 then
    for index, value in ipairs(self.syn) do
      if value and value.uuid then
        ModMgr:modifyModTimeStamp(value.uuid, value.rootDir, serverTime)
        ModMgr:copyModFromWroldToLibrary(value.uuid, curwid)
        local uuid = value.uuid
        local modData = ModMgr:findModFromLibrary(uuid)
        local modDesc = ModMgr:getModDescByUUID(uuid)
        if modData and modDesc then
          ModEditorMgr:requestEditMod(modDesc, modData)
          self:PackDeveloperModPacket(uuid)
          ModEditorMgr:onleaveEditCurrentMod()
        end
      end
    end
    self:UploadData(self.synUpload)
    ModMgr:updateModList(true)
  end
  self:CancelBtClick()
end

function ResourceCenterPluginPkgMgrCtrl:PackDeveloperModPacket(uuidStr)
  if not SSMainManager then
    print("SS ERROR! pack developer mod packet failed\239\188\129 SSMainManager is nil\239\188\129")
    return
  end
  SSMainManager:SyncToGlobal(uuidStr)
end

function ResourceCenterPluginPkgMgrCtrl:SynCoverClick()
  self.syn = self.synAllData
  self:PluginSynUpload()
end

function ResourceCenterPluginPkgMgrCtrl:SynCancelBtClick()
  self.view:HidePluginSyn()
end

function ResourceCenterPluginPkgMgrCtrl:SynBtClick()
  self.synUpload = {}
  self:PluginSyn()
end

function ResourceCenterPluginPkgMgrCtrl:SynUploadClick()
  self:PluginSyn()
end

function ResourceCenterPluginPkgMgrCtrl:PluginSynItemMove()
  if this then
    local id = this:GetParentFrame():GetClientUserData(0)
    if id then
      local uuid = this:GetParentFrame():GetClientString() or ""
      local data1 = ModMgr:getModDescByUUID(uuid) or {}
      local data2 = ModMgr:getMapModDescByUUID(uuid) or {}
      local type = self.IsExport and "Export" or "Syn"
      self.view:TipsShow(id, data1.timeStamp, data2.timeStamp, type)
    end
  end
end

function ResourceCenterPluginPkgMgrCtrl:PluginSynItemMoveFinished()
  if this then
    local id = this:GetParentFrame():GetClientUserData(0)
    if id then
      local type = self.IsExport and "Export" or "Syn"
      self.view:TipsHide(id, type)
    end
  end
end

function ResourceCenterPluginPkgMgrCtrl:IsBeyondPkgExport(num)
  local mapCount = ModMgr:getMapModCount() - 1
  if num > self.define.MaxExport - mapCount then
    return true
  end
  return false
end

function ResourceCenterPluginPkgMgrCtrl:UnCheckBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local tid = self:GetTrueId(id)
  local pos = self:GetItemPos(id)
  self.model:SelectAddId(tid)
  self.view:ItemCheck(id)
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  if self.model:AddBtCheckNum(data) then
    self:ShowBts()
  end
end

function ResourceCenterPluginPkgMgrCtrl:CheckBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local tid = self:GetTrueId(id)
  local pos = self:GetItemPos(id)
  self.model:CancelSelect(tid)
  self.view:ItemUnCheck(id)
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  if self.model:ReduceBtCheckNum(data) then
    self:ShowBts()
  end
end

function ResourceCenterPluginPkgMgrCtrl:CancelBtClick()
  self.view:CancelBtClick()
  self.IsManage = false
  self.IsSyn = false
  self.IsExport = false
  self.model:ClearSelect()
end

function ResourceCenterPluginPkgMgrCtrl:SelectAllBtClick()
  local datas = self.model:FilterData(self.model:GetCurSelectType() or 1)
  for index, value in ipairs(datas) do
    if value.uuid then
      self.model:SelectAddId(value.uuid)
      self.model:AddBtCheckNum(value)
    end
  end
  self:UpdateItemCheckState(datas)
  self:ShowBts()
end

function ResourceCenterPluginPkgMgrCtrl:ManageBtClick()
  if ClientCurGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3738))
    return
  end
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      ShowGameTips(GetS(3738))
      return true
    end
  end
  self.view:ManageBtClick()
  self.IsManage = true
  self:ShowBts()
end

function ResourceCenterPluginPkgMgrCtrl:OnFocusLost()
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

function ResourceCenterPluginPkgMgrCtrl:OnFocusGained()
  self.view:SetDelBtnState(true)
end

function ResourceCenterPluginPkgMgrCtrl:OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:UpdateSearchInput()
end

function ResourceCenterPluginPkgMgrCtrl:SearchInputBtn_OnClick()
  self:UpdateSearchInput()
end

function ResourceCenterPluginPkgMgrCtrl:UpdateSearchInput()
  local text = self.view:GetSearchInputText()
  if text == nil or text == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  if not isPureNumber(text) and DefMgr:checkFilterString(text) then
    ShowGameTipsWithoutFilter(GetS(9200101), 3)
    getglobal("ResourceCenterPluginPkgMgrTopSearchEdit"):Clear()
    return
  end
  self.IsSearch = true
  local datas = self.model:FilterName(text)
  self.model:SetPage(1)
  self:UpdatePage(datas)
end

function ResourceCenterPluginPkgMgrCtrl:DelBtnClick()
  getglobal("ResourceCenterPluginPkgMgrTopSearchEdit"):Clear()
  self:SelectItemClick(self.model:GetCurSelectType())
  self.view:SetDelBtnState(false)
end

function ResourceCenterPluginPkgMgrCtrl:SelectClick()
  self.view:UpdateSelectContent(self.model:GetCurSelectType())
end

function ResourceCenterPluginPkgMgrCtrl:SelectItemClick(id, force)
  if this ~= nil and not id then
    id = this:GetClientID()
  end
  self.IsSearch = false
  self.model:SetCurSelectType(id)
  if self.view:UpdateSelectTop(id) == true then
    self.view:UpdateSelectContent(id, true)
    local datas = self.model:FilterData(id, true)
    self.model:SetPage(1)
    self:UpdatePage(datas)
  end
end

function ResourceCenterPluginPkgMgrCtrl:SelectItemEnter()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  if id ~= self.model:GetCurSelectType() then
    self.view:SelectLeave(self.model:GetCurSelectType())
  end
  self.view:SelectEnter(id)
end

function ResourceCenterPluginPkgMgrCtrl:SelectItemLeave()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  self.view:SelectLeave(id)
end

function ResourceCenterPluginPkgMgrCtrl:GetPageNum()
  local pageNum = self.model:IsTotal() and self.define.pageNum or self.define.pageNum - 1
  return pageNum or 8
end

function ResourceCenterPluginPkgMgrCtrl:GetTrueId(id)
  if self.model:IsTotal() == false then
    id = id - 1
  end
  local pos = self:GetPageNum() * (self.model:GetPage() - 1) + id
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  return data.uuid
end

function ResourceCenterPluginPkgMgrCtrl:GetDataToItemId(id)
  if self.model:IsTotal() == false then
    id = id - 1
  end
  local pos = self:GetPageNum() * (self.model:GetPage() - 1) + id
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  return data
end

function ResourceCenterPluginPkgMgrCtrl:GetItemPos(id)
  local pos = self:GetPageNum() * (self.model:GetPage() - 1) + id
  if self.model:IsTotal() == false then
    pos = pos - 1
  end
  return pos
end

function ResourceCenterPluginPkgMgrCtrl:GetMaxPage()
  local pageNum = self:GetPageNum()
  local curTypeDataSize = self.model:GetCurTypeItemNum()
  local maxPage = math.ceil(curTypeDataSize / pageNum)
  if maxPage == 0 then
    maxPage = 1
  end
  return maxPage
end

function ResourceCenterPluginPkgMgrCtrl:LeftBtClick()
  local page = self.model:GetPage()
  if page == 1 then
    return
  end
  page = page - 1
  if page < 1 then
    page = 1
  end
  self.model:SetPage(page)
  local datas = self.model:FilterData(self.model:GetCurSelectType() or 1) or {}
  self:UpdatePage(datas)
end

function ResourceCenterPluginPkgMgrCtrl:RightBtClick()
  local page = self.model:GetPage()
  local maxPage = self:GetMaxPage()
  if page == maxPage then
    return
  end
  page = page + 1
  if maxPage < page then
    page = maxPage
  end
  self.model:SetPage(page)
  local datas = self.model:FilterData(self.model:GetCurSelectType() or 1) or {}
  self:UpdatePage(datas)
end

function ResourceCenterPluginPkgMgrCtrl:UpdateItemCheckState(datas)
  if datas == nil then
    datas = self.model:FilterData(self.model:GetCurSelectType() or 1) or {}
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

function ResourceCenterPluginPkgMgrCtrl:Refresh(param)
  if param and type(param) == "table" then
    self.model:SetIncomingParam(param)
  end
  self.define.isLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  self.IsSearch = false
  self.model:SetPage(1)
  self.model:GetData()
  self:SelectItemClick(1, true)
  self:CancelBtClick()
  if self.model:IsTotal() == false then
    local IsBeyond = ModMgr:IsCurrentBlockBeyondLimit()
    if IsBeyond and self.exportAlert == false then
      self.exportAlert = true
      MessageBox(4, GetS(33155), function(btn)
      end)
    end
  end
  if self.define.isLobby ~= ResourceCenterOpenFrom.FromMap then
    self.define.StateHandleBt[7] = {
      7,
      8,
      5
    }
  else
    self.define.StateHandleBt[7] = {
      7,
      8,
      5,
      9
    }
  end
  self.importMap = nil
end

function ResourceCenterPluginPkgMgrCtrl:MessageSet(text1, text2, callback)
  self.view:SetMessageText1(text1)
  self.view:SetMessageText2(text2)
  self.callback = callback
  self.view:MessageBoxShow()
end

function ResourceCenterPluginPkgMgrCtrl:MessageCancelOnClick()
  if self.callback then
    self.callback("left")
  end
  self.view:MessageBoxHide()
end

function ResourceCenterPluginPkgMgrCtrl:MessageOkOnClick()
  if self.callback then
    self.callback("right")
  end
  self.view:MessageBoxHide()
end

function ResourceCenterPluginPkgMgrCtrl:ShowBts()
  if self.model:IsTotal() then
    self.view:ShowBts(self.model:HandleBtState())
  elseif self.model:GetSelectNum() > 0 then
    if self.define.isLobby ~= ResourceCenterOpenFrom.FromMap then
      self.view:ShowBts({
        0,
        0,
        0,
        0,
        1,
        0,
        1,
        1,
        0
      })
    else
      self.view:ShowBts({
        0,
        0,
        0,
        0,
        1,
        0,
        1,
        1,
        1
      })
    end
  else
    self.view:ShowBts({
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0
    })
  end
end

function ResourceCenterPluginPkgMgrCtrl:FilterSelectData(export, filter)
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
        local curVersion = GetClientInfo():GetClientVersion()
        if data.apiVersion == nil or curVersion < data.apiVersion then
          table.insert(timeOut, data)
        elseif export then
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

function ResourceCenterPluginPkgMgrCtrl:PluginClick()
  if ClientCurGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3738))
    return
  end
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      ShowGameTips(GetS(3738))
      return true
    end
  end
  local id = this:GetParentFrame():GetClientID()
  local data = self:GetDataToItemId(id)
  if data.uuid and self.InQueue[data.uuid] == true then
    return
  end
  if data.state2 == PluginPackageFlag.BAN then
    ShowGameTips(GetS(33215))
    return
  end
  self.editId = data.uuid
  if data.download ~= 0 and data.uuid then
    local curVersion = GetClientInfo():GetClientVersion()
    if data.apiVersion == nil or curVersion < data.apiVersion then
      ShowGameTips(GetS(33170), 3)
      return
    end
    local modData, modDesc
    if self.model:IsTotal() then
      modData = ModMgr:findModFromLibrary(data.uuid)
      modDesc = ModMgr:getModDescByUUID(data.uuid)
    else
      modData = ModMgr:getMapModByUUID(data.uuid)
      modDesc = ModMgr:getMapModDescByUUID(data.uuid)
    end
    if modData and modDesc then
      if not modData:getEnableFlag() then
        ShowGameTips(GetS(33210), 3)
        return
      end
      local IsBeyond
      ModEditorMgr:requestEditMod(modDesc, modData)
      if self.model:IsTotal() == false then
        IsBeyond = modData:getIsBlockIdBeyond()
      end
      local param = {
        pkgData = modData,
        enterType = 3,
        pkgDesc = modDesc,
        isTotal = self.model:IsTotal(),
        pkgOwnerType = data.type,
        pkgState = data.state,
        IsBeyond = IsBeyond,
        from = "PkgMgr"
      }
      SceneEditorUIInterface:OpenUI("ModsLibPkg", "miniui/miniworld/ugc_modsLib", "ModsLibPkgAutoGen", param)
    end
  else
    MessageBox(5, GetS(33140), function(btn)
      if btn == "left" and data.uuid then
        table.insert(self.downloadQueue, data)
        self.InQueue[data.uuid] = true
        self:StartDownLoad()
      end
      if btn == "right" then
      end
    end)
  end
end

function ResourceCenterPluginPkgMgrCtrl:EmptyClick(gameEventType)
  if self.define.isLobby == ResourceCenterOpenFrom.FromArchive then
    ShowGameTips(GetS(36002))
    return
  end
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3738))
    return
  end
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      ShowGameTips(GetS(3738))
      return true
    end
  end
  if CurWorld and CurWorld:isCreativeMode() then
    ShowGameTips(GetS(36003))
    return
  end
  local uuid = ModMgr:getMapDefaultModUUID()
  local modData, modDesc
  modData = ModMgr:getMapModByUUID(uuid)
  modDesc = ModMgr:getMapModDescByUUID(uuid)
  if modData and modDesc then
    ModEditorMgr:requestEditMod(modDesc, modData)
    local tmpPkgPluginIsAdded = GetInst("ModsLibPkgManager"):LoadTmpIsAddPluginFinished()
    local param = {enterType = 1}
    if tmpPkgPluginIsAdded then
      param.enterType = 2
    end
    SceneEditorUIInterface:OpenUI("ModsLibPkg", "miniui/miniworld/ugc_modsLib", "ModsLibPkgAutoGen", param)
  end
end

function ResourceCenterPluginPkgMgrCtrl:RefreshCurPage(needUpdate)
  local datas
  if self.IsSearch then
    datas = self.model:GetSearchData()
  else
    datas = self.model:FilterData(self.model:GetCurSelectType() or 1, needUpdate) or {}
  end
  self:UpdatePage(datas)
end

function ResourceCenterPluginPkgMgrCtrl:UpdatePage(datas)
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

function ResourceCenterPluginPkgMgrCtrl:EditRefresh()
  self.model:RefreshCurPageData(self.editId)
  self:RefreshCurPage()
end

function ResourceCenterPluginPkgMgrCtrl:Reset()
  self:CancelBtClick()
end

function PluginsExportContentBottomListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:UpdatePartCell(tableView, index + 1, "Export")
end

function PluginsExportContentBottomListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:GetPartCellCount()
end

function PluginsExportContentBottomListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:ExportGetPartCellSize(index)
end

function PluginsExportContentBottomListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResourceCenterPluginPkgMgrCtrl:DealTipsOnClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(3838),
    textContent = GetS(16137)
  })
end

function ResourceCenterPluginPkgMgrCtrl:UploadConfirmClick()
  if not self.UploadConfireUITransferData or not next(self.UploadConfireUITransferData) then
    self.view:HideUploadExport()
    self:UploadData(self.uploadData)
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface then
      cInterface:SubmibTaskFinish(TaskTypeEnum.Type3, {modType = 2})
    end
  else
    local uuid = self.UploadConfireUITransferData.id
    local isPublished = self.UploadConfireUITransferData.is_published
    self.view:HideUploadExport()
    GetInst("ModsLibPkgManager"):UploadConfirm(uuid, isPublished)
    self.UploadConfireUITransferData = {}
  end
end

function ResourceCenterPluginPkgMgrCtrl:UploadData(datas)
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

function PluginsUploadContentBottomListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:UpdatePartCell(tableView, index + 1, "Upload")
end

function PluginsUploadContentBottomListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:GetPartCellCount()
end

function PluginsUploadContentBottomListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:UploadGetPartCellSize(index)
end

function PluginsUploadContentBottomListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResourceCenterPluginPkgMgrCtrl:AgreentBtOnClick()
  self.view:AgreentBtOnClick()
end

function ResourceCenterPluginPkgMgrCtrl:StartUpLoad()
  if self.currentUpload == false then
    self:StartOneUploadTask()
  end
end

function ResourceCenterPluginPkgMgrCtrl:StartOneUploadTask()
  local data = self.uploadQueue[1]
  if data == nil then
    self.currentUpload = false
    return
  end
  self.currentUpload = true
  local modData = ModMgr:findModFromLibrary(data.uuid)
  local fileName = modData:getModDirTolua()
  GetInst("ResourceService"):ReqPreUploadCdnUrlForPluginPackage(fileName, {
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

function ResourceCenterPluginPkgMgrCtrl:UploadCompleteCallBack(error, transdata, progress)
  local state = 0
  local id = transdata.uuid
  if error == 0 then
    state = self.define.NetState.sucess
    ShowGameTips(GetS(33208), 3)
    if transdata.state == PluginPackageFlag.PUBLISHED then
      MessageBox(31, GetS(33190), function(btn)
        if btn == "left" then
        elseif btn == "right" then
          GetInst("ResourceService"):UpdatePluginPackageShopItemResource(id)
        end
      end, nil, nil, nil, true)
    end
  elseif error == PluginPackageErrorCode.UPLOADING_PROGRESS then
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

function ResourceCenterPluginPkgMgrCtrl:UploadOneData(id, transdata)
  if id == nil then
    return
  end
  self.UploadConfireUITransferData = transdata
  local data = self.model:InitOneData(id)
  local datas = {data}
  self.uploadData = datas
  self.view:PluginUpload(datas, 1)
end

function ResourceCenterPluginPkgMgrCtrl:StartDownLoad()
  if self.currentDownload == false then
    self:StartOneDownloadTask()
  end
end

function ResourceCenterPluginPkgMgrCtrl:StartOneDownloadTask()
  local data = self.downloadQueue[1]
  self.currentDownload = true
  if data == nil then
    self.currentDownload = false
    return
  end
  local message = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(data.uuid)
  if message then
    GetInst("ResourceService"):reqDownLoadOnePluginPackageRes(message, data.uuid, function(error, data, progress)
      self:DownloadCompleteCallBack(error, data, progress)
    end)
    if self.model:RefreshOneData(data.uuid, self.define.ReType.download, self.define.NetState.doing) then
      self:RefreshCurPage()
    end
  else
    self:StartNextTask(data.uuid)
  end
end

function ResourceCenterPluginPkgMgrCtrl:DownloadCompleteCallBack(error, id, progress)
  local state = 0
  if error == 0 then
    state = self.define.NetState.sucess
  elseif error == PluginPackageErrorCode.UPLOADING_PROGRESS then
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

function ResourceCenterPluginPkgMgrCtrl:StartNextTask(id)
  table.remove(self.downloadQueue, 1)
  self.InQueue[id] = false
  self:StartOneDownloadTask()
end

function PluginsSynContentBottomListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:UpdatePartCell(tableView, index + 1, "Syn")
end

function PluginsSynContentBottomListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:GetPartCellCount()
end

function PluginsSynContentBottomListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").view:SynGetPartCellSize(index)
end

function PluginsSynContentBottomListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
