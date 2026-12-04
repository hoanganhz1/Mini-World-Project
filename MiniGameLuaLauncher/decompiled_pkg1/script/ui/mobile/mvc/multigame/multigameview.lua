local view = Class("multiGameView", ClassList.UIBaseView)

function view:Create(param)
  return ClassList[self.className].new(param)
end

function view:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self:SetFrameLevelUp()
end

function view:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.roomTable = self.root:getChildByPath("roomTable.mapList")
  widgets.refreshBtn = self.root:getChild("refreshBtn")
  widgets.searchBtn = self.root:getChild("searchBtn")
  widgets.createRoomBtn = self.root:getChild("createRoomBtn")
  widgets.topTypeList = self.root:getChild("topTypeList")
  widgets.imgNoRoom = self.root:getChild("imgNoRoom")
  widgets.noRoomTitle = self.root:getChild("noRoomTitle")
  widgets.noRoomTxt = self.root:getChild("noRoomTxt")
end

function view:ShowPage(index)
  self:SetTitleShow(self.define.topNameInfo[index])
  self:SetBtnShow(self.define.btnShowInfo[index])
end

function view:SetBtnShow(showInfo)
  getglobal("RoomFrameRightFrame"):Hide()
  getglobal("RoomFrameNSearchBtn"):Hide()
  getglobal("RoomFrameBottom"):Hide()
  self.widgets.createRoomBtn:setVisible(showInfo.createRoomBtn)
  self.widgets.refreshBtn:setVisible(showInfo.refreshBtn)
  self.widgets.searchBtn:setVisible(showInfo.searchBtn)
end

