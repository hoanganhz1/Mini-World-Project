local function _DebugGuideLog(...)
  DebugGuideLog("GuideUtils", ...)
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
local mapStatus = MAP_OPERATE_STATUS.UNDOWNLOAD
local isEnterEditMap = false
local hasTryEnterEditMap = false

function GuideInitJump()
  mapStatus = MAP_OPERATE_STATUS.UNDOWNLOAD
  isEnterEditMap = false
  hasTryEnterEditMap = false
end

function GuideEnterAdvMap(optionCfg)
  if optionCfg.type == 1 then
    _DebugGuideLog("\230\137\147\229\188\128\229\134\146\233\153\169\230\168\161\229\188\143")
  else
    _DebugGuideLog("\230\137\147\229\188\128\229\136\155\233\128\160\230\168\161\229\188\143")
  end
  
  local function callback(isOk, userData)
    if optionCfg.OnFinish then
      optionCfg.OnFinish(isOk)
    end
  end
  
  if IsRoomFrameShown() then
    CloseRoomFrame()
  end
  local tCreateWorldData = {
    onlyCreate = onlyCreate,
    onlyCreateEvt = onlyCreateEvt,
    CurGameMode = 1,
    ShowConfig = false,
    SurvivalMode = {
      DifficultyModeIndex = 1,
      TerrainModeIndex = 4,
      IsUseRandomTerrainSeed = false,
      FlatTerrainIndex = 3,
      AdvancedPhysics = true
    },
    CreateMode = {
      TerrainModeIndex = 5,
      IsUseRandomTerrainSeed = false,
      FlatTerrainIndex = 1,
      AdvancedPhysics = true
    }
  }
  SetCreateWorldData(tCreateWorldData)
  GetInst("MiniUIGuideMgr"):SetEntrance(optionCfg.entrance)
  GetInst("OverseaGuideMgr"):CheckGuideState()
  CreateWorldModeSelectBtnTemplate_OnClick(optionCfg.type, tCreateWorldData)
  CreateWorldFrameStartBtn_OnClick(callback)
end

function GuideEnterSingleMap(mapInfo, optionCfg, isEnterEditMap)
  _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190")
  local status = GetMapDownloadBtnState(mapInfo)
  if status.buttontype == DOWNBTN_ENTERWORLD then
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\229\183\178\228\184\139\232\189\189")
    GuideEnterMap(mapInfo, optionCfg)
  elseif not MAP_OPERATE_STATUS:isMapDownloaded(mapStatus) and not MAP_OPERATE_STATUS:isMapDownloading(mapStatus) then
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\188\128\229\167\139\228\184\139\232\189\189\229\156\176\229\155\190")
    mapStatus = MAP_OPERATE_STATUS.DOWNLOADING
    GuideDownLoadMap(mapInfo)
    ShowLoadLoopFrame2(true, "GuideEnterSingleMap")
    threadpool:work(function()
      local lastTime = os.time() + 20
      repeat
        threadpool:wait(0.25)
        if not IsShowLoadLoopFrame2() then
          ShowLoadLoopFrame2(true, "GuideEnterSingleMap")
        end
        local status = GetMapDownloadBtnState(mapInfo)
        if status.buttontype == DOWNBTN_ENTERWORLD then
          mapStatus = MAP_OPERATE_STATUS.DOWNLOADED
          _DebugGuideLog("\229\156\176\229\155\190\228\184\139\232\189\189\229\174\140\230\136\144")
        elseif status.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
          GuideDownLoadMap(mapInfo)
        else
          _DebugGuideLog("\229\156\176\229\155\190\228\184\139\232\189\189ing ", status.buttontype, status.progress, status.isWaiting)
        end
      until mapStatus == MAP_OPERATE_STATUS.DOWNLOADED or lastTime < os.time()
      ShowLoadLoopFrame2(false)
      if mapStatus == MAP_OPERATE_STATUS.DOWNLOADED then
        _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\228\184\139\232\189\189\229\174\140\230\175\149")
        GuideEnterMap(mapInfo, optionCfg)
      else
        _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\228\184\139\232\189\189\229\164\177\232\180\165")
        mapStatus = MAP_OPERATE_STATUS.UNDOWNLOAD
        ShowGameTips(GetS(3851), 3)
        if optionCfg and optionCfg.OnFinish then
          optionCfg.OnFinish(false)
        end
      end
    end)
  else
    _DebugGuideLog("\230\137\147\229\188\128\229\141\149\230\156\186\229\156\176\229\155\190 \230\173\163\229\156\168\228\184\139\232\189\189\229\156\176\229\155\190")
  end
