local RoomService = ClassEx("RoomService")
local section
local bEnterFromArchiveInfoFrame = false
local useSwagger = true
local instance

function RoomService:GetInst()
  if instance == nil then
    instance = ClassList.RoomService:instance()
    instance:AfterInit()
  end
  return instance
end

RoomService.failed_code = {
  WRONG_PASSWD = 11,
  ROOM_FULL = 10,
  ROOM_NOT_EXISTS = 12,
  ROOM_LOCKED = 14,
  TOKEN_ERROR = 15,
  CHEAT_CLIENT = 16,
  IN_BLACK = 17,
  SENSITIVE_STRING = 18,
  CON_MODE_NOT_MATCH = 19,
  VERSION_NOT_MATCH = 20,
  CONNECT_FAILED = 21,
  NOT_PUBLIC = 98,
  NO_PORT = 99,
  OTHER = 13,
  REQ_OUT_TIME = 201,
  TYPE_ERROR = 202,
  THREAD_TIMEOUT = 100000,
  IN_TEAM = 100001
}
enum_scene = {
  Hall = 18,
  MapDetail = 48,
  RoomList = 48,
  Activity = 50,
  RetryCloud = 51,
  CloudDebug = 52,
  MapTeleport = 53,
  StudioRobot = 54,
  RoomListOld = 1004
}
enum_appid = {
  Mini = 1000,
  ZhongTai = 1008,
  ZengZhang = 1009,
  gongju = 1011,
  OGC = 1013
}

function RoomService:Init()
  self.define = {}
  self.define.errorCode = {
    [1] = 182001,
    [2] = 182002,
    [3] = 182003,
    [4] = 182004,
    [5] = 182005,
    [6] = 182006,
    [7] = 182007,
    [8] = 182008,
    [9] = 182009,
    [10] = 182010,
    [11] = 182011,
    [12] = 182012,
    [15] = 182013,
    [16] = 182014,
    [17] = 182015,
    [18] = 182016,
    [19] = 182017,
    [22] = 182022,
    [400] = 182018,
    [401] = 182019,
    [403] = 182020,
    [500] = 182021,
    [501] = 182021,
    [502] = 182021,
    [503] = 182021,
    [504] = 182021
  }
end

function RoomService:ShowErrorCodeTip(failedCode)
  local code = math.floor((failedCode or 0) / 1000)
  if self.define.errorCode[code] then
    local strId = self.define.errorCode[code] or 35888
    ShowGameTipsWithoutFilter(GetS(strId) .. "(" .. tostring(failedCode) .. ")", 3)
  else
    ShowGameTipsWithoutFilter(GetS(35888) .. "(" .. tostring(failedCode) .. ")", 3)
  end
end

function RoomService:GetErrorCodeTip(failedCode)
  local code = math.floor((tonumber(failedCode) or 0) / 1000)
  local strId = 35888
  if self.define.errorCode[code] then
    strId = self.define.errorCode[code] or 35888
  end
  if strId == 35888 and failedCode == RoomService.failed_code.REQ_OUT_TIME then
    strId = 3752
  end
  return GetS(strId)
end

function RoomService:AfterInit()
  if _G.IsServerBuild then
    return
  end
  self.EVT_GEN_PREFIX_LOGIN = "RoomService_Login"
  self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY = "RoomService_Sync_Thread_Notify"
  self.EVT_GEN_PREFIX_JOIN = "RoomService_Join"
  self.EVT_GEN_PREFIX_JUMP_ROOM_WITH_PARAM = "RoomService_Jump_Room_With_Param"
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_UPDATE_ROOM", self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RESULT", self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RENT_RESULT", self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RESULT", self.EVT_GEN_PREFIX_LOGIN)
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RESULT", self.EVT_GEN_PREFIX_JOIN)
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RENT_RESULT", self.EVT_GEN_PREFIX_JOIN)
  GetInst("UIEvtHook"):RegisterEventPrefixHook("GIE_RSCONNECT_RESULT", self.EVT_GEN_PREFIX_JUMP_ROOM_WITH_PARAM)
  self.m_enterRoomCallBackLru = {}
  self.m_syncWaitingStatus = {}
  self.m_teamNorRoomDesc = RoomDesc:new_local()
  self:InitLruList(self.m_enterRoomCallBackLru)
  self:InitLruList(self.m_syncWaitingStatus)
  self.m_supportQuickupRentMapwids = {}
  self.m_RoomMapLabelCache = {}
  self.m_quickupRentPlayerNum = {}
  setmetatable(self.m_quickupRentPlayerNum, {
    __index = function(t, k)
      local rv
      if k then
        rv = tonumber(rawget(t, tostring(k))) or 0
      end
      if not rv or rv <= 0 then
        return math.random(1, 3)
      end
      return rv
    end,
    __newindex = function(t, k, v)
      if t and k and tonumber(v) then
        v = tonumber(v)
        if 0 < v then
          rawset(t, k, v)
        end
      end
    end
  })
  self.m_mapPlayerNum = {}
  setmetatable(self.m_mapPlayerNum, {
    __index = function(t, k)
      local rv
      if k then
        rv = tonumber(rawget(t, tostring(k))) or 0
      end
      if not rv or rv <= 0 then
        return math.random(1, 3)
      end
      return rv
    end,
    __newindex = function(t, k, v)
      if t and k and tonumber(v) then
        v = tonumber(v)
        if 0 < v then
          rawset(t, k, v)
        end
      end
    end
  })
  self.m_mapPlayerNumAndRoomCount = {}
  self.m_littleGamePlayerNum = {}
  setmetatable(self.m_littleGamePlayerNum, {
    __index = function(t, k)
      local rv
      if k then
        rv = tonumber(rawget(t, tostring(k))) or 0
      end
      if not rv or rv <= 0 then
        return math.random(1, 3)
      end
      return rv
    end,
    __newindex = function(t, k, v)
      if t and k and tonumber(v) then
        v = tonumber(v)
        if 0 < v then
          rawset(t, k, v)
        end
      end
    end
  })
end

function RoomService:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function RoomService:InitLruList(lruTab, max)
  lruTab.lrulist = {
    fnode = {prekey = nil, nextkey = "enode"},
    enode = {prekey = "fnode", nextkey = nil}
  }
  lruTab.lrumap = {}
  lruTab.len = 0
  lruTab.max = max or 10
  
  function lruTab.InsertLru(obj, curkey, data)
    local prekey = "fnode"
    if curkey and obj.lrulist[prekey] then
      obj:RemoveLru(curkey)
      local lrunode = {
        prekey = prekey,
        nextkey = obj.lrulist[prekey].nextkey
      }
      obj.lrulist[obj.lrulist[prekey].nextkey].prekey = curkey
      obj.lrulist[prekey].nextkey = curkey
      obj.lrulist[curkey] = lrunode
      obj.lrumap[curkey] = data
      obj.len = obj.len + 1
      if obj.len > obj.max then
        obj:RemoveLru(obj.lrulist.enode.prekey)
      end
    end
  end
  
  function lruTab.RemoveLru(obj, curkey)
    if curkey and curkey ~= "fnode" and curkey ~= "enode" and obj.lrulist[curkey] then
      local temp = obj.lrulist[curkey]
      obj.lrulist[temp.prekey].nextkey = temp.nextkey
      obj.lrulist[temp.nextkey].prekey = temp.prekey
      obj.lrulist[curkey] = nil
      obj.lrumap[curkey] = nil
      obj.len = obj.len - 1
    end
  end
end

function RoomService:RegisterEvents()
  self:AddGameEvent()
  GetInst("UIEvtHook"):RegisterEventEqualHook("GIE_RSCONNECT_RESULT", "LobbyFrameRoomBtn_OnClick_keepRoomFrameData")
end

function RoomService:AppenAiRecommendSwitchArg(url)
  return url
end

function RoomService:SyncRpc(url, timeout, showLoadLoop)
  local gid = gen_gid()
  local timeout = timeout or 6
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function callback(_ret)
    print("RoomService:SyncRpc:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:RoomService - func:SyncRpc " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc(url, callback, nil, nil, true)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function RoomService:SyncRpcRaw(url, timeout, showLoadLoop)
  local gid
  if userData and userData.request_id then
    gid = userData.request_id
  else
    gid = gen_gid()
  end
  local timeout = timeout or 6
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function callback(_ret)
    print("RoomService:SyncRpcRaw:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:RoomService - func:SyncRpcRaw " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc_string_raw(url, callback)
  if bNeedWaiting and threadpool.running then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function RoomService:SyncRpcPost(url, postdata, timeout, showLoadLoop, loadLoopType, loopDesc, bkgName, head)
  local gid = gen_gid()
  local timeout = timeout or 6
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function callback(_ret)
    print("RoomService:SyncRpcPost:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:RoomService - func:SyncRpcPost " .. gid
  if showLoadLoop then
    if loadLoopType == 2 then
      ShowLoadLoopFrame2(true, loopTag, timeout, loopDesc, bkgName)
    else
      ShowLoadLoopFrame(true, loopTag)
    end
  end
  ns_http.func.rpc_do_http_post(url, callback, nil, postdata, head)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    if loadLoopType == 2 then
      ShowLoadLoopFrame2(false, loopTag)
    else
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  return ret
end

function RoomService:SyncRpcPostV2(url, postdata, userData, exStyleData)
  local TAG = "[jumpCloud][SyncRpcPostV2]"
  local styleData = {
    timeout = 15,
    loadLoopType = 0,
    showLoadLoop = true,
    loopDesc = "",
    bkgName = "",
    needWait = true
  }
  table.merge(styleData, exStyleData or {})
  local timeout = styleData.timeout
  local showLoadLoop = styleData.showLoadLoop
  local loadLoopType = styleData.loadLoopType
  local loopDesc = styleData.loopDesc
  local bkgName = styleData.bkgName
  local bNeedWaiting = styleData.needWait
  userData = userData or {}
  userData.requestId = gen_gid()
  local requestId = userData.requestId
  local code = 0
  local ret
  local loopTag = "file:RoomService - func:SyncRpcPost " .. requestId
  if showLoadLoop then
    if loadLoopType == 2 then
      ShowLoadLoopFrame2(true, loopTag, timeout, loopDesc, bkgName)
    elseif loadLoopType == 3 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_chinesenewyear_effect"
      })
      GetInst("MiniUIManager"):OpenUI("main_loading", "miniui/miniworld/activity_chinesenewyear_effect", "main_loadingAutoGen")
    elseif loadLoopType == 4 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_speed_dating"
      })
      GetInst("MiniUIManager"):OpenUI("main_speed_dating_loading", "miniui/miniworld/activity_speed_dating", "main_speed_dating_loadingAutoGen")
    elseif loadLoopType == 5 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/main_loading"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_anniversary_loading"
      })
      GetInst("MiniUIManager"):OpenUI("main_loading", "miniui/miniworld/activity_anniversary_loading", "main_loadingAutoGen")
    elseif loadLoopType == 6 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_juexingmovie_homepage"
      })
      GetInst("MiniUIManager"):OpenUI("juexingmovie_loading", "miniui/miniworld/activity_juexingmovie_loading", "juexingmovie_loadingAutoGen")
    elseif loadLoopType == 7 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/activity_miniWorker"
      })
      GetInst("MiniUIManager"):OpenUI("main_miniWorker_loading", "miniui/miniworld/activity_miniWorker", "main_miniWorker_loadingAutoGen")
    elseif loadLoopType == 8 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/boat_festival_main"
      })
      GetInst("MiniUIManager"):OpenUI("activity_base_loading", "miniui/miniworld/boat_festival_main", "activity_base_loadingAutoGen")
    else
      ShowLoadLoopFrame(true, loopTag)
    end
  end
  
  local function callback(_ret, _userData, _httpCode)
    local requestId = _userData.requestId
    print(TAG, "-RESP requestId=", requestId, ",httpCode=", _httpCode, ",ret=", _ret)
    if loadLoopType == 3 then
      GetInst("MiniUIManager"):CloseUI("main_loadingAutoGen")
    end
    if loadLoopType == 4 then
      GetInst("MiniUIManager"):CloseUI("main_speed_dating_loadingAutoGen")
    end
    if loadLoopType == 5 then
      GetInst("MiniUIManager"):CloseUI("main_loadingAutoGen")
    end
    if loadLoopType == 6 then
      GetInst("MiniUIManager"):CloseUI("juexingmovie_loadingAutoGen")
    end
    if loadLoopType == 7 then
      GetInst("MiniUIManager"):CloseUI("main_miniWorker_loadingAutoGen")
    end
    if loadLoopType == 8 then
      GetInst("MiniUIManager"):CloseUI("activity_base_loadingAutoGen")
    end
    bNeedWaiting = false
    threadpool:notify(requestId, ErrorCode.OK, _ret)
  end
  
  print(TAG, "-REQ requestId=", requestId, ",url=", url)
  print(TAG, "-postdata=", postdata)
  ns_http.func.rpc_do_http_post(url, callback, userData, postdata)
  if bNeedWaiting then
    code, ret = threadpool:wait(requestId, timeout)
  end
  if showLoadLoop then
    if loadLoopType == 2 then
      ShowLoadLoopFrame2(false, loopTag)
    else
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  print(TAG, "-RESP requestId=", requestId, ",code=", code, ",ret=", ret)
  return code, ret
end

function RoomService:GetMapPlayerNum(mapwid, localFix)
  if localFix then
    return self.m_mapPlayerNum[tostring(mapwid)]
  else
    return rawget(self.m_mapPlayerNum, tostring(mapwid)) or 0
  end
end

function RoomService:GetSimpleRoomList(spData, addAuthorParam, addOtherParam)
  spData = spData or {}
  addAuthorParam = addAuthorParam or {}
  addOtherParam = addOtherParam or {}
  local retTab = {}
  local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
  self:InsertSyncWaitingStatus(true, genkey)
  if not AccountManager:loginRoomServer(false, 0, genkey) then
    return
  end
  if self:FindSyncWaitingStatus(genkey) then
    local code, _ret = threadpool:wait(gid, 2)
    if code ~= ErrorCode.OK or _ret ~= genkey then
      return retTab
    end
  end
  local uin_ = AccountManager:getUin() or get_default_uin()
  local s2, s2t = get_login_sign()
  s2t = string.gsub(s2t, "&s2t=", "")
  local authorParams = {
    {
      "channel",
      GetClientInfo():getApiId() or "nil"
    },
    {
      "cmd",
      "get_room_list"
    },
    {
      "country",
      get_game_country() or "nil"
    },
    {
      "lang",
      get_game_lang() or "nil"
    },
    {"s2t", s2t},
    {
      "time",
      os.time()
    },
    {"uin", uin_}
  }
  for key, value in pairs(addAuthorParam) do
    authorParams[key] = tostring(value)
  end
  local otherParams = {}
  for key, value in pairs(addOtherParam) do
    otherParams[key] = tostring(value)
  end
  table.sort(authorParams, function(a, b)
    return a[1] < b[1]
  end)
  local builder = AllRoomManager:CreateRoomServerRequest("/server/room")
  for index, value in ipairs(authorParams) do
    builder:addparam(value[1], tostring(value[2]))
  end
  builder:author()
  for index, value in ipairs(otherParams) do
    builder:addparam(value[1], tostring(value[2]))
  end
  local url = builder:finish()
  url = url .. "&uuid=" .. generateRequestID()
  print("RoomService:GetSimpleRoomList", url)
  local retStr = self:SyncRpcRaw(url, spData.outtime or nil, false)
  print("GetSimpleRoomList retStr " .. tostring(retStr))
  if not retStr then
  else
    repeat
      local ok, ret = pcall(JSON.decode, JSON, retStr)
      if not ok or type(ret) ~= "table" or type(ret.data) ~= "table" then
      else
        local data = ret.data
        if type(data.roomlist) ~= "table" then
        else
          retTab = data.roomlist
          break -- pseudo-goto
        end
      end
    until true
  end
  return retTab
end

function RoomService:GetRoomListByRoomIds(roomIds, addAuthorParam, addOtherParam)
  roomIds = roomIds or {}
  for index, value in ipairs(roomIds) do
    value = tostring(value)
  end
  addAuthorParam = addAuthorParam or {}
  addOtherParam = addOtherParam or {}
  local retTab = {}
  local uin_ = AccountManager:getUin() or get_default_uin()
  local s2, s2t = get_login_sign()
  s2t = string.gsub(s2t, "&s2t=", "")
  local authorParams = {
    {
      "channel",
      GetClientInfo():getApiId() or "nil"
    },
    {
      "cmd",
      "batch_get_room_info"
    },
    {
      "country",
      get_game_country() or "nil"
    },
    {
      "lang",
      get_game_lang() or "nil"
    },
    {"s2t", s2t},
    {
      "time",
      os.time()
    },
    {"uin", uin_}
  }
  for key, value in pairs(addAuthorParam) do
    authorParams[key] = tostring(value)
  end
  local otherParams = {}
  for key, value in pairs(addOtherParam) do
    otherParams[key] = tostring(value)
  end
  table.sort(authorParams, function(a, b)
    return a[1] < b[1]
  end)
  local builder = AllRoomManager:CreateRoomServerRequest("/server/room")
  for index, value in ipairs(authorParams) do
    builder:addparam(value[1], tostring(value[2]))
  end
  builder:author()
  for index, value in ipairs(otherParams) do
    builder:addparam(value[1], tostring(value[2]))
  end
  local url = builder:finish()
  local postBody = JSON:encode(roomIds)
  print("RoomService:GetRoomListByRoomIds--url-postBody-", url, postBody)
  local pos = string.find(url, "auth=")
  if pos then
    local pos1 = string.find(url, "&", pos)
    if pos1 then
      local auth = string.sub(url, pos + 5, pos1 - 1)
      print("-----auth-->", auth)
      url = url .. "&token=" .. gFunc_getmd5(postBody .. auth)
    end
  end
  print("RoomService:GetRoomListByRoomIds--url-postBody-", url, postBody)
  local retStr = self:SyncRpcPost(url, postBody, nil, false)
  print("GetRoomListByRoomIds retStr " .. tostring(retStr))
  if not retStr then
  else
    repeat
      local ok, ret = pcall(JSON.decode, JSON, retStr)
      if not ok or type(ret) ~= "table" or type(ret.data) ~= "table" then
      else
        local data = ret.data
        if type(data.roomlist) ~= "table" then
        else
          retTab = data.roomlist
          break -- pseudo-goto
        end
      end
    until true
  end
  return retTab
