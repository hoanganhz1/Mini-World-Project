local MapRoomCtrl = Class("MapRoomCtrl", ClassList.UIBaseCtrl)

function MapRoomCtrl:Create(param)
  return ClassList.MapRoomCtrl.new(param)
end

function MapRoomCtrl:Init(param)
  self.define.ReportMain = "1004"
  self.m_clickSleepTime = {}
  self.define.styleText = {
    GetS(26088),
    GetS(26089),
    GetS(26090)
  }
  self.enableEscapeClose = true
end

function MapRoomCtrl:Start()
  self.view.root:setUpdateTime(1)
  self:AddGameEvent()
end

function MapRoomCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:HandleEvent()
  end)
end

function MapRoomCtrl:Refresh()
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    GetInst("UIManager"):Close(self.define.uiName)
    return
  end
  local mapInfo = self.model:GetIncomingParam().mapInfo
  local isReOpen = self.model:GetIncomingParam().isReOpen
  self:Reset()
  self:ShowMapUI(mapInfo, true, isReOpen)
  self.view:SetNoRoom(false)
  self.m_clickSleepTime = {}
  if not isReOpen then
    GetInst("RoomService"):ReqMapSupportQuickupRent(mapInfo.owid)
    self:StandReport(self.define.ReportMain, "ROOM_LIST_TOP", "-", "view")
    self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "-", "view")
    self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "QuickMatch", "view")
    self:StandReport(self.define.ReportMain, "MAP_INTRODUCTION", "ViewDetails", "view", {
      cid = tostring(mapInfo.owid)
    })
    self:StandReport(self.define.ReportMain, "ROOM_LIST", "-", "view")
  end
  self:RequestRoomDatas()
end

function MapRoomCtrl:IsClickSleep(key)
  key = key or ""
  self.m_clickSleepTime[key] = self.m_clickSleepTime[key] or 0
  local ret = os.time() - self.m_clickSleepTime[key] < 1
  return ret
end

function MapRoomCtrl:TickClickInterval(key)
  key = key or ""
  self.m_clickSleepTime[key] = os.time()
end

function MapRoomCtrl:Reset()
  self.model:ClearRoomCache()
  self.view:UpdateRooms({})
  self.m_clickSleepTime = {}
end

function MapRoomCtrl:OnUpdate()
end

function MapRoomCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function MapRoomCtrl:ShowMapUI(mapInfo, isFirst, isReOpen)
  self.view:UpdateMapInfo(mapInfo, isFirst, isReOpen)
end

function MapRoomCtrl:CloseBtnClicked(noReport)
  if not noReport then
    self:StandReport(self.define.ReportMain, "ROOM_LIST_TOP", "Close", "click")
    JsBridge:PopFunction()
  end
  GetInst("UIManager"):Close(self.define.uiName)
  self.model:ClearRoomCache()
end

function MapRoomCtrl:RequestRoomDatas()
  local refreshBtn = getglobal("MapRoomBodyRightRefreshBtn")
  if refreshBtn then
    refreshBtn:Hide()
  end
  local mapInfo = self.model:GetIncomingParam().mapInfo
  if mapInfo then
    local thisSelf = self
    local roomCahce = AllRoomManager:GetMapTypeRoomCache("RoomFrame")
    local request_id = gen_gid()
    if roomCahce then
      DebugRoomPrint("\232\175\166\230\131\133\230\136\191\233\151\180\229\136\151\232\161\168\227\128\139\227\128\139request_id=", request_id)
      roomCahce:RecordRecentRoomInfo(request_id, {
        mapInfo.owid
      }, {
        sceneId = "1004",
        cardId = "ROOM_LIST",
        compId = "_"
      }, true)
    end
    threadpool:work(function()
      local roomList, prinum = {}, 0
      roomList, prinumm, requestid = GetInst("RoomService"):ReqRoomListByMapNew(mapInfo.owid, true)
      if requestid and ReportMgr and ReportMgr.setExpInfo then
        repeat
          ReportMgr:setExpInfo(nil, nil, requestid)
          do break end -- pseudo-goto
          roomList, prinum = GetInst("RoomService"):ReqRoomListByMap(mapInfo.owid)
        until true
      end
      if thisSelf.view.root:IsShown() and thisSelf.model:GetIncomingParam().mapInfo and thisSelf.model:GetIncomingParam().mapInfo.owid == mapInfo.owid then
        thisSelf.model:UpdateRoomCache(roomList, prinum)
        thisSelf.view:UpdateRooms(thisSelf.model:GetRoomCaches(), fbdReport)
      end
    end)
  end
