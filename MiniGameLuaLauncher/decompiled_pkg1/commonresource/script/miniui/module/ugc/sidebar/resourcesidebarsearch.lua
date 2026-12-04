local ResourceSidebarSearch = ClassEx("ResourceSidebarSearch")

function ResourceSidebarSearch:Create(param)
  return ClassList.ResourceSidebarSearch.new(param)
end

function ResourceSidebarSearch:Init(param)
  self.sideBarCtrl = param.ctrl
  self.root = param.view.root
  self.mask = param.mask
  self.model = param.model
  self.OfficalTagSearch = false
  self.SelectedOfficalTagIndex = -1
  self.isSupportPinYin = false
  self.data = {}
  self.searchIndex = -1
  self:InitUI()
  self:RegisterUIEvents()
  self.recentSearchList = {}
  self.officalTagStringList = {}
  self.SearchResult = {}
  self:InitAllTagList()
  self:ClearSearchList()
end

function ResourceSidebarSearch:RegisterUIEvents()
  self.key = {}
  GetInst("MiniUIComponents"):setCallback(self.widgets.typeList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TypeListItemRenderer then
      self:TypeListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_ClickItem, function(obj, context)
    if self.TypeListClickItem then
      self:TypeListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ItemListItemRenderer then
      self:ItemListItemRenderer(comp, idx, obj)
    end
  end)
  if self.key.itemListClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.itemList, self.key.itemListClick)
    self.key.itemListClick = nil
  end
  self.key.itemListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.itemList, UIEventType_ClickItem, function(obj, context)
    if self.ItemListClickItem then
      self:ItemListClickItem(obj, context)
    end
  end)
  self.evKeycloseBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.sideBarCtrl then
      self.sideBarCtrl:OnMaskBtnClick()
    end
  end)
  self.evKeyRecentSearchListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelRecentSearchList, UIEventType_ClickItem, function(obj, context)
    if self.RecentSearchListClickItem then
      self:RecentSearchListClickItem(obj, context)
    end
  end)
  self.evKeyRecentSearchListItemRender = GetInst("MiniUIComponents"):setCallback(self.widgets.tagPanelRecentSearchList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecentSearchListItemRenderer then
      self:RecentSearchListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeytagPanelClearRecentSearchBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelClearRecentSearchBtn, UIEventType_Click, function(obj, context)
    if self.ClearRecentSearchBtnClick then
      self:ClearRecentSearchBtnClick(obj, context)
    end
  end)
  self.evKeyOfficalTagStringClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tagPanelofficalTagStringList, UIEventType_ClickItem, function(obj, context)
    if self.officalTagStringListClickItem then
      self:officalTagStringListClickItem(obj, context)
    end
  end)
  self.evKeyOfficalTagListItemRender = GetInst("MiniUIComponents"):setCallback(self.widgets.tagPanelofficalTagStringList, "GList.itemRenderer", function(comp, idx, obj)
    if self.officalTagStringListItemRenderer then
      self:officalTagStringListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyInputKeyReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputBar, UIEventType_KeyReturn, function(obj, context)
    if self.InputBarKeyReturn then
      self:InputBarKeyReturn(obj, context)
    end
  end)
  self.evKeyInputTextChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputBar, UIEventType_TextChange, function(obj, context)
    if self.InputBarTextChange then
      self:InputBarTextChange(obj, context)
    end
  end)
  self.evKeyInputGainFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputBar, UIEventType_GainFocus, function(obj, context)
    if self.InputBarGainFocus then
      self:InputBarGainFocus(obj, context)
    end
  end)
  self.evKeyInputLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputBar, UIEventType_LostFocus, function(obj, context)
    if self.InputBarLostFocus then
      self:InputBarLostFocus(obj, context)
    end
  end)
end

function ResourceSidebarSearch:InitUI()
  self.widgets = {}
  self.widgets.main = self.root:getChildByPath("search")
  self.widgets.closeBtn = self.widgets.main:getChild("closeBtn")
  self.widgets.tagPanel = self.widgets.main:getChild("tagPanel")
  self.widgets.tagPanelRecentSearchList = self.widgets.main:getChildByPath("tagPanel.recentSearchList")
  self.widgets.tagPanelClearRecentSearchBtn = self.widgets.main:getChildByPath("tagPanel.clearRecentSearchBtn")
  self.widgets.tagPanelofficalTagStringList = self.widgets.main:getChildByPath("tagPanel.officalTagList")
  self.widgets.inputBar = self.widgets.main:getChildByPath("inputBar")
  self.SearchRoot = self.widgets.main
  self.controlTagPanel = self.widgets.tagPanel:getController("cPanel")
  self.controlTagPanel:setSelectedIndex(1)
  self.widgets.typeList = self.widgets.main:getChild("typeList")
  self.widgets.itemList = self.widgets.main:getChild("itemList")
  self.widgets.empty = self.widgets.main:getChild("empty")
  self.widgets.emptyTip = self.widgets.main:getChild("emptyTip")
