local MiniWorksFrameSearchCtrl = Class("MiniWorksFrameSearchCtrl", ClassList.UIBaseCtrl)

function MiniWorksFrameSearchCtrl:Create(param)
  local cls = ClassList.MiniWorksFrameSearchCtrl.new(param)
  cls:AfterInit()
  return cls
end

function MiniWorksFrameSearchCtrl:Init()
end

function MiniWorksFrameSearchCtrl:AfterInit()
  self.define.ArchieveHeight = 138
  self.define.HotWordMaxLimit = 25
  self.define.HotWordLineLimit = 1
  self.define.INT_MAX = 2047483647
  self.define.HandleNoRoomCallBack = self:FuncHandler(self, self.UpdateSearchRooms)
  self.define.ReportMain = "54"
  self.define.ReportAppendTraceid = "search"
  self.m_reportSearchKeyword = ""
end

function MiniWorksFrameSearchCtrl:Start()
  self:AddGameEvent()
end

function MiniWorksFrameSearchCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:UpdateFrame(param)
  if self.model:GetIncomingParam() and self.model:GetIncomingParam().isRoomCtrl then
  else
    SetMiniWorksOneKeyEnterRoomState(-1)
    AccountManager:loginRoomServer(false)
  end
  if not getglobal("ArchiveInfoFrameEx"):IsShown() then
    self:DelBtn_OnClick()
  end
  self.view:UpdateFilter(self:IsMapSearchType())
  self.model:SetByKey("CurHotWordShowCount", self.view:UpdateHotWordView())
  self.view:UpdateRecordView()
  self.model:SetByKey("curSearchKey", "")
  self.model:SetByKey("curIsRecord", false)
  self:SetCurSearchResultType(0)
  standReportEvent(self.define.ReportMain, "SEARCH_TOP", "Close", "view")
  standReportEvent(self.define.ReportMain, "SEARCH_ENTRY", "InputBox", "view")
  standReportEvent(self.define.ReportMain, "SEARCH_ENTRY", "StartSearch", "view")
end

function MiniWorksFrameSearchCtrl:Reset()
  RoomFrameShowBackBtn(false)
  self.model:SetIncomingParam({})
  self.m_reportSearchKeyword = ""
end

function MiniWorksFrameSearchCtrl:Show(isRoomCtrl)
end

function MiniWorksFrameSearchCtrl:Hide()
  ShowLoadLoopFrame(false)
  CancelAllDownloadingThumbnails()
end

function MiniWorksFrameSearchCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function MiniWorksFrameSearchCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.UpdateRoom, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateRoom, context)
    arg1 = GameEventType.UpdateRoom
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PingResult, function(context)
    NewEventBridgeOldEvent(GameEventType.PingResult, context)
    arg1 = GameEventType.PingResult
    self:HandleEvent()
  end)
end

function MiniWorksFrameSearchCtrl:HandleEvent()
  if not self.view.root:IsShown() then
    return
  end
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  if arg1 == "GIE_UPDATE_ROOM" then
    if not self.model:GetByKey("curSearchKey") or "" == self.model:GetByKey("curSearchKey") then
      return
    end
    if t_autojump_service.play_together.anchorUin > 0 and 0 >= t_autojump_service.play_together.csroomid then
    else
      if 0 < GetMiniWorksOneKeyEnterRoomState() or getglobal("MapRoom"):IsShown() then
        return
      end
      local ge = GameEventQue:getCurEvent()
      Log("Search_Room: result = " .. ge.body.room.result)
      if ge.body.room.failreason and ge.body.room.failreason == 24 then
        ShowGameTips(GetS(10568), 3)
        if if_can_search_rent_server() then
          AllRoomManager:ClearAllRooms()
          AllRoomManager:RequestCSRoomListByText(self.model:GetByKey("curSearchKey"), self.view.listRoomBoxView, self.define.HandleNoRoomCallBack)
        end
      elseif ge.body.room.result == 1 then
        AllRoomManager:ClearAllRooms()
        AllRoomManager:UpdateNormalRooms()
        if if_can_search_rent_server() then
          AllRoomManager:RequestCSRoomListByText(self.model:GetByKey("curSearchKey"), self.view.listRoomBoxView, self.define.HandleNoRoomCallBack)
        else
          local retdata = {}
          AllRoomManager:RespGetRoomList(retdata, self.view.listRoomBoxView)
        end
      elseif ge.body.room.result == 2 then
        if if_can_search_rent_server() then
          AllRoomManager:ClearAllRooms()
          AllRoomManager:RequestCSRoomListByText(self.model:GetByKey("curSearchKey"), self.view.listRoomBoxView, self.define.HandleNoRoomCallBack)
        else
          ShowGameTips(GetS(152), 3)
        end
      end
    end
  elseif arg1 == "GIE_PING_RESULT" and 2 == self:GetCurSearchResultType() then
    Log("GIE_PING_RESULT:")
    local ge = GameEventQue:getCurEvent()
    AllRoomManager:UpdateNetDelayByHostUin(ge.body.pingroom.uin, ge.body.pingroom.pingms, self.view.listRoomBoxView)
  end
