local RecentlyPlayedCtrl = Class("RecentlyPlayedCtrl", ClassList.UIBaseCtrl)

function RecentlyPlayedCtrl:Create(param)
  return ClassList.RecentlyPlayedCtrl.new(param)
end

function RecentlyPlayedCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function RecentlyPlayedCtrl:Init(param)
  self.super:Init(param)
  self.define.page_mode = {
    recently = 0,
    server = 1,
    littleGame = 2
  }
  self.pageMode = self.define.page_mode.recently
  self.isSwitchTabRefreshData = true
  self.define.RptCardID = "recent"
end

function RecentlyPlayedCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.Def_Rpt_SceneID = "66"
  self:StandbyReport("GAME_RECENT_CONTAINER", "-", "view")
  GetInst("RecentlyDataManager"):ReqHistoryData(function()
    self:SwitchPageMode(self.define.page_mode.recently, true)
  end)
end

function RecentlyPlayedCtrl:Reset()
end

function RecentlyPlayedCtrl:ShowListItems(pageMode)
  if tolua.isnull(self.view.root) then
    return
  end
  if self.pageMode ~= pageMode then
    return
  end
  local hnum = self.model:GetShowTabDataSize()
  self.view:SetPageMode(self.pageMode, hnum)
end

function RecentlyPlayedCtrl:ReturnBtnClick()
  GetInst("MiniUIManager"):CloseUI("RecentlyPlayedAutoGen")
end

function RecentlyPlayedCtrl:RecentBtnClick()
  self:StandbyReport("GAME_RECENT_CONTAINER", "HistoryTab", "click")
  self:SwitchPageMode(self.define.page_mode.recently)
  self:StandbyReport("GAME_RECENT_HISTORY", "-", "view")
end

function RecentlyPlayedCtrl:ServerBtnClick()
  self:StandbyReport("GAME_RECENT_CONTAINER", "ServerTab", "click")
  self:SwitchPageMode(self.define.page_mode.server)
  self:StandbyReport("GAME_RECENT_SERVER", "-", "view")
end

function RecentlyPlayedCtrl:GameBtnClick(obj, context)
  self:StandbyReport("GAME_RECENT_CONTAINER", "SmallgameTab", "click")
  self:SwitchPageMode(self.define.page_mode.littleGame)
  self:StandbyReport("GAME_RECENT_SMALLGAME", "-", "view")
end

function RecentlyPlayedCtrl:MapListItemRenderer(comp, idx, obj)
  local itemIdx = idx + 1
  local itemData = self.model:GetShowTabDataByIdx(itemIdx)
  if not itemData then
    return
  end
  itemData.slot = itemIdx
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderListItem(itemIdx, itemObj, itemData, self.pageMode)
  local cID = ""
  local append_trace_id = ""
  if self.pageMode == self.define.page_mode.recently then
    cID = "GAME_RECENT_HISTORY"
    append_trace_id = "#recent#history"
  elseif self.pageMode == self.define.page_mode.server then
    cID = "GAME_RECENT_SERVER"
    append_trace_id = "#recent#server"
  elseif self.pageMode == self.define.page_mode.littleGame then
    cID = "GAME_RECENT_SMALLGAME"
    append_trace_id = "#recent#smallgame"
  end
  local oID = ""
  if itemData.gtype == 1 then
    oID = "RoomCard"
  elseif itemData.gtype == 2 then
    oID = "ServerCard"
  end
  if itemData.casual_flag == 1 then
    oID = "MapCard"
  end
  self:StandbyReport(cID, oID, "view", {
    slot = itemData.slot,
    cid = itemData.owid,
    standby1 = itemData.roomId
  })
  self:AddBtnEvent(itemIdx, itemObj, itemData, cID, append_trace_id)
end

