local lobbyService = Class("lobbyService")
local instance

function lobbyService:GetInst()
  if instance == nil then
    instance = ClassList.lobbyService.instance()
  end
  return instance
end

function lobbyService:Init()
  self.define = {}
  self.data = {}
  self.data.pullingFavoriousMapList = false
  self.data.pullingHistoryMapList = false
  self.data.historyMapArchiveList = {}
  self.data.favoriousMapList = {}
  self.data.MapDataInfoCache = {}
  self.data.MapCommentInfoListCache = {}
  self.data.MaxGetCommentNumForOnce = 15
  self.data.CurCommentTime = 0
  self.data.pullingPopularMapList = false
  self.data.popularMapArchiveList = {}
  self.data.popularMapIDArchiveList = {}
  self.SanEvt = {}
  self.SanEvt.FavDataRefresh = "LobbyService_SanEvt_FavDataRefresh"
  self.SanEvt.HisDataRefresh = "LobbyService_SanEvt_HisDataRefresh"
  SandboxLua.eventDispatcher:CreateEvent(nil, self.SanEvt.FavDataRefresh)
  SandboxLua.eventDispatcher:CreateEvent(nil, self.SanEvt.HisDataRefresh)
end

function lobbyService:ReqMyFavoritesMapLists(userData, notuse_cache)
  print("lobbyService:ReqMyFavoritesMapLists")
  if not CheckUin() then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  
  local function RespMyFavoritesMaps(ret, usecache)
    if CheckHttpRpcRet(ret) == false then
      return
    end
    local uin = AccountManager:getUin()
    if not usecache then
      if not g_HttpMergeData.getCollectList then
        g_HttpMergeData.getCollectList = {}
      end
      if not g_HttpMergeData.getCollectList[uin] then
        g_HttpMergeData.getCollectList[uin] = {}
      end
      g_HttpMergeData.getCollectList[uin].data = ret
      g_HttpMergeData.getCollectList[uin].time = os.time()
    end
    print("RespMyFavoritesMaps #ret=", #ret)
    print("RespMyFavoritesMaps ret=", ret)
    for i = 1, #ret do
      local src = ret[i]
      local owid = string.gsub(src.fn, "w", "")
      owid = tonumber(owid)
      if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
        table.insert(self.data.favoriousMapList, owid)
      end
    end
    
    function rspCallBack(maps)
      if not maps or not next(maps) then
        self.data.favoriousMapList = {}
      else
        for i = #self.data.favoriousMapList, 1, -1 do
          local hasNot = false
          for j = 1, #maps do
            if maps[j].owid == self.data.favoriousMapList[i] then
              hasNot = true
              break
            end
          end
          if not hasNot then
            table.remove(self.data.favoriousMapList, i)
          end
        end
      end
      threadpool:work(function()
        CheckSupportAllCloud_SyncReqWeakCheck(self.data.favoriousMapList, 5)
        if userData and userData.callback then
          userData.callback(self.data.favoriousMapList)
        end
        SandboxLua.eventDispatcher:Emit(nil, self.SanEvt.FavDataRefresh, MNSandbox.SandboxContext())
      end)
    end
    
    self:ReqMapsDataInfo(self.data.favoriousMapList, rspCallBack)
    self.data.pullingFavoriousMapList = false
  end
  
  if not self.data.pullingFavoriousMapList then
    self.data.pullingFavoriousMapList = true
    self.data.favoriousMapList = {}
    local target_uin = AccountManager:getUin() or 0
    if g_HttpMergeData.getCollectList and g_HttpMergeData.getCollectList[target_uin] and g_HttpMergeData.getCollectList[target_uin].data and not notuse_cache then
      if type(g_HttpMergeData.getCollectList[target_uin].data) == "string" then
        g_HttpMergeData.getCollectList[target_uin].data = safe_string2table(g_HttpMergeData.getCollectList[target_uin].data)
      end
      RespMyFavoritesMaps(g_HttpMergeData.getCollectList[target_uin].data, true)
    else
      local url = mapservice.getserver() .. "/miniw/map/?act=getCollectList&op_uin=" .. target_uin
      url = UrlAddAuth(url)
      Log("  url = " .. url)
      ns_http.func.rpc(url, RespMyFavoritesMaps, nil, nil, true)
    end
  end
end

function lobbyService:ReqHistoryMapLists(userData)
  print("lobbyService:ReqHistoryMapLists")
  if not CheckUin() then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  
  local function RespHistoryMapLists(ret)
    self.data.pullingHistoryMapList = false
    print("----RespHistoryMapLists---ret:", ret)
    if ret == nil or CheckHttpRpcRet(ret) == false then
      return
    end
    if not ret.ret then
      return
    end
    for key, value in ipairs(ret.ret) do
      table.insert(self.data.historyMapArchiveList, value)
    end
    
    function rspCallBack(maps)
      local noRefresh = true
      if not maps or not next(maps) then
        self.data.historyMapArchiveList = {}
      else
        for i = #self.data.historyMapArchiveList, 1, -1 do
          local hasNot = false
          for j = 1, #maps do
            if maps[j].owid == self.data.historyMapArchiveList[i] then
              hasNot = true
              break
            end
          end
          if not hasNot then
            table.remove(self.data.historyMapArchiveList, i)
            noRefresh = false
          end
        end
      end
      if userData and userData.callback then
        userData.callback(self.data.historyMapArchiveList, noRefresh)
      end
      SandboxLua.eventDispatcher:Emit(nil, self.SanEvt.HisDataRefresh, MNSandbox.SandboxContext())
    end
    
    self:ReqMapsDataInfo(self.data.historyMapArchiveList, rspCallBack, nil, true)
    if userData and userData.callback and not userData.notRepeat then
      userData.callback(self.data.historyMapArchiveList)
    end
  end
  
  if not self.data.pullingHistoryMapList then
    self.data.pullingHistoryMapList = true
    self.data.historyMapArchiveList = {}
    local target_uin = AccountManager:getUin() or 0
    local url = mapservice.getserver() .. "/miniw/profile/?act=get_map_history"
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespHistoryMapLists, nil, nil, true)
  end
