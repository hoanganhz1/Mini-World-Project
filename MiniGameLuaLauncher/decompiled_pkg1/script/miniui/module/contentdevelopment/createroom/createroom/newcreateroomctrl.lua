local NewCreateRoomCtrl = Class("NewCreateRoomCtrl", ClassList.UIBaseCtrl)

function NewCreateRoomCtrl:Create(param)
  return ClassList.NewCreateRoomCtrl.new(param)
end

function NewCreateRoomCtrl:Init(param)
  self.define.sceneid = param.sceneid
end

function NewCreateRoomCtrl:Start()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(5000)
  self.view.root:center(true)
end

function NewCreateRoomCtrl:Refresh()
  local worldInfo = self.model:GetWorldInfo()
  self.view:RefreshView(worldInfo, self.model:GetMapInfo())
  standReportEvent(self.define.sceneid, "ROOM_LIST_CREAT_ROOM", "-", "view")
  standReportEvent(self.define.sceneid, "ROOM_LIST_CREAT_ROOM", "Close", "view")
  standReportEvent(self.define.sceneid, "ROOM_SETTINGS", "Close", "view")
  GetInst("CreateRoomChoice"):ViewReport(self.define.sceneid)
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
end

function NewCreateRoomCtrl:Reset()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function NewCreateRoomCtrl:FGUIHandleEvent(eventName)
end

function NewCreateRoomCtrl:CloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("NewCreateRoomAutoGen")
  standReportEvent(self.define.sceneid, "ROOM_LIST_CREAT_ROOM", "Close", "click")
  if obj then
    CreateRoomInviteFriendMgr:clearAllCacheInfo()
  end
end

function NewCreateRoomCtrl:StartClick(obj, context)
  local param = self.view:GetParam()
  local worldInfo = self.model:GetWorldInfo()
  local mapInfo = self.model:GetMapInfo()
  if not worldInfo and not mapInfo then
    return
  end
  local standby1 = ""
  standby1 = tostring(isMapOwner(worldInfo or mapInfo))
  standby1 = standby1 .. "2"
  standby1 = standby1 .. tostring(getMapWorldType(worldInfo or mapInfo))
  InsertStandReportGameOpenParamArg({
    standby1 = standby1,
    sceneid = self.define.sceneid,
    cardid = "ROOM_SETTINGS",
    compid = "GameStart"
  })
  GetInst("ReportGameDataManager"):NewGameLoadParam(self.define.sceneid, "ROOM_SETTINGS", "GameStart")
  local owid
  local label = 0
  if worldInfo then
    owid = worldInfo.fromowid
    if owid == 0 then
      owid = worldInfo.worldid
    end
    label = worldInfo.gameLabel
  elseif mapInfo then
    owid = mapInfo.owid
    label = mapInfo.label
    if label == 0 then
      label = GetLabel2Owtype(mapInfo.worldtype)
    end
  end
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and getglobal("RoomFrame"):IsShown() then
    GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Multi_to_MultiGame)
  end
  SetCreateRoomInfo(param)
  standReportEvent(self.define.sceneid, "ROOM_SETTINGS", "GameStart", "click", {cid = owid, standby1 = standby1})
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.MultiGame_OnEnterMap, owid)
  threadpool:work(function()
    local openFrom = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
    if IsUIFrameShown("lobbyMapArchiveList") and openFrom and openFrom:isMyMapList() or not IsCreateCloudRoom(label) then
      SetMiniWorksOneKeyEnterRoomState(-1)
      CreateRoomFrameSetStartGameBtn_OnClick(owid, param, true)
      return
    end
    if not ClientCurGame:isInGame() and IsCreateCloudRoom(label) then
      if CreateRoomForAllCloud(owid, param, true) then
      end
    else
      if IsUIFrameShown("lobbyMapArchiveList") then
        SetMiniWorksOneKeyEnterRoomState(-1)
      end
      CreateRoomFrameSetStartGameBtn_OnClick(owid, param, true)
    end
  end)
end