end

function MiniWorksFrameSearchCtrl:IsMapSearchType()
  return self.model:IsMapSearchType()
end

function MiniWorksFrameSearchCtrl:GetCurSearchResultType()
  return self.model:GetByKey("CurResultShowType")
end

function MiniWorksFrameSearchCtrl:SetCurSearchResultType(value)
  return self.model:SetByKey("CurResultShowType", value or 0)
end

function MiniWorksFrameSearchCtrl:UpdateSearchInput()
  local input = getglobal("MiniWorksFrameSearchInputEdit"):GetText()
  self:StandReport(self.define.ReportMain, "SEARCH_ENTRY", "InputBox", "click", {standby1 = input})
  if input == nil or input == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  input = LuaReomve(input, " ")
  input = LuaReomve(input, "\r")
  input = LuaReomve(input, "\n")
  if CheckFilterString(input) and not getglobal("MiniWorksSetBlackBtn"):IsShown() then
    return
  end
  if not CanUseNet() then
    return
  end
  getglobal("MiniWorksFrameSearchArchiveBox"):setCurOffsetY(0)
  getglobal("MiniWorksFrameSearchArchiveBoxRoleInfo"):Hide()
  self.view.listview:SetPoint("topleft", "MiniWorksFrameSearch", "topleft", 0, 0)
  getglobal("MiniWorksFrameSearchArchiveBox"):setSlidingY(true)
  self.view.listview:Hide()
  self.view.listRoomBoxView:Hide()
  self.model:SetByKey("curSearchKey", input)
  self.model:SetByKey("curIsRecord", false)
  local ret = false
  if self:IsMapSearchType() then
    self:StandReport(self.define.ReportMain, "SEARCH_ENTRY", "StartSearch", "search")
    ReqSearchMapsByType(input)
    ret = true
  else
    ret = self:DoRoomSearchInput(input)
  end
  if ret then
    self.m_reportSearchKeyword = input .. "#1"
  end
end

function MiniWorksFrameSearchCtrl:DoRoomSearchInput(input, isRecord)
  CancelAllDownloadingThumbnails()
  local _, _, uin, rtype = string.find(input .. "-0", "(%d+)-(%d+)")
  uin = getLongUin(uin)
  if uin == nil or string.len(input) <= 0 then
    ShowGameTips(GetS(574), 3)
    return false
  end
  if uin and (tonumber(uin) < 1000 or tonumber(uin) > self.define.INT_MAX) then
    ShowGameTips(GetS(6351), 3)
    return false
  end
  if rtype and tonumber(rtype) ~= 0 then
    AccountManager:clearRoomList()
    AllRoomManager:ClearAllRooms()
    AllRoomManager:RequestCSRoomListByText(input, self.view.listRoomBoxView, self.define.HandleNoRoomCallBack)
    if not isRecord then
      self:StandReport(self.define.ReportMain, "SEARCH_ENTRY", "StartSearch", "search")
      updataWorkSearchRecordMapList(input, 1, 2)
    end
    return true
  end
  SetMiniWorksOneKeyEnterRoomState(-1)
  if AccountManager:requestRoomListByUin(uin) then
    ShowLoadLoopFrame(true, "function MiniWorksFrameSearchCtrl:DoRoomSearchInput")
    MapDownloadReportMgr:SetRoomDownloadType(ReportDefine.roomDefine.Search)
    if not isRecord then
      self:StandReport(self.define.ReportMain, "SEARCH_ENTRY", "StartSearch", "search")
      updataWorkSearchRecordMapList(input, 1, 2)
    end
    return true
  else
    ShowGameTips(GetS(146), 3)
    return false
  end
end

function MiniWorksFrameSearchCtrl:OnFocusLost()
  if GetClientInfo():isMobile() then
    self:UpdateSearchInput()
  end
end

