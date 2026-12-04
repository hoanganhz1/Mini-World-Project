local TagMapsCtrl = Class("TagMapsCtrl", ClassList.UIBaseCtrl)

function TagMapsCtrl:StandbyReport(cID, oID, event, eventTb)
  GetInst("GameHallToolInterface"):StandbyReport("4801", cID, oID, event, eventTb)
end

function TagMapsCtrl:Create(param)
  return ClassList.TagMapsCtrl.new(param)
end

function TagMapsCtrl:Init(param)
  self.super:Init(param)
  self.token = gen_gid()
end

function TagMapsCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function TagMapsCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.collectFlag = false
end

function TagMapsCtrl:Refresh()
  self.token = gen_gid()
  self.model:Refresh()
  self.view:Refresh(self.model:GetTagInfo())
  local type = self.model:SetMapDataType(0)
  self:SetMapShowType(type, true)
  self:StandbyReport("LABEL_TOP", "-", "view")
  self:StandbyReport("LABEL_TOP", "Hotbutton", "view")
  self:StandbyReport("LABEL_TOP", "NewButton", "view")
  self:StandbyReport("LABEL_TOP", "Back", "view")
end

function TagMapsCtrl:ShowListItems()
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

function TagMapsCtrl:ReAddEventListener(obj, evtType, callBack)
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

function TagMapsCtrl:MapListItemRenderer(comp, idx, obj)
  local itemIdx = idx + 1
  local mapInfo = self.model:GetMaps()[itemIdx]
  local tag = self.model:GetTagInfo() or {}
  mapInfo.slot = itemIdx
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local widgetTab = self.view:RenderListItem(itemIdx, itemObj, mapInfo)
  local showType = self.model:GetMapDataType()
  local rptCid = "LABEL_HOT_CARD"
  if showType ~= 0 then
    rptCid = "LABEL_NEW_CARD"
  end
  local rptInfo = {
    slot = mapInfo.slot,
    cid = mapInfo.owid,
    luacache_rptCid = rptCid,
    standby1 = tag.content
  }
  self:AddBtnEvent(itemIdx, widgetTab, mapInfo, rptInfo)
  self:StandbyReport(rptCid, "SmallMapCard", "view", rptInfo)
  self:StandbyReport(rptCid, "JoinButton", "view", rptInfo)
end

function TagMapsCtrl:MapListPullUpToRefresh()
  threadpool:work(function()
    if self.view:TryLockFooter() then
      self.model:SynReqMapsInfo()
      self.view:FreeLockFooter()
      self:ShowListItems()
    end
  end)
end

function TagMapsCtrl:ReturnBtnClick()
  self:StandbyReport("LABEL_TOP", "Back", "click")
  if self.model:GetLastTag() then
    self.model:SetCurTagInfo(self.model:GetLastTag())
    self.model:RemoveLastTag()
    self:SetMapShowType(self.model:SetMapDataType(0), true)
    self.view:Refresh(self.model:GetTagInfo())
    return
  end
  local cb = self.model:GetCloseBack()
  clearGlobalTagInfo()
  GetInst("MiniUIManager"):CloseUI("TagMapsAutoGen")
  cb(self.collectFlag)
end

function TagMapsCtrl:HotBtnClick()
  local type, changed = self.model:SetMapDataType(0)
  self:StandbyReport("LABEL_TOP", "Hotbutton", "click")
  self:SetMapShowType(type, changed)
end

function TagMapsCtrl:LastBtnClick()
  self:StandbyReport("LABEL_TOP", "NewButton", "click")
  local type, changed = self.model:SetMapDataType(1)
  self:SetMapShowType(type, changed)
end

function TagMapsCtrl:SetMapShowType(type, changed)
  if changed then
    self:SetTagState()
    self.view:FreeLockFooter()
    self.view.widgets.mapList:setNumItems(0)
    self.view.widgets.tagsList:setNumItems(0)
    self.view:SetMapType(type, changed)
    threadpool:work(function()
      self.model:SynReqMapsInfo(changed)
      self:ShowListItems()
    end)
    if 0 == type then
      self:StandbyReport("LABEL_HOT_CARD", "-", "view")
    else
      self:StandbyReport("LABEL_NEW_CARD", "-", "view")
    end
  end
  saveGlobalTagInfo(self.model:GetTagInfo())
end

