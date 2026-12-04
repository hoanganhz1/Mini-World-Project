local PicSelectorNode = ClassEx("PicSelectorNode", ClassList.UIEditorBaseNode)

function PicSelectorNode:Init(param)
  if param then
    self.parent = param.parent
    self.rootNode = param.rootNode
    self.model = param.model
    self.callback = param.callback
  end
  self.widget = {}
  self.data = {}
  self.data.isAddChild = true
  self.widget.leftList = self.rootNode:getChild("leftList")
  self.widget.rightList = self.rootNode:getChild("rightList")
  self.widget.picList = self.rootNode:getChild("picList")
  if self.widget.picList then
    self:AddEventListener(self.widget.picList, UIEventType_ClickItem, function(context)
      self:OnClickItem(context)
    end)
    self:SetCallBack(self.widget.picList, "GList.itemRenderer", function(comp, idx, obj)
      self:RenderItemNode(idx, obj)
    end)
    self.widget.picList:setVirtual()
  end
  self.widget.checkbutton = self.rootNode:getChild("checkbutton")
  self:AddEventListener(self.widget.checkbutton, UIEventType_Changed, function(context)
    self:onCheckButtonChanged(self.widget.checkbutton, context, self)
  end)
  self.widget.checkbutton:setSelected(true)
  self.widget.checkbuttonText = self.rootNode:getChild("checkbuttonText")
  self.widget.closeBtn = self.rootNode:getChild("CloseBtn")
  if self.widget.closeBtn then
    self:AddEventListener(self.widget.closeBtn, UIEventType_Click, function(context)
      self:OnButtonClose()
    end)
  end
  self.widget.buttonOK = self.rootNode:getChild("buttonOK")
  if self.widget.buttonOK then
    self:AddEventListener(self.widget.buttonOK, UIEventType_Click, function(context)
      self:OnButtonOK()
    end)
  end
  self.widget.buttonUp = self.rootNode:getChild("buttonUP")
  if self.widget.buttonUp then
    self:AddEventListener(self.widget.buttonUp, UIEventType_Click, function(context)
      local uiid = param.model.data.uiid
      local resClass = self.leftType and GetInst("UIEditorPicSelectorMgr"):getCustomPicSelectorResClass(self.leftType) or nil
      local folderIndex = math.max(self.rightType - 1 - 1, 0)
      local resourceCenterCustomPicMgrCtrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
      if resourceCenterCustomPicMgrCtrl then
        resourceCenterCustomPicMgrCtrl:OnUploadPicForPicSelector(resClass, folderIndex)
      end
    end)
  end
  self.widget.title = self.rootNode:getChild("title")
  self.widget.noTip = self.rootNode:getChild("noTip")
end

function PicSelectorNode:InitUI(openType, uiType)
  self.openType = openType
  self.data.uiType = uiType
  self:RefreshTitle(uiType)
  self:RefreshUI()
  self:RefreshLeftList()
end

function PicSelectorNode:RefreshTitle(uiType)
  if uiType == UICOMPONENT_TEXTURE then
    self.widget.title:setText(GetS(3044) .. GetS(16105))
  elseif uiType == UICOMPONENT_BUTTON then
    self.widget.title:setText(GetS(3044) .. GetS(101025))
  end
end

function PicSelectorNode:RefreshUI()
  if self.widget.checkbutton and self.widget.checkbuttonText then
    if self.parent.OPEN_TYPE.ADD == self.openType and self.model and self.model.getCurrentNodeData then
      local currentNode = self.model:getCurrentNodeData()
      self.widget.checkbutton:setVisible(nil ~= currentNode)
      self.widget.checkbuttonText:setVisible(nil ~= currentNode)
    end
    if self.parent.OPEN_TYPE.CHANGED == self.openType or self.parent.OPEN_TYPE.TRIGGER == self.openType or self.parent.OPEN_TYPE.UGCENVSETTING == self.openType then
      self.widget.checkbutton:setVisible(false)
      self.widget.checkbuttonText:setVisible(false)
    end
  end
end

function PicSelectorNode:onCheckButtonChanged(context, node)
  local selected = context:isSelected()
  self.data.isAddChild = selected
end

