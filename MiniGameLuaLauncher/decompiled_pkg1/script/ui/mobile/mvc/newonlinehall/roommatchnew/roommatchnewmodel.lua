local RoomMatchNewModel = Class("RoomMatchNewModel", ClassList.UIBaseModel)

function RoomMatchNewModel:Create(param)
  return ClassList.RoomMatchNewModel.new(param)
end

function RoomMatchNewModel:Init()
  self.m_defineStep = {
    baseStep = 0,
    requestRoomsPre = 1,
    requestRoomsEnd = 2,
    requestJoinRoom = 3
  }
  self.define.SORT_CS_FIX_VALUE = 0
  self.define.SORT_NOR_FIX_VALUE = 0
  self.define.SORT_CS_PING_VALUE = 80
  self.define.SORT_FP_SCALE = 10
  self.define.SORT_PING_SCALE = 0.1
  self.nst_sw = true
  self.m_tempNorRoomDesc = RoomDesc:new()
  self:Reset()
end

function RoomMatchNewModel:ClearCaches()
  self:SetRooms({})
  self:SetReqStep(self.m_defineStep.baseStep)
  self.m_requestGenid = ""
  self.m_normalRooms = {}
  self.m_cloudRooms = {}
  self.m_beginTime = 0
  self.m_roomDescs = {}
  self.m_randSlotBad = {sc = 0}
  self.m_randSlotGood = {sc = 0}
  self.m_curMathRoomDesc = nil
  self.m_failedCode = {}
  self.m_oriTotleNum = 0
  self.m_requestid = nil
  self.filterHostId = ""
  self.filterMapwid = ""
end

function RoomMatchNewModel:FuncHandler(obj, method, arg1, arg2)
  return function(...)
    return method(obj, arg1, arg2, ...)
  end
end

function RoomMatchNewModel:Reset()
  self:ClearCaches()
  self:SetIncomingParam({})
end

function RoomMatchNewModel:GetCostTime()
  if self.m_beginTime > 0 then
    return os.time() - self.m_beginTime
  else
    return 0
  end
end

function RoomMatchNewModel:IsOverTime()
  if self.m_beginTime > 0 then
    return os.time() - self.m_beginTime > self:GetTimeLimit(), self.m_requestGenid
  else
    return false, nil
  end
end

function RoomMatchNewModel:GetShowType()
  return self:GetIncomingParam().showType or 0
end

function RoomMatchNewModel:GetMapwid()
  return self:GetIncomingParam().mapwid or 0
end

function RoomMatchNewModel:GetDesc()
  return self:GetIncomingParam().desc or ""
end

function RoomMatchNewModel:GetMatchingType()
  local ret = self:GetIncomingParam().matchingType
  if "table" ~= type(ret) then
    ret = {}
  end
  return ret
end

function RoomMatchNewModel:GetRoomTypeCondition()
  local tab = self:GetIncomingParam().roomTypeCondition
  local ret = {}
  if "table" == type(tab) and next(tab) then
    for key, value in pairs(tab) do
      ret[value] = true
    end
  else
    setmetatable(ret, {
      __index = function()
        return true
      end
    })
  end
  return ret
end

function RoomMatchNewModel:GetTimeLimit()
  if self:GetIncomingParam().timeLimit and self:GetIncomingParam().timeLimit > 5 then
    return self:GetIncomingParam().timeLimit
  else
    return self.define.DEFINE_DEFAULT_LIMIT_TIME
  end
end

function RoomMatchNewModel:SetRooms(rooms)
  self.rooms = rooms or {}
end

function RoomMatchNewModel:IsGenidMatch(genkey)
  return #self.m_requestGenid > 0 and genkey == self.m_requestGenid
end

function RoomMatchNewModel:IsReqStep(step)
  return self.m_requestStep == step
end

function RoomMatchNewModel:SetReqStep(step)
  self.m_requestStep = step
end

function RoomMatchNewModel:StartMatch()
  self.m_requestGenid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.define.EVT_GEN_PREFIX)
  self:SetReqStep(self.m_defineStep.baseStep)
  self.m_beginTime = os.time()
  local genkey = self.m_requestGenid
  local usAiAPI = false
  self.filterHostId = self:GetIncomingParam().filterHostId and tostring(self:GetIncomingParam().filterHostId) or "0"
  self.filterMapwid = self:GetIncomingParam().filterMapwid and tostring(self:GetIncomingParam().filterMapwid) or "0"
  threadpool:work(self:FuncHandler(self, RoomMatchNewModel.RequestRooms, genkey, usAiAPI))
