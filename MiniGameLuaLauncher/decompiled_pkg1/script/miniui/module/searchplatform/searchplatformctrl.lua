local SearchPlatformCtrl = Class("SearchPlatformCtrl", ClassList.UIBaseCtrl)

function SearchPlatformCtrl:Create(param)
  return ClassList.SearchPlatformCtrl.new(param)
end

function SearchPlatformCtrl:Init(param)
  self.super:Init(param)
end

function SearchPlatformCtrl:Start()
  self.super:Start()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(1002)
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function SearchPlatformCtrl:Refresh()
  self.super:Refresh()
  if ClientCurGame and ClientCurGame:isInGame() then
    GetInst("MiniUIManager"):CloseUI("SearchPlatformAutoGen", true)
    return
  end
  self.define.searchType = {
    ct_common = 1,
    common_st_all = 1,
    common_st_player = 2,
    common_st_room = 3,
    common_st_wegame = 4,
    common_st_model = 5
  }
  self.define.searchAction = {
    by_self = 1,
    by_hotword = 2,
    by_history = 3
  }
  self.m_searchAction = self.define.searchAction.by_self
  self.item_click_events = {}
  self.m_downloadingMaps = {}
  self.m_mapItems = {}
  self.m_clickSleepTime = {}
  self.m_curResultType = {}
  self.m_curResultType.categoryType = self.define.searchType.ct_common
  self.m_curResultType.subType = self.define.searchType.common_st_all
  self.DoSearchCfg = {
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_all,
      foceReReq = true,
      doSearchFunc = self.DoSearchMerge,
      searchResultHandle = self.CommonResultHandle,
      btn_title = GetS(21860)
    },
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_player,
      foceReReq = false,
      doSearchFunc = self.DoSearchPlayer,
      searchResultHandle = self.PlayerResultHandle,
      btn_title = GetS(21861)
    },
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_room,
      foceReReq = true,
      doSearchFunc = self.DoSearchRoom,
      searchResultHandle = self.RoomResultHandle,
      btn_title = GetS(21862)
    },
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_wegame,
      foceReReq = true,
      doSearchFunc = self.DoSearchWegame,
      searchResultHandle = self.WegameResultHandle,
      btn_title = GetS(21868)
    },
    {
      categoryType = self.define.searchType.ct_common,
      subType = self.define.searchType.common_st_model,
      foceReReq = true,
      doSearchFunc = self.DoSearchModel,
      searchResultHandle = self.ModelResultHandle,
      btn_title = GetS(21869)
    }
  }
  for index, value in ipairs(self.DoSearchCfg) do
    value.checkKey = self:LocalGenKey(value.categoryType, value.subType)
  end
  self:InitView()
  if not self.timeKey then
    self.timeKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:Update()
    end, 0.5, -1, 0, false)
  end
  self:Update()
end

function SearchPlatformCtrl:Update()
  if #self.m_downloadingMaps > 0 then
    for k, v in pairs(self.m_downloadingMaps) do
      self:SetDownloadProgress(v)
    end
  end
end

