local UIEditorComponentNode = ClassEx("UIEditorComponentNode", ClassList.UIEditorBaseNode)

function UIEditorComponentNode:Init(param)
  self:initData(param)
  self:initUI()
end

function UIEditorComponentNode:initData(param)
  param = param or {}
  if not param.parent then
    assert(false, "param error!!")
  end
  self.parent = param.parent
  self.nodeData = param.nodeData
  self.isMoving = false
  self.isNew = param.isNew
  self.nodeData:SetComponentNode(self)
  self.editorInfo = GetInst("UIEditorInfo")
  self.keepRootNode = true
end

function UIEditorComponentNode:initUI()
  local nodeData = self.nodeData
  self:createRootNode(nodeData)
  for index, childNodeData in ipairs(nodeData.children or {}) do
    self:createChildNode(childNodeData)
  end
  self:registerMsg()
end

function UIEditorComponentNode:OnExit()
  self.parent = nil
  self.nodeData:SetComponentNode(nil)
  self.nodeData = nil
end

function UIEditorComponentNode:createChildNode(childNodeData, isNew)
  if not self.rootNode then
    assert(false, "UIEditorComponentNode has not rootNode")
  end
  local newNode = ClassList.UIEditorComponentNode.new({
    parent = self.rootNode,
    nodeData = childNodeData,
    isNew = isNew
  })
  newNode:CalGlobalRect()
end

function UIEditorComponentNode:setChildChangeParentFlg(flg)
  local nodeData = self.nodeData
  self.isChangeParent = flg
  for index, childNodeData in ipairs(nodeData.children or {}) do
    if childNodeData.pComponentNode then
      childNodeData.pComponentNode:setChildChangeParentFlg(flg)
    end
  end
end

function UIEditorComponentNode:moveTo(pComponentNode, index)
  local pos = self.rootNode:localToGlobal({x = 0, y = 0})
  local newPos = pComponentNode.nodeData:GetPosByPivotGlobalToLocal(pComponentNode.rootNode:globalToLocal(pos))
  index = index + pComponentNode.addNodeNum
  self:setChildChangeParentFlg(true)
  pComponentNode.rootNode:addChildAt(self.rootNode, index)
  self:setChildChangeParentFlg(false)
  self.rootNode:relations():clearAll()
  self:setRelation(1, self.nodeData.attrs.relation[1])
  self:setRelation(2, self.nodeData.attrs.relation[2])
  self:setSizeRelation(self.nodeData.attrs.sizeRelation)
  return newPos
end

