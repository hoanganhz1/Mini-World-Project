standReportGameParam = nil
standReportJoinParam = nil

function ReportGameLoadNativeCall(cid, bolReport)
  if bolReport == nil then
    return
  end
  GetInst("ReportGameDataManager"):SetGameLoadType(GetInst("ReportGameDataManager"):GetGameLoadTypeDefine().gameCreate)
  GetInst("ReportGameDataManager"):SetStartLoadTime(os.time())
  GetInst("ReportGameDataManager"):SetCId(cid)
  local develop = GetInst("ReportGameDataManager"):GetCurWorldRptDev(cid)
  local createOrJoin = 1
  local netType = GetInst("ReportGameDataManager"):GetGameNetType()
  if netType == nil then
    if AccountManager:getMultiPlayer() == 0 then
      netType = "1"
    elseif IsArchiveMapCollaborationMode() then
      netType = "3"
    else
      netType = "2"
    end
  end
  local roomType = 0
  if GetInst("ReportGameDataManager"):GetRoomType() ~= nil then
    roomType = GetInst("ReportGameDataManager"):GetRoomType()
  else
    if GetClientInfo():isMobile() then
      roomType = 2
    end
    if GetClientInfo():isPC() then
      roomType = 3
    end
  end
  local standby1 = develop .. "#" .. createOrJoin .. "#" .. netType .. "#" .. roomType
  GetInst("ReportGameDataManager"):SetGameLoadParamStandby1(standby1)
  local mapMode = GetInst("ReportGameDataManager"):GetGameMapMode()
  if mapMode == nil then
    mapMode = GetInst("ReportGameDataManager"):GetGameMode().mapMode
  end
  local worldDesc
  if mapMode == "null" and cid then
    worldDesc = AccountManager:findWorldDesc(tonumber(cid))
    if worldDesc then
      mapMode = worldDesc.worldtype
    end
  end
  local mapState = GetInst("ReportGameDataManager"):GetMapState(cid)
  local mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwn()
  if mapOwn == nil then
    mapOwn = GetInst("ReportGameDataManager"):GetGameOwn().mapOwn
    if worldDesc then
      mapOwn = isMapOwner(worldDesc)
    end
  end
  local standby2 = mapMode .. "#" .. mapState .. "#" .. mapOwn
  GetInst("ReportGameDataManager"):SetGameLoadParamStandby2(standby2)
  local tb = {}
  standReportGameParam = GetInst("ReportGameDataManager"):GetGameLoadParam() or {}
  if type(standReportGameParam) == "table" then
    tb = standReportGameParam
    if tb.sceneid == nil then
      tb.sceneid = ""
    end
    if tb.cardid == nil then
      tb.cardid = ""
    end
    if tb.compid == nil then
      tb.compid = ""
    end
  else
    standReportGameParam = {}
  end
  tb.cid = cid
  if IsGuideMap(cid) then
    tb.cid = GetOverseaGuideMapId()
  end
  if GetInst("ReportGameDataManager"):GetJoinSlot() ~= nil then
    tb.slot = GetInst("ReportGameDataManager"):GetJoinSlot()
  end
  standReportEvent(tb.sceneid, tb.cardid, tb.compid, "game_start", tb)
  ImmediateReportData()
end

function ReportGameQuitNativeCall()
end

