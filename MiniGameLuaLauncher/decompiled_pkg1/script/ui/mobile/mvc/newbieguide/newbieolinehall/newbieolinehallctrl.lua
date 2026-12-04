local NewbieOlineHallCtrl = Class("NewbieOlineHallCtrl", ClassList.UIBaseCtrl)

function NewbieOlineHallCtrl:Create(params)
  return ClassList.NewbieOlineHallCtrl.new(params)
end

function NewbieOlineHallCtrl:Init(params)
  self.super:Init(params)
  print("=======NewbieOlineHallCtrl:Init()=======")
  self.define.recommendMapShowNum = 3
  self.data = {}
  self.data.bolCreateMap = false
  self.DEF_INVALID_GID = -1
  self.requestGid = self.DEF_INVALID_GID
  self.define.NEWPLAYER_GUIDE_FINISH = "NEWPLAYER_GUIDE_FINISH"
  self.define.NEWPLAYER_GUIDE_MULTIPLAY = "NEWPLAYER_GUIDE_MULTIPLAY"
end

function NewbieOlineHallCtrl:Start()
  self:AddGameEvent()
end

function NewbieOlineHallCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:HandleEvent()
  end)
end

function NewbieOlineHallCtrl:Refresh()
  self.view:Refresh()
end

function NewbieOlineHallCtrl:HandleEvent()
  if not self.view.root:IsShown() then
    return
  end
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  if "GE_WORLD_CHANGE" == arg1 then
    local ge = GameEventQue:getCurEvent()
    local mapInfo = self.model:GetMapInfo()
    local fromowid = ge.body.worldchange.fromowid
    local owid = ge.body.worldchange.owid
    if mapInfo and fromowid and fromowid == mapInfo.owid then
      self:RefreshDownloadState(mapInfo)
    end
  end
end

function NewbieOlineHallCtrl:RefreshDownloadState(mapInfo, isFirst)
  local state = GetMapDownloadBtnState(mapInfo)
  local buttontype = state.buttontype
  if buttontype == DOWNBTN_ENTERWORLD and self.data.bolCreateMap == false then
    self:CreateMap()
  end
end

function NewbieOlineHallCtrl:ShowCompleteGuideView()
  self.view:ShowOnlineHallCompleteGuide()
  self.view:CloseOnlineHallReommendMap()
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() == false then
    local time = 5
    threadpool:work(function()
      while 0 < time do
        self.view:RefreshCompleteDialogTime(time)
        time = time - 1
        threadpool:wait(1)
      end
      self:CompleteGuideCloseView_OnClick()
    end)
  end
  self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_FINISH, "Finish", "view")
  self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_FINISH, "Continue", "view")
end

function NewbieOlineHallCtrl:CheckShowOnlineHallView()
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() == false then
    self:CloseRecommendMapView()
  end
  local goPlaying = self.model:GetGoPlayingFlag()
  print("ShowRecommendMapView goPlaying", goPlaying)
  if goPlaying then
    self:CheckCompleteGuide()
  else
    self:ShowRecommendMapView()
  end
end

function NewbieOlineHallCtrl:ShowRecommendMapView()
  self.view:CloseOnlineHallReommendMap()
  self.view:CloseOnlineHallCompleteGuide()
  self.view:ShowCloseBtView(false)
  self.model:SetEnterRoomRequesting(false)
  self.view:RefreshRecommendView({})
  self:RequestMapList()
  self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_MULTIPLAY, "Change", "view")
end

function NewbieOlineHallCtrl:CloseRecommendMapView()
  self.view:CloseOnlineHallReommendMap()
  self.model:SetGoPlayingFlag(true)
end

function NewbieOlineHallCtrl:OnlineHallReommendMapIsShow()
  return self.view:OnlineHallReommendMapIsShow()
end

function NewbieOlineHallCtrl:CheckCompleteGuide()
  if self.model:GetGoPlayingFlag() then
    self:ShowCompleteGuideView()
  end
end

function NewbieOlineHallCtrl:Reset()
  self.super:Reset()
  self.view:HideAll()
end

