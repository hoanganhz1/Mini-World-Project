local server = Class("MultiGameNewAndRankServer")
local maxReqMapNum = 50
local maxShowMapNum = 30

function server:ReqNewInfo(map_class)
  local reqParam = self:GetReqParam()
  reqParam.algo_model = "newest"
  reqParam.map_class = map_class
  reqParam.sort_algo = "random"
  self:PullMsg(reqParam)
end

function server:ReqRankInfo(map_class)
  local reqParam = self:GetReqParam()
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if not multiGameCtrl then
    return
  end
  if multiGameCtrl.model.RankTopNameInfo and multiGameCtrl.model.RankTopNameInfo[map_class] then
    local topNameInfo = multiGameCtrl.model.RankTopNameInfo[map_class]
    if topNameInfo.ai_mappool == 1 then
      reqParam.algo_model = "7day_games"
    elseif topNameInfo.ai_mappool == 2 then
      reqParam.algo_model = "7day_gamedur"
    else
      self:OnGetMapID(table2json({
        data = {},
        code = 0
      }))
      return
    end
    if topNameInfo.mapnum then
      reqParam.topn = topNameInfo.mapnum
    end
    if reqParam.topn == 0 then
      self:OnGetMapID(table2json({
        data = {},
        code = 0
      }))
      return
    end
  else
    if map_class == 1 then
      reqParam.algo_model = "7day_games"
    end
    if map_class == 2 then
      reqParam.algo_model = "7day_gamedur"
    end
  end
  self:PullMsg(reqParam)
end

function server:PullMsg(reqParam)
  local reqUrl = UrlPath:GetAddress(UrlPathConf.MultiGameNewAndRank)
  local key = IModuleConf:getString("", "MultiGameNewAndRank.ConvertKey")
  httpServer:setSendUrl(reqUrl)
  httpServer:setAddParam(false, false)
  httpServer:setReqKey(key)
  httpServer:SetSendInfoParam(reqParam)
  local reqParam = deep_copy_table(reqParam)
  httpServer:ReqSortMd5Msg(function(ret)
    self:OnGetMapID(ret, reqParam)
  end)
end

function server:GetReqParam()
  local paramTable = {}
  paramTable.sign_ver = 1
  paramTable.sign_type = "MD5"
  paramTable.uin = AccountManager:getUin()
  paramTable.country = get_game_country()
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  paramTable.zone = zoneInfo and zoneInfo.Zone or ""
  if paramTable.topn == nil then
    paramTable.topn = maxReqMapNum
  end
  paramTable.sort_algo = nil
  paramTable.map_type = nil
  paramTable.request_id = nil
  return paramTable
end

function server:OnGetMapID(ret, reqParam)
  if self.pullingDataFlag then
    return
  end
  ret = json2table(ret)
  self.data = {}
  self.mapInfo = {}
  if ret.code == 0 then
    self:MergeRespAndMapSetting(ret)
    self:RemoveSameMapId(ret)
    self:FilterMap(ret)
    self:ResetRank(ret)
    self.data = ret.data
    self:reqMapInfo(reqParam)
  end
  if not self.data or #self.data == 0 then
    local miniUIManager = GetInst("MiniUIManager")
    local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
    if multiGameCtrl then
      multiGameCtrl:setNoRoomShow(true, true)
    end
  end
end

function server:RemoveMap()
  for i = maxShowMapNum + 1, #self.mapInfo do
    self.mapInfo[i] = nil
  end
end

function server:MergeRespAndMapSetting(resp)
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if not multiGameCtrl then
    return
  end
  local openInddex = multiGameCtrl.model:GetIncomingParam().openIndex
  if openInddex ~= multiGameCtrl.define.rankIndex then
    return
  end
  local mapDataTable = resp.data
  local mapSettingDef = multiGameCtrl.model:GetMapSettingData()
  for i, v in ipairs(mapSettingDef) do
    local addMapInfo = {}
    addMapInfo.map_id = v.mapid
    addMapInfo.csvIndex = i
    if mapDataTable[v.position] then
      table.insert(mapDataTable, v.position, addMapInfo)
    else
      table.insert(mapDataTable, addMapInfo)
    end
  end
end

function server:RemoveSameMapId(resp)
  local mapIdTable = {}
  local retTable = {}
  local removeIndex = {}
  local mapDataTable = resp.data
  for i, v in ipairs(mapDataTable) do
    if not mapIdTable[v.map_id] then
      table.insert(retTable, v)
      mapIdTable[v.map_id] = #retTable
    elseif v.csvIndex ~= nil then
      table.insert(removeIndex, mapIdTable[v.map_id])
      table.insert(retTable, v)
    end
  end
  for i = #removeIndex, 1, -1 do
    table.remove(retTable, removeIndex[i])
  end
  resp.data = retTable
end

