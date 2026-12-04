local ResourceCenterSoundLibCtrl = Class("ResourceCenterSoundLibCtrl", ClassList.UIBaseCtrl)

function ResourceCenterSoundLibCtrl:Create(param)
  return ClassList.ResourceCenterSoundLibCtrl.new(param)
end

function ResourceCenterSoundLibCtrl:Init(param)
  self.define.LabelIds = {
    GetS(33133),
    GetS(33133),
    GetS(33136),
    GetS(33137),
    GetS(33138),
    GetS(3635)
  }
  self.define.PluginState = {
    "\229\133\168\233\131\168",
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
    GetS(120111),
    GetS(120112)
  }
  self.define.SelectContentNum = 6
  self.define.HandleBtNum = 9
  self.define.HandleBtNames = {
    "ResourceCenterSoundLibFooterHandleAreaBtsTrash"
  }
  self.define.HandelClickName = {"TrashClick"}
  self.define.BtOffset = 20
  self.define.BtWidth = 150
  self.define.BtSpace = 10
  self.define.BtNum = 1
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
  self.define.PlayState = {
    STOP = 0,
    PLAY = 1,
    PAUSE = 2,
    DOWNLOAD = 3
  }
  self.define.MaxExport = 15
  self.exportAlert = false
  self.IsExport = false
  self.IsSyn = false
  self.UploadConfireUITransferData = {}
  self.define.isLobby = true
  self.define.pageSize = 8
  self.define.playingMusicUUID = nil
  self.define.playingMidiStatus = 0
  self.define.playingMidiCurTime = 0
  self.define.playingMidiTotalTime = 0
  self.define.isMovePlayBar = false
  self.define.isLockMidi = false
  self.define.reportMidiOpen = false
  self.define.reportDragMusicUUID = nil
  self:AddGameEvent()
end

function ResourceCenterSoundLibCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PlaySoundFinish, function(context)
    NewEventBridgeOldEvent(GameEventType.PlaySoundFinish, context)
    arg1 = GameEventType.PlaySoundFinish
    self:OnEvent()
  end)
end

function ResourceCenterSoundLibCtrl:OnEvent()
  local ge = GameEventQue:getCurEvent()
  if ge and arg1 == "GE_PLAY_SOUND_FINISH" then
    self:OnRecvSoundFinish()
  end
end

function ResourceCenterSoundLibCtrl:Refresh(param)
  local isLockMidi = false
  if type(param) == "table" and param.IsTotal ~= nil then
    self.model:SetIncomingParam(param)
  end
  local parameter = self.model:GetIncomingParam()
  if parameter then
    isLockMidi = parameter.isLockMidi
  end
  self:SetLockMidiType(isLockMidi)
  if not ResourceCenterSoundLibIsOpen() then
    self.model:SetCurSelectType(2)
  end
  self.view:ShowTabSelectBtn()
  self.view:SetShowPlayBar(false)
  self.define.reportMidiOpen = false
  self.define.isLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  self.IsSearch = false
  self.model:SetPage(1)
  self:SelectItemClick(self.model:GetCurSelectType(), true)
  self:CancelBtClick()
  self:RefreshList()
end

function ResourceCenterSoundLibCtrl:Start()
  self.view.root:setUpdateTime(1)
end

function ResourceCenterSoundLibCtrl:SetLockMidiType(isLockMidi)
  self.define.isLockMidi = isLockMidi
  if self.define.isLockMidi then
    self.model:SetCurSelectType(2)
  else
    self.model:SetCurSelectType(1)
  end
  self.view:UpdateSelectContent(self.model:GetCurSelectType(), true)
end

function ResourceCenterSoundLibCtrl:RefreshList()
  self:RefreshCurPage(true)
end

function ResourceCenterSoundLibCtrl:RefreshCustomAudioList()
  self:RefreshList()
end

function ResourceCenterSoundLibCtrl:HandleBtClick()
  local id = this:GetClientID()
  local name = self.define.HandelClickName[id]
  if name then
    self[name](self)
  end
end

