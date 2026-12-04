local GuideComponent_PopupDialog = Class("GuideComponent_PopupDialog")

local function handler(obj, method, params)
  return function(...)
    return method(obj, (...), params)
  end
end

local MAP_OPERATE_STATUS = {
  UNDOWNLOAD = 1,
  DOWNLOADING = 2,
  DOWNLOADED = 3,
  isMapDownloading = function(self, status)
    return status == self.DOWNLOADING
  end,
  isMapDownloaded = function(self, status)
    return status == self.DOWNLOADED
  end
}

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_PopupDialog", ...)
end

local clickTime

local function isAllowClick()
  local current = os.time()
  if clickTime and current <= clickTime + 1 then
    return false
  end
  clickTime = current
  return true
end

function GuideComponent_PopupDialog:InitComponent(container, componentNode, content)
  if not componentNode then
    _DebugGuideLog("\231\187\132\228\187\182\233\133\141\231\189\174\228\184\186\231\169\186")
    return
  end
  self.isClose = false
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.content = content
  self.mapStatus = MAP_OPERATE_STATUS.UNDOWNLOAD
  self.isOver = false
  self.isEnterEditMap = false
  self.hasTryEnterEditMap = false
  self.rootNode = container:GetRoot()
  self.rootNode:setClickPass(false)
  self.listenerList = {}
  local comp_title = self.component:getChild("title")
  local dlgCfg = self.stepData.param
  local btn_close = comp_title:getChild("btn_close")
  if btn_close then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_close, UIEventType_Click, handler(self, self.OnClickClose))
    table.insert(self.listenerList, {obj = btn_close, key = key})
    btn_close:setVisible(dlgCfg.can_close)
  else
    _DebugGuideLog("btn_close \230\137\190\228\184\141\229\136\176", componentNode)
  end
  local title = comp_title:getChildByPath("title1")
  title:setText(dlgCfg.title)
  self.optionCellList = {}
  self.optionList = self.component:getChild("list_option")
  local listWidth = {
    454,
    643,
    888
  }
  local widthIdx = #dlgCfg.options
  if widthIdx > #listWidth then
    widthIdx = #listWidth
  end
  local removeCnt = 3 - widthIdx
  if 0 < removeCnt then
    for i = removeCnt, 1, -1 do
      self.optionList:removeChildAt(i)
    end
  end
  self.optionList:setWidth(listWidth[widthIdx])
  for i = 1, #dlgCfg.options do
    local optionCfg = dlgCfg.options[i]
    if not optionCfg then
      break
    end
    local idx = optionCfg.idx
    if 3 < idx then
      idx = 3
    elseif idx <= 0 then
      idx = 1
    end
    local btn_option
    if 4 <= i then
      btn_option = self.optionList:addItemFromPool("ui://guideu1/component/btn_option" .. idx)
    else
      btn_option = self.optionList:getChildAt(idx - 1)
    end
    if btn_option then
      self.optionCellList[idx] = btn_option
      local t1 = btn_option:getChild("title")
      t1:setText(optionCfg.title)
      local c1 = btn_option:getChild("content")
      c1:setText(optionCfg.content)
      local loader = btn_option:getChild("loader_pic")
      if type(optionCfg.native_pic_path) == "function" then
        optionCfg.native_pic_path(function()
          return self.bClose
        end, loader)
      elseif type(optionCfg.native_pic_path) == "string" then
        loader:setURL(optionCfg.native_pic_path)
      end
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_option, UIEventType_Click, function(...)
        self:OnClickOption(i, optionCfg, ...)
      end)
      table.insert(self.listenerList, {obj = btn_option, key = key})
    else
      _DebugGuideLog("btn_option" .. i .. " \230\137\190\228\184\141\229\136\176")
    end
  end
  local isRender = false
  
  local function ResetFinger()
    if self.isClose then
      return
    end
    local finger = self.component:getChild("finger")
    if finger then
      finger:setVisible(false)
      if dlgCfg.show_finger_idx then
        local optionCell = self.optionCellList[dlgCfg.show_finger_idx]
        local x, y = optionCell:getX(), optionCell:getY()
        finger:setPosition(x + self.optionList:getX() + 0.85 * optionCell:getWidth(), y + self.optionList:getY() + 0.8 * optionCell:getHeight())
        finger:addRelation(optionCell, Right_Right_RelationType)
        finger:addRelation(optionCell, Bottom_Bottom_RelationType)
        if dlgCfg.show_finger_idx > 1 and 0 < x or dlgCfg.show_finger_idx == 1 then
          isRender = true
          finger:setVisible(true)
        end
      else
        isRender = true
      end
    end
  end
  
  threadpool:work(function()
    while not isRender do
      ResetFinger()
      threadpool:wait(0)
    end
  end)
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(self.component, UIEventType_SizeChange, function(obj, context)
    ResetFinger()
  end)
  table.insert(self.listenerList, {
    obj = self.component,
    key = key1
  })
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.component, UIEventType_PositionChange, function(obj, context)
    ResetFinger()
  end)
  table.insert(self.listenerList, {
    obj = self.component,
    key = key2
  })
  standReportEventWithLog(3910, "NEW_GUIDE_CREATE_WORLD", "popup", "view")
