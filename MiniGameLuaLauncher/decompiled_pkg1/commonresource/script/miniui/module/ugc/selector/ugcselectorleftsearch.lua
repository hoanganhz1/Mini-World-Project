local UGCSelectorLeftSearch = ClassEx("UGCSelectorLeftSearch")

function UGCSelectorLeftSearch:Create(param)
  return ClassList.UGCSelectorLeftSearch.new(param)
end

function UGCSelectorLeftSearch:Init(param)
  self.root = param.root
  self.ctrl = param.ctrl
  self:InitUI()
  self:RegisterUIEvents()
  self.curTypeId = 1
  self.allItemTypeId = -1
  self.recentSearchList = {}
  self.searchResult = {}
end

function UGCSelectorLeftSearch:RegisterUIEvents()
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
  self.m_providerHandle = GetInst("MiniUIComponents"):setCallback(self.widgets.itemList, "GList.itemProvider", function(comp, index)
    if self.OnItemProvider then
      return self:OnItemProvider(comp, index)
    else
      return "ui://ugc_visualcode/ItemBtn"
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.itemList, UIEventType_ClickItem, function(obj, context)
    if self.ItemListClickItem then
      self:ItemListClickItem(obj, context)
    end
  end)
  self.evKeyCloseBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnHide then
      self:OnHide()
    end
  end)
  self.evKeyRecentSearchListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.recentSearchList, UIEventType_ClickItem, function(obj, context)
    if self.RecentSearchListClickItem then
      self:RecentSearchListClickItem(obj, context)
    end
  end)
  self.evKeyRecentSearchListItemRender = GetInst("MiniUIComponents"):setCallback(self.widgets.recentSearchList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecentSearchListItemRenderer then
      self:RecentSearchListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyClearRecentSearchBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.clearRecentSearchBtn, UIEventType_Click, function(obj, context)
    if self.ClearRecentSearchBtnClick then
      self:ClearRecentSearchBtnClick(obj, context)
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
  self.evKeyInputLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.inputBar, UIEventType_LostFocus, function(obj, context)
    if self.InputBarLostFocus then
      self:InputBarLostFocus(obj, context)
    end
  end)
end

function UGCSelectorLeftSearch:OnItemProvider(comp, index)
  if self.ctrl and self.ctrl.m_selectlib == UGCSelectorDef.selectorResource.blueprint then
    return "ui://ugc_visualcode/blueprintItemBtn"
  else
    return "ui://ugc_visualcode/ItemBtn"
  end
end

function UGCSelectorLeftSearch:InitUI()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.tagPanel = self.root:getChild("tagPanel")
  self.widgets.recentSearchList = self.widgets.tagPanel:getChild("recentSearchList")
  self.widgets.clearRecentSearchBtn = self.widgets.tagPanel:getChildByPath("clearRecentSearchBtn")
  self.widgets.inputBar = self.root:getChildByPath("inputBar")
  self.widgets.typeList = self.root:getChild("typeList")
  self.widgets.itemList = self.root:getChild("itemList")
  self.widgets.empty = self.root:getChild("empty")
  self.widgets.emptyTip = self.root:getChild("emptyTip")
end

function UGCSelectorLeftSearch:UnRegisterUIEvents()
  GetInst("MiniUIComponents"):clearCallback(self.widgets.typeList, "GList.itemRenderer", nil)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.clearRecentSearchBtn, self.evKeyClearRecentSearchBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.recentSearchList, self.evKeyRecentSearchListClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputKeyReturn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputTextChange)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputLostFocus)
  self.evKeyClearRecentSearchBtnClick = nil
  self.evKeyRecentSearchListClick = nil
  self.evKeyCloseBtnClick = nil
  self.evKeyInputKeyReturn = nil
  self.evKeyInputTextChange = nil
  self.evKeyInputLostFocus = nil
  if self.m_providerHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.itemList, self.m_providerHandle)
    self.m_providerHandle = nil
  end
end

