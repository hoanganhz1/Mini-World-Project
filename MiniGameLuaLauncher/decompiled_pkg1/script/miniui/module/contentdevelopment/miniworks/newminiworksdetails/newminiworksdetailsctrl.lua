local NewMiniWorksDetailsCtrl = Class("NewMiniWorksDetailsCtrl", ClassList.UIBaseCtrl)

function NewMiniWorksDetailsCtrl:Create(param)
  return ClassList.NewMiniWorksDetailsCtrl.new(param)
end

function NewMiniWorksDetailsCtrl:Init(param)
end

function NewMiniWorksDetailsCtrl:ReportEventCallback(itemIdx, item_id, mapOwid, eventName)
  standReportEvent("3", item_id, "DownloadMap", eventName, {
    cid = tostring(mapOwid),
    slot = tostring(itemIdx)
  })
end

function NewMiniWorksDetailsCtrl:Start()
  self.isAddStandReport = {}
  self.model:SetMapData(mapservice.mapInfoCache)
  self.view:InitUI(self.model:GetMapConfigs())
  local pIdx = self.model:GetFromIndex()
  self.view.pages[pIdx].tabBtn:setSelected(true)
  self:ShowPage(pIdx, false, false)
  for index, mapInfo in ipairs(self.view.pages) do
    local itemId = self.model:GetMapConfig(index).item_id
    local itemTitleId = self.model:GetMapConfig(index).item_title_id
    GetInst("MiniUIEventDispatcher"):addEventListener(mapInfo.tabBtn, UIEventType_Click, function(obj, context)
      self:ShowPage(index, false, false)
      if itemId and itemTitleId then
        standReportEvent("3", itemId, itemTitleId, "click")
      end
    end)
    if itemId and itemTitleId then
      standReportEvent("3", itemId, itemTitleId, "view")
    end
  end
  local rootNode = self.view.root
  local viewPage = self.view
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    if rootNode and not tolua.isnull(rootNode) and rootNode:isVisible() then
      local ge = GameEventQue:getCurEvent()
      viewPage:RefreshBtnStatus(self.view:GetCurPageIdx(), ge.body.worldchange.owid, ge.body.worldchange.fromowid)
    end
  end)
  self.c1Ctrl = self.view.root:getController("c1")
end

function NewMiniWorksDetailsCtrl:ShowPage(index, isPullDown, isPullUp)
  if self.view.pages[index].mapObj:isVisible() and not isPullDown and not isPullUp then
    return
  end
  local config = self.model:GetMapConfig(index)
  if not config then
    MiniLog("Harkey_miniworksDetail config is nil")
    self.view:ShowEmptyPage(true)
    return
  end
  if isPullUp and #self.model:GetMapOwids(index) >= config.pageInfo.max then
    return
  end
  if config.isAddRender and not isPullDown and not isPullUp then
    self.model:RefreshMapDescInfo()
    self.view:ShowPage(index)
    return
  end
  self.view.widgets.tabList:setTouchable(false)
  ShowLoadLoopFrame(true, "NewMiniWorksDetailsCtrl-ShowPage-1")
  if config.pageInfo.card == 2 then
    local owids = config.pageInfo.map_list
    self:GetMapDetails(owids, index, config, false)
  else
    GetInst("NewMiniWorksService"):RequireData(config.pageInfo.up_http, self.model:GetOnceLoadNum(), nil, function(owids, userdata, mapTypes)
      if not self.model then
        ShowLoadLoopFrame(false, "NewMiniWorksDetailsCtrl-ShowPage-2")
        return
      end
      self.model:MergeMapTypes(index, mapTypes)
      self:GetMapDetails(owids, index, config, isPullUp)
    end)
  end
end

function NewMiniWorksDetailsCtrl:GetMapDetails(owids, index, config, isPullUp)
  GetInst("NewMiniWorksService"):RequireMapDetails(owids, nil, function(rtOwids)
    pcall(function()
      if not tolua.isnull(self.view.widgets.mapList) then
        self.view.widgets.mapList:setTouchable(true)
      end
      if not tolua.isnull(self.view.widgets.tabList) then
        self.view.widgets.tabList:setTouchable(true)
      end
      ShowLoadLoopFrame(false, "NewMiniWorksDetailsCtrl-GetMapDetails")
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
        local nums = #self.model:GetMapOwids(index) or 0
        if nums == 0 then
          self.view:ShowEmptyPage(true)
        else
          if not tolua.isnull(self.c1Ctrl) then
            self.c1Ctrl:setSelectedIndex(index)
          end
          self.view:ShowEmptyPage(false)
          self.view:ShowPage(index, isPullUp)
          self.view.pages[index].mapList:setNumItems(nums)
        end
      end
    end)
  end)
end

function NewMiniWorksDetailsCtrl:FilterShieldMaps(roomMaps)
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

