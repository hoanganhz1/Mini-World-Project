local TextureCreatorNode = ClassEx("TextureCreatorNode", ClassList.UIEditorBaseNode)

function TextureCreatorNode:Init(param)
  if param.rootNode then
    self.rootNode = param.rootNode:getChild("textureCreator")
    self.widget = {}
    self.data = {}
    self.data.isAddChild = not UIEditorDef.UINODE_IS_ADDTOROOT
    self.widget.firstList = self.rootNode:getChildByPath("firstList")
    self.widget.secondList = self.rootNode:getChildByPath("secondList")
    self.widget.itemList = self.rootNode:getChildByPath("itemList")
    if self.widget.itemList then
      self:AddEventListener(self.widget.itemList, UIEventType_ClickItem, function(context)
        self:OnClickItem(context)
      end)
      self:SetCallBack(self.widget.itemList, "GList.itemRenderer", function(comp, idx, obj)
        self:RenderItemNode(idx, obj)
      end)
      self.widget.itemList:setVirtual()
      self:AddEventListener(self.widget.itemList, UIEventType_Scroll, function(context)
        local scrollPane = self.widget.itemList:getScrollPane()
        local offsetY = scrollPane:getPosY()
        local firstType = GetInst("UIEditorPicSelectorMgr"):getLayerOneTypeByIdx(self.firstIndex)
        GetInst("UIEditorInfo"):SetPageOffsetY(self.data.uiType, firstType, self.secondIndex, offsetY)
      end)
      GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widget.itemList)
    end
    self:SetVisible(false)
  end
  self:registerMsg()
end

function TextureCreatorNode:OnShow(param)
  param = param or {}
  self.param = param
  self.openType = param.openType or 1
  self.componentType = param.componentType
  self.model = param.model
  self:SetVisible(true)
  self:RefreshUI(self.openType, self.componentType)
  self.readyCreate = false
end

function TextureCreatorNode:OnHide()
  self:SetVisible(false)
end

function TextureCreatorNode:SetVisible(visible)
  self.rootNode:setVisible(visible)
end

function TextureCreatorNode:RefreshSelectorNode()
  self:RefreshLeftListForUpload()
end

function TextureCreatorNode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.refresh_pic_selector] = function(eventName, param)
      self:RefreshSelectorNode()
    end
  }
  return switch
end

function TextureCreatorNode:RefreshUI(openType, uiType)
  self.openType = openType
  self.data.uiType = uiType
  local firstIndex
  local selectorData = GetInst("UIEditorInfo"):GetSelectorData(uiType)
  if selectorData and selectorData.firstType then
    GetInst("UIEditorPicSelectorMgr"):getLayerOneTab()
    firstIndex = GetInst("UIEditorPicSelectorMgr"):getLayerOneIdx(selectorData.firstType)
  end
  self:RefreshFirstList(firstIndex)
  local firstType = GetInst("UIEditorPicSelectorMgr"):getLayerOneTypeByIdx(self.firstIndex)
  GetInst("UIEditorInfo"):SetSelectPage(self.data.uiType, firstType, self.secondIndex)
end

