local ParentRoomCache = ClassEx("ParentRoomCache")

function ParentRoomCache:Init(params)
  self:ResetParames(params)
end

function ParentRoomCache:ResetParames(params)
  params = params or {}
  params.outtime = params.outtime or 6
  if params.outtime <= 0 then
    params.outtime = 6
  end
  self.DEF_INVALID_GID = -1
  self.outtime = params.outtime
  self.cache = {}
  self.requestGid = self.DEF_INVALID_GID
  self.requestSeq = self.DEF_INVALID_GID
  self.callBacks = {}
  setmetatable(self.callBacks, {
    __index = function(k, v)
      return function()
      end
    end
  })
end

function ParentRoomCache:Release()
  self.cache = {}
  self.callBacks = {}
  self:KickRequestTimeOut()
end

function ParentRoomCache:InstallCallBack(funcs)
  self.callBacks.ResponseCallBack = funcs.ResponseCallBack
end

function ParentRoomCache:TickRequestTimeOut()
  self:KickRequestTimeOut()
  self.requestSeq = threadpool:delay(self.outtime, self:FuncHandler(self, self.RequestTimeOut))
end

function ParentRoomCache:KickRequestTimeOut()
  threadpool:kick(self.requestSeq)
  self.requestSeq = self.DEF_INVALID_GID
end

function ParentRoomCache:RequestTimeOut()
  self.requestSeq = self.DEF_INVALID_GID
  self:ResponseMapRooms(nil, self.requestGid)
end

function ParentRoomCache:FuncHandler(obj, method, defaultdata)
  return function(...)
    if defaultdata then
      return method(obj, defaultdata, ...)
    else
      return method(obj, ...)
    end
  end
end

function ParentRoomCache:MatchRequestGid(value)
  return self.requestGid == value
end

function ParentRoomCache:GenRequestGid()
  self.requestGid = tostring(gen_gid())
  return self.requestGid
end

function ParentRoomCache:CleanRequestGid()
  self.requestGid = self.DEF_INVALID_GID
end

local MapRoomDataCache = ClassEx("MapRoomDataCache", ParentRoomCache)
local bHasAddFristMap = false

function MapRoomDataCache:Init(params)
  self.cacheLabel = 0
  self.requestid = nil
  self.CurRequestId = -1
end

function MapRoomDataCache:ResetParames(params)
  self.super:ResetParames(params)
end

function MapRoomDataCache:Release()
  self.super:Release()
end

function MapRoomDataCache:CleanCache()
  self.cache = {}
  CancelAllDownloadingThumbnails()
end

function MapRoomDataCache:RequestHotMaps(clean, gameLabel, flushpos, host_type)
  local mapRooms, label, requestid = {}, gameLabel, ""
  local owids = {}
  local genid = self:GenRequestGid()
  local mk = 1
  local simple = GetInst("RoomService"):GetHotSimpleMaps(gameLabel, flushpos, host_type)
  for _, desc in ipairs(simple) do
    local luaDesc = {
      label = 8,
      thumbnail = desc.url,
      map_type = tonumber(desc.id),
      room_count = 0,
      map_name = desc.name
    }
    if desc.mark == 1 then
      table.insert(mapRooms, mk, luaDesc)
      mk = mk + 1
    else
      table.insert(mapRooms, luaDesc)
    end
    table.insert(owids, luaDesc.map_type)
  end
  local maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(owids, nil, true, true) or {}
  local kvMapInfo = {}
  for index, value in ipairs(maps) do
    kvMapInfo[tostring(value.owid)] = value
  end
  local simpleInfo = GetInst("RoomService"):GetRoomMapsByWids(owids) or {}
  local kvSimpleInfo = {}
  for index, value in ipairs(simpleInfo) do
    if value.map_type then
      kvSimpleInfo[tostring(value.map_type)] = value
    end
  end
  local retInfos = {}
  for index, value in ipairs(mapRooms) do
    local key = tostring(value.map_type)
    if kvMapInfo[key] then
      value.label = kvMapInfo[key].label
      value.map_name = kvMapInfo[key].name
      if kvSimpleInfo[key] then
        value.room_count = kvSimpleInfo[key].room_count or value.room_count
        value.label = value.label == 0 and kvSimpleInfo[key].label or value.label
        value.thumbnail = kvSimpleInfo[key].thumbnail or value.thumbnail
      end
      table.insert(retInfos, value)
    else
      print("hrl no map room key : " .. key)
    end
  end
  self:ResponseMapRooms(retInfos, label, requestid, genid)
