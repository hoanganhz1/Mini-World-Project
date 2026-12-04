local MiniWorksDetailsCtrl = Class("MiniWorksDetailsCtrl", ClassList.UIBaseCtrl)

function MiniWorksDetailsCtrl:Create(param)
  return ClassList.MiniWorksDetailsCtrl.new(param)
end

function MiniWorksDetailsCtrl:Init(param)
end

function MiniWorksDetailsCtrl:ReportEventCallback(itemIdx, item_id, mapOwid, eventName)
  standReportEvent("3", item_id, "DownloadMap", eventName, {
    cid = tostring(mapOwid),
    slot = tostring(itemIdx)
  })
end

function MiniWorksDetailsCtrl:Start()
  self.isAddStandReport = {}
  self.model:SetMapData(mapservice.mapInfoCache)
  self.view:InitUI(self.model:GetMapConfigs())
  local pIdx = self.model:GetFromIndex()
  self.view.pages[pIdx].tabBtn:setSelected(true)
  self:ShowPage(pIdx, false, false)
  local rootNode = self.view.root
  local viewPage = self.view
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    if rootNode and not tolua.isnull(rootNode) and rootNode:isVisible() then
      local ge = GameEventQue:getCurEvent()
      local pageIndex = self.view:GetCurPageIdx()
      viewPage:RefreshBtnStatus(pageIndex, ge.body.worldchange.owid, ge.body.worldchange.fromowid)
    end
  end)
end

function MiniWorksDetailsCtrl:TabListClickItem(obj, context)
  local item = context:getData()
  local btn = tolua.cast(item, "miniui.GButton")
  local index = btn:getCustomData()
  self:ShowPage(index, false, false)
  local itemId = self.model:GetMapConfig(index).item_id
  local itemTitleId = self.model:GetMapConfig(index).item_title_id
  if itemId and itemTitleId then
    standReportEvent("3", itemId, itemTitleId, "click")
  end
end

function MiniWorksDetailsCtrl:TabListItemRenderer(comp, idx, obj)
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  obj:setCustomData(idx)
  local itemId = self.model:GetMapConfig(idx).item_id
  local itemTitleId = self.model:GetMapConfig(idx).item_title_id
  standReportEvent("3", itemId, itemTitleId, "view")
end

function MiniWorksDetailsCtrl:ShowPage(index, isPullDown, isPullUp)
  if self.view.pages[index].mapObj:isVisible() and not isPullDown and not isPullUp then
    return
  end
  local config = self.model:GetMapConfig(index)
  if isPullUp and #self.model:GetMapOwids(index) >= config.pageInfo.max then
    return
  end
  if config.isAddRender and not isPullDown and not isPullUp then
    self.model:RefreshMapDescInfo()
    self.view:ShowPage(index)
    return
  end
  self.view.widgets.tabList:setTouchable(false)
  ShowLoadLoopFrame(true, "MiniWorksDetailsCtrl-ShowPage-1")
  if config.pageInfo.card == 2 then
    local owids = config.pageInfo.map_list
    self:GetMapDetails(owids, index, config, false)
  else
    print("MiniWorksDetailsCtrl ShowPage start require data")
    GetInst("NewMiniWorksService"):RequireData(config.pageInfo.up_http, self.model:GetOnceLoadNum(), nil, function(owids, userdata, mapTypes)
      if not self.model then
        ShowLoadLoopFrame(false, "MiniWorksDetailsCtrl-ShowPage-2")
        return
      end
      self.model:MergeMapTypes(index, mapTypes)
      self:GetMapDetails(owids, index, config, isPullUp)
    end)
  end
end

