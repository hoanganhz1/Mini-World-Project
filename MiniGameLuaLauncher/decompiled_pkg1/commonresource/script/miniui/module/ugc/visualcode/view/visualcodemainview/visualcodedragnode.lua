local VisualCodeDragNode = ClassEx("VisualCodeDragNode")

function VisualCodeDragNode:Create(param)
  return ClassList.VisualCodeDragNode.new(param)
end

function VisualCodeDragNode:Init(param)
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self._dragLuaNode = nil
  self._dragInfo = {}
  self:CreateFuiNode()
  self:InitBeginGuide()
end

function VisualCodeDragNode:OnRefresh()
  self:RegisetEvent()
  self.menuTip:OnRefresh()
  self.itemMenuTip:OnRefresh()
  self.centerTips:OnRefresh()
end

function VisualCodeDragNode:OnReset()
  self.menuTip:OnReset()
  self.itemMenuTip:OnReset()
  self.centerTips:OnReset()
end

function VisualCodeDragNode:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self.menuTip:OnRemove()
  self.itemMenuTip:OnRemove()
  self.centerTips:OnRemove()
end

function VisualCodeDragNode:CreateFuiNode()
  local touch = GComponent:create()
  touch:setPosition(0, 0)
  touch:setName("topTouchNode")
  local size = GetInst("VisualCodeInterface"):GetBaseSize()
  touch:setSize(size.width, size.height)
  touch:addRelation(self._parentNode, Size_RelationType)
  touch:addRelation(self._parentNode, Left_Left_RelationType)
  touch:addRelation(self._parentNode, Top_Top_RelationType)
  self._parentNode:addChild(touch)
  local menuTip = ClassList.VisualCodeMenuTips.new({parent = touch})
  self.menuTip = menuTip
  local itemMenuTip = ClassList.VisualCodeItemMenuTips.new({parent = touch})
  self.itemMenuTip = itemMenuTip
  local centerTips = ClassList.VisualCodeCenterInfoTips.new({parent = touch})
  self.centerTips = centerTips
  self._fuiNode = touch
end

function VisualCodeDragNode:InitBeginGuide()
  local size = GetInst("VisualCodeInterface"):GetBaseSize()
  local guideNode = UIPackage:createObject("ugc_visualcode", "beginGuide")
  guideNode:setPosition(size.width / 2, size.height / 2)
  guideNode:addRelation(self._fuiNode, Center_Center_RelationType)
  guideNode:addRelation(self._fuiNode, Middle_Middle_RelationType)
  self._fuiNode:addChild(guideNode)
  FuiRegEventAutoRecycle(guideNode, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    this:GuideNodeClick()
  end))
  guideNode:setVisible(false)
  self.guideNode = guideNode
  self:RefreshActorInfo()
end

function VisualCodeDragNode:GuideNodeClick()
  self._msgHandler:dispatcher(VisualCodeDef.msg.HIDE_BEGIN_GUIDE)
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_CUSTOMBLOCK_MENU)
  if UGCGetInst("UGCRemoteConfig"):GetIsOpenBlockTemplete() then
    self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_BLOCKTEMP_LIST, {isCreateNewGroup = false})
  else
    self._msgHandler:dispatcher(VisualCodeDef.msg.OPEN_BLOCK_TEMPLETE_LIST)
  end
end

function VisualCodeDragNode:RefreshActorInfo()
  if self.guideNode then
    local help = GetInst("VisualCodeUIHelper")
    local name = help:GetActorName()
    local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if mainWorkspace then
      name = name .. "-" .. (mainWorkspace:GetName() or "")
    end
    self.guideNode:getChild("name"):setText(name)
  end
end

function VisualCodeDragNode:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function VisualCodeDragNode:RegisterTouchBeginUpdate(gPos)
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterTouchBeginUpdate()
      if GetInst("VisualCodeUIHelper"):GetTouchSwallow() then
        return
      end
      if GetInst("VisualCodeUIHelper"):GetTouchModel() == VisualCodeDef.TouchModel.Canvas_Scale then
        return
      end
      GetClientInfo():vibrate(20)
      self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_TOP_MENU, {pos = gPos})
    end
  end, 0.1, -1, 0.1, false)
end

function VisualCodeDragNode:TouchBegin(context)
  self.isRightClick = false
  if GetInst("VisualCodeUIHelper"):GetTouchingBlockID() == -1 then
    context:captureTouch()
    if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
      self.isRightClick = true
    elseif not GetClientInfo():isPC() then
      local gPos = context:getInput():getPosition()
      local pos = self._fuiNode:globalToLocal(gPos)
      self.touchBeginPos = pos
      self:RegisterTouchBeginUpdate(gPos)
    end
  end
end

function VisualCodeDragNode:TouchEnd(context)
end

function VisualCodeDragNode:DragToNewPos(localPos)
  if self._dragLuaNode and math.abs(localPos.y) < 1000000 then
    local pos = self._dragLuaNode:GetPosition()
    self._dragLuaNode:SetPosition(localPos.x - self._dragCurrentPos.x + pos.x, localPos.y - self._dragCurrentPos.y + pos.y)
    self._dragCurrentPos = localPos
  end
