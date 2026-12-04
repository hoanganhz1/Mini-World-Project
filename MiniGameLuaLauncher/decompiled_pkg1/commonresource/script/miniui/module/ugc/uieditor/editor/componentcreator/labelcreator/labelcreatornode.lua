local LabelCreatorNode = ClassEx("LabelCreatorNode", ClassList.UIEditorBaseNode)

function LabelCreatorNode:Init(param)
  if param.rootNode then
    self.rootNode = param.rootNode:getChild("labelCreator")
    self.model = param.model
    self.isAddChild = not UIEditorDef.UINODE_IS_ADDTOROOT
    self.firstIndex = 1
    self.widget = {}
    self.widget.firstList = self.rootNode:getChildByPath("firstList")
    if self.widget.firstList then
      self:SetCallBack(self.widget.firstList, "GList.itemRenderer", function(comp, idx, obj)
        self:RenderFirstItemNode(idx, obj)
      end)
      self:AddEventListener(self.widget.firstList, UIEventType_ClickItem, function(context)
        self:OnClickFirstItem(context)
      end)
      self.widget.firstList:setVirtual()
    end
    self.widget.secondList = self.rootNode:getChildByPath("secondList")
    if self.widget.secondList then
      self:SetCallBack(self.widget.secondList, "GList.itemRenderer", function(comp, idx, obj)
        self:RenderSecondItemNode(idx, obj)
      end)
      self:SetCallBack(self.widget.secondList, "GList.itemProvider", function(comp, idx, obj)
        return self:OnItemProvider(idx, obj)
      end)
      self.widget.secondList:setVirtual()
      GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widget.secondList)
    end
    self:SetVisible(false)
  end
end

function LabelCreatorNode:OnShow(param)
  self.componentType = param.componentType
  if self.componentType == UICOMPONENT_LABEL then
    self.configs = LabelCreatorConfig.LabelConfigs
  elseif self.componentType == UICOMPONENT_INPUT then
    self.configs = LabelCreatorConfig.InputConfigs
  end
  self:SetVisible(true)
  self:RefreshFirstUI(self.componentType)
  self.readyCreate = false
end

function LabelCreatorNode:OnHide()
  self:SetVisible(false)
end

function LabelCreatorNode:SetVisible(visible)
  self.rootNode:setVisible(visible)
end

