local RoomMatchingManager = ClassEx("RoomMatchingManager")
local instance

function RoomMatchingManager:GetInst()
  instance = instance or ClassList.RoomMatchingManager:instance()
  return instance
end

function RoomMatchingManager:Init()
  self.DEFINE_DEFAULT_LIMIT_TIME = 3
  self.m_beginTime = 0
  self.m_limitTime = self.DEFINE_DEFAULT_LIMIT_TIME
  self.m_roomDescs = {}
  self.m_randSlotBad = {sc = 0}
  self.m_randSlotGood = {sc = 0}
  self.m_isMatching = false
  self.m_curMatchRoom = nil
  self.m_matchMapOwid = nil
  self.m_reportInfo = nil
  self.m_failCallback = nil
  self.FAIL_RESAON_IN_GAME = 1
  self.FAIL_RESAON_MATCHING = 2
  self.FAIL_RESAON_OVERTIME = 3
  self.FAIL_RESAON_LOADINGFRAME = 4
  self.FAIL_RESAON_ALL_FAIL = 5
  self.FAIL_RESAON_OTHER = 6
  self.needMatchAll = false
end

function RoomMatchingManager:StartMatch(roomDescs, mapowid, timeLimit, failCallback, reportInfo)
  failCallback = failCallback or function()
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    self:StopMatch()
    failCallback(self.FAIL_RESAON_IN_GAME)
    return
  end
  if getglobal("LoadingFrame"):IsShown() then
    self:StopMatch()
    self:FailCallback(self.FAIL_RESAON_LOADINGFRAME)
    return
  end
  if self.nst_sw == nil then
    self.nst_sw = true
  end
  if self.m_isMatching and self:IsOverTime() then
    self:StopMatch()
  end
  self.m_limitTime = timeLimit or self.DEFINE_DEFAULT_LIMIT_TIME
  self.m_beginTime = os.time()
  self.m_roomDescs = roomDescs or {}
  self.m_randSlotBad = {sc = 0}
  self.m_randSlotGood = {sc = 0}
  self.m_curMatchRoom = nil
  self.m_failedResult = {}
  local prinum = 1
  for index, roomDesc in ipairs(self.m_roomDescs) do
    local freePlayerCount = 0
    if roomDesc.nplayers and roomDesc.maxplayers then
      freePlayerCount = roomDesc.maxplayers - roomDesc.nplayers
    elseif roomDesc.player_max then
      local playercount = roomDesc.player_count or 0
      freePlayerCount = roomDesc.player_max - playercount
    else
      freePlayerCount = 0
    end
    if 0 < freePlayerCount then
      if roomDesc._hrl_room_pri_ then
        table.insert(self.m_randSlotGood, prinum, {pf = freePlayerCount, idx = index})
        self.m_randSlotGood.sc = self.m_randSlotGood.sc + freePlayerCount
        prinum = prinum + 1
      elseif roomDesc.lastPing and roomDesc.lastPing > 300 then
        table.insert(self.m_randSlotBad, {pf = freePlayerCount, idx = index})
        self.m_randSlotBad.sc = self.m_randSlotBad.sc + freePlayerCount
      else
        table.insert(self.m_randSlotGood, {pf = freePlayerCount, idx = index})
        self.m_randSlotGood.sc = self.m_randSlotGood.sc + freePlayerCount
      end
    end
  end
  self.m_isMatching = true
  self.m_failCallback = failCallback
  self.m_matchMapOwid = mapowid
  self.m_reportInfo = reportInfo
  local roomDesc, roomIdx = self:PopOneRoomDesc()
  if roomDesc then
    self:MatchOne({tipShowed = false}, roomDesc, roomIdx)
  else
    self:StopMatch()
    ShowLoadLoopFrame(false)
    if self.m_matchMapOwid then
      ShowOneKeyFailedByMapID(self.m_matchMapOwid, GetS(26000))
    else
      ShowGameTips(GetS(26000), 3)
    end
    self:FailCallback(self.FAIL_RESAON_ALL_FAIL)
  end
end

function RoomMatchingManager:PopOneRoomDesc()
  local roomDesc
  local roomIdx = 1
  local tmp
  if #self.m_randSlotGood > 0 then
    tmp = self.m_randSlotGood
  elseif 0 < #self.m_randSlotBad then
    tmp = self.m_randSlotBad
  end
  if tmp then
    local pos = 1
    if self.nst_sw and not self.m_roomDescs[tmp[1].idx]._hrl_room_pri_ then
      pos = math.random(1, tmp.sc)
    end
    for index, value in ipairs(tmp) do
      pos = pos - value.pf
      if pos <= 0 or index == #tmp then
        roomIdx = value.idx
        roomDesc = self.m_roomDescs[roomIdx]
        tmp.sc = tmp.sc - value.pf
        if 0 >= tmp.sc then
          tmp.sc = 1
        end
        table.remove(tmp, index)
        break
      end
    end
  end
  return roomDesc, roomIdx
