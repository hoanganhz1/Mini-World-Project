local lobbyMapArchiveListCtrl = Class("lobbyMapArchiveListCtrl", ClassList.UIBaseCtrl)
local particles = "particles/hand2.ent"

function lobbyMapArchiveListCtrl:Create(param)
  return ClassList.lobbyMapArchiveListCtrl.new(param)
end

function lobbyMapArchiveListCtrl:GetParticles()
  return particles
end

function lobbyMapArchiveListCtrl:Init(param)
  self.define.defaultText = "default"
  self.define.TOP_SELECTED_CLASSIFY = {
    MY_ALL = "MY_ALL",
    MY_DOWNLOAD = "MY_DOWNLOAD",
    MY_HISTORY = "MY_HISTORY",
    MY_FAVORITES = "MY_FAVORITES"
  }
  self.define.TOP_SELECTED_CARDID = {
    MY_ALL = "MyMap",
    MY_DOWNLOAD = "DownloadMap",
    MY_HISTORY = "HistoryMap",
    MY_FAVORITES = "CollectionMap"
  }
  self.define.SUB_TAB_CLASSIFY = {
    ALL = "ALL",
    NOT_UPLOAD = "NOT_UPLOAD",
    UPLOADED = "UPLOADED",
    HISTORY = "HISTORY",
    DOWNLOAD = "DOWNLOAD",
    FAVORITES = "FAVORITES",
    ABNORMAL = "ABNORMAL",
    POPULAR = "POPULAR"
  }
  self.define.SUB_TAB_LabelId = {
    ALL = 1,
    NOT_UPLOAD = 2,
    UPLOADED = 3,
    ABNORMAL = 4,
    DOWNLOAD = 1,
    POPULAR = 2,
    HISTORY = 1,
    FAVORITES = 1
  }
  self.define.StatusTextDic = {}
  self.define.StatusEnum = {}
  self.define.MAP_STATUS_CONTENT = {
    {
      filterType = "ALL",
      cID = "MINI_ARCHIVEMAP_MYMAP_1",
      oID = "StatusContentCard",
      isStandby = true
    },
    {
      filterType = "NOT_UPLOAD",
      cID = "MINI_ARCHIVEMAP_MYMAP_2",
      oID = "StatusContentCard",
      isStandby = false
    },
    {
      filterType = "UPLOADED",
      cID = "MINI_ARCHIVEMAP_MYMAP_3",
      oID = "StatusContentCard",
      isStandby = true
    },
    {
      filterType = "ABNORMAL",
      cID = "MINI_ARCHIVEMAP_MYMAP_4",
      oID = "StatusContentCard",
      isStandby = false
    },
    {
      filterType = "DOWNLOAD",
      cID = "MINI_ARCHIVEMAP_DOWNLOADMAP_1",
      oID = "SmallContentCard",
      isStandby = false
    },
    {
      filterType = "HISTORY",
      cID = "MINI_ARCHIVEMAP_HISTORYMAP_1",
      oID = "SmallContentCard",
      isStandby = false
    },
    {
      filterType = "FAVORITES",
      cID = "MINI_ARCHIVEMAP_COLLECTMAP_1",
      oID = "SmallContentCard",
      isStandby = false
    }
  }
  self.define.WoldChange = false
  self.bFirstShow = true
  self.bPullingPopularMapList = false
  self.define.ClickButtonEvent = {
    CreateMap = "CreateMap",
    CloseArchive = "CloseArchive"
  }
end

function lobbyMapArchiveListCtrl:Start()
  getglobal("lobbyMapArchiveList"):setUpdateTime(0.05)
  GetInst("lobbyService"):Init()
  self:AddGameEvent()
  self.define.StatusEnum = GetInst("lobbyDataManager"):GetMapDetailPanelUIConfig()
  IsNeedReset = true
  self.view:Start()
  self.view:SetPopularBtnShow(GetLobbyArchiveListAbTestResult())
  GetInst("CloudArchiveService"):InitRoomServer()
  if not GetInst("CloudArchiveService").selfArchiveListGetOnce then
    self.needToRefreshCloudarchiveStatus = true
  end
end

function lobbyMapArchiveListCtrl:RegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.ArchiveList_Charge, self.OnArchiveListCharge, self)
end

function lobbyMapArchiveListCtrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.ArchiveList_Charge, self.OnArchiveListCharge, self)
end

function lobbyMapArchiveListCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldListChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldListChange, context)
    arg1 = GameEventType.WorldListChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.NetAnomaly, function(context)
    NewEventBridgeOldEvent(GameEventType.NetAnomaly, context)
    arg1 = GameEventType.NetAnomaly
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.NetChange, function(context)
    NewEventBridgeOldEvent(GameEventType.NetChange, context)
    arg1 = GameEventType.NetChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.AppBackPressed, function(context)
    NewEventBridgeOldEvent(GameEventType.AppBackPressed, context)
    arg1 = GameEventType.AppBackPressed
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MapLoadedResult, function(context)
    NewEventBridgeOldEvent(GameEventType.MapLoadedResult, context)
    arg1 = GameEventType.MapLoadedResult
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.GameResumeFront, function(context)
    NewEventBridgeOldEvent(GameEventType.GameResumeFront, context)
    arg1 = GameEventType.GameResumeFront
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.ActorBodyAnimEnd, function(context)
    NewEventBridgeOldEvent(GameEventType.ActorBodyAnimEnd, context)
    arg1 = GameEventType.ActorBodyAnimEnd
    self:HandleEvent()
  end)
end

