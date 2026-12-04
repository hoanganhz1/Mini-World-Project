local VisualCodeScriptNode = ClassEx("VisualCodeScriptNode")

function VisualCodeScriptNode:Init(data)
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._parentUiNode = data.parentNode
  self.cfg = data.cfg
  self.id = data.cfg.id or 0
  self.isSelected = false
  self.switchUI = true
  self.isTemplate = data.isTemplate
  self.previewData = data.previewData
  self.isValid = true
  self.commentsInst = nil
end

function VisualCodeScriptNode:GetIsMenuNode()
  return self.id == 0
end

function VisualCodeScriptNode:GetId()
  return self.id
end

function VisualCodeScriptNode:SetId(id)
  self.id = id
end

function VisualCodeScriptNode:GetBlockType()
  if self.cfg then
    return self.cfg.type
  end
end

function VisualCodeScriptNode:GetCfg()
  return self.cfg
end

function VisualCodeScriptNode:GetUiNode()
  return self.uiNode
end

function VisualCodeScriptNode:SetBaseCfg(cfg)
  self.baseCfg = cfg
end

function VisualCodeScriptNode:GetBaseCfg()
  return self.baseCfg
end

function VisualCodeScriptNode:GetTempCfg()
  local size = self:GetSize()
  local cfg = {
    com = self.cfg.com,
    type = self.cfg.type,
    params = {},
    temp = {
      width = size.width,
      height = size.height
    }
  }
  return cfg
end

function VisualCodeScriptNode:GetTempNode()
  return GetInst("VisualCodeCreater"):CreateNodeByParam(nil, self:GetTempCfg(), 1)
end

function VisualCodeScriptNode:Refresh()
end

function VisualCodeScriptNode:OnRefreshBlockRoot()
  if (self.cfg.type == VSBlockType.Event or self.cfg.type == VSBlockType.Function or self.cfg.type == VSBlockType.TriggerBlock) and GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
    local root = self:GetRoot()
    if root then
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      GetInst("VisualCodeArrangeWorkSpace"):RefreshEventBlocksById(root:GetId(), MainWorkspace:GetId())
    end
  end
end

function VisualCodeScriptNode:GetLinkBegin()
  return self
end

function VisualCodeScriptNode:GetRootParent()
  if self.owner then
    return self.owner:GetRootParent()
  end
  if self.container then
    return self.container:GetRootParent()
  end
  if not self.GetLinkBegin then
    return self
  end
  local beginBlock = self:GetLinkBegin()
  if beginBlock.parent then
    return beginBlock.parent:GetRootParent()
  end
  if beginBlock then
    return beginBlock
  end
  return self
end

function VisualCodeScriptNode:GetItemParent()
  if self.owner then
    return self.owner:GetRootParent()
  end
  if self.container then
    return self.container:GetRootParent()
  end
  return self
end

function VisualCodeScriptNode:AutoRefreshRoot()
  local root = self:GetRootParent()
  if root then
    root:RefreshLink()
    root:PrepareTriggerRect()
    local troot = self:GetRoot()
    troot:OnRefreshBlockRoot()
  end
end

function VisualCodeScriptNode:InitUiNode()
  self._keyValueData = {}
  self._isInPool = false
  self._haseInitEvent = false
  self._isInChangeParent = false
  self._touchBeginPos = nil
  self._isTouching = false
  self.uiNode.luaScript = self
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function VisualCodeScriptNode:BaseExit()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VisualCodeScriptNode:onRefresh()
  self:RegisterEvent()
end

function VisualCodeScriptNode:SetKeyVal(key, value)
  local needUpdataRegistEvent = false
  if (key == VisualCodeDef.blockFlgKey.touchCopy or key == VisualCodeDef.blockFlgKey.touchDrag) and self._keyValueData[key] ~= value then
    needUpdataRegistEvent = true
  end
  self._keyValueData[key] = value
  if needUpdataRegistEvent then
    self._haseInitEvent = false
    self:RegisterEvent()
  end
end

function VisualCodeScriptNode:GetKeyVal(key)
  return self._keyValueData[key]
end

function VisualCodeScriptNode:SetPosition(x, y)
  self.uiNode:setPosition(x, y)
end

function VisualCodeScriptNode:SetSize(width, height)
  self.uiNode:setSize(width, height)
end

function VisualCodeScriptNode:GetWidth()
  return self.uiNode:getSize().width
end

function VisualCodeScriptNode:GetHeight()
  return self.uiNode:getSize().height