end

function MapRoomCtrl:RoomServerConnected(success)
  if self.view.root:IsShown() then
    ShowLoadLoopFrame(true, "MapRoomCtrl:RoomServerConnected")
    local mapInfo = self.model:GetIncomingParam().mapInfo
    if not AccountManager:requestRoomList(1, 0, mapInfo.owid, 0) then
      self:RecvNormalRoomData()
    end
  end
end

function MapRoomCtrl:RefreshUIByAllRoomMananger(fbdReport)
end

function MapRoomCtrl:HandleEvent()
  if not self.view.root:IsShown() then
    return
  end
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  if "GE_WORLD_CHANGE" == arg1 then
    local ge = GameEventQue:getCurEvent()
    local mapInfo = self.model:GetIncomingParam().mapInfo
    local fromowid = ge.body.worldchange.fromowid
    if fromowid and fromowid == mapInfo.owid and self.view:UpdateMapDownState(mapInfo) == DOWNBTN_ENTERWORLD and self.model:GetDownAutoJumpCreate() then
      self.model:SetDownAutoJumpCreate(false)
      self:CreateRoomBtnClicked()
    end
  end
end

function MapRoomCtrl:EnterRoomSuccess(result, cid)
  self:CloseBtnClicked(true)
end

function MapRoomCtrl:EnterRoomFail(result, cid)
  ShowLoadLoopFrame(false)
  self:RefreshUIByAllRoomMananger()
end

function MapRoomCtrl:UpdateRoomListCellInfo(tableView, index)
  index = index + 1
  local templateName = self.view.roomItemTemplateName
  local cell, uiIndex = tableView:dequeueCell(0)
  if not cell then
    local itemName = tableView:GetName() .. "Btn" .. uiIndex
    local tableViewName = tableView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  pcall(function()
    self.view:UpdateRoomCellInfo(index, self.model:GetRoomCacheByIndex(index), cell, self.model:GetIncomingParam().mapInfo)
  end)
  return cell
end

function MapRoomCtrl:GetRoomListCellCount()
  if self.view.root:IsShown() then
    return #self.model:GetRoomCaches()
  else
    return 0
  end
end

function MapRoomCtrl:GetRoomListCellSize(index)
  local colidx = math.mod(index, 3)
  return colidx * 282, 0, 272, 202
end

function MapRoomCtrl:RoomListRecycleCell(cell)
  if cell then
    cell:Hide()
  end
end

function MapRoomCtrl:RefreshBtnClicked()
  if self:IsClickSleep("RefreshBtnClicked") then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  self:TickClickInterval("RefreshBtnClicked")
  self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "Refresh", "click")
  self:RequestRoomDatas()
end

