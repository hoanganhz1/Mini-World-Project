local ReportGameDataManager = Class("ReportGameDataManager")
local instance

function ReportGameDataManager:GetInst()
  if instance == nil then
    instance = ClassList.ReportGameDataManager.instance()
  end
  return instance
end

function ReportGameDataManager:Init()
  self.standReportGameLoadParam = {}
  self.standRecordSwitchParam = {}
  self.gameSwitchParamStandby1 = "0"
  self.standReportExitReason = nil
  self.standReportJoinParam = {}
  self.standReportBefJoinFailedParam = {}
  self.standReportJoinFailedParam = {}
  self.standEnterRoomSceneID = nil
  self.startLoadTime = 0
  self.gameLoadType = 0
  self.lastPing = 0
  self.tblFpsRecord = {}
  self.define = {
    heartbeatScene_id = "1003",
    heartbeatCard_id = "GAME_HEART_BEAT",
    heartbeatComp_id = "heartactive"
  }
  self.defineNetType = {
    singleMode = 1,
    onlineMode = 2,
    friendOnlineMode = 3,
    singlePlayMode = 4
  }
  self.defineMapOwn = {myMap = "1", otherMap = "2"}
  self.defineGameChangeMode = {
    creativeToAdventure = "1",
    adventureToCreative = "2",
    developEditToPlay = "3",
    developPlayToEdit = "4",
    singleToPublic = "5",
    publicToSingle = "6"
  }
  self.defineCtype = {
    ctypeMap = "1",
    ctypeHomeLand = "2",
    ctypeInteract = "5",
    ctypeSpecial = "10"
  }
  self.defineGameLoadType = {gameCreate = "1", gameJoin = "2"}
  self.defineGameModeType = {
    adventureClassic = "0",
    createEdit = "1",
    adventrueLimit = "2",
    createToAdventrue = "3",
    developEdit = "4",
    developPlay = "5",
    adventureSenior = "6",
    vediotape = "9",
    homeland = "20"
  }
  self.defineGameJoinBeforeStage = {
    popupCancel = "1",
    isAuditAccount = "2",
    goFriendHomeLandFail = "3",
    dealRoomInfoFail = "4",
    requestJoinRoomFail = "5"
  }
end

function ReportGameDataManager:ResetGameLoadParam()
  local trace_id = self.standReportGameLoadParam.trace_id
  self.standReportGameLoadParam = {}
  self.standReportGameLoadParam.trace_id = trace_id
end

function ReportGameDataManager:NewGameLoadParam(sceneid, cardid, compid, trace_id, alg_inter, button_state, requestid)
  self.startLoadTime = 0
  self.standReportGameLoadParam = {}
  self.standReportGameLoadParam.sceneid = sceneid
  self.standReportGameLoadParam.cardid = cardid
  self.standReportGameLoadParam.compid = compid
  if trace_id then
    self.standReportGameLoadParam.trace_id = trace_id
  else
    self.standReportGameLoadParam.trace_id = ""
  end
  if alg_inter then
    self.standReportGameLoadParam.alg_inter = alg_inter
  end
  if button_state then
    self.standReportGameLoadParam.button_state = button_state
  end
  if requestid then
    self.standReportGameLoadParam.requestid = requestid
  end
  self.standReportGameLoadParam.ctype = self.defineCtype.ctypeMap
  self.mapMode = nil
  self.mapOwn = nil
  self.gameNetType = nil
  self.cid = nil
  self.slot = nil
end

function ReportGameDataManager:NewGameExitParam(sceneid, cardid, compid)
end

function ReportGameDataManager:SetGameLoadSpecialParam(sceneid, cardid, compid)
  self.standReportGameLoadParam.sceneid = sceneid
  self.standReportGameLoadParam.cardid = cardid
  self.standReportGameLoadParam.compid = compid
end

function ReportGameDataManager:SetExitReaseon(n)
  self.standReportExitReason = n
end

function ReportGameDataManager:GetExitReaseon()
  return self.standReportExitReason
end

function ReportGameDataManager:ResetGameJoinParam()
  local trace_id = self.standReportJoinParam.trace_id
  self.standReportJoinParam = {}
  self.standReportJoinParam.trace_id = trace_id