function lobbyMapArchiveListCtrl:Refresh(isOpen)
  local param = self.model:GetIncomingParam()
  if param and param.UpdateView == false then
    return
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("lobbyMapArchiveListCtrl", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CloseBtnClicked()
      end
    }, true, true)
  end
  if isOpen then
  end
  if IsUIStageEnable then
  elseif HideMiniLobby then
    HideMiniLobby()
  end
  gCurrentSelectWorldId = 0
  if not IsStandAloneMode() then
    self:updateCollectView(true)
    GetInst("lobbyDataManager"):RequestMapArchiveInfo(function(maps)
      GetInst("lobbyService"):ReqHistoryMapLists({
        callback = function(historyMapArchiveList, noRefresh)
          if self.model:GetSubFilterType() == self.define.SUB_TAB_CLASSIFY.HISTORY and not noRefresh then
            self:RefreshArchiveMapList()
            if param.formEndGame then
              self:SetCurCliclkArchiveItemByOwid(param.selectOwid)
            end
          end
        end
      })
    end)
    ReqCollectMaps()
    threadpool:work(function()
      GetInst("lobbyService"):ReqPopularMapLists({
        callback = function()
          self:ShowPopularRedPoint()
          if self.model:GetSubFilterType() == self.define.SUB_TAB_CLASSIFY.POPULAR then
            self:RefreshArchiveMapList()
          end
        end
      })
    end)
    ResourceCenterInitResLib()
    ShopInit()
    local achieveValue = UIAchievementMgr:GetAchievementPanelData().achieveValue
    if achieveValue.Num and 0 < achieveValue.Num then
      ns_data.self_total_achieve = achieveValue.Num
    else
      ReqSelfAchieveInfo()
    end
    if NewLobbyFrame_FirstShow then
      WWW_GetMuteData()
    end
    newlobby_checkRealNameAuth()
    if not IsStandAloneMode() and GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() then
      GetInst("CloudArchiveService"):GetMyCloudArchiveList(function(dataList, retCode)
        if retCode == ErrorCode.OK then
          GetInst("CloudArchiveService"):CheckArchiveValid()
          if isOpen then
            GetInst("CloudArchiveService"):CheckHistoryRecordValid()
            local OverseaPolisyFrameTimer = GetInst("MiniUIScheduler"):regGloabel(function(dt)
              GetInst("CloudArchiveService"):NoRoomAndUploadNotFinishMap_RollBackDelete()
            end, 0.5, 0, 0, false)
            local widList = {}
            for index, value in ipairs(dataList) do
              table.insert(widList, value.wid)
            end
            DebugCloudArchiveLog("ReqMapInfo widList", widList)
            ReqMapInfo(widList, function(mapsData, userData)
              if mapsData == nil or table.getn(mapsData) == 0 then
                return
              end
              GetInst("CloudArchiveService"):SaveArchiveMapInfo(mapsData)
            end)
          end
        elseif isOpen then
          ShowGameTips(GetS(55268))
        end
      end, true)
      if isOpen then
        local cloudArchivePlayedRecently = GetInst("CloudArchiveService"):GetPlayedRecently()
        local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
        local widList = {}
        if recentlyOpenedWorldList and cloudArchivePlayedRecently and next(cloudArchivePlayedRecently) then
          local archiveMapListNum = #cloudArchivePlayedRecently
          for i = 1, archiveMapListNum do
            local cell = cloudArchivePlayedRecently[i]
            table.insert(widList, cell.wid)
          end
          ReqMapInfo(widList, function(mapsData, userData)
            if mapsData == nil or table.getn(mapsData) == 0 then
              return
            end
            GetInst("CloudArchiveService"):SaveArchiveMapInfo(mapsData)
          end)
        end
        if self.needToRefreshCloudarchiveStatus then
          self:RefreshArchiveMapList()
          self.needToRefreshCloudarchiveStatus = false
        end
      end
      local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
      local ret = recentlyOpenedWorldList:loadRecentlyPlayedMaps()
    end
  end
  ModMgr:checkUserModDir()
  self.model:MapArchiveListChanged()
  self:StartReport()
  if self.view:GetIsPopularBtnShow() then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Recommendation", "view")
  end
  if NewLobbyFrame_FirstShow then
    self.view:refreshNewPlayerTutorialPanel()
    if self:GetLobbyTabABResult() then
      self:MyMapList_Btn(true)
    else
      self:DownLoadMapList_Btn(true)
    end
    NewLobbyFrame_FirstShow = false
  elseif param and param.formEndGame or param.notRefresh then
    self:RefreshArchiveMapList()
    self.view:Refresh()
    local filterType = self.model:GetSubFilterType()
    local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType)
    self.view:NotifyEnterReport(filterType, archiveMapDataList)
    self:SetCurCliclkArchiveItemByOwid(param.selectOwid, param.mapDetailOpen)
  elseif self:GetLobbyTabABResult() then
    self:MyMapList_Btn(true)
  else
    self:DownLoadMapList_Btn(true)
  end
  self:RefreshBuyArchiveCount()
  GetInst("MiniUIScheduler"):regGloabel(function(dt)
    threadpool:work(function()
      self:SetRoleView()
    end)
  end, 0.5, 0, 0, false)
  if IsStandAloneMode() then
    local mapList = self.model:GetDownLoadArchiveMapListData()
    if #mapList <= 0 then
      self:MyMapList_Btn(true)
    end
    local activityFrame = getglobal("ActivityMainFrame")
    if activityFrame and activityFrame:IsShown() then
      activityFrame:Hide()
      getglobal("SiftFrame"):Hide()
    end
  end
  if NewbieGuideManager and NewbieGuideManager:IsSwitch() then
    GetInst("MiniUIScheduler"):regGloabel(function(dt)
      NewbieGuideManager:StartShowMapCreateHelp()
    end, 0.5, 0, 0, false)
  else
    CreateMapGuide()
  end
  SetEnterMainMenuBy("standalone")
  if isOpen then
    if EnterMainMenuInfo.EnterArchiveListFilterBy then
      if EnterMainMenuInfo.EnterArchiveListFilterBy == self.define.TOP_SELECTED_CLASSIFY.MY_FAVORITES then
        self:MyFavoritesMapList_Btn()
      elseif EnterMainMenuInfo.EnterArchiveListFilterBy == self.define.TOP_SELECTED_CLASSIFY.MY_HISTORY then
        self:MyHistoryMapList_Btn()
      elseif EnterMainMenuInfo.EnterArchiveListFilterBy == self.define.TOP_SELECTED_CLASSIFY.MY_ALL then
        self:MyMapList_Btn(true)
      end
      EnterMainMenuInfo.EnterArchiveListFilterBy = nil
    end
    self:RegisterEvents()
  end
end

function lobbyMapArchiveListCtrl:Reset()
  self:UnRegisterEvents()
  if gFunc_isFileExist(particles) then
    getglobal("lobbyMapArchiveListBkgEffect"):deleteBackgroundEffect(particles)
    self:setHandViewShow(false)
  end
  local param = self.model:GetIncomingParam()
  if param and param.UpdateView == false then
    return
  end
  sendEventReports()
  self.model:SetGuideStep(0)
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetUI("LobbyMapArchive_BubbleMain") then
    GetInst("MiniUIManager"):CloseUI("LobbyMapArchive_BubbleMain")
  end
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
  if isEducationalVersion == false then
    local seatID = AccountManager:avatar_seat_current()
    if not (seatID and 0 < seatID) or seatID <= 20 then
    end
  end
  if IsMapDetailInfoShown() then
    HideMapDetailInfo()
  end
  if IsUIFrameShown("ArchiveUseAction") then
    GetInst("UIManager"):Close("ArchiveUseAction")
    return
  end
  g_DelayedTaskMgr:PushTask(function()
    self:RoleViewReset()
  end, "lobbyMapArchiveListCtrl:Reset() RoleViewReset", g_DelayedTaskMgr.highTaskPriority)
end

function lobbyMapArchiveListCtrl:HandleEvent()
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GE_WORLDLIST_CHANGE" then
    if not IsUIFrameShown("lobbyMapArchiveList") and not IsNeedReset then
      NewArchiveRefreshLobbyData()
      if ArchiveWorldDesc then
        ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
      end
      return
    end
    self.define.WoldChange = true
    local MapFromWid = GetInst("lobbyDataManager"):GetCurSelectedArchiveFromOwid()
    GetInst("lobbyDataManager"):GetArchiveListData(true)
    self.model:MapArchiveListChanged()
    if GetInst("lobbyDataManager"):GetDeleteMapArchiveFlag() then
      RemoveRecordMapList(MapFromWid)
    end
    local lobbyMain = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
    if not lobbyMain or self:isHistroyList() or self:isFavoritesList() or self:isPopularList() then
    else
      self.model:SetIncomingParam({notRefresh = true})
      lobbyMain:Refresh()
    end
    if GetInst("lobbyDataManager"):GetDeleteMapArchiveFlag() then
      GetInst("lobbyDataManager"):SetDeleteMapArchiveFlag(false)
      GetInst("UIManager"):Close("MapDetailInfo")
    else
      local mapDetailInfo = GetInst("UIManager"):GetCtrl("MapDetailInfo", "uiCtrlOpenList")
      if mapDetailInfo then
        mapDetailInfo:Refresh()
      end
    end
    NewArchiveRefreshLobbyData()
    if ArchiveWorldDesc then
      ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
    end
    self:RefreshBuyArchiveCount()
    self.define.WoldChange = false
  elseif eventName == "GE_WORLD_CHANGE" then
    if not IsUIFrameShown("lobbyMapArchiveList") then
      return
    end
    self.define.WoldChange = true
    local owid = eventData.body.worldchange.owid
    GetInst("lobbyDataManager"):GetArchiveListData()
    self.model:MapArchiveListChanged()
    local force = true
    local worldDesc = AccountManager:findWorldDesc(owid)
    if (self:isHistroyList() or self:isFavoritesList() or self:isPopularList()) and GetInst("lobbyDataManager"):GetCurSelectedArchiveData() == worldDesc.fromowid then
      local worldDesc = AccountManager:findWorldDesc(owid)
      if not worldDesc then
        return
      end
      if worldDesc.openpushtype == 4 then
        GetInst("lobbyDataManager"):SetCurSelectedArchiveData(owid)
        force = true
      end
    else
      force = GetInst("lobbyDataManager"):GetCurSelectedArchiveData() == owid
    end
    if self:isMyMapList() then
      if worldDesc.openpushtype == OPENPUSH_CLEAR then
        self:RefreshArchiveMapList()
      end
      local filterType = self.model:GetSubFilterType()
      local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType, false)
      if not archiveMapDataList or #archiveMapDataList <= 0 then
        GetInst("UIManager"):Close("MapDetailInfo")
      else
        local have = false
        local curWorldID = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
        for i = 1, #archiveMapDataList do
          if archiveMapDataList[i] and archiveMapDataList[i].worldid == curWorldID then
            have = true
            break
          end
        end
        if have then
          self:UpdateWorldArchive(owid, force)
          if force then
            local mapDetailInfo = GetInst("UIManager"):GetCtrl("MapDetailInfo", "uiCtrlOpenList")
            if mapDetailInfo then
              mapDetailInfo:Refresh()
            end
          end
        else
          self:SetCurSelectMapArchiveData(1)
          GetInst("UIManager"):Close("MapDetailInfo")
        end
      end
    else
      self:UpdateWorldArchive(owid, force)
      if force then
        local mapDetailInfo = GetInst("UIManager"):GetCtrl("MapDetailInfo", "uiCtrlOpenList")
        if mapDetailInfo then
          mapDetailInfo:Refresh()
          mapDetailInfo:reFreshUploadAndDownloadProgress(owid)
        end
      end
    end
    ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
    self.define.WoldChange = false
  elseif eventName == "GIE_NET_ANOMALY" then
    if getglobal("LoadLoopFrame"):IsShown() then
      ShowLoadLoopFrame(false)
    end
  elseif eventName == "GIE_NET_CHANGE" then
    if CanUseNet() then
      local netState = GetClientInfo():getNetworkState()
      if netState == 0 then
        ShowGameTips(GetS(161), 3)
      end
    end
  elseif eventName == "GIE_RSCONNECT_RESULT" then
  elseif eventName == "GE_MAP_LOADED_RESULT" then
    local ret = eventData.body.maploadedresult.result
    local fromowid = eventData.body.maploadedresult.fromowid
    local recorded, t = CheckRecordedFromWidByUin(AccountManager:getUin())
    if ret == 1 and fromowid and 1 < tonumber(fromowid) and type(t) == "table" then
      local id = tostring(EncodeFromWid(fromowid))
      if id ~= nil then
        table.insert(t.map_time, id)
        print("GE_MAP_LOADED_RESULT2:", t.map_time, id)
        print("GE_MAP_LOADED_RESULT3:", mapservice.mapFromWidList)
        SaveMapFromWidFile()
      end
    end
  elseif eventName == "GE_GAME_RESUME_FRONT" then
    AccountManager:performResumeUpdateMyWorldList()
  elseif eventName == "UI_Fresh_COLLECT_TAPPAGE" then
    print("========UI_Fresh_COLLECT_TAPPAGE========")
    self:updateCollectView()
  elseif eventName == "GE_ACTORBODY_ANIM_END" and IsUIFrameShown("lobbyMapArchiveList") then
    local seqid = eventData.body.animSeqID.seqid
    local curSeqid = self.model:GetCurRoleViewAnimSeqID()
    if curSeqid and curSeqid == seqid and seqid ~= 100108 then
      self.view:GetRoleView():playActorAnim(100100, 0)
      self.model:SetCurRoleViewAnimSeqID(nil)
    end
    local roleview = self.view:GetRoleView()
    if roleview:IsShown() then
      local body = roleview:getActorBody()
      if body and seqid == 100108 and body.getPlayerIndex and 0 < body:getPlayerIndex() then
        local skinModel = body:getSkinID()
        if skinModel == 74 or skinModel == 75 or skinModel == 76 then
          local skinDef = RoleSkinCsv:get(skinModel)
          if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
            roleview:playActorAnim(100401, 0)
          end
        end
      end
    end
  end
