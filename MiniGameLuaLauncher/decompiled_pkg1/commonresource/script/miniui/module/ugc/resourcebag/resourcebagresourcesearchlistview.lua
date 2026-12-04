local ResourceBagResourceSearchListView = ClassEx("ResourceBagResourceSearchListView")

function ResourceBagResourceSearchListView:Create(param)
  return ClassList.ResourceBagResourceSearchListView.new(param)
end

function ResourceBagResourceSearchListView:Init(param)
  self.root = param.root
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  self:InitUI()
end

function ResourceBagResourceSearchListView:SetModel(model)
  self.model = model
  self:InitAllTagList()
end

function ResourceBagResourceSearchListView:InitUI()
  self.widgets = {}
  self.key = {}
  self.widgets.styleList = self.root:getChild("styleList")
  self.key.styleListItemClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.styleList, UIEventType_ClickItem, function(obj, context)
    self:StyleListItemClick(obj, context)
  end)
  self.key.styleListTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.styleList, UIEventType_TouchBegin, function(obj, context)
    self:DropMousePickItem()
  end)
  self.styleListIndex = {}
  self.widgets.list = self.root:getChild("list")
  self.widgets.list:setVirtual()
  self.widgets.list:setMovePass(true)
  self.bScrolling = false
  GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemProvider", function(comp, index)
    return self:ListItemProvider(comp, index)
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    self:ListItemRenderer(comp, idx, obj)
  end)
  self.LIST_INTERVAL = 35
  self.widgets.scrollPane = self.widgets.list:getScrollPane()
  if self.widgets.scrollPane then
    self.widgets.scrollPane:setScrollStep(self.LIST_INTERVAL)
    GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.list)
  end
  if GetClientInfo():isMobile() then
    local scrollPane = self.widgets.list:getScrollPane()
    if scrollPane then
      local scrollBar = scrollPane:getVtScrollBar()
      if scrollBar then
        GetInst("MiniUIEventDispatcher"):addEventListener(scrollBar, UIEventType_TouchBegin, cc.handler(self, function()
          GetClientInfo():vibrate(10)
        end))
      end
    end
  end
  self.widgets.tagPanel = self.root:getChild("tagPanel")
  self.key.tagPanelTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanel, UIEventType_TouchBegin, cc.handler(self, self.OnTagPanelTouchBegin))
  self.widgets.tagPanelRecentSearchList = self.root:getChildByPath("tagPanel.recentSearchList")
  self.key.RecentSearchListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelRecentSearchList, UIEventType_ClickItem, function(obj, context)
    if self.RecentSearchListClickItem then
      self:RecentSearchListClickItem(obj, context)
    end
  end)
  self.key.RecentSearchListItemRender = GetInst("MiniUIComponents"):setCallback(self.widgets.tagPanelRecentSearchList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecentSearchListItemRenderer then
      self:RecentSearchListItemRenderer(comp, idx, obj)
    end
  end)
  self.widgets.tagPanelClearRecentSearchBtn = self.root:getChildByPath("tagPanel.clearRecentSearchBtn")
  self.key.tagPanelClearRecentSearchBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelClearRecentSearchBtn, UIEventType_Click, function(obj, context)
    if self.ClearRecentSearchBtnClick then
      self:ClearRecentSearchBtnClick(obj, context)
    end
  end)
  self.widgets.tagPanelofficalTagStringList = self.root:getChildByPath("tagPanel.officalTagList")
  self.key.OfficalTagStringClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelofficalTagStringList, UIEventType_ClickItem, function(obj, context)
    if self.officalTagStringListClickItem then
      self:officalTagStringListClickItem(obj, context)
    end
  end)
  self.key.OfficalTagListItemRender = GetInst("MiniUIComponents"):setCallback(self.widgets.tagPanelofficalTagStringList, "GList.itemRenderer", function(comp, idx, obj)
    if self.officalTagStringListItemRenderer then
      self:officalTagStringListItemRenderer(comp, idx, obj)
    end
  end)
  self.controlTagPanel = self.widgets.tagPanel:getController("cPanel")
  self.controlTagPanel:setSelectedIndex(1)
  self.widgets.searchInput = self.root:getChild("searchInput")
  self.key.InputKeyReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchInput, UIEventType_KeyReturn, function(obj, context)
    if self.InputBarKeyReturn then
      self:InputBarKeyReturn(obj, context)
    end
  end)
  self.key.InputTextChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchInput, UIEventType_TextChange, function(obj, context)
    if self.InputBarTextChange then
      self:InputBarTextChange(obj, context)
    end
  end)
  self.key.InputGainFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchInput, UIEventType_GainFocus, function(obj, context)
    if self.InputBarGainFocus then
      self:InputBarGainFocus(obj, context)
    end
  end)
  self.key.InputLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchInput, UIEventType_LostFocus, function(obj, context)
    if self.InputBarLostFocus then
      self:InputBarLostFocus(obj, context)
    end
  end)
  self.widgets.searchCloseBtn = self.root:getChild("searchCloseBtn")
  self.key.searchCloseBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchCloseBtn, UIEventType_Click, function(obj, context)
    if self.ClearInputBtnClick then
      self:ClearInputBtnClick(obj, context)
    end
  end)
  self.widgets.bgMask = self.root:getChild("bgMask")
  self.key.bgMask = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.bgMask, UIEventType_Click, function(obj, context)
    self:DropMousePickItem()
  end)
  self.widgets.tip = self.root:getChild("tip")
  self.widgets.empty = self.root:getChild("empty")
  self.widgets.emptyTip = self.root:getChild("emptyTip")
  self.key.listTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_TouchEnd, cc.handler(self, self.OnListTouchEnd))
