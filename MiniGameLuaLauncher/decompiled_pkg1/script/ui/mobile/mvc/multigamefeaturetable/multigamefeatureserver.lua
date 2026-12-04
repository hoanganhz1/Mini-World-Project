local server = Class("multiGameFeatureServer")
local maxNum = 6
local hasMoreRecent = false
local currentIndex = 0
local reqIndexTable = {}

function server:ReqConfig(onlyRefresh)
  local s2, _, s2t = get_login_sign()
  local reqAddPath = UrlPath:GetAddress(UrlPathConf.FeatureInfo)
  if not onlyRefresh then
    currentIndex = currentIndex + 1
    if self.refreshIndex then
      currentIndex = reqIndexTable[self.refreshIndex] or 0
      currentIndex = currentIndex + 1
      reqIndexTable[self.refreshIndex] = currentIndex
    end
  end
  local extParam = {
    requestid = gen_gid(),
    time = getServerTime(),
    uin = AccountManager:getUin(),
    s2t = s2t,
    ver = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil",
    apiid = GetClientInfo():getApiId(),
    lang = get_game_lang(),
    country = get_game_country() or "nil",
    section = GetInst("GameHallDataManager"):SyncGetRoomConfig(),
    refreshIndex = currentIndex
  }
  if not extParam.uin or tonumber(extParam.uin) == 1 then
    return
  end
  reqAddPath = reqAddPath .. "&" .. httpServer:GetParamStrEncode(extParam)
  ns_http.func.rpc_string_raw(reqAddPath, function(...)
    self:onGetFeatureConfig(...)
  end)
end

function server:onGetFeatureConfig(ret)
  ret = safe_string2table(ret)
  MiniLog("onGetFeatureConfig cfg is", table2json(ret))
  if not (ret and ret.modulesetting) or not self:checkFeatureCfg(ret) then
    multiGameFeatureMgr:SetFeatureTableConfig(nil)
    return
  end
  if self.refreshIndex then
    self:refreshGetInfo(ret)
  else
    local cfg = self:dealFeatureCfg(ret)
    self.cfg = cfg
  end
  self:sortMapInfo()
  self:checkMapHasUpLoad()
end

function server:checkMapHasUpLoad()
  local checkMaps = {}
  local checkIndexInfo = {}
  local reqIndex = currentIndex
  for modelIndex, v in ipairs(self.cfg.modulesetting) do
    for mapIndex, map in ipairs(v.maps) do
      table.insert(checkMaps, map.wid)
      table.insert(checkIndexInfo, {
        modelIndex = modelIndex,
        mapIndex = mapIndex,
        mapid = map.wid
      })
    end
  end
  ReqMapInfo(checkMaps, function(...)
    self:onCheckInfoCallback((...), checkIndexInfo, reqIndex)
  end)
end

function server:onCheckInfoCallback(maps, checkIndexInfo, reqIndex)
  if reqIndex ~= currentIndex then
    return
  end
  local removeTable = {}
  for i, v in ipairs(checkIndexInfo) do
    local haveMapid = tonumber(v.mapid)
    local hasMapInfo = false
    for mapIndex, mapInfo in ipairs(maps) do
      local getMapId = tonumber(mapInfo.owid)
      if haveMapid == getMapId then
        hasMapInfo = true
        if mapInfo.open == 2 then
          table.insert(removeTable, v)
        end
        break
      end
    end
    if not hasMapInfo then
      table.insert(removeTable, v)
    end
  end
  for i = #removeTable, 1, -1 do
    local mapTableIndex = removeTable[i].modelIndex
    local mapIndex = removeTable[i].mapIndex
    if not self.cfg.modulesetting[mapTableIndex] then
      break
    end
    local maps = self.cfg.modulesetting[mapTableIndex].maps
    table.remove(maps, mapIndex)
    if #maps == 0 then
      table.remove(self.cfg.modulesetting, mapTableIndex)
    end
  end
  self:setRecentMaxNum()
  multiGameFeatureMgr:SetFeatureTableConfig(self.cfg)
  if not IsUIFrameShown("LoadingFrame") and IsUIFrameShown("RoomFrame") then
    multiGameFeatureMgr:setRoomLeftBTNs()
  end
  if multiGameFeatureMgr:GetCanUseFeatureTable() and IsUIFrameShown("RoomFrame") and multiGameFeatureMgr:IsShowRoomAndPlayer() then
    self:getRoomInfoByMapIds(maps)
  end
