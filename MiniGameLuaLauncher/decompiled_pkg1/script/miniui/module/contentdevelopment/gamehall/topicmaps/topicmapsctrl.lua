local TopicMapsCtrl = Class("TopicMapsCtrl", ClassList.UIBaseCtrl)

function TopicMapsCtrl:StandbyReport(cID, oID, event, eventTb)
  GetInst("GameHallToolInterface"):StandbyReport("1801", cID, oID, event, eventTb)
end

function TopicMapsCtrl:Create(param)
  return ClassList.TopicMapsCtrl.new(param)
end

function TopicMapsCtrl:Init(param)
  self.super:Init(param)
  self.topicName = nil
  self.tabType = 0
end

function TopicMapsCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function TopicMapsCtrl:Refresh()
  self.model:Refresh()
  self.view:Refresh(self.model:GetTopicInfo())
  self.view:SetAttend(GetInst("MiniWorksTopicDataManager"):IsAttentionTopic(self.model:GetTopicId()))
  local tabIndex = 0
  local param = self.model:GetIncomingParam()
  if param and param.tabType then
    tabIndex = param.tabType
    self.tabType = param.tabType
    param.tabType = nil
  end
  local type = self.model:SetMapDataType(tabIndex)
  self.view:SetMapType(type, true)
  local param = self.model:GetIncomingParam()
  if param then
    self.topicName = param.topic.content
    if param.tabType then
      self.tabType = param.tabType
    end
  end
  threadpool:work(function()
    self.model:SynReqMapsInfo(true)
    self:ShowListItems()
  end)
  self:StandbyReport("TOPIC_DETAIL_TOP", "-", "view", {
    standby1 = self.topicName
  })
  self:StandbyReport("TOPIC_DETAIL_TOP", "Close", "view")
  self:StandbyReport("TOPIC_DETAIL", "-", "view")
  self:StandbyReport("TOPIC_DETAIL", "FollowButton", "view")
  self:StandbyReport("TOPIC_LIST", "-", "view")
end

function TopicMapsCtrl:ShowListItems()
  if tolua.isnull(self.view.root) then
    return
  end
  local maps = self.model:GetMaps()
  local hnum = #maps
  if hnum == 0 then
    self.view:ShowNoMapUI()
  else
    self.view:HideNoMapUI()
  end
  self.view.widgets.mapList:setNumItems(hnum)
end

function TopicMapsCtrl:MapListItemRenderer(comp, idx, obj)
  local itemIdx = idx + 1
  local mapInfo = self.model:GetMaps()[itemIdx]
  mapInfo.slot = itemIdx
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local isHandCfgMap = self.model:IsHandCfgMap(mapInfo.owid)
  local widgetTab = self.view:RenderListItem(itemIdx, itemObj, mapInfo, isHandCfgMap)
  local rptInfo = {
    slot = mapInfo.slot,
    cid = mapInfo.owid,
    standby1 = isHandCfgMap and 1 or 0,
    standby2 = self.topicName,
    standby3 = tostring(self.tabType + 1)
  }
  self:AddBtnEvent(itemIdx, widgetTab, mapInfo, rptInfo)
  self:StandbyReport("TOPIC_LIST", "MapCard", "view", rptInfo)
  self:StandbyReport("TOPIC_LIST", "JoinButton", "view", rptInfo)
end

function TopicMapsCtrl:MapListPullUpToRefresh()
  threadpool:work(function()
    if self.view:TryLockFooter() then
      self.model:SynReqMapsInfo()
      self.view:FreeLockFooter()
      self:ShowListItems()
    end
  end)
end