function UIEditorComponentNode:createRootNode(nodeData)
  local width = nodeData.attrs.width
  local height = nodeData.attrs.height
  local x = nodeData.attrs.x
  local y = nodeData.attrs.y
  local rootNode = GComponent:create()
  rootNode:setPosition(x, y)
  self.rootNode = rootNode
  rootNode:setName(nodeData.id .. "_outC")
  self.addNodeNum = 0
  local uiType = nodeData.uiType
  if uiType > UICOMPONENT_COMPONENT then
    rootNode:setTouchable(true)
    local content
    if uiType == UICOMPONENT_LABEL then
      content = GBasicTextField:create()
      content:setText(nodeData.attrs.text)
      content:setAutoSize(nodeData.attrs.autoSizeType)
      content:setName(nodeData.id .. "_Content_text")
      rootNode:addChild(content)
      local touch = GLoader:create()
      touch:setEnableSkinChange(false)
      rootNode:addChild(touch)
      touch:setName(nodeData.id .. "_Content_text_touch")
      self.touchNode = touch
      self.addNodeNum = 2
    elseif uiType == UICOMPONENT_INPUT then
      content = GTextInput:create()
      content:setText(nodeData.attrs.text)
      content:setAutoSize(nodeData.attrs.autoSizeType)
      content:setName(nodeData.id .. "_Content_input")
      rootNode:addChild(content)
      local touch = GLoader:create()
      touch:setEnableSkinChange(false)
      rootNode:addChild(touch)
      touch:setName(nodeData.id .. "_Content_input_touch")
      self.touchNode = touch
      self.addNodeNum = 2
    elseif uiType == UICOMPONENT_TEXTURE then
      content = GLoader:create()
      content:setEnableSkinChange(false)
      GetInst("UIEditorPicSelectorMgr"):setCellIconById(nodeData.attrs.resId, content)
      content:setFill(4)
      content:setName(nodeData.id .. "_Content_Texture")
      rootNode:addChild(content)
      self.addNodeNum = 1
    elseif uiType == UICOMPONENT_BUTTON then
      content = UIPackage:createObject("UIEditor", "Button5")
      content:getChild("icon"):setEnableSkinChange(false)
      GetInst("UIEditorPicSelectorMgr"):setCellIconById(nodeData.attrs.resId, content:getChild("icon"))
      content:setTitle(nodeData.attrs.text)
      content:setName(nodeData.id .. "_Content_Button")
      rootNode:addChild(content)
      self.addNodeNum = 1
    end
    self.content = content
    self:rootNodeEvent(rootNode)
    local size = self:adjustSize(content, self.isNew, width, height)
    if size then
      nodeData.attrs.width = size.width
      nodeData.attrs.height = size.height
    end
    local comPivot = {
      x = nodeData.attrs.pivotX,
      y = nodeData.attrs.pivotY,
      pivotAsAnchor = true
    }
    local pivotAsAnchor = comPivot.pivotAsAnchor
    self:setPivot(comPivot.x, comPivot.y, pivotAsAnchor)
    self.comPivot = comPivot
    content:addRelation(rootNode, Width_RelationType)
    content:addRelation(rootNode, Height_RelationType)
  end
  self.parent:addChild(self.rootNode)
  self:setOverflow(nodeData.attrs.overflowType)
  self:setRelation(1, nodeData.attrs.relation[1])
  self:setRelation(2, nodeData.attrs.relation[2])
  self:setSizeRelation(nodeData.attrs.sizeRelation)
  self:setRotation(nodeData.attrs.angle or 0)
  self:setAlpha(nodeData.attrs.alpha or 100)
  self:setVisible(nodeData.attrs.visible)
  if nodeData.attrs.fontSize then
    self:setFontSize(nodeData.attrs.fontSize)
  end
  if nodeData.attrs.color then
    self:setColor(nodeData.attrs.color)
  end
  if self.isNew then
    self:beChoose()
  end
  if uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_INPUT then
    self:setTextAlign(nodeData.attrs.horizontalAlign or DEVUI_TEXT_HORIZONTAL_ALIGN_LEFT, nodeData.attrs.verticalAlign or DEVUI_TEXT_VERTICAL_ALIGN_TOP)
    if nodeData.attrs.enableOutline then
      self:enableOutline(nodeData.attrs.enableOutline or false)
      self:setOutlineSize(nodeData.attrs.outlineSize or 0)
      local color = nodeData.attrs.outlineColor
      self:setOutlineColor(color.r, color.g, color.b)
    end
    if nodeData.attrs.enableShadow then
      self:enableShadow(nodeData.attrs.enableShadow)
      self:setShadowOffset(nodeData.attrs.shadowOffsetAngle, nodeData.attrs.shadowOffsetLength)
      local color = nodeData.attrs.shadowColor
      self:setShadowColor(color.r, color.g, color.b)
    end
    self.content:applyTextFormat()
    if uiType == UICOMPONENT_INPUT then
      self:setKeyboardType(nodeData.attrs.keyboardType)
    end
  elseif uiType == UICOMPONENT_TEXTURE or uiType == UICOMPONENT_BUTTON then
    if nodeData.attrs.flip then
      self:SetFlip(nodeData.attrs.flip)
    end
    self:SetScale9GridSwitch(nodeData.attrs.scale9GridSwitch or 0)
    self:SetScale9Grid(nodeData.attrs.scale9GridX, nodeData.attrs.scale9GridY, nodeData.attrs.scale9GridWidth, nodeData.attrs.scale9GridHeight)
  end