function server:FilterMap(resp)
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if not multiGameCtrl then
    return
  end
  local openInddex = multiGameCtrl.model:GetIncomingParam().openIndex
  if openInddex ~= multiGameCtrl.define.rankIndex then
    return
  end
  local mapDataTable = resp.data
  local configTable = {}
  local normalTable = {}
  for i, v in ipairs(mapDataTable) do
    if v.csvIndex ~= nil then
      table.insert(configTable, {data = v, index = i})
    else
      table.insert(normalTable, v)
    end
  end
  for i = #normalTable, 1, -1 do
    local v = normalTable[i]
    local filterTable = multiGameCtrl.model:GetMapFilterData()
    for _, filterData in ipairs(filterTable) do
      if tonumber(filterData.mapid) == tonumber(v.map_id) then
        table.remove(normalTable, i)
        break
      end
    end
  end
  for i = #configTable, 1, -1 do
    local v = configTable[i].data
    local filterTable = multiGameCtrl.model:GetMapFilterData()
    for _, filterData in ipairs(filterTable) do
      if tonumber(filterData.mapid) == tonumber(v.map_id) then
        table.remove(configTable, i)
        break
      end
    end
  end
  for i, v in ipairs(configTable) do
    local config = v.data
    local index = v.index
    if index <= #normalTable then
      table.insert(normalTable, index, config)
    else
      table.insert(normalTable, config)
    end
  end
  resp.data = normalTable
end

function server:ResetRank(resp)
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if not multiGameCtrl then
    return
  end
  local openInddex = multiGameCtrl.model:GetIncomingParam().openIndex
  if openInddex ~= multiGameCtrl.define.rankIndex then
    return
  end
  local mapDataTable = resp.data
  for i, v in ipairs(mapDataTable) do
    v.rank = i
  end
end

function server:reqMapInfo(reqParam)
  if self.pullingDataFlag then
    return
  end
  self.pullingDataFlag = true
  local reqMapTable = {}
  local mapIdTable = {}
  for i, v in ipairs(self.data) do
    table.insert(reqMapTable, v.map_id)
  end
  self:StandReqInfo("request", reqParam, reqMapTable)
  local _reqParam = deep_copy_table(reqParam)
  ReqMapInfo(reqMapTable, function(ret)
    self:OnGetMapInfo(ret, _reqParam, reqMapTable)
  end)
end

function server:OnGetMapInfo(ret, reqParam, reqMapTable)
  self:StandReqInfo("success", reqParam, reqMapTable)
  self:getRoomInfoByMapIds(reqMapTable)
  self.mapInfo = ret
  self:RemoveMap()
  self:SortMapInfo(reqMapTable)
  self.pullingDataFlag = nil
end

function server:getRoomInfoByMapIds(reqMapTable)
  local hasGetNormalRoom = false
  local normalRoomInfo = {}
  local cloudRoomInfo = {}
  
  local function onGetMsg(_mapIds)
    if hasGetNormalRoom then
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
        retTable[tostring(mapId)] = {room_count = room_count, player_count = player_count}
      end
      self.roomInfoTable = retTable
      self:OnMsgComplete()
    end
  end
  
  local function onGetNormalRoom(tb)
    hasGetNormalRoom = true
    normalRoomInfo = tb
    onGetMsg(reqMapTable)
  end
  
  threadpool:work(function()
    GetInst("RoomService"):ReqMapNormalRoomInfo(reqMapTable, onGetNormalRoom)
  end)
end

function server:SortMapInfo(reqMapTable)
  local retTable = {}
  for _, reqMapId in ipairs(reqMapTable) do
    for _, respMapInfo in ipairs(self.mapInfo) do
      if tonumber(reqMapId) == tonumber(respMapInfo.owid) then
        table.insert(retTable, respMapInfo)
        break
      end
    end
  end
  self.mapInfo = retTable
end

function server:OnMsgComplete()
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if multiGameCtrl then
    multiGameCtrl:pageListRender()
  end
end

function server:StandReqInfo(action, reqParam, mapId)
  if not reqParam then
    return
  end
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if not multiGameCtrl then
    return
  end
  local standbyData = {}
  local standbyTableInfo = "MINI_MUTIPLAYERLOBBY_CONTAINER"
  standbyData.cid = table.concat(mapId, ",")
  if reqParam.algo_model == "newest" then
    standbyData.standby3 = self:ChangeMapClassToStandbyName(reqParam.map_class)
    standbyTableInfo = "MINI_MUTIPLAYERLOBBY_NEWMAP_1"
  end
  if reqParam.algo_model == "7day_games" or reqParam.algo_model == "7day_gamedur" then
    local standByName = multiGameCtrl.define.topNameInfo[multiGameCtrl.define.rankIndex][multiGameCtrl.define.currentSelectIndex].standbyName
    standbyData.standby3 = standByName
    standbyTableInfo = "MINI_MUTIPLAYERLOBBY_LEADERBOARD_1"
  end
  standReportEvent("10", standbyTableInfo, "SmallMapCard", action, standbyData)
end

function server:ChangeMapClassToStandbyName(map_class)
  local changeTable = {
    "AllContent",
    "FightContent",
    "ParkourContent",
    "PuzzleContent",
    "CircuitContent"
  }
  return changeTable[map_class]
end

function server:GetMapPlayerAndRoomInfo(mapId)
  MiniLog("GetMapPlayerAndRoomInfo mapId is", mapId)
  for i, v in ipairs(self.data) do
    if tonumber(v.map_id) == tonumber(mapId) then
      return v
    end
  end
end

function server:GetNewPlayerAndRoomInfo(mapId)
  if not self.roomInfoTable then
    return nil
  end
  return self.roomInfoTable[tostring(mapId)]
end

function server:resetPullDataFlag()
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("multiGame") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("multiGame")
    if ctrl and self.pullingDataFlag then
      self.pullingDataFlag = false
    end
  end
end

if not _G.MultiGameNewAndRankServer then
  _G.MultiGameNewAndRankServer = server.new()
end
