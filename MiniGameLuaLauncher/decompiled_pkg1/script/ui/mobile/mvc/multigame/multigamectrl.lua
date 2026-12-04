local ctrl = Class("multiGameCtrl", ClassList.UIBaseCtrl)

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:RegisterUIEvents()
  MiniLog("RegisterUIEvents invoke")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.searchBtn, UIEventType_Click, self.OnClickSearch, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.refreshBtn, UIEventType_Click, self.OnClickRefresh, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.createRoomBtn, UIEventType_Click, self.CreateRoom, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.topTypeList, UIEventType_ClickItem, self.TopTypeClicked, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.roomTable, UIEventType_ClickItem, self.MapItemClick, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.topTypeList, "GList.itemRenderer", self.RenderTopName, self)
end

function ctrl:UnRegisterUIEvents()
  MiniLog("UnRegisterUIEvents invoke")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.searchBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.refreshBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.createRoomBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.topTypeList, UIEventType_ClickItem)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.roomTable, UIEventType_ClickItem)
  MiniUIComponents:clearCallback(self.view.widgets.topTypeList, "GList.itemRenderer")
end

function ctrl:OnShow()
  self.view:OnShow()
end

function ctrl:OnInit()
  self:RegisterEvents()
  self.model:OnInit()
  self.define = self.model.define
  self.view.define = self.define
  self.model:RefreshRankTopName()
  self.model:SetCurrentSelectIndex(1)
  self:RefreshView()
  self:RefreshInfo()
end

function ctrl:RefreshInfo()
  if not AccountManager:checkRoomServerLogin() then
    return
  end
  local index = self.model:GetIncomingParam().openIndex
  self.view.widgets.roomTable:removeChildrenToPool()
  self:setNoRoomShow(false)
  if index == self.define.mapsIndex or index == self.define.roomIndex then
    UpdateMapOrRoomPage()
  end
  if index == self.define.recentIndex then
    self:RefreshRecentInfo()
  end
  if index == self.define.newIndex then
    MultiGameNewAndRankServer:ReqNewInfo(self.model:GetCurrentNewMapClass())
  end
  if index == self.define.rankIndex then
    MultiGameNewAndRankServer:ReqRankInfo(self.define.currentSelectIndex)
  end
end

function ctrl:Start()
  self:RegisterUIEvents()
end

function ctrl:RefreshView()
  local index = self.model:GetIncomingParam().openIndex
  self.view:ShowPage(index)
  self.view.widgets.topTypeList:setSelectedIndex(0)
end

function ctrl:OnClickSearch()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER", "SearchButton", "click", {search_keyword = ""})
  NewSearchBtn_OnClick()
end

function ctrl:OnClickRefresh()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER", "RefreshButton", "click")
  self:RefreshInfo()
end

function ctrl:CreateRoom()
  RoomFrameBottomCreateRoom_OnClick()
end

function ctrl:Reset()
  self:UnRegisterEvents()
end

function ctrl:ClickType()
end

function ctrl:OnRemove()
end

function ctrl:RenderTopName(comp, idx, obj)
  local index = self.model:GetIncomingParam().openIndex
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  item:setCustomData(idx)
  self.view:RenderTopName(item, idx, index)
end