end

function MapRoomDataCache:GetCache()
  return self.cache
end

function MapRoomDataCache:FilterMapRoomsByGameLabel(mapRooms, gameLabel)
  if tonumber(gameLabel) == 1 then
    return
  end
  local removeIndex = {}
  for i, v in ipairs(mapRooms) do
    if tonumber(v.label) ~= tonumber(gameLabel) then
      table.insert(removeIndex, i)
    end
  end
  for i = #removeIndex, 1, -1 do
    table.remove(mapRooms, removeIndex[i])
  end
end

function MapRoomDataCache:RequestMapRooms(clean, gameLabel, extraData)
  gameLabel = gameLabel or 1
  if clean then
    self:CleanCache()
  end
  local genid = self:GenRequestGid()
  local mapRooms, label, requestid, recordMsg = GetInst("RoomService"):GetRoomMaps(gameLabel, nil, nil, extraData)
  if extraData and extraData.callback then
    extraData.callback(recordMsg)
  end
  if not mapRooms or #mapRooms == 0 then
    if self:MatchRequestGid(genid) then
      self:ResponseMapRooms(mapRooms, gameLabel, requestid, genid)
    end
    local miniUIManager = GetInst("MiniUIManager")
    local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
    if not multiGameCtrl then
      return
    else
      multiGameCtrl:SetNoMapByRequestMapRooms(gameLabel)
    end
    return true
  end
  self:FilterMapRoomsByGameLabel(mapRooms, gameLabel)
  self.CurRequestId = requestid
  local requestKey = tostring(requestid)
  DebugRoomPrint("RequestMapRooms\233\161\181\231\173\190 gameLabel=", gameLabel, gDebugTraceback())
  DebugRoomPrint("\233\157\158feature\233\161\181\231\173\190-\232\175\183\230\177\130\230\136\191\233\151\180\228\191\161\230\129\175 requestid=", requestid)
  self:ClearUnusedMapRoomCache(requestid)
  if not self.ReportRecommandMapInfoDict then
    self.ReportRecommandMapInfoDict = {}
  end
  self.ReportRecommandMapInfoDict[requestKey] = {}
  self.ReportRecommandMapInfoDict[requestKey].cids = {}
  self.ReportRecommandMapInfoDict[requestKey].normalRoomInfos = {}
  self.ReportRecommandMapInfoDict[requestKey].cloudRoomInfos = {}
  self.ReportRecommandMapInfoDict[requestKey].display = false
  local uin = AccountManager:getUin()
  local isWhite = false
  local openTag = {}
  local openNum = 0
  local recommendMask = 0
  local abTest = false
  if ns_data and ns_data.room_topic and ns_data.room_topic.map_upload then
    if ns_data.room_topic.map_upload.white_list then
      local list = string.split(ns_data.room_topic.map_upload.white_list, ",")
      for index, value in ipairs(list) do
        if tonumber(value) == uin then
          isWhite = true
        end
      end
    end
    if ns_data.room_topic.map_upload.open_tag and not isWhite then
      local tag = string.split(ns_data.room_topic.map_upload.open_tag, ",")
      for index, value in ipairs(tag) do
        local num = tonumber(value)
        openTag[num] = num
      end
    end
    if ns_data.room_topic.map_upload.tap_num then
      openNum = ns_data.room_topic.map_upload.tap_num
    end
  end
  
  local function RoomInfoHandle(abtest, isWhite, openTag, openNum, recommendMask)
    for i, v in ipairs(mapRooms) do
      v.show_recommend = false
      if abtest then
        if not isWhite then
          if v.recommend_type and openTag[v.recommend_type] and recommendMask < openNum then
            recommendMask = recommendMask + 1
            v.show_recommend = true
          end
        elseif v.recommend_type then
          v.show_recommend = true
        end
      end
      table.insert(self.ReportRecommandMapInfoDict[tostring(requestid)].cids, v.map_type)
      table.insert(self.ReportRecommandMapInfoDict[requestKey].normalRoomInfos, {
        name = v.map_name,
        cid = v.map_type,
        roomCount = v.room_count,
        playerCount = v.player_count or 0,
        recommendType = v.recommend_type or 0,
        friendList = v.friend_list or {}
      })
    end
    DebugRoomPrint("\232\175\183\230\177\130\229\156\176\229\155\190\228\191\161\230\129\175-\230\153\174\233\128\154-\229\155\158\232\176\131 requestKey=", requestKey)
    for i1, v1 in pairs(self.ReportRecommandMapInfoDict[requestKey].normalRoomInfos) do
      DebugRoomPrint("\230\153\174\233\128\154-mapId=", v1.cid, ",name=", v1.name, ",playerCnt=", v1.playerCount, ",roomCnt=", v1.roomCount)
    end
    self:ResponseMapRooms(mapRooms, label, requestid, genid)
    
    local function callbackfunc(tb, user_data)
      self:AddRecordMapRoomCache(tb, user_data)
      self:TryReportRecommandMapInfo(user_data.request_id)
      local requestKey = tostring(user_data.request_id)
      if requestKey then
        DebugRoomPrint("\232\175\183\230\177\130\229\156\176\229\155\190\228\191\161\230\129\175-\228\186\145\230\156\141-\229\155\158\232\176\131 requestKey=", requestKey)
        if user_data.normalRoomInfos then
          for K1, v1 in pairs(tb) do
            for i2, v2 in ipairs(user_data.normalRoomInfos) do
              if tostring(v1.cid) == tostring(v2.cid) then
                DebugRoomPrint("\228\186\145\230\156\141-mapId=", v1.cid, ",name=", v2.name, ",playerCnt=", v1.player_count, ",roomCnt=", v1.room_count)
              end
            end
          end
        end
        local roomCache = self.ReportRecommandMapInfoDict[requestKey]
        self.currentGameLabel = user_data.gameLabel
        local miniUIManager = GetInst("MiniUIManager")
        local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
        if multiGameCtrl and roomCache then
          multiGameCtrl:StandMapReqInfo("success", roomCache.cids)
        end
        if roomCache then
          UpdateMapCardDisplay(roomCache)
        end
      end
    end
    
    local cids = self.ReportRecommandMapInfoDict[requestKey].cids
    local reportParams = {
      sceneId = "10",
      cardId = GetRoomLeftTabFromType(gameLabel),
      compId = "SmallMapCard"
    }
    local userData = {
      request_id = requestid,
      cids = cids,
      is_cloud = true,
      params = reportParams,
      normalRoomInfos = normalRoomInfos,
      gameLabel = gameLabel
    }
    local _IsReqCloud = false
    if not _IsReqCloud then
      DebugRoomPrint("\232\175\183\230\177\130\229\156\176\229\155\190\228\191\161\230\129\175-\228\186\145\230\156\141 requestKey=", tostring(requestid))
      local normalRoomInfos = self.ReportRecommandMapInfoDict[tostring(requestid)].normalRoomInfos
      local fakeCloudTb = {}
      for i, mapId in ipairs(cids) do
        fakeCloudTb[tostring(mapId)] = {
          player_count = 0,
          room_count = 0,
          cid = mapId
        }
      end
      callbackfunc(fakeCloudTb, userData)
    else
      threadpool:work(function()
        DebugRoomPrint("\232\175\183\230\177\130\229\156\176\229\155\190\228\191\161\230\129\175-\228\186\145\230\156\141 requestKey=", tostring(requestid))
        local normalRoomInfos = self.ReportRecommandMapInfoDict[tostring(requestid)].normalRoomInfos
        GetInst("RoomService"):ReqMapCloudRoomInfo(cids, callbackfunc, userData)
      end)
    end
  end
  
  RoomInfoHandle(true, isWhite, openTag, openNum, recommendMask)
  return true