end

function VisualCodeDragNode:RegisetEvent()
  local tag = 101
  FuiRegEventAutoRecycle(self._parentNode, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    this:TouchBegin(context)
    context:stopPropagation()
    this._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_BEGIN)
  end), tag)
  FuiRegEventAutoRecycle(self._parentNode, UIEventType_TouchMove, cc.handler(self, function(this, context)
    local touchId = context:getInput():getTouchId()
    if this._dragLuaNode and this._touchId == touchId then
      local gPos = context:getInput():getPosition()
      local pos = self._fuiNode:globalToLocal(gPos)
      if not this.isMoving and (math.abs(pos.x - this._dragCurrentPos.x) > 4 or 4 < math.abs(pos.y - this._dragCurrentPos.y)) then
        this.isMoving = true
        this:DragToNewPos(pos)
        this._msgHandler:dispatcher(VisualCodeDef.msg.DRAG_BLOCK_MOVING, {
          luaBlock = this._dragLuaNode,
          dragInfo = this._dragInfo,
          gPos = gPos
        })
        this.isMoving = false
        this._msgHandler:dispatcher(VisualCodeDef.msg.DRAG_BLOCK_TOUCHBIGIN, this._dragLuaNode.id)
      end
      this:UnRegisterTouchBeginUpdate()
    elseif GetInst("VisualCodeUIHelper"):GetTouchingBlockID() == -1 and not GetClientInfo():isPC() then
      local newPos = context:getInput():getPosition()
      newPos = self._fuiNode:globalToLocal(newPos)
      local deltaY = math.abs(newPos.y - this.touchBeginPos.y)
      local deltaX = math.abs(newPos.x - this.touchBeginPos.x)
      if 30 < deltaY or 30 < deltaX then
        this:UnRegisterTouchBeginUpdate()
      end
    end
    context:stopPropagation()
  end), tag)
  FuiRegEventAutoRecycle(self._parentNode, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    this:UnRegisterTouchBeginUpdate()
    local touchId = context:getInput():getTouchId()
    if this._dragLuaNode and this._touchId == touchId then
      local gPos = context:getInput():getPosition()
      local pos = self._fuiNode:globalToLocal(gPos)
      this:DragToNewPos(pos)
      if not this._dragInfo.mergeType or this._dragInfo.mergeType == VisualCodeDef.merge.NONE then
        this._msgHandler:dispatcher(VisualCodeDef.msg.DRAG_BLOCK_MOVING, {
          luaBlock = this._dragLuaNode,
          dragInfo = this._dragInfo,
          gPos = gPos
        })
      end
      local nodePos = this._dragLuaNode:GetPosition()
      local ret = {
        self._fuiNode:localToGlobal(nodePos)
      }
      this._msgHandler:dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {tab = ret})
      this._dragInfo.stageLayerPos = ret[1]
      local node = this._dragLuaNode
      local dragInfo = this._dragInfo
      this._dragLuaNode = nil
      this._dragInfo = {}
      this._touchId = nil
      local curModel = GetInst("VisualCodeUIHelper"):GetTouchModel()
      if VisualCodeDef.TouchModel.Drag_Block == curModel and not self.isMultTouch then
        GetInst("VisualCodeUIHelper"):SetTouchModel(VisualCodeDef.TouchModel.None)
      end
      this._msgHandler:dispatcher(VisualCodeDef.msg.DRAG_BLOCK_TOUCHEND, node.id)
      this._msgHandler:dispatcher(VisualCodeDef.msg.PLACE_BLOCK_DATA, {luaBlock = node, dragInfo = dragInfo})
    end
    GetInst("VisualCodeUIHelper"):ClearClickData()
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.reset_touchable)
    this.isMoving = false
    if this.isRightClick then
      this.isRightClick = false
      this._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_TOP_MENU, {
        pos = context:getInput():getPosition()
      })
    end
    context:stopPropagation()
  end), tag)
  FuiRegEventAutoRecycle(self._parentNode, UIEventType_MouseWheel, cc.handler(self, function(this, context)
    context:stopPropagation()
  end), tag)
  FuiRegEventAutoRecycle(self._parentNode, UIEventType_RightClick, cc.handler(self, function(this, context)
    context:stopPropagation()
  end), tag)
end

