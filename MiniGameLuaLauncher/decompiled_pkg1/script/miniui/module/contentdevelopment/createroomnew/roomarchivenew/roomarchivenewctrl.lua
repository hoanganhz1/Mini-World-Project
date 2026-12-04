local RoomArchiveNewCtrl = Class("RoomArchiveNewCtrl", ClassList.UIBaseCtrl)

function RoomArchiveNewCtrl:Create(param)
  return ClassList.RoomArchiveNewCtrl.new(param)
end

function RoomArchiveNewCtrl:Init(param)
  self.define.mapType = {
    All = 1,
    My = 2,
    DownLoad = 3
  }
  self.define.ReportTab = {
    "AllTab",
    "MyTab",
    "DownloadTab"
  }
  self.define.ReportMap = {
    "ALL_MAP",
    "MINE_MAP",
    "DOWNLOAD_MAP"
  }
  self.define.sceneId = 6601
end

function RoomArchiveNewCtrl:Start()
  self.view:InitList()
  self.archive = self.view.archiveList
  self.roomChoice = self.view.roomChoice
  self.runGameBt = self.view.runGameBt
  self.lastSelected = -1
  GetInst("CreateRoomChoiceNew"):InitCallBacks(self.roomChoice, 13)
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    if self.view.root and not tolua.isnull(self.view.root) and self.view.root:isVisible() then
      local ctrl = GetInst("MiniUIManager"):GetCtrl("RoomArchiveNew")
      local ge = GameEventQue:getCurEvent()
      local owid = ge.body.worldchange.fromowid
      local data = ctrl:GetCurSelectData()
      if data and data.thumbData and data.thumbData.fromowid == owid then
        ctrl:RefreshArchiveBtns(owid)
      end
    end
  end)
end

function RoomArchiveNewCtrl:Refresh()
  self.lastSelected = -1
  self.model:RefreshData()
  GetInst("lobbyDataManager"):RequestMapArchiveInfo(function(ret_data, noRefresh)
    local index = self.view:GetCurPage()
    if index == self.define.mapType.My then
      self:ChangeListPage(index)
    end
  end)
  local from = self.model:GetIncomingParam().from
  local index = self.define.mapType.All
  GetInst("CreateRoomChoiceNew"):InitParam(self.roomChoice)
  self:ChangeListPage(index)
  standReportEvent(self.define.sceneId, "CREAT_ROOM_CONTAINER", "-", "view")
  standReportEvent(self.define.sceneId, "CREAT_ROOM_CONTAINER", "GameStart", "view")
  GetInst("CreateRoomChoiceNew"):ViewReport(self.define.sceneId)
  getglobal("RoomMapTypeRoomBox"):setWheelDeal(false)
  if GetIsLocalMap() then
    self:ArchivelistClickSimulate()
  end
end

function RoomArchiveNewCtrl:Reset()
  getglobal("RoomMapTypeRoomBox"):setWheelDeal(true)
end

function RoomArchiveNewCtrl:FGUIHandleEvent(eventName)
end

function RoomArchiveNewCtrl:RefreshArchiveBtns(fromowid)
  local personalCloudCondtion = self:CheckPersonalCloudCondtion(fromowid)
  self.view:RefreshBt(fromowid, personalCloudCondtion)
  GetInst("CreateRoomChoiceNew"):SetPersonalCloudMode(self.roomChoice, personalCloudCondtion)
  if personalCloudCondtion then
    local standby1 = self:GetStandby1(fromowid)
    standReportEvent(self.define.sceneId, "CREAT_ROOM_CONTAINER", "GameStart", "view", {cid = fromowid, standby1 = standby1})
  end
end

function RoomArchiveNewCtrl:IsMySelfWorld(owid)
  if owid then
    local worldInfo = AccountManager:findWorldDesc(owid)
    if worldInfo then
      return worldInfo.realowneruin == AccountManager:getUin()
    end
  end
  return false
end

function RoomArchiveNewCtrl:GetStandby1(owid)
  local standby1 = self:IsMySelfWorld(owid) and "1" or "2"
  standby1 = standby1 .. "2"
  local worldInfo = AccountManager:findWorldDesc(owid)
  if not worldInfo then
    local map = mapservice.mapInfoCache[owid] or mapservice.selfMapInfoList[owid]
    if map then
      worldInfo = CreateWorldDescFromMap(map)
    end
  end
  if worldInfo then
    standby1 = standby1 .. tostring(worldInfo.worldtype)
  else
    standby1 = standby1 .. "0"
  end
  return standby1
end

function RoomArchiveNewCtrl:CheckPersonalCloudCondtion(owid)
  if not owid then
    return false
  end
  local fromowid = owid
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo then
    if worldInfo.realowneruin == AccountManager:getUin() then
      return false
    end
    if worldInfo.fromowid > 0 then
      fromowid = worldInfo.fromowid
    end
  end
  if GetInst("RoomService"):CheckMapSupportQuickupRent(fromowid) then
    local map = mapservice.mapInfoCache[fromowid] or mapservice.selfMapInfoList[fromowid]
    if not map then
      return false
    end
    local state = GetMapDownloadBtnState(map)
    if not state then
      return false
    end
    local status = state.isWaiting and DOWNBTN_PAUSE_DOWNLOAD or state.buttontype
    if status == DOWNBTN_DOWNLOAD then
      return true
    end
  end
  return false