function PicSelectorNode:RefreshLeftList(leftType)
  self.data.leftTitle = GetInst("UIEditorPicSelectorMgr"):getLayerOneTab(self.openType == self.parent.OPEN_TYPE.UGCENVSETTING)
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
  if self.widget.leftList then
    self.widget.leftList:removeChildren()
    self.leftItems = {}
    local num = 0
    self.data.customPicLeftIndex_Public = 0
    self.data.customPicLeftIndex_Map = 0
    for index, value in pairs(self.data.leftTitle) do
      local item = self.widget.leftList:addItemFromPool()
      if item then
        self.leftItems[index] = item
        local title = item:getChild("title")
        if title then
          title:setText(value)
        end
        self:AddEventListener(item, UIEventType_Click, function(context)
          self.leftType = index
          self:SelectLeftItem(index)
        end)
      end
      if 0 == num then
        self.leftType = index
      end
      if customPicTitle == value then
        self.data.customPicLeftIndex_Public = index
      elseif customPicMapTitle == value then
        self.data.customPicLeftIndex_Map = index
      end
      num = num + 1
    end
    if leftType then
      self.leftType = leftType
    end
    self:SelectLeftItem(self.leftType)
  end
end

function PicSelectorNode:SelectLeftItem(leftType)
  for index, value in pairs(self.leftItems) do
    local curType = index
    local item = value
    local selected = item:getChild("selected")
    if selected then
      if curType == leftType then
        selected:setVisible(true)
      else
        selected:setVisible(false)
      end
    end
  end
  self:RefreshRightList(leftType)
  if self.widget.buttonUp then
    self.widget.buttonUp:setVisible(false)
  end
end

function PicSelectorNode:RefreshRightList(leftType)
  self.data.rightTitle = GetInst("UIEditorPicSelectorMgr"):getSelectorData(leftType, self.openType == self.parent.OPEN_TYPE.UGCENVSETTING)
  self.picNum = 0
  if self.widget.rightList then
    self.widget.rightList:removeChildren()
    self.rightItems = {}
    local num = 0
    for index, value in pairs(self.data.rightTitle) do
      local item = self.widget.rightList:addItemFromPool()
      if item then
        self.rightItems[index] = item
        local title = item:getChild("title")
        if title then
          title:setText(value.name)
        end
        self:AddEventListener(item, UIEventType_Click, function(context)
          self.rightType = index
          self.picNum = value.num
          self:SelectRightItem(index)
        end)
      end
      if 0 == num then
        self.rightType = index
        self.picNum = value.num
      end
      num = num + 1
    end
    self:SelectRightItem(self.rightType)
  end
end

function PicSelectorNode:SelectRightItem(rightType)
  for index, value in pairs(self.rightItems) do
    local curType = index
    local item = value
    local selected = item:getChild("selected")
    if selected then
      if curType == rightType then
        selected:setVisible(true)
      else
        selected:setVisible(false)
      end
    end
  end
  if self.picNum then
    self.data.selectIndex = 1
    self.data.selectId = GetInst("UIEditorPicSelectorMgr"):getInternalId(self.leftType, self.rightType, self.data.selectIndex)
    local isCustomPic = self:IsLeftType_CustomPic(self.leftType)
    if not isCustomPic then
      self.widget.picList:setNumItems(self.picNum)
    else
      self.widget.picList:setNumItems(self.picNum + 1)
    end
    if self.widget.noTip then
      self.widget.noTip:setVisible(self.picNum == 0)
      local hasCustomPic = 0
      if GetInst("ResourceCenterCustomPicMgrInterface") then
        hasCustomPic = GetInst("ResourceCenterCustomPicMgrInterface"):HasCustomPic()
      end
      if hasCustomPic then
        self.widget.noTip:setText(GetS(120019))
      else
        self.widget.noTip:setText(GetS(120020))
      end
    end
  end
end

function PicSelectorNode:RenderItemNode(idx, obj)
  idx = idx + 1
  local itemNode = tolua.cast(obj, "miniui.GButton")
  if itemNode then
    local isCustomPic = self:IsLeftType_CustomPic(self.leftType)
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
        GetInst("UIEditorPicSelectorMgr"):setCellIconBySelect(self.leftType, self.rightType, idx, icon, self.openType == self.parent.OPEN_TYPE.UGCENVSETTING)
      end
      local select = itemNode:getChild("select")
      if select then
        select:setVisible(idx == self.data.selectIndex)
      end
    else
      local icon = itemNode:getChild("icon") or itemNode:getChild("miniIcon")
      if icon then
        icon:setURL("ui://common/icon_add_green")
      end
      local select = itemNode:getChild("select")
      if select then
        select:setVisible(false)
      end
    end
    local stateMask = itemNode:getChild("stateMask")
    local title = itemNode:getChild("title")
    if stateMask and title then
      local cellData = GetInst("UIEditorPicSelectorMgr"):getTabParam(self.leftType, self.rightType, idx)
      if not isCustomPicFirstItem and cellData and cellData.flag ~= nil and not cellData.flag then
        stateMask:setVisible(true)
        title:setVisible(true)
        title:setText(GetS(20552))
      else
        stateMask:setVisible(false)
        title:setVisible(false)
        title:setText("")
      end
    end
  end
