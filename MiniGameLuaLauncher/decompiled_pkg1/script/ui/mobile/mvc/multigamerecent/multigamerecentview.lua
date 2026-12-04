local view = ClassList.multiGameView

function view:RenderFavMapItem(item, idx, roomDesc)
  local mapNameTxt = item:getChild("mapNameTxt")
  local mapImg = item:getChild("mapImg")
  local joinBtn = item:getChild("joinBtn")
  local mapTypeTxt = item:getChild("mapTypeTxt")
  local mapTypeImg = item:getChild("mapTypeImg")
  local _roomInfoController = item:getController("roomInfo")
  local mapBtn = item:getChild("mapBtn")
  _roomInfoController:setSelectedIndex(1)
  local data = roomDesc[idx]
  print("render map data is", data)
  local gameLabel = data.gamelabel or data.label
  local filteredRoomName = DefMgr:filterString(data.map_name)
  GetMapTypeRoomsReport():ResetTick()
  GetMapTypeRoomsReport():Mark(idx, true)
  self:SetMapItemShield(item, data)
  mapNameTxt:setText(filteredRoomName)
  mapImg:setURL(mapservice.thumbnailDefaultTexture)
  LoadSetMapThumbnail(data.map_info, mapImg)
  local info = GetRoomFrameCurMapExtraInfoWithId(tostring(data.map_type))
  if not info then
    info = {}
    info.cid = data.map_type
    info.totalPlayerCnt = data.player_count
    info.totalRoomCnt = data.room_count
  end
  self:UpdateCellDisplay(item, CellDisplayType, {
    totalPlayer = info.totalPlayerCnt,
    totalRoom = info.totalRoomCnt
  })
  GetInst("MapKindMgr"):ShowKind(gameLabel, 1, 1, data.gametype, mapTypeTxt, mapTypeImg, nil)
  local report_room_page_load_success = GetReportRoomPageLoadSuccess()
  report_room_page_load_success()
  local createdRoomCount_r = GetCreatedRoomCount_r()
  SetCreatedRoomCount_r(createdRoomCount_r + 1)
  createdRoomCount_r = GetCreatedRoomCount_r()
  local roomCount = #roomDesc
  local isRecord = false
  local msg
  if 8 <= roomCount then
    if createdRoomCount_r == 8 then
      isRecord = true
    end
  elseif roomCount == 0 then
    isRecord = true
    msg = {
      detail = "list is empty"
    }
  elseif createdRoomCount_r == roomCount then
    isRecord = true
  end
  if isRecord then
    local request_id = AllRoomManager:GetMapTypeRoomCache(GetRootName()).requestid
    TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_MapList_Display, ETechRecordCode.OK, msg, nil, {request_id = request_id})
    local request_id_2 = GetMultiLobbyDisplayRequestId()
    if request_id_2 and is_room_onshow then
      TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_Display, ETechRecordCode.OK, msg, nil, {request_id = request_id_2})
      SetMultiLobbyDisplayRequestId(nil)
    end
    local reportRoomCache = AllRoomManager:GetMapTypeRoomCache(GetRootName()):GetReportRoomCache(request_id)
    if reportRoomCache then
      reportRoomCache.display = true
      AllRoomManager:GetMapTypeRoomCache(GetRootName()):TryReportRecommandMapInfo(request_id)
    end
  end
  if roomCount == 0 or createdRoomCount_r >= roomCount then
    local report_room_load_success = GetReportRoomLoadSuccess()
    report_room_load_success()
  end
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  
  local function joinClickFunc()
    multiGameCtrl:OnClickJoin(joinBtn)
  end
  
  self:addBtnEvent(joinBtn, joinClickFunc, idx)
  
  local function mapBtnClickFunc()
    multiGameCtrl:MapItemClick(mapBtn)
  end
  
  self:addBtnEvent(mapBtn, mapBtnClickFunc, idx)
  self:SetMapRankInfo(item, idx)
end

function view:RenderRecentMapItem(item, idx, roomDesc)
  local mapNameTxt = item:getChild("mapNameTxt")
  local mapImg = item:getChild("mapImg")
  local joinBtn = item:getChild("joinBtn")
  local mapTypeTxt = item:getChild("mapTypeTxt")
  local mapTypeImg = item:getChild("mapTypeImg")
  local _roomInfoController = item:getController("roomInfo")
  _roomInfoController:setSelectedIndex(1)
  local mapBtn = item:getChild("mapBtn")
  local data = roomDesc[idx]
  local gameLabel = data.gamelabel or data.label
  local filteredRoomName = DefMgr:filterString(data.map_name)
  GetMapTypeRoomsReport():ResetTick()
  GetMapTypeRoomsReport():Mark(idx, true)
  self:SetMapItemShield(item, data)
  mapNameTxt:setText(filteredRoomName)
  mapImg:setURL(mapservice.thumbnailDefaultTexture)
  LoadSetMapThumbnail(data.map_info, mapImg)
  print("LoadSetMapThumbnail")
  local info = GetRoomFrameCurMapExtraInfoWithId(tostring(data.map_type))
  MiniLog("recent map mapId is", data.map_type)
  if not info then
    info = {}
    info.cid = data.map_type
    info.totalPlayerCnt = data.player_count
    info.totalRoomCnt = data.room_count
  end
  self:UpdateCellDisplay(item, CellDisplayType, {
    totalPlayer = info.totalPlayerCnt,
    totalRoom = info.totalRoomCnt
  })
  GetInst("MapKindMgr"):ShowKind(gameLabel, 1, 1, data.gametype, mapTypeTxt, mapTypeImg, nil)
  local report_room_page_load_success = GetReportRoomPageLoadSuccess()
  report_room_page_load_success()
  local createdRoomCount_r = GetCreatedRoomCount_r()
  SetCreatedRoomCount_r(createdRoomCount_r + 1)
  createdRoomCount_r = GetCreatedRoomCount_r()
  local roomCount = #roomDesc
  local isRecord = false
  local msg
  if 8 <= roomCount then
    if createdRoomCount_r == 8 then
      isRecord = true
    end
  elseif roomCount == 0 then
    isRecord = true
    msg = {
      detail = "list is empty"
    }
  elseif createdRoomCount_r == roomCount then
    isRecord = true
  end
  if isRecord then
    local request_id = AllRoomManager:GetMapTypeRoomCache(GetRootName()).requestid
    TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_MapList_Display, ETechRecordCode.OK, msg, nil, {request_id = request_id})
    local request_id_2 = GetMultiLobbyDisplayRequestId()
    if request_id_2 and is_room_onshow then
      TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_Display, ETechRecordCode.OK, msg, nil, {request_id = request_id_2})
      SetMultiLobbyDisplayRequestId(nil)
    end
    local reportRoomCache = AllRoomManager:GetMapTypeRoomCache(GetRootName()):GetReportRoomCache(request_id)
    if reportRoomCache then
      reportRoomCache.display = true
      AllRoomManager:GetMapTypeRoomCache(GetRootName()):TryReportRecommandMapInfo(request_id)
    end
  end
  if roomCount == 0 or createdRoomCount_r >= roomCount then
    local report_room_load_success = GetReportRoomLoadSuccess()
    report_room_load_success()
  end
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  
  local function joinClickFunc()
    multiGameCtrl:OnClickJoin(joinBtn)
  end
  
  self:addBtnEvent(joinBtn, joinClickFunc, idx)
  
  local function mapBtnClickFunc()
    multiGameCtrl:MapItemClick(mapBtn)
  end
  
  self:addBtnEvent(mapBtn, mapBtnClickFunc, idx)
  self:SetMapRankInfo(item, idx)
end
