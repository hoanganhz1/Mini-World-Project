local MapArchiveListCtrl = Class("MapArchiveListCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function MapArchiveListCtrl:Create(param)
  return ClassList.MapArchiveListCtrl.new(param)
end

function MapArchiveListCtrl:Init(param)
  self.CloudArchiveService = GetInst("CloudArchiveService")
  self.cellList = {}
  RequestBoughtArchiveNum()
  if param and param.noReqShop then
    DebugGuideLog("\229\188\149\229\175\188\232\191\144\232\161\140\228\184\173\230\151\160\233\156\128\232\175\183\230\177\130\229\149\134\229\159\142")
  else
    ShopInit()
  end
end

function MapArchiveListCtrl:OnShow()
  LastOpenLobbyBaseUI = "MapArchiveList"
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MpaArchive_MapImageDownLoadSuccess, self.OnImgDownLoadSuccess, self)
end

function MapArchiveListCtrl:OnImgDownLoadSuccess(event, worldid)
  for index, v in ipairs(self.cellList) do
    local archiveMapDataList = self.model:GetCurArchiveListData()
    local cellData = self.model:MakeMapCellData(index, archiveMapDataList)
    if cellData.worldid == worldid then
      self.model:RecordCellStatusDic(cellData.worldid, cellData)
      cellData.progressData = self.model:GetUploadAndDownloadProgressData(cellData.worldid)
      self.view:UpdateMapCell(index, v, cellData)
    end
  end
  self:ShowMapDetailByIndex(self.currentIndex, true)
  GetInst("MiniUIManager"):GetCtrl("NewMapDetail"):UpdateMapCoverImage()
end

function MapArchiveListCtrl:Start()
  self.model = self.model
  self.view = self.view
  self.define = self.model.define
  self.view:SetDefine(self.model.define)
  getglobal("lobbyMapArchiveList"):setUpdateTime(0.05)
  GetInst("lobbyService"):Init()
  self:RegisterEvent("GE_WORLDLIST_CHANGE")
  self:RegisterEvent("GIE_NET_CHANGE")
  self:RegisterEvent("GIE_RSCONNECT_RESULT")
  self:RegisterEvent("GE_WORLD_CHANGE")
  self:RegisterEvent("GIE_NET_ANOMALY")
  self:RegisterEvent("GE_MAP_LOADED_RESULT")
  self:RegisterEvent("GE_GAME_RESUME_FRONT")
  self:RegisterEvent("UI_Fresh_COLLECT_TAPPAGE")
  self:RegisterEvent("GE_ACTORBODY_ANIM_END")
  self:AddGameEvent()
  self.define.StatusEnum = GetInst("lobbyDataManager"):GetMapDetailPanelUIConfig()
  IsNeedReset = true
  self.view:SetPopularBtnShow(self:GetLobbyArchiveListAbTestResult())
  self:StopBaseUpdate()
  self.baseUpdate = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, handler(self, self.OnUpdate), 0.03333333333333333, -1, 0, false)
end

function MapArchiveListCtrl:OnUpdate(dt)
  for index, componentList in pairs(self.view.cellComponentList) do
    for key, component in pairs(componentList) do
      if component.OnUpdate then
        component:OnUpdate(dt)
      end
    end
  end
end

function MapArchiveListCtrl:StopBaseUpdate()
  if self.baseUpdate then
    GetInst("MiniUIScheduler"):unreg(self.baseUpdate)
  end
end

function MapArchiveListCtrl:onRemove()
  if GetInst("MiniUIManager"):GetCtrl("NewMapDetail") then
    GetInst("MiniUIManager"):CloseUI("NewMapDetailAutoGen")
  end
  local param = self.model:GetIncomingParam()
  self:StopBaseUpdate()
  UnsubscribeGameEvent(nil, GameEventType.WorldListChange, self.worldListChangeEvent)
  UnsubscribeGameEvent(nil, GameEventType.WorldChange, self.worldChangeEvent)
