local DataCenterMainCtrl = Class("DataCenterMainCtrl", ClassList.UIBaseCtrl)

function DataCenterMainCtrl:Create(param)
  return ClassList.DataCenterMainCtrl.new(param)
end

function DataCenterMainCtrl:Init(param)
  self.super:Init(param)
  self.curPage = 1
  self.total = 0
end

function DataCenterMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  if self.view.widgets.m_workList then
    local list = self.view.widgets.m_workList
    list:setVirtual()
    list:setNumItems(0)
    GetInst("MiniUIEventDispatcher"):addEventListener(list, UIEventType_PullUpRelease, function(obj, context)
      self:WorkList_onPullUpToRefresh()
    end)
  end
  if isEnablePlatform() then
    self.view.widgets.m_plateformBtn:setVisible(true)
  else
    self.view.widgets.m_plateformBtn:setVisible(false)
  end
end

function DataCenterMainCtrl:Refresh()
  self.super:Refresh()
  self:ChangeTab(1)
end

function DataCenterMainCtrl:Reset()
  self.super:Reset()
end

function DataCenterMainCtrl:FGUIHandleEvent(eventName)
end

function DataCenterMainCtrl:M_btnTab0Click(obj, context)
  local tabIndex = self.model:GetTabIndex()
  if tabIndex ~= 1 then
    self:ChangeTab(1)
  end
end

function DataCenterMainCtrl:M_btnTab1Click(obj, context)
  local tabIndex = self.model:GetTabIndex()
  if tabIndex ~= 2 then
    self:ChangeTab(2)
  end
end

function DataCenterMainCtrl:M_plateformBtnClick(obj, context)
  PlayerExhibitionCenterFramerCenterLinkBtnClicked()
  standReportEvent("5", "MINI_CREATIONCENTER_CREATORSERVICE_1", "Enter", "click")
end

function DataCenterMainCtrl:M_btnHelpClick(obj, context)
  local helpTip = self.view.widgets.frame_helpTip
  local helpBtn = self.view.widgets.m_btnHelp
  GRoot:getInstance():showPopup(helpTip, helpBtn, DOWN_PopupDirection)
  self.view.widgets.m_btnHelp:setTouchable(false)
  standReportEvent("5", "MINI_CREATIONCENTER_DATA_1", "Help", "click")
end

function DataCenterMainCtrl:M_btnDropClick(obj, context)
end

function DataCenterMainCtrl:M_btnDropChanged(obj, context)
  self:ReqDataCenterData(2)
  local selectIndex = self.view.widgets.m_btnDrop:getSelectedIndex() + 1
  selectIndex = selectIndex == 3 and 4 or 3
  local exData = {standby1 = selectIndex}
  standReportEvent("5", "MINI_CREATIONCENTER_DATA_2", "Order", "click", exData)
end

function DataCenterMainCtrl:M_workListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tabList = tolua.cast(obj, "miniui.GList")
  local index = tabList:getChildIndex(item) + 1
  local itemIndex = tabList:childIndexToItemIndex(index)
  local itemData = self.model:GetDataByIndex(itemIndex)
  local mapState = self:GetMapState(itemData.id)
  self:OpenWorkDetail(itemData.id, mapState)
end

function DataCenterMainCtrl:M_workListItemRenderer(comp, idx, obj)
  local objItem = tolua.cast(obj, "miniui.GComponent")
  local itemData = self.model:GetDataByIndex(idx + 1)
  local mapState = self:GetMapState(itemData.id)
  local worldDesc = AccountManager:findWorldDesc(mapId)
  worldDesc = worldDesc or self.model:GetNoWorldDescMapInfo(mapId)
  self.view:UpdateItem(objItem, itemData, idx + 1, mapState, worldDesc)
end

function DataCenterMainCtrl:ChangeTab(index)
  local t = index
  self.view.widgets.control_tab:setSelectedIndex(t - 1)
  self.model:SetTabIndex(t)
  self:ReqDataCenterData(index)
  if index == 1 then
    standReportEvent("5", "MINI_CREATIONCENTER_DATA_1", "-", "view")
  elseif index == 2 then
    standReportEvent("5", "MINI_CREATIONCENTER_DATA_2", "-", "view")
  end
end

function DataCenterMainCtrl:ReqDataCenterData(index)
  local callback
  if index == 1 then
    function callback(data)
      if data and data.list then
        if GetInst("InspireDataService"):GetInspireIsOpen() then
          local function callback(pData)
            if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
              return
            end
            if tolua.isnull(self.view.root) then
              return
            end
            self.view:ShowViewAllData(data.list, pData)
          end
          
          local userData = {isPureInspire = true, staticType = 1}
          GetInst("InspireDataService"):GetInspireData(callback, userData)
        else
          self.view:ShowViewAllData(data.list)
        end
      else
        self.view:ShowViewAllData(nil)
      end
    end
    
    GetInst("DataCenterService"):ReqViewAllData(callback)
  elseif index == 2 then
    self.curPage = 1
    self.total = 0
    self:SendReqWorkListData()
  end
