function LogGameEvent(...)
  print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>", ...)
end

local _reportGameTable = {}
_reportDef = {
  EClassify = {
    ZongHe = 1,
    ShengCun = 2,
    ChuangZao = 3,
    DuiZhan = 4,
    DianLu = 5,
    JieMi = 6,
    PaoKu = 7,
    QiTa = 8,
    LuXiang = 9,
    MoNi = 10,
    JingSu = 11,
    TiYu = 12,
    YinDao = 99
  },
  EWorldType = {
    MaoXian = 1,
    ChuangZao = 2,
    KaiFaZhe = 3,
    JiaYuan = 4,
    WanFa = 5,
    QiTa = 6,
    YinDao = 9
  },
  EReportEventCode = {
    GameActive = "game_active",
    GameStart = "game_start",
    GameQuit = "game_quit"
  },
  ERoomType = {
    Single = "single",
    MultiClient = "multi_client",
    MultiHost = "multi_host",
    MultiCloud = "multi_cloud"
  },
  EReportFlag = {
    NotReported = 0,
    Reported = 1,
    NotExist = 2
  }
}
local EClassify = _reportDef.EClassify
local classifyDict = {
  [tostring(EClassify.ZongHe)] = "\231\187\188\229\144\136",
  [tostring(EClassify.ShengCun)] = "\231\148\159\229\173\152/\229\134\146\233\153\169",
  [tostring(EClassify.ChuangZao)] = "\229\136\155\233\128\160",
  [tostring(EClassify.DuiZhan)] = "\229\175\185\230\136\152",
  [tostring(EClassify.DianLu)] = "\231\148\181\232\183\175",
  [tostring(EClassify.JieMi)] = "\232\167\163\229\175\134",
  [tostring(EClassify.PaoKu)] = "\233\133\183\232\183\145",
  [tostring(EClassify.QiTa)] = "\229\133\182\228\187\150",
  [tostring(EClassify.LuXiang)] = "\229\189\149\229\131\143",
  [tostring(EClassify.MoNi)] = "\230\168\161\230\139\159",
  [tostring(EClassify.JingSu)] = "\231\171\158\233\128\159",
  [tostring(EClassify.TiYu)] = "\228\189\147\232\130\178",
  [tostring(EClassify.YinDao)] = "\229\188\149\229\175\188"
}
_reportDef.classifyDict = classifyDict
local EWorldType = _reportDef.EWorldType
local worldTypeDict = {
  [tostring(EWorldType.MaoXian)] = "\229\134\146\233\153\169",
  [tostring(EWorldType.ChuangZao)] = "\229\136\155\233\128\160",
  [tostring(EWorldType.KaiFaZhe)] = "\229\188\128\229\143\145\232\128\133",
  [tostring(EWorldType.JiaYuan)] = "\229\174\182\229\155\173",
  [tostring(EWorldType.WanFa)] = "\231\142\169\230\179\149",
  [tostring(EWorldType.QiTa)] = "\230\156\170\229\174\154\228\185\137",
  [tostring(EWorldType.YinDao)] = "\229\188\149\229\175\188"
}
_reportDef.worldTypeDict = worldTypeDict
local serverTypeDict = {
  ["0"] = "\229\141\149\230\156\186",
  ["1"] = "\228\186\145\230\156\141",
  ["2"] = "\230\137\139\230\156\186\230\156\141",
  ["3"] = "PC\230\156\141",
  ["4"] = "PC\229\164\167\230\136\191\233\151\180\230\156\141"
}
_reportDef.serverTypeDict = serverTypeDict
local publicDict = {
  ["0"] = "\230\156\170\228\184\138\228\188\160",
  ["1"] = "\229\133\172\229\188\128",
  ["2"] = "\231\167\129\230\156\137"
}
_reportDef.publicDict = publicDict
local _reportData = {
  roomType = "",
  originWorldId = 0,
  curWorldId = 0,
  HeartBeatKey = nil,
  AverageFpsTimer = nil,
  totalFps = 0,
  totalCollect = 0,
  gameSessionId = "",
  gameActiveTime = 0,
  gameStartTime = 0,
  cacheRoomInfo = nil,
  reportStatusDict = {},
  reportParamList = {},
  isEntranceLocked = false
}

function gGetReportWorldId()
  if _reportData.curWorldId > 0 then
    return _reportData.curWorldId
  else
    return CurWorld and CurWorld:getOWID() or 0
  end
end

function setReportParamsCache(scene_id, card_id, comp_id, src, extendData)
  LogGameEvent("[setReportParamsCache]")
  if isEntranceLocked() then
    LogGameEvent("can not cache now")
    return
  end
  local _reportParam = {}
  if nil == _reportParam then
    _reportParam = {}
  end
  _reportParam.scene_id = scene_id
  _reportParam.card_id = card_id
  _reportParam.comp_id = comp_id
  _reportParam.src = src
  _reportParam.extendData = extendData or {}
  InsertReportParams(_reportParam)
  LogGameEvent("gameActiveParams=", _reportParam)
  LogGameEvent("[setReportParamsCache]done")
end

function setSingleRoomRule(roomRule)
  _reportData.singleRoomRule = roomRule
end

function setHostRoomRule(roomRule)
  _reportData.hostRoomRule = roomRule
end

function gCacheRoomInfo(roomInfo)
  _reportData.roomInfo = roomInfo
end

function generateHostRoomInfo(worldId)
  local createRoomRule = _reportData.hostRoomRule
  local maxPeople = createRoomRule and createRoomRule.maxPeople or 6
  local worldDesc = AccountManager:findWorldDesc(worldId)
  local _cacheRoomInfo = {}
  _cacheRoomInfo.roomType = "multi_host"
  _cacheRoomInfo.curWorldId = worldDesc.worldid
  _cacheRoomInfo.curOwnerUin = worldDesc.owneruin
  _cacheRoomInfo.originWorldId = worldDesc.fromowid
  _cacheRoomInfo.originOwnerUin = worldDesc.realowneruin
  _cacheRoomInfo.gameLabel = worldDesc.gameLabel
  _cacheRoomInfo.open = worldDesc.open
  _cacheRoomInfo.worldType = worldDesc.worldtype
  _cacheRoomInfo.roomId = worldDesc.owneruin
  _cacheRoomInfo.playerNum = worldDesc.curplayers
  _cacheRoomInfo.maxPlayers = maxPeople
  _cacheRoomInfo.isHome = worldDesc._specialType ~= 0
  setReportRoomDescCache(_cacheRoomInfo)
  setHostRoomRule(nil)
  return _cacheRoomInfo.curWorldId
end