end

function RoomMatchNewModel:RequestRooms(genkey, usAiAPI)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.baseStep) then
    return
  end
  if self:GetMapwid() ~= 0 then
    self.filterMapwid = "0"
    if usAiAPI then
    else
      self:RequestMapRoom(self:GetMapwid(), genkey)
    end
  else
    self.filterHostId = "0"
    self:RequestRandomRoom(genkey)
  end
end

function RoomMatchNewModel:DoAllCloudModeMatch(genkey)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.baseStep) then
    return
  end
  self:SetReqStep(self.m_defineStep.requestRoomsPre)
  self:GetMatchingType().onlyCloud = nil
  self:GetIncomingParam().forceQuickUpCSRoom = true
  if ns_version and "number" == type(ns_version.allCloudABOneKeyRentTime) then
    local lastTime = ns_version.allCloudABOneKeyRentTime
    if lastTime < 5 then
      lastTime = 5
    end
    if lastTime > self:GetTimeLimit() then
      self:GetIncomingParam().timeLimit = lastTime
    end
  end
  self.m_requestid = ""
  local rooms = {}
  self:SetReqStep(self.m_defineStep.requestRoomsEnd)
  self:DoRoomMatchNew(rooms, genkey)
end

function RoomMatchNewModel:RequestAutoMatchRoomsAi(mapwid, genkey)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.baseStep) then
    return
  end
  self:SetReqStep(self.m_defineStep.requestRoomsPre)
  local rooms, prinum, requestid = GetInst("RoomService"):ReqAutoMatchRoomsAi(mapwid, false, {
    matchingType = self:GetMatchingType()
  })
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.requestRoomsPre) then
    return
  end
  self.m_requestid = requestid
  for index, roomDesc in ipairs(rooms) do
    roomDesc._hrl_room_pri_ = index <= prinum
  end
  self:SetReqStep(self.m_defineStep.requestRoomsEnd)
  self:DoRoomMatchNew(rooms, genkey)
end

function RoomMatchNewModel:RequestMapRoom(mapwid, genkey)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.baseStep) then
    return
  end
  self:SetReqStep(self.m_defineStep.requestRoomsPre)
  local rooms = self:GetIncomingParam().roomList or {}
  local prinum = 0
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.requestRoomsPre) then
    return
  end
  self.m_requestid = ""
  for index, roomDesc in ipairs(rooms) do
    roomDesc._hrl_room_pri_ = index <= prinum
  end
  self:SetReqStep(self.m_defineStep.requestRoomsEnd)
  self:DoRoomMatchNew(rooms, genkey)
end

function RoomMatchNewModel:RequestRandomRoom(genkey)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.baseStep) then
    return
  end
  self:SetReqStep(self.m_defineStep.requestRoomsPre)
  local rooms, prinum = GetInst("RoomService"):ReqRoomListSync(nil, nil, nil, false)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.requestRoomsPre) then
    return
  end
  for index, roomDesc in ipairs(rooms) do
    roomDesc._hrl_room_pri_ = index <= prinum
  end
  self:SetReqStep(self.m_defineStep.requestRoomsEnd)
  self:DoRoomMatchNew(rooms, genkey)
end

