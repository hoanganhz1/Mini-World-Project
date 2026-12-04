local NSearchPlatformCtrl = Class("NSearchPlatformCtrl", ClassList.UIBaseCtrl)

function NSearchPlatformCtrl:Create(param)
  local obj = ClassList.NSearchPlatformCtrl.new(param)
  obj:AfterInit()
  return obj
end

function NSearchPlatformCtrl:Init(param)
  self.enableEscapeClose = true
end

function NSearchPlatformCtrl:AfterInit()
  self.define.searchType = {
    ct_common = 1,
    common_st_all = 1,
    common_st_player = 2,
    common_st_room = 3
  }
  self.m_clickSleepTime = {}
  self.m_curShowHotWordCount = 0
  self.m_curResultType = {}
  self.m_curResultType.categoryType = self.define.searchType.ct_common
  self.m_curResultType.subType = self.define.searchType.common_st_all
  self.DoSearchCfg = {
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_all,
      foceReReq = true,
      doSearchFunc = self.DoSearchColligate
    },
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_player,
      foceReReq = false,
      doSearchFunc = self.DoSearchPlayer
    },
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_room,
      foceReReq = true,
      doSearchFunc = self.DoSearchRoom
    }
  }
  for index, value in ipairs(self.DoSearchCfg) do
    value.checkKey = self:LocalGenKey(value.categoryType, value.subType)
  end
  self.define.ReportMain = "54"
  self.define.ReportAppendTraceid = "search"
  self.define.ReportFunc = self:FuncHandler(self, NSearchPlatformCtrl.ReportEvent)
  self.m_pauseReport = false
  self.m_hotReportRequestID = ""
  self.m_requestID = ""
  self.m_reportSearchKeyword = ""
end

function NSearchPlatformCtrl:Start()
  self:AddgameEvent()
end

function NSearchPlatformCtrl:AddgameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:HandleEvent()
  end)
end

function NSearchPlatformCtrl:backBtn_OnClick()
  EnterMainMenuInfo.MiWorkCurLabel = nil
  if self.view:GetResultFrameIsShow() then
    self.view:UpdateEditBoxStr("")
    self:Reset(true)
  else
    self:ReportEvent("SEARCH_TOP", "Close", "click")
    GetInst("UIManager"):Close(self.define.uiName)
  end
  if multiGameManager and multiGameManager.AutoAdapterLobbyUI and GetClientInfo():isApple() then
    multiGameManager:AutoAdapterLobbyUI()
  end
end

function NSearchPlatformCtrl:Refresh()
  if ClientCurGame and ClientCurGame:isInGame() then
    GetInst("UIManager"):Close(self.define.uiName)
    return
  end
  self:GenReportRequestID()
  self:Reset(true)
  self:ReportEvent("SEARCH_TOP", "Close", "view")
  self:ReportEvent("SEARCH_ENTRY", "InputBox", "view")
  self:ReportEvent("SEARCH_ENTRY", "StartSearch", "view")
  self:ReportEvent("SEARCH_ENTRY", "Clear", "view")
  self:UpdateRecords(false)
  threadpool:work(function()
    GetInst("NSearchPlatformService"):ReqWorkSearchHotWordSync(false, false, generateRequestID(), nil)
    if self.view.root:IsShown() then
      self:UpdateHotWords(false)
    end
  end)
end

function NSearchPlatformCtrl:IsClickSleep(key)
  key = key or ""
  self.m_clickSleepTime[key] = self.m_clickSleepTime[key] or 0
  local ret = os.time() - self.m_clickSleepTime[key] < 1
  return ret
end

function NSearchPlatformCtrl:TickClickInterval(key, showTips)
  if nil == showTips then
    showTips = true
  end
  if self:IsClickSleep(key) then
    if showTips then
      ShowGameTips(GetS(31028))
    end
    return true
  end
  key = key or ""
  self.m_clickSleepTime[key] = os.time()
  return false
end

function NSearchPlatformCtrl:Reset(isLuaCall)
  self.m_pauseReport = not isLuaCall
  self:SetReportSearchKeyWord("")
  local categoryType, subType = self.view:Reset()
  self.m_clickSleepTime = {}
  self.m_curResultType.categoryType = categoryType
  self.m_curResultType.subType = categoryType
  self.model:Reset()
  self.m_pauseReport = false