function MiniWorksFrameSearchCtrl:OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:UpdateSearchInput()
end

function MiniWorksFrameSearchCtrl:SearchInputBtn_OnClick()
  self:StandReport(self.define.ReportMain, "SEARCH_ENTRY", "StartSearch", "click")
  self:UpdateSearchInput()
end

function MiniWorksFrameSearchCtrl:CollectFilter_OnClick()
  local label = self.model:GetByKey("CurLabel")
  local order = self.model:GetByKey("CurOrder")
  ShowArchiveFilterFrame(label, order, mapservice.collectOrderNames, 1)
end

function MiniWorksFrameSearchCtrl:NewSwitchBtn_OnClick()
  if self.view.newSwitchSearchBtnCloseBtn:IsShown() then
    self.view:UpdateFilter(self:IsMapSearchType())
    return
  end
  self.view.newSwitchSearchBtnCloseBtn:Hide()
  local infos = self.model:RefreshCanSwitchInfos()
  local filterWidgets = {
    {
      self.view.newSwitchSearchFilterBtn1,
      self.view.newSwitchSearchFilterBtn1Type
    },
    {
      self.view.newSwitchSearchFilterBtn2,
      self.view.newSwitchSearchFilterBtn2Type
    }
  }
  for index = 1, 2 do
    filterWidgets[index][1]:Hide()
    if infos[index] then
      self.view.newSwitchSearchBtnCloseBtn:Show()
      filterWidgets[index][1]:Show()
      filterWidgets[index][2]:SetText(infos[index].txt)
      self.model:NewSwitchStandReport(infos[index].categoryType, infos[index].subType, "view")
    end
  end
end

function MiniWorksFrameSearchCtrl:NewSwitchBtnCloseBtn_OnClick()
  self.view:UpdateFilter(self:IsMapSearchType())
end

function MiniWorksFrameSearchCtrl:NewSwitchBtnFilter_OnClick()
  local id = this:GetClientID()
  self.model:NewSwitchSearchType(id)
  self.view:UpdateFilter(self:IsMapSearchType())
  statisticsGameEventNew(41108, "change", AccountManager:getUin())
end

function MiniWorksFrameSearchCtrl:HotWordSwitchBtn_OnClick()
  self:StandReport(self.define.ReportMain, "SEARCH_HOT_WORDS", "ChangeOneBatch", "click")
  if GetInst("NSearchPlatformService"):SwitchHotWord(self.model:GetByKey("CurHotWordShowCount")) then
    self.model:SetByKey("CurHotWordShowCount", self.view:UpdateHotWordView())
    self.view:UpdateRecordView()
  end
end

function MiniWorksFrameSearchCtrl:SwitchBtn_OnClick()
  self.model:SwitchSearchType()
  self.view:UpdateFilter(self:IsMapSearchType())
  statisticsGameEventNew(41108, "change", AccountManager:getUin())
end

function MiniWorksFrameSearchCtrl:DelBtn_OnClick()
  local roleMaxCount = self:ReqRoleMaxCount()
  local mapMaxCount = self:GetCellCount()
  self.view:HideAll(roleMaxCount, mapMaxCount)
  self.model:SetByKey("CurHotWordShowCount", self.view:UpdateHotWordView())
  self.view:UpdateRecordView()
  self.model:SetByKey("curSearchKey", "")
  self.model:SetByKey("curIsRecord", false)
  mapservice.searchType = mapservice.searchType
  self.view:UpdateFilter(self:IsMapSearchType())
  MiniworksSelfCenterShowBackBtn(false)
  RoomFrameShowBackBtn(false)
  self:SetCurSearchResultType(0)
  self.m_reportSearchKeyword = ""
end

function MiniWorksFrameSearchCtrl:ArchiveBoxDelBtn_OnClick()
  local function callback()
    self:DelBtn_OnClick()
  end
  
  MessageBox(5, GetS(21822), function(btn)
    if btn == "left" then
      mapservice.searchRecordMap = {}
      callback()
      statisticsGameEventNew(41108, "delete", AccountManager:getUin())
      self:StandReport(self.define.ReportMain, "SEARCH_HISTORY", "Clear", "click")
    end
  end)
end

function MiniWorksFrameSearchCtrl:RoleInfoAttention_OnClick()
  if t_exhibition:CheckOtherProfileBlackStat() then
    ShowGameTips(string.format(GetS(10593), GetS(4738)))
    return
  end
  local uin = tonumber(getglobal("MiniWorksFrameSearchArchiveBoxRoleInfoUin"):GetText())
  ReqFollowPlayer(uin, true)
  t_exhibition.self_data_dirty = true
  self.view:UpdateRoleFocus(uin, true)
  statisticsGameEventNew(41110, "follow", AccountManager:getUin(), uin)