function generateClientRoomInfo(worldId)
  local roomKey = AccountManager:getCurConnectWorldHostUin()
  if roomKey then
    local roomDesc = AllRoomManager:FindReqConnectRoom(roomKey)
    if roomDesc then
      local _cacheRoomInfo = {
        roomType = _reportDef.ERoomType.MultiClient,
        curWorldId = roomDesc.map_type,
        curOwnerUin = roomDesc.owneruin,
        originWorldId = roomDesc.map_type,
        originOwnerUin = roomDesc.owneruin,
        gameLabel = roomDesc.gamelabel,
        open = roomDesc.public_type,
        worldType = roomDesc.gametype,
        roomId = roomDesc.owneruin,
        playerNum = roomDesc.nplayers,
        maxPlayers = roomDesc.maxplayers,
        isHome = false
      }
      setReportRoomDescCache(_cacheRoomInfo)
      return _cacheRoomInfo.curWorldId
    end
  end
  local roomIdx = CurChooseRoomIdx and CurChooseRoomIdx - 1 or 0
  local normalRoomDesc = AccountManager:getIthRoom(roomIdx)
  if normalRoomDesc then
    local _cacheRoomInfo = {
      roomType = _reportDef.ERoomType.MultiClient,
      curWorldId = normalRoomDesc.map_type,
      curOwnerUin = normalRoomDesc.owneruin,
      originWorldId = normalRoomDesc.map_type,
      originOwnerUin = normalRoomDesc.owneruin,
      gameLabel = normalRoomDesc.gamelabel,
      open = normalRoomDesc.public_type,
      worldType = normalRoomDesc.gametype,
      roomId = normalRoomDesc.owneruin,
      playerNum = normalRoomDesc.nplayers,
      maxPlayers = normalRoomDesc.maxplayers,
      isHome = false
    }
    setReportRoomDescCache(_cacheRoomInfo)
    return _cacheRoomInfo.curWorldId
  end
  if EnterHomeLandInfo and EnterHomeLandInfo.step == HomeLandInterativeStep.DONE and EnterHomeLandInfo.roomDesc then
    local _cacheRoomInfo = {
      roomType = _reportDef.ERoomType.MultiClient,
      curWorldId = EnterHomeLandInfo.roomDesc.map_type,
      curOwnerUin = EnterHomeLandInfo.roomDesc.owneruin,
      originWorldId = EnterHomeLandInfo.roomDesc.map_type,
      originOwnerUin = EnterHomeLandInfo.roomDesc.owneruin,
      gameLabel = EnterHomeLandInfo.roomDesc.gamelabel,
      open = EnterHomeLandInfo.roomDesc.public_type,
      worldType = EnterHomeLandInfo.roomDesc.gametype,
      roomId = EnterHomeLandInfo.roomDesc.owneruin,
      playerNum = EnterHomeLandInfo.roomDesc.nplayers,
      maxPlayers = EnterHomeLandInfo.roomDesc.maxplayers,
      isHome = true
    }
    setReportRoomDescCache(_cacheRoomInfo)
    return _cacheRoomInfo.curWorldId
  end
end

function generateCloudRoomInfo()
  local cacheCloudRoomInfo = _reportData.roomInfo
  local cloudInfo = CloudRoomEntranceCtrl.mapInfo
  cloudInfo = cloudInfo or {
    owid = cacheCloudRoomInfo.fromowid,
    author_uin = cacheCloudRoomInfo.room_uin,
    originOwnerUin = cacheCloudRoomInfo.fromowid,
    label = cacheCloudRoomInfo.gameLabel,
    worldtype = cacheCloudRoomInfo.worldType,
    open = 1
  }
  local _cacheRoomInfo = {
    roomType = _reportDef.ERoomType.MultiCloud,
    curWorldId = cloudInfo.owid,
    curOwnerUin = cloudInfo.author_uin,
    originWorldId = cacheCloudRoomInfo.fromowid,
    originOwnerUin = cloudInfo.author_uin,
    gameLabel = cloudInfo.label,
    open = cloudInfo.open,
    worldType = cloudInfo.worldtype,
    roomId = cacheCloudRoomInfo.room_id,
    playerNum = cacheCloudRoomInfo.player_count,
    maxPlayers = cacheCloudRoomInfo.player_max,
    isHome = false,
    isCloudArchive = cacheCloudRoomInfo.isCloudArchive
  }
  gCacheRoomInfo(nil)
  setReportRoomDescCache(_cacheRoomInfo)
  return _cacheRoomInfo.curWorldId
end

function generateSingleRoomInfo(worldId, extraParams)
  if not worldId then
    local histroy = GetInst("lobbyDataManager"):GetMyAllArchiveMapListData(true, true)
    if histroy and type(histroy) == "table" and 0 < #histroy then
      worldId = histroy[1].worldid
    end
  end
  local worldDesc = AccountManager:findWorldDesc(worldId)
  if not worldDesc then
    if not extraParams or type(extraParams) ~= "table" then
      return
    end
    local homeWorldId = 0
    local specialType = 0
    local ownerUin = 0
    if 11 <= #extraParams then
      homeWorldId = extraParams[2]
      specialType = extraParams[11]
    end
    if _reportData.singleRoomRule and _reportData.singleRoomRule.targetUin then
      ownerUin = _reportData.singleRoomRule.targetUin
    end
    if specialType ~= 0 then
      local WorldList = AccountManager:getHGWorldList()
      if not WorldList then
        return
      end
      local worldNum = WorldList:getNumWorld()
      if worldNum == 0 then
        if homeWorldId == SpecialHomeLandWorldID() then
          worldDesc = {
            worldid = homeWorldId,
            owneruin = ownerUin,
            fromowid = 0,
            realowneruin = ownerUin,
            gameLabel = 1,
            open = 0,
            worldtype = 5,
            owneruin = 0,
            curplayers = 0,
            maxPlayers = 0,
            _specialType = specialType
          }
        end
      else
        worldDesc = WorldList:getWorldDesc(worldNum - 1)
      end
    end
    if not worldDesc then
      return
    end
  end
  local _cacheRoomInfo = {
    roomType = _reportDef.ERoomType.Single,
    curWorldId = worldDesc.worldid,
    curOwnerUin = worldDesc.owneruin,
    originWorldId = worldDesc.fromowid,
    originOwnerUin = worldDesc.realowneruin,
    gameLabel = worldDesc.gameLabel,
    open = worldDesc.open,
    worldType = worldDesc.worldtype,
    roomId = worldDesc.owneruin,
    playerNum = worldDesc.curplayers,
    maxPlayers = worldDesc.maxplayers,
    isHome = worldDesc._specialType ~= 0
  }
  local singleRoomRule = _reportData.singleRoomRule
  if singleRoomRule then
    local createType = singleRoomRule.createType
    if createType then
      if createType == 1 then
        _cacheRoomInfo.worldType = 2
      elseif createType == 2 then
        _cacheRoomInfo.worldType = 1
      elseif createType == 3 then
        _cacheRoomInfo.worldType = 4
      else
        _cacheRoomInfo.worldType = 2
      end
    end
  elseif _cacheRoomInfo.worldType == 0 then
    _cacheRoomInfo.worldType = 2
  end
  setReportRoomDescCache(_cacheRoomInfo)
  setSingleRoomRule(nil)
  return _cacheRoomInfo.curWorldId
end

function ReportNewGameEventToDataCenter(scene_id, card_id, comp_id, event_code, input_event_data, input_otherData)
  local event_data = deep_copy_table(input_event_data)
  if nil == event_data.standby1 then
    event_data.standby1 = {}
  end
  if GameInfoCtrl then
    event_data.standby1.ping = GameInfoCtrl:GetLastPing()
  else
    LogGameEvent("GameInfoCtrl is nil")
  end
  event_data.standby1.game_session_id = getReportGameSessionId()
  local eventTb = {
    cid = getReportGameCid(),
    act_id = event_data.actId,
    standby1 = event_data.standby1 and JSON:encode(event_data.standby1),
    standby2 = event_data.standby2 and JSON:encode(event_data.standby2),
    standby3 = event_data.standby3 and JSON:encode(event_data.standby3),
    standby4 = event_data.standby4 and JSON:encode(event_data.standby4),
    slot = event_data.slot and event_data.slot,
    standby9 = GetInst("ReportPathMgr") and GetInst("ReportPathMgr"):GetReportStr() or "",
    start_orig = event_data.startOrig,
    game_session_id = getReportGameSessionId()
  }
  if input_otherData then
    for key, value in pairs(input_otherData) do
      eventTb[key] = value
    end
  end
  standReportEvent(scene_id, card_id, comp_id, event_code, eventTb)
