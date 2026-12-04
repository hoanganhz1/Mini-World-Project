local SceneEditorResourceSearchList = ClassEx("SceneEditorResourceSearchList")

function SceneEditorResourceSearchList:Create(param)
  return ClassList.SceneEditorResourceSearchList.new(param)
end

function SceneEditorResourceSearchList:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorResourceSearchList:EventTab()
  local switch = {
    [SceneEditorResourceDef.event.single_check_item_data] = function(eventName, param)
      if self.parent and self.parent.model:GetIsSearching() then
        for index = 1, #self.allListData do
          if self.allListData[index].data.firstClassifyID ~= param.data.firstClassifyID or self.allListData[index].data.resourceID ~= param.data.resourceID then
            self.allListData[index].data.isSingleSelect = false
          end
        end
        self.msgHandler:dispatcher(SceneEditorResourceDef.event.single_check_item, {
          data = param.data,
          isSearch = true
        })
      end
    end,
    [SceneEditorUIDef.common.update_resource_list] = function()
    end
  }
  return switch
end

function SceneEditorResourceSearchList:Init(param)
  local view = param.view
  self.parent = param.ctrl
  self.root = param.view.root
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self:InitData()
  self:InitUI()
end

function SceneEditorResourceSearchList:InitData()
  self.data = {}
  self.pageIndex = 1
  self.firstClassifyID = {}
  self.searchPageCount = 0
  self.allListData = {}
end

function SceneEditorResourceSearchList:InitUI()
  print("SceneEditorResourceSearchList:InitUI 2")
  self.widgets = {}
  self.url = {}
  self.key = {}
  self.widgets.main = self.root:getChildByPath("main.searchList")
  self.bScrolling = false
  self.widgets.list = self.widgets.main:getChild("midlist")
  self.widgets.list:setVirtual()
  self.widgets.list:setMovePass(true)
  self.widgets.list:setClickPass(true)
  GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemProvider", function(comp, index)
    return self:MidListItemProvider(comp, index)
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:MidlistItemRenderer(comp, idx, obj)
  end)
  self.widgets.leftList = self.widgets.main:getChild("leftlist")
  self.widgets.leftList:setVirtual()
  GetInst("MiniUIComponents"):setCallback(self.widgets.leftList, "GList.itemRenderer", function(comp, idx, obj)
    self:LeftlistItemRenderer(comp, idx, obj)
  end)
  self.widgets.degreeBar = self.widgets.main:getChild("degreeBar")
  if self.widgets.degreeBar then
    self.widgets.degreeBarList = self.widgets.degreeBar:getChild("list")
  end
  self.widgets.itemTitle = self.widgets.main:getChild("itemTitle")
  if self.widgets.itemTitle and self.widgets.itemTitle.getResourceURL then
    self.url.itemTitle = self.widgets.itemTitle:getResourceURL()
  end
  self.widgets.itemShortcut = self.widgets.main:getChild("itemShortcut")
  if self.widgets.itemShortcut and self.widgets.itemShortcut.getResourceURL then
    self.url.itemShortcut = self.widgets.itemShortcut:getResourceURL()
  end
  self.widgets.itemThumbnail = self.widgets.main:getChild("itemThumbnail")
  if self.widgets.itemThumbnail and self.widgets.itemThumbnail.getResourceURL then
    self.url.itemThumbnail = self.widgets.itemThumbnail:getResourceURL()
  end
  self.widgets.itemShortcutNew = self.widgets.main:getChild("itemShortcutNew")
  if self.widgets.itemShortcutNew and self.widgets.itemShortcutNew.getResourceURL then
    self.url.itemShortcutNew = self.widgets.itemShortcutNew:getResourceURL()
  end
  self.widgets.itemThumbnailNew = self.widgets.main:getChild("itemThumbnailNew")
  if self.widgets.itemThumbnailNew and self.widgets.itemThumbnailNew.getResourceURL then
    self.url.itemThumbnailNew = self.widgets.itemThumbnailNew:getResourceURL()
  end
  self.widgets.empty = self.widgets.main:getChild("empty")
  self.widgets.emptyBkg = self.widgets.main:getChild("emptyBkg")
  self.widgets.emptyText = self.widgets.main:getChild("emptyText")
end

function SceneEditorResourceSearchList:Refresh()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function SceneEditorResourceSearchList:RefreshUI(param)
  self.allListData = {}
  self.pageIndex = 1
  self:FormatSearchData(param)
  self:RefreshLeftData()
end

