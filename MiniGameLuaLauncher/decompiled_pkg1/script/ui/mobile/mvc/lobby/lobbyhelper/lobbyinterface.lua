local lobbyInterface = Class("lobbyInterface")
local instance
MapStatusEnum = {
  UNUPLOAD = 1,
  UPLOADED = 2,
  SAVED = 3,
  DOWNLOAD = 4,
  COLLECT = 5,
  APPEAL = 6,
  BAN = 7,
  REVIEW = 8,
  RE_EXAMINE = 9,
  CANMODIFY = 10,
  CLEANED = 11,
  CLOUD_ARCHIVE_ACTIVE = 12,
  CLOUD_ARCHIVE_UNACTIVE = 13
}

function lobbyInterface:GetInst()
  if instance == nil then
    instance = ClassList.lobbyInterface.instance()
  end
  return instance
end

function lobbyInterface:Init()
end

IsShowRegulationsTips = true
NEW_LOBBY_ARCHIVE_MAX = 325
local mapLabelText = {
  GetS(418),
  GetS(418),
  GetS(419),
  GetS(420),
  GetS(421),
  GetS(422),
  GetS(423),
  GetS(3027)
}
NewLobbyFrame_FirstShow = true
g_fromDetailInfoPanelHeadIcon = false
g_lobbyOpenHomeChest = false
g_lobbyShowParam = {}

function newlobby_LobbyFrameCreateNewWorldBtn_OnClick(noNeedHideLobby)
  HideMiniLobby()
  if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) then
      ShowGameTips(GetS(32021), 3)
      return
    else
      if CanShowNotEnoughArchiveWithOperate(function()
        newlobby_LobbyFrameCreateNewWorldBtn_OnClick(noNeedHideLobby)
      end) then
        return
      end
      local text = GetS(10)
      MessageBox(4, text)
      getglobal("MessageBoxFrame"):SetClientString("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144")
      return
    end
  end
  ResetCreateWorldMods()
  OpenNewMiniUICreateWorld()
  if not noNeedHideLobby then
    HideLobby()
    if SetNeedSkipOnCloseCreateWorld then
      SetNeedSkipOnCloseCreateWorld(true)
    end
  end
  if not AccountManager:getNoviceGuideState("createmap") then
    Log("createmap: Set True !!!")
    AccountManager:setNoviceGuideState("createmap", true)
  end
end

function newlobby_checkRealNameAuth()
  if gIsSingleGame then
    return
  end
  print("checkRealNameAuth(): ns_data.hasCheckRealNameAuth = ", ns_data.hasCheckRealNameAuth)
  if not ns_data.hasCheckRealNameAuth then
    ns_data.hasCheckRealNameAuth = 1
    if AccountManager.get_antiaddiction_def then
      local def = AccountManager:get_antiaddiction_def()
      print("checkRealNameAuth(): def = ", def)
      if def and type(def) == "table" then
        print("checkRealNameAuth(): def.ForceAuth = ", def.ForceAuth)
        print("checkRealNameAuth(): def.AntiAddiction = ", def.AntiAddiction)
        print("checkRealNameAuth(): def.Auth = ", def.Auth)
        if def.AntiAddiction then
          FcmSwitch = def.AntiAddiction == 1
        else
          FcmSwitch = true
        end
        if def.Auth then
          RealNameAuthSwitch = def.Auth > 0
        else
          RealNameAuthSwitch = true
        end
        if def.ForceAuth then
          ForceRealNameAuthSwitch = def.ForceAuth == 2
        else
          ForceRealNameAuthSwitch = true
        end
        UpdateRealNameAuthFrameState("LobbyFrame_OnShow")
      end
    end
  end
end