end

function getRoomType()
  return _reportData.cacheRoomInfo.roomType
end

function ClearUnuseGameActive(worldId)
  local EReportEventCode = _reportDef.EReportEventCode
  local preGameSessionId = gGetPrevGameSessionId()
  LogGameEvent("\228\184\138\228\184\128\230\172\161gameSessionId=", preGameSessionId)
  if not _reportData.reportStatusDict[preGameSessionId] then
    return
  end
  if _reportData.reportStatusDict[preGameSessionId][EReportEventCode.GameActive] == 1 and _reportData.reportStatusDict[preGameSessionId][EReportEventCode.GameQuit] ~= 1 and _reportData.reportStatusDict[preGameSessionId][EReportEventCode.GameStart] ~= 1 then
    LogGameEvent("\229\164\132\231\144\134\233\157\158\230\173\163\229\184\184\231\154\132game_active")
    ReportGameStart_Failed("disconnect")
  end
end

function onReportGameActive(worldId, extraData)
  local cacheRoomInfo = getReportRoomDescCache()
  gameSessionId = getReportGameSessionId()
  resetReport(gameSessionId)
  local eventCode = _reportDef.EReportEventCode.GameActive
  setReported(_reportDef.EReportEventCode.GameActive)
  local enteranceInfo = GetTopReportParams() or {}
  local reportParams = {}
  reportParams.cid = getReportGameCid()
  reportParams.sceneId = enteranceInfo.scene_id
  reportParams.cardId = enteranceInfo.card_id
  reportParams.compId = enteranceInfo.comp_id
  reportParams.eventTable = {
    standby1 = getGameRunningParams(),
    standby2 = nil,
    standby3 = extraData and extraData.uin,
    standby4 = enteranceInfo.extendData and enteranceInfo.extendData.standby4,
    actId = enteranceInfo.extendData and enteranceInfo.extendData.act_id,
    slot = enteranceInfo.extendData and enteranceInfo.extendData.slot,
    startOrig = extraData.startOrig
  }
  if not reportParams.eventTable.standby3 then
    reportParams.eventTable.standby3 = enteranceInfo.extendData and enteranceInfo.extendData.standby3
  end
  if cacheRoomInfo.isGuide then
    if GetInst("OverseaGuideMgr"):GetReportType() == 0 then
      reportParams.sceneId = "4"
      reportParams.cardId = "MINI_MAPINFO_UPLOAD_DETAIL"
      reportParams.compId = "Continue"
    else
      reportParams.sceneId = "402"
      reportParams.cardId = "MINI_CREATEWORLD__NORMALMODE_1"
      reportParams.compId = "Startgame"
    end
  end
  LogGameEvent("ReportGameActive sceneId=", reportParams.sceneId, ",cardId=", reportParams.cardId, ",cid=", reportParams.cid, ",src=", enteranceInfo.src, gDebugTraceback())
  LogGameEvent("reportParams=", reportParams)
  reportEnterRoomInfo(reportParams.sceneId, reportParams.cardId, reportParams.compId)
  reportEnterGuideMap(eventCode, reportParams)
  if GetInst("OverseaGuideMgr"):IsGuideOver() then
    GetInst("OverseaGuideMgr"):ResetGuideOver()
    ReportNewGameEventToDataCenter("420", "MINI_NEW_GUIDE_MODE", "Guide_Finish_Trans", eventCode, standby)
  else
    ReportNewGameEventToDataCenter(reportParams.sceneId or "", reportParams.cardId or "", reportParams.compId or "", eventCode, reportParams.eventTable, extraData.extraData)
  end
  setEntranceLocked(false)
  local data = {
    scene_id = reportParams.sceneId or "",
    card_id = reportParams.cardId or "",
    comp_id = reportParams.compId or "",
    event_code = eventCode
  }
  GetInst("ReportPathMgr"):SetJoinOrLeaveCloudServerData(data)
  RemoveReportParams()
  LogGameEvent("[ReportGameActive]done")
  LogGameEvent("[MainEvent][game_active]cid=", getReportGameCid(), ",gameSessionId=", getReportGameSessionId())
end

function ReportGameActive(extraData)
  if ClearUnuseGameActive then
    ClearUnuseGameActive(worldId)
  end
  local worldId = extraData.worldId
  local roomType = extraData.roomType
  local ERoomType = _reportDef.ERoomType
  if roomType == ERoomType.Single then
    worldId = generateSingleRoomInfo(worldId, extraData.params)
  elseif roomType == ERoomType.MultiHost then
    worldId = generateHostRoomInfo(worldId, extraData.params)
  elseif roomType == ERoomType.MultiClient then
    worldId = generateClientRoomInfo()
  elseif roomType == _reportDef.ERoomType.MultiCloud then
    worldId = generateCloudRoomInfo()
  else
    LogGameEvent("\233\157\158\230\179\149\231\154\132roomType=", roomType)
    return
  end
  if not worldId then
    LogGameEvent("worldId is nil,roomType=", roomType)
    return
  end
  _reportData.curWorldId = worldId
  gUpdateGameSessionId(worldId)
  local gameSessionId = get_game_session_id()
  LogGameEvent("\228\184\138\230\138\165 worldId=", worldId, ",gameSessionId=", gameSessionId, "CurChooseRoomIdx=", CurChooseRoomIdx)
  setReportGameSessionId(gameSessionId)
  if 0 == getGameActiveTime() then
    setGameActiveTime(os.time())
  end
  local cacheRoomInfo = getReportRoomDescCache()
  if cacheRoomInfo.needReqRoomDesc then
    local userData = {worldId = worldId, extraData = extraData}
    ReqMapInfo({
      cacheRoomInfo.originWorldId
    }, function(mapDatas, userData)
      local mapData = mapDatas and mapDatas[1]
      if mapData then
        cacheRoomInfo.gameLabel = mapData.label
        cacheRoomInfo.worldType = mapData.worldtype
        cacheRoomInfo.isCloudArchive = mapData.iCloudArchive == 1
      else
        cacheRoomInfo.gameLabel = _reportDef.EClassify.ShengCun
        cacheRoomInfo.worldType = _reportDef.EWorldType.MaoXian
        cacheRoomInfo.isCloudArchive = false
      end
      onReportGameActive(userData.worldId, userData.extraData)
    end, userData)
  else
    onReportGameActive(worldId, extraData)
  end
end

function Report_OnReConnect()
  local standReportGameOpenParam = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eCachForGameOpenReport)
  print("standReportGameOpenParam is", table2json(standReportGameOpenParam))
  local tb = {}
  if type(standReportGameOpenParam) == "table" then
    tb = standReportGameOpenParam
  end
  if not tb.sceneid then
    local pathInfo = deep_copy_table(_reportGameTable)
    pathInfo.session_id = nil
    InsertStandReportGameOpenParamArg(pathInfo)
  end
end