function SearchPlatformCtrl:InitView(notReport)
  self.view.widgets.btn_clear:setVisible(false)
  self.view.ctrl_isHomePage:setSelectedIndex(1)
  self.view.ctrl_isResultNull:setSelectedIndex(0)
  self.tabIndex = self.define.searchType.common_st_all
  self.m_curShowHotWordCount = 0
  self.view.widgets.editbox:setText("")
  self.tabResultData = {}
  self.view.widgets.tabList:setNumItems(#self.DoSearchCfg)
  self:UpdateRecords(false)
  threadpool:work(function()
    GetInst("NSearchPlatformService"):ReqWorkSearchHotWordSync(false, false, generateRequestID(), nil)
    if GetInst("MiniUIManager"):IsShown("SearchPlatform") then
      self:UpdateHotWords(false)
    end
  end)
  if not notReport then
    standReportEvent(54, "SEARCH_TOP", "Close", "view")
    standReportEvent(54, "SEARCH_ENTRY", "InputBox", "view")
    standReportEvent(54, "SEARCH_ENTRY", "StartSearch", "view")
    standReportEvent(54, "SEARCH_HOT_WORDS", "ChangeOneBatch", "view")
    standReportEvent(54, "SEARCH_HISTORY", "Clear", "view")
    standReportEvent(54, "SEARCH_ENTRY", "Clear", "view")
  end
end

function SearchPlatformCtrl:Reset()
  self.super:Reset()
  self.m_mapItems = {}
  if self.timeKey then
    GetInst("MiniUIScheduler"):unreg(self.timeKey)
    self.timeKey = nil
  end
end

function SearchPlatformCtrl:FGUIHandleEvent(eventName)
end

function SearchPlatformCtrl:UpdateRecords(clear)
  if clear then
    self.model:ClearRecords()
  end
  local records = self.model:GetRecords()
  self.view.widgets.historyList:setNumItems(#records)
end

function SearchPlatformCtrl:Btn_deleteClick(obj, context)
  standReportEvent(54, "SEARCH_HISTORY", "Clear", "click")
  MessageBox(58, GetS(21822), function(btn)
    if btn == "right" then
      self:UpdateRecords(true)
    end
  end)
end

function SearchPlatformCtrl:Btn_clearClick(obj, context)
  self.view.widgets.editbox:setText("")
  self.view.widgets.btn_clear:setVisible(false)
  self:InitView(true)
end

function SearchPlatformCtrl:Btn_refreshClick(obj, context)
  standReportEvent(54, "SEARCH_HOT_WORDS", "ChangeOneBatch", "click")
  self:UpdateHotWords(true)
end

function SearchPlatformCtrl:HistoryListItemRenderer(comp, idx, obj)
  local records = self.model:GetRecords()
  if records[idx + 1] then
    local item = tolua.cast(obj, "miniui.GButton")
    item:setTitle(records[idx + 1])
    local standby1 = records[idx + 1]
    local standby2 = idx + 1
    standReportEvent(54, "SEARCH_HISTORY", "HistoryWordCard", "view", {standby1 = standby1, standby2 = standby2})
    if self.item_click_events[item] then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, self.item_click_events[item])
    end
    self.item_click_events[item] = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
      standReportEvent(54, "SEARCH_HISTORY", "HistoryWordCard", "click", {standby1 = standby1, standby2 = standby2})
      standReportEvent(54, "SEARCH_HISTORY", "HistoryWordCard", "search", {standby1 = standby1, standby2 = standby2})
      self.m_searchAction = self.define.searchAction.by_history
      self:DoSearch(records[idx + 1], true)
    end)
  end
end

function SearchPlatformCtrl:UpdateHotWords(switch)
  if switch and self.m_curShowHotWordCount > 0 then
    GetInst("NSearchPlatformService"):SwitchHotWord(self.m_curShowHotWordCount)
  end
  self.m_hotReportRequestID = GetInst("NSearchPlatformService"):GetHotWordRequestID()
  self.hotWordList = GetInst("NSearchPlatformService"):GetHotWordList()
  local switchedHotWord = GetInst("NSearchPlatformService"):GetSwitchedHotWord()
  self.m_curShowHotWordCount = #self.hotWordList
  if #self.hotWordList > 12 then
    self.m_curShowHotWordCount = 12
  end
  self.view.widgets.recommendList:setNumItems(self.m_curShowHotWordCount)
  local reportSlots = {}
  local reportWords = {}
  for i, hotWord in ipairs(self.hotWordList) do
    if i > self.m_curShowHotWordCount then
      break
    end
    table.insert(reportSlots, i + #switchedHotWord)
    table.insert(reportWords, hotWord.word)
  end
  local reportTab = {
    standby1 = table.concat(reportWords, ","),
    slot = table.concat(reportSlots, ","),
    request_id = self.m_hotReportRequestID
  }
  standReportEvent(54, "SEARCH_HOT_WORDS", "HotWordsCard", "view", reportTab)
end

function SearchPlatformCtrl:RecommendListItemRenderer(comp, idx, obj)
  local hotWordList = self.hotWordList
  if hotWordList[idx + 1] then
    local item = tolua.cast(obj, "miniui.GButton")
    item:setTitle(ReplaceFilterString(hotWordList[idx + 1].word))
    if self.item_click_events[item] then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, self.item_click_events[item])
    end
    self.item_click_events[item] = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
      local word = hotWordList[idx + 1].word
      local index = idx + 1
      local reportTab = {
        standby1 = word,
        slot = index,
        request_id = self.m_hotReportRequestID
      }
      standReportEvent(54, "SEARCH_HOT_WORDS", "HotWordsCard", "click", reportTab)
      standReportEvent(54, "SEARCH_HOT_WORDS", "HotWordsCard", "search", reportTab)
      self.m_searchAction = self.define.searchAction.by_hotword
      self:DoSearch(hotWordList[idx + 1].word, true)
    end)
  end
