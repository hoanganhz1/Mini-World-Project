local AIEditorScriptNode = ClassEx("AIEditorScriptNode")

function AIEditorScriptNode:Init(data)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._parentUiNode = data.parentNode
  self.cfg = data.uiCfg
  self._isCfgNode = data.isCfgNode
  self._touchable = data.touchable ~= false
  self._touchDrage = data.touchDrage ~= false
  self._touchCopy = data.touchCopy
  self._isBlock = true
  self._keyValueData = {}
  self._isInChangeParent = false
  self._isTouching = false
  self._touchBeginPos = nil
  self._isBatchMoving = false
  self.defCfg = nil
  self.commentsInst = nil
end

function AIEditorScriptNode:CreateUI()
  self:RegisterEvent()
  self.uiNode.luaScript = self
end

function AIEditorScriptNode:SetTouchable(flg)
  self._touchable = flg
  self.uiNode:setTouchable(flg)
end

function AIEditorScriptNode:SetDragable(flg)
  self._touchDrage = flg
end

function AIEditorScriptNode:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function AIEditorScriptNode:RegisterTouchBeginUpdate(gPos)
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterTouchBeginUpdate()
      if GetClientInfo():isPC() then
        self:EnterBatchMove()
      else
        GetClientInfo():vibrate(20)
        if self:GetKeyVal(AIDefine.blockFlgKey.varid) then
          self:OpenVarlibMenu(gPos)
          self._isHasTouchBegin = false
        else
          self:OpenMenu(gPos)
        end
      end
    end
  end, 0.1, -1, 0.1, false)
end