end

function VisualCodeScriptNode:GetSize()
  return self.uiNode:getSize()
end

function VisualCodeScriptNode:setVisible(visible)
  self.uiNode:setVisible(visible)
end

function VisualCodeScriptNode:SetBgColor(color, strokeColor, isNotConverData)
end

function VisualCodeScriptNode:GetBgColor()
  return self.color, self.colorStroke
end

function VisualCodeScriptNode:GetMenuType()
  if self.cfg then
    return self.cfg.menuType
  end
end

function VisualCodeScriptNode:ChangeParent(newParent)
  if not self.uiNode or not newParent then
    return
  end
  self._isInChangeParent = true
  if self.uiNode:getParent() then
    self.uiNode:retain()
    self.uiNode:removeFromParent()
    newParent:addChild(self.uiNode)
    self.uiNode:release()
  else
    newParent:addChild(self.uiNode)
  end
  self._isInChangeParent = false
end

function VisualCodeScriptNode:AddTo(fuiNode)
  if not fuiNode then
    return
  end
  fuiNode:addChild(self.uiNode)
end

function VisualCodeScriptNode:GetParent()
  if not self.uiNode then
    return
  end
  return self.uiNode:getParent()
end

function VisualCodeScriptNode:GetPosition()
  return self.uiNode:getPosition()
end

function VisualCodeScriptNode:SetScale(scaleX, scaleY)
  self.uiNode:setScale(scaleX, scaleY)
end

function VisualCodeScriptNode:GetScale()
  return self.uiNode:getScale()
end

function VisualCodeScriptNode:RemoveFromParent()
  self.uiNode:removeFromParent()
end

function VisualCodeScriptNode:SetSelectedParams(value)
end

function VisualCodeScriptNode:SetIsSelected(isSelected)
end

function VisualCodeScriptNode:OnClick()
end

function VisualCodeScriptNode:PrepareTriggerRect()
  self.triggerInfo = {}
end

function VisualCodeScriptNode:GlobalDrageTriggerRect()
end

function VisualCodeScriptNode:SetBlockName(name)
  local blockType = self:GetBlockType()
  if blockType == VSBlockType.Event or blockType == VSBlockType.TriggerBlock then
    if self.cfg.extraParam and self.cfg.extraParam[VisualCodeDef.ExtraParamKey.Name] then
      self.cfg.extraParam[VisualCodeDef.ExtraParamKey.Name] = name
    end
  elseif blockType == VSBlockType.Function then
    self.cfg.params[1][1].value = name
  end
end

function VisualCodeScriptNode:GetBlockName()
  local blockType = self:GetBlockType()
  if blockType == VSBlockType.Event or blockType == VSBlockType.Function or blockType == VSBlockType.TriggerBlock then
    local default = blockType == VSBlockType.Event and GetS(13012) or GetS(13001)
    local name = default
    if self.cfg.extraParam and self.cfg.extraParam[VisualCodeDef.ExtraParamKey.Name] then
      name = self.cfg.extraParam[VisualCodeDef.ExtraParamKey.Name]
    end
    if blockType == VSBlockType.Function then
      name = self.cfg.params[1][1].value
    end
    return name
  end
end

function VisualCodeScriptNode:SetBlockNameScale(scale)
  if self.uiNode then
    local blockName = self.uiNode:getChild("blockName")
    if blockName then
      blockName:setScale(1 / scale, 1 / scale)
    end
  end
end

function VisualCodeScriptNode:RefreshBlockName()
  if self.uiNode then
    local blockName = self.uiNode:getChild("blockName")
    if blockName then
      local blockType = self:GetBlockType()
      if blockType == VSBlockType.Event or blockType == VSBlockType.Function or blockType == VSBlockType.TriggerBlock then
        if self.parent == nil then
          blockName:setText(self:GetBlockName())
          blockName:setVisible(true)
          self:SetBlockNameScale(GetInst("VisualCodeInterface"):GetScale())
        else
          blockName:setVisible(false)
        end
      end
    end
  end
end

function VisualCodeScriptNode:RemoveBlockName()
  if self.uiNode then
    local blockName = self.uiNode:getChild("blockName")
    if blockName then
      blockName:removeFromParent()
    end
  end
end

function VisualCodeScriptNode:HideBlockName()
  if self.uiNode then
    local blockName = self.uiNode:getChild("blockName")
    if blockName then
      blockName:setVisible(false)
    end
  end
