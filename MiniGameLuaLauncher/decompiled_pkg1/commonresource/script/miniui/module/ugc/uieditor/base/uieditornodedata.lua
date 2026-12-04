local UIEditorNodeData = ClassEx("UIEditorNodeData")

function UIEditorNodeData:Init(param)
  self.msgHandler = GetInst("UgcMsgHandler"):GetUIEditor()
  self.name = ""
  self.pDevUINode = nil
  self.id = param.id
  self.uiType = UICOMPONENT_NULL
  self.attrs = {x = 0, y = 0}
  self.parent = nil
  self.pComponentNode = nil
  self.children = {}
end

function UIEditorNodeData:ClearUp()
end

function UIEditorNodeData:GetId()
  return self.id
end

function UIEditorNodeData:SetComponentNode(uiObj)
  self.pComponentNode = uiObj
end

function UIEditorNodeData:SetDevUINode(pNode)
  self.pDevUINode = pNode
end

function UIEditorNodeData:SetId(id)
  self.id = id
end

function UIEditorNodeData:SetUIType(uiType)
  self.uiType = uiType
end

function UIEditorNodeData:SetParent(parent)
  self.parent = parent
end

function UIEditorNodeData:SetAttrs(attrs)
  self.attrs = attrs
end

function UIEditorNodeData:AddNewChild(childData, needCreateUIComponent)
  self.children = self.children or {}
  table.insert(self.children, childData)
  if needCreateUIComponent and self.pComponentNode then
    self.pComponentNode:createChildNode(childData)
  end
end

function UIEditorNodeData:SetPosition(x, y)
  self:SetPositionX(x)
  self:SetPositionY(y)
  if self.pComponentNode then
    self.pComponentNode:setPosition(x, y)
  end
end

function UIEditorNodeData:SetSize(width, height)
  self:SetWidth(width)
  self:SetHeight(height)
  if self.pComponentNode then
    self.pComponentNode:setSize(width, height)
  end
end

function UIEditorNodeData:GetPosByPivotToLocalToGlobal(pos)
  local attrs = self.attrs
  pos.x = pos.x - attrs.width * attrs.pivotX
  pos.y = pos.y - attrs.height * attrs.pivotY
  return pos
end

function UIEditorNodeData:GetPosByPivotGlobalToLocal(pos)
  local attrs = self.attrs
  pos.x = pos.x + attrs.width * attrs.pivotX
  pos.y = pos.y + attrs.height * attrs.pivotY
  return pos
end

function UIEditorNodeData:GetSizeToParentWidth()
  if self.attrs.widthIsPer then
    return self.attrs.widthToParentPer, true
  end
  return self.attrs.widthToParentValue, false
end

function UIEditorNodeData:GetSizeToParentHeight()
  if self.attrs.heightIsPer then
    return self.attrs.heightToParentPer, true
  end
  return self.attrs.heightToParentValue, false
end

function UIEditorNodeData:GetPosToParentX()
  if self.attrs.posXIsPer then
    return self.attrs.posXToParentPer, true
  end
  return self.attrs.posXToParentValue, false
end

function UIEditorNodeData:GetPosToParentY()
  if self.attrs.posYIsPer then
    return self.attrs.posYToParentPer, true
  end
  return self.attrs.posYToParentValue, false
end