end

function NSearchPlatformCtrl:OnUpdate()
end

function NSearchPlatformCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function NSearchPlatformCtrl:LocalGenKey(a, b)
  return string.format("lgck_%s_%s", tostring(a), tostring(b))
end

function NSearchPlatformCtrl:HandleEvent()
  if not self.view.root:IsShown() then
    return
  end
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  if "GE_WORLD_CHANGE" == arg1 then
    local mapowid = eventData.body.worldchange.fromowid
    self.view:RefreshMapDownloadStataus(mapowid)
  end
end

function NSearchPlatformCtrl:OnShow()
  local _param = self.model:GetIncomingParam()
  self:ResetReportParam(_param and _param.Entrance)
  SetStandReportAppendArgs("trace_id", self.define.ReportAppendTraceid)
  EnterMainMenuInfo.MiWorkCurLabel = 6
  print("\230\181\139\232\175\149\230\144\156\231\180\162\230\160\143 \230\155\157\229\133\137\229\159\139\231\130\185")
  self:ReportEvent("SEARCH_PAGE", "-", "view", {
    standby1 = self.model:GetEntrance(),
    standby4 = self.model:GetSessionId()
  }, self.model:GetSessionId())
end

function NSearchPlatformCtrl:OnHide()
  RemoveStandReportAppendArgs("trace_id", self.define.ReportAppendTraceid)
  RemoveStandReportAppendArgs("search_keyword", self.m_reportSearchKeyword)
  threadpool:work(function()
    threadpool:wait(0)
    print("\230\181\139\232\175\149\230\144\156\231\180\162\230\160\143 \230\184\133\233\153\164session_id")
    self.model:SetSessionId("")
  end)
end

function NSearchPlatformCtrl:UpdateHotWords(switch)
  if switch and self.m_curShowHotWordCount > 0 then
    GetInst("NSearchPlatformService"):SwitchHotWord(self.m_curShowHotWordCount)
  end
  self.m_hotReportRequestID = GetInst("NSearchPlatformService"):GetHotWordRequestID()
  self.m_curShowHotWordCount = self.view:UpdateHotWords(GetInst("NSearchPlatformService"):GetHotWordList(), GetInst("NSearchPlatformService"):GetSwitchedHotWord(), self.m_hotReportRequestID)
  print("test--")
end

function NSearchPlatformCtrl:UpdateRecords(clear)
  if clear then
    self.model:ClearRecords()
  end
  self.view:UpdateRecords(self.model:GetRecords())
end

function NSearchPlatformCtrl:AddRecord(word, type)
  self.model:AddRecord(word, type)
  self:UpdateRecords(false)
end

function NSearchPlatformCtrl:CommonSearchResultHandler(categoryType, subType, searchKey, datas, searchOpType)
  if self.model:UpdateSearchCache(categoryType, subType, searchKey, datas, searchOpType) then
    local categoryType = self.m_curResultType.categoryType
    local subType = self.m_curResultType.subType
    self.view:UpdateResult(categoryType, subType, self.model:GetSearchCache(categoryType, subType))
  end
end

function NSearchPlatformCtrl:DoSearch(inputStr, upEditbox, searchOpType)
  print("\230\181\139\232\175\149\230\144\156\231\180\162\230\160\143 DoSearch searchOpType=", searchOpType)
  if "string" ~= type(inputStr) or "" == inputStr then
    return
  end
  if searchOpType == nil then
    searchOpType = self.model:GetByKey("searchOpType")
    searchOpType = searchOpType or 1
  end
  self.model:SetByKey("searchOpType", searchOpType)
  if upEditbox then
    self.view:UpdateEditBoxStr(inputStr)
  end
  local categoryType = self.m_curResultType.categoryType
  local subType = self.m_curResultType.subType
  self.model:SetCurSearchKey(inputStr)
  self:AddRecord(inputStr, categoryType)
  local ret = self:GetSearchInterface(categoryType, subType)(self, inputStr)
  if self.view.root:IsShown() then
    self:SetReportSearchKeyWord(inputStr .. "#" .. searchOpType)
    self:CommonSearchResultHandler(categoryType, subType, inputStr, ret, searchOpType)
  end