end

function MiniWorksFrameSearchCtrl:RoleInfoBack_OnClick()
  local ret = mapservice.searchLastList
  if ret == nil then
    return
  end
  local isunregist = false
  if type(ret) == "table" then
    for i = #ret, 1, -1 do
      if ret[i].profile and ret[i].profile.unregister_time and ret[i].profile.unregister_time > 0 then
        table.remove(ret, i)
        isunregist = true
      end
    end
  end
  if isunregist then
    ShowGameTips(GetS(9218), 3)
  end
  if #ret == 0 then
    return
  end
  local roleMaxCount = self:ReqRoleMaxCount()
  local mapMaxCount = self:GetCellCount()
  self.view:UpdateRoleInfo(ret, roleMaxCount, mapMaxCount)
  self:SetCurSearchResultType(2)
end

function MiniWorksFrameSearchCtrl:WorkSelect_OnClick(id)
  if mapservice.searchRecordMap[id][3] == 1 then
    if mapservice.searchRecordMap[id][1] then
      if mapservice.searchRecordMap[id][2] == 1 then
        mapservice.searchType = 1
      elseif mapservice.searchRecordMap[id][2] == 2 then
        mapservice.searchType = 2
      else
        return
      end
      local input = mapservice.searchRecordMap[id][1]
      self.model:SetByKey("SearchCategoryType", 1)
      self.view:UpdateFilter(self:IsMapSearchType())
      self.model:SetByKey("curSearchKey", input)
      self.model:SetByKey("curIsRecord", true)
      ReqSearchMapsByType(input, true)
      self:StandReport(self.define.ReportMain, "SEARCH_HISTORY", "HistoryWordCard", "click", {
        standby1 = input or "",
        standby2 = id
      })
      self:StandReport(self.define.ReportMain, "SEARCH_HISTORY", "HistoryWordCard", "search", {
        standby1 = input or "",
        standby2 = id
      })
      if input then
        self.m_reportSearchKeyword = input .. "#3"
      end
    end
  elseif mapservice.searchRecordMap[id][3] == 2 then
    local input = mapservice.searchRecordMap[id][1]
    self.model:SetByKey("SearchCategoryType", 2)
    self.view:UpdateFilter(self:IsMapSearchType())
    self.model:SetByKey("curSearchKey", input)
    self.model:SetByKey("curIsRecord", true)
    self:DoRoomSearchInput(input, true)
    self:StandReport(self.define.ReportMain, "SEARCH_HISTORY", "HistoryWordCard", "click", {
      standby1 = input or "",
      standby2 = id
    })
    self:StandReport(self.define.ReportMain, "SEARCH_HISTORY", "HistoryWordCard", "search", {
      standby1 = input or "",
      standby2 = id
    })
    if input then
      self.m_reportSearchKeyword = input .. "#3"
    end
  end
end

function MiniWorksFrameSearchCtrl:HotWord_OnClick(id)
  local input = getglobal("MiniWorksFrameSearchArchiveBoxHotWord" .. id .. "Name"):GetText()
  self:StandReport(self.define.ReportMain, "SEARCH_HOT_WORDS", "HotWordsCard", "click", {
    standby1 = input or "",
    standby2 = id
  })
  if input then
    mapservice.searchType = 1
    self.model:SetByKey("SearchCategoryType", 1)
    self.view:UpdateFilter(self:IsMapSearchType())
    self.model:SetByKey("curSearchKey", input)
    self.model:SetByKey("curIsRecord", false)
    ReqSearchMapsByType(input, false)
    self:StandReport(self.define.ReportMain, "SEARCH_HOT_WORDS", "HotWordsCard", "search", {standby1 = input, standby2 = id})
    self.m_reportSearchKeyword = input .. "#2"
  end
end