end

function MapArchiveListCtrl:AddGameEvent()
  self.worldListChangeEvent = SubscribeGameEvent(nil, GameEventType.WorldListChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldListChange, context)
    arg1 = GameEventType.WorldListChange
    self:HandleEvent()
  end)
  self.worldChangeEvent = SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:HandleEvent()
  end)
end

function MapArchiveListCtrl:HandleEvent()
  if not GetInst("MiniUIManager"):IsShown("MapArchiveList") then
    return
  end
  if not self.firstTimesRefreshFinish then
    DebugMapArchiveLog("MapArchiveListCtrl GameEventType.WorldListChange init not finish")
    return
  end
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  DebugMapArchiveLog("MapArchiveListCtrl:HandleEvent eventName =", eventName)
  if eventName == GameEventType.WorldListChange then
    local Timer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
      self:Refresh()
    end, 0.5, 0, 0, false)
  elseif eventName == GameEventType.WorldChange then
    local ge = GameEventQue:getCurEvent()
    local wid = ge.body.worldchange.owid
    self:OnWorldChange(wid)
  end
end

function MapArchiveListCtrl:GetLobbyArchiveListAbTestResult()
  if ABTestMgr.IsABHitExpAccount then
    return ABTestMgr.IsABHitExpAccount("work_home_new_recommend")
  end
  return false
end

function MapArchiveListCtrl:Refresh(firstTimes)
  DebugMapArchiveLog("MapArchiveListCtrl:Refresh start", firstTimes)
  local param = self.model:GetIncomingParam()
  if param and param.UpdateView == false then
    return
  end
  if firstTimes then
    self.view:InitTopTags(self.model:GetTopTagsConfig())
  end
  gCurrentSelectWorldId = 0
  if firstTimes then
    DebugGuideLog("\230\163\128\230\181\139\229\173\152\230\161\163\228\184\173\229\191\131\231\154\132\229\188\149\229\175\188")
    GetInst("MiniUIGuideMgr"):U1CheckGuide({
      SceneId = EGuideScene.Single
    }, true)
    local curStepData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if curStepData then
      if curStepData.GuideId == EGuideId.Archive_Focus_MyMap_Exit_V2 or curStepData.GuideId == EGuideId.Archive_Focus_MyMap_V2 or curStepData.GuideId == EGuideId.Archive_Focus_DownloadMap_V2 or curStepData.GuideId == EGuideId.Archive_Focus_CreateMap_Exit_V2 then
        DebugGuideLog("\231\173\137\229\190\133\229\156\176\229\155\190\229\136\151\232\161\168\230\184\178\230\159\147")
        GetInst("MiniUIGuideMgr"):AddGuideBlock(2)
        if curStepData.GuideId == EGuideId.Archive_Focus_DownloadMap_V2 then
          self:SelectMapTag(3)
        else
          self:SelectMapTag(2)
        end
      else
        DebugGuideLog("\231\171\139\229\141\179\230\137\167\232\161\140\229\188\149\229\175\188")
        if curStepData.GuideId == EGuideId.Archive_Unlock_MyMap_V2 then
          self:SelectMapTag(2)
        end
        GetInst("MiniUIGuideMgr"):ContinueCurGuide()
      end
    end
    if not IsStandAloneMode() then
      DebugMapArchiveLog("MapArchiveListCtrl:Refresh not IsStandAloneMode")
    end
    DebugMapArchiveLog("MapArchiveListCtrl:Refresh EnterArchiveListFilterBy:", EnterMainMenuInfo.EnterArchiveListFilterBy)
    if EnterMainMenuInfo.EnterArchiveListFilterBy then
      self:RefreshListByType(EnterMainMenuInfo.EnterArchiveListFilterBy)
      EnterMainMenuInfo.EnterArchiveListFilterBy = nil
    else
      self:AllMapList_Btn()
      self.view:SelectTopTag(1)
    end
    self:ShowMapDetailByIndex(1)
  else
    self:RefreshArchiveMapList(true)
    self:ShowMapDetailByIndex(self.currentIndex or 1)
  end
  self.model:MapArchiveListChanged()
  self:StartReport()
  self.firstTimesRefreshFinish = true
