local ctrl = ClassList.multiGameCtrl

function ctrl:OnClickNewJoin(btn)
  MiniLog("OnClickNewJoin btn")
  local idx = btn:getCustomData()
  local roomDesc = MultiGameNewAndRankServer.mapInfo[idx]
  if roomDesc then
    self:standbyNewMapJoinClick(roomDesc, "click")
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
      self:standbyNewMapJoinClick(roomDesc, "request")
      self:SetNewJoinBtnGame_active()
      local result = NewFastEnterFunc(cid)
      if result then
        self:standbyNewMapJoinClick(roomDesc, "success")
        return
      end
    end
    SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
    
    local function invokeEnter(mapInfo, ...)
      if not mapInfo or #mapInfo < 0 then
        ShowGameTips(GetS(37))
        self:standbyNewMapJoinClick(roomDesc, "failed")
        return
      end
      EnterMap(mapInfo, ...)
      self:standbyNewMapJoinClick(roomDesc, "success")
    end
    
    ReqMapInfo({
      roomDesc.owid
    }, invokeEnter)
  end
end

function ctrl:standbyNewMapJoinClick(roomDesc, action)
  local standbyData = {}
  standbyData.cid = roomDesc.owid
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby5 = 1
  local cloudServerZone = GetCloudServerZone()
  standbyData.standby4 = cloudServerZone
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_NEWMAP_1", "JoinButton", action, standbyData)
end

function ctrl:SetNewJoinBtnGame_active()
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  setReportParamsCache(10, "MINI_MUTIPLAYERLOBBY_NEWMAP_1", "JoinButton", "", {standby3 = standByName})
end

function ctrl:OnClickNewMapItem(mapBtn)
  local idx = mapBtn:getCustomData()
  if not idx then
    return
  end
  local roomDesc = MultiGameNewAndRankServer.mapInfo[idx]
  self:standbyNewMapItemClick(roomDesc)
  local mapwid = roomDesc.owid
  if mapwid and mapwid ~= "" then
    ShowMapRoomByMapID(mapwid)
  end
  getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3000)
  getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(3010)
end

function ctrl:standbyNewMapItemClick(roomDesc)
  local standbyData = {}
  standbyData.cid = roomDesc.owid
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_NEWMAP_1", "SmallMapCard", "click", standbyData)
end

function ctrl:NewPageListRender()
  local roomDesc = MultiGameNewAndRankServer.mapInfo
  self:StandbyNewPageRender(roomDesc)
  self:RenderMapItem(roomDesc, cc.handler(self.view, self.view.RenderMapItem_New))
end

function ctrl:StandbyNewPageRender(roomDesc)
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
      table.insert(roomNumTable, info.room_count)
      table.insert(playerNumTable, info.player_count)
    end
  end
  standbyData.cid = table.concat(cidTable, ",")
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][self.define.currentSelectIndex].standbyName
  standbyData.standby3 = standByName
  standbyData.standby6 = table.concat(roomNumTable, ",")
  standbyData.standby7 = table.concat(playerNumTable, ",")
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_NEWMAP_1", "SmallMapCard", "view", standbyData)
end