function newlobby_DownMyWorld2Net(worldDesc)
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowGameTips(GetS(19), 3)
    return
  end
  if worldDesc == nil then
    local worldId = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
    worldDesc = AccountManager:findWorldDesc(worldId)
  end
  if worldDesc == nil then
    return
  end
  if math.floor(GetClientInfo():clientVersion() / 256) < math.floor(GetClientInfo():clientVersionFromStr(worldDesc.ownerCltVer) / 256) then
    local clientVer = GetClientInfo():clientVersion()
    local clientVerStr = GetClientInfo():clientVersionToStr(clientVer)
    print("\229\189\147\229\137\141\229\174\162\230\136\183\231\171\175\231\137\136\230\156\172\229\176\143\228\186\142\229\190\133\228\184\139\232\189\189\229\156\176\229\155\190\231\137\136\230\156\1722 clientVerStr=", clientVerStr, ",mapVerStr=", worldDesc.ownerCltVer)
    ShowGameTips(GetS(426), 3)
    return
  end
  IsNeedReset = false
  StatisticsTools:gameEvent("LoadWorld")
  AccountManager:requestDownWorld(worldDesc.worldid, 4)
end

function newlobby_SaveMapHistory(owid)
  if not owid then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  
  local function rspCallBack(ret, msg)
    print("=====ret=====", ret)
    print("=====msg=====", msg)
  end
  
  local url = mapservice.getserver() .. "/miniw/profile/?act=save_map_history"
  url = url .. "&mapid=" .. owid
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, rspCallBack, nil, nil, true)
  multiGameFeatureServer:ReportEnterMap(owid)
end

local is_from_newlobby_openminiworks = false

function newlobby_SetFromNewLobbyOpenMiniWorks(flag)
  is_from_newlobby_openminiworks = flag
end

function newlobby_GetFromNewLobbyOpenMiniWorks()
  return is_from_newlobby_openminiworks
end

function lobbyMapArchiveListArchiveFrameArchiveBox_tableCellAtIndex(tableView, index)
  print("====lobbyMapArchiveListArchiveFrameArchiveBox_tableCellAtIndex===", index)
  return GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):UpdateArchiveCell(tableView, index)
end

function lobbyMapArchiveListArchiveFrameArchiveBox_numberOfCellsInTableView(tableView)
  print("====lobbyMapArchiveListArchiveFrameArchiveBox_numberOfCellsInTableView===")
  return GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetCurSelectedArchiveMapListCount()
end

function lobbyMapArchiveListArchiveFrameArchiveBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):GetArchiveCellSize(index)
end

function lobbyMapArchiveListArchiveFrameArchiveBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function lobbyDisEnableArchiveListScroll()
  getglobal("lobbyMapArchiveListArchiveFrameArchiveBox"):setDealMsg(false)
end

function lobbyEnableArchiveListScroll()
  getglobal("lobbyMapArchiveListArchiveFrameArchiveBox"):setDealMsg(true)
end

function lobbyIsToModifyMap(worldDesc)
  if not worldDesc then
    return false
  end
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local worldopen = worldDesc.open
  local opensvr = worldDesc.OpenSvr
  local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
  local env_ = get_game_env()
  if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 2 then
    return true
  end
  return false
end

function lobbyGetLabelString(label)
  if not label then
    return ""
  end
  return mapLabelText[label] or ""
end

function lobbyInterface:GetMb(num)
  if num == nil then
    return
  end
  local orignal = num
  local kb = false
  num = num / 1048576
  local ret = tonumber(string.format("%0.2f", num))
  if ret <= 0 then
    kb = true
    ret = self:GetKb(orignal)
  end
  return ret, kb
end

function lobbyInterface:GetMbString(num)
  local num, kb = self:GetMb(num)
  if num == nil then
    return GetS(4896) .. "M"
  else
    local str = kb and "kb" or "M"
    return num .. str
  end
end

function lobbyInterface:GetTimeString(time)
  local mapTime = time
  local curTime = getServerTime()
  local diff = curTime - mapTime
  local t = 86400
  local t2 = 172800
  if diff < 0 then
    return 0
  end
  if diff < t then
    return TimerApi.getLocalTime("%H:%M", time)
  elseif diff < t2 then
    return GetS(513)
  else
    local day = diff / t
    day = string.format("%0.0f", day)
    return "" .. day .. GetS(514)
  end