end

function GuideEnterDeveloperMap(optionCfg)
  local function callback(isOk, userData)
    if optionCfg.OnFinish then
      optionCfg.OnFinish(isOk)
    end
  end
  
  _DebugGuideLog("\230\137\147\229\188\128\229\188\128\229\143\145\232\128\133\230\168\161\229\188\143")
  GetInst("MiniUIGuideMgr"):SetEntrance(optionCfg.entrance)
  if IsRoomFrameShown() then
    CloseRoomFrame()
  end
  MiniLobbyFrameCenterLocalMap_OnClick()
  GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CreateWorldBtnClicked()
  GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):MyMapList_Btn()
  this = getglobal("CreateWorldFrameAdvancedSet")
  CreateWorldTabBtnTemplate_OnClick()
  CreateWorldRuleFrameCreateBtn_OnClick(nil, callback)
end

function CheckGuideMapIsValid(mapInfo)
  return CheckMapVersionIsValid(mapInfo)
end

function GuideEnterMap(mapInfo, optionCfg)
  if false == CheckGuideMapIsValid(mapInfo) then
    _DebugGuideLog("\232\191\155\229\133\165\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\231\137\136\230\156\172\228\184\141\229\140\185\233\133\141")
    return false
  end
  if IsRoomFrameShown() then
    CloseRoomFrame()
  end
  _DebugGuideLog("\232\191\155\229\133\165\229\141\149\230\156\186\229\156\176\229\155\190")
  GetInst("MiniUIGuideMgr"):SetEntrance(optionCfg.entrance)
  if isEnterEditMap then
    _DebugGuideLog("\232\183\179\232\189\172\229\136\155\233\128\160\231\188\150\232\190\145\229\156\176\229\155\190")
    local worldInfo = AccountManager:findWorldDesc(mapInfo.owid)
    local pOwid = worldInfo.worldid
    
    local function callback(wid, wid2, ts, sign)
      if hasTryEnterEditMap then
        return false
      end
      hasTryEnterEditMap = true
      local newwid = wid2
      local _result = AccountManager:requestCreateWorldByTemp(pOwid, newwid, GetInst("TempMapInterface"):CreateTempMapName(pOwid), ts, sign)
      if _result == 0 then
        gb_HideLoadingFrame()
        if AccountManager:requestEnterWorld(newwid or 0) then
          GetInst("MiniUIGuideMgr"):CheckCurGuideFinish()
          GetInst("UIManager"):HideAll()
          UIFrameMgr:hideAllFrame()
          ShowLoadingFrame()
          GetInst("SimpleLocalData"):SetTempNameIndexByOwidAdd(pOwid)
          GetInst("TempMapInterface"):statisticsUseTempResult(newwid)
        else
          hasTryEnterEditMap = false
        end
      else
        hasTryEnterEditMap = false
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
  GuideEnterDownloadedMap(mapInfo, optionCfg)
end

