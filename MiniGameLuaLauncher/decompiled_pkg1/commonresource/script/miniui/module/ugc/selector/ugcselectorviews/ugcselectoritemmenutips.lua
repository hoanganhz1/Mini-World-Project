local UGCSelectorItemMenuTips = ClassEx("UGCSelectorItemMenuTips")

function UGCSelectorItemMenuTips:Create(param)
  return ClassList.UGCSelectorItemMenuTips.new(param)
end

function UGCSelectorItemMenuTips:Init(param)
  self._msgHandler = GetInst("UGCSelectorMsgHandler")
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
      msg = UGCSelectorDef.msg.ITEM_MENU_BTN_INSERT_VAR,
      name = GetS(11060),
      iconIdx = 1,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = UGCSelectorDef.msg.ITEM_MENU_BTN_COPY_VAR,
      name = GetS(12559),
      iconIdx = 2,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = UGCSelectorDef.msg.ITEM_MENU_BTN_DELETE_VAR,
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
      msg = UGCSelectorDef.msg.EDIT_BROADCAST_CLICK,
      name = GetS(3952),
      iconIdx = 3,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = UGCSelectorDef.msg.ITEM_MENU_BTN_DELETE_BROADCAST,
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

function UGCSelectorItemMenuTips:OnRefresh()
  self:RegisetEvent()
end

function UGCSelectorItemMenuTips:OnReset()
end

function UGCSelectorItemMenuTips:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function UGCSelectorItemMenuTips:SetTipsType(ty)
  self._tipsType = ty
end

function UGCSelectorItemMenuTips:CreateFuiNode()
  local tipRoot = GComponent:create()
  tipRoot:setPosition(0, 0)
  tipRoot:setName("itemTipsRoot")
  local tipBackground = UIPackage:createObject("ugc_propertiesSelector", "ItemEditMenuTip")
  tipRoot:addChild(tipBackground)
  local content = GComponent:create()
  content:setPosition(0, 0)
  content:setName("itemTipsContent")
  tipRoot:addChild(content)
  self.content = content
  self.background = tipBackground
  self._parentNode:addChild(tipRoot)
  self._fuiNode = tipRoot
  self._fuiNode:SetFrameStrata(FS_MEDIUM)
  self._fuiNode:SetFrameLevel(5)
  self._fuiNode:setVisible(false)
end

function UGCSelectorItemMenuTips:RefreshMenuByType()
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
      child = UIPackage:createObject("ugc_propertiesSelector", "itemEditMenuBtn")
      self.content:addChild(child)
      child:addEventListener(UIEventType_Click, function(context)
        self:MenuClick(child.msg, context)
      end, 100)
    end
    child.msg = msg
    child:setVisible(true)
    child:setPosition(0, posY)
    child:setTitle(value.name)
    child:setTitleColor(value.textColor)
    child:setIcon("ui://ugc_propertiesSelector/itemMenu" .. (value.iconIdx or index))
    posY = posY + 64
  end
  for i = #cfg + 1, childrenNum do
    children[i]:setVisible(false)
  end
  self.background:setHeight(posY + self.padding * 2)
  self.content:setSize(240, posY)
end

function UGCSelectorItemMenuTips:AdjustPos(pos)
  if pos then
    pos = self._fuiNode:getParent():globalToLocal(pos)
    local screenSize = GetInst("UGCSelectorInterface"):GetBaseSize()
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
    self._fuiNode:addEventListener(UIEventType_TouchBegin, function(context)
      context:captureTouch()
      context:stopPropagation()
    end, 100)
    self._fuiNode:addEventListener(UIEventType_TouchEnd, function(context)
      context:stopPropagation()
    end, 100)
  end
end

function UGCSelectorItemMenuTips:MenuClick(msg, context)
  if msg then
    self:SendMenuMsg(msg)
  end
end

function UGCSelectorItemMenuTips:SendMenuMsg(msg)
  local param = {
    blockId = self._blockId,
    gPos = self._touchPos
  }
  self._msgHandler:dispatcher(msg, param)
  self._fuiNode:setVisible(false)
end

function UGCSelectorItemMenuTips:RegisetEvent()
  self._fuiNode:addEventListener(UIEventType_RollOut, function(context)
    context:stopPropagation()
  end, 100)
end

function UGCSelectorItemMenuTips:EventTab()
  local switch = {
    [UGCSelectorDef.msg.SHOW_VAREDIT_ITEMMENU] = function(eventName, param)
      if param then
        self._fuiNode:setVisible(true)
        self:SetTipsType(self.tipsTypeDef.CUSTOM_VAR)
        self:RefreshMenuByType()
        self:AdjustPos(param.pos)
        self._touchPos = param.pos
      end
    end,
    [UGCSelectorDef.msg.SHOW_SELECTOR_BOARDCAST_ITEMMENU] = function(eventName, param)
      if param then
        self._fuiNode:setVisible(true)
        self:SetTipsType(self.tipsTypeDef.SELECTOR_BOARD_CAST)
        self:RefreshMenuByType()
        self:AdjustPos(param.pos)
        self._touchPos = param.pos
      end
    end,
    [UGCSelectorDef.msg.CLOSE_ITEMMENU] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [UGCSelectorDef.msg.AFTER_CLOSE_SELECTOR] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [UGCSelectorDef.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end
  }
  return switch
end
