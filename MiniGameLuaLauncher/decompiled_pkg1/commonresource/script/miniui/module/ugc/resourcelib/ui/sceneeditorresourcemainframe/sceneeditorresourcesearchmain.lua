local SceneEditorResourceSearchMain = ClassEx("SceneEditorResourceSearchMain")

function SceneEditorResourceSearchMain:Create(param)
  return ClassList.SceneEditorResourceSearchMain.new(param)
end

function SceneEditorResourceSearchMain:Init(param)
  self.root = param.view.root
  self.mask = param.mask
  self.OfficalTagSearch = false
  self.SelectedOfficalTagIndex = -1
  self.isSupportPinYin = false
  self:InitUI()
  self:RegisterUIEvents()
  self.recentSearchList = {}
  self.officalTagStringList = {}
  self:InitAllTagList()
  self:ClearSearchList()
end

function SceneEditorResourceSearchMain:RegisterUIEvents()
  self.evKeyClearInputBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.clearInputBtn, UIEventType_Click, function(obj, context)
    if self.ClearInputBtnClick then
      self:ClearInputBtnClick(obj, context)
    end
  end)
  self.evKeySearchBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchBtn, UIEventType_Click, function(obj, context)
    if self.SearchBtnClick then
      self:SearchBtnClick(obj, context)
    end
  end)
  self.evKeyRecentSearchListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelRecentSearchList, UIEventType_ClickItem, function(obj, context)
    if self.RecentSearchListClickItem then
      self:RecentSearchListClickItem(obj, context)
    end
  end)
  self.evKeyRecentSearchListItemRender = GetInst("MiniUIComponents"):setCallback(self.widgets.tagPanelRecentSearchList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecentSearchListItemRenderer then
      self:RecentSearchListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyClearRecentSearchBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelClearRecentSearchBtn, UIEventType_Click, function(obj, context)
    if self.ClearRecentSearchBtnClick then
      self:ClearRecentSearchBtnClick(obj, context)
    end
  end)
  self.evKeyOfficalTagListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelofficalTagStringList, UIEventType_ClickItem, function(obj, context)
    if self.officalTagStringListClickItem then
      self:officalTagStringListClickItem(obj, context)
    end
  end)
  self.evKeyOfficalTagListItemRender = GetInst("MiniUIComponents"):setCallback(self.widgets.tagPanelofficalTagStringList, "GList.itemRenderer", function(comp, idx, obj)
    if self.officalTagStringListItemRenderer then
      self:officalTagStringListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyInputBarKeyReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputBar, UIEventType_KeyReturn, function(obj, context)
    if self.InputBarKeyReturn then
      self:InputBarKeyReturn(obj, context)
    end
  end)
  self.evKeyInputBarTextChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputBar, UIEventType_TextChange, function(obj, context)
    if self.InputBarTextChange then
      self:InputBarTextChange(obj, context)
    end
  end)
  self.evKeyLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputBar, UIEventType_LostFocus, function(obj, context)
    if self.InputBarLostFocus then
      self:InputBarLostFocus(obj, context)
    end
  end)
end

function SceneEditorResourceSearchMain:InitUI()
  self.widgets = {}
  self.widgets.main = self.root:getChildByPath("search")
  self.widgets.clearInputBtn = self.widgets.main:getChild("clearInputBtn")
  self.widgets.searchBtn = self.widgets.main:getChild("searchBtn")
  self.widgets.tagPanel = self.widgets.main:getChild("tagPanel")
  self.widgets.tagPanelRecentSearchList = self.widgets.main:getChildByPath("tagPanel.recentSearchList")
  self.widgets.tagPanelClearRecentSearchBtn = self.widgets.main:getChildByPath("tagPanel.clearRecentSearchBtn")
  self.widgets.tagPanelofficalTagStringList = self.widgets.main:getChildByPath("tagPanel.officalTagList")
  self.widgets.inputBar = self.widgets.main:getChildByPath("inputBar")
  self.SearchRoot = self.widgets.main
  self.controlTagPanel = self.widgets.tagPanel:getController("cPanel")
  self.controlTagPanel:setSelectedIndex(1)
end