end

function RoomService:GetMapRoomNumAndPlayerNum(mapwid)
  if self.m_mapPlayerNumAndRoomCount[tostring(mapwid)] then
    return self.m_mapPlayerNumAndRoomCount[tostring(mapwid)]
  else
    return nil
  end
end

function RoomService:AsynReqMapPlayerCount(mapwids)
  print("hx AsynReqMapPlayerCount mapwids", mapwids)
  if "table" ~= type(mapwids) or not next(mapwids) then
    return
  end
  if #mapwids == 1 then
    local strmapid = tostring(mapwids[1])
    if self.m_mapPlayerNumAndRoomCount[strmapid] and os.time() - self.m_mapPlayerNumAndRoomCount[strmapid].updatetime < 20 then
      return
    end
  end
  local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
  self:InsertSyncWaitingStatus(true, genkey)
  if not AccountManager:loginRoomServer(false, 0, genkey) then
    return
  end
  local uin_ = AccountManager:getUin() or get_default_uin()
  local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("channel", GetClientInfo():getApiId()):addparam("cmd", "query_map_player_count"):addparam("country", get_game_country() or "nil"):addparam("language", get_game_lang() or "nil"):addparam("map_ids", table.concat(mapwids, ",")):addparam("time", os.time()):finish()
  print("hx AsynReqMapPlayerCount url", ur)
  ns_http.func.rpc_string_raw(url, function(retStr)
    print("hx AsynReqMapPlayerCount retStr", retStr)
    if not retStr then
      return
    end
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or type(ret.data) ~= "table" then
      return
    end
    local data = ret.data
    if type(data.list) ~= "table" then
      return
    end
    for _, value in ipairs(data.list) do
      if "table" == type(value) and value.aid then
        local straid = tostring(value.aid)
        local palycount = tonumber(value.online)
        local roomcount = tonumber(value.roomcnt)
        self.m_mapPlayerNum[straid] = palycount
        self.m_mapPlayerNumAndRoomCount[straid] = {}
        self.m_mapPlayerNumAndRoomCount[straid].playcount = palycount
        self.m_mapPlayerNumAndRoomCount[straid].roomcount = roomcount
        self.m_mapPlayerNumAndRoomCount[straid].updatetime = os.time()
      end
    end
  end)
end

function RoomService:ReqMapPlayerCount(mapwids, spData)
  spData = spData or {}
  local retTab = {}
  if "table" ~= type(mapwids) or not next(mapwids) then
    return retTab
  end
  if #mapwids == 1 then
    local strmapid = tostring(mapwids[1])
    if self.m_mapPlayerNumAndRoomCount[strmapid] and os.time() - self.m_mapPlayerNumAndRoomCount[strmapid].updatetime < 20 then
      retTab[strmapid] = {}
      retTab[strmapid].playcount = self.m_mapPlayerNumAndRoomCount[strmapid].playcount
      retTab[strmapid].roomcount = self.m_mapPlayerNumAndRoomCount[strmapid].roomcount
      return retTab
    end
  end
  local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
  self:InsertSyncWaitingStatus(true, genkey)
  if not AccountManager:loginRoomServer(false, 0, genkey) then
    return
  end
  if self:FindSyncWaitingStatus(genkey) then
    local code, _ret = threadpool:wait(gid, 2)
    if code ~= ErrorCode.OK or _ret ~= genkey then
      return retTab
    end
  end
  local uin_ = AccountManager:getUin() or get_default_uin()
  local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("channel", GetClientInfo():getApiId()):addparam("cmd", "query_map_player_count"):addparam("country", get_game_country() or "nil"):addparam("language", get_game_lang() or "nil"):addparam("map_ids", table.concat(mapwids, ",")):addparam("time", os.time()):finish()
  print("RoomService:ReqMapPlayerCount")
  local retStr = self:SyncRpcRaw(url, spData.outtime or nil, false)
  print("ReqMapPlayerCount retStr " .. tostring(retStr))
  if not retStr then
  else
    repeat
      local ok, ret = pcall(JSON.decode, JSON, retStr)
      if not ok or type(ret) ~= "table" or type(ret.data) ~= "table" then
      else
        local data = ret.data
        if type(data.list) ~= "table" then
        else
          for _, value in ipairs(data.list) do
            if "table" == type(value) and value.aid then
              local straid = tostring(value.aid)
              local palycount = tonumber(value.online)
              local roomcount = tonumber(value.roomcnt)
              retTab[straid] = {}
              self.m_mapPlayerNum[straid] = palycount
              self.m_mapPlayerNumAndRoomCount[straid] = {}
              retTab[straid].playcount = palycount
              self.m_mapPlayerNumAndRoomCount[straid].playcount = palycount
              retTab[straid].roomcount = roomcount
              self.m_mapPlayerNumAndRoomCount[straid].roomcount = roomcount
              self.m_mapPlayerNumAndRoomCount[straid].updatetime = os.time()
            end
          end
          break -- pseudo-goto
        end
      end
    until true
  end
  return retTab
end

function RoomService:OpenRoomDetail(roomInfo, reportSlot, reportTraceid)
  if roomInfo then
    GetInst("UIManager"):Close("NormalRoomDetail")
    GetInst("UIManager"):Close("CloudRoomDetail")
    if self:GetRoomType(roomInfo) == AllRoomManager.RoomType.CloudServer then
      local uin = getRoomUinAndRoomID(roomInfo._k_)
      if uin then
        local myuin = AccountManager:getUin()
        local url = g_http_root_map .. "miniw/profile/?act=getProfile&op_uin=" .. uin .. "&fast=10&" .. http_getS1Map(myuin)
        local ret = self:SyncRpc(url)
        if not ClientCurGame:isInGame() and ret and ret.ret == 0 and ret.profile and ret.profile.RoleInfo then
          local params = {
            uin = uin,
            skinId = ret.profile.RoleInfo.SkinID,
            model = ret.profile.RoleInfo.Model,
            nickname = ret.profile.RoleInfo.NickName
          }
          GetInst("UIManager"):Open("CloudRoomDetail", {
            roomDesc = roomInfo,
            roleProfile = params,
            reportSlot = reportSlot,
            trace_id = reportTraceid
          })
        end
      end
    elseif self:GetRoomType(roomInfo) == AllRoomManager.RoomType.Normal then
      GetInst("UIManager"):Open("NormalRoomDetail", {
        roomDesc = roomInfo,
        reportSlot = reportSlot,
        trace_id = reportTraceid
      })
    end
  end
end

function RoomService:InsertEnterRoomCallBack(callBack, genkey)
  if not callBack or genkey then
  end
end

function RoomService:FindEnterRoomCallBack(genkey)
  local callBack = self:FuncHandler(self, RoomService.EnterRoomErrorTip)
  if genkey then
    local callBack = self.m_enterRoomCallBackLru.lrumap[genkey]
    self.m_enterRoomCallBackLru:RemoveLru(genkey)
  end
  return callBack
end

function RoomService:InsertSyncWaitingStatus(value, key)
  if value and key then
    self.m_syncWaitingStatus:InsertLru(key, value)
  end
end

function RoomService:FindSyncWaitingStatus(key)
  local status = true
  if key then
    status = self.m_syncWaitingStatus.lrumap[key]
    self.m_syncWaitingStatus:RemoveLru(key)
  end
  return status
end

function RoomService:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.UpdateRoom, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateRoom, context)
    arg1 = GameEventType.UpdateRoom
    self:OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RsconnectResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RsconnectResult, context)
    arg1 = GameEventType.RsconnectResult
    self:OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RSError, function(context)
    NewEventBridgeOldEvent(GameEventType.RSError, context)
    arg1 = GameEventType.RSError
    self:OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RsConnectRentResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RsConnectRentResult, context)
    arg1 = GameEventType.RsConnectRentResult
    self:OnEvent()
  end)
end

function RoomService:OnEvent()
  local ge = GameEventQue:getCurEvent()
  local evt = arg1
  if evt == "GIE_UPDATE_ROOM" then
    if not GetInst("UIEvtHook"):EventHook(evt, ge, self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY) then
      local _, gid = GetInst("UIEvtHook"):ParsePrefixGenKey(ge.genid)
      self:InsertSyncWaitingStatus(false, ge.genid)
      if gid then
        threadpool:notify(gid, ErrorCode.OK, ge.genid)
      end
    end
  elseif evt == "GIE_RS_ERROR" then
    if not IsStandAloneMode() then
      ShowGameTips(GetS(55530, ge.body.rserror.type, ge.body.rserror.code))
    end
  elseif evt == "GIE_RSCONNECT_RESULT" then
    local result = ge.body.roomseverdata.result
    if not GetInst("UIEvtHook"):EventHook(evt, ge, self.EVT_GEN_PREFIX_LOGIN) then
      self:RespLoginRoomServer(result, ge.genid)
    elseif not GetInst("UIEvtHook"):EventHook(evt, ge, self.EVT_GEN_PREFIX_JOIN) then
      local detailreason = ge.body.roomseverdata.detailreason
      self:LinkNormalRoomResult(result, detailreason, ge.genid)
    elseif not GetInst("UIEvtHook"):EventHook(evt, ge, self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY) then
      local detailreason = ge.body.roomseverdata.detailreason
      local _, gid = GetInst("UIEvtHook"):ParsePrefixGenKey(ge.genid)
      self:InsertSyncWaitingStatus(false, ge.genid)
      threadpool:notify(gid, ErrorCode.OK, ge.genid, result, detailreason)
    elseif not GetInst("UIEvtHook"):EventHook(evt, ge, "LobbyFrameRoomBtn_OnClick_keepRoomFrameData") then
      self:HandleCommonGieRSConnectEvt(true)
    elseif not GetInst("UIEvtHook"):EventHook(evt, ge, self.EVT_GEN_PREFIX_JUMP_ROOM_WITH_PARAM) then
      local _, gid = GetInst("UIEvtHook"):ParsePrefixGenKey(ge.genid)
      self:HandleCommonGieRSConnectEvt(false, GetInst("GameHallCacheManager"):GetData(self.EVT_GEN_PREFIX_JUMP_ROOM_WITH_PARAM, gid))
    elseif not GetInst("UIEvtHook"):EventHook(evt, ge) then
      local gid
      if ge and ge.genid and ge.genid ~= "" then
        gid = ge.genid
      end
      if is_open_optimize and gid and lobby_request_id and gid == lobby_request_id then
      else
        self:HandleCommonGieRSConnectEvt()
      end
    end
  elseif evt == "GIE_RSCONNECT_RENT_RESULT" then
    local result = ge.body.rentroomdata.result
    local detailreason = ge.body.rentroomdata.detailreason
    if not GetInst("UIEvtHook"):EventHook(evt, ge, self.EVT_GEN_PREFIX_JOIN) then
      self:LinkCloudRoomResult(result, detailreason, ge.genid)
    elseif not GetInst("UIEvtHook"):EventHook(evt, ge, self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY) then
      local _, gid = GetInst("UIEvtHook"):ParsePrefixGenKey(ge.genid)
      self:InsertSyncWaitingStatus(false, ge.genid)
      threadpool:notify(gid, ErrorCode.OK, ge.genid, result, detailreason)
    end
  end
end

function RoomService:GetCacheRoomMapLabel(fromowid)
  local label = 0
  if not fromowid then
  else
    fromowid = tonumber(fromowid)
    if not fromowid then
    else
      repeat
        label = self.m_RoomMapLabelCache[fromowid] or 0
        break -- pseudo-goto
      until true
    end
  end
  return label
end

function RoomService:RespLoginRoomServer(result, genkey)
end

function RoomService:EnterRoomErrorTip(errCode, tipType)
end

function RoomService:GetQuickupRentBaseUrl(rentDebug)
  return self:GetQuickupRentBaseUrlExt()
end

function SetEnterFromArchiveInfoFrame(enterFromArchiveInfoFrame)
  bEnterFromArchiveInfoFrame = enterFromArchiveInfoFrame
end

function RoomService:GetQuickupRentBaseUrlExt(urlTp, cnty)
  local urlType = urlTp or ""
  local country = cnty or gFunc_getCountry()
  local baseUrl = GetCloudServerByCountryCode(urlType, country)
  if country and country == "CN" then
    baseUrl = string.gsub(baseUrl, "https", "http")
  end
  if baseUrl[#baseUrl] ~= "/" then
    baseUrl = baseUrl .. "/"
  end
  return baseUrl
end

function GetCloudServerByCountryCode(urlType, useCountry)
  local cz = useCountry or gFunc_getCountry()
  local serverMaps = ns_version.cloud_service_map or {}
  local serCountry = ns_version.cloud_service_country or {}
  local czIdx = serCountry[cz]
  if czIdx then
    local info = serverMaps[czIdx]
    if info then
      if urlType == "apiUrl" then
        return info.apiUrl
      else
        return info.url
      end
    end
  end
  if urlType == "apiUrl" then
    return ns_version.cloud_apiUrl
  else
    return ns_version.cloud_url
  end
end

function RoomService:GetQuickupRentApiBaseUrl(sub)
  local baseUrl = GetCloudServerByCountryCode("apiUrl")
  local url = baseUrl .. (sub or "") .. "?signType=client"
  local s2, _, ps2t = get_login_sign()
  local s2t = ps2t or "nil"
  local ts = os.time() or "nil"
  local auth = gFunc_getmd5(s2 .. ts)
  url = url .. "&uin=" .. (AccountManager:getUin() or 0)
  url = url .. "&s2t=" .. s2t
  url = url .. "&ts=" .. ts
  url = url .. "&auth=" .. auth
  return url
end

function RoomService:GetQuickupRentApiv2BaseUrl(sub, md5)
  local baseUrl = ""
  if get_game_env() == 11 then
    baseUrl = "http://124.70.174.136:8002/"
  else
    baseUrl = "http://cs-apiserver.mini1.cn/"
  end
  local url = baseUrl .. (sub or "") .. "?signType=client"
  local s2, _, ps2t = get_login_sign()
  local s2t = ps2t or "nil"
  local ts = os.time() or "nil"
  local auth = gFunc_getmd5(s2 .. ts)
  url = url .. "&appid=1000"
  url = url .. "&country=" .. get_game_country() or "nil"
  url = url .. "&language=" .. get_game_lang() or "nil"
  url = url .. "&channel=" .. GetClientInfo():GetAppId()
  url = url .. "&md5=" .. md5
  url = url .. "&ts=" .. ts
  url = url .. "&sign=" .. auth
  return url
end

function RoomService:GetBaseUrl(sub, md5)
  local baseUrl = GetCloudServerByCountryCode("apiUrl")
  local url = baseUrl .. (sub or "") .. "?signType=client"
  local s2, _, ps2t = get_login_sign()
  local s2t = ps2t or "nil"
  local ts = os.time() or "nil"
  local auth = gFunc_getmd5(s2 .. ts)
  url = url .. "&appid=1000"
  url = url .. "&country=" .. get_game_country() or "nil"
  url = url .. "&language=" .. get_game_lang() or "nil"
  url = url .. "&channel=" .. GetClientInfo():GetAppId()
  url = url .. "&md5=" .. md5
  url = url .. "&ts=" .. ts
  url = url .. "&auth=" .. auth
  url = url .. "&s2t=" .. s2t
  url = url .. "&uin=" .. AccountManager:getUin()
  return url
end

function RoomService:CheckMapSupportQuickupRent(mapwid)
  return CheckSupportAllCloud_IsSupport(mapwid)
end

function RoomService:GetQuickupRentMapPlayerNum(mapwid, localFix)
  if localFix then
    return self.m_quickupRentPlayerNum[tostring(mapwid)]
  else
    return rawget(self.m_quickupRentPlayerNum, tostring(mapwid)) or 0
  end
end

function RoomService:GetLittleGameMapPlayerNum(mapwid, localFix)
  if localFix then
    return self.m_littleGamePlayerNum[tostring(mapwid)]
  else
    return rawget(self.m_littleGamePlayerNum, tostring(mapwid)) or 0
  end
end

function RoomService:ReqQueryFriendRoom(uin, spData)
  spData = spData or {}
  local url = CreateFriendRoomRequest("/server/room"):addparam("cmd", "query_friend_room"):addparam("des_uin", uin):addparam("src_uin", AccountManager:getUin()):finish()
  local retStr = self:SyncRpcRaw(url, spData.outtime or nil, spData.showLoadLoop)
  local ok, ret = pcall(JSON.decode, JSON, retStr)
  return ret
end

function RoomService:ReqMapSupportQuickupRent(mapwid)
  do return end
  local baseUrl = self:GetQuickupRentBaseUrl()
  if not mapwid or not baseUrl then
    return
  end
  mapwid = tostring(mapwid)
  self.m_supportQuickupRentMapwids[mapwid] = self.m_supportQuickupRentMapwids[mapwid] or {}
  if G_CheckABTestSwitchOfAllCloud() then
    self.m_supportQuickupRentMapwids[mapwid] = {
      nextReqTime = os.time() + 300,
      switch = true
    }
    return
  end
  local nextReqTime = self.m_supportQuickupRentMapwids[mapwid].nextReqTime
  if nextReqTime and nextReqTime > os.time() then
    return
  end
  self.m_supportQuickupRentMapwids[mapwid].nextReqTime = os.time() + 3
  local url = baseUrl .. "v1/map/check"
  local postStr = self:GetAppendQuickupPostData("aid=" .. mapwid)
  threadpool:work(function()
    local retStr = self:SyncRpcPost(url, postStr, 6, false)
    if retStr then
      print("ReqMapSupportQuickupRent " .. mapwid .. " ret " .. retStr)
      local ok, ret = pcall(JSON.decode, JSON, retStr)
      if ok and type(ret) == "table" then
        self.m_supportQuickupRentMapwids[mapwid] = {
          nextReqTime = os.time() + 300,
          switch = ret.code == 0
        }
      end
    end
  end)
end

function RoomService:SyncReqMapSupportQuickupRentMut(mapwids, callback, outtime, showloading)
  local baseUrl = GetCloudServerByCountryCode()
  if not baseUrl then
    return
  end
  if "table" ~= type(mapwids) or not next(mapwids) then
    return
  end
  if showloading == nil then
    showloading = false
  end
  callback = callback or function()
  end
  local url = baseUrl .. "v1/map/batch_check"
  local postStr = self:GetAppendQuickupPostData()
  local appended = {}
  postStr = postStr .. "&aid="
  for index, value in ipairs(mapwids) do
    if not appended[value] then
      if next(appended) then
        postStr = postStr .. ","
      end
      postStr = postStr .. value
      appended[value] = true
    end
  end
  print("SyncReqMapSupportQuickupRentMut  postStr " .. postStr)
  local retStr = self:SyncRpcPost(url, postStr, outtime or 15, showloading)
  if retStr then
    print("SyncReqMapSupportQuickupRentMut  ret " .. retStr)
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if ok and type(ret) == "table" then
      callback(ret)
    end
  end
end

function RoomService:ReqRoomList()
  local roomList = {}
  return roomList
end

function RoomService:ReqRoomInfoByUinSync(des_uin, src_uin, callback)
  local roomList = {}
  local errorTip = ""
  rtype = rtype or 0
  spData = spData or {}
  local loginSuc = false
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:ReqRoomListByUinSync " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      loginSuc = true
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 5)
        if code ~= ErrorCode.OK or _ret ~= genkey then
          errorTip = errorTip .. "login timeout;"
      end
      else
        local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "query_role_room"):addparam("des_uin", des_uin):addparam("src_uin", src_uin):finish()
        print("Harkey141 url: ", url, src_uin, des_uin)
        local retStr = self:SyncRpcRaw(url, 30, false)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" then
          print("Harkey141 ret: ", ret)
          return ret.room_info
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return {}
end