function TextureCreatorNode:RefreshFirstList(firstIndex)
  self.data.leftTitle = GetInst("UIEditorPicSelectorMgr"):getLayerOneTab()
  local titleIndex = GetInst("UIEditorPicSelectorMgr"):getSelectorTitleName(DEVUI_ICONRES_TYPE_CUSTOMPIC)
  local titleIndex_Map = GetInst("UIEditorPicSelectorMgr"):getSelectorTitleName(11)
  local customPicTitle = ""
  local customPicMapTitle = ""
  if type(titleIndex) == "number" then
    customPicTitle = GetS(titleIndex)
  end
  if type(titleIndex_Map) == "number" then
    customPicMapTitle = GetS(titleIndex_Map)
  end
  if self.widget.firstList then
    self.widget.firstList:removeChildren()
    self.data.customPicLeftIndex_Public = 0
    self.data.customPicLeftIndex_Map = 0
    for index, value in pairs(self.data.leftTitle) do
      local item = self.widget.firstList:addItemFromPool()
      if item then
        local title = item:getChild("title")
        if title then
          title:setText(value)
        end
        local res = string.format("ui://UIEditor/first_menu_icon_%d_", index)
        local iconUnSelect = item:getChild("icon_unsel")
        if iconUnSelect then
          iconUnSelect:setURL(res .. "1")
        end
        local iconSelect = item:getChild("icon_sel")
        if iconSelect then
          iconSelect:setURL(res .. "2")
        end
        self:AddEventListener(item, UIEventType_Click, function(context)
          if self.firstIndex == index then
            return
          end
          self.firstIndex = index
          self:RefreshSecondList(index)
          local firstType = GetInst("UIEditorPicSelectorMgr"):getLayerOneTypeByIdx(self.firstIndex)
          GetInst("UIEditorInfo"):SetSelectPage(self.data.uiType, firstType, 1)
        end)
      end
      if customPicTitle == value then
        self.data.customPicLeftIndex_Public = index
      elseif customPicMapTitle == value then
        self.data.customPicLeftIndex_Map = index
      end
    end
    self.firstIndex = GetInst("UIEditorPicSelectorMgr"):getLayerOneIdx(DEVUI_ICONRES_TYPE_NORMAL)
    if firstIndex then
      self.firstIndex = firstIndex
    end
    local childs = self.widget.firstList:getChildren()
    for index, item in ipairs(childs) do
      if self.firstIndex == index then
        item:setSelected(true)
        break
      end
    end
    self:RefreshSecondList(self.firstIndex)
  end
end

function TextureCreatorNode:RefreshSecondList(firstIndex)
  self.data.rightTitle = GetInst("UIEditorPicSelectorMgr"):getSelectorData(firstIndex)
  self.picNum = 0
  if self.widget.secondList then
    self.widget.secondList:removeChildren()
    self.rightItems = {}
    local num = 0
    for index, value in pairs(self.data.rightTitle) do
      local item = self.widget.secondList:addItemFromPool()
      if item then
        self.rightItems[index] = item
        local title = item:getChild("title")
        if title then
          title:setText(value.name)
        end
        self:AddEventListener(item, UIEventType_Click, function(context)
          if self.secondIndex == index then
            return
          end
          self.secondIndex = index
          local firstType = GetInst("UIEditorPicSelectorMgr"):getLayerOneTypeByIdx(self.firstIndex)
          GetInst("UIEditorInfo"):SetSelectPage(self.data.uiType, firstType, self.secondIndex)
          self.picNum = value.num
          self:SelectSecondItem(index)
        end)
      end
      if 0 == num then
        self.secondIndex = index
        self.picNum = value.num
      end
      num = num + 1
    end
    local firstType = GetInst("UIEditorPicSelectorMgr"):getLayerOneTypeByIdx(firstIndex)
    local secondIndex = GetInst("UIEditorInfo"):GetSecondIndex(self.data.uiType, firstType)
    if 0 < secondIndex then
      if self.data.rightTitle[secondIndex] then
        self.picNum = self.data.rightTitle[secondIndex].num
        self.secondIndex = secondIndex
      else
        self.secondIndex = 1
        if self.data.rightTitle and self.data.rightTitle[self.secondIndex] then
          self.picNum = self.data.rightTitle[self.secondIndex].num
        end
      end
    end
    local childs = self.widget.secondList:getChildren()
    for index, item in ipairs(childs) do
      if index == self.secondIndex then
        item:setSelected(true)
        break
      end
    end
    self:SelectSecondItem(self.secondIndex)
  end
end