end

function lobbyMapArchiveListCtrl:UpdateWorldArchive(owid, force)
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType)
  self.view:UpdateWorld(owid, archiveMapDataList, filterType)
  if force == nil or force == true then
    self.view:SaveCurSelectedCellStatus(owid)
  end
end

function lobbyMapArchiveListCtrl:MyMapList_Btn(noClick)
  local time = os.time()
  print("===lobbyMapArchiveListCtrl:MyMapList_Btn===")
  GetInst("lobbyDataManager"):SetCollectMapArchiveFlag(false)
  self.model:SetMainnFilterType(self.define.TOP_SELECTED_CLASSIFY.MY_ALL)
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.ALL)
  self.view:TitleFrameSelectBtnDisplayState(self.define.TOP_SELECTED_CLASSIFY.MY_ALL)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.ALL)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("UIManager"):Close("MapDetailInfo")
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  if not noClick then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MyMap", "click")
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetCardId(self.define.TOP_SELECTED_CARDID.MY_ALL)
    mgr:SetLabelId(self.define.SUB_TAB_LabelId.ALL)
  end
  self:StandReportMyMapViewEvent()
  if GetMoreSurvivalABTest() then
    self.view:SetMoreBtnText(GetS(55253))
  end
  self.view:RefreshBuyArchiveData(self.model:GetMainFilterType())
  DebugGuideLog("[MyMapList_Btn]cost_time=", os.time() - time)
end

function lobbyMapArchiveListCtrl:DownLoadMapList_Btn(noClick)
  print("===lobbyMapArchiveListCtrl:DownLoadMapList_Btn===")
  GetInst("lobbyDataManager"):SetCollectMapArchiveFlag(false)
  self.model:SetMainnFilterType(self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD)
  self.view:TitleFrameSelectBtnDisplayState(self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD)
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
  if self.view:GetIsPopularBtnShow() and (archiveMapDataList and #archiveMapDataList <= 0 or self:IsNewUserFirstEnter()) then
    self:TapPopularSelected_OnClick(true)
  else
    self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
    self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
    self:SetCurSelectMapArchiveData(1)
    self:RefreshArchiveMapList()
  end
  GetInst("UIManager"):Close("MapDetailInfo")
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  if not noClick then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "DownloadMap", "click")
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetCardId(self.define.TOP_SELECTED_CARDID.MY_DOWNLOAD)
    mgr:SetLabelId(self.define.SUB_TAB_LabelId.DOWNLOAD)
  end
  self.view:SetMoreBtnText(GetS(3513))
end

function lobbyMapArchiveListCtrl:MyHistoryMapList_Btn()
  print("===lobbyMapArchiveListCtrl:MyHistoryMapList_Btn===")
  GetInst("lobbyDataManager"):SetCollectMapArchiveFlag(false)
  self.model:SetMainnFilterType(self.define.TOP_SELECTED_CLASSIFY.MY_HISTORY)
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.HISTORY)
  self.view:TitleFrameSelectBtnDisplayState(self.define.TOP_SELECTED_CLASSIFY.MY_HISTORY)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.HISTORY)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("UIManager"):Close("MapDetailInfo")
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "HistoryMap", "click")
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetCardId(self.define.TOP_SELECTED_CARDID.MY_HISTORY)
    mgr:SetLabelId(self.define.SUB_TAB_LabelId.HISTORY)
  end
  self.view:SetMoreBtnText(GetS(3513))
end

function lobbyMapArchiveListCtrl:MyFavoritesMapList_Btn()
  print("===lobbyMapArchiveListCtrl:MyFavoritesMapList_Btn===")
  GetInst("lobbyDataManager"):SetCollectMapArchiveFlag(true)
  self.model:SetMainnFilterType(self.define.TOP_SELECTED_CLASSIFY.MY_FAVORITES)
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.FAVORITES)
  self.view:TitleFrameSelectBtnDisplayState(self.define.TOP_SELECTED_CLASSIFY.MY_FAVORITES)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.FAVORITES)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("UIManager"):Close("MapDetailInfo")
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", self.define.TOP_SELECTED_CARDID.MY_FAVORITES, "click")
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetCardId(self.define.TOP_SELECTED_CARDID.MY_FAVORITES)
    mgr:SetLabelId(self.define.SUB_TAB_LabelId.FAVORITES)
  end
  self.view:SetMoreBtnText(GetS(3513))
end

function lobbyMapArchiveListCtrl:CloseBtnClicked()
  if IsStandAloneMode() then
    MessageBox(5, GetS(50212), function(type)
      if type == "left" then
        standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "offlineoffconfirm", "click")
        ns_hotfix.clearErrorProtectCountPatch()
        threadpool.delay(self, 0.5, function()
          GetClientApp():GameExit(true)
        end)
      else
        standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "offlineoffcancel", "click")
      end
    end)
    return
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  if gIsSingleGame then
    getglobal("SetMenuFrame"):Show()
    return
  end
  GetInst("MiniUIGuideMgr"):SkipCurGuideStep({
    SceneId = EGuideScene.Single
  })
  if IsUIStageEnable then
    UIStageDirector:popupStage(true)
    if not UIStageDirector:getTopStage() then
      ShowMiniLobby()
    end
  else
    HideLobby()
    ShowMiniLobby()
  end
  if StatisticsNewWorldType == 1 then
    StatisticsNewWorldType = 0
  end
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Close", "click")
end

function lobbyMapArchiveListCtrl:TapAllSelected_OnClick()
  print("====lobbyMapArchiveListCtrl:TapAllSelected_OnClick====")
  local mainFilterType = self.model:GetMainFilterType()
  local mgr = GetInst("ReportPathMgr")
  if mainFilterType == self.define.TOP_SELECTED_CLASSIFY.MY_ALL then
    self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.ALL)
    self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.ALL)
    if mgr then
      mgr:SetLabelId(self.define.SUB_TAB_LabelId.ALL)
    end
  elseif mainFilterType == self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD then
    self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
    self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
    if mgr then
      mgr:SetLabelId(self.define.SUB_TAB_LabelId.DOWNLOAD)
    end
  elseif mainFilterType == self.define.TOP_SELECTED_CLASSIFY.MY_HISTORY then
    self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.HISTORY)
    self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.HISTORY)
    if mgr then
      mgr:SetLabelId(self.define.SUB_TAB_LabelId.HISTORY)
    end
  elseif mainFilterType == self.define.TOP_SELECTED_CLASSIFY.MY_FAVORITES then
    self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.FAVORITES)
    self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.FAVORITES)
    if mgr then
      mgr:SetLabelId(self.define.SUB_TAB_LabelId.FAVORITES)
    end
  end
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("UIManager"):Close("MapDetailInfo")
  self.model:ClearDownloadMapNums()
  GetInst("RedPointManager"):HideArchiveDownloadRedTag("lobbyMapArchiveListArchiveFrameTapAll")