function AIEditorScriptNode:RegisterEvent()
  if GetInst("AIEditorFunction"):IsRunMode() then
    return
  end
  self.uiNode:addEventListener(UIEventType_TouchBegin, function(context)
    self._touchBeginPos = nil
    self._isTouching = false
    self._isHasTouchBegin = true
    self._isParam = false
    self._touchIsRight = false
    self._touchtime = os.time()
    if GetInst("AIEditorFunction"):GetMouseIsRightButton(context) then
      self._touchIsRight = true
    end
    if not (not self._touchIsRight or self.isBlock) or not self._touchIsRight and not self:IsCanTouchDrag() then
      if self._touchIsRight then
        return
      end
      if self._isCfgNode then
        return
      end
      if GetInst("AIEditorUIHelper"):GetTouchingBlockID() ~= -1 then
        return
      end
      self._isTouching = true
      self._isParam = true
      GetInst("AIEditorUIHelper"):SetIsClickParam(true)
    elseif (self._touchCopy or self._touchDrage) and GetInst("AIEditorUIHelper"):GetTouchingBlockID() == -1 then
      local pos = context:getInput():getPosition()
      self._touchBeginPos = pos
      self._isTouching = true
      GetInst("AIEditorUIHelper"):TouchingBlockID(self:GetId())
      self._isCanSendMsgFlag = true
      context:captureTouch()
      local nodeAndNotBatchMove = self:IsNode() and not self:IsDecoratorNode() and not GetInst("AIEditorUIHelper"):IsBatchMoveMode()
      if (nodeAndNotBatchMove or not GetClientInfo():isPC()) and (not self._isCfgNode or self:GetKeyVal(AIDefine.blockFlgKey.varid)) then
        self:RegisterTouchBeginUpdate(pos)
      end
    end
  end, 101)
  self.uiNode:addEventListener(UIEventType_TouchMove, function(context)
    local pos = context:getInput():getPosition()
    local touchId = context:getInput():getTouchId()
    local touchModel = GetInst("AIEditorUIHelper"):GetTouchModel()
    if self._touchBeginPos and touchModel == AIDefine.TouchModel.None then
      local xOk, yOk = false, false
      xOk = math.abs(pos.x - self._touchBeginPos.x) > 10
      yOk = 10 < math.abs(pos.y - self._touchBeginPos.y)
      if xOk or yOk then
        self:UnRegisterTouchBeginUpdate()
      end
      if self._touchCopy then
        if yOk then
          self._touchBeginPos = nil
          self._isHasTouchBegin = false
        elseif xOk then
          local touchPos = self.uiNode:globalToLocal(self._touchBeginPos)
          GetInst("AIEditorUIHelper"):SetTouchModel(AIDefine.TouchModel.Drag_Block)
          self._msgHandler:dispatcher(AIDefine.msg.CLICK_EMPTY)
          self._msgHandler:dispatcher(AIDefine.msg.NEW_BLOCK, {
            cfg = self:GetDefCfg(),
            touchPos = touchPos,
            gPos = pos,
            touchId = touchId
          })
          self._touchBeginPos = nil
          self._isHasTouchBegin = false
          context:uncaptureTouch()
        end
      elseif self._touchDrage and (xOk or yOk) then
        GetInst("AIEditorUIHelper"):SetIsHasMove(true)
        GetInst("AIEditorUIHelper"):SetTouchModel(AIDefine.TouchModel.Drag_Block)
        local touchPos = self.uiNode:globalToLocal(self._touchBeginPos)
        self._msgHandler:dispatcher(AIDefine.msg.PICK_UP_BLOCK, {
          touchPos = touchPos,
          gPos = pos,
          luaNode = self,
          touchId = touchId
        })
        self._touchBeginPos = nil
        self._isHasTouchBegin = false
        context:uncaptureTouch()
        if self._isCanSendMsgFlag then
          self._isCanSendMsgFlag = false
          self._msgHandler:dispatcher(AIDefine.msg.CLICK_EMPTY)
        end
      end
    end
  end, 101)
  self.uiNode:addEventListener(UIEventType_TouchEnd, function(context)
    self:UnRegisterTouchBeginUpdate()
    if GetClientInfo():isPC() then
      self:UnRegisterOpenBlockWikiUpdate()
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_BLOCK_WIKI_VIEW)
    end
    if not self._isHasTouchBegin then
      return
    end
    if self._isTouching then
      print("AIEditorScriptNode UIEventType_TouchEnd 1", self:GetId())
    end
    self._isHasTouchBegin = false
    self._touchBeginPos = false
    if self._touchCopy then
      self._msgHandler:dispatcher(AIDefine.msg.CLICK_TEMPLATE_NODE, {
        uiNode = self.uiNode:getParent()
      })
    end
    if self._touchIsRight and self:GetKeyVal(AIDefine.blockFlgKey.ingoreRightClick) then
      return
    end
    if not self._touchIsRight and self._isTouching and not self._touchCopy and not self._isBatchMoving then
      if not (not GetInst("AIEditorUIHelper"):GetIsClickParam() or self._isParam) or GetInst("AIEditorUIHelper"):GetIsHasMove() then
        return
      end
      self:PopUp()
      self:OnClick()
    end
    if self._isBatchMoving then
      self:ExitBatchMove()
    end
    if GetClientInfo():isPC() and self:GetKeyVal(AIDefine.blockFlgKey.varid) and self._touchIsRight then
      self:OpenVarlibMenu(context:getInput():getPosition())
      return
    end
    if self:GetKeyVal(AIDefine.blockFlgKey.isBox) and self.parentNode == nil and self.container == nil and self.owner == nil then
      local param = {}
      param.cfg = self:GetDefCfg()
      param.gPos = self.uiNode:localToGlobal({x = 0, y = 0})
      self._msgHandler:dispatcher(AIDefine.msg.CLICK_TEMPLETE_BOX_BLOCK, param)
      GetInst("AIEditorUIHelper"):ClearClickData()
    elseif self._touchIsRight and self._isTouching then
      self:OpenMenu(context:getInput():getPosition())
    end
  end, 101)
end

function AIEditorScriptNode:UnRegisterOpenBlockWikiUpdate()
  if self.OpenBlockWikiUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.OpenBlockWikiUpdateHandle)
  end
  self.OpenBlockWikiUpdateHandle = nil
end

function AIEditorScriptNode:RegisterOpenBlockWikiUpdate(gPos)
  self:UnRegisterOpenBlockWikiUpdate()
  local dtime = 0
  self.OpenBlockWikiUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterOpenBlockWikiUpdate()
      GetClientInfo():vibrate(20)
      if GetClientInfo():isPC() then
        self._msgHandler:dispatcher(AIDefine.msg.OPEN_BLOCK_WIKI_VIEW, {
          luaBlock = self,
          blockWikiRoot = self.blockWikiRoot
        })
      elseif self:GetKeyVal(AIDefine.blockFlgKey.varid) then
        self:OpenVarlibMenu(gPos)
      end
    end
  end, 0.1, -1, 0.1, false)