end

function lobbyInterface:GetTimeString2(time)
  local mapTime = time
  local curTime = getServerTime()
  local diff = curTime - mapTime
  local t1 = 60
  local t2 = 3600
  local t3 = 86400
  if diff < 0 then
    return 0
  end
  if diff < t1 then
    return GetS(41177)
  elseif diff < t2 then
    local minute = diff / t1
    minute = string.format("%0.0f", minute)
    return "" .. minute .. GetS(20587)
  elseif diff < t3 then
    local hour = diff / t2
    hour = string.format("%0.0f", hour)
    return "" .. hour .. GetS(20588)
  else
    return TimerApi.getLocalTime("%Y-%m-%d", time)
  end
end

function lobbyInterface:GetPeopleString(num)
  if 10000 < num then
    local t = num / 10000
    t = string.format("%0.2f", t)
    return t .. GetS(3841)
  else
    return "" .. num
  end
end

function lobbyInterface:GetLoginString(logintime)
  if logintime == 0 then
    return GetS(512)
  else
    local curTime = os.time()
    local times = math.floor(logintime / 86400) * 86400
    if 86400 <= curTime - times then
      if GetApartDay(curTime, times) == 1 then
        return GetS(513) .. GetS(516)
      else
        return GetApartDay(curTime, times) .. GetS(514) .. GetS(516)
      end
    else
      return os.date("%H", logintime) .. ":" .. os.date("%M", logintime) .. GetS(516)
    end
  end
  return ""
end

function lobbyInterface:MapStatusBtnOnClick(node, owid, isOnline, param, reportParam, fromowid)
  if not owid then
    return
  end
  if fromowid == 0 or fromowid == nil then
    fromowid = owid
  end
  if self:CheckAllCloudCreateWorld(fromowid, isOnline) then
    threadpool:work(function()
      CreateRoomForAllCloud(fromowid, param, true)
    end)
    return
  end
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo and worldInfo.openpushtype < 3 then
    self:haveDownloadedMapClick(node, owid, worldInfo, isOnline, param, reportParam)
    return
  end
  local map = mapservice.mapInfoCache[fromowid] or mapservice.selfMapInfoList[fromowid]
  if not map then
    MiniLog("lwtaoP lobbyInterface:MapStatusBtnOnClick fromowid = ", fromowid, owid)
    return
  end
  local stageCon = node:getController("stageCon")
  if not stageCon then
    return
  end
  map.display_rank = map.display_rank or 0
  local state = GetMapDownloadBtnState(map)
  if not state then
    return
  end
  local status = state.isWaiting and 5 or state.buttontype
  if status == DOWNBTN_DOWNLOAD and stageCon:getSelectedIndex() == 4 then
    ShowGameTips(GetS(26094), 3)
    self:RefreshDownloadButton(node, owid, isOnline, reportParam, false)
    return
  end
  local verify = BreakLawMapControl:VerifyMapID(map.owid)
  if verify == 1 then
    ShowGameTips(GetS(10559), 3)
    return
  elseif verify == 2 then
    ShowGameTips(GetS(3632), 3)
    return
  end
  local isStartDownload = true
  if status == DOWNBTN_DOWNLOAD or status == DOWNBTN_CONTINUE_DOWNLOAD then
    isStartDownload = DownloadMap(map, options)
    if reportParam.sid then
      standReportEvent(reportParam.sid, reportParam.cid, "Download", "click", {cid = owid})
    end
  elseif status == DOWNBTN_ENTERWORLD then
    local worldInfo = AccountManager:findWorldDesc(owid)
    self:haveDownloadedMapClick(node, owid, worldInfo, isOnline, param, reportParam)
  elseif status == DOWNBTN_PAUSE_DOWNLOAD or status == 5 then
    StopDownloadMap(map)
    if reportParam.sid then
      standReportEvent(reportParam.sid, reportParam.cid, "PauseButton", "click", {cid = owid})
    end
  end
  if isStartDownload then
    standReportEvent(reportParam.sid, reportParam.cid, "Download", "map_download", {cid = owid})
  end
  return isStartDownload
