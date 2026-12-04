local multiGameManager = Class("multiGameManager")
local playRoomTag = "multiGameRoomTag"
local maxRoomTagNum = 100

function multiGameManager:SetRoomHasPlayed(roomDesc)
  if not roomDesc then
    return
  end
  local saveValue = self:GetRoomIdByDesc(roomDesc)
  local playedTable = self:GetRoomHasPlayTable()
  self:removeHasPlayedToAdd(playedTable)
  playedTable[saveValue] = getServerNow()
  setkv(playRoomTag, playedTable)
end

function multiGameManager:GetRoomHasPlayed(roomDesc)
  local playedTable = self:GetRoomHasPlayTable()
  local saveValue = self:GetRoomIdByDesc(roomDesc)
  return playedTable[saveValue] ~= nil
end

function multiGameManager:removeHasPlayedToAdd(playedTable)
  local playRoomInfo = {}
  for roomId, playTime in pairs(playedTable) do
    local roomInfo = {roomId = roomId, playTime = playTime}
    table.insert(playRoomInfo, roomInfo)
  end
  table.sort(playRoomInfo, function(roomInfoA, roomInfoB)
    return roomInfoA.playTime > roomInfoB.playTime
  end)
  if #playRoomInfo >= maxRoomTagNum then
    for i = maxRoomTagNum, #playRoomInfo do
      local removeRoomId = playRoomInfo[i].roomId
      playedTable[removeRoomId] = nil
    end
  end
end

function multiGameManager:GetRoomHasPlayTable()
  local playedTable = self.playedRoomTable
  if not playedTable or self.uin ~= AccountManager:getUin() then
    local playedRoomData = getkv(playRoomTag)
    if playedRoomData and playedRoomData ~= "" then
      playedTable = playedRoomData
    else
      playedTable = {}
    end
    self.playedRoomTable = playedTable
    self.uin = AccountManager:getUin()
  end
  return playedTable
end

function multiGameManager:GetRoomIdByDesc(roomDesc)
  if not roomDesc.roomId and not roomDesc.roomid then
    return roomDesc.createtime .. roomDesc.owneruin
  else
    return roomDesc.roomId or roomDesc.roomid
  end
end

function multiGameManager:SaveCurrentRoom()
  local hasPlayedRoomCurrent = {}
  for i, roomInfo in ipairs(AllRoomManager.RoomsCache) do
    local roomDesc
    if roomInfo.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomInfo.roomid - 1)
    elseif roomInfo.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomInfo.roomid]
    end
    if roomDesc and self:GetRoomHasPlayed(roomDesc) then
      table.insert(hasPlayedRoomCurrent, i)
    end
  end
  self.hasPlayedRoomCurrent = hasPlayedRoomCurrent
end

function multiGameManager:GetLeftTableSelectName(idx)
  local TableName = {
    "FeatureContent",
    "NewMapContent",
    "LeaderBoardContent",
    "MapsContent",
    "RoomsContent",
    "RecentContent"
  }
  return TableName[idx]
end

function multiGameManager:GetNewPageType(pageIndex)
  local newPageName = {
    "AllContent",
    "FightContent",
    "ParkourContent",
    "PuzzleContent",
    "CircuitContent"
  }
  return newPageName[pageIndex]
end

function multiGameManager:GetCurrentPlayRoom()
  return self.hasPlayedRoomCurrent or {}
end

function multiGameManager:AutoAdapterLobbyUI()
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("v2GameFeature") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("v2GameFeature")
    if ctrl then
      ctrl:OnResume()
    end
  end
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("multiGame") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("multiGame")
    if ctrl then
      ctrl:OnResume()
    end
  end
end

function multiGameManager:SetMapClickInfo(mapId, mapName, mapUrl)
  self.openMapId = mapId
  self.openMapName = mapName
  self.openMapUrl = mapUrl
end

function multiGameManager:GetCurrentMapName(mapId)
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("multiGame") and mapId and self.openMapId then
    return self.openMapName
  end
end

function multiGameManager:GetCurrentMapUrl(mapId)
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("multiGame") and mapId == self.openMapId then
    return self.openMapUrl
  end
end

function multiGameManager:clearClickInfo()
  self.openMapId = nil
  self.openMapName = nil
  self.openMapUrl = nil
end

function multiGameManager:DownLoadMapByUrlOldImg(mapImg, url)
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

function multiGameManager:SetCustomOldImg(ui_obj_name, url)
  local url_list = {url}
  local cache_file_path = g_download_root .. ns_advert.func.trimUrlFile(url)
  if getFileExt(cache_file_path) == "png" then
    cache_file_path = cache_file_path .. "_"
  end
  getglobal(ui_obj_name):SetTexture(mapservice.thumbnailDefaultTexture)
  DownloadThumbnail(url_list, cache_file_path, ui_obj_name)
end

if not _G.multiGameManager then
  _G.multiGameManager = multiGameManager.new()
end
