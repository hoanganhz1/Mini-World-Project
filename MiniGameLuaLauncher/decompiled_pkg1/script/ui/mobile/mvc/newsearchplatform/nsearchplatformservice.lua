local NSearchPlatformService = ClassEx("NSearchPlatformService")
local instance

function NSearchPlatformService:GetInst()
  instance = instance or ClassList.NSearchPlatformService:instance()
  return instance
end

NSearchPlatformEntrance = {
  MiniWorks = "3",
  MultiPlayer = "10",
  Other = ""
}
NSearchPlatformResultType = {
  Player = "1",
  Room = "2",
  Map = "3"
}

function NSearchPlatformService:Init()
  self.INT_MAX = 2047483647
  self.m_hotWordsCache = {
    wordlist = {},
    switched = {},
    cacheKey = "",
    requestID = nil
  }
end

function NSearchPlatformService:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function NSearchPlatformService:ABTestSwitch()
  if get_game_env() == 1 then
    return true
  end
  local ret = true
  return ret
end

function NSearchPlatformService:ResourceABTestSwitch()
  return false
end

function NSearchPlatformService:GetHotWordList()
  return self.m_hotWordsCache.wordlist
end

function NSearchPlatformService:GetSwitchedHotWord()
  return self.m_hotWordsCache.switched
end

function NSearchPlatformService:GetHotWordRequestID()
  if "string" == type(self.m_hotWordsCache.requestID) and #self.m_hotWordsCache.requestID > 0 then
    return self.m_hotWordsCache.requestID
  else
    return nil
  end
end

function NSearchPlatformService:SwitchHotWord(count)
  if #self.m_hotWordsCache.switched == 0 and count >= #self.m_hotWordsCache.wordlist or count <= 0 then
    return false
  else
    count = count >= #self.m_hotWordsCache.wordlist and #self.m_hotWordsCache.wordlist or count
    for index = 1, count do
      table.insert(self.m_hotWordsCache.switched, self.m_hotWordsCache.wordlist[1])
      table.remove(self.m_hotWordsCache.wordlist, 1)
    end
    if #self.m_hotWordsCache.wordlist == 0 then
      self.m_hotWordsCache.wordlist = self.m_hotWordsCache.switched
      self.m_hotWordsCache.switched = {}
    end
    return true
  end
end

function NSearchPlatformService:MergeSearchInterfaceSwitch()
  return true
end

function NSearchPlatformService:ShowSearchPlatform(fromview)
  if ClientCurGame and ClientCurGame:isInGame() then
    return
  end
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
    GetInst("MiniUIManager"):OpenUI("SearchPlatform", "miniui/miniworld/SearchPlatform", "SearchPlatformAutoGen")
  else
    GetInst("UIManager"):Open("NSearchPlatform", {Entrance = fromview})
    if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("multiGame") and IsUIFrameShown("NSearchPlatform") then
      local frameLevel = getglobal("RoomFrame"):GetFrameLevel() + 2
      getglobal("NSearchPlatform"):SetFrameLevel(frameLevel)
    end
  end
end

function NSearchPlatformService:HideSearchPlatform(fromview)
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
    GetInst("MiniUIManager"):CloseUI("SearchPlatformAutoGen", true)
  else
    GetInst("UIManager"):Close("NSearchPlatform")
  end
end