end

function UIEditorComponentNode:ReSetRootNodeData()
  self.isNew = false
  local width = self.nodeData.attrs.width
  local height = self.nodeData.attrs.height
  local x = self.nodeData.attrs.x
  local y = self.nodeData.attrs.y
  self.rootNode:setPosition(x, y)
  local uiType = self.nodeData.uiType
  if uiType > UICOMPONENT_COMPONENT then
    if uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_INPUT then
      self.content:setText(self.nodeData.attrs.text)
    elseif uiType == UICOMPONENT_TEXTURE then
      GetInst("UIEditorPicSelectorMgr"):setCellIconById(self.nodeData.attrs.resId, self.content)
    elseif uiType == UICOMPONENT_BUTTON then
      GetInst("UIEditorPicSelectorMgr"):setCellIconById(self.nodeData.attrs.resId, self.content:getChild("icon"))
      self.content:setTitle(self.nodeData.attrs.text)
    end
    self:setSize(width, height)
  end
  self:setOverflow(self.nodeData.attrs.overflowType)
  self:setRelation(1, self.nodeData.attrs.relation[1])
  self:setRelation(2, self.nodeData.attrs.relation[2])
  self:setSizeRelation(self.nodeData.attrs.sizeRelation)
  self:setRotation(self.nodeData.attrs.angle or 0)
  self:setAlpha(self.nodeData.attrs.alpha or 100)
  self:setVisible(self.nodeData.attrs.visible)
  if self.nodeData.attrs.fontSize then
    self:setFontSize(self.nodeData.attrs.fontSize)
  end
  if self.nodeData.attrs.color then
    self:setColor(self.nodeData.attrs.color)
  end
  local nodeData = self.nodeData
  if uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_INPUT then
    self:setTextAlign(nodeData.attrs.horizontalAlign or DEVUI_TEXT_HORIZONTAL_ALIGN_LEFT, nodeData.attrs.verticalAlign or DEVUI_TEXT_VERTICAL_ALIGN_TOP)
    if nodeData.attrs.enableOutline then
      self:enableOutline(nodeData.attrs.enableOutline or false)
      self:setOutlineSize(nodeData.attrs.outlineSize or 0)
      local color = nodeData.attrs.outlineColor
      self:setOutlineColor(color.r, color.g, color.b)
    end
    if nodeData.attrs.enableShadow then
      self:enableShadow(nodeData.attrs.enableShadow)
      self:setShadowOffset(nodeData.attrs.shadowOffsetAngle, nodeData.attrs.shadowOffsetLength)
      local color = nodeData.attrs.shadowColor
      self:setShadowColor(color.r, color.g, color.b)
    end
    self.content:applyTextFormat()
  elseif uiType == UICOMPONENT_TEXTURE or uiType == UICOMPONENT_BUTTON then
    if nodeData.attrs.flip then
      self:SetFlip(nodeData.attrs.flip)
    end
    self:SetScale9GridSwitch(nodeData.attrs.scale9GridSwitch or 0)
    self:SetScale9Grid(nodeData.attrs.scale9GridX, nodeData.attrs.scale9GridY, nodeData.attrs.scale9GridWidth, nodeData.attrs.scale9GridHeight)
  end
end