function SceneEditorResourceSearchList:FormatSearchData(param)
  self.data.originSearchListData = param.DataList
  local searchFirstClassifyList = param.FirstClassifyList
  self.data.searchListData = {}
  self.data.searchFirstClassifyList = {}
  local page = 1
  local pageID = 1
  self.data.searchFirstClassifyList[page] = {}
  table.insert(self.data.searchFirstClassifyList[page], {
    classifyID = -1,
    classifyString = GetS(3820)
  })
  for firstClassifyID, pageIdx in pairs(searchFirstClassifyList) do
    if pageID ~= pageIdx then
      page = page + 1
      self.data.searchFirstClassifyList[page] = {}
    end
    local dataList = GetInst("ResourceLibDataManager"):GetFirstClassifyConfig(pageIdx)
    for _, value in pairs(dataList) do
      if value.classifyID == firstClassifyID then
        table.insert(self.data.searchFirstClassifyList[page], {
          classifyID = value.classifyID,
          classifyString = value.classifyString
        })
      end
    end
  end
  self.searchPageCount = page
  for index, item in ipairs(self.data.originSearchListData) do
    for pageIdx = 1, self.searchPageCount do
      if not self.data.searchListData[pageIdx] then
        self.data.searchListData[pageIdx] = {}
      end
      local firstClassifyID = item.firstClassify
      for key, value in ipairs(self.data.searchFirstClassifyList[pageIdx]) do
        if firstClassifyID ~= -1 and value.classifyID == firstClassifyID then
          if not self.data.searchListData[pageIdx][firstClassifyID] then
            self.data.searchListData[pageIdx][firstClassifyID] = {}
          end
          table.insert(self.data.searchListData[pageIdx][firstClassifyID], item)
        end
      end
    end
  end
end

function SceneEditorResourceSearchList:GetPageIndexAndFirstClassify()
  local pageIndex = self.pageIndex
  local firstClassifyID = self.firstClassifyID[pageIndex]
  return pageIndex, firstClassifyID
end

function SceneEditorResourceSearchList:RefreshLeftData()
  local pageCount = self.searchPageCount
  for pageIdx = 1, pageCount do
    local dataList = {}
    dataList = self.data.searchFirstClassifyList[pageIdx]
    table.sort(dataList, function(a, b)
      return a.classifyID < b.classifyID
    end)
    if not self.firstClassifyID[pageIdx] then
      self.firstClassifyID[pageIdx] = -1
    end
  end
  self.widgets.leftList:setNumItems(pageCount)
  self.widgets.leftList:setClickPass(true)
  local pageIndex, firstClassifyID = self:GetPageIndexAndFirstClassify()
  self:PageTo(0, false)
  self.widgets.degreeBar:setVisible(1 < pageCount)
  self.widgets.degreeBarList:removeChildren()
  for pageIdx = 1, pageCount do
    local point = self.widgets.degreeBarList:addItemFromPool()
    if point then
      point:setCustomData(pageIdx)
      GetInst("MiniUIEventDispatcher"):addEventListener(point, UIEventType_Click, function()
        self:PageTo(pageIdx, true)
      end)
    end
  end
  self:RefreshDegreeBar(pageIndex)
  self:RefreshMidlist(pageIndex, firstClassifyID)
end

function SceneEditorResourceSearchList:RefreshDegreeBar(pageIndex)
  local children = self.widgets.degreeBarList:getChildren()
  for index, value in ipairs(children) do
    local pageIdx = value:getCustomData()
    local controller = value:getController("status")
    if controller then
      controller:setSelectedIndex(pageIdx == pageIndex and 1 or 0)
    end
  end
end

function SceneEditorResourceSearchList:LeftlistItemRenderer(comp, idx, obj)
  local dataList = self.data.searchFirstClassifyList[idx + 1]
  if dataList and type(dataList) == "table" then
    self:RefreshFirstClassify(obj, dataList, idx + 1)
  end
end

function SceneEditorResourceSearchList:RefreshFirstClassify(obj, dataList, pageIndex)
  obj = tolua.cast(obj, "miniui.GButton")
  local switch = G_CheckObjectUIShowEnable()
  local itemNode = obj or tolua.cast(arg2, "miniui.GButton")
  local list = itemNode:getChild("list")
  if list then
    list:removeChildren()
    for index, data in pairs(dataList) do
      local item
      if data.classifyID ~= 16 or switch then
        item = list:addItemFromPool()
      end
      if item and data then
        local curClassifyID = self.firstClassifyID[pageIndex]
        local select = item:getChild("select")
        if select then
          select:setVisible(data.classifyID == curClassifyID)
        end
        item:setTitle(data.classifyString)
        if item.listenerKey then
          GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.listenerKey)
        end
        item.listenerKey = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
          self:OnLeftListItemDown(data.classifyID, obj)
        end)
        item:setCustomData(data.classifyID)
      end
    end
  end