end

function lobbyInterface:haveDownloadedMapClick(node, owid, worldInfo, isOnline, param, reportParam)
  local standby1 = ""
  local isOwn = ""
  isOwn = tostring(isMapOwner(worldInfo))
  standby1 = standby1 .. tostring(getMapWorldType(worldInfo))
  if isOnline then
    if node then
      local runType = node:getController("runType")
      if runType then
        local type = runType:getSelectedIndex()
        if type == 1 then
          standby1 = isOwn .. "2" .. standby1
          if reportParam.sid then
            InsertStandReportGameOpenParamArg({
              standby1 = standby1,
              sceneid = reportParam.sid,
              cardid = reportParam.cid,
              compid = "GameStart"
            })
            GetInst("ReportGameDataManager"):NewGameLoadParam(reportParam.sid, reportParam.cid, "GameStart")
            GetInst("ReportGameDataManager"):SetGameMapOwn(tonumber(isOwn))
            GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().onlineMode)
            GetInst("ReportGameDataManager"):SetGameMapMode(worldInfo.worldtype)
            standReportEvent(reportParam.sid, reportParam.cid, "GameStart", "click", {cid = owid, standby1 = standby1})
          end
          CreateRoomFrameSetStartGameBtn_OnClick(owid, param, true)
        elseif type == 2 then
          standby1 = isOwn .. "3" .. standby1
          if reportParam.sid then
            InsertStandReportGameOpenParamArg({
              standby1 = standby1,
              sceneid = reportParam.sid,
              cardid = reportParam.cid,
              compid = "FriendPlay"
            })
            GetInst("ReportGameDataManager"):NewGameLoadParam(reportParam.sid, reportParam.cid, "FriendPlay")
            GetInst("ReportGameDataManager"):SetGameMapOwn(tonumber(isOwn))
            GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().friendOnlineMode)
            GetInst("ReportGameDataManager"):SetGameMapMode(worldInfo.worldtype)
            standReportEvent(reportParam.sid, reportParam.cid, "FriendPlay", "click", {cid = owid, standby1 = standby1})
          end
          if AccountManager:loginRoomServer(false) then
            ShowLoadLoopFrame(true, "file:LobbyInterface -- func:MapStatusBtnOnClick")
            IsLanRoom = false
            IsCreatingColloborationModeRoom = true
            OpenRoom(owid, param)
          end
        end
      end
    end
  else
    standby1 = isOwn .. "1" .. standby1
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
  return
end

