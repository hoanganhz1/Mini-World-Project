local AIEditorSelectorLeftSearch = ClassEx("AIEditorSelectorLeftSearch")

function AIEditorSelectorLeftSearch:Create(param)
  return ClassList.AIEditorSelectorLeftSearch.new(param)
end

function AIEditorSelectorLeftSearch:Init(param)
  self.root = param.root
  self:InitUI()
  self:RegisterUIEvents()
  self.curTypeId = 1
  self.allItemTypeId = -1
  self.recentSearchList = {}
  self.searchResult = {}
end

function AIEditorSelectorLeftSearch:RegisterUIEvents()
  self.m_eventkeys = {}
  self.m_renders = {}
  self.m_renders.typeList = GetInst("AIEditorFunction"):SetCallBack(self.widgets.typeList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TypeListItemRenderer then
      self:TypeListItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.typeList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_ClickItem, function(obj, context)
    if self.TypeListClickItem then
      self:TypeListClickItem(obj, context)
    end
  end)
  self.m_renders.itemList = GetInst("AIEditorFunction"):SetCallBack(self.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ItemListItemRenderer then
      self:ItemListItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.itemList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.itemList, UIEventType_ClickItem, function(obj, context)
    if self.ItemListClickItem then
      self:ItemListClickItem(obj, context)
    end
  end)
  self.m_renders.recentSearchList = GetInst("AIEditorFunction"):SetCallBack(self.widgets.recentSearchList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecentSearchListItemRenderer then
      self:RecentSearchListItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.recentSearchList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.recentSearchList, UIEventType_ClickItem, function(obj, context)
    if self.RecentSearchListClickItem then
      self:RecentSearchListClickItem(obj, context)
    end
  end)
  self.m_renders.blockList = GetInst("AIEditorFunction"):SetCallBack(self.widgets.blockList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ItemListItemRenderer then
      self:ItemListItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.blockList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.blockList, UIEventType_ClickItem, function(obj, context)
    if self.ItemListClickItem then
      self:ItemListClickItem(obj, context)
    end
  end)
  self.m_renders.enumList = GetInst("AIEditorFunction"):SetCallBack(self.widgets.enumList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ItemListItemRenderer then
      self:ItemListItemRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.enumList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.enumList, UIEventType_ClickItem, function(obj, context)
    if self.ItemListClickItem then
      self:ItemListClickItem(obj, context)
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
  self.evKeyCloseBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnHide then
      self:OnHide()
    end
  end)
  self.evKeyClearRecentSearchBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.clearRecentSearchBtn, UIEventType_Click, function(obj, context)
    if self.ClearRecentSearchBtnClick then
      self:ClearRecentSearchBtnClick(obj, context)
    end
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.blockList, "GList.itemProvider", function(comp, index)
    return self:GetBlockItemNodeUrl(comp, index)
  end)
end

function AIEditorSelectorLeftSearch:InitUI()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.tagPanel = self.root:getChild("tagPanel")
  self.widgets.recentSearchList = self.widgets.tagPanel:getChild("recentSearchList")
  self.widgets.clearRecentSearchBtn = self.widgets.tagPanel:getChildByPath("clearRecentSearchBtn")
  self.widgets.inputBar = self.root:getChildByPath("inputBar")
  self.widgets.typeList = self.root:getChild("typeList")
  self.widgets.itemList = self.root:getChild("itemList")
  self.widgets.blockList = self.root:getChild("blockList")
  self.widgets.enumList = self.root:getChild("enumList")
  self.widgets.empty = self.root:getChild("empty")
  self.widgets.emptyTip = self.root:getChild("emptyTip")
end

function AIEditorSelectorLeftSearch:UnRegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.clearRecentSearchBtn, self.evKeyClearRecentSearchBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputKeyReturn)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.inputBar, self.evKeyInputTextChange)
  self.evKeyClearRecentSearchBtnClick = nil
  self.evKeyCloseBtnClick = nil
  self.evKeyInputKeyReturn = nil
  self.evKeyInputTextChange = nil
  if self.m_renders then
    for k, v in pairs(self.m_renders) do
      if v and self.widgets[k] then
        GetInst("AIEditorFunction"):FuiUnRegCallBack(self.widgets[k], v)
      end
    end
  end
  if self.m_eventkeys then
    for k, v in pairs(self.m_eventkeys) do
      if v and self.widgets[k] then
        GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets[k], v)
      end
    end
  end
  self.m_eventkeys = {}
  self.m_renders = {}