function MapRoomCtrl:QuickJoinBtnClicked(isCaptain)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  if self:IsClickSleep("QuickJoinBtnClicked") then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  self:TickClickInterval("QuickJoinBtnClicked")
  local mapInfo = self.model:GetIncomingParam().mapInfo
  local canPlay = CheckMapVersionIsValid(mapInfo)
  if canPlay == false then
    return
  end
  local TAG = "QuickJoinBtnClicked"
  ShowLoadLoopFrame3(true, TAG)
  if isCaptain then
    self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "JoinButton", "click", {
      cid = tostring(mapInfo.owid)
    })
    InsertStandReportGameJoinParamArg({
      sceneid = self.define.ReportMain,
      cardid = "ROOM_LIST_CONTAINER",
      compid = "JoinButton"
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam(self.define.ReportMain, "ROOM_LIST_CONTAINER", "JoinButton")
  else
    standReportEvent("1004", "ROOM_LIST", "JoinCloudRoom", "click")
    self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "QuickMatch", "click", {
      cid = tostring(mapInfo.owid),
      standby4 = GetCloudServerZone()
    })
    InsertStandReportGameJoinParamArg({
      sceneid = self.define.ReportMain,
      cardid = "ROOM_LIST_CONTAINER",
      compid = "QuickMatch"
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam(self.define.ReportMain, "ROOM_LIST_CONTAINER", "QuickMatch")
  end
  if AppendReportInfo and AppendReportInfo.slot then
    GetInst("ReportGameDataManager"):SetJoinSlot(AppendReportInfo.slot)
  end
  RoomFrame_SetQuickMatchReportInfo(self.define.ReportMain, "ROOM_LIST_CONTAINER", "QuickMatch")
  ShowLoadLoopFrame(false)
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and getglobal("RoomFrame"):IsShown() then
    GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Multi_to_MultiGame)
  end
  local isNormalMap = false
  local worldType = mapInfo.label
  if worldType == 2 or worldType == 3 then
    isNormalMap = true
  end
  setReportParamsCache("1004", "ROOM_LIST_CONTAINER", "QuickMatch", g_stat_game_src.multi_map_roomdetail_to_join)
  if not isCaptain then
    local result = NewFastEnterFunc(mapInfo.owid)
    if result then
      ShowLoadLoopFrame3(false, TAG)
      return
    end
  end
  local isEnterCloud = IsEnterFromCloudServer() and not isNormalMap
  if isEnterCloud then
    SetMiniWorksOneKeyEnterRoomState(3)
    SetCurrentSceneForCloudServer(CloudEnterGameScene.mapRoom)
    AccountManager:loginRoomServer()
    CloudRoomEntranceCtrl.ReqCloudServerGetRoom(AccountManager:getUin(), mapInfo.owid, mapInfo)
  else
    CurArchiveMap = mapInfo
    SetMiniWorksInfo("MiniWorksMapShare_CurrentMap", mapInfo)
    SetIsStartOnlineEnter(true)
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, mapInfo.owid, true)
  end
end

function MapRoomCtrl:ItemHostHeadClicked()
  local uin = tonumber(this:GetClientString())
  if uin and 0 < uin then
    local mapInfo = self.model:GetIncomingParam().mapInfo
    OpenNewPlayerCenter(uin)
    SearchWatchUin = uin
    local resetEnterMainMenuBy = EnterMainMenuInfo.EnterMainMenuBy == "multiplayer"
    PEC_SetCloseCallBack(function()
      GetInst("UIManager"):Open("MapRoom", {mapInfo = mapInfo, isReOpen = true})
      if resetEnterMainMenuBy and EnterMainMenuInfo.EnterMainMenuBy == "PlayerCenter" then
        SetEnterMainMenuBy("multiplayer")
      end
    end)
  end
  self:CloseBtnClicked(true)
end

function MapRoomCtrl:ItemEnterRoomBtnClicked()
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  if self:IsClickSleep("ItemEnterRoomBtnClicked") then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  self:TickClickInterval("ItemEnterRoomBtnClicked")
  local LOADTAG = "ItemEnterRoomBtnClicked"
  ShowLoadLoopFrame3(true, LOADTAG)
  local index = this:GetClientUserData(0)
  local cacheInfo = self.model:GetRoomCacheByIndex(index)
  if not cacheInfo then
    ShowLoadLoopFrame3(false, LOADTAG)
    return
  end
  if AllRoomManager.filterEnterNormalRoom and not AllRoomManager:filterEnterNormalRoom(cacheInfo) then
    ShowLoadLoopFrame3(false, LOADTAG)
    return
  end
  if setReportParamsCache then
    setReportParamsCache("1004", "ROOM_LIST", "JoinButton", g_stat_game_src.multi_quickjoin_from_multiPanle_detail_arrow)
  end
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and getglobal("RoomFrame"):IsShown() then
    GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Multi_to_MultiGame)
  end
  if cacheInfo.owneruin == 1000 then
    self:QuickJoinBtnClicked(true)
    ShowLoadLoopFrame3(false, LOADTAG)
    return
  end
  if cacheInfo.roomDesc then
    multiGameManager:SetRoomHasPlayed(cacheInfo.roomDesc)
    if cacheInfo.roomDesc.is_cloud then
      if cacheInfo.roomDesc.forbid_join == 1 then
        ShowGameTips(GetS(8033), 3)
        ShowLoadLoopFrame3(false, LOADTAG)
        return
      end
      local ret, tips, failedCode = GetInst("RoomService"):ReqJoinDesQuickupCSRoom(cacheInfo.roomDesc.roomId)
      if not ret and tips then
        if failedCode == 20 then
          ShowUploadVersionMsg()
        else
          ShowGameTips(tips)
        end
      end
    else
      local mapInfo = self.model:GetIncomingParam().mapInfo
      self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "JoinButton", "click", {
        cid = tostring(mapInfo.owid)
      })
      InsertStandReportGameJoinParamArg({
        sceneid = self.define.ReportMain,
        cardid = "ROOM_LIST_CONTAINER",
        compid = "JoinButton"
      })
      GetInst("ReportGameDataManager"):NewGameJoinParam(self.define.ReportMain, "ROOM_LIST_CONTAINER", "JoinButton")
      GetInst("RoomService"):EnterRoomByDesc(index, false, cacheInfo.roomDesc)
    end
  end
  ShowLoadLoopFrame3(false, LOADTAG)