function UIEditorComponentNode:adjustSize(content, isAdapter, width, height)
  local uiType = self.nodeData.uiType
  if isAdapter and uiType ~= UICOMPONENT_LABEL and uiType ~= UICOMPONENT_INPUT then
    local size = content:getSourceSize()
    if uiType == UICOMPONENT_BUTTON then
      local iconObj = content:getChild("icon")
      iconObj:setFill(4)
      size = iconObj:getSourceSize()
    end
    if uiType == UICOMPONENT_TEXTURE or uiType == UICOMPONENT_BUTTON then
      local resId = self.nodeData.attrs.resId
      if resId and string.find(resId, "_") then
        local resIds = string.split(resId, "_")
        if #resIds == 3 and tonumber(resIds[1]) == DEVUI_ICONRES_TYPE_CUSTOMPIC then
          local picInfo = GetInst("ResourceDataManager"):readDecryptInfo(resIds[2] .. resIds[3])
          if picInfo and picInfo.width and picInfo.height then
            size.width = tonumber(picInfo.width)
            size.height = tonumber(picInfo.height)
          end
        end
      end
    end
    if size.width < 30 and size.height < 30 then
      size.width = 30
      size.height = 30
    end
    self:setSize(size.width, size.height)
    self.nodeData.attrs.width = size.width
    self.nodeData.attrs.height = size.height
    return size
  else
    self:setSize(width, height)
  end
end

function UIEditorComponentNode:rootNodeEvent(rootNode)
  local nodeData = self.nodeData
  self:AddEventListener(rootNode, UIEventType_Click, function(eventData)
    local lCtrlDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
    local rCtrlDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
    local lshiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LSHIFT)
    local rshiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RSHIFT)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
      id = nodeData.id,
      canMultSel = lCtrlDown or rCtrlDown or lshiftIsDown or rshiftIsDown or false
    })
    if lCtrlDown or rCtrlDown or lshiftIsDown or rshiftIsDown then
      GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "EnterMultipleChoice", "click", {standby1 = "3"})
    end
    eventData:stopPropagation()
  end)
  self:AddEventListener(rootNode, UIEventType_TouchBegin, function(eventData)
    if rootNode:isDraggable() then
      eventData:stopPropagation()
    end
  end)
  self:AddEventListener(rootNode, UIEventType_TouchMove, function(eventData)
    if rootNode:isDraggable() then
      eventData:stopPropagation()
    end
  end)
  self:AddEventListener(rootNode, UIEventType_TouchEnd, function(eventData)
    if rootNode:isDraggable() then
      eventData:stopPropagation()
    end
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_multi_select_end)
  end)
  local beginPos
  self:AddEventListener(rootNode, UIEventType_DragStart, function(eventData)
    beginPos = rootNode:getPosition()
    self.isMoving = true
    self.editorInfo:setMovingNodeStatus(true)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start)
    eventData:stopPropagation()
  end)
  self:AddEventListener(rootNode, UIEventType_DragMove, function(eventData)
    local curPos = rootNode:getPosition()
    if not beginPos or math.abs(curPos.x - beginPos.x) >= 3 or 3 <= math.abs(curPos.y - beginPos.y) then
      beginPos = curPos
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_move, {
        x = curPos.x,
        y = curPos.y
      })
    end
    eventData:stopPropagation()
  end)
  self:AddEventListener(rootNode, UIEventType_DragEnd, function(eventData)
    local curPos = rootNode:getPosition()
    self.isMoving = false
    self.editorInfo:setMovingNodeStatus(false)
    eventData:stopPropagation()
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end, {
      x = curPos.x,
      y = curPos.y
    })
  end)
end

function UIEditorComponentNode:beChoose(noDrag)
  local nodeData = self.nodeData
  if not noDrag then
    self.rootNode:setDraggable(true)
  end
end

function UIEditorComponentNode:removeChoose()
  local nodeData = self.nodeData
  self.rootNode:setDraggable(false)
  if self.selCom then
    self.selCom:removeSelf()
    self.selCom = nil
  end
end

function UIEditorComponentNode:removeSelf()
  local nodeData = self.nodeData
  self.rootNode:removeFromParent()
  self:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_node_exit_event, nodeData.id)
  self.selCom = nil
  self.parent = nil
end

function UIEditorComponentNode:changeSelPos()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.update_select_ui, {
    uiid = self.nodeData.id
  })
end