end

function MapArchiveListCtrl:RefreshListByType(filterType)
  if filterType == self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD_AND_ALL then
    self:AllMapList_Btn()
    self.view:SelectTopTag(1)
  elseif filterType == self.define.TOP_SELECTED_CLASSIFY.MY_ALL then
    self:MyMapList_Btn(true)
    self.view:SelectTopTag(2)
  elseif filterType == self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD then
    self:DownLoadMapList_Btn()
    self.view:SelectTopTag(3)
  end
end

function MapArchiveListCtrl:OnWorldChange(wid)
  DebugMapArchiveLog("MapArchiveListCtrl:OnWorldChange", wid)
  local lastStatusData = deep_copy_table(self.model:GetUploadAndDownloadProgressData(wid))
  local retOK, progressData = self.model:MakeUploadAndDownloadProgressData(wid)
  local index = self.model:GetIndexInCurArchiveListData(wid)
  if retOK and 0 < index then
    local archiveMapDataList = self.model:GetCurArchiveListData()
    local itemData = archiveMapDataList[index]
    
    local function refreshMapDetail()
      local cellData = self.model:MakeMapCellData(index, archiveMapDataList)
      DebugMapArchiveLog("progressValue >= 100 need reload and refresh", wid)
      cellData.progressData = progressData
      self.model:RecordCellStatusDic(wid, cellData)
      local itemObj = self.cellList[index]
      self.view:UpdateMapCell(index, itemObj, cellData)
      self:ShowMapDetailByIndex(index)
    end
    
    local worldInfo = AccountManager:findWorldDesc(wid)
    DebugMapArchiveLog("MapArchiveListCtrl:OnWorldChange openpushtype:", worldInfo.openpushtype, "progressValue", progressData.progressValue)
    if worldInfo.openpushtype >= OPENPUSH_UPLOADING then
      if lastStatusData and lastStatusData.progressValue < 100 and progressData.progressValue >= 100 then
        refreshMapDetail()
      else
        if not lastStatusData or lastStatusData.progressValue ~= progressData.progressValue or lastStatusData.showProgressBar ~= progressData.showProgressBar then
          self.view:UpdateCellProgress(index, itemData, progressData, self.cellList)
        else
        end
      end
    elseif worldInfo.openpushtype == OPENPUSH_CLEAR then
      DebugMapArchiveLog("openpushtype = OPENPUSH_CLEAR ", index, wid)
      self.view:UpdateCellProgress(index, itemData, {showProgressBar = false, progressValue = 0}, self.cellList)
      refreshMapDetail()
    elseif lastStatusData and lastStatusData.progressValue < 100 and progressData.progressValue >= 100 then
      refreshMapDetail()
    else
      if not lastStatusData or lastStatusData.progressValue ~= progressData.progressValue then
        DebugMapArchiveLog("OPENPUSH_DOWNLOADING progressValue < 100 need refresh Progress", progressData.progressValue, wid, worldInfo.openpushtype)
      else
      end
    end
  else
    DebugMapArchiveLog("MapArchiveListCtrl:OnWorldChange no deal retOK:", retOK, "wid", wid, "index", index)
  end
end

function MapArchiveListCtrl:Reset()
  DebugMapArchiveLog("MapArchiveListCtrl:Reset")
  local eventMgr = GetInst("eventMgr")
  MiniLog("unRegister MpaArchive_MapImageDownLoadSuccess")
  eventMgr:unRegister(EnumGameEvent.MpaArchive_MapImageDownLoadSuccess, self.OnImgDownLoadSuccess, self)
end

function MapArchiveListCtrl:AddListRenderEvent()
  DebugCloudArchiveLog("AddListRenderEvent")