end

function MapRoomDataCache:ResponseMapRooms(mapRooms, label, requestid, requestGid)
  if self:MatchRequestGid(requestGid) then
    if GetInst("UIManager"):GetCtrl("NewbieOlineHall") and GetInst("UIManager"):GetCtrl("NewbieOlineHall"):OnlineHallReommendMapIsShow() then
    else
      CancelAllDownloadingThumbnails()
    end
    label = label or 1
    self.cacheLabel = label
    self.requestid = requestid
    self:CleanRequestGid()
    if next(mapRooms) ~= nil then
      print("Harkey ResponseMapRooms has maps")
      if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
        local mapInfo = GetInst("MiniUIGuideMgr"):GetLocalCacheFirstMap()
        if mapInfo then
          print("Harkey ResponseMapRooms insert map")
          table.insert(mapRooms, 1, mapInfo)
        end
      end
      self.cache = mapRooms
      self.callBacks.ResponseCallBack(self.cache)
    elseif GetInst("MiniUIGuideMgr"):IsU1GuideRunning() or GetInst("MiniUIGuideMgr"):HasGuide() then
      self.cache = GetInst("MiniUIGuideMgr"):GetLocalCacheMaps()
      DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\229\156\176\229\155\190 \232\142\183\229\143\150\229\133\156\229\186\149\229\156\176\229\155\190", self.cache)
      self.callBacks.ResponseCallBack(self.cache)
    else
      mapRooms = mapRooms or {}
      self.cache = mapRooms
      self.callBacks.ResponseCallBack(self.cache)
    end
  end