end

function ResourceSidebarSearch:UnRegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.itemList, self.key.itemListClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelClearRecentSearchBtn, self.evKeytagPanelClearRecentSearchBtn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelRecentSearchList, self.evKeyRecentSearchListClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tagPanelofficalTagStringList, self.evKeyOfficalTagStringClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeycloseBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputKeyReturn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputTextChange)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputGainFocus)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputLostFocus)
  self.key.itemListClick = nil
  self.evKeyRecentSearchListClick = nil
  self.evKeyOfficalTagStringClick = nil
  self.evKeycloseBtnClick = nil
  self.evKeyInputKeyReturn = nil
  self.evKeyInputTextChange = nil
  self.evKeyInputLostFocus = nil
end

function ResourceSidebarSearch:RefreshSearchList()
  self:ClearSearchList()
  local libraryData = GetInst("ResourceLibDataManager"):GetSidebarData()
  local isFilterObject = false
  if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
    libraryData = self:FilterData(libraryData)
    isFilterObject = true
  end
  for page, pageList in ipairs(libraryData) do
    self.libraryItemDataList[page] = {}
    self.libraryItemNameList[page] = {}
    self.libraryItemDescList[page] = {}
    for fcID, fcList in pairs(pageList) do
      self.libraryItemDataList[page][fcID] = {}
      self.libraryItemNameList[page][fcID] = {}
      self.libraryItemDescList[page][fcID] = {}
      for i, data in ipairs(fcList) do
        if not self.model.m_filterResData[data.resourceID] and (data.firstClassify ~= SceneEditorResourceDef.firstClassType.object or isFilterObject) then
          self.libraryItemDataList[page][fcID][data.resourceID] = data
          self.libraryItemNameList[page][fcID][data.resourceID] = data.resourceName
          self.libraryItemDescList[page][fcID][data.resourceID] = data.resourceDesc
        end
      end
    end
  end
end

function ResourceSidebarSearch:FilterData(libraryData)
  local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
  if libraryData[1] and params and params.menufilter then
    local data = {}
    local pageData = {}
    data[1] = pageData
    for i = 1, #libraryData[1] do
      if params.menufilter[i] then
        local tb = {}
        if params.menufilter[i] == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL then
          for j = 1, #libraryData[1][i] do
            tb[j] = copy_table(libraryData[1][i][j])
            if i == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ACTOR_EGG then
              self.model:ChangEggDataToActor(tb[j])
            end
          end
        else
          for j = 1, #libraryData[1][i] do
            if params.menufilter[i][libraryData[1][i][j].secondClassify] then
              local td = copy_table(libraryData[1][i][j])
              table.insert(tb, td)
              if i == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ACTOR_EGG then
                self.model:ChangEggDataToActor(td)
              end
            end
          end
        end
        table.insert(pageData, tb)
      end
    end
    return data
  end
  return libraryData
end

function ResourceSidebarSearch:OnShow()
  self.SearchRoot:setVisible(true)
  self:Refresh()
end

function ResourceSidebarSearch:OnHide()
  self.SearchRoot:setVisible(false)
  self:Reset()
end

function ResourceSidebarSearch:Refresh()
  local text = self.widgets.inputBar:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  local isSearchMode = false
  repeat
    if isSearchMode and #text <= 0 then
      self.OfficalTagSearch = false
      self.SelectedOfficalTagIndex = -1
    else
    end
    break -- pseudo-goto
  until true
  self:RefreshSearchList()
  self:RefreshInputBar()
  self:RefreshTagPanel()
end

function ResourceSidebarSearch:Reset()
end

function ResourceSidebarSearch:RefreshInputBar()
  self.widgets.inputBar:setFocus(true)
end

function ResourceSidebarSearch:RefreshTagPanel()
  if not self.recentSearchList then
    return
  end
  if #self.recentSearchList > 0 then
    self.controlTagPanel:setSelectedIndex(1)
  else
    self.controlTagPanel:setSelectedIndex(0)
  end
end

function ResourceSidebarSearch:ClearSearchList()
  self.officalTagDef = {}
  self.libraryItemDataList = {}
  self.libraryItemNameList = {}
  self.libraryItemDescList = {}