end

function VisualCodeScriptNode:localToGlobal(tab)
  local function func(tmpTab)
    for key, value in pairs(tmpTab) do
      if type(value) == "table" then
        if value.x and value.y then
          tmpTab[key] = self.uiNode:localToGlobal(value)
        else
          func(value)
        end
      end
    end
  end
  
  self.showRect = table.clone(tab)
  func(tab)
end

function VisualCodeScriptNode:GetDragTriggerInfo()
  return self.drgeTriggerInfo
end

function VisualCodeScriptNode:GetTriggerOffsetX()
  return 20
end

function VisualCodeScriptNode:GetTriggerWidthHeight()
  return 40, 40
end

function VisualCodeScriptNode:TriggerRectCheck(rect, rect2, offset)
  offset = offset or 0
  local pos1 = rect[1]
  local pos2 = rect[2]
  local pos3 = rect2[1]
  local pos4 = rect2[2]
  local minX = math.min(pos1.x, pos3.x)
  local minY = math.min(pos1.y, pos3.y)
  local maxX = math.max(pos2.x, pos4.x)
  local maxY = math.max(pos2.y, pos4.y)
  local allWidth = math.abs(pos1.x - pos2.x) + math.abs(pos3.x - pos4.x) + offset
  local allHeight = math.abs(pos1.y - pos2.y) + math.abs(pos3.y - pos4.y) + offset
  return allHeight >= maxY - minY and allWidth >= maxX - minX
end

function VisualCodeScriptNode:MergeWith(luaBlock, dragInfo)
  local dragTriggerInfo = luaBlock:GetDragTriggerInfo()
  local targetTriggerInfo = self.triggerInfo
  if not targetTriggerInfo or not dragTriggerInfo then
    return false
  end
  local dragRect = dragTriggerInfo.rect
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if targetTriggerInfo.outputRect and dragRect.beginRect and self:TriggerRectCheck(targetTriggerInfo.outputRect, dragRect.beginRect) then
    if MainWorkspace:CanBlockPlugToStack(luaBlock:GetId(), self:GetId()) then
      dragInfo.mergeType = VisualCodeDef.merge.BE_NEXT
      dragInfo.targetLuaBlock = self
      dragInfo.ctrlLuaBlock = luaBlock
      return true
    end
  elseif targetTriggerInfo.inputRect and dragRect.endRect and self:TriggerRectCheck(targetTriggerInfo.inputRect, dragRect.endRect) then
    if MainWorkspace:CanBlockPlugToStack(self:GetId(), dragTriggerInfo.endLuaNode:GetId()) then
      dragInfo.mergeType = VisualCodeDef.merge.BE_PRE
      dragInfo.targetLuaBlock = self
      dragInfo.ctrlLuaBlock = dragTriggerInfo.endLuaNode
      return true
    end
  elseif targetTriggerInfo.contentRect and dragRect.insertRect and MainWorkspace:CanBlockPlugToRow(luaBlock:GetId(), self:GetId()) and self:TriggerRectCheck(targetTriggerInfo.contentRect, dragRect.insertRect) then
    if self.CheckSpecialParamsType and not self:CheckSpecialParamsType(luaBlock) then
      return false
    end
    if self.SetIsSelected then
      self:SetIsSelected(true)
    end
    dragInfo.mergeType = VisualCodeDef.merge.BE_PARAM
    dragInfo.targetLuaBlock = self
    dragInfo.ctrlLuaBlock = luaBlock
    return true
  elseif targetTriggerInfo.inputRect and dragRect.getChildRect and self:TriggerRectCheck(targetTriggerInfo.inputRect, dragRect.getChildRect) then
    if MainWorkspace:CanBlockPlugToStack(self:GetId(), luaBlock:GetId()) then
      dragInfo.mergeType = VisualCodeDef.merge.BE_PARENT
      dragInfo.targetLuaBlock = self
      dragInfo.ctrlLuaBlock = luaBlock
      return true
    end
  elseif targetTriggerInfo.children and dragRect.beginRect then
    for i = 1, #targetTriggerInfo.children do
      if self:TriggerRectCheck(targetTriggerInfo.children[i], dragRect.beginRect) then
        if MainWorkspace:CanBlockPlugToStack(luaBlock:GetId(), self:GetId()) then
          dragInfo.mergeType = VisualCodeDef.merge.BE_CHILD
          dragInfo.extendParam = i
          dragInfo.targetLuaBlock = self
          dragInfo.ctrlLuaBlock = luaBlock
          return true
        end
        break
      end
    end
  end
  if dragTriggerInfo.beginLuaNode == dragTriggerInfo.endLuaNode then
    local blockType = luaBlock:GetBlockType()
    local groupIdx = 0
    local dragRectKey
    if blockType == VSBlockType.Event then
      groupIdx = VisualCodeDef.triggerGroup.event
      dragRectKey = "endRect"
    elseif blockType == VSBlockType.Boolean then
      groupIdx = VisualCodeDef.triggerGroup.condition
      dragRectKey = "insertRect"
    elseif blockType == VSBlockType.Action then
      groupIdx = VisualCodeDef.triggerGroup.action
      dragRectKey = "beginRect"
    end
    if targetTriggerInfo.nextChildRect and dragRectKey and 0 < groupIdx and self:GetBlockType() == luaBlock:GetBlockType() and dragRect[dragRectKey] and self:TriggerRectCheck(targetTriggerInfo.nextChildRect, dragRect[dragRectKey]) then
      local _, childIdx, groupName = self.parent:GetChildIdxByBlockId(self:GetId())
      repeat
        break -- pseudo-goto
      until true
      if MainWorkspace:CanPlugToTrigger(self.parent:GetId(), luaBlock:GetId(), self.parent:GetGroupName(groupIdx)) then
        dragInfo.mergeType = VisualCodeDef.merge.BE_TRIGGER_CHILD
        dragInfo.targetLuaBlock = self
        dragInfo.targetLuaBlockParent = self.parent
        dragInfo.dragRectKey = dragRectKey
        dragInfo.triggerRectKey = "nextChildRect"
        dragInfo.childIdx = childIdx + 1
        dragInfo.groupIdx = groupIdx
        dragInfo.groupName = groupName
        dragInfo.ctrlLuaBlock = luaBlock
        return true
      end
    end
    local targetRect = targetTriggerInfo.triggerChildRect
    if targetRect and dragRectKey and 0 < groupIdx and targetRect[groupIdx] and dragRect[dragRectKey] and self:TriggerRectCheck(targetRect[groupIdx], dragRect[dragRectKey]) then
      repeat
        break -- pseudo-goto
      until true
      if MainWorkspace:CanPlugToTrigger(self:GetId(), luaBlock:GetId(), self:GetGroupName(groupIdx)) then
        dragInfo.mergeType = VisualCodeDef.merge.BE_TRIGGER_CHILD
        dragInfo.targetLuaBlock = self
        dragInfo.targetLuaBlockParent = self.parent
        dragInfo.dragRectKey = dragRectKey
        dragInfo.triggerRectKey = "triggerChildRect"
        dragInfo.childIdx = 1
        dragInfo.groupIdx = groupIdx
        dragInfo.groupName = self:GetGroupName(groupIdx)
        dragInfo.ctrlLuaBlock = luaBlock
        return true
      end
    end
  end