end

function NSearchPlatformCtrl:GetSearchInterface(categoryType, subType)
  local localGk = self:LocalGenKey(categoryType, subType)
  local finded = false
  
  local function ret()
  end
  
  for index, value in ipairs(self.DoSearchCfg) do
    if localGk == value.checkKey then
      ret = value.doSearchFunc
      finded = true
      break
    end
  end
  if not finded then
    ret = self.DoSearchCfg[1].doSearchFunc
  end
  return ret
end

function NSearchPlatformCtrl:GetSearchForceReReq(categoryType, subType)
  local localGk = self:LocalGenKey(categoryType, subType)
  local finded = false
  local ret = false
  for index, value in ipairs(self.DoSearchCfg) do
    if localGk == value.checkKey then
      ret = value.foceReReq
      finded = true
      break
    end
  end
  if not finded then
    ret = self.DoSearchCfg[1].foceReReq
  end
  return ret
end

function NSearchPlatformCtrl:DoSearchColligate(inputStr)
  return GetInst("NSearchPlatformService"):RequestSearchColligateSync(inputStr, true)
end

function NSearchPlatformCtrl:DoSearchPlayer(inputStr)
  return {
    players = GetInst("NSearchPlatformService"):RequestSearchPlayerByUinSync(inputStr, true)
  }
end

function NSearchPlatformCtrl:DoSearchRoom(inputStr)
  local uin, rtype = GetInst("NSearchPlatformService"):ParseSearchKeyToUin(inputStr)
  return {
    roomlist = GetInst("NSearchPlatformService"):RequestSearchRoomByUinSync(uin, rtype, true)
  }
end

function NSearchPlatformCtrl:SearchInput(isFocusLost)
  local input = self.view:GetInputStr()
  if "string" == type(input) then
    input = LuaReomve(input, " ")
    input = LuaReomve(input, "\r")
    input = LuaReomve(input, "\n")
    self:GenReportRequestID()
    self:ReportEvent("SEARCH_ENTRY", "InputBox", "click", {standby1 = input})
  end
  if input == nil or input == "" then
    if not isFocusLost then
      ShowGameTipsWithoutFilter(GetS(21739), 3)
    end
    return
  end
  standReportEvent("54", "SEARCH_ENTRY_NEW", "StartSearch", "search", {
    search_keyword = input,
    slot = "0",
    standby1 = input,
    standby2 = "1"
  })
  if CheckFilterString(input) then
    ShowGameTipsWithoutFilter(GetS(121), 3)
    return
  end
  if not CanUseNet() then
    ShowGameTipsWithoutFilter(GetS(3516), 3)
    return
  end
  self:DoSearch(input, false, 1)
end

function NSearchPlatformCtrl:HotWordSwitchBtn_OnClick()
  self:ReportEvent("SEARCH_HOT_WORDS", "ChangeOneBatch", "click", nil, self.m_hotReportRequestID)
  self:UpdateHotWords(true)
end

function NSearchPlatformCtrl:HotWordItemBtn_OnClick()
  if self:TickClickInterval("HotWordItemBtn_OnClick") then
    return
  end
  local word = this:GetClientString()
  local index = this:GetClientUserData(0)
  local reportTab = {standby1 = word, slot = index}
  self:ReportEvent("SEARCH_HOT_WORDS", "HotWordsCard", "click", reportTab, self.m_hotReportRequestID)
  self:GenReportRequestID()
  if word and 0 < #word then
    self:DoSearch(word, true, 2)
  end
end

function NSearchPlatformCtrl:RecordClearBtn_OnClick()
  self:ReportEvent("SEARCH_HISTORY", "Clear", "click")
  MessageBox(58, GetS(21822), function(btn)
    if btn == "right" then
      self:UpdateRecords(true)
    end
  end)
end