end

function GuideComponent_PopupDialog:Display()
  if self.component then
    self.component:setVisible(true)
  end
end

function GuideComponent_PopupDialog:OnClickClose()
  self.isClose = true
  standReportEventWithLog(3910, "NEW_GUIDE_CREATE_WORLD", "close", "click")
  _DebugGuideLog("\229\133\179\233\151\173\233\133\141\231\189\174\229\188\185\231\170\151")
  self.bClose = true
  self.isOver = true
  if self.owner then
    self.owner:Skip()
  end
end

function GuideComponent_PopupDialog:OnClickOption(idx, optionCfg, obj, ...)
  self.isClose = true
  if not isAllowClick() then
    _DebugGuideLog("\230\137\147\229\188\128\232\129\148\230\156\186\229\164\167\229\142\133\229\134\133\232\129\148\230\156\186 \229\128\146\232\174\161\230\151\182\229\134\133\233\135\141\229\164\141\231\130\185\229\135\187")
    return
  end
  _DebugGuideLog("\231\130\185\229\135\187\233\133\141\231\189\174\229\188\185\231\170\151\233\128\137\233\161\185", string.format("game_type:%s, map_pool:%s", tostring(optionCfg.game_type), tostring(optionCfg.map_pool)), optionCfg)
  self.isEnterEditMap = false
  standReportEventWithLog(3910, "NEW_GUIDE_CREATE_WORLD", "popup", "click", {standby1 = idx})
  GetInst("MiniUIGuideMgr"):SetEnterFromV2Maptype(true)
  if optionCfg.game_type == 0 then
    _DebugGuideLog("\230\150\176\229\187\186\229\134\146\233\153\169\230\168\161\229\188\143")
    self:EnterAdvMap()
  elseif optionCfg.game_type == 1 then
    _DebugGuideLog("\229\141\149\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174")
    optionCfg.entrance = EEntrance.Single_to_SingleGame
    
    function optionCfg.OnFinish(isOK)
      if self.owner then
        self.owner:Skip()
      end
    end
    
    GuideDownloadAndEnterMap(optionCfg.mapId, GuideEnterSingleMap, optionCfg, false)
  elseif optionCfg.game_type == 3 then
    _DebugGuideLog("\229\141\149\230\156\186\229\136\155\233\128\160\231\188\150\232\190\145\230\168\161\229\188\143\233\133\141\231\189\174")
    self.isEnterEditMap = true
    optionCfg.entrance = EEntrance.Single_to_SingleGame
    
    function optionCfg.OnFinish(isOK)
      if self.owner then
        self.owner:Skip()
      end
    end
    
    GuideDownloadAndEnterMap(optionCfg.mapId, GuideEnterSingleMap, optionCfg, true)
  elseif optionCfg.game_type == 2 then
    _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174")
    if not optionCfg.map_pool or optionCfg.map_pool > 2 then
      _DebugGuideLog("ERROR map_pool \233\133\141\231\189\174\233\148\153\232\175\175", optionCfg)
      if self.owner then
        self.owner:Skip()
      end
      return
    end
    if optionCfg.map_pool == 0 then
      _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143 map_pool==0 \232\175\187\229\143\150option\231\154\132maplist\233\133\141\231\189\174 mapId=", tostring(optionCfg.mapId))
      optionCfg.entrance = EEntrance.Single_to_MultiGame
      
      function optionCfg.OnFinish(isOK)
        if self.owner then
          self.owner:Skip()
        end
      end
      
      GuideDownloadAndEnterMap(optionCfg.mapId, GuideQuickCreateMultiRoom, optionCfg, false)
    elseif optionCfg.map_pool == 1 then
      _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143 map_pool==1 \232\175\187\229\143\150\231\188\147\229\173\152\229\183\165\229\157\138\230\142\168\232\141\144\229\156\176\229\155\190")
      optionCfg.entrance = EEntrance.Single_to_MultiGame
      
      function optionCfg.OnFinish(isOK)
        if self.owner then
          self.owner:Skip()
        end
      end
      
      optionCfg.isFromMiniwork = true
      GuideDownloadAndEnterMap(optionCfg.mapId, GuideQuickCreateMultiRoom, optionCfg, false)
    elseif optionCfg.map_pool == 2 then
      _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143 map_pool==2 \232\129\148\230\156\186\229\164\167\229\142\133\229\134\133\232\129\148\230\156\186")
      threadpool:work(function()
        threadpool:wait(0)
        self:QuickJoinMultiRoom(optionCfg)
      end)
    end
  elseif optionCfg.game_type == 4 then
    _DebugGuideLog("\230\150\176\229\187\186\229\136\155\233\128\160\230\168\161\229\188\143\229\156\176\229\155\190")
    self:EnterCreateMap()
  elseif optionCfg.game_type == 5 then
    _DebugGuideLog("\230\150\176\229\187\186\229\188\128\229\143\145\232\128\133\229\156\176\229\155\190")
    self:EnterDeveloperMap()
  else
    _DebugGuideLog("ERROR game_type \233\133\141\231\189\174\233\148\153\232\175\175", optionCfg)
    if self.owner then
      self.owner:Skip()
    end
  end