end

function MapRoomCtrl:AuthorHeadClicked()
  local mapInfo = self.model:GetIncomingParam().mapInfo
  OpenNewPlayerCenter(mapInfo.author_uin)
  SearchWatchUin = mapInfo.author_uin
  local resetEnterMainMenuBy = EnterMainMenuInfo.EnterMainMenuBy == "multiplayer"
  PEC_SetCloseCallBack(function()
    GetInst("UIManager"):Open("MapRoom", {mapInfo = mapInfo, isReOpen = true})
    if resetEnterMainMenuBy and EnterMainMenuInfo.EnterMainMenuBy == "PlayerCenter" then
      SetEnterMainMenuBy("multiplayer")
    end
  end)
  self:CloseBtnClicked(true)
end

function MapRoomCtrl:DownloadBtnClicked()
  Log("DownloadBtnClicked:")
  local btnName = this:GetName()
  local options = {}
  local mapInfo = self.model:GetIncomingParam().mapInfo
  if mapInfo then
    local state = GetMapDownloadBtnState(mapInfo)
    if getglobal(btnName .. "Name1"):IsShown() then
      self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "DownLoadButton", "click", {
        cid = tostring(mapInfo.owid)
      })
      local eventCode = "map_download"
      if state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
      end
      DownloadMap(mapInfo, options)
      self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "DownLoadButton", "map_download", {
        cid = tostring(mapInfo.owid)
      })
    elseif getglobal(btnName .. "Name2"):IsShown() then
      self:CreateRoomBtnClicked()
    elseif getglobal(btnName .. "Name3"):IsShown() then
      StopDownloadMap(mapInfo)
    end
  end
end