function LabelCreatorNode:RefreshFirstUI()
  if self.configs then
    self.widget.firstList:setNumItems(#self.configs)
  end
end

function LabelCreatorNode:RefreshSecondUI(firstIndex)
  local firstData = self.configs[firstIndex]
  local groups = firstData.groups
  self.widget.secondList:setNumItems(#groups)
end

function LabelCreatorNode:OnClickFirstItem(context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local itemIdx = itemNode:getCustomData()
  self.firstIndex = itemIdx
  self:RefreshSecondUI(self.firstIndex)
end

function LabelCreatorNode:RenderFirstItemNode(idx, obj)
  if not self.configs or idx >= #self.configs then
    return
  end
  local index = idx + 1
  local firstData = self.configs[index]
  local itemNode = tolua.cast(obj, "miniui.GButton")
  itemNode:setCustomData(index)
  local title = itemNode:getChild("title")
  if title then
    title:setText(firstData.title or "")
  end
  local iconNormal = itemNode:getChild("icon_unsel")
  if iconNormal then
    iconNormal:setURL("ui://UIEditor/" .. firstData.iconNormal)
  end
  local iconSelect = itemNode:getChild("icon_sel")
  if iconSelect then
    iconSelect:setURL("ui://UIEditor/" .. firstData.iconSelect)
  end
  if index == self.firstIndex then
    self:RefreshSecondUI(self.firstIndex)
    itemNode:setSelected(true)
  else
    itemNode:setSelected(false)
  end
end

function LabelCreatorNode:OnItemProvider(idx, obj)
  local firstData = self.configs[self.firstIndex]
  local groups = firstData.groups
  if not groups or type(groups) ~= "table" then
    return "ui://UIEditor/LabelItem2"
  end
  local index = idx + 1
  local groupData = groups[index]
  if not groupData or type(groups) ~= "table" then
    return "ui://UIEditor/LabelItem2"
  end
  if groupData.secondType == LabelCreatorConfig.secondType.TextGroup then
    return "ui://UIEditor/LabelItemTitle"
  elseif groupData.secondType == LabelCreatorConfig.secondType.TitleGroup then
    return "ui://UIEditor/LabelItem1"
  elseif groupData.secondType == LabelCreatorConfig.secondType.LineGroup then
    return "ui://UIEditor/LabelItemLine"
  elseif groupData.secondType == LabelCreatorConfig.secondType.NormalGroup then
    return "ui://UIEditor/LabelItem2"
  end
  return "ui://UIEditor/LabelItem2"
end

function LabelCreatorNode:RenderSecondItemNode(idx, obj)
  local firstData = self.configs[self.firstIndex]
  local groups = firstData.groups
  if not groups or type(groups) ~= "table" then
    return
  end
  local groupIdx = idx + 1
  local groupData = groups[groupIdx]
  if not groupData or type(groups) ~= "table" then
    return
  end
  local itemNode = tolua.cast(obj, "miniui.GComponent")
  itemNode:setCustomData(groupIdx)
  if groupData.secondType == LabelCreatorConfig.secondType.LineGroup then
  elseif groupData.secondType == LabelCreatorConfig.secondType.TextGroup then
    local title = itemNode:getChild("title")
    if title then
      title:setText(groupData.title or "")
    end
  elseif groupData.secondType == LabelCreatorConfig.secondType.TitleGroup or groupData.secondType == LabelCreatorConfig.secondType.NormalGroup then
    local count = 3
    if groupData.secondType == LabelCreatorConfig.secondType.NormalGroup then
      count = 5
    end
    for i = 1, count do
      local btn = itemNode:getChild("btn" .. i)
      btn:setVisible(false)
    end
    local itemArray = groupData.itemArray
    for itemIdx, itemData in ipairs(itemArray or {}) do
      if count < itemIdx then
        break
      end
      local btn = itemNode:getChild("btn" .. itemIdx)
      btn:setVisible(true)
      btn:setCustomData(string.format("%d_%d", groupIdx, itemIdx))
      local icon = btn:getChild("icon")
      icon:setURL("ui://clear")
      if itemData.url and itemData.url ~= "" then
        GetInst("LabelCreatorService"):SetGloaderURL(icon, itemData.url)
      end
      self:RegisterTouchEvent(btn, groupData.secondType, itemData.url)
    end
  end
end

function LabelCreatorNode:OnCreateLabel(itemNode, gPos, isHideMenu)
  local customData = itemNode:getCustomData()
  if not customData or type(customData) ~= "string" then
    return
  end
  local indexs = string.split(customData, "_")
  if not indexs or #indexs ~= 2 then
    return
  end
  if self.readyCreate then
    return
  end
  self.readyCreate = true
  local groupIdx = tonumber(indexs[1])
  local itemIdx = tonumber(indexs[2])
  local firstData = self.configs[self.firstIndex]
  local groups = firstData.groups
  local groupData = groups[groupIdx]
  local itemData = groupData.itemArray[itemIdx]
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step1, {
    uiType = self.componentType,
    content = nil,
    baddchild = self.isAddChild,
    resId = -1,
    extra = {labelAttrs = itemData, gPos = gPos}
  })
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
  if isHideMenu then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
  end
  if firstData and itemData then
    local uiType = self.componentType
    if uiType == UICOMPONENT_TEXTURE or uiType == UICOMPONENT_BUTTON or uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_INPUT then
      local layer1Name = GetInst("UIEditorFunction"):GetUITypeStrName(self.componentType)
      local reportStr = string.format("%s_%s_%s", layer1Name, firstData.title or "", itemData.name or "")
      GetInst("UIEditorFunction"):AddNodeStandReportEvent(reportStr)
    end
  end
end

function LabelCreatorNode:UpdateMoveTouch(cur_pos, offset, isDispatch)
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

function LabelCreatorNode:RegisterTouchEvent(itemNode)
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
  if itemNode.clickKey then
    GetInst("UIEditorFunction"):UnRegisterUIEvent(itemNode, UIEventType_Click, itemNode.touchBeginKey)
  end
  itemNode.clickKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_Click, function(context)
    self:OnCreateLabel(itemNode, nil, false)
  end)
  itemNode.touchBeginKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_TouchBegin, function(context)
    context:captureTouch()
    if self.touchId then
      return
    end
    self.isHorizontalMove = false
    self.isVerticalMove = false
    self.touchPos = context:getInput():getPosition()
    self.touchId = context:getInput():getTouchId()
  end)
  itemNode.touchMoveKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_TouchMove, function(context)
    if self.touchId ~= context:getInput():getTouchId() then
      return
    end
    local itemNode = tolua.cast(context:getSender(), "miniui.GButton")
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
        self:OnCreateLabel(itemNode, newPos, true)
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