function ReportGameStart_Success()
  local eventCode = _reportDef.EReportEventCode.GameStart
  local rptFlag = getReportFlag(eventCode)
  if rptFlag ~= _reportDef.EReportFlag.NotReported then
    LogGameEvent("[ReportGameStart_Success]\228\184\141\229\164\132\231\144\134 rptFlag=", rptFlag)
    return
  end
  setReported(_reportDef.EReportEventCode.GameStart)
  local cid = getReportGameCid()
  local extendParams = {}
  extendParams.fps = getReportFps()
  extendParams.game_load_dur = getActiveDuration()
  local extendParams2 = {}
  extendParams2.player_count = GetCurRoomPlayerNum()
  LogGameEvent("cid=", cid, ",player count=", extendParams2.player_count, ",load duration=", extendParams.game_load_dur)
  ReportNewGameEventToDataCenter("1003", "GAME_OPEN_INFO", eventCode, "success", {
    cid = cid,
    standby1 = extendParams,
    standby2 = extendParams2
  })
  ReportEventToAppsFlyer("1003", "GAME_OPEN_INFO", eventCode, "success")
  openPlayingReportScheduler()
  setGameStartTime(os.time())
  LogGameEvent("[ReportGameStart_Success]done")
  LogGameEvent("[MainEvent][game_start.success]cid=", cid, ",gameSessionId=", getReportGameSessionId())
end

function ReportGameStart_Failed(fail_msg)
  local eventCode = _reportDef.EReportEventCode.GameStart
  local rptFlag = getReportFlag(eventCode)
  if rptFlag ~= _reportDef.EReportFlag.NotReported then
    LogGameEvent("[ReportGameStart_Failed]\228\184\141\229\164\132\231\144\134 rptFlag=", rptFlag)
    return
  end
  setReported(_reportDef.EReportEventCode.GameStart)
  local cid = getReportGameCid()
  local extendParams = {}
  extendParams.game_load_dur = getActiveDuration()
  extendParams.fail_msg = fail_msg
  extendParams.is_interrupt = 1
  LogGameEvent("cid=" .. cid .. ",load duration=" .. extendParams.game_load_dur)
  ReportNewGameEventToDataCenter("1003", "GAME_OPEN_INFO", eventCode, "failed", {cid = cid, standby1 = extendParams})
  LogGameEvent("[ReportGameStart_Failed]done")
  LogGameEvent("[MainEvent][game_start.failed]cid=", cid, ",gameSessionId=", getReportGameSessionId())
  clearReportData()
end

function ReportGameExit_Failed(fail_msg)
  local eventCode = _reportDef.EReportEventCode.GameQuit
  local rptFlag = getReportFlag(eventCode)
  if rptFlag ~= _reportDef.EReportFlag.NotReported then
    LogGameEvent("[ReportGameExit_Failed]\228\184\141\229\164\132\231\144\134 rptFlag=", rptFlag)
    return
  end
  setReported(_reportDef.EReportEventCode.GameQuit)
  LogGameEvent("[ReportGameExit_Failed]")
  local cid = getReportGameCid()
  local extendParams = {}
  extendParams.game_dur = getPlayingDuration()
  extendParams.fail_msg = fail_msg
  extendParams.is_interrupt = 1
  LogGameEvent("cid:" .. cid .. ",load duration:" .. extendParams.game_dur)
  ReportNewGameEventToDataCenter("1003", "GAME_OPEN_INFO", eventCode, "active", {cid = cid, standby1 = extendParams})
  LogGameEvent("[ReportGameExit_Failed]done")
  LogGameEvent("[MainEvent][game_exit.failed]cid=", cid, ",gameSessionId=", getReportGameSessionId())
  clearReportData()
end

function ReportGame_Interrupt(errMsg)
  local msgId, msgStr = convertRoomCause(errMsg.cause)
  local fail_msg = "InRoom_msgId-" .. msgId .. "_cause-" .. errMsg.cause
  LogGameEvent("room is interrupt errMsg:" .. fail_msg, ",msgStr=", msgStr)
  local rptFlag = getReportFlag(_reportDef.EReportEventCode.GameStart)
  local isShowLoading = getglobal("LoadingFrame") and getglobal("LoadingFrame"):IsShown()
  if rptFlag == _reportDef.EReportFlag.Reported then
    ReportGameExit_Failed(fail_msg)
  else
    ReportGameStart_Failed(fail_msg)
  end
end

function ReportGameExit_Success(srcTxt)
  local eventCode = _reportDef.EReportEventCode.GameQuit
  local rptFlag = getReportFlag(eventCode)
  if rptFlag ~= _reportDef.EReportFlag.NotReported then
    LogGameEvent("[ReportGameExit_Success]\228\184\141\229\164\132\231\144\134 rptFlag=", rptFlag)
    return
  end
  setReported(_reportDef.EReportEventCode.GameQuit)
  srcTxt = srcTxt or ""
  LogGameEvent("[ReportGameExit_Success]src:" .. srcTxt)
  local cid = getReportGameCid()
  local extendParams = {}
  extendParams.game_dur = getPlayingDuration()
  extendParams.is_interrupt = 0
  extendParams.fail_msg = "0"
  LogGameEvent("cid:" .. cid .. ",game playing duration:" .. extendParams.game_dur)
  ReportNewGameEventToDataCenter("1003", "GAME_OPEN_INFO", eventCode, "active", {cid = cid, standby1 = extendParams})
  ReportEventToAppsFlyer("1003", "GAME_OPEN_INFO", eventCode, "active")
  LogGameEvent("[ReportGameExit_Success]done")
  LogGameEvent("[MainEvent][game_exit.success]cid=", cid, ",gameSessionId=", getReportGameSessionId())
  clearReportData()
end

function ReportGameHeartBeat_Interval()
  if not ClientCurGame:isInGame() then
    return
  end
  local cid = getReportGameCid()
  local extendParams = {}
  local reportFps = getReportFps()
  extendParams.cur_fps = reportFps
  if _reportData.totalFps > 0 and 0 < _reportData.totalCollect then
    extendParams.fps = math.ceil(_reportData.totalFps / _reportData.totalCollect)
    _reportData.totalFps = reportFps
    _reportData.totalCollect = 1
  else
    extendParams.fps = extendParams.cur_fps
  end
  extendParams.game_pass_dur = getPlayingDuration()
  local extendParams2 = {}
  local chatData = inGameReportMgr:GetInst():getChatData()
  extendParams2.player_count = GetCurRoomPlayerNum()
  extendParams2.move = inGameReportMgr:GetInst():getMoveLength()
  extendParams2.msg_send = chatData.selfCount
  extendParams2.board_count = chatData.totalCount
  extendParams2.quick_msg_send = inGameReportMgr:GetInst():getOneQuickTalkCount()
  ReportNewGameEventToDataCenter("1003", "GAME_OPEN_INFO", "game_heartbeat", "active", {
    cid = cid,
    standby1 = extendParams,
    standby2 = extendParams2
  })
  local reportTimes = {10, 300}
  if not IsCanReport(reportTimes, extendParams.game_pass_dur) then
    return
  end
  local standby2 = {
    standby2 = {
      game_pass_dur = extendParams.game_pass_dur
    }
  }
  local jsonstr = JSON:encode(standby2)
  if jsonstr then
    local worldDesc = _reportData.cacheRoomInfo or AccountManager:findWorldDesc(cid)
    if worldDesc then
      local classify = worldDesc.gameLabel or worldDesc.gamelabel
      local paramsTb = {
        pName1 = "game_duration",
        param1 = jsonstr,
        pName2 = "map_label",
        param2 = classify
      }
      ReportEventToAppsFlyerEx("1003", "GAME_OPEN_INFO", "game_heartbeat", "active", paramsTb, true)
    else
      LogGameEvent("ReportGameHeartBeat_Interval invalid cid=", cid, ",\230\151\160\230\179\149\230\137\190\229\136\176\229\156\176\229\155\190\228\191\161\230\129\175")
    end
  end