end

function lobbyMapArchiveListCtrl:TapNotUploadSelected_OnClick()
  print("====lobbyMapArchiveListCtrl:TapNotUploadSelected_OnClick====")
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.NOT_UPLOAD)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.NOT_UPLOAD)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("UIManager"):Close("MapDetailInfo")
end

function lobbyMapArchiveListCtrl:TapUploadedSelected_OnClick()
  print("====lobbyMapArchiveListCtrl:TapUploadedSelected_OnClick====")
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.UPLOADED)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.UPLOADED)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("UIManager"):Close("MapDetailInfo")
end

function lobbyMapArchiveListCtrl:TapAbnormalSelected_OnClick()
  print("====lobbyMapArchiveListCtrl:TapUploadedSelected_OnClick====")
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.ABNORMAL)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.ABNORMAL)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("UIManager"):Close("MapDetailInfo")
end

function lobbyMapArchiveListCtrl:TapHistorySelected_OnClick()
  print("====lobbyMapArchiveListCtrl:TapHistorySelected_OnClick====")
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.HISTORY)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.HISTORY)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
end

function lobbyMapArchiveListCtrl:MoreChoiceBtnClicked()
  print("====lobbyMapArchiveListCtrl:MoreChoiceBtnClicked====")
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:SetOpenOtherUI()
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  if IsStandAloneMode() then
    return
  end
  if AccountManager:isLogin() and (AccountManager:getUin() or 0) >= 1000 then
  else
    ShowGameTips(GetS(25832))
    return
  end
  if self:isMyMapList() and GetMoreSurvivalABTest() then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MoreSurvival", "click")
    delegate(function()
      HideLobby()
      G_MainLobbyJumpUtils:openMultiPlayer()
      local id = 2
      if multiGameFeatureMgr:GetCanUseFeatureTable() then
        id = 3
      end
      RoomFrame_SetShowOpenLeftBtn(id)
      RoomFrameLeftBtn_OnClick(id)
    end)
  else
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MoreMap", "click")
    delegate(function()
      HideLobby()
      ReportTraceidMgr:setTraceid("workshop")
      G_MainLobbyJumpUtils:openMoreGame()
      newlobby_SetFromNewLobbyOpenMiniWorks(true)
    end)
  end
end

function lobbyMapArchiveListCtrl:MobLibEnterBtnClicked()
  if UseNewModsLib then
    if not GetInst("UIManager"):CheckUINeedPkg("ModsLib") then
      return
    end
  elseif not GetInst("UIManager"):CheckUINeedPkg("MyModsEditorFrame") then
    return
  end
  self:SetOpenOtherUI()
  print("====lobbyMapArchiveListCtrl:MobLibEnterBtnClicked====")
  if IsUIFrameShown("ArchiveUseAction") then
    GetInst("UIManager"):Close("ArchiveUseAction")
  end
  FrameStack.reset("lobbyMapArchiveList")
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  local args = {
    editmode = 2,
    uuid = ModMgr:getUserDefaultModUUID(),
    isMapMod = false
  }
  
  local function callback()
    local filterType = self.model:GetSubFilterType()
    local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType)
    self:StartReport()
    self.view:NotifyEnterReport(filterType, archiveMapDataList)
  end
  
  args.isnew = true
  args.enterType = 1
  args.callback = callback
  ModsLib_Open(args)
  StatisticsTools:gameEvent("ModEvent", "\231\130\185\229\135\187\230\143\146\228\187\182\229\186\147\230\140\137\233\146\174")
  if not AccountManager:getNoviceGuideState("guidemods") then
    AccountManager:setNoviceGuideState("guidemods", true)
  end
  self:StandReportClickEvent("MINI_MAPINFO_UPLOAD_TOP", "PluginStorage")
end

function lobbyMapArchiveListCtrl:ExpansionBtnClicked()
  print("====lobbyMapArchiveListCtrl:ExpansionBtnClicked====")
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:SetOpenOtherUI()
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  GetInst("UIManager"):Open("ArchiveHelp")
  local SubFilterType = self.model:GetSubFilterType()
  if SubFilterType == self.define.SUB_TAB_CLASSIFY.ALL then
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_1", "AddCapacity", "click")
  elseif SubFilterType == self.define.SUB_TAB_CLASSIFY.NOT_UPLOAD then
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_2", "AddCapacity", "click")
  elseif SubFilterType == self.define.SUB_TAB_CLASSIFY.UPLOADED then
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_3", "AddCapacity", "click")
  elseif SubFilterType == self.define.SUB_TAB_CLASSIFY.ABNORMAL then
    standReportEvent("4", "MINI_ARCHIVEMAP_MYMAP_4", "AddCapacity", "click")
  elseif SubFilterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD then
    standReportEvent("4", "MINI_ARCHIVEMAP_DOWNLOADMAP_1", "AddCapacity", "click")
  end
end

function lobbyMapArchiveListCtrl:CreateWorldBtnClicked()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/GameHallCommon",
    "miniui/miniworld/CreateWorld"
  })
  GetInst("MiniUIManager"):OpenUI("CreateWorldRuleFrame", "miniui/miniworld/CreateWorld", "CreateWorldAutoGen", {})
end

function lobbyMapArchiveListCtrl:FindArchiveMapIndexByWorldId(archiveMapDataList)
  if archiveMapDataList and next(archiveMapDataList) then
    for index, item in pairs(archiveMapDataList) do
      if gCurrentSelectWorldId == item.worldid then
        return index
      end
    end
  end
  return nil
end

function lobbyMapArchiveListCtrl:RefreshArchiveMapList()
  print("====lobbyMapArchiveListCtrl:RefreshArchiveMapList====")
  self.view:CleanStatusContentReport()
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType)
  if archiveMapDataList and next(archiveMapDataList) then
    local lastOffset = self.model:getScrollOffset()
    self.view:RefreshArchiveList(archiveMapDataList)
    local currSelectedIndex = self.model:getSelectCellIdx()
    local currSelectedWorldIdIndex = self:FindArchiveMapIndexByWorldId(archiveMapDataList)
    if currSelectedWorldIdIndex and currSelectedWorldIdIndex ~= currSelectedIndex then
      self.model:setSelectCellIdx(currSelectedWorldIdIndex)
      local diffOffset = currSelectedIndex - currSelectedWorldIdIndex
      lastOffset = 0 < lastOffset + diffOffset and math.ceil(diffOffset / 2) * 141 or math.floor(diffOffset / 2) * 141
    end
    if lastOffset ~= 0 then
      self.model:setUpdateMapDetail(true)
      self.view:GetListView():scrollTo(lastOffset)
      local currSelectedIndex = self.model:getSelectCellIdx()
      self:ArchiveItemSelectByIndex(currSelectedIndex)
    end
  else
    self.view:RefreshNoArchiveList(filterType)
    if IsUIFrameShown("MapDetailInfo") then
      GetInst("UIManager"):Close("MapDetailInfo")
    end
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
end

function lobbyMapArchiveListCtrl:GetCurSelectedArchiveMapListCount()
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType, false)
  if archiveMapDataList and next(archiveMapDataList) then
    return #archiveMapDataList
  else
    return 0
  end
end

function lobbyMapArchiveListCtrl:GetArchiveCellSize(index)
  local cellIndex = math.mod(index, 2)
  return 358 * cellIndex, 0, 358, 141
end

