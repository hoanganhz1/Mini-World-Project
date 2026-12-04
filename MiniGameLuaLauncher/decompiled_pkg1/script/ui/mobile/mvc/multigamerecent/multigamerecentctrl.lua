local multiGameCtrl = ClassList.multiGameCtrl

function multiGameCtrl:RefreshRecentInfo()
  if self.model.define.currentSelectIndex == 1 then
    self:RecentSmallMapCardStandbyRequest("request")
    threadpool:work(function()
      threadpool:wait(0.01)
      RoomRecentBox_Refresh()
    end)
  end
  if self.model.define.currentSelectIndex == 2 then
    self:RecentSmallRoomCardStandbyRequest("request")
    UpdateMapOrRoomPage()
  end
  if self.model.define.currentSelectIndex == 3 then
    GetInst("lobbyService"):ReqMyFavoritesMapLists({
      callback = function()
        self:OnGetMyFavoritesMapList()
      end
    })
  end
end

function multiGameCtrl:OnGetMyFavoritesMapList()
  local collectMapData = GetInst("lobbyService"):GetMyFavoritesMapLists()
  if self:IsShowingFavorites() and collectMapData then
    CommonFunction_GetBaseMapInfo(collectMapData, function(ret)
      self:OnGetFavoritesMapAllInfo(ret)
    end)
    CommonFunction_GetMapInfoByMapId(collectMapData, function(ret)
      self:OnGetFavoritesMapAllInfo(ret)
    end)
  end
end

function multiGameCtrl:IsShowingFavorites()
  local viwIsShowing = self.view.root and not tolua.isnull(self.view.root)
  local index = self.model:GetIncomingParam().openIndex
  local isSelectRecent = index == self.define.recentIndex
  local isSelectFavorites = self.model.define.currentSelectIndex == 3
  return viwIsShowing and isSelectRecent and isSelectFavorites
end

function multiGameCtrl:OnGetFavoritesMapAllInfo(data)
  if not data then
    self:setNoRoomShow(true, true)
    return
  end
  self.FavoritesMapData = data
  self:RecentPageListRender()
end

function multiGameCtrl:RecentPageListRender()
  if not self.view.root or tolua.isnull(self.view.root) then
    return
  end
  self.view.widgets.roomTable:removeChildrenToPool()
  if self.define.currentSelectIndex == 1 then
    local roomDesc = GetRoomMapRecentData()
    self:RecentStandMapCardView(roomDesc)
    self:RenderMapItem(roomDesc, cc.handler(self.view, self.view.RenderRecentMapItem))
  end
  if self.define.currentSelectIndex == 2 then
    multiGameManager:SaveCurrentRoom()
    local roomDesc = multiGameManager:GetCurrentPlayRoom()
    self:RenderRoomItem(roomDesc)
  end
  if self.define.currentSelectIndex == 3 then
    if not self.FavoritesMapData then
      self:setNoRoomShow(true, true)
      return
    end
    local roomDesc = self.FavoritesMapData
    self:RecentStandMapCardView(roomDesc)
    self:RenderMapItem(roomDesc, cc.handler(self.view, self.view.RenderFavMapItem))
  end
end

function multiGameCtrl:RecentMapItemClick(mapBtn)
  local idx = mapBtn:getCustomData()
  if idx == nil then
    return
  end
  if self.define.currentSelectIndex == 1 then
    local roomDesc = GetRoomMapRecentData()
    local data = roomDesc[idx]
    if not data then
      return
    end
    local mapwid = data.map_info.owid
    if mapwid and mapwid ~= "" then
      ShowMapRoomByMapID(mapwid)
    end
    self:RecentSmallMapCardStandbyRequest("click", mapwid)
    getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3000)
    getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(3010)
  end
  if self.define.currentSelectIndex == 3 then
    local roomDesc = self.FavoritesMapData
    local data = roomDesc[idx]
    local mapwid = data.map_info.owid
    if mapwid and mapwid ~= "" then
      ShowMapRoomByMapID(mapwid)
    end
  end
end