end

function VisualCodeScriptNode:MergeHold(luaBlock, dragInfo)
  local dragTriggerInfo = luaBlock:GetDragTriggerInfo()
  local targetTriggerInfo = self.triggerInfo
  if not targetTriggerInfo or not dragTriggerInfo then
    dragInfo.mergeType = VisualCodeDef.merge.NONE
    return false
  end
  local dragRect = dragTriggerInfo.rect
  if dragInfo.mergeType == VisualCodeDef.merge.BE_NEXT then
    if not self:TriggerRectCheck(dragRect.beginRect, targetTriggerInfo.outputRect, 5) then
      dragInfo.mergeType = VisualCodeDef.merge.NONE
      return true
    end
  elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PRE then
    if not self:TriggerRectCheck(dragRect.endRect, targetTriggerInfo.inputRect, 5) then
      dragInfo.mergeType = VisualCodeDef.merge.NONE
      return true
    end
  elseif dragInfo.mergeType == VisualCodeDef.merge.BE_CHILD then
    if not self:TriggerRectCheck(dragRect.beginRect, targetTriggerInfo.children[dragInfo.extendParam], 5) then
      dragInfo.mergeType = VisualCodeDef.merge.NONE
      return true
    end
  elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PARAM then
    if not self:TriggerRectCheck(dragRect.insertRect, targetTriggerInfo.contentRect, 5) then
      dragInfo.mergeType = VisualCodeDef.merge.NONE
      if dragInfo.targetLuaBlock and dragInfo.targetLuaBlock.SetIsSelected then
        dragInfo.targetLuaBlock:SetIsSelected(false)
      end
      return true
    end
  elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PARENT then
    if not self:TriggerRectCheck(dragRect.getChildRect, targetTriggerInfo.inputRect, 5) then
      dragInfo.mergeType = VisualCodeDef.merge.NONE
      return true
    end
  elseif dragInfo.mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD then
    local targetVal
    if dragInfo.triggerRectKey == "nextChildRect" then
      targetVal = targetTriggerInfo[dragInfo.triggerRectKey]
    else
      targetVal = targetTriggerInfo[dragInfo.triggerRectKey][dragInfo.groupIdx]
    end
    if not self:TriggerRectCheck(dragRect[dragInfo.dragRectKey], targetVal, 5) then
      dragInfo.mergeType = VisualCodeDef.merge.NONE
      return true
    end
  end
