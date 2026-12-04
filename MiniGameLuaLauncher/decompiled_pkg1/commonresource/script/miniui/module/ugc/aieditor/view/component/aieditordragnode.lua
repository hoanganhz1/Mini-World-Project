local AIEditorDragNode = ClassEx("AIEditorDragNode")

function AIEditorDragNode:Create(param)
  return ClassList.AIEditorDragNode.new(param)
end

function AIEditorDragNode:Init(param)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self._dragLuaNode = nil
  self._dragInfo = {}
  self:CreateFuiNode()
end

function AIEditorDragNode:OnRefresh()
  self:RegisetEvent()
end

function AIEditorDragNode:OnReset()
end

function AIEditorDragNode:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function AIEditorDragNode:CreateFuiNode()
  local touch = GComponent:create()
  touch:setPosition(0, 0)
  touch:setName("topTouchNode")
  local size = GetInst("AIEditorInterface"):GetBaseSize()
  touch:setSize(size.width, size.height)
  touch:addRelation(self._parentNode, Size_RelationType)
  touch:addRelation(self._parentNode, Left_Left_RelationType)
  touch:addRelation(self._parentNode, Top_Top_RelationType)
  touch:setSortingOrder(AIDefine.editor_zorder.topTouch)
  self._parentNode:addChild(touch)
  self._fuiNode = touch
end

function AIEditorDragNode:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function AIEditorDragNode:RegisterTouchBeginUpdate(gPos)
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterTouchBeginUpdate()
      if GetInst("AIEditorUIHelper"):GetTouchSwallow() then
        return
      end
      if GetInst("AIEditorUIHelper"):GetTouchModel() == AIDefine.TouchModel.Canvas_Scale then
        return
      end
      GetClientInfo():vibrate(20)
      self._msgHandler:dispatcher(AIDefine.msg.SHOW_TOP_MENU, {pos = gPos})
    end
  end, 0.1, -1, 0.1, false)
end

function AIEditorDragNode:DragToNewPos(localPos)
  if self._dragLuaNode and math.abs(localPos.y) < 1000000 then
    local pos = self._dragLuaNode:GetPosition()
    local scale = GetInst("AIEditorInterface"):GetScale()
    local dragOffset = {
      x = (localPos.x - self._dragCurrentPos.x) / scale,
      y = (localPos.y - self._dragCurrentPos.y) / scale
    }
    self._dragLuaNode:SetPosition(localPos.x - self._dragCurrentPos.x + pos.x, localPos.y - self._dragCurrentPos.y + pos.y)
    self._dragCurrentPos = localPos
    if self._dragInfo.isBatchMove then
      self._dragLuaNode:OnBatchMove(dragOffset)
      self._msgHandler:dispatcher(AIDefine.msg.REFRESH_ALLNODE_RUNIDX)
    end
  end
end