function RoomService:ReqRoomListByUinSync(uin, rtype, showLoadLoop, spData)
  local roomList = {}
  local errorTip = ""
  rtype = rtype or 0
  spData = spData or {}
  local loginSuc = false
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:ReqRoomListByUinSync " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      loginSuc = true
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 5)
        if code ~= ErrorCode.OK or _ret ~= genkey then
          errorTip = errorTip .. "login timeout;"
      end
      else
        local filterConnectMode = spData.connect_mode or 0
        if rtype <= 0 then
          genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
          self:InsertSyncWaitingStatus(true, genkey)
          if AccountManager:requestRoomListByUin(uin, nil, genkey) and self:FindSyncWaitingStatus(genkey) then
            local code, _ret = threadpool:wait(gid, spData.outtime or 5)
            if code == ErrorCode.OK and _ret == genkey then
              local num = AccountManager:getNumRoom()
              for i = 1, num do
                local roomDesc = AccountManager:getIthRoom(i - 1)
                if roomDesc and (filterConnectMode == "any" or roomDesc.connect_mode == filterConnectMode) then
                  table.insert(roomList, AllRoomManager:TransNormalRoomToLuaTb(roomDesc))
                else
                  errorTip = errorTip .. "room not fit;"
                end
              end
              if num <= 0 then
                errorTip = errorTip .. "ok but no rooms;"
              end
            else
              errorTip = errorTip .. "get list timeout;"
            end
            print("Harkey141 roomlist: ", uin, roomList)
            AccountManager:clearRoomList()
          end
        end
        if 0 <= rtype then
          uin = getLongUin(uin)
          local rent_server = GetRentServerByCountryCode()
          if rent_server then
            local url = rent_server .. "/miniw/rent_server?act=getUinRoomListExt&search=1&op_uin=" .. uin .. "&" .. http_getS1Map()
            local ret = self:SyncRpc(url, spData.outtime or nil, false)
            if ret and ret.ret == 0 and ret.data then
              for _, data in ipairs(ret.data) do
                if rtype == 0 or uin .. "_" .. rtype == data._k_ or CheckIsCloudArchiveByRoom_K(tostring(uin .. "_" .. rtype)) then
                  data.isCloudRoom = true
                  table.insert(roomList, data)
                end
              end
            end
          end
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  roomList.errorTip = errorTip
  return roomList, loginSuc
end

function RoomService:ReqRoomListSync(gameLabel, hostType, mapwid, showLoadLoop, spData)
  local roomList = {}
  local errorTip
  spData = spData or {}
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:ReqRoomListSync " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 2)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local filterConnectMode = spData.connect_mode or 0
        genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
        self:InsertSyncWaitingStatus(true, genkey)
        if AccountManager:requestRoomList(gameLabel or 1, 0, mapwid or "", hostType or 0, "", genkey) and self:FindSyncWaitingStatus(genkey) then
          local code, _ret = threadpool:wait(gid, spData.outtime or 5)
          if code == ErrorCode.OK and _ret == genkey then
            local num = AccountManager:getNumRoom()
            for i = 1, num do
              local roomDesc = AccountManager:getIthRoom(i - 1)
              if roomDesc and roomDesc.connect_mode == filterConnectMode then
                table.insert(roomList, AllRoomManager:TransNormalRoomToLuaTb(roomDesc))
              end
            end
          end
        end
        local rent_server = GetRentServerByCountryCode()
        if rent_server then
          local url = rent_server .. "/miniw/rent_server?act=getRoomListOnline" .. "&rand=1"
          url = UrlAddAuth(url)
          local ret = self:SyncRpc(url, spData.outtime or nil, false)
          if ret then
            for _, data in ipairs(ret) do
              table.insert(roomList, data)
            end
          end
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return roomList, 0
end

function RoomService:ReqRoomListByMap(mapwid, showLoadLoop, spData)
  if not mapwid then
    return {}, 0
  end
  local roomList = {}
  local errorTip
  spData = spData or {}
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:ReqRoomListByMap " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 2)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local filterConnectMode = spData.connect_mode or 0
        genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
        self:InsertSyncWaitingStatus(true, genkey)
        if AccountManager:requestRoomList(1, 0, mapwid, 0, "", genkey) and self:FindSyncWaitingStatus(genkey) then
          local code, _ret = threadpool:wait(gid, spData.outtime or 5)
          if code == ErrorCode.OK and _ret == genkey then
            local num = AccountManager:getNumRoom()
            for i = 1, num do
              local roomDesc = AccountManager:getIthRoom(i - 1)
              if roomDesc and roomDesc.connect_mode == filterConnectMode then
                table.insert(roomList, AllRoomManager:TransNormalRoomToLuaTb(roomDesc))
              end
            end
          end
        end
        local rent_server = GetRentServerByCountryCode()
        if rent_server then
          local url = rent_server .. "/miniw/rent_server?act=getMapRoomList&wid=" .. mapwid .. "&" .. http_getS1Map()
          local ret = self:SyncRpc(url, spData.outtime or nil, false)
          if ret and ret.ret == 0 and ret.list then
            for _, data in ipairs(ret.list) do
              table.insert(roomList, data)
            end
          end
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return roomList, 0
end

function RoomService:ReqRoomListByMapNew(mapwid, showLoadLoop, spData)
  debugRoomLog("\232\175\183\230\177\130\230\136\191\233\151\180\229\136\151\232\161\168 mapwid=", mapwid)
  if not mapwid then
    return {}, 0
  end
  local roomList = {}
  local errorTip
  local prinum = 0
  local requestid
  spData = spData or {}
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:ReqRoomListByMap " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 2)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local filterConnectMode = spData.connect_mode or 0
        local uin_ = AccountManager:getUin() or get_default_uin()
        local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "get_map_room_list_show_oversea"):addparam("map_type", mapwid):addparam("time", os.time()):addparam("uin", uin_):finish()
        url = url .. "&apdqs=1"
        url = self:AppenAiRecommendSwitchArg(url)
        if generateRequestID then
          requestid = generateRequestID()
          url = url .. "&" .. "requestid=" .. requestid
        end
        url = url .. "&channel=" .. GetClientInfo():getApiId() .. "&country=" .. get_game_country() .. "&language=" .. get_game_lang()
        MiniLog("RoomService:ReqRoomListByMapNew url=", url)
        local retStr = self:SyncRpcRaw(url, spData.outtime or nil, false)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and tostring(ret.map_type) == tostring(mapwid) then
          if ret.prinum then
            prinum = tonumber(ret.prinum) or 0
          end
          if "table" == type(ret.roomlist) then
            for _, data in ipairs(ret.roomlist) do
              while true do
                local roomType = self:GetRoomType(data)
                if roomType then
                  do
                    local roomDesc = data
                    table.insert(roomList, roomDesc)
                  end
                  break
                end
                do
                  local roomDesc = AllRoomManager:TransHttpNormalRoomNotAdd(data)
                  local cacheInfo = GetCacheNormalMapInfo(tostring(roomDesc.owneruin))
                  if cacheInfo then
                    debugRoomLog("\228\188\152\229\133\136\228\189\191\231\148\168\230\142\168\233\128\129\231\154\132\231\138\182\230\128\129 state=", cacheInfo.state)
                    if cacheInfo.state == 1 then
                      roomDesc.hideCell = 1
                      roomDesc.pause = 1
                    else
                      roomDesc.hideCell = 0
                      roomDesc.pause = 0
                    end
                    AddCacheNormalMapInfo(tostring(roomDesc.owneruin), nil)
                  else
                    debugRoomLog("\228\189\191\231\148\168http\232\175\183\230\177\130\231\154\132\231\138\182\230\128\129 pause=", data.pause)
                    if data.pause and data.pause == 1 then
                      roomDesc.hideCell = 1
                      roomDesc.pause = 1
                    else
                      roomDesc.hideCell = 0
                      roomDesc.pause = 0
                    end
                  end
                  if roomDesc and roomDesc.connect_mode == filterConnectMode and (roomDesc.public_type or 0) == 0 then
                    local t_extra = JSON:decode(roomDesc.extraData)
                    if t_extra then
                      do
                        local curVersion = math.floor(GetClientInfo():GetClientVersion() / 256)
                        local roomVersion = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
                        if curVersion <= roomVersion then
                          table.insert(roomList, roomDesc)
                          break
                        end
                        print("\230\153\174\233\128\154\232\129\148\230\156\186\230\136\191\233\151\180 Harkey low version room: ", curVersion, roomVersion, t_extra.version)
                      end
                      break
                    end
                    print("\230\153\174\233\128\154\232\129\148\230\156\186\230\136\191\233\151\180 t_extra is nil")
                  end
                end
                break
              end
            end
          end
          if GetShowCloudRoomABTest() and "table" == type(ret.rent) then
            MiniLog("Harkey RoomService:ReqRoomListByMapNew rent: ", #ret.rent)
            for _, data in ipairs(ret.rent) do
              local curVersion = math.floor(GetClientInfo():GetClientVersion() / 256)
              local roomVersion = math.floor(GetClientInfo():clientVersionFromStr(data.roomVersion) / 256)
              if curVersion <= roomVersion then
                local roomDesc = data
                roomDesc.is_cloud = true
                table.insert(roomList, roomDesc)
              else
                print("\230\136\191\233\151\180\232\175\166\230\131\133\228\184\141\230\152\190\231\164\186\228\186\145\230\136\191\233\151\180\239\188\140\231\137\136\230\156\172\229\143\183\228\184\141\228\184\128\230\160\183")
              end
            end
          end
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return roomList, prinum, requestid
end

function RoomService:ReqQueryCenterRoomServer(spData)
  spData = spData or {}
  local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "query_uinindex_server"):addparam("op_uin", AccountManager:getUin()):finish()
  local retStr = self:SyncRpcRaw(url, spData.outtime or nil, spData.showLoadLoop)
  return retStr
end

function RoomService:GetRoomType(roomInfo)
  if roomInfo then
    if roomInfo.is_cloud then
      return AllRoomManager.RoomType.QuickupCloudServer
    elseif roomInfo.is_personal or roomInfo._k_ then
      return AllRoomManager.RoomType.CloudServer
    elseif roomInfo.owneruin then
      return AllRoomManager.RoomType.Normal
    end
  end
end

function RoomService:GetRoomTypeByID(roomID)
  roomID = tostring(roomID)
  if tonumber(roomID) then
    return AllRoomManager.RoomType.Normal
  elseif string.match(roomID, "^%d+_%d+$") then
    return AllRoomManager.RoomType.CloudServer
  elseif string.match(roomID, "^%d+_.+$") then
    return AllRoomManager.RoomType.QuickupCloudServer
  end
end

function RoomService:GetRoomMaps(gameLabel, showLoadLoop, spData, extraData)
  MiniLog("Get room maps invoke", debug.traceback())
  local requestid
  if generateRequestID then
    requestid = generateRequestID()
  end
  local record_msg = {
    code = ETechRecordCode.OK,
    msg = {}
  }
  if extraData and extraData.request_id then
    record_msg.request_id = extraData.request_id
  end
  local roomMaps = {}
  local errorTip
  local label = 1
  spData = spData or {}
  self.isReqRoomMaps = true
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:GetRoomMaps " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if total_cost_time and is_room_onshow then
        DebugCostTimePrint("\232\129\148\230\156\186\229\164\167\229\142\133-GetRoomMaps>step2.1 \232\176\131\231\148\168loginRoomServer ", ",total=", math.ceil((socket:gettime() - total_cost_time) * 1000))
      end
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 15)
        if total_cost_time and is_room_onshow then
          DebugCostTimePrint("\232\129\148\230\156\186\229\164\167\229\142\133-GetRoomMaps>step2.3 \231\173\137\229\190\133loginRoomServer ", ",total=", math.ceil((socket:gettime() - total_cost_time) * 1000))
        end
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local uin_ = AccountManager:getUin() or get_default_uin()
        local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "get_map_list_oversea"):addparam("game_label", gameLabel):addparam("time", os.time()):addparam("uin", uin_):finish()
        if requestid then
          url = url .. "&" .. "requestid=" .. requestid .. "&country=" .. get_game_country() .. "&lang=" .. get_game_lang()
        end
        local screen_res
        if GetClientInfo().getMobilePhoneInfo then
          local infoJson = GetClientInfo():getMobilePhoneInfo()
          if infoJson then
            local t_info = JSON:decode(infoJson)
            if t_info then
              screen_res = t_info.WindowWidth .. "*" .. t_info.WindowHeigh
            end
          end
        end
        url = url .. "&device_id=" .. (GetClientInfo().getDeviceID and GetClientInfo():getDeviceID() or "") .. "&device_model=" .. gFunc_getOnlyDeviceModel() .. "&os_type=" .. GetClientInfo():getPlatformStr() .. "&channel=" .. GetClientInfo():getApiId() .. "&hardware_os=" .. (screen_res or "")
        local DeviceRegisterInfo = {}
        if not GetClientInfo():isPC() then
          local infostr = MINIW__GetDeviceRegisterInfo()
          local t_info = JSON:decode(infostr)
          if t_info then
            if GetClientInfo():isApple() then
              print("----------------- room device regiterInfo !")
              print(t_info)
            end
            if GetClientInfo():isAndroid() then
              g_ASLog("----------------- room device regiterInfo !")
              g_ASLog(t_info)
            end
            DeviceRegisterInfo = t_info
          end
        else
          DeviceRegisterInfo = OverseaInfoReportMgr:GetInst():GetDeviceRegisterInfo()
        end
        if DeviceRegisterInfo and next(DeviceRegisterInfo) then
          url = url .. "&device_time_first=" .. DeviceRegisterInfo.first_time or ""
          url = url .. "&device_time_lastlogin=" .. DeviceRegisterInfo.last_time or ""
          url = url .. "&country_ip=" .. get_country_ip() or ""
          url = url .. "&country_os=" .. get_game_country_os() or ""
        else
          url = url .. "&device_time_first=&device_time_lastlogin=&country_ip=&country_os="
        end
        url = url .. "&uin_time_region=" .. AccountManager:get_account_create_time() .. "&uin_time_lastlogin=" .. AccountManager:get_account_afk_time()
        local ispc = GetClientInfo():isPC()
        local AdCampaingInfo = MINIW__GetAdCampaignInfo()
        if AdCampaingInfo and not ispc then
          local t_info = JSON:decode(AdCampaingInfo)
          if t_info then
            if GetClientInfo():isApple() then
              print("----------------- room adcampaing info !")
              print(t_info)
            end
            if GetClientInfo():isAndroid() then
              g_ASLog("----------------- room adcampaing info !")
              g_ASLog(t_info)
            end
            url = url .. "&campaign_id=" .. t_info.campaign_id or ""
            url = url .. "&campaign=" .. t_info.campaign or ""
            url = url .. "&deep_link_content=" .. t_info.deep_link_value_content_id or ""
            url = url .. "&af_id=" .. MINIW__GetFlyerUID()
            url = url .. "&ad_id=" .. MINIW__GetIDFA()
          else
            url = url .. "&campaign_id=&campaign=&deep_link_content=&af_id=&ad_id="
          end
        else
          url = url .. "&campaign_id=&campaign=&deep_link_content=&af_id=&ad_id="
        end
        if GetClientInfo():isAndroid() then
          g_ASLog("-------- room service ---- url " .. url)
        end
        local retStr, user_data, http_data = self:SyncRpcRaw(url, 30, false, {
          request_id = record_msg.request_id
        })
        if total_cost_time and is_room_onshow then
          DebugCostTimePrint("\232\129\148\230\156\186\229\164\167\229\142\133-GetRoomMaps>step4 \232\191\148\229\155\158get_map_list_oversea ", ",total=", math.ceil((socket:gettime() - total_cost_time) * 1000))
        end
        if http_data then
          record_msg.msg.http_code = http_data.http_code
          if http_data.http_code ~= 200 then
            record_msg.msg.http_url = url
            if http_data.http_code == 0 then
              record_msg.msg.code = ETechRecordCode.Bad_Network
            end
          end
        end
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" then
          if ret.result == 0 then
            roomMaps = ret.list or {}
          else
            record_msg.code = ETechRecordCode.Undifined_Error
            if ret.result then
              record_msg.msg.detail = "result ~= 0 =" .. tostring(ret.result)
            else
              record_msg.msg.detail = "result is empty"
            end
          end
        else
          record_msg.code = ETechRecordCode.Data_ERROR
        end
      end
    end
  end
  self.isReqRoomMaps = false
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  self:FilterShieldMaps(roomMaps)
  return roomMaps, gameLabel, requestid, record_msg