function RoomMatchNewModel:DoRoomMatchNew(rooms, genkey)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.requestRoomsEnd) then
    return
  end
  local filterCaches, oriTotalNum, reportFilterReason = AllRoomManager:GetAutoMatchRoomDescsB(rooms, self:GetRoomTypeCondition())
  self.m_oriTotleNum = oriTotalNum
  if #filterCaches == 0 then
    self.m_failedCode = reportFilterReason
  end
  self:SetReqStep(self.m_defineStep.requestJoinRoom)
  self.m_roomDescs = filterCaches or {}
  self.m_randSlotGood = {sc = 0}
  self.m_randSlotBad = {sc = 0}
  local prinum = 1
  for index, roomDesc in ipairs(self.m_roomDescs) do
    local freePlayerCount = 0
    if roomDesc.nplayers and roomDesc.maxplayers then
      freePlayerCount = roomDesc.maxplayers - roomDesc.nplayers
    elseif roomDesc.player_max then
      local playercount = roomDesc.player_count or 0
      freePlayerCount = roomDesc.player_max - playercount
    elseif roomDesc.room_cap then
      local playercount = roomDesc.player_num or 0
      freePlayerCount = roomDesc.room_cap - playercount
    else
      freePlayerCount = 0
    end
    if roomDesc._hrl_room_pri_ then
      table.insert(self.m_randSlotGood, prinum, {pf = freePlayerCount, idx = index})
      self.m_randSlotGood.sc = self.m_randSlotGood.sc + freePlayerCount
      prinum = prinum + 1
    else
      table.insert(self.m_randSlotBad, {pf = freePlayerCount, idx = index})
      self.m_randSlotBad.sc = self.m_randSlotBad.sc + freePlayerCount
    end
  end
  self:MatchNext(genkey)
end

function RoomMatchNewModel:PopOneRoomDescB(roomDescs, randSlotGood, randSlotBad)
  local roomDesc, tmp
  if 0 < #randSlotGood then
    tmp = randSlotGood
  elseif 0 < #randSlotBad then
    tmp = randSlotBad
  end
  if tmp then
    local pos = 1
    if 0 < tmp.sc and not self.m_roomDescs[tmp[1].idx]._hrl_room_pri_ then
      pos = math.random(1, tmp.sc)
    end
    for index, value in ipairs(tmp) do
      pos = pos - value.pf
      if pos <= 0 or index == #tmp then
        roomDesc = roomDescs[value.idx]
        tmp.sc = tmp.sc - value.pf
        if 0 >= tmp.sc then
          tmp.sc = 1
        end
        table.remove(tmp, index)
        break
      end
    end
  end
  return roomDesc
end

function RoomMatchNewModel:CheckIsFilter(roomDesc)
  if roomDesc then
    local roomType = GetInst("RoomService"):GetRoomType(roomDesc)
    if AllRoomManager.RoomType.Normal == roomType then
      return tostring(roomDesc.map_type) == self.filterMapwid or tostring(roomDesc.owneruin) == self.filterHostId
    elseif AllRoomManager.RoomType.CloudServer == roomType then
      return tostring(roomDesc.fromowid or roomDesc.wid) == self.filterMapwid or tostring(roomDesc._k_) == self.filterHostId
    elseif AllRoomManager.RoomType.QuickupCloudServer == roomType then
      return tostring(roomDesc.aid) == self.filterMapwid
    else
      return true
    end
  end
  return true
end

function RoomMatchNewModel:MatchNext(genkey)
  if not self:IsGenidMatch(genkey) then
    return
  end
  if not self:IsReqStep(self.m_defineStep.requestJoinRoom) then
    return
  end
  local roomDesc
  roomDesc = self:PopOneRoomDescB(self.m_roomDescs, self.m_randSlotGood, self.m_randSlotBad)
  if roomDesc then
    if self:CheckIsFilter(roomDesc) then
      table.insert(self.m_failedCode, -3)
      self:MatchNext(genkey)
    elseif not self:RequestMatchJoinRoom(roomDesc, genkey) then
      self:MatchNext(genkey)
    end
  else
    self:MatchOver(genkey, false)
  end
end

function RoomMatchNewModel:MatchOver(genkey, result)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.requestJoinRoom) then
    return
  end
  GetInst("UIManager"):GetCtrl("RoomMatchNew"):StopMatch(genkey, result)
end

function RoomMatchNewModel:StopMatch(genkey, force)
  if not self:IsGenidMatch(genkey) and not force then
    return false, {}
  end
  local rptInfos = {}
  local requestid = self.m_requestid
  rptInfos.totleNum = self.m_oriTotleNum
  rptInfos.descNum = #self.m_roomDescs
  rptInfos.failedCode = self.m_failedCode or {}
  rptInfos.reqStep = self.m_requestStep
  rptInfos.lastTime = self:GetTimeLimit() - self:GetCostTime()
  self:ClearCaches()
  return true, rptInfos, requestid
end