end

function IsCanReport(times, curDur)
  if not times or type(times) ~= "table" then
    return false
  end
  for k, v in pairs(times) do
    if curDur == v then
      return true
    elseif v < curDur and curDur - v <= 10 then
      return true
    end
  end
  return false
end

function setEntranceLocked(enable)
  _reportData.isEntranceLocked = enable
end

function isEntranceLocked()
  return _reportData.isEntranceLocked
end

function setReportRoomDescCache(cacheRoomInfo)
  if cacheRoomInfo then
    _reportData.cacheRoomInfo = cacheRoomInfo
    if IsNewbieWorld(_reportData.cacheRoomInfo.curWorldId) then
      local worldId = GetOverseaGuideMapId()
      _reportData.isGuide = true
      _reportData.guideWorldId = worldId
      LogGameEvent("\229\189\147\229\137\141\229\156\176\229\155\190\230\152\175\230\150\176\230\137\139\229\188\149\229\175\188\229\156\176\229\155\190")
    end
    _reportData.cacheRoomInfo.worldType = tonumber(cacheRoomInfo.worldType)
    _reportData.cacheRoomInfo.gameLabel = tonumber(cacheRoomInfo.gameLabel)
    _reportData.cacheRoomInfo.originOwnerUin = tonumber(cacheRoomInfo.originOwnerUin)
    _reportData.cacheRoomInfo.originWorldId = tonumber(cacheRoomInfo.originWorldId)
    _reportData.cacheRoomInfo.curOwnerUin = tonumber(cacheRoomInfo.curOwnerUin)
    _reportData.cacheRoomInfo.curWorldId = tonumber(cacheRoomInfo.curWorldId)
    if _reportData.cacheRoomInfo.worldType == 0 and _reportData.cacheRoomInfo.gameLabel == 0 then
      if cacheRoomInfo.roomType == _reportDef.ERoomType.Single then
        _reportData.cacheRoomInfo.worldType = _reportDef.EWorldType.MaoXian
        _reportData.cacheRoomInfo.gameLabel = _reportDef.EClassify.ShengCun
      else
        local mapData = mapservice.mapInfoCache[_reportData.cacheRoomInfo.originWorldId]
        if mapData then
          _reportData.cacheRoomInfo.gameLabel = mapData.label
          _reportData.cacheRoomInfo.worldType = mapData.worldtype
          _reportData.cacheRoomInfo.isCloudArchive = mapData.iCloudArchive == 1
        else
          _reportData.cacheRoomInfo.needReqRoomDesc = true
        end
      end
    end
    _reportData.cacheRoomInfo.open = tonumber(cacheRoomInfo.open)
    if _reportData.cacheRoomInfo.roomType ~= _reportDef.ERoomType.Single then
      if _reportData.cacheRoomInfo.open == 0 then
        _reportData.cacheRoomInfo.open = 1
      end
    elseif _reportData.cacheRoomInfo.originOwnerUin ~= AccountManager:getUin() and _reportData.cacheRoomInfo.open == 0 then
      _reportData.cacheRoomInfo.open = 1
    end
    LogGameEvent("cacheRoomInfo=", cacheRoomInfo)
  end
end

function getReportRoomDescCache()
  return _reportData.cacheRoomInfo
end

function getReportGameCid()
  if _reportData.cacheRoomInfo.isGuide then
    return _reportData.cacheRoomInfo.guideWorldId
  end
  if _reportData.cacheRoomInfo.originWorldId and _reportData.cacheRoomInfo.originWorldId > 0 then
    return _reportData.cacheRoomInfo.originWorldId
  end
  if _reportData.cacheRoomInfo.curWorldId and 0 < _reportData.cacheRoomInfo.curWorldId then
    return _reportData.cacheRoomInfo.curWorldId
  end
  return 0
end

function getGameRunningParams()
  local gameLeaderUin = ClientCurGame and ClientCurGame:getGameLeaderUin() or 0
  local roomInfo = getReportRoomDescCache()
  local enteranceInfo = GetTopReportParams() or {}
  local cid = getReportGameCid()
  LogGameEvent("[getGameRunningParams]curWorldId=", roomInfo.curWorldId, ",cid=", cid, ",gameLeaderUin=", gameLeaderUin)
  LogGameEvent("\229\133\165\229\143\163=", enteranceInfo.src or "empty")
  local params = {}
  params.cid = getReportGameCid()
  params.is_cloud_archive = 0
  local roomType = getRoomType()
  local ERoomType = _reportDef.ERoomType
  if roomType == ERoomType.Single then
    params.start_type = 1
    params.players = 1
    params.server_types = 0
    LogGameEvent("\229\141\149\230\156\186\229\156\176\229\155\190\230\136\191\233\151\180")
  elseif roomType == ERoomType.MultiHost then
    params.start_type = 1
    params.players = 2
    LogGameEvent("\229\136\155\229\187\186\230\153\174\233\128\154\230\136\191\233\151\180")
  elseif roomType == ERoomType.MultiClient then
    params.start_type = 2
    params.players = 2
    LogGameEvent("\229\138\160\229\133\165\230\153\174\233\128\154\230\136\191\233\151\180")
  elseif roomType == ERoomType.MultiCloud then
    params.start_type = 2
    params.players = 2
    params.is_cloud_archive = roomInfo.isCloudArchive and 1 or 0
    LogGameEvent("\229\138\160\229\133\165\228\186\145\230\156\141\230\136\191\233\151\180,", roomInfo.isCloudArchive and "\228\186\145\229\173\152\230\161\163" or "\233\157\158\228\186\145\229\173\152\230\161\163")
  end
  params.server_types = getServerType()
  LogGameEvent("\230\156\141\229\138\161\229\153\168\231\177\187\229\158\139=", getServerTypeStr(params.server_types))
  local isMyMap = false
  if tostring(roomInfo.curWorldId) == SpecialHomeLandWorldID() then
    isMyMap = false
  else
    isMyMap = roomInfo.originOwnerUin == AccountManager:getUin()
  end
  params.is_map_owner = isMyMap and 1 or 0
  LogGameEvent("\229\156\176\229\155\190\229\189\146\229\177\158=", isMyMap and "\232\135\170\229\183\177" or "\228\187\150\228\186\186")
  params.is_home = roomInfo.isHome and 1 or 0
  params.room_id = roomInfo.roomId
  params.single_mode = getWorldType(roomInfo)
  LogGameEvent("\229\156\176\229\155\190\231\177\187\229\136\171=", getWorldTypeStr(params.single_mode))
  params.classify = getClassify(roomInfo)
  LogGameEvent("\231\142\169\230\179\149=", getClassifyStr(params.classify))
  params.is_public = roomInfo.open
  LogGameEvent("\230\152\175\229\144\166\229\133\172\229\188\128=", getPublicStr(params.is_public))
  return params
