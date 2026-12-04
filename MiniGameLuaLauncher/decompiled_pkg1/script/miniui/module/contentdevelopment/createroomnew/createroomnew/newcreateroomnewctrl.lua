local NewCreateRoomNewCtrl = Class("NewCreateRoomNewCtrl", ClassList.UIBaseCtrl)

function NewCreateRoomNewCtrl:Create(param)
  return ClassList.NewCreateRoomNewCtrl.new(param)
end

function NewCreateRoomNewCtrl:Init(param)
  self.define.appendReportInfo = param.appendReportInfo
end

function NewCreateRoomNewCtrl:Start()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(5000)
  self.view.root:center(true)
  self.view.root:makeFullScreen()
  self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function NewCreateRoomNewCtrl:Refresh()
  local worldInfo = self.model:GetWorldInfo()
  self.view:RefreshView(worldInfo, self.model:GetMapInfo())
  standReportEvent(1302, "ROOM_LIST_CREAT_ROOM", "-", "view")
  standReportEvent(1302, "ROOM_LIST_CREAT_ROOM", "Close", "view")
  standReportEvent(1302, "ROOM_SETTINGS", "Close", "view")
  GetInst("CreateRoomChoiceNew"):ViewReport(1302)
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
end

function NewCreateRoomNewCtrl:Reset()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function NewCreateRoomNewCtrl:FGUIHandleEvent(eventName)
end

function NewCreateRoomNewCtrl:CloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("NewCreateRoomNewAutoGen")
  standReportEvent(1302, "ROOM_LIST_CREAT_ROOM", "Close", "click")
end

function NewCreateRoomNewCtrl:StartClick(obj, context)
  local param = self.view:GetParam()
  local worldInfo = self.model:GetWorldInfo()
  if not worldInfo then
    return
  end
  local standby1 = ""
  local mapOwn
  if worldInfo.realowneruin == AccountManager:getUin() then
    standby1 = "1"
    mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().myMap
  else
    standby1 = "2"
    mapOwn = GetInst("ReportGameDataManager"):GetGameMapOwnDefine().otherMap
  end
  standby1 = standby1 .. "2"
  GetInst("RoomService"):AsynReqMapPlayerCount({
    worldInfo.worldid
  }, {outtime = 2})
  local appendReportInfo = self.model:GetIncomingParam().AppendReportInfo
  standby1 = standby1 .. tostring(worldInfo.worldtype)
  standReportGameOpenParam = {
    standby1 = standby1,
    sceneid = 1302,
    cardid = "ROOM_SETTINGS",
    compid = "GameStart",
    trace_id = self.define.appendReportInfo and self.define.appendReportInfo.trace_id,
    alg_inter = self.define.appendReportInfo and self.define.appendReportInfo.alg_inter,
    slot = appendReportInfo and appendReportInfo.slot or nil
  }
  local alg_inter
  if self.define.appendReportInfo and self.define.appendReportInfo.alg_inter then
    alg_inter = self.define.appendReportInfo.alg_inter
  end
  GetInst("ReportGameDataManager"):NewGameLoadParam("1302", "ROOM_SETTINGS", "GameStart", nil, alg_inter)
  GetInst("ReportGameDataManager"):SetGameMapOwn(mapOwn)
  GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().onlineMode)
  GetInst("ReportGameDataManager"):SetGameMapMode(worldInfo.worldtype)
  if appendReportInfo and appendReportInfo.slot then
    GetInst("ReportGameDataManager"):SetJoinSlot(appendReportInfo.slot)
  end
  local fromowid = worldInfo.fromowid
  if fromowid == 0 then
    fromowid = worldInfo.worldid
  end
  local label = worldInfo.gameLabel ~= 0 and worldInfo.gameLabel or GetLabel2Owtype(worldInfo.worldtype)
  local worldtype = worldInfo.worldtype
  threadpool:work(function()
    SetCreateRoomInfo(param)
    standReportEvent(1302, "ROOM_SETTINGS", "GameStart", "click", {
      cid = fromowid,
      standby1 = standby1,
      alg_inter = self.define.appendReportInfo and self.define.appendReportInfo.alg_inter
    })
    CreateRoomFrameSetStartGameBtn_OnClick(worldInfo.worldid, param, true)
    self:CloseClick()
  end)
end
