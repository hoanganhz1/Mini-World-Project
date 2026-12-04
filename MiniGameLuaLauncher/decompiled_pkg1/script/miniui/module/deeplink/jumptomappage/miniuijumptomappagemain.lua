local MiniUIJumpToMapPageMain = Class("MiniUIJumpToMapPageMain", ClassList.MiniUICommonNodeClass)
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
  DebugGuideLog("MiniUIJumpToMapPageMain", ...)
end

function MiniUIJumpToMapPageMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIJumpToMapPageModel:new()
  self.view = ClassList.MiniUIJumpToMapPageView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
  self:registerEventCallbacks()
end

local function getMapIdByMapTag(map_tag)
  local mapRooms, label, requestid = GetInst("RoomService"):GetRoomMaps(map_tag)
  if mapRooms and 0 < #mapRooms then
    math.randomseed(tostring(os.time()):reverse():sub(1, 7))
    local index = math.random(#mapRooms)
    local mapId = mapRooms[index].map_type
    return mapId
  end
end

local function getMapIdByMapList(map_list)
  local length = map_list and #map_list or 0
  if 0 < length then
    math.randomseed(tostring(os.time()):reverse():sub(1, 7))
    local index = math.random(length)
    local mapId = map_list[index]
    return mapId
  end
end

function MiniUIJumpToMapPageMain:init(param)
  if not self.rootNode then
    return
  end
  local cid = param and param.cid or 0
  standReportEvent(46, "CARRY_PAGE", nil, "view", {standby1 = cid})
  self.model:init(param)
  self.view:init()
  self.mapStatus = MAP_OPERATE_STATUS.UNDOWNLOAD
  self.isOver = false
  self.downloadFailTimes = 1
  self:setMapCover(param)
  
  local function onSucceed(result)
    ShowLoadLoopFrame(false)
    if not self.isOver then
      self:setMapInfo(result, param)
    end
  end
  
  local function onFailed(callbackmapId)
    ShowGameTips(GetS(50281))
    ShowLoadLoopFrame(false)
    if not self.isOver then
      self:setMapInfo(nil, param)
    end
  end
  
  ShowLoadLoopFrame(true, "MiniUIJumpToMapPageMain:init")
  if param.cid then
    self.model:GetMapInfoByMap(param.cid, onSucceed, onFailed)
  else
    standReportEventWithLog(3910, "NEW_PLAYER_MAP", "-", "view")
    self:initAsGuide(param, onSucceed, onFailed)
  end
end

function MiniUIJumpToMapPageMain:setMapCover(params)
  if params.cover_url then
    if params.coverLoaded then
      self.view:ShowMapCover(params.doneImgPath)
    else
      self.view:ShowMapCover("")
    end
  end
end

function MiniUIJumpToMapPageMain:setMapInfo(_mapInfo, _params)
  self.mapInfo = _mapInfo
  self.model:setLoadMapData(_mapInfo)
  self.view:ShowMap(_mapInfo, _params)
end

function MiniUIJumpToMapPageMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.ButtonOk, UIEventType_Click, function(obj, context)
    _DebugGuideLog("\231\130\185\229\135\187\229\138\160\229\133\165")
    self:onButtonOK()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.ButtonClose, UIEventType_Click, function(obj, context)
    _DebugGuideLog("\231\130\185\229\135\187\229\133\179\233\151\173")
    self:onButtonClose()
  end)
end

function MiniUIJumpToMapPageMain:onButtonClose()
  local param = self.model:getIncomingParam()
  if param.cid then
  else
    standReportEventWithLog(3910, "NEW_PLAYER_MAP", "close", "click")
  end
  local cid = param and param.cid or 0
  standReportEvent(46, "CARRY_PAGE", "Close", "click", {standby1 = cid})
  self:CloseSelfUI()
end

function MiniUIJumpToMapPageMain:CloseSelfUI()
  if not self.isOver then
    self.isOver = true
    GetInst("jumpMgr"):skipAnyGuide()
    GetInst("MiniUIManager"):CloseUI("MiniUIJumpToMapPageMain")
  end
end

function MiniUIJumpToMapPageMain:onRemove()
  if not self.isOver then
    self.isOver = true
    GetInst("jumpMgr"):skipAnyGuide()
  end
end