end

function MapRoomDataCache:ReqMapInfoCallback(maps, curMapRooms)
  local mapRooms = curMapRooms or {}
  if maps then
    for i = 1, #maps do
      local server_url = mapservice.thumbnailServers[1]
      local info = maps[i]
      local url = ServerUrlReplaceNode(server_url, info.download_node) .. tostring(info.download_node) .. "/" .. info.download_dir .. "/" .. info.download_thumb_md5 .. ".png"
      local mapRoom = {}
      mapRoom.room_count = 1
      mapRoom.thumbnail = url
      mapRoom.map_name = info.name
      mapRoom.map_type = info.owid
      mapRoom.label = info.label
      table.insert(mapRooms, 1, mapRoom)
    end
    self.cache = mapRooms
    self.callBacks.ResponseCallBack(self.cache)
  end
end

function DebugRoomPrint(text, ...)
  print("[mapinfo]-" .. text, ...)
end

function MapRoomDataCache:GetReportRoomCache(requestId)
  if self.ReportRecommandMapInfoDict then
    return self.ReportRecommandMapInfoDict[tostring(requestId)]
  end
  return nil
end

function MapRoomDataCache:ClearReportRoomCache(requestId)
  if self.ReportRecommandMapInfoDict then
    self.ReportRecommandMapInfoDict[tostring(requestId)] = nil
  end
end

function MapRoomDataCache:AddRecordMapRoomCache(infos, userData)
  local requestid = userData.request_id
  local cids = userData.cids
  local isCloudRoom = userData.is_cloud
  local params = userData.params
  local requestKey = tostring(requestid)
  if not self.ReportRecommandMapInfoDict then
    self.ReportRecommandMapInfoDict = {}
  end
  if not self.ReportRecommandMapInfoDict[requestKey] then
    self.ReportRecommandMapInfoDict[requestKey] = {cids = cids, display = false}
  end
  infos = infos or {}
  local t_infos = {}
  if not next(infos) then
    for i, v in ipairs(cids) do
      table.insert(t_infos, {
        cid = v,
        roomCount = 0,
        playerCount = 0
      })
    end
  else
    for k, v in pairs(infos) do
      table.insert(t_infos, {
        cid = v.cid,
        roomCount = v.room_count or 0,
        playerCount = v.player_count or 0
      })
    end
  end
  if isCloudRoom then
    self.ReportRecommandMapInfoDict[requestKey].cloudRoomInfos = t_infos
    if RoomFrame_GetCurrentSelectFrame() == MultiplePlayFrameColumnEnum.map then
      if self.cache then
        for i, v in ipairs(self.cache) do
          if infos and infos[tostring(v.map_type)] then
            local mapInfo = infos[tostring(v.map_type)]
            if not v.room_count then
              v.room_count = 0
            end
            if mapInfo.room_count then
              v.room_count = v.room_count + mapInfo.room_count
            end
            if not v.player_count then
              v.player_count = 0
            end
            if mapInfo.player_count then
              v.player_count = v.player_count + mapInfo.player_count
            end
          end
        end
      end
    elseif RoomFrame_GetCurrentSelectFrame() == MultiplePlayFrameColumnEnum.recent then
    end
  else
    self.ReportRecommandMapInfoDict[requestKey].normalRoomInfos = t_infos
  end
  if not self.ReportParamsDict then
    self.ReportParamsDict = {}
  end
  self.ReportParamsDict[requestKey] = params
end

function MapRoomDataCache:ClearUnusedMapRoomCache(requestid)
  if not self.ReportRecommandMapInfoDict then
    return
  end
  local requestKey = tostring(requestid)
  for k, v in pairs(self.ReportRecommandMapInfoDict) do
    if k ~= requestKey and not v.display then
      self.ReportRecommandMapInfoDict[k] = nil
      if self.ReportParamsDict then
        self.ReportParamsDict[k] = nil
      end
      DebugRoomPrint("\232\128\131\232\153\145\228\186\145\230\156\141\230\142\165\229\143\163\229\187\182\232\191\159\229\146\140\233\162\145\231\185\129\231\130\185\229\135\187\233\161\181\231\173\190\239\188\140\229\136\160\233\153\164\230\156\170\232\162\171\230\184\178\230\159\147\231\154\132\229\142\134\229\143\178\230\149\176\230\141\174", v.cids)
    end
  end