function lobbyInterface:RefreshDownloadButton(node, worldid, isOnline, reportParam, showStart)
  if not node or not worldid then
    return
  end
  reportParam = reportParam or {}
  local needReport = true
  local stageCon = node:getController("stageCon")
  if not stageCon then
    return
  end
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if not worldInfo then
    if showStart == nil or showStart == true then
      stageCon:setSelectedIndex(4)
      local runType = node:getController("runType")
      runType:setSelectedIndex(1)
    else
      stageCon:setSelectedIndex(0)
      local mapInfo = mapservice.mapInfoCache[worldid]
      mapInfo = mapInfo or mapservice.selfMapInfoList[worldid]
      local sizeText = node:getChild("size")
      if not mapInfo then
        sizeText:setText("0M")
      else
        sizeText:setText(self:GetMbString(mapInfo.size))
      end
    end
    return
  end
  local reportOnline = "1"
  if G_CheckABTestSwitchOfAllCloud() and isOnline and GetInst("lobbyDataManager"):CanStartOnlineGame(worldInfo) then
    stageCon:setSelectedIndex(4)
    local runType = node:getController("runType")
    runType:setSelectedIndex(1)
    reportParam.compId = "GameStart"
    reportOnline = "2"
  elseif worldInfo.openpushtype == 4 then
    stageCon:setSelectedIndex(2)
    local p1 = node:getChildByPath("downloadProgress")
    if p1 then
      p1:setValue(worldInfo.openpushprocess)
    end
    needReport = false
  elseif worldInfo.openpushtype == 5 then
    stageCon:setSelectedIndex(1)
    reportParam.compId = "Download"
  elseif worldInfo.openpushtype == 6 then
    stageCon:setSelectedIndex(3)
    local p1 = node:getChildByPath("downloadProgress")
    if p1 then
      p1:setValue(worldInfo.openpushprocess)
    end
    reportParam.compId = "Download"
  elseif worldInfo.openpushtype == 3 then
    stageCon:setSelectedIndex(0)
    local mapInfo = mapservice.mapInfoCache[worldid]
    mapInfo = mapInfo or mapservice.selfMapInfoList[worldid]
    local sizeText = node:getChild("size")
    if sizeText then
      if mapInfo then
        sizeText:setText(self:GetMbString(mapInfo.size))
      else
        sizeText:setText("0M")
      end
    end
    reportParam.compId = "Download"
  else
    stageCon:setSelectedIndex(4)
    local runType = node:getController("runType")
    if isOnline then
      if GetInst("lobbyDataManager"):CanStartOnlineGame(worldInfo) then
        runType:setSelectedIndex(1)
        reportParam.compId = "GameStart"
        reportOnline = "2"
      else
        runType:setSelectedIndex(2)
        reportParam.compId = "FriendPlay"
        reportOnline = "3"
      end
    else
      runType:setSelectedIndex(0)
      reportParam.compId = "SinglePlayer"
    end
  end
  if reportParam.sid ~= nil and needReport then
    local standby1 = ""
    if worldInfo.realowneruin == AccountManager:getUin() then
      standby1 = "1"
    else
      standby1 = "2"
    end
    standby1 = standby1 .. reportOnline
    local gameLabel = GetLabel2Owtype(worldInfo.worldtype)
    if gameLabel == 2 then
      standby1 = standby1 .. "1"
    elseif gameLabel == 3 then
      standby1 = standby1 .. "2"
    else
      standby1 = standby1 .. "3"
    end
    standReportEvent(reportParam.sid, reportParam.cid, reportParam.compId, "view", {cid = worldid, standby1 = standby1})
  end
  local titleStr = {
    [0] = "",
    [1] = GetS(25203),
    [2] = GetS(4769),
    [3] = GetS(434)
  }
  local runTitleStr = {
    [0] = GetS(3068),
    [1] = GetS(3068),
    [2] = GetS(3068)
  }
  local runTitleTxt = node:getChild("runTitle")
  local titleTxt = node:getChild("title")
  local runType = node:getController("runType")
  if tonumber(stageCon:getSelectedIndex()) == 4 then
    runTitleTxt:setText(runTitleStr[tonumber(runType:getSelectedIndex())])
  else
    titleTxt:setText(titleStr[tonumber(stageCon:getSelectedIndex())])
  end
  return
end

function lobbyInterface:CheckAllCloudCreateWorld(owid, isOnline)
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo then
    if G_CheckABTestSwitchOfAllCloud() and isOnline and GetInst("lobbyDataManager"):CanStartOnlineGame(worldInfo) then
      return true
    end
  elseif G_CheckABTestSwitchOfAllCloud() then
    return true
  end
  return false
end

function lobbyInterface:OnekyCloudCheckMapCreateSupport(fromowid)
  return false
end

function lobbyInterface:GetEnterSecRoomMode(fromowid)
  local EnterSecRoomMode = 0
  return EnterSecRoomMode
end

function GetLobbyInterface_lobbyInterface()
  return lobbyInterface
end