end

function RoomService:FilterShieldMaps(roomMaps)
  if #roomMaps == 0 then
    return
  end
  local shieldMaps = getkv("MapShield") or {}
  for i = #roomMaps, 1, -1 do
    for j = 1, #shieldMaps do
      if tostring(roomMaps[i].map_type) == tostring(shieldMaps[j].value) then
        table.remove(roomMaps, i)
        break
      end
    end
  end
end

function RoomService:GetIsReqRoomMaps()
  return self.isReqRoomMaps
end

function RoomService:GetHotSimpleMaps(gameLabel, flushpos, host_type, showLoadLoop, spData)
  local simpleMaps = {}
  local errorTip, requestid
  spData = spData or {}
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:GetHotSimpleMaps " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 2)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local uin_ = AccountManager:getUin() or get_default_uin()
        local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "query_hot_map"):addparam("flush_pos", flushpos):addparam("game_label", gameLabel):addparam("host_type", host_type):finish()
        local retStr = self:SyncRpcRaw(url, spData.outtime or nil, false)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and ret.result == 0 then
          simpleMaps = ret.hot_map or {}
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return simpleMaps
end

function RoomService:GetCollectRooms(spData)
  local normalRooms = {}
  local cloudRooms = {}
  local errorTip, requestid
  spData = spData or {}
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:GetCollectRooms " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  repeat
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 2)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        do
          local filterConnectMode = spData.connect_mode or 0
          if AccountManager:getAccountData():getCollectUinNum() == 0 then
          else
            self:InsertSyncWaitingStatus(true, genkey)
            if not AccountManager:requestRoomListByCollect(genkey) then
              self:InsertSyncWaitingStatus(false, genkey)
            else
              if self:FindSyncWaitingStatus(genkey) then
                local code, _ret = threadpool:wait(gid, spData.outtime or 4)
                if code ~= ErrorCode.OK or _ret ~= genkey then
              end
              else
                local num = AccountManager:getNumRoom()
                for index = 1, num do
                  local roomDesc = AccountManager:getIthRoom(index - 1)
                  if roomDesc and roomDesc.connect_mode == filterConnectMode then
                    table.insert(normalRooms, AllRoomManager:TransNormalRoomToLuaTb(roomDesc))
                  end
                end
                do break end -- pseudo-goto
                break -- pseudo-goto
              end
            end
          end
        end
      end
    end
  until true
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return normalRooms
end

function RoomService:GetRoomMapsByWids(wids, showLoadLoop, spData)
  local roomMaps = {}
  local errorTip
  spData = spData or {}
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:GetRoomMapsByWids " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  if not wids or not next(wids) then
  else
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 2)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local uin_ = AccountManager:getUin() or get_default_uin()
        local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "get_map_list_by_ids"):addparam("map_ids", table.concat(wids, ",")):addparam("time", os.time()):addparam("uin", uin_):finish()
        local retStr = self:SyncRpcRaw(url, spData.outtime or nil, false)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and ret.result == 0 then
          roomMaps = ret.list or {}
        end
        for index, value in ipairs(roomMaps) do
          if "table" == type(value) and value.map_type then
            self.m_RoomMapLabelCache[value.map_type] = value.label
          end
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return roomMaps
end

function RoomService:GetAIUrlByMatchingType(mapwid, type, requestid)
  type = type or {}
  local uin_ = AccountManager:getUin() or get_default_uin()
  local frameValue = GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer)
  local url
  if type.onlyCloud then
    url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("apdqs", 1):addparam("cmd", "get_map_room_list_by_section"):addparam("map_id", mapwid):addparam("requestid", requestid or 0):addparam("time", os.time()):addparam("uin", uin_):finish()
  else
    url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "get_map_room_list"):addparam("frame", frameValue):addparam("map_type", mapwid):addparam("time", os.time()):addparam("uin", uin_):finish()
    url = url .. "&apdqs=1"
    if requestid then
      url = url .. "&" .. "requestid=" .. requestid
    end
  end
  return self:AppenAiRecommendSwitchArg(url)
end

function RoomService:ReqAutoMatchRoomsAi(mapwid, showLoadLoop, spData)
  if not mapwid then
    return {}, 0
  end
  local roomList = {}
  local errorTip
  local prinum = 0
  spData = spData or {}
  local requestid
  if generateRequestID then
    requestid = generateRequestID()
  end
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:ReqAutoMatchRoomsAi " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 2)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local filterConnectMode = spData.connect_mode or 0
        local url = self:GetAIUrlByMatchingType(mapwid, spData.matchingType, requestid)
        print("RoomService:ReqAutoMatchRoomsAi")
        local retStr = self:SyncRpcRaw(url, spData.outtime or nil, false)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" then
          prinum = ret.prinum or 0
          if ret.roomlist then
            for index, data in ipairs(ret.roomlist) do
              local roomType = self:GetRoomType(data)
              if roomType then
                local roomDesc = data
                table.insert(roomList, roomDesc)
              else
                local roomDesc = AllRoomManager:TransHttpNormalRoomNotAdd(data)
                if roomDesc and roomDesc.connect_mode == filterConnectMode and (roomDesc.public_type or 0) == 0 then
                  table.insert(roomList, roomDesc)
                end
              end
            end
          end
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return roomList, prinum, requestid
end

function RoomService:GetAppendQuickupPostData(appendTb, formatType)
  local tb = {}
  local postStr = ""
  if "table" == type(appendTb) then
    for key, value in pairs(appendTb) do
      tb[key] = value
    end
  elseif "string" == type(appendTb) then
    postStr = appendTb
  end
  tb.uin = tb.uin or AccountManager:getUin() or 0
  local version = GetCloudServerVersion()
  tb.version = GetClientInfo():clientVersionToStr(version)
  tb.apiid = GetClientInfo():getApiId() or "nil"
  tb.cltapiid = tb.apiid
  tb.cltversion = version
  tb.country = get_game_country() or "nil"
  tb.language = get_game_lang() or "nil"
  tb.log_id = get_log_id() or "nil"
  tb.session_id = get_session_id() or "nil"
  tb.env = get_game_env()
  tb.appid = Get_Application_ID()
  tb.channel = tb.apiid
  if not tb.game_session_id then
    tb.game_session_id = get_game_session_id() or "nil"
  end
  local s2, _, ps2t = get_login_sign(tb.uin)
  tb.s2t = ps2t or "nil"
  tb.ts = os.time() or "nil"
  tb.auth = gFunc_getmd5(s2 .. tb.ts)
  if formatType == "json" then
    local ok, jsonStr = pcall(JSON.encode, JSON, tb)
    postStr = jsonStr or ""
  else
    local isFirst = #postStr == 0
    for key, value in pairs(tb) do
      postStr = postStr .. (isFirst and "" or "&") .. key .. "=" .. value
      isFirst = false
    end
  end
  MiniLog("GetAppendQuickupPostData  " .. postStr)
  return postStr
end

function RoomService:ReqMapCloudRoomInfo(mapwids, callback, userData)
  DebugRoomPrint("[RoomService:ReqMapCloudRoomInfo]\232\175\183\230\177\130\228\186\145\230\156\141\230\136\191\233\151\180\228\191\161\230\129\175 mapwids=", mapwids, gDebugTraceback())
  local retTab = {}
  if "table" ~= type(mapwids) or not next(mapwids) then
    if callback then
      callback(retTab, userData)
    end
    return retTab
  end
  local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
  self:InsertSyncWaitingStatus(true, genkey)
  if not AccountManager:loginRoomServer(false, 0, genkey) then
    print("loginRoomServer failed")
    if callback then
      callback(retTab, userData)
    end
    return retTab
  end
  local url = ""
  local baseUrl = GetCloudServerByCountryCode("apiUrl")
  if not baseUrl or type(baseUrl) ~= "string" then
    if get_game_env() == 10 then
      baseUrl = "https://cs-apiserver-hk.miniworldgame.com"
    else
      baseUrl = "test-cs-apiserver-sg.miniworldplus.com:8002"
    end
  end
  if not baseUrl then
    return retTab
  end
  local reqAddPath = UrlPath:GetPath(UrlPathConf.QueryCloudRoomInfo)
  if not reqAddPath or type(reqAddPath) ~= "string" then
    reqAddPath = "api/v2/map/queryMapPlayerCount"
  end
  local append_param_str = "signType=client"
  for index, value in ipairs(mapwids) do
    append_param_str = append_param_str .. "&aid=" .. value
  end
  append_param_str = append_param_str .. "&area=oversea"
  local postStr = self:GetAppendQuickupPostData(append_param_str)
  local url = string.format("%s/%s", baseUrl, reqAddPath)
  DebugRoomPrint("\232\175\183\230\177\130\228\186\145\230\156\141\230\136\191\233\151\180\230\149\176\230\141\174 cloud room url=", url, ",postStr=", postStr)
  local request_id
  if not userData then
    userData = {
      request_id = gen_gid()
    }
  elseif not userData.request_id then
    userData.request_id = gen_gid()
  end
  request_id = userData.request_id
  local requestKey = tostring(request_id)
  local retStr = self:SyncRpcPost(url, postStr, 15, false)
  DebugRoomPrint("RoomService:ReqMapCloudRoomInfo]\232\175\183\230\177\130\228\186\145\230\156\141\230\136\191\233\151\180\228\191\161\230\129\175 cloud room response")
  if not retStr then
    DebugRoomPrint("not retStr")
  else
    repeat
      local ok, ret = pcall(JSON.decode, JSON, retStr)
      if not ok or type(ret) ~= "table" or type(ret.data) ~= "table" then
        DebugRoomPrint("retStr is not table or json")
      else
        local data = ret.data
        if type(data.list) ~= "table" then
          DebugRoomPrint("data.list is not table")
        else
          for _, value in ipairs(data.list) do
            if "table" == type(value) then
              if value.aid then
                retTab[tostring(value.aid)] = {
                  player_count = value.online or 0,
                  room_count = value.roomCount or 0,
                  cid = value.aid
                }
              else
                DebugRoomPrint("value.aid is nil")
              end
            else
              DebugRoomPrint("value is not table")
            end
          end
          break -- pseudo-goto
        end
      end
    until true
  end
  if callback then
    callback(retTab, userData)
  end
  return retTab
end

function RoomService:ReqMapNormalRoomInfo(mapwids, callback, userData)
  DebugRoomPrint("[RoomService:ReqMapNormalRoomInfo]\232\175\183\230\177\130\233\157\158\228\186\145\230\156\141\230\136\191\233\151\180\228\191\161\230\129\175 mapwids=", mapwids)
  local retTab = {}
  if "table" ~= type(mapwids) or not next(mapwids) then
    if callback then
      callback(retTab, userData)
    end
    return retTab
  end
  local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
  self:InsertSyncWaitingStatus(true, genkey)
  if not AccountManager:loginRoomServer(false, 0, genkey) then
    print("loginRoomServer failed")
    if callback then
      callback(retTab, userData)
    end
    return retTab
  end
  if self:FindSyncWaitingStatus(genkey) then
    local code, _ret = threadpool:wait(gid, 2)
    if code ~= ErrorCode.OK or _ret ~= genkey then
      if code ~= ErrorCode.OK then
        print("code ~= ErrorCode.OK code=", code)
      end
      if _ret ~= genkey then
        print("_ret ~= genkey _ret=", _ret)
      end
      if callback then
        callback(retTab, userData)
      end
      return retTab
    end
  end
  local uin_ = AccountManager:getUin()
  local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("channel", GetClientInfo():getApiId()):addparam("cmd", "query_map_player_count"):addparam("country", get_game_country() or "nil"):addparam("language", get_game_lang() or "nil"):addparam("map_ids", table.concat(mapwids, ",")):addparam("time", os.time()):finish()
  print("\232\175\183\230\177\130\233\157\158\228\186\145\230\156\141\230\136\191\233\151\180\230\149\176\230\141\174 url=", url)
  local request_id
  if not userData then
    userData = {
      request_id = gen_gid()
    }
  elseif not userData.request_id then
    userData.request_id = gen_gid()
  end
  request_id = userData.request_id
  local requestKey = tostring(request_id)
  local retStr = self:SyncRpcRaw(url, nil, true, userData)
  DebugRoomPrint("\232\175\183\230\177\130\233\157\158\228\186\145\230\156\141\230\136\191\233\151\180\230\149\176\230\141\174 normal room retStr " .. tostring(retStr))
  if not retStr then
    print("not retStr")
  else
    repeat
      local ok, ret = pcall(JSON.decode, JSON, retStr)
      if not ok or type(ret) ~= "table" or type(ret.data) ~= "table" then
        print("retStr is not table or json")
      else
        local data = ret.data
        if type(data.list) ~= "table" then
          print("data.list is not table")
        else
          for _, value in ipairs(data.list) do
            if "table" == type(value) and value.aid then
              retTab[tostring(value.aid)] = {
                player_count = value.online or 0,
                room_count = value.roomcnt or 0,
                cid = value.aid
              }
              if not GetShowCloudRoomABTest() and retTab[tostring(value.aid)].room_count == 0 then
                DebugRoomPrint("\231\187\159\232\174\161\228\186\134\232\191\183\228\189\160\233\152\159\233\149\191")
                retTab[tostring(value.aid)].room_count = 1
              end
            end
          end
          break -- pseudo-goto
        end
      end
    until true
  end
  if callback then
    callback(retTab, userData)
  end
  return retTab
end

function RoomService:GetFastEnterMapID(gameLabel, showLoadLoop)
  local requestid
  if generateRequestID then
    requestid = generateRequestID()
  end
  local mapID
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:GetFastEnterMapID " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 15)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local uin_ = AccountManager:getUin() or get_default_uin()
        local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "get_fast_map_list"):addparam("game_label", gameLabel):addparam("time", os.time()):addparam("uin", uin_):finish()
        if requestid then
          url = url .. "&" .. "requestid=" .. requestid .. "&country=" .. get_game_country() .. "&lang=" .. get_game_lang()
        end
        local retStr, user_data, http_data = self:SyncRpcRaw(url, 6, false)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and ret.result == 0 then
          mapID = ret.map_id
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return mapID
end

function RoomService:GetFastEnterRoomID(mapId, showLoadLoop)
  local requestid
  if generateRequestID then
    requestid = generateRequestID()
  end
  local data = {}
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  local loopTag = "file:RoomService - func:GetFastEnterRoomID " .. gen_gid()
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  do
    local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
    self:InsertSyncWaitingStatus(true, genkey)
    if not AccountManager:loginRoomServer(false, 0, genkey) then
    else
      if self:FindSyncWaitingStatus(genkey) then
        local code, _ret = threadpool:wait(gid, 15)
        if code ~= ErrorCode.OK or _ret ~= genkey then
      end
      else
        local uin_ = AccountManager:getUin() or get_default_uin()
        local url = AllRoomManager:CreateRoomServerRequest("/server/room"):addparam("cmd", "get_room_match_list"):addparam("map_id", mapId):addparam("time", os.time()):addparam("uin", uin_):finish()
        if requestid then
        end
        url = url .. "&rent_zone=" .. GetCloudServerZone()
        MiniLog("Harkey work_hall_quickmatch url: ", url)
        local retStr, user_data, http_data = self:SyncRpcRaw(url, 6, false)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and ret.result == 0 then
          data = ret.data or {}
          MiniLog("Harkey work_hall_quickmatch data: ", data.room_list)
        end
      end
    end
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return data
end