end

local function PrevEnterEditMap()
  _DebugGuideLog("\230\137\147\229\188\128\231\188\150\232\190\145\229\136\155\233\128\160\230\168\161\229\188\143, \232\191\155\229\133\165\229\173\152\230\161\163 \230\136\145\231\154\132\231\149\140\233\157\162")
  GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Single_to_SingleGame)
  if getglobal("RoomFrame") and IsRoomFrameShown() then
    CloseRoomFrame()
  end
  MiniLobbyFrameCenterLocalMap_OnClick()
  GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):MyMapList_Btn()
  if setReportParamsCache then
    setReportParamsCache(GuideReportSceneId, "NEW_GUIDE_CREATE_WORLD", "popup", g_stat_game_src.guide_popup_dlg_single_adv)
  end
end

function GuideComponent_PopupDialog:EnterAdvMap()
  local function onFinish(isOK)
    if self.owner then
      self.owner:Finish()
    end
  end
  
  GuideEnterAdvMap({
    type = 1,
    entrance = EEntrance.Single_to_SingleGame,
    OnFinish = onFinish
  })
end

function GuideComponent_PopupDialog:EnterCreateMap()
  local function onFinish(isOK)
    if self.owner then
      self.owner:Finish()
    end
  end
  
  GuideEnterAdvMap({
    type = 2,
    entrance = EEntrance.Single_to_SingleGame,
    OnFinish = onFinish
  })
end

function GuideComponent_PopupDialog:EnterDeveloperMap()
  local function onFinish(isOK)
    if self.owner then
      self.owner:Finish()
    end
  end
  
  GuideEnterDeveloperMap({
    entrance = EEntrance.Single_to_SingleGame,
    OnFinish = onFinish
  })
end

function GuideComponent_PopupDialog:EnterSingleMap(mapInfo)
  _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190")
  local status = GetMapDownloadBtnState(mapInfo)
  if status.buttontype == DOWNBTN_ENTERWORLD then
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\229\183\178\228\184\139\232\189\189")
    self:EnterMap(mapInfo)
  elseif not MAP_OPERATE_STATUS:isMapDownloaded(self.mapStatus) and not MAP_OPERATE_STATUS:isMapDownloading(self.mapStatus) then
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\188\128\229\167\139\228\184\139\232\189\189\229\156\176\229\155\190")
    self.mapStatus = MAP_OPERATE_STATUS.DOWNLOADING
    self:downLoadMap(mapInfo)
    ShowLoadLoopFrame2(true, "GuideComponent_PopupDialog:EnterSingleMap")
    threadpool:work(function()
      local lastTime = os.time() + 20
      repeat
        threadpool:wait(0.25)
        if not IsShowLoadLoopFrame2() then
          ShowLoadLoopFrame2(true, "GuideComponent_PopupDialog:EnterSingleMap")
        end
        local status = GetMapDownloadBtnState(mapInfo)
        if status.buttontype == DOWNBTN_ENTERWORLD then
          self.mapStatus = MAP_OPERATE_STATUS.DOWNLOADED
        elseif status.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
          self:downLoadMap(mapInfo)
        else
          _DebugGuideLog("\229\156\176\229\155\190\228\184\139\232\189\189ing ", status.buttontype, status.progress, status.isWaiting)
        end
      until self.mapStatus == MAP_OPERATE_STATUS.DOWNLOADED or lastTime < os.time()
      ShowLoadLoopFrame2(false)
      if self.mapStatus == MAP_OPERATE_STATUS.DOWNLOADED then
        _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\228\184\139\232\189\189\229\174\140\230\175\149")
        if not self.isOver then
          self:EnterMap(mapInfo)
        end
      else
        _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\228\184\139\232\189\189\229\164\177\232\180\165")
        self.mapStatus = MAP_OPERATE_STATUS.UNDOWNLOAD
        if not self.isOver then
          ShowGameTips(GetS(3851), 3)
        end
      end
    end)
  else
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \230\173\163\229\156\168\228\184\139\232\189\189\229\156\176\229\155\190")
  end