function NewbieOlineHallCtrl:Refresh(params)
  self.super:Refresh(params)
  self.view:Refresh()
end

function NewbieOlineHallCtrl:RequestMapData()
end

function NewbieOlineHallCtrl:CloseRecommendView_OnClick()
  self:ShowCompleteGuideView()
  self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_MULTIPLAY, "Close", "click")
  self:SetGuideFinish()
end

function NewbieOlineHallCtrl:OnlineHallChangeRooms_OnClick()
  self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_MULTIPLAY, "Change", "click")
  if not self.model:GetChangeRequesting() then
    self.model:SetChangeRequesting(true)
    self:RequestMapList()
    return
  end
  ShowGameTipsWithoutFilter(GetS(3306), 3)
end

function NewbieOlineHallCtrl:RecommendMapPlay_Click()
  local mapIdDesc = this:GetClientString()
  local mapId = 0
  if mapIdDesc and type(mapIdDesc) == "string" then
    mapId = tonumber(mapIdDesc) or 0
  end
  if 0 < mapId then
    local canRequest = not self.model:GetEnterRoomRequesting()
    if canRequest then
      self.model:SetEnterRoomRequesting(true)
      local standData = {slot = "", cid = ""}
      local index, mapDatas = self.model:GetMapDataByMapId(mapId)
      standData.slot = tostring(index)
      if mapId and mapId then
        standData.cid = mapIdDesc
      end
      self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_MULTIPLAY, "PlayThis", "click", standData)
      self.model:SetCurEnterRoomMapId(mapId)
      self.model:SetChangeRequesting(true)
      self:TryMatchJoin(mapId)
      return
    end
    ShowGameTipsWithoutFilter(GetS(3306), 3)
  else
    ShowGameTips(GetS(26000), 3)
    self:ResetPlayRequesting()
  end
end

function NewbieOlineHallCtrl:ResetPlayRequesting()
  ShowLoadLoopFrame(false, "NewbieOlineHallCtrl:ResetPlayRequesting")
  self.model:SetChangeRequesting(false)
  self.model:SetEnterRoomRequesting(false)
  self.view:ShowCloseBtView(true)
  self.model:SetCurEnterRoomMapId(0)
  self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_MULTIPLAY, "Close", "view")
end

function NewbieOlineHallCtrl:TryMatchJoin(mapId)
  if mapId and 0 < mapId then
    local owid = mapId
    local ex = {
      mapwid = owid,
      filterMapwid = 0,
      filterHostId = 0,
      roomTypeCondition = {
        AllRoomManager.RoomType.CloudServer,
        AllRoomManager.RoomType.QuickupCloudServer
      },
      reportGameJoinParam = {
        sceneid = "3901",
        cardid = self.define.NEWPLAYER_GUIDE_MULTIPLAY,
        "PlayThis"
      },
      useAiAPI = true,
      loadingType = 1,
      callback = function(success)
        if not success then
          ReqMapInfo({mapId}, RespMapInfoByMapID, GetS(26000))
        else
          self:CloseRecommendMapView()
        end
      end
    }
    GetInst("UIManager"):Open("RoomMatch", ex)
  end
end

function NewbieOlineHallCtrl:SetMapInfo(map)
  self.model:SetMapInfo(map)
end

function RespMapInfoByMapID(maps, tips)
  if maps and 0 < #maps then
    local map = maps[1]
    GetInst("UIManager"):GetCtrl("NewbieOlineHall"):SetMapInfo(map)
    if map.open == 2 then
      ShowGameTips(tips)
      GetInst("UIManager"):GetCtrl("NewbieOlineHall"):ResetPlayRequesting()
    else
      DownloadMap(map, {})
    end
  else
    ShowGameTips(tips)
    GetInst("UIManager"):GetCtrl("NewbieOlineHall"):ResetPlayRequesting()
  end
end

function NewbieOlineHallCtrl:CompleteGuideCloseView_OnClick()
  self.view:CloseOnlineHallCompleteGuide()
  self:UnRegisterEvent("GE_WORLD_CHANGE")
  self:DelAllGuide()
  self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_FINISH, "Continue", "click")
  self:SetGuideFinish()
  self:CompleteGuide_OpenNoviceTask()