function UIEditorNodeData:SyncToRelativePos(data)
  local attrs = self.attrs
  local parentNode = self.parent
  if not parentNode then
    return
  end
  local relation1 = self.attrs.relation[1]
  local relation2 = self.attrs.relation[2]
  local parentWidth = parentNode.attrs.width
  local parentHeight = parentNode.attrs.height
  local rootNode = self.pComponentNode and self.pComponentNode.rootNode
  local parentRootNode = parentNode.pComponentNode and parentNode.pComponentNode.rootNode
  if rootNode and parentRootNode then
    if not data or data.x then
      if relation1 == 2 then
        local leftTopPos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({x = 0, y = 0}))
        local leftTopPos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(leftTopPos1))
        self.attrs.posXToParentPer = leftTopPos2.x / parentWidth * 100
        self.attrs.posXToParentValue = leftTopPos2.x
      elseif relation1 == 1 then
        local midPos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({
          x = attrs.width / 2,
          y = attrs.height / 2
        }))
        local midPos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(midPos1))
        self.attrs.posXToParentPer = (midPos2.x - parentWidth / 2) / parentWidth * 100
        self.attrs.posXToParentValue = midPos2.x - parentWidth / 2
      elseif relation1 == 3 then
        local rightBottomPos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({
          x = attrs.width,
          y = attrs.height
        }))
        local rightBottomPos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(rightBottomPos1))
        self.attrs.posXToParentPer = (parentWidth - rightBottomPos2.x) / parentWidth * 100
        self.attrs.posXToParentValue = parentWidth - rightBottomPos2.x
      else
        self.attrs.posXToParentPer = 0
        self.attrs.posXToParentValue = 0
      end
      self.attrs.posXToParentPer = math.floor(self.attrs.posXToParentPer + 0.5)
      self.attrs.posXToParentValue = math.floor(self.attrs.posXToParentValue + 0.5)
    end
    if not data or data.y then
      if relation2 == 2 then
        local leftTopPos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({x = 0, y = 0}))
        local leftTopPos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(leftTopPos1))
        self.attrs.posYToParentPer = leftTopPos2.y / parentHeight * 100
        self.attrs.posYToParentValue = leftTopPos2.y
      elseif relation2 == 1 then
        local midPos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({
          x = attrs.width / 2,
          y = attrs.height / 2
        }))
        local midPos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(midPos1))
        self.attrs.posYToParentPer = (midPos2.y - parentHeight / 2) / parentHeight * 100
        self.attrs.posYToParentValue = midPos2.y - parentHeight / 2
      elseif relation2 == 3 then
        local rightBottomPos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({
          x = attrs.width,
          y = attrs.height
        }))
        local rightBottomPos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(rightBottomPos1))
        self.attrs.posYToParentPer = (parentHeight - rightBottomPos2.y) / parentHeight * 100
        self.attrs.posYToParentValue = parentHeight - rightBottomPos2.y
      else
        self.attrs.posYToParentPer = 0
        self.attrs.posYToParentValue = 0
      end
      self.attrs.posYToParentPer = math.floor(self.attrs.posYToParentPer + 0.5)
      self.attrs.posYToParentValue = math.floor(self.attrs.posYToParentValue + 0.5)
    end
  end
end