function NewMiniWorksDetailsCtrl:AddListRenderEvent(index)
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
  mapInfo.mapList:setNumItems(0)
end

function NewMiniWorksDetailsCtrl:RenderListItem(pageIdx, itemIdx, obj)
  local mapOwid = self.model:GetMapOwidByIdx(pageIdx, itemIdx)
  local mapData = self.model:GetMapData(mapOwid)
  local mapConfig = self.model:GetMapConfig(pageIdx)
  local mapDescInfo = self.model:GetMapDescInfo(mapOwid)
  local mapType = self.model:GetMapType(pageIdx, mapOwid)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if not mapData then
    return
  end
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

function NewMiniWorksDetailsCtrl:ReturnBtnClick()
  self.view.isClose = true
  GetInst("MiniUIManager"):CloseUI("NewMiniWorksDetailsAutoGen")
  EnterMainMenuInfo.MiWorkMoreMapDetailIndex1 = nil
  EnterMainMenuInfo.MiWorkMoreMapDetailIndex2 = nil
end

function NewMiniWorksDetailsCtrl:ChoiceBtnClick()
  if self.c1Ctrl:getSelectedIndex() == 2 then
    return
  end
  self.model:SetMapOwids(2, nil)
  self.view.widgets.mapList:setNumItems(0)
  self:ShowPage(2, true, false)
end

function NewMiniWorksDetailsCtrl:FeaturedBtnClick()
  if self.c1Ctrl:getSelectedIndex() == 1 then
    return
  end
  self.model:SetMapOwids(1, nil)
  self.view.widgets.mapList:setNumItems(0)
  self:ShowPage(1, true, false)
end

function NewMiniWorksDetailsCtrl:OnMapImageBtnClick(obj, context)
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

function NewMiniWorksDetailsCtrl:OnStartDownloadBtnClick(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  local downState = obj:getController("downState")
  if customData[1] then
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "click", {
        cid = customData[1],
        slot = customData[3]
      })
    end
    local owidnum = tonumber(customData[1])
    if GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_DOWNLOAD, owidnum) then
      downState:setSelectedIndex(1)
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

function NewMiniWorksDetailsCtrl:OnDownloadingBtnClick(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  local downState = obj:getController("downState")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    downState:setSelectedIndex(2)
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_PAUSE_DOWNLOAD, owidnum)
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_pause", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function NewMiniWorksDetailsCtrl:OnPauseingBtnClick(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  local downState = obj:getController("downState")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    downState:setSelectedIndex(1)
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_CONTINUE_DOWNLOAD, owidnum)
    if customData[2] and customData[3] then
      standReportEvent("3", customData[2], "DownloadMap", "map_continue", {
        cid = customData[1],
        slot = customData[3]
      })
    end
  end
end

function NewMiniWorksDetailsCtrl:OnShieldBtnClick(obj, context)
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

function NewMiniWorksDetailsCtrl:OnUndoBtnClick(obj, context)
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

function NewMiniWorksDetailsCtrl:ShowShieldCover(shieldReason)
  self.view:ShowShieldCover(self.curParentFrameName, shieldReason)
end

function NewMiniWorksDetailsCtrl:HideShieldCover(parentFrameName)
  self.view:HideShieldCover(parentFrameName)
end

function NewMiniWorksDetailsCtrl:OnEntryGameBtn(obj, context)
  local customData = utils.split(obj:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    GetInst("NewMiniWorksInterFace"):MapStatusBtnOnClick(DOWNBTN_ENTERWORLD, owidnum, {
      cardId = customData[2]
    })
    self.view.isClose = true
    GetInst("MiniUIManager"):CloseUI("NewMiniWorksDetailsAutoGen")
  end
end

function NewMiniWorksDetailsCtrl:OnDownloadBtnClick(obj, context)
  local downState = obj:getController("downState"):getSelectedIndex()
  if downState == 0 then
    local mapTem = obj:getParent()
    self.view:InitDownloadBt(mapTem)
    self:OnStartDownloadBtnClick(obj, context)
  elseif downState == 1 then
    self:OnDownloadingBtnClick(obj, context)
  elseif downState == 2 then
    self:OnPauseingBtnClick(obj, context)
  elseif downState == 3 then
    self:OnEntryGameBtn(obj, context)
  end
end

function NewMiniWorksDetailsCtrl:AddItemBtnsEvent(pageIdx, itemIdx, itemObj, mapData, mapConfig)
  itemObj:setCustomData(mapData.owid .. "|" .. mapConfig.item_id .. "|" .. itemIdx)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("map_img"), UIEventType_Click, function(obj, context)
    self:OnMapImageBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(itemObj:getChild("btn_download"), UIEventType_Click, function(obj, context)
    self:OnDownloadBtnClick(obj, context)
  end)
end