function multiGameCtrl:RecentQuickJoinBtnClick(btn)
  if self.define.currentSelectIndex == 2 then
    local idx = btn:getCustomData()
    local roomDesc
    local roomCache = AllRoomManager.RoomsCache[idx]
    local isNormalRoom = true
    if roomCache and next(roomCache) ~= nil then
      if roomCache.type == AllRoomManager.RoomType.Normal then
        isNormalRoom = true
        roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
      elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
        isNormalRoom = false
        roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
      end
    end
    self:RecentStandRoomJoinClick(roomDesc, not isNormalRoom)
    self:QuickJoinByRoom(idx)
  end
  if self.define.currentSelectIndex == 1 then
    local idx = btn:getCustomData()
    local roomDesc = GetRoomMapRecentData()
    local data = roomDesc[idx]
    self:RecentStandMapJoinClick(data)
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    local mapCollect = getglobal("MultiplayerMapCollectList")
    if mapCollect and mapCollect:IsShown() then
      RoomFrameCollectEnter_OnClick()
      return
    end
    SetEnterMainMenuBy("multiplayer")
    self:SetRecentMapActiveInfo()
    if not isFastEnter then
      local cid = "0"
      cid = data.map_info.owid
      self:StandRecentMapQuickJoin(data, "request")
      local result = NewFastEnterFunc(cid)
      if result then
        self:StandRecentMapQuickJoin(data, "success")
        return
      end
    end
    
    local function invokeEnter(mapInfo, ...)
      if not mapInfo or #mapInfo < 0 then
        ShowGameTips(GetS(37))
        self:StandRecentMapQuickJoin(data, "failed")
        return
      end
      EnterMap(mapInfo, ...)
      self:StandRecentMapQuickJoin(data, "success")
    end
    
    SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
    ReqMapInfo({
      data.map_info.owid
    }, invokeEnter)
  end
  if self.define.currentSelectIndex == 3 then
    local idx = btn:getCustomData()
    local roomDesc = self.FavoritesMapData
    local data = roomDesc[idx]
    self:RecentStandMapJoinClick(data)
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    local mapCollect = getglobal("MultiplayerMapCollectList")
    if mapCollect and mapCollect:IsShown() then
      RoomFrameCollectEnter_OnClick()
      return
    end
    SetEnterMainMenuBy("multiplayer")
    self:SetRecentMapActiveInfo()
    if not isFastEnter then
      local cid = "0"
      cid = data.map_info.owid
      self:StandRecentMapQuickJoin(data, "request")
      local result = NewFastEnterFunc(cid)
      if result then
        self:StandRecentMapQuickJoin(data, "success")
        return
      end
    end
    
    local function invokeEnter(mapInfo, ...)
      if not mapInfo or #mapInfo < 0 then
        ShowGameTips(GetS(37))
        self:StandRecentMapQuickJoin(data, "failed")
        return
      end
      EnterMap(mapInfo, ...)
      self:StandRecentMapQuickJoin(data, "success")
    end
    
    SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
    ReqMapInfo({
      data.map_info.owid
    }, invokeEnter)
  end
end

function multiGameCtrl:RecentSmallMapCardStandbyRequest(action, mapIdTable)
  local standbyData = {}
  local index = self.model:GetIncomingParam().openIndex
  local idx = self.define.currentSelectIndex
  local standByName = self.define.topNameInfo[index][idx].standbyName
  standbyData.standby3 = standByName
  if mapIdTable and type(mapIdTable) == "table" then
    standbyData.cid = table.concat(mapIdTable, ",")
  else
    standbyData.cid = mapIdTable
  end
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "SmallMapCard", action, standbyData)
end

function multiGameCtrl:RecentSmallRoomCardStandbyRequest(action, mapIdTable, roomIdTable)
  local standbyData = {}
  if mapIdTable and type(mapIdTable) == "table" then
    standbyData.cid = table.concat(mapIdTable, ",")
  else
    standbyData.cid = mapIdTable
  end
  if roomIdTable and type(roomIdTable) == "table" then
    standbyData.extra_id = table.concat(roomIdTable, ",")
  else
    standbyData.extra_id = roomIdTable
  end
  standbyData.extra_id_type = "Rooms"
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "SmallRoomCard", action, standbyData)
end

function multiGameCtrl:StandRecentRoomReqSuccess()
  local roomIdTable = {}
  local mapIdTable = {}
  local normalRoomId = {}
  local cloudRoomId = {}
  local standbyData = {}
  mapIdTable, roomIdTable, normalRoomId, cloudRoomId = self:RecentCtrlGetRoomListInfo()
  if mapIdTable then
    standbyData.cid = table.concat(mapIdTable, ",")
  end
  if roomIdTable then
    standbyData.extra_id = table.concat(roomIdTable, ",")
  end
  if cloudRoomId then
    standbyData.standby1 = table.concat(cloudRoomId, ",")
  end
  if normalRoomId then
    standbyData.standby2 = table.concat(normalRoomId, ",")
  end
  standbyData.extra_id_type = "rooms"
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby4 = GetCloudServerZone()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "SmallRoomCard", "success", standbyData)
end