end

function SearchPlatformCtrl:Btn_returnClick(obj, context)
  local isHomePage = self.view.ctrl_isHomePage:getSelectedIndex() == 1
  if isHomePage then
    GetInst("NSearchPlatformService"):HideSearchPlatform()
    standReportEvent(54, "SEARCH_TOP", "Close", "click")
  else
    self:InitView()
  end
end

function SearchPlatformCtrl:Btn_searchClick(obj, context)
  standReportEvent(54, "SEARCH_ENTRY", "StartSearch", "click")
  standReportEvent(54, "SEARCH_ENTRY", "StartSearch", "search")
  self.m_searchAction = self.define.searchAction.by_self
  local input = self.view.widgets.editbox:getText()
  if "string" == type(input) then
    input = LuaReomve(input, " ")
    input = LuaReomve(input, "\r")
    input = LuaReomve(input, "\n")
  end
  if input == nil or input == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  if not CanUseNet() then
    ShowGameTips(GetS(3516), 3)
    return
  end
  self:DoSearch(input, false)
end

function SearchPlatformCtrl:TabListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if self.DoSearchCfg[idx + 1] then
    item:setTitle(self.DoSearchCfg[idx + 1].btn_title)
    if self.item_click_events[item] then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, self.item_click_events[item])
    end
    self.item_click_events[item] = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
      self:Btn_tabClick(idx + 1)
    end)
  end
end

function SearchPlatformCtrl:Btn_tabClick(index)
  if self:TickClickInterval("Btn_tabClick") then
    self.view.ctrl_tab:setSelectedIndex(self.tabIndex - 1)
    return
  end
  self.tabIndex = index
  local searchKey = self.model:GetCurSearchKey()
  self.view.widgets.tabResultList:setNumItems(0)
  self.view.widgets.commonResultList:setNumItems(0)
  self.m_mapItems = {}
  self.view.ctrl_isResultNull:setSelectedIndex(1)
  self:DoSearch(searchKey, false)
end

function SearchPlatformCtrl:AddRecord(word, type)
  self.model:AddRecord(word, type)
  self:UpdateRecords(false)
end

function SearchPlatformCtrl:DoSearch(inputStr, upEditbox)
  threadpool:work(function()
    if "string" ~= type(inputStr) or "" == inputStr then
      return
    end
    if self:CheckFilterString(inputStr) then
      ShowGameTips(GetS(121), 3)
      return
    end
    self:GenReportRequestID()
    if upEditbox then
      self.view.widgets.editbox:setText(inputStr)
      self.view.widgets.btn_clear:setVisible(true)
    end
    local categoryType = self.m_curResultType.categoryType
    local subType = self.tabIndex
    self.m_curResultType.subType = subType
    self.model:SetCurSearchKey(inputStr)
    self:AddRecord(inputStr, categoryType)
    local ret = self:GetSearchInterface(categoryType, subType)(self, inputStr)
    local searchKey = self.model:GetCurSearchKey()
    if GetInst("MiniUIManager"):IsShown("SearchPlatform") and searchKey == inputStr and self.tabIndex == subType then
      local evtTab = {
        cid = nil,
        request_id = self.m_requestID,
        standby1 = self.m_curResultType.subType,
        standby2 = self.m_searchAction,
        standby3 = inputStr
      }
      if 0 < #ret then
        standReportEvent(54, "SEARCH_RESULT", "SearchResult", "view", evtTab)
      else
        standReportEvent(54, "SEARCH_RESULT", "EmptyResult", "view", evtTab)
      end
      self:GetSearchResultHandler(categoryType, subType)(self, inputStr, ret)
    end
  end)