function ResourceCenterSoundLibCtrl:ResourceCenterTabAudioClicked()
  if not ResourceCenterSoundLibIsOpen() then
    ShowGameTipsWithoutFilter(GetS(3460))
    return
  end
  self:SelectItemClick(1)
end

function ResourceCenterSoundLibCtrl:ResourceCenterTabMidiClicked()
  self:SelectItemClick(2)
end

function ResourceCenterSoundLibCtrl:ExportCoverClick()
  self.export = self.notVerOut
  self:ExportMods()
end

function ResourceCenterSoundLibCtrl:ExportJumpBtClick()
  self.export = self.notHaveExport
  self:ExportMods()
end

function ResourceCenterSoundLibCtrl:ExportConfirmClick()
  if self.haveExport and #self.haveExport > 0 then
    self.view:PluginExport(self.haveExport, #self.haveExport, true)
  else
    self:ExportMods()
  end
end

function ResourceCenterSoundLibCtrl:ExportMods()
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

function ResourceCenterSoundLibCtrl:_CancelUpload(value, refresh, callback)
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

function ResourceCenterSoundLibCtrl:TrashClick()
  self:MessageSet(GetS(16168), GetS(33152), function(btn)
    if btn == "left" then
      self:CancelBtClick()
      self:RefreshList()
    end
    if btn == "right" then
      local list = {}
      local filenameTab = {}
      local isMidi = self.model:IsCurrMidiType()
      local data = self.model:SelectData()
      local itemv
      for uuid, val in pairs(data) do
        if isMidi then
          itemv = GetInst("ResourceDataManager"):GetMidiItemById(uuid)
        else
          itemv = GetInst("ResourceDataManager"):GetCustomAudioItemById(uuid)
        end
        if val then
          table.insert(list, uuid)
          table.insert(filenameTab, GetInst("ResourceDataManager"):GetAudioFileName(itemv, isMidi))
        end
      end
      if 0 < #list then
        for k, v in ipairs(list) do
          if v == self.define.playingMusicUUID then
            self:StopCustomAudio()
            self.define.playingMusicUUID = nil
            self.define.playingMidiStatus = 0
            self.define.playingMidiCurTime = 0
            self.define.playingMidiTotalTime = 0
          end
        end
        if isMidi then
          GetInst("ResourceDataManager"):DeleteMidiList(list, function(successNum)
            if successNum and 0 < successNum then
              self:RefreshList()
              local fpath
              for k, v in ipairs(filenameTab) do
                fpath = GetInst("ResourceDataManager"):GetMidiPathById(v)
                if fpath and GetInst("ResourceDataManager"):IsAudioFileExist(fpath) then
                  gFunc_deleteStdioFile(fpath)
                end
              end
            end
          end)
        else
          GetInst("ResourceDataManager"):DeleteCustomAudioList(list, function(successNum)
            if successNum and 0 < successNum then
              self:RefreshList()
              local fpath
              for k, v in ipairs(filenameTab) do
                fpath = GetInst("ResourceDataManager"):GetCustomAudioPathById(v)
                if fpath and GetInst("ResourceDataManager"):IsAudioFileExist(fpath) then
                  gFunc_deleteStdioFile(fpath)
                end
              end
            end
          end)
        end
      end
      self:CancelBtClick()
    end
  end)
end

function ResourceCenterSoundLibCtrl:CreateClick()
  local gameEventType = 1
  self:EmptyClick(gameEventType)
end

function ResourceCenterSoundLibCtrl:PluginCoverSyn()
  if #self.haveSyn > 0 then
    self.view:PluginSyn(self.haveSyn, #self.haveSyn, false)
  else
    self.syn = self.synAllData
    self:PluginSynUpload()
  end
end

function ResourceCenterSoundLibCtrl:PluginSynUpload()
  if #self.synUpload > 0 then
    self.view:PluginSyn(self.synUpload, #self.synUpload, true)
  else
    self:PluginSyn()
  end
end

function ResourceCenterSoundLibCtrl:PluginSyn()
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

function ResourceCenterSoundLibCtrl:PackDeveloperModPacket(uuidStr)
  if not SSMainManager then
    print("SS ERROR! pack developer mod packet failed\239\188\129 SSMainManager is nil\239\188\129")
    return
  end
  SSMainManager:SyncToGlobal(uuidStr)
end

function ResourceCenterSoundLibCtrl:SynCoverClick()
  self.syn = self.synAllData
  self:PluginSynUpload()
end

function ResourceCenterSoundLibCtrl:SynCancelBtClick()
  self.view:HidePluginSyn()
end

function ResourceCenterSoundLibCtrl:SynBtClick()
  self.synUpload = {}
  self:PluginSyn()
end

function ResourceCenterSoundLibCtrl:SynUploadClick()
  self:PluginSyn()
end

function ResourceCenterSoundLibCtrl:PluginSynItemMove()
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

function ResourceCenterSoundLibCtrl:PluginSynItemMoveFinished()
  if this then
    local id = this:GetParentFrame():GetClientUserData(0)
    if id then
      local type = self.IsExport and "Export" or "Syn"
      self.view:TipsHide(id, type)
    end
  end
end

function ResourceCenterSoundLibCtrl:IsBeyondPkgExport(num)
  local mapCount = ModMgr:getMapModCount() - 1
  if num > self.define.MaxExport - mapCount then
    return true
  end
  return false
end

function ResourceCenterSoundLibCtrl:UnCheckBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local tid = self:GetTrueId(id)
  local pos = self:GetItemPos(id)
  self.model:SelectAddId(tid)
  self.view:ItemCheck(id)
  self:ShowBts(self.model:GetSelectNum())
end

function ResourceCenterSoundLibCtrl:CheckBtClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local tid = self:GetTrueId(id)
  local pos = self:GetItemPos(id)
  self.model:CancelSelect(tid)
  self.view:ItemUnCheck(id)
  self:ShowBts(self.model:GetSelectNum())
end

function ResourceCenterSoundLibCtrl:CancelBtClick()
  self.view:CancelBtClick()
  self.IsManage = false
  self.IsSyn = false
  self.IsExport = false
  self.model:ClearSelect()
end

function ResourceCenterSoundLibCtrl:SelectAllBtClick()
  local datas = self.model:FilterData(self.model:GetCurSelectType() or 1)
  for index, value in ipairs(datas) do
    if value.uuid then
      self.model:SelectAddId(value.uuid)
    end
  end
  self:UpdateItemCheckState(datas)
  self:ShowBts(self.model:GetSelectNum())
end

function ResourceCenterSoundLibCtrl:ManageBtClick()
  self.view:ManageBtClick()
  self.view:SetShowPlayBar(false)
  if self.define.playingMusicUUID then
    local clientId = self:UUID2ClientId(self.define.playingMusicUUID)
    self:StopSound(clientId)
  end
  self.IsManage = true
  self:ShowBts(self.model:GetSelectNum())
end

function ResourceCenterSoundLibCtrl:OnFocusLost()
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

function ResourceCenterSoundLibCtrl:OnFocusGained()
  self.view:SetDelBtnState(true)
end

function ResourceCenterSoundLibCtrl:OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:UpdateSearchInput()
end

function ResourceCenterSoundLibCtrl:SearchInputBtn_OnClick()
  self:UpdateSearchInput()
end

function ResourceCenterSoundLibCtrl:UpdateSearchInput()
  local text = self.view:GetSearchInputText()
  if text == nil or text == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  if not isPureNumber(text) and DefMgr:checkFilterString(text) then
    ShowGameTipsWithoutFilter(GetS(9200101), 3)
    getglobal("ResourceCenterSoundLibTopSearchEdit"):Clear()
    return
  end
  self.IsSearch = true
  local datas = self.model:FilterName(text)
  self.model:SetPage(1)
  self:UpdatePage(datas)
end

function ResourceCenterSoundLibCtrl:DelBtnClick()
  getglobal("ResourceCenterSoundLibTopSearchEdit"):Clear()
  self:SelectItemClick(self.model:GetCurSelectType())
  self.view:SetDelBtnState(false)
end

function ResourceCenterSoundLibCtrl:SelectClick()
  if not self:canShowTypeList() then
    self.view:UpdateSelectContent(self.model:GetCurSelectType(), true)
    return
  end
  self.view:UpdateSelectContent(self.model:GetCurSelectType())
end

function ResourceCenterSoundLibCtrl:canShowTypeList()
  if self.define.isLockMidi then
    return false
  end
  if ResourceCenterSoundLibIsOpen() and ResourceCenterMidiIsOpen() then
    return true
  end
  return false
end

function ResourceCenterSoundLibCtrl:SelectItemClick(id, force)
  if this ~= nil and not id then
    id = this:GetClientID()
  end
  if self.model:GetCurSelectType() ~= id and self.define.playingMusicUUID then
    local clientId = self:UUID2ClientId(self.define.playingMusicUUID)
    self:StopSound(clientId)
  end
  self.IsSearch = false
  self.model:SetCurSelectType(id)
  self.view:UpdateTabSelectBtn(self.model:GetCurSelectType())
  if self.view:UpdateSelectTop(id) == true then
    self.view:UpdateSelectContent(id, true)
    local datas = self.model:FilterData(id, true)
    self.model:SetPage(1)
    self:UpdatePage(datas)
  end
  if not self.model:IsCurrMidiType() then
    self.view:SetShowPlayBar(false)
  end
  if not self.define.reportMidiOpen then
    standReportEvent("3403", "MIDI_LIBRARY_MAIN", "-", "view")
    self.define.reportMidiOpen = true
  end
end

function ResourceCenterSoundLibCtrl:SelectItemEnter()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  if id ~= self.model:GetCurSelectType() then
    self.view:SelectLeave(self.model:GetCurSelectType())
  end
  self.view:SelectEnter(id)
end

function ResourceCenterSoundLibCtrl:SelectItemLeave()
  local id = 1
  if this ~= nil then
    id = this:GetClientID()
  end
  self.view:SelectLeave(id)
end

function ResourceCenterSoundLibCtrl:GetPageSize()
  return self.define.pageSize - 1
end

function ResourceCenterSoundLibCtrl:GetTrueId(id)
  id = id - 1
  local pos = self:GetPageSize() * (self.model:GetPage() - 1) + id
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  return data.uuid
end

function ResourceCenterSoundLibCtrl:GetDataToItemId(id)
  if self.model:IsTotal() == false then
    id = id - 1
  end
  local pos = self:GetPageSize() * (self.model:GetPage() - 1) + id
  local data = self.model:GetItemDataToIndex(pos, self.IsSearch)
  return data
end

function ResourceCenterSoundLibCtrl:GetItemPos(id)
  local pos = self:GetPageSize() * (self.model:GetPage() - 1) + id
  if self.model:IsTotal() == false then
    pos = pos - 1
  end
  return pos
end

function ResourceCenterSoundLibCtrl:GetMaxPage()
  local pageNum = self:GetPageSize()
  local curTypeDataSize = self.model:GetCurTypeItemNum()
  local maxPage = math.ceil(curTypeDataSize / pageNum)
  if maxPage == 0 then
    maxPage = 1
  end
  return maxPage
end

function ResourceCenterSoundLibCtrl:LeftBtClick()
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

function ResourceCenterSoundLibCtrl:RightBtClick()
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

function ResourceCenterSoundLibCtrl:UpdateItemCheckState(datas)
  if datas == nil then
    datas = self.model:FilterData(self.model:GetCurSelectType() or 1) or {}
  end
  local index = (self.model:GetPage() - 1) * self:GetPageSize() + 1
  local start = self.model:IsTotal() and 2 or 2
  for i = start, self.define.pageSize do
    local data = datas[index]
    if data ~= nil then
      self.view:ShowCheckMask(i, self.model:IsSelect(data.uuid))
    end
    index = index + 1
  end
end

function ResourceCenterSoundLibCtrl:MessageSet(text1, text2, callback)
  self.view:SetMessageText1(text1)
  self.view:SetMessageText2(text2)
  self.callback = callback
  self.view:MessageBoxShow()
end

function ResourceCenterSoundLibCtrl:MessageCancelOnClick()
  if self.callback then
    self.callback("left")
  end
  self.view:MessageBoxHide()
end

function ResourceCenterSoundLibCtrl:MessageOkOnClick()
  if self.callback then
    self.callback("right")
  end
  self.view:MessageBoxHide()
end

function ResourceCenterSoundLibCtrl:ShowBts()
  self.view:ShowBts(self.model:GetSelectNum())
end

function ResourceCenterSoundLibCtrl:FilterSelectData(export, filter)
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

function ResourceCenterSoundLibCtrl:PluginClick()
end

function ResourceCenterSoundLibCtrl:EmptyClick(gameEventType)
  local resType = self.model:GetCurSelectType()
  if resType == 2 and not ResourceCenterMidiIsOpen() then
    ShowGameTipsWithoutFilter(GetS(3460))
    return
  end
  if self.define.playingMusicUUID then
    local clientId = self:UUID2ClientId(self.define.playingMusicUUID)
    self:StopSound(clientId)
  end
  GetInst("ResourceDataManager"):SelectUploadFile(function(retVal)
    if retVal == 0 then
      if IsUIFrameShown("ResourceCenterSoundLib") then
        ShowGameTipsWithoutFilter(GetS(16166))
      end
      if resType == 2 then
        GetInst("ResourceDataManager"):SetMidiCacheKey("midiguide", true)
      end
      self:RefreshList()
    end
  end, resType)
end

function ResourceCenterSoundLibCtrl:GetShowItemByIndex(index)
  local datas = self:GetShowData()
  if datas then
    return datas[index]
  end
  return nil
end

function ResourceCenterSoundLibCtrl:GetShowIndexByUUID(uuid)
  local list = self:GetShowData()
  for k, v in ipairs(list) do
    if v.uuid == uuid then
      return k
    end
  end
  return nil
end

function ResourceCenterSoundLibCtrl:GetShowItemByUUID(uuid)
  local datas = self:GetShowData()
  if datas then
    for k, v in ipairs(datas) do
      if v.uuid == uuid then
        return v
      end
    end
  end
  return nil
end

function ResourceCenterSoundLibCtrl:PlayBtnClick()
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  local page = self.model:GetPage()
  local index = self:PageClientId2ListIdx(page, id)
  local item = self:GetShowItemByIndex(index)
  if item then
    if self.define.playingMusicUUID then
      if self.model:IsCurrMidiType() and self.define.playingMusicUUID == item.uuid and self.define.playingMidiStatus == self.define.PlayState.PAUSE then
        self:ResumeSound(self.define.playingMusicUUID)
        self.view:SetShowPlayBar(true)
        return
      end
      local itemIdx = self:GetShowIndexByUUID(self.define.playingMusicUUID)
      if itemIdx then
        local clientId = self:ListIdx2ClientId(itemIdx)
        if clientId then
          self:StopSound(clientId)
        end
      end
    end
    local isMidi = self.model:IsCurrMidiType()
    local filename = GetInst("ResourceDataManager"):GetAudioFileName(item, isMidi)
    if self:IsAudioFileExist(filename) then
      self:PlayCustomAudio(item)
      self:OnPlaySuccess(item)
    else
      if GetInst("ResourceDataManager"):IsInCustomAudioDownloadQueue(item.uuid) then
        return
      end
      ShowGameTipsWithoutFilter(GetS(33355))
      self.define.playingMusicUUID = item.uuid
      self.define.playingMidiStatus = self.define.PlayState.DOWNLOAD
      self.define.isMovePlayBar = false
      self.view:SetPlayBtnView(id, true)
      GetInst("ResourceDataManager"):AddDownloadCustomAudioQueue(item.uuid, filename, function(userdata, val)
        if IsUIFrameShown("ResourceCenterSoundLib") and val == 0 and userdata and userdata.uuid == self.define.playingMusicUUID and item and self:IsAudioFileExist(filename) then
          self:PlayCustomAudio(item)
          self:OnPlaySuccess(item)
        end
      end, nil, isMidi)
    end
  end
end

function ResourceCenterSoundLibCtrl:OnPlaySuccess(item)
  local clientId = self:UUID2ClientId(item.uuid)
  if clientId then
    self.view:SetPlayBtnView(clientId, true)
  end
  self.define.playingMusicUUID = item.uuid
  self.define.playingMidiStatus = self.define.PlayState.PLAY
  self.define.isMovePlayBar = false
  if self.model:IsCurrMidiType() then
    self.view:SetShowPlayBar(true)
    self:RefreshBar()
  end
end

function ResourceCenterSoundLibCtrl:IsAudioFileExist(uuid)
  local path = GetInst("ResourceDataManager"):GetCustomAudioPathById(uuid)
  if path and gFunc_isFileExist(path) then
    return true
  end
  return false
end

function ResourceCenterSoundLibCtrl:StopBtnClick()
  if self.define.playingMusicUUID and self.model:IsCurrMidiType() and self.define.playingMidiStatus == self.define.PlayState.PLAY then
    self:PauseSound(self.define.playingMusicUUID)
    return
  end
  local id = this:GetParentFrame():GetParentFrame():GetClientID()
  self:StopSound(id)
end

function ResourceCenterSoundLibCtrl:StopSound(clientId)
  if clientId == nil then
    return
  end
  self:StopCustomAudio()
  self:refreshStopSoundView(clientId)
  if self.model:IsCurrMidiType() then
    self.view:SetShowPlayBar(false)
  end
end

function ResourceCenterSoundLibCtrl:PauseSound(uuid)
  if uuid == nil then
    return
  end
  if not self.model:IsCurrMidiType() then
    return
  end
  self:midiPause2dPrevew()
  self.define.playingMidiStatus = self.define.PlayState.PAUSE
  self.define.isMovePlayBar = false
  local itemIdx = self:GetShowIndexByUUID(uuid)
  if itemIdx then
    local clientId = self:ListIdx2ClientId(itemIdx)
    if clientId then
      self.view:SetPlayBtnView(clientId, false)
    end
    self:RefreshBar()
  end
end

function ResourceCenterSoundLibCtrl:ResumeSound(uuid)
  if uuid == nil then
    return
  end
  if not self.model:IsCurrMidiType() then
    return
  end
  self:midiResume2dPrevew()
  self.define.playingMidiStatus = self.define.PlayState.PLAY
  self.define.isMovePlayBar = false
  local itemIdx = self:GetShowIndexByUUID(uuid)
  if itemIdx then
    local clientId = self:ListIdx2ClientId(itemIdx)
    if clientId then
      self.view:SetPlayBtnView(clientId, true)
    end
    self:RefreshBar()
  end
end

function ResourceCenterSoundLibCtrl:refreshStopSoundView(clientId)
  self.view:SetPlayBtnView(clientId, false)
  self.define.playingMusicUUID = nil
  self.define.playingMidiStatus = 0
  self.define.playingMidiCurTime = 0
  self.define.playingMidiTotalTime = 0
end

function ResourceCenterSoundLibCtrl:OnRecvSoundFinish()
  if self.define.playingMusicUUID == nil then
    return
  end
  if not IsUIFrameShown("ResourceCenterSoundLib") then
    return
  end
  local itemIdx = self:GetShowIndexByUUID(self.define.playingMusicUUID)
  if itemIdx then
    local clientId = self:ListIdx2ClientId(itemIdx)
    if clientId then
      self:refreshStopSoundView(clientId)
    end
    self.define.playingMusicUUID = nil
    self.define.playingMidiStatus = 0
    self.define.playingMidiCurTime = 0
    self.define.playingMidiTotalTime = 0
    self.define.isMovePlayBar = false
  end
  self.view:SetShowPlayBar(false)
  GetMusicManager():SetMusicPause(false)
end

function ResourceCenterSoundLibCtrl:PageClientId2ListIdx(page, clientId)
  local idx = (page - 1) * (self.define.pageSize - 1) + clientId - 1
  return idx
end

function ResourceCenterSoundLibCtrl:ListIdx2ClientId(index)
  local idx = (index - 1) % (self.define.pageSize - 1) + 2
  return idx
end

function ResourceCenterSoundLibCtrl:UUID2ClientId(uuid)
  local itemIdx = self:GetShowIndexByUUID(uuid)
  if itemIdx then
    local clientId = self:ListIdx2ClientId(itemIdx)
    return clientId
  end
  return nil
end

function ResourceCenterSoundLibCtrl:RefreshCurPage(needUpdate)
  local datas = self:GetShowData(needUpdate)
  self:UpdatePage(datas)
end

function ResourceCenterSoundLibCtrl:GetShowData(needUpdate)
  local datas
  if self.IsSearch then
    datas = self.model:GetSearchData()
  else
    datas = self.model:FilterData(self.model:GetCurSelectType() or 1, needUpdate) or {}
  end
  return datas or {}
end

function ResourceCenterSoundLibCtrl:UpdatePage(datas)
  if datas == nil then
    return
  end
  if self.model:GetPage() > self:GetMaxPage() then
    self.model:SetPage(1)
  end
  self.view:UpdatePage(datas, self.model:GetPage(), self.model:IsTotal(), self:GetPageSize(), self.model:GetCurSelectType(), self:GetMaxPage())
  if self.IsManage then
    self:UpdateItemCheckState(datas)
    self:ShowBts(self.model:GetSelectNum())
  end
  local isShowMidiGuide = false
  if self.model:IsCurrMidiType() and GetInst("ResourceDataManager") then
    local list = GetInst("ResourceDataManager"):GetMidiList()
    if list and #list == 0 and not GetInst("ResourceDataManager"):GetMidiCacheKey("midiguide") then
      isShowMidiGuide = true
    end
  end
  self.view:SetMidiGuideShow(isShowMidiGuide)
end

function ResourceCenterSoundLibCtrl:Reset()
  self:CancelBtClick()
  self:StopCustomAudio()
  self.view:SetShowPlayBar(false)
  self.view:SetGuidePanelVisible(false)
  self.define.playingMusicUUID = nil
end

function ResourceCenterSoundLibCtrl:PlayCustomAudio(item)
  local filename = GetInst("ResourceDataManager"):GetAudioFileName(item, self.model:IsCurrMidiType())
  local path = GetInst("ResourceDataManager"):GetCustomAudioPathById(filename)
  GetMusicManager():SetMusicPause(true)
  if self.model:IsCurrMidiType() then
    self:midiPlay2dPreview(path)
    self.define.playingMidiTotalTime = math.floor(self:midiGetTotalTime(path) / 1000)
    if item and item.uuid == self.define.playingMusicUUID and self.define.playingMidiStatus == self.define.PlayState.PAUSE and self.define.playingMidiCurTime > 0 and self.define.playingMidiCurTime < self.define.playingMidiTotalTime then
      self:ResumeSound(self.define.playingMusicUUID)
    else
      self.define.playingMidiCurTime = 0
    end
  elseif FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(path)
  end
end

function ResourceCenterSoundLibCtrl:StopCustomAudio()
  if self.model:IsCurrMidiType() then
    if FmodSoundSystemEX then
      GetMusicManager():SetMusicPause(false)
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
  else
    GetMusicManager():SetMusicPause(false)
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
  end
end

function ResourceCenterSoundLibCtrl:OnClcikMidiGuide()
  self.view:SetGuidePanelVisible(true)
  standReportEvent("3403", "MIDI_LIBRARY_MAIN", "MidiTipsButton", "click")
end

function ResourceCenterSoundLibCtrl:OnClickPanelBg()
  self.view:SetGuidePanelVisible(false)
end

function ResourceCenterSoundLibCtrl:OnClickGotoWebMidi()
  local url = ClientUrl:GetUrlString("HttpDeveloperCollege", "/cyclopdeia?wikiMenuId=1857&wikiId=1859")
  url = url .. "&portrait=1"
  open_http_link(url)
  standReportEvent("3403", "MIDI_LIBRARY_MAIN", "MidiWikiButton", "click")
end

function ResourceCenterSoundLibCtrl:BarProgressValue2Time(value, totalTime)
  local ratio = (value or 0) / 100
  local curTime = math.floor((totalTime or 0) * ratio)
  return curTime
end

function ResourceCenterSoundLibCtrl:BarTime2ProgressValue(time, totalTime)
  if totalTime == 0 then
    return 0
  end
  local ratio = time / totalTime
  local value = math.floor(ratio * 100)
  return value
end

function ResourceCenterSoundLibCtrl:BarGetProgressValue()
  local value = getglobal("SoundMidiPlayBarRectProgressBall"):GetValue()
  return value
end

function ResourceCenterSoundLibCtrl:BarBallMovePos()
  if not self.define.playingMusicUUID then
    return
  end
  local value = self:BarGetProgressValue()
  self.view:RefreshPlayBarProgress(value)
end

function ResourceCenterSoundLibCtrl:BarBallMouseUp()
  if not self.define.playingMusicUUID then
    return
  end
  self.define.isMovePlayBar = false
  self.define.playingMidiStatus = self.define.PlayState.PLAY
  local clientId = self:UUID2ClientId(self.define.playingMusicUUID)
  if clientId then
    self.view:SetPlayBtnView(clientId, true)
  end
  local value = self:BarGetProgressValue()
  local curTime = self:BarProgressValue2Time(value, self.define.playingMidiTotalTime)
  self:midiSeekPos2dPreview(curTime * 1000)
  self.define.playingMidiCurTime = curTime
  self:RefreshBar()
end

function ResourceCenterSoundLibCtrl:BarBallMouseDown()
  if not self.define.playingMusicUUID then
    return
  end
  self.define.isMovePlayBar = true
  if self.define.reportDragMusicUUID ~= self.define.playingMusicUUID then
    standReportEvent("3403", "MIDI_LIBRARY_MAIN", "PlayerDraggingBar", "click")
    self.define.reportDragMusicUUID = self.define.playingMusicUUID
  end
end

function ResourceCenterSoundLibCtrl:BarPlayBtnClick()
  self:ResumeSound(self.define.playingMusicUUID)
end

function ResourceCenterSoundLibCtrl:BarStopBtnClick()
  self:PauseSound(self.define.playingMusicUUID)
end

function ResourceCenterSoundLibCtrl:RefreshBar()
  if self.define.playingMusicUUID == nil then
    return
  end
  local item = self:GetShowItemByUUID(self.define.playingMusicUUID)
  if item == nil then
    return
  end
  local extra = {
    value = self:BarTime2ProgressValue(self.define.playingMidiCurTime, self.define.playingMidiTotalTime)
  }
  self.view:RefreshPlayBar(item, extra)
end

function ResourceCenterSoundLibCtrl:midiPlay2dPreview(path, trackId, instrumentCode)
  if path == nil or FmodSoundSystemEX == nil then
    return
  end
  FmodSoundSystemEX:GetSingletonPtr():playTriggerMidiSound2D(path, trackId or -1, instrumentCode or 0)
end

function ResourceCenterSoundLibCtrl:midiSeekPos2dPreview(position)
  if position == nil or FmodSoundSystemEX == nil then
    return
  end
  FmodSoundSystemEX:GetSingletonPtr():setTriggerSoundPosition(position)
end

function ResourceCenterSoundLibCtrl:midiResume2dPrevew()
  if FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():pauseTriggerSound(false)
  end
end

function ResourceCenterSoundLibCtrl:midiPause2dPrevew()
  if FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():pauseTriggerSound(true)
  end
end

function ResourceCenterSoundLibCtrl:midiGetTotalTime(path)
  if g_MidiFileInfo and path then
    return g_MidiFileInfo:getPlayTime(path)
  end
  return 0
end

function ResourceCenterSoundLibCtrl:OnUpdateTime()
  if not self.model:IsCurrMidiType() then
    return
  end
  if self.define.playingMusicUUID == nil then
    return
  end
  if self.define.playingMidiStatus ~= self.define.PlayState.PLAY then
    return
  end
  if self.define.isMovePlayBar then
    return
  end
  self.define.playingMidiCurTime = self.define.playingMidiCurTime + 1
  if self.define.playingMidiCurTime > self.define.playingMidiTotalTime then
    return
  end
  self:RefreshBar()
end