function UIEditorComponentNode:CalGlobalRect(count)
  local width = self.nodeData.attrs.width
  local height = self.nodeData.attrs.height
  local pos1 = self.rootNode:localToGlobal(self.nodeData:GetPosByPivotToLocalToGlobal({x = 0, y = 0}))
  local pos2 = self.rootNode:localToGlobal(self.nodeData:GetPosByPivotToLocalToGlobal({x = width, y = 0}))
  local pos3 = self.rootNode:localToGlobal(self.nodeData:GetPosByPivotToLocalToGlobal({x = 0, y = height}))
  local pos4 = self.rootNode:localToGlobal(self.nodeData:GetPosByPivotToLocalToGlobal({x = width, y = height}))
  local multNode = GetInst("UIEditorInfo"):GetMultNode()
  pos1 = multNode.rootNode:globalToLocal(pos1)
  pos2 = multNode.rootNode:globalToLocal(pos2)
  pos3 = multNode.rootNode:globalToLocal(pos3)
  pos4 = multNode.rootNode:globalToLocal(pos4)
  local rect = {}
  rect.minX = math.min(pos1.x, pos2.x, pos3.x, pos4.x)
  rect.minY = math.min(pos1.y, pos2.y, pos3.y, pos4.y)
  rect.maxX = math.max(pos1.x, pos2.x, pos3.x, pos4.x)
  rect.maxY = math.max(pos1.y, pos2.y, pos3.y, pos4.y)
  self.nodeData:SetGlobalRect(rect)
  local children = self.nodeData.children or {}
  for _, child in ipairs(children) do
    if child.pComponentNode then
      child.pComponentNode:CalGlobalRect()
    end
  end
end

function UIEditorComponentNode:setPivot(x, y, asAnchor)
  local strInfo = string.format("setPivot error x: %d, y: %d", x, y)
  assert(0 <= x and x <= 1 and 0 <= y and y <= 1, strInfo)
  self.rootNode:setPivot(x, y, asAnchor)
  self:changeSelPos()
end

function UIEditorComponentNode:setPosition(x, y)
  if not self.isMoving then
    self.rootNode:setPosition(x, y)
  end
end

function UIEditorComponentNode:setSize(width, height)
  self.rootNode:setSize(width, height)
  if self.content then
    self.content:setSize(width, height)
    if self.nodeData and (self.nodeData.uiType == UICOMPONENT_INPUT or self.nodeData.uiType == UICOMPONENT_LABEL) then
      local textFormat = self.content:getTextFormat()
      textFormat:setTextAlign(self.nodeData.attrs.horizontalAlign, self.nodeData.attrs.verticalAlign)
      self.content:applyTextFormat()
    end
  end
  if self.touchNode then
    self.touchNode:setSize(width, height)
  end
  self:setPosition(self.nodeData.attrs.x, self.nodeData.attrs.y)
end

function UIEditorComponentNode:setScale(scale)
  self.rootNode:setScale(scale)
end

function UIEditorComponentNode:setText(text)
  local content = self.content
  local nodeData = self.nodeData
  if nodeData.uiType == UICOMPONENT_BUTTON then
    content:setTitle(text)
  elseif nodeData.uiType == UICOMPONENT_INPUT then
    content:setText(text)
    local newText = self.content:getFuiInput():getText()
    nodeData:SetText(newText)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt, newText)
  else
    content:setText(text)
  end
end

function UIEditorComponentNode:setFontSize(size)
  local content = self.content
  local nodeData = self.nodeData
  if nodeData.uiType == UICOMPONENT_BUTTON then
    content:setTitleFontSize(size)
  elseif nodeData.uiType == UICOMPONENT_LABEL or nodeData.uiType == UICOMPONENT_INPUT then
    content:setFontSize(size)
  end
end