end

function VisualCodeScriptNode:CreateTempBlock(dragInfo)
end

function VisualCodeScriptNode:PickUp()
end

function VisualCodeScriptNode:PopUp()
end

function VisualCodeScriptNode:IsCanTouchDrag()
  if (self.container or self.owner) and self:GetKeyVal(VisualCodeDef.blockFlgKey.isTemplete) then
    return false
  end
  return true
end

function VisualCodeScriptNode:PickUpCmdParam()
end

function VisualCodeScriptNode:RemoveNode()
  GetInst("VisualCodeCreater"):RemoveBlock(self:GetId())
end

function VisualCodeScriptNode:IsValid()
  return self.isValid
end

function VisualCodeScriptNode:SetIsValid(isValid)
  self.isValid = isValid
end

function VisualCodeScriptNode:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function VisualCodeScriptNode:RegisterTouchBeginUpdate(gPos)
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterTouchBeginUpdate()
      GetClientInfo():vibrate(20)
      if self.wikiSwitch then
        if not GetClientInfo():isPC() then
          if self:GetKeyVal(VisualCodeDef.blockFlgKey.varid) then
            self:OpenVarlibMenu(gPos)
          else
            self._msgHandler:dispatcher(VisualCodeDef.msg.OPEN_BLOCK_WIKI_VIEW, {
              luaBlock = self,
              blockWikiRoot = self.blockWikiRoot
            })
          end
          self._isHasTouchBegin = false
        end
      elseif self:GetKeyVal(VisualCodeDef.blockFlgKey.varid) then
        self:OpenVarlibMenu(gPos)
        self._isHasTouchBegin = false
      else
        self:OpenMenu(gPos)
      end
    end
  end, 0.1, -1, 0.1, false)
end

function VisualCodeScriptNode:OpenMenu(pos)
  if GetInst("VisualCodeUIHelper"):GetTouchModel() == VisualCodeDef.TouchModel.Canvas_Scale then
    return
  end
  if GetInst("VisualCodeUIHelper"):GetTouchSwallow() then
    return
  end
  local param = {
    pos = pos,
    blockId = self:GetId(),
    blockType = self:GetBlockType(),
    blockDefId = self.cfg.ID
  }
  GetInst("VisualCodeUIHelper"):SetIsHasMove(true)
  GetInst("VisualCodeUIHelper"):SetIsClickParam(false)
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BLOCK_MENU, param)
end