function RoomService:ReqQuickUpMapPlayerCount(mapwids, spData)
  spData = spData or {}
  local retTab = {}
  if "table" ~= type(mapwids) or not next(mapwids) then
    return retTab
  end
  local failedCode = 13
  local url = self:GetQuickupRentApiBaseUrl("api/v1/map/queryMapPlayerCount")
  spData.outtime = spData.outtime or 15
  local postStr = "area=inland"
  for index, value in ipairs(mapwids) do
    postStr = postStr .. "&aid=" .. value
  end
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2)
  print("ReqQuickUpMapPlayerCount retStr " .. tostring(retStr))
  if not retStr then
  else
    repeat
      local ok, ret = pcall(JSON.decode, JSON, retStr)
      if not ok or type(ret) ~= "table" or type(ret.data) ~= "table" then
      else
        local data = ret.data
        if type(data.list) ~= "table" then
        else
          for _, value in ipairs(data.list) do
            if "table" == type(value) and value.aid then
              retTab[tostring(value.aid)] = tonumber(value.online)
              self.m_quickupRentPlayerNum[tostring(value.aid)] = tonumber(value.online)
            end
          end
          break -- pseudo-goto
        end
      end
    until true
  end
  return retTab
end

function RoomService:ReqQuickUpPlayerRoomInfoByUin(uin, spData)
  spData = spData or {}
  if not uin then
    return nil
  end
  local failedCode = 13
  local url = self:GetQuickupRentApiBaseUrl("/api/v1/player/queryPlayerRoomInfo")
  spData.outtime = spData.outtime or 15
  local postStr = "desUin=" .. uin .. "&area=oversea"
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, spData.loadLoopType or 2)
  print("ReqQuickUpPlayerRoomInfo retStr " .. tostring(retStr))
  if not retStr then
    standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
      standby3 = "queryPlayerRoomInfo retstr null"
    })
  else
    local ok, temp = pcall(JSON.decode, JSON, retStr)
    if not ok or temp.code ~= 0 or type(temp) ~= "table" or type(temp.data) ~= "table" then
      if temp then
        SetErrCode(temp.code)
        standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
          standby3 = "queryPlayerRoomInfo: " .. temp.code
        })
      end
    else
      return temp.data
    end
  end
  return nil
end

function RoomService:ReqLittleGameMapPlayerCount(mapwids, spData)
  spData = spData or {}
  local retTab = {}
  if "table" ~= type(mapwids) or not next(mapwids) then
    return retTab
  end
  local url = ""
  local baseUrl = GetCloudServerByCountryCode("apiUrl")
  if not baseUrl or type(baseUrl) ~= "string" then
    if get_game_env() == 10 then
      baseUrl = "https://cs-apiserver-hk.miniworldgame.com"
    else
      baseUrl = "test-cs-apiserver-sg.miniworldplus.com:8002"
    end
  end
  if not baseUrl then
    return retTab
  end
  url = baseUrl .. "/api/v2/map/queryMapPlayerCount"
  spData.outtime = spData.outtime or 15
  local append_param_str = "signType=client"
  for index, value in ipairs(mapwids) do
    append_param_str = append_param_str .. "&aid=" .. value
  end
  append_param_str = append_param_str .. "&area=oversea"
  local postStr = self:GetAppendQuickupPostData(append_param_str)
  print("--RoomService:ReqLittleGameMapPlayerCount--url-postStr-", url, postStr)
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2)
  print("--RoomService:ReqLittleGameMapPlayerCount--retStr= ", retStr)
  if not retStr then
  else
    repeat
      local ok, ret = pcall(JSON.decode, JSON, retStr)
      if not ok or type(ret) ~= "table" or type(ret.data) ~= "table" then
      else
        local data = ret.data
        if type(data.list) ~= "table" then
        else
          for _, value in ipairs(data.list) do
            if "table" == type(value) and value.aid then
              retTab[tostring(value.aid)] = tonumber(value.online)
              self.m_littleGamePlayerNum[tostring(value.aid)] = tonumber(value.online)
            end
          end
          break -- pseudo-goto
        end
      end
    until true
  end
  return retTab
end

function RoomService:ReqQuickUpPlayerRoomInfo(uin, spData)
  spData = spData or {}
  if not uin then
    return nil
  end
  local failedCode = 13
  local url = self:GetQuickupRentApiBaseUrl("/api/v1/player/queryPlayerRoomInfo")
  spData.outtime = spData.outtime or 15
  local postStr = "desUin=" .. uin .. "&area=oversea"
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, spData.loadLoopType or 2)
  print("ReqQuickUpPlayerRoomInfo retStr " .. tostring(retStr))
  if not retStr then
    standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
      standby3 = "queryPlayerRoomInfo retstr null"
    })
  else
    local ok, temp = pcall(JSON.decode, JSON, retStr)
    if not ok or temp.code ~= 0 or type(temp) ~= "table" or type(temp.data) ~= "table" then
      if temp then
        SetErrCode(temp.code)
        standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
          standby3 = "queryPlayerRoomInfo: " .. temp.code
        })
      end
    else
      local roomDesc = self:ReqQueryQuickupCSRoom(temp.data.roomId, spData)
      if not roomDesc then
        standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
          standby3 = "roomDesc is nil"
        })
      else
        if "table" == type(temp.data.Extra) then
          roomDesc.Extra = temp.data.Extra
        end
        return roomDesc
      end
    end
  end
  return nil
end

function RoomService:ReqListAllRoomInfo(aid, spData)
  spData = spData or {}
  if not aid then
    return nil
  end
  local postStr = {aid = aid}
  local md5 = gFunc_getmd5(JSON:encode(postStr))
  local url = self:GetQuickupRentApiv2BaseUrl("api/v2/room/listAllRoom", md5)
  postStr = self:GetAppendQuickupPostData(postStr)
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, spData.loadLoopType or 2)
  print("ReqListAllRoomInfo retStr " .. tostring(retStr))
  if not retStr then
  else
    local ok, temp = pcall(JSON.decode, JSON, retStr)
    if not ok or temp.code ~= 0 or type(temp) ~= "table" or type(temp.data) ~= "table" then
    else
      return temp.data
    end
  end
  return nil
end

function RoomService:ReqCreateQuickupCSRoomByMap(mapwid, spData)
  spData = spData or {}
  if not mapwid then
    return false, nil, -1
  end
  local failedCode = 13
  local baseUrl = self:GetQuickupRentBaseUrlExt()
  spData.outtime = spData.outtime or 30
  local reqAddPath = ""
  if useSwagger then
    reqAddPath = UrlPath:GetPath(UrlPathConf.CloudUrlCreate)
  else
    reqAddPath = "v1/room/create"
  end
  local url = baseUrl .. reqAddPath
  local append = string.format("%s=%s&%s=%s&%s=%s&%s=%s", "aid", tostring(mapwid), "max_player", tostring(spData.maxPeople or 6), "mode", tostring(spData.authority or 6), "style", tostring(spData.style or 0))
  local postStr = self:GetAppendQuickupPostData(append)
  MiniLog("ReqJoinQuickupCSRoomByMap postStr " .. tostring(postStr))
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2)
  MiniLog("ReqJoinQuickupCSRoomByMap retStr " .. tostring(retStr))
  local tips = GetS(35888)
  if not retStr then
  else
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or ret.code ~= 0 then
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
      else
        ret.port = port
        return self:inFunc_ReqStartJoinQuickupRent(ret, spData, true)
      end
    end
  end
  return false, tips, failedCode
end

function RoomService:ReqCreateCloudRoomByMap(mapwid, spData)
  spData = spData or {}
  if not mapwid then
    return false, nil, -1
  end
  local failedCode = 13
  local baseUrl = self:GetQuickupRentBaseUrl(spData.rentDebug)
  spData.outtime = spData.outtime or 15
  local url = baseUrl .. "v2/room/create"
  local lua_game_session_id = gGenerateGameSessionId(mapwid)
  local append = {
    appid = 1000,
    aid = mapwid,
    max_player = spData.maxPeople or 6,
    mode = spData.authority or 6,
    style = spData.style or 0,
    password = tostring(spData.password or ""),
    game_session_id = lua_game_session_id
  }
  local postStr = self:GetAppendQuickupPostData(append)
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2)
  print("ReqCreateQuickupCSRoomByMap retStr " .. tostring(retStr))
  local tips = GetS(35888)
  if not retStr then
  else
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or ret.code ~= 0 then
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
      else
        ret.port = port
        return self:inFunc_ReqStartJoinQuickupRent(ret, spData, {standby3 = 2, lua_game_session_id = lua_game_session_id}, spData.password)
      end
    end
  end
  return false, tips, failedCode
end

function RoomService:ReqForceJoinQuickupCSRoomByMap(mapwid, spData, ...)
  spData = spData or {}
  spData.forceQuickUpCSRoom = true
  return self:ReqJoinQuickupCSRoomByMap(mapwid, spData, ...)
end

function RoomService:ReqJoinQuickupCSRoomByMap(mapwid, spData, desc, bkg)
  spData = spData or {}
  if not mapwid or not spData.forceQuickUpCSRoom and not self:CheckMapSupportQuickupRent(mapwid) then
    return false, nil, -1
  end
  local failedCode = 13
  local baseUrl = self:GetQuickupRentBaseUrl()
  spData.outtime = spData.outtime or 15
  local reqAddPath = ""
  if useSwagger then
    reqAddPath = UrlPath:GetPath(UrlPathConf.CloudUrlGet)
  else
    reqAddPath = "/v1/room/get"
  end
  local url = baseUrl .. reqAddPath
  local postStr = self:GetAppendQuickupPostData("aid=" .. mapwid)
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2, desc, bkg)
  print("ReqJoinQuickupCSRoomByMap retStr " .. tostring(retStr))
  local tips = GetS(35888)
  if not retStr then
  else
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or ret.code ~= 0 then
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
      else
        ret.port = port
        return self:inFunc_ReqStartJoinQuickupRent(ret, spData, true)
      end
    end
  end
  return false, tips, failedCode
end

function RoomService:ReqJoinQuickupCSRoomByMultiTeleport(content, callBack)
  local mapwid = content.mapid
  local members = content.members
  local position = content.pos
  local reqBody = content.body
  local country = content.country or gFunc_getCountry()
  print("ReqJoinQuickupCSRoomByMultiTeleport req ", mapwid, members, position, reqBody, content.country)
  local baseUrl = GetCloudServerByCountryCode("", country)
  if country and country == "CN" then
    baseUrl = string.gsub(baseUrl, "https", "http")
  end
  local params = {
    msgtype = 2,
    members = members,
    pos = position
  }
  local teammate = deep_copy_table(members)
  teammate[#teammate] = nil
  local memberStr = table.concat(teammate, ",")
  local reqAddPath = ""
  local postStr = ""
  if useSwagger then
    reqAddPath = UrlPath:GetPath(UrlPathConf.CloudUrlGet)
    local extParam = {
      channel = GetClientInfo():getApiId(),
      appid = "1002"
    }
    local extParamStr = httpServer:GetParamStrEncode(extParam)
    postStr = reqBody .. "&" .. extParamStr .. "&aid=" .. mapwid .. "&teammate=" .. memberStr .. "&trans_msg=" .. table2json(params)
  else
    reqAddPath = "v1/room/get"
    postStr = reqBody .. "&aid=" .. mapwid .. "&teammate=" .. memberStr .. "&trans_msg=" .. table2json(params)
  end
  local url = string.format("%s/%s", baseUrl, reqAddPath)
  print("ReqJoinQuickupCSRoomByMultiTeleport postStr ", url, postStr)
  local retStr = self:SyncRpcPost(url, postStr, 15, false, 2)
  print("ReqJoinQuickupCSRoomByMultiTeleport retStr ", retStr)
  local errCode = 0
  local ret
  if not retStr then
    errCode = 1
  else
    local ok
    ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or ret.code ~= 0 then
      errCode = 2
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
        errCode = 3
      else
        ret.port = port
      end
    end
  end
  if callBack then
    callBack(errCode, ret)
  end
end

function RoomService:ReqJoinDesQuickupCSRoom(roomid, spData)
  if not roomid then
    return false, nil, -1
  end
  local failedCode = 13
  local baseUrl = self:GetQuickupRentBaseUrl()
  spData = spData or {}
  spData.outtime = spData.outtime or 6
  local reqAddPath = ""
  if useSwagger then
    reqAddPath = UrlPath:GetPath(UrlPathConf.CloudUrlQuery)
  else
    reqAddPath = "/v1/room/query"
  end
  local url = string.format("%s/%s", GetCloudServerByCountryCode(), reqAddPath)
  local postStr = self:GetAppendQuickupPostData("roomid=" .. roomid)
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2)
  MiniLog("ReqJoinDesQuickupCSRoom url ", url)
  MiniLog("ReqJoinDesQuickupCSRoom retStr " .. tostring(retStr))
  local tips = GetS(35888)
  if not retStr then
    standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
      standby3 = string.format("/%s: ret is nil", reqAddPath)
    })
  else
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or ret.code ~= 0 then
      tips = GetS(26014)
      if ret then
        SetErrCode(ret.code)
        standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
          standby3 = string.format("/%s ret: %s", reqAddPath, ret.code)
        })
      end
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
        standReportEvent(28, "MINI_POPUP_FRIENDSINVITE_1", "room_invite_error", "active", {
          standby3 = string.format("/%s port: %s", reqAddPath, port)
        })
      else
        ret.port = port
        return self:inFunc_ReqStartJoinQuickupRent(ret, spData, false)
      end
    end
  end
  return false, tips, failedCode
end

function RoomService:ReqMapSupportQuickupRentMut(mapwids, callback, outtime)
  local baseUrl = GetCloudServerByCountryCode()
  if not baseUrl then
    return
  end
  if "table" ~= type(mapwids) or not next(mapwids) then
    return
  end
  callback = callback or function()
  end
  local url = baseUrl .. "/v1/map/batch_check"
  local postStr = self:GetAppendQuickupPostData()
  local appended = {}
  postStr = postStr .. "&aid="
  for index, value in ipairs(mapwids) do
    if not appended[value] then
      if next(appended) then
        postStr = postStr .. ","
      end
      postStr = postStr .. value
      appended[value] = true
    end
  end
  print("SyncReqMapSupportQuickupRentMut  postStr " .. postStr)
  local retStr = self:SyncRpcPost(url, postStr, outtime or 15, false)
  if retStr then
    print("SyncReqMapSupportQuickupRentMut  ret " .. retStr)
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if ok and type(ret) == "table" then
      return ret
    end
  end
  return nil
end

function RoomService:ReqQueryQuickupCSRoom(roomid, spData)
  if not roomid then
    return nil
  end
  local failedCode = 13
  local baseUrl = GetCloudServerByCountryCode()
  spData = spData or {}
  spData.outtime = spData.outtime or 6
  local reqAddPath = ""
  if useSwagger then
    reqAddPath = UrlPath:GetPath(UrlPathConf.CloudUrlQuery)
  else
    reqAddPath = "/v1/room/query"
  end
  local url = string.format("%s/%s", baseUrl, reqAddPath)
  local append = {roomid = roomid}
  local postStr = self:GetAppendQuickupPostData("roomid=" .. roomid)
  print("-----RoomService:ReqQueryQuickupCSRoom--url--postStr-", url, postStr)
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2)
  print("ReqQueryQuickupCSRoom retStr " .. tostring(retStr))
  if not retStr then
    standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
      standby3 = string.format("%s retstr null", reqAddPath)
    })
  else
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or ret.code ~= 0 then
      if ret then
        SetErrCode(ret.code)
        standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
          standby3 = string.format("%s: %s", reqAddPath, ret.code)
        })
      end
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
        standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
          standby3 = string.format("%s port: %s", reqAddPath, port)
        })
      else
        ret.port = port
        return ret
      end
    end
  end
  return nil
end

function RoomService:ReqCreatePersonalQuickupCSRoom(mapwid, spData)
  spData = spData or {}
  if not mapwid then
    return false, nil, -1
  end
  local failedCode = 13
  local baseUrl = self:GetQuickupRentBaseUrlExt()
  spData.outtime = spData.outtime or 15
  MiniLog("lwtaoP ReqCreatePersonalQuickupCSRoom baseUrl = ", baseUrl, country)
  local url = baseUrl .. "v2/personal_room/create"
  local lua_game_session_id = gGenerateGameSessionId(mapwid)
  local append = {
    appid = 1000,
    aid = mapwid,
    mode = spData.authority or 6,
    style = spData.style or 0,
    password = tostring(spData.password or ""),
    game_session_id = lua_game_session_id,
    appid = "1002"
  }
  local postStr = self:GetAppendQuickupPostData(append)
  MiniLog("lwtaoP ReqCreatePersonalQuickupCSRoom = ", url)
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2)
  MiniLog("ReqCreatePersonalQuickupCSRoom retStr " .. tostring(retStr))
  local tips = GetS(35888)
  if not retStr then
  else
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or ret.code ~= 0 then
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
      else
        ret.port = port
        local password = ret.passwd or ""
        return self:inFunc_ReqStartJoinQuickupRent(ret, spData, {standby3 = 2, lua_game_session_id = lua_game_session_id}, password)
      end
    end
  end
  return false, tips, failedCode