function UIEditorNodeData:SyncToAbsolutePos(data)
  local attrs = self.attrs
  local parentNode = self.parent
  local relation1 = self.attrs.relation[1]
  local relation2 = self.attrs.relation[2]
  local parentWidth = parentNode.attrs.width
  local parentHeight = parentNode.attrs.height
  local rootNode = self.pComponentNode and self.pComponentNode.rootNode
  local parentRootNode = parentNode.pComponentNode and parentNode.pComponentNode.rootNode
  local x, y
  if rootNode and parentRootNode then
    if not data or data.x then
      if relation1 == 2 then
        local pos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({x = 0, y = 0}))
        local pos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos1))
        local pos3 = parentRootNode:localToGlobal(parentNode:GetPosByPivotToLocalToGlobal({
          x = attrs.x,
          y = 0
        }))
        local pos4 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos3))
        if attrs.posXIsPer then
          x = parentWidth * attrs.posXToParentPer / 100 + (pos4.x - pos2.x)
        else
          x = attrs.posXToParentValue + (pos4.x - pos2.x)
        end
      elseif relation1 == 1 then
        local pos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({
          x = attrs.width / 2,
          y = attrs.height / 2
        }))
        local pos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos1))
        local pos3 = parentRootNode:localToGlobal(parentNode:GetPosByPivotToLocalToGlobal({
          x = attrs.x,
          y = 0
        }))
        local pos4 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos3))
        if attrs.posXIsPer then
          x = parentWidth * attrs.posXToParentPer / 100 + (pos4.x - pos2.x) + parentWidth / 2
        else
          x = attrs.posXToParentValue + (pos4.x - pos2.x) + parentWidth / 2
        end
      elseif relation1 == 3 then
        local pos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({
          x = attrs.width,
          y = attrs.height
        }))
        local pos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos1))
        local pos3 = parentRootNode:localToGlobal(parentNode:GetPosByPivotToLocalToGlobal({
          x = attrs.x,
          y = 0
        }))
        local pos4 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos3))
        if attrs.posXIsPer then
          x = parentWidth - parentWidth * attrs.posXToParentPer / 100 + (pos4.x - pos2.x)
        else
          x = parentWidth - attrs.posXToParentValue + (pos4.x - pos2.x)
        end
      end
    end
    if not data or data.y then
      if relation2 == 2 then
        local pos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({x = 0, y = 0}))
        local pos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos1))
        local pos3 = parentRootNode:localToGlobal(parentNode:GetPosByPivotToLocalToGlobal({
          x = 0,
          y = attrs.y
        }))
        local pos4 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos3))
        if attrs.posYIsPer then
          y = parentHeight * attrs.posYToParentPer / 100 + (pos4.y - pos2.y)
        else
          y = attrs.posYToParentValue + (pos4.y - pos2.y)
        end
      elseif relation2 == 1 then
        local pos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({
          x = attrs.width / 2,
          y = attrs.height / 2
        }))
        local pos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos1))
        local pos3 = parentRootNode:localToGlobal(parentNode:GetPosByPivotToLocalToGlobal({
          x = 0,
          y = attrs.y
        }))
        local pos4 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos3))
        if attrs.posYIsPer then
          y = parentHeight * attrs.posYToParentPer / 100 + (pos4.y - pos2.y) + parentHeight / 2
        else
          y = attrs.posYToParentValue + (pos4.y - pos2.y) + parentHeight / 2
        end
      elseif relation2 == 3 then
        local pos1 = rootNode:localToGlobal(self:GetPosByPivotToLocalToGlobal({
          x = attrs.width,
          y = attrs.height
        }))
        local pos2 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos1))
        local pos3 = parentRootNode:localToGlobal(parentNode:GetPosByPivotToLocalToGlobal({
          x = 0,
          y = attrs.y
        }))
        local pos4 = parentNode:GetPosByPivotGlobalToLocal(parentRootNode:globalToLocal(pos3))
        if attrs.posYIsPer then
          y = parentHeight - parentHeight * attrs.posYToParentPer / 100 + (pos4.y - pos2.y)
        else
          y = parentHeight - attrs.posYToParentValue + (pos4.y - pos2.y)
        end
      end
    end
    if x then
      x = math.floor(x + 0.5)
      self:SetPositionX(x)
    end
    if y then
      y = math.floor(y + 0.5)
      self:SetPositionY(y)
    end
    if x or y then
      return true
    end
  end
end

function UIEditorNodeData:SyncToRelativeSize()
  local attrs = self.attrs
  local parentNode = self.parent
  if not parentNode then
    return
  end
  attrs.widthToParentPer = math.floor(attrs.width / parentNode.attrs.width * 100 + 0.5)
  attrs.widthToParentValue = attrs.width
  attrs.heightToParentPer = math.floor(attrs.height / parentNode.attrs.height * 100 + 0.5)
  attrs.heightToParentValue = attrs.height
end

