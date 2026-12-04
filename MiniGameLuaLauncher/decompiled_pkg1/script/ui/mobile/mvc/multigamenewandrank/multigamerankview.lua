local MultiGameRankView = ClassList.multiGameView

function MultiGameRankView:RenderMapItem_Rank(item, idx, roomDesc)
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  local data = roomDesc[idx]
  local palyerAndRoomInfo = MultiGameNewAndRankServer:GetMapPlayerAndRoomInfo(data.owid)
  local playerRoomInfoNew = MultiGameNewAndRankServer:GetNewPlayerAndRoomInfo(data.owid)
  local mapSettingDef
  if not palyerAndRoomInfo then
    return
  end
  if palyerAndRoomInfo.csvIndex then
    mapSettingDef = multiGameCtrl.model:GetMapSettingData()[palyerAndRoomInfo.csvIndex]
  end
  local mapNameTxt = item:getChild("mapNameTxt")
  local mapImg = item:getChild("mapImg")
  local joinBtn = item:getChild("joinBtn")
  local mapTypeTxt = item:getChild("mapTypeTxt")
  local mapTypeImg = item:getChild("mapTypeImg")
  local _roomInfoController = item:getController("roomInfo")
  local mapBtn = item:getChild("mapBtn")
  _roomInfoController:setSelectedIndex(1)
  local gameLabel = data.gamelabel or data.label
  GetMapTypeRoomsReport():ResetTick()
  GetMapTypeRoomsReport():Mark(idx, true)
  self:SetMapItemShield(item, data.owid)
  if mapSettingDef and mapSettingDef.mapname and mapSettingDef.mapname ~= "" then
    mapNameTxt:setText(mapSettingDef.mapname)
  else
    local filteredRoomName = DefMgr:filterString(data.name)
    mapNameTxt:setText(filteredRoomName)
  end
  mapImg:setURL(mapservice.thumbnailDefaultTexture)
  if mapSettingDef and mapSettingDef.mapcover and mapSettingDef.mapcover ~= "" then
    self:DownLoadMapByUrl(mapImg, mapSettingDef.mapcover)
  else
    self:DownLoadMapImg(mapImg, data)
  end
  palyerAndRoomInfo = palyerAndRoomInfo or {}
  local info = {}
  info.cid = data.owid
  info.totalPlayerCnt = palyerAndRoomInfo.player_count or 0
  info.totalRoomCnt = palyerAndRoomInfo.room_count or 0
  if playerRoomInfoNew then
    info.totalPlayerCnt = playerRoomInfoNew.player_count or 0
    info.totalRoomCnt = playerRoomInfoNew.room_count or 0
  end
  self:UpdateCellDisplay(item, CellDisplayType, {
    totalPlayer = info.totalPlayerCnt,
    totalRoom = info.totalRoomCnt
  })
  GetInst("MapKindMgr"):ShowKind(gameLabel, 1, 1, data.worldtype, mapTypeTxt, mapTypeImg, nil)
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