end

function MapRoomDataCache:TryReportRecommandMapInfo(requestid, noDisplayList)
  local requestKey = tostring(requestid)
  if not self.ReportRecommandMapInfoDict or not self.ReportRecommandMapInfoDict[requestKey] then
    return
  end
  local roomCache = self.ReportRecommandMapInfoDict[requestKey]
  if not roomCache.normalRoomInfos or not next(roomCache.normalRoomInfos) then
    DebugRoomPrint("\233\157\158\228\186\145\230\156\141\230\136\191\233\151\180\230\149\176\230\141\174\230\156\170\232\142\183\229\143\150")
    return
  end
  if not roomCache.cloudRoomInfos or not next(roomCache.cloudRoomInfos) then
    DebugRoomPrint("\228\186\145\230\156\141\230\136\191\233\151\180\230\149\176\230\141\174\230\156\170\232\142\183\229\143\150")
    return
  end
  if roomCache.display or noDisplayList then
  else
    DebugRoomPrint("\230\155\157\229\133\137\230\156\170\229\174\140\230\136\144")
  end
  self:ReportRecommandMapRoomInfo(requestid)
end

function MapRoomDataCache:ReportRecommandMapRoomInfo(requestId)
  local requestKey = tostring(requestId)
  local roomCache = self.ReportRecommandMapInfoDict[requestKey]
  if roomCache then
    local normalRoomInfos = roomCache.normalRoomInfos
    local reportInfos = {}
    
    local function getDesc(map_id)
      for i, v in ipairs(self.cache) do
        if tostring(v.map_type) == tostring(map_id) then
          return v
        end
      end
    end
    
    for i, v in ipairs(normalRoomInfos) do
      local mapInfo = getDesc(v.cid)
      reportInfos[tostring(v.cid)] = {
        totalRoomCnt = v.roomCount or 0,
        totalPlayerCnt = v.playerCount or 0,
        cid = v.cid,
        name = mapInfo and mapInfo.map_name or "\233\157\158\229\189\147\229\137\141"
      }
    end
    local cloudRoomInfos = roomCache.cloudRoomInfos
    for i, v in ipairs(cloudRoomInfos) do
      if v.cid then
        local cidKey = tostring(v.cid)
        if v.roomCount and type(v.roomCount) == "number" then
          reportInfos[cidKey].totalRoomCnt = reportInfos[cidKey].totalRoomCnt + v.roomCount
        end
        if v.playerCount and type(v.playerCount) == "number" then
          reportInfos[cidKey].totalPlayerCnt = reportInfos[cidKey].totalPlayerCnt + v.playerCount
        end
      else
      end
    end
    local reportParams = self.ReportParamsDict[requestKey]
    local standby2Str = ""
    local idx = 1
    for cid, v in pairs(reportInfos) do
      if idx == 1 then
        standby2Str = v.cid .. "#" .. v.totalPlayerCnt .. "#" .. v.totalRoomCnt
      else
        standby2Str = standby2Str .. "_" .. v.cid .. "#" .. v.totalPlayerCnt .. "#" .. v.totalRoomCnt
      end
      idx = idx + 1
      DebugRoomPrint("\228\184\138\230\138\165-TT\230\136\191\233\151\180 \229\156\176\229\155\190\229\144\141\229\173\151=", v.name, ",cid=", cid, ",\230\136\191\233\151\180\230\149\176=", v.totalRoomCnt, ",\231\142\169\229\174\182\228\186\186\230\149\176=", v.totalPlayerCnt)
    end
    local isInGame = reportParams.isInGame and "2" or "1"
    DebugRoomPrint("\228\184\138\230\138\165-\229\174\140\230\136\144-------------------------------")
    standReportEvent(reportParams.sceneId, reportParams.cardId, reportParams.compId, "room_check", {standby1 = isInGame, standby2 = standby2Str})
    UpdateMapCardDisplay(roomCache)
    local curRequestKey
    if self.CurRequestId then
      curRequestKey = tostring(self.CurRequestId)
    end
    if curRequestKey and curRequestKey ~= requestKey then
      local roomCache2 = self.ReportRecommandMapInfoDict[curRequestKey]
      if roomCache2 and roomCache2.display then
        UpdateMapCardDisplay(roomCache2)
        self.ReportRecommandMapInfoDict[curRequestKey] = nil
        self.CurRequestId = nil
      end
    end
    self.ReportRecommandMapInfoDict[requestKey] = nil
    self.ReportParamsDict[requestKey] = nil
  end