function MiniUIJumpToMapPageMain:onButtonOK()
  local param = self.model:getIncomingParam()
  local cid = param and param.cid or 0
  standReportEvent(46, "CARRY_PAGE", "Join_Button", "click", {standby1 = cid})
  if self.mapInfo then
    if param.cid then
      JumpArchiveMap(self.mapInfo)
      local joinInsertTb = {
        sceneid = "46",
        cardid = "CARRY_PAGE",
        compid = "JoinButton"
      }
      InsertStandReportGameJoinParamArg(joinInsertTb)
      GetInst("ReportGameDataManager"):NewGameJoinParam("46", "JoinButton", "JoinButton")
      self:CloseSelfUI()
    else
      local joinInsertTb = {
        sceneid = "46",
        cardid = "CARRY_PAGE",
        compid = "JoinButton"
      }
      InsertStandReportGameJoinParamArg(joinInsertTb)
      GetInst("ReportGameDataManager"):NewGameJoinParam("46", "JoinButton", "JoinButton")
      standReportEventWithLog(3910, "NEW_PLAYER_MAP", "prefer_label", "click", {
        standby4 = GetCloudServerZone()
      })
      self:actionAsGuide(param)
    end
  else
    ShowGameTips(GetS(3851), 3)
    self:CloseSelfUI()
  end
end