function TextureCreatorNode:SelectSecondItem(secondIndex)
  if self.picNum then
    self.data.selectIndex = 1
    self.data.selectId = GetInst("UIEditorPicSelectorMgr"):getInternalId(self.firstIndex, self.secondIndex, self.data.selectIndex)
    local isCustomPic = self:IsLeftType_CustomPic(self.firstIndex)
    if not isCustomPic then
      self.widget.itemList:setNumItems(self.picNum)
    else
      self.widget.itemList:setNumItems(self.picNum + 1)
    end
    local firstType = GetInst("UIEditorPicSelectorMgr"):getLayerOneTypeByIdx(self.firstIndex)
    local offsetY = GetInst("UIEditorInfo"):GetPageOffsetY(self.data.uiType, firstType, self.secondIndex)
    self.widget.itemList:getScrollPane():setPosY(offsetY)
  end
end

function TextureCreatorNode:UpdateMoveTouch(cur_pos, offset, isDispatch)
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  if model then
    local curNode = model:getCurrentNodeData()
    if curNode and curNode.pComponentNode and curNode.pComponentNode.rootNode then
      local parent = curNode.pComponentNode.rootNode:getParent()
      if parent then
        local pos = parent:globalToLocal(cur_pos)
        local pivot = parent:getPivot()
        local size = parent:getSize()
        pos.x = pos.x + size.width * pivot.x
        pos.y = pos.y + size.height * pivot.y
        if offset then
          pos.x = pos.x - offset.x
          pos.y = pos.y - offset.y
        end
        curNode.pComponentNode:setPosition(pos.x, pos.y)
        curNode.pComponentNode:changeSelPos()
        if isDispatch then
          self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, pos)
        end
        return
      end
    end
  end
end

function TextureCreatorNode:RegisterTouchEvent(itemNode)
  if not itemNode then
    return
  end
  if itemNode.touchBeginKey then
    GetInst("UIEditorFunction"):UnRegisterUIEvent(itemNode, UIEventType_TouchBegin, itemNode.touchBeginKey)
  end
  if itemNode.touchMoveKey then
    GetInst("UIEditorFunction"):UnRegisterUIEvent(itemNode, UIEventType_TouchMove, itemNode.touchMoveKey)
  end
  if itemNode.touchEndKey then
    GetInst("UIEditorFunction"):UnRegisterUIEvent(itemNode, UIEventType_TouchEnd, itemNode.touchBeginKey)
  end
  itemNode.touchBeginKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_TouchBegin, function(context)
    if self.touchId then
      return
    end
    local itemNode = tolua.cast(context:getSender(), "miniui.GButton")
    local index = itemNode:getCustomData()
    if GetInst("UIEditorPicSelectorMgr"):getInternalId(self.firstIndex, self.secondIndex, index) == 0 then
      return
    end
    if self:IsBanPic(self.firstIndex, self.secondIndex, index) then
      ShowGameTips(GetS(305104))
      return
    end
    self.isHorizontalMove = false
    self.isVerticalMove = false
    self.touchPos = context:getInput():getPosition()
    self.touchId = context:getInput():getTouchId()
    context:captureTouch()
  end)
  itemNode.touchMoveKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_TouchMove, function(context)
    if self.touchId ~= context:getInput():getTouchId() then
      return
    end
    local itemNode = tolua.cast(context:getSender(), "miniui.GButton")
    local index = itemNode:getCustomData()
    if GetInst("UIEditorPicSelectorMgr"):getInternalId(self.firstIndex, self.secondIndex, index) == 0 then
      return
    end
    local newPos = context:getInput():getPosition()
    if not self.isHorizontalMove and not self.isVerticalMove then
      local deltaY = math.abs(newPos.y - self.touchPos.y)
      local deltaX = math.abs(newPos.x - self.touchPos.x)
      if 15 < deltaY then
        self.isVerticalMove = true
        return
      end
      if 15 < deltaX then
        self.isHorizontalMove = true
        context:stopPropagation()
        local icon = itemNode:getChild("icon") or itemNode:getChild("miniIcon")
        local size = itemNode:getSourceSize()
        self.offsetpos = itemNode:globalToLocal(newPos)
        self.data.selectIndex = itemNode:getCustomData()
        self.data.selectId = GetInst("UIEditorPicSelectorMgr"):getInternalId(self.firstIndex, self.secondIndex, index)
        if self:IsBanPic(self.firstIndex, self.secondIndex, self.data.selectIndex) then
          return
        end
        self:OnCreatorTexture(self.data.selectId, newPos, true)
      end
    end
    if self.isVerticalMove then
      return
    end
    if self.isHorizontalMove then
      self:UpdateMoveTouch(newPos, self.offsetpos)
    end
  end)
  itemNode.touchEndKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_TouchEnd, function(context)
    if self.touchId == context:getInput():getTouchId() then
      if self.isHorizontalMove then
        local newPos = context:getInput():getPosition()
        self:UpdateMoveTouch(newPos, self.offsetpos, true)
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok)
      end
      self.isHorizontalMove = false
      self.isVerticalMove = false
      self.offsetpos = nil
      self.touchId = nil
    end
  end)