end

function AIEditorScriptNode:RegisterRollOverEvent(blockWikiRoot)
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
  self.uiNode:addEventListener(UIEventType_RollOver, function(context)
    local pos = context:getInput():getPosition()
    self:RegisterOpenBlockWikiUpdate(pos)
    self._msgHandler:dispatcher(VisualCodeDef.msg.MOUSE_ROLLOVER_BLOCK, {luaBlock = self})
  end, tag)
  self.uiNode:addEventListener(UIEventType_RollOut, function(context)
    self:UnRegisterOpenBlockWikiUpdate()
    self._msgHandler:dispatcher(VisualCodeDef.msg.MOUSE_ROLLOUT_BLOCK, {luaBlock = self})
  end, tag)
end

function AIEditorScriptNode:IsAIRoot()
  return self.cfg and self.cfg.Type == AIDefine.NodeType.Root
end

function AIEditorScriptNode:IsNode()
  return false
end

function AIEditorScriptNode:IsDecoratorNode()
  return false
end

function AIEditorScriptNode:GetCfg()
  return self.cfg
end

function AIEditorScriptNode:GetUUID()
  return self.cfg.uuid
end

function AIEditorScriptNode:GetId()
  return self.cfg.uuid
end

function AIEditorScriptNode:SetDefCfg(cfg)
  self.defCfg = cfg
end

function AIEditorScriptNode:GetDefCfg(cfg)
  return self.defCfg
end

function AIEditorScriptNode:GetBlockCfgID()
  return self.cfg.ID
end

function AIEditorScriptNode:GetBlockType()
  return self.cfg.BlockType
end

function AIEditorScriptNode:GetMenuType()
  return self.cfg.BlockType
end

function AIEditorScriptNode:SetKeyVal(key, value)
  self._keyValueData[key] = value
end

function AIEditorScriptNode:GetKeyVal(key)
  return self._keyValueData[key]
end

function AIEditorScriptNode:GetNodeHeight()
  return 0
end

function AIEditorScriptNode:IsCanTouchDrag()
  if (self.container or self.owner) and self._isCfgNode then
    return false
  end
  return true
end

function AIEditorScriptNode:RemoveNode()
  GetInst("AIEditorFactory"):RemoveLuaNode(self:GetUUID())
end

function AIEditorScriptNode:SetCommentsInst(inst)
  self.commentsInst = inst
end

function AIEditorScriptNode:GetCommentsInst()
  return self.commentsInst
end

function AIEditorScriptNode:GetUiNode()
  return self.uiNode
end

function AIEditorScriptNode:SetPosition(x, y)
  self.uiNode:setPosition(x, y)
end

function AIEditorScriptNode:ChangeParent(newParent)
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

function AIEditorScriptNode:GetPosition()
  return self.uiNode:getPosition()
end

function AIEditorScriptNode:AddTo(fuiNode)
  if not fuiNode then
    return
  end
  fuiNode:addChild(self.uiNode)
end

function AIEditorScriptNode:GetParent()
  if not self.uiNode then
    return
  end
  return self.uiNode:getParent()
end

function AIEditorScriptNode:SetScale(scaleX, scaleY)
  self.uiNode:setScale(scaleX, scaleY)
end

function AIEditorScriptNode:RemoveFromParent()
  self.uiNode:removeFromParent()
end

function AIEditorScriptNode:localToGlobal(tab)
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

function AIEditorScriptNode:SetWidth(width)
  self.uiNode:setWidth(width)
end

function AIEditorScriptNode:GetWidth()
  return self.uiNode:getSize().width
end

function AIEditorScriptNode:GetHeight()
  return self.uiNode:getSize().height
end

function AIEditorScriptNode:GetSize()
  return self.uiNode:getSize()
end

function AIEditorScriptNode:SetSize(width, height)
  self.uiNode:setSize(width, height)
end

function AIEditorScriptNode:GetTriggerOffsetX()
  return 20
end

function AIEditorScriptNode:GetTriggerWidthHeight()
  return 40, 40
end