end

function InsertReportParams(params)
  table.insert(_reportData.reportParamList, params)
  setGameActiveTime(os.time())
end

function GetTopReportParams()
  local first = _reportData.reportParamList[1]
  return first
end

function RemoveReportParams()
  while #_reportData.reportParamList > 0 do
    table.remove(_reportData.reportParamList, #_reportData.reportParamList)
  end
end

function tryReport_JoinByInvite_fail(param)
  local data = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eJoinByFriend)
  if data then
    local cid = param.cid or GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eCid)
    local errorCode = param.errorCode or GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eErrorCode)
    local eventTb = {
      cid = cid,
      standby1 = 2,
      standby2 = errorCode,
      standby3 = data.uin,
      standby4 = data.cloudServerZone
    }
    standReportEvent(data.sID, data.cID, data.oID, data.event, eventTb)
    GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eJoinByFriend)
  end
end

g_stat_game_src = {
  archive_save_to_single = "\229\173\152\230\161\163\227\128\139\229\156\176\229\155\190\227\128\139\229\141\149\230\156\186",
  archive_new_to_single = "\229\173\152\230\161\163\227\128\139\229\136\155\229\187\186\227\128\139\229\141\149\230\156\186",
  archive_new2_to_single = "\229\173\152\230\161\163\227\128\139\229\136\155\229\187\186\227\128\139\229\141\149\230\156\1862",
  archive_edit_to_single = "\229\173\152\230\161\163\227\128\139\231\188\150\232\190\145/\229\188\128\229\143\145\227\128\139\229\141\149\230\156\186",
  archive_popup_to_single = "\229\173\152\230\161\163\227\128\139\229\188\185\231\170\151\227\128\139\229\141\149\230\156\186",
  archive_cooperate_to_single = "\229\141\149\230\156\186\227\128\139\229\141\143\228\189\156\227\128\139\229\141\149\230\156\186",
  archive_save_to_multi = "\229\173\152\230\161\163\227\128\139\229\156\176\229\155\190\227\128\139\232\129\148\230\156\186",
  multi_map_quickjoin_to_join = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\229\156\176\229\155\190\230\160\188\229\173\144\227\128\139\229\176\143\231\174\173\229\164\180\227\128\139\229\138\160\229\133\165\230\184\184\230\136\143",
  multi_map_roomdetail_to_join = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\229\156\176\229\155\190\230\160\188\229\173\144\227\128\139\230\136\191\233\151\180\232\175\166\230\131\133\227\128\139\229\191\171\233\128\159\232\129\148\230\156\186",
  multi_quickenter_to_join = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\229\191\171\233\128\159\232\191\155\229\133\165",
  multi_createroom_to_create = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\229\136\155\229\187\186\230\136\191\233\151\180",
  multi_quickjoin_from_multiPanle_arrow = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\230\136\145\231\154\132\227\128\139\229\176\143\231\174\173\229\164\180\227\128\139\229\191\171\233\128\159\232\191\155\229\133\165",
  multi_quickjoin_from_multiPanle_detail_arrow = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\230\136\145\231\154\132\227\128\139\232\175\166\230\131\133\227\128\139\229\176\143\231\174\173\229\164\180\227\128\139\229\191\171\233\128\159\232\191\155\229\133\165",
  multi_join_from_detail = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\232\175\166\230\131\133\227\128\139\229\176\143\231\174\173\229\164\180\227\128\139\229\138\160\229\133\165\230\184\184\230\136\143",
  multi_room_roomdetail_join = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\230\136\191\233\151\180\233\161\181\231\173\190\227\128\139\230\136\191\233\151\180\227\128\139\229\138\160\229\133\165",
  multi_featuremap_quickjoin_to_join = "\232\129\148\230\156\186\229\164\167\229\142\133\227\128\139\231\178\190\233\128\137\229\156\176\229\155\190\230\160\188\229\173\144\227\128\139\229\176\143\231\174\173\229\164\180\227\128\139\229\138\160\229\133\165\230\184\184\230\136\143",
  multi_create_from_gamesetting = "\230\184\184\230\136\143\232\174\190\231\189\174\227\128\139\229\164\154\228\186\186\230\184\184\230\136\143",
  multi_create_from_gamesetting2 = "\230\184\184\230\136\143\232\174\190\231\189\174\227\128\139\229\165\189\229\143\139\229\141\143\228\189\156",
  lobby_to_home = "\228\184\170\233\166\150\233\161\181\227\128\139\229\174\182\229\155\173",
  activity_to_home = "\230\180\187\229\138\168\227\128\139\229\174\182\229\155\173",
  activity_competition = "\230\180\187\229\138\168\227\128\139\233\128\154\231\148\168\232\181\155\228\186\139",
  home_edit = "\229\174\182\229\155\173\227\128\139\232\191\155\229\133\165\231\188\150\232\190\145\230\168\161\229\188\143",
  home_back = "\229\174\182\229\155\173\227\128\139\232\191\148\229\155\158\232\135\170\229\183\177\229\174\182\229\155\173",
  workshop_from_single = "\229\141\149\230\156\186\227\128\139\230\155\180\229\164\154\229\165\189\231\142\169\229\156\176\229\155\190\239\188\136\229\183\165\229\157\138\239\188\137",
  game_from_workshop = "\230\155\180\229\164\154\229\165\189\231\142\169\229\156\176\229\155\190\239\188\136\229\183\165\229\157\138\239\188\137\227\128\139\232\191\155\229\133\165\230\184\184\230\136\143",
  game_from_wrokshop_detail = "\230\155\180\229\164\154\230\184\184\230\136\143\239\188\136\229\183\165\229\157\138\239\188\137\227\128\139\229\156\176\229\155\190\232\175\166\230\131\133\227\128\139\232\191\155\229\133\165\230\184\184\230\136\143",
  game_from_workshop_search = "\230\155\180\229\164\154\230\184\184\230\136\143\239\188\136\229\183\165\229\157\138\239\188\137\227\128\139\230\144\156\231\180\162",
  game_from_workshop_subjectcard_detail = "\230\155\180\229\164\154\230\184\184\230\136\143\239\188\136\229\183\165\229\157\138\239\188\137\227\128\139\228\184\147\233\162\152\227\128\139\229\156\176\229\155\190\232\175\166\230\131\133\227\128\139\232\191\155\229\133\165\230\184\184\230\136\143",
  game_from_workshop_subjectcard = "\230\155\180\229\164\154\230\184\184\230\136\143\239\188\136\229\183\165\229\157\138\239\188\137\227\128\139\228\184\147\233\162\152\227\128\139\232\191\155\229\133\165\230\184\184\230\136\143",
  multi_join_from_lobby_new = "\230\181\183\229\164\150\230\150\176\231\137\136\229\164\167\229\142\133\227\128\139\229\138\160\229\133\165\230\184\184\230\136\143",
  multi_join_from_lobby_detail_new = "\230\181\183\229\164\150\230\150\176\231\137\136\229\164\167\229\142\133\227\128\139\230\136\191\233\151\180\232\175\166\230\131\133\227\128\139\229\138\160\229\133\165\230\184\184\230\136\143",
  single_from_lobby_new = "\230\181\183\229\164\150\230\150\176\231\137\136\229\164\167\229\142\133\227\128\139\230\136\191\233\151\180\232\175\166\230\131\133\227\128\139\229\141\149\230\156\186\230\184\184\230\136\143",
  friend_invite_to_join = "\229\165\189\229\143\139\227\128\139\233\130\128\232\175\183\227\128\139\229\138\160\229\133\165",
  friend_follow_to_join = "\229\165\189\229\143\139\227\128\139\232\183\159\233\154\143\227\128\139\229\138\160\229\133\165",
  friend_chat_to_join = "\229\165\189\229\143\139\227\128\139\232\129\138\229\164\169\227\128\139\229\138\160\229\133\165",
  friend_to_home = "\229\165\189\229\143\139\227\128\139\229\174\182\229\155\173",
  pec_mine_to_home = "\228\184\170\228\186\186\228\184\173\229\191\131\227\128\139\230\136\145\231\154\132\229\174\182\229\155\173",
  pec_mine_map = "\228\184\170\228\186\186\228\184\173\229\191\131\227\128\139\230\136\145\231\154\132\228\189\156\229\147\129",
  pec_mine_collect = "\228\184\170\228\186\186\228\184\173\229\191\131\227\128\139\230\136\145\231\154\132\230\148\182\232\151\143",
  pec_mine_evaluate = "\228\184\170\228\186\186\228\184\173\229\191\131\227\128\139\230\136\145\231\154\132\232\175\132\230\181\139",
  pec_other_to_home = "\228\187\150\228\186\186\228\184\170\228\186\186\228\184\173\229\191\131\227\128\139\230\136\145\231\154\132\229\174\182\229\155\173",
  pec_other_map = "\228\187\150\228\186\186\228\184\170\228\186\186\228\184\173\229\191\131\227\128\139\230\136\145\231\154\132\228\189\156\229\147\129",
  pec_other_collect = "\228\187\150\228\186\186\228\184\170\228\186\186\228\184\173\229\191\131\227\128\139\230\136\145\231\154\132\230\148\182\232\151\143",
  pec_other_evaluate = "\228\187\150\228\186\186\228\184\170\228\186\186\228\184\173\229\191\131\227\128\139\230\136\145\231\154\132\232\175\132\230\181\139",
  guide_popup_dlg_single_adv = "\230\181\183\229\164\150\229\188\149\229\175\188\229\188\185\231\170\151\227\128\139\229\141\149\230\156\186\227\128\139\229\134\146\233\153\169\230\168\161\229\188\143",
  guide_popup_dlg_single_miniwork = "\230\181\183\229\164\150\229\188\149\229\175\188\229\188\185\231\170\151\227\128\139\229\141\149\230\156\186\227\128\139\228\187\150\228\186\186\229\156\176\229\155\190",
  guide_popup_dlg_multi_configmap = "\230\181\183\229\164\150\229\188\149\229\175\188\229\188\185\231\170\151\227\128\139\232\129\148\230\156\186\227\128\139\233\133\141\231\189\174\229\156\176\229\155\190",
  guide_popup_dlg_multi_miniwork = "\230\181\183\229\164\150\229\188\149\229\175\188\229\188\185\231\170\151\227\128\139\232\129\148\230\156\186\227\128\139\229\183\165\229\157\138\229\156\176\229\155\190",
  guide_popup_dlg_multi_roompool = "\230\181\183\229\164\150\229\188\149\229\175\188\229\188\185\231\170\151\227\128\139\232\129\148\230\156\186\227\128\139\232\129\148\230\156\186\230\177\160",
  search_enter_from_card = "\230\144\156\231\180\162\230\160\143\229\156\176\229\155\190\229\141\161\227\128\139\232\191\155\229\133\165",
  search_enter_from_detail = "\230\144\156\231\180\162\230\160\143\229\156\176\229\155\190\229\141\161\227\128\139\232\175\166\230\131\133\227\128\139\232\191\155\229\133\165",
  search_join_from_detail = "\230\144\156\231\180\162\230\160\143\229\156\176\229\155\190\229\141\161\227\128\139\232\175\166\230\131\133\227\128\139\229\191\171\233\128\159\232\129\148\230\156\186",
  team_invite_popup = "\231\187\132\233\152\159\233\130\128\232\175\183\229\188\185\231\170\151"
}