function TagMapsCtrl:SetTagState()
  local function callback_state(ret, userdata)
    if ret and CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK and userdata == self.token then
      self.model:SetIsCollectTag(ret.data)
      
      self.view:SetCollectTagState(ret.data)
    end
  end
  
  GetInst("MapBindTagsInterface"):ReqIsCollectTag(self.model:GetTagId(), self.token, callback_state)
  
  local function callback_relation(ret, userdata)
    if ret and CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK and userdata == self.token then
      self.model:SetRelationTagInfo(ret.data)
      self.view:SetRelationTag(self.model:GetRelationTagCount())
    end
  end
  
  GetInst("MapBindTagsInterface"):ReqRelationCollectTag(self.model:GetTagId(), self.token, callback_relation)
end

function TagMapsCtrl:AttendBtnClick()
  local function callback(ret, userdata)
    local token = userdata.token
    
    local isCollect = userdata.isCollect
    if ret and CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK and token == self.token then
      self.model:SetIsCollectTag(isCollect == 0 and 1 or 0)
      self.view:SetCollectTagState(isCollect == 0 and 1 or 0)
      if isCollect == 0 then
        self.collectFlag = true
        self:StandbyReport("LABEL_LEFT_PART", "Follow", "click", {
          standby1 = self.model:GetTagId()
        })
        ShowGameTips(GetS(28970))
      end
    end
  end
  
  if self.model:GetIsCollectTag() == 1 then
    GetInst("MapBindTagsInterface"):ReqCancelCollectTag(self.model:GetTagId(), {
      isCollect = self.model:GetIsCollectTag(),
      token = self.token
    }, callback)
  else
    GetInst("MapBindTagsInterface"):ReqCollectTag(self.model:GetTagId(), {
      isCollect = self.model:GetIsCollectTag(),
      token = self.token
    }, callback)
  end
end

function TagMapsCtrl:ToDetailClick()
end

function TagMapsCtrl:AddBtnEvent(itemIdx, widgetTab, mapInfo, rptInfo)
  if widgetTab.bg_for_touch then
    self:ReAddEventListener(widgetTab.bg_for_touch, UIEventType_Click)
    if mapInfo then
      local owid = mapInfo.owid
      self:ReAddEventListener(widgetTab.bg_for_touch, UIEventType_Click, function(obj, context)
        self:StandbyReport(rptInfo.luacache_rptCid, "SmallMapCard", "click", rptInfo)
        ShowMiniWorksMapDetailByMapID(owid, {trace_id = append_trace_id})
      end)
    end
  end
  if widgetTab.loader_texture then
    self:ReAddEventListener(widgetTab.loader_texture, UIEventType_Click)
    if mapInfo then
      local owid = mapInfo.owid
      self:ReAddEventListener(widgetTab.loader_texture, UIEventType_Click, function(obj, context)
        self:StandbyReport(rptInfo.luacache_rptCid, "SmallMapCard", "click", rptInfo)
        ShowMiniWorksMapDetailByMapID(owid, {trace_id = append_trace_id})
      end)
    end
  end
  if widgetTab.btn_execute then
    self:ReAddEventListener(widgetTab.btn_execute, UIEventType_Click)
    if mapInfo then
      local owid = mapInfo.owid
      self:ReAddEventListener(widgetTab.btn_execute, UIEventType_Click, function(obj, context)
        self:StandbyReport(rptInfo.luacache_rptCid, "JoinButton", "click", rptInfo)
        RoomFrame_SetQuickMatchReportInfo("4801", rptInfo.luacache_rptCid, "JoinButton", rptInfo.slot)
        InsertStandReportGameJoinParamArg({
          sceneid = "4801",
          cardid = rptInfo.luacache_rptCid,
          compid = "JoinButton"
        })
        ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, owid)
      end)
    end
  end
end

function TagMapsCtrl:ReAddEventListener(obj, evtType, callBack)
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

function TagMapsCtrl:TagsListItemRenderer(comp, idx, obj)
  local itemIdx = idx + 1
  local tagInfo = self.model:GetRelationTagInfoByIndex(itemIdx)
  tagInfo = GetInst("MapBindTagsInterface"):DealwithTagInfo(tagInfo)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderTagsListItem(itemIdx, itemObj, tagInfo)
  self:ReAddEventListener(obj, UIEventType_Click, function(obj, context)
    if tagInfo.id == self.model:GetTagId() then
      return
    end
    self:StandbyReport("LABEL_LEFT_PART", "Releated", "click", {
      standby1 = tagInfo.id
    })
    self.model:SetCurTagInfo(tagInfo, true)
    self:SetMapShowType(self.model:SetMapDataType(0), true)
    self.view:Refresh(self.model:GetTagInfo())
  end)
end