function RoomMatchNewModel:RequestMatchJoinRoom(roomDesc, genkey)
  self.m_curMathRoomDesc = roomDesc
  if roomDesc == nil then
  else
    repeat
      local roomName = roomDesc.roomname or roomDesc.room_name or ""
      setCurInRoomName(roomName)
      if AllRoomManager.RoomType.Normal == GetInst("RoomService"):GetRoomType(roomDesc) then
        if roomDesc.password and roomDesc.password ~= "" then
        else
          local cantrace = GetIWorldConfig():getGameData("cantrace")
          AllRoomManager:CpRoomDesc(roomDesc, self.m_tempNorRoomDesc)
          if not AccountManager:requestConnectWorldByDesc(self.m_tempNorRoomDesc, "", cantrace, false, genkey) then
            table.insert(self.m_failedCode, -10)
          else
            NewBattlePassEventOnTrigger("mulgame")
            elseif AllRoomManager.RoomType.CloudServer == GetInst("RoomService"):GetRoomType(roomDesc) then
              if not self:EnterCloudRoomByInfo(roomDesc, genkey) then
                table.insert(self.m_failedCode, -20)
                break -- pseudo-goto
              end
            else
              if true then
                if AllRoomManager.RoomType.QuickupCloudServer == GetInst("RoomService"):GetRoomType(roomDesc) then
                  do
                    local thisSelf = self
                    local reportGameJoinParam = self:GetIncomingParam().reportGameJoinParam
                    local ret, _, failedCode = GetInst("RoomService"):ReqJoinDesQuickupCSRoom(roomDesc.roomid, {
                      showLoadLoop = false,
                      requestid = self.m_requestid,
                      mustNopwd = true,
                      successCall = function()
                        thisSelf:MatchOver(genkey, true)
                      end,
                      scene = reportGameJoinParam.sceneid,
                      appid = enum_appid.Mini
                    })
                    if not ret then
                      table.insert(self.m_failedCode, failedCode)
                      break -- pseudo-goto
                    end
                  end
                  else
                    break -- pseudo-goto
                  end
                  return true
                end
            end
          end
        end
    until true
  end
  return false
end

function RoomMatchNewModel:EnterCloudRoomByInfo(roomDesc, genkey)
  while true do
    local rent_server = GetRentServerByCountryCode()
    if not rent_server then
      break
    end
    if roomDesc.map_passcard_et and roomDesc.map_passcard_et > 0 and roomDesc.map_passcard_et < getServerTime() then
      break
    end
    if not roomDesc.wid or roomDesc.wid == 0 then
      break
    end
    if IsCSRoomViolation(roomDesc.open_svr) then
      break
    end
    if roomDesc.stat == 0 then
      break
    elseif roomDesc.maintain == 1 then
      break
    end
    local myVer = math.floor(GetClientInfo():clientVersion() / 256)
    local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomDesc.ver) / 256)
    if myVer ~= roomVer then
      break
    end
    local password = ""
    if roomDesc.password then
      if roomDesc.password == 1 then
        break
      else
        password = roomDesc.password
      end
    end
    local serverid = roomDesc._k_
    local genkey = genkey
    local uin, roomid = getRoomUinAndRoomID(serverid)
    local url = rent_server .. "/miniw/rent_server?act=enter_room&room_uin=" .. uin .. "&room_id=" .. roomid .. "&password=" .. password .. "&" .. http_getS1Map()
    if IsOverseasVer() or isAbroadEvn() then
      url = url .. "&ext=1"
    end
    local userdata = {
      key = serverid,
      roomDesc = roomDesc,
      password = password
    }
    GetClientInfo():clickCopy(url)
    
    local function callback(ret, userdata)
      self:RespRoomCloudServerEnterRoom(ret, userdata, genkey)
    end
    
    ns_http.func.rpc(url, callback, userdata, nil, true)
    RentPermitCtrl:SetRentRoomInfo(roomDesc)
    do return true end
    break
  end
  return false
end