function setReportGameSessionId(gameSessionId)
  _reportData.gameSessionId = gameSessionId
end

function getReportGameSessionId()
  return _reportData.gameSessionId
end

function getReportFlag(eventCode)
  local EReportFlag = _reportDef.EReportFlag
  local sessionId = getReportGameSessionId()
  if not sessionId or sessionId == "" then
    return EReportFlag.NotExist
  end
  if _reportData.reportStatusDict[sessionId][eventCode] then
    return EReportFlag.Reported
  end
  return EReportFlag.NotReported
end

function setReported(eventCode)
  local sessionId = getReportGameSessionId()
  if not sessionId or "" == sessionId then
    return
  end
  if not _reportData.reportStatusDict[sessionId] then
    return
  end
  _reportData.reportStatusDict[sessionId][eventCode] = true
end

function resetReport(sessionId)
  _reportData.reportStatusDict = {
    [sessionId] = {}
  }
end

function clearReportStatus()
  _reportData.reportStatusDict = {}
end

function getGameActiveTime()
  return _reportData.gameActiveTime
end

function setGameActiveTime(time)
  _reportData.gameActiveTime = time
end

function getActiveDuration()
  return os.time() - _reportData.gameActiveTime
end

function getGameStartTime()
  return _reportData.gameStartTime
end

function setGameStartTime(time)
  _reportData.gameStartTime = time
end

function getPlayingDuration()
  return os.time() - _reportData.gameStartTime
end

function getServerType()
  local cacheRoomInfo = getReportRoomDescCache()
  local roomType = getRoomType()
  local maxPlayers = cacheRoomInfo.maxPlayers
  local ERoomType = _reportDef.ERoomType
  if roomType == ERoomType.Single then
    return 0
  elseif roomType == ERoomType.MultiCloud then
    return 1
  elseif GetClientInfo():isPC() then
    if 6 < maxPlayers then
      return 4
    else
      return 3
    end
  else
    return 2
  end
end

function getClassify(cacheRoomInfo)
  local worldType = cacheRoomInfo.worldType
  local gameLabel = cacheRoomInfo.gameLabel
  local isMyMap = cacheRoomInfo.originOwnerUin == AccountManager:getUin()
  if cacheRoomInfo.isGuide then
    return _reportDef.EClassify.YinDao
  end
  if cacheRoomInfo.isHome then
    return _reportDef.EClassify.QiTa
  end
  if gameLabel == 0 then
    if worldType == 1 or worldType == 4 then
      return _reportDef.EClassify.ChuangZao
    else
      return _reportDef.EClassify.ShengCun
    end
  else
    return gameLabel
  end
end

function getWorldType(cacheRoomInfo)
  local isMyMap = cacheRoomInfo.originOwnerUin == AccountManager:getUin()
  local worldType = cacheRoomInfo.worldType
  local gameLabel = cacheRoomInfo.gameLabel
  if cacheRoomInfo.isGuide then
    return _reportDef.EWorldType.YinDao
  end
  if cacheRoomInfo.isHome then
    return _reportDef.EWorldType.JiaYuan
  end
  if isMyMap then
    if worldType == 2 then
      return _reportDef.EWorldType.MaoXian
    end
    if worldType == 1 or worldType == 3 then
      return _reportDef.EWorldType.ChuangZao
    end
    if worldType == 4 or worldType == 5 then
      return _reportDef.EWorldType.KaiFaZhe
    end
  elseif worldType == 4 then
    return _reportDef.EWorldType.KaiFaZhe
  else
    return _reportDef.EWorldType.WanFa
  end
  return _reportDef.EWorldType.MaoXian