end

function ResourceBagResourceSearchListView:OnRemove()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.styleList, self.key.styleListItemClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.styleList, self.key.styleListTouchBegin)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listScroll)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listScrollEnd)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listTouchEnd)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.key.listMouseWheel)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.addBtn, self.key.addBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.libBtn, self.key.libBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.key.closeBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchBtn, self.key.searchBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchCancelBtn, self.key.searchCancelBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelRecentSearchList, self.key.RecentSearchListClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelClearRecentSearchBtn, self.key.tagPanelClearRecentSearchBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelofficalTagStringList, self.key.OfficalTagStringClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchInput, self.key.InputKeyReturn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchInput, self.key.InputTextChange)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchInput, self.key.InputGainFocus)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchInput, self.key.InputLostFocus)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchCloseBtn, self.key.searchCloseBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.bgMask, self.key.bgMask)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanel, self.key.tagPanelTouchBegin)
  self.key = {}
end

function ResourceBagResourceSearchListView:ShowSearch()
  if not self.model then
    return
  end
  self.model:RefreshSearchList()
  self:SearchBtnClick()
  self.widgets.searchInput:setFocus(true)
end

function ResourceBagResourceSearchListView:HideSearch()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function ResourceBagResourceSearchListView:SearchBtnClick(obj, context)
  local text = self.widgets.searchInput:getText()
  text = string.gsub(text, "^%s*(.-)%s*$", "%1")
  text = DefMgr:filterString(text, false)
  self.widgets.searchInput:setText(text)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if string.len(text) <= 0 then
    return
  end
  self:DropMousePickItem()
  GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_BACKPACK", "BackpackSearch", "search", {search_keyword = text})
  local resDataList, resFirstClassifyList = self:Search(text)
  self:AddRecentSearchTag(text)
  self:ShowSearchResult({
    DataList = resDataList,
    FirstClassifyList = resFirstClassifyList,
    SearchText = text
  })
end

function ResourceBagResourceSearchListView:RefreshTagPanel()
  if not self.model then
    return
  end
  local recentSearchList = self.model:GetRecentSearchList()
  if 0 < #recentSearchList then
    self.controlTagPanel:setSelectedIndex(1)
  else
    self.controlTagPanel:setSelectedIndex(0)
  end
end

function ResourceBagResourceSearchListView:InitAllTagList()
  if not self.model then
    return
  end
  self.model:InitAllTagList()
  self:FillRecentSearchTag()
  self:FillOfficalTag()
end