function SceneEditorResourceSearchMain:UnRegisterUIEvents()
  if self.evKeyClearInputBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.clearInputBtn, self.evKeyClearInputBtnClick)
    self.evKeyClearInputBtnClick = nil
  end
  if self.evKeySearchBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchBtn, self.evKeySearchBtnClick)
    self.evKeySearchBtnClick = nil
  end
  if self.evKeyRecentSearchListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelRecentSearchList, self.evKeyRecentSearchListClickItem)
    self.evKeyRecentSearchListClickItem = nil
  end
  if self.evKeyClearRecentSearchBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelClearRecentSearchBtn, self.evKeyClearRecentSearchBtnClick)
    self.evKeyClearRecentSearchBtnClick = nil
  end
  if self.evKeyOfficalTagListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelofficalTagStringList, self.evKeyOfficalTagListClickItem)
    self.evKeyOfficalTagListClickItem = nil
  end
  if self.evKeyInputBarKeyReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputBarKeyReturn)
    self.evKeyInputBarKeyReturn = nil
  end
  if self.evKeyInputBarTextChange then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputBarTextChange)
    self.evKeyInputBarTextChange = nil
  end
  if self.evKeyLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyLostFocus)
    self.evKeyLostFocus = nil
  end
end

function SceneEditorResourceSearchMain:RefreshSearchList()
  self:ClearSearchList()
  local libraryId = GetInst("ResourceLibDataManager"):GetLibrary()
  local libraryData = GetInst("ResourceLibDataManager"):GetLibraryData(libraryId)
  for page, pageList in ipairs(libraryData) do
    self.libraryItemDataList[page] = {}
    self.libraryItemNameList[page] = {}
    self.libraryItemDescList[page] = {}
    for fcID, fcList in pairs(pageList) do
      self.libraryItemDataList[page][fcID] = {}
      self.libraryItemNameList[page][fcID] = {}
      self.libraryItemDescList[page][fcID] = {}
      for i, data in ipairs(fcList) do
        self.libraryItemDataList[page][fcID][data.resourceID] = data
        self.libraryItemNameList[page][fcID][data.resourceID] = data.resourceName
        self.libraryItemDescList[page][fcID][data.resourceID] = data.resourceDesc
      end
    end
  end
end

function SceneEditorResourceSearchMain:OnShow()
  self.SearchRoot:setVisible(true)
  self.mask:setVisible(true)
  self:Refresh()
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_SEARCH", "-", "view", {
      standby2 = GetInst("ResourceLibDataManager"):GetLibrary()
    })
  end
end

function SceneEditorResourceSearchMain:OnHide()
  self.SearchRoot:setVisible(false)
  self.mask:setVisible(false)
  self:Reset()
end