function UIEditorNodeData:SyncToAbsoluteSize()
  local attrs = self.attrs
  if attrs.sizeRelation > 1 then
    local width, height = 0, 0
    local parentNode = self.parent
    if attrs.widthIsPer then
      local parentWidth = parentNode.attrs.width
      width = math.floor(parentWidth * attrs.widthToParentPer / 100 + 0.5)
    else
      width = attrs.widthToParentValue
    end
    if attrs.heightIsPer then
      local parentheight = parentNode.attrs.height
      height = math.floor(parentheight * attrs.heightToParentPer / 100 + 0.5)
    else
      height = attrs.heightToParentValue
    end
    self:SetWidth(width)
    self:SetHeight(height)
  end
end

function UIEditorNodeData:GetRelationToParentValue(index)
  local attrs = self.attrs
  if index == 1 then
    return attrs.widthIsPer and attrs.widthToParentPer or attrs.widthToParentValue
  elseif index == 2 then
    return attrs.heightIsPer and attrs.heightToParentPer or attrs.heightToParentValue
  elseif index == 3 then
    return attrs.posXIsPer and attrs.posXToParentPer or attrs.posXToParentValue
  elseif index == 4 then
    return attrs.posXIsPer and attrs.posYToParentPer or attrs.posYToParentValue
  end
end

function UIEditorNodeData:removeSelect()
  if self.pComponentNode then
    self.pComponentNode:removeChoose()
  end
end

function UIEditorNodeData:beSelect(noDrag)
  if self.pComponentNode then
    self.pComponentNode:beChoose(noDrag)
  end
end

function UIEditorNodeData:SetGlobalRect(rect)
  self._globalRect = rect
end

function UIEditorNodeData:GetGlobalRect()
  return self._globalRect.minX, self._globalRect.minY, self._globalRect.maxX, self._globalRect.maxY
end

function UIEditorNodeData:GetSelectRect()
  return {
    {
      x = self._globalRect.minX,
      y = self._globalRect.minY
    },
    {
      x = self._globalRect.maxX,
      y = self._globalRect.maxY
    }
  }
end

function UIEditorNodeData:Clone()
  local retNodeData = ClassList[self.className].new({
    id = self.id
  })
  retNodeData.name = self.name
  retNodeData.uiType = self.uiType
  retNodeData.attrs = deep_copy_table(self.attrs)
  retNodeData._globalRect = deep_copy_table(self._globalRect)
  retNodeData.children = {}
  for _, child in ipairs(self.children) do
    table.insert(retNodeData.children, child:Clone())
  end
  return retNodeData
end

function UIEditorNodeData:GetUIType()
  return self.uiType
end

function UIEditorNodeData:SetName(name)
  self.name = name
  if self.pDevUINode then
    self.pDevUINode:SetName(name)
  end
end

function UIEditorNodeData:SetPositionX(x)
  self.attrs.x = x
  if self.pDevUINode then
    self.pDevUINode:SetX(x)
  end
end

function UIEditorNodeData:SetPositionY(y)
  self.attrs.y = y
  if self.pDevUINode then
    self.pDevUINode:SetY(y)
  end
end

function UIEditorNodeData:SetWidth(width)
  self.attrs.width = width
  if self.pDevUINode then
    self.pDevUINode:SetWidth(width)
  end
end

function UIEditorNodeData:SetHeight(height)
  self.attrs.height = height
  if self.pDevUINode then
    self.pDevUINode:SetHeight(height)
  end
end

function UIEditorNodeData:SetScale(scale)
  self.attrs.scale = scale
  if self.pDevUINode then
    self.pDevUINode:SetScale(scale)
  end
end

function UIEditorNodeData:SetText(text)
  self.attrs.text = text
  if self.pDevUINode then
    if self.uiType == UICOMPONENT_LABEL then
      self.pDevUINode:GetComponentLabel():SetTitle(text)
    elseif self.uiType == UICOMPONENT_INPUT then
      self.pDevUINode:GetComponentInput():SetTitle(text)
    elseif self.uiType == UICOMPONENT_BUTTON then
      self.pDevUINode:GetComponentButton():SetTitle(text)
    elseif self.uiType == UICOMPONENT_TEXTURE then
      print("!!! error texture no set text !!!")
    end
  end