end

function MapArchiveListCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("MapArchiveListAutoGen")
end

function MapArchiveListCtrl:RefreshArchiveMapList(bForceRefresh)
  self.view:CleanStatusContentReport()
  local filterType = self.model:GetSubFilterType()
  local archiveMapDataList = self.model:GetArchiveListDataByFilterType(filterType, bForceRefresh)
  DebugMapArchiveLog("====MapArchiveListCtrl:RefreshArchiveMapList====", filterType)
  self.model:SetCurArchiveListData(archiveMapDataList)
  if archiveMapDataList and next(archiveMapDataList) then
    self.view:RefreshArchiveList(#archiveMapDataList)
  else
    self.view:RefreshNoArchiveList(filterType)
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
end

function MapArchiveListCtrl:Close_OnClick()
  DebugMapArchiveLog("MapArchiveListCtrl:Close_OnClick")
  DebugGuideLog("\229\133\179\233\151\173\229\173\152\230\161\163\228\184\173\229\191\131")
  if IsStandAloneMode() then
    MessageBox(5, GetS(50212), function(type)
      if type == "left" then
        standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "offlineoffconfirm", "click")
        ns_hotfix.clearErrorProtectCountPatch()
        threadpool.delay(self, 0.5, function()
          GetClientApp():GameExit(true)
        end)
        
        local function gotoLoginFrame()
          if AccountManager and AccountManager.logout then
            AccountManager:logout()
          end
          GetInst("UIManager"):HideAll()
          UIFrameMgr:hideAllFrame()
          if GetInst("MiniUIManager") then
            GetInst("MiniUIManager"):removeAllUI()
          end
          GetClientGameManagerPtr():gotoGame("MainMenuStage")
          if not getglobal("LoginScreenFrame"):IsShown() then
            getglobal("LoginScreenFrame"):Show()
            local fScale = UIFrameMgr:GetScreenScale()
            local screenWidth = GetScreenWidth()
            local screenHeight = GetScreenHeight()
            print("g_returnToLoginFrame, fScale", fScale)
            print("g_returnToLoginFrame, screenWidth", screenWidth)
            print("g_returnToLoginFrame, screenHeight", screenHeight)
            ResetScreenSize(screenWidth, screenHeight)
          end
          LoginScreenFrameShowLoginBtn()
          isLoadFinish = true
          isEnterGame = false
        end
      else
        standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "offlineoffcancel", "click")
      end
    end)
    return
  end
  GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
    SceneId = EGuideScene.Single
  })
  if IsUIStageEnable then
    self:Close()
    if not UIStageDirector:getTopStage() then
      ShowMiniLobby()
    end
  end
  if StatisticsNewWorldType == 1 then
    StatisticsNewWorldType = 0
  end
end

function MapArchiveListCtrl:CreateNewWorld_OnClick()
  print("====MapArchiveListCtrl:CreateWorldBtnClicked====")
  if GetIsOpeningRoom() then
    return
  end
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if curGuideData and (curGuideData.meta.type == "createworldguide" or curGuideData.meta.type == "exitmapbubble2") then
      local tb = {}
      tb.standby1 = curGuideData.meta.type
      local guideReport = GetInst("GuideReport")
      tb.standby2 = curGuideData.stepIndex
      guideReport:ReportData("Next", "click", tb)
    end
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.Single
    }, true)
  end
  if CreateMapGuideStep == 2 then
    CreateMapGuideStep = 3
  end
  if self:CanGuide() and self.view:IsGuideSHow() then
    self:DoGuide()
    return
  end
  GetInst("NewMapCommonControl"):RecordCurrentFilterForBack()
  threadpool:work(function()
    newlobby_LobbyFrameCreateNewWorldBtn_OnClick(true)
  end)
  IsShowRegulationsTips = true
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "CreateMap", "click")
  DebugGuideLog("\230\163\128\230\181\139\229\136\155\229\187\186\229\156\176\229\155\190\229\175\185\232\175\157\230\161\134\231\154\132\229\188\149\229\175\188")
  GetInst("MiniUIGuideMgr"):U1CheckGuide({
    SceneId = EGuideScene.SingleCreateWorld
  })