function ctrl:TopTypeClicked(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = item:getCustomData()
  self.model:SetCurrentSelectIndex(idx)
  self:RefreshInfo()
  self:StandByTopType(idx)
end

function ctrl:StandByTopType(idx)
  local index = self.model:GetIncomingParam().openIndex
  local standByName = self.define.topNameInfo[index][idx].standbyName
  local standCardId = self.define.topNameInfo[index][idx].standCardId
  standReportEvent("10", standCardId, standByName, "click", {slot = idx})
end

function ctrl:RefreshRoomNum()
  local cacheData = AllRoomManager.RoomsCache
  local index = self.model:GetIncomingParam().openIndex
  if index == self.define.mapsIndex then
    cacheData = AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache
  end
  self:pageListRender(cacheData)
end

function ctrl:OnClickJoin(btn)
  local index = self.model:GetIncomingParam().openIndex
  MiniLog("quick join page index is", index)
  if index == self.define.mapsIndex then
    local idx = btn:getCustomData()
    self:QuickJoinByMap(idx)
  end
  if index == self.define.roomIndex then
    local idx = btn:getCustomData()
    self:QuickJoinByRoom(idx)
  end
  if index == self.define.recentIndex then
    self:RecentQuickJoinBtnClick(btn)
  end
  if index == self.define.newIndex then
    self:OnClickNewJoin(btn)
  end
  if index == self.define.rankIndex then
    self:OnClickRankJoin(btn)
  end
end

function ctrl:QuickJoinByRoom(idx)
  local roomDesc, cid
  local roomCache = AllRoomManager.RoomsCache[idx]
  AllRoomManager.CurrentChooseRoomIdx = idx
  CurChooseRoomIdx = roomCache.roomid
  if roomCache and next(roomCache) ~= nil then
    local isNormalRoom = true
    if roomCache.type == AllRoomManager.RoomType.Normal then
      isNormalRoom = true
      roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
    elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
      isNormalRoom = false
      roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
    end
    self:StandRoomCardJoinBtnClick(roomDesc, not isNormalRoom)
  end
  RoomFrameInfoStartGameBtn_OnClick(true)
end

function ctrl:SetRoomCollect(index)
  local idx = self.model:GetIncomingParam().openIndex
  if idx == self.define.roomIndex or idx == self.define.recentIndex then
    self.view:SetRoomCollect(index)
  end
end

function ctrl:RegisterEvents()
  print("has regist MultiGame_GetConfig")
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(GameEnum.eEvent.ePageClose, self.onPageClose, self)
end

function ctrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(GameEnum.eEvent.ePageClose, self.onPageClose, self)
end

function ctrl:onPageClose(eventName, param)
  multiGameManager:clearClickInfo()
  self.view:SetFrameLevelUp()
end

function ctrl:OnEnterMap(eventName, mapId)
  multiGameFeatureServer:ReportEnterMap(mapId)
end

function ctrl:pageListRender(renderData)
  self.view.widgets.roomTable:removeChildrenToPool()
  local index = self.model:GetIncomingParam().openIndex
  self:setNoRoomShow(false)
  if index == self.define.mapsIndex then
    local roomDesc = AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache
    self:StandRenderMap(roomDesc)
    self:RenderMapItem(roomDesc)
  end
  if index == self.define.roomIndex then
    self:RenderRoomItem(renderData)
  end
  if index == self.define.recentIndex then
    self:RecentPageListRender()
  end
  if index == self.define.newIndex then
    self:NewPageListRender()
  end
  if index == self.define.rankIndex then
    self:RankPageListRender()
  end
end

function ctrl:SetNoMapByRequestMapRooms(gameLabel)
  local index = self.model:GetIncomingParam().openIndex
  local refreshIndex = self.define.mapReqIndex[self.define.currentSelectIndex]
  if refreshIndex == gameLabel and index == self.define.mapsIndex then
    self.view.widgets.roomTable:removeChildrenToPool()
    self:setNoRoomShow(true, true)
  end
end

function ctrl:RenderRoomItem(renderData)
  if not renderData or #renderData <= 0 then
    self:setNoRoomShow(true, false)
    return
  end
  local index = self.model:GetIncomingParam().openIndex
  if index == self.define.roomIndex then
    self:StandRoomCardView()
    for idx, v in ipairs(renderData) do
      local item = UIPackage:createObject("multi_game", "roomItem")
      self.view.widgets.roomTable:addChild(item)
      item:setCustomData(idx)
      item:setName(idx)
      self.view:RenderRoomItem(item, idx)
    end
  end
  if index == self.define.recentIndex then
    self:RecentStandRoomCardView()
    for _, idx in ipairs(renderData) do
      local item = UIPackage:createObject("multi_game", "roomItem")
      self.view.widgets.roomTable:addChild(item)
      item:setCustomData(idx)
      item:setName(idx)
      self.view:RenderRoomItem(item, idx)
    end
  end
end

function ctrl:RenderMapItem(roomDesc, renderFunc)
  if not roomDesc or #roomDesc <= 0 then
    self:setNoRoomShow(true, true)
    return
  end
  for idx, v in ipairs(roomDesc) do
    local item = UIPackage:createObject("multi_game", "mapItem")
    self.view.widgets.roomTable:addChild(item)
    item:setCustomData(idx)
    if not renderFunc then
      self.view:RenderMapItem(item, idx, roomDesc)
    else
      renderFunc(item, idx, roomDesc)
    end
  end
end

function ctrl:setNoRoomShow(isShow, isMap)
  self.view.widgets.roomTable:setNumItems(0)
  self.view:setNoRoomShow(isShow, isMap)
end

function ctrl:UpdateNetDelayByHostUin(idx, pingms)
  local cellItem = self.view.widgets.roomTable:getChildAt(idx - 1)
  UpdateNetDelayFui(cellItem, pingms)
end

function ctrl:SetMapShield(idx)
  local cellItem = self.view.widgets.roomTable:getChildAt(idx - 1)
  local index = self.model:GetIncomingParam().openIndex
  local mapId
  if index == self.define.mapsIndex then
    mapId = AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache[idx].map_type
  end
  if index == self.define.roomIndex then
    local roomCache = AllRoomManager.RoomsCache[idx]
    local roomDesc
    if roomCache.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
    elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
    end
    mapId = roomDesc.map_type
  end
  MiniLog("SetMapItemShield map id is", mapId)
  self.view:SetMapItemShield(cellItem, mapId)
end

function ctrl:ShieldBtnClick(shieldBtn)
  MiniLog("ShieldBtnClick invoke")
  local index = self.model:GetIncomingParam().openIndex
  local idx = shieldBtn:getCustomData()
  SetCurrentMapIndex(idx)
  if index == self.define.mapsIndex then
    self:MapShieldBtnClickByMap(idx)
  end
  if index == self.define.roomIndex then
    self:MapShieldBtnClickByRoom(idx)
  end
end

function ctrl:MapShieldBtnClickByRoom(index)
  local roomCache = AllRoomManager.RoomsCache[index]
  local roomDesc
  if roomCache.type == AllRoomManager.RoomType.Normal then
    roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
  elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
    roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
  end
  local mapID = roomDesc.map_type
  if mapID then
    MiniLog("MapShieldBtnClickByRoom req map info ", mapID)
    ReqMapInfo({mapID}, function(maps)
      if maps and 0 < #maps then
        local map = maps[1]
        local param = {}
        param.label = map.label
        MiniLog("shield mapId is", mapID)
        param.mapID = mapID
        param.author = map.author_name
        GetInst("MiniUIManager"):OpenUI("shieldFrame", "miniui/miniworld/mapShield", "MapShieldAutoGen", param)
      end
    end)
  else
    print("mapID is nil")
  end
end

function ctrl:ShieldCancelBtnClick(shieldBtn)
  local index = self.model:GetIncomingParam().openIndex
  local idx = shieldBtn:getCustomData()
  SetCurrentMapIndex(idx)
  if index == self.define.mapsIndex then
    self:MapCancelShieldBtnClickByMap(idx)
  end
  if index == self.define.roomIndex then
    self:MapCanCelShieldBtnClickByRoom(idx)
  end
end

function ctrl:MapCanCelShieldBtnClickByRoom(index)
  local roomCache = AllRoomManager.RoomsCache[index]
  local roomDesc
  if roomCache.type == AllRoomManager.RoomType.Normal then
    roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
  elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
    roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
  end
  local mapID = roomDesc.map_type
  RemoveShieldMap(mapID)
  local cellItem = self.view.widgets.roomTable:getChildAt(index - 1)
  self.view:SetMapItemShield(cellItem, mapID)
end

function ctrl:MapItemClick(mapBtn)
  MiniLog("MapItemClick invoke")
  multiGameManager:clearClickInfo()
  local index = self.model:GetIncomingParam().openIndex
  if index == self.define.mapsIndex then
    self:MapTableMapOnClick(mapBtn)
  end
  if index == self.define.recentIndex then
    self:RecentMapItemClick(mapBtn)
  end
  if index == self.define.newIndex then
    self:OnClickNewMapItem(mapBtn)
  end
  if index == self.define.rankIndex then
    self:OnClickRankMapItem(mapBtn)
  end
end

function ctrl:RoomItemClick(mapBtn)
  multiGameManager:clearClickInfo()
  local idx = mapBtn:getCustomData()
  local roomDesc
  local roomCache = AllRoomManager.RoomsCache[idx]
  if roomCache and next(roomCache) ~= nil then
    if roomCache.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
    elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
    end
    if MiniStandInData and roomDesc ~= nil then
      local cid = "0"
      if roomDesc.fromwid then
        cid = tostring(roomDesc.fromwid)
      elseif roomDesc.map_type then
        cid = roomDesc.map_type
      elseif roomDesc.owid then
        cid = tostring(roomDesc.owid)
      elseif roomDesc.wid then
        cid = tostring(roomDesc.wid)
      end
      local roomType = "1"
      local uniqueCode
      if roomDesc.isServer then
        roomType = "1"
      elseif roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        roomType = "4"
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra then
          uniqueCode = t_extra.uniqueCode
          if t_extra.platform then
            if t_extra.platform == 1 then
              roomType = "3"
            else
              roomType = "2"
            end
          end
        end
      end
      local roomName = ""
      if roomDesc.owneruin then
        roomName = uniqueCode or getShortUin(roomDesc.owneruin)
      elseif roomDesc._k_ then
        roomName = roomDesc._k_
      end
      local tempTb = {
        cid = cid,
        standby1 = "1" .. roomType,
        standby2 = roomName
      }
      if this:GetClientUserData(0) then
        tempTb.slot = tostring(this:GetClientUserData(0))
      else
        tempTb.slot = "1"
      end
      if mIsOpenMapFrame then
        standReportEvent("10", "MINI_MUTIPLAYERLOBBY_SPECCON_1", "SmallMapCard", "click", tempTb)
      else
        local cardIndex = 0
        if mIsOpenMapFrame then
          cardIndex = 8
        elseif GetPlayerRoomClickedState and GetPlayerRoomClickedState() then
          cardIndex = 16
        end
        local gamelabel = GetFilterType()
        if gamelabel and 0 < gamelabel and gamelabel < 9 then
          standReportEvent("10", reportCardName[cardIndex + gamelabel], "SmallMapCard", "click", tempTb)
        else
          standReportEvent("10", reportCardName[cardIndex + 1], "SmallMapCard", "click", tempTb)
        end
      end
    end
  end
  local index = self.model:GetIncomingParam().openIndex
  if index == self.define.roomIndex then
    self:StandRoomCardClick(roomDesc)
  end
  if index == self.define.recentIndex then
    self:RecentStandRoomCardClick(roomDesc)
  end
  AllRoomManager:ShowRoomDetail(idx, GetIsOpenMapFrame(), getRoomFrameVar().CurLeftBtnIndex)
end

function ctrl:ClosePlayerInfo()
  self.view:SetFrameLevelUp()
end

function ctrl:OpenPlayerInfo()
  self.view:SetFrameLevelDown()
end

function ctrl:getReportTable()
  local reportTable = {slot = "", standby4 = ""}
  local slotTable = {}
  local standBy4Table = {}
  for i, v in ipairs(multiGameFeatureMgr.cfg.modulesetting) do
    table.insert(slotTable, i)
    table.insert(standBy4Table, v.module_id or 1000)
  end
  reportTable.slot = table.concat(slotTable, ",")
  reportTable.standby4 = table.concat(standBy4Table, ",")
  return reportTable
end

function ctrl:OnResume()
  self.view:AutoAdapterMiniLobbyScreen()
end
