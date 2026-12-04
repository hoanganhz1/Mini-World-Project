local ctrl = Class("v2GameFeatureCtrl", ClassList.UIBaseCtrl)

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:RegisterUIEvents()
  local MiniUIComponents = GetInst("MiniUIComponents")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.pageList, "GList.itemRenderer", self.pageListRender, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.pageList, UIEventType_Scroll, self.ScrollPageListCallback, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.typeMark1, UIEventType_Click, function(obj, context)
    self:ClickTypeMark(1)
  end)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.typeMark2, UIEventType_Click, function(obj, context)
    self:ClickTypeMark(2)
  end)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.typeMark3, UIEventType_Click, function(obj, context)
    self:ClickTypeMark(3)
  end)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.typeMark4, UIEventType_Click, function(obj, context)
    self:ClickTypeMark(4)
  end)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.typeMark5, UIEventType_Click, function(obj, context)
    self:ClickTypeMark(5)
  end)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.typeMark6, UIEventType_Click, function(obj, context)
    self:ClickTypeMark(6)
  end)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.refreshBtn, UIEventType_Click, function(obj, context)
    self:reqRefresh()
  end)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.searchBtn, UIEventType_Click, function(obj, context)
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER", "SearchButton", "click", {search_keyword = ""})
    NewSearchBtn_OnClick()
  end)
end

function ctrl:reqRefresh()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER", "RefreshButton", "click")
  multiGameFeatureMgr:ReqMsg()
end

function ctrl:ScrollPageListCallback(obj, item)
  if not multiGameFeatureMgr:getV2HashTagNeedShow() then
    return
  end
  if self.listenerScrollValid then
    return
  end
  local pageScroll = obj:getScrollPane()
  local pageScrollHeight = pageScroll:getContentSize().height
  print("ScrollPageListCallback:", pageScroll:getPosY(), pageScrollHeight, pageScroll:isBottomMost())
  local nextSwitchIndex = 0
  if pageScroll:isBottomMost() then
    nextSwitchIndex = #multiGameFeatureMgr.cfg.modulesetting - 1
  else
    local maxLength = #multiGameFeatureMgr.cfg.modulesetting
    for i = maxLength, 1, -1 do
      local matchScrollHeight = self:calculateScrollHeight(i)
      if matchScrollHeight <= pageScroll:getPosY() then
        nextSwitchIndex = i - 1
        break
      end
    end
  end
  if self.oldSelectTag ~= nextSwitchIndex then
    local needReport = self.oldSelectTag
    self.oldSelectTag = nextSwitchIndex
    local selectIndex = multiGameFeatureServer:getHasRecent() and nextSwitchIndex or nextSwitchIndex + 1
    self.view.widgets.typeController:setSelectedIndex(selectIndex)
    local dataIndex = nextSwitchIndex + 1
    if needReport then
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "TabSwitch", "active", {
        standby4 = multiGameFeatureMgr.cfg.modulesetting[dataIndex].module_id or 1000,
        standby5 = 2
      })
    end
  end
  self:showItemReport(1)
end

function ctrl:v2GameFeature_PageListItemResource(index)
  print("v2GameFeature_PageListItemResource: ", index)
  if multiGameFeatureMgr:getV2FeatureABTestResult() == 2 then
    return "ui://multi_game_feature/item/mostVerTableItem"
  else
    return "ui://multi_game_feature/item/mostHorTableItem"
  end
end

function ctrl:OnShow()
  self.view:OnShow()
  self:RegisterEvents()
  self:RegisterUIEvents()
  if multiGameFeatureMgr:GetCanUseFeatureTable() and multiGameFeatureMgr.cfg and multiGameFeatureMgr.cfg.modulesetting then
    self.view:hideAllMarks()
    self.view:SetTableNum(0)
  end
  self.listenerScrollValid = false
end

function ctrl:Start()
end

function ctrl:Reset()
  self:UnRegisterEvents()
end

function ctrl:OnRemove()
end