end

function server:setRecentMaxNum()
  for _, v in ipairs(self.cfg.modulesetting) do
    if v.isRecent then
      local tempMap = {}
      for i, mapInfo in ipairs(v.maps) do
        if #tempMap < maxNum then
          table.insert(tempMap, mapInfo)
        else
          break
        end
      end
      v.maps = tempMap
    end
  end
end

function server:getRoomInfoByMapIds(maps)
  local mapIds = {}
  for idx, v1 in pairs(self.cfg.modulesetting) do
    for idx2, v2 in ipairs(v1.maps) do
      table.insert(mapIds, tostring(v2.wid))
    end
  end
  if #mapIds == 0 then
    return
  end
  local mapInfoDict = {}
  for i, mapInfo in ipairs(maps) do
    mapInfoDict[tostring(mapInfo.owid)] = mapInfo
  end
  local normalRoomInfo = {}
  local cloudRoomInfo = {}
  local hasGetNormalRoom = false
  local hasGetCloudRoom = false
  
  local function onGetRoomCallBack(_retTable)
    multiGameFeatureMgr:SetFeatureRoomInfos(_retTable)
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.MultiGame_GetConfig)
  end
  
  local function onGetMsg(_mapIds)
    if hasGetNormalRoom and hasGetCloudRoom then
      local retTable = {}
      for i, mapId in ipairs(_mapIds) do
        local room_count = 0
        local player_count = 0
        if cloudRoomInfo[tostring(mapId)] then
          room_count = room_count + cloudRoomInfo[tostring(mapId)].room_count
          player_count = player_count + cloudRoomInfo[tostring(mapId)].player_count
        end
        if normalRoomInfo[tostring(mapId)] then
          room_count = room_count + normalRoomInfo[tostring(mapId)].room_count
          player_count = player_count + normalRoomInfo[tostring(mapId)].player_count
        end
        retTable[mapId] = {room_count = room_count, player_count = player_count}
        print("logFeature \230\152\190\231\164\186\231\178\190\233\128\137\230\149\176\230\141\174 \229\156\176\229\155\190\229\144\141=", mapInfoDict[tostring(mapId)] and mapInfoDict[tostring(mapId)].name, ",cid=", mapId, ",\230\136\191\233\151\180\230\149\176=", room_count, ",\228\186\186\230\149\176=", player_count)
      end
      onGetRoomCallBack(retTable)
    end
  end
  
  local function onGetNormalRoom(tb)
    hasGetNormalRoom = true
    normalRoomInfo = tb
    onGetMsg(mapIds)
  end
  
  threadpool:work(function()
    GetInst("RoomService"):ReqMapNormalRoomInfo(mapIds, onGetNormalRoom)
  end)
  
  local function onGetCloudRoom(tb)
    hasGetCloudRoom = true
    cloudRoomInfo = tb
    onGetMsg(mapIds)
  end
  
  local _IsReqCloud = false
  if not _IsReqCloud then
    local fakeCloudTb = {}
    for i, v in ipairs(mapIds) do
      fakeCloudTb[tostring(v)] = {
        room_count = 0,
        player_count = 0,
        cid = v
      }
    end
    onGetCloudRoom(fakeCloudTb)
  else
    threadpool:work(function()
      GetInst("RoomService"):ReqMapCloudRoomInfo(mapIds, onGetCloudRoom)
    end)
  end
end

function server:refreshGetInfo(cfg)
  local changeIndex = 0
  for i, v in ipairs(multiGameFeatureMgr.cfg.modulesetting) do
    if v.module_id == self.refreshIndex then
      changeIndex = i
      break
    end
  end
  local getIndex = 0
  for i, v in ipairs(cfg.modulesetting) do
    if v.module_id == self.refreshIndex then
      getIndex = i
      break
    end
  end
  if changeIndex ~= 0 and getIndex ~= 0 then
    local currentGetModuleSetting = cfg.modulesetting[getIndex]
    if #currentGetModuleSetting.maps == 0 then
      table.remove(multiGameFeatureMgr.cfg.modulesetting, changeIndex)
    else
      multiGameFeatureMgr.cfg.modulesetting[changeIndex] = cfg.modulesetting[getIndex]
    end
  else
    ShowGameTips("not found modulesetting idx", 3)
    print("feature server need found index is", self.refreshIndex)
    print("feature get cfg is", cfg)
    print("feature current cfg is", multiGameFeatureMgr.cfg)
  end