end

function TextureCreatorNode:IsBanPic(firstIdx, secondIdx, selectIdx)
  local isCustomPic = self:IsLeftType_CustomPic(firstIdx)
  if not isCustomPic then
    return false
  end
  local cellData = GetInst("UIEditorPicSelectorMgr"):getTabParam(firstIdx, secondIdx, selectIdx)
  if cellData then
    if cellData.open_svr == 0 then
      return false
    elseif cellData.open_svr == 10 or cellData.open_svr == 91 then
      return false
    elseif cellData.open_svr >= 92 then
      return true
    end
  end
  return false
end

function TextureCreatorNode:RenderItemNode(idx, obj)
  idx = idx + 1
  local itemNode = tolua.cast(obj, "miniui.GButton")
  if itemNode then
    local isCustomPic = self:IsLeftType_CustomPic(self.firstIndex)
    local isCustomPicFirstItem = isCustomPic and idx <= 1
    if isCustomPic then
      idx = idx - 1
      itemNode:setCustomData(idx)
    else
      itemNode:setCustomData(idx)
    end
    if not isCustomPicFirstItem then
      local icon = itemNode:getChild("icon") or itemNode:getChild("miniIcon")
      if icon then
        icon:setName("miniIcon")
        GetInst("UIEditorPicSelectorMgr"):setCellIconBySelect(self.firstIndex, self.secondIndex, idx, icon)
      end
      self:RegisterTouchEvent(itemNode)
    else
      local icon = itemNode:getChild("icon") or itemNode:getChild("miniIcon")
      if icon then
        icon:setURL("ui://UIEditor/icon_add_item")
      end
    end
    itemNode:setSelected(false)
    local stateMask = itemNode:getChild("stateMask")
    local title = itemNode:getChild("title")
    local banIcon = itemNode:getChild("banIcon")
    if stateMask and title and banIcon then
      local cellData = GetInst("UIEditorPicSelectorMgr"):getTabParam(self.firstIndex, self.secondIndex, idx)
      stateMask:setVisible(false)
      title:setVisible(false)
      banIcon:setVisible(false)
      title:setText("")
      if not isCustomPicFirstItem and cellData and cellData.open_svr then
        if cellData.open_svr == 0 then
          stateMask:setVisible(true)
          title:setVisible(true)
          title:setText(GetS(20552))
        elseif cellData.open_svr == 10 or cellData.open_svr == 91 then
        elseif cellData.open_svr >= 92 then
          banIcon:setVisible(true)
        end
      end
    end
  end
end

