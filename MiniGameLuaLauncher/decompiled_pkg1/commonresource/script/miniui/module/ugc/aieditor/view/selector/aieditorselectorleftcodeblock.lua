local AIEditorSelectorLeftCodeBlock = ClassEx("AIEditorSelectorLeftCodeBlock", ClassList.AIEditorSelectorLeftCommon)

function AIEditorSelectorLeftCodeBlock:Init(param)
  if not param.root then
    return
  end
  self.m_parentview = param.view
  self.mainPanel = param.root
  self.view = param.view
  self.ctrl = param.ctrl
  self:LinkUI()
  self.curBlockListType = nil
  self.SceneFilterFlag = {
    GLOBAL = 1,
    LOCAL = 2,
    ITEMTYPE = 3,
    TEMPLATE_MAP = 4,
    CUSTOM_UI = 5,
    SELECTOR = 6
  }
  self.functionBlockLayer2Index = 10002
  self.m_SecondMaxIx = 120
  self:RegisterEvent()
end

function AIEditorSelectorLeftCodeBlock:OnShow(paramData, isInit, vtBlock)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self.vtBlockUINode = vtBlock
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self.isType2ClickScrolling = false
  self.type2BtnList = {}
  if paramData then
    self.paramData = paramData
    self:InitBlockList(self.paramData)
  end
end

function AIEditorSelectorLeftCodeBlock:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function AIEditorSelectorLeftCodeBlock:OnRemove()
  self:UnRegisterEvent()
end

function AIEditorSelectorLeftCodeBlock:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.blockListPanel = self.mainPanel:getChild("blockList")
  self.widgets.typeListPanel = self.mainPanel:getChild("type2List")
  self.widgets.blockListScrollPane = self.widgets.blockListPanel:getScrollPane()
  self.widgets.searchBtn = self.mainPanel:getChild("searchBtn")
  self:ListMobileAdjust(self.widgets.blockListPanel)
  self:ListMobileAdjust(self.widgets.typeListPanel)
end

function AIEditorSelectorLeftCodeBlock:GetResult()
  return self.result
end

function AIEditorSelectorLeftCodeBlock:RegisterEvent()
  self.evKeyBlockListPanelClick = self.widgets.blockListPanel:addEventListener(UIEventType_ClickItem, function(context)
    self:OnBlockListPanelItemClicked(self.widgets.blockListPanel, context)
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.blockListPanel, "GList.itemRenderer", function(comp, idx, obj)
    self:OnBlockListPanelRenderer(comp, idx, obj)
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.blockListPanel, "GList.itemProvider", function(comp, index)
    return self:OnBlockListPanelProvider(comp, index)
  end)
  self.evKeyTypeListPanelClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeListPanel, UIEventType_ClickItem, function(obj, context)
    self:OnTypeListPanelItemClicked(obj, context)
  end)
  self.evKeyBlockListPanelScroll = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.blockListPanel, UIEventType_Scroll, function(obj, context)
    self:OnBlockListScroll(obj, context)
  end)
  self.widgets.searchBtn:addEventListener(UIEventType_Click, function()
    self.m_parentview:ShowSearchView(self, AIDefine.selectorEnum.CodeParam, "block")
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.typeListPanel, "GList.itemRenderer", function(comp, idx, obj)
    self:OnTypeListPanelPanelRenderer(comp, idx, obj)
  end)
end

function AIEditorSelectorLeftCodeBlock:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.blockListPanel, self.evKeyBlockListPanelClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.typeListPanel, self.evKeyTypeListPanelClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.blockListPanel, self.evKeyBlockListPanelScroll)
end

function AIEditorSelectorLeftCodeBlock:OnBlockListPanelRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  obj:setName("blockList" .. idx + 1)
  local url = self:OnBlockListPanelProvider(comp, idx)
  local oldHeight = self:CellHeight(url)
  obj:setHeight(oldHeight)
  local cellData = self.m_Data[idx + 1]
  self:UpdateItemUI(obj, cellData)
  if cellData.titleIndex and not self.isType2ClickScrolling then
    local scrollDelta = cellData.titleIndex - self.curType2Index
    if self.blockListScrollUpOrDown and scrollDelta < 0 or not self.blockListScrollUpOrDown and 0 < scrollDelta then
      self:SyncType2CheckStateForScroll(cellData.titleIndex, false)
    end
  end
end