end

function ReportGameDataManager:NewGameJoinParam(sceneid, cardid, compid, trace_id, alg_inter, requestid, button_state, appendTb)
  self.startLoadTime = 0
  self.standReportJoinParam = {}
  self.standReportJoinParam.sceneid = sceneid
  self.standReportJoinParam.cardid = cardid
  self.standReportJoinParam.compid = compid
  if trace_id then
    self.standReportJoinParam.trace_id = trace_id
  else
    self.standReportJoinParam.trace_id = ""
  end
  if alg_inter then
    self.standReportJoinParam.alg_inter = alg_inter
  else
    self.standReportJoinParam.alg_inter = ""
  end
  if requestid then
    self.standReportJoinParam.requestid = requestid
  end
  if button_state then
    self.standReportJoinParam.button_state = button_state
  end
  if appendTb then
    if "table" ~= type(appendTb) then
      appendTb = {}
    end
    for key, value in pairs(appendTb) do
      self.standReportJoinParam[key] = value
    end
  end
  self.mapMode = nil
  self.mapOwn = nil
  self.gameNetType = nil
  self.roomType = nil
  self.cid = nil
  self.slot = nil
end

function ReportGameDataManager:SetGameLoadParamStandby1(standby1)
  self.standReportGameLoadParam.standby1 = standby1
end

function ReportGameDataManager:SetGameLoadParamStandby2(standby2)
  self.standReportGameLoadParam.standby2 = standby2
end

function ReportGameDataManager:SetGameLoadParamStandby3(standby3)
  self.standReportGameLoadParam.standby3 = standby3
end

function ReportGameDataManager:GetGameLoadParamStandby1()
  return self.standReportGameLoadParam.standby1
end

function ReportGameDataManager:GetGameLoadParamStandby2()
  return self.standReportGameLoadParam.standby2
end

function ReportGameDataManager:GetGameLoadParamStandby3()
  return self.standReportGameLoadParam.standby3
end

function ReportGameDataManager:SetGameJoinParamStandby1(standby1)
  self.standReportJoinParam.standby1 = standby1
end

function ReportGameDataManager:SetGameJoinParamStandby2(standby2)
  self.standReportJoinParam.standby2 = standby2
end

function ReportGameDataManager:SetGameJoinParamStandby3(standby3)
  self.standReportJoinParam.standby3 = standby3
end

function ReportGameDataManager:SetGameJoinParamStandby4(standby4)
  self.standReportJoinParam.standby4 = standby4
end

function ReportGameDataManager:GetGameJoinParamStandby1()
  return self.standReportJoinParam.standby1
end

function ReportGameDataManager:GetGameJoinParamStandby2()
  return self.standReportJoinParam.standby2
end

function ReportGameDataManager:GetGameJoinParamStandby3()
  return self.standReportJoinParam.standby3
end

function ReportGameDataManager:GetGameLoadParam()
  return self.standReportGameLoadParam
end

function ReportGameDataManager:GetGameJoinParam()
  return self.standReportJoinParam
end

function ReportGameDataManager:SetGameMapMode(n)
  if n == nil then
    self.mapMode = nil
  else
    self.mapMode = tostring(n)
  end
end

function ReportGameDataManager:GetGameMapMode()
  return self.mapMode
end

function ReportGameDataManager:SetGameMapOwn(n)
  if n == nil then
    self.mapOwn = nil
  else
    self.mapOwn = tostring(math.floor(n))
  end
end

function ReportGameDataManager:GetGameMapOwn()
  return self.mapOwn
end

function ReportGameDataManager:SetGameNetType(n)
  if n == nil then
    self.gameNetType = nil
  else
    self.gameNetType = tostring(math.floor(n))
  end
end

function ReportGameDataManager:GetGameNetType()
  return self.gameNetType
end

function ReportGameDataManager:SetRoomType(n)
  self.roomType = math.floor(n)
end

function ReportGameDataManager:GetRoomType()
  return self.roomType
end

