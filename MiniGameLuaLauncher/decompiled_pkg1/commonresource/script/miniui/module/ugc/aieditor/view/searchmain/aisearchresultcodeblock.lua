local AISearchResultCodeBlock = ClassEx("AISearchResultCodeBlock")

function AISearchResultCodeBlock:Create(param)
  return ClassList.AISearchResultCodeBlock.new(param)
end

function AISearchResultCodeBlock:Init(param)
  self.root = param.root
  self.parentRoot = param.parentRoot
  self:InitUI()
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
end

function AISearchResultCodeBlock:InitUI()
  self.widgets = {}
  self.widgets.main = self.root
  self.widgets.itemList = self.widgets.main:getChild("itemList")
  self.widgets.itemList:setVirtual()
  self.widgets.typeList = self.widgets.main:getChild("typeList")
  self.widgets.typeList:setVirtual()
  self.widgets.itemListScrollPane = self.widgets.itemList:getScrollPane()
  self.uiController = self.widgets.main:getController("c1")
end

function AISearchResultCodeBlock:RegisterUIEvents()
  self.widgets.itemList:addEventListener(UIEventType_ClickItem, function(context)
    self:OnItemListItemClicked(context)
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnItemListItemRenderer(comp, idx, obj)
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.itemList, "GList.itemProvider", function(comp, idx)
    return self:OnItemListItemProvider(comp, idx)
  end)
  self.widgets.itemList:addEventListener(UIEventType_Scroll, function(context)
    self:OnItemListScroll(context)
  end)
  self.widgets.typeList:addEventListener(UIEventType_ClickItem, function(context)
    self:OnTypeListItemClicked(context)
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.typeList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnTypeListItemRenderer(comp, idx, obj)
  end)
end

function AISearchResultCodeBlock:UnRegisterUIEvents()
end

function AISearchResultCodeBlock:OnShow(param, searchType)
  if not self.root then
    return
  end
  self.root:setVisible(true)
  if not param then
    return
  end
  self.curTypeIndex = 1
  self.isType2ClickScrolling = false
  self.itemListScrollUpOrDown = nil
  self.typeBtnList = {}
  self.model = param.model
  self.selectorCtrl = param.selectorCtrl
  self.searchType = searchType
  self:AdjustUI()
  self._msgHandler:regByEventTab(self._EventList)
  self:RegisterUIEvents()
  self:InitBlockList(param)
end

function AISearchResultCodeBlock:OnHide()
  if not self.root then
    return
  end
  self.root:setVisible(false)
  self:UnRegisterUIEvents()
  self._msgHandler:unregByEventTab(self._EventList)
end

function AISearchResultCodeBlock:OnRemove()
  self:UnRegisterUIEvents()
  self._msgHandler:unregByEventTab(self._EventList)
end