end

function SceneEditorResourceSearchList:OnLeftListItemDown(firstClassifyID, obj)
  local pageIndex = self.pageIndex
  self.firstClassifyID[pageIndex] = firstClassifyID
  if obj and obj.getParent then
    local parent = obj:getParent()
    if parent then
      local children = parent:getChildren()
      for _, child in ipairs(children) do
        local select = child:getChild("select")
        local index = child:getCustomData()
        if select then
          select:setVisible(index == firstClassifyID)
        end
      end
    end
  end
  self:RefreshMidlist(pageIndex, firstClassifyID)
  self:RefreshDegreeBar(pageIndex)
end

function SceneEditorResourceSearchList:OnLeftListScroll(context)
  local scroll = self.widgets.leftList:getScrollPane()
  local pageIndex = self.pageIndex
  if scroll and scroll.getPageY then
    local p = scroll:getPageY() + 1
    if p ~= pageIndex then
      self.pageIndex = p
      pageIndex = p
      local firstClassifyID = self.firstClassifyID[pageIndex]
      self:RefreshMidlist(pageIndex, firstClassifyID)
      self:RefreshDegreeBar(pageIndex)
    end
  end
end

function SceneEditorResourceSearchList:PageTo(pageIndex, isAni)
end

function SceneEditorResourceSearchList:RefreshMidlist(pageIndex, firstClassifyID)
  local dataList = {}
  local isAll = false
  local classifyID = firstClassifyID
  if classifyID == -1 then
    dataList = self.data.originSearchListData
    isAll = true
  end
  if not isAll and self.data.searchListData and self.data.searchListData[pageIndex] and self.data.searchListData[pageIndex][classifyID] then
    dataList = self.data.searchListData[pageIndex][classifyID]
  end
  if classifyID ~= -1 then
    GetInst("SceneEditorResourceUIHelp"):SetFirstClassify(firstClassifyID)
  end
  if dataList then
    self.widgets.list:setAlign(0)
    self.widgets.list:setVerticalAlign(0)
    self.widgets.list:scrollToView(0, false)
    local iconFormat = 0
    if dataList[1] then
      iconFormat = dataList[1].iconFormat
      local columnNum, gap = self:GetColumn(iconFormat)
      self.widgets.list:setColumnCount(columnNum)
      self.widgets.list:setColumnGap(gap)
    else
      local columnNum, gap = self:GetColumn(iconFormat)
      self.widgets.list:setColumnCount(columnNum)
      self.widgets.list:setColumnGap(gap)
    end
    self:FormatAllListData(dataList, isAll)
    self.widgets.list:setNumItems(#self.allListData)
    self:SetEmptyVisible(0 == #self.allListData)
  else
    self.widgets.list:setNumItems(0)
    self:SetEmptyVisible(true)
  end
end

function SceneEditorResourceSearchList:FormatAllListData(dataList, isAll)
  local formatDataList = self:FillFormatDataList(dataList, isAll)
  self.allListData = self:FillAllDataList(formatDataList)
end

function SceneEditorResourceSearchList:FillFormatDataList(dataList, isAll)
  local addItemRecode = {}
  local formatDataList = {}
  local _firstClassify = 0
  local isFirstData = true
  for _, value in pairs(dataList) do
    if isAll then
      if not formatDataList[value.firstClassify] then
        formatDataList[value.firstClassify] = {}
        for index, secondList in ipairs(self.data.searchFirstClassifyList) do
          for index, second in ipairs(secondList) do
            if second.classifyID == value.firstClassify then
              local titleText = second.classifyString
              local data = {
                firstClassify = value.firstClassify,
                secondClassify = 0,
                titleText = titleText
              }
              table.insert(formatDataList[value.firstClassify], {type = 1, data = data})
            end
          end
        end
      end
      table.insert(formatDataList[value.firstClassify], {type = 2, data = value})
    else
      if not formatDataList[1] then
        formatDataList[1] = {}
      end
      table.insert(formatDataList[1], {type = 2, data = value})
    end
  end
  return formatDataList
end

function SceneEditorResourceSearchList:FillAllDataList(formatDataList, iconFormat)
  local allListData = {}
  local min = 65536
  local dataIndex = 1
  local lastNum = 0
  local lastIconFormat = 0
  local lastFirstClassify
  local columnNum, gap = self:GetColumn(iconFormat)
  local lenght = table.num_pairs(formatDataList)
  for index = 1, lenght do
    for key, value in pairs(formatDataList) do
      if key < min then
        min = key
      end
    end
    local list = formatDataList[min]
    if 0 < lastNum and lastFirstClassify then
      local tmpColumnNum = columnNum
      if 0 ~= tmpColumnNum then
        local need = tmpColumnNum - lastNum % tmpColumnNum
        if tmpColumnNum > need then
          for idx = 1, need do
            local data = {
              firstClassify = lastFirstClassify,
              isTitle = false,
              iconFormat = lastIconFormat
            }
            allListData[dataIndex] = {type = 4, data = data}
            dataIndex = dataIndex + 1
          end
        end
      end
      lastNum = 0
      lastIconFormat = 0
      lastFirstClassify = nil
    end
    for _, value in pairs(list) do
      allListData[dataIndex] = value
      dataIndex = dataIndex + 1
      if value.type == 1 then
        for idx = 1, columnNum - 1 do
          local data = {firstClassify = lastFirstClassify, isTitle = true}
          allListData[dataIndex] = {type = 4, data = data}
          dataIndex = dataIndex + 1
        end
      elseif value.type == 2 or value.type == 3 then
        lastNum = lastNum + 1
        lastFirstClassify = value.data.firstClassify
        lastIconFormat = value.data.iconFormat
      end
    end
    formatDataList[min] = nil
    min = 65536
  end
  return allListData
end

function SceneEditorResourceSearchList:GetColumn(iconFormat)
  local columnNum = 8
  local gap = 4
  local listWidth = self.widgets.list:getWidth()
  local listItemWidth = self.widgets.itemShortcut:getWidth()
  if iconFormat == 1 then
    listItemWidth = self.widgets.itemThumbnail:getWidth()
  end
  if 0 < listWidth and 0 < listItemWidth then
    columnNum = math.floor(listWidth / listItemWidth)
    if 0 == listWidth % listItemWidth and 1 < columnNum then
      columnNum = columnNum - 1
      gap = listItemWidth / (columnNum - 1)
    else
      local maxGap = listWidth % listItemWidth
      gap = maxGap / (columnNum - 1)
      if iconFormat == 1 then
        gap = maxGap / (columnNum + 1)
      end
    end
  end
  return columnNum, gap
end

function SceneEditorResourceSearchList:MidlistItemRenderer(comp, idx, obj)
  local data = self.allListData[idx + 1]
  obj = tolua.cast(obj, "miniui.GButton")
  local itemNode = obj or tolua.cast(arg2, "miniui.GButton")
  if data and itemNode then
    data.data.mainListIdx = idx
    itemNode:setName(string.format("midList_%d_%d", data.type, idx))
    if data.type == 1 then
      self:RefreshMidListTitle(itemNode, data.data)
    elseif data.type == 2 then
      if data.data.iconFormat == 0 then
        self:RefreshMidListItemShortcut(itemNode, data.data)
      elseif data.data.iconFormat == 1 then
        self:RefreshMidListItemThumb(itemNode, data.data)
      end
    elseif data.type == 3 then
      if data.data.iconFormat == 0 then
        self:RefreshMidListItemShortcutNew(itemNode)
      elseif data.data.iconFormat == 1 then
        self:RefreshMidListItemThumbNew(itemNode)
      end
    elseif data.type == 4 then
      self:RefreshEmptyItem(itemNode, data.data)
    end
  end
end

function SceneEditorResourceSearchList:MidListItemProvider(comp, index)
  local data = self.allListData[index + 1]
  if not data then
    return "ui://ugc_sceneeditor/ItemTitle"
  end
  if data.type == 1 then
    if self.url.itemTitle then
      return self.url.itemTitle
    else
      return "ui://ugc_sceneeditor/ItemTitle"
    end
  elseif data.type == 2 then
    if data.data.iconFormat == 0 then
      if self.url.itemShortcut then
        return self.url.itemShortcut
      else
        return "ui://ugc_sceneeditor/ItemShortcut"
      end
    elseif data.data.iconFormat == 1 then
      if self.url.itemThumbnail then
        return self.url.itemThumbnail
      else
        return "ui://ugc_sceneeditor/ItemThumbnail"
      end
    end
  elseif data.type == 3 then
    if data.data.iconFormat == 0 then
      if self.url.itemShortcutNew then
        return self.url.itemShortcutNew
      else
        return "ui://ugc_sceneeditor/ItemShortcutNew"
      end
    elseif data.data.iconFormat == 1 then
      if self.url.itemThumbnailNew then
        return self.url.itemThumbnailNew
      else
        return "ui://ugc_sceneeditor/ItemThumbnailNew"
      end
    end
  elseif data.type == 4 then
    if data.data.isTitle then
      if self.url.itemTitle then
        return self.url.itemTitle
      else
        return "ui://ugc_sceneeditor/ItemTitle"
      end
    elseif data.data.iconFormat == 0 then
      if self.url.itemShortcutNew then
        return self.url.itemShortcutNew
      else
        return "ui://ugc_sceneeditor/ItemShortcutNew"
      end
    elseif data.data.iconFormat == 1 then
      if self.url.itemThumbnailNew then
        return self.url.itemThumbnailNew
      else
        return "ui://ugc_sceneeditor/ItemThumbnailNew"
      end
    end
  end
  return "ui://ugc_sceneeditor/ItemTitle"
end

function SceneEditorResourceSearchList:RefreshMidListTitle(item, data)
  item:setVisible(true)
  local title = item:getChild("title")
  item:setVisible(true)
  local tx = data.titleText or ""
  title:setText(tx .. ":")
end

function SceneEditorResourceSearchList:RefreshMidListItemShortcut(item, data)
  if data then
    item:setVisible(true)
    local icon = item:getChild("icon_item")
    icon:setVisible(true)
    if icon and data.resourceID then
      SceneEditorUIInterface:HotFixMvcClass("SceneEditorBackpackItem", true)
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.SceneEditorBackpackItem.new({
          node = item,
          parentNode = self.widgets.list
        })
        itemLuaScript = item.luaScript
      end
      local curLib = GetInst("ResourceLibDataManager"):GetLibrary()
      item:setCustomData({
        itemId = data.resourceID
      })
      itemLuaScript:SetCustomData({
        itemData = data,
        libID = curLib,
        isSearch = true
      })
      itemLuaScript:Refresh(item)
    end
  end
end

function SceneEditorResourceSearchList:RefreshMidListItemShortcutNew(item)
  item:setVisible(true)
end

function SceneEditorResourceSearchList:RefreshMidListItemThumb(item, data)
  if data then
    item:setVisible(true)
    if data.resourceID then
      SceneEditorUIInterface:HotFixMvcClass("SceneEditorBackpackItem", true)
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.SceneEditorBackpackItem.new({
          node = item,
          parentNode = self.widgets.list
        })
        itemLuaScript = item.luaScript
      end
      local curLib = GetInst("ResourceLibDataManager"):GetLibrary()
      item:setCustomData({
        itemId = data.resourceID
      })
      itemLuaScript:SetCustomData({
        itemData = data,
        libID = curLib,
        isSearch = true
      })
      itemLuaScript:Refresh(item)
    end
  end
end

function SceneEditorResourceSearchList:RefreshMidListItemThumbNew(item)
  item:setVisible(true)
end

function SceneEditorResourceSearchList:RefreshEmptyItem(item, data)
  item:setVisible(false)
  local itemLuaScript = item.luaScript
  if itemLuaScript and itemLuaScript.SetCustomData then
    itemLuaScript:SetCustomData({itemData = data})
  end
end

function SceneEditorResourceSearchList:SetEmptyVisible(bShow)
  if self.widgets.empty then
    self.widgets.empty:setVisible(bShow)
  end
  if self.widgets.emptyBkg then
    self.widgets.emptyBkg:setVisible(bShow)
  end
  if self.widgets.emptyText then
    self.widgets.emptyText:setVisible(bShow)
  end
  if self.widgets.list then
    self.widgets.list:setVisible(not bShow)
  end
end

function SceneEditorResourceSearchList:OnMidListScroll(context)
  if not context then
    return
  end
  local input = context:getInput()
  if not self.bScrolling and input and input:getMouseWheelDelta() <= 0 then
    local touch = input:getTouch()
    local delta = touch:getDelta()
    if 0 < math.abs(delta.x) and 0 < math.abs(delta.y) then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_list_scroll_start)
    end
  end
  self.bScrolling = true
  if getglobal("MItemTipsFrame"):IsShown() then
    if 0 < getglobal("MItemTipsFrame"):GetClientID() then
      return
    end
    CurSelectGridIndex = -1
    HideMTipsInfo()
  end
end

function SceneEditorResourceSearchList:OnMidListScrollEnd(context)
  self.bScrolling = false
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_list_scroll_end)
end
