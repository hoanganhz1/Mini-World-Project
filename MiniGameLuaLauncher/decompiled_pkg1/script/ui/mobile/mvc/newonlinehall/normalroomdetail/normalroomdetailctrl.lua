local NormalRoomDetailCtrl = Class("NormalRoomDetailCtrl", ClassList.UIBaseCtrl)

function NormalRoomDetailCtrl:Create(param)
  return ClassList.NormalRoomDetailCtrl.new(param)
end

function NormalRoomDetailCtrl:Init(param)
  self.define.ReportMain = "11"
  self.define.ReportCID = "MINI_MLMAP_INTRO_1"
  self.define.ReportFunc = self:FuncHandler(self, NormalRoomDetailCtrl.ReportEvent)
end

function NormalRoomDetailCtrl:Start()
end

function NormalRoomDetailCtrl:Refresh()
  if not self.model:CheckIncomingParam() then
    self:CloseSelfFrame()
    return
  end
  self:ReportEvent("-", "view")
  self:ReportEvent("Close", "view")
  self:ReportEvent("MapCollect", "view")
  self:ReportEvent("Maplookup", "view")
  self:ReportEvent("JoinButton", "view")
  self.view:UpdateView(self.model:GetRoomDesc())
  self.view.root:AddLevelRecursive()
end

function NormalRoomDetailCtrl:Reset()
  self.view:Reset()
  self.model:Reset()
end

function NormalRoomDetailCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function NormalRoomDetailCtrl:CloseSelfFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function NormalRoomDetailCtrl:GotoMapBtn_OnClick()
  Log("GotoMapBtn_OnClick:")
  local map_type = self.model:GetRoomDesc().map_type
  if map_type then
    Log("map_type = " .. map_type)
    ShowMiniWorksMapDetailByMapID(map_type)
    self:ReportEvent("Maplookup", "click")
    self:CloseSelfFrame()
  end
end

function NormalRoomDetailCtrl:JoinGameBtn_OnClick()
  Log("JoinGameBtn_OnClick:")
  self:ReportEvent("JoinButton", "click")
  local roomDesc = self.model:GetRoomDesc()
  local rdReport = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
  if roomDesc then
    if roomDesc.lastPing then
      local pingms = roomDesc.lastPing
      if pingms and 400 <= pingms or pingms <= 0 then
        ShowGameTips(GetS(25840))
      end
    end
    local_SetCurZBInfo(tostring(rdReport.cid or 0))
    GetInst("RoomService"):EnterRoomByDesc(self:GetReportSlot(), false, roomDesc)
  end
  EnterMapReport = {
    sceneid = self:GetReportSID(),
    cardid = self:GetReportCID(),
    compid = "JoinButton",
    slot = self:GetReportSlot(),
    cid = tostring(rdReport.cid or 0),
    standby1 = rdReport.standby1
  }
  InsertStandReportGameJoinParamArg({
    sceneid = self:GetReportSID(),
    cardid = self:GetReportCID(),
    compid = "JoinButton",
    slot = self:GetReportSlot(),
    standby1 = rdReport.standby1,
    trace_id = self.model:GetReportTraceid()
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam(self:GetReportSID(), self:GetReportCID(), "JoinButton", self.model:GetReportTraceid())
  if rdReport.cid then
    GetInst("ReportGameDataManager"):SetCId(rdReport.cid)
  end
  GetInst("ReportGameDataManager"):SetJoinSlot(self:GetReportSlot())
  self:ReportEvent("JoinButton", "click")
end

function NormalRoomDetailCtrl:ReportBtn_OnClick()
  Log("ReportBtn_OnClick:")
  self:ReportEvent("MapReport", "click")
  local roomDesc = self.model:GetRoomDesc()
  if not roomDesc then
    return
  end
  if not roomDesc.isServer then
    local title1 = GetS(10517)
    local title2 = "#c1ec832" .. GetS(10569)
    local title = title1 .. title2
    InformControl:AddInformInfo(106, roomDesc.owneruin, nil, roomDesc.map_type, title):Enqueue()
  end
  InformControl:NewInformInfoBuilder():SetTid(101):SetOpUin(roomDesc.map_type % 4294967296):SetWid(roomDesc.map_type):Enqueue()
end

function NormalRoomDetailCtrl:CollocBtn_OnClick()
  Log("CollocBtn_OnClick:")
  self:ReportEvent("MapCollect", "click")
  local roomDesc = self.model:GetRoomDesc()
  local AccountData = AccountManager:getAccountData()
  if AccountData ~= nil and roomDesc ~= nil then
    local roomOwid = roomDesc.owneruin
    local handSwitch = AccountData:isCollectUin(roomOwid)
    if handSwitch then
      AccountData:delCollectUin(roomOwid)
    else
      AccountData:addCollectUin(roomOwid)
    end
    if AccountData:isCollectUin(roomOwid) then
      ShowGameTips(GetS(499), 3)
    else
      ShowGameTips(GetS(498), 3)
    end
    self.view:UpdateCollocBtnState(roomDesc)
  end
end

function NormalRoomDetailCtrl:CloseBtn_OnClick()
  Log("CloseBtn_OnClick:")
  self:ReportEvent("Close", "click")
  self:CloseSelfFrame()
end

function NormalRoomDetailCtrl:CloseFrame_OnClick()
  Log("CloseFrame_OnClick:")
  self:ReportEvent("MarginClick", "click")
  self:CloseSelfFrame()
end

function NormalRoomDetailCtrl:GetReportSID()
  return self.define.ReportMain
end

function NormalRoomDetailCtrl:GetReportCID()
  return self.define.ReportCID
end

function NormalRoomDetailCtrl:GetReportSlot()
  return self.model:GetReportSlot()
end

function NormalRoomDetailCtrl:GetReportEventTb()
  local roomDesc = self.model:GetRoomDesc()
  local rdReport = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
  return {
    cid = rdReport.cid or "0"
  }
end

function NormalRoomDetailCtrl:ReportEvent(oID, event, evtTab)
  local sID = self:GetReportSID()
  local cID = self:GetReportCID()
  local eventTb = evtTab or self:GetReportEventTb()
  eventTb.trace_id = self.model:GetReportTraceid()
  standReportEvent(sID, cID, oID, event, eventTb)
end
