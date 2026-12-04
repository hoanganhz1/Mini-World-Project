local MultiGameRankCtrl = ClassList.multiGameCtrl

function MultiGameRankCtrl:RankPageListRender()
  local roomDesc = MultiGameNewAndRankServer.mapInfo
  self:StandbyRankPageRender(roomDesc)
  self:RenderMapItem(roomDesc, cc.handler(self.view, self.view.RenderMapItem_Rank))
end

function MultiGameRankCtrl:StandbyRankPageRender(roomDesc)
  local standbyData = {}
  local cidTable = {}
  local roomNumTable = {}
  local playerNumTable = {}
  for i, v in ipairs(roomDesc) do
    table.insert(cidTable, v.owid)
    local playerRoomInfoNew = MultiGameNewAndRankServer:GetNewPlayerAndRoomInfo(v.owid)
    if playerRoomInfoNew then
      table.insert(roomNumTable, playerRoomInfoNew.room_count)
      table.insert(playerNumTable, playerRoomInfoNew.player_count)
    else
      local info = MultiGameNewAndRankServer:GetMapPlayerAndRoomInfo(v.owid)
      if info and next(info) then
        table.insert(roomNumTable, info.room_count)
        table.insert(playerNumTable, info.player_count)
      end
    end
  end
  standbyData.cid = table.concat(cidTable, ",")
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby6 = table.concat(roomNumTable, ",")
  standbyData.standby7 = table.concat(playerNumTable, ",")
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_LEADERBOARD_1", "SmallMapCard", "view", standbyData)
end

function MultiGameRankCtrl:standbyRankMapJoinClick(roomDesc, action)
  local standbyData = {}
  standbyData.cid = roomDesc.owid
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby5 = 1
  local cloudServerZone = GetCloudServerZone()
  standbyData.standby4 = cloudServerZone
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_LEADERBOARD_1", "JoinButton", action, standbyData)
end

function MultiGameRankCtrl:OnClickRankJoin(btn)
  MiniLog("OnClickNewJoin btn")
  local idx = btn:getCustomData()
  local roomDesc = MultiGameNewAndRankServer.mapInfo[idx]
  if roomDesc then
    self:standbyRankMapJoinClick(roomDesc, "click")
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
    if not isFastEnter then
      local cid = "0"
      cid = roomDesc.owid
      MiniLog("OnClickNewJoin btn enter cid", cid)
      self:standbyRankMapJoinClick(roomDesc, "request")
      self:SetRankJoinBtnGame_active()
      local result = NewFastEnterFunc(cid)
      if result then
        self:standbyRankMapJoinClick(roomDesc, "success")
        return
      end
    end
    
    local function invokeEnter(mapInfo, ...)
      if not mapInfo or #mapInfo < 0 then
        ShowGameTips(GetS(37))
        self:standbyRankMapJoinClick(roomDesc, "failed")
        return
      end
      EnterMap(mapInfo, ...)
      self:standbyRankMapJoinClick(roomDesc, "success")
    end
    
    SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
    ReqMapInfo({
      roomDesc.owid
    }, invokeEnter)
  end
end

function MultiGameRankCtrl:SetRankJoinBtnGame_active()
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  setReportParamsCache(10, "MINI_MUTIPLAYERLOBBY_LEADERBOARD_1", "JoinButton", "", {standby3 = standByName})
end

function MultiGameRankCtrl:StandbyRankMapItemClick(roomDesc)
  local standbyData = {}
  standbyData.cid = roomDesc.owid
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_LEADERBOARD_1", "SmallMapCard", "click", standbyData)
end

function MultiGameRankCtrl:OnClickRankMapItem(mapBtn)
  local idx = mapBtn:getCustomData()
  if not idx then
    return
  end
  local roomDesc = MultiGameNewAndRankServer.mapInfo[idx]
  self:StandbyRankMapItemClick(roomDesc)
  local mapwid = roomDesc.owid
  local palyerAndRoomInfo = MultiGameNewAndRankServer:GetMapPlayerAndRoomInfo(mapwid)
  local mapSettingDef
  if palyerAndRoomInfo.csvIndex then
    mapSettingDef = self.model:GetMapSettingData()[palyerAndRoomInfo.csvIndex]
  end
  if mapSettingDef and (mapSettingDef.mapname and mapSettingDef.mapname ~= "" or mapSettingDef.mapcover and mapSettingDef.mapcover ~= "") then
    local mapName, mapUrl
    if mapSettingDef.mapname and mapSettingDef.mapname ~= "" then
      mapName = mapSettingDef.mapname
    end
    if mapSettingDef.mapcover and mapSettingDef.mapcover ~= "" then
      mapUrl = mapSettingDef.mapcover
    end
    multiGameManager:SetMapClickInfo(mapwid, mapName, mapUrl)
  end
  if mapwid and mapwid ~= "" then
    ShowMapRoomByMapID(mapwid)
  end
  getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3000)
  getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(3010)
end