end

function AIEditorSelectorLeftSearch:RefreshSearchList()
  self:ClearSearchList()
  if self.itype == AIDefine.selectorEnum.MatSelect then
    local haeRightType = false
    if self.ctrl.m_rightType then
      haeRightType = true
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
            if not haeRightType then
              self.libraryItemDataList[tp][key] = v
              self.libraryItemNameList[tp][key] = v.name
              self.libraryItemDataIndex[tp][v.id or v.internalID] = key
            end
          else
            self.libraryOtherData[tp][key] = v
          end
        end
        if haeRightType then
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
  elseif self.itype == AIDefine.selectorEnum.Enum then
    local tp = 1
    self.libraryItemDataList[tp] = {}
    self.libraryItemNameList[tp] = {}
    self.libraryItemDescList[tp] = {}
    self.libraryOtherData[tp] = {}
    self.libraryItemDataIndex[tp] = {}
    for key, data in pairs(self.ctrl.m_Data) do
      self.libraryItemDataList[tp][key] = data
      self.libraryItemNameList[tp][key] = data.Name
      self.libraryItemDataIndex[tp][data.ID] = key
    end
  elseif self.itype == AIDefine.selectorEnum.CodeParam then
    local searchdata = self.ctrl:GetSearchData()
    if next(searchdata) then
      for tp, data in pairs(searchdata) do
        self.libraryItemDataList[tp] = {}
        self.libraryItemNameList[tp] = {}
        self.libraryItemDescList[tp] = {}
        self.libraryOtherData[tp] = {}
        self.libraryItemDataIndex[tp] = {}
        for key, v in pairs(data) do
          self.libraryItemDataList[tp][key] = v
          self.libraryItemDataIndex[tp][v.cfg.ID] = key
          local str = ""
          if v.cfg.defName then
            str = str .. v.cfg.defName
          end
          self.libraryItemNameList[tp][key] = str
        end
      end
    end
  end
end

function AIEditorSelectorLeftSearch:OnShow(ctrl, itype, lib)
  self.ctrl = ctrl
  self.itype = itype
  self.root:setVisible(true)
  self:Refresh()
end

function AIEditorSelectorLeftSearch:OnHide()
  if self.ctrl then
    local tList = self.searchResult.typeList
    if tList and tList[self.curTypeId] then
      local leftType = tList[self.curTypeId].typeId
      if self.ctrl.HidePreViewAndStopAudio then
        self.ctrl:HidePreViewAndStopAudio(leftType)
      end
      if self.curItemId and 0 < leftType then
        local index = self.libraryItemDataIndex[leftType][self.curItemId]
        if index then
          self.ctrl:JumpToSelectedItem(leftType, index)
        end
      end
    end
    self:UnRegSearchSchedule()
    self:Reset()
  end
  self.root:setVisible(false)
  self.ctrl = nil
end

function AIEditorSelectorLeftSearch:Refresh()
  self:InitAllTagList()
  self:RefreshSearchList()
  self:RefreshInputBar()
  self:ClearSearchResult()
end

function AIEditorSelectorLeftSearch:Reset()
end

function AIEditorSelectorLeftSearch:RefreshInputBar()
  self.widgets.inputBar:setText("")
  self.widgets.inputBar:setFocus(true)
end

function AIEditorSelectorLeftSearch:ClearSearchList()
  self.libraryItemDataList = {}
  self.libraryItemNameList = {}
  self.libraryItemDescList = {}
  self.libraryItemDataIndex = {}
  self.libraryOtherData = {}
  self.curItemId = nil
  self.widgets.itemList:setSelectedIndex(-1)
end

function AIEditorSelectorLeftSearch:OnRemove()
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

function AIEditorSelectorLeftSearch:InitAllTagList()
  local recordString = ""
  if self.itype == AIDefine.selectorEnum.MatSelect then
    local lib = self.ctrl.m_selectlib or 1
    recordString = string.format("AIEditorSelectorLeftSearch_records_%d", lib)
  elseif self.itype == AIDefine.selectorEnum.CodeParam then
    recordString = "AISearch_CodeBlock_Selector_records"
  elseif self.itype == AIDefine.selectorEnum.Enum then
    recordString = "AISearch_Enum_Selector_records"
  else
    return
  end
  local list = getkv(recordString) or {}
  self:FillRecentSearchTag(list)
end