function MapRoomCtrl:CreateRoomBtnClicked()
  Log("CreateRoomBtnClicked:")
  local btnName = this:GetName()
  local options = {}
  local mapInfo = self.model:GetIncomingParam().mapInfo
  if mapInfo then
    self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "CreatRoom", "click")
    if IsCreateCloudRoom(mapInfo.label) then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp",
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoom", "NewCreateRoomAutoGen", {mapInfo = mapInfo, sceneid = 1302})
      if RoomManager.setCreateRoomPathType then
        RoomManager:setCreateRoomPathType(2)
      end
      return
    end
    local state = GetMapDownloadBtnState(mapInfo)
    if state.buttontype == DOWNBTN_ENTERWORLD then
      if setReportParamsCache then
        print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[MapRoomCtrl:CreateRoomBtnClicked]")
        setReportParamsCache("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "CreatRoom", g_stat_game_src.multi_createroom_to_create)
      end
      if isEnableNewCreatRoom and isEnableNewCreatRoom() then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common_comp",
          "miniui/miniworld/common"
        })
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/c_hpm_common",
          "miniui/miniworld/c_hpm_common_big0"
        })
        if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
          GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoomNew", "NewCreateRoomNewAutoGen", {
            owid = mapInfo.owid,
            sceneid = 1302
          })
        else
          GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoom", "NewCreateRoomAutoGen", {
            owid = mapInfo.owid,
            sceneid = 1302
          })
        end
        if RoomManager.setCreateRoomPathType then
          RoomManager:setCreateRoomPathType(2)
        end
      else
        local isRecommend = false
        FastOpenOnLine(tonumber(mapInfo.owid), isRecommend, true, true)
      end
    else
      ShowGameTips(GetS(26094))
      self.model:SetDownAutoJumpCreate(true)
      self.view:UpdateMapDownState(mapInfo)
      self:StandReport(self.define.ReportMain, "ROOM_LIST_CONTAINER", "DownLoadButton", "view")
    end
  end
end

function MapRoomCtrl:PersonalCloudBtnClicked()
  local mapInfo = self.model:GetIncomingParam().mapInfo
  if mapInfo then
    InsertStandReportGameJoinParamArg({
      sceneid = self.define.ReportMain,
      cardid = "ROOM_LIST_CONTAINER",
      compid = "Personal",
      trace_id = self:GetAppendTraceID()
    })
    GetInst("RoomService"):ReqCreatePersonalQuickupCSRoom(mapInfo.owid, nil)
  end
end

function MapRoomCtrl:MapDetailBtnClicked()
  local mapInfo = self.model:GetIncomingParam().mapInfo
  local appendReportInfo
  if self.model:GetIncomingParam() then
    appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  end
  ShowMiniWorksMapDetail(mapInfo, nil, nil, appendReportInfo)
  self:CloseBtnClicked(true)
  self:StandReport(self.define.ReportMain, "MAP_INTRODUCTION", "ViewDetails", "click", {
    cid = tostring(mapInfo.owid)
  })
end

function MapRoomCtrl:MoreBtnClicked()
  standReportEvent("1004", "ROOM_LIST", "More", "click")
  self.view:SwitchMoreFrameShownByMoreBtn(true, this)
end

function MapRoomCtrl:MoreFrameClicked()
  self.view:SwitchMoreFrameShownBySelf(false, this)
end

function MapRoomCtrl:ReportBtnClicked()
  local index = this:GetClientUserData(0)
  local cacheInfo = self.model:GetRoomCacheByIndex(index)
  if cacheInfo then
    if cacheInfo.type == AllRoomManager.RoomType.Normal then
      ReportNormalRoom(cacheInfo.roomDesc)
    elseif cacheInfo.type == AllRoomManager.RoomType.CloudServer then
      ReportCSRoom(cacheInfo.roomDesc)
    end
  end
end

function MapRoomCtrl:CollectBtnClicked()
  local index = this:GetClientUserData(0)
  local cacheInfo = self.model:GetRoomCacheByIndex(index)
  if cacheInfo then
    self.view:SwitchRoomCollectState(this, cacheInfo)
  end
end

function MapRoomCtrl:StandReport(sID, cID, oID, event, eventTb)
  eventTb = eventTb or {}
  if self.model:GetIncomingParam() then
    local appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
    if "table" == type(appendReportInfo) then
      eventTb.trace_id = appendReportInfo.trace_id
      eventTb.search_keyword = appendReportInfo.search_keyword
    end
  end
  standReportEvent(sID, cID, oID, event, eventTb)
end

function MapRoomCtrl:GetAppendTraceID()
  local appendTraceID
  if self.model:GetIncomingParam() then
    local appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
    if "table" == type(appendReportInfo) then
      appendTraceID = appendReportInfo.trace_id
    end
  end
  return appendTraceID
end