function AIEditorScriptNode:OpenVarlibMenu(pos)
  local param = {
    visible = true,
    pos = pos,
    varID = self:GetKeyVal(AIDefine.blockFlgKey.varid),
    luaBlock = self
  }
  if self.wikiSwitch then
    param.blockWikiRoot = self.blockWikiRoot
  end
  self._msgHandler:dispatcher(AIDefine.msg.SHOW_VAR_MENU, param)
end

function AIEditorScriptNode:OpenMenu(pos)
  if GetInst("AIEditorUIHelper"):GetTouchModel() == AIDefine.TouchModel.Canvas_Scale then
    return
  end
  if GetInst("AIEditorUIHelper"):GetTouchSwallow() then
    return
  end
  local param = {
    pos = pos,
    blockId = self:GetUUID(),
    blockType = self:GetBlockType(),
    blockDefId = self.cfg.ID,
    nodeType = self.cfg.Type
  }
  GetInst("AIEditorUIHelper"):SetIsHasMove(true)
  GetInst("AIEditorUIHelper"):SetIsClickParam(false)
  self._msgHandler:dispatcher(AIDefine.msg.SHOW_BLOCK_MENU, param)
end

function AIEditorScriptNode:GetRoot()
  if self.container then
    return self.container:GetRoot()
  elseif self.parentNode then
    return self.parentNode:GetRoot()
  elseif self.owner then
    return self.owner:GetRoot()
  elseif self._modifyNode then
    return self._modifyNode:GetRoot()
  else
    return self
  end
end

function AIEditorScriptNode:GetBlockRect()
  local pos = self:GetPosition()
  local size = self:GetSize()
  local rect = {
    x = pos.x,
    y = pos.y,
    width = size.width,
    height = size.height,
    bom = size.height + pos.y,
    right = size.width + pos.x
  }
  return rect
end

function AIEditorScriptNode:GetBlockCommnetsRect(rect)
  local blocks = {}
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
          tRect.x = math.min(tRect.x, pos.x)
          tRect.y = math.min(tRect.y, pos.y)
          tRect.right = math.max(tRect.right, pos.x)
          tRect.bom = math.max(tRect.bom, pos.y)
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

function AIEditorScriptNode:GetAllBlock(tab)
  if not tab then
    return
  end
  table.insert(tab, self)
  local innerBlocks = self:GetAllInnerBlock()
  for i = 1, #innerBlocks do
    innerBlocks[i]:GetAllBlock(tab)
  end
  if self._childScriptNodes and #self._childScriptNodes > 0 then
    for i = 1, #self._childScriptNodes do
      self._childScriptNodes[i]:GetAllBlock(tab)
    end
  end
end

function AIEditorScriptNode:GetAllInnerBlock()
  local retTab = {}
  local paramNodeList = self.paramNodeList
  if self._contentNode then
    paramNodeList = self._contentNode.paramNodeList
  end
  for i = 1, #paramNodeList do
    for j = 1, #paramNodeList[i] do
      local param = paramNodeList[i][j]
      if param and param.GetInnerBlock then
        local block = param:GetInnerBlock()
        if block then
          table.insert(retTab, block)
        end
      end
    end
  end
  return retTab
end

function AIEditorScriptNode:GetDragTriggerInfo()
  return self.drgeTriggerInfo
end

function AIEditorScriptNode:PrepareTriggerRect()
  self.drgeTriggerInfo = {
    rect = {}
  }
  self.triggerInfo = {}
end

function AIEditorScriptNode:GlobalDrageTriggerRect()
  self.drgeTriggerInfo = self.drgeTriggerInfo or {
    rect = {}
  }
end

function AIEditorScriptNode:SyncStageLayerRect()
end

function AIEditorScriptNode:PickUp()
end

function AIEditorScriptNode:PopUp()
  local rootParent = self:GetRoot():GetParent()
  if rootParent then
    rootParent:childSortingOrderChanged(self:GetRoot().uiNode, 0, 0)
  end
end

function AIEditorScriptNode:SetSelectedParams(value)
end

function AIEditorScriptNode:SetIsSelected(isSelected)
end

function AIEditorScriptNode:OnClick()
  self._msgHandler:dispatcher(AIDefine.msg.CLICK_BLOCK, {block = self})
end

function AIEditorScriptNode:PickUpCmdParam()
end

function AIEditorScriptNode:ClearTempBlock()
end