end

function SearchPlatformCtrl:GetSearchResultHandler(categoryType, subType)
  local localGk = self:LocalGenKey(categoryType, subType)
  local finded = false
  
  local function ret()
  end
  
  for index, value in ipairs(self.DoSearchCfg) do
    if localGk == value.checkKey then
      ret = value.searchResultHandle
      finded = true
      break
    end
  end
  if not finded then
    ret = self.DoSearchCfg[1].searchResultHandle
  end
  return ret
end

function SearchPlatformCtrl:GetSearchInterface(categoryType, subType)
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

function SearchPlatformCtrl:LocalGenKey(a, b)
  return string.format("lgck_%s_%s", tostring(a), tostring(b))
end

function SearchPlatformCtrl:DoSearchMerge(inputStr)
  return GetInst("NSearchPlatformService"):SearchMergeInterfaceSync(inputStr, true, false, true)
end

function SearchPlatformCtrl:DoSearchPlayer(inputStr)
  return GetInst("NSearchPlatformService"):RequestSearchPlayerByUinSync(inputStr, true)
end

function SearchPlatformCtrl:DoSearchRoom(inputStr)
  local uin, rtype = GetInst("NSearchPlatformService"):ParseSearchKeyToUin(inputStr)
  return GetInst("NSearchPlatformService"):RequestSearchRoomByUinSync(uin, rtype, true)
end

function SearchPlatformCtrl:DoSearchWegame(inputStr)
  return GetInst("NSearchPlatformService"):RequestSearchMapByStrSync(inputStr, true, true, 1)
end

function SearchPlatformCtrl:DoSearchModel(inputStr)
  return GetInst("NSearchPlatformService"):RequestSearchMapByStrSync(inputStr, true, true, 2)
end

function SearchPlatformCtrl:CommonResultHandle(inputStr, ret)
  self.view.ctrl_isHomePage:setSelectedIndex(0)
  self.conmmonResultData = {}
  local num = 0
  if 0 < #ret.players then
    num = num + 1
    self.conmmonResultData[num] = {
      list = ret.players,
      index = 0,
      tab_name = GetS(21861)
    }
  end
  if 0 < #ret.roomlist then
    num = num + 1
    self.conmmonResultData[num] = {
      list = ret.roomlist,
      index = 1,
      tab_name = GetS(21862)
    }
  end
  if 0 < #ret.maps then
    num = num + 1
    self.conmmonResultData[num] = {
      list = ret.maps,
      index = 2,
      tab_name = GetS(21865)
    }
  end
  if 0 < num then
    self.view.widgets.commonResultList:setNumItems(num)
    self.view.ctrl_isResultNull:setSelectedIndex(1)
  else
    self.view.ctrl_isResultNull:setSelectedIndex(0)
  end
  self.view.ctrl_tab:setSelectedIndex(0)
end