end

function RoomService:ReqCreatePersonalQuickupCSRoomNotEnter(mapwid, spData)
  spData = spData or {}
  if not mapwid then
    return false, nil, -1
  end
  local failedCode = RoomService.failed_code.ROOM_NOT_EXISTS
  local baseUrl = self:GetQuickupRentBaseUrl(spData.rentDebug)
  spData.outtime = spData.outtime or 15
  local url = baseUrl .. "v2/personal_room/create"
  local lua_game_session_id = gGenerateGameSessionId(mapwid)
  local append = {
    aid = mapwid,
    mode = spData.authority or 6,
    style = spData.style or 0,
    password = tostring(spData.password or ""),
    game_session_id = lua_game_session_id,
    scene = "18",
    appid = "1002"
  }
  local postStr = self:GetAppendQuickupPostData(append)
  local loadLoopInfo = {
    showLoadLoop = spData.showLoadLoop,
    loadLoopType = 2
  }
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, loadLoopInfo)
  print("ReqCreatePersonalQuickupCSRoom retStr " .. tostring(retStr))
  local tips = GetS(35888)
  if not retStr then
  else
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" then
      failedCode = RoomService.failed_code.ROOM_NOT_EXISTS
    elseif ret.code ~= 0 then
      failedCode = ret.code * 1000 + RoomService.failed_code.ROOM_NOT_EXISTS
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
        failedCode = RoomService.failed_code.NO_PORT
      else
        ret.port = port
        local password = ret.passwd or ""
        return true, "", failedCode, ret
      end
    end
  end
  tips = self:GetErrorCodeTip(failedCode)
  return false, string.format("%s(%s)", tostring(tips) or "", tostring(failedCode or 0)), failedCode
end

function RoomService:Super_inFunc_ReqStartJoinQuickupRent(roomDesc, spData, appendRptTb, password)
  local failedCode = RoomService.failed_code.ROOM_NOT_EXISTS
  local callRet = false
  local loopTag = "RoomService:inFunc_ReqStartJoinQuickupRent"
  spData = spData or {}
  spData.outtime = spData.outtime or 6
  if nil == spData.showLoadLoop then
    spData.showLoadLoop = true
  end
  local tips = spData.baseTip or GetS(35888)
  if not roomDesc then
  else
    if spData.showLoadLoop then
      ShowLoadLoopFrame2(true, loopTag, spData.outtime)
    end
    local check, checkCode = AllRoomManager:CheckRoomDescCondition(roomDesc, AllRoomManager.RoomType.QuickupCloudServer)
    if not check then
      failedCode = checkCode
      if 20 == checkCode then
        tips = GetS(572)
      elseif 10 == checkCode then
        tips = GetS(566)
      end
    else
      local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
      self:InsertSyncWaitingStatus(true, genkey)
      if not AccountManager:loginRoomServer(false, 0, genkey) then
      else
        if self:FindSyncWaitingStatus(genkey) then
          local code, _ret = threadpool:wait(gid, 2)
          if code ~= ErrorCode.OK or _ret ~= genkey then
        end
        else
          local serverid = roomDesc.roomid
          local ip = roomDesc.ip
          local fromowid = tonumber(roomDesc.aid)
          local curPlayerNum = roomDesc.player_num or 0
          local maxPlayerNum = roomDesc.room_cap or 6
          local port = roomDesc.port
          local room_name = roomDesc.room_name or ""
          if get_game_env() == 1 then
            room_name = "\228\184\128\233\148\174" .. room_name
          end
          if curPlayerNum >= maxPlayerNum then
            tips = GetS(566)
            failedCode = RoomService.failed_code.ROOM_FULL
          else
            local ok, czb_uuid = pcall(tonumber, roomDesc.czb_uuid)
            local cloudRoomModInfo = {
              modurl = roomDesc.mod_url,
              roomMods = roomDesc.room_mods,
              roomUILibs = roomDesc.room_ui_libs,
              czb_uuid = czb_uuid,
              fromowid = fromowid,
              roomAudioConfig = roomDesc.room_audio_config,
              roomTranslate = roomDesc.room_translate
            }
            AccountManager:addRentHostAddress(serverid, ip, port)
            SetCloudRoomModInfo(cloudRoomModInfo)
            local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_SYNC_THREAD_NOTIFY)
            self:InsertSyncWaitingStatus(true, genkey)
            local hostUin = 1000
            if roomDesc.personal == 1 then
              hostUin = tonumber(string.match(roomDesc.roomid or "", "^%d+")) or 1000
            end
            if not AccountManager:requestConnectRentWorld(hostUin, password or "", 0, maxPlayerNum, 0, serverid, genkey) then
              failedCode = RoomService.failed_code.CONNECT_FAILED
            else
              local result = -10
              if self:FindSyncWaitingStatus(genkey) then
                local code, _ret, _result = threadpool:wait(gid, spData.outtime or 2)
                if code ~= ErrorCode.OK or _ret ~= genkey then
                else
                  result = _result
                  failedCode = result
                  if result == 9 then
                    local roomInfo = {
                      isOneKeyRentRoom = true,
                      isRentDebug = spData.rentDebug,
                      room_id = serverid,
                      room_uin = roomDesc.uin or 1000,
                      room_name = room_name,
                      player_count = curPlayerNum,
                      player_max = maxPlayerNum,
                      ver = GetCloudServerVersion(),
                      fromowid = fromowid,
                      act_key = spData.act_key,
                      password = password,
                      personal = roomDesc.personal,
                      teamid = spData.teamid,
                      oriDesc = roomDesc
                    }
                    local reportRoomRule = {
                      fromowid = roomDesc.aid,
                      room_uin = roomDesc.uin or 1000,
                      gameLabel = roomDesc.a,
                      room_id = roomDesc.roomid,
                      worldType = 0,
                      gameLabel = 0,
                      open = roomDesc.public_type == 0,
                      maxPlayers = roomDesc.room_cap,
                      playerNum = roomDesc.player_num,
                      isCloudArchive = false
                    }
                    gCacheRoomInfo(reportRoomRule)
                    EnterWorld_ExtraSet(serverid)
                    if AccountManager:requestJoinRentWorld(0, serverid) then
                      local uin, roomid = 1000, 1
                      if string.len(serverid) < 36 then
                        uin, roomid = getRoomUinAndRoomID(serverid)
                      end
                      GetGameInfo():SetCurrentRentRoomId(roomid)
                      GetGameInfo():SetCurrentRentRoomUin(uin)
                      setCurInRoomName(room_name)
                      RoomInteractiveData.curMapwid = fromowid
                      RoomInteractiveData.connect_mode = 0
                      RoomInteractiveData.curRoomName = room_name
                      RoomInteractiveData.cur_gameLabel = 1
                      if spData.teamid then
                        local teamupSer = GetInst("TeamupService")
                        if teamupSer and teamupSer:IsLeader(AccountManager:getUin()) then
                          teamupSer:NotifyMemberTips(GetS(26081), {
                            AccountManager:getUin()
                          })
                        end
                      end
                      ReqMapInfo({fromowid}, function(maps)
                        local mapInfo
                        if maps and 0 < #maps then
                          mapInfo = maps[1]
                        end
                        if not mapInfo then
                          return
                        end
                        local gamelabel = AllRoomManager:GetRoomLabel(mapInfo.label, mapInfo.worldtype)
                        RoomInteractiveData.cur_gameLabel = gamelabel
                        print("Harkey151 exdataStr: ", gamelabel)
                      end)
                      DeveloperFromOwid = fromowid
                      g_ScreenshotShareRoomDesc = nil
                      if spData.requestid and ReportMgr and ReportMgr.setExpInfo then
                        ReportMgr:setExpInfo(nil, nil, spData.requestid)
                      end
                      if "table" ~= type(appendRptTb) then
                        appendRptTb = {}
                      end
                      reportGameJoinCall(2, roomDesc, appendRptTb)
                      ReportGameJoinLoadCall(2, roomDesc, appendRptTb)
                      MapRewardClass:SetMapsReward(fromowid)
                      CloudRoomEntranceCtrl.CloudServerReport("cloud_join")
                    end
                    RecentlyCSRoom:UpdateRoomInfo(roomInfo.fromowid, "", roomInfo.room_name, 0, 1)
                    RentPermitCtrl:SetRentRoomInfo(roomInfo)
                    local canSaveMapHistory = not GetInst("SocialHallDataMgr"):IsSocialMap(roomInfo.fromowid)
                    if canSaveMapHistory then
                      newlobby_SaveMapHistory(roomInfo.fromowid)
                    end
                    if spData and "function" == type(spData.successCall) then
                      spData.successCall(fromowid, serverid)
                    end
                    local cInterface = GetInst("CreationCenterInterface")
                    if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
                      cInterface:EnterGameCloseCreationCenterFrames()
                    end
                    HideLobby()
                    CloseRoomFrame()
                    GetInst("UIManager"):HideAll()
                    UIFrameMgr:hideAllFrame()
                    ShowLoadingFrame()
                    callRet = true
                  else
                    reportGameJoinCallFailed1(result)
                  end
                  NewBattlePassEventOnTrigger("mulgame")
                end
              end
            end
          end
        end
      end
    end
  end
  if spData.showLoadLoop then
    ShowLoadLoopFrame2(false, loopTag)
  end
  if not callRet then
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinOneKeyCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 250 + failedCode))
  end
  return callRet, string.format("%s(%s)", tostring(tips) or "", tostring(failedCode or 0)), failedCode
end

function RoomService:inFunc_ReqStartJoinQuickupRent(roomDesc, spData, appendRptTb, password)
  print("inFunc_ReqStartJoinQuickupRent  gotoGame params=", roomDesc, spData, appendRptTb, password)
  CloudRoomEntranceCtrl:ClearRoomInfo()
  return self:Super_inFunc_ReqStartJoinQuickupRent(roomDesc, spData, appendRptTb, password)
end

function RoomService:ReqJoinQuickupCSRoomByActivityKey(actkey, spData, desc, bkg)
  local failedCode = 13
  local baseUrl = self:GetQuickupRentBaseUrl()
  spData = spData or {}
  spData.outtime = spData.outtime or 15
  local reqAddPath = ""
  if useSwagger then
    reqAddPath = UrlPath:GetPath(UrlPathConf.CloudUrlGet)
  else
    reqAddPath = "/v1/room/get"
  end
  local url = baseUrl .. reqAddPath
  local postStr = self:GetAppendQuickupPostData("act_id=" .. actkey)
  local retStr = self:SyncRpcPost(url, postStr, spData.outtime, spData.showLoadLoop, 2, desc, bkg)
  print("ReqJoinQuickupCSRoomByActivityKey retStr " .. tostring(retStr))
  local tips = GetS(26102)
  spData.baseTip = tips
  if not retStr then
  else
    local ok, ret = pcall(JSON.decode, JSON, retStr)
    if not ok or type(ret) ~= "table" or ret.code ~= 0 then
    else
      local _, port = pcall(tonumber, ret.port)
      if not port or not (0 < port) then
      else
        ret.port = port
        return self:inFunc_ReqStartJoinQuickupRent(ret, spData)
      end
    end
  end
  return false, tips, failedCode
end

function RoomService:SyncQueryRoomDescByRoomID(roomID)
  if not roomID then
    return nil, GetS(9679)
  end
  local roomType = GetInst("RoomService"):GetRoomTypeByID(roomID)
  local roomDesc
  local errorTips = GetS(9679)
  if roomType == AllRoomManager.RoomType.Normal then
    local roomlist, loginSuc = GetInst("RoomService"):ReqRoomListByUinSync(tonumber(roomID), -1, true, {connect_mode = "any"})
    roomlist = roomlist or {}
    if not loginSuc then
      errorTips = GetS(146)
    else
      roomDesc = roomlist[1]
      errorTips = GetS(55449)
    end
  elseif roomType == AllRoomManager.RoomType.CloudServer then
    local roomUin, rid = getRoomUinAndRoomID(tostring(roomID))
    if roomUin and rid then
      local roomlist, loginSuc = GetInst("RoomService"):ReqRoomListByUinSync(roomUin, rid, true, {connect_mode = "any"})
      roomlist = roomlist or {}
      if not loginSuc then
        errorTips = GetS(146)
      else
        roomDesc = roomlist[1]
      end
    end
  elseif roomType == AllRoomManager.RoomType.QuickupCloudServer then
    local csroomdesc = GetInst("RoomService"):ReqQueryQuickupCSRoom(roomID)
    if csroomdesc and "table" == type(csroomdesc) and next(csroomdesc) then
      csroomdesc.lcl_outTime = os.time() + 1
      roomDesc = csroomdesc
    end
  end
  return roomDesc, errorTips
end

function RoomService:EnterRoomByDesc(reportSlot, ignoreNetState, roomDesc, exData, callBack)
  if roomDesc == nil then
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCommonEvent", MNSandbox.SandboxContext():SetData_Number("code", 204))
    return false
  end
  exData = exData or {}
  if not ignoreNetState and GetClientInfo():getNetworkState() == 2 then
    local function msgCall()
      self:EnterRoomByDesc(reportSlot, true, roomDesc, exData, callBack)
    end
    
    if (not isAbroadEvn or not isAbroadEvn()) and not MiniBaseManager:isMiniBaseGame() then
      MessageBox(7, GetS(21), msgCall)
      return false
    end
  end
  GetInst("UIManager"):Close("NormalRoomDetail")
  local roomName = roomDesc.roomname or roomDesc.room_name or ""
  setCurInRoomName(roomName)
  local genkey = GetInst("UIEvtHook"):GenKeyWithPrefix(self.EVT_GEN_PREFIX_JOIN)
  local roomType = self:GetRoomType(roomDesc)
  if AllRoomManager.RoomType.Normal == roomType then
    if AllRoomManager.filterEnterNormalRoom and not AllRoomManager:filterEnterNormalRoom(roomDesc) then
      return
    end
    if roomDesc.password and roomDesc.password ~= "" then
      if not MiniBaseManager:isMiniBaseGame() then
        self:ShowNormalPassInput(reportSlot, roomDesc, exData, genkey, callBack)
      else
        self:LinkNormalRoomByDesc(roomDesc.password, reportSlot, roomDesc, exData, genkey, callBack)
      end
    else
      self:LinkNormalRoomByDesc("", reportSlot, roomDesc, exData, genkey, callBack)
    end
  elseif AllRoomManager.RoomType.CloudServer == roomType then
    self:EnterCloudRoomByDesc(roomDesc, reportSlot, genkey, callBack)
  elseif AllRoomManager.RoomType.QuickupCloudServer == roomType then
    if not roomDesc.passwd and roomDesc.passwd_md5 and roomDesc.passwd_md5 ~= "" then
      local function passInputCallBack()
      end
      
      function passInputCallBack(password)
        local ret, tips, failedCode = self:ReqJoinDesQuickupCSRoom(roomDesc.roomid, exData.spData, password)
        if not ret and failedCode == 11 then
          ShowGameTips(tips or GetS(567))
          GetInst("UIManager"):Open("RoomPassWordInput", {callBack = passInputCallBack})
        end
      end
      
      if "string" == type(roomDesc.tryPwd) and roomDesc.tryPwd ~= "" then
        passInputCallBack(roomDesc.tryPwd)
      else
        GetInst("UIManager"):Open("RoomPassWordInput", {callBack = passInputCallBack})
      end
    else
      local ret, tips, failedCode
      if exData.notQuery or "number" == type(roomDesc.lcl_outTime) and roomDesc.lcl_outTime >= os.time() then
        ret, tips, failedCode = self:inFunc_ReqStartJoinQuickupRent(roomDesc, exData.spData, {standby3 = 0}, roomDesc.passwd or "")
      else
        ret, tips, failedCode = self:ReqJoinDesQuickupCSRoom(roomDesc.roomid, exData.spData, roomDesc.passwd or "")
      end
      if not ret then
        ShowGameTips(tips or GetS(35888))
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinOneKeyCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 234):SetData_String("msg", tips))
        ReportBeforeJoinFailedCall(tips or GetS(35888))
        return false
      end
    end
  end
  return true
end

function RoomService:ShowNormalPassInput(reportSlot, roomDesc, exData, genkey)
  if roomDesc and genkey then
    local function passInputCallBack(password)
      self:LinkNormalRoomByDesc(password, reportSlot or 0, roomDesc, exData, genkey, callBack)
    end
    
    GetInst("UIManager"):Open("RoomPassWordInput", {callBack = passInputCallBack})
  end
end

function RoomService:ShowCloudPassInput(roomInfo, genkey)
  if roomInfo and genkey then
    local function passInputCallBack(password)
      self:ReqRoomCloudServerEnterRoom(roomInfo, password, genkey)
    end
    
    GetInst("UIManager"):Open("RoomPassWordInput", {callBack = passInputCallBack})
  end
end