function lobbyMapArchiveListCtrl:UpdateArchiveCell(tableView, index)
  local t_index = index + 1
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType, false)
  if filterType == self.define.SUB_TAB_CLASSIFY.POPULAR and archiveMapDataList and 0 < #archiveMapDataList then
    local counts = #archiveMapDataList
    if t_index >= counts and not self.bPullingPopularMapList then
      ShowLoadLoopFrame(true, "lobbyMapArchiveListCtrl:UpdateArchiveCell")
      self.bPullingPopularMapList = true
      threadpool:work(function()
        GetInst("lobbyService"):ReqPopularMapLists({
          callback = function(popularMapArchiveList, noRefresh)
            if self.model:GetSubFilterType() == self.define.SUB_TAB_CLASSIFY.POPULAR then
              local showTimes = getkv("refreshBubble") or 0
              if self:IsNewUser() and showTimes <= 0 then
                setkv("refreshBubble", 1)
                self.view:ShowRefreshBubble()
              end
              ShowLoadLoopFrame(false)
              self.model:UpdatePopularArchiveMapListData(popularMapArchiveList)
              self:RefreshPopularArchiveMapList()
              self.bPullingPopularMapList = false
            end
          end
        })
      end)
    end
  end
  local ret = self.view:UpdateArchiveCell(archiveMapDataList, index, filterType)
  if self.model:isUpdateMapDetail() and index == self.model:getSelectCellIdx() - 1 then
    self:ArchiveItemSelectByIndex(self.model:getSelectCellIdx())
  end
  return ret
end

function lobbyMapArchiveListCtrl:SetCurCliclkArchiveItemByOwid(owid, mapDetailOpen)
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType)
  local index = 1
  while true do
    if not (index <= #archiveMapDataList) or archiveMapDataList[index].worldid == owid then
      break
    end
    index = index + 1
  end
  if index >= #archiveMapDataList then
    return
  end
  self:SetCurSelectMapArchiveData(index)
  self.view:updateCellSelect(index - 1, self:GetCurSelectedArchiveMapListCount())
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  ArchiveWorldDescWorldId = worldid
  ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
  self.view:SaveCurSelectedCellStatus(worldid)
  if mapDetailOpen then
    local param = self.model:GetIncomingParam()
    GetInst("UIManager"):Open("MapDetailInfo", {
      notRefrshSetting = param.settingNotRefresh,
      materialOpen = param.materialOpen
    })
    getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  else
    GetInst("UIManager"):Close("MapDetailInfo")
  end
end

function lobbyMapArchiveListCtrl:ArchiveItemSelect_OnClick(id)
  local index = 0
  if id then
    index = id
  else
    local cell = this
    print("=====cell:GetClientID()=====", cell:GetClientID())
    index = cell:GetClientID() + 1
    self.model:setSelectCellIdx(index)
    self.model:setScrollOffset(self.view:GetListView():getCurOffsetY())
  end
  self:ArchiveItemSelectByIndex(index)
  self:ClickReport(index)
end

function lobbyMapArchiveListCtrl:SetCurSelectMapArchiveData(index)
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType)
  if index <= 0 or index > #archiveMapDataList then
    print("====lobbyMapArchiveListCtrl:SetCurSelectMapArchiveData Occurs!!!=====")
    return
  end
  gCurrentSelectWorldId = archiveMapDataList[index].worldid
  gCreateRoomWorldID = gCurrentSelectWorldId
  ArchiveWorldDescWorldId = gCurrentSelectWorldId
  ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
  PEC_SetJumpToFrameName("lobbyMapArchiveList")
  GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
  GetInst("lobbyDataManager"):SetCurSelectedArchiveData(archiveMapDataList[index].worldid)
  if archiveMapDataList[index].isCloudArchive and archiveMapDataList[index]._k_ then
    GetInst("lobbyDataManager"):SetCurSelectedCloudArchiveData(archiveMapDataList[index])
  else
    GetInst("lobbyDataManager"):SetCurSelectedCloudArchiveData(nil)
  end
end

function lobbyMapArchiveListCtrl:ClickReport(index)
  if not self.view.statusContent then
    self.view.statusContent = {}
  end
  local standby1 = 0
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType)
  gCurrentSelectWorldId = archiveMapDataList[index].worldid
  local worldDesc = AccountManager:findWorldDesc(gCurrentSelectWorldId)
  if not worldDesc then
    return
  end
  local worldopen = worldDesc.open
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
  if not isDownLoadMap and 0 < worldopen then
    if worldopen == 1 then
      standby1 = 2
    elseif worldopen == 2 then
      standby1 = 1
    end
    if GetInst("CloudArchiveService"):CheckIsCloudArchiveEnable() or IsStandAloneMode() then
      local isMine = GetInst("CloudArchiveService"):IsMyCloudArchive(worldDesc.worldid) or worldDesc.iCloudArchive == 1
      if isMine then
        standby1 = 2
      end
    end
  end
  if self.view.statusContent then
    self.view.statusContent[gCreateRoomWorldID] = {
      worldid = gCreateRoomWorldID,
      slot = index,
      cid = gCreateRoomWorldID,
      standby1 = standby1
    }
  end
  self.view:MapContentReport(filterType, gCreateRoomWorldID, "click")
end

function lobbyMapArchiveListCtrl:RefreshBuyArchiveCount()
  local mainFilterType = self.model:GetMainFilterType()
  threadpool:work(function()
    self.view:RefreshBuyArchiveData(mainFilterType)
  end)
end

function lobbyMapArchiveListCtrl:ARFactory_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if GetInst("UIManager"):CheckUINeedPkg("ShopARFactory") then
    self:SetOpenOtherUI()
    self:StandReportClickEvent("MINI_MAPINFO_UPLOAD_TOP", "StarStorage")
    gb_ShowARFactoryView()
    getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  end
end

function lobbyMapArchiveListCtrl:AccountBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:SetOpenOtherUI()
  self:StandReportClickEvent("MINI_MAPINFO_UPLOAD_TOP", "AccountManage")
  LobbyFrameAccountBtn_OnClick()
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
end

function lobbyMapArchiveListCtrl:ActionBtn_OnClick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:SetOpenOtherUI()
  self:StandReportClickEvent("MINI_MAPINFO_UPLOAD_TOP", "Action")
  LobbyFrameUseActionBtn_OnClick()
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
end

local mouseMove = false
local rotateAngle = 0

function lobbyMapArchiveListCtrl:RoleRotateView_OnMouseDown()
  self.model:SetModelViewAngle(self.view:GetRoleView():getRotateAngle())
  rotateAngle = self.view:GetRoleView():getRotateAngle()
  mouseMove = false
end

function lobbyMapArchiveListCtrl:IsMouseMove()
  return mouseMove
end

function lobbyMapArchiveListCtrl:RoleRotateView_OnMouseMove()
  local posX = self.view:GetRoleView():getActorPosX()
  local posY = self.view:GetRoleView():getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + self.model:GetModelViewAngle()
    ActorAnimCtrl.IsAngle = false
    self.view:GetRoleView():setRotateAngle(angle)
    if math.abs(rotateAngle - angle) >= 5 then
      mouseMove = true
    end
  end
end

function lobbyMapArchiveListCtrl:RoleRotateView_OnMouseUp()
  if AccountManager.check_standalone and AccountManager:check_standalone() then
    return
  end
  if not self:IsMouseMove() then
    self:SetOpenOtherUI()
    if not getkv("lobbymaproleclick") then
      local particles = self:GetParticles()
      if particles and gFunc_isFileExist(particles) then
        self:setHandViewShow(false)
        getglobal("lobbyMapArchiveListBkgEffect"):deleteBackgroundEffect(particles)
      end
    end
    setkv("lobbymaproleclick", true)
    self:RoleViewReset()
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    if lobbyIsAvtModel then
      local inst = GetInst("SkinShopRecommendConfig")
      local tabData = inst:getTabData()
      ShopJumpTabView(shoptabDta.customSkinLib, nil, {
        tabType = tabData.ownedCustomSkinLib.index
      })
    elseif lobbyIsSkinModel then
      ShopJumpTabView(shoptabDta.skinLib, nil, {tabType = 2})
    else
      ShopJumpTabView(shoptabDta.role)
    end
    self:StandReportClickEvent("MINI_MAPINFO_UPLOAD_TOP", "MyAvatar")
  end
end

function lobbyMapArchiveListCtrl:setHandViewShow(show)
  if show then
    getglobal("lobbyMapArchiveListPaoPaoIcon"):Show()
    getglobal("lobbyMapArchiveListPaoPaoJiaoIcon"):Show()
    getglobal("lobbyMapArchiveListPaoPaoText"):Show()
  else
    getglobal("lobbyMapArchiveListPaoPaoIcon"):Hide()
    getglobal("lobbyMapArchiveListPaoPaoJiaoIcon"):Hide()
    getglobal("lobbyMapArchiveListPaoPaoText"):Hide()
  end
end

function lobbyMapArchiveListCtrl:addHandAnim()
  if not getkv("lobbymaproleclick") and gFunc_isFileExist(particles) then
    getglobal("lobbyMapArchiveListBkgEffect"):addBackgroundEffect(particles, 0, 150, 50, 3)
    self:setHandViewShow(true)
  end
end

function lobbyMapArchiveListCtrl:ChangeView_OnClick()
end