function NSearchPlatformService:SyncRpc(url, timeout, checkInGame, showLoadLoop)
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
    print("NSearchPlatformService:SyncRpc:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:NSearchPlatformService - func:SyncRpc " .. gid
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

function NSearchPlatformService:SyncRpc_string_raw(url, timeout, checkInGame, showLoadLoop)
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
    print("NSearchPlatformService:SyncRpc:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:NSearchPlatformService - func:SyncRpc_string_raw " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc_string_raw(url, callback, nil, nil)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function NSearchPlatformService:SyncReqMapInfo(owids, timeout, checkInGame, showLoadLoop)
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
  if "table" == type(owids) and next(owids) then
    local function callback(_ret)
      print("[\230\144\156\231\180\162\232\129\148\230\156\186\229\164\167\229\142\133\229\156\176\229\155\190]\232\191\148\229\155\158\229\156\176\229\155\190\228\191\161\230\129\175\231\187\147\230\158\156 ret=", _ret)
      
      print("NSearchPlatformService:SyncReqMapInfo:callback:", _ret)
      bNeedWaiting = false
      ret = _ret
      threadpool:notify(gid, ErrorCode.OK, _ret)
    end
    
    local loopTag = "file:NSearchPlatformService - func:SyncReqMapInfo " .. gid
    if showLoadLoop then
      ShowLoadLoopFrame(true, loopTag)
    end
    ReqMapInfo(owids, callback)
    if not showLoadLoop then
      ShowLoadLoopFrame(false)
    end
    if bNeedWaiting then
      code, _ret = threadpool:wait(gid, timeout)
    end
    if showLoadLoop then
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  return ret
end

function NSearchPlatformService:ParseSearchKeyToUin(inputStr)
  local spos, epos, uin, rtype = string.find(inputStr .. "-0", "(%d+)-(%d+)")
  uin = spos == 1 and tonumber(uin) or 0
  rtype = epos == #inputStr and tonumber(rtype) or nil
  return uin, rtype
end

function NSearchPlatformService:RequestSearchColligateSync(inputStr, checkInGame, showLoadLoop)
  if self:MergeSearchInterfaceSwitch() then
    return self:SearchMergeInterfaceSync(inputStr, checkInGame, showLoadLoop)
  else
    return self:SearchColligateInterfaceSync(inputStr, checkInGame, showLoadLoop)
  end
end

function NSearchPlatformService:SearchMergeInterfaceSync(inputStr, checkInGame, showLoadLoop, action_oversea)
  local infos = {
    roomlist = {},
    players = {},
    maps = {}
  }
  if "string" == type(inputStr) and 0 < #inputStr then
    local act = action_oversea and "merge_search_overseas" or "merge_search"
    local url = mapservice.getserver() .. "/miniw/map/?act=" .. act
    url = url .. "&key=" .. inputStr
    url = RoomManager.getRoomZone and url .. "&room_zone=" .. RoomManager:getRoomZone() or url
    url = UrlAddAuth(url)
    local ret = self:SyncRpc(url, nil, checkInGame, showLoadLoop)
    if "table" == type(ret) then
      print("[\230\144\156\231\180\162\232\129\148\230\156\186\229\164\167\229\142\133\229\156\176\229\155\190]\232\191\148\229\155\158\230\144\156\231\180\162\231\187\147\230\158\156 ret=", ret)
      if ret.urls then
        SetMapServers(ret.urls)
      end
      if ret.t == 1 then
        if "table" == type(ret.data1) then
          local uinlist = {}
          for index, value in ipairs(ret.data1) do
            table.insert(uinlist, JSON:decode(value.id))
          end
          infos.players = self:RequestPlayerProfileList(uinlist, checkInGame, showLoadLoop)
        end
        if "table" == type(ret.data2) and "table" == type(ret.data2.map_info_list) then
          for owid, src in pairs(ret.data2.map_info_list) do
            if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
              local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
              map.owid = owid
              UpdateMapInfoFromHttpRespComment(map, src.comment)
              PrintMapInfo(map)
              table.insert(infos.maps, map)
            end
          end
        end
        if "table" == type(ret.data3) and 0 == ret.data3.result and "table" == type(ret.data3.room_info) then
          local roomDesc = AllRoomManager:TransHttpNormalRoomNotAdd(ret.data3.room_info)
          table.insert(infos.roomlist, roomDesc)
        end
        if "table" == type(ret.data4) and 0 == ret.data4.ret and "table" == type(ret.data4.data) then
          for _, data in ipairs(ret.data4.data) do
            data.isCloudRoom = true
            table.insert(infos.roomlist, data)
          end
        end
      elseif ret.t == 2 and "table" == type(ret.data) and next(ret.data) then
        local owids = {}
        for index, value in ipairs(ret.data) do
          table.insert(owids, JSON:decode(value.id))
        end
        infos.maps = self:SyncReqMapInfo(owids, nil, checkInGame, showLoadLoop) or {}
      end
    end
    local uin, rtype = self:ParseSearchKeyToUin(inputStr)
  end
  return infos
end

function NSearchPlatformService:SearchColligateInterfaceSync(inputStr, checkInGame, showLoadLoop)
  local infos = {
    roomlist = {},
    players = {},
    maps = {}
  }
  if "string" == type(inputStr) and 0 < #inputStr then
    local uin, rtype = self:ParseSearchKeyToUin(inputStr)
    if rtype == nil then
      infos.players = self:RequestSearchPlayerByUinSync(uin, checkInGame, showLoadLoop)
    end
    if #infos.players == 1 then
      infos.roomlist = self:RequestSearchRoomByUinSync(uin, rtype, checkInGame, showLoadLoop)
    end
    if uin and 1000 <= uin and uin <= self.INT_MAX and #infos.players == 1 then
      infos.maps = self:RequestSearchMapByUinSync(uin, checkInGame, showLoadLoop)
    else
      infos.maps = self:RequestSearchMapByStrSync(inputStr, checkInGame, showLoadLoop)
    end
  end
  return infos
end

function NSearchPlatformService:RequestSearchPlayerByUinSync(uin, checkInGame, showLoadLoop)
  local players = {}
  uin = tonumber(uin)
  if "number" == type(uin) and 1000 <= uin and uin <= self.INT_MAX then
    local url = mapservice.getserver() .. "/miniw/map/?act=search_by_key&type=player&key=" .. uin
    url = UrlAddAuth(url)
    local ret = self:SyncRpc(url, nil, checkInGame, showLoadLoop)
    if ret and ret.ret == 0 and ret.data.msg and next(ret.data.msg) then
      local uinlist = {}
      for index, value in ipairs(ret.data.msg) do
        table.insert(uinlist, JSON:decode(value.id))
      end
      players = self:RequestPlayerProfileList(uinlist, checkInGame, showLoadLoop)
    end
  end
  return players
end

function NSearchPlatformService:RequestSearchRoomByUinSync(uin, rtype, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame:isInGame() then
    return {}
  end
  local roomlist = {}
  uin = tonumber(uin)
  if "number" == type(uin) and 1000 <= uin and uin <= self.INT_MAX then
    uin = getLongUin(uin)
    roomlist = GetInst("RoomService"):ReqRoomListByUinSync(uin, rtype, showLoadLoop, {outtime = 10}) or {}
  end
  return roomlist
end

function NSearchPlatformService:RequestSearchMapByUinSync(uin, checkInGame, showLoadLoop, notuse_cache)
  local maps = {}
  if "number" == type(uin) and 1000 <= uin and uin <= self.INT_MAX then
    local ret
    if g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[uin] and g_HttpMergeData.search_user_maps[uin].data and not notuse_cache then
      if type(g_HttpMergeData.search_user_maps[uin].data) == "string" then
        g_HttpMergeData.search_user_maps[uin].data = safe_string2table(g_HttpMergeData.search_user_maps[uin].data)
      end
      ret = g_HttpMergeData.search_user_maps[uin].data
    else
      local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. uin
      url = UrlAddAuth(url)
      ret = self:SyncRpc(url, nil, checkInGame, showLoadLoop)
      if not g_HttpMergeData.search_user_maps[uin] then
        g_HttpMergeData.search_user_maps[uin] = {}
      end
      g_HttpMergeData.search_user_maps[uin].data = ret
      g_HttpMergeData.search_user_maps[uin].time = os.time()
    end
    if "table" == type(ret) and "table" == type(ret.map_info_list) then
      if ret.urls then
        SetMapServers(ret.urls)
      end
      for owid, src in pairs(ret.map_info_list) do
        if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
          local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
          map.owid = owid
          UpdateMapInfoFromHttpRespComment(map, src.comment)
          PrintMapInfo(map)
          table.insert(maps, map)
        end
      end
    end
  end
  return maps
end

function NSearchPlatformService:RequestSearchMapByStrSync(inputStr, checkInGame, showLoadLoop, mode)
  local maps = {}
  if "string" == type(inputStr) and 0 < #inputStr then
    local url = mapservice.getserver() .. "/miniw/map/?act=search_by_key&type=map&key=" .. inputStr
    if mode then
      url = url .. "&mode=" .. mode
    end
    url = UrlAddAuth(url)
    local ret = self:SyncRpc(url, nil, checkInGame, showLoadLoop)
    if "table" == type(ret) and ret.ret == 0 and ret.data.msg and next(ret.data.msg) then
      local owids = {}
      for i = 1, #ret.data.msg do
        table.insert(owids, JSON:decode(ret.data.msg[i].id))
      end
      maps = self:SyncReqMapInfo(owids, nil, checkInGame, showLoadLoop) or {}
    end
  end
  return maps
end

function NSearchPlatformService:RequestPlayerProfileList(uinTab, checkInGame, showLoadLoop)
  local players = {}
  if "table" == type(uinTab) and next(uinTab) then
    local url = mapservice.getserver() .. "/miniw/profile/?act=getProfileBatch2&op_uin_list=" .. table.concat(uinTab, "-")
    url = UrlAddAuth(url)
    local ret = self:SyncRpc(url, nil, checkInGame, showLoadLoop)
    if ret then
      for _, value in ipairs(ret) do
        if value.profile and next(value.profile) and value.profile.RoleInfo and next(value.profile.RoleInfo) then
          table.insert(players, value)
        end
      end
    end
  end
  return players
end

function NSearchPlatformService:ReqWorkSearchHotWordSync(checkInGame, showLoadLoop, requestID, timeout)
  local env = "&env=" .. get_game_env()
  local lang = "&lang=" .. (get_game_lang() or "nil")
  local url = g_http_root_map .. "miniw/esproxy?act=hot_words&num=50"
  url = UrlAddAuth(url) .. env .. "&uin=" .. AccountManager:getUin() .. lang
  if requestID then
    url = url .. "&" .. "requestID=" .. requestID
  end
  local res = self:SyncRpc_string_raw(url, timeout, checkInGame, showLoadLoop)
  local ok, ret = pcall(JSON.decode, JSON, res)
  if ok and type(ret) == "table" then
    pcall(function()
      if ret.ret == 0 and ret.msg.data and next(ret.msg.data) then
        local newHotCheckKey = table.concat(ret.msg.data, "-")
        if newHotCheckKey ~= self.m_hotWordsCache.cacheKey then
          local tab = {
            wordlist = {},
            switched = {},
            cacheKey = newHotCheckKey
          }
          local data = ret.msg.data
          local oversea_no_fire = isAbroadEvn()
          for i = 1, #data do
            if oversea_no_fire then
              table.insert(tab.wordlist, {
                word = data[i],
                fire = false
              })
            else
              table.insert(tab.wordlist, {
                word = data[i],
                fire = i <= 3
              })
            end
          end
          self.m_hotWordsCache.cacheKey = tab.cacheKey
          self.m_hotWordsCache.switched = tab.switched
          self.m_hotWordsCache.wordlist = tab.wordlist
        end
        self.m_hotWordsCache.requestID = requestID
      end
    end)
  end
end