end

function UIEditorNodeData:SetFontSize(size)
  self.attrs.fontSize = size
  if self.pDevUINode then
    if self.uiType == UICOMPONENT_LABEL then
      self.pDevUINode:GetComponentLabel():SetFontSize(size)
    elseif self.uiType == UICOMPONENT_INPUT then
      self.pDevUINode:GetComponentInput():SetFontSize(size)
    elseif self.uiType == UICOMPONENT_BUTTON then
      self.pDevUINode:GetComponentButton():SetFontSize(size)
    elseif self.uiType == UICOMPONENT_TEXTURE then
      print("!!! error texture no set text !!!")
    end
  end
end

function UIEditorNodeData:SetOverflow(overflowType)
  self.attrs.overflowType = overflowType
  if self.pDevUINode then
    self.pDevUINode:SetOverflow(overflowType)
  end
end

function UIEditorNodeData:SetKeyboardType(keyboardType)
  self.attrs.keyboardType = keyboardType
  if self.pDevUINode then
    self.pDevUINode:GetComponentInput():SetKeyboardType(keyboardType)
  end
end

function UIEditorNodeData:SetColor(color)
  self.attrs.color = color
  if self.pDevUINode then
    if self.uiType == UICOMPONENT_LABEL then
      self.pDevUINode:GetComponentLabel():SetTitleColor(color.r, color.g, color.b)
    elseif self.uiType == UICOMPONENT_INPUT then
      self.pDevUINode:GetComponentInput():SetTitleColor(color.r, color.g, color.b)
    elseif self.uiType == UICOMPONENT_BUTTON then
      self.pDevUINode:GetComponentButton():SetTitleColor(color.r, color.g, color.b)
    elseif self.uiType == UICOMPONENT_TEXTURE then
      self.pDevUINode:GetComponentTexture():SetColor(color.r, color.g, color.b)
    end
  end
end

function UIEditorNodeData:SetIcon(resId)
  self.attrs.resId = resId
  if not self.pDevUINode or self.uiType == UICOMPONENT_LABEL then
  elseif self.uiType == UICOMPONENT_BUTTON then
    self.pDevUINode:GetComponentButton():SetBkgResId(resId)
  elseif self.uiType == UICOMPONENT_TEXTURE then
    self.pDevUINode:GetComponentTexture():SetResourceId(resId)
  end
end

function UIEditorNodeData:SetRotation(rotation)
  self.attrs.angle = rotation
  if self.pDevUINode then
    self.pDevUINode:SetRotation(rotation)
  end
end

function UIEditorNodeData:SetAlpha(alpha)
  self.attrs.alpha = alpha
  if self.pDevUINode then
    self.pDevUINode:SetAlpha(alpha)
  end
end

function UIEditorNodeData:SetNodeVisible(visible)
  self.attrs.visible = visible
  if self.pDevUINode then
    self.pDevUINode:SetVisible(visible)
  end
end

function UIEditorNodeData:SetRelation(idx, chooseIndex)
  self.attrs.relation[idx] = chooseIndex
  if self.pDevUINode then
    local relType = GetInst("UIEditorFunction"):relationIdxToType(idx == 1, chooseIndex)
    self.pDevUINode:SetRelationType(idx - 1, relType)
  end
end

function UIEditorNodeData:SetPlatformShow(idx)
  self.attrs.platformShow = idx
  if self.pDevUINode and self.pDevUINode.SetPlatformType then
    local pType = GetInst("UIEditorFunction"):platformTypeIdxToType(idx)
    self.pDevUINode:SetPlatformType(pType)
  end
end

