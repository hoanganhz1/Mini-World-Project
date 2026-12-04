local UGCSelectorDragNode = ClassEx("UGCSelectorDragNode")

function UGCSelectorDragNode:Create(param)
  return ClassList.UGCSelectorDragNode.new(param)
end

function UGCSelectorDragNode:Init(param)
  self._msgHandler = GetInst("UGCSelectorMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self._dragLuaNode = nil
  self._dragInfo = {}
  self:CreateFuiNode()
end

function UGCSelectorDragNode:OnRefresh()
  self:RegisetEvent()
  self.menuTip:OnRefresh()
  self.itemMenuTip:OnRefresh()
  self.centerTips:OnRefresh()
end

function UGCSelectorDragNode:OnReset()
  self.menuTip:OnReset()
  self.itemMenuTip:OnReset()
  self.centerTips:OnReset()
end

function UGCSelectorDragNode:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self.menuTip:OnRemove()
  self.itemMenuTip:OnRemove()
  self.centerTips:OnRemove()
end

function UGCSelectorDragNode:CreateFuiNode()
  local touch = GComponent:create()
  touch:setName("topTouchNode")
  local size = GetInst("UGCSelectorInterface"):GetBaseSize()
  touch:setSize(size.width, size.height)
  local parentSize = self._parentNode:getSize()
  local pos = self._parentNode:getPosition()
  touch:setPosition(parentSize.width - pos.x, -pos.y)
  touch:SetFrameLevel(7000)
  touch:addRelation(self._parentNode, Size_RelationType)
  touch:addRelation(self._parentNode, Left_Left_RelationType)
  touch:addRelation(self._parentNode, Top_Top_RelationType)
  self._parentNode:addChild(touch)
  local menuTip = ClassList.UGCSelectorMenuTips.new({parent = touch})
  self.menuTip = menuTip
  local itemMenuTip = ClassList.UGCSelectorItemMenuTips.new({parent = touch})
  self.itemMenuTip = itemMenuTip
  local centerTips = ClassList.UGCSelectorCenterInfoTips.new({parent = touch})
  self.centerTips = centerTips
  self._fuiNode = touch
end

function UGCSelectorDragNode:InitBeginGuide()
  local size = GetInst("VisualCodeInterface"):GetBaseSize()
  local guideNode = UIPackage:createObject("ugc_visualcode", "beginGuide")
  guideNode:setPosition(size.width / 2, size.height / 2)
  guideNode:addRelation(self._fuiNode, Center_Center_RelationType)
  guideNode:addRelation(self._fuiNode, Middle_Middle_RelationType)
  self._fuiNode:addChild(guideNode)
  guideNode:addEventListener(UIEventType_TouchBegin, function(context)
    this:GuideNodeClick()
  end, 100)
  guideNode:setVisible(false)
  self.guideNode = guideNode
  self:RefreshActorInfo()
end

function UGCSelectorDragNode:GuideNodeClick()
  self._msgHandler:dispatcher(UGCSelectorDef.msg.HIDE_BEGIN_GUIDE)
  self._msgHandler:dispatcher(UGCSelectorDef.msg.CLOSE_CUSTOMBLOCK_MENU)
  if UGCGetInst("UGCRemoteConfig"):GetIsOpenBlockTemplete() then
    self._msgHandler:dispatcher(UGCSelectorDef.msg.SHOW_BLOCKTEMP_LIST, {isCreateNewGroup = false})
  else
    self._msgHandler:dispatcher(UGCSelectorDef.msg.OPEN_BLOCK_TEMPLETE_LIST)
  end
end

function UGCSelectorDragNode:RefreshActorInfo()
  if self.guideNode then
    local help = GetInst("VisualCodeUIHelper")
    local name = help:GetActorName() or ""
    local mainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if mainWorkspace then
      name = name .. "-" .. (mainWorkspace:GetName() or "")
    end
    self.guideNode:getChild("name"):setText(name)
  end
end

function UGCSelectorDragNode:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function UGCSelectorDragNode:RegisterTouchBeginUpdate(gPos)
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterTouchBeginUpdate()
      if GetInst("UGCSelectorUIHelper"):GetTouchSwallow() then
        return
      end
      if GetInst("VisualCodeUIHelper"):GetTouchModel() == UGCSelectorDef.TouchModel.Canvas_Scale then
        return
      end
      GetClientInfo():vibrate(20)
      self._msgHandler:dispatcher(UGCSelectorDef.msg.SHOW_TOP_MENU, {pos = gPos})
    end
  end, 0.1, -1, 0.1, false)