function MiniWorksFrameSearchCtrl:AuthorFuncBtn_OnClick(target_uin)
  if target_uin == nil then
    return
  end
  local roleMaxCount = self:ReqRoleMaxCount()
  for i = 1, roleMaxCount do
    getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i):Hide()
  end
  ShowLoadLoopFrame(true, "file:MiniWorksFrameSearchCtrl -- func:AuthorFuncBtn_OnClick")
  mapservice.searchingUin = target_uin
  mapservice.searchedMaps = {}
  mapservice.searchResultsPulledHttp = false
  if g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[target_uin] and g_HttpMergeData.search_user_maps[target_uin].data then
    if type(g_HttpMergeData.search_user_maps[target_uin].data) == "string" then
      g_HttpMergeData.search_user_maps[target_uin].data = safe_string2table(g_HttpMergeData.search_user_maps[target_uin].data)
    end
    RespSearchMapsByUin(g_HttpMergeData.search_user_maps[target_uin].data, {_uin = target_uin}, true)
  else
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. target_uin
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespSearchMapsByUin, {_uin = target_uin}, nil, true)
  end
  local url = mapservice.getserver() .. "/miniw/profile/?act=getProfileBatch2&op_uin_list=" .. target_uin
  url = UrlAddAuth(url)
  
  local function callback(ret)
    self:RespSearchMapsByUinInfo(ret)
  end
  
  ns_http.func.rpc(url, callback, nil, nil, true)
  self:ClearAllWorkSearchUI()
  statisticsGameEventNew(41110, "more", AccountManager:getUin(), target_uin)
  local mapMaxCount = self:GetCellCount()
  self.view:UpdateRoleFocus(target_uin, false)
  self:StandReportAuthorContentClick(target_uin, true)
end

function MiniWorksFrameSearchCtrl:TickBtn_OnClick()
end

function MiniWorksFrameSearchCtrl:RespSearchMapsByUinInfo(ret)
  if ret and ret[1].profile and ret[1].profile.RoleInfo then
    self.view:UpdateSearchMapsByUinInfo(ret)
  end
end

function MiniWorksFrameSearchCtrl:ClearAllWorkSearchUI()
  local roleMaxCount = self:ReqRoleMaxCount()
  local mapMaxCount = self:GetCellCount()
  self.view:ClearAllWorkSearchUI(roleMaxCount, mapMaxCount)
end

function MiniWorksFrameSearchCtrl:UpdateSearchMaps()
  if self:IsMapSearchType() then
    local roleMaxCount = self:ReqRoleMaxCount()
    for i = 1, roleMaxCount do
      getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i):Hide()
    end
    local mapMaxCount = self:GetCellCount()
    self.view:UpdateSearchMaps(mapMaxCount)
    self:SetCurSearchResultType(1)
    self:StandReportMapResult(#mapservice.searchedMaps)
  end
end

function MiniWorksFrameSearchCtrl:UpdateAuthorSearchMaps()
  if 2 == self:GetCurSearchResultType() then
    local mapMaxCount = self:GetCellCount()
    self.view:UpdateSearchMaps(mapMaxCount)
  end
end

function MiniWorksFrameSearchCtrl:UpdateSearchRooms(isNoRoom)
  ShowLoadLoopFrame(false)
  if self.view.root:IsShown() and not self:IsMapSearchType() then
    local roleMaxCount = self:ReqRoleMaxCount()
    for i = 1, roleMaxCount do
      getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i):Hide()
    end
    self.view:UpdateSearchRooms(isNoRoom)
    self:SetCurSearchResultType(3)
  end
end

function MiniWorksFrameSearchCtrl:ReqRoleMaxCount()
  local roleMaxCount = self.model:GetByKey("CurRoleMaxCount")
  if mapservice.searchLastList then
    if roleMaxCount <= #mapservice.searchLastList then
      roleMaxCount = #mapservice.searchLastList
      self.model:SetByKey("CurRoleMaxCount", tonumber(roleMaxCount))
    end
    return self.model:GetByKey("CurRoleMaxCount")
  else
    return 1
  end
end

function MiniWorksFrameSearchCtrl:ReqMapMaxCount()
  local mapMaxCount = self.model:GetByKey("CurMapMaxCount")
  if mapMaxCount <= #mapservice.searchedMaps then
    mapMaxCount = #mapservice.searchedMaps
    self.model:SetByKey("CurMapMaxCount", tonumber(mapMaxCount))
  end
  return self.model:GetByKey("CurMapMaxCount")
end

function MiniWorksFrameSearchCtrl:UpdateCellInfo(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "MiniWorksFrameSearchListArchive" .. uiidx, "WorksArchiveTemplate", "MiniWorksFrameSearchList")
  else
    cell:Show()
  end
  local index = idx + 1
  local maps = mapservice.searchedMaps or {}
  local map = maps[index]
  cell:SetClientUserData(0, index)
  if map then
    UpdateSingleArchive(cell, map, {hideRankTag = false})
  else
    cell:Hide()
  end
  return cell