function UIEditorNodeData:SetTextAlign(horizontal, vertical)
  self.attrs.horizontalAlign = horizontal
  self.attrs.verticalAlign = vertical
  if self.pDevUINode then
    if self.uiType == UICOMPONENT_LABEL then
      self.pDevUINode:GetComponentLabel():SetTextAlign(horizontal, vertical)
    elseif self.uiType == UICOMPONENT_INPUT then
      self.pDevUINode:GetComponentInput():SetTextAlign(horizontal, vertical)
    end
  end
end

function UIEditorNodeData:SetAutoSizeType(typ)
  if self.uiType == UICOMPONENT_LABEL or self.uiType == UICOMPONENT_INPUT then
    self.attrs.autoSizeType = typ
    if self.uiType == UICOMPONENT_LABEL then
      self.pDevUINode:GetComponentLabel():SetAutoSizeType(typ)
    elseif self.uiType == UICOMPONENT_INPUT then
      self.pDevUINode:GetComponentInput():SetAutoSizeType(typ)
    end
  end
end

function UIEditorNodeData:SetTextOutline(enableOutline, outlineColor, outlineSize)
  self.attrs.enableOutline = enableOutline
  self.attrs.outlineColor = outlineColor
  self.attrs.outlineSize = outlineSize
  if self.pDevUINode then
    if self.uiType == UICOMPONENT_LABEL then
      self.pDevUINode:GetComponentLabel():SetOutlineEnable(enableOutline)
      self.pDevUINode:GetComponentLabel():SetOutlineColor(outlineColor.r, outlineColor.g, outlineColor.b)
      self.pDevUINode:GetComponentLabel():SetOutlineSize(outlineSize)
    elseif self.uiType == UICOMPONENT_INPUT then
      self.pDevUINode:GetComponentInput():SetOutlineEnable(enableOutline)
      self.pDevUINode:GetComponentInput():SetOutlineColor(outlineColor.r, outlineColor.g, outlineColor.b)
      self.pDevUINode:GetComponentInput():SetOutlineSize(outlineSize)
    end
  end
end

function UIEditorNodeData:SetTextShadow(enableShadow, shadowColor, shadowOffsetAngle, shadowOffsetLength)
  self.attrs.enableShadow = enableShadow
  self.attrs.shadowColor = shadowColor
  self.attrs.shadowOffsetAngle = shadowOffsetAngle
  self.attrs.shadowOffsetLength = shadowOffsetLength
  if self.pDevUINode then
    if self.uiType == UICOMPONENT_LABEL then
      self.pDevUINode:GetComponentLabel():SetShadowEnable(enableShadow)
      self.pDevUINode:GetComponentLabel():SetShadowColor(shadowColor.r, shadowColor.g, shadowColor.b)
      self.pDevUINode:GetComponentLabel():SetShadowOffset(shadowOffsetAngle, shadowOffsetLength)
    elseif self.uiType == UICOMPONENT_INPUT then
      self.pDevUINode:GetComponentInput():SetShadowEnable(enableShadow)
      self.pDevUINode:GetComponentInput():SetShadowColor(shadowColor.r, shadowColor.g, shadowColor.b)
      self.pDevUINode:GetComponentInput():SetShadowOffset(shadowOffsetAngle, shadowOffsetLength)
    end
  end
end

function UIEditorNodeData:SetNodePivot(x, y)
  if 1 < x or x < 0 then
    return
  end
  if 1 < y or y < 0 then
    return
  end
  self.attrs.pivotX = x
  self.attrs.pivotY = y
  if self.pDevUINode then
    self.pDevUINode:SetPivot(x, y)
  end
end

function UIEditorNodeData:SetFlip(flip)
  if not flip then
    return
  end
  if type(flip) ~= "number" or flip < DEVUI_NONE_FLIPTYPE or flip > DEVUI_BOTH_FLIPTYPE then
    return
  end
  self.attrs.flip = flip
  if self.pDevUINode then
    if self.uiType == UICOMPONENT_TEXTURE then
      self.pDevUINode:GetComponentTexture():SetFlip(flip)
    elseif self.uiType == UICOMPONENT_BUTTON then
      self.pDevUINode:GetComponentButton():SetFlip(flip)
    end
  end