function RoomService:LinkNormalRoomByDesc(password, reportSlot, roomDesc, exData, genkey, callBack)
  Log("AllRoomManager:LinkNormalRoomByDesc:")
  if not roomDesc then
    return
  end
  self:InsertEnterRoomCallBack(callBack, genkey)
  Log("111:")
  local curVersion = GetClientInfo():GetClientVersion()
  local roomType = roomDesc.isServer and 2 or 3
  statistics_9502_handler.OnEnterRoomStatistics(roomDesc.owneruin, reportSlot, roomType, roomDesc.map_type, roomDesc.gamelabel, getShortUin(roomDesc.owneruin))
  if roomDesc.isnearby > 100 and roomDesc.password ~= "" and roomDesc.password ~= password then
    ShowGameTips(GetS(567), 3)
    statistics_9502_handler.OnEnterRoomResultStatistics(false, 567)
    return
  end
  g_ScreenshotShareRoomDesc = roomDesc
  local t_extra = JSON:decode(roomDesc.extraData)
  if t_extra then
    local myVer = math.floor(curVersion / 256)
    local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
    if myVer ~= roomVer then
      if myVer < roomVer then
        ShowUploadVersionMsg()
      else
        ShowGameTips(GetS(572), 3)
      end
      statistics_9502_handler.OnEnterRoomResultStatistics(false, 572)
      return
    end
  end
  StatisticsTools:joinRoom(mIsLanRoom, roomDesc.gamelabel)
  local teamMode = false
  if exData.teamMode then
    teamMode = true
  end
  local cantrace = GetIWorldConfig():getGameData("cantrace")
  if teamMode then
    cantrace = 0
  end
  AllRoomManager:CpRoomDesc(roomDesc, self.m_teamNorRoomDesc)
  if AccountManager:requestConnectWorldByDesc(self.m_teamNorRoomDesc, password, cantrace, teamMode, genkey) then
    AllRoomManager:AddReqConnectRSRoom(roomDesc, roomDesc.owneruin)
    MapRewardClass:SetMapsReward(roomDesc.map_type)
    EnterRoomType = roomDesc.gametype
    LoginRoomClientIp = roomDesc.regionIp
    WWW_ma_multigame()
    ns_ma.ma_play_map_set_enter({
      where = "join_room1",
      fromowid = roomDesc.map_type,
      gamelabel = roomDesc.gamelabel
    })
    statistics_9502_handler.OnEnterRoomResultStatistics(true)
    NewBattlePassEventOnTrigger("mulgame")
  else
    ShowGameTips(GetS(573), 3)
    statistics_9502_handler.OnEnterRoomResultStatistics(false, 573)
  end
  DeveloperFromOwid = roomDesc.map_type
  if roomDesc.connect_mode == 0 then
    local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
    worldListRecentlyOpened:saveRecentlyPlayedMap(roomDesc.map_type, 0, roomDesc.thumbnail_url, roomDesc.thumbnail_md5, roomDesc.roomname, JOIN_ROOM)
    worldListRecentlyOpened:saveLastJoinRoomInfo(roomDesc.owneruin, roomDesc.map_type, 0)
  end
  OnlineSourceStatistics(roomDesc.map_type, false)
  local rpt = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
  EnterMapReport = {
    cid = rpt.cid,
    standby1 = rpt.standby1,
    slot = reportSlot
  }
  InsertStandReportGameJoinParamArg(EnterMapReport)
end

function RoomService:LinkNormalRoomResult(result, detailreason, genkey)
  EnterWorld_ExtraSet("")
  local roomKey = AccountManager:getCurConnectWorldHostUin()
  local roomDesc = AllRoomManager:FindReqConnectRoom(roomKey)
  if result == 9 then
    Log("lldo: result = 9")
    if not AccountManager:requestJoinWorld() then
      ShowGameTips(GetS(146), 3)
      SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinNormalRoom", MNSandbox.SandboxContext():SetData_Number("code", 212))
      return
    end
    HideLobby()
    CloseRoomFrame()
    GetInst("UIManager"):HideAll()
    UIFrameMgr:hideAllFrame()
    ShowLoadingFrame()
    if EnterRoomType == GTSurviveGame then
      StatisticsTools:gameEvent("EnterSurviveWNum")
    elseif EnterRoomType == GTCreativeGame then
      StatisticsTools:gameEvent("EnterCreateWNum")
    elseif EnterRoomType == GTGameMakerGame then
      StatisticsTools:gameEvent("EnterGameMakerWNum")
    end
    StatisticsTools:gameEvent("EnterRoomNum")
    reportGameJoinCall(1, roomDesc)
    ReportGameJoinLoadCall(1, roomDesc)
    local tb = {}
    if roomDesc and roomDesc.map_type then
      tb.cid = tostring(roomDesc.map_type)
    end
    newlobby_SaveMapHistory(tb.cid)
    if roomDesc then
      local gamelabel = AllRoomManager:GetRoomLabel(roomDesc.gamelabel, roomDesc.worldtype)
      local statisticsParam = GetRoomParamByRoomDesc(roomDesc)
      StatisticsTools:joinRoom(mIsLanRoom, gamelabel, SAID_JoinRoomEx, statisticsParam.roomID, statisticsParam.roomType, statisticsParam.roomOwnner)
      if Room_Data.cur_password ~= "" then
        Room_Data.password_record[roomDesc.owneruin] = Room_Data.cur_password
        Room_Data.cur_password = ""
      end
      RoomInteractiveData.curMapwid = tonumber(roomDesc.map_type) or 0
      RoomInteractiveData.connect_mode = roomDesc.connect_mode
      RoomInteractiveData.curRoomName = roomDesc.roomname
      RoomInteractiveData.curRoomPW = Room_Data.password_record[roomDesc.owneruin] or ""
      RoomInteractiveData.cur_gameLabel = gamelabel
    end
    local networkState = GetNetworkState()
    local delay = AccountManager and AccountManager.get_network_delay and AccountManager:get_network_delay() or 250
    statisticsGameEvent(633, "%d", networkState)
    statisticsGameEvent(634, "%d", delay / 1000)
  else
    if result == 10 then
      ShowGameTips(GetS(55134), 3)
    elseif result == 11 then
      ShowGameTips(GetS(567), 3)
      if roomDesc and not MiniBaseManager:isMiniBaseGame() then
        self:ShowNormalPassInput(0, roomDesc, genkey)
      end
    elseif result == 12 then
      ShowGameTips(GetS(568), 3)
    elseif result == 13 then
      if detailreason == -3 then
        ShowGameTips(GetS(282), 3)
      elseif RoomErr_NetReqExecuteFail == detailreason then
        ShowGameTips(GetS(1101), 3)
      else
        ShowGameTips(GetS(4034, detailreason), 3)
      end
    elseif result == 14 then
      ShowGameTips(GetS(8033), 3)
    elseif result == 15 then
      ShowGameTips(GetS(573), 3)
    elseif result == 16 then
      ShowGameTips(GetS(573), 3)
    elseif result == 17 then
      ShowGameTips(GetS(3630), 3)
    elseif result == 18 then
      ShowGameTips(GetS(10549), 3)
    else
      local strTip = "@error room result:" .. result .. ", detailreason:" .. detailreason
      ShowGameTips(strTip, 3)
      Log(strTip)
    end
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinNormalRoom", MNSandbox.SandboxContext():SetData_Number("code", 203 + result))
    statisticsGameEvent(632, "%d", result)
    reportGameJoinCallFailed1(result, roomDesc)
  end
end

function RoomService:EnterCloudRoomByDesc(roomInfo, reportSlot, genkey, callBack)
  if roomInfo then
    self:InsertEnterRoomCallBack(callBack, genkey)
    local roomuin, roomid = getRoomUinAndRoomID(roomInfo._k_)
    local reportRoomType = roomInfo.isServer and 2 or 1
    statistics_9502_handler.OnEnterRoomStatistics(roomuin, reportSlot, reportRoomType, roomInfo.wid, roomInfo.label, roomid)
    if roomInfo.map_passcard_et and roomInfo.map_passcard_et > 0 and roomInfo.map_passcard_et < getServerTime() then
      MessageBox(4, GetS(9800))
      SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 211))
      return
    end
    roomInfo.reportSlot = reportSlot
    if roomInfo.wid and roomInfo.wid > 0 then
      if IsCSRoomViolation(roomInfo.open_svr) and ns_playercenter.func.IsPlayerRentSup() then
        local lefttime = roomInfo.expire_time - getServerTime()
        if lefttime < 0 then
          ShowGameTips(GetS(9590))
          SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 211))
          return
        end
        if roomInfo.password and roomInfo.password == 1 then
          self:ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo, genkey)
        else
          local pwd = roomInfo.password
          if type(pwd) ~= "string" then
            pwd = ""
          end
          self:ReqRoomCloudServerEnterRoom(roomInfo, pwd, genkey)
        end
        return
      end
      if roomuin == AccountManager:getUin() and IsCSRoomViolation(roomInfo.open_svr) then
        if roomInfo.appeal then
          ShowGameTipsWithoutFilter(GetS(9786))
          SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 225))
          return
        end
        local key = roomInfo._k_
        local haveChecked = getkv("cshaveChecked_" .. key)
        if not haveChecked then
          if not MiniBaseManager:isMiniBaseGame() then
            MessageBox(31, GetS(9780), function(btn)
              if btn == "right" then
                setkv("cshaveChecked_" .. key, true)
              end
            end)
          else
            SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 226))
          end
          return
        end
      end
      local lefttime = roomInfo.expire_time - getServerTime()
      if roomInfo.stat == 0 then
        if lefttime <= 0 then
          if roomuin ~= AccountManager:getUin() then
            statistics_9502_handler.OnEnterRoomResultStatistics(false, 9590)
            ShowGameTips(GetS(9590), 3)
            SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 222))
            return
          else
            statistics_9502_handler.OnEnterRoomResultStatistics(false, 9591)
            ShowGameTips(GetS(9591), 3)
            SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 223))
            return
          end
        else
          statistics_9502_handler.OnEnterRoomResultStatistics(false, 9546)
          ShowGameTips(GetS(9546), 3)
          SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 224))
          return
        end
      elseif roomInfo.maintain ~= 1 or roomuin ~= AccountManager:getUin() then
      end
      if roomuin ~= AccountManager:getUin() then
        local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
        local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomInfo.ver) / 256)
        if myVer ~= roomVer then
          statistics_9502_handler.OnEnterRoomResultStatistics(false, 572)
          ShowGameTips(GetS(572), 3)
          SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 210))
          return
        end
      end
      RentPermitCtrl:SetRentRoomInfo(roomInfo)
      if roomInfo.password and roomInfo.password == 1 then
        self:ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo, genkey)
      else
        local pwd = roomInfo.password
        if type(pwd) ~= "string" then
          pwd = ""
        end
        self:ReqRoomCloudServerEnterRoom(roomInfo, pwd, genkey)
      end
    end
  end
end

function RoomService:ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo, genkey)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=checkPW&room_uin=" .. roomuin .. "&room_id=" .. roomid .. "&" .. http_getS1Map()
    print("ReqRoomCloudServerAuthority", roomuin, url)
    local userdata = {
      roomuin = roomuin,
      roomid = roomid,
      roomInfo = roomInfo
    }
    local loopTag = "file:RoomService - func:ReqRoomCloudServerAuthority"
    ShowLoadLoopFrame2(true, loopTag, 3)
    
    local function callBack(ret, userdata)
      ShowLoadLoopFrame2(false, loopTag)
      self:RespRoomCloudServerAuthority(ret, userdata, genkey)
    end
    
    ns_http.func.rpc(url, callBack, userdata, nil, true)
  else
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 227))
  end
end

function RoomService:RespRoomCloudServerAuthority(ret, userdata, genkey)
  if ret and ret.ret then
    if ret.ret == 0 then
      local password = ret.pw == nil and "" or ret.pw
      self:ReqRoomCloudServerEnterRoom(userdata.roomInfo, password, genkey)
    elseif ret.ret == 2 then
      if userdata.roomInfo and userdata.roomInfo.maintain == 1 then
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 9547)
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 229))
        return ShowGameTips(GetS(9547), 3)
      end
      if not MiniBaseManager:isMiniBaseGame() then
        self:ShowCloudPassInput(userdata.roomInfo, genkey)
      else
        local password = ret.pw == nil and "" or ret.pw
        self:ReqRoomCloudServerEnterRoom(userdata.roomInfo, password, genkey)
      end
    end
  else
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 228))
  end
end

function RoomService:ReqRoomCloudServerEnterRoom(roomInfo, password, genkey)
  local serverid = roomInfo._k_
  local uin, roomid = getRoomUinAndRoomID(serverid)
  threadpool:work(function()
    local rent_server = GetRentServerByCountryCode()
    if rent_server then
      local url = rent_server .. "/miniw/rent_server?act=enter_room&room_uin=" .. uin .. "&room_id=" .. roomid .. "&password=" .. password .. "&" .. http_getS1Map()
      if IsOverseasVer() or isAbroadEvn() then
        url = url .. "&ext=1"
      end
      local userdata = {
        key = serverid,
        roomDesc = roomInfo,
        password = password
      }
      local loopTag = "file:RoomService - func:ReqRoomCloudServerEnterRoom"
      ShowLoadLoopFrame2(true, loopTag, 5)
      
      local function callBack(ret, userdata)
        ShowLoadLoopFrame2(false, loopTag)
        if not getglobal("LoadingFrame"):IsShown() and not ClientCurGame:isInGame() then
          self:RespRoomCloudServerEnterRoom(ret, userdata, genkey)
        end
      end
      
      ns_http.func.rpc(url, callBack, userdata, nil, true)
    else
      SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 227))
    end
  end)
end

function RoomService:RespRoomCloudServerEnterRoom(result, userdata, genkey)
  local roomDesc = userdata.roomDesc
  if result and result.ret and result.ret == 0 and result.runtime then
    local auth = result.room_auth == nil and "" or result.room_auth
    AccountManager:setCloudServerAuth(auth)
    if roomDesc then
      roomDesc.ip = result.room_info.ip
      roomDesc.port = result.runtime.port or 0
      roomDesc.player_count = result.runtime.player_count
      if roomDesc.port == 0 then
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 12312)
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 230))
        return ShowGameTips(GetS(12312))
      end
      if (roomDesc.roomMods == nil or roomDesc.roomMods == "") and result.room_info.roomMods then
        roomDesc.roomMods = result.room_info.roomMods
        MiniLog("RespCloudServerEnterRoom roomMods:", roomDesc.roomMods)
      end
      if (roomDesc.roomUILibs == nil or roomDesc.roomUILibs == "") and result.room_info.roomUILibs then
        roomDesc.roomUILibs = result.room_info.roomUILibs
      end
      if (roomDesc.roomAudioConfig == nil or roomDesc.roomAudioConfig == "") and result.room_info.roomAudioConfig then
        roomDesc.roomAudioConfig = result.room_info.roomAudioConfig
      end
      if (roomDesc.roomTranslate == nil or roomDesc.roomTranslate == "") and result.room_info.roomTranslate then
        roomDesc.roomTranslate = result.room_info.roomTranslate
      end
      AccountManager:addRentHostAddress(userdata.key, roomDesc.ip, roomDesc.port)
      SetCloudRoomModInfo(roomDesc)
      local player_max = result.runtime and result.runtime.player_max and result.runtime.player_max or 40
      if AccountManager:requestConnectRentWorld(result.room_info.room_uin, userdata.password, 0, player_max, 0, userdata.key, genkey) then
        AllRoomManager:AddReqConnectRSRentRoom(roomDesc, roomDesc._k_)
        statistics_9502_handler.OnEnterRoomResultStatistics(true)
        ShowLoadLoopFrame(true, "file:CloudServerInterface -- func:RespRoomCloudServerEnterRoom")
        if GetInst("ComeBackSysConfig"):IsNeedReportEvent(4) then
          GetInst("ComeBackSysConfig"):RequestEvent(4)
        end
        standReportCloudServerEnterRoom(roomDesc)
        NewBattlePassEventOnTrigger("mulgame")
        if NewbieGuideManager and NewbieGuideManager:IsSwitch() then
          NewbieGuideManager:CloseRecommendMapAndMark()
        end
      else
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 573)
        SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 218))
        return ShowGameTips(GetS(573), 3)
      end
    end
  elseif result and result.msg == "error_expire_time" then
    statistics_9502_handler.OnEnterRoomResultStatistics(false, 9590)
    ShowGameTips(GetS(9590) .. ":0", 3)
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 222))
  elseif result and result.msg == "passcard_expire_time" then
    MessageBox(4, GetS(9800))
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 211))
  elseif result and result.ret and result.ret == 10 then
    statistics_9502_handler.OnEnterRoomResultStatistics(false, 9807)
    ShowGameTips(GetS(9807), 3)
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 231))
  elseif result and result.ret and result.ret == 11 then
    statistics_9502_handler.OnEnterRoomResultStatistics(false, 9844)
    ShowGameTips(GetS(9844), 3)
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 232))
  elseif result and result.ret and result.ret == 7 then
    ShowGameTips(GetS(567), 3)
    if roomDesc and not MiniBaseManager:isMiniBaseGame() then
      self:ShowCloudPassInput(roomDesc, genkey)
    end
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 214))
  elseif result == "" then
    ShowGameTips(GetS(55116), 3)
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 233))
  else
    local str = ns_error_msg.show(result, 3)
    statistics_9502_handler.OnEnterRoomResultStatistics(false, str)
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 233))
  end
end