function ReportGameJoinLoadCall(index, roomDesc, appendTb)
  GetInst("ReportGameDataManager"):SetGameLoadType(GetInst("ReportGameDataManager"):GetGameLoadTypeDefine().gameJoin)
  GetInst("ReportGameDataManager"):SetStartLoadTime(os.time())
  local cid
  local roomType = 0
  local roomID
  if GetInst("ReportGameDataManager"):GetRoomType() ~= nil then
    roomType = GetInst("ReportGameDataManager"):GetRoomType()
  end
  if GetInst("ReportGameDataManager"):GetCId() ~= nil then
    cid = GetInst("ReportGameDataManager"):GetCId()
  end
  if GetInst("ReportGameDataManager"):GetGameJoinParamStandby3() ~= nil then
    roomID = GetInst("ReportGameDataManager"):GetGameJoinParamStandby3()
  end
  local isP2pSingleRoom = false
  if roomDesc then
    if roomType == 0 then
      roomType = AllRoomManager:GetJoinRoomType(roomDesc)
    end
    local rpt = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
    if roomID == nil then
      roomID = rpt.standby2
      GetInst("ReportGameDataManager"):SetGameJoinParamStandby3(roomID)
    end
    if cid == nil then
      cid = tostring(rpt.cid or "0")
    end
    isP2pSingleRoom = RoomInteractiveData.RoomInfoMgr:parseRoomDescToShare(roomDesc).isP2pSingleRoom
  elseif appendTb then
    if appendTb.fromowid then
      cid = tostring(appendTb.fromowid) or "0"
    end
    if appendTb.room_id then
      roomType = 4
      roomID = appendTb.room_id
      GetInst("ReportGameDataManager"):SetGameJoinParamStandby3(roomID)
    end
  end
  if GetInst("ReportGameDataManager"):GetCId() == nil then
    GetInst("ReportGameDataManager"):SetCId(cid)
  end
  local develop = GetInst("ReportGameDataManager"):GetCurWorldRptDev(cid)
  local createOrJoin = GetInst("ReportGameDataManager"):GetGameLoadTypeDefine().gameJoin
  local netType = GetInst("ReportGameDataManager"):GetGameNetType()
  if isP2pSingleRoom then
    netType = GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singlePlayMode
  elseif netType == nil then
    if AccountManager:getMultiPlayer() == 0 then
      netType = GetInst("ReportGameDataManager"):GetGameNetTypeDefine().singleMode
    elseif IsArchiveMapCollaborationMode() then
      netType = GetInst("ReportGameDataManager"):GetGameNetTypeDefine().friendOnlineMode
    else
      netType = GetInst("ReportGameDataManager"):GetGameNetTypeDefine().onlineMode
    end
  end
  local standby1 = develop .. "#" .. createOrJoin .. "#" .. netType .. "#" .. roomType
  GetInst("ReportGameDataManager"):SetGameJoinParamStandby1(standby1)
  local mapMode = "null"
  local mapState = 2
  local mapOwn
  local ownUin = OWorldUtils:getUinFromOWID(cid or "0")
  if ownUin == AccountManager:getUin() then
    mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().myMap
  else
    mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().otherMap
  end
  threadpool:work(function()
    ReqMapInfo({cid}, function(maps)
      if maps and 0 < #maps then
        local map = maps[1]
        mapMode = map.worldtype
        local standby2 = mapMode .. "#" .. mapState .. "#" .. mapOwn
        GetInst("ReportGameDataManager"):SetGameJoinParamStandby2(standby2)
        if GetInst("ReportGameDataManager"):GetGameJoinParamStandby3() == nil then
          GetInst("ReportGameDataManager"):SetGameJoinParamStandby3(roomID)
        end
        local tb = {}
        standReportJoinParam = GetInst("ReportGameDataManager"):GetGameJoinParam() or {}
        if type(standReportJoinParam) == "table" then
          tb = standReportJoinParam
        else
          standReportJoinParam = {}
        end
        tb.cid = cid
        if "table" ~= type(appendTb) then
          appendTb = {}
        end
        for key, value in pairs(appendTb) do
          if key ~= "standby3" then
            tb[key] = value
          end
        end
        if GetInst("ReportGameDataManager"):GetJoinSlot() ~= nil then
          tb.slot = GetInst("ReportGameDataManager"):GetJoinSlot()
        end
        standReportEvent(GetInst("ReportGameDataManager"):GetGameJoinParam().sceneid, GetInst("ReportGameDataManager"):GetGameJoinParam().cardid, GetInst("ReportGameDataManager"):GetGameJoinParam().compid, "game_start", tb)
        ImmediateReportData()
      else
        if roomDesc and roomDesc.worldtype then
          mapMode = roomDesc.worldtype
        end
        local standby2 = mapMode .. "#" .. mapState .. "#" .. mapOwn
        GetInst("ReportGameDataManager"):SetGameJoinParamStandby2(standby2)
        if GetInst("ReportGameDataManager"):GetGameJoinParamStandby3() == nil then
          GetInst("ReportGameDataManager"):SetGameJoinParamStandby3(roomID)
        end
        local tb = {}
        standReportJoinParam = GetInst("ReportGameDataManager"):GetGameJoinParam() or {}
        if type(standReportJoinParam) == "table" then
          tb = standReportJoinParam
        else
          standReportJoinParam = {}
        end
        tb.cid = cid
        if "table" ~= type(appendTb) then
          appendTb = {}
        end
        for key, value in pairs(appendTb) do
          if key ~= "standby3" then
            tb[key] = value
          end
        end
        if GetInst("ReportGameDataManager"):GetJoinSlot() ~= nil then
          tb.slot = GetInst("ReportGameDataManager"):GetJoinSlot()
        end
        standReportEvent(GetInst("ReportGameDataManager"):GetGameJoinParam().sceneid, GetInst("ReportGameDataManager"):GetGameJoinParam().cardid, GetInst("ReportGameDataManager"):GetGameJoinParam().compid, "game_start", tb)
        ImmediateReportData()
      end
    end)
  end)
end

function ReportGameLoadFailedNativeCall(code)
end

function ReportGameHeartBeatCall()
  local tb = {}
  tb.cid = GetInst("ReportGameDataManager"):GetCId()
  if GetInst("ReportGameDataManager"):GetGameLoadType() == GetInst("ReportGameDataManager"):GetGameLoadTypeDefine().gameJoin then
    tb.standby2 = GetInst("ReportGameDataManager"):GetLastPing()
    tb.standby3 = GetInst("ReportGameDataManager"):GetGameJoinParamStandby3()
  end
  tb.standby1 = GetInst("ReportGameDataManager"):GetGameAverageFps()
  standReportEvent(GetInst("ReportGameDataManager"):GetGameDefine().heartbeatScene_id, GetInst("ReportGameDataManager"):GetGameDefine().heartbeatCard_id, GetInst("ReportGameDataManager"):GetGameDefine().heartbeatComp_id, "game_heartbeat", tb)
