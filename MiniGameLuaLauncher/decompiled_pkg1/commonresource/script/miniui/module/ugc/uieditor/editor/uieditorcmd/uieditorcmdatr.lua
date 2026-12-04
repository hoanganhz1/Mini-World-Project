local UIEditorCmdPos = ClassEx("UIEditorCmdPos", ClassList.UIEditorCmdBase)

function UIEditorCmdPos:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode:SetPositionX(data.x)
    curNode:SetPositionY(data.y)
    curNode.pComponentNode:setPosition(data.x, data.y)
    curNode.pComponentNode:changeSelPos()
    curNode.pComponentNode:CalGlobalRect()
    curNode:SyncToRelativePos()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos, data)
  end
end

local UIEditorCmdSize = ClassEx("UIEditorCmdSize", ClassList.UIEditorCmdBase)

function UIEditorCmdSize:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode:SetWidth(data.width)
    curNode:SetHeight(data.height)
    curNode.pComponentNode:setSize(data.width, data.height)
    curNode.pComponentNode:changeSelPos()
    curNode.pComponentNode:CalGlobalRect()
    self.editorCtrl:changeChildAttrBySizeChange()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size, data)
  end
end

local UIEditorCmdScale = ClassEx("UIEditorCmdScale", ClassList.UIEditorCmdBase)

function UIEditorCmdScale:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:setScale(data.scale)
    curNode:SetScale(data.scale)
    curNode.pComponentNode:changeSelPos()
    curNode.pComponentNode:CalGlobalRect()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale, data.scale)
  end
end

local UIEditorCmdText = ClassEx("UIEditorCmdText", ClassList.UIEditorCmdBase)

function UIEditorCmdText:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    local str = ""
    if type(data) == "table" then
      str = data.text or ""
    else
      str = data or ""
    end
    curNode:SetText(str)
    curNode.pComponentNode:setText(str)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt, curNode.attrs.text)
  end
end

local UIEditorCmdAlpha = ClassEx("UIEditorCmdAlpha", ClassList.UIEditorCmdBase)

function UIEditorCmdAlpha:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:setAlpha(data.alpha)
    curNode:SetAlpha(data.alpha)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha, data.alpha)
  end
end

local UIEditorCmdAngle = ClassEx("UIEditorCmdAngle", ClassList.UIEditorCmdBase)

function UIEditorCmdAngle:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode:SetRotation(data.angle)
    curNode.pComponentNode:setRotation(data.angle)
    curNode.pComponentNode:changeSelPos()
    curNode.pComponentNode:CalGlobalRect()
    curNode:SyncToRelativePos()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle, data.angle)
  end
end

local UIEditorCmdColor = ClassEx("UIEditorCmdColor", ClassList.UIEditorCmdBase)

function UIEditorCmdColor:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if data.id then
    curNode = self.model:getNodeById(data.id)
  end
  if curNode then
    curNode.pComponentNode:setColor(data.color)
    curNode:SetColor(data.color)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color, data)
  end
end

local UIEditorCmdTexture = ClassEx("UIEditorCmdTexture", ClassList.UIEditorCmdBase)

function UIEditorCmdTexture:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode:SetIcon(data.resId)
    curNode.pComponentNode:setIcon(data.resId)
  end
end

local UIEditorCmdVisible = ClassEx("UIEditorCmdVisible", ClassList.UIEditorCmdBase)

function UIEditorCmdVisible:SetData(data)
  local nodeData = self.model:getNodeById(data.id)
  if self.model:isMainUI(data.id) then
    nodeData = self.model:getMainUINodeById(data.id)
  end
  nodeData.attrs.visible = data.visible
  self.editorCtrl:setVisibleCtrl(nodeData)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked, nodeData)
end

local UIEditorCmdName = ClassEx("UIEditorCmdName", ClassList.UIEditorCmdBase)

function UIEditorCmdName:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode:SetName(data.name)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name, data.name)
  end
end

local UIEditorCmdFontSize = ClassEx("UIEditorCmdFontSize", ClassList.UIEditorCmdBase)

function UIEditorCmdFontSize:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:setFontSize(data.fontSize)
    curNode:SetFontSize(data.fontSize)
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_size, data.fontSize)
end

local UIEditorCmdAlign = ClassEx("UIEditorCmdAlign", ClassList.UIEditorCmdBase)

function UIEditorCmdAlign:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:setRelation(data.idx, data.chooseIndex)
    curNode:SetRelation(data.idx, data.chooseIndex)
  end
  if data.idx == 1 then
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_horizontal, data.chooseIndex)
  else
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_vertical, data.chooseIndex)
  end