function VisualCodeScriptNode:RegisterEvent()
  if self._haseInitEvent or self.previewData ~= nil then
    return
  end
  local tag = 101
  self.uiNode:setTouchable(false)
  UnFuiRegisterEvent(self.uiNode, UIEventType_TouchBegin, tag)
  UnFuiRegisterEvent(self.uiNode, UIEventType_TouchMove, tag)
  UnFuiRegisterEvent(self.uiNode, UIEventType_TouchEnd, tag)
  if self._keyValueData.touchCopy or self._keyValueData.touchDrag then
    self.uiNode:setTouchable(true)
    FuiRegEventAutoRecycle(self.uiNode, UIEventType_TouchBegin, cc.handler(self, function(this, context)
      this._touchBeginPos = nil
      this._isTouching = false
      this._isHasTouchBegin = true
      this._isParam = false
      this._touchIsRight = false
      this._touchtime = os.time()
      if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
        this._touchIsRight = true
      end
      if not (not this._touchIsRight or this.isBlock) or not this._touchIsRight and not this:IsCanTouchDrag() then
        if this._touchIsRight then
          return
        end
        if this:GetKeyVal(VisualCodeDef.blockFlgKey.isTemplete) then
          return
        end
        if GetInst("VisualCodeUIHelper"):GetTouchingBlockID() ~= -1 then
          return
        end
        this._isTouching = true
        this._isParam = true
        GetInst("VisualCodeUIHelper"):SetIsClickParam(true)
      elseif (this._keyValueData.touchCopy or this._keyValueData.touchDrag) and GetInst("VisualCodeUIHelper"):GetTouchingBlockID() == -1 then
        local pos = context:getInput():getPosition()
        this._touchBeginPos = pos
        this._isTouching = true
        GetInst("VisualCodeUIHelper"):TouchingBlockID(this:GetId())
        this._isCanSendMsgFlag = true
        context:captureTouch()
        if self.wikiSwitch then
          if not GetClientInfo():isPC() then
            this:RegisterTouchBeginUpdate(pos)
          end
        elseif not GetClientInfo():isPC() and (not this:GetKeyVal(VisualCodeDef.blockFlgKey.isTemplete) or this:GetKeyVal(VisualCodeDef.blockFlgKey.varid)) then
          this:RegisterTouchBeginUpdate(pos)
        end
      end
    end), tag)
    FuiRegEventAutoRecycle(self.uiNode, UIEventType_TouchMove, cc.handler(self, function(this, context)
      local pos = context:getInput():getPosition()
      local touchId = context:getInput():getTouchId()
      local touchModel = GetInst("VisualCodeUIHelper"):GetTouchModel()
      if this._touchBeginPos and touchModel == VisualCodeDef.TouchModel.None then
        local xOk, yOk = false, false
        xOk = math.abs(pos.x - this._touchBeginPos.x) > 10
        yOk = 10 < math.abs(pos.y - this._touchBeginPos.y)
        if xOk or yOk then
          this:UnRegisterTouchBeginUpdate()
        end
        if this._keyValueData.touchCopy then
          if yOk then
            this._touchBeginPos = nil
            this._isHasTouchBegin = false
          elseif xOk then
            local touchPos = this.uiNode:globalToLocal(this._touchBeginPos)
            GetInst("VisualCodeUIHelper"):SetTouchModel(VisualCodeDef.TouchModel.Drag_Block)
            this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
            this._msgHandler:dispatcher(VisualCodeDef.msg.NEW_BLOCK, {
              cfg = this:GetBaseCfg(),
              touchPos = touchPos,
              gPos = pos,
              touchId = touchId
            })
            this._touchBeginPos = nil
            this._isHasTouchBegin = false
            context:uncaptureTouch()
          end
        elseif this._keyValueData.touchDrag and (xOk or yOk) then
          GetInst("VisualCodeUIHelper"):SetIsHasMove(true)
          GetInst("VisualCodeUIHelper"):SetTouchModel(VisualCodeDef.TouchModel.Drag_Block)
          local touchPos = this.uiNode:globalToLocal(this._touchBeginPos)
          this._msgHandler:dispatcher(VisualCodeDef.msg.PICK_UP_BLOCK, {
            touchPos = touchPos,
            gPos = pos,
            luaNode = this,
            touchId = touchId
          })
          this._touchBeginPos = nil
          this._isHasTouchBegin = false
          context:uncaptureTouch()
          if this._isCanSendMsgFlag then
            this._isCanSendMsgFlag = false
            this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
          end
        end
      end
    end), tag)
    FuiRegEventAutoRecycle(self.uiNode, UIEventType_TouchEnd, cc.handler(self, function(this, context)
      this:UnRegisterTouchBeginUpdate()
      if GetClientInfo():isPC() then
        this:UnRegisterOpenBlockWikiUpdate()
        this._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
      end
      if not this._isHasTouchBegin then
        return
      end
      this._isHasTouchBegin = false
      this._touchBeginPos = false
      if this._keyValueData.touchCopy then
        this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_TEMPLATE_NODE, {
          uiNode = this.uiNode:getParent()
        })
      end
      if this._touchIsRight and this:GetKeyVal(VisualCodeDef.blockFlgKey.ingoreRightClick) then
        return
      end
      if not this._touchIsRight and this._isTouching and not this._keyValueData.touchCopy then
        if not (not GetInst("VisualCodeUIHelper"):GetIsClickParam() or this._isParam) or GetInst("VisualCodeUIHelper"):GetIsHasMove() then
          return
        end
        this:PopUp()
        this:OnClick()
      end
      if GetInst("VisualCodeInterface"):IsDebugMode() then
        if VisualCodeDebugData then
          local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
          local wsid = mainWorkspace:GetId()
          local vcid = this:GetRootParent():GetId()
          local node = this:GetItemParent()
          local itemid = this:GetItemParent():GetId()
          if node then
            itemid = node.cfg.ID
          end
          local actorid = GetInst("VisualCodeUIHelper"):GetVCActorId()
          VisualCodeDebugData:AddBreakPoint(actorid, wsid, vcid, itemid)
        end
        return
      end
      if GetClientInfo():isPC() and this:GetKeyVal(VisualCodeDef.blockFlgKey.varid) and this._touchIsRight then
        this:OpenVarlibMenu(context:getInput():getPosition())
        return
      end
      if this:GetKeyVal(VisualCodeDef.blockFlgKey.isBox) and this.parentNode == nil and this.container == nil and this.owner == nil then
        local param = {}
        param.cfg = this:GetBaseCfg()
        local isEvent = false
        local blockType = this:GetBlockType()
        if blockType == VSBlockType.Event or blockType == VSBlockType.Function or blockType == VSBlockType.TriggerBlock then
          isEvent = true
        end
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        local topBlocks = MainWorkspace:GetEventTopBlock() or {}
        if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() and isEvent and #topBlocks == 0 then
          param.gPos = VisualCodeDef.GlobalInitPos
        else
          param.gPos = this.uiNode:localToGlobal({x = 0, y = 0})
        end
        this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_TEMPLETE_BOX_BLOCK, param)
        GetInst("VisualCodeUIHelper"):ClearClickData()
      elseif this._touchIsRight and this._isTouching then
        this:OpenMenu(context:getInput():getPosition())
      end
    end), tag)
  end
  self._haseInitEvent = false