function SearchPlatformCtrl:CommonResultListItemRenderer(comp, idx, obj)
  local data = self.conmmonResultData[idx + 1]
  local item = tolua.cast(obj, "miniui.GComponent")
  local tab_name = item:getChild("tab_name")
  tab_name:setText(data.tab_name)
  local list = item:getChild("list")
  GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, index, obj)
    self:ResultItemRenderer(obj, data.index, data.list[index + 1], index)
  end)
  list:setNumItems(#data.list)
  list:setHeight(math.ceil(#data.list / 2) * 164)
end

function SearchPlatformCtrl:PlayerResultHandle(inputStr, ret)
  self.tabResultData.list = ret
  self.tabResultData.index = 0
  self:SetTabResultList(self.tabResultData.list)
end

function SearchPlatformCtrl:RoomResultHandle(inputStr, ret)
  self.tabResultData.list = ret
  self.tabResultData.index = 1
  self:SetTabResultList(self.tabResultData.list)
end

function SearchPlatformCtrl:WegameResultHandle(inputStr, ret)
  self.tabResultData.list = {}
  for k, v in ipairs(ret) do
    if v.casual == 1 then
      table.insert(self.tabResultData.list, v)
    end
  end
  self.tabResultData.index = 2
  self:SetTabResultList(self.tabResultData.list)
end

function SearchPlatformCtrl:ModelResultHandle(inputStr, ret)
  self.tabResultData.list = {}
  for k, v in ipairs(ret) do
    if not v.casual or v.casual == 0 then
      table.insert(self.tabResultData.list, v)
    end
  end
  self.tabResultData.index = 2
  self:SetTabResultList(self.tabResultData.list)
end

function SearchPlatformCtrl:SetTabResultList(ret)
  if 0 < #ret then
    self.view.ctrl_isResultNull:setSelectedIndex(1)
  else
    self.view.ctrl_isResultNull:setSelectedIndex(0)
  end
  self.view.widgets.tabResultList:setNumItems(#ret)
end

function SearchPlatformCtrl:TabResultListItemRenderer(comp, idx, obj)
  self:ResultItemRenderer(obj, self.tabResultData.index, self.tabResultData.list[idx + 1], idx)
end

function SearchPlatformCtrl:ResultItemRenderer(obj, selectIndex, data, idx)
  local item = tolua.cast(obj, "miniui.GComponent")
  item:getController("c1"):setSelectedIndex(selectIndex)
  local evtTab = {
    cid = data.owid,
    request_id = self.m_requestID,
    standby1 = self.m_curResultType.subType,
    standby2 = self.m_searchAction,
    standby3 = self.view.widgets.editbox:getText()
  }
  standReportEvent(54, "SEARCH_RESULT", "ContentCard", "view", evtTab)
  if selectIndex == 0 then
    self:ResultItemRenderer_Player(item, data)
  elseif selectIndex == 1 then
    self:ResultItemRenderer_Room(item, data, idx + 1)
  elseif selectIndex == 2 then
    self:ResultItemRenderer_Map(item, data)
  end
end

function SearchPlatformCtrl:ResultItemRenderer_Map(item, data)
  self.m_mapItems[data.owid] = {item, data}
  local map_pic = item:getChild("map_pic")
  local player_name = item:getChild("player_name")
  local map_name = item:getChild("map_name")
  local tag = item:getChild("tag")
  local play_count = item:getChild("play_count")
  local btn_enter = item:getChild("btn_enter")
  local btn_download = item:getChild("btn_download")
  local controller_c1_2_1 = item:getController("c1_2_1")
  if data.casual == 1 then
    controller_c1_2_1:setSelectedIndex(1)
  else
    controller_c1_2_1:setSelectedIndex(0)
  end
  map_pic:setURL("ui/snap_empty.png")
  LoadSetMapThumbnail(data, map_pic)
  player_name:setText(data.author_name)
  map_name:setText(Utf8StringSubByWidth(data.name, 24))
  tag:setText(data.map_name)
  play_count:setText(data.play_count or 0)
  play_count:setText(data.download_count or 0)
  tag:setText(GetInst("MapKindMgr"):GetKindName(data.label, data.worldtype))
  self:SetDownloadBtnState(item, data)
  if item.listener_enter then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.listener_enter)
  end
  item.listener_enter = GetInst("MiniUIEventDispatcher"):addEventListener(btn_enter, UIEventType_Click, function(obj, context)
    if self:TickClickInterval("MapItemEnterBtn_OnClick") then
      return
    end
    local standby1 = ""
    standby1 = tostring(isMapOwner(data))
    standby1 = standby1 .. "1"
    standby1 = standby1 .. tostring(getMapWorldType(data))
    standReportEvent(54, "SEARCH_RESULT", "CardButton", "click")
    InsertStandReportGameOpenParamArg({
      sceneid = 54,
      cardid = "SEARCH_RESULT",
      compid = "CardButton",
      standby1 = standby1
    })
    if data.casual == 1 then
      GetInst("GameHallToolInterface"):CommonMapJoinClickCall(data.owid)
    elseif EnterDownloadedMap(data) then
      GetInst("MiniUIManager"):CloseUI("SearchPlatformAutoGen", true)
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
    end
  end)
  if item.listener_download then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.listener_download)
  end
  item.listener_download = GetInst("MiniUIEventDispatcher"):addEventListener(btn_download, UIEventType_Click, function(obj, context)
    if self:TickClickInterval("MapItemDownloadBtn_OnClick") then
      return
    end
    local state = GetMapDownloadBtnState(data)
    if state.buttontype == DOWNBTN_DOWNLOAD or state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
      local evtTab = {
        cid = data.owid,
        request_id = self.m_requestID,
        standby1 = self.m_curResultType.subType,
        standby2 = self.m_searchAction,
        standby3 = self.view.widgets.editbox:getText()
      }
      standReportEvent(54, "SEARCH_RESULT", "CardButton", "click", evtTab)
      DownloadMap(data, {})
      table.insert(self.m_downloadingMaps, data.owid)
    elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
      StopDownloadMap(data)
      self:RemoveDownloadingMap(data.owid)
    end
  end)
  if item.listener_item then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.listener_item)
  end
  if self.item_click_events[item] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, self.item_click_events[item])
  end
  if item.map_pic then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.map_pic)
  end
  item.map_pic = GetInst("MiniUIEventDispatcher"):addEventListener(map_pic, UIEventType_Click, function(obj, context)
    local evtTab = {
      cid = data.owid,
      request_id = self.m_requestID,
      standby1 = self.m_curResultType.subType,
      standby2 = self.m_searchAction,
      standby3 = self.view.widgets.editbox:getText()
    }
    standReportEvent(54, "SEARCH_RESULT", "ContentCard", "click", evtTab)
    if self:TickClickInterval("MapItem_OnClick") then
      return
    end
    ShowMiniWorksMapDetail(data, nil, nil, {})
  end)