function RoomMatchNewModel:RespRoomCloudServerEnterRoom(result, userdata, genkey)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.requestJoinRoom) then
    return
  end
  do
    local roomDesc = userdata.roomDesc
    if not (result and result.ret) or result.ret ~= 0 then
    else
      local auth = result.room_auth == nil and "" or result.room_auth
      AccountManager:setCloudServerAuth(auth)
      if not roomDesc or not result.runtime then
      else
        roomDesc.ip = result.room_info.ip
        roomDesc.port = result.runtime.port or 0
        roomDesc.player_count = result.runtime.player_count
        if roomDesc.port == 0 then
        else
          if (roomDesc.roomMods == nil or roomDesc.roomMods == "") and result.room_info.roomMods then
            roomDesc.roomMods = result.room_info.roomMods
            print("RespCloudServerEnterRoom roomMods:", roomDesc.roomMods)
          end
          if (roomDesc.roomUILibs == nil or roomDesc.roomUILibs == "") and result.room_info.roomUILibs then
            roomDesc.roomUILibs = result.room_info.roomUILibs
          end
          if (roomDesc.roomAudioConfig == nil or roomDesc.roomAudioConfig == "") and result.room_info.roomAudioConfig then
            roomDesc.roomAudioConfig = result.room_info.roomAudioConfig
          end
          AccountManager:addRentHostAddress(userdata.key, roomDesc.ip, roomDesc.port)
          SetCloudRoomModInfo(roomDesc)
          local player_max = result.runtime and result.runtime.player_max and result.runtime.player_max or 40
          if not AccountManager:requestConnectRentWorld(result.room_info.room_uin, userdata.password, 0, player_max, 0, userdata.key, genkey) then
          else
            NewBattlePassEventOnTrigger("mulgame")
            return
          end
        end
      end
    end
  end
  table.insert(self.m_failedCode, result and result.ret and result.ret or -1)
  self:MatchNext(genkey)
end

function RoomMatchNewModel:HandleRSRentConnect(result, detailreason, genkey)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.requestJoinRoom) then
    return
  end
  table.insert(self.m_failedCode, result)
  if result == 9 then
    EnterWorld_ExtraSet(detailreason)
    if AccountManager:requestJoinRentWorld(0, detailreason) then
      local uin, roomid = getRoomUinAndRoomID(detailreason)
      GetGameInfo():SetCurrentRentRoomId(roomid)
      GetGameInfo():SetCurrentRentRoomUin(uin)
      if self.m_requestid and ReportMgr and ReportMgr.setExpInfo then
        ReportMgr:setExpInfo(nil, nil, self.m_requestid)
      end
      local roomDesc = self.m_curMathRoomDesc
      if roomDesc and GetInst("RoomService"):GetRoomType(roomDesc) == AllRoomManager.RoomType.CloudServer then
        RecentlyCSRoom:UpdateRoomInfo(roomDesc.fromowid, roomDesc.thumbnail, roomDesc.room_name, uin, roomid)
        if roomDesc.fromowid then
          DeveloperFromOwid = roomDesc.fromowid
          g_ScreenshotShareRoomDesc = roomDesc
        end
        local gamelabel = AllRoomManager:GetRoomLabel(roomDesc.label, roomDesc.worldtype)
        RoomInteractiveData.curMapwid = roomDesc.fromowid
        RoomInteractiveData.connect_mode = roomDesc.connect_mode
        RoomInteractiveData.curRoomName = roomDesc.room_name
        RoomInteractiveData.cur_gameLabel = gamelabel
        local statisticsParam = GetRoomParamByRoomDesc(roomDesc)
        StatisticsTools:joinRoom(false, gamelabel, SAID_JoinRoomEx, statisticsParam.roomID, statisticsParam.roomType, statisticsParam.roomOwnner)
        ns_ma.ma_play_map_set_enter({
          where = "join_cloudroom",
          fromowid = roomDesc.fromowid
        })
        reportGameJoinCall(2, roomDesc)
        local cid = "0"
        if roomDesc and 0 < roomDesc.fromowid then
          cid = tostring(roomDesc.fromowid)
        elseif roomDesc.owid and 0 < roomDesc.owid then
          cid = tostring(roomDesc.owid)
        elseif roomDesc.wid and 0 < roomDesc.wid then
          cid = tostring(roomDesc.wid)
        elseif roomDesc.map_type then
          cid = roomDesc.map_type
        end
        newlobby_SaveMapHistory(cid)
      else
        StatisticsTools:joinRoom(false, 0, SAID_JoinRoomEx, "0", "3", "")
        reportGameJoinCall(2, roomDesc)
      end
    end
    GetInst("UIManager"):Close("CloudServerLobby")
    CloseRoomFrame()
    GetInst("UIManager"):Close("MapRoom")
    HideLobby()
    self:MatchOver(genkey, true)
    GetInst("UIManager"):HideAll()
    UIFrameMgr:hideAllFrame()
    ShowLoadingFrame()
  else
    self:MatchNext(genkey)
  end