function MapRoomCtrl:notifyUpdateNormalRoomState(stateData)
  if not g_roomFrameNormalRoomState then
    return
  end
  if self.view.root and self.view.root:IsShown() then
    local roomCaches = self.model:GetRoomCaches()
    if #roomCaches == 0 then
      debugRoomLog("\230\142\168\233\128\129\229\136\183\230\150\176[notifyUpdateNormalRoomState]\230\136\191\233\151\180\230\149\176\230\141\174\229\183\178\230\184\133\231\169\186\239\188\140\233\135\141\230\150\176\232\175\183\230\177\130")
      self:RequestRoomDatas()
      return
    end
    debugRoomLog("\230\142\168\233\128\129\229\136\183\230\150\176[notifyUpdateNormalRoomState]stateData=", stateData, ",roomCaches=", roomCaches)
    
    local function getCellByIndex(index)
      for i = 1, #roomCaches do
        local cellItem = getglobal("MapRoomBodyRightRoomBoxListBtn" .. i)
        if index == cellItem:GetClientUserData(0) then
          return cellItem
        end
      end
      return nil
    end
    
    for i, roomInfo in pairs(roomCaches) do
      if roomInfo and roomInfo.owneruin and tonumber(stateData.roomid) == roomInfo.owneruin then
        if stateData.state == 0 then
          roomInfo.game_stage = 0
          roomInfo.roomDesc.hideCell = 0
          roomInfo.roomDesc.pause = 0
          roomInfo.nplayers = roomInfo.nplayers >= roomInfo.maxplayers and roomInfo.maxplayers - 1 or roomInfo.nplayers
          self.model:UpdateRoomCacheByIndex(i, roomInfo)
          for _index, v in ipairs(RoomRoomBoxMapRoomUpdateTaskData) do
            if v.index == i then
              debugRoomLog("\229\136\160\233\153\164\229\190\133\229\136\160\233\153\164\229\136\151\232\161\168\233\161\185 roomid=", stateData.roomid)
              table.remove(RoomRoomBoxMapRoomUpdateTaskData, _index)
            end
          end
          self.view:UpdateRooms(self.model:GetRoomCaches(), fbdReport)
          break
        end
        if stateData.state == 1 then
          roomInfo.game_stage = 8
          roomInfo.roomDesc.hideCell = 0
          roomInfo.roomDesc.pause = 1
          self.model:UpdateRoomCacheByIndex(i, roomInfo)
          self.view:UpdateRooms(self.model:GetRoomCaches(), fbdReport)
          if IsNeedInsertRoomShowList(roomInfo.roomDesc, 2) then
            debugRoomLog("\230\143\146\229\133\165\229\190\133\229\136\160\233\153\164\229\136\151\232\161\1681 roomid=", stateData.roomid)
            table.insert(RoomRoomBoxMapRoomUpdateTaskData, {
              time = 0,
              index = i,
              fbdReport = fbdReport
            })
          end
          break
        end
        if stateData.state == 2 then
          roomInfo.game_stage = 3
          roomInfo.locked = 1
          roomInfo.roomDesc.hideCell = 0
          roomInfo.roomDesc.pause = 1
          self.model:UpdateRoomCacheByIndex(i, roomInfo)
          self.view:UpdateRooms(self.model:GetRoomCaches(), fbdReport)
          if IsNeedInsertRoomShowList(roomInfo.roomDesc, 2) then
            debugRoomLog("\230\143\146\229\133\165\229\190\133\229\136\160\233\153\164\229\136\151\232\161\1682 roomid=", stateData.roomid)
            table.insert(RoomRoomBoxMapRoomUpdateTaskData, {
              time = 0,
              index = i,
              fbdReport = fbdReport
            })
          end
          break
        end
        if stateData.state == 3 then
          roomInfo.nplayers = roomInfo.maxplayers
          roomInfo.roomDesc.hideCell = 0
          roomInfo.roomDesc.pause = 1
          self.model:UpdateRoomCacheByIndex(i, roomInfo)
          self.view:UpdateRooms(self.model:GetRoomCaches(), fbdReport)
        end
        break
      end
    end
  end
end