end

function MapArchiveListCtrl:TouchMask_OnClick()
  DebugMapArchiveLog("MapArchiveListCtrl:TouchMask_OnClick")
  if GetInst("MiniUIManager"):GetCtrl("NewMapDetail") then
    GetInst("MiniUIManager"):GetCtrl("NewMapDetail"):HideSettingPanel()
  end
end

function MapArchiveListCtrl:SetCurCliclkArchiveItemByOwid(owid, mapDetailOpen)
  local archiveMapDataList = self.model:GetCurArchiveListData()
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
  self.model:SaveCurSelectedCellStatus(worldid)
  if mapDetailOpen then
    local param = self.model:GetIncomingParam()
  else
    GetInst("UIManager"):Close("MapDetailInfo")
  end
end

function MapArchiveListCtrl:SetCurSelectMapArchiveData(index)
  local archiveMapDataList = self.model:GetCurArchiveListData()
  if index <= 0 or index > #archiveMapDataList then
    DebugMapArchiveLog("====MapArchiveListCtrl:SetCurSelectMapArchiveData Occurs!!!=====")
    return
  end
  self.currentIndex = index
  gCurrentSelectWorldId = archiveMapDataList[index].worldid
  gCreateRoomWorldID = gCurrentSelectWorldId
  ArchiveWorldDescWorldId = gCurrentSelectWorldId
  ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
  PEC_SetJumpToFrameName("lobbyMapArchiveList")
  GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(index)
  GetInst("lobbyDataManager"):SetCurSelectedArchiveData(archiveMapDataList[index].worldid)
end

function MapArchiveListCtrl:GetCurSelectedArchiveMapListCount()
  local archiveMapDataList = self.model:GetCurArchiveListData()
  if archiveMapDataList and next(archiveMapDataList) then
    return #archiveMapDataList
  else
    return 0
  end
end

function MapArchiveListCtrl:StartReport()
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

function MapArchiveListCtrl:CanGuide()
  return GameUIGuideStep == 1 or GameUIGuideStep == 2
end

function MapArchiveListCtrl:SliderShow()
  self.view:SliderBkgShow(true)
end

function MapArchiveListCtrl:SliderHide()
  self.view:SliderBkgShow(false)
end

function MapArchiveListCtrl:isHistroyList()
  return self.model:GetMainFilterType() == self.define.TOP_SELECTED_CLASSIFY.MY_HISTORY
end

function MapArchiveListCtrl:isFavoritesList()
  return self.model:GetMainFilterType() == self.define.TOP_SELECTED_CLASSIFY.MY_FAVORITES
end

function MapArchiveListCtrl:isMyMapList()
  return self.model:GetMainFilterType() == self.define.TOP_SELECTED_CLASSIFY.MY_ALL
end

function MapArchiveListCtrl:CurMainFilterType()
  return self.model:GetMainFilterType()
end

function MapArchiveListCtrl:CurSubType()
  return self.model:GetSubFilterType()
end

function MapArchiveListCtrl:MyMapList_Btn(noClick)
  local time = os.time()
  DebugMapArchiveLog("===MapArchiveListCtrl:MyMapList_Btn===")
  GetInst("lobbyDataManager"):SetCollectMapArchiveFlag(false)
  self.model:SetMainnFilterType(self.define.TOP_SELECTED_CLASSIFY.MY_ALL)
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.ALL)
  self.view:TitleFrameSelectBtnDisplayState(self.define.TOP_SELECTED_CLASSIFY.MY_ALL)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.ALL)
  self:RefreshArchiveMapList()
  self:SetCurSelectMapArchiveData(1)
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  if not noClick then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "MyMap", "click")
  end
end