function NSearchPlatformCtrl:RecordItemBtn_OnClick()
  if self:TickClickInterval("RecordItemBtn_OnClick") then
    return
  end
  local word = this:GetClientString()
  local index = this:GetClientUserData(0)
  local reportTab = {standby1 = word, standby2 = index}
  self:GenReportRequestID()
  self:ReportEvent("SEARCH_HISTORY", "HistoryWordCard", "click", reportTab)
  if word and 0 < #word then
    self:DoSearch(word, true, 3)
  end
end

function NSearchPlatformCtrl:InputOnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:SearchInput()
end

function NSearchPlatformCtrl:InputOnFocusLost()
  if not GetClientInfo():isMobile() then
    return
  end
  self:SearchInput(true)
end

function NSearchPlatformCtrl:OnFinishCharChanged()
  self.view:OnTextChangedShowInputClearBtn()
end

function NSearchPlatformCtrl:InputSearchBtn_OnClick()
  self:ReportEvent("SEARCH_ENTRY", "StartSearch", "click")
  self:ReportEvent("SEARCH_ENTRY", "StartSearch", "search")
  self:SearchInput()
end

function NSearchPlatformCtrl:InputClearBtn_OnClick()
  self:ReportEvent("SEARCH_ENTRY", "Clear", "click")
  self.view:UpdateEditBoxStr("")
  self:Reset(true)
end

function NSearchPlatformCtrl:ResultTabBtn_OnClick()
  if self:TickClickInterval("ResultTabBtn_OnClick") then
    return
  end
  local categoryType, subType = self.view:GetTabBtnInfo(this)
  self.m_curResultType.categoryType, self.m_curResultType.subType = self.view:UpdateTabBtnStatus(categoryType, subType)
  local categoryType = self.m_curResultType.categoryType
  local subType = self.m_curResultType.subType
  local data = self.model:GetSearchCache(categoryType, subType)
  if self:GetSearchForceReReq(categoryType, subType) then
    data = {}
  end
  if not self.view:UpdateResult(categoryType, subType, data, true) then
    self:DoSearch(self.model:GetCurSearchKey(), false)
  end
end

function NSearchPlatformCtrl:PlayerItemHeadBtn_OnClick()
  if self:TickClickInterval("PlayerItemHeadBtn_OnClick") then
    return
  end
  local uin = this:GetClientUserData(0)
  if uin and 0 < uin then
    local _, _, reportTab = self.view:GetWidgetBindPlayerInfo(this)
    if isAbroadEvn() then
      local _reportTab = {
        standby1 = tostring(reportTab.standby3),
        standby2 = tostring(reportTab.standby1),
        object_uin = tostring(reportTab.cid)
      }
      self:ReportEvent("SEARCH_RESULT", "ContentCard", "click", _reportTab)
    else
      self:ReportEvent("SEARCH_RESULT", "ContentCard", "click", reportTab)
    end
    OpenNewPlayerCenter(uin)
    SearchWatchUin = uin
  end
end

function NSearchPlatformCtrl:PlayerItemFollowBtn_OnClick()
  if self:TickClickInterval("PlayerItemFollowBtn_OnClick") then
    return
  end
  local uin = this:GetClientUserData(0)
  if uin and 0 < uin then
    local canFollow = CanFollowPlayer(uin)
    local _, _, reportTab = self.view:GetWidgetBindPlayerInfo(this)
    if isAbroadEvn() then
      local _reportTab = {
        standby1 = tostring(reportTab.standby3),
        standby2 = tostring(reportTab.standby1),
        object_uin = tostring(reportTab.cid),
        standby5 = tostring(canFollow and "1" or "0")
      }
      self:ReportEvent("SEARCH_RESULT", "Like", "click", _reportTab)
    else
      self:ReportEvent("SEARCH_RESULT", "CardButton", "click", reportTab)
    end
    local buttonThis = this
    ReqFollowPlayer(uin, canFollow, {
      callback = function(ret)
        if ret then
          self.view:RefreshPlayerItemFollowed(buttonThis, canFollow)
        end
      end
    })
  end
end