end

function DataCenterMainCtrl:WorkList_onPullUpToRefresh()
  local allPage = 1
  if self.total ~= 0 then
    allPage = math.ceil(self.total / 10)
  end
  self.curPage = self.total == 0 and 1 or self.curPage + 1
  if allPage < self.curPage then
    return
  end
  self:SendReqWorkListData()
end

function DataCenterMainCtrl:SendReqWorkListData()
  local now_ = os.date("*t", os.time())
  local type = self.view:GetSortType()
  local param = {
    sort_type = type,
    page = self.curPage,
    page_size = 10,
    start_time = os.time({
      year = now_.year,
      month = now_.month,
      day = now_.day - 7,
      hour = 0,
      min = 0,
      sec = 0
    }),
    end_time = os.time({
      year = now_.year,
      month = now_.month,
      day = now_.day - 1,
      hour = 23,
      min = 59,
      sec = 59
    })
  }
  
  function callback(data)
    if data and data.total_count and self.curPage == 1 then
      self.total = data.total_count
    end
    if data and data.list then
      self:GetAllMapDetailInfo(data.list)
    end
  end
  
  GetInst("DataCenterService"):ReqWorkListData(callback, param)
end

function DataCenterMainCtrl:GetAllMapDetailInfo(mapsInfos)
  if #mapsInfos <= 0 then
    return
  end
  self.model:SetWorksData(mapsInfos, self.curPage == 1)
  if self.curPage == 1 then
    self.view.widgets.m_workList:setNumItems(0)
  end
  local num = self.view.widgets.m_workList:getNumItems()
  local mapIds = {}
  for key, value in pairs(mapsInfos) do
    local isNeedReq = false
    if not mapservice.mapInfoCache[tonumber(value.id)] then
      isNeedReq = true
    end
    local worldDesc = AccountManager:findWorldDesc(value.id)
    if not worldDesc then
      isNeedReq = true
    end
    if isNeedReq then
      table.insert(mapIds, value.id)
    end
  end
  if 0 < #mapIds then
    ReqMapInfo(mapIds, function(maps, userdata)
      self.model:SetNoWorldDescMapInfo(maps, self.curPage == 1)
      self.view.widgets.m_workList:setNumItems(num + #mapsInfos)
    end)
  else
    self.view.widgets.m_workList:setNumItems(num + #mapsInfos)
  end
end

function DataCenterMainCtrl:GetMapState(mapId)
  local worldDesc = AccountManager:findWorldDesc(mapId)
  worldDesc = worldDesc or self.model:GetNoWorldDescMapInfo(mapId)
  if not worldDesc then
    print("--DataCenterMainCtrl:GetMapState--worldDesc is nil--")
    return nil
  end
  local worldid = mapId
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local fromowid = worldDesc.fromowid
  local worldopen = worldDesc.open
  local opensvr = worldDesc.OpenSvr
  local env_ = get_game_env()
  local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
  local tagStatusIdx
  if not isDownLoadMap then
    if 0 < worldopen then
      if worldopen == 1 then
        tagStatusIdx = 0
      elseif worldopen == 2 then
        tagStatusIdx = 1
      end
    end
    local checkid = fromowid
    if checkid == 0 then
      checkid = worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
    local mapAppealStatus = MapAppealStatus(checkid)
    if worldopen ~= 0 then
      if mapIsBreakLaw == 2 then
        tagStatusIdx = 2
      elseif opensvr == 4 or opensvr == 14 then
        tagStatusIdx = 3
      end
    end
    if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 2 then
      tagStatusIdx = 4
    end
    if not (not (env_ < 10) or worldopen ~= 1 or isDownLoadMap) and opensvr == 9 or worldopen ~= 0 and (mapIsBreakLaw == 1 or mapAppealStatus == 0) then
      tagStatusIdx = 5
    end
    if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 0 then
      tagStatusIdx = 6
    end
  end
  return tagStatusIdx
end

function DataCenterMainCtrl:OpenWorkDetail(mapId, mapState)
  local exData = {
    cid = tostring(mapId)
  }
  standReportEvent("5", "MINI_CREATIONCENTER_DATA_2", "Content", "click", exData)
  GetInst("MiniUIManager"):OpenUI("DataCenterWorkDetail", "miniui/miniworld/CreationCenter", "DataCenterWorkDetailAutoGen", {mapId = mapId, mapState = mapState})
end