function MapArchiveListCtrl:DownLoadMapList_Btn(noClick)
  DebugMapArchiveLog("===MapArchiveListCtrl:DownLoadMapList_Btn===")
  GetInst("lobbyDataManager"):SetCollectMapArchiveFlag(false)
  self.model:SetMainnFilterType(self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD)
  self.view:TitleFrameSelectBtnDisplayState(self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD)
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.DOWNLOAD)
  self:RefreshArchiveMapList()
  self:SetCurSelectMapArchiveData(1)
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  if not noClick then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "DownloadMap", "click")
  end
end

function MapArchiveListCtrl:AllMapList_Btn(noClick)
  DebugMapArchiveLog("===MapArchiveListCtrl:AllMapList_Btn===")
  GetInst("lobbyDataManager"):SetCollectMapArchiveFlag(false)
  self.model:SetMainnFilterType(self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD_AND_ALL)
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.DOWNLOAD_AND_MY)
  self:RefreshArchiveMapList()
  self:SetCurSelectMapArchiveData(1)
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  if not noClick then
    standReportEvent("4", "MINI_ARCHIVEMAP_MANAGEMAP_1", "DownloadMap", "click")
  end
end

function MapArchiveListCtrl:TapPopularSelected_OnClick(noClick)
  self.model:SetSubFilterType(self.define.SUB_TAB_CLASSIFY.POPULAR)
  self.view:SubTapSelectedState(self.define.SUB_TAB_CLASSIFY.POPULAR)
  self.model:GetPopularArchiveMapListData(true)
  self:SetCurSelectMapArchiveData(1)
  self:RefreshArchiveMapList()
  GetInst("RedPointManager"):HideArchiveDownloadRedTag("lobbyMapArchiveListArchiveFrameTapPopular")
end

function MapArchiveListCtrl:InitTopTags()
  DebugMapArchiveLog("====MapArchiveListView:RefreshNoArchiveList====")
end