end

function server:sortMapInfo()
  local mapInfo = self.cfg.modulesetting
  for i, v in ipairs(mapInfo) do
    local notPositionMap = {}
    local positionMap = {}
    for mapPos, map in ipairs(v.maps) do
      if not map.position_id then
        table.insert(notPositionMap, map)
      else
        table.insert(positionMap, {
          index = map.position_id,
          map = map
        })
      end
    end
    table.sort(positionMap, function(a, b)
      return a.index < b.index
    end)
    for i, v in ipairs(positionMap) do
      local insertIndex = v.index <= #notPositionMap + 1 and v.index or #notPositionMap + 1
      table.insert(notPositionMap, insertIndex, v.map)
    end
    v.maps = notPositionMap
  end
end

function server:dealFeatureCfg(cfg)
  local hasRecent = true
  for i, v in ipairs(cfg.basesetting) do
    hasRecent = tonumber(v.module_recent) == 1
    maxNum = v.recent_num or 20
  end
  if hasRecent and #cfg.recent > 0 then
    local recentCfg = {}
    recentCfg.maps = self:getRecentMaps(cfg)
    recentCfg.module_name = GetS(55264)
    recentCfg.button_refresh = 0
    recentCfg.isRecent = true
    table.insert(cfg.modulesetting, 1, recentCfg)
  end
  for _, v in ipairs(cfg.modulesetting) do
    local maps = v.maps
    for i = #maps, 1, -1 do
      local mapData = maps[i]
      if not mapData.name then
        table.remove(maps, i)
      elseif not check_apiid_ver_conditions_shop(mapData) then
        table.remove(maps, i)
      end
    end
  end
  local moduleSetting = cfg.modulesetting
  for i = #moduleSetting, 1, -1 do
    if #moduleSetting[i].maps == 0 then
      table.remove(moduleSetting, i)
    end
  end
  return cfg
end

function server:getRecentMaps(cfg)
  local retTable = {}
  hasMoreRecent = true
  for i = 1, #cfg.recent do
    if not cfg.recent[i] then
      hasMoreRecent = false
      break
    end
    cfg.recent[i].position_id = nil
    table.insert(retTable, cfg.recent[i])
  end
  return retTable
end

function server:getHasMoreRecent()
  return hasMoreRecent
end

function server:getHasRecent()
  local hasRecent = false
  for i, v in ipairs(self.cfg.basesetting) do
    hasRecent = tonumber(v.module_recent) == 1
  end
  if hasRecent then
    if self.cfg and self.cfg.recent and next(self.cfg.recent) then
      return true
    else
      return false
    end
  else
    return false
  end
end

function server:getMaxNum()
  return maxNum
end

function server:setRefreshData(dataIndex)
  self.refreshIndex = dataIndex
end

function server:checkFeatureCfg(cfg)
  print("check checkFeatureCfg", cfg.basesetting)
  local ret = true
  if cfg.basesetting then
    for i, v in ipairs(cfg.basesetting) do
      ret = ret and tonumber(v.control) == 1
      ret = ret and check_apiid_ver_conditions(v)
      multiGameFeatureMgr:SetTableName(v.tab_name)
    end
  end
  return ret
end

function server:ReportEnterMap(mapId)
  local homegarden = AccountManager:getHGWorld()
  if homegarden and homegarden.worldid and tonumber(homegarden.worldid) == tonumber(mapId) then
    return
  end
  local s2, _, s2t = get_login_sign()
  local reqAddPath = UrlPath:GetAddress(UrlPathConf.FeatureEnterMap)
  local extParam = {
    requestid = gen_gid(),
    time = getServerTime(),
    uin = AccountManager:getUin(),
    s2t = s2t,
    ver = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil",
    apiid = GetClientInfo():getApiId(),
    lang = get_game_lang(),
    country = get_game_country() or "nil",
    section = gFunc_getGameZone(),
    wid = mapId
  }
  reqAddPath = reqAddPath .. "&" .. httpServer:GetParamStrEncode(extParam)
  ns_http.func.rpc_string_raw(reqAddPath, function(...)
    self:OnGetReportInfo(...)
  end)
end

function server:OnGetReportInfo()
  self:ReqConfig()
end

_G.multiGameFeatureServer = server.new()