function UIEditorComponentNode:setColor(colTab)
  local content = self.content
  local nodeData = self.nodeData
  if nodeData.uiType == UICOMPONENT_TEXTURE then
    content:setColor(colTab)
  elseif nodeData.uiType == UICOMPONENT_LABEL then
    content:setColor(colTab)
  elseif nodeData.uiType == UICOMPONENT_INPUT then
    content:setColor(colTab)
  elseif nodeData.uiType == UICOMPONENT_BUTTON and content:getChild("icon") then
    content:getChild("icon"):setColor(colTab)
  end
end

function UIEditorComponentNode:setIcon()
  local content = self.content
  local nodeData = self.nodeData
  if nodeData.uiType == UICOMPONENT_TEXTURE then
    GetInst("UIEditorPicSelectorMgr"):setCellIconById(nodeData.attrs.resId, content)
  else
    GetInst("UIEditorPicSelectorMgr"):setCellIconById(nodeData.attrs.resId, content:getChild("icon"))
  end
end

function UIEditorComponentNode:setRotation(rotation)
  self.rootNode:setRotation(rotation)
end

function UIEditorComponentNode:setAlpha(alpha)
  local val = alpha / 100
  self.rootNode:setAlpha(1 < val and 1 or val)
end

function UIEditorComponentNode:setVisible(visible)
  self.rootNode:setVisible(visible)
end

function UIEditorComponentNode:setRelation(idx, chooseIndex)
  local oldChoose = self.nodeData.attrs.relation[idx] or 0
  local parentNode = self.rootNode:getParent()
  local oldType = GetInst("UIEditorFunction"):relationIdxToType(idx == 1, oldChoose)
  if 0 <= oldType then
    self.rootNode:removeRelation(parentNode, oldType)
  end
  local relType = GetInst("UIEditorFunction"):relationIdxToType(idx == 1, chooseIndex)
  if 0 <= relType then
    local flg = idx == 1 and self.nodeData.attrs.posXIsPer or self.nodeData.attrs.posYIsPer
    self.rootNode:addRelation(parentNode, relType, flg)
  end
end

function UIEditorComponentNode:setSizeRelation(relationType)
  local oldChoose = self.nodeData.attrs.sizeRelation
  local parentNode = self.rootNode:getParent()
  local oldType = GetInst("UIEditorFunction"):sizeRelationIdxToFuiType(oldChoose)
  if 0 <= oldType then
    if oldType == Size_RelationType then
      self.rootNode:removeRelation(parentNode, Width_RelationType)
      self.rootNode:removeRelation(parentNode, Height_RelationType)
    else
      self.rootNode:removeRelation(parentNode, oldType)
    end
  end
  local relType = GetInst("UIEditorFunction"):sizeRelationIdxToFuiType(relationType)
  if 0 <= relType then
    if relType == Size_RelationType then
      if self.nodeData.attrs.widthIsPer then
        self.rootNode:addRelation(parentNode, Width_RelationType, true)
      end
      if self.nodeData.attrs.heightIsPer then
        self.rootNode:addRelation(parentNode, Height_RelationType, true)
      end
    elseif relType == Width_RelationType then
      if self.nodeData.attrs.widthIsPer then
        self.rootNode:addRelation(parentNode, Width_RelationType, true)
      end
    elseif relType == Height_RelationType and self.nodeData.attrs.heightIsPer then
      self.rootNode:addRelation(parentNode, Height_RelationType, true)
    end
  end
end

function UIEditorComponentNode:setOverflow(overflowType)
  self.rootNode:setupOverflow(overflowType)
end

function UIEditorComponentNode:setKeyboardType(keyboardType)
  self.content:setKeyboardType(keyboardType)
  self.content:setText(self.nodeData.attrs.text)
  local newText = self.content:getFuiInput():getText()
  self.nodeData:SetText(newText)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt, newText)
end

function UIEditorComponentNode:setTextAlign(horizontal, vertical)
  self.content:setText(self.nodeData.attrs.text)
  local textFormat = self.content:getTextFormat()
  textFormat:setTextAlign(horizontal, vertical)
