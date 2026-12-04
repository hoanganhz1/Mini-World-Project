local RoomDetailCtrl = Class("RoomDetailCtrl", ClassList.UIBaseCtrl)

function RoomDetailCtrl:Create(param)
  return ClassList.RoomDetailCtrl.new(param)
end

function RoomDetailCtrl:Init(param)
  self.super:Init(param)
  self.define.clickInterval = 2
  self.mapNameClickTime = 0
  self.define.sceneID = 6604
end

function RoomDetailCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function RoomDetailCtrl:Refresh()
  self.super:Refresh()
  self:RefreshUI()
end

function RoomDetailCtrl:RefreshUI()
  local param = self.model:GetIncomingParam() or {}
  local srcData = param.srcData
  if not srcData then
    MiniLog("LwtaoP RoomDetail srcData is nil")
    return
  end
  self.view:SetThumbnail(srcData.thumbnail, param.isRecentlyOpen, param.itemData)
  self.view:SetRoomName(srcData.roomName)
  self.view:SetHostHead(srcData.hostUin, srcData.hostHead)
  self.view:SetRoomHostName(srcData.hostName)
  self.view:SetIsHasKey(srcData.hasPwd)
  self.view:SetMapPlayingCount(srcData.playerNum, srcData.roomCap)
  if param.map then
    local curmap = param.map
    self.view:SetMapName(curmap and curmap.name or "")
  end
  standReportEvent(self.define.sceneID, "MAP_ROOM_DETAIL", "-", "view")
end

function RoomDetailCtrl:Reset()
  self.super:Reset()
end

function RoomDetailCtrl:FGUIHandleEvent(eventName)
end

function RoomDetailCtrl:Btn_closeClick(obj, context)
  standReportEvent(self.define.sceneID, "MAP_ROOM_DETAIL", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("RoomDetailAutoGen")
end

function RoomDetailCtrl:Rtx_mapNameClick(obj, context)
  if self.mapNameClickTime + self.define.clickInterval > os.time() then
    return
  end
  self.mapNameClickTime = os.time()
  standReportEvent(self.define.sceneID, "MAP_ROOM_DETAIL", "Template", "click")
  local data = self.model:GetIncomingParam()
  if data and type(data) == "table" and data.mapowid then
    local rptInfo = copy_table(data.rptInfo or {})
    rptInfo.RptCompID = "MapName"
    GetInst("GameHallToolInterface"):CommonMapCardClickCall(data.mapowid, rptInfo)
  end
end

function RoomDetailCtrl:Btn_joinRoomClick(obj, context)
  local data = self.model:GetIncomingParam()
  if data and type(data) == "table" then
    if type(data.itemData) == "table" and data.isRecentlyOpen then
      local itemData = data.itemData
      local roomInfo = itemData.roomInfo
      local norRoomShow = roomInfo and roomInfo.create_time and itemData.createTime and tostring(roomInfo.create_time) == tostring(itemData.createTime)
      if not norRoomShow then
        ShowGameTips(GetS(55449))
        return
      end
    end
    local rptInfo = copy_table(data.rptInfo or {})
    rptInfo.RptCompID = "RoomCard"
    local joinInsertTb = {
      sceneid = rptInfo.RptSceneID,
      cardid = rptInfo.RptCardID,
      compid = rptInfo.RptCompID,
      trace_id = rptInfo.RptTraceId,
      requestid = rptInfo.RptRequestID,
      alg_inter = rptInfo.alg_inter
    }
    InsertStandReportGameJoinParamArg(joinInsertTb)
    GetInst("GameHallToolInterface"):CommonRoomJoinClickCall(data.roomID, rptInfo)
    standReportEvent(self.define.sceneID, "MAP_ROOM_DETAIL", "JoinRoom", "click", {})
  end
end

function RoomDetailCtrl:reportEvent(view, copm, event, extend)
  extend = extend or {}
  standReportEvent(48, view, copm, event, extend)
end