function lobbyInterface:CreateP2PSingleRoom(owid, param, reportParam)
  local worldInfo = AccountManager:findWorldDesc(owid)
  if not worldInfo or not (worldInfo.openpushtype < 3) then
    return -1
  end
  local fromowid = worldInfo.fromowid
  if fromowid == 0 then
    fromowid = worldInfo.worldid
  end
  param = param or {}
  reportParam = reportParam or {}
  param.authority = param.authority or 6
  param.style = param.style or 0
  param.password = param.password or ""
  param.name = param.name or worldInfo.worldname
  param.backUp = param.backUp or false
  param.canTrace = param.cantrace or GetIWorldConfig():getGameData("cantrace")
  param.maxPeople = param.maxPeople or 6
  param.publicType = param.publicType or 1
  local standby1 = ""
  local isOwn = ""
  if worldInfo.realowneruin == AccountManager:getUin() then
    isOwn = "1"
  else
    isOwn = "2"
  end
  standby1 = standby1 .. tostring(worldInfo.worldtype)
  local gameMapMode = worldInfo.worldtype
  param.canTrace = RoomInteractiveData:SetUndisturbTraceValue(param.canTrace, false)
  param.canTrace = RoomInteractiveData:SetSingleStartP2P(param.canTrace, true)
  local baseOID = "SinglePlay"
  local compID = reportParam.oid or baseOID
  if GetInst("lobbyDataManager"):CanStartOnlineGame(worldInfo) then
    param.connect_mode = param.connect_mode or 0
    standby1 = isOwn .. "4" .. standby1
    if reportParam and reportParam.sid then
      standReportGameOpenParam = {
        standby1 = standby1,
        sceneid = reportParam.sid,
        cardid = reportParam.cid,
        compid = reportParam.oid or baseOID,
        trace_id = reportParam.trace_id,
        alg_inter = reportParam.alg_inter,
        button_state = reportParam.button_state
      }
      GetInst("ReportGameDataManager"):NewGameLoadParam(reportParam.sid, reportParam.cid, compID, reportParam.trace_id, reportParam.alg_inter, reportParam.button_state)
      GetInst("ReportGameDataManager"):SetGameMapOwn(tonumber(isOwn))
      GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singlePlayMode)
      GetInst("ReportGameDataManager"):SetGameMapMode(gameMapMode)
      if reportParam.rpt_click then
        standReportEvent(reportParam.sid, reportParam.cid, reportParam.oid, "click", {
          cid = owid,
          standby1 = standby1,
          button_state = reportParam.button_state
        })
      end
    end
    AccountManager:checkRoomServerLogin("PHost_Create_Room")
    CreateRoomFrameSetStartGameBtn_OnClick(owid, param, true)
  else
    param.connect_mode = param.connect_mode or 1
    standby1 = isOwn .. "4" .. standby1
    if reportParam and reportParam.sid then
      standReportGameOpenParam = {
        standby1 = standby1,
        sceneid = reportParam.sid,
        cardid = reportParam.cid,
        compid = reportParam.oid or baseOID,
        trace_id = reportParam.trace_id,
        alg_inter = reportParam.alg_inter,
        button_state = reportParam.button_state
      }
      GetInst("ReportGameDataManager"):NewGameLoadParam(reportParam.sid, reportParam.cid, compID, reportParam.trace_id, nil, reportParam.button_state)
      GetInst("ReportGameDataManager"):SetGameMapOwn(tonumber(isOwn))
      GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singlePlayMode)
      GetInst("ReportGameDataManager"):SetGameMapMode(gameMapMode)
      if reportParam.rpt_click then
        standReportEvent(reportParam.sid, reportParam.cid, reportParam.oid, "click", {
          cid = owid,
          standby1 = standby1,
          button_state = reportParam.button_state
        })
      end
    end
    if AccountManager:loginRoomServer(false) then
      ShowLoadLoopFrame(true, "file:LobbyInterface -- func:MapStatusBtnOnClick")
      IsLanRoom = false
      IsCreatingColloborationModeRoom = true
      OpenRoom(owid, param)
    end
  end
  return 0
end

function gIsDailyPageLuckySquareNodeValid()
  if gIsDailyPageLuckySquareNodeValid_New then
    return gIsDailyPageLuckySquareNodeValid_New()
  else
    return false
  end
end
