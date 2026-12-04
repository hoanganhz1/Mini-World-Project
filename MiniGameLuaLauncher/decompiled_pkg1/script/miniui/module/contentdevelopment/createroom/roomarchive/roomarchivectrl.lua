local RoomArchiveCtrl = Class("RoomArchiveCtrl", ClassList.UIBaseCtrl)

function RoomArchiveCtrl:Create(param)
  return ClassList.RoomArchiveCtrl.new(param)
end

function RoomArchiveCtrl:Init(param)
  self.define.mapType = {
    DownLoad = 1,
    My = 2,
    History = 3
  }
  self.define.ReportTab = {
    "DownloadTab",
    "MyTab",
    "RecentTab"
  }
  self.define.ReportMap = {
    "DOWNLOAD_MAP",
    "MY_MAP",
    "RECENT_MAP"
  }
end

function RoomArchiveCtrl:Start()
  self.view:InitList()
  self.archive = self.view.archiveList
  self.roomChoice = self.view.roomChoice
  self.runGameBt = self.view.runGameBt
  self:AddGameEvent()
  self.lastSelected = -1
  GetInst("CreateRoomChoice"):InitCallBacks(self.roomChoice, 13)
end

function RoomArchiveCtrl:AddGameEvent()
  self.worldChangeCallBack = SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:FGUIHandleEvent(GameEventType.WorldChange)
  end)
end

function RoomArchiveCtrl:Refresh()
  self.lastSelected = -1
  self.model:RefreshData()
  GetInst("lobbyDataManager"):RequestMapArchiveInfo(function(ret_data, noRefresh)
    local index = self.view:GetCurPage()
    if index == self.define.mapType.My then
      self:ChangeListPage(index)
    end
  end)
  GetInst("lobbyDataManager"):GetHistoryArchiveMapListData(function(ret_data, noRefresh)
    self.model:SetPageData(self.define.mapType.History, ret_data)
    local index = self.view:GetCurPage()
    if index == self.define.mapType.History then
      self:ChangeListPage(index)
    end
  end)
  local from = self.model:GetIncomingParam().from
  local index = self.define.mapType.DownLoad
  if from == "ConnectLost" then
    index = self.define.mapType.History
  end
  GetInst("CreateRoomChoice"):InitParam(self.roomChoice)
  self:ChangeListPage(index)
  standReportEvent(13, "CREAT_ROOM_CONTAINER", "-", "view")
  standReportEvent(13, "CREAT_ROOM_CONTAINER", "Return", "view")
  standReportEvent(13, "CREAT_ROOM_CONTAINER", "DownLoadRab", "view")
  standReportEvent(13, "CREAT_ROOM_CONTAINER", "MyTab", "view")
  standReportEvent(13, "CREAT_ROOM_CONTAINER", "RecentTab", "view")
  standReportEvent(13, "CREAT_ROOM_CONTAINER", "GameStart", "view")
  GetInst("CreateRoomChoice"):ViewReport(13)
  getglobal("RoomMapTypeRoomBox"):setWheelDeal(false)
  if GetIsLocalMap() then
    self:ArchivelistClickSimulate()
  end
end

function RoomArchiveCtrl:Reset()
  getglobal("RoomMapTypeRoomBox"):setWheelDeal(true)
end

function RoomArchiveCtrl:FGUIHandleEvent(eventName)
  if eventName == "GE_WORLD_CHANGE" then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("RoomArchive")
    local ge = GameEventQue:getCurEvent()
    local owid = ge.body.worldchange.fromowid
    if ctrl then
      local data = ctrl:GetCurSelectData()
      if data and data.thumbData and data.thumbData.fromowid == owid then
        ctrl.view:RefreshBt(owid)
      end
    end
  end
end

function RoomArchiveCtrl:RefreshArchiveBtns(fromowid)
  self.view:RefreshBt(fromowid)
  local noBackAndPassWord = false
  GetInst("CreateRoomChoice"):SetNoBackAndPassWord(self.roomChoice, noBackAndPassWord)
end

function RoomArchiveCtrl:ChangeListPage(index)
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
      local node = self.archive:getChildAt(0)
      self.view:RefreshMap(node, data, 1)
      standReportEvent(13, "CREAT_ROOM_CONTAINER", self.define.ReportTab[index], "click")
      standReportEvent(13, self.define.ReportMap[index], "-", "view")
    end
  end
  if GetIsLocalMap() then
    self:ArchivelistClickSimulate()
  end
end

function RoomArchiveCtrl:ArchivelistArchiveListItemRenderer(comp, idx, obj)
  local datas = self:GetPageData()
  obj = tolua.cast(obj, "miniui.GComponent")
  self.view:RefreshMap(obj, datas[idx + 1], idx)
end

function RoomArchiveCtrl:GetPageData()
  local index = self.view:GetCurPage()
  local datas = self.model:GetPageData(index)
  return datas, index
end

function RoomArchiveCtrl:GetCurSelectData()
  local datas = self:GetPageData()
  local index = self:getCurSelected()
  return datas[index]
end

function RoomArchiveCtrl:ArchivelistTab1Click(obj, context)
  local index = obj:getCustomData()
  self:ChangeListPage(index)
end

function RoomArchiveCtrl:ArchivelistTab2Click(obj, context)
  local index = obj:getCustomData()
  self:ChangeListPage(index)
end

function RoomArchiveCtrl:ArchivelistTab3Click(obj, context)
  local index = obj:getCustomData()
  self:ChangeListPage(index)
end

function RoomArchiveCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):HideUI("RoomArchiveAutoGen")
  standReportEvent(13, "CREAT_ROOM_CONTAINER", "Return", "click")
  if GetIsLocalMap() then
    if IsUIFrameShown("RoomFrame") then
      CloseRoomFrame()
    end
    MiniLobbyFrameCenterLocalMap_OnClick()
  end
end

function RoomArchiveCtrl:ArchivelistArchiveListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local selected = self.archive:getSelectedIndex()
  local datas, index = self:GetPageData()
  local data = datas[selected + 1]
  if data then
    self:RefreshArchiveBtns(data.thumbData.fromowid)
    standReportEvent(13, self.define.ReportMap[index], "SmallMapCard", "click", {
      cid = worldid,
      slot = selected + 1
    })
  end
end

function RoomArchiveCtrl:getCurSelected()
  if self.archive then
    return self.archive:getSelectedIndex() + 1
  end
  return -1
end

function RoomArchiveCtrl:ArchivelistClickSimulate()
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

function RoomArchiveCtrl:RunGameClick(obj, context)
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
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and getglobal("RoomFrame"):IsShown() then
    GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Multi_to_MultiGame)
  end
  local param = GetInst("CreateRoomChoice"):OrginizationParam(self.roomChoice)
  param.name = data.thumbData.name
  SetCreateRoomInfo(param)
  GetInst("lobbyInterface"):MapStatusBtnOnClick(obj, data.worldid, true, param, {
    sid = 13,
    cid = "CREAT_ROOM_CONTAINER"
  }, data.thumbData.fromowid)
end

function RoomArchiveCtrl:ErrorRefresh(obj, context)
  local index = self.view:GetCurPage()
  self:ChangeListPage(3)
  self:ChangeListPage(index)
  GetInst("lobbyDataManager"):GetHistoryArchiveMapListData(function(ret_data, noRefresh)
    self.model:SetPageData(self.define.mapType.History, ret_data)
    local index = self.view:GetCurPage()
    if index == self.define.mapType.History then
      self:ChangeListPage(index)
    end
  end)
end