function TopicMapsCtrl:ReturnBtnClick()
  self:SetEnterGameBackInfo(true)
  self:StandbyReport("TOPIC_DETAIL_TOP", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("TopicMapsAutoGen")
end

function TopicMapsCtrl:HotBtnClick()
  local type, changed = self.model:SetMapDataType(0)
  if changed then
    self.view:FreeLockFooter()
    self.view.widgets.mapList:setNumItems(0)
    self.view:SetMapType(type, changed)
    threadpool:work(function()
      self.model:SynReqMapsInfo(changed)
      self:ShowListItems()
    end)
    self.tabType = 0
  end
  self.tabType = 0
end

function TopicMapsCtrl:LastBtnClick()
  local type, changed = self.model:SetMapDataType(1)
  if changed then
    self.view:FreeLockFooter()
    self.view.widgets.mapList:setNumItems(0)
    self.view:SetMapType(type, changed)
    threadpool:work(function()
      self.model:SynReqMapsInfo(changed)
      self:ShowListItems()
    end)
    self.tabType = 1
  end
  self.tabType = 1
end

function TopicMapsCtrl:AttendBtnClick()
  self:StandbyReport("TOPIC_DETAIL", "FollowButton", "click")
  local attend = GetInst("MiniWorksTopicDataManager"):IsAttentionTopic(self.model:GetTopicId())
  local topicInfo = copy_table(self.model:GetTopicInfo())
  if attend then
    GetInst("MiniWorksTopicDataManager"):CancelAttentionById(topicInfo.id)
  else
    topicInfo.rptInfo = nil
    GetInst("MiniWorksTopicDataManager"):SaveAttentionTopic(topicInfo)
  end
  self.view:SetAttend(not attend)
end

function TopicMapsCtrl:ToDetailClick()
  local topicInfo, exInfo = self.model:GetTopicInfo()
  if exInfo and exInfo.jumpUrl then
    open_http_link(exInfo.jumpUrl)
  end
end

function TopicMapsCtrl:AddBtnEvent(itemIdx, widgetTab, mapInfo, rptInfo)
  if widgetTab.bg_for_touch then
    self:ReAddEventListener(widgetTab.bg_for_touch, UIEventType_Click)
    if mapInfo then
      local owid = mapInfo.owid
      self:ReAddEventListener(widgetTab.bg_for_touch, UIEventType_Click, function(obj, context)
        self:SetEnterGameBackInfo()
        self:StandbyReport("TOPIC_LIST", "MapCard", "click", rptInfo)
        local append_trace_id = self.model:GetTraceID()
        GetInst("GameHallToolInterface"):TopicMapCardClickCall(owid, append_trace_id)
      end)
    end
  end
  if widgetTab.loader_texture then
    self:ReAddEventListener(widgetTab.loader_texture, UIEventType_Click)
    if mapInfo then
      local owid = mapInfo.owid
      self:ReAddEventListener(widgetTab.loader_texture, UIEventType_Click, function(obj, context)
        self:SetEnterGameBackInfo()
        self:StandbyReport("TOPIC_LIST", "MapCard", "click", rptInfo)
        local append_trace_id = self.model:GetTraceID()
        GetInst("GameHallToolInterface"):TopicMapCardClickCall(owid, append_trace_id)
      end)
    end
  end
  if widgetTab.btn_execute then
    self:ReAddEventListener(widgetTab.btn_execute, UIEventType_Click)
    if mapInfo then
      local owid = mapInfo.owid
      self:ReAddEventListener(widgetTab.btn_execute, UIEventType_Click, function(obj, context)
        self:SetEnterGameBackInfo()
        self:StandbyReport("TOPIC_LIST", "JoinButton", "click", rptInfo)
        RoomFrame_SetQuickMatchReportInfo("1801", "TOPIC_LIST", "JoinButton", rptInfo.slot, self.model:GetTraceID())
        InsertStandReportGameJoinParamArg({
          sceneid = "1801",
          "TOPIC_LIST",
          compid = "JoinButton",
          slot = rptInfo.slot,
          trace_id = self.model:GetTraceID()
        })
        GetInst("GameHallToolInterface"):TopicMapJoinClickCall(owid)
      end)
    end
  end
end

function TopicMapsCtrl:ReAddEventListener(obj, evtType, callBack)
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

function TopicMapsCtrl:SetEnterGameBackInfo(isClear)
  if not self.model then
    return
  end
  if not isClear then
    EnterMainMenuInfo.TopicMapsBackInfo = self.model:GetIncomingParam()
    EnterMainMenuInfo.TopicMapsBackInfo.tabType = self.tabType
  else
    EnterMainMenuInfo.TopicMapsBackInfo = nil
  end
end