function lobbyMapArchiveListCtrl:SetRoleView()
  print("****role:lobbyMapArchiveListCtrl:SetRoleView")
  local fbkg = getglobal("lobbyMapArchiveListBkg")
  fbkg:SetTexture("ui/mobile/texture0/bigtex/dtxx_beijingtu.png")
  CheckLobbyAvtMode()
  local enterAnimID = self.model:GetEnterRandomAnim(lobbyIsSkinModel and 2 or lobbyIsAvtModel and 3 or 1)
  self.model:SetCurRoleViewAnimSeqID(enterAnimID)
  self.model:SetEnterAnim(enterAnimID)
  local roleview = self.view:GetRoleView()
  local actorBody = roleview:getActorBody(0)
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleview:detachActorBody(actorBody)
    else
      actorBody:detachUIModelView(roleview)
    end
  end
  local player
  if lobbyIsAvtModel then
    player = GetPlayer2Model()
  else
    player = GetPlayer2Model()
    if player == nil then
      return
    end
  end
  player:stopAnimBySeqId(100108)
  player:stopAnimBySeqId(100100)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleview:attachActorBody(player, 0, false)
  else
    player:attachUIModelView(roleview, 0, false)
  end
  player:setScale(1)
  if player and t_exhibition.mood_icon and t_exhibition.mood_icon ~= "" then
    print("mood_icon = " .. t_exhibition.mood_icon)
    local id, effect = ZoneGetModeViewAnimId(t_exhibition.mood_icon)
    if player == nil then
      return
    end
    player:stopAnimBySeqId(id)
    if effect and "" ~= effect then
      print("ZoneStopPlayAnim:222:" .. ", effect = " .. effect)
      local exhibitionCenterRoleView = getglobal(t_exhibition:getModelViewUiName())
      if exhibitionCenterRoleView:IsShown() then
        exhibitionCenterRoleView:stopEffect(effect, 0)
      end
    end
  end
  roleview:setRotateAngle(0)
  roleview:playActorAnim(enterAnimID, 0)
  player:setAnimSwitchIsCall(true)
  roleview:playEffect(1038, 0)
  local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfo)
  local skinModel = AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      if skinDef.ShowTimeEffect ~= nil and enterAnimID == 100108 then
        roleview:playEffect(skinDef.ShowTimeEffect, 0)
      end
      local bgPath = ""
      if skinDef.BackgroundPic ~= "" then
        bgPath = string.format("ui/mobile/texture0/bigtex/%s.png", skinDef.BackgroundPic)
        if gFunc_isFileExist(bgPath) then
          fbkg:SetTexture(bgPath)
        end
      end
      if skinDef.BackgroundAnim ~= "" then
        bgPath = string.format("ui/models/%s.omod", skinDef.BackgroundAnim)
        roleview:setBackground(bgPath)
      else
        roleview:setBackground("")
      end
    end
  end
end

function lobbyMapArchiveListCtrl:RoleViewReset()
end

function lobbyMapArchiveListCtrl:Update()
  if not self.view.root:IsShown() then
    return
  end
  self.model:UpdateChangeAnimCountdown(arg1)
  if self.model:GetChangeAnimCountdown() >= self.model:GetChangeAnimTotalTime() then
    self.model:SetChangeAnimCountdown(0)
    self.model:ResetChangeAnimTotalTime()
    local curAnim = self.model:GetRandomAnim(lobbyIsSkinModel and 2 or lobbyIsAvtModel and 3 or 1)
    if curAnim then
      self.view:GetRoleView():playActorAnim(curAnim, 0)
      self.model:SetCurRoleViewAnimSeqID(curAnim)
    end
  end
  self:DoGuideFingerAction()
end

local ReportEventTbl = {
  "-",
  "GameProgress",
  "AccountManage",
  "StarStorage",
  "PluginStorage"
}

function lobbyMapArchiveListCtrl:StandReportMyMapViewEvent()
  if self:CurSelectedTabIsMyAllMap() then
    for _, v in ipairs(ReportEventTbl) do
      standReportEvent(4, "MINI_MAPINFO_UPLOAD_TOP", v, "view")
    end
    if IsMapDetailInfoShown() then
      GetInst("UIManager"):GetCtrl("MapDetailInfo"):StandReportMyMapViewEvent()
    else
      standReportEvent(4, "MINI_MAPINFO_UPLOAD_TOP", "Action", "view")
      standReportEvent(4, "MINI_MAPINFO_UPLOAD_TOP", "MyAvatar", "view")
    end
  end
end

function lobbyMapArchiveListCtrl:StandReportClickEvent(cID, oID, eventTb)
  standReportEvent(4, cID, oID, "click")
end

function lobbyMapArchiveListCtrl:CurSelectedTabIsMyAllMap()
  return self.model:GetMainFilterType() == self.define.TOP_SELECTED_CLASSIFY.MY_ALL
end

function lobbyMapArchiveListCtrl:updateCollectView(isNotReq)
  GetInst("lobbyService"):ReqMyFavoritesMapLists({
    callback = function()
      if self.model:GetSubFilterType() == self.define.SUB_TAB_CLASSIFY.FAVORITES then
        self:RefreshArchiveMapList()
      end
    end
  })
  if not isNotReq then
    ReqCollectMaps()
  end
end

function lobbyMapArchiveListCtrl:GuideContentNextBtn_OnClick()
  local step = self.model:GetGuideStep()
  if step and step == 3 then
    return
  end
  self:DoGuide()
end

function lobbyMapArchiveListCtrl:DoGuide()
  if not self:CanGuide() then
    self.model:SetGuideStep(0)
    self.view:ShowGuide(0)
    return
  end
  local step = self.model:GetGuideStep()
  if step and 3 < step then
    if CreateMapGuideStep == 2 then
      CreateMapGuideStep = 3
    end
    self.view:ShowGuide(0)
    return
  end
  if not (step and 1 <= step) or not (step <= 3) then
    self.view:ShowGuide(0)
    return
  else
    self.model:SetGuideStep(step + 1)
    self.view:ShowGuide(step)
  end
end

function lobbyMapArchiveListCtrl:DoGuideFingerAction()
  if not self:CanGuide() then
    return
  end
  if not self.define.FingerScale then
    self.define.FingerScale = 1
  end
  if not self.define.ScaleSpeed then
    self.define.ScaleSpeed = 0.1
  end
  local FingerScale = self.define.FingerScale
  local ScaleSpeed = self.define.ScaleSpeed
  local finger = self.view:GetFinger()
  if finger:IsShown() then
    FingerScale = FingerScale + ScaleSpeed
    if 1.3 < FingerScale then
      FingerScale = 1.3
      ScaleSpeed = -0.05
    elseif FingerScale < 1 then
      FingerScale = 1
      ScaleSpeed = 0.05
    end
    local width = 100 * FingerScale
    local height = 100 * FingerScale
    finger:SetSize(width, height)
    self.define.FingerScale = FingerScale
    self.define.ScaleSpeed = ScaleSpeed
  end
end

function lobbyMapArchiveListCtrl:CanGuide()
  return GameUIGuideStep == 1 or GameUIGuideStep == 2
end

function lobbyMapArchiveListCtrl:SliderShow()
  self.view:SliderBkgShow(true)
end

function lobbyMapArchiveListCtrl:SliderHide()
  self.view:SliderBkgShow(false)
end

function lobbyMapArchiveListCtrl:isHistroyList()
  return self.model:GetMainFilterType() == self.define.TOP_SELECTED_CLASSIFY.MY_HISTORY
end

function lobbyMapArchiveListCtrl:isFavoritesList()
  return self.model:GetMainFilterType() == self.define.TOP_SELECTED_CLASSIFY.MY_FAVORITES
end

function lobbyMapArchiveListCtrl:isMyMapList()
  return self.model:GetMainFilterType() == self.define.TOP_SELECTED_CLASSIFY.MY_ALL
end

function lobbyMapArchiveListCtrl:CurMainFilterType()
  return self.model:GetMainFilterType()
end

function lobbyMapArchiveListCtrl:CurSubType()
  return self.model:GetSubFilterType()
end

function lobbyMapArchiveListCtrl:refreshAfterHistoryDelete()
  GetInst("lobbyService"):ReqHistoryMapLists({
    callback = function(historyMapArchiveList, noRefresh)
      if self.model:GetSubFilterType() == self.define.SUB_TAB_CLASSIFY.HISTORY then
        self:RefreshArchiveMapList()
        local filterType = self.model:GetSubFilterType()
        local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType, false)
        if not archiveMapDataList or #archiveMapDataList <= 0 then
          GetInst("UIManager"):Close("MapDetailInfo")
        end
      end
    end
  })
end