end

function getClassifyStr(gameLabel)
  return _reportDef.classifyDict[tostring(gameLabel)] or "\230\156\170\231\159\165"
end

function getWorldTypeStr(worldType)
  return _reportDef.worldTypeDict[tostring(worldType)] or "\230\156\170\231\159\165"
end

function getPublicStr(status)
  return _reportDef.publicDict[tostring(status)] or "\230\156\170\231\159\165"
end

function getServerTypeStr(serverType)
  return _reportDef.serverTypeDict[tostring(serverType)] or "\230\156\170\231\159\165"
end

function getReportFps()
  local fps = math.modf(GameUI:GetFrameRate())
  return fps
end

function clearReportData()
  closePlayingReportScheduler()
  setEntranceLocked(false)
  setReportRoomDescCache(nil)
  setGameActiveTime(0)
  setGameStartTime(0)
  clearReportStatus()
  setReportGameSessionId("")
  _reportData.curWorldId = 0
end

function convertRoomCause(cause)
  local text = ""
  local msgId = 0
  if cause == 0 then
    if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
      text = GetS("134")
      msgId = 134
    elseif kickertype == 99 then
      text = GetS("9679")
      msgId = 9679
    else
      text = GetS("9686", GetS(WorldAuthorityConfig.PlayerString[kickertype]))
      msgId = 9686
    end
  elseif cause == 1 then
    text = GetS("135")
    msgId = 135
  elseif cause == 2 then
    text = GetS("136")
    msgId = 136
  elseif cause == 4 then
    text = GetS("566")
    msgId = 566
  elseif cause == 5 then
    text = GetS("1507")
    msgId = 1507
  elseif cause == 6 then
    text = GetS("8033")
    msgId = 8033
  elseif cause == 99 then
    text = GetS("137")
    msgId = 137
  elseif CloudRoomEntranceCtrl.isCloudArchive == true then
    if cause == 2000 then
      text = GetS("55187") .. "(" .. tostring(cause) .. ")"
      msgId = 55187
    else
      text = GetS("16165") .. "(" .. tostring(cause) .. ")"
      msgId = 16165
    end
  else
    text = GetS("135") .. "(" .. tostring(cause) .. ")"
    msgId = 135
  end
  return msgId, text
end

function openPlayingReportScheduler()
  closePlayingReportScheduler()
  local scheduler = GetInst("MiniUIScheduler")
  local repeatTimes = 4294967294
  _reportData.totalFps = getReportFps()
  _reportData.totalCollect = 1
  _reportData.AverageFpsTimer = scheduler:regGloabel(function()
    _reportData.totalFps = _reportData.totalFps + getReportFps()
    _reportData.totalCollect = _reportData.totalCollect + 1
  end, 1, repeatTimes, nil, false)
  local interval = 10
  _reportData.HeartBeatKey = scheduler:regGloabel(function()
    ReportGameHeartBeat_Interval()
  end, interval, repeatTimes, 0.1, false)
  LogGameEvent("[openPlayingReportScheduler]\229\144\175\229\138\168\229\174\154\230\151\182\229\153\168")
end

function closePlayingReportScheduler()
  local scheduler = GetInst("MiniUIScheduler")
  if _reportData.HeartBeatKey then
    LogGameEvent("[closePlayingReportScheduler]\229\129\156\230\173\162\229\191\131\232\183\179\229\174\154\230\151\182\229\153\168")
    scheduler:unreg(_reportData.HeartBeatKey)
    _reportData.HeartBeatKey = nil
  end
  if _reportData.AverageFpsTimer then
    LogGameEvent("[closePlayingReportScheduler]\229\129\156\230\173\162FPS\231\187\159\232\174\161\229\174\154\230\151\182\229\153\168")
    scheduler:unreg(_reportData.AverageFpsTimer)
    _reportData.AverageFpsTimer = nil
  end
end

function reportEnterRoomInfo(sceneId, cardId, compId)
  local sceneIdStr = tostring(sceneId)
  if sceneIdStr == "10" or sceneIdStr == "1004" or sceneIdStr == "48" and compId == "Multiplayer" and sceneIdStr == "10001" then
    local cid = getReportGameCid()
    local roomCahce = AllRoomManager:GetMapTypeRoomCache("RoomFrame")
    local request_id = gen_gid()
    if roomCahce then
      DebugRoomPrint("\229\138\160\229\133\165\230\136\191\233\151\180\227\128\139\227\128\139request_id=", request_id, ",cid=", cid)
      roomCahce:RecordRecentRoomInfo(request_id, {cid}, {
        sceneId = sceneId,
        cardId = cardId,
        compId = compId,
        isInGame = true
      }, true)
    end
  elseif sceneIdStr == "13" or sceneIdStr == "1302" then
    LogGameEvent("\228\184\138\230\138\165room_check \229\136\155\229\187\186\230\136\191\233\151\180")
  end
end

function reportEnterGuideMap(eventCode, runnintParams)
  local cid = getReportGameCid()
  local gameSessionId = getReportGameSessionId()
  local now_ping
  if GameInfoCtrl then
    now_ping = GameInfoCtrl:GetLastPing()
  end
  now_ping = now_ping or AccountManager:getSelfPing()
  if GetInst("MiniUIGuideMgr"):GetEnterFromV3Maptype() then
    local eveTable = deep_copy_table(GetInst("MiniUIGuideMgr"):GetReportTable())
    eveTable.standby1 = deep_copy_table(runnintParams)
    eveTable.standby1.game_session_id = gameSessionId
    eveTable.standby1.ping = now_ping
    eveTable.cid = cid
    standReportEventWithLog(3910, "NEW_PLAYER_CONTENT", "prefer_label", eventCode, eveTable)
    return true
  elseif GetInst("MiniUIGuideMgr"):GetEnterFromV2Maptype() then
    local eveTable = {}
    eveTable.standby1 = deep_copy_table(runnintParams)
    eveTable.standby1.game_session_id = gameSessionId
    eveTable.standby1.ping = now_ping
    eveTable.cid = cid
    standReportEventWithLog(3910, "NEW_GUIDE_CREATE_WORLD", "popup", eventCode, eveTable)
    return true
  elseif GetInst("MiniUIGuideMgr"):GetEnterFromMapPopup() then
    local eveTable = {}
    eveTable.standby1 = deep_copy_table(runnintParams)
    eveTable.standby1.game_session_id = gameSessionId
    eveTable.standby1.ping = now_ping
    eveTable.cid = cid
    standReportEventWithLog(3910, "NEW_PLAYER_MAP", "prefer_label", eventCode, eveTable)
    return true
  elseif GetInst("MiniUIGuideMgr"):GetEnterFromCreateRole() then
    local eveTable = {}
    eveTable.standby1 = deep_copy_table(runnintParams)
    eveTable.standby1.game_session_id = gameSessionId
    eveTable.standby1.ping = now_ping
    eveTable.cid = cid
    standReportEventWithLog(3910, "NEW_GUIDE_ROLE_PAGE", "GuideQuestion", eventCode, eveTable)
    return true
  end
  return false
end
