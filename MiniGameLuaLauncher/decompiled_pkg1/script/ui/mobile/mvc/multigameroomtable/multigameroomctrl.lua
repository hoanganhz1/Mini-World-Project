local ctrl = ClassList.multiGameCtrl

function ctrl:StandRoomReqInfo(action, mapId, roomId, normalRoomId, cloudRoomId)
  local standbyData = {}
  if mapId then
    standbyData.cid = table.concat(mapId, ",")
  end
  if roomId then
    standbyData.extra_id = table.concat(roomId, ",")
  end
  if cloudRoomId then
    standbyData.standby1 = table.concat(cloudRoomId, ",")
  end
  if normalRoomId then
    standbyData.standby2 = table.concat(normalRoomId, ",")
  end
  if mapId or roomId then
    standbyData.extra_id_type = "rooms"
  end
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby4 = GetCloudServerZone()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_ROOMCON_1", "SmallRoomCard", action, standbyData)
end

function ctrl:StandRoomReqSuccess()
  local roomIdTable = {}
  local mapIdTable = {}
  local normalRoomId = {}
  local cloudRoomId = {}
  local index = self.model:GetIncomingParam().openIndex
  if index == self.define.roomIndex then
    mapIdTable, roomIdTable, normalRoomId, cloudRoomId = self:RoomCtrlGetRoomListInfo()
    self:StandRoomReqInfo("success", mapIdTable, roomIdTable, normalRoomId, cloudRoomId)
  end
end

function ctrl:RoomCtrlGetRoomListInfo()
  if not AllRoomManager or not AllRoomManager.RoomsCache then
    return
  end
  local roomIdTable = {}
  local mapIdTable = {}
  local normalRoomId = {}
  local cloudRoomId = {}
  for i, roomInfo in ipairs(AllRoomManager.RoomsCache) do
    local roomDesc
    local isNormalRoom = true
    if roomInfo.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomInfo.roomid - 1)
      isNormalRoom = true
    elseif roomInfo.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomInfo.roomid]
      isNormalRoom = false
    end
    if roomDesc then
      local roomid = roomDesc.owneruin
      table.insert(roomIdTable, roomid or -1)
      if isNormalRoom then
        table.insert(normalRoomId, roomid or -1)
      else
        table.insert(cloudRoomId, roomid or -1)
      end
      table.insert(mapIdTable, roomDesc.map_type)
    end
  end
  return mapIdTable, roomIdTable, normalRoomId, cloudRoomId
end

function ctrl:StandRoomCardView()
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
  for i, roomInfo in ipairs(AllRoomManager.RoomsCache) do
    local roomDesc
    local isNormalRoom = true
    if roomInfo.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomInfo.roomid - 1)
      isNormalRoom = true
    elseif roomInfo.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomInfo.roomid]
      isNormalRoom = false
    end
    if roomDesc then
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
  end
  mapIdTable, roomIdTable, normalRoomId, cloudRoomId = self:RoomCtrlGetRoomListInfo()
  standbyData.extra_id = table.concat(roomIdTable, ",")
  standbyData.cid = table.concat(mapIdTable, ",")
  standbyData.standby7 = table.concat(currentPlayerTable, ",")
  standbyData.standby8 = table.concat(maxPlayerTable, ",")
  standbyData.standby1 = table.concat(cloudRoomId, ",")
  standbyData.standby2 = table.concat(normalRoomId, ",")
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_ROOMCON_1", "SmallRoomCard", "view", standbyData)
end

function ctrl:StandRoomCardClick(roomDesc)
  local standbyData = {}
  standbyData.cid = roomDesc.map_type
  local roomid = roomDesc.owneruin
  standbyData.extra_id = roomid
  standbyData.extra_id_type = "rooms"
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby4 = GetCloudServerZone()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_ROOMCON_1", "SmallRoomCard", "click", standbyData)
end

function ctrl:StandRoomCardJoinBtnClick(roomDesc, isCloudRoom)
  local index = self.model:GetIncomingParam().openIndex
  if not index == self.define.roomIndex then
    return
  end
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
  if index == self.define.roomIndex then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_ROOMCON_1", "JoinButton", "click", standbyData)
  end
  if index == self.define.recentIndex then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "JoinButton", "click", standbyData)
  end
end

function ctrl:StandRoomCardJoinStep(roomDesc, action)
  local standbyData = {}
  standbyData.cid = roomDesc.map_type
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby4 = GetCloudServerZone()
  if index == self.define.roomIndex then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_ROOMCON_1", "JoinButton", action, standbyData)
  end
  if index == self.define.recentIndex then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_RECECON_1", "JoinButton", action, standbyData)
  end
end

function ctrl:SetRoomEnterRoom_active()
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  if index == self.define.roomIndex then
    setReportParamsCache(10, "MINI_MUTIPLAYERLOBBY_ROOMCON_1", "JoinButton", "", {standby3 = standByName})
  end
  if index == self.define.recentIndex then
    setReportParamsCache(10, "MINI_MUTIPLAYERLOBBY_RECECON_1", "JoinButton", "", {standby3 = standByName})
  end
end