function lobbyMapArchiveListCtrl:ClearAllBtn_OnClick()
  local function callback(flag, data)
    if flag == "left" then
      local worldList = AccountManager:getMyWorldList()
      
      IsNeedReset = true
      while true do
        local worldNum = worldList:getNumWorld()
        if worldNum < 0 then
          return
        end
        local worldInfo = worldList:getWorldDesc(worldNum - 1)
        if not worldInfo then
          return
        end
        local worldId = worldInfo.worldid
        AccountManager:requestDeleteWorld(worldId)
      end
    end
  end
  
  local titles = "\231\161\174\232\174\164\232\166\129\230\184\133\231\169\186\229\133\168\233\131\168\229\173\152\230\161\163\230\149\176\230\141\174\239\188\159\n(\232\139\165\229\173\152\230\161\163\230\149\176\230\141\174\230\175\148\232\190\131\229\164\167\239\188\140\229\143\175\232\131\189\233\156\128\232\138\177\232\180\185\232\190\131\233\149\191\231\154\132\230\151\182\233\151\180\239\188\140\232\175\183\232\128\144\229\191\131\231\173\137\229\190\133\227\128\130\227\128\130)"
  MessageBox(5, titles, callback, nil)
end

function lobbyMapArchiveListCtrl:GetCurSelectId(worldInfo)
  if worldInfo then
    if self:isFavoritesList() or self:isHistroyList() then
      return worldInfo.fromowid
    else
      return worldInfo.worldid
    end
  else
    return GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  end
end

function lobbyMapArchiveListCtrl:UpdateBtn_Onclick()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:SetOpenOtherUI()
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Upload", "click")
  if GetInst("UploadMapMgr") and GetInst("UploadMapMgr"):IsSupportMapUploadV2() then
    DebugUploadMap("\231\130\185\229\135\187\230\150\176\228\184\138\228\188\160\229\136\151\232\161\168\230\140\137\233\146\174")
    GetInst("UploadMapMgr"):OpenUIMapUploadList()
  else
    DebugUploadMap("\231\130\185\229\135\187\230\151\167\228\184\138\228\188\160\229\136\151\232\161\168")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/common"
    })
    GetInst("MiniUIManager"):OpenUI("MapUploadDetails", "miniui/miniworld/newMapUpload", "MapUploadDetailsAutoGen", {
      filterType = self.model:GetSubFilterType(),
      getDataFunc = function(fType)
        return self.model:GetArchiveListDataByFilterType(fType, true)
      end
    })
  end
end

function lobbyMapArchiveListCtrl:GetItemMapStatusEnum(owid)
  if self.define.StatusTextDic and next(self.define.StatusTextDic) and self.define.StatusTextDic[owid] then
    return self.define.StatusTextDic[owid].enum
  end
end

function lobbyMapArchiveListCtrl:GetCurTab()
  local mainFilterType = self.model:GetMainFilterType()
  if mainFilterType == self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD then
    local subFilterType = self.model:GetSubFilterType()
    if subFilterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD then
      return 1
    elseif subFilterType == self.define.SUB_TAB_CLASSIFY.POPULAR then
      return 2
    end
  elseif mainFilterType == self.define.TOP_SELECTED_CLASSIFY.MY_HISTORY then
    return 3
  elseif mainFilterType == self.define.TOP_SELECTED_CLASSIFY.MY_FAVORITES then
    return 4
  end
end

function lobbyMapArchiveListCtrl:GetLobbyTabABResult()
  return true
end

function lobbyMapArchiveListCtrl:OnShow()
  LastOpenLobbyBaseUI = "lobbyMapArchiveList"
  if self:GetLobbyTabABResult() then
    self:MyMapList_Btn(true)
  else
    self:DownLoadMapList_Btn(true)
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetSceneId(4)
  end
  GetInst("MiniUIGuideMgr"):HidePopupDialog()
  GetInst("MiniUIGuideMgr"):AddGuideBlock(2)
  threadpool:work(function()
    threadpool:wait(0)
    GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
    self:U1CheckGuide()
  end)
  threadpool:work(function()
    if GetInst("UploadMapMgr"):IsSupportMapUploadV2() then
      GetInst("UploadMapMgr"):LoadUnLoadMapList()
      if GetInst("UploadMapMgr"):IsSupportAutoUpdateWhenEnter() then
        GetInst("UploadMapMgr"):AutoUploadMapList()
      else
        DebugUploadMap("\229\133\179\233\151\173\232\191\155\229\133\165\229\173\152\230\161\163\228\184\173\229\191\131\232\135\170\229\138\168\228\184\138\228\188\160")
      end
    else
      DebugUploadMap("\228\184\141\230\148\175\230\140\129\232\191\155\229\133\165\229\173\152\230\161\163\228\184\173\229\191\131\232\135\170\229\138\168\228\184\138\228\188\160\229\156\176\229\155\190")
    end
    GetInst("CloudArchiveService"):RegiestUploadEvent()
  end)
  self.isOpenOtherUI = false
  GetInst("eventMgr"):register(EnumGameEvent.Player_Seat_Info_Refresh, self.onPlayerSeatInfoRefresh, self)
end

function lobbyMapArchiveListCtrl:OnHide()
  GetInst("eventMgr"):unRegister(EnumGameEvent.Player_Seat_Info_Refresh, self.onPlayerSeatInfoRefresh, self)
end

function lobbyMapArchiveListCtrl:ResetAbResult()
  self.view:SetPopularBtnShow(GetLobbyArchiveListAbTestResult())
  self.view:PopularBtnVisible()
end

function lobbyMapArchiveListCtrl:ShowPopularRedPoint()
  if self.bFirstShow and self.view:GetIsPopularBtnShow() then
    local downloadmapList = self.model:GetDownLoadArchiveMapListData()
    local subFilterType = self.model:GetSubFilterType()
    if subFilterType == self.define.SUB_TAB_CLASSIFY.DOWNLOAD and downloadmapList and 0 < #downloadmapList then
      local mapList = self.model:GetPopularArchiveMapListData()
      if mapList and 0 < #mapList then
        self.bFirstShow = false
        GetInst("RedPointManager"):ShowArchiveDownloadRedTag("lobbyMapArchiveListArchiveFrameTapPopular", #mapList, "popular_redspot")
      end
    end
  end
end

function lobbyMapArchiveListCtrl:ShowDownloadRedPoint()
  self.model:AddDownloadMapNums()
  GetInst("RedPointManager"):ShowArchiveDownloadRedTag("lobbyMapArchiveListArchiveFrameTapAll", self.model:GetDownloadMapNums(), "download_redspot")
end

function lobbyMapArchiveListCtrl:onPlayerSeatInfoRefresh(eventType)
  print("lobbyMapArchiveListCtrl:onPlayerSeatInfoRefresh eventType=", eventType)
  GetPlayer2Model()
end

function lobbyMapArchiveListCtrl:SetOpenOtherUI(type)
  self.isOpenOtherUI = true
  GetInst("MiniUIGuideMgr"):SkipCurGuideStep()
end

function lobbyMapArchiveListCtrl:GetOpenOtherUI()
  return self.isOpenOtherUI
end

function lobbyMapArchiveListCtrl:U1CheckGuide()
  if GetInst("MiniUIGuideMgr") then
    local function onGuideFinish(isSkip, data)
      DebugGuideLog("[lobbyMapArchiveListCtrl:onGuideFinish]isSkip=", isSkip, ",data=", data)
    end
    
    local ret = GetInst("MiniUIGuideMgr"):U1CheckGuide({
      SceneId = EGuideScene.Single
    }, true, onGuideFinish)
    if ret then
      local guideStepData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
      local guideId = guideStepData.GuideId
      DebugGuideLog("[lobbyMapArchiveListCtrl]guideId=", guideId)
      if guideId == EGuideId.Archive_Popup_All or guideId == EGuideId.Archive_Focus_CreateMap then
        GetInst("MiniUIGuideMgr"):ContinueCurGuide()
        if guideId == EGuideId.Archive_Popup_All then
          GetInst("MiniUIGuideMgr"):AddGuideBlock(2)
          GetInst("MiniUIGuideMgr"):DisplayGuide(false, true)
          threadpool:work(function()
            threadpool:wait(0)
            threadpool:wait(0.5)
            GetInst("MiniUIGuideMgr"):DisplayGuide(true, true)
            GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
          end)
        end
      else
        ShowLoadLoopFrame2(true, "U1CheckGuide")
        threadpool:work(function()
          local listMapInfo = GetInst("lobbyDataManager"):GetMyAllArchiveMapListDataNew()
          if listMapInfo and 0 < #listMapInfo then
            GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):MyMapList_Btn()
            threadpool:wait(1)
            GetInst("MiniUIGuideMgr"):ContinueCurGuide()
          else
            DebugGuideLog("\228\184\141\230\152\175\230\136\145\231\154\132\229\156\176\229\155\190\239\188\140\232\183\179\232\191\135\229\188\149\229\175\188")
            GetInst("MiniUIGuideMgr"):SkipCurGuideStep()
          end
          ShowLoadLoopFrame2(false, "U1CheckGuide")
        end)
      end
      if getglobal("PopularRecommend") and getglobal("PopularRecommend"):IsShown() then
        GetInst("UIManager"):Close("PopularRecommend")
      end
    end
  else
    print("hanwo>>\230\150\176\230\137\139\229\188\149\229\175\188 \230\151\160\230\179\149\232\142\183\229\143\150MiniUIGuideMgr")
  end