function MiniWorksDetailsCtrl:GetMapDetails(owids, index, config, isPullUp)
  GetInst("NewMiniWorksService"):RequireMapDetails(owids, nil, function(rtOwids)
    pcall(function()
      if tolua.isnull(self.view.widgets.tabList) then
        return
      end
      self.view.widgets.tabList:setTouchable(true)
      ShowLoadLoopFrame(false, "MiniWorksDetailsCtrl-GetMapDetails")
      if isPullUp then
        self.model:AppendMapOwids(index, rtOwids)
      else
        self.model:SetMapOwids(index, rtOwids)
      end
      self.model:RefreshMapDescInfo()
      if not config.isAddRender then
        config.isAddRender = true
        self:AddListRenderEvent(index)
      end
      if not tolua.isnull(self.view.pages[index].mapList) then
        self.view:ShowPage(index, isPullUp)
        self.view.pages[index].mapList:setNumItems(#self.model:GetMapOwids(index))
      end
    end)
  end)
end

function MiniWorksDetailsCtrl:FilterShieldMaps(roomMaps)
  if #roomMaps == 0 then
    return
  end
  local shieldMaps = getkv("MapShield") or {}
  for i = #roomMaps, 1, -1 do
    for j = 1, #shieldMaps do
      if tostring(roomMaps[i]) == tostring(shieldMaps[j].value) then
        print("HarkeyDDD *******************")
        table.remove(roomMaps, i)
        break
      end
    end
  end
end

function MiniWorksDetailsCtrl:AddListRenderEvent(index)
  local mapInfo = self.view.pages[index]
  GetInst("MiniUIComponents"):setCallback(mapInfo.mapList, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderListItem(index, idx + 1, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(mapInfo.mapList, UIEventType_PullDownRelease, function(obj, context)
    self.isAddStandReport = {}
    self:ShowPage(index, true, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(mapInfo.mapList, UIEventType_PullUpRelease, function(obj, context)
    self:ShowPage(index, false, true)
  end)
  mapInfo.mapList:setVirtual()
  mapInfo.mapList:setNumItems(0)
end

function MiniWorksDetailsCtrl:RenderListItem(pageIdx, itemIdx, obj)
  local mapOwid = self.model:GetMapOwidByIdx(pageIdx, itemIdx)
  local mapData = self.model:GetMapData(mapOwid)
  local mapConfig = self.model:GetMapConfig(pageIdx)
  local mapDescInfo = self.model:GetMapDescInfo(mapOwid)
  local mapType = self.model:GetMapType(pageIdx, mapOwid)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self:AddItemBtnsEvent(pageIdx, itemIdx, itemObj, mapData, mapConfig)
  self.view:RenderListItem(pageIdx, itemIdx, itemObj, mapData, mapConfig, mapDescInfo, mapType, function(itemIdx, item_id, mapOwid, eventName)
    self:ReportEventCallback(itemIdx, item_id, mapOwid, eventName)
  end)
  if not self.isAddStandReport[pageIdx] then
    self.isAddStandReport[pageIdx] = {}
  end
  if not self.isAddStandReport[pageIdx][itemIdx] then
    standReportEvent("3", mapConfig.item_id, "MapCard", "view", {
      cid = tostring(mapOwid)
    })
    self.isAddStandReport[pageIdx][itemIdx] = true
  end
end

function MiniWorksDetailsCtrl:ReturnBtnClick()
  self.view.isClose = true
  GetInst("MiniUIManager"):CloseUI("MiniWorksDetailsAutoGen")
  EnterMainMenuInfo.MiWorkMoreMapDetailIndex1 = nil
  EnterMainMenuInfo.MiWorkMoreMapDetailIndex2 = nil
  if SaveShieldMaps2Local then
    SaveShieldMaps2Local()
  end
end

function MiniWorksDetailsCtrl:OnMapImageBtnClick(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    ShowMiniWorksMapDetailByMapID(owidnum)
    if customData[2] then
      standReportEvent("3", customData[2], "MapCard", "click", {
        cid = customData[1]
      })
    end
  end
end

function MiniWorksDetailsCtrl:OnStartDownloadBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "click", {
        cid = customData[1],
        slot = customData[3]
      })
    end
    local owidnum = tonumber(customData[1])
    if GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_DOWNLOAD, owidnum) then
      if not tolua.isnull(btnGroup) then
        btnGroup:getController("btn_controller"):setSelectedIndex(1)
      end
      if customData[2] and customData[3] then
        standReportEvent("3", customData[2], "DownloadMap", "map_download", {
          cid = customData[1],
          slot = customData[3]
        })
      end
    elseif customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_download_failed", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function MiniWorksDetailsCtrl:OnDownloadingBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    btnGroup:getController("btn_controller"):setSelectedIndex(2)
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_PAUSE_DOWNLOAD, owidnum)
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_pause", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function MiniWorksDetailsCtrl:OnPauseingBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    btnGroup:getController("btn_controller"):setSelectedIndex(1)
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_CONTINUE_DOWNLOAD, owidnum)
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_continue", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function MiniWorksDetailsCtrl:OnShieldBtnClick(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  self.curParentFrameName = obj:getParent()
  local mapID
  if customData[1] then
    mapID = tonumber(customData[1])
  end
  local param = {}
  if mapID then
    ReqMapInfo({mapID}, function(maps)
      if maps and 0 < #maps then
        local map = maps[1]
        param.label = map.label
        param.mapID = mapID
        param.author = map.author_name
        GetInst("MiniUIManager"):OpenUI("shieldFrame", "miniui/miniworld/mapShield", "MapShieldAutoGen", param)
      end
    end)
  else
    print("mapID is nil")
  end
end

function MiniWorksDetailsCtrl:OnUndoBtnClick(obj, context)
  local mapTem = obj:getParent()
  local customData = utils.split(mapTem:getParent():getCustomData(), "|")
  local owid
  if customData[1] then
    owid = tonumber(customData[1])
  end
  local mapShieldCacheList = GetMapShieldCacheList() or {}
  for i = 1, #mapShieldCacheList do
    if tostring(owid) == tostring(mapShieldCacheList[i].value) then
      table.remove(mapShieldCacheList, i)
      break
    end
  end
  self:HideShieldCover(mapTem:getParent())
end

function MiniWorksDetailsCtrl:ShowShieldCover(shieldReason)
  self.view:ShowShieldCover(self.curParentFrameName, shieldReason)
end

function MiniWorksDetailsCtrl:HideShieldCover(parentFrameName)
  self.view:HideShieldCover(parentFrameName)
end

function MiniWorksDetailsCtrl:OnEntryGameBtn(obj, context)
  local customData = utils.split(obj:getParent():getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_ENTERWORLD, owidnum, {
      cardId = customData[2]
    })
    self.view.isClose = true
    GetInst("MiniUIManager"):CloseUI("MiniWorksDetailsAutoGen")
  end
end

function MiniWorksDetailsCtrl:AddItemBtnsEvent(pageIdx, itemIdx, itemObj, mapData, mapConfig)
  itemObj:setCustomData(mapData.owid .. "|" .. mapConfig.item_id .. "|" .. itemIdx)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("map_img"), UIEventType_Click, function(obj, context)
    self:OnMapImageBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button1"), UIEventType_Click, function(obj, context)
    self:OnStartDownloadBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button2"), UIEventType_Click, function(obj, context)
    self:OnDownloadingBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button3"), UIEventType_Click, function(obj, context)
    self:OnPauseingBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button4"), UIEventType_Click, function(obj, context)
    self:OnEntryGameBtn(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button5"), UIEventType_Click, function(obj, context)
    self:OnDownloadingBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_group.button6"), UIEventType_Click, function(obj, context)
    standReportEvent("3", mapConfig.item_id, "QuickStart", "click", {
      cid = tostring(mapData.owid),
      slot = tostring(itemIdx)
    })
    GetInst("NewMiniWorksService"):RequestJoinNow(mapData.owid, mapConfig.item_id)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("btn_shield"), UIEventType_Click, function(obj, context)
    self:OnShieldBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChildByPath("shieldFrame.undoBtn"), UIEventType_Click, function(obj, context)
    self:OnUndoBtnClick(obj, context)
  end)
end