function SceneEditorResourceSearchMain:Refresh()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  local text = self.widgets.inputBar:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  local isSearchMode = false
  if GetInst("UGCCommon") then
    isSearchMode = GetInst("UGCCommon"):IsSearching()
  end
  if isSearchMode then
    if #text <= 0 then
      self.OfficalTagSearch = false
      self.SelectedOfficalTagIndex = -1
    else
      self.widgets.clearInputBtn:setVisible(0 < #text)
    end
  else
    self:ClearInputBtnClick()
  end
  self:RefreshSearchList()
  self:RefreshInputBar()
  self:RefreshTagPanel()
end

function SceneEditorResourceSearchMain:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorResourceSearchMain:EventTab()
  local switch = {}
  return switch
end

function SceneEditorResourceSearchMain:RefreshInputBar()
  self.widgets.inputBar:setFocus(true)
end

function SceneEditorResourceSearchMain:RefreshTagPanel()
  if #self.recentSearchList > 0 then
    self.controlTagPanel:setSelectedIndex(1)
  else
    self.controlTagPanel:setSelectedIndex(0)
  end
end

function SceneEditorResourceSearchMain:ClearSearchList()
  self.officalTagDef = {}
  self.libraryItemDataList = {}
  self.libraryItemNameList = {}
  self.libraryItemDescList = {}
end

function SceneEditorResourceSearchMain:OnRemove()
  self:UnRegisterUIEvents()
  self.recentSearchList = nil
  self.officalTagStringList = nil
  self.officalTagCsvDef = nil
  self.itemDataList = nil
  self.itemNameList = nil
  self.itemDescList = nil
  self.itemNamePinyinList = nil
  self.itemDescPinyinList = nil
  self.itemNamePinyinInitialsList = nil
  self.itemDescPinyinInitialsList = nil
end

function SceneEditorResourceSearchMain:InitAllTagList()
  self.officalTagCsvDef = {
    {
      name = "\230\164\141\231\137\169",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 11
    },
    {
      name = "\233\163\159\231\137\169",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 12
    },
    {
      name = "\233\165\178\230\150\153",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 13
    },
    {
      name = "\231\148\181\232\183\175",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 22
    },
    {
      name = "\229\174\182\229\133\183",
      csvDef = "itemdef",
      field = "ClassificationType",
      val = 32
    }
  }
  self.officalTagCsvDef[1].name = GetS(100009)
  self.officalTagCsvDef[2].name = GetS(100007)
  self.officalTagCsvDef[3].name = GetS(100008)
  self.officalTagCsvDef[4].name = GetS(100017)
  self.officalTagCsvDef[5].name = GetS(100013)
  local list = getkv("SEResourceSearch_records") or {}
  self:FillRecentSearchTag(list)
  self:FillOfficalTag()
end

function SceneEditorResourceSearchMain:FillRecentSearchTag(list)
  self.recentSearchList = {}
  for key, value in pairs(list) do
    self.recentSearchList[key] = {
      name = value.name,
      isOfficalTag = value.isOfficalTag
    }
  end
  self.widgets.tagPanelRecentSearchList:setNumItems(#self.recentSearchList)
end

function SceneEditorResourceSearchMain:FillOfficalTag()
  self.widgets.tagPanelofficalTagStringList:setNumItems(#self.officalTagCsvDef)
end

function SceneEditorResourceSearchMain:AddRecentSearchTag(text, tagState)
  for index, value in ipairs(self.recentSearchList) do
    if value.name == text and value.isOfficalTag == self.OfficalTagSearch then
      return
    end
  end
  table.insert(self.recentSearchList, 1, {
    name = text,
    isOfficalTag = self.OfficalTagSearch
  })
  if #self.recentSearchList > 10 then
    self.recentSearchList[11] = nil
  end
  setkv("SEResourceSearch_records", self.recentSearchList)
  self.widgets.tagPanelRecentSearchList:setNumItems(#self.recentSearchList)
  self:RefreshTagPanel()
end

function SceneEditorResourceSearchMain:SearchBtnClick(obj, context)
  local text = self.widgets.inputBar:getText()
  text = string.gsub(text, "^%s*(.-)%s*$", "%1")
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  if string.len(text) <= 0 then
    ShowGameTips(GetS(21739), 3)
    return
  end
  self:OnHide()
  local resDataList, resFirstClassifyList = self:Search(text)
  self:AddRecentSearchTag(text)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.show_search_result, {
    DataList = resDataList,
    FirstClassifyList = resFirstClassifyList,
    SearchText = text
  })
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_SEARCH", "Searchbutton", "click", {
      standby1 = text,
      standby2 = GetInst("ResourceLibDataManager"):GetLibrary()
    })
  end
end

function SceneEditorResourceSearchMain:OnSearch()
  self:RefreshSearchList()
  self:SearchBtnClick()
end

function SceneEditorResourceSearchMain:RecentSearchListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.recentSearchList[idx + 1] then
    local text = DefMgr:filterString(self.recentSearchList[idx + 1].name, false)
    item:setText(text)
  end
end

function SceneEditorResourceSearchMain:officalTagStringListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    item:setText(self.officalTagCsvDef[idx + 1].name)
  end
end

function SceneEditorResourceSearchMain:SearchString(text)
  local resList = {}
  for page, pageList in ipairs(self.libraryItemNameList) do
    resList[page] = {}
    for fcID, fcList in pairs(self.libraryItemNameList[page]) do
      local data = {}
      data.ItemNameList = self.libraryItemNameList[page][fcID]
      data.ItemDescList = self.libraryItemDescList[page][fcID]
      resList[page][fcID] = SearchAlgorithm.Search(text, data, false)
    end
  end
  return resList
end

function SceneEditorResourceSearchMain:SearchOfficalTag(text)
  local resList = {}
  if self.officalTagCsvDef then
    for key, value in pairs(self.officalTagCsvDef) do
      if value.name == text then
        local tagData = value
        for page, pageList in ipairs(self.libraryItemDataList) do
          resList[page] = {}
          for fcID, fcList in pairs(self.libraryItemDataList[page]) do
            resList[page][fcID] = {}
            for k, v in pairs(self.libraryItemDataList[page][fcID]) do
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

function SceneEditorResourceSearchMain:SearchResultMerge(destList, srcList)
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

function SceneEditorResourceSearchMain:processSearchList(searchList)
  local resDataList = {}
  local resFirstClassify = {}
  for page, pageList in ipairs(searchList) do
    for fcID, fcList in pairs(searchList[page]) do
      for index, value in ipairs(searchList[page][fcID]) do
        if self.libraryItemDataList[page][fcID][value] then
          table.insert(resDataList, self.libraryItemDataList[page][fcID][value])
          resFirstClassify[fcID] = page
        end
      end
    end
  end
  return resDataList, resFirstClassify
end

function SceneEditorResourceSearchMain:Search(text)
  local resList = self:SearchString(text)
  local resTagList = self:SearchOfficalTag(text)
  local resList = self:SearchResultMerge(resList, resTagList)
  return self:processSearchList(resList)
end

function SceneEditorResourceSearchMain:ClearRecentSearchBtnClick(obj, context)
  self:FillRecentSearchTag({})
  self:RefreshTagPanel()
  setkv("SEResourceSearch_records", self.recentSearchList)
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_SEARCH", "Historytabclear", "click")
  end
end

function SceneEditorResourceSearchMain:RecentSearchListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  local tagIndex = self.widgets.tagPanelRecentSearchList:getChildIndex(item) + 1
  self.OfficalTagSearch = self.recentSearchList[tagIndex].isOfficalTag
  self.SelectedOfficalTagIndex = -1
  if self.OfficalTagSearch then
    for key, value in pairs(self.officalTagCsvDef) do
      if value.name == text then
        self.SelectedOfficalTagIndex = key
      end
    end
    if self.SelectedOfficalTagIndex == -1 then
      self.OfficalTagSearch = false
      self.recentSearchList[tagIndex].isOfficalTag = false
    end
  end
  self:SearchBtnClick(obj, context)
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_SEARCH", "Recentsearchlabel", "click", {
      standby1 = text,
      standby2 = GetInst("ResourceLibDataManager"):GetLibrary()
    })
  end