function TextureCreatorNode:OnClickItem(context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local itemIdx = itemNode:getCustomData() or -1
  local isCustomPic = self:IsLeftType_CustomPic(self.firstIndex)
  local isCustomPicFirstItem = isCustomPic and itemIdx <= 0
  if not isCustomPicFirstItem then
    self.data.selectIndex = itemIdx
    self.data.selectId = GetInst("UIEditorPicSelectorMgr"):getInternalId(self.firstIndex, self.secondIndex, self.data.selectIndex)
    if self:IsBanPic(self.firstIndex, self.secondIndex, self.data.selectIndex) then
      return
    end
    self:OnCreatorTexture(self.data.selectId, nil, false)
  else
    local resClass = self.firstIndex and GetInst("UIEditorPicSelectorMgr"):getCustomPicSelectorResClass(self.firstIndex) or nil
    local folderIndex = math.max(self.secondIndex - 1 - 1, 0)
    local resourceCenterCustomPicMgrCtrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
    if resourceCenterCustomPicMgrCtrl then
      threadpool:work(function()
        threadpool:wait(0.01)
        resourceCenterCustomPicMgrCtrl:OnUploadPicForPicSelector(resClass, folderIndex)
      end)
    end
  end
end

function TextureCreatorNode:OnCreatorTexture(selectId, gPos, isHideMenu)
  if selectId and 0 ~= selectId then
    if self.readyCreate then
      return
    end
    self.readyCreate = true
    self:RefreshForAdd()
    self:ReportCreateMsg()
    GetInst("UIEditorPicSelectorMgr"):addRecentlyUsed(self.firstIndex, self.secondIndex, self.data.selectIndex)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step1, {
      uiType = self.data.uiType,
      content = nil,
      baddchild = self.data.isAddChild,
      resId = selectId,
      extra = {gPos = gPos}
    })
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    if isHideMenu then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
    end
  else
    ShowGameTips(GetS(101018))
  end
end

function TextureCreatorNode:IsLeftType_CustomPic(firstIndex)
  if firstIndex == self.data.customPicLeftIndex_Public or firstIndex == self.data.customPicLeftIndex_Map then
    return true
  end
  return false
end

function TextureCreatorNode:RefreshForAdd()
  local resClass = self.firstIndex and GetInst("UIEditorPicSelectorMgr"):getCustomPicSelectorResClass(self.firstIndex, self.secondIndex, self.data.selectIndex) or nil
  if resClass and resClass == PUBLIC_LIB then
    local info = GetInst("UIEditorPicSelectorMgr"):getTabParam(self.firstIndex, self.secondIndex, self.data.selectIndex)
    local fromIndex = math.max(info.folderIndex - 1, 0)
    local toIndex = 0
    local folderData = ResourceCenter:getClassInfo(MAP_LIB, toIndex, CUSTOM_PIC_TYPE)
    if folderData and info.filename then
      ResourceCenter:moveResToClass(PUBLIC_LIB, MAP_LIB, fromIndex, toIndex, info.filename, CUSTOM_PIC_TYPE)
      local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
      if ctrl then
        ctrl:RefreshForPicSelectorAdd()
      end
      local resourceCenterDataMgr = GetInst("ResourceCenterDataManager")
      if UGCModeMgr and UGCModeMgr:IsEditing() and resourceCenterDataMgr then
        resourceCenterDataMgr:ReloadResDataByResType(MAP_LIB, CUSTOM_PIC_TYPE)
      end
    end
  end
end

function TextureCreatorNode:RefreshLeftListForUpload()
  if self.rootNode and not tolua.isnull(self.rootNode) then
    self:RefreshFirstList(self.firstIndex)
  end
end

function TextureCreatorNode:ReportCreateMsg()
  if not (self.firstIndex and self.secondIndex) or not self.data.selectIndex then
    return
  end
  local uiType = self.componentType
  if uiType == UICOMPONENT_TEXTURE or uiType == UICOMPONENT_BUTTON or uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_INPUT then
    local layer1Name = GetInst("UIEditorFunction"):GetUITypeStrName(self.componentType)
    local layer2Name = self.data.leftTitle[self.firstIndex]
    local cellData = GetInst("UIEditorPicSelectorMgr"):getTabParam(self.firstIndex, self.secondIndex, self.data.selectIndex)
    if self.firstIndex == 1 and cellData and cellData.layerOneType then
      layer2Name = GetInst("UIEditorPicSelectorMgr"):getSelectorTitleName(cellData.layerOneType)
      layer2Name = GetS(layer2Name) or layer2Name
    end
    if layer1Name and layer2Name and cellData and cellData.name then
      local reportStr = string.format("%s_%s_%s", layer1Name, layer2Name, cellData.name)
      GetInst("UIEditorFunction"):AddNodeStandReportEvent(reportStr)
    end
  end
end