end

function GetRoomLeftTabFromType(filterType)
  filterType = filterType or 8
  local tab = RoomFrame_GetCurrentSelectFrame()
  if tab == MultiplePlayFrameColumnEnum.room then
    return G_ReportCardNameMashFilterTypePlayerRoom[filterType] or G_ReportCardNameMashFilterTypePlayerRoom[8]
  elseif tab == MultiplePlayFrameColumnEnum.map then
    return G_ReportCardNameMashFilterType[filterType] or G_ReportCardNameMashFilterType[8]
  elseif tab == MultiplePlayFrameColumnEnum.recent then
    return "MINI_MUTIPLAYERLOBBY_MYREC_4"
  end
end

function MapRoomDataCache:CacheReportParams(sceneId, cardId, compId)
  self.reportParams = {
    sceneId = sceneId,
    cardId = cardId,
    compId = compId
  }
end

function MapRoomDataCache:RecordRecentRoomInfo(requestId, cids, params, noDisplayList)
  threadpool:work(function()
    threadpool:wait(0)
    self.CurRequestId = requestId
    self:ClearUnusedMapRoomCache(requestId)
    
    local function callbackfunc(tb, user_data)
      if user_data.is_cloud then
        DebugRoomPrint("\232\175\183\230\177\130\231\155\184\229\133\179\229\156\176\229\155\190\228\191\161\230\129\175 \228\186\145\230\156\141\229\155\158\232\176\131tb=", tb, ",user_data=", user_data)
      else
        DebugRoomPrint("\232\175\183\230\177\130\231\155\184\229\133\179\229\156\176\229\155\190\228\191\161\230\129\175 \233\157\158\228\186\145\230\156\141\229\155\158\232\176\131tb=", tb, ",user_data=", user_data)
      end
      self:AddRecordMapRoomCache(tb, user_data)
      self:TryReportRecommandMapInfo(user_data.request_id, noDisplayList or false)
    end
    
    GetInst("RoomService"):ReqMapNormalRoomInfo(cids, callbackfunc, {
      request_id = requestId,
      cids = cids,
      is_cloud = false,
      params = params
    })
    local userData = {
      request_id = requestId,
      cids = cids,
      is_cloud = true,
      params = params
    }
    local _IsReqCloud = false
    if not _IsReqCloud then
      local fakeCloudTb = {}
      for i, mapId in ipairs(cids) do
        fakeCloudTb[tostring(mapId)] = {
          room_count = 0,
          player_count = 0,
          cid = mapId
        }
      end
      callbackfunc(fakeCloudTb, userData)
    else
      GetInst("RoomService"):ReqMapCloudRoomInfo(cids, callbackfunc, userData)
    end
  end)
end

function MapRoomDataCache:GetCurMapExtraInfoWithId(cid)
  local cidKey = tostring(cid)
  if self.CurPageCache then
    local totalPlayerCnt = 0
    local totalRoomCnt = 0
    local hasCid = false
    for i, v in ipairs(self.CurPageCache.cloudRoomInfos) do
      if tostring(v.cid) == cidKey then
        if v.roomCount and type(v.roomCount) == "number" then
          totalRoomCnt = totalRoomCnt + v.roomCount
        end
        if v.playerCount and type(v.playerCount) == "number" then
          totalPlayerCnt = totalPlayerCnt + v.playerCount
        end
        hasCid = true
        break
      end
    end
    for i, v in ipairs(self.CurPageCache.normalRoomInfos) do
      if tostring(v.cid) == cidKey then
        if v.roomCount and type(v.roomCount) == "number" then
          totalRoomCnt = totalRoomCnt + v.roomCount
        end
        if v.playerCount and type(v.playerCount) == "number" then
          totalPlayerCnt = totalPlayerCnt + v.playerCount
        end
        hasCid = true
        break
      end
    end
    if hasCid then
      return {
        cid = cid,
        totalPlayerCnt = totalPlayerCnt,
        totalRoomCnt = totalRoomCnt
      }
    end
  end
  return nil
end
