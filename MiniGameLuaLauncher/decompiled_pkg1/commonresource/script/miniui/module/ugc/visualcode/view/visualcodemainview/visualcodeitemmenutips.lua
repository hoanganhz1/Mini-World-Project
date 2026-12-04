local VisualCodeItemMenuTips = ClassEx("VisualCodeItemMenuTips")

function VisualCodeItemMenuTips:Create(param)
  return ClassList.VisualCodeItemMenuTips.new(param)
end

function VisualCodeItemMenuTips:Init(param)
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self.padding = 16
  self.tipsTypeDef = {CUSTOM_VAR = 1, SELECTOR_BOARD_CAST = 2}
  self._hasFlipY = false
  self._tipsType = self.tipsTypeDef.CUSTOM_VAR
  self._customVarMenus = {
    {
      msg = VisualCodeDef.msg.ITEM_MENU_BTN_INSERT_VAR,
      name = GetS(11060),
      iconIdx = 1,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = VisualCodeDef.msg.ITEM_MENU_BTN_COPY_VAR,
      name = GetS(12559),
      iconIdx = 2,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = VisualCodeDef.msg.ITEM_MENU_BTN_DELETE_VAR,
      name = GetS(11059),
      iconIdx = 4,
      textColor = {
        r = 237,
        g = 98,
        b = 98
      }
    }
  }
  self._selectorBoardcastMenus = {
    {
      msg = VisualCodeDef.msg.EDIT_BROADCAST_CLICK,
      name = GetS(3952),
      iconIdx = 3,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = VisualCodeDef.msg.ITEM_MENU_BTN_DELETE_BROADCAST,
      name = GetS(11059),
      iconIdx = 4,
      textColor = {
        r = 237,
        g = 98,
        b = 98
      }
    }
  }
  self:CreateFuiNode()
end

function VisualCodeItemMenuTips:OnRefresh()
  self:RegisetEvent()
end

function VisualCodeItemMenuTips:OnReset()
end

function VisualCodeItemMenuTips:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VisualCodeItemMenuTips:SetTipsType(ty)
  self._tipsType = ty
end

function VisualCodeItemMenuTips:CreateFuiNode()
  local tipRoot = GComponent:create()
  tipRoot:setPosition(0, 0)
  tipRoot:setName("itemTipsRoot")
  local tipBackground = UIPackage:createObject("ugc_visualcode", "ItemEditMenuTip")
  tipRoot:addChild(tipBackground)
  local content = GComponent:create()
  content:setPosition(0, 0)
  content:setName("itemTipsContent")
  tipRoot:addChild(content)
  self.content = content
  self.background = tipBackground
  self._parentNode:addChild(tipRoot)
  self._fuiNode = tipRoot
  self._fuiNode:SetFrameLevel(7)
  self._fuiNode:setVisible(false)
end

function VisualCodeItemMenuTips:RefreshMenuByType()
  local tab = self._customVarMenus
  if self._tipsType == self.tipsTypeDef.SELECTOR_BOARD_CAST then
    tab = self._selectorBoardcastMenus
  end
  local cfg = table.clone(tab)
  local posY = 0
  local children = self.content:getChildren()
  local childrenNum = #children
  for index, value in ipairs(cfg) do
    local msg = value.msg
    local child
    if index <= childrenNum then
      child = children[index]
    else
      child = UIPackage:createObject("ugc_visualcode", "itemEditMenuBtn")
      self.content:addChild(child)
      FuiRegEventAutoRecycle(child, UIEventType_Click, cc.handler(self, function(this, context)
        this:MenuClick(child.msg, context)
      end))
    end
    child.msg = msg
    child:setVisible(true)
    child:setPosition(0, posY)
    child:setTitle(value.name)
    child:setTitleColor(value.textColor)
    child:setIcon("ui://ugc_visualcode/itemMenu" .. (value.iconIdx or index))
    posY = posY + 64
  end
  for i = #cfg + 1, childrenNum do
    children[i]:setVisible(false)
  end
  self.background:setHeight(posY + self.padding * 2)
  self.content:setSize(240, posY)
end

function VisualCodeItemMenuTips:AdjustPos(pos)
  if pos then
    pos = self._fuiNode:getParent():globalToLocal(pos)
    local screenSize = GetInst("VisualCodeInterface"):GetBaseSize()
    local size = self.background:getSize()
    local minX, maxX = pos.x - size.width / 2, size.width / 2 + pos.x
    local minY, maxY = pos.y - size.height, pos.y
    local setPosX = pos.x
    if minX < 0 then
      setPosX = size.width / 2
    elseif maxX > screenSize.width then
      setPosX = screenSize.width - size.width / 2
    end
    self._fuiNode:setSize(size.width, 108)
    if minY < 0 then
      self.background:setPosition(0, 34)
      self.content:setPosition(self.padding, 34 + self.padding)
      self._fuiNode:setPosition(setPosX - size.width / 2, pos.y - self.padding)
    else
      self.background:setPosition(0, 16)
      self.content:setPosition(self.padding, 16 + self.padding)
      self._fuiNode:setPosition(setPosX - size.width / 2, pos.y - size.height - self.padding)
    end
    self._fuiNode:setTouchable(true)
    FuiRegEventAutoRecycle(self._fuiNode, UIEventType_TouchBegin, cc.handler(self, function(this, context)
      context:captureTouch()
      context:stopPropagation()
    end), 101)
    FuiRegEventAutoRecycle(self._fuiNode, UIEventType_TouchEnd, cc.handler(self, function(this, context)
      context:stopPropagation()
    end), 101)
  end
end

function VisualCodeItemMenuTips:MenuClick(msg, context)
  if msg then
    self:SendMenuMsg(msg)
  end
end

function VisualCodeItemMenuTips:SendMenuMsg(msg)
  local param = {
    blockId = self._blockId,
    gPos = self._touchPos
  }
  self._msgHandler:dispatcher(msg, param)
  self._fuiNode:setVisible(false)
end

function VisualCodeItemMenuTips:RegisetEvent()
  FuiRegEventAutoRecycle(self._fuiNode, UIEventType_RollOut, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
end

function VisualCodeItemMenuTips:EventTab()
  local switch = {
    [VisualCodeDef.msg.SHOW_VAREDIT_ITEMMENU] = function(eventName, param)
      if param then
        self._fuiNode:setVisible(true)
        self:SetTipsType(self.tipsTypeDef.CUSTOM_VAR)
        self:RefreshMenuByType()
        self:AdjustPos(param.pos)
        self._touchPos = param.pos
      end
    end,
    [VisualCodeDef.msg.SHOW_SELECTOR_BOARDCAST_ITEMMENU] = function(eventName, param)
      if param then
        self._fuiNode:setVisible(true)
        self:SetTipsType(self.tipsTypeDef.SELECTOR_BOARD_CAST)
        self:RefreshMenuByType()
        self:AdjustPos(param.pos)
        self._touchPos = param.pos
      end
    end,
    [VisualCodeDef.msg.CLOSE_ITEMMENU] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [VisualCodeDef.msg.AFTER_CLOSE_SELECTOR] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [VisualCodeDef.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end
  }
  return switch
end