function VisualCodeDragNode:EventTab()
  local switch = {
    [VisualCodeDef.msg.NEW_BLOCK] = function(eventName, param)
      if param.cfg and param.touchPos and param.gPos then
        param.pos = self._fuiNode:globalToLocal(param.gPos)
        local blockName = GetInst("VisualCodeUIHelper"):GetNewBlockName(param.cfg.blockType, param.cfg.ID)
        if blockName then
          param.cfg.UISetName = blockName
        end
        local luaNode = GetInst("VisualCodeCreater"):CreateNode(nil, param.cfg)
        local scale = GetInst("VisualCodeInterface"):GetScale()
        luaNode:AddTo(self._fuiNode)
        luaNode:SetScale(scale, scale)
        luaNode:SetPosition(param.pos.x - param.touchPos.x * scale, param.pos.y - param.touchPos.y * scale)
        luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
        self._dragCurrentPos = param.pos
        self._dragLuaNode = luaNode
        self._dragInfo.isNew = true
        self._dragInfo.baseCfg = param.cfg
        self._touchId = param.touchId
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.set_no_touchable, {
          id = luaNode:GetId()
        })
        GetInst("VisualCodeUIHelper"):SetDraingStatus(true)
        GetInst("VisualCodeUIHelper"):ReportAddCodeEvent(param.cfg)
      end
    end,
    [VisualCodeDef.msg.PICK_UP_BLOCK] = function(eventName, param)
      if param.touchPos and param.gPos and param.luaNode then
        print("The drag Node id:", param.luaNode:GetId(), param.luaNode:GetBlockType())
        param.pos = self._fuiNode:globalToLocal(param.gPos)
        local luaNode = param.luaNode
        local scale = GetInst("VisualCodeInterface"):GetScale()
        if luaNode.PickUp then
          self._dragInfo.pickInfo = luaNode:PickUpCmdParam()
          local retLuaNode = luaNode:PickUp()
          if retLuaNode then
            self._dragInfo.isNew = true
            self._dragInfo.baseCfg = retLuaNode:GetBaseCfg()
          else
            self._dragInfo.isPickUp = true
            retLuaNode = luaNode
          end
          if self._dragInfo.pickInfo and self._dragInfo.pickInfo.mergeType then
            self:PlayPickUpSound(self._dragInfo.pickInfo.mergeType)
          end
          retLuaNode:ChangeParent(self._fuiNode)
          retLuaNode:SetScale(scale, scale)
          retLuaNode:SetPosition(param.pos.x - param.touchPos.x * scale, param.pos.y - param.touchPos.y * scale)
          self._dragCurrentPos = param.pos
          self._dragLuaNode = retLuaNode
          self._touchId = param.touchId
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.set_no_touchable, {
            id = retLuaNode:GetId()
          })
          GetInst("VisualCodeUIHelper"):SetDraingStatus(true)
          print("VisualCodeDef.msg.PICK_UP_BLOCK ok")
        end
      end
    end,
    [VisualCodeDef.msg.SHOW_BEGIN_GUIDE] = function(eventName, param)
      if GetInst("VisualCodeArrangeWorkSpace"):IsArrangeMode() then
        return
      end
      if self.guideNode then
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        local commentsArray = MainWorkspace:GetAllComments() or {}
        local flg = next(MainWorkspace:GetBlockDB()) ~= nil or 0 < #commentsArray
        self.guideNode:setVisible(not flg)
      end
    end,
    [VisualCodeDef.msg.HIDE_BEGIN_GUIDE] = function(eventName, param)
      if self.guideNode then
        self.guideNode:setVisible(false)
      end
    end,
    [VisualCodeDef.msg.CHANGE_GUIDE_POS] = function(eventName, param)
      if self.guideNode then
        local fullScreenSize = GetInst("VisualCodeInterface"):GetBaseSize()
        if param.pos2 then
          local width = 720
          self.guideNode:setPosition((fullScreenSize.width - width) / 2 + 160 + 400, fullScreenSize.height / 2)
        elseif param.pos3 then
          local width = 624
          self.guideNode:setPosition((fullScreenSize.width - width) / 2 + 160 + 304, fullScreenSize.height / 2)
        else
          self.guideNode:setPosition(fullScreenSize.width / 2, fullScreenSize.height / 2)
        end
      end
    end,
    [VisualCodeDef.msg.CHANGE_GUIDE_NAME] = function(eventName, param)
      self:RefreshActorInfo()
    end,
    [VisualCodeDef.msg.SCREEN_SIZE_CHANGE] = function(eventName, param)
      self:SetScreenSize()
    end,
    [VisualCodeDef.msg.GUIDE_NODE_CLICK] = function(eventName, param)
      self:GuideNodeClick()
    end
  }
  return switch
end

function VisualCodeDragNode:SetScreenSize()
  threadpool:work(function()
    threadpool:wait(1)
    if GetClientInfo():isPC() and self._fuiNode and not tolua.isnull(self._fuiNode) then
      self._fuiNode:setPosition(0, 0)
    end
  end)
end

function VisualCodeDragNode:PlayPickUpSound(mergeType)
  if mergeType == VisualCodeDef.merge.BE_TRIGGER_CHILD or mergeType == VisualCodeDef.merge.BE_CHILD or mergeType == VisualCodeDef.merge.BE_PARAM or mergeType == VisualCodeDef.merge.BE_NEXT then
    GetMusicManager():PlaySound2D("sounds/misc/code_takeout.ogg", 1)
  end
end