function ctrl:RegisterEvents()
  print("has regist v2Game_GetConfig")
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MultiGame_GetConfig, self.OnGetConfig, self)
  eventMgr:register(EnumGameEvent.MultiGame_OpenPage, self.OpenPlayerInfo, self)
  eventMgr:register(EnumGameEvent.MultiGame_RefreshRoomInfo, self.onRefreshRoomInfos, self)
  eventMgr:register(GameEnum.eEvent.ePageClose, self.onPageClose, self)
end

function ctrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.MultiGame_GetConfig, self.OnGetConfig, self)
  eventMgr:unRegister(EnumGameEvent.MultiGame_ClosePage, self.OpenPlayerInfo, self)
  eventMgr:unRegister(EnumGameEvent.MultiGame_OpenPage, self.ClosePlayerInfo, self)
  eventMgr:unRegister(EnumGameEvent.MultiGame_RefreshRoomInfo, self.onRefreshRoomInfos, self)
  eventMgr:unRegister(GameEnum.eEvent.ePageClose, self.onPageClose, self)
end

function ctrl:OnEnterMap(eventName, mapId)
  print("upload enter map ", mapId)
  multiGameFeatureServer:ReportEnterMap(mapId)
end

function ctrl:pageListRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderTableItem(item, idx)
  item:setName(idx)
end

function ctrl:onPageClose(eventName, param)
  MiniLog("has invoke page close")
  if param.pageName == "ArchiveInfoFrameExCtrl" then
    multiGameFeatureServer:ReqConfig(true)
  end
  self.view:SetFrameLevelUp()
end

function ctrl:RenderMapItem(comp, idx, obj, tableItem)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    self.view:RenderMapItem(item, idx, tableItem)
    item:setName(idx)
  end
end

function ctrl:MapItemClick(obj, context)
  print("click mapItem ")
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local wid = item:getCustomData()
  ShowMiniWorksMapDetailByMapID(wid)
  getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3000)
  getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(3010)
end

function ctrl:ClosePlayerInfo()
  self.view:SetFrameLevelUp()
end

function ctrl:OpenPlayerInfo()
  self.view:SetFrameLevelDown()
end

function ctrl:onRefreshRoomInfos()
  print("logFeature onRefreshRoomInfos \228\184\187\229\138\168\229\136\183\230\150\176item")
  self.view:RefreshRoomInfos(multiGameFeatureMgr.cfg.roomInfos)
end

function ctrl:OnGetConfig()
  if multiGameFeatureMgr:GetCanUseFeatureTable() then
    print("v2GameFeatureMgr.cfg.modulesetting is", multiGameFeatureMgr.cfg.modulesetting)
    if multiGameFeatureMgr:getImmediatelyOpenFlag() then
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "-", "view", self:getReportTable())
    end
    self.view:SetTableNum(#multiGameFeatureMgr.cfg.modulesetting)
    self.view:UpdateTopTypeMarks(multiGameFeatureMgr.cfg.modulesetting)
    self.cacheScrollPosition = nil
  end
end

function ctrl:getReportTable()
  local reportTable = {
    slot = "",
    standby4 = "",
    standby5 = ""
  }
  local slotTable = {}
  local standBy4Table = {}
  for i, v in ipairs(multiGameFeatureMgr.cfg.modulesetting) do
    table.insert(slotTable, i)
    table.insert(standBy4Table, v.module_id or 1000)
  end
  reportTable.slot = table.concat(slotTable, ",")
  reportTable.standby4 = table.concat(standBy4Table, ",")
  for k, v in pairs(multiGameFeatureMgr.cfg.basesetting) do
    if v.hashtag_show then
      reportTable.standby5 = tostring(v.hashtag_show)
    end
  end
  return reportTable
end

function ctrl:ClickTypeMark(index)
  self.listenerScrollValid = true
  if not multiGameFeatureServer:getHasRecent() then
    index = index - 1
  end
  print("ClickTypeMark: ", index)
  self.oldSelectTag = index
  local pageScroll = self.view.widgets.pageList:getScrollPane()
  pageScroll:setPosY(self:calculateScrollHeight(index))
  self.listenerScrollValid = false
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "TabSwitch", "active", {
    standby4 = multiGameFeatureMgr.cfg.modulesetting[index].module_id or 1000,
    standby5 = 1
  })
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "HeadTab", "click", {
    standby4 = multiGameFeatureMgr.cfg.modulesetting[index].module_id or 1000
  })