function NSearchPlatformCtrl:RoomItemEnterBtn_OnClick()
  local roomInfo, cell, slot, reportTab = self.view:GetWidgetBindRoomInfo(this)
  if roomInfo then
    InsertStandReportGameJoinParamArg({
      sceneid = self:GetReportSID(),
      cardid = "SEARCH_RESULT",
      compid = "CardButton",
      slot = slot,
      trace_id = self.define.ReportAppendTraceid
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam(self:GetReportSID(), "SEARCH_RESULT", "CardButton", self.define.ReportAppendTraceid)
    GetInst("ReportGameDataManager"):SetJoinSlot(slot)
    self:ReportEvent("SEARCH_RESULT", "CardButton", "click", reportTab)
    GetInst("RoomService"):EnterRoomByDesc(slot, false, roomInfo)
  end
end

function NSearchPlatformCtrl:RoomItemViolationBtn_OnClick()
  local roomInfo, cell = self.view:GetWidgetBindRoomInfo(this)
  AllRoomManager:violationCloudRoom(cell, roomInfo)
end

function NSearchPlatformCtrl:RoomItemMapViolationBtn_OnClick()
end

function NSearchPlatformCtrl:RoomItem_OnClick()
  local roomInfo, cell, slot, reportTab = self.view:GetWidgetBindRoomInfo(this)
  if isAbroadEvn() then
    local _reportTab = {
      standby1 = tostring(reportTab.standby3),
      standby2 = tostring(reportTab.standby1),
      cid = tostring(reportTab.cid)
    }
    self:ReportEvent("SEARCH_RESULT", "ContentCard", "click", _reportTab)
  else
    self:ReportEvent("SEARCH_RESULT", "ContentCard", "click", reportTab)
  end
  GetInst("RoomService"):OpenRoomDetail(roomInfo, slot, self.define.ReportAppendTraceid)
end

function NSearchPlatformCtrl:MapItemFuncBtn_OnClick()
  local mapInfo, cell, reportTab = self.view:GetWidgetBindMapInfo(this)
  if mapInfo then
    if HandleGmMapCommands(mapInfo) then
      return
    end
    local state = GetMapDownloadBtnState(mapInfo)
    if state.buttontype == DOWNBTN_DOWNLOAD or state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
      DownloadMap(mapInfo, {})
      if isAbroadEvn() then
        local _reportTab = {
          standby1 = tostring(reportTab.standby3),
          standby2 = tostring(reportTab.standby1),
          cid = tostring(reportTab.cid)
        }
        self:ReportEvent("SEARCH_RESULT", "ContentCard", "map_download", _reportTab)
      else
        self:ReportEvent("SEARCH_RESULT", "CardButton", "map_download", reportTab)
      end
    elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
      StopDownloadMap(mapInfo)
    elseif state.buttontype == DOWNBTN_ENTERWORLD then
      local verify = BreakLawMapControl:VerifyMapID(mapInfo.owid)
      if verify == 1 then
        ShowGameTips(GetS(10561), 3)
        return
      elseif verify == 2 then
        ShowGameTips(GetS(3632), 3)
        return
      end
      local standby1 = ""
      standby1 = tostring(isMapOwner(mapInfo))
      standby1 = standby1 .. "1"
      standby1 = standby1 .. tostring(getMapWorldType(mapInfo))
      if isAbroadEvn() then
        local _reportTab = {
          standby1 = tostring(reportTab.standby3),
          standby2 = tostring(reportTab.standby1),
          cid = tostring(reportTab.cid)
        }
        self:ReportEvent("SEARCH_RESULT", "JoinButton", "click", _reportTab)
      else
        standReportEvent(54, "SEARCH_RESULT", "CardButton", "click")
      end
      InsertStandReportGameOpenParamArg({
        sceneid = 54,
        cardid = "SEARCH_RESULT",
        compid = "CardButton",
        standby1 = standby1
      })
      setReportParamsCache("54", "SEARCH_RESULT", "ContentCard", g_stat_game_src.search_enter_from_card, {
        cid = tostring(reportTab.cid),
        isReplaceBase = true
      })
      GetInst("ReportGameDataManager"):NewGameLoadParam(self:GetReportSID(), "SEARCH_RESULT", "CardButton", self.define.ReportAppendTraceid)
      if EnterDownloadedMap(mapInfo) then
        GetInst("UIManager"):Close(self.define.uiName)
        UIFrameMgr:hideAllFrame()
        ShowLoadingFrame()
      end
    end
  end
end

function NSearchPlatformCtrl:MapItem_OnClick()
  local mapInfo, cell, reportTab = self.view:GetWidgetBindMapInfo(this)
  if isAbroadEvn() then
    local _reportTab = {
      standby1 = tostring(reportTab.standby3),
      standby2 = tostring(reportTab.standby1),
      cid = tostring(reportTab.cid)
    }
    self:ReportEvent("SEARCH_RESULT", "ContentCard", "click", _reportTab)
  else
    self:ReportEvent("SEARCH_RESULT", "ContentCard", "click", reportTab)
  end
  if mapInfo then
    ShowMiniWorksMapDetail(mapInfo, nil, nil, self:DoAppendReportInfo({}))
  end
end

function NSearchPlatformCtrl:ResultPlayerPartMoreBtn_OnClick()
  local desCt = self.define.searchType.ct_common
  local desSt = self.define.searchType.common_st_player
  self.m_curResultType.categoryType, self.m_curResultType.subType = self.view:UpdateTabBtnStatus(desCt, desSt)
  local categoryType = self.m_curResultType.categoryType
  local subType = self.m_curResultType.subType
  self.view:UpdateResult(categoryType, subType, self.model:GetSearchCache(categoryType, subType))
end

function NSearchPlatformCtrl:ResultRoomPartMoreBtn_OnClick()
  local desCt = self.define.searchType.ct_common
  local desSt = self.define.searchType.common_st_room
  self.m_curResultType.categoryType, self.m_curResultType.subType = self.view:UpdateTabBtnStatus(desCt, desSt)
  local categoryType = self.m_curResultType.categoryType
  local subType = self.m_curResultType.subType
  self.view:UpdateResult(categoryType, subType, self.model:GetSearchCache(categoryType, subType))
end

function NSearchPlatformCtrl:GetReportSID()
  return self.define.ReportMain
end

function NSearchPlatformCtrl:GetReportEventTb()
  return {}
end

function NSearchPlatformCtrl:GenReportRequestID()
  self.m_requestID = generateRequestID()
end

function NSearchPlatformCtrl:DoAppendReportInfo(tab)
  if type(tab) == "table" then
    tab.trace_id = self.define.ReportAppendTraceid
    tab.search_keyword = self.m_reportSearchKeyword
  end
  return tab
end

function NSearchPlatformCtrl:SetReportSearchKeyWord(value)
  self.m_reportSearchKeyword = value
  SetStandReportAppendArgs("search_keyword", self.m_reportSearchKeyword)
end

function NSearchPlatformCtrl:ReportEvent(cID, oID, event, evtTab, requestID)
  if self.m_pauseReport then
    return
  end
  if "string" == type(requestID) and 0 < #requestID then
    ReportMgr:setExpInfo(nil, nil, requestID)
  elseif "string" == type(self.m_requestID) and 0 < #self.m_requestID then
    ReportMgr:setExpInfo(nil, nil, self.m_requestID)
  end
  local sID = self:GetReportSID()
  local eventTb = evtTab or self:GetReportEventTb()
  self:DoAppendReportInfo(eventTb)
  standReportEvent(sID, cID, oID, event, eventTb)
end

function NSearchPlatformCtrl:ResetReportParam(_entrance)
  print("\230\181\139\232\175\149\230\144\156\231\180\162\230\160\143 \229\136\157\229\167\139\229\140\150\228\184\138\230\138\165\229\143\130\230\149\176 _entrance=", _entrance)
  _entrance = _entrance or NSearchPlatformEntrance.Other
  self.model:SetEntrance(tostring(_entrance))
  self.model:SetSessionId("Search_" .. tostring(generateRequestID()))
  self.model:SetDevLang(get_game_lang_str(GetClientInfo():getMobileLang()))
  self.model:SetGameLang(get_game_lang_str())
end

function NSearchPlatformCtrl:ResetSearch()
  self.model:ResetSearchCache()
end