end

function VisualCodeScriptNode:UnRegisterOpenBlockWikiUpdate()
  if self.OpenBlockWikiUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.OpenBlockWikiUpdateHandle)
  end
  self.OpenBlockWikiUpdateHandle = nil
end

function VisualCodeScriptNode:RegisterOpenBlockWikiUpdate(gPos)
  self:UnRegisterOpenBlockWikiUpdate()
  local dtime = 0
  self.OpenBlockWikiUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterOpenBlockWikiUpdate()
      GetClientInfo():vibrate(20)
      if GetClientInfo():isPC() then
        self._msgHandler:dispatcher(VisualCodeDef.msg.OPEN_BLOCK_WIKI_VIEW, {
          luaBlock = self,
          blockWikiRoot = self.blockWikiRoot
        })
      elseif self:GetKeyVal(VisualCodeDef.blockFlgKey.varid) then
        self:OpenVarlibMenu(gPos)
      end
    end
  end, 0.1, -1, 0.1, false)
end

function VisualCodeScriptNode:RegisterRollOverEvent(blockWikiRoot)
  if not self.uiNode then
    return
  end
  self.wikiSwitch = true
  self.blockWikiRoot = blockWikiRoot
  if not GetClientInfo():isPC() then
    return
  end
  local tag = 101
  UnFuiRegisterEvent(self.uiNode, UIEventType_RollOver, tag)
  UnFuiRegisterEvent(self.uiNode, UIEventType_RollOut, tag)
  FuiRegEventAutoRecycle(self.uiNode, UIEventType_RollOver, cc.handler(self, function(this, context)
    local pos = context:getInput():getPosition()
    this:RegisterOpenBlockWikiUpdate(pos)
    self._msgHandler:dispatcher(VisualCodeDef.msg.MOUSE_ROLLOVER_BLOCK, {luaBlock = self})
  end), tag)
  FuiRegEventAutoRecycle(self.uiNode, UIEventType_RollOut, cc.handler(self, function(this, context)
    self:UnRegisterOpenBlockWikiUpdate()
    self._msgHandler:dispatcher(VisualCodeDef.msg.MOUSE_ROLLOUT_BLOCK, {luaBlock = self})
  end), tag)
end

function VisualCodeScriptNode:EventTab()
  local switch = {
    [VisualCodeDef.msg.set_no_touchable] = function(eventName, param)
      if param.id ~= self:GetId() and not tolua.isnull(self.uiNode) and self.uiNode.isTouchable then
        self.oldTouchable = self.uiNode:isTouchable()
        if self.oldTouchable then
          self.uiNode:setTouchable(false)
        end
      end
    end,
    [VisualCodeDef.msg.reset_touchable] = function()
      if self.oldTouchable ~= nil and not tolua.isnull(self.uiNode) then
        self.uiNode:setTouchable(self.oldTouchable)
        self.oldTouchable = nil
      end
    end
  }
  return switch