end

function SearchPlatformCtrl:RemoveDownloadingMap(owid)
  for k, v in pairs(self.m_downloadingMaps) do
    if v == owid then
      table.remove(self.m_downloadingMaps, k)
      break
    end
  end
end

function SearchPlatformCtrl:SetDownloadProgress(owid)
  MiniLog("SearchPlatformCtrl:SetDownloadProgress(owid)" .. owid)
  if self.m_mapItems[owid] then
    MiniLog("SearchPlatformCtrl:SetDownloadProgress(owid) self.m_mapItems[owid] ")
    self:SetDownloadBtnState(self.m_mapItems[owid][1], self.m_mapItems[owid][2])
  end
end

function SearchPlatformCtrl:SetDownloadBtnState(item, map)
  local btn_enter = item:getChild("btn_enter")
  local btn_download = item:getChild("btn_download")
  if map.casual == 1 then
    btn_enter:setVisible(true)
    btn_download:setVisible(false)
    return
  end
  local state = GetMapDownloadBtnState(map)
  local progressBar = btn_download:getChild("progress")
  local pause = btn_download:getChild("pause")
  local download = btn_download:getChild("download")
  pause:setVisible(false)
  download:setVisible(false)
  if state.buttontype == DOWNBTN_DOWNLOAD then
    btn_enter:setVisible(false)
    btn_download:setVisible(true)
    download:setVisible(true)
    progressBar:setFillAmount(0)
  elseif state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    btn_enter:setVisible(false)
    btn_download:setVisible(true)
    download:setVisible(true)
    local progress = state.progress
    progressBar:setFillAmount(progress / 100)
  elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    btn_enter:setVisible(false)
    btn_download:setVisible(true)
    pause:setVisible(true)
    local progress = state.progress
    progressBar:setFillAmount(progress / 100)
  elseif state.buttontype == DOWNBTN_ENTERWORLD then
    btn_enter:setVisible(true)
    btn_download:setVisible(false)
    self:RemoveDownloadingMap(map.owid)
  end
