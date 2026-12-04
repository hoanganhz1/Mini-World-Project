local VisualCodeSearchMain = ClassEx("VisualCodeSearchMain")

function VisualCodeSearchMain:Create(param)
  return ClassList.VisualCodeSearchMain.new(param)
end

function VisualCodeSearchMain:Init(param)
  self.SearchRoot = param.root
  self.isSupportPinYin = false
  self.data = {}
  self.officalTagStringList = {}
  self.recentSearchList = {}
  self.SearchResult = {}
  self.recentSearchItemSize = {width = 128, height = 48}
  self.recentSearchMaxSize = 6
  self.view = ClassList.VisualCodeSearchMainView.new({
    root = self.SearchRoot
  })
  self.widgets = self.view.widgets
  self:RegisterUIEvents()
  self:InitAllTagList()
  self:ClearSearchList()
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.curClassifyID = nil
end

function VisualCodeSearchMain:RegisterUIEvents()
  FuiRegEventAutoRecycle(self.widgets.closeBtnCfg, UIEventType_Click, function(obj, context)
    self:OnCloseBtnClicked()
  end)
  FuiRegEventAutoRecycle(self.widgets.closeBtnSelector, UIEventType_Click, function(obj, context)
    self:OnCloseBtnClicked()
  end)
  FuiRegEventAutoRecycle(self.widgets.tagPanelRecentSearchList, UIEventType_ClickItem, function(obj, context)
    self:RecentSearchListClickItem(obj, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.tagPanelClearRecentSearchBtn, UIEventType_Click, function(this, context)
    self:ClearRecentSearchBtnClick(this, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.tagPanelofficalTagStringList, UIEventType_ClickItem, function(obj, context)
    self:OfficalTagStringListClickItem(obj, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.inputBar, UIEventType_KeyReturn, function(this, context)
    self:InputBarKeyReturn(this, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.inputBar, UIEventType_TextChange, function(this, context)
    self:InputBarTextChange(this, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.inputBar, UIEventType_LostFocus, function(this, context)
    self:InputBarLostFocus(this, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.main, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
    GetInst("VisualCodeUIHelper"):SetTouchSwallow(true)
  end))
  FuiRegEventAutoRecycle(self.widgets.main, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      context:stopPropagation()
    end
  end))
  FuiRegCallBack(self.widgets.tagPanelRecentSearchList, "GList.itemRenderer", function(comp, idx, obj)
    self:RecentSearchListItemRenderer(comp, idx, obj)
  end)
  FuiRegCallBack(self.widgets.tagPanelofficalTagStringList, "GList.itemRenderer", function(comp, idx, obj)
    self:OfficalTagStringListItemRenderer(comp, idx, obj)
  end)
end

function VisualCodeSearchMain:UnRegisterUIEvents()
  UnFuiRegisterEvent(self.widgets.closeBtnCfg, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.closeBtnSelector, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.tagPanelRecentSearchList, UIEventType_ClickItem)
  UnFuiRegisterEvent(self.widgets.tagPanelClearRecentSearchBtn, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.tagPanelofficalTagStringList, UIEventType_ClickItem)
  UnFuiRegisterEvent(self.widgets.inputBar, UIEventType_KeyReturn)
  UnFuiRegisterEvent(self.widgets.inputBar, UIEventType_TextChange)
  UnFuiRegisterEvent(self.widgets.inputBar, UIEventType_LostFocus)
end

function VisualCodeSearchMain:EventTab()
  local switch = {
    [VisualCodeDef.msg.CLICK_SEARCH_TEMPLATE2] = function(eventName, param)
      self:OnShow(param)
    end,
    [VisualCodeDef.msg.CLICK_SEARCH_CBSELECTOR2] = function(eventName, param)
      self:OnShow(param)
    end,
    [VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST] = function(eventName, param)
      self:OnHide()
    end,
    [VisualCodeDef.msg.AFTER_CLOSE_SELECTOR] = function(eventName, param)
      self:OnHide()
    end,
    [VisualCodeDef.msg.CLICK_EMPTY] = function(eventName, param)
      self:OnHide()
    end,
    [VisualCodeDef.msg.CLICK_BLOCK] = function(eventName, param)
      if self.searchType ~= VisualCodeDef.VCSearchResultType.CodeBlockSelector then
        self:OnHide()
      end
    end,
    [VisualCodeDef.msg.NEW_BLOCK] = function(eventName, param)
      self:OnHide()
    end,
    [VisualCodeDef.msg.CLOSE_SEARCH] = function(eventName, param)
      self:OnHide()
    end,
    [VisualCodeDef.msg.CHANGE_SELECTOR_TAB] = function(eventName, param)
      self:OnHide()
    end
  }
  return switch
end

function VisualCodeSearchMain:RefreshSearchList()
  self:ClearSearchList()
  if self.searchType <= VisualCodeDef.VCSearchResultType.CodeBlockSelector then
    local isAll = self.searchType == VisualCodeDef.VCSearchResultType.CodeBlock
    local searchData = self.model:GetSearchData(isAll)
    if not self.libraryEnumData then
      self.libraryEnumName = {}
      self.libraryEnumData = {}
      local enumDef = GetInst("VisualCodeDataManager"):GetEnumDef()
      for key, value in pairs(enumDef) do
        table.insert(self.libraryEnumData, value)
        table.insert(self.libraryEnumName, value.Name)
      end
    end
    if not self.libraryBlockParamDef then
      self.libraryBlockParamDef = {}
      self.libraryBlockParamName = {}
      local csvConfig = GetInst("CsvConfig")
      local lineSize = csvConfig:GetLineNum("CodeBlockParam")
      local row
      for i = 1, lineSize do
        row = csvConfig:GetOneLineValues("CodeBlockParam", i)
        if row then
          table.insert(self.libraryBlockParamDef, row)
          table.insert(self.libraryBlockParamName, row.Name)
        end
      end
    end
    for key, value in pairs(searchData) do
      if value then
        self:FillCodeBlockSearchList_OneType(key, value)
      end
    end
  else
    local searchData = self.model:GetSearchData()
    self.libraryItemDataList[1] = {}
    self.libraryItemNameList[1] = {}
    self.libraryItemName2DataList[1] = {}
    for index = 1, #searchData do
      self.libraryItemNameList[1][index] = searchData[index].Name
      self.libraryItemName2DataList[1][index] = index
    end
    self.libraryItemDataList[1] = searchData
  end
end

function VisualCodeSearchMain:FillCodeBlockSearchList_OneType(type, searchList)
  self.libraryItemDataList[type] = {}
  self.libraryItemNameList[type] = {}
  self.libraryItemName2DataList[type] = {}
  if type < VisualCodeDef.ShowBlockType.VARLIB then
    local nameIndex = 1
    for index = 1, #searchList do
      local isAddBlockName = false
      if searchList[index].cfg.BlockName then
        self.libraryItemNameList[type][nameIndex] = searchList[index].cfg.BlockName
        self.libraryItemName2DataList[type][nameIndex] = #self.libraryItemDataList[type] + 1
        nameIndex = nameIndex + 1
        table.insert(self.libraryItemDataList[type], searchList[index])
        isAddBlockName = true
      end
      if searchList[index].cfg and searchList[index].cfg.messages then
        local argList = searchList[index].cfg.messages
        if 0 < #argList then
          if not isAddBlockName then
            table.insert(self.libraryItemDataList[type], searchList[index])
          end
          for i = 1, #argList do
            local curArgList = argList[i]
            if curArgList.msg and curArgList.msg ~= "" then
              self.libraryItemNameList[type][nameIndex] = curArgList.msg
              self.libraryItemName2DataList[type][nameIndex] = #self.libraryItemDataList[type]
              nameIndex = nameIndex + 1
            end
          end
        end
      end
    end
  else
    local nameIndex = 1
    for index = 1, #searchList do
      local realName
      if searchList[index].scope then
        local tmcfg = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(searchList[index].id)
        if tmcfg then
          realName = tmcfg.name
        end
      end
      if searchList[index].uiCfg and searchList[index].uiCfg.params then
        local argList = searchList[index].uiCfg.params
        if 0 < #argList then
          for i = 1, #argList do
            local curArgList = argList[i]
            for ci = 1, #curArgList do
              if curArgList[ci].type == VCFieldType.Label and curArgList[ci].value ~= " " then
                if realName then
                  self.libraryItemNameList[type][nameIndex] = realName
                else
                  self.libraryItemNameList[type][nameIndex] = curArgList[ci].value
                end
                self.libraryItemName2DataList[type][nameIndex] = #self.libraryItemDataList[type] + 1
                nameIndex = nameIndex + 1
              end
            end
          end
          table.insert(self.libraryItemDataList[type], searchList[index])
        end
      end
    end
  end
end

function VisualCodeSearchMain:OnShow(param)
  if param.searchType then
    self.view:OnShow(param.searchType, param.blockTypeID)
  end
  self:Refresh(param)
  self.SearchRoot:setVisible(true)
end

function VisualCodeSearchMain:OnHide()
  self.SearchRoot:setVisible(false)
  self:UnRegSearchSchedule()
  self.searchType = nil
end

function VisualCodeSearchMain:OnHideForCfgList()
  self.SearchRoot:setVisible(false)
  self:UnRegSearchSchedule()
  self.searchType = nil
  self:ClearSearchResult()
end

function VisualCodeSearchMain:Refresh(param)
  if param.pos then
    self.SearchRoot:setPosition(param.pos.x, param.pos.y)
  end
  if param.size then
    self.SearchRoot:setHeight(param.size.height)
  end
  self.model = param.model
  self.selectorCtrl = param.selectorCtrl
  local text = self.widgets.inputBar:getText()
  self.searchType = param.searchType
  self.curClassifyID = param.blockTypeID
  self.paramID = param.paramId
  self:InitAllTagList()
  self:ClearSearchResult()
  self:RefreshSearchList()
  self:RefreshTagPanel()
  self:RefreshInputBar()
end

function VisualCodeSearchMain:RefreshInputBar()
  self.widgets.inputBar:setText("")
  self.widgets.inputBar:setFocus(true)
end

function VisualCodeSearchMain:RefreshTagPanel()
  self:RefreshTagPanelUIState()
  self.widgets.tagPanel:setVisible(true)
end

function VisualCodeSearchMain:ClearSearchList()
  self.libraryItemDataList = {}
  self.libraryItemName2DataList = {}
  self.libraryItemNameList = {}
end

function VisualCodeSearchMain:OnRemove()
  self:UnRegisterUIEvents()
  self:UnRegSearchSchedule()
  self.recentSearchList = nil
  self.view:OnRemove()
end

function VisualCodeSearchMain:InitAllTagList()
  local list = getkv(self:GetRecordKeyName()) or {}
  self:FillRecentSearchTag(list)
  self:FillOfficalSearchTag()
end

function VisualCodeSearchMain:RefreshTagPanelUIState()
  local newHeight = self:CalcRecentSearchListNewHeight()
  if 0 < newHeight then
    local oriWidth = self.widgets.tagPanelRecentSearchList:getWidth()
    self.widgets.tagPanelRecentSearchList:setSize(oriWidth, newHeight)
    local panelHeight = self.widgets.tagPanelRecentSearchList:getY() + newHeight
    self.widgets.recentSearchPanel:setSize(364, panelHeight)
    self.widgets.recentSearchPanel:setVisible(true)
    if 0 < #self.officalTagStringList then
      self.widgets.officalTagPanel:setY(panelHeight + 16)
      self.widgets.officalTagPanel:setVisible(true)
    else
      self.widgets.officalTagPanel:setVisible(false)
    end
  else
    self.widgets.recentSearchPanel:setVisible(false)
    if 0 < #self.officalTagStringList then
      self.widgets.officalTagPanel:setY(0)
      self.widgets.officalTagPanel:setVisible(true)
    else
      self.widgets.officalTagPanel:setVisible(false)
    end
  end
end

function VisualCodeSearchMain:FillRecentSearchTag(list)
  self.recentSearchList = {}
  for key, value in pairs(list) do
    self.recentSearchList[key] = {
      name = value.name
    }
  end
  self:RecentTagLenAdjust()
  self.widgets.tagPanelRecentSearchList:setNumItems(#self.recentSearchList)
end

function VisualCodeSearchMain:FillOfficalSearchTag()
  self.officalTagStringList = {}
  if self.searchType and self.searchType ~= VisualCodeDef.VCSearchResultType.CodeBlock then
    self.widgets.tagPanelofficalTagStringList:setNumItems(0)
    return
  end
  local config = UGCGetInst("UGCRemoteConfig"):GetConfigByKey("VisualCodeSearchConfig")
  if config then
    if config.title and self.widgets.tagPanelofficalTagText then
      self.widgets.tagPanelofficalTagText:setText(config.title)
    end
    if config.key and 0 < #config.key then
      for index = 1, #config.key do
        if config.key[index] then
          local data = {
            name = config.key[index]
          }
          table.insert(self.officalTagStringList, data)
        end
      end
    end
  end
  self.widgets.tagPanelofficalTagStringList:setNumItems(#self.officalTagStringList)
end

function VisualCodeSearchMain:AddRecentSearchTag(text, tagState)
  if not self.recentSearchList then
    self.recentSearchList = {}
  end
  local repIdx
  for index = 1, #self.recentSearchList do
    local value = self.recentSearchList[index]
    if not value then
      break
    end
    if value.name == text then
      repIdx = index
      break
    end
  end
  if repIdx then
    table.remove(self.recentSearchList, repIdx)
  end
  table.insert(self.recentSearchList, 1, {name = text})
  if #self.recentSearchList > self.recentSearchMaxSize then
    self:RecentTagLenAdjust()
  end
  setkv(self:GetRecordKeyName(), self.recentSearchList)
  self.widgets.tagPanelRecentSearchList:setNumItems(#self.recentSearchList)
  self:RefreshTagPanel()
end

function VisualCodeSearchMain:RecentTagLenAdjust()
  for index = 1, #self.recentSearchList do
    if index > self.recentSearchMaxSize then
      self.recentSearchList[index] = nil
    end
  end
end

function VisualCodeSearchMain:SearchBtnClick(obj, context)
  local text = DefMgr:filterString(self.widgets.inputBar:getText(), false)
  text = string.gsub(text, "^%s*(.-)%s*$", "%1")
  self.widgets.inputBar:setText(text)
  self:UnRegSearchSchedule()
  if string.len(text) <= 0 then
    return
  end
  self:StandReport(text)
  if self.SearchResult and self.SearchResult.searchText == text then
    return
  end
  self:ClearSearchResult()
  local resDataList = self:Search(text)
  self:AddRecentSearchTag(text)
  self:ShowSearchResult(resDataList, text)
end

function VisualCodeSearchMain:RecentSearchListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.recentSearchList[idx + 1] then
    item:setText(self.recentSearchList[idx + 1].name)
  end
end

function VisualCodeSearchMain:SearchBlockString(text)
  local resList = {}
  local data = {}
  for key, curNameList in pairs(self.libraryItemNameList) do
    data.ItemNameList = curNameList
    local tempList = SearchAlgorithm.SearchForVisualCode(text, data)
    resList[key] = {}
    for index = 1, #tempList do
      table.insert(resList[key], 1, tempList[index])
    end
  end
  return resList
end

function VisualCodeSearchMain:SearchForCodeBlock(text)
  local resEnumList = self:SearchEnumString(text)
  local resParamList = self:SearchParamString(text)
  local enumIDMap = {}
  for index = 1, #resEnumList do
    local enumIndex = resEnumList[index]
    if enumIndex and self.libraryEnumData[enumIndex] then
      local enumInfo = self.libraryEnumData[enumIndex]
      if enumInfo.Type then
        enumIDMap[enumInfo.Type] = enumInfo
      end
    end
  end
  local paramResMap = {}
  for index = 1, #self.libraryBlockParamDef do
    local paramData = self.libraryBlockParamDef[index]
    if paramData and paramData.UseEnum then
      local sps = utils.split(paramData.UseEnum, "|")
      local curEnumID = tonumber(sps[1])
      if enumIDMap[curEnumID] and paramData.ID then
        paramResMap[paramData.ID] = paramData
      end
    end
  end
  for pIndex = 1, #resParamList do
    local paramIndex = resParamList[pIndex]
    if paramIndex and self.libraryBlockParamDef[paramIndex] then
      local paramData = self.libraryBlockParamDef[paramIndex]
      if paramData and paramData.ID then
        paramResMap[paramData.ID] = paramData
      end
    end
  end
  return paramResMap
end

function VisualCodeSearchMain:SearchEnumString(text)
  local resList = {}
  local data = {}
  data.ItemNameList = self.libraryEnumName
  local tempList = SearchAlgorithm.SearchForVisualCode(text, data)
  for index = 1, #tempList do
    table.insert(resList, 1, tempList[index])
  end
  return resList
end

function VisualCodeSearchMain:SearchParamString(text)
  local resList = {}
  local data = {}
  data.ItemNameList = self.libraryBlockParamName
  local tempList = SearchAlgorithm.SearchForVisualCode(text, data)
  for index = 1, #tempList do
    table.insert(resList, 1, tempList[index])
  end
  return resList
end

function VisualCodeSearchMain:processSearchList(searchList)
  if not searchList then
    return {}
  end
  local resDataList = {}
  for type, searchListOneType in pairs(searchList) do
    if searchListOneType and 0 < #searchListOneType then
      resDataList[type] = {}
      for index = 1, #searchListOneType do
        local dataIndex = searchListOneType[index]
        if self.libraryItemDataList[type][dataIndex] then
          table.insert(resDataList[type], self.libraryItemDataList[type][dataIndex])
        end
      end
    end
  end
  return resDataList
end

function VisualCodeSearchMain:Search(text)
  local resList = self:SearchBlockString(text)
  local resSingleList, resList = self:GenerateNoRepeteList(resList)
  local resParamList
  if self.searchType <= VisualCodeDef.VCSearchResultType.CodeBlockSelector then
    resParamList = self:SearchForCodeBlock(text)
    resList = self:MergeAllSearchResult(resList, resParamList, resSingleList)
  end
  return self:processSearchList(resList, resSingleList)
end

function VisualCodeSearchMain:GenerateNoRepeteList(searchList)
  local resList = {}
  local resSingleList = {}
  local sIndex = 1
  for type, searchListOneType in pairs(searchList) do
    if not searchListOneType then
      break
    end
    resList[type] = {}
    resSingleList[type] = {}
    local len = #searchListOneType
    for index = 1, #searchListOneType do
      local dataIndex = searchListOneType[index]
      if self.libraryItemName2DataList[type][dataIndex] then
        local realIndex = self.libraryItemName2DataList[type][dataIndex]
        if not resSingleList[type][realIndex] then
          resSingleList[type][realIndex] = true
          table.insert(resList[type], realIndex)
        end
      end
    end
  end
  return resSingleList, resList
end

function VisualCodeSearchMain:MergeAllSearchResult(resList, resParamList, resSingleList)
  if resList == nil or resParamList == nil or resSingleList == nil or not next(resParamList) then
    return resList
  end
  local resIndexList = {}
  local resSingleDataList = {}
  for type, itemDataList in pairs(self.libraryItemDataList) do
    if not itemDataList or not resSingleList[type] then
      break
    end
    resIndexList[type] = {}
    resSingleDataList[type] = {}
    for listIndex = 1, #itemDataList do
      local isInResList = resSingleList[type][listIndex]
      local isOk = false
      local curData = itemDataList[listIndex]
      if curData and curData.cfg and curData.cfg.messages then
        local msgList = curData.cfg.messages
        if 0 < #msgList then
          for i = 1, #msgList do
            local curMsgList = msgList[i]
            local argList = curMsgList.args
            if argList then
              for index = 1, #argList do
                local paramId = argList[index].paramid
                if paramId and resParamList[paramId] then
                  isOk = true
                  break
                end
              end
            end
            if isOk then
              break
            end
          end
        end
      end
      isOk = isOk or isInResList
      if isOk and not resSingleDataList[type][listIndex] then
        resSingleDataList[type][listIndex] = true
        table.insert(resIndexList[type], listIndex)
      end
    end
  end
  return resIndexList
end

function VisualCodeSearchMain:ClearRecentSearchBtnClick(obj, context)
  self:FillRecentSearchTag({})
  self:RefreshTagPanel()
  setkv(self:GetRecordKeyName(), self.recentSearchList)
end

function VisualCodeSearchMain:RecentSearchListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getText()
  self.widgets.inputBar:setText(text)
  local tagIndex = self.widgets.tagPanelRecentSearchList:getChildIndex(item) + 1
  self:SearchBtnClick(obj, context)
end

function VisualCodeSearchMain:InputBarKeyReturn(obj, context)
  self:SearchBtnClick(obj, context)
end

function VisualCodeSearchMain:InputBarTextChange(obj, context)
  local text = self.widgets.inputBar:getText()
  if #text == 0 then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    self.widgets.tagPanel:setVisible(true)
    self:ClearSearchResult()
  end
  local clampedText = self:ClampString(text, 24)
  if clampedText ~= text then
    self.widgets.inputBar:setText(clampedText)
  end
  self:RegSearchSchedule()
end

function VisualCodeSearchMain:UnRegSearchSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function VisualCodeSearchMain:RegSearchSchedule()
  self:UnRegSearchSchedule()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:SearchBtnClick()
    self.schedulerKey = nil
  end, 1, 0, 0, false)
end

function VisualCodeSearchMain:SetInputBarText(text)
  self.widgets.inputBar:setText(text)
end

function VisualCodeSearchMain:InputBarLostFocus(obj, context)
  local text = DefMgr:filterString(self.widgets.inputBar:getText(), false)
  self.widgets.inputBar:setText(text)
end

function VisualCodeSearchMain:IsUIVisible()
  return self.SearchRoot:isVisible()
end

function VisualCodeSearchMain:ClampString(str, max)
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
    if max <= count then
      resStr = string.sub(resStr, 1, i - 1)
      break
    end
  end
  return resStr
end

function VisualCodeSearchMain:ShowSearchResult(resList, searchText)
  self.SearchResult = {}
  self.SearchResult.searchText = searchText
  self.SearchResult.dataList = resList
  self.SearchResult.searchType = self.searchType
  if next(self.SearchResult.dataList) then
    self.widgets.empty:setVisible(false)
    self.widgets.emptyTip:setVisible(false)
    local param = {
      resList = self.SearchResult.dataList,
      model = self.model,
      selectorCtrl = self.selectorCtrl
    }
    self.view:RefreshResultList(self.searchType, param)
  else
    self.widgets.empty:setVisible(true)
    self.widgets.emptyTip:setVisible(true)
    self.view:HideResultList()
  end
  self.widgets.tagPanel:setVisible(false)
end

function VisualCodeSearchMain:OnCloseBtnClicked()
  if self.searchType and self.searchType == VisualCodeDef.VCSearchResultType.CodeBlock then
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLICK_SEARCH_TEMPLATE_CANCEL)
  end
  self:OnHideForCfgList()
end

function VisualCodeSearchMain:ClearSearchResult()
  self.SearchResult = {}
  self.widgets.empty:setVisible(false)
  self.widgets.emptyTip:setVisible(false)
  self.view:HideResultList()
end

function VisualCodeSearchMain:GetRecordKeyName()
  if self.searchType == VisualCodeDef.VCSearchResultType.CodeBlock then
    return "VCSearch_CodeBlock_records"
  elseif self.searchType == VisualCodeDef.VCSearchResultType.CodeBlockSelector then
    return "VCSearch_CodeBlock_Selector_records"
  else
    return "VCSearch_Enum_Selector_records"
  end
end

function VisualCodeSearchMain:HasSearchResult()
  if self.SearchResult and self.SearchResult.dataList and #self.SearchResult.dataList > 0 then
    return true
  end
  return false
end

function VisualCodeSearchMain:OnCloseSearch(param)
  local isClear = param.isClear
  local blockType = param.blockType
  local isCurIDNil = self.curClassifyID == nil
  local isParamIDNil = blockType == nil
  if not (not isClear and param.isCfgList and self:HasSearchResult()) or self.SearchResult.searchType ~= VisualCodeDef.VCSearchResultType.CodeBlock or isCurIDNil or isParamIDNil or self.curClassifyID ~= blockType then
    self:OnHideForCfgList()
  else
    self.searchType = self.SearchResult.searchType
    self.SearchRoot:setVisible(true)
  end
end

function VisualCodeSearchMain:StandReport(text)
  local eventTb = {}
  eventTb.search_keyword = text
  if self.searchType == VisualCodeDef.VCSearchResultType.CodeBlock then
    eventTb.standby1 = self.curClassifyID
  elseif self.paramID then
    eventTb.standby1 = tonumber(8 .. self.paramID)
  else
    eventTb.standby1 = 8
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5010", "MINI_CODE_SEARCH", "CodeSearch", "search", eventTb)
end

function VisualCodeSearchMain:OfficalTagStringListClickItem(obj, context)
  local item = context:getData()
  local btn = tolua.cast(item, "miniui.GButton")
  local text = btn:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.inputBar:setText(text)
  self:SearchBtnClick(obj, context)
end

function VisualCodeSearchMain:OfficalTagStringListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.officalTagStringList[idx + 1] then
    item:setText(self.officalTagStringList[idx + 1].name)
  end
end

function VisualCodeSearchMain:CalcRecentSearchListNewHeight()
  local itemNum = #self.recentSearchList
  if itemNum <= 0 then
    return 0
  end
  local lineNum = math.ceil(itemNum / self.widgets.tagPanelRecentSearchList:getColumnCount())
  local gapSize = self.widgets.tagPanelRecentSearchList:getLineGap() * math.max(lineNum - 1, 0)
  return lineNum * self.recentSearchItemSize.height + gapSize
end