end

function lobbyService:ReqPopularMapLists(userData)
  print("lobbyService:ReqPopularMapLists")
  if not ifNetworkStateOK() then
    return
  end
  
  local function RespPopularMapList(ret)
    self.data.pullingPopularMapList = false
    print("----RespPopularMapList---ret:", ret)
    if ret == nil or CheckHttpRpcRet(ret) == false then
      return
    end
    for key, value in ipairs(ret.list) do
      table.insert(self.data.popularMapArchiveList, value)
      table.insert(self.data.popularMapIDArchiveList, value.map_type)
    end
    
    function respCallBack(maps)
      local noRefresh = true
      if not maps or not next(maps) then
        self.data.popularMapArchiveList = {}
        self.data.popularMapIDArchiveList = {}
      else
        for i = #self.data.popularMapArchiveList, 1, -1 do
          local hasNot = false
          for j = 1, #maps do
            if maps[j].owid == self.data.popularMapIDArchiveList[i] then
              hasNot = true
              break
            end
          end
          if not hasNot then
            table.remove(self.data.popularMapArchiveList, i)
            table.remove(self.data.popularMapIDArchiveList, i)
            noRefresh = false
          end
        end
      end
      if userData and userData.callback then
        userData.callback(self.data.popularMapArchiveList, noRefresh)
      end
    end
    
    self:ReqMapsDataInfo(self.data.popularMapIDArchiveList, respCallBack)
  end
  
  if not self.data.pullingPopularMapList then
    self.data.pullingPopularMapList = true
    self.data.popularMapArchiveList = {}
    local uin = AccountManager:getUin() or 0
    local url = mapservice.getserver() .. "/miniw/map/?act=get_map_recommend"
    url = url .. "&section=" .. (self:SyncGetRoomConfig() or "")
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespPopularMapList, nil, nil, true)
  end
end