end

function SearchPlatformCtrl:ResultItemRenderer_Room(item, data, slot)
  local room_pic = item:getChild("room_pic")
  local map_name2 = item:getChild("map_name2")
  local room_name = item:getChild("room_name")
  local player_head2 = item:getChild("player_head2")
  local headicon = player_head2:getChild("headicon")
  local headframe = player_head2:getChild("headframe")
  local player_name2 = item:getChild("player_name2")
  local btn_enter2 = item:getChild("btn_enter2")
  local player_count = item:getChild("player_count")
  local cid
  if data.fromowid and data.fromowid > 0 then
    cid = tostring(data.fromowid)
  elseif data.owid and 0 < data.owid then
    cid = tostring(data.owid)
  elseif data.wid and 0 < data.wid then
    cid = tostring(data.wid)
  elseif data.map_type then
    cid = data.map_type
  end
  room_pic:setURL("ui/snap_empty.png")
  local url_list
  local cache_file_path = ""
  local md5
  if data.thumbnail_url and data.thumbnail_md5 and data.thumbnail_url ~= "" and data.thumbnail_md5 ~= "" then
    url_list = {
      data.thumbnail_url
    }
    cache_file_path = AllRoomManager.RoomThumbnailDir .. data.thumbnail_md5 .. data.thumbnail_ext
    md5 = data.thumbnail_md5
  elseif data.thumbnail and data.thumbnail ~= "" then
    url_list = {
      data.thumbnail
    }
    cache_file_path = AllRoomManager.RoomThumbnailDir .. cid
  end
  DownloadThumbnail(url_list, cache_file_path, nil, md5, nil, nil, function(errCode, file_path)
    if not tolua.isnull(room_pic) then
      room_pic:setIcon(file_path)
    end
  end)
  map_name2:setText(data.map_name)
  local roomName = ""
  if data.room_name then
    local tmpRoomName = GetCSRoomNameShow(data)
    local filteredRoomName = DefMgr:filterString(tmpRoomName)
    roomName = filteredRoomName
  elseif data.roomname then
    local filteredRoomName = DefMgr:filterString(data.roomname)
    roomName = filteredRoomName
  end
  room_name:setText(Utf8StringSubByWidth(roomName, 20))
  local uin
  if data.owneruin then
    uin = getShortUin(data.owneruin)
  elseif data._k_ then
    local ruin, rid = getRoomUinAndRoomID(data._k_)
    if ruin then
      uin = ruin
    end
  end
  HeadCtrl:SetPlayerHeadIcoByUin(headicon, uin)
  setUIObjectHeadPic(headframe, data.ownericonframe)
  player_name2:setText(data.nick_name)
  if data.nplayers and data.maxplayers then
    player_count:setText(data.nplayers .. "/" .. data.maxplayers)
  elseif data.player_max then
    local playercount = data.player_count or 0
    player_count:setText(playercount .. "/" .. data.player_max)
  else
    player_count:setText("")
  end
  item:getController("c1_1_2"):setSelectedIndex(0)
  if data.password and data.password ~= "" then
    item:getController("c1_1_2"):setSelectedIndex(1)
  end
  item:getController("c1_1_1"):setSelectedIndex(0)
  if data.isCloudRoom then
    item:getController("c1_1_1"):setSelectedIndex(1)
  end
  
  local function enterFunc()
    if self:TickClickInterval("RoomItemEnterBtn_OnClick") then
      return
    end
    if data then
      InsertStandReportGameJoinParamArg({
        sceneid = 54,
        cardid = "SEARCH_RESULT",
        compid = "CardButton",
        slot = slot
      })
      GetInst("RoomService"):EnterRoomByDesc(slot, false, data)
    end
  end
  
  if self.item_click_events[item] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, self.item_click_events[item])
  end
  self.item_click_events[item] = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
    enterFunc()
  end)