function view:SetTitleShow(showTable)
  self.widgets.topTypeList:setNumItems(#showTable)
end

function view:RenderTopName(item, idx, index)
  MiniLog("RenderTopName", idx, index)
  local itemName = self.define.topNameInfo[index][idx].showName
  item:getChild("title"):setText(itemName)
end

function view:MapTopTypeClick(TopType)
end

function view:OnShow()
  self.openTime = os.time()
  self:SetFrameLevelUp()
end

function view:SetFrameLevelDown()
  if tolua.isnull(self.root) then
    return
  end
  local frameLevel = getglobal("RoomFrame"):GetFrameLevel() - 1
  self.root:SetFrameLevel(frameLevel)
end

function view:SetFrameLevelUp()
  if tolua.isnull(self.root) then
    return
  end
  local frameLevel = getglobal("RoomFrame"):GetFrameLevel() + 1
  MiniLog("set frame level is", frameLevel)
  self.root:SetFrameLevel(frameLevel)
  threadpool:delay(10, function()
    if tolua.isnull(self.root) then
      return
    end
  end)
end

function view:RenderMapItem(item, idx, roomDesc)
  local mapNameTxt = item:getChild("mapNameTxt")
  local mapImg = item:getChild("mapImg")
  local joinBtn = item:getChild("joinBtn")
  local mapTypeTxt = item:getChild("mapTypeTxt")
  local mapTypeImg = item:getChild("mapTypeImg")
  local _roomInfoController = item:getController("roomInfo")
  local mapBtn = item:getChild("mapBtn")
  local ShieldBtn = item:getChild("ShieldBtn")
  local CancelBtn = item:getChild("CancleBtn")
  _roomInfoController:setSelectedIndex(1)
  local data = roomDesc[idx]
  print("render map data is", data)
  local gameLabel = data.gamelabel or data.label
  local filteredRoomName = DefMgr:filterString(data.map_name)
  GetMapTypeRoomsReport():ResetTick()
  GetMapTypeRoomsReport():Mark(idx, true)
  self:SetMapItemShield(item, data.map_type)
  mapNameTxt:setText(filteredRoomName)
  mapImg:setURL(mapservice.thumbnailDefaultTexture)
  if data.thumbnail_url and data.thumbnail_md5 and data.thumbnail_url ~= "" and data.thumbnail_md5 ~= "" then
    local url_list = {
      data.thumbnail_url
    }
    local cache_file_path = AllRoomManager.RoomThumbnailDir .. data.thumbnail_md5 .. data.thumbnail_ext
    LoadDownloadThumbnail(url_list, cache_file_path, mapImg, data.thumbnail_md5, 0.3)
  elseif data.thumbnail and data.thumbnail ~= "" then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(data.thumbnail)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    ns_http.func.downloadPng(data.thumbnail, thumbnail_, nil, mapImg, SetCoverPicCallbackFUI)
  end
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
  self:SetMapRankInfo(item, idx)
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
  
  local function shieldBtnClickFunc()
    multiGameCtrl:ShieldBtnClick(ShieldBtn)
  end
  
  self:addBtnEvent(ShieldBtn, shieldBtnClickFunc, idx)
  
  local function cancelBtnClickFunc()
    multiGameCtrl:ShieldCancelBtnClick(CancelBtn)
  end
  
  self:addBtnEvent(CancelBtn, cancelBtnClickFunc, idx)
end

function view:RenderRoomItem(item, idx)
  local i = idx
  local mapNameTxt = item:getChild("mapNameTxt")
  local mapImg = item:getChild("mapImg")
  local joinBtn = item:getChild("joinBtn")
  local mapTypeTxt = item:getChild("mapTypeTxt")
  local uin = item:getChild("uin")
  local mapTypeImg = item:getChild("mapTypeImg")
  local nearbyBkg = item:getChild("nearbyBkg")
  local nearbyFont = item:getChild("nearbyFont")
  local gamestage = item:getChild("GameStage")
  local gamestagebkg = item:getChild("GameStageBkg")
  local pcHint = item:getChild("pcHint")
  local playerTxt = item:getChild("playerTxt")
  local maintenanceIcon = item:getChild("maintenanceIcon")
  local netIcon = item:getChild("netIcon")
  local versionTxt = item:getChild("versionTxt")
  local collectIcon = item:getChild("collectIcon")
  local ViolationBtn = item:getChild("ViolationBtn")
  local MapViolationBtn = item:getChild("MapViolationBtn")
  local mapBtn = item:getChild("mapBtn")
  local ShieldBtn = item:getChild("ShieldBtn")
  local CancelBtn = item:getChild("CancleBtn")
  local roomInfo = AllRoomManager.RoomsCache[idx]
  local roomDesc
  if not roomInfo then
    return
  end
  if roomInfo.type == AllRoomManager.RoomType.Normal then
    roomDesc = AccountManager:getIthRoom(roomInfo.roomid - 1)
  elseif roomInfo.type == AllRoomManager.RoomType.CloudServer then
    roomDesc = AllRoomManager.CSRoomsList[roomInfo.roomid]
  end
  if roomDesc == nil then
    return
  end
  if roomDesc.room_name then
    local tmpRoomName = GetCSRoomNameShow(roomDesc)
    local filteredRoomName = DefMgr:filterString(tmpRoomName)
    mapNameTxt:setText(filteredRoomName)
  elseif roomDesc.roomname then
    local filteredRoomName = DefMgr:filterString(roomDesc.roomname)
    mapNameTxt:setText(filteredRoomName)
  else
    mapNameTxt:setText("")
  end
  if roomDesc.owneruin then
    uin:setText(getShortUin(roomDesc.owneruin))
  elseif roomDesc._k_ then
    local ruin, rid = getRoomUinAndRoomID(roomDesc._k_)
    if ruin then
      uin:setText(ruin .. "-" .. rid)
    else
      uin:setText("")
    end
  end
  nearbyBkg:setVisible(false)
  nearbyFont:setText("")
  if roomDesc.isnearby and roomDesc.isnearby > 0 then
    nearbyBkg:setVisible(true)
    nearbyFont:setText(GetS(9334))
  end
  if roomDesc.game_stage and roomDesc.game_stage == 1 then
    gamestage:setVisible(true)
    gamestagebkg:setVisible(true)
    gamestage:setText(GetS(1343))
  else
    gamestage:setVisible(false)
    gamestagebkg:setVisible(false)
  end
  pcHint:setVisible(true)
  if roomDesc.isServer ~= nil and not roomDesc.isServer then
    self:ShowPlatformIcon(item, "icon_pc")
    if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
      pcHint:setText(GetS(6090))
    else
      pcHint:setText("")
    end
  else
    self:ShowPlatformIcon(item, "icon_cloud")
    pcHint:setText(GetS(9502))
  end
  if roomDesc.nplayers and roomDesc.maxplayers then
    playerTxt:setText(roomDesc.nplayers .. "/" .. roomDesc.maxplayers)
  elseif roomDesc.player_max then
    local playercount = roomDesc.player_count or 0
    playerTxt:setText(playercount .. "/" .. roomDesc.player_max)
  else
    playerTxt:setText("")
  end
  local stat = 1
  if roomDesc.stat then
    stat = roomDesc.stat + 1
  end
  if roomDesc.op_stat then
    stat = 3
  end
  if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
    maintenanceIcon:setVisible(false)
    joinBtn:setGrayed(true)
    joinBtn:setTouchable(false)
  elseif roomDesc.stat and roomDesc.stat == 0 then
    stat = 1
    maintenanceIcon:setVisible(false)
    joinBtn:setTouchable(true)
    joinBtn:setGrayed(true)
  elseif roomDesc.maintain and roomDesc.maintain == 1 then
    maintenanceIcon:setVisible(true)
    joinBtn:setTouchable(true)
    joinBtn:setGrayed(true)
  elseif roomDesc.stat and roomDesc.stat == 1 then
    maintenanceIcon:setVisible(false)
    joinBtn:setTouchable(true)
    joinBtn:setGrayed(false)
  else
    maintenanceIcon:setVisible(false)
    joinBtn:setTouchable(true)
    joinBtn:setGrayed(false)
  end
  local iconTextures = {
    "icon_server_red_",
    "icon_wifi_green",
    "icon_server_yellow"
  }
  netIcon:setURL(string.format("ui://multi_game/img/%s", iconTextures[stat]))
  local version_string = ""
  if roomDesc.extraData then
    local t_extra = JSON:decode(roomDesc.extraData)
    if t_extra then
      versionTxt:setText(t_extra.version)
      version_string = t_extra.version
      if t_extra.platform then
        if t_extra.platform == 1 then
          self:ShowPlatformIcon(item, "icon_pc")
        else
          self:ShowPlatformIcon(item, "icon_moble")
        end
      end
    else
      versionTxt:setText("")
    end
  elseif roomDesc.ver then
    version_string = roomDesc.ver
    versionTxt:setText(version_string)
  else
    versionTxt:setText("")
  end
  local curVersion = GetClientInfo():GetClientVersion()
  local myVer = math.floor(curVersion / 256)
  local roomVer = math.floor(GetClientInfo():clientVersionFromStr(version_string) / 256)
  if myVer ~= roomVer then
    versionTxt:setColor({
      r = 238,
      g = 80,
      b = 18
    })
  else
    versionTxt:setColor({
      r = 255,
      g = 255,
      b = 255
    })
  end
  self:SetRoomCollect(idx)
  local bAdd = false
  if roomDesc.widblocked == true then
    mapImg:setURL("ui/snap_close.png")
  else
    mapImg:setURL(mapservice.thumbnailDefaultTexture)
    if roomDesc.thumbnail_url and roomDesc.thumbnail_md5 and roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
      local url_list = {
        roomDesc.thumbnail_url
      }
      local cache_file_path = AllRoomManager.RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
      LoadDownloadThumbnail(url_list, cache_file_path, mapImg, roomDesc.thumbnail_md5, 0.3)
    elseif roomDesc.thumbnail and roomDesc.thumbnail ~= "" then
      local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
      if getFileExt(thumbnail_) == "png" then
        thumbnail_ = thumbnail_ .. "_"
      end
      ns_http.func.downloadPng(roomDesc.thumbnail, thumbnail_, nil, mapImg, SetCoverPicCallbackFUI)
    end
  end
  if not bAdd and i <= 8 then
    statistics_9500_handler.addData(i)
  end
  local gameLabel = roomDesc.gamelabel
  local gametype = roomDesc.gametype
  if not roomDesc.gamelabel and roomDesc.label then
    gameLabel = roomDesc.label
    gametype = roomDesc.worldtype
  end
  GetInst("MapKindMgr"):ShowKind(gameLabel, 1, 1, gametype, mapTypeTxt, mapTypeImg, nil)
  if not mIsLanRoom and roomDesc.lastPing then
    UpdateNetDelayFui(item, roomDesc.lastPing)
  end
  local key = roomDesc._k_
  local roomUin, roomid = getRoomUinAndRoomID(key)
  if ViolationBtn then
    local violationBtnTxt = ViolationBtn:getChild("txt")
    if IsCSRoomViolation(roomDesc.open_svr) then
      if roomUin == AccountManager:getUin() then
        if roomDesc.appeal then
          violationBtnTxt:setText(GetS(9779))
        elseif getkv("cshaveChecked_" .. key) then
          violationBtnTxt:setText(GetS(9778))
        else
          violationBtnTxt:setText(GetS(3635))
        end
      else
        violationBtnTxt:SetText(GetS(3635))
      end
      ViolationBtn:setVisible(true)
    else
      ViolationBtn:setVisible(false)
      if roomUin == AccountManager:getUin() then
        setkv("cshaveChecked_" .. key, false)
      end
    end
  end
  if MapViolationBtn then
    if roomDesc.widblocked == true then
      MapViolationBtn:setVisible(true)
    else
      MapViolationBtn:setVisible(false)
    end
  end
  self:SetMapItemShield(item, roomDesc.map_type)
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  
  local function mapClickFunc()
    multiGameCtrl:RoomItemClick(mapBtn)
  end
  
  self:addBtnEvent(mapBtn, mapClickFunc, idx)
  
  local function joinClickFunc()
    multiGameCtrl:OnClickJoin(joinBtn)
  end
  
  self:addBtnEvent(joinBtn, joinClickFunc, idx)
  
  local function shieldBtnClickFunc()
    multiGameCtrl:ShieldBtnClick(ShieldBtn)
  end
  
  self:addBtnEvent(ShieldBtn, shieldBtnClickFunc, idx)
  
  local function cancelBtnClickFunc()
    multiGameCtrl:ShieldCancelBtnClick(CancelBtn)
  end
  
  self:addBtnEvent(CancelBtn, cancelBtnClickFunc, idx)
end

function view:addBtnEvent(btn, clickFunc, idx)
  if not btn:getCustomData() then
    btn:setCustomData(idx)
    local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
    MiniUIEventDispatcher:addEventListener(btn, UIEventType_Click, clickFunc)
  end
end

function view:ShowPlatformIcon(item, iconName)
  local icon_cloud = item:getChild("icon_cloud")
  local icon_moble = item:getChild("icon_moble")
  local icon_pc = item:getChild("icon_pc")
  icon_cloud:setVisible(false)
  icon_moble:setVisible(false)
  icon_pc:setVisible(false)
  if iconName == "icon_cloud" then
    icon_cloud:setVisible(true)
  end
  if iconName == "icon_pc" then
    icon_pc:setVisible(true)
  end
  if iconName == "icon_moble" then
    icon_moble:setVisible(true)
  end
end

function view:SetMapItemShield(btnItem, mapId)
  local shieldBtn = btnItem:getChild("ShieldBtn")
  local MapShieldBkg = btnItem:getChild("MapShieldBkg")
  local MapShieldIcon = btnItem:getChild("MapShieldIcon")
  local ShieldReason = btnItem:getChild("ShieldReason")
  local ShieldDesc = btnItem:getChild("ShieldDesc")
  local joinBtn = btnItem:getChild("joinBtn")
  local CancleBtn = btnItem:getChild("CancleBtn")
  
  local function showShield(reason)
    MapShieldBkg:setVisible(true)
    MapShieldIcon:setVisible(true)
    ShieldDesc:setVisible(true)
    CancleBtn:setVisible(true)
    shieldBtn:setVisible(false)
    joinBtn:setVisible(false)
    ShieldReason:setVisible(true)
    ShieldReason:setText(reason)
  end
  
  local function hideShield()
    MapShieldBkg:setVisible(false)
    MapShieldIcon:setVisible(false)
    ShieldReason:setVisible(false)
    ShieldDesc:setVisible(false)
    CancleBtn:setVisible(false)
    shieldBtn:setVisible(true)
    joinBtn:setVisible(true)
  end
  
  if not GetMapShieldConfig() then
    hideShield()
    shieldBtn:setVisible(false)
  else
    local res, reason = IsInShieldList(mapId)
    if res then
      showShield(reason)
    else
      hideShield()
    end
    shieldBtn:setVisible(true)
  end
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  local index = multiGameCtrl.model:GetIncomingParam().openIndex
  if index ~= self.define.mapsIndex and index ~= self.define.roomIndex then
    shieldBtn:setVisible(false)
  end
end

function view:UpdateCellDisplay(item, displayType, displayInfo)
  if not displayInfo or type(displayInfo) ~= "table" then
    DebugRoomPrint("[UpdateCellDisplayType] not displayInfo or type(displayInfo) ~= table")
    return
  end
  local texCountTag = item:getChild("roomImg")
  local labCount = item:getChild("roomTxt")
  local texCountTag2 = item:getChild("playerImg")
  texCountTag2:setVisible(false)
  local labCount2 = item:getChild("playerTxt")
  labCount2:setVisible(false)
  if displayType == 3 then
    texCountTag:setVisible(true)
    labCount:setVisible(true)
    labCount:setText(displayInfo.totalRoom)
    texCountTag2:setVisible(true)
    labCount2:setVisible(true)
    labCount2:setText(displayInfo.totalPlayer)
  elseif displayType == 2 then
    texCountTag:Show()
    labCount:Show()
    labCount:SetText(displayInfo.totalPlayer)
  else
    texCountTag:Show()
    labCount:Show()
    labCount:SetText(displayInfo.totalRoom)
  end
end

function view:setNoRoomShow(isShow, isMap)
  self.widgets.imgNoRoom:setVisible(isShow)
  self.widgets.noRoomTitle:setVisible(isShow)
  self.widgets.noRoomTxt:setVisible(false)
  if isShow then
    local text = isMap and GetS(9085) or GetS(576)
    self.widgets.noRoomTitle:setText(text)
  end
end

function view:SetMapRankInfo(item, idx)
  MiniLog("SetMapRankInfo invoke")
  local rankLoader = item:getChild("rankLoader")
  local rankTxt = item:getChild("rankTxt")
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  local index = multiGameCtrl.model:GetIncomingParam().openIndex
  local canShow = index == self.define.rankIndex
  MiniLog("SetMapRankInfo can show is", canShow)
  rankTxt:setVisible(canShow)
  rankLoader:setVisible(canShow)
  if not canShow then
    return
  end
  local rankInfo = MultiGameNewAndRankServer.data[idx]
  if not rankInfo then
    return
  end
  local rank = rankInfo.rank
  if tonumber(rank) == 1 then
    rankLoader:setURL("ui://multi_game/img/rankTop")
    rankTxt:setText(string.format("[color=#FFF78B][size=25]%s[/size][/color]", rank))
    return
  end
  rankTxt:setText(string.format("[color=#FFF78B][size=20]%s[/size][/color]", rank))
  if tonumber(rank) == 2 then
    rankLoader:setURL("ui://multi_game/img/rankSecond")
    return
  end
  if tonumber(rank) == 3 then
    rankLoader:setURL("ui://multi_game/img/rankThird")
    return
  end
  rankLoader:setURL("ui://multi_game/img/rankOther")
end

function view:SetRoomCollect(index)
  local roomInfo = AllRoomManager.RoomsCache[index]
  local roomDesc
  if not roomInfo then
    return
  end
  if roomInfo.type == AllRoomManager.RoomType.Normal then
    roomDesc = AccountManager:getIthRoom(roomInfo.roomid - 1)
  elseif roomInfo.type == AllRoomManager.RoomType.CloudServer then
    roomDesc = AllRoomManager.CSRoomsList[roomInfo.roomid]
  end
  if roomDesc == nil then
    return
  end
  local roomCell = self.widgets.roomTable:getChild(index)
  if not roomCell then
    return
  end
  local collectIcon = roomCell:getChild("collectIcon")
  if roomDesc.owneruin then
    local AccountData = AccountManager:getAccountData()
    if AccountData ~= nil then
      if AccountData:isCollectUin(roomDesc.owneruin) then
        collectIcon:setGrayed(false)
        collectIcon:setVisible(true)
      else
        collectIcon:setGrayed(true)
        collectIcon:setVisible(false)
      end
    end
  elseif roomDesc._k_ and CSCollectRoom:IsCollectRoom(roomDesc._k_) then
    collectIcon:setGrayed(false)
    collectIcon:setVisible(true)
  else
    collectIcon:setGrayed(true)
    collectIcon:setVisible(false)
  end
end

function view:OnCilckJoinBtn()
end

function view:AutoAdapterMiniLobbyScreen()
  if tolua.isnull(self.root) then
    return
  end
  local MiniUIManager = GetInst("MiniUIManager")
  MiniUIManager:AdaptScreenByParam(self.root, {needAdapt = true})
end