end

function ResourceSidebarSearch:OnRemove()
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

function ResourceSidebarSearch:InitAllTagList()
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
  local list = getkv("ResourceSideBarSearch_records") or {}
  self:FillRecentSearchTag(list)
  self:FillOfficalTag()
end

function ResourceSidebarSearch:FillRecentSearchTag(list)
  self.recentSearchList = {}
  for key, value in pairs(list) do
    self.recentSearchList[key] = {
      name = value.name,
      isOfficalTag = value.isOfficalTag
    }
  end
  self.widgets.tagPanelRecentSearchList:setNumItems(#self.recentSearchList)
end

function ResourceSidebarSearch:FillOfficalTag()
  self.widgets.tagPanelofficalTagStringList:setNumItems(#self.officalTagCsvDef)
end

function ResourceSidebarSearch:AddRecentSearchTag(text, tagState)
  if not self.recentSearchList then
    self.recentSearchList = {}
  end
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
  setkv("ResourceSideBarSearch_records", self.recentSearchList)
  self.widgets.tagPanelRecentSearchList:setNumItems(#self.recentSearchList)
  self:RefreshTagPanel()
end

function ResourceSidebarSearch:SearchBtnClick(obj, context)
  local text = self.widgets.inputBar:getText()
  text = string.gsub(text, "^%s*(.-)%s*$", "%1")
  self.widgets.inputBar:setText(text)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if string.len(text) <= 0 then
    return
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_LIBRARY", "Searchkeyword", "search", {search_keyword = text})
  local resDataList, resFirstClassifyList = self:Search(text)
  self:AddRecentSearchTag(text)
  self:ShowSearchResult({
    DataList = resDataList,
    FirstClassifyList = resFirstClassifyList,
    SearchText = text
  })
end

function ResourceSidebarSearch:OnSearch()
  self:RefreshSearchList()
  self:SearchBtnClick()
end

function ResourceSidebarSearch:RecentSearchListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.recentSearchList[idx + 1] then
    local text = DefMgr:filterString(self.recentSearchList[idx + 1].name, false)
    item:setText(text)
  end
end

function ResourceSidebarSearch:officalTagStringListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    item:setText(self.officalTagCsvDef[idx + 1].name)
  end
end

function ResourceSidebarSearch:SearchString(text)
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

function ResourceSidebarSearch:SearchOfficalTag(text)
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

function ResourceSidebarSearch:SearchResultMerge(destList, srcList)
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

function ResourceSidebarSearch:processSearchList(searchList)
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

function ResourceSidebarSearch:Search(text)
  local resList = self:SearchString(text)
  local resTagList = self:SearchOfficalTag(text)
  local resList = self:SearchResultMerge(resList, resTagList)
  return self:processSearchList(resList)
end

function ResourceSidebarSearch:ClearRecentSearchBtnClick(obj, context)
  self:FillRecentSearchTag({})
  self:RefreshTagPanel()
  setkv("SEResourceSearch_records", self.recentSearchList)
end

function ResourceSidebarSearch:RecentSearchListClickItem(obj, context)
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
end

function ResourceSidebarSearch:officalTagStringListClickItem(obj, context)
  local item = context:getData()
  local btn = tolua.cast(item, "miniui.GButton")
  local text = btn:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  self.OfficalTagSearch = true
  self.SelectedOfficalTagIndex = self.widgets.tagPanelofficalTagStringList:getChildIndex(btn) + 1
  self:SearchBtnClick(obj, context)
end

function ResourceSidebarSearch:InputBarKeyReturn(obj, context)
  self:SearchBtnClick(obj, context)
end

function ResourceSidebarSearch:InputBarTextChange(obj, context)
  local text = self.widgets.inputBar:getText()
  text = string.gsub(text, "[\r\n]+", "")
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  if #text == 0 then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.widgets.typeList:setVisible(false)
    self.widgets.itemList:setVisible(false)
    self.widgets.tagPanel:setVisible(true)
  end
  if self.OfficalTagSearch then
    self.OfficalTagSearch = false
    self.SelectedOfficalTagIndex = -1
  end
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.widgets.inputBar:setText(clampedText)
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:SearchBtnClick()
    self.schedulerKey = nil
  end, 1, 0, 0, false)
end

function ResourceSidebarSearch:SetInputBarText(text)
  self.widgets.inputBar:setText(text)
end

function ResourceSidebarSearch:InputBarGainFocus(obj, context)
  local text = self.widgets.inputBar:getText()
  text = string.gsub(text, "[\r\n]+", "")
  self.widgets.inputBar:setText(text)
end

function ResourceSidebarSearch:InputBarLostFocus(obj, context)
end

function ResourceSidebarSearch:SearchOfficalTagOneItem(tagData, k, v, list)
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

function ResourceSidebarSearch:IsUIVisible()
  return self.SearchRoot:isVisible()
end

function ResourceSidebarSearch:ClampString(str)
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

function ResourceSidebarSearch:ShowSearchResult(resList)
  if not self.SearchResult then
    self.SearchResult = {}
  end
  self.SearchResult.fcList = {}
  self.SearchResult.fcList[1] = {}
  self.SearchResult.fcList[1].classifyString = GetS(3930)
  self.SearchResult.fcList[1].page = 0
  self.SearchResult.fcList[1].firstClassifyID = 0
  self.SearchResult.fcList[1].dataList = {}
  for key, value in pairs(resList.FirstClassifyList) do
    local tx = GetInst("ResourceLibDataManager"):GetSidebarFirstClassifyString(key)
    if tx and value == 1 then
      local config = {}
      config.classifyString = tx
      config.page = value
      config.firstClassifyID = key
      config.dataList = {}
      table.insert(self.SearchResult.fcList, config)
    end
  end
  local dataList = {}
  for index, value in ipairs(resList.DataList) do
    if value.page == 1 then
      table.insert(dataList, value)
      for index = 1, #self.SearchResult.fcList do
        if value.firstClassify == self.SearchResult.fcList[index].firstClassifyID then
          table.insert(self.SearchResult.fcList[index].dataList, value)
          break
        end
      end
    end
  end
  self.SearchResult.fcList[1].dataList = dataList
  self.SearchResult.searchText = resList.SearchText
  self.searchIndex = -1
  self.widgets.itemList:setSelectedIndex(-1)
  if 0 < #dataList then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.widgets.typeList:setVisible(true)
    self.widgets.itemList:setVisible(true)
    self.curTypeId = 1
    local num = #self.SearchResult.fcList
    self.widgets.typeList:setNumItems(num)
    self.widgets.typeList:setSelectedIndex(self.curTypeId - 1)
    self:InitItemList()
  else
    self.widgets.empty:setVisible(true)
    self.widgets.emptyTip:setVisible(true)
    self.widgets.typeList:setVisible(false)
    self.widgets.itemList:setVisible(false)
  end
  self.widgets.tagPanel:setVisible(false)
end

function ResourceSidebarSearch:TypeListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local config
  if index <= #self.SearchResult.fcList then
    config = self.SearchResult.fcList[index]
  end
  if not config then
    return
  end
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    self:UpdateTypeUI(index, item, config)
  end
end

function ResourceSidebarSearch:UpdateTypeUI(firstClassifyID, item, data)
  if item and firstClassifyID and data then
    if 0 == data.firstClassifyID then
      item:setIcon(string.format("ui://ugc_common/icon/icon_search_all"))
    else
      item:setIcon(string.format("ui://ugc_common/icon/icon_search_%d", data.firstClassifyID))
    end
    item:setTitle(data.classifyString)
    local icon = item:getChild("icon")
    icon:setColor({
      r = 101,
      g = 127,
      b = 153
    })
  end
end

function ResourceSidebarSearch:TypeListClickItem(obj, context)
  local selectedIndex = self.widgets.typeList:getSelectedIndex() + 1
  if selectedIndex == self.curTypeId then
    return
  end
  self.curTypeId = selectedIndex
  self:InitItemList()
end

function ResourceSidebarSearch:InitItemList()
  if not self.SearchResult.fcList[self.curTypeId] then
    return
  end
  local num = 0
  local dataList = self.SearchResult.fcList[self.curTypeId].dataList
  if dataList then
    num = #dataList
  end
  self.widgets.itemList:setNumItems(num)
end

function ResourceSidebarSearch:ItemListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.SearchResult.fcList[self.curTypeId] then
    return
  end
  local dataList = self.SearchResult.fcList[self.curTypeId].dataList
  if not dataList then
    return
  end
  local data = dataList[index]
  if not data then
    return
  end
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    item:setCustomData(data)
    local icon = item:getChild("icon")
    self:RefreshItemIcon(icon, data)
    local title = item:getChild("title")
    if title and data.resourceName then
      title:setText(data.resourceName)
    end
    local bg = item:getChild("bg")
    if bg then
      if data.secondClassify % 10 == 9 then
        bg:setColor({
          r = 188,
          g = 213,
          b = 240
        })
      else
        bg:setColor({
          r = 224,
          g = 233,
          b = 242
        })
      end
    end
    local isLock = false
    local isColorBlock = false
    local lock = item:getChild("lock")
    if lock then
      if nil ~= data.needUnlock then
        lock:setVisible(data.needUnlock)
        if bg and data.needUnlock then
          bg:setColor({
            r = 234,
            g = 234,
            b = 234
          })
          isLock = true
        end
      else
        lock:setVisible(false)
      end
    end
    if not isLock then
      local icon_color = item:getChild("color")
      local itemid = data.resourceID
      isColorBlock = IsDyeableBlockLua(itemid)
      if isColorBlock then
        icon_color:setVisible(true)
      else
        icon_color:setVisible(false)
      end
    end
    local edit = item:getChild("edit")
    local checkState = self.searchIndex == index
    if edit then
      if not isColorBlock and checkState and self.model:isEdit(data.resourceID, data) then
        edit:setVisible(true)
      else
        edit:setVisible(false)
      end
    end
  end
end

function ResourceSidebarSearch:RefreshItemIcon(gloaderComponent, itemData)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceSidebar")
  if ctrl and ctrl.RefreshItemIcon then
    ctrl:RefreshItemIcon(gloaderComponent, itemData)
  end
end

function ResourceSidebarSearch:ItemListClickItem(obj, context)
  if not self.SearchResult.fcList then
    return
  end
  local index = self.widgets.itemList:getSelectedIndex() + 1
  if not self.SearchResult.fcList[self.curTypeId] then
    return
  end
  local dataList = self.SearchResult.fcList[self.curTypeId].dataList
  if not dataList then
    return
  end
  local data = dataList[index]
  if not data then
    return
  end
  local isColorBlock = IsDyeableBlockLua(data.resourceID)
  
  local function selectPaletteCallback(color)
    if color ~= "-1" then
      color = "0x" .. string.upper(color)
      local newBlockID = GetInst("ResourceLibDataManager"):UpdateBlockColor(data.resourceID, tonumber(color, 16))
      if newBlockID and self.model:IsSelectingMode() then
        self.model:SetSelectingId(newBlockID)
      end
      if self.model:IsNewSelectingMode() then
        self.model:SetSelectingId(newBlockID)
        local callback = self.model:GetSelectingCallback()
        local id = newBlockID
        if callback and id then
          callback(id)
        end
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_sidebar_item)
    end
  end
  
  local item = tolua.cast(context:getData(), "miniui.GButton")
  if self.searchIndex ~= index then
    self.searchIndex = index
    if self.sideBarCtrl and self.sideBarCtrl.model:IsSelectingMode() then
      local callback = self.sideBarCtrl.model:GetSelectingCallback()
      if callback then
        callback(data.resourceID)
      end
      self.sideBarCtrl.model:DisSelecting()
      self.sideBarCtrl:HideAllFrame()
      if self.sideBarCtrl.resComponents then
        self.sideBarCtrl.resComponents:RefreshSearchBtn(false)
      end
      return
    end
    if self.sideBarCtrl and self.model:IsNewSelectingMode() then
      local callback = self.sideBarCtrl.model:GetSelectingCallback()
      if callback then
        callback(data.resourceID)
      end
      if self.sideBarCtrl.resComponents then
        self.sideBarCtrl.resComponents:RefreshSearchBtn(false)
      end
      return
    end
    if self.sideBarCtrl then
      self.sideBarCtrl:ShowCenterTip(data)
      local defId = data.resourceID
      self.sideBarCtrl:JumpToTubesRes(data.firstClassify, data.secondClassify, defId)
    end
  elseif isColorBlock then
    if UGCModeMgr:GetToolType() ~= UGCTOOLTYPE_REMOVEBLOCK and not data.needUnlock then
      SceneEditorUIInterface:OpenUI("PaletteFrameMain", "miniui/miniworld/PaletteFrame", "PaletteFrameAutoGen", {selecttype = 1, callback = selectPaletteCallback})
    end
  elseif not GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() and UGCModeMgr:GetToolType() ~= UGCTOOLTYPE_REMOVEBLOCK and self.sideBarCtrl and self.sideBarCtrl.resComponent and self.sideBarCtrl.resComponent.EditSelectItem then
    self.sideBarCtrl.resComponent:EditSelectItem(data)
  end
  local children = self.widgets.itemList:getChildren()
  for index, citem in ipairs(children) do
    local edit = citem:getChild("edit")
    if edit then
      edit:setVisible(false)
    end
  end
  if item and not isColorBlock then
    local edit = item:getChild("edit")
    if edit and self.model:isEdit(data.resourceID, data) then
      edit:setVisible(true)
    end
  end
end