end

function ReportGameStartCall()
  local tb = {}
  tb.cid = GetInst("ReportGameDataManager"):GetCId()
  if IsGuideMap(cid) then
    tb.cid = tostring(GetOverseaGuideMapId())
  end
  if GetInst("ReportGameDataManager"):GetJoinSlot() ~= nil then
    tb.slot = GetInst("ReportGameDataManager"):GetJoinSlot()
  end
  if GetInst("ReportGameDataManager"):GetGameLoadType() == GetInst("ReportGameDataManager"):GetGameLoadTypeDefine().gameCreate then
    tb.standby1 = GetInst("ReportGameDataManager"):GetGameLoadParamStandby1()
    tb.standby2 = GetInst("ReportGameDataManager"):GetGameLoadParamStandby2()
    standReportEvent(GetInst("ReportGameDataManager"):GetGameLoadParam().sceneid, GetInst("ReportGameDataManager"):GetGameLoadParam().cardid, GetInst("ReportGameDataManager"):GetGameLoadParam().compid, "game_start_success", tb)
    GetInst("ReportGameDataManager"):NewGameRecordSwitchParam(GetInst("ReportGameDataManager"):GetGameLoadParam().sceneid, GetInst("ReportGameDataManager"):GetGameLoadParam().cardid, GetInst("ReportGameDataManager"):GetGameLoadParam().compid)
    GetInst("ReportGameDataManager"):ResetGameLoadParam()
  else
    tb.standby1 = GetInst("ReportGameDataManager"):GetGameJoinParamStandby1()
    tb.standby2 = GetInst("ReportGameDataManager"):GetGameJoinParamStandby2()
    tb.standby3 = GetInst("ReportGameDataManager"):GetGameJoinParamStandby3()
    standReportEvent(GetInst("ReportGameDataManager"):GetGameJoinParam().sceneid, GetInst("ReportGameDataManager"):GetGameJoinParam().cardid, GetInst("ReportGameDataManager"):GetGameJoinParam().compid, "game_start_success", tb)
    GetInst("ReportGameDataManager"):NewGameRecordSwitchParam(GetInst("ReportGameDataManager"):GetGameJoinParam().sceneid, GetInst("ReportGameDataManager"):GetGameJoinParam().cardid, GetInst("ReportGameDataManager"):GetGameJoinParam().compid)
    GetInst("ReportGameDataManager"):ResetGameJoinParam()
  end
  ImmediateReportData()
end

function GetNewGameReportHitABtest()
  return GetInst("ReportGameDataManager"):IsOpenNewGameReportFunc()
end

function SetNewGameReportSpecialParams(sceneid, cardid, compid)
  GetInst("ReportGameDataManager"):SetGameLoadSpecialParam(sceneid, cardid, compid)
end

function ReportGamSwitchCall()
  local tb = {}
  tb.cid = GetInst("ReportGameDataManager"):GetCId()
  tb.standby1 = GetInst("ReportGameDataManager"):GetGameSwitchParamStandby1()
  standReportEvent(GetInst("ReportGameDataManager"):GetGameRecordSwitchParam().sceneid, GetInst("ReportGameDataManager"):GetGameRecordSwitchParam().cardid, GetInst("ReportGameDataManager"):GetGameRecordSwitchParam().compid, "game_module_switch", tb)
  ImmediateReportData()
end

function GetNewGameRoomID()
  if GetInst("ReportGameDataManager"):GetGameLoadType() == GetInst("ReportGameDataManager"):GetGameLoadTypeDefine().gameCreate then
    return GetInst("ReportGameDataManager"):GetGameLoadParamStandby3()
  else
    return GetInst("ReportGameDataManager"):GetGameJoinParamStandby3()
  end
end

function GetNewGameLastPing()
  return GetInst("ReportGameDataManager"):GetLastPing()
end

function GetNewGameAverageFps()
  return GetInst("ReportGameDataManager"):GetGameAverageFps()
end

function ReportBeforeJoinFailedCall(failureReason)
  if GetInst("ReportGameDataManager"):GetBolBefJoining() then
    if failureReason then
      GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby2(failureReason)
    end
    local tb = {}
    tb = GetInst("ReportGameDataManager"):GetBefJoinFailedParam() or {}
    tb.cid = GetInst("ReportGameDataManager"):GetCId()
    tb.ctype = GetInst("ReportGameDataManager"):GetCtypeDefine().ctypeMap
    standReportEvent(GetInst("ReportGameDataManager"):GetGameJoinParam().sceneid, GetInst("ReportGameDataManager"):GetGameJoinParam().cardid, GetInst("ReportGameDataManager"):GetGameJoinParam().compid, "game_before_join_failed", tb)
    GetInst("ReportGameDataManager"):ReSetBefJoinFailedParam()
  end
end

function GetStandEnterRoomSceneID()
  return GetInst("ReportGameDataManager"):GetEnterRoomSceneID()
end

function ImmediateReportData()
  if ReportMgr and ReportMgr.sendStatistics then
    ReportMgr:sendStatistics()
  end
end