end

function RoomMatchingManager:MatchOne(funcMatchs, roomDesc, roomIdx)
  if self.m_isMatching then
    SetMiniWorksOneKeyEnterRoomState(2)
    if roomDesc then
      self.m_curMatchRoom = roomDesc
      local cbRoomKey = roomDesc._k_ or roomDesc.owneruin
      
      local function failCallBack(rmk, stop, igTip)
        funcMatchs.tipShowed = funcMatchs.tipShowed or self:RoomEnterFailed(rmk, stop, igTip)
      end
      
      ShowLoadLoopFrame(true, "RoomMatchingManager:MatchOne")
      local reportSlot = self.m_reportInfo and self.m_reportInfo.reportSlot and self.m_reportInfo.reportSlot or roomIdx
      AllRoomManager:EnterRoomByData(reportSlot, true, roomDesc._hrl_room_type_, roomDesc, true, failCallBack)
    end
  end
end

function RoomMatchingManager:StopMatch(closeTip, force)
  if self.m_reportInfo and (not force or #self.m_failedResult > 0) then
    local eventTb = {
      standby1 = table.concat(self.m_failedResult, ","),
      standby2 = #self.m_failedResult,
      standby3 = force and 1 or 0
    }
    standReportEvent(self.m_reportInfo.sID, self.m_reportInfo.cID, self.m_reportInfo.oID, "game_join_failed_2", eventTb)
    inGameReportMgr:GetInst():endReportScheduler()
    GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eCid_forCrashReport)
  end
  self.m_isMatching = false
  self.m_roomDescs = {}
  self.m_randSlotBad = {sc = 0}
  self.m_randSlotGood = {sc = 0}
  self.m_reportInfo = nil
  self.m_failedResult = {}
  if closeTip then
    GetInst("UIManager"):Close("SimpleMapDown")
  end
  if force and GetInst("UIManager"):GetCtrl("RoomMatch") then
    GetInst("UIManager"):GetCtrl("RoomMatch"):StopMatch()
  end
end

function RoomMatchingManager:IsOverTime()
  local curtime = os.time()
  return curtime - self.m_beginTime >= self.m_limitTime
end

function RoomMatchingManager:RoomEnterFailed(roomKey, stopMatch, ignoreTip, failedCode)
  if ClientCurGame and ClientCurGame:isInGame() then
    self:StopMatch()
    self:FailCallback(self.FAIL_RESAON_IN_GAME)
    return false
  end
  if getglobal("LoadingFrame"):IsShown() then
    self:StopMatch()
    self:FailCallback(self.FAIL_RESAON_LOADINGFRAME)
    return false
  end
  local catchFailedCode = false
  local curMathInfo = self.m_curMatchRoom
  roomKey = not curMathInfo or roomKey or curMathInfo._k_ or curMathInfo.owneruin
  local funcMatchs = {tipShowed = false}
  local isDoNextMatch = false
  if self.m_isMatching and curMathInfo and roomKey == (curMathInfo._k_ or curMathInfo.owneruin) then
    local roomDesc, roomIdx = self:PopOneRoomDesc()
    if failedCode then
      table.insert(self.m_failedResult, failedCode)
      catchFailedCode = true
    end
    if self:IsOverTime() or stopMatch or roomDesc == nil then
      self:StopMatch()
      ShowLoadLoopFrame(false)
      if not ignoreTip then
        if self.m_matchMapOwid then
          ShowOneKeyFailedByMapID(self.m_matchMapOwid, GetS(26000))
        else
          ShowGameTips(GetS(26000), 3)
        end
        funcMatchs.tipShowed = true
      end
      if roomDesc == nil then
        self:FailCallback(self.FAIL_RESAON_ALL_FAIL)
      elseif self:IsOverTime() then
        self:FailCallback(self.FAIL_RESAON_OVERTIME)
      elseif stopMatch then
        self:FailCallback(self.FAIL_RESAON_OTHER)
      end
    else
      self:MatchOne({tipShowed = false}, roomDesc, roomIdx)
      isDoNextMatch = true
    end
  elseif stopMatch then
    self:StopMatch()
    self:FailCallback(self.FAIL_RESAON_OTHER)
    return false
  end
  return funcMatchs.tipShowed or isDoNextMatch, isDoNextMatch and not funcMatchs.tipShowed, catchFailedCode
end

function RoomMatchingManager:FailCallback(reason)
  if self.m_failCallback and type(self.m_failCallback) == "function" then
    self.m_failCallback(reason)
  end
end