end

function UGCSelectorDragNode:TouchBegin(context)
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

function UGCSelectorDragNode:TouchEnd(context)
end

function UGCSelectorDragNode:DragToNewPos(localPos)
  if self._dragLuaNode and math.abs(localPos.y) < 1000000 then
    local pos = self._dragLuaNode:GetPosition()
    self._dragLuaNode:SetPosition(localPos.x - self._dragCurrentPos.x + pos.x, localPos.y - self._dragCurrentPos.y + pos.y)
    self._dragCurrentPos = localPos
  end
end

function UGCSelectorDragNode:RegisetEvent()
  self._parentNode:addEventListener(UIEventType_MouseWheel, function(context)
    context:stopPropagation()
  end, 100)
end

function UGCSelectorDragNode:EventTab()
  local switch = {
    [UGCSelectorDef.msg.NEW_BLOCK] = function(eventName, param)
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
        luaNode:SetKeyVal(UGCSelectorDef.blockFlgKey.touchDrag, true)
        self._dragCurrentPos = param.pos
        self._dragLuaNode = luaNode
        self._dragInfo.isNew = true
        self._dragInfo.baseCfg = param.cfg
        self._touchId = param.touchId
        GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.set_no_touchable, {
          id = luaNode:GetId()
        })
        GetInst("VisualCodeUIHelper"):SetDraingStatus(true)
        GetInst("VisualCodeUIHelper"):ReportAddCodeEvent(param.cfg)
      end
    end,
    [UGCSelectorDef.msg.PICK_UP_BLOCK] = function(eventName, param)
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
          GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.set_no_touchable, {
            id = retLuaNode:GetId()
          })
          GetInst("VisualCodeUIHelper"):SetDraingStatus(true)
          print("UGCSelectorDef.msg.PICK_UP_BLOCK ok")
        end
      end
    end,
    [UGCSelectorDef.msg.SHOW_BEGIN_GUIDE] = function(eventName, param)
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
    [UGCSelectorDef.msg.HIDE_BEGIN_GUIDE] = function(eventName, param)
      if self.guideNode then
        self.guideNode:setVisible(false)
      end
    end,
    [UGCSelectorDef.msg.CHANGE_GUIDE_POS] = function(eventName, param)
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
    [UGCSelectorDef.msg.CHANGE_GUIDE_NAME] = function(eventName, param)
      self:RefreshActorInfo()
    end,
    [UGCSelectorDef.msg.SCREEN_SIZE_CHANGE] = function(eventName, param)
      self:SetScreenSize()
    end,
    [UGCSelectorDef.msg.GUIDE_NODE_CLICK] = function(eventName, param)
      self:GuideNodeClick()
    end
  }
  return switch
end

function UGCSelectorDragNode:SetScreenSize()
  threadpool:work(function()
    threadpool:wait(1)
    if GetClientInfo():isPC() and self._fuiNode and not tolua.isnull(self._fuiNode) then
      local size = GetInst("UGCSelectorInterface"):GetBaseSize()
      self._fuiNode:setSize(size.width, size.height)
      local parentSize = self._parentNode:getSize()
      local pos = self._parentNode:getPosition()
      self._fuiNode:setPosition(parentSize.width - pos.x, -pos.y)
    end
  end)
end

function UGCSelectorDragNode:PlayPickUpSound(mergeType)
  if mergeType == UGCSelectorDef.merge.BE_TRIGGER_CHILD or mergeType == UGCSelectorDef.merge.BE_CHILD or mergeType == UGCSelectorDef.merge.BE_PARAM or mergeType == UGCSelectorDef.merge.BE_NEXT then
    GetMusicManager():PlaySound2D("sounds/misc/code_takeout.ogg", 1)
  end
end