function ReportGameDataManager:SetCId(n)
  if n == nil then
    return
  end
  self.cid = n
  if self:GetGameLoadType() == self.defineGameLoadType.gameCreate then
    if tonumber(self.cid) >= 99995428585472 and tonumber(self.cid) <= 99999723552768 then
      self.standReportGameLoadParam.ctype = self.defineCtype.ctypeHomeLand
    else
      self.standReportGameLoadParam.ctype = self.defineCtype.ctypeMap
    end
  elseif self:GetGameLoadType() == self.defineGameLoadType.gameJoin then
    if tonumber(self.cid) >= 99995428585472 and tonumber(self.cid) <= 99999723552768 then
      self.standReportJoinParam.ctype = self.defineCtype.ctypeHomeLand
    else
      self.standReportJoinParam.ctype = self.defineCtype.ctypeMap
    end
  end
end

function ReportGameDataManager:GetCId()
  return self.cid
end

function ReportGameDataManager:SetJoinSlot(n)
  self.slot = n
end

function ReportGameDataManager:GetJoinSlot()
  return self.slot
end

function ReportGameDataManager:SetStartLoadTime(n)
  self.startLoadTime = n
end

function ReportGameDataManager:GetStartLoadTime()
  return self.startLoadTime
end

function ReportGameDataManager:SetGameLoadType(n)
  self.gameLoadType = n
end

function ReportGameDataManager:GetGameLoadType()
  return self.gameLoadType
end

function ReportGameDataManager:GetGameDefine()
  return self.define
end

function ReportGameDataManager:GetGameNetTypeDefine()
  return self.defineNetType
end

function ReportGameDataManager:GetGameMapOwnDefine()
  return self.defineMapOwn
end

function ReportGameDataManager:GetGameChangeModeDefine()
  return self.defineGameChangeMode
end

function ReportGameDataManager:GetCtypeDefine()
  return self.defineCtype
end

function ReportGameDataManager:GetGameLoadTypeDefine()
  return self.defineGameLoadType
end

function ReportGameDataManager:GetDefineGameModeType()
  return self.defineGameModeType
end

function ReportGameDataManager:IsOpenNewGameReportFunc()
  local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
  if CltVersion and 70144 <= CltVersion then
    return GetInst("mainDataMgr"):CommonUinAbTestHit("exp_game_event01")
  else
    return false
  end
end

function ReportGameDataManager:GetCurWorldRptDev(cid)
  if not tonumber(cid) then
  elseif AccountManager:getMultiPlayer() ~= 0 then
  else
    local worldDesc = AccountManager:findWorldDesc(tonumber(cid))
    if not worldDesc then
    else
      local gameMode
      if WorldMgr and WorldMgr.getGameMode then
        gameMode = WorldMgr:getGameMode()
      else
        gameMode = worldDesc.worldtype
      end
      if gameMode ~= 4 and gameMode ~= 5 and gameMode ~= 1 then
      elseif worldDesc.realowneruin ~= AccountManager:getUin() then
      else
        return "1"
      end
    end
  end
  return "2"
end

function ReportGameDataManager:SetLastPing(n)
  self.lastPing = n
end

function ReportGameDataManager:GetLastPing()
  return self.lastPing
end

function ReportGameDataManager:ResetHeartbeatParams(bolStart)
  if self.schedulerHeartBeat ~= nil then
    GetInst("MiniUIScheduler"):unreg(self.schedulerHeartBeat)
  end
  self.schedulerHeartBeat = nil
  self.countTime = 0
  self.tblFpsRecord = {}
  self.lastPing = 0
  if bolStart == 1 then
    self.schedulerHeartBeat = GetInst("MiniUIScheduler"):regGloabel(function()
      self:UpdateTime()
    end, 1, nil, 0, false)
  end
end

function ReportGameDataManager:UpdateTime()
  table.insert(self.tblFpsRecord, GetClientInfo():getFps())
  if self.countTime % 90 == 0 then
    ReportGameHeartBeatCall()
  end
  self.countTime = self.countTime + 1
end

function ReportGameDataManager:GetGameAverageFps()
  local len = #self.tblFpsRecord
  if len == 0 then
    return GetClientInfo():getFps()
  end
  if len < 10 then
    for index, value in ipairs(self.tblFpsRecord) do
      return value
    end
  end
  local sum = 0
  local index = len - 10
  for i = index, len do
    sum = sum + self.tblFpsRecord[i]
  end
  self.tblFpsRecord = {}
  return math.floor(sum / 10)