end

function SceneEditorResourceSearchMain:officalTagStringListClickItem(obj, context)
  local item = context:getData()
  local btn = tolua.cast(item, "miniui.GButton")
  local text = btn:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  self.OfficalTagSearch = true
  self.SelectedOfficalTagIndex = self.widgets.tagPanelofficalTagStringList:getChildIndex(btn) + 1
  self:SearchBtnClick(obj, context)
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_SEARCH", "Label", "click", {
      standby1 = text,
      standby2 = GetInst("ResourceLibDataManager"):GetLibrary()
    })
  end
end

function SceneEditorResourceSearchMain:ClearInputBtnClick(obj, context)
  self:SetInputBarText("")
  self.OfficalTagSearch = false
  self.SelectedOfficalTagIndex = -1
end

function SceneEditorResourceSearchMain:InputBarKeyReturn(obj, context)
  self:SearchBtnClick(obj, context)
end

function SceneEditorResourceSearchMain:InputBarTextChange(obj, context)
  local text = self.widgets.inputBar:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  self.widgets.clearInputBtn:setVisible(0 < #text)
  if self.OfficalTagSearch then
    self.OfficalTagSearch = false
    self.SelectedOfficalTagIndex = -1
  end
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.widgets.inputBar:setText(clampedText)
  end
end

function SceneEditorResourceSearchMain:SetInputBarText(text)
  self.widgets.inputBar:setText(text)
  self.widgets.clearInputBtn:setVisible(0 < #text)
end

function SceneEditorResourceSearchMain:InputBarLostFocus(obj, context)
end

function SceneEditorResourceSearchMain:SearchOfficalTagOneItem(tagData, k, v, list)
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

function SceneEditorResourceSearchMain:IsUIVisible()
  return self.SearchRoot:isVisible()
end

function SceneEditorResourceSearchMain:ClampString(str)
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