end

function GuideComponent_PopupDialog:EnterTempMap(mapId)
end

function GuideComponent_PopupDialog:EnterMap(mapInfo)
  if self.isOver then
    return
  end
  if false == self:CheckMapIsValid(mapInfo) then
    _DebugGuideLog("\232\191\155\229\133\165\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\231\137\136\230\156\172\228\184\141\229\140\185\233\133\141")
    return
  end
  if getglobal("RoomFrame") and IsRoomFrameShown() then
    CloseRoomFrame()
  end
  _DebugGuideLog("\232\191\155\229\133\165\229\141\149\230\156\186\229\156\176\229\155\190")
  GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Single_to_SingleGame)
  if setReportParamsCache then
    setReportParamsCache(GuideReportSceneId, "NEW_GUIDE_CREATE_WORLD", "popup", g_stat_game_src.guide_popup_dlg_single_miniwork)
  end
  if self.isEnterEditMap then
    _DebugGuideLog("\232\183\179\232\189\172\229\136\155\233\128\160\231\188\150\232\190\145\229\156\176\229\155\190")
    local worldInfo = AccountManager:findWorldDesc(mapInfo.owid)
    local pOwid = worldInfo.worldid
    
    local function callback(wid, wid2, ts, sign)
      if self.hasTryEnterEditMap then
        return
      end
      self.hasTryEnterEditMap = true
      local newwid = wid2
      local _result = AccountManager:requestCreateWorldByTemp(pOwid, newwid, GetInst("TempMapInterface"):CreateTempMapName(pOwid), ts, sign)
      if _result == 0 then
        if AccountManager:requestEnterWorld(newwid or 0) then
          GetInst("UIManager"):HideAll()
          UIFrameMgr:hideAllFrame()
          PrevEnterEditMap()
          ShowLoadingFrame()
          GetInst("SimpleLocalData"):SetTempNameIndexByOwidAdd(pOwid)
          GetInst("TempMapInterface"):statisticsUseTempResult(newwid)
        else
          self.hasTryEnterEditMap = false
        end
      else
        self.hasTryEnterEditMap = false
      end
    end
    
    ReqUseTempMap(mapInfo.owid, worldInfo.worldid, function(wid, wid2, ts, sign)
      HideLobby()
      if callback then
        callback(wid, wid2, ts, sign)
      end
    end)
    return
  end
  if mapInfo.worldtype == 4 or mapInfo.worldtype == 1 then
    _DebugGuideLog("\232\183\179\232\189\172\229\183\165\229\157\138\229\141\149\230\156\186\229\136\155\233\128\160\229\156\176\229\155\190")
    MiniLobbyFrameCenterLocalMap_OnClick()
    local worldId = mapInfo.owid
    
    local function RequestEnterWorld_callback()
      local worldInfo = AccountManager:findWorldDesc(worldId)
      RequestEnterWorld(worldInfo.worldid, false, function(succeed)
        if succeed then
          if worldInfo then
            GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
          end
          EnterWorld_ExtraSet("", 1)
          HideLobby()
          ShowLoadingFrame()
          ns_ma.ma_play_map_set_enter({where = "single"})
        end
      end)
    end
    
    RequestEnterWorld_callback()
  else
    _DebugGuideLog("\232\183\179\232\189\172\229\183\165\229\157\138\229\141\149\230\156\186\231\142\169\230\179\149\229\156\176\229\155\190")
    MapStatusBtnOnClick("V2Popup", mapInfo, {
      fromUiLabel = 7,
      fromUiPart = nil,
      enter = 1
    }, 1)
  end