end

function RoomArchiveNewCtrl:ChangeListPage(index)
  if not ifNetworkStateOK() then
    self.view:ShowErrorFrame()
    return
  end
  self.lastSelected = -1
  local datas = self.model:GetPageData(index)
  if datas then
    self.view:SetCurPage(index, #datas)
    local data = datas[1]
    if data then
      self:RefreshArchiveBtns(data.thumbData.fromowid)
      GetInst("CreateRoomChoiceNew"):SetLabel(self.roomChoice, data.thumbData.label, 13)
      local node = self.archive:getChildAt(0)
      self.view:RefreshMap(node, data, 1)
      standReportEvent(self.define.sceneId, "CREAT_ROOM_CONTAINER", self.define.ReportTab[index], "click")
      standReportEvent(self.define.sceneId, self.define.ReportMap[index], "-", "view")
    end
  end
  if GetIsLocalMap() then
    self:ArchivelistClickSimulate()
  end
end

function RoomArchiveNewCtrl:ArchivelistArchiveListItemRenderer(comp, idx, obj)
  local datas = self:GetPageData()
  obj = tolua.cast(obj, "miniui.GComponent")
  self.view:RefreshMap(obj, datas[idx + 1], idx)
end

function RoomArchiveNewCtrl:GetPageData()
  local index = self.view:GetCurPage()
  local datas = self.model:GetPageData(index)
  return datas, index
end

function RoomArchiveNewCtrl:GetCurSelectData()
  local datas = self:GetPageData()
  local index = self:getCurSelected()
  return datas[index]
end

function RoomArchiveNewCtrl:ArchivelistTab1Click(obj, context)
  local index = obj:getCustomData()
  self:ChangeListPage(index)
end

function RoomArchiveNewCtrl:ArchivelistTab2Click(obj, context)
  local index = obj:getCustomData()
  self:ChangeListPage(index)
end

function RoomArchiveNewCtrl:ArchivelistTab3Click(obj, context)
  local index = obj:getCustomData()
  self:ChangeListPage(index)
end

function RoomArchiveNewCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):HideUI("RoomArchiveNewAutoGen")
  standReportEvent(self.define.sceneId, "CREAT_ROOM_CONTAINER", "Return", "click")
  if GetIsLocalMap() then
    if IsUIFrameShown("RoomFrame") then
      CloseRoomFrame()
    end
    MiniLobbyFrameCenterLocalMap_OnClick()
  end
end

function RoomArchiveNewCtrl:ArchivelistArchiveListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local selected = self.archive:getSelectedIndex()
  local datas, index = self:GetPageData()
  local data = datas[selected + 1]
  if data then
    self:RefreshArchiveBtns(data.thumbData.fromowid)
    GetInst("CreateRoomChoiceNew"):SetLabel(self.roomChoice, data.thumbData.label, 13)
    standReportEvent(self.define.sceneId, self.define.ReportMap[index], "SmallMapCard", "click", {
      cid = worldid,
      slot = selected + 1
    })
  end
end

function RoomArchiveNewCtrl:getCurSelected()
  if self.archive then
    return self.archive:getSelectedIndex() + 1
  end
  return -1
end

function RoomArchiveNewCtrl:RunGameClick(obj, context)
  local selected = self:getCurSelected() + 1
  if selected <= 0 then
    ShowGameTips(GetS(13), 3)
    return
  end
  local data = self:GetCurSelectData()
  if not data or not data.thumbData then
    ShowGameTips(GetS(137), 3)
    return
  end
  local param = GetInst("CreateRoomChoiceNew"):OrginizationParam(self.roomChoice)
  param.name = data.thumbData.name
  local fromowid = data.thumbData.fromowid
  if not fromowid or 0 == fromowid then
    fromowid = data.worldid
  end
  SetCreateRoomInfo(param)
  local reportParam = {
    sid = 13,
    cid = "CREAT_ROOM_CONTAINER",
    oid = "GameStart"
  }
  GetInst("lobbyInterface"):MapStatusBtnOnClick(obj, data.worldid, true, param, reportParam, data.thumbData.fromowid)
end

function RoomArchiveNewCtrl:ErrorRefresh(obj, context)
  local index = self.view:GetCurPage()
  self:ChangeListPage(3)
  self:ChangeListPage(index)
end

function RoomArchiveNewCtrl:ArchivelistClickSimulate()
  local datas, index = self:GetPageData()
  local archiveMapowid = GetArchiveMapowid()
  if archiveMapowid then
    self:RefreshArchiveBtns(archiveMapowid)
  end
  for i = 1, #datas do
    if archiveMapowid == datas[i].thumbData.fromowid then
      self.view.archiveList:setSelectedIndex(i - 1)
      return
    end
  end
end