function AIEditorDragNode:RegisetEvent()
  self._parentNode:addEventListener(UIEventType_TouchBegin, function(context)
    self.isRightClick = false
    if GetInst("AIEditorUIHelper"):GetTouchingBlockID() == -1 then
      context:captureTouch()
      if GetInst("AIEditorFunction"):GetMouseIsRightButton(context) then
        self.isRightClick = true
      elseif not GetClientInfo():isPC() then
        local gPos = context:getInput():getPosition()
        local pos = self._fuiNode:globalToLocal(gPos)
        self.touchBeginPos = pos
        self:RegisterTouchBeginUpdate(gPos)
      end
    end
    context:stopPropagation()
    self._msgHandler:dispatcher(AIDefine.msg.CLICK_BEGIN)
    self._msgHandler:dispatcher(AIDefine.msg.DRAG_BLOCK_TOUCHBIGIN)
  end, 101)
  self._parentNode:addEventListener(UIEventType_TouchMove, function(context)
    local touchId = context:getInput():getTouchId()
    if self._dragLuaNode and self._touchId == touchId then
      local gPos = context:getInput():getPosition()
      local pos = self._fuiNode:globalToLocal(gPos)
      if not self.isMoving and (math.abs(pos.x - self._dragCurrentPos.x) > 4 or 4 < math.abs(pos.y - self._dragCurrentPos.y)) then
        self.isMoving = true
        self:DragToNewPos(pos)
        self._msgHandler:dispatcher(AIDefine.msg.DRAG_BLOCK_MOVING, {
          luaBlock = self._dragLuaNode,
          dragInfo = self._dragInfo,
          gPos = gPos
        })
        self.isMoving = false
      end
      self:UnRegisterTouchBeginUpdate()
    elseif GetInst("AIEditorUIHelper"):GetTouchingBlockID() == -1 and not GetClientInfo():isPC() then
      local newPos = context:getInput():getPosition()
      newPos = self._fuiNode:globalToLocal(newPos)
      local deltaY = math.abs(newPos.y - self.touchBeginPos.y)
      local deltaX = math.abs(newPos.x - self.touchBeginPos.x)
      if 30 < deltaY or 30 < deltaX then
        self:UnRegisterTouchBeginUpdate()
      end
    end
    context:stopPropagation()
  end, 101)
  self._parentNode:addEventListener(UIEventType_TouchEnd, function(context)
    self:UnRegisterTouchBeginUpdate()
    local touchId = context:getInput():getTouchId()
    if self._dragLuaNode and self._touchId == touchId then
      local gPos = context:getInput():getPosition()
      local pos = self._fuiNode:globalToLocal(gPos)
      self:DragToNewPos(pos)
      if not self._dragInfo.mergeType or self._dragInfo.mergeType == AIDefine.merge.None then
        self._msgHandler:dispatcher(AIDefine.msg.DRAG_BLOCK_MOVING, {
          luaBlock = self._dragLuaNode,
          dragInfo = self._dragInfo,
          gPos = gPos
        })
      end
      if self._dragInfo.isBatchMove then
        self._dragInfo.batchMoveInfo = self._dragLuaNode:GetBatchChildrenPos()
        self._dragLuaNode:ExitBatchMove()
      end
      local nodePos = self._dragLuaNode:GetPosition()
      local ret = {
        self._fuiNode:localToGlobal(nodePos)
      }
      self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {tab = ret})
      self._dragInfo.stageLayerPos = ret[1]
      local node = self._dragLuaNode
      local dragInfo = self._dragInfo
      self._dragLuaNode = nil
      self._dragInfo = {}
      self._touchId = nil
      local curModel = GetInst("AIEditorUIHelper"):GetTouchModel()
      if AIDefine.TouchModel.Drag_Block == curModel and not self.isMultTouch then
        GetInst("AIEditorUIHelper"):SetTouchModel(AIDefine.TouchModel.None)
      end
      self._msgHandler:dispatcher(AIDefine.msg.PLACE_BLOCK_DATA, {luaBlock = node, dragInfo = dragInfo})
    end
    GetInst("AIEditorUIHelper"):ClearClickData()
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.reset_touchable)
    self.isMoving = false
    if self.isRightClick then
      self.isRightClick = false
      self._msgHandler:dispatcher(AIDefine.msg.SHOW_TOP_MENU, {
        pos = context:getInput():getPosition()
      })
    end
    self._msgHandler:dispatcher(AIDefine.msg.DRAG_BLOCK_TOUCHEND)
    context:stopPropagation()
  end, 101)
  self._parentNode:addEventListener(UIEventType_MouseWheel, function(context)
    context:stopPropagation()
  end, 101)
  self._parentNode:addEventListener(UIEventType_RightClick, function(context)
    context:stopPropagation()
  end, 101)
end