end

function lobbyMapArchiveListCtrl:ArchiveOnCLick()
  self:SetOpenOtherUI()
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  self:StandReportClickEvent("MINI_MAPINFO_UPLOAD_TOP", "GameProgress")
  GetInst("UIManager"):Open("PlayerArchiveSlots")
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
end

function lobbyMapArchiveListCtrl:IsNewUserFirstEnter()
  if self:IsNewUser() then
    local showTimes = getkv("recommend_page") or 0
    if showTimes <= 0 then
      setkv("recommend_page", 1)
      return true
    end
  end
  return false
end

function lobbyMapArchiveListCtrl:ArchiveItemSelectByIndex(index)
  self:SetCurSelectMapArchiveData(index)
  self.view:updateCellSelect(index - 1, self:GetCurSelectedArchiveMapListCount())
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  ArchiveWorldDescWorldId = worldid
  ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
  self.view:SaveCurSelectedCellStatus(worldid)
  if not IsUIFrameShown("MapDetailInfo") and not ClientCurGame:isInGame() then
    GetInst("UIManager"):Open("MapDetailInfo")
  else
    GetInst("UIManager"):GetCtrl("MapDetailInfo"):Refresh()
  end
  local filterType = self.model:GetSubFilterType()
  if filterType == self.define.SUB_TAB_CLASSIFY.POPULAR then
    local mapArchiveList = self.model:GetArchiveListDataByFilterType(filterType)
    local thumbinail = mapArchiveList[index].thumbnail
    GetInst("UIManager"):GetCtrl("MapDetailInfo"):RefreshMapPic(thumbinail)
    standReportEvent(4, "MINI_ARCHIVEMAP_RECOMMENDATION_1", "SmallContentCard", "click", {slot = index, cid = worldid})
    self.curCell = cell
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  if self:CanGuide() then
    self:DoGuide()
  end
end

function lobbyMapArchiveListCtrl:HideNotDownloadIcon()
  if self.curCell then
    self.view:HideNotDownloadIcon(self.curCell)
  end
end

function lobbyMapArchiveListCtrl:IsNewUser()
  return self.view:IsNewUser()
end

function lobbyMapArchiveListCtrl:TapPopularSelected_OnClick(noClick)
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.POPULAR)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.POPULAR)
  self.model:GetPopularArchiveMapListData(true)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("UIManager"):Close("MapDetailInfo")
  GetInst("RedPointManager"):HideArchiveDownloadRedTag("lobbyMapArchiveListArchiveFrameTapPopular")
  if not noClick then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Recommendation", "click")
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(self.define.SUB_TAB_LabelId.POPULAR)
  end
end

function lobbyMapArchiveListCtrl:IsPopularUIShow()
  local subFilterType = self.model:GetSubFilterType()
  return subFilterType == self.define.SUB_TAB_CLASSIFY.POPULAR
end

function lobbyMapArchiveListCtrl:RefreshPopularArchiveMapList()
  print("====lobbyMapArchiveListCtrl:RefreshArchiveMapList====")
  self.view:CleanStatusContentReport()
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType, false)
  if archiveMapDataList and next(archiveMapDataList) then
    self.view:RefreshArchiveList(archiveMapDataList, true)
  else
    self.view:RefreshNoArchiveList(filterType)
    if IsUIFrameShown("MapDetailInfo") then
      GetInst("UIManager"):Close("MapDetailInfo")
    end
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
end

function GetLobbyArchiveListAbTestResult()
  if ABTestMgr.IsABHitExpAccount then
    return ABTestMgr.IsABHitExpAccount("work_home_new_recommend")
  end
  return false
end

function lobbyMapArchiveListCtrl:isPopularList()
  local mainFilter = self.model:GetMainFilterType()
  local subFilter = self.model:GetSubFilterType()
  return self.model:GetMainFilterType() == self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD and subFilter == self.define.SUB_TAB_CLASSIFY.POPULAR
end

function lobbyMapArchiveListCtrl:InvokeDelWorld()
  threadpool:delay(0.1, function()
    local worldNum = #self.model:GetCanCleanMap()
    if worldNum <= 0 or self.stopDel then
      self.stopDel = false
      if os.time() - self.delStartTime > 2 then
        local MessageBoxFrame = getglobal("MessageBoxFrame")
        if MessageBoxFrame then
          MessageBoxFrame:Hide()
        end
      else
        threadpool:delay(1, function()
          local MessageBoxFrame = getglobal("MessageBoxFrame")
          if MessageBoxFrame then
            MessageBoxFrame:Hide()
          end
        end)
      end
      print("del complete ")
      return
    end
    self:LoopDelMap()
  end)
end

function lobbyMapArchiveListCtrl:LoopDelMap()
  local worldList = self.model:GetCanCleanMap()
  local worldNum = #self.model:GetCanCleanMap()
  local titles = string.format(GetS(50398) .. "\n" .. GetS(50399), tostring(self.maxNum - worldNum + 1) .. "/" .. tostring(self.maxNum))
  MessageBox(66, titles, function()
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Map_clear_interrupt", "click")
    self.stopDel = true
  end)
  local worldId = worldList[worldNum].worldid
  local serMapInfo = AccountManager:findWorldDesc(worldId)
  print("AccountManager:requestDeleteWorld", worldId)
  AccountManager:requestDeleteWorld(worldId)
  self:InvokeDelWorld()
end

function lobbyMapArchiveListCtrl:CleanBtn_OnClick()
  self:SetOpenOtherUI()
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Map_clear", "click")
  local mapListData = self.model:GetCanCleanMap()
  
  local function callback(flag, data)
    if flag == "left" then
      standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Map_clear_popup", "click")
      IsNeedReset = true
      self.stopDel = false
      self.maxNum = #mapListData
      print("self.model:GetDownLoadArchiveMapListData()", self.maxNum)
      self.delStartTime = os.time()
      self:InvokeDelWorld()
    end
  end
  
  local size = 0
  for i, v in ipairs(mapListData) do
    local mapSize = 0
    local serMapInfo = AccountManager:findWorldDesc(v.worldid)
    local openpushtype = serMapInfo.openpushtype
    if serMapInfo and tonumber(serMapInfo.fileSize) ~= 0 then
      if openpushtype < 3 then
        mapSize = getMapSizeWithoutZip(v.worldid)
      else
        mapSize = getMapSizeWithoutZip(v.worldid)
      end
    else
      mapSize = getMapSizeWithoutZip(v.worldid)
    end
    print("get size is ", mapSize)
    size = size + mapSize
  end
  local titles = string.format(GetS(50234) .. "\n" .. GetS(50236), string.format("%0.2f", size / 1048576))
  print("invoke show tip msg")
  MessageBox(5, titles, callback, nil)
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Map_clear_popup", "view")
end

function lobbyMapArchiveListCtrl:StartReport()
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "-", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MyMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "DownloadMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "HistoryMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "CollectionMap", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "CreateMap", "view")
  if self:isMyMapList() and GetMoreSurvivalABTest() then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MoreSurvival", "view")
  else
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MoreMap", "view")
  end
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Close", "view")
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "Upload", "view")
end

function lobbyMapArchiveListCtrl:GetMyAllArchiveMapList_NoHalfCloudArchiveNum()
  return self.model:GetMyAllArchiveMapList_NoHalfCloudArchiveNum()
end

function lobbyMapArchiveListCtrl:OnArchiveListCharge(eventName, msg)
  DebugCloudArchiveLog("lobbyMapArchiveListCtrl:OnArchiveListCharge", eventName, table.tostring(msg))
  local show_worldid = msg.show_worldid
  self:MyMapList_Btn()
  local OverseaPolisyFrameTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
    self:ArchiveItemSelectByIndex(1)
    self:RefreshBuyArchiveCount()
  end, 0.5, 0, 0, false)
  if GetInst("UploadMapMgr"):IsSupportMapUploadV2() then
    GetInst("UploadMapMgr"):LoadUnLoadMapList()
  end
end