end

function GuideComponent_PopupDialog:QuickJoinMultiRoom(optionCfg)
  _DebugGuideLog("\230\137\147\229\188\128\232\129\148\230\156\186\229\164\167\229\142\133\229\134\133\232\129\148\230\156\186")
  local mapInfoList = AllRoomManager:GetMapTypeRoomCache("RoomFrame"):GetCache()
  local len = mapInfoList and #mapInfoList or 0
  local is_repeat_req = false
  if len == 0 then
    is_repeat_req = true
    _DebugGuideLog("\229\176\157\232\175\149\230\139\137\229\143\150\230\142\168\232\141\144\229\156\176\229\155\190")
    mapInfoList = GetInst("RoomService"):GetRoomMaps(1)
    len = mapInfoList and #mapInfoList or 0
    _DebugGuideLog("\230\142\168\232\141\144\229\156\176\229\155\190 len=", len)
  end
  if 0 < len then
    GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Single_to_MultiGame)
    math.randomseed(tostring(os.time()):reverse():sub(1, 7))
    local index = math.random(len)
    if is_repeat_req and mapInfoList[len] and mapInfoList[len].map_type then
      local map_id = mapInfoList[len].map_type
      _DebugGuideLog("\230\142\168\232\141\144\229\156\176\229\155\190 map_id=", map_id)
      ReqMapInfo({map_id}, EnterMap)
      return
    end
    extraParams = {isQuicKJoin = true}
    RoomFrameEnterRoomBtn_OnClick(index)
    if setReportParamsCache then
      print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[RoomFrameBottomFastEnterBtn_OnClick]normal ")
      local _mIsOpenMapFrame = mIsOpenMapFrame and 8 or 0
      local _CurLeftBtnIndex = 1
      local gamelabel = GetFilterType()
      if gamelabel then
        _CurLeftBtnIndex = gamelabel
      end
      setReportParamsCache(GuideReportSceneId, reportCardName[_mIsOpenMapFrame + _CurLeftBtnIndex], "QuickJoin", g_stat_game_src.guide_popup_dlg_multi_roompool)
    end
    extraParams = nil
    if self.owner then
      self.owner:Skip()
    end
  else
    optionCfg.entrance = EEntrance.Single_to_MultiGame
    
    function optionCfg.OnFinish(isOK)
      if self.owner then
        self.owner:Skip()
      end
    end
    
    GuideDownloadAndEnterMap(optionCfg.mapId, GuideQuickCreateMultiRoom, optionCfg, false)
  end
end

function GuideComponent_PopupDialog:CheckMapIsValid(mapInfo)
  return CheckMapVersionIsValid(mapInfo)
end

function GuideComponent_PopupDialog:downLoadMap(mapInfo)
  if not mapInfo then
    return false
  end
  if not self:CheckMapIsValid(mapInfo) then
    return false
  end
  local options = {}
  local btnstate = GetMapDownloadBtnState(mapInfo)
  if btnstate.buttontype == DOWNBTN_DOWNLOAD then
    if mapInfo.worldtype ~= 9 and GetDownArchiveNum() >= DownArchiveMaxNum() then
      ShowGameTips(GetS(28), 3)
      return false
    end
    if mapInfo.worldtype == 9 and GetDownArchiveNum() >= DownArchiveMaxNum() then
      ShowGameTips(GetS(7571), 3)
      return false
    end
    if getglobal("MiniWorksFrame"):IsShown() and mapservice.net_flow.wait and mapservice.net_flow.wait > 0 then
      if GetClientInfo():getApiId() == 999 then
        mapservice.net_flow.wait = 2
      end
      if t_ad_data.canShow(12) then
        OnReqWatchADDownMap()
      end
      SetWaitDownMapFrame(mapInfo, options, mapservice.net_flow.wait)
      return false
    else
      ReqDownloadNewMap(mapInfo, options)
      return false
    end
  elseif btnstate.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    CSOWorld:ContinueDownloadMap(mapInfo)
    return false
  elseif btnstate.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    CSOWorld:ContinueDownloadMap(mapInfo)
    return false
  elseif btnstate.buttontype == DOWNBTN_ENTERWORLD then
    return true
  end
end

function GuideComponent_PopupDialog:OnExitGuide()
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
end
