local MultiGameNewView = ClassList.multiGameView

function MultiGameNewView:RenderMapItem_New(item, idx, roomDesc)
  local mapNameTxt = item:getChild("mapNameTxt")
  local mapImg = item:getChild("mapImg")
  local joinBtn = item:getChild("joinBtn")
  local mapTypeTxt = item:getChild("mapTypeTxt")
  local mapTypeImg = item:getChild("mapTypeImg")
  local _roomInfoController = item:getController("roomInfo")
  local mapBtn = item:getChild("mapBtn")
  _roomInfoController:setSelectedIndex(1)
  local data = roomDesc[idx]
  local gameLabel = data.gamelabel or data.label
  local filteredRoomName = DefMgr:filterString(data.name)
  GetMapTypeRoomsReport():ResetTick()
  GetMapTypeRoomsReport():Mark(idx, true)
  self:SetMapItemShield(item, data)
  mapNameTxt:setText(filteredRoomName)
  mapImg:setURL(mapservice.thumbnailDefaultTexture)
  self:DownLoadMapImg(mapImg, data)
  local palyerAndRoomInfo = MultiGameNewAndRankServer:GetMapPlayerAndRoomInfo(data.owid)
  local playerRoomInfoNew = MultiGameNewAndRankServer:GetNewPlayerAndRoomInfo(data.owid)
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

function MultiGameNewView:DownLoadMapImg(mapImg, mapData)
  local mapInfo = {
    owid = mapData.owid,
    download_thumb_md5 = mapData.download_thumb_md5,
    download_node = mapData.download_node,
    download_dir = mapData.download_dir
  }
  MiniLog("mapInfo is", table2json(mapInfo))
  if mapInfo.download_dir and mapInfo.download_node and mapInfo.download_thumb_md5 then
    local server_url = mapservice.thumbnailServers[1]
    local url = ServerUrlReplaceNode(server_url, mapInfo.download_node) .. tostring(mapInfo.download_node) .. "/" .. mapInfo.download_dir .. "/" .. mapInfo.download_thumb_md5 .. ".png"
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(url)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    
    local function SetCoverPicCallback(mapImg, fileName)
      if mapImg and not tolua.isnull(mapImg) then
        mapImg:setIcon(fileName)
      end
    end
    
    if gFunc_isStdioFileExist(thumbnail_) and gFunc_getStdioFileSize(thumbnail_) > 0 then
      SetCoverPicCallback(mapImg, thumbnail_)
    else
      if gFunc_isStdioFileExist(thumbnail_) then
        gFunc_deleteStdioFile(thumbnail_)
      end
      MiniLog("map down url is", url)
      ns_http.func.downloadPng(url, thumbnail_, nil, mapImg, SetCoverPicCallback)
    end
  end
end

function MultiGameNewView:DownLoadMapByUrl(mapImg, url)
  if url then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(url)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    
    local function SetCoverPicCallback(mapImg, fileName)
      if mapImg and not tolua.isnull(mapImg) then
        mapImg:setIcon(fileName)
      end
    end
    
    if gFunc_isStdioFileExist(thumbnail_) and gFunc_getStdioFileSize(thumbnail_) > 0 then
      SetCoverPicCallback(mapImg, thumbnail_)
    else
      if gFunc_isStdioFileExist(thumbnail_) then
        gFunc_deleteStdioFile(thumbnail_)
      end
      MiniLog("map down url is", url)
      ns_http.func.downloadPng(url, thumbnail_, nil, mapImg, SetCoverPicCallback)
    end
  end
end