end

function UIEditorNodeData:SetSizeRelation(relationType)
  self.attrs.sizeRelation = relationType
  if self.pDevUINode then
    self.pDevUINode:SetSizeRelation(relationType)
  end
end

function UIEditorNodeData:SetWidthIsPer(IsPer)
  self.attrs.widthIsPer = IsPer
  if self.pDevUINode then
    self.pDevUINode:SetWidthIsPer(self.attrs.widthIsPer)
  end
end

function UIEditorNodeData:SetHeightIsPer(IsPer)
  self.attrs.heightIsPer = IsPer
  if self.pDevUINode then
    self.pDevUINode:SetHeightIsPer(self.attrs.heightIsPer)
  end
end

function UIEditorNodeData:SetPosXIsPer(IsPer)
  self.attrs.posXIsPer = IsPer
  if self.pDevUINode then
    self.pDevUINode:SetPosXIsPer(self.attrs.posXIsPer)
  end
end

function UIEditorNodeData:SetPosYIsPer(IsPer)
  self.attrs.posYIsPer = IsPer
  if self.pDevUINode then
    self.pDevUINode:SetPosYIsPer(self.attrs.posYIsPer)
  end
end

function UIEditorNodeData:SetSizeRelationWidth(value)
  if self.attrs.widthIsPer then
    self.attrs.widthToParentPer = value
  else
    self.attrs.widthToParentValue = value
  end
end

function UIEditorNodeData:SetSizeRelationHeight(value)
  if self.attrs.heightIsPer then
    self.attrs.heightToParentPer = value
  else
    self.attrs.heightToParentValue = value
  end
end

function UIEditorNodeData:SetPosRelationX(value)
  if self.attrs.posXIsPer then
    self.attrs.posXToParentPer = value
  else
    self.attrs.posXToParentValue = value
  end
end

function UIEditorNodeData:SetPosRelationY(value)
  if self.attrs.posYIsPer then
    self.attrs.posYToParentPer = value
  else
    self.attrs.posYToParentValue = value
  end
end

function UIEditorNodeData:SetScale9GridSwitch(b)
  if b == nil then
    return
  end
  if self.uiType ~= UICOMPONENT_TEXTURE and self.uiType ~= UICOMPONENT_BUTTON then
    return
  end
  self.attrs.scale9GridSwitch = b
  if self.uiType == UICOMPONENT_TEXTURE then
    if self.pDevUINode and self.pDevUINode:GetComponentTexture() then
      self.pDevUINode:GetComponentTexture():SetScale9GridSwitch(b)
    end
  elseif self.uiType == UICOMPONENT_BUTTON and self.pDevUINode and self.pDevUINode:GetComponentButton() then
    self.pDevUINode:GetComponentButton():SetScale9GridSwitch(b)
  end
end

function UIEditorNodeData:SetScale9Grid(x, y, w, h)
  if self.uiType ~= UICOMPONENT_TEXTURE and self.uiType ~= UICOMPONENT_BUTTON then
    return
  end
  self.attrs.scale9GridX = x
  self.attrs.scale9GridY = y
  self.attrs.scale9GridWidth = w
  self.attrs.scale9GridHeight = h
  if self.uiType == UICOMPONENT_TEXTURE then
    if self.pDevUINode and self.pDevUINode:GetComponentTexture() then
      self.pDevUINode:GetComponentTexture():SetScale9Grid(x, y, w, h)
    end
  elseif self.uiType == UICOMPONENT_BUTTON and self.pDevUINode and self.pDevUINode:GetComponentButton() then
    self.pDevUINode:GetComponentButton():SetScale9Grid(x, y, w, h)
  end
end