function RoomService:LinkCloudRoomResult(result, detailreason, genkey)
  local roomDesc = AllRoomManager:FindReqConnectRoom(detailreason)
  if result == 9 then
    EnterWorld_ExtraSet(detailreason)
    if AccountManager:requestJoinRentWorld(0, detailreason) then
      local uin, roomid = getRoomUinAndRoomID(detailreason)
      GetGameInfo():SetCurrentRentRoomId(roomid)
      GetGameInfo():SetCurrentRentRoomUin(uin)
      if roomDesc then
        RecentlyCSRoom:UpdateRoomInfo(roomDesc.fromowid, roomDesc.thumbnail, roomDesc.room_name, uin, roomid)
        MapRewardClass:SetMapsReward(roomDesc.fromowid)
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
        reportGameJoinCall(2, roomDesc)
        ReportGameJoinLoadCall(2, roomDesc)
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
        ReportGameJoinLoadCall(2, roomDesc)
      end
    else
      SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 207))
    end
    HideLobby()
    CloseRoomFrame()
    GetInst("UIManager"):HideAll()
    UIFrameMgr:hideAllFrame()
    ShowLoadingFrame()
  else
    SandboxLua.eventDispatcher:Emit(nil, "MiniBase_JoinCloudRoom", MNSandbox.SandboxContext():SetData_Number("code", 212))
    reportGameJoinCallFailed1(result, roomDesc)
  end
end

function RoomService:HandleCommonGieRSConnectEvt()
  Log("lobby: GIE_RSCONNECT_RESULT:")
  if t_autojump_service.play_together.anchorUin > 0 then
    return
  end
  if IsLobbyShown() or ClientCurGame:isInGame() or getglobal("ArchiveInfoFrameEx"):IsShown() or getglobal("MiniWorksFrame"):IsShown() or getglobal("ExhibitionMapFrame"):IsShown() or IsUIFrameShown("CreatorFestival") or getglobal("MapRoom"):IsShown() or IsRoomFrameShown() or getglobal("MiniLobbyFrame"):IsShown() or bEnterFromArchiveInfoFrame or IsUIFrameShown("CloudServerLobby") or GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame") and GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):GetIsTransition() or getglobal("MiniContent") and getglobal("MiniContent"):IsShown() then
    if getglobal("LoadLoopFrame"):IsShown() then
      ShowLoadLoopFrame(false)
    end
    if bEnterFromArchiveInfoFrame then
      SetEnterFromArchiveInfoFrame(false)
    end
    local ge = GameEventQue:getCurEvent()
    if ge.body.roomseverdata.result == 3 then
      if not ClientCurGame:isInGame() then
        if 0 <= GetMiniWorksOneKeyEnterRoomState() then
          if GetMiniWorksOneKeyEnterRoomState() == 1 then
            ReqRoomByOwId()
          else
            Log("lobby:GIE_RSCONNECT_RESULT: 1111")
            if IsUIFrameShown("MiniWorksFrame") then
              getglobal("MiniWorksFrame"):Hide()
            end
            if not IsArchiveMapCollaborationMode() and not getglobal("MapRoom"):IsShown() then
              local function openCallback()
                OpenRoomFrame()
                
                HideLobby()
                SetRoomFrameLevel(1500)
                ReqRoomByOwId()
              end
              
              if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
                DebugGuideLog("\229\188\149\229\175\188\230\137\167\232\161\140\228\184\173\239\188\140openCallback\230\187\158\229\144\142")
                threadpool:work(function()
                  threadpool:wait(0)
                  openCallback()
                end)
              else
                openCallback()
              end
            end
          end
        end
      else
        getglobal("SetMenuFrame"):Hide()
      end
      if 0 < FastOnlineWID then
        Log("1. GIE_RSCONNECT_RESULT:CreateRoom: FastOnlineWID = " .. FastOnlineWID)
        if getglobal("PlayerExhibitionCenter"):IsShown() then
          getglobal("PlayerExhibitionCenter"):Hide()
          getglobal("ExhibitionMapFrameEditFrame"):Hide()
        end
        if getglobal("MiniWorksFrame"):IsShown() then
          getglobal("MiniWorksFrame"):Hide()
        end
        FastOpenOnLine(FastOnlineWID)
      end
    elseif ge.body.roomseverdata.result == 5 then
      if ClientCurGame and ClientCurGame:isInGame() then
        if IsRoomOwner() then
          MessageBox(8, GetS(219))
          getglobal("MessageBoxFrame"):SetClientString("\228\184\187\230\156\186\230\150\173\232\191\158")
        end
      else
        ShowGameTips(GetS(146), 3)
      end
    elseif ge.body.roomseverdata.result == 14 and ClientCurGame:isInGame() then
      ShowLoadLoopFrame(false)
      ShowGameTips(GetS(8033), 3)
    elseif ge.body.roomseverdata.result == 99 and ClientCurGame:isInGame() then
      ClientAcceptInviteJoinRoom()
    elseif ge.body.roomseverdata.result < 5 then
      ShowGameTips(GetS(506), 3)
    end
    if ge.body.roomseverdata.result ~= 3 and ge.body.roomseverdata.result ~= 9 then
      SetMiniWorksOneKeyEnterRoomState(0)
    end
    if 0 > GetMiniWorksOneKeyEnterRoomState() and not GetIsOpeningRoom() and not GetIsLobbyCreateRoomFailed() then
      SetMiniWorksOneKeyEnterRoomState(0)
    end
  end
  FastOnlineWID = 0
end

function RoomService:IsOfficialRoomByRoomID(roomID)
  roomID = tostring(roomID)
  if tonumber(roomID) then
    return false
  elseif string.match(roomID, "^%d+_%d+$") then
    local _, rid = string.match(roomID, "^(%d+)_(%d+)$")
    return rid == "0"
  elseif string.match(roomID, "^%d+_.+$") then
    return true
  end
end

function RoomService:ReqCreateCloudRoom(mapId, userData)
  local TAG = "[jumpCloud][Create]\232\175\183\230\177\130-"
  if not mapId then
    print(TAG, "mapId is nil")
    return false, {
      errorCode = RoomService.failed_code.OTHER,
      result = "mapId is nil"
    }
  end
  local userData = userData or {}
  local failedCode = RoomService.failed_code.ROOM_NOT_EXISTS
  local baseUrl = self:GetQuickupRentBaseUrl(userData.rentDebug)
  userData.outtime = userData.outtime or 15
  local url = baseUrl .. "v2/room/create"
  local lua_game_session_id = gGenerateGameSessionId(mapId)
  local append = {
    aid = mapId,
    max_player = userData.maxPeople or 6,
    mode = userData.authority or 6,
    style = userData.style or 0,
    password = tostring(userData.password or ""),
    game_session_id = lua_game_session_id
  }
  AccountManager:loginRoomServer()
  SetCurrentSceneForCloudServer(userData.sceneId)
  local postStr = self:GetAppendQuickupPostData(append)
  print(TAG, "mapId=", mapId, ",postStr=", postStr)
  local styleData = {
    outtime = userData.outtime,
    showLoadLoop = userData.showLoadLoop,
    loadLoopType = 2
  }
  local code, retStr = self:SyncRpcPostV2(url, postStr, userData, styleData)
  TAG = "[jumpCloud][Create]\229\147\141\229\186\148-"
  local isOK, respData = self:RespCreateCloudRoom(code, retStr, userData)
  if isOK then
    print(TAG, "\230\136\144\229\138\159")
  else
    print(TAG, "\229\164\177\232\180\165, errorCode=", respData.errorCode, ",result=", respData.result)
  end
  return isOK, respData
end

function RoomService:RespCreateCloudRoom(code, retStr, userData)
  local TAG = "[jumpCloud][Create]\229\147\141\229\186\148-"
  local respData = {
    errorCode = 0,
    reuslt = retStr,
    isCloudErr = true
  }
  if code ~= 0 then
    respData.isCloudErr = false
    respData.errorCode = RoomService.failed_code.THREAD_TIMEOUT
    return false, respData
  end
  if not retStr or retStr == "" then
    respData.errorCode = RoomService.failed_code.OTHER
    return false, respData
  end
  local ret = JSON:decode(retStr)
  if not ret or type(ret) ~= "table" then
    respData.errorCode = RoomService.failed_code.ROOM_NOT_EXISTS
    return false, respData
  end
  if ret.code ~= 0 then
    respData.errorCode = ret.code * 1000 + RoomService.failed_code.ROOM_NOT_EXISTS
    return false, respData
  end
  local _, port = pcall(tonumber, ret.port)
  if not port or not (0 < port) then
    respData.errorCode = RoomService.failed_code.NO_PORT
    return false, respData
  end
  ret.port = port
  local isOK, tips, errorCode = self:inFunc_ReqStartJoinQuickupRent(ret, userData, {standby3 = 2, lua_game_session_id = lua_game_session_id}, userData.password)
  print(TAG, "tips=" .. tips)
  respData.errorCode = errorCode
  respData.result = ret
  return isOK, respData
end

EJumpCloudRoomCode = {
  SysError = -2,
  NoneSysError = -1,
  OK = 0
}

function RoomService:ReqJoinCloudRoom(mapId, mapInfo, userData)
  local TAG = "[jumpCloud][Join]\228\186\145\230\156\141-\232\175\183\230\177\130-"
  local isPVP = userData.isPVP or false
  local uin = AccountManager:getUin()
  userData.requestId = gen_gid()
  AccountManager:loginRoomServer()
  print(TAG, "uin=", uin, ",requestId=", userData.requestId, ",mapId=", mapId, gDebugTraceback())
  print(TAG, "STEP1 userData=", userData)
  CloudRoomEntranceCtrl:ClearRoomInfo()
  SetCurrentSceneForCloudServer(userData.sceneId)
  CloudRoomEntranceCtrl.curUin = uin
  CloudRoomEntranceCtrl.curAid = mapId
  CloudRoomEntranceCtrl.mapInfo = mapInfo
  CloudRoomEntranceCtrl.isEnter = false
  CloudRoomEntranceCtrl.isShowCircle = true
  local reqAddPath = ""
  local reqAddPath = UrlPath:GetPath(UrlPathConf.CloudUrlGet)
  local params = {
    uin = uin,
    aid = mapId,
    apiid = GetClientInfo():getApiId(),
    cltapiid = GetClientInfo():getApiId(),
    clversion = LuaInterface:getCltVersion(),
    country = get_game_country(),
    language = get_game_lang(),
    log_id = get_log_id(),
    session_id = get_session_id(),
    channel = GetClientInfo():getApiId(),
    appid = "1002"
  }
  local postStr = httpServer:GetParamStrEncode(params)
  local url = string.format("%s/%s?", GetCloudServerByCountryCode(), reqAddPath)
  local gameSession_id = get_game_session_id()
  postStr = postStr .. http_getS2() .. "&version=" .. GetClientInfo():clientVersionToStr(GetCloudServerVersion()) .. "&scene=" .. userData.sceneId
  CloudRoomEntranceCtrl.isDoCloudServerProcess = true
  local isShowLoading = GetInst("UIManager"):GetCtrl("HomeLandLoading", "uiCtrlOpenList") ~= nil
  if not isShowLoading then
    print(TAG, "\229\188\128\229\144\175loading")
    GetInst("MiniUIGuideMgr"):AddGuideBlock(20)
    if IsUIFrameShown("CloudServerLobby") then
      print(TAG, "\233\154\144\232\151\143CloudServerLobby")
      getglobal("CloudServerLobby"):Hide()
    end
  end
  CloudRoomEntranceCtrl.CloudServerReport("cloud_request")
  local styleData = {
    outtime = userData.outtime,
    showLoadLoop = false,
    loadLoopType = 2
  }
  local code, retStr = self:SyncRpcPostV2(url, postStr, userData, styleData)
  TAG = "[jumpCloud][Join]\229\147\141\229\186\148-"
  local isOK, respData = self:RespJumpCloudRoom(code, retStr, userData)
  if isOK then
    print(TAG, "\230\136\144\229\138\159")
  else
    print(TAG, "\229\164\177\232\180\165, errorCode=", respData.errorCode, ",result=", respData.result)
  end
  return isOK, respData
end

function RoomService:RespJumpCloudRoom(code, retStr, userData)
  local TAG = "[jumpCloud][Join]\228\186\145\230\156\141-\229\155\158\229\186\148"
  local isPVP = userData.isPVP or false
  local requestId = userData.requestId
  local mapId = userData.mapId
  local respData = {
    errorCode,
    result = retStr,
    isCloudErr = false
  }
  CloudRoomEntranceCtrl.isShowCircle = false
  CloudRoomEntranceCtrl.CloudServerReport("cloud_receive")
  if not retStr or retStr == "" then
    respData.errorCode = ETechRecordCode.Data_Empty
    print(TAG, "\229\164\177\232\180\165 mapId=", mapId, ",errorCode=", errorCode)
    return false, respData
  end
  local result = JSON:decode(retStr)
  if not result or type(result) ~= "table" then
    respData.errorCode = ETechRecordCode.Data_ERROR
    print(TAG, "\229\164\177\232\180\165 mapId=", mapId, ",errorCode=", errorCode)
    return false, respData
  end
  respData.errorCode = result.code
  if respData.errorCode == 0 then
    GetInst("eventMgr"):dispatch(EnumGameEvent.MultiGame_OnEnterMap, mapId)
    if ClientCurGame and ClientCurGame:isInGame() then
      print(TAG, "requestId=", requestId, "\230\184\184\230\136\143\229\134\133\232\183\179\232\189\172\229\156\176\229\155\190\233\156\128\232\166\129\229\133\136\232\183\179\232\189\172\233\157\158\230\184\184\230\136\143\229\156\186\230\153\175")
      GoToMainMenu()
      ShowLoadingFrame()
    end
    GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
    if threadpool.running ~= nil then
      threadpool:wait(0)
    end
    local ok, temp_czb_uuid = pcall(tonumber, result.czb_uuid)
    print(TAG, "\230\136\144\229\138\159 mapId=", mapId, ",ok=", ",temp_czb_uuid=", temp_czb_uuid)
    local cloudServerModInfo = {
      modurl = result.mod_url,
      roomMods = result.room_mods,
      roomUILibs = result.room_ui_libs,
      czb_uuid = temp_czb_uuid,
      fromowid = tonumber(result.aid),
      roomAudioConfig = result.room_audio_config,
      roomTranslate = result.room_translate
    }
    CloudRoomEntranceCtrl.maxplayers = result.room_cap
    CloudRoomEntranceCtrl.roomName = result.room_name
    CloudRoomEntranceCtrl.playerNum = result.player_num
    CloudRoomEntranceCtrl.gameLabel = result.label
    CloudRoomEntranceCtrl.worldType = result.worldtype
    RoomInteractiveData.cur_gameLabel = 0
    RoomInteractiveData.curMapwid = tonumber(result.aid) or 0
    RoomInteractiveData.curRoomName = result.room_name
    SetCloudRoomModInfo(cloudServerModInfo)
    AccountManager:addRentHostAddress(result.roomid, result.ip, result.port)
    newlobby_SaveMapHistory(CloudRoomEntranceCtrl.curAid)
    AccountManager:requestConnectRentWorld(1000, "", 0, tonumber(result.room_cap) or 6, 0, result.roomid)
    return true, respData
  else
    print(TAG, "\229\164\177\232\180\165 mapId=", mapId, ",errorCode=", errorCode, ",result=", result)
    if isPVP then
      local flag = GetInst("PvpCompetitionManager"):getEnterFlag()
      if flag and flag == 1 then
        standReportEvent(9813, "MAIN_PAGE", "Map_Inter", "cloud_join_failed", {
          cid = CloudRoomEntranceCtrl.curAid,
          act_id = GetInst("PvpCompetitionManager"):getActId() or "",
          standby1 = result and result.code or -1,
          standby2 = CloudRoomEntranceCtrl.enterCount + 1
        })
      else
        standReportEvent(9813, "MAIN_PAGE", "Map_Cover", "cloud_join_failed", {
          cid = CloudRoomEntranceCtrl.curAid,
          act_id = GetInst("PvpCompetitionManager"):getActId() or "",
          standby1 = result and result.code or -1,
          standby2 = CloudRoomEntranceCtrl.enterCount + 1
        })
      end
    end
    respData.isCloudErr = true
    return false, respData
  end
end

function GetRentServerByCountryCode()
  if zmqMgr_ and zmqMgr_.GetRentServerAddr then
    local rentserver_addr = zmqMgr_:GetRentServerAddr()
    return rentserver_addr
  end
  if ns_version and ns_version.cloud_service_map and ns_version.cloud_service_country and ns_version.cloud_rentUrl then
    local cz = gFunc_getCountry()
    local serverMaps = ns_version.cloud_service_map or {}
    local serCountry = ns_version.cloud_service_country or {}
    local czIdx = serCountry[cz]
    if czIdx then
      local info = serverMaps[czIdx]
      if info then
        return info.rentUrl
      end
    end
    return ns_version.cloud_rentUrl
  end
  return nil
end

function GetCloudServerVersion()
  local version
  local cloudServerVersion = GetIWorldConfig():getGameData("cloud_server_ver") or 0
  if cloudServerVersion == 3 then
    version = 196608
  elseif cloudServerVersion == 4 then
    version = 262144
  else
    version = GetClientInfo():GetClientVersion() or 0
  end
  return version
end

function RoomService:GetFailedCodeEnum()
  return RoomService.failed_code
end