function GuideEnterDownloadedMap(mapInfo, optionCfg)
  local time = os.time()
  local isCreatorMap = mapInfo.worldtype == 4 or mapInfo.worldtype == 1
  if isCreatorMap then
    _DebugGuideLog("\232\183\179\232\189\172\229\183\165\229\157\138\229\141\149\230\156\186\229\136\155\233\128\160\229\156\176\229\155\190")
  else
    _DebugGuideLog("\232\183\179\232\189\172\229\183\165\229\157\138\229\141\149\230\156\186\231\142\169\230\179\149\229\156\176\229\155\190")
  end
  _DebugGuideLog("\232\128\151\230\151\182\230\181\139\232\175\149[MiniLobbyFrameCenterLocalMap_OnClick] cost_time=", os.time() - time)
  time = os.time()
  gb_HideLoadingFrame()
  _DebugGuideLog("\232\128\151\230\151\182\230\181\139\232\175\149[HideLobby] cost_time=", os.time() - time)
  time = os.time()
  RequestEnterWorld(AccountManager:findWorldDesc(mapInfo.owid).worldid, false, function(succeed)
    _DebugGuideLog("\232\128\151\230\151\182\230\181\139\232\175\149[\232\191\155\229\133\165\230\184\184\230\136\143] cost_time=", os.time() - time)
    time = os.time()
    ShowLoadingFrame()
    if optionCfg and optionCfg.OnFinish then
      optionCfg.OnFinish(succeed)
    end
    if succeed then
      EnterWorld_ExtraSet("", 1)
      ns_ma.ma_play_map_set_enter({
        where = isCreatorMap and "single" or "downloadUI"
      })
    end
  end)
end

function GuideQuickCreateMultiRoom(mapInfo, optionCfg)
  _DebugGuideLog("\230\137\147\229\188\128\229\191\171\233\128\159\232\129\148\230\156\186")
  if not ns_version or not ns_version.cloud_url then
    _DebugGuideLog("\232\176\131\232\181\183\228\186\145\230\156\141\229\164\177\232\180\165\239\188\140\230\151\160\230\179\149\232\142\183\229\143\150cloud_url\229\156\176\229\157\128")
    if optionCfg and optionCfg.OnFinish then
      optionCfg.OnFinish(true, true)
    end
    return
  end
  if not mapInfo then
    _DebugGuideLog("\230\137\147\229\188\128\229\191\171\233\128\159\232\129\148\230\156\186 mapInfo==nil")
    return
  end
  if false == CheckGuideMapIsValid(mapInfo) then
    _DebugGuideLog("\230\137\147\229\188\128\229\191\171\233\128\159\232\129\148\230\156\186 \231\137\136\230\156\172\228\184\141\229\140\185\233\133\141")
    return
  end
  SetIsStartOnlineEnter(true)
  SetEnterFromArchiveInfoFrame(true)
  if optionCfg and optionCfg.entrance then
    GetInst("MiniUIGuideMgr"):SetEntrance(optionCfg.entrance)
  end
  local standby1 = ""
  standby1 = tostring(isMapOwner(worldInfo))
  standby1 = standby1 .. "2"
  standby1 = standby1 .. getMapWorldType(worldInfo)
  InsertStandReportGameOpenParamArg({
    standby1 = standby1,
    sceneid = "48",
    cardid = "MINI_MAP_DETAIL_1",
    compid = "Multiplayer"
  })
  GetInst("ReportGameDataManager"):NewGameLoadParam("48", "MINI_MAP_DETAIL_1", "Multiplayer")
  _DebugGuideLog("\230\137\147\229\188\128\229\191\171\233\128\159\232\129\148\230\156\186 \228\186\145\230\156\141")
  SetMiniWorksOneKeyEnterRoomState(3)
  AccountManager:loginRoomServer()
  SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
  local enter_cost_time = os.time()
  _DebugGuideLog("\232\175\183\230\177\130\228\186\145\230\156\141\230\136\191\233\151\180\228\191\161\230\129\175")
  CloudRoomEntranceCtrl.ReqCloudServerGetRoom(AccountManager:getUin(), mapInfo.owid, mapInfo, function(flag, result)
    _DebugGuideLog("\228\186\145\230\156\141\232\191\148\229\155\158 flag=", flag, ", cost_time=", os.time() - enter_cost_time)
    _DebugGuideLog("\228\186\145\230\156\141\232\191\148\229\155\158 result=", result)
    if optionCfg and optionCfg.OnFinish then
      optionCfg.OnFinish(flag and flag == 1 and true or false)
    end
  end, function()
    _DebugGuideLog("\232\176\131\232\181\183\228\186\145\230\156\141\229\164\177\232\180\165\239\188\140\232\181\176\230\153\174\233\128\154\230\136\191\233\151\180, cost_time=", os.time() - enter_cost_time)
    if optionCfg and optionCfg.OnFinish then
      optionCfg.OnFinish(true)
    end
  end)