function MapArchiveListCtrl:TopTagsListItemRenderer(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  self.view:UpdateTopTag(itemObj, index, self.model:GetTopTagsConfig())
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListener(itemObj, UIEventType_Click, function(obj, context)
    self:TopTagsOnClick(index)
  end)
end

function MapArchiveListCtrl:TopTagsOnClick(index)
  DebugMapArchiveLog("MapArchiveListCtrl:TopTagsOnClick", index)
  if index == 1 then
    self:AllMapList_Btn()
  elseif index == 2 then
    self:MyMapList_Btn()
  elseif index == 3 then
    self:DownLoadMapList_Btn()
  end
  self:ShowMapDetailByIndex(1)
end

function MapArchiveListCtrl:SelectMapTag(index)
  index = index or 1
  if index == 1 then
    EnterMainMenuInfo.EnterArchiveListFilterBy = self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD_AND_ALL
  elseif index == 2 then
    EnterMainMenuInfo.EnterArchiveListFilterBy = self.define.TOP_SELECTED_CLASSIFY.MY_ALL
  elseif index == 3 then
    EnterMainMenuInfo.EnterArchiveListFilterBy = self.define.TOP_SELECTED_CLASSIFY.MY_DOWNLOAD
  end
end

function MapArchiveListCtrl:MapListItemRenderer(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  obj = tolua.cast(obj, "miniui.GButton")
  obj:setCustomData(index)
  local archiveMapDataList = self.model:GetCurArchiveListData()
  self.cellList[index] = itemObj
  local cellData = self.model:MakeMapCellData(index, archiveMapDataList)
  cellData.progressData = self.model:GetUploadAndDownloadProgressData(cellData.worldid)
  self.model:RecordCellStatusDic(cellData.worldid, cellData)
  self.view:UpdateMapCell(index, itemObj, cellData)
  if GetInst("MiniUIGuideMgr"):HasGuide() then
    threadpool:work(function()
      threadpool:wait(0)
      DebugGuideLog("\230\184\178\230\159\147\229\174\140\230\136\144\230\137\167\232\161\140\229\188\149\229\175\188")
      GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
      GetInst("MiniUIGuideMgr"):ContinueCurGuide()
    end)
  end
end

function MapArchiveListCtrl:OnMapCellClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local idx = itemNode:getCustomData() or 0
  DebugMapArchiveLog("OnMapCellClick itemNode:getCustomData()", itemNode:getCustomData())
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if curGuideData and (curGuideData.meta.type == "exitmapbubble1" or curGuideData.meta.type == "downloadguide") then
      local tb = {}
      tb.standby1 = curGuideData.meta.type
      local guideReport = GetInst("GuideReport")
      tb.standby2 = curGuideData.stepIndex
      guideReport:ReportData("Next", "click", tb)
    end
  end
  self:ShowMapDetailByIndex(idx)
end

function MapArchiveListCtrl:ShowMapDetailByIndex(idx, dontRefreshView)
  self.view:SetScrollTextRun(idx)
  local archiveMapDataList = self.model:GetCurArchiveListData()
  local itemData = archiveMapDataList[idx]
  self:SetCurSelectMapArchiveData(idx)
  if not itemData then
    DebugMapArchiveLog("ShowMapDetailByIndex fail, data is null")
    if GetInst("MiniUIManager"):GetCtrl("NewMapDetail") then
      GetInst("MiniUIManager"):GetCtrl("NewMapDetail"):HideSettingPanel()
      GetInst("MiniUIManager"):HideUI("NewMapDetailAutoGen")
    end
    return
  end
  DebugMapArchiveLog("ShowMapDetailByIndex worldid [" .. tostring(itemData.worldid) .. "]")
  DebugMapArchiveToast("worldid [" .. tostring(itemData.worldid) .. "]")
  self.view:UpdateCellSelect(idx, #archiveMapDataList, self.cellList)
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  ArchiveWorldDescWorldId = worldid
  ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
  self.model:SaveCurSelectedCellStatus(worldid)
  if dontRefreshView then
    return
  end
  if not GetInst("MiniUIManager"):IsShown("NewMapDetail") then
    DebugMapArchiveLog("ShowMapDetailByIndex OpenUI", itemData)
    local MapDetailArea = self.view.widgets.MapDetailArea
    self.FrameResizeTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
      GetInst("MiniUIManager"):OpenUI("MapDetail", "miniui/miniworld/mainv2maparchivelist", "NewMapDetailAutoGen", itemData)
      GetInst("MiniUIManager"):GetCtrl("NewMapDetail"):RelationDisplayArea(MapDetailArea)
    end, 0.1, 0, 0, false)
  else
    DebugMapArchiveLog("ShowMapDetailByIndex Refresh", itemData)
    GetInst("MiniUIManager"):GetCtrl("NewMapDetail"):SetParams(itemData)
    GetInst("MiniUIManager"):GetCtrl("NewMapDetail"):Refresh()
  end
  GetInst("MiniUIManager"):ShowUI("NewMapDetailAutoGen")
end

function MapArchiveListCtrl:SetTouchMaskEnable(enableTouch)
  self.view:SetTouchMaskEnable(enableTouch)
end

function MapArchiveListCtrl:getGuideTarget(guideId, param)
  return self.view:getGuideTargetNode(guideId, param)
end

function MapArchiveListCtrl:GetDownloadMapInfo()
  local downloadDataList = self.model:GetDownLoadArchiveMapListData(true)
  local widList = {}
  for index, value in ipairs(downloadDataList) do
    table.insert(widList, value.worldid)
  end
  DebugMapArchiveLog("ReqMapInfo widList", widList)
  ReqMapInfo(widList, function(mapsData, userData)
    if mapsData == nil or table.getn(mapsData) == 0 then
      return
    end
    DebugMapArchiveLog("MapArchiveListCtrl:Refresh ReqMapInfo finish")
  end)
end
