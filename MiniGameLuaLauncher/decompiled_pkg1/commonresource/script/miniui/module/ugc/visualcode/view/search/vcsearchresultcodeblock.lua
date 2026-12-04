local VCSearchResultCodeBlock = ClassEx("VCSearchResultCodeBlock")

function VCSearchResultCodeBlock:Create(param)
  return ClassList.VCSearchResultCodeBlock.new(param)
end

function VCSearchResultCodeBlock:Init(param)
  self.root = param.root
  self.parentRoot = param.parentRoot
  self:InitUI()
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
end

function VCSearchResultCodeBlock:InitUI()
  self.widgets = {}
  self.widgets.main = self.root
  self.widgets.itemList = self.widgets.main:getChild("itemList")
  self.widgets.itemList:setVirtual()
  self.widgets.typeList = self.widgets.main:getChild("typeList")
  self.widgets.typeList:setVirtual()
  self.widgets.itemListScrollPane = self.widgets.itemList:getScrollPane()
  self.uiController = self.widgets.main:getController("c1")
end

function VCSearchResultCodeBlock:RegisterUIEvents()
  FuiRegEventAutoRecycle(self.widgets.itemList, UIEventType_ClickItem, function(this, context)
    self:OnItemListItemClicked(this, context)
  end)
  FuiRegCallBack(self.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnItemListItemRenderer(comp, idx, obj)
  end)
  FuiRegCallBack(self.widgets.itemList, "GList.itemProvider", function(comp, idx)
    return self:OnItemListItemProvider(comp, idx)
  end)
  FuiRegEventAutoRecycle(self.widgets.itemList, UIEventType_Scroll, function(this, context)
    self:OnItemListScroll(this, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.typeList, UIEventType_ClickItem, function(this, context)
    self:OnTypeListItemClicked(this, context)
  end)
  FuiRegCallBack(self.widgets.typeList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnTypeListItemRenderer(comp, idx, obj)
  end)
end

function VCSearchResultCodeBlock:UnRegisterUIEvents()
  UnFuiRegisterEvent(self.widgets.itemList, UIEventType_ClickItem)
  UnFuiRegisterEvent(self.widgets.itemList, UIEventType_Scroll)
  UnFuiRegisterEvent(self.widgets.typeList, UIEventType_ClickItem)
end

function VCSearchResultCodeBlock:OnShow(param, searchType)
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

function VCSearchResultCodeBlock:OnHide()
  if not self.root then
    return
  end
  self.root:setVisible(false)
  self:UnRegisterUIEvents()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VCSearchResultCodeBlock:OnRemove()
  self:UnRegisterUIEvents()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VCSearchResultCodeBlock:InitBlockList(param)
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

function VCSearchResultCodeBlock:ProcessDataList()
  local interface = GetInst("VisualCodeInterface")
  self.allDataList = {}
  if self.searchType == VisualCodeDef.VCSearchResultType.CodeBlock then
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

function VCSearchResultCodeBlock:OnItemListItemClicked(obj, context)
  if not self.isClickBlock or not self:IsProcessClick() then
    return
  end
  local isCBSelectorProcessValid = self.searchType == VisualCodeDef.VCSearchResultType.CodeBlockSelector and self.selectorCtrl and self.selectorCtrl:IsAddMode()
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
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
    if isCBSelectorProcessValid then
      self.selectorCtrl:OnCBSelectorClickBlockEnd()
    end
  end
  if isCBSelectorProcessValid then
    self.selectorCtrl:MoveLayer(self.root, true)
  end
  self.isClickBlock = false
end

function VCSearchResultCodeBlock:OnItemListItemRenderer(comp, idx, obj)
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
    local luaNode = GetInst("VisualCodeCreater"):CreateTemplateBlock(obj, cellData.cfg)
    if luaNode then
      local height = luaNode:GetLinkHeight()
      local size = obj:getSize()
      luaNode:SetPosition(0, size.height / 2 - height / 2)
      luaNode:RefreshLink(0, size.height / 2 - height / 2)
      if isVar then
        luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.ingoreRightClick, true)
      end
      obj:setCustomData(cellData)
      if cellData.trigger then
        luaNode:SetBaseCfg(cellData.trigger)
      end
    end
  end
  if self.typeListDatas and not self.isType2ClickScrolling then
    local scrollDelta = cellData.titleIndex - self.curTypeIndex
    if self.itemListScrollUpOrDown and scrollDelta < 0 or not self.itemListScrollUpOrDown and 0 < scrollDelta then
      self:SyncType2CheckStateForScroll(cellData.titleIndex, false)
    end
  end