function ResourceBagResourceSearchListView:FillRecentSearchTag()
  local recentSearchList = self.model:GetRecentSearchList()
  self.widgets.tagPanelRecentSearchList:setNumItems(#recentSearchList)
end

function ResourceBagResourceSearchListView:FillOfficalTag()
  local officalTagCsvDef = self.model:GetOfficalTagCsvDef()
  self.widgets.tagPanelofficalTagStringList:setNumItems(#officalTagCsvDef)
end

function ResourceBagResourceSearchListView:AddRecentSearchTag(text)
  if not self.model then
    return
  end
  self.model:AddRecentSearchTag(text)
  local recentSearchList = self.model:GetRecentSearchList()
  self.widgets.tagPanelRecentSearchList:setNumItems(#recentSearchList)
  self:RefreshTagPanel()
end

function ResourceBagResourceSearchListView:RecentSearchListItemRenderer(comp, idx, obj)
  if not self.model then
    return
  end
  local recentSearchList = self.model:GetRecentSearchList()
  local item = tolua.cast(obj, "miniui.GButton")
  if item and recentSearchList[idx + 1] then
    local text = DefMgr:filterString(recentSearchList[idx + 1].name, false)
    item:setText(text)
  end
end

function ResourceBagResourceSearchListView:officalTagStringListItemRenderer(comp, idx, obj)
  if not self.model then
    return
  end
  local officalTagCsvDef = self.model:GetOfficalTagCsvDef()
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    item:setText(officalTagCsvDef[idx + 1].name)
  end
end

function ResourceBagResourceSearchListView:SearchString(text)
  if not self.model then
    return
  end
  local resList = {}
  local libraryItemNameList = self.model:GetNameList()
  local libraryItemDescList = self.model:GetDescList()
  for page, pageList in ipairs(libraryItemNameList) do
    resList[page] = {}
    for fcID, fcList in pairs(libraryItemNameList[page]) do
      local data = {}
      data.ItemNameList = libraryItemNameList[page][fcID]
      data.ItemDescList = libraryItemDescList[page][fcID]
      resList[page][fcID] = SearchAlgorithm.Search(text, data, false)
    end
  end
  return resList
end

function ResourceBagResourceSearchListView:SearchOfficalTag(text)
  if not self.model then
    return
  end
  local resList = {}
  local libraryItemDataList = self.model:GetDataList()
  local officalTagCsvDef = self.model:GetOfficalTagCsvDef()
  if officalTagCsvDef then
    for key, value in pairs(officalTagCsvDef) do
      if value.name == text then
        local tagData = value
        for page, pageList in ipairs(libraryItemDataList) do
          resList[page] = {}
          for fcID, fcList in pairs(libraryItemDataList[page]) do
            resList[page][fcID] = {}
            for k, v in pairs(libraryItemDataList[page][fcID]) do
              self:SearchOfficalTagOneItem(tagData, k, v, resList[page][fcID])
            end
          end
        end
        break
      end
    end
  end
  return resList
end

function ResourceBagResourceSearchListView:SearchResultMerge(destList, srcList)
  local check = {}
  for page, pageList in ipairs(destList) do
    check[page] = {}
    for fcID, fcList in pairs(destList[page]) do
      check[page][fcID] = {}
      for index, value in ipairs(destList[page][fcID]) do
        check[page][fcID][value] = true
      end
    end
  end
  for page, pageList in ipairs(srcList) do
    for fcID, fcList in pairs(srcList[page]) do
      for index, value in ipairs(srcList[page][fcID]) do
        if not check[page][fcID][value] then
          table.insert(destList[page][fcID], value)
        end
      end
    end
  end
  return destList
end

function ResourceBagResourceSearchListView:processSearchList(searchList)
  if not self.model then
    return
  end
  local resDataList = {}
  local resFirstClassify = {}
  local libraryItemDataList = self.model:GetDataList()
  for page, pageList in ipairs(searchList) do
    for fcID, fcList in pairs(searchList[page]) do
      for index, value in ipairs(searchList[page][fcID]) do
        if libraryItemDataList[page][fcID][value] then
          table.insert(resDataList, libraryItemDataList[page][fcID][value])
          resFirstClassify[fcID] = page
        end
      end
    end
  end
  return resDataList, resFirstClassify
end

function ResourceBagResourceSearchListView:Search(text)
  local resList = self:SearchString(text)
  local resTagList = self:SearchOfficalTag(text)
  local resList = self:SearchResultMerge(resList, resTagList)
  return self:processSearchList(resList)
end

function ResourceBagResourceSearchListView:ClearRecentSearchBtnClick(obj, context)
  if not self.model then
    return
  end
  self.model:ClearRecentSearchList()
  self:RefreshTagPanel()
end

function ResourceBagResourceSearchListView:RecentSearchListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.searchInput:setText(text)
  local tagIndex = self.widgets.tagPanelRecentSearchList:getChildIndex(item) + 1
  if not self.model then
    return
  end
  local recentSearchList = self.model:GetRecentSearchList()
  local officalTagCsvDef = self.model:GetOfficalTagCsvDef()
  self.OfficalTagSearch = recentSearchList[tagIndex].isOfficalTag
  self.SelectedOfficalTagIndex = -1
  if self.OfficalTagSearch then
    for key, value in pairs(officalTagCsvDef) do
      if value.name == text then
        self.SelectedOfficalTagIndex = key
      end
    end
    if self.SelectedOfficalTagIndex == -1 then
      self.OfficalTagSearch = false
      recentSearchList[tagIndex].isOfficalTag = false
    end
  end
  self:SearchBtnClick(obj, context)
end

function ResourceBagResourceSearchListView:officalTagStringListClickItem(obj, context)
  local item = context:getData()
  local btn = tolua.cast(item, "miniui.GButton")
  local text = btn:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.searchInput:setText(text)
  self.OfficalTagSearch = true
  self.SelectedOfficalTagIndex = self.widgets.tagPanelofficalTagStringList:getChildIndex(btn) + 1
  self:SearchBtnClick(obj, context)
end

function ResourceBagResourceSearchListView:InputBarKeyReturn(obj, context)
  self:SearchBtnClick(obj, context)
end

function ResourceBagResourceSearchListView:InputBarTextChange(obj, context)
  local text = self.widgets.searchInput:getText()
  text = string.gsub(text, "[\r\n]+", "")
  text = DefMgr:filterString(text, false)
  self.widgets.searchInput:setText(text)
  if #text == 0 then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.widgets.styleList:setVisible(false)
    self.widgets.list:setVisible(false)
    self.widgets.tip:setVisible(false)
    self.widgets.tagPanel:setVisible(true)
  end
  if self.OfficalTagSearch then
    self.OfficalTagSearch = false
    self.SelectedOfficalTagIndex = -1
  end
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.widgets.searchInput:setText(clampedText)
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    if self.model and self.model:GetIsShow() then
      self:SearchBtnClick()
      self.schedulerKey = nil
    end
  end, 1, 0, 0, false)
end

function ResourceBagResourceSearchListView:SetInputBarText(text)
  self.widgets.searchInput:setText(text)
end

function ResourceBagResourceSearchListView:InputBarGainFocus(obj, context)
  local text = self.widgets.searchInput:getText()
  text = string.gsub(text, "[\r\n]+", "")
  self.widgets.searchInput:setText(text)
  self:DropMousePickItem()
end

function ResourceBagResourceSearchListView:InputBarLostFocus(obj, context)
end

function ResourceBagResourceSearchListView:SearchOfficalTagOneItem(tagData, k, v, list)
  local itemInItemDefCsv = v and v.firstClassify < 5
  if tagData.csvDef == "itemdef" and type(k) == "number" and 0 <= k and itemInItemDefCsv then
    local itemDef = ItemDefCsv:get(k)
    if itemDef then
      if tagData.field == "ClassificationType" then
        local num = itemDef:getClassificationTypeNum()
        for i = 0, num - 1 do
          if itemDef:getClassificationType(i) == tagData.val then
            table.insert(list, k)
            break
          end
        end
      elseif tagData.field == "Version" and itemDef.Version == tagData.val then
        table.insert(list, k)
      end
    end
  end
end

function ResourceBagResourceSearchListView:ClampString(str)
  local resStr = str
  local lenInByte = #str
  local count = 0
  local i = 1
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    if byteCount == 3 then
      count = count + 3
    else
      count = count + 1
    end
    if 24 <= count then
      resStr = string.sub(resStr, 1, i - 1)
      break
    end
  end
  return resStr
end

function ResourceBagResourceSearchListView:ShowSearchResult(resList)
  if not self.model then
    return
  end
  self.model:SetCurStyleIndex(1)
  self.model:SetSearchResult(resList)
  local SearchResult = self.model:GetSearchResult()
  self.widgets.list:setSelectedIndex(-1)
  local dataList = SearchResult.dataList
  if dataList and 0 < #dataList then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.widgets.styleList:setVisible(true)
    self.widgets.list:setVisible(true)
    self.widgets.tip:setVisible(true)
    self:RefreshTipText(SearchResult.searchText)
    self:RefreshStyleList()
    self:RefreshItemList()
  else
    self.widgets.empty:setVisible(true)
    self.widgets.emptyTip:setVisible(true)
    self.widgets.styleList:setVisible(false)
    self.widgets.list:setVisible(false)
  end
  self.widgets.tagPanel:setVisible(false)
end

function ResourceBagResourceSearchListView:RefreshStyleList()
  if not self.model then
    return
  end
  local SearchResult = self.model:GetSearchResult()
  local dataList = SearchResult.fcList
  local count = #dataList
  if not self.widgets.styleList then
    return
  end
  local children = self.widgets.styleList:getChildren()
  if count > #children then
    for index = 1, count - #children do
      local item = self.widgets.styleList:addItemFromPool()
    end
  elseif count < #children then
    for index = 1, #children - count do
      self.widgets.styleList:removeChildAt(#children - index)
    end
  end
  children = self.widgets.styleList:getChildren()
  for index = 1, #children do
    local item = children[index]
    if index <= count then
      local data = dataList[index]
      self:RefreshStyleUI(item, data)
      item:setCustomData(data.classifyID)
    end
  end
  local styleListIndex = self.model:GetCurStyleIndex()
  self.widgets.styleList:setSelectedIndex(styleListIndex - 1)
end

function ResourceBagResourceSearchListView:RefreshStyleUI(item, data)
  self:UpdateStyleIcon(item, data)
end

function ResourceBagResourceSearchListView:UpdateStyleIcon(item, data)
  if data then
    if 0 == data.classifyID then
      item:setIcon(string.format("ui://ugc_common/icon/icon_search_all"))
    else
      item:setIcon(string.format("ui://ugc_common/icon/icon_search_%d", data.classifyID))
    end
    local icon = item:getChild("icon")
    icon:setColor({
      r = 113,
      g = 159,
      b = 170
    })
  end
end

function ResourceBagResourceSearchListView:StyleListItemClick(obj, context)
  if not self.model then
    return
  end
  local styleListIndex = self.widgets.styleList:getSelectedIndex() + 1
  self.model:SetCurStyleIndex(styleListIndex)
  local children = self.widgets.styleList:getChildren()
  local item = children[styleListIndex]
  if item then
    local secondClassifyID = item:getCustomData()
    self.model:SetSecondClassifyID(secondClassifyID)
    self:RefreshItemList()
  end
end

function ResourceBagResourceSearchListView:RefreshStyleListItemSelect(secondClassifyID)
  local children = self.widgets.styleList:getChildren()
  local selectedIndex
  for index, child in ipairs(children) do
    local curClassifyID = child:getCustomData()
    if curClassifyID == secondClassifyID then
      selectedIndex = index
      break
    end
  end
  if selectedIndex then
    self.widgets.styleList:setSelectedIndex(selectedIndex - 1)
  end
end

function ResourceBagResourceSearchListView:RefreshItemList()
  if not self.model then
    return
  end
  self.model:RefreshItemData()
  local num = self.model:GetItemDataNum()
  self.widgets.list:setNumItems(num)
end

function ResourceBagResourceSearchListView:ListItemProvider(comp, index)
  if not self.model then
    return "ui://ugc_resourcebag/ListItem"
  end
  local data = self.model:GetItemDataByIndex(index + 1)
  if not data then
    return "ui://ugc_resourcebag/ListItem"
  end
  if data.type == 1 then
    return "ui://ugc_resourcebag/ListTitle"
  elseif data.type == 2 then
    return "ui://ugc_resourcebag/ListItem"
  elseif data.type == 3 then
    return "ui://ugc_resourcebag/ListItem"
  elseif data.type == 4 then
    if data.data.isTitle then
      return "ui://ugc_resourcebag/ListTitle"
    else
      return "ui://ugc_resourcebag/ListItem"
    end
  elseif data.type == 5 then
    return "ui://ugc_resourcebag/ListItem"
  end
  return "ui://ugc_resourcebag/ListItem"
end

function ResourceBagResourceSearchListView:ListItemRenderer(comp, index, obj)
  if not self.model then
    return ""
  end
  local data = self.model:GetItemDataByIndex(index + 1)
  if not data then
    return
  end
  local itemNode = tolua.cast(obj, "miniui.GButton")
  if not itemNode then
    return
  end
  if itemNode.newItemKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(itemNode, itemNode.newItemKey)
    itemNode.newItemKey = nil
  end
  if itemNode.uploadItemKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(itemNode, itemNode.uploadItemKey)
    itemNode.uploadItemKey = nil
  end
  if itemNode.luaScript and itemNode.luaScript.SetCustomData then
    itemNode.luaScript:SetCustomData({
      itemData = data.data,
      libID = self.curLibrary,
      disable = true
    })
  end
  itemNode:setName(string.format("midList_%d_%d", data.type, index))
  if data.type == 1 then
    self:RefreshMidListTitle(itemNode, data.data, data.type, index)
  elseif data.type == 2 then
    self:RefreshMidListItemShortcut(itemNode, data.data, data.type)
  elseif data.type == 3 then
  elseif data.type == 4 then
    self:RefreshEmptyItem(itemNode, data.data, data.type)
  elseif data.type == 5 then
  end
end

function ResourceBagResourceSearchListView:RefreshMidListTitle(item, data, type, index)
  item:setVisible(true)
  local tx = data.titleText or ""
  item:setTitle(tx)
  self:SetItemCustomData(item, data, type)
  local line = item:getChild("line")
  if line then
    line:setWidth(self.widgets.list:getWidth() - 20)
    if index == 0 then
      line:setVisible(false)
    else
      line:setVisible(true)
    end
  end
end

function ResourceBagResourceSearchListView:RefreshEmptyItem(item, data, type)
  item:setVisible(false)
  local itemLuaScript = item.luaScript
  if itemLuaScript and itemLuaScript.SetCustomData then
    itemLuaScript:SetCustomData({itemData = data})
  end
  self:SetItemCustomData(item, data, type)
end

function ResourceBagResourceSearchListView:RefreshMidListItemShortcut(item, data, type)
  if data then
    item:setVisible(true)
    local icon = item:getChild("icon_item")
    icon:setVisible(true)
    if icon and data.resourceID then
      self:RefreshItemIcon(icon, data)
      local itemLuaScript = item.luaScript
      if not itemLuaScript then
        item.luaScript = ClassList.ResourceBagItem.new({
          node = item,
          parentNode = self.widgets.list
        })
        itemLuaScript = item.luaScript
      end
      self:SetItemCustomData(item, data, type)
      itemLuaScript:SetCustomData({itemData = data, isSearch = true})
      itemLuaScript:Refresh(item)
    end
  end
end

function ResourceBagResourceSearchListView:SetItemCustomData(item, itemData, dataType)
  if type(itemData.resourceID) == "number" then
    item:setCustomData({
      itemId = itemData.resourceID,
      type = dataType,
      data = itemData
    })
  else
    item:setCustomData({
      itemId = 0,
      type = dataType,
      data = itemData
    })
  end
end

function ResourceBagResourceSearchListView:OnListTouchEnd(obj, context)
  if self.ClickItem then
    self.ClickItem = false
  else
    self:DropMousePickItem()
  end
end

function ResourceBagResourceSearchListView:OnTagPanelTouchBegin(obj, context)
  self:DropMousePickItem()
end

function ResourceBagResourceSearchListView:RefreshItemIcon(gloaderComponent, itemData)
  if not gloaderComponent or tolua.type(gloaderComponent) ~= "miniui.GLoader" or type(itemData) ~= "table" then
    return
  end
  if not itemData.firstClassify then
    return
  end
  local firstClassifyID = itemData.firstClassify
  gloaderComponent:setCustomData("")
  if firstClassifyID == SceneEditorResourceDef.firstClassType.block or firstClassifyID == SceneEditorResourceDef.firstClassType.item or firstClassifyID == SceneEditorResourceDef.firstClassType.play or firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
    if not itemData.resourceID then
      return
    end
    if itemData.uuid and itemData.InvolvedID and firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
      MiniuiSetActorIcon(gloaderComponent, itemData.InvolvedID)
    elseif firstClassifyID == SceneEditorResourceDef.firstClassType.actor and GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
      MiniuiSetActorIcon(gloaderComponent, itemData.resourceID)
    else
      local def = ItemDefCsv:get(itemData.resourceID)
      if def == nil then
        return
      end
      if IsDyeableBlockLua(def.ID) then
        local defaultid = GetDefaultBlockId2(def.ID)
        MiniuiSetItemIcon(defaultid or def.ID, gloaderComponent)
        local tempr = 255
        local tempg = 255
        local tempb = 255
        local color = itemData.colorValue or 0
        if color ~= -1 or color ~= 0 then
          tempb = color % 256
          tempg = color / 256 % 256
          tempr = color / 65536 % 256
        end
        gloaderComponent:setColor({
          r = tempr,
          g = tempg,
          b = tempb
        })
      else
        MiniuiSetItemIcon(def.ID, gloaderComponent)
        gloaderComponent:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.buff then
    if not itemData.resourceIcon then
      return
    end
    local iconLibDef = DefMgr:getIconLibDef(itemData.resourceIcon)
    if iconLibDef then
      local bufIconPath = ""
      local buffFilePath = SceneEditorResourceDef.statusIconFilePath[iconLibDef.Type]
      if buffFilePath then
        bufIconPath = "ui/" .. buffFilePath .. "/" .. iconLibDef.IconName .. ".png"
      end
      if bufIconPath then
        gloaderComponent:setIcon(bufIconPath)
      end
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.craft or firstClassifyID == SceneEditorResourceDef.firstClassType.furnace then
    if not itemData.resourceIcon then
      return
    end
    local furnaceIconName = itemData.resourceIcon
    if furnaceIconName then
      MiniuiSetItemIcon(furnaceIconName, gloaderComponent)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.npcPlot then
    if not itemData.resourceIcon then
      return
    end
    local plotIconName = itemData.resourceIcon
    local delimiterIndex = string.find(plotIconName, "_")
    if delimiterIndex == nil then
      MiniuiSetItemIcon(200, gloaderComponent)
      return
    end
    local plotId = string.sub(plotIconName, delimiterIndex + 1, -1)
    if plotId == nil then
      return
    end
    if string.find(plotIconName, "mob") then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLOT_ACTOR_ICON_PATH .. plotId .. SceneEditorResourceDef.defaultResPath.PICTURE_SUFFIX)
    else
      MiniuiSetItemIcon(plotId, gloaderComponent)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.UI then
    if itemData.resourceIcon and gFunc_isStdioFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.music then
    if not itemData.resType then
      return
    end
    local audioType = itemData.resType
    if audioType == CUSTOM_SOUND_TYPE then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_COMMON_DEFAULT_PIC)
    elseif audioType == CUSTOM_MIDI_TYPE then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_MIDI_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.modPackage then
    if itemData.resourceIcon and gFunc_isStdioFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    elseif itemData.resourceIcon and gFunc_isFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.motion then
    if not (itemData.fileName and ARMotionCapture) or not ARMotionCapture.GetSingleMotionData then
      return
    end
    local motionData = ARMotionCapture:GetSingleMotionData(itemData.fileName)
    if motionData and motionData.DataType == MotionDataType.GROUP then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.MODEL_MOTION_GROUP_DEFAULT_PIC)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.MODEL_MOTION_SINGLE_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.pic then
    if not itemData.resId then
      return
    end
    local customPictureId = itemData.resId
    if customPictureId then
      MiniuiSetCustomPicIcon(gloaderComponent, customPictureId)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.UNKOWN_DEFAULT_PIC)
    end
  end
end

function ResourceBagResourceSearchListView:RefreshTipText(tx)
  if self.widgets.tip then
    self.widgets.tip:setText(GetS(13078, tx))
  end
end

function ResourceBagResourceSearchListView:ClearInputBtnClick(obj, context)
  local text = self.widgets.searchInput:getText()
  text = string.gsub(text, "[\r\n]+", "")
  if text == "" then
    if self.msgHandler then
      self.msgHandler:dispatcher(SceneEditorUIDef.common.hide_resource_bag_search)
    end
    return
  end
  self:SetInputBarText("")
  self.OfficalTagSearch = false
  self.SelectedOfficalTagIndex = -1
  self:InputBarTextChange()
end

function ResourceBagResourceSearchListView:OnBagItemTouchEnd()
  self.ClickItem = true
end

function ResourceBagResourceSearchListView:DropMousePickItem()
  UIEndDrag("MousePickItem")
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_shortcut_check_item)
end

function ResourceBagResourceSearchListView:ProcessOnShowTips()
  self.widgets.searchInput:setFocus(false)
end