end

function PicSelectorNode:OnClickItem(context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local itemIdx = itemNode:getCustomData() or -1
  local isCustomPic = self:IsLeftType_CustomPic(self.leftType)
  local isCustomPicFirstItem = isCustomPic and itemIdx <= 0
  if not isCustomPicFirstItem then
    self.data.selectIndex = itemIdx
    self.data.selectId = GetInst("UIEditorPicSelectorMgr"):getInternalId(self.leftType, self.rightType, self.data.selectIndex, self.openType == self.parent.OPEN_TYPE.UGCENVSETTING)
    local children = self.widget.picList:getChildren()
    for key, value in pairs(children) do
      local item = value
      local selectIdx = item:getCustomData()
      local select = item:getChild("select")
      if select then
        select:setVisible(selectIdx == itemIdx)
      end
    end
  else
    local resClass = self.leftType and GetInst("UIEditorPicSelectorMgr"):getCustomPicSelectorResClass(self.leftType) or nil
    local folderIndex = math.max(self.rightType - 1 - 1, 0)
    local resourceCenterCustomPicMgrCtrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
    if resourceCenterCustomPicMgrCtrl then
      threadpool:work(function()
        threadpool:wait(0.01)
        resourceCenterCustomPicMgrCtrl:OnUploadPicForPicSelector(resClass, folderIndex)
      end)
    end
  end
end

function PicSelectorNode:OnButtonOK(obj, context)
  if self.callback then
    if self.data.selectId and 0 ~= self.data.selectId then
      self:RefreshForAdd()
      self:ReportCreateMsg()
      GetInst("UIEditorPicSelectorMgr"):addRecentlyUsed(self.leftType, self.rightType, self.data.selectIndex, self.openType == self.parent.OPEN_TYPE.UGCENVSETTING)
      self.callback(self.data.uiType, nil, self.data.isAddChild, self.data.selectId)
    else
      ShowGameTips(GetS(101018))
    end
  end
  if self.parent and self.parent.CloseUI then
    self.parent:CloseUI()
  end
end

function PicSelectorNode:OnButtonClose(obj, context)
  if self.parent and self.parent.CloseUI then
    self.parent:CloseUI()
  end
end

function PicSelectorNode:IsLeftType_CustomPic(leftType)
  if leftType == self.data.customPicLeftIndex_Public or leftType == self.data.customPicLeftIndex_Map then
    return true
  end
  return false
end

function PicSelectorNode:RefreshForAdd()
  local resClass = self.leftType and GetInst("UIEditorPicSelectorMgr"):getCustomPicSelectorResClass(self.leftType, self.rightType, self.data.selectIndex) or nil
  if resClass and resClass == PUBLIC_LIB then
    local info = GetInst("UIEditorPicSelectorMgr"):getTabParam(self.leftType, self.rightType, self.data.selectIndex)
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

function PicSelectorNode:RefreshLeftListForUpload()
  if self.rootNode and not tolua.isnull(self.rootNode) then
    self:RefreshLeftList(self.leftType)
  end
end

function PicSelectorNode:ReportCreateMsg()
  if not (self.leftType and self.rightType) or not self.data.selectIndex then
    return
  end
  local uiType = self.data.uiType
  if uiType == UICOMPONENT_TEXTURE or uiType == UICOMPONENT_BUTTON or uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_INPUT then
    local layer1Name = GetInst("UIEditorFunction"):GetUITypeStrName(self.data.uiType)
    local layer2Name = self.data.leftTitle[self.leftType]
    local cellData = GetInst("UIEditorPicSelectorMgr"):getTabParam(self.leftType, self.rightType, self.data.selectIndex)
    if self.leftType == 1 and cellData and cellData.layerOneType then
      layer2Name = GetInst("UIEditorPicSelectorMgr"):getSelectorTitleName(cellData.layerOneType)
      layer2Name = GetS(layer2Name) or layer2Name
    end
    if layer1Name and layer2Name and cellData and cellData.name then
      local reportStr = string.format("%s_%s_%s", layer1Name, layer2Name, cellData.name)
      GetInst("UIEditorFunction"):AddNodeStandReportEvent(reportStr)
    end
  end
end