end

function MiniWorksFrameSearchCtrl:GetCellCount()
  local listdata = mapservice.searchedMaps or {}
  return #listdata
end

function MiniWorksFrameSearchCtrl:GetCellSize(idx)
  local colidx = math.mod(idx, 2)
  local colidy = math.mod(idx + 1, 2)
  local width = self.view:GetListRealSize()
  local item_h, offset_x = 130, math.floor((width - 1060) / 2)
  return offset_x + 533 * colidx, 2, 138, item_h
end

function MiniWorksFrameSearchCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MiniWorksFrameSearchCtrl:UpdateRoomBoxCellInfo(tableview, index)
  return AllRoomManager:UpdateAllRoomUIPartCell(index, self.view.listRoomBoxView)
end

function MiniWorksFrameSearchCtrl:GetRoomBoxCellCount()
  return #(AllRoomManager.RoomsCache or {})
end

function MiniWorksFrameSearchCtrl:GetRoomBoxCellSize(index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 533, 10, 523, 125
end

function MiniWorksFrameSearchCtrl:RoomBoxRecycleCell(cell)
  if cell then
    cell:Hide()
  end
end

function MiniWorksFrameSearchCtrl:OnScrollPosition()
end

function MiniWorksFrameSearchCtrl:StandReportMapContentClick(wid, isBtn, isDownClick)
  local curResultType = self:GetCurSearchResultType()
  local lastSearchKey = self.model:GetByKey("curSearchKey") or ""
  wid = wid or 0
  if 1 == curResultType and self.view.root:IsShown() then
    self:StandReport(self.define.ReportMain, "SEARCH_RESULT", isBtn and "CardButton" or "ContentCard", "click", {
      standby1 = 2,
      standby2 = wid,
      standby3 = lastSearchKey
    })
    if isBtn and isDownClick then
      self:StandReport(self.define.ReportMain, "SEARCH_RESULT", "CardButton", "map_download", {
        cid = tostring(wid),
        standby1 = 2,
        standby2 = wid,
        standby3 = lastSearchKey
      })
    end
  end
end

function MiniWorksFrameSearchCtrl:StandReportAuthorContentClick(wid, isBtn)
  local curResultType = self:GetCurSearchResultType()
  local lastSearchKey = self.model:GetByKey("curSearchKey") or ""
  wid = wid or 0
  if 2 == curResultType and self.view.root:IsShown() then
    self:StandReport(self.define.ReportMain, "SEARCH_RESULT", isBtn and "CardButton" or "ContentCard", "click", {
      standby1 = 1,
      standby2 = wid,
      standby3 = lastSearchKey
    })
  end
end

function MiniWorksFrameSearchCtrl:StandReportRoomContentClick(wid, isBtn)
  local curResultType = self:GetCurSearchResultType()
  local lastSearchKey = self.model:GetByKey("curSearchKey") or ""
  wid = wid or 0
  if 3 == curResultType and self.view.root:IsShown() then
    self:StandReport(self.define.ReportMain, "SEARCH_RESULT", isBtn and "CardButton" or "ContentCard", "click", {
      standby1 = 3,
      standby2 = wid,
      standby3 = lastSearchKey
    })
  end
end

function MiniWorksFrameSearchCtrl:StandReportMapResult(count, force)
  local curResultType = self:GetCurSearchResultType()
  local lastSearchKey = self.model:GetByKey("curSearchKey") or ""
  if (1 == curResultType or force) and self.view.root:IsShown() then
    self:StandReport(self.define.ReportMain, "SEARCH_RESULT", "SearchResult", "view", {standby1 = count, standby2 = lastSearchKey})
  end
end

function MiniWorksFrameSearchCtrl:GetAppendReportInfo(eventTb)
  eventTb = eventTb or {}
  eventTb.trace_id = self.define.ReportAppendTraceid
  eventTb.search_keyword = self.m_reportSearchKeyword
  return eventTb
end

function MiniWorksFrameSearchCtrl:StandReport(sID, cID, oID, event, eventTb)
  eventTb = eventTb or {}
  self:GetAppendReportInfo(eventTb)
  standReportEvent(sID, cID, oID, event, eventTb)
end

function MiniWorksFrameSearchCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close("MiniWorksFrameSearch")
  if GetIsMiniContentEnter() then
    ShowMiniContent()
    SetIsMiniContentEnter(false)
  else
    ShowMiniLobby()
  end
end