end

function RoomMatchNewModel:HandleRsconnectResult(result, detailreason, genkey)
  if not self:IsGenidMatch(genkey) or not self:IsReqStep(self.m_defineStep.requestJoinRoom) then
    return
  end
  EnterWorld_ExtraSet("")
  table.insert(self.m_failedCode, result)
  if result ~= 9 then
  elseif not AccountManager:requestJoinWorld() then
  else
    local roomDesc = self.m_curMathRoomDesc
    getglobal("MiniWorksFrame"):Hide()
    EnterGameFromShopSkinDisplay()
    if HasUIFrame("ArchiveInfoFrameEx") and getglobal("ArchiveInfoFrameEx"):IsShown() then
      GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    end
    CloseRoomFrame()
    GetInst("UIManager"):Close("CloudServerLobby")
    GetInst("UIManager"):Close("MapRoom")
    HideLobby()
    self:MatchOver(genkey, true)
    GetInst("UIManager"):HideAll()
    UIFrameMgr:hideAllFrame()
    ShowLoadingFrame()
    StatisticsTools:gameEvent("EnterRoomNum")
    if self.m_requestid and ReportMgr and ReportMgr.setExpInfo then
      ReportMgr:setExpInfo(nil, nil, self.m_requestid)
    end
    if roomDesc and GetInst("RoomService"):GetRoomType(roomDesc) == AllRoomManager.RoomType.Normal then
      reportGameJoinCall(1, roomDesc)
      local tb = {}
      if roomDesc and roomDesc.map_type then
        tb.cid = tostring(roomDesc.map_type)
      end
      newlobby_SaveMapHistory(tb.cid)
      local gamelabel = AllRoomManager:GetRoomLabel(roomDesc.gamelabel, roomDesc.worldtype)
      local statisticsParam = GetRoomParamByRoomDesc(roomDesc)
      StatisticsTools:joinRoom(false, gamelabel, SAID_JoinRoomEx, statisticsParam.roomID, statisticsParam.roomType, statisticsParam.roomOwnner)
      RoomInteractiveData.curMapwid = tonumber(roomDesc.map_type)
      RoomInteractiveData.connect_mode = roomDesc.connect_mode
      RoomInteractiveData.curRoomName = roomDesc.roomname
      RoomInteractiveData.curRoomPW = Room_Data.password_record[roomDesc.owneruin] or ""
      RoomInteractiveData.cur_gameLabel = gamelabel
      if roomDesc.connect_mode == 0 then
        local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
        worldListRecentlyOpened:saveRecentlyPlayedMap(roomDesc.map_type, 0, roomDesc.thumbnail_url, roomDesc.thumbnail_md5, roomDesc.roomname, JOIN_ROOM)
        worldListRecentlyOpened:saveLastJoinRoomInfo(roomDesc.owneruin, roomDesc.map_type, 0)
      end
    else
      reportGameJoinCall(1, roomDesc)
    end
    local networkState = GetNetworkState()
    local delay = AccountManager and AccountManager.get_network_delay and AccountManager:get_network_delay() or 250
    statisticsGameEvent(633, "%d", networkState)
    statisticsGameEvent(634, "%d", delay / 1000)
    return
  end
  self:MatchNext(genkey)
end

function RoomMatchNewModel:HandleEvent(evtname, ge, genkey)
  if evtname == "GIE_RSCONNECT_RESULT" then
    local result = ge.body.roomseverdata.result
    if result < 9 then
      self:RespLoginRoomServer(result, genkey)
    else
      local result = ge.body.roomseverdata.result
      local detailreason = ge.body.roomseverdata.detailreason
      self:HandleRsconnectResult(result, detailreason, genkey)
    end
  elseif evtname == "GIE_RSCONNECT_RENT_RESULT" then
    local result = ge.body.rentroomdata.result
    local detailreason = ge.body.rentroomdata.detailreason
    self:HandleRSRentConnect(result, detailreason, genkey)
  end
end