end

function ReportGameDataManager:GetMapState(mapid)
  local worldDesc = AccountManager:findWorldDesc(mapid)
  local state = "0"
  if worldDesc then
    local isDownLoadMap = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldDesc)
    if isDownLoadMap then
      return 2
    end
    local open = worldDesc.open
    if open == 0 then
      state = "1"
    elseif open == 1 then
      state = "2"
    else
      state = "3"
    end
  end
  return state
end

function ReportGameDataManager:GetGameMode()
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return {mapMode = "null"}
  end
  local ret = {}
  local isok = pcall(function()
    if WorldMgr then
      pcall(function()
        mapMode = tostring(WorldMgr:getGameMode())
      end)
      ret = {mapMode = mapMode}
    end
  end)
  if not isok then
    print("GetGameMode pcall failed")
  end
  return ret
end

function ReportGameDataManager:GetGameOwn()
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return {
      mapOwn = self.defineMapOwn.myMap
    }
  end
  local ret = {}
  local isok = pcall(function()
    if WorldMgr then
      pcall(function()
        if WorldMgr:getRealOwnerUin() == AccountManager:getUin() then
          mapOwn = "1"
        else
          mapOwn = "2"
        end
      end)
      ret = {mapOwn = mapOwn}
    end
  end)
  if not isok then
    print("GetGameOwn pcall failed")
  end
  return ret
end

function ReportGameDataManager:NewGameRecordSwitchParam(sceneid, cardid, compid)
  self.standRecordSwitchParam = {}
  self.standRecordSwitchParam.sceneid = sceneid
  self.standRecordSwitchParam.cardid = cardid
  self.standRecordSwitchParam.compid = compid
end

function ReportGameDataManager:GetGameRecordSwitchParam()
  return self.standRecordSwitchParam
end

function ReportGameDataManager:SetGameSwitchParamStandby1(val)
  self.gameSwitchParamStandby1 = val
end

function ReportGameDataManager:GetGameSwitchParamStandby1()
  return self.gameSwitchParamStandby1
end

function ReportGameDataManager:SetBefJoinFailedParamStandby1(standby1)
  self.standReportBefJoinFailedParam.standby1 = standby1
end

function ReportGameDataManager:SetBefJoinFailedParamStandby2(standby2)
  self.standReportBefJoinFailedParam.standby2 = standby2
end

function ReportGameDataManager:SetBefJoinFailedParamStandby3(standby3)
  self.standReportBefJoinFailedParam.standby3 = standby3
end

function ReportGameDataManager:SetBefJoinFailedParamStandby4(standby4)
  self.standReportBefJoinFailedParam.standby4 = standby4
end

function ReportGameDataManager:SetBefJoinFailedParamStandby5(standby5)
  self.standReportBefJoinFailedParam.standby5 = standby5
end

function ReportGameDataManager:SetBefJoinFailedParamByRoomNums(maxnum, num)
  local max = maxnum or 0
  local n = num or 0
  self.standReportBefJoinFailedParam.standby6 = max .. "_" .. n
end

function ReportGameDataManager:ReSetBefJoinFailedParam(bolPrepareJoin)
  self.standReportBefJoinFailedParam = {}
  if bolPrepareJoin then
    self.standReportBefJoinFailedParam.bolPrepareJoin = bolPrepareJoin
  end
end

function ReportGameDataManager:GetBolBefJoining()
  local bolPrepareJoin = false
  if self.standReportBefJoinFailedParam and self.standReportBefJoinFailedParam.bolPrepareJoin then
    bolPrepareJoin = true
  end
  return bolPrepareJoin
end

function ReportGameDataManager:GetBefJoinFailedParam()
  return self.standReportBefJoinFailedParam
end

function ReportGameDataManager:GetGameJoinBeforeStageDefine()
  return self.defineGameJoinBeforeStage
end

