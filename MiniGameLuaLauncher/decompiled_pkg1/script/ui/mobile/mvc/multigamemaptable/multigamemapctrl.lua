local ctrl = ClassList.multiGameCtrl

function ctrl:QuickJoinByMap(idx)
  local roomDesc = AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache
  local data = roomDesc[idx]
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
  self:StandMapQuickJoin(data, "click")
  SetEnterMainMenuBy("multiplayer")
  self:SetMapActiveInfo()
  if not isFastEnter then
    local cid = "0"
    cid = data.map_type
    self:StandMapQuickJoin(data, "request")
    local result = NewFastEnterFunc(cid)
    if result then
      self:StandMapQuickJoin(data, "success")
      return
    end
  end
  
  local function invokeEnter(mapInfo, ...)
    if not mapInfo or #mapInfo < 0 then
      ShowGameTips(GetS(37))
      self:StandMapQuickJoin(data, "failed")
      return
    end
    EnterMap(mapInfo, ...)
    self:StandMapQuickJoin(data, "success")
  end
  
  SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
  ReqMapInfo({
    data.map_type
  }, invokeEnter)
end

function ctrl:MapShieldBtnClickByMap(index)
  local roomDesc = AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache
  local data = roomDesc[index]
  if not data then
    return
  end
  local mapID = data.map_type
  if mapID then
    ReqMapInfo({mapID}, function(maps)
      if maps and 0 < #maps then
        local map = maps[1]
        local param = {}
        param.label = map.label
        param.mapID = mapID
        param.author = map.author_name
        MiniLog("shield map info is", table2json(param))
        GetInst("MiniUIManager"):OpenUI("shieldFrame", "miniui/miniworld/mapShield", "MapShieldAutoGen", param)
      end
    end)
  else
    print("mapID is nil")
  end
end

function ctrl:MapCancelShieldBtnClickByMap(index)
  local roomDesc = AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache
  local data = roomDesc[index]
  if not data then
    return
  end
  local mapID = data.map_type
  RemoveShieldMap(mapID)
  local cellItem = self.view.widgets.roomTable:getChildAt(index - 1)
  self.view:SetMapItemShield(cellItem, mapID)
end

function ctrl:MapTableMapOnClick(mapBtn)
  local idx = mapBtn:getCustomData()
  local roomDesc = AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache
  local data = roomDesc[idx]
  if not data then
    return
  end
  self:StandByClickMapCard(roomDesc)
  local mapwid = data.map_type
  if mapwid and mapwid ~= "" then
    ShowMapRoomByMapID(mapwid)
  end
  getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3000)
  getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(3010)
end

function ctrl:StandByClickMapCard(roomDesc)
  local standbyData = {}
  standbyData.cid = roomDesc.map_type
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MAPCON_1", "SmallMapCard", "click", standbyData)
end

function ctrl:StandMapReqInfo(action, mapId)
  local standbyData = {}
  if mapId then
    standbyData.cid = table.concat(mapId, ",")
  end
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MAPCON_1", "SmallMapCard", action, standbyData)
end

function ctrl:StandRenderMap(roomDesc)
  local standbyData = {}
  local cidTable = {}
  local roomNumTable = {}
  local playerNumTable = {}
  for i, v in ipairs(roomDesc) do
    table.insert(cidTable, v.map_type)
    local info = GetRoomFrameCurMapExtraInfoWithId(tostring(v.map_type))
    if not info then
      info = {}
      info.cid = v.map_type
      info.totalPlayerCnt = v.player_count
      info.totalRoomCnt = v.room_count
    end
    table.insert(roomNumTable, info.totalRoomCnt)
    table.insert(playerNumTable, info.totalPlayerCnt)
  end
  standbyData.cid = table.concat(cidTable, ",")
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby6 = table.concat(roomNumTable, ",")
  standbyData.standby7 = table.concat(playerNumTable, ",")
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MAPCON_1", "SmallMapCard", "view", standbyData)
end

function ctrl:StandMapQuickJoin(roomDesc, action)
  local standbyData = {}
  standbyData.cid = roomDesc.map_type
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby5 = 1
  local cloudServerZone = GetCloudServerZone()
  standbyData.standby4 = cloudServerZone
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MAPCON_1", "JoinButton", action, standbyData)
end

function ctrl:SetMapActiveInfo()
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  setReportParamsCache(10, "MINI_MUTIPLAYERLOBBY_MAPCON_1", "JoinButton", "", {standby3 = standByName})
end