end

function VisualCodeScriptNode:OpenVarlibMenu(pos)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("VarlibPreview")
  if not ctrl then
    GetInst("MiniUIManager"):OpenUI("varlibpreviewFrame", "miniui/miniworld/ugc_visualcode", "VarlibPreviewAutoGen", {})
  end
  local param = {
    visible = true,
    pos = pos,
    varID = self:GetKeyVal(VisualCodeDef.blockFlgKey.varid),
    luaBlock = self
  }
  if self.wikiSwitch then
    param.blockWikiRoot = self.blockWikiRoot
  end
  self._msgHandler:dispatcher(VisualCodeDef.msg.OPEN_VARLIST_MENU, param)
end

function VisualCodeScriptNode:SetCommentsInst(inst)
  self.commentsInst = inst
end

function VisualCodeScriptNode:GetCommentsInst()
  return self.commentsInst
end

function VisualCodeScriptNode:GetBlockRect()
  if not self.GetLinkWidth or not self.GetLinkHeight then
    return {
      x = 0,
      y = 0,
      width = 0,
      height = 0
    }
  end
  local rect = {
    x = 0,
    y = 0,
    right = 0,
    bom = 0
  }
  local w = self:GetLinkWidth()
  local h = self:GetLinkHeight()
  rect.right = w
  rect.bom = h
  local blocks = {}
  self:GetAllBlock(blocks)
  for i = 1, #blocks do
    local comments = blocks[i]:GetCommentsInst()
    if comments then
      local cRect = comments:GetCommentsRect()
      local gPos1 = comments:LocalToGlobal(cRect[1])
      local gPos2 = comments:LocalToGlobal(cRect[2])
      local lPos1 = self.uiNode:globalToLocal(gPos1)
      local lPos2 = self.uiNode:globalToLocal(gPos2)
      
      local function fn(pos, tRect)
        if pos then
          if tRect.x > pos.x then
            tRect.x = pos.x
          end
          if tRect.y > pos.y then
            tRect.y = pos.y
          end
          if tRect.right < pos.x then
            tRect.right = pos.x
          end
          if tRect.bom < pos.y then
            tRect.bom = pos.y
          end
        end
      end
      
      fn(lPos1, rect)
      fn(lPos2, rect)
    end
  end
  return {
    x = rect.x,
    y = rect.y,
    width = rect.right - rect.x,
    height = rect.bom - rect.y
  }
end

function VisualCodeScriptNode:GetAllBlock(tab)
end

function VisualCodeScriptNode:CancelAnimation()
  if self.animHandler then
    GetInst("MiniUIScheduler"):unreg(self.animHandler)
    self.animHandler = nil
  end
  if self.exitkey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self:GetUiNode(), self.exitkey)
    self.exitkey = nil
  end
end

function VisualCodeScriptNode:PlayAnimation()
  self:CancelAnimation()
  local color = UgcDeepCopy(self.color)
  local t = 0.4
  local time = 2
  local colorInv = 50
  local aph = 0
  local inv = colorInv / (t / time / 2 / 0.05)
  self.animHandler = GetInst("MiniUIScheduler"):regGloabel(function()
    aph = aph + inv
    if aph <= 0.001 then
      inv = -inv
      aph = 0
    end
    if aph >= colorInv then
      aph = colorInv
      inv = -inv
    end
    color.g = math.floor(self.color.g - aph)
    color.b = math.floor(self.color.b - aph)
    if self:GetBlockType() == VSBlockType.TriggerBlock then
      self:SetBgColor(color, cc.c3b(255, math.floor(255 - aph), math.floor(255 - aph)))
    else
      self:SetBgColor(color, nil, true)
    end
    t = t - 0.05
    if t <= 0 then
      if self:GetBlockType() == VSBlockType.TriggerBlock then
        self:SetColor()
      else
        self:SetBgColor(self.color, nil, true)
      end
      self:CancelAnimation()
    end
  end, 0.05)
  self.exitkey = GetInst("MiniUIEventDispatcher"):addEventListener(self:GetUiNode(), UIEventType_Exit, cc.handler(self, function(this)
    this:CancelAnimation()
  end), 103)
end