end

local UIEditorCmdCrop = ClassEx("UIEditorCmdCrop", ClassList.UIEditorCmdBase)

function UIEditorCmdCrop:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:setOverflow(data.overflowType)
    curNode:SetOverflow(data.overflowType)
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_iscrop, data.overflowType)
end

local UIEditorCmdInputKeyType = ClassEx("UIEditorCmdInputKeyType", ClassList.UIEditorCmdBase)

function UIEditorCmdInputKeyType:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:setKeyboardType(data.keyboardType)
    curNode:SetKeyboardType(data.keyboardType)
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_keyboardtype, data.keyboardType)
end

local UIEditorCmdNodeVisible = ClassEx("UIEditorCmdNodeVisible", ClassList.UIEditorCmdBase)

function UIEditorCmdNodeVisible:SetData(data)
  if data then
    local visible = data.visible
    local curNode = self.model:getCurrentNodeData()
    if curNode then
      curNode.pComponentNode:setVisible(visible)
      curNode:SetNodeVisible(visible)
    end
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_visible, data)
end

local UIEditorCmdTextAlign = ClassEx("UIEditorCmdTextAlign", ClassList.UIEditorCmdBase)

function UIEditorCmdTextAlign:SetData(data)
  if data then
    local horizontal = data.horizontal
    local vertical = data.vertical
    local curNode = self.model:getCurrentNodeData()
    if curNode then
      curNode.pComponentNode:setTextAlign(horizontal, vertical)
      curNode.pComponentNode:applyTextFormat()
      curNode:SetTextAlign(horizontal, vertical)
    end
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_align, data)
end

local UIEditorCmdTextOutline = ClassEx("UIEditorCmdTextOutline", ClassList.UIEditorCmdBase)

function UIEditorCmdTextOutline:SetData(data)
  if data then
    local enableOutline = data.enableOutline
    local outlineColor = data.outlineColor
    local outlineSize = data.outlineSize
    local curNode = self.model:getCurrentNodeData()
    if data.id then
      curNode = self.model:getNodeById(data.id)
    end
    if curNode then
      curNode.pComponentNode:enableOutline(enableOutline)
      curNode.pComponentNode:setOutlineSize(outlineSize)
      curNode.pComponentNode:setOutlineColor(outlineColor.r, outlineColor.g, outlineColor.b)
      curNode.pComponentNode:applyTextFormat()
      curNode:SetTextOutline(enableOutline, outlineColor, outlineSize)
    end
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_outline, data)
end

local UIEditorCmdTextShadow = ClassEx("UIEditorCmdTextShadow", ClassList.UIEditorCmdBase)

function UIEditorCmdTextShadow:SetData(data)
  if data then
    local enableShadow = data.enableShadow
    local shadowColor = data.shadowColor
    local shadowOffsetAngle = data.shadowOffsetAngle
    local shadowOffsetLength = data.shadowOffsetLength
    local curNode = self.model:getCurrentNodeData()
    if data.id then
      curNode = self.model:getNodeById(data.id)
    end
    if curNode then
      curNode.pComponentNode:enableShadow(enableShadow)
      curNode.pComponentNode:setShadowColor(shadowColor.r, shadowColor.g, shadowColor.b)
      curNode.pComponentNode:setShadowOffset(shadowOffsetAngle, shadowOffsetLength)
      curNode.pComponentNode:applyTextFormat()
      curNode:SetTextShadow(enableShadow, shadowColor, shadowOffsetAngle, shadowOffsetLength)
    end
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow, data)
end

local UIEditorCmdNodePivot = ClassEx("UIEditorCmdNodePivot", ClassList.UIEditorCmdBase)

function UIEditorCmdNodePivot:SetData(data)
  if data then
    local curNode = self.model:getCurrentNodeData()
    if curNode then
      curNode:SetNodePivot(data.pivotX, data.pivotY)
      curNode:SetPosition(data.x, data.y)
      curNode.pComponentNode:setPivot(data.pivotX, data.pivotY, true)
      curNode.pComponentNode:setPosition(data.x, data.y)
      curNode.pComponentNode:CalGlobalRect()
    end
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_node_pivot, data)
end

local UIEditorCmdFlip = ClassEx("UIEditorCmdFlip", ClassList.UIEditorCmdBase)

function UIEditorCmdFlip:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode:SetFlip(data.flip)
    curNode.pComponentNode:SetFlip(data.flip)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_flip, data.flip)
  end