end

function SearchPlatformCtrl:ResultItemRenderer_Player(item, data)
  local player_head = item:getChild("player_head")
  local headicon = player_head:getChild("headicon")
  local headframe = player_head:getChild("headframe")
  local name = item:getChild("name")
  local uid = item:getChild("uid")
  local fun_count = item:getChild("fun_count")
  local map_count = item:getChild("map_count")
  local btn_follow = item:getChild("btn_follow")
  local btn_unfollow = item:getChild("btn_unfollow")
  HeadCtrl:SetPlayerHeadIcoByUin(headicon, data.uin, data.profile.Model, data.profile.SkinID)
  setUIObjectHeadPic(headframe, data.profile.head_frame_id or 1)
  name:setText(Utf8StringSubByWidth(data.profile.RoleInfo.NickName, 40))
  uid:setText("(" .. getShortUin(data.uin) .. ")")
  fun_count:setText(data.profile.fun_count)
  map_count:setText(data.profile.map_count)
  btn_follow:setVisible(false)
  btn_unfollow:setVisible(false)
  if data.uin ~= AccountManager:getUin() then
    local canFollow = CanFollowPlayer(data.uin)
    btn_follow:setVisible(canFollow)
    btn_unfollow:setVisible(not canFollow)
    
    local function fun()
      if self:TickClickInterval("PlayerItemFollowBtn_OnClick") then
        return
      end
      if data.uin and data.uin > 0 then
        local canFollow = CanFollowPlayer(data.uin)
        ReqFollowPlayer(data.uin, canFollow)
        btn_follow:setVisible(not canFollow)
        btn_unfollow:setVisible(canFollow)
      end
    end
    
    if item.listener_follow then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.listener_follow)
    end
    item.listener_follow = GetInst("MiniUIEventDispatcher"):addEventListener(btn_follow, UIEventType_Click, function(obj, context)
      fun()
    end)
    if item.listener_unfollow then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.listener_unfollow)
    end
    item.listener_unfollow = GetInst("MiniUIEventDispatcher"):addEventListener(btn_unfollow, UIEventType_Click, function(obj, context)
      fun()
    end)
    if item.listener_head then
      GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.listener_head)
    end
    item.listener_head = GetInst("MiniUIEventDispatcher"):addEventListener(player_head, UIEventType_Click, function(obj, context)
      if self:TickClickInterval("PlayerItemHeadBtn_OnClick") then
        return
      end
      local uin = data.uin
      if uin and 0 < uin then
        OpenNewPlayerCenter(uin)
        SearchWatchUin = uin
      end
    end)
  end
  if self.item_click_events[item] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, self.item_click_events[item])
  end
end

function SearchPlatformCtrl:IsClickSleep(key)
  key = key or ""
  self.m_clickSleepTime[key] = self.m_clickSleepTime[key] or 0
  local ret = os.time() - self.m_clickSleepTime[key] < 1
  return ret
end

function SearchPlatformCtrl:TickClickInterval(key, showTips)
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

function SearchPlatformCtrl:Editbox_LostFocus(obj, context)
  local input = self.view.widgets.editbox:getText()
  standReportEvent(54, "SEARCH_ENTRY", "InputBox", "view", {standby1 = input})
end

function SearchPlatformCtrl:Editbox_TextChange(obj, context)
  local input = self.view.widgets.editbox:getText()
  if input and input ~= "" then
    self.view.widgets.btn_clear:setVisible(true)
  else
    self.view.widgets.btn_clear:setVisible(false)
  end
end

function SearchPlatformCtrl:GenReportRequestID()
  self.m_requestID = generateRequestID()
end

function SearchPlatformCtrl:CheckFilterString(content, isShowTips)
  local ret = false
  if DefMgr:checkFilterString(content) then
    if isShowTips then
      ShowGameTips(GetS(121), 3)
    end
    ret = true
  end
  print(" DefMgr:checkFilterString(content)", DefMgr:checkFilterString(content), content)
  return ret
end