function UGCSelectorLeftSearch:RefreshSearchList()
  self:ClearSearchList()
  local hasRightType = false
  if self.ctrl.m_rightType then
    hasRightType = true
  end
  for tp, data in pairs(self.ctrl.m_Data) do
    self.libraryItemDataList[tp] = {}
    self.libraryItemNameList[tp] = {}
    self.libraryItemDescList[tp] = {}
    self.libraryOtherData[tp] = {}
    self.libraryItemDataIndex[tp] = {}
    if type(tp) == "number" and type(data) == "table" then
      for key, v in pairs(data) do
        if type(key) == "number" then
          if not hasRightType then
            self.libraryItemDataList[tp][key] = v
            self.libraryItemNameList[tp][key] = v.name
            self.libraryItemDataIndex[tp][v.id or v.internalID] = key
          end
        else
          self.libraryOtherData[tp][key] = v
        end
      end
      if hasRightType then
        for i, info in ipairs(data[1]) do
          if not info.addflag then
            self.libraryItemDataList[tp][i] = info
            self.libraryItemNameList[tp][i] = info.name
            self.libraryItemDataIndex[tp][info.id or info.internalID] = i
          end
        end
      end
    end
  end
end

function UGCSelectorLeftSearch:OnShow(itype)
  self.root:setVisible(true)
  self.itype = itype
  self:Refresh()
end

function UGCSelectorLeftSearch:OnHide()
  local tList = self.searchResult.typeList
  if tList and tList[self.curTypeId] then
    local leftType = tList[self.curTypeId].typeId
    self.ctrl:HidePreViewAndStopAudio(leftType)
    if self.curItemId and 0 < leftType then
      local index = self.libraryItemDataIndex[leftType][self.curItemId]
      if index then
        self.ctrl:JumpToSelectedItem(leftType, index)
      end
    end
  end
  self.root:setVisible(false)
  self:UnRegSearchSchedule()
  self:Reset()
end

function UGCSelectorLeftSearch:Refresh()
  self:InitAllTagList()
  self:RefreshSearchList()
  self:RefreshInputBar()
  self:ClearSearchResult()
end

function UGCSelectorLeftSearch:Reset()
end

function UGCSelectorLeftSearch:RefreshInputBar()
  self.widgets.inputBar:setText("")
  self.widgets.inputBar:setFocus(true)
end

function UGCSelectorLeftSearch:ClearSearchList()
  self.libraryItemDataList = {}
  self.libraryItemNameList = {}
  self.libraryItemDescList = {}
  self.libraryItemDataIndex = {}
  self.libraryOtherData = {}
  self.curItemId = nil
  self.widgets.itemList:setSelectedIndex(-1)
end

function UGCSelectorLeftSearch:OnRemove()
  self:UnRegisterUIEvents()
  self:UnRegSearchSchedule()
  self.recentSearchList = nil
  self.itemDataList = nil
  self.itemNameList = nil
  self.itemDescList = nil
  self.itemNamePinyinList = nil
  self.itemDescPinyinList = nil
  self.itemNamePinyinInitialsList = nil
  self.itemDescPinyinInitialsList = nil
  self.curItemId = nil
end

function UGCSelectorLeftSearch:InitAllTagList()
  local lib = self.ctrl.m_selectlib or 1
  local recordString = string.format("UGCSelectorLeftSearch_records_%d", lib)
  local list = getkv(recordString) or {}
  self:FillRecentSearchTag(list)
end