function RecentlyPlayedCtrl:AddBtnEvent(itemIdx, itemObj, itemData, rptCid, append_trace_id)
  local obj1 = itemObj:getChildByPath("bg_for_touch")
  local key1 = self:ReAddEventListener(obj1, UIEventType_Click, function(obj, context)
    self:OnClickCard(itemData, rptCid, append_trace_id)
  end)
  local obj2 = itemObj:getChildByPath("map_img")
  local key2 = self:ReAddEventListener(obj2, UIEventType_Click, function(obj, context)
    self:OnClickCard(itemData, rptCid, append_trace_id)
  end)
  local obj3 = itemObj:getChildByPath("btn_join")
  local key3 = self:ReAddEventListener(obj3, UIEventType_Click, function(obj, context)
    local roomInfo = itemData.roomInfo
    local isLittleGameType = itemData.casual_flag == 1
    local littleGameShow = isLittleGameType and itemData.mapInfo
    local rentRoomShow = itemData.gtype == 2 and roomInfo
    local norRoomShow = itemData.gtype == 1 and roomInfo and roomInfo.create_time and itemData.createTime and tostring(roomInfo.create_time) == tostring(itemData.createTime)
    if not littleGameShow and not rentRoomShow and not norRoomShow then
      ShowGameTips(GetS(55449))
      return
    end
    local oID = ""
    if itemData.gtype == 1 then
      oID = "RoomJoinButton"
    elseif itemData.gtype == 2 then
      oID = "ServerJoinButton"
    end
    if itemData.casual_flag == 1 then
      oID = "RoomJoinButton"
    end
    InsertStandReportGameJoinParamArg({
      sceneid = self.Def_Rpt_SceneID,
      cardid = rptCid,
      compid = oID,
      trace_id = append_trace_id
    })
    self:StandbyReport(rptCid, oID, "click", {
      slot = itemData.slot,
      cid = itemData.map_type
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam(self.Def_Rpt_SceneID, rptCid, oID, append_trace_id)
    if itemData.casual_flag == 1 then
      GetInst("GameHallToolInterface"):RecentlyMapJoinClickCall(itemData.wid)
    elseif itemData.gtype == 2 then
      GetInst("GameHallToolInterface"):CommonRoomJoinClickCall(itemData.roomId)
    elseif itemData.gtype == 1 then
      GetInst("GameHallToolInterface"):CommonRoomJoinClickCall(itemData.roomId)
    end
  end)
end

function RecentlyPlayedCtrl:OnClickCard(itemData, rptCid, append_trace_id)
  local oID = ""
  if itemData.gtype == 1 then
    oID = "RoomCard"
  elseif itemData.gtype == 2 then
    oID = "ServerCard"
  end
  if itemData.casual_flag == 1 then
    oID = "MapCard"
  end
  self:StandbyReport(rptCid, oID, "click", {
    slot = itemData.slot,
    cid = itemData.map_type,
    standby1 = itemData.roomId
  })
  if itemData.casual_flag == 1 then
    GetInst("GameHallToolInterface"):RecentlyMapCardClickCall(itemData.wid, append_trace_id)
  else
    local roomInfo = itemData.roomInfo
    if itemData.gtype == 2 and not roomInfo then
      ShowGameTips(GetS(55449))
      return
    end
    local cacheInfo = GetInst("RecentlyDataManager"):PackRoomDesc(roomInfo)
    local rptInfo = {
      RptCardID = self.define.RptCardID,
      RptTraceId = append_trace_id
    }
    local token = {
      isRecentlyOpen = true,
      itemData = itemData,
      mapowid = itemData.wid,
      roomID = itemData.roomId,
      rptInfo = rptInfo,
      srcData = cacheInfo
    }
    if itemData.gtype == 2 then
      if MiniUI_SvrMapDetail then
        MiniUI_SvrMapDetail.ShowUI(itemData.roomId, itemData.roomInfo.uin, token)
      end
    elseif itemData.gtype == 1 then
      GetInst("GameHallToolInterface"):OpenRoomDetail(token)
    end
  end
end

function RecentlyPlayedCtrl:SwitchPageMode(pageMode, force)
  if pageMode ~= self.pageMode or force then
    self.pageMode = pageMode
    self.isSwitchTabRefreshData = true
    self.__preScrollPosY = 0
    self.view:SetPageMode(pageMode, 0)
    self.model:SetPage(0)
    self.model:ClearShowTabData()
    self:ReqTabDataInfo(true)
  end
end

function RecentlyPlayedCtrl:RespTabDataCallback(data, customData)
  if tolua.isnull(self.view.root) then
    return
  end
  if not data or type(data) ~= "table" then
    return
  end
  if customData.pageMode ~= self.pageMode then
    return
  end
  print("---RecentlyPlayedCtrl:RespTabDataCallback--data-->", #data, data)
  if customData.isSwitchTabRefreshData then
    self.model:ClearShowTabData()
  end
  self.model:SetShowTabData(data)
  self:ShowListItems(self.pageMode)
  self.isSwitchTabRefreshData = true
end

function RecentlyPlayedCtrl:ReqTabDataInfo(isSwitchTabRefreshData)
  if not isSwitchTabRefreshData and self.model:GetDataIsFinished(self.pageMode) then
    return
  end
  local param = {}
  param.page = self.model:GetPage() + 1
  param.callback = self:FuncHandler(self, self.RespTabDataCallback)
  param.customData = {}
  param.customData.pageMode = self.pageMode
  param.customData.isSwitchTabRefreshData = isSwitchTabRefreshData
  if self.pageMode == self.define.page_mode.recently then
    threadpool:work(function()
      GetInst("RecentlyDataManager"):ReqTabHistory(param)
    end)
  elseif self.pageMode == self.define.page_mode.server then
    threadpool:work(function()
      GetInst("RecentlyDataManager"):ReqTabService(param)
    end)
  elseif self.pageMode == self.define.page_mode.littleGame then
    GetInst("RecentlyDataManager"):ReqTabLittleGame(param)
  end
end

function RecentlyPlayedCtrl:StandbyReport(cID, oID, event, eventTb)
  eventTb = eventTb or {}
  standReportEvent(self.Def_Rpt_SceneID, cID, oID, event, eventTb)
end

function RecentlyPlayedCtrl:ReAddEventListener(obj, evtType, callBack)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  local key = tostring(evtType)
  if customData[key] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, customData[key])
  end
  customData[key] = nil
  if callBack then
    customData[key] = GetInst("MiniUIEventDispatcher"):addEventListener(obj, evtType, callBack)
  end
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function RecentlyPlayedCtrl:ListCards_Scroll(obj, context)
  print("---RecentlyPlayedCtrl:ListCards_Scroll-dataLength->", self.model:GetShowTabDataSize())
  self.__preScrollPosY = self.__preScrollPosY or 0
  local scroll = obj:getScrollPane()
  local viewHeight = scroll:getViewSize().height
  local contentHeight = scroll:getContentSize().height
  local overlapHeight = contentHeight - viewHeight
  local checkSpace = viewHeight * 0.8
  local getPosY = scroll:getPosY()
  print("---RecentlyPlayedCtrl:ListCards_Scroll-1-", self.__preScrollPosY, viewHeight, contentHeight, overlapHeight, checkSpace, getPosY)
  if getPosY > self.__preScrollPosY and 0 < overlapHeight then
    local space = overlapHeight - getPosY
    local preSpace = overlapHeight - self.__preScrollPosY
    print("---RecentlyPlayedCtrl:ListCards_Scroll-2-", space, checkSpace, preSpace)
    if checkSpace > space and checkSpace <= preSpace then
      self.isSwitchTabRefreshData = false
      self:ReqTabDataInfo()
    end
  end
  self.__preScrollPosY = getPosY
end