end

function ctrl:calculateScrollHeight(index)
  if not self.cacheScrollPosition then
    self.cacheScrollPosition = {}
  elseif self.cacheScrollPosition["pos" .. index] and next(self.cacheScrollPosition["pos" .. index]) then
    return self.cacheScrollPosition["pos" .. index].offsetH
  end
  local offsetH = 0
  local pageScrollHeight = self.view.widgets.pageList:getScrollPane():getContentSize().height
  if index - 1 > #multiGameFeatureMgr.cfg.modulesetting then
    offsetH = pageScrollHeight
  elseif 1 < index then
    for i = 2, index do
      local renderData = multiGameFeatureMgr.cfg.modulesetting[i - 1]
      local elementSize = renderData.position_num and renderData.position_num or #renderData.maps
      if multiGameFeatureMgr:getV2FeatureABTestResult() == 2 then
        if multiGameFeatureServer:getHasRecent() and i == 2 then
          offsetH = offsetH + (46 + math.ceil(elementSize / 5) * 120)
        else
          offsetH = offsetH + (46 + math.ceil(elementSize / 3) * 255)
        end
      elseif multiGameFeatureServer:getHasRecent() and i == 2 then
        offsetH = offsetH + (46 + math.ceil(elementSize / 5) * 120)
      else
        offsetH = offsetH + (46 + math.ceil(elementSize / 2) * 140)
      end
    end
    offsetH = offsetH + (index - 1) * 15
  end
  if pageScrollHeight < offsetH then
    offsetH = pageScrollHeight
  end
  print("====####: ", index, offsetH, self.cacheScrollPosition)
  self.cacheScrollPosition["pos" .. index] = {offsetH = offsetH}
  return offsetH
end