function MiniUIJumpToMapPageMain:initAsGuide(param, onSucceed, onFailed)
  threadpool:work(function()
    local isSingleMode, mapId
    if param.game_type == 1 then
      isSingleMode = true
      mapId = param.mapId or getMapIdByMapList(param.map_list)
      _DebugGuideLog(string.format("\229\136\157\229\167\139\229\140\150\229\141\149\228\186\186\230\168\161\229\188\143 mapId:%s", tostring(mapId)))
    elseif param.game_type == 2 then
      isSingleMode = false
      if param.map_pool == 1 then
        mapId = getMapIdByMapTag(param.map_tag)
        _DebugGuideLog(string.format("\229\136\157\229\167\139\229\140\150\232\129\148\230\156\186\230\168\161\229\188\143 map_pool==1, map_tag:%s, mapId:%s", tostring(param.map_tag), tostring(mapId)))
      end
      if not mapId then
        mapId = getMapIdByMapList(param.map_list)
        _DebugGuideLog(string.format("\229\136\157\229\167\139\229\140\150\232\129\148\230\156\186\230\168\161\229\188\143 map_list size:%d, mapId:%s", param.map_list and #param.map_list or 0, tostring(mapId)))
      end
    end
    if not mapId then
      if isSingleMode then
        _DebugGuideLog("ERROR MiniUIJumpToMapPageMain \229\141\149\230\156\186\230\168\161\229\188\143\231\188\186\229\164\177")
      else
        _DebugGuideLog("ERROR MiniUIJumpToMapPageMain \232\129\148\230\156\186\230\168\161\229\188\143\231\188\186\229\164\177")
      end
      onFailed(nil)
      return
    end
    local mapInfo = isSingleMode and GetInst("MiniUIGuideMgr"):GetCacheMapInfoByOption(mapId)
    local mapInfo
    if isSingleMode then
      mapInfo = GetInst("MiniUIGuideMgr"):GetCacheMapInfoByOption(mapId)
      _DebugGuideLog(string.format("\229\141\149\230\156\186\230\168\161\229\188\143\230\159\165\232\175\162MiniUIGuideMgr\231\188\147\229\173\152\229\156\176\229\155\190\228\191\161\230\129\175 mapInfo:%s", tostring(mapInfo)))
    end
    if not mapInfo then
      _DebugGuideLog(string.format("ReqMapInfo \230\159\165\232\175\162\229\156\176\229\155\190\228\191\161\230\129\175 mapId:%s", tostring(mapId)))
      local maps = threadSyncCall(5, nil, ReqMapInfo, {mapId})
      mapInfo = maps and maps[1]
      _DebugGuideLog(string.format("ReqMapInfo \230\159\165\232\175\162\229\156\176\229\155\190\228\191\161\230\129\175\231\187\147\230\158\156 mapId:%s, mapInfo:%s", tostring(mapId), tostring(mapInfo)))
    end
    if not mapInfo then
      if isSingleMode then
        _DebugGuideLog(string.format("ERROR MiniUIJumpToMapPageMain \229\141\149\230\156\186\230\168\161\229\188\143\231\188\186\229\164\177 mapId:%s", tostring(mapId)))
      else
        _DebugGuideLog(string.format("ERROR MiniUIJumpToMapPageMain \232\129\148\230\156\186\230\168\161\229\188\143\231\188\186\229\164\177 mapId:%s", tostring(mapId)))
      end
      onFailed(nil)
      return
    end
    onSucceed(mapInfo)
  end)
end

function MiniUIJumpToMapPageMain:actionAsGuide(param)
  GetInst("MiniUIGuideMgr"):SetEnterFromMapPopup(true)
  if param.game_type == 1 then
    _DebugGuideLog("[actionAsGuide]\229\141\149\230\156\186\230\168\161\229\188\143")
    self:EnterSingleMap(self.mapInfo)
  elseif param.game_type == 2 then
    _DebugGuideLog("[actionAsGuide]\232\129\148\230\156\186\230\168\161\229\188\143 mapInfo=", self.mapInfo)
    ShowLoadLoopFrame(true)
    EnterMap({
      self.mapInfo
    }, launchGameEnterType.quickEnter, function(ret)
      SetEnterMainMenuBy("lobby")
      if not ret then
        _DebugGuideLog("ERROR actionAsGuide \232\129\148\230\156\186\230\168\161\229\188\143\232\191\155\229\133\165\229\164\177\232\180\165")
      else
        _DebugGuideLog("actionAsGuide \232\129\148\230\156\186\230\168\161\229\188\143\232\191\155\229\133\165\230\136\144\229\138\159 ret=", ret)
        self:CloseSelfUI()
      end
      ShowLoadLoopFrame(false)
    end)
  end
end

function MiniUIJumpToMapPageMain:EnterSingleMap(mapInfo)
  _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190")
  local status = GetMapDownloadBtnState(mapInfo)
  if status.buttontype == DOWNBTN_ENTERWORLD then
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\229\183\178\228\184\139\232\189\189")
    self:doEnterMap(mapInfo)
  elseif not MAP_OPERATE_STATUS:isMapDownloaded(self.mapStatus) and not MAP_OPERATE_STATUS:isMapDownloading(self.mapStatus) then
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\188\128\229\167\139\228\184\139\232\189\189\229\156\176\229\155\190")
    self.mapStatus = MAP_OPERATE_STATUS.DOWNLOADING
    self:downLoadMap(mapInfo)
    ShowLoadLoopFrame2(true, "MiniUIJumpToMapPageMain:EnterSingleMap")
    threadpool:work(function()
      local lastTime = os.time() + 20
      repeat
        threadpool:wait(0.25)
        if not IsShowLoadLoopFrame2() then
          ShowLoadLoopFrame2(true, "MiniUIJumpToMapPageMain:EnterSingleMap")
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
          self:doEnterMap(mapInfo)
        end
      else
        _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\228\184\139\232\189\189\229\164\177\232\180\165")
        self.mapStatus = MAP_OPERATE_STATUS.UNDOWNLOAD
        if not self.isOver then
          ShowGameTips(GetS(3851), 3)
          _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\137\169\228\189\153\233\135\141\232\175\149\230\172\161\230\149\176", tostring(self.downloadFailTimes))
          if not self.downloadFailTimes or self.downloadFailTimes <= 0 then
            self:CloseSelfUI()
          else
            self.downloadFailTimes = self.downloadFailTimes - 1
          end
        end
      end
    end)
  else
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \230\173\163\229\156\168\228\184\139\232\189\189\229\156\176\229\155\190")
  end
end

function MiniUIJumpToMapPageMain:doEnterMap(mapInfo)
  if self.isOver then
    return
  end
  if false == self:CheckMapIsValid(mapInfo) then
    _DebugGuideLog("\232\191\155\229\133\165\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\231\137\136\230\156\172\228\184\141\229\140\185\233\133\141")
    return
  end
  _DebugGuideLog("\232\191\155\229\133\165\229\141\149\230\156\186\229\156\176\229\155\190")
  GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Single_to_SingleGame)
  _DebugGuideLog("\232\183\179\232\189\172\229\183\165\229\157\138\229\141\149\230\156\186\229\136\155\233\128\160\229\156\176\229\155\190")
  local worldId = mapInfo.owid
  
  local function RequestEnterWorld_callback()
    local worldInfo = AccountManager:findWorldDesc(worldId)
    RequestEnterWorld(worldInfo.worldid, false, function(succeed)
      if succeed then
        if worldInfo then
          GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
        end
        if getglobal("RoomFrame") and IsRoomFrameShown() then
          CloseRoomFrame()
        end
        SetEnterMainMenuBy("lobby")
        ShowLoadLoopFrame2(false)
        EnterWorld_ExtraSet("", 1)
        HideLobby()
        ShowLoadingFrame()
        ns_ma.ma_play_map_set_enter({where = "single"})
      end
    end)
  end
  
  RequestEnterWorld_callback()
  SetEnterMainMenuBy("lobby")
  self:CloseSelfUI()
end

function MiniUIJumpToMapPageMain:CheckMapIsValid(mapInfo)
  return CheckMapVersionIsValid(mapInfo)
end

function MiniUIJumpToMapPageMain:downLoadMap(mapInfo)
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