end

function NewbieOlineHallCtrl:CloseView_OpenNoviceTask()
  self:CompleteGuideCloseView_OnClick()
  RoomFrameBackBtn_OnClick()
end

function NewbieOlineHallCtrl:CompleteGuide_OnHide()
  if NewbieGuideManager and NewbieGuideManager:IsNewSwitch() then
    return
  end
  self:CompleteGuide_OpenNoviceTask()
end

function NewbieOlineHallCtrl:DelAllGuide()
  GetInst("UIManager"):Close("NewbieOlineHall")
  GetInst("UIManager"):resetPathLoadState("NewbieOlineHall")
  GetInst("UIManager"):DelCtrl("NewbieOlineHall")
end

function NewbieOlineHallCtrl:SetGuideFinish()
  if NewbieGuideManager then
    NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_FLAG_GO_HALL, true)
    NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_FLAG_GO_HALL)
  end
end

function NewbieOlineHallCtrl:ReportOnlineHallStandData(cId, oID, evCode, evTable)
  standReportEvent("3901", cId, oID, evCode, evTable)
end

function NewbieOlineHallCtrl:CompleteGuide_OpenNoviceTask()
  threadpool:work(function()
    threadpool:wait(0.1)
    GetInst("UserTaskInterface"):UserTaskReFresh(true)
  end)
end

function NewbieOlineHallCtrl:GenRequestGid()
  self.requestGid = tostring(gen_gid())
  return self.requestGid
end

function NewbieOlineHallCtrl:MatchRequestGid(value)
  return self.requestGid == value
end

function NewbieOlineHallCtrl:RequestMapList()
  local gameLabel = math.random(8)
  local genid = self:GenRequestGid()
  threadpool:work(function()
    local mapRooms = GetInst("RoomService"):GetHotSimpleMaps(gameLabel, 0, 0)
    self:ResponseMapRooms(mapRooms, genid)
  end)
end

function NewbieOlineHallCtrl:ResponseMapRooms(mapRooms, requestGid)
  if self:MatchRequestGid(requestGid) then
    if 0 < #mapRooms then
      self.view:ShowOnlineHallReommendMap()
      self.model:SetChangeRequesting(false)
      self.model:ParseMapData(mapRooms)
      local mapDatas = self.model:GetMapDatas()
      self.view:RefreshRecommendView(mapDatas)
      local index = 1
      local standData = {slot = "", cid = ""}
      for key, value in pairs(mapRooms) do
        if key and value then
          standData.slot = tostring(index)
          standData.cid = tostring(value.id)
          self:ReportOnlineHallStandData(self.define.NEWPLAYER_GUIDE_MULTIPLAY, "PlayThis", "view", standData)
        end
        index = index + 1
      end
    elseif self.model:GetChangeRequesting() == false then
      self:CloseRecommendMapView()
      self:CheckCompleteGuide()
    end
  end
end

function NewbieOlineHallCtrl:IsDownloadFile(path)
  if gFunc_isStdioFileExist(path) then
    return true
  end
  return false
end

function NewbieOlineHallCtrl:CreateMap()
  local mapInfo = self.model:GetMapInfo()
  if mapInfo then
    self.data.bolCreateMap = true
    local state = GetMapDownloadBtnState(mapInfo)
    if state.buttontype == DOWNBTN_ENTERWORLD then
      local worldInfo = AccountManager:findWorldDesc(mapInfo.owid)
      local standby1 = ""
      if worldInfo.realowneruin == AccountManager:getUin() then
        standby1 = "1"
      else
        standby1 = "2"
      end
      standby1 = standby1 .. "1"
      standby1 = standby1 .. tostring(worldInfo.worldtype)
      CreateRoomFrameSetStartGameBtn_OnClick(mapInfo.owid, {
        maxPeople = 6,
        authority = 6,
        style = 0,
        password = "",
        name = mapInfo.name,
        backUp = false,
        directOpenRoom = true
      })
      self:CloseRecommendMapView()
    end
  end
end