function ctrl:showItemReport(typee)
  local listViewHeight = self.view.widgets.pageList:getViewHeight()
  if multiGameFeatureMgr:getV2FeatureABTestResult() == 2 then
    listViewHeight = listViewHeight + 5
  end
  local pageScroll = self.view.widgets.pageList:getScrollPane()
  local currPosy = pageScroll:getPosY()
  local maxShowPosy = currPosy + listViewHeight
  
  local function getShowRangeIndex()
    local maxIndex = 0
    local minIndex = 0
    local maxLength = #multiGameFeatureMgr.cfg.modulesetting
    for i = maxLength, 1, -1 do
      local currCalcHeight = self:calculateScrollHeight(i)
      if minIndex == 0 and currCalcHeight <= currPosy then
        minIndex = i
      end
      if maxIndex == 0 and currCalcHeight <= maxShowPosy then
        maxIndex = i
      end
    end
    return minIndex, maxIndex
  end
  
  local function getLineItemSize(index)
    if multiGameFeatureMgr:getV2FeatureABTestResult() == 2 then
      if multiGameFeatureServer:getHasRecent() and index == 1 then
        return 5
      else
        return 3
      end
    elseif multiGameFeatureServer:getHasRecent() and index == 1 then
      return 5
    else
      return 2
    end
  end
  
  local function getBaseHeight(index)
    if multiGameFeatureMgr:getV2FeatureABTestResult() == 2 then
      if index == 1 then
        return 110
      else
        return 245
      end
    elseif index == 1 then
      return 110
    else
      return 130
    end
  end
  
  local function generateReportData(minIndex, maxIndex, diffHeight)
    local reportData = {}
    local diffIndex = maxIndex - minIndex
    if not diffHeight then
      diffIndex = diffIndex <= 0 and maxIndex or minIndex
      local standb4Table = {}
      local cidTable = {}
      local slotTable = {}
      for i = minIndex, maxIndex do
        local modulePosY = self:calculateScrollHeight(i)
        local renderData = multiGameFeatureMgr.cfg.modulesetting[i]
        if not renderData or not renderData.maps then
          return
        end
        for j = 1, #renderData.maps do
          local itemIndex = math.ceil(j / getLineItemSize(i))
          local currItemPosy = modulePosY + 46 + itemIndex * getBaseHeight(i) + (itemIndex - 1) * 10
          if currItemPosy >= currPosy and currItemPosy <= maxShowPosy then
            local item = renderData.maps[j]
            table.insert(cidTable, item.wid)
            table.insert(slotTable, j)
            table.insert(standb4Table, renderData.module_id or 1000)
          end
        end
      end
      reportData.standby4 = table.concat(standb4Table, ",")
      reportData.cid = table.concat(cidTable, ",")
      reportData.slot = table.concat(slotTable, ",")
    else
      local moduleHeight = math.abs(diffHeight)
      if moduleHeight >= listViewHeight then
        local standb4Table = {}
        local cidTable = {}
        local slotTable = {}
        for i = minIndex, maxIndex do
          local modulePosY = self:calculateScrollHeight(i)
          local renderData = multiGameFeatureMgr.cfg.modulesetting[i]
          for j = 1, #renderData.maps do
            local itemIndex = math.ceil(j / getLineItemSize(i))
            local currItemPosy = modulePosY + 46 + itemIndex * getBaseHeight(i) + (itemIndex - 1) * 10
            if currItemPosy >= currPosy and currItemPosy <= maxShowPosy then
              local item = renderData.maps[j]
              table.insert(cidTable, item.wid)
              table.insert(slotTable, j)
              table.insert(standb4Table, renderData.module_id or 1000)
            end
          end
        end
        reportData.standby4 = table.concat(standb4Table, ",")
        reportData.cid = table.concat(cidTable, ",")
        reportData.slot = table.concat(slotTable, ",")
      elseif moduleHeight >= getBaseHeight(1) then
        local standb4Table = {}
        local cidTable = {}
        local slotTable = {}
        local curryRangeStartY = 0
        local curryRangEndY = 0
        if 0 < diffHeight then
          curryRangeStartY = self.oldScrollYposition + listViewHeight
          curryRangEndY = curryRangeStartY + diffHeight
        else
          curryRangEndY = self.oldScrollYposition
          curryRangeStartY = curryRangeStartY + diffHeight
          if curryRangEndY < 0 then
            curryRangeStartY = 0
          end
        end
        print("ttttt: showRange: ", curryRangeStartY, curryRangEndY)
        for i = minIndex, maxIndex do
          local modulePosY = self:calculateScrollHeight(i)
          print("ttttt: modulePosy", i, modulePosY)
          local renderData = multiGameFeatureMgr.cfg.modulesetting[i]
          for j = 1, #renderData.maps do
            local itemIndex = math.ceil(j / getLineItemSize(i))
            local currItemPosy = modulePosY + 46 + itemIndex * getBaseHeight(i) + (itemIndex - 1) * 10
            print("ttttt: currItemPosy", j, currItemPosy)
            if curryRangeStartY <= currItemPosy and curryRangEndY >= currItemPosy then
              local item = renderData.maps[j]
              table.insert(cidTable, item.wid)
              table.insert(slotTable, j)
              table.insert(standb4Table, renderData.module_id or 1000)
            end
          end
        end
        reportData.standby4 = next(standb4Table) and table.concat(standb4Table, ",") or nil
        reportData.cid = next(cidTable) and table.concat(cidTable, ",") or nil
        reportData.slot = next(slotTable) and table.concat(slotTable, ",") or nil
      end
    end
    return reportData
  end
  
  if not self.oldScrollYposition then
    local minIndex, maxIndex = getShowRangeIndex()
    local reporLog = generateReportData(minIndex, maxIndex)
    if reporLog and next(reporLog) then
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "SmallMapCard", "view", reporLog)
      self.oldScrollYposition = currPosy
    end
  else
    local diffHeight = currPosy - self.oldScrollYposition
    if listViewHeight <= math.abs(diffHeight) or math.abs(diffHeight) >= getBaseHeight(1) then
      local minIndex, maxIndex = getShowRangeIndex()
      local reporLog = generateReportData(minIndex, maxIndex, diffHeight)
      if reporLog and next(reporLog) then
        standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "SmallMapCard", "view", reporLog)
        self.oldScrollYposition = currPosy
      end
    end
  end
end

function ctrl:OnResume()
  self.view:AutoAdapterMiniLobbyScreen()
end