function UGCSelectorLeftSearch:FillRecentSearchTag(list)
  self.recentSearchList = {}
  for key, value in pairs(list) do
    self.recentSearchList[key] = {
      name = value.name
    }
  end
  self.widgets.recentSearchList:setNumItems(#self.recentSearchList)
end

function UGCSelectorLeftSearch:AddRecentSearchTag(text)
  if not self.recentSearchList then
    self.recentSearchList = {}
  end
  local repIdx
  for index, value in ipairs(self.recentSearchList) do
    if value.name == text then
      repIdx = index
      break
    end
  end
  if repIdx then
    table.remove(self.recentSearchList, repIdx)
  end
  table.insert(self.recentSearchList, 1, {name = text})
  if #self.recentSearchList > 10 then
    self.recentSearchList[11] = nil
  end
  local lib = self.ctrl.m_selectlib or 1
  local recordString = string.format("UGCSelectorLeftSearch_records_%d", lib)
  setkv(recordString, self.recentSearchList)
  self.widgets.recentSearchList:setNumItems(#self.recentSearchList)
end

function UGCSelectorLeftSearch:SearchBtnClick(obj, context)
  if not self.widgets.inputBar or not self.widgets.inputBar.getText then
    return
  end
  self:UnRegSearchSchedule()
  local text = self.widgets.inputBar:getText()
  text = string.gsub(text, "^%s*(.-)%s*$", "%1")
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  if string.len(text) <= 0 then
    return
  end
  self:StandReport(text)
  if self.searchResult and self.searchResult.searchText == text then
    return
  end
  local dataList = self:Search(text)
  self:AddRecentSearchTag(text)
  self:ShowSearchResult({dataList = dataList, searchText = text})
end

function UGCSelectorLeftSearch:OnSearch()
  self:RefreshSearchList()
  self:SearchBtnClick()
end

function UGCSelectorLeftSearch:RecentSearchListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.recentSearchList[idx + 1] then
    item:setText(self.recentSearchList[idx + 1].name)
  end
end

function UGCSelectorLeftSearch:SearchString(text)
  local resList = {}
  for tp, _ in pairs(self.ctrl.m_Data) do
    if type(tp) == "number" then
      local data = {}
      data.ItemNameList = self.libraryItemNameList[tp]
      resList[tp] = SearchAlgorithm.Search(text, data, false)
    end
  end
  return resList
end

function UGCSelectorLeftSearch:processSearchList(searchList)
  local dataList = {}
  for type, data in pairs(searchList) do
    if 0 < #searchList[type] then
      dataList[type] = {}
      for _, value in ipairs(searchList[type]) do
        if self.libraryItemDataList[type][value] then
          table.insert(dataList[type], self.libraryItemDataList[type][value])
        end
      end
    end
  end
  local allItemList = {}
  for type, data in pairs(dataList) do
    for index = 1, #data do
      table.insert(allItemList, data[index])
    end
  end
  if 0 < #allItemList then
    dataList[self.allItemTypeId] = allItemList
  end
  return dataList
end

function UGCSelectorLeftSearch:Search(text)
  local resList = self:SearchString(text)
  return self:processSearchList(resList)
end

function UGCSelectorLeftSearch:ClearRecentSearchBtnClick(obj, context)
  self:FillRecentSearchTag({})
  setkv("SEResourceSearch_records", self.recentSearchList)
end

function UGCSelectorLeftSearch:RecentSearchListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getText()
  self.widgets.inputBar:setText(text)
  self:SearchBtnClick(obj, context)
end

function UGCSelectorLeftSearch:InputBarKeyReturn(obj, context)
  self:SearchBtnClick(obj, context)
end

function UGCSelectorLeftSearch:InputBarTextChange(obj, context)
  local text = DefMgr:filterString(self.widgets.inputBar:getText(), false)
  if #text == 0 then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.widgets.typeList:setVisible(false)
    self.widgets.itemList:setVisible(false)
    self.widgets.tagPanel:setVisible(true)
  end
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.widgets.inputBar:setText(clampedText)
  end
  self:RegSearchSchedule()
end

function UGCSelectorLeftSearch:InputBarLostFocus(obj, context)
  local text = DefMgr:filterString(self.widgets.inputBar:getText(), false)
end

function UGCSelectorLeftSearch:UnRegSearchSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function UGCSelectorLeftSearch:RegSearchSchedule()
  self:UnRegSearchSchedule()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:SearchBtnClick()
    self.schedulerKey = nil
  end, 1, 0, 0, false)
end

function UGCSelectorLeftSearch:IsUIVisible()
  return self.root:isVisible()
end

function UGCSelectorLeftSearch:ClampString(str)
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

function UGCSelectorLeftSearch:ShowSearchResult(resList)
  if not self.searchResult then
    self.searchResult = {}
  end
  self.searchResult.typeList = {}
  for tp, data in pairs(resList.dataList) do
    if 0 < #data and self.libraryOtherData[tp] then
      local info = copy_table(self.libraryOtherData[tp])
      info.typeId = tp
      table.insert(self.searchResult.typeList, info)
    end
  end
  if resList.dataList[self.allItemTypeId] then
    local typeData = {
      name = GetS(3930),
      tabicon = {
        "ui://ugc_visualcode/icon_search_all_selected",
        "ui://ugc_visualcode/icon_search_all_normal"
      },
      typeId = self.allItemTypeId
    }
    table.insert(self.searchResult.typeList, 1, typeData)
  end
  self.searchResult.dataList = resList.dataList
  local tList = self.searchResult.typeList
  if 0 < #tList then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.widgets.typeList:setVisible(true)
    self.widgets.itemList:setVisible(true)
    self.curTypeId = 1
    local num = #tList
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

function UGCSelectorLeftSearch:TypeListItemRenderer(comp, idx, obj)
  local tList = self.searchResult.typeList
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    item:setCustomData(idx)
    if tList and tList[idx] then
      local tabiconup = item:getChild("iconup")
      local tabicondown = item:getChild("icondown")
      if tabiconup then
        tabiconup:setURL(tList[idx].tabicon[2])
      end
      if tabicondown then
        tabicondown:setURL(tList[idx].tabicon[1])
      end
      local title = item:getChild("title")
      if title and tList[idx].name then
        title:setText(tList[idx].name)
      end
    end
  end
end

function UGCSelectorLeftSearch:TypeListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local index = item:getCustomData()
  if index == self.curTypeId then
    return
  end
  self.curTypeId = index
  self:InitItemList()
end

function UGCSelectorLeftSearch:InitItemList()
  local tList = self.searchResult.typeList
  if not tList or not tList[self.curTypeId] then
    return
  end
  local tp = tList[self.curTypeId].typeId
  if not self.searchResult.dataList[tp] then
    return
  end
  local num = 0
  local dataList = self.searchResult.dataList[tp]
  if dataList then
    num = #dataList
  end
  if self.ctrl and self.ctrl.m_selectlib == UGCSelectorDef.selectorResource.blueprint then
    self.widgets.itemList:setVirtual()
    self.widgets.itemList:setColumnCount(2)
  else
    self.widgets.itemList:setColumnCount(3)
  end
  self.widgets.itemList:setNumItems(num)
end

function UGCSelectorLeftSearch:ItemListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local tList = self.searchResult.typeList
  if not tList or not tList[self.curTypeId] then
    return
  end
  local tp = tList[self.curTypeId].typeId
  if not self.searchResult.dataList[tp] then
    return
  end
  local data = self.searchResult.dataList[tp][index]
  local item = tolua.cast(obj, "miniui.GButton")
  self.ctrl:UpdateItemUI(item, data, index)
end

function UGCSelectorLeftSearch:ItemListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local data
  if item then
    local index = item:getCustomData()
    if index then
      data = self:getCurData(index)
      if data then
        self.curItemId = data.id or data.internalID
      end
    end
  end
  self.ctrl:OnItemClickEvent(item, data)
end

function UGCSelectorLeftSearch:getCurData(index)
  local tList = self.searchResult.typeList
  if not tList or not tList[self.curTypeId] then
    return nil
  end
  local tp = tList[self.curTypeId].typeId
  if not self.searchResult.dataList[tp] then
    return nil
  end
  return self.searchResult.dataList[tp][index]
end

function UGCSelectorLeftSearch:ClearSearchResult()
  self.widgets.empty:setVisible(false)
  self.widgets.emptyTip:setVisible(false)
  self.widgets.typeList:setVisible(false)
  self.widgets.itemList:setVisible(false)
  self.widgets.tagPanel:setVisible(true)
end

function UGCSelectorLeftSearch:StandReport(text)
end