end

function GuideQuickJoinMultiRoom(optionCfg)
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
    GetInst("MiniUIGuideMgr"):SetEntrance(optionCfg.entrance)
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
  elseif optionCfg and optionCfg.mapId then
    _DebugGuideLog("\230\137\147\229\188\128\232\129\148\230\156\186\229\164\167\229\142\133\229\134\133\232\129\148\230\156\186 \228\189\191\231\148\168\228\191\157\229\186\149mapId: ", optionCfg.mapId)
    ReqMapInfo({
      optionCfg.mapId
    }, EnterMap)
  else
    _DebugGuideLog("\230\137\147\229\188\128\232\129\148\230\156\186\229\164\167\229\142\133\229\134\133\232\129\148\230\156\186 \229\156\176\229\155\190\229\136\151\232\161\168\228\184\186\231\169\186")
    ShowGameTips(GetS(152))
  end
end

function GuideDownLoadMap(mapInfo)
  if not mapInfo then
    return false
  end
  if not CheckGuideMapIsValid(mapInfo) then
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

function GuideDownloadAndEnterMap(mapId, callback, optionCfg, isEditorMap)
  _DebugGuideLog("[GuideDownloadAndEnterMap]\231\130\185\229\135\187\232\191\155\229\133\165\229\156\176\229\155\190 mapId=", mapId)
  GetInst("MiniUIGuideMgr"):SetEntrance(optionCfg.entrance)
  local mapInfo
  if optionCfg.isFromMiniwork then
    mapInfo = GetInst("MiniUIGuideMgr"):GetRandomMiniworkMapInfo()
  elseif mapId == 0 then
    if callback then
      callback(optionCfg)
    end
    return
  else
    mapInfo = GetInst("MiniUIGuideMgr"):GetCacheMapInfoByOption(mapId)
    if mapInfo then
      if callback then
        callback(mapInfo, optionCfg, isEditorMap)
      end
      return
    end
  end
  threadpool:work(function()
    threadpool:wait(0)
    if not mapInfo then
      local code = GetInst("MiniUIGuideMgr"):ReqConfigMapInfo(mapId, true)
      if not code or code ~= 0 then
        _DebugGuideLog("[GuideDownloadAndEnterMap]\230\151\160\230\179\149\232\142\183\229\143\150\229\156\176\229\155\190 mapId=", mapId, ",code=", code)
        return
      end
      mapInfo = GetInst("MiniUIGuideMgr"):GetCacheMapInfoByOption(mapId)
    end
    if not mapInfo then
      return
    end
    if tostring(optionCfg.jump) == "2" then
      OpenRoomFrame(nil, true)
    end
    if callback then
      callback(mapInfo, optionCfg, isEditorMap)
    end
  end)
end

function getNodeRect(nodeInfo)
  if nodeInfo.isFGUI then
    local absPos = Helper:convertBoundingBoxToScreen(nodeInfo.node:displayObject())
    return {
      getWidth = function()
        return absPos.width
      end,
      getHeight = function()
        return absPos.height
      end,
      getLeft = function()
        return absPos.x
      end,
      getTop = function()
        return absPos.y
      end,
      getRealLeft = function()
        return absPos.x
      end,
      getRealTop = function()
        return absPos.y
      end
    }
  end
  local rect = nodeInfo.node:getAbsRect()
  return {
    getWidth = function()
      return rect:getWidth()
    end,
    getHeight = function()
      return rect:getHeight()
    end,
    getLeft = function()
      return rect.m_nLeft
    end,
    getTop = function()
      return rect.m_nTop
    end,
    getRealLeft = function()
      return nodeInfo.node:GetRealLeft()
    end,
    getRealTop = function()
      return nodeInfo.node:GetRealTop()
    end
  }
end