end

function UIEditorComponentNode:enableOutline(enable)
  local textFormat = self.content:getTextFormat()
  if type(enable) == "boolean" and enable then
    textFormat:enableEffect(1)
  else
    textFormat:disableEffect(1)
  end
end

function UIEditorComponentNode:setOutlineSize(size)
  local textFormat = self.content:getTextFormat()
  textFormat:setOutlineSize(size)
end

function UIEditorComponentNode:setOutlineColor(r, g, b)
  self.content:setOutlineColor({
    r = r,
    g = g,
    b = b
  })
end

function UIEditorComponentNode:enableShadow(enable)
  local textFormat = self.content:getTextFormat()
  if type(enable) == "boolean" and enable then
    textFormat:enableEffect(2)
  else
    textFormat:disableEffect(2)
  end
end

function UIEditorComponentNode:setShadowColor(r, g, b)
  local textFormat = self.content:getTextFormat()
  textFormat:setShadowColor(r, g, b)
end

function UIEditorComponentNode:setShadowOffset(angle, length)
  if length < 0 then
    return
  end
  angle = angle % 360
  local y = math.sin(math.rad(angle)) * length
  local x = math.cos(math.rad(angle)) * length
  local textFormat = self.content:getTextFormat()
  textFormat:setShadownOffset(x, y)
end

function UIEditorComponentNode:applyTextFormat()
  self.content:applyTextFormat()
end

function UIEditorComponentNode:SetFlip(flip)
  if not flip or not self.content then
    return
  end
  if type(flip) ~= "number" or flip < DEVUI_NONE_FLIPTYPE or flip > DEVUI_BOTH_FLIPTYPE then
    return
  end
  local content
  if self.nodeData.uiType == UICOMPONENT_TEXTURE then
    content = self.content:getContent()
  elseif self.nodeData.uiType == UICOMPONENT_BUTTON then
    content = self.content:getChild("icon"):getContent()
  end
  if content and content.setFlippedX and content.setFlippedY then
    content = tolua.cast(content, "miniui.FUISprite")
    if flip == DEVUI_NONE_FLIPTYPE then
      content:setFlippedX(false)
      content:setFlippedY(false)
    elseif flip == DEVUI_HORIZONTAL_FLIPTYPE then
      content:setFlippedX(true)
      content:setFlippedY(false)
    elseif flip == DEVUI_VERTICAL_FLIPTYPE then
      content:setFlippedX(false)
      content:setFlippedY(true)
    elseif flip == DEVUI_BOTH_FLIPTYPE then
      content:setFlippedX(true)
      content:setFlippedY(true)
    end
  end
end

function UIEditorComponentNode:SetScale9GridSwitch(switch)
  if switch == nil or not self.content then
    return
  end
  local content = self.content
  if self.nodeData.uiType == UICOMPONENT_BUTTON then
    content = self.content:getChild("icon")
  end
  if switch == DEVUI_SCALE9_OPEN then
    content:setEnableScale9Grid(true)
  else
    content:setEnableScale9Grid(false)
  end
end

function UIEditorComponentNode:SetScale9Grid(x, y, w, h)
  if not self.content then
    return
  end
  if self.nodeData.attrs.scale9GridSwitch ~= DEVUI_SCALE9_OPEN then
    return
  end
  local fuiSprite
  if self.nodeData.uiType == UICOMPONENT_TEXTURE then
    fuiSprite = self.content:getContent()
  elseif self.nodeData.uiType == UICOMPONENT_BUTTON then
    fuiSprite = self.content:getChild("icon"):getContent()
  end
  if fuiSprite then
    fuiSprite = tolua.cast(fuiSprite, "miniui.FUISprite")
    local resultW = clamp(w - x, 0, w)
    local resultH = clamp(h - y, 0, h)
    fuiSprite:setScale9GridRect(cc.rect(x, y, resultW, resultH))
  end
end