function AIEditorSelectorLeftCodeBlock:UpdateItemUI(obj, cellData, index)
  if cellData.isTitle then
    local title = obj:getChild("title")
    if title then
      title:setText(cellData.name)
    end
  else
    obj:removeChildren()
    local data = {
      isCfgNode = true,
      uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(cellData.cfg),
      touchCopy = true,
      parentNode = obj
    }
    local luaNode = GetInst("AIEditorFactory"):CreateNode(data)
    if luaNode then
      luaNode:SetDefCfg(cellData.cfg)
      local height = luaNode:GetLinkHeight()
      local size = obj:getSize()
      luaNode:SetPosition(0, size.height / 2 - height / 2)
      luaNode:RefreshLink(0, size.height / 2 - height / 2)
      obj:setCustomData(cellData)
      if cellData.cfg.HeightPx and 0 < cellData.cfg.HeightPx then
        obj:setHeight(cellData.cfg.HeightPx)
      end
    end
  end
end

function AIEditorSelectorLeftCodeBlock:OnBlockListPanelItemClicked(obj, context)
  if not self.isClickBlock then
    return
  end
  if TriggerEventNameWithParamNum[self.paramData.blockCfgID] then
    return
  end
  local itemObj = tolua.cast(context:getData(), "miniui.GButton")
  local blockData = itemObj:getCustomData()
  self:SetResult(blockData)
  self.isClickBlock = false
end

function AIEditorSelectorLeftCodeBlock:SetResult(blockData)
  if blockData and not blockData.isTitle then
    local paramList = {
      paramid = self.paramData.paramId,
      valuetype = self.paramData.valueType,
      value = nil,
      blockCfg = blockData.cfg
    }
    if self.ctrl then
      self.ctrl:OnCBSelectorClickBlockStart()
    end
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
    if self.ctrl then
      self.ctrl:OnCBSelectorClickBlockEnd()
    end
  end
end

function AIEditorSelectorLeftCodeBlock:OnBlockListPanelProvider(comp, index)
  return self:GetItemNodeUrl(self.m_Data[index + 1])
end

function AIEditorSelectorLeftCodeBlock:GetItemNodeUrl(cellData)
  if cellData.isTitle then
    return "ui://ugc_aieditor/leftListTitle"
  end
  return "ui://ugc_aieditor/leftListBlock1"
end

function AIEditorSelectorLeftCodeBlock:CellHeight(uiUrl)
  local ret = 70
  if uiUrl == "ui://ugc_aieditor/leftListTitle" then
    ret = 60
  end
  return ret
end

function AIEditorSelectorLeftCodeBlock:OnTypeListPanelPanelRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  if obj then
    obj:setTitle(self.typeListDatas[idx + 1].name)
    obj:setCustomData(idx + 1)
    local iconPath
    if self.curType2Index == idx + 1 then
      iconPath = self:GetIconPath(idx + 1, true)
    else
      iconPath = self:GetIconPath(idx + 1, false)
    end
    if iconPath then
      obj:setIcon(iconPath)
    end
    self.type2BtnList[idx + 1] = obj
  end
end

function AIEditorSelectorLeftCodeBlock:OnTypeListPanelItemClicked(obj, context)
  local obj = tolua.cast(context:getData(), "miniui.GButton")
  if obj then
    local itemIndex = obj:getCustomData()
    if itemIndex == nil then
      return
    end
    self:SyncType2CheckStateForScroll(itemIndex, true)
  end
end

function AIEditorSelectorLeftCodeBlock:IsVisible(fcID)
  local isVisible = self.mainPanel:isVisible()
  if isVisible and self.paramData and self.paramData.blockFCID and self.paramData.blockFCID == fcID then
    return true
  else
    return false
  end
end