function ReportGameDataManager:SetJoinFailedParam(cid, roomDesc, tb)
  local mapMode = "null"
  local mapState = 2
  local mapOwn
  local ownUin = OWorldUtils:getUinFromOWID(cid)
  if ownUin == AccountManager:getUin() then
    mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().myMap
  else
    mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().otherMap
  end
  if self.standReportJoinFailedParam == nil then
    self.standReportJoinFailedParam = {}
  end
  if roomDesc and roomDesc.worldtype then
    mapMode = roomDesc.worldtype
    self.standReportJoinFailedParam.standby2 = mapMode .. "#" .. mapState .. "#" .. mapOwn
    if self.standReportJoinFailedParam.standby3 == nil then
      local rpt = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
      local roomID = rpt.standby2
      self.standReportJoinFailedParam.standby3 = roomID
    end
    if self.standReportBefJoinFailedParam.standby4 == nil then
      local roomType = AllRoomManager:GetJoinRoomType(roomDesc)
      self.standReportJoinFailedParam.standby4 = roomType
    end
    local appendTb = GetInst("ReportGameDataManager"):GetJoinFailedParam()
    for key, value in pairs(appendTb) do
      tb[key] = value
    end
    standReportEvent(tb.sceneid or "", tb.cardid or "", tb.compid or "", "game_join_failed_1", tb)
    GetInst("ReportGameDataManager"):ReSetJoinFailedParam()
  else
    threadpool:work(function()
      ReqMapInfo({cid}, function(maps)
        if maps and 0 < #maps then
          local map = maps[1]
          mapMode = map.worldtype
        end
        self.standReportJoinFailedParam.standby2 = mapMode .. "#" .. mapState .. "#" .. mapOwn
        if self.standReportJoinFailedParam.standby3 == nil then
          local rpt = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
          local roomID = rpt.standby2
          self.standReportJoinFailedParam.standby3 = roomID
        end
        if self.standReportBefJoinFailedParam.standby4 == nil then
          local roomType = AllRoomManager:GetJoinRoomType(roomDesc)
          self.standReportJoinFailedParam.standby4 = roomType
        end
        local appendTb = GetInst("ReportGameDataManager"):GetJoinFailedParam()
        for key, value in pairs(appendTb) do
          tb[key] = value
        end
        standReportEvent(tb.sceneid or "", tb.cardid or "", tb.compid or "", "game_join_failed_1", tb)
        GetInst("ReportGameDataManager"):ReSetJoinFailedParam()
      end)
    end)
  end
end

function ReportGameDataManager:SetJoinFailedParamStandby3(standby3)
  if self.standReportJoinFailedParam == nil then
    self.standReportJoinFailedParam = {}
  end
  self.standReportJoinFailedParam.standby3 = standby3
end

function ReportGameDataManager:SetJoinFailedParamStandby4(standby4)
  if self.standReportJoinFailedParam == nil then
    self.standReportJoinFailedParam = {}
  end
  self.standReportJoinFailedParam.standby4 = standby4
end

function ReportGameDataManager:SetJoinFailedParamByFriendUin(fuin)
  if self.standReportJoinFailedParam == nil then
    self.standReportJoinFailedParam = {}
  end
  self.standReportJoinFailedParam.standby5 = fuin
end

function ReportGameDataManager:SetJoinFailedParamByRoomNums(maxnum, num)
  if self.standReportJoinFailedParam == nil then
    self.standReportJoinFailedParam = {}
  end
  local max = maxnum or 0
  local n = num or 0
  self.standReportJoinFailedParam.standby6 = max .. "_" .. n
end

function ReportGameDataManager:ReSetJoinFailedParam()
  self.standReportJoinFailedParam = nil
end

function ReportGameDataManager:GetJoinFailedParam()
  return self.standReportJoinFailedParam
end

function ReportGameDataManager:SetStandEnterRoomSceneID(s)
  self.standEnterRoomSceneID = s
end

function ReportGameDataManager:GetEnterRoomSceneID()
  if self.standEnterRoomSceneID == nil then
    self.standEnterRoomSceneID = ""
  end
  return self.standEnterRoomSceneID
end

function ReportGameDataManager:ReSetStandEnterRoomSceneID()
  self.standEnterRoomSceneID = ""
end