function lobbyService:SyncGetRoomConfig()
  if self.section then
    return self.section
  end
  local url = ClientUrl:GetUrlString("RoomHostHttp") .. "server/room?cmd=get_config"
  print("SyncGetRoomConfig url is ", url)
  local ret = self:SyncRpcString(url)
  local ok, result = pcall(JSON.decode, JSON, ret)
  if ok and type(result) == "table" and result and result.room_config and result.room_config.server_config and result.room_config.server_config.block_type then
    self.section = result.room_config.server_config.block_type
  end
  return self.section
end

function lobbyService:SyncRpcString(url, timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame:isInGame() then
    return nil
  end
  local gid = gen_gid()
  local timeout = timeout or 10
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function callback(_ret)
    print("lobbyService:SyncRpcString:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:lobbyService - func:SyncRpcString " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc_string(url, callback, nil, nil, true)
  if bNeedWaiting then
    code, ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function lobbyService:ReqDeleteHistory(id, callback)
  if not id then
    return
  end
  local url = mapservice.getserver() .. "/miniw/profile/?act=map_history_del&mapid=" .. id
  url = UrlAddAuth(url)
  
  local function ReqDeletecallBack(ret)
    if callback and type(callback) == "function" and ret then
      callback(ret.ret)
    end
  end
  
  ns_http.func.rpc(url, ReqDeletecallBack, nil, nil, true)
end

function lobbyService:GetMyFavoritesMapLists()
  return self.data.favoriousMapList
end

function lobbyService:GetMyHistoryMapLists()
  return self.data.historyMapArchiveList
end

function lobbyService:GetPopularMapLists()
  return self.data.popularMapArchiveList
end

function lobbyService:ReqMapDataInfo(worldid, callback, bForceRequest)
  if not ifNetworkStateOK() then
    return
  end
  threadpool:work(function()
    local function RespMapDataInfo(maps, worldid)
      if maps and 0 < #maps then
        self.data.MapDataInfoCache[worldid] = maps[1]
        
        if callback then
          callback(maps[1], worldid)
        end
      elseif callback then
        callback(maps, worldid)
      end
    end
    
    if not self.data.MapDataInfoCache[worldid] or bForceRequest then
      ReqMapInfo({worldid}, RespMapDataInfo, worldid, nil, nil, nil, bForceRequest)
    elseif callback then
      callback(self.data.MapDataInfoCache[worldid], worldid)
    end
  end)
end

function lobbyService:ReqMapsDataInfo(worldids, callback, bForceRequest, isCloud)
  if not ifNetworkStateOK() then
    return
  end
  
  local function RespMapDataInfo(maps)
    if callback then
      callback(maps)
    end
  end
  
  ReqMapInfo(worldids, RespMapDataInfo, nil, nil, nil, isCloud)
end

function lobbyService:GetMapDataInfoCache(worldid)
  return self.data.MapDataInfoCache[worldid]
end

function lobbyService:ReqOwCommentList(worldid, rank, uin, callback, startFromBeginning, bForceRequest)
  if not ifNetworkStateOK() then
    return
  end
  if bForceRequest == nil then
    bForceRequest = true
  end
  if startFromBeginning == nil then
    startFromBeginning = true
  end
  
  local function RespMapCommentList(t_list, userData)
    self.data.CurCommentTime = userData.CurCommentTime or 0
    local worldid = userData.worldid or 0
    t_CommentList = userData.t_CommentList or {}
    if type(t_list) ~= "table" then
      if callback then
        callback(t_CommentList, worldid, reset, hasMore, -1)
      end
      return
    end
    local hasMore = false
    local reset = false
    if #t_list <= 0 and (not t_list.expert or 0 >= #t_list.expert) then
      if callback then
        local errorCode
        if 0 < #t_CommentList then
          errorCode = -2
        else
          errorCode = -3
        end
        callback(t_CommentList, worldid, reset, hasMore, errorCode)
      end
      return
    else
      if #t_list >= self.data.MaxGetCommentNumForOnce then
        hasMore = true
      end
      if #t_CommentList == 0 then
        reset = true
      end
    end
    if t_list.expert and 0 < #t_list.expert then
      local ExpertList = t_list.expert
      for i = 1, #ExpertList do
        if ExpertList[i].nickname ~= nil then
          table.insert(t_CommentList, {
            uin = ExpertList[i].uin,
            star = ExpertList[i].star,
            msg = unescape(ExpertList[i].msg),
            nickName = unescape(ExpertList[i].nickname),
            headIndex = ExpertList[i].uin_icon,
            headFrameId = ExpertList[i].head_frame_id,
            HasAvatar = ExpertList[i].HasAvatar,
            time = ExpertList[i].create_time,
            prize_count = ExpertList[i].prize_count,
            tread_count = ExpertList[i].tread_count,
            black_stat = ExpertList[i].black_stat,
            tip = ExpertList[i].tip,
            audit_tag = t_list[i] and t_list[i].open_svr or 1,
            expert = true
          })
        end
      end
    end
    if t_list.top and 0 < #t_list.top then
      local TopList = t_list.top
      for i = 1, #TopList do
        if TopList[i].nickname ~= nil then
          table.insert(t_CommentList, {
            uin = TopList[i].uin,
            star = TopList[i].star,
            msg = unescape(TopList[i].msg),
            nickName = unescape(TopList[i].nickname),
            headIndex = TopList[i].uin_icon,
            headFrameId = TopList[i].head_frame_id,
            HasAvatar = TopList[i].HasAvatar,
            time = TopList[i].create_time,
            prize_count = TopList[i].prize_count,
            tread_count = TopList[i].tread_count,
            black_stat = TopList[i].black_stat,
            tip = TopList[i].tip,
            audit_tag = t_list[i] and t_list[i].open_svr or 1,
            top = true
          })
        end
      end
    end
    for i = 1, #t_list do
      if t_list[i].nickname ~= nil then
        table.insert(t_CommentList, {
          uin = t_list[i].uin,
          star = t_list[i].star,
          msg = unescape(t_list[i].msg),
          nickName = unescape(t_list[i].nickname),
          headIndex = t_list[i].uin_icon,
          headFrameId = t_list[i].head_frame_id,
          HasAvatar = t_list[i].HasAvatar,
          time = t_list[i].create_time,
          prize_count = t_list[i].prize_count,
          tread_count = t_list[i].tread_count,
          black_stat = t_list[i].black_stat,
          tip = t_list[i].tip,
          audit_tag = t_list[i].open_svr or 1,
          newest = i == 1
        })
        if self.data.CurCommentTime == 0 or self.data.CurCommentTime > t_list[i].create_time then
          self.data.CurCommentTime = t_list[i].create_time
        end
      end
    end
    self.data.MapCommentInfoListCache[worldid] = t_CommentList
    if callback then
      callback(t_CommentList, worldid, reset, hasMore, 0)
    end
  end
  
  if not self.data.MapCommentInfoListCache[worldid] or bForceRequest then
    local CurCommentTime = startFromBeginning and 0 or self.data.CurCommentTime
    local wid_ = "w" .. worldid
    if 10 <= #wid_ then
      local url = mapservice.getserver() .. "/miniw/map/?act=get_map_comment"
      url = url .. "&fn=w" .. worldid
      if 0 < CurCommentTime then
        url = url .. "&co_time=" .. CurCommentTime
      else
        url = url .. "&top=1"
        if rank and (rank == 3 or rank == 2) then
          url = url .. "&expert=1"
          if uin and 0 < uin then
            url = url .. "&op_uin=" .. uin
          end
        end
      end
      url = UrlAddAuth(url)
      Log("comment url=" .. url)
      if not self.data.MapCommentInfoListCache[worldid] then
        self.data.MapCommentInfoListCache[worldid] = {}
      end
      local userData = {}
      userData.CurCommentTime = CurCommentTime
      userData.worldid = worldid
      userData.t_CommentList = {}
      ns_http.func.rpc(url, RespMapCommentList, userData, nil, true)
    end
  elseif callback then
    callback(self.data.MapCommentInfoListCache[worldid], worldid, false, false, 0)
  end
end

function lobbyService:GetMapCommentInfoListCache(worldid)
  return self.data.MapCommentInfoListCache[worldid]
end