function AIEditorSelectorLeftSearch:FillRecentSearchTag(list)
  self.recentSearchList = {}
  for key, value in pairs(list) do
    self.recentSearchList[key] = {
      name = value.name
    }
  end
  self.widgets.recentSearchList:setNumItems(#self.recentSearchList)
end

function AIEditorSelectorLeftSearch:AddRecentSearchTag(text)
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
  local recordString = ""
  if self.itype == AIDefine.selectorEnum.MatSelect then
    local lib = self.ctrl.m_selectlib or 1
    recordString = string.format("AIEditorSelectorLeftSearch_records_%d", lib)
  elseif self.itype == AIDefine.selectorEnum.CodeParam then
    recordString = "AISearch_CodeBlock_Selector_records"
  elseif self.itype == AIDefine.selectorEnum.Enum then
    recordString = "AISearch_Enum_Selector_records"
  end
  if recordString ~= "" then
    setkv(recordString, self.recentSearchList)
  end
  self.widgets.recentSearchList:setNumItems(#self.recentSearchList)
end

function AIEditorSelectorLeftSearch:SearchBtnClick(obj, context)
  if not self.widgets.inputBar then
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
  if self.searchResult and self.searchResult.searchText == text then
    return
  end
  self:StandReport(text)
  local dataList = self:Search(text)
  self:AddRecentSearchTag(text)
  self:ShowSearchResult({dataList = dataList, searchText = text})
end

function AIEditorSelectorLeftSearch:OnSearch()
  self:RefreshSearchList()
  self:SearchBtnClick()
end

function AIEditorSelectorLeftSearch:RecentSearchListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.recentSearchList[idx + 1] then
    item:setText(self.recentSearchList[idx + 1].name)
  end
end

function AIEditorSelectorLeftSearch:SearchString(text)
  local resList = {}
  if self.itype == AIDefine.selectorEnum.Enum then
    local data = {}
    data.ItemNameList = self.libraryItemNameList[1]
    resList[1] = SearchAlgorithm.Search(text, data, false)
  elseif self.itype == AIDefine.selectorEnum.CodeParam then
    local data = {}
    data.ItemNameList = self.libraryItemNameList[1]
    resList[1] = SearchAlgorithm.Search(text, data, false)
  else
    for tp, _ in pairs(self.ctrl.m_Data) do
      if type(tp) == "number" then
        local data = {}
        data.ItemNameList = self.libraryItemNameList[tp]
        resList[tp] = SearchAlgorithm.Search(text, data, false)
      end
    end
  end
  return resList
end

function AIEditorSelectorLeftSearch:processSearchList(searchList)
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
  if self.itype == AIDefine.selectorEnum.Enum or self.itype == AIDefine.selectorEnum.CodeParam then
    self.allItemTypeId = 1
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

function AIEditorSelectorLeftSearch:Search(text)
  local resList = self:SearchString(text)
  return self:processSearchList(resList)
end

function AIEditorSelectorLeftSearch:ClearRecentSearchBtnClick(obj, context)
  self:FillRecentSearchTag({})
  setkv("SEResourceSearch_records", self.recentSearchList)
end

function AIEditorSelectorLeftSearch:RecentSearchListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getText()
  self.widgets.inputBar:setText(text)
  self:SearchBtnClick(obj, context)
end

function AIEditorSelectorLeftSearch:InputBarKeyReturn(obj, context)
  self:SearchBtnClick(obj, context)
end

function AIEditorSelectorLeftSearch:InputBarTextChange(obj, context)
  local text = DefMgr:filterString(self.widgets.inputBar:getText(), false)
  if #text == 0 then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.widgets.tagPanel:setVisible(true)
  end
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.widgets.inputBar:setText(clampedText)
  end
  self:RegSearchSchedule()
end

function AIEditorSelectorLeftSearch:UnRegSearchSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function AIEditorSelectorLeftSearch:RegSearchSchedule()
  self:UnRegSearchSchedule()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:SearchBtnClick()
    self.schedulerKey = nil
  end, 1, 0, 0, false)
end

function AIEditorSelectorLeftSearch:IsUIVisible()
  return self.root:isVisible()
end

function AIEditorSelectorLeftSearch:ClampString(str)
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

function AIEditorSelectorLeftSearch:ShowSearchResult(resList)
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
  if self.itype == AIDefine.selectorEnum.MatSelect and resList.dataList[self.allItemTypeId] then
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
  if self.itype == AIDefine.selectorEnum.CodeParam then
    if #resList.dataList > 0 then
      local tp = 1
      self.searchResult.dataList = {
        [tp] = {}
      }
      local alldata = self.ctrl.m_Data
      for i = 1, #resList.dataList[1] do
        if next(alldata) then
          local titlenode
          for j = 1, #alldata do
            if alldata[j].isTitle then
              titlenode = alldata[j]
            elseif alldata[j].cfg.ID == resList.dataList[1][i].cfg.ID then
              if titlenode then
                table.insert(self.searchResult.dataList[tp], copy_table(titlenode))
              end
              break
            end
          end
        end
        table.insert(self.searchResult.dataList[tp], resList.dataList[1][i])
      end
    else
      self.searchResult.dataList = {}
    end
  else
    self.searchResult.dataList = resList.dataList
  end
  if next(self.searchResult.dataList) then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.curTypeId = 1
    local num = #self.searchResult.typeList
    self.widgets.typeList:setNumItems(num)
    self.widgets.typeList:setSelectedIndex(self.curTypeId - 1)
    self:InitItemList()
  else
    self.widgets.empty:setVisible(true)
    self.widgets.emptyTip:setVisible(true)
  end
  self.widgets.tagPanel:setVisible(false)
end

function AIEditorSelectorLeftSearch:TypeListItemRenderer(comp, idx, obj)
  local tList = self.searchResult.typeList
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    item:setCustomData(idx)
    if tList and tList[idx] then
      local tabiconup = item:getChild("iconup")
      local tabicondown = item:getChild("icondown")
      if tabiconup and tList[idx].tabicon then
        tabiconup:setURL(tList[idx].tabicon[2])
      end
      if tabicondown and tList[idx].tabicon then
        tabicondown:setURL(tList[idx].tabicon[1])
      end
      local title = item:getChild("title")
      if title and tList[idx].name then
        title:setText(tList[idx].name)
      end
    end
  end
end

function AIEditorSelectorLeftSearch:TypeListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local index = item:getCustomData()
  if index == self.curTypeId then
    return
  end
  self.curTypeId = index
  self:InitItemList()
end

function AIEditorSelectorLeftSearch:InitItemList()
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
  local curController = self.root:getController("c1")
  if self.itype == AIDefine.selectorEnum.MatSelect then
    curController:setSelectedIndex(0)
    self.widgets.itemList:setColumnCount(3)
    self.widgets.itemList:setNumItems(num)
  elseif self.itype == AIDefine.selectorEnum.CodeParam then
    curController:setSelectedIndex(1)
    self.widgets.blockList:setNumItems(num)
  elseif self.itype == AIDefine.selectorEnum.Enum then
    curController:setSelectedIndex(2)
    self.widgets.enumList:setNumItems(num)
  end
end

function AIEditorSelectorLeftSearch:ItemListItemRenderer(comp, idx, obj)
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

function AIEditorSelectorLeftSearch:GetBlockItemNodeUrl(comp, idx)
  local index = idx + 1
  local tList = self.searchResult.typeList
  if not tList or not tList[self.curTypeId] then
    return ""
  end
  local tp = tList[self.curTypeId].typeId
  if not self.searchResult.dataList[tp] then
    return ""
  end
  local data = self.searchResult.dataList[tp][index]
  return self.ctrl:GetItemNodeUrl(data)
end

function AIEditorSelectorLeftSearch:ItemListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local data
  if item then
    local index = item:getCustomData()
    if type(index) == "number" then
      data = self:getCurData(index)
      if data then
        self.curItemId = data.id or data.internalID
      end
    else
      data = index
    end
  end
  if self.ctrl.OnItemClickEvent then
    self.ctrl:OnItemClickEvent(item, data)
  elseif self.ctrl.SetResult then
    self.ctrl:SetResult(data)
  end
end

function AIEditorSelectorLeftSearch:getCurData(index)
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

function AIEditorSelectorLeftSearch:ClearSearchResult()
  self.widgets.empty:setVisible(false)
  self.widgets.emptyTip:setVisible(false)
  self.widgets.typeList:setNumItems(0)
  self.widgets.itemList:setNumItems(0)
  self.widgets.blockList:setNumItems(0)
  self.widgets.enumList:setNumItems(0)
  self.widgets.tagPanel:setVisible(true)
end

function AIEditorSelectorLeftSearch:StandReport(text)
  local eventTb = {}
  eventTb.search_keyword = text
  eventTb.standby1 = self.itype
end