function AISearchResultCodeBlock:InitBlockList(param)
  if not (param and param.resList) or not next(param.resList) then
    self.widgets.itemList:setNumItems(0)
    return
  end
  self.isClickBlock = false
  self.dataList = self.model:ChangeSearchData(param.resList)
  self.resList = param.resList
  self.widgets.itemList:setLineGap(15)
  self.widgets.itemList:setColumnGap(15)
  self.widgets.itemList:setColumnCount(1)
  self.widgets.itemList:setAutoResizeItem(false)
  self:ProcessDataList()
  self.widgets.itemList:setNumItems(#self.allDataList)
  self.widgets.itemList:scrollToView(0, false)
  if self.typeListDatas then
    self.widgets.typeList:setVisible(true)
    self.widgets.typeList:setNumItems(#self.typeListDatas)
    self.widgets.typeList:setSelectedIndex(0)
    self.widgets.typeList:scrollToView(0, false)
  else
    self.widgets.typeList:setVisible(false)
  end
end

function AISearchResultCodeBlock:ProcessDataList()
  local interface = GetInst("AIEditorFunction")
  self.allDataList = {}
  if self.searchType == AIDefine.AISearchResultType.CodeBlock then
    self.typeListDatas = {}
    for layer1Index, curDataList in pairs(self.dataList) do
      if curDataList then
        local titleData = {}
        titleData.isTitle = true
        titleData.name = interface:GetLayer1TypeName(layer1Index)
        titleData.titleIndex = #self.typeListDatas + 1
        table.insert(self.allDataList, titleData)
        for index = 1, #curDataList do
          local codeData = {}
          codeData.isTitle = false
          codeData.cfg = curDataList[index].cfg
          codeData.titleIndex = #self.typeListDatas + 1
          codeData.trigger = curDataList[index].trigger
          table.insert(self.allDataList, codeData)
        end
        local type2Data = {}
        type2Data.name = titleData.name
        type2Data.blockNum = #curDataList
        type2Data.layer1Index = layer1Index
        table.insert(self.typeListDatas, type2Data)
      end
    end
  else
    self.typeListDatas = nil
    for key, value in pairs(self.dataList) do
      if value then
        for index = 1, #value do
          table.insert(self.allDataList, value[index])
        end
      end
    end
  end
end

function AISearchResultCodeBlock:OnItemListItemClicked(context)
  if not self.isClickBlock or not self:IsProcessClick() then
    return
  end
  local isCBSelectorProcessValid = self.searchType == AIDefine.AISearchResultType.CodeBlockSelector and self.selectorCtrl and self.selectorCtrl:IsAddMode()
  local itemObj = tolua.cast(context:getData(), "miniui.GButton")
  local cellData = itemObj:getCustomData()
  if cellData and not cellData.isTitle then
    local paramList = {
      paramid = self.model.paramData.paramId,
      valuetype = self.model.paramData.valueType,
      value = nil,
      blockCfg = cellData.cfg
    }
    if isCBSelectorProcessValid then
      self.selectorCtrl:OnCBSelectorClickBlockStart()
    end
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
    if isCBSelectorProcessValid then
      self.selectorCtrl:OnCBSelectorClickBlockEnd()
    end
  end
  if isCBSelectorProcessValid then
    self.selectorCtrl:MoveLayer(self.root, true)
  end
  self.isClickBlock = false
end

function AISearchResultCodeBlock:OnItemListItemRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  obj:setName("blockList" .. idx + 1)
  local cellData = self.allDataList[idx + 1]
  local isVar = cellData.scope
  if cellData.isTitle then
    local title = obj:getChild("title")
    if title then
      local name = cellData.name
      if isVar then
        name = name .. "-" .. self:GetVarScopeString(cellData.scope)
      end
      title:setText(name)
    end
  else
    obj:removeChildren()
    local luaNode = self:CreateTemplateBlock(obj, cellData.cfg)
    if luaNode then
      local height = luaNode:GetHeight()
      local size = obj:getSize()
      luaNode:SetPosition(5, 0)
      obj:setCustomData(cellData)
      if cellData.trigger then
        luaNode:SetDefCfg(cellData.trigger)
      end
      obj:setHeight(height)
    end
  end
  if self.typeListDatas and not self.isType2ClickScrolling then
    local scrollDelta = cellData.titleIndex - self.curTypeIndex
    if self.itemListScrollUpOrDown and scrollDelta < 0 or not self.itemListScrollUpOrDown and 0 < scrollDelta then
      self:SyncType2CheckStateForScroll(cellData.titleIndex, false)
    end
  end
end

function AISearchResultCodeBlock:CreateTemplateBlock(obj, defCfg)
  local uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(defCfg)
  local data = {
    isCfgNode = true,
    uiCfg = uiCfg,
    touchCopy = true,
    parentNode = obj
  }
  local luaNode = GetInst("AIEditorFactory"):CreateNode(data)
  if luaNode then
    luaNode:SetDefCfg(defCfg)
    if defCfg.uuid then
      luaNode:SetKeyVal(AIDefine.blockFlgKey.varid, defCfg.uuid)
    end
  end
  return luaNode
end

function AISearchResultCodeBlock:OnItemListItemProvider(comp, idx)
  local cellData = self.allDataList[idx + 1]
  if cellData.isTitle then
    return "ui://ugc_aieditor/rightListTitle"
  elseif not cellData.cfg then
    return "ui://ugc_aieditor/leftListBlock1"
  end
  return "ui://ugc_aieditor/leftListBlock1"
end

function AISearchResultCodeBlock:OnItemListScroll(context)
  if not self.curBlockScrollPosY then
    self.curBlockScrollPosY = self.widgets.itemListScrollPane:getPosY()
    return
  end
  local posY = self.widgets.itemListScrollPane:getPosY()
  local delta = posY - self.curBlockScrollPosY
  if delta ~= 0 then
    self.itemListScrollUpOrDown = delta < 0
  end
  self.curBlockScrollPosY = self.widgets.itemListScrollPane:getPosY()
end

function AISearchResultCodeBlock:OnTypeListItemClicked(context)
  local itemObj = tolua.cast(context:getData(), "miniui.GButton")
  if not itemObj then
    return
  end
  local itemIndex = itemObj:getCustomData()
  if itemIndex == nil then
    return
  end
  self:SyncType2CheckStateForScroll(itemIndex, true)
end

function AISearchResultCodeBlock:OnTypeListItemRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  obj:setName("typeList" .. idx + 1)
  obj:setCustomData(idx + 1)
  if not self.typeListDatas then
    return
  end
  local titleData = self.typeListDatas[idx + 1]
  local title = obj:getChild("title")
  if title and titleData then
    title:setText(titleData.name)
    if titleData.layer1Index then
      local isSelected = self.curTypeIndex == idx + 1
      local iconPath = self:GetIconPath(titleData.layer1Index, isSelected)
      if iconPath then
        obj:setIcon(iconPath)
      end
    end
  end
  self.typeBtnList[idx + 1] = obj
end

function AISearchResultCodeBlock:EventTab()
  local switch = {
    [AIDefine.msg.CLICK_TEMPLATE_NODE] = function(eventName, param)
      if self.searchType > AIDefine.AISearchResultType.CodeBlockSelector then
        return
      end
      if self.parentRoot and self.parentRoot:isVisible() and self.widgets.main and self.widgets.main:isVisible() and param.uiNode then
        local blockData = param.uiNode:getCustomData()
        if blockData and type(blockData) == "table" and not blockData.isTitle then
          if self.searchType == AIDefine.AISearchResultType.CodeBlock then
            self.isClickBlock = false
            local paramList = {}
            if not blockData.trigger then
              paramList.cfg = blockData.cfg
            else
              paramList.cfg = blockData.trigger
            end
            paramList.gPos = param.uiNode:localToGlobal({x = 0, y = 0})
            self._msgHandler:dispatcher(AIDefine.msg.CLICK_TEMPLETE_BOX_BLOCK, paramList)
            self._msgHandler:dispatcher(AIDefine.msg.CLOSE_BLOCK_TEMPLETE_LIST)
          else
            self.isClickBlock = true
          end
        end
      end
    end
  }
  return switch
end

function AISearchResultCodeBlock:IsProcessClick()
  return self.searchType == AIDefine.AISearchResultType.CodeBlockSelector
end

function AISearchResultCodeBlock:GetVarScopeString(scope)
  return scope == 1 and GetS(15000) or GetS(15001)
end

function AISearchResultCodeBlock:onTypeListSelected(index)
end

function AISearchResultCodeBlock:SyncType2CheckStateForScroll(typeIndex, scrollBlockOrType)
  if self.curTypeIndex == typeIndex or not self.typeListDatas then
    return
  end
  if self.typeBtnList[self.curTypeIndex] and self.typeBtnList[typeIndex] then
    local prevObj = self.typeBtnList[self.curTypeIndex]
    local nextObj = self.typeBtnList[typeIndex]
    local iconPath
    if prevObj then
      local titleData = self.typeListDatas[self.curTypeIndex]
      if titleData then
        iconPath = self:GetIconPath(titleData.layer1Index, false)
        if iconPath then
          prevObj:setIcon(iconPath)
        end
      end
    end
    self.widgets.typeList:setSelectedIndex(typeIndex - 1)
    local titleData = self.typeListDatas[typeIndex]
    if titleData then
      iconPath = self:GetIconPath(titleData.layer1Index, true)
      if iconPath then
        nextObj:setIcon(iconPath)
      end
    end
    self.curTypeIndex = typeIndex
    if scrollBlockOrType then
      local num = 0
      for index = 1, #self.typeListDatas do
        if typeIndex <= index then
          break
        end
        num = num + self.typeListDatas[index].blockNum + 1
      end
      self.isType2ClickScrolling = true
      self.widgets.itemList:scrollToView(num, false)
      self.isType2ClickScrolling = false
    else
      self.widgets.typeList:scrollToView(typeIndex - 1, false)
    end
  end
end

function AISearchResultCodeBlock:GetIconPath(typeIndex, isSelected)
  if not typeIndex then
    return ""
  end
  if isSelected then
    return "ui://ugc_visualcode/search_icon_s_" .. typeIndex
  else
    return "ui://ugc_visualcode/search_icon_n_" .. typeIndex
  end
end

function AISearchResultCodeBlock:AdjustUI()
  if self.uiController then
    if self.searchType == AIDefine.AISearchResultType.CodeBlock then
      self.uiController:setSelectedIndex(1)
    else
      self.uiController:setSelectedIndex(0)
    end
  end
end