function AIEditorScriptNode:Refresh()
end

function AIEditorScriptNode:GetDragInputOutPutRect()
end

function AIEditorScriptNode:ShowChildrenLine()
end

function AIEditorScriptNode:MergeWith(luaBlock, dragInfo)
  local dragTriggerInfo = luaBlock:GetDragTriggerInfo()
  local targetTriggerInfo = self.triggerInfo
  if not targetTriggerInfo or not dragTriggerInfo then
    return false
  end
  local dragRect = dragTriggerInfo.rect
  if targetTriggerInfo.contentRect and dragRect.insertRect and luaBlock.GetOutputType and self.GetCheck and luaBlock:GetOutputType() == self:GetCheck() and (self:GetCfg().LeftOrRight ~= 0 or luaBlock:GetCfg().LeftOrRight == self:GetCfg().LeftOrRight) and self:TriggerRectCheck(targetTriggerInfo.contentRect, dragRect.insertRect) then
    if self.CheckSpecialParamsType and not self:CheckSpecialParamsType(luaBlock) then
      return false
    end
    if self.SetIsSelected then
      self:SetIsSelected(true)
    end
    dragInfo.mergeType = AIDefine.merge.Be_param
    dragInfo.targetLuaBlock = self
    dragInfo.ctrlLuaBlock = luaBlock
    return true
  elseif targetTriggerInfo.decoateRect and dragRect.inDecoateRect and self:TriggerRectCheck(targetTriggerInfo.decoateRect, dragRect.inDecoateRect) then
    dragInfo.mergeType = AIDefine.merge.Be_Decorator
    dragInfo.targetLuaBlock = self
    dragInfo.index = 1
    dragInfo.ctrlLuaBlock = luaBlock
    return true
  elseif targetTriggerInfo.nextDecoateRect and dragRect.inDecoateRect and self:TriggerRectCheck(targetTriggerInfo.nextDecoateRect, dragRect.inDecoateRect) then
    dragInfo.mergeType = AIDefine.merge.Be_Decorator
    dragInfo.targetLuaBlock = self
    dragInfo.targetLuaBlock2 = targetTriggerInfo.modifyNode
    dragInfo.index = targetTriggerInfo.myIdx + 1
    dragInfo.ctrlLuaBlock = luaBlock
    return true
  end
end

function AIEditorScriptNode:MergeHold(luaBlock, dragInfo)
  local dragTriggerInfo = luaBlock:GetDragTriggerInfo()
  local targetTriggerInfo = self.triggerInfo
  if not targetTriggerInfo or not dragTriggerInfo then
    dragInfo.mergeType = AIDefine.merge.None
    return false
  end
  local dragRect = dragTriggerInfo.rect
  if dragInfo.mergeType == AIDefine.merge.Be_param then
    if not self:TriggerRectCheck(dragRect.insertRect, targetTriggerInfo.contentRect, 5) then
      dragInfo.mergeType = AIDefine.merge.None
      if dragInfo.targetLuaBlock and dragInfo.targetLuaBlock.SetIsSelected then
        dragInfo.targetLuaBlock:SetIsSelected(false)
      end
      return true
    end
  elseif dragInfo.mergeType == AIDefine.merge.Be_Decorator then
    local rect = targetTriggerInfo.decoateRect or targetTriggerInfo.nextDecoateRect
    if not self:TriggerRectCheck(dragRect.inDecoateRect, rect, 5) then
      dragInfo.mergeType = AIDefine.merge.None
      return true
    end
  end
end

function AIEditorScriptNode:CreateTempBlock(dragInfo)
end

function AIEditorScriptNode:TriggerRectCheck(rect, rect2, offset)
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

function AIEditorScriptNode:GetRootParent()
  if self.owner then
    return self.owner:GetRootParent()
  end
  if self.container then
    return self.container:GetRootParent()
  end
  if self.parentNode then
    return self.parentNode:GetRootParent()
  end
  if self._modifyNode then
    return self._modifyNode:GetRootParent()
  end
  return self
end

function AIEditorScriptNode:AutoRefreshRoot()
  local root = self:GetRootParent()
  if root then
    root:Refresh()
    if root.RefreshUILayout then
      root:RefreshUILayout()
    end
    root:PrepareTriggerRect()
  end
end