function AIEditorSelectorLeftCodeBlock:InitBlockList(param)
  self.m_Data = {}
  self.typeListDatas = {}
  self.curType2Index = -1
  local blockDatas = self:GetBlockParamInfo(param.paramId, param.leftOrRight, param.anyValFilterList)
  if not blockDatas then
    self.widgets.blockListPanel:setNumItems(0)
    self.widgets.typeListPanel:setNumItems(0)
    return
  end
  local interface = GetInst("AIEditorFunction")
  local sortCfg = self:GetTypeListSortCfg()
  self.sortCfg = {}
  for index = 1, #sortCfg do
    local layer2Index = sortCfg[index]
    if blockDatas[layer2Index] and 0 < #blockDatas[layer2Index] then
      local titleData = {}
      titleData.isTitle = true
      titleData.name = interface:GetLayer2Name(layer2Index)
      titleData.titleIndex = #self.typeListDatas + 1
      table.insert(self.m_Data, titleData)
      table.insert(self.sortCfg, layer2Index)
      for index = 1, #blockDatas[layer2Index] do
        local codeData = {}
        codeData.isTitle = false
        codeData.cfg = blockDatas[layer2Index][index]
        codeData.titleIndex = #self.typeListDatas + 1
        table.insert(self.m_Data, codeData)
      end
      local type2Data = {}
      type2Data.name = titleData.name
      type2Data.index = #self.sortCfg
      type2Data.blockNum = #blockDatas[layer2Index]
      table.insert(self.typeListDatas, type2Data)
    end
  end
  self.widgets.blockListPanel:setVirtual()
  self.widgets.blockListPanel:setNumItems(#self.m_Data)
  self.curType2Index = 1
  self.widgets.typeListPanel:setVirtual()
  self.widgets.typeListPanel:setNumItems(#self.typeListDatas)
  self.widgets.typeListPanel:setSelectedIndex(0)
  self.widgets.typeListPanel:scrollToView(0, false)
  self.widgets.blockListPanel:scrollToView(0, false)
  self.curBlockScrollPosY = self.widgets.blockListScrollPane:getPosY()
end

function AIEditorSelectorLeftCodeBlock:EventTab()
  local switch = {
    [AIDefine.msg.CLICK_TEMPLATE_NODE] = function(eventName, param)
      if self.mainPanel and not tolua.isnull(self.mainPanel) and self.mainPanel:isVisible() and param.uiNode then
        local blockData = param.uiNode:getCustomData()
        if blockData and type(blockData) == "table" and not blockData.isTitle then
          self.isClickBlock = true
        end
      end
    end
  }
  return switch
end

function AIEditorSelectorLeftCodeBlock:CanShowBlock(data, returntype, leftorright)
  local ret = false
  if 0 < returntype and data.output ~= returntype then
    return ret
  end
  if not self:CheckEditSceneAndDisplay(data.ID, data.SceneFilter, tonumber(data.Sort), data.Display) then
    return ret
  end
  local curLeftRightSign = tonumber(data.LeftRightSign)
  if curLeftRightSign ~= 0 and curLeftRightSign ~= leftorright then
    return ret
  end
  return true
end

function AIEditorSelectorLeftCodeBlock:CanShowBlockSimple(data)
  local ret = false
  if not self:CheckEditSceneAndDisplay(data.ID, data.SceneFilter, tonumber(data.Sort), data.Display) then
    return ret
  end
  return true
end

function AIEditorSelectorLeftCodeBlock:GetBlockParamInfo(paramid, leftorright, anyValFilterList)
  local ret = {}
  if type(paramid) ~= "number" then
    return ret
  end
  local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", paramid)
  if not paramCsvDef then
    return ret
  end
  local blocksListIndex = 6
  local list = GetInst("AIDataAdapter"):GetBlockCfg()
  local selectList = list[blocksListIndex].blocklist
  for k, v in pairs(selectList) do
    local tlist = selectList[k]
    ret[k] = {}
    for i = 1, #tlist do
      if self:CanShowBlock(tlist[i], paramCsvDef.CheckType, leftorright) then
        table.insert(ret[k], tlist[i])
      end
    end
  end
  return ret
end

function AIEditorSelectorLeftCodeBlock:CheckEditSceneAndDisplay(ID, sceneFilter, sort, display)
  local ret = true
  if display and 1 <= display then
    if display == 1 and getCreateLevel() <= 0 then
      return false
    elseif display == 2 and GetClientInfo():getApiId() ~= 999 then
      return false
    elseif display == 3 and AccountManager:getUin() >= 10000 then
      return false
    elseif display == 4 and isAbroadEvn() then
      return false
    elseif display == 5 and not isAbroadEvn() then
      return false
    elseif display == 6 and (isAbroadEvn() or not ScriptSupportFunc:checkIsDeveloper()) then
      return false
    elseif display == 7 and (not isAbroadEvn() or not ScriptSupportFunc:checkIsDeveloper()) then
      return false
    elseif display == 8 then
      return false
    end
  end
  ret = 0 < tonumber(sceneFilter[1])
  return ret
end

function AIEditorSelectorLeftCodeBlock:SyncType2CheckStateForScroll(type2Index, scrollBlockOrType2)
  if self.curType2Index == type2Index then
    return
  end
  if self.type2BtnList[self.curType2Index] and self.type2BtnList[type2Index] then
    local prevObj = self.type2BtnList[self.curType2Index]
    local nextObj = self.type2BtnList[type2Index]
    local iconPath
    if prevObj then
      iconPath = self:GetIconPath(self.curType2Index, false)
      if iconPath then
        prevObj:setIcon(iconPath)
      end
    end
    self.widgets.typeListPanel:setSelectedIndex(type2Index - 1)
    iconPath = self:GetIconPath(type2Index, true)
    if iconPath then
      nextObj:setIcon(iconPath)
    end
    self.curType2Index = type2Index
    if scrollBlockOrType2 then
      local num = 0
      for index = 1, #self.typeListDatas do
        if type2Index <= index then
          break
        end
        num = num + self.typeListDatas[index].blockNum + 1
      end
      self.isType2ClickScrolling = true
      self.widgets.blockListPanel:scrollToView(num, false)
      self.isType2ClickScrolling = false
    else
      self.widgets.typeListPanel:scrollToView(type2Index - 1, false)
    end
  end
end

function AIEditorSelectorLeftCodeBlock:OnBlockListScroll(obj, context)
  if not self.curBlockScrollPosY then
    self.curBlockScrollPosY = self.widgets.blockListScrollPane:getPosY()
    return
  end
  local posY = self.widgets.blockListScrollPane:getPosY()
  local delta = posY - self.curBlockScrollPosY
  if delta ~= 0 then
    self.blockListScrollUpOrDown = delta < 0
  end
  self.curBlockScrollPosY = self.widgets.blockListScrollPane:getPosY()
end

function AIEditorSelectorLeftCodeBlock:GetSearchData()
  self.blockFCID = 1
  if not self.blockFCID then
    return {}
  end
  self.blockSearchData = {
    titleData = {
      [self.blockFCID] = {}
    },
    searchData = {
      [self.blockFCID] = {}
    }
  }
  if self.m_Data then
    local list = self.m_Data
    local titleId = 0
    for _, v in ipairs(list) do
      if v.isTitle then
        titleId = titleId + 1
        self.blockSearchData.titleData[self.blockFCID][titleId] = v
      elseif v.cfg and next(v.cfg) then
        local data = copy_table(v)
        data.titleId = titleId
        table.insert(self.blockSearchData.searchData[self.blockFCID], data)
      end
    end
  end
  return self.blockSearchData.searchData
end

function AIEditorSelectorLeftCodeBlock:ChangeSearchData(resultData)
  if not self.blockFCID then
    return resultData
  end
  if resultData then
    local blockListData = {
      [self.blockFCID] = {}
    }
    if resultData[self.blockFCID] then
      local hasTitleIds = {}
      for index = 1, #resultData[self.blockFCID] do
        local curData = resultData[self.blockFCID][index]
        if curData.titleId and not hasTitleIds[curData.titleId] then
          hasTitleIds[curData.titleId] = true
          if self.blockSearchData.titleData[self.blockFCID][curData.titleId] then
            table.insert(blockListData[self.blockFCID], self.blockSearchData.titleData[self.blockFCID][curData.titleId])
          end
        end
        table.insert(blockListData[self.blockFCID], curData)
      end
    end
    return blockListData
  end
  return resultData
end

function AIEditorSelectorLeftCodeBlock:GetTypeListSortCfg()
  local ret = {}
  for i = 1, self.m_SecondMaxIx do
    table.insert(ret, i)
  end
  return ret
end

function AIEditorSelectorLeftCodeBlock:GetIconPath(typeIndex, isSelected)
  if not self.sortCfg[typeIndex] then
    return nil
  end
  local layer2Index = self.sortCfg[typeIndex]
  if isSelected then
    return "ui://ugc_visualcode/sort_s_" .. layer2Index
  else
    return "ui://ugc_visualcode/sort_n_" .. layer2Index
  end
end

function AIEditorSelectorLeftCodeBlock:GetBlockCount(param)
  local blockDatas = self:GetBlockParamInfo(param.paramId, param.leftOrRight, param.anyValFilterList)
  if blockDatas then
    for k, v in pairs(blockDatas) do
      if next(v) then
        return true
      end
    end
  end
  return false
end