function AIEditorDragNode:TimerForMove(isStop)
  if isStop then
    if self.moveScheduler then
      GetInst("MiniUIScheduler"):unreg(self.moveScheduler)
      self.moveScheduler = nil
      self.moveFunc = nil
    end
  elseif not self.moveScheduler then
    self.moveScheduler = GetInst("MiniUIScheduler"):regGloabel(function()
      if self.moveFunc then
        self:moveFunc()
        self.moveFunc = nil
      end
    end, 0.02, 10000000, 0, false)
  end
end

function AIEditorDragNode:EventTab()
  local switch = {
    [AIDefine.msg.NEW_BLOCK] = function(eventName, param)
      if param.cfg and param.touchPos and param.gPos then
        param.pos = self._fuiNode:globalToLocal(param.gPos)
        local luaNode = GetInst("AIEditorFactory"):AddNode({
          defCfg = table.clone(param.cfg)
        })
        local scale = GetInst("AIEditorInterface"):GetScale()
        luaNode:AddTo(self._fuiNode)
        luaNode:SetScale(scale, scale)
        luaNode:SetPosition(param.pos.x - param.touchPos.x * scale, param.pos.y - param.touchPos.y * scale)
        self._dragLuaNode = luaNode
        self._dragInfo.isNew = true
        self._touchId = param.touchId
        self._dragCurrentPos = param.pos
        self._dragInfo.baseCfg = param.cfg
        self._msgHandler:dispatcher(AIDefine.msg.set_no_touchable, {
          uuid = luaNode:GetId()
        })
        GetInst("AIEditorUIHelper"):SetDraingStatus(true)
        local eventTab = {
          standby1 = param.cfg.ID,
          standby2 = param.cfg.BlockType
        }
        GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "AddNode", "place", eventTab)
      end
    end,
    [AIDefine.msg.PICK_UP_BLOCK] = function(eventName, param)
      if param.touchPos and param.gPos and param.luaNode then
        print("The drag Node id:", param.luaNode:GetId(), param.luaNode:GetBlockType())
        param.pos = self._fuiNode:globalToLocal(param.gPos)
        local luaNode = param.luaNode
        local scale = GetInst("AIEditorInterface"):GetScale()
        if luaNode.PickUp then
          self._dragInfo.pickInfo = luaNode:PickUpCmdParam()
          local retLuaNode = luaNode:PickUp()
          if retLuaNode then
            self._dragInfo.isNew = true
            self._dragInfo.baseCfg = retLuaNode:GetDefCfg()
          else
            self._dragInfo.isPickUp = true
            retLuaNode = luaNode
            if luaNode:IsNode() and not luaNode:IsDecoratorNode() and GetInst("AIEditorUIHelper"):IsBatchMoveMode() then
              luaNode:EnterBatchMove()
              self._dragInfo.pickInfo = luaNode:PickUpCmdParam()
            end
          end
          if luaNode._isBatchMoving then
            self._dragInfo.isBatchMove = true
          end
          if self._dragInfo.pickInfo and self._dragInfo.pickInfo.mergeType then
            GetInst("AIEditorFunction"):PlayPickUpSound(self._dragInfo.pickInfo.mergeType)
          end
          self._dragInfo.isRoot = luaNode:IsAIRoot()
          retLuaNode:ChangeParent(self._fuiNode)
          retLuaNode:SetScale(scale, scale)
          retLuaNode:SetPosition(param.pos.x - param.touchPos.x * scale, param.pos.y - param.touchPos.y * scale)
          self._touchId = param.touchId
          self._dragLuaNode = retLuaNode
          self._dragCurrentPos = param.pos
          self._msgHandler:dispatcher(AIDefine.msg.set_no_touchable, {
            uuid = retLuaNode:GetId()
          })
          GetInst("AIEditorUIHelper"):SetDraingStatus(true)
          print("AIDefine.msg.PICK_UP_BLOCK ok")
          self._msgHandler:dispatcher(AIDefine.msg.PICK_UP_BLOCK_OK, {
            dragInfo = self._dragInfo
          })
        end
      end
    end
  }
  return switch
end