end

local UIEditorCmdScale9Grid = ClassEx("UIEditorCmdScale9Grid", ClassList.UIEditorCmdBase)

function UIEditorCmdScale9Grid:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode:SetScale9GridSwitch(data.scale9GridSwitch)
    curNode:SetScale9Grid(data.scale9GridX, data.scale9GridY, data.scale9GridWidth, data.scale9GridHeight)
    curNode.pComponentNode:SetScale9GridSwitch(data.scale9GridSwitch)
    curNode.pComponentNode:SetScale9Grid(data.scale9GridX, data.scale9GridY, data.scale9GridWidth, data.scale9GridHeight)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale9Grid, data)
  end
end

local UIEditorCmdSizeRelation = ClassEx("UIEditorCmdSizeRelation", ClassList.UIEditorCmdBase)

function UIEditorCmdSizeRelation:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    if data.relationType == 2 then
      curNode:SetWidthIsPer(true)
      curNode:SetHeightIsPer(true)
    end
    curNode.pComponentNode:setSizeRelation(data.relationType)
    curNode:SetSizeRelation(data.relationType)
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_type, data.relationType)
end

local UIEditorCmdRelationValueIsPer = ClassEx("UIEditorCmdRelationValueIsPer", ClassList.UIEditorCmdBase)

function UIEditorCmdRelationValueIsPer:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    if data.index == 1 then
      curNode:SetWidthIsPer(data.value)
      curNode.pComponentNode:setSizeRelation(curNode.attrs.sizeRelation)
      curNode:SetSizeRelation(curNode.attrs.sizeRelation)
    elseif data.index == 2 then
      curNode:SetHeightIsPer(data.value)
      curNode.pComponentNode:setSizeRelation(curNode.attrs.sizeRelation)
      curNode:SetSizeRelation(curNode.attrs.sizeRelation)
    elseif data.index == 3 then
      curNode:SetPosXIsPer(data.value)
      curNode.pComponentNode:setRelation(1, curNode.attrs.relation[1])
      curNode:SetRelation(1, curNode.attrs.relation[1])
    elseif data.index == 4 then
      curNode:SetPosYIsPer(data.value)
      curNode.pComponentNode:setRelation(2, curNode.attrs.relation[2])
      curNode:SetRelation(1, curNode.attrs.relation[2])
    end
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_relation_value_is_per, {
    idx = data.index,
    value = data.value
  })
end

local UIEditorCmdSizeToParent = ClassEx("UIEditorCmdSizeToParent", ClassList.UIEditorCmdBase)

function UIEditorCmdSizeToParent:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    if not data.width and not data.height then
      return
    end
    if data.width then
      curNode:SetSizeRelationWidth(data.width)
    end
    if data.height then
      curNode:SetSizeRelationHeight(data.height)
    end
    curNode:SyncToAbsoluteSize()
    curNode.pComponentNode:setSize(curNode.attrs.width, curNode.attrs.height)
    curNode.pComponentNode:changeSelPos()
    curNode.pComponentNode:CalGlobalRect()
    self.editorCtrl:changeChildAttrBySizeChange()
    curNode:SyncToRelativeSize()
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_relation_value)
end

local UIEditorCmdPosRelation = ClassEx("UIEditorCmdPosRelation", ClassList.UIEditorCmdBase)

function UIEditorCmdPosRelation:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:setRelation(1, data.relation1)
    curNode:SetRelation(1, data.relation1)
    curNode.pComponentNode:setRelation(2, data.relation2)
    curNode:SetRelation(2, data.relation2)
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_type)
end

local UIEditorCmdPosToParent = ClassEx("UIEditorCmdPosToParent", ClassList.UIEditorCmdBase)

function UIEditorCmdPosToParent:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    if not data.x and not data.y then
      return
    end
    if data.x then
      curNode:SetPosRelationX(data.x)
    end
    if data.y then
      curNode:SetPosRelationY(data.y)
    end
    curNode:SyncToAbsolutePos(data)
    curNode:SetPositionX(curNode.attrs.x)
    curNode:SetPositionY(curNode.attrs.y)
    curNode.pComponentNode:setPosition(curNode.attrs.x, curNode.attrs.y)
    curNode.pComponentNode:changeSelPos()
    curNode.pComponentNode:CalGlobalRect()
    self.editorCtrl:changeChildAttrBySizeChange()
    curNode:SyncToRelativePos(data)
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_relation_value)
end