end

function VCSearchResultCodeBlock:OnItemListItemProvider(comp, idx)
  local cellData = self.allDataList[idx + 1]
  if cellData.isTitle then
    return "ui://ugc_visualcode/leftListTitle"
  else
    if not cellData.cfg then
      return "ui://ugc_visualcode/leftListBlock1"
    end
    local blockType = cellData.cfg.blockType
    if blockType then
      if blockType == VSBlockType.ConditionElse then
        if #(cellData.cfg.messages or {}) > 2 then
          return "ui://ugc_visualcode/leftListBlock3"
        else
          return "ui://ugc_visualcode/leftListBlock2"
        end
      elseif blockType == VSBlockType.Condition then
        return "ui://ugc_visualcode/leftListBlock2"
      end
    end
  end
  return "ui://ugc_visualcode/leftListBlock1"
end

function VCSearchResultCodeBlock:OnItemListScroll(obj, context)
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

function VCSearchResultCodeBlock:OnTypeListItemClicked(this, context)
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

function VCSearchResultCodeBlock:OnTypeListItemRenderer(comp, idx, obj)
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

function VCSearchResultCodeBlock:EventTab()
  local switch = {
    [VisualCodeDef.msg.CLICK_TEMPLATE_NODE] = function(eventName, param)
      if self.searchType > VisualCodeDef.VCSearchResultType.CodeBlockSelector then
        return
      end
      if self.parentRoot and self.parentRoot:isVisible() and self.widgets.main and self.widgets.main:isVisible() and param.uiNode then
        local blockData = param.uiNode:getCustomData()
        if blockData and type(blockData) == "table" and not blockData.isTitle then
          if self.searchType == VisualCodeDef.VCSearchResultType.CodeBlock then
            self.isClickBlock = false
            local paramList = {}
            if not blockData.trigger then
              paramList.cfg = blockData.cfg
            else
              paramList.cfg = blockData.trigger
            end
            paramList.gPos = param.uiNode:localToGlobal({x = 0, y = 0})
            GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLICK_TEMPLATE_SEARCH_BLOCK, paramList)
            GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST)
          else
            self.isClickBlock = true
          end
        end
      end
    end
  }
  return switch
end

function VCSearchResultCodeBlock:IsProcessClick()
  return self.searchType == VisualCodeDef.VCSearchResultType.CodeBlockSelector
end

function VCSearchResultCodeBlock:GetVarScopeString(scope)
  return scope == 1 and GetS(15000) or GetS(15001)
end

function VCSearchResultCodeBlock:onTypeListSelected(index)
end

function VCSearchResultCodeBlock:SyncType2CheckStateForScroll(typeIndex, scrollBlockOrType)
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

function VCSearchResultCodeBlock:GetIconPath(typeIndex, isSelected)
  if not typeIndex then
    return ""
  end
  if isSelected then
    return "ui://ugc_visualcode/search_icon_s_" .. typeIndex
  else
    return "ui://ugc_visualcode/search_icon_n_" .. typeIndex
  end
end

function VCSearchResultCodeBlock:AdjustUI()
  if self.uiController then
    if self.searchType == VisualCodeDef.VCSearchResultType.CodeBlock then
      self.uiController:setSelectedIndex(1)
    else
      self.uiController:setSelectedIndex(0)
    end
  end
end