function multiGameCtrl:RecentStandRoomCardView()
  local roomIdTable = {}
  local mapIdTable = {}
  local normalRoomId = {}
  local cloudRoomId = {}
  local maxPlayerTable = {}
  local currentPlayerTable = {}
  local netTable = {}
  local standbyData = {}
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby4 = GetCloudServerZone()
  standbyData.extra_id_type = "rooms"
  local roomDesc = multiGameManager:GetCurrentPlayRoom()
  for i, idx in ipairs(roomDesc) do
    local roomInfo = AllRoomManager.RoomsCache[idx]
    local roomDesc
    local isNormalRoom = true
    if roomInfo.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomInfo.roomid - 1)
      isNormalRoom = true
    elseif roomInfo.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomInfo.roomid]
      isNormalRoom = false
    end
    local maxPlayers = 0
    local currentPlayers = 0
    if roomDesc.nplayers and roomDesc.maxplayers then
      maxPlayers = roomDesc.maxplayers
      currentPlayers = roomDesc.nplayers
    elseif roomDesc.player_max then
      maxPlayers = roomDesc.player_max
      currentPlayers = roomDesc.player_count
    end
    table.insert(maxPlayerTable, maxPlayers)
    table.insert(currentPlayerTable, currentPlayers)
    table.insert(netTable, roomDesc.lastPing)
  end
  mapIdTable, roomIdTable, normalRoomId, cloudRoomId = self:RecentCtrlGetRoomListInfo()
  standbyData.extra_id = table.concat(roomIdTable, ",")
  standbyData.cid = table.concat(mapIdTable, ",")
  standbyData.standby7 = table.concat(currentPlayerTable, ",")
  standbyData.standby8 = table.concat(maxPlayerTable, ",")
  standbyData.standby1 = table.concat(cloudRoomId, ",")
  standbyData.standby2 = table.concat(normalRoomId, ",")
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "SmallRoomCard", "view", standbyData)
end

function multiGameCtrl:RecentStandMapCardView(roomDesc)
  local mapIdTable = {}
  local currentRoomNumTable = {}
  local currentPlayerTable = {}
  local standbyData = {}
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  for i, data in ipairs(roomDesc) do
    table.insert(mapIdTable, data.map_type)
    table.insert(currentRoomNumTable, data.room_count)
    table.insert(currentPlayerTable, data.player_count)
  end
  standbyData.cid = table.concat(mapIdTable, ",")
  standbyData.standby6 = table.concat(currentRoomNumTable, ",")
  standbyData.standby7 = table.concat(currentPlayerTable, ",")
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "SmallMapCard", "view", standbyData)
end

function multiGameCtrl:RecentCtrlGetRoomListInfo()
  local roomDesc = multiGameManager:GetCurrentPlayRoom()
  if not (AllRoomManager and AllRoomManager.RoomsCache) or not roomDesc then
    return
  end
  local roomIdTable = {}
  local mapIdTable = {}
  local normalRoomId = {}
  local cloudRoomId = {}
  for i, idx in ipairs(roomDesc) do
    local roomInfo = AllRoomManager.RoomsCache[idx]
    local roomDesc
    local isNormalRoom = true
    if roomInfo.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomInfo.roomid - 1)
      isNormalRoom = true
    elseif roomInfo.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomInfo.roomid]
      isNormalRoom = false
    end
    local roomid = roomDesc.owneruin
    table.insert(roomIdTable, roomid or -1)
    if isNormalRoom then
      table.insert(normalRoomId, roomid or -1)
    else
      table.insert(cloudRoomId, roomid or -1)
    end
    table.insert(mapIdTable, roomDesc.map_type)
  end
  return mapIdTable, roomIdTable, normalRoomId, cloudRoomId
end

function multiGameCtrl:RecentStandRoomCardClick(roomDesc)
  local standbyData = {}
  standbyData.cid = roomDesc.map_type
  local roomid = roomDesc.owneruin
  standbyData.extra_id = roomid
  standbyData.extra_id_type = "rooms"
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby4 = GetCloudServerZone()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "SmallRoomCard", "click", standbyData)
end

function multiGameCtrl:RecentStandRoomJoinClick(roomDesc, isCloudRoom)
  local standbyData = {}
  standbyData.cid = roomDesc.map_type
  local roomid = roomDesc.owneruin
  standbyData.extra_id = roomid
  standbyData.extra_id_type = "rooms"
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby4 = GetCloudServerZone()
  standbyData.standby5 = isCloudRoom and 1 or 2
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "JoinButton", "click", standbyData)
end

function multiGameCtrl:RecentStandMapJoinClick(roomDesc)
  local standbyData = {}
  standbyData.cid = roomDesc.map_info.owid
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby4 = GetCloudServerZone()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "JoinButton", "click", standbyData)
end

function multiGameCtrl:StandRecentMapQuickJoin(roomDesc, action)
  local standbyData = {}
  standbyData.cid = roomDesc.map_info.owid
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby5 = 1
  local cloudServerZone = GetCloudServerZone()
  standbyData.standby4 = cloudServerZone
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "JoinButton", action, standbyData)
end

function multiGameCtrl:SetRecentMapActiveInfo()
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  setReportParamsCache(10, "MINI_MUTIPLAYERLOBBY_RECECON_1", "JoinButton", "", {standby3 = standByName})
end
