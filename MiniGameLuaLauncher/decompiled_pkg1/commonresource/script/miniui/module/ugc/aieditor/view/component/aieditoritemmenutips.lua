local AIEditorItemMenuTips = ClassEx("AIEditorItemMenuTips")

function AIEditorItemMenuTips:Create(param)
  return ClassList.AIEditorItemMenuTips.new(param)
end

function AIEditorItemMenuTips:Init(param)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self.padding = 16
  self.tipsTypeDef = {
    CUSTOM_VAR = 1,
    TREE_LIST = 2,
    SELECTOR_BOARD_CAST = 3
  }
  self._hasFlipY = false
  self._tipsType = self.tipsTypeDef.CUSTOM_VAR
  self._customVarMenus = {
    {
      msg = AIDefine.msg.ITEM_MENU_BTN_INSERT_VAR,
      name = GetS(11060),
      iconIdx = 13,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = AIDefine.msg.ITEM_MENU_BTN_COPY_VAR,
      name = GetS(12559),
      iconIdx = 3,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = AIDefine.msg.ITEM_MENU_BTN_DELETE_VAR,
      name = GetS(11059),
      iconIdx = 4,
      textColor = {
        r = 237,
        g = 98,
        b = 98
      }
    }
  }
  self._treeListMenus = {
    {
      msg = AIDefine.msg.RENAME_TREE_PROJECT,
      name = GetS(9400004),
      iconIdx = 6,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = AIDefine.msg.COPY_TREE_PROJECT,
      name = GetS(9400005),
      iconIdx = 3,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = AIDefine.msg.SHOW_PROJECT_DELETE_TIP,
      name = GetS(9400006),
      iconIdx = 4,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = AIDefine.msg.SHOW_PROJECT_BIND_LIST,
      name = GetS(300394),
      iconIdx = 7,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    }
  }
  self._selectorBoardcastMenus = {
    {
      msg = AIDefine.msg.EDIT_BROADCAST_CLICK,
      name = GetS(3952),
      iconIdx = 6,
      textColor = {
        r = 44,
        g = 44,
        b = 44
      }
    },
    {
      msg = AIDefine.msg.ITEM_MENU_BTN_DELETE_BROADCAST,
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

function AIEditorItemMenuTips:OnRefresh()
  self:RegisetEvent()
end

function AIEditorItemMenuTips:OnReset()
end

function AIEditorItemMenuTips:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function AIEditorItemMenuTips:SetTipsType(ty)
  self._tipsType = ty
end

function AIEditorItemMenuTips:CreateFuiNode()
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
  self._fuiNode:setVisible(false)
end

function AIEditorItemMenuTips:FilterMenu(cfg)
  local function removeMsg(msgId)
    for i, v in ipairs(cfg) do
      if v.msg == msgId then
        table.remove(cfg, i)
      end
    end
  end
  
  if self._tipsType == self.tipsTypeDef.TREE_LIST and self.inputParam and self.inputParam.bindNum == 0 then
    removeMsg(AIDefine.msg.SHOW_PROJECT_BIND_LIST)
  end
  return cfg
end

function AIEditorItemMenuTips:RefreshMenuByType()
  local tab = self._customVarMenus
  if self._tipsType == self.tipsTypeDef.TREE_LIST then
    tab = self._treeListMenus
  elseif self._tipsType == self.tipsTypeDef.SELECTOR_BOARD_CAST then
    tab = self._selectorBoardcastMenus
  end
  local cfg = self:FilterMenu(table.clone(tab))
  local posY = 0
  local children = self.content:getChildren()
  local childrenNum = #children
  for index, value in ipairs(cfg) do
    local msg = value.msg
    local child
    if index <= childrenNum then
      child = children[index]
    else
      child = UIPackage:createObject("ugc_aieditor", "itemEditMenuBtn")
      self.content:addChild(child)
      child:addEventListener(UIEventType_Click, function(context)
        self:MenuClick(child.msg, context)
      end, 101)
      child:addEventListener(UIEventType_RollOver, function(context)
        local color = {
          r = 233,
          g = 85,
          b = 59
        }
        child:setTitleColor(color)
        child:getChild("icon"):setColor(color)
      end, 101)
      child:addEventListener(UIEventType_RollOut, function(context)
        child:setTitleColor(value.textColor)
        child:getChild("icon"):setColor(value.textColor)
      end, 101)
    end
    child.msg = msg
    child:setVisible(true)
    child:setPosition(0, posY)
    child:setTitle(value.name)
    child:setTitleColor(value.textColor)
    child:getChild("icon"):setIcon("ui://ugc_aieditor/menu" .. (value.iconIdx or index))
    child:getChild("icon"):setColor(value.textColor)
    posY = posY + 64
  end
  for i = #cfg + 1, childrenNum do
    children[i]:setVisible(false)
  end
  self.background:setHeight(posY + self.padding * 2)
  self.content:setSize(240, posY)
end

function AIEditorItemMenuTips:AdjustPos(pos)
  if pos then
    pos = self._fuiNode:getParent():globalToLocal(pos)
    local screenSize = GetInst("AIEditorInterface"):GetBaseSize()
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
    end, 101)
    self._fuiNode:addEventListener(UIEventType_TouchEnd, function(context)
      context:stopPropagation()
    end, 101)
  end
end

function AIEditorItemMenuTips:MenuClick(msg, context)
  if msg then
    self:SendMenuMsg(msg)
  end
end

function AIEditorItemMenuTips:SendMenuMsg(msg)
  local param = {
    blockId = self._blockId,
    gPos = self._touchPos,
    uuid = self.uuid,
    inputParam = self.inputParam
  }
  self._msgHandler:dispatcher(msg, param)
  self._fuiNode:setVisible(false)
end

function AIEditorItemMenuTips:RegisetEvent()
  self._fuiNode:addEventListener(UIEventType_RollOut, function(context)
    context:stopPropagation()
  end)
end

function AIEditorItemMenuTips:EventTab()
  local switch = {
    [AIDefine.msg.SHOW_VAREDIT_ITEMMENU] = function(eventName, param)
      if param then
        self._fuiNode:setVisible(true)
        self:SetTipsType(self.tipsTypeDef.CUSTOM_VAR)
        self:RefreshMenuByType()
        self:AdjustPos(param.pos)
        self._touchPos = param.pos
      end
    end,
    [AIDefine.msg.SHOW_TREELIST_ITEMMENU] = function(eventName, param)
      if param then
        self.uuid = param.uuid
        self.inputParam = param
        self._fuiNode:setVisible(true)
        self:SetTipsType(self.tipsTypeDef.TREE_LIST)
        self:RefreshMenuByType()
        self:AdjustPos(param.pos)
        self._touchPos = param.pos
      end
    end,
    [AIDefine.msg.SHOW_SELECTOR_BOARDCAST_ITEMMENU] = function(eventName, param)
      if param then
        self._fuiNode:setVisible(true)
        self:SetTipsType(self.tipsTypeDef.SELECTOR_BOARD_CAST)
        self:RefreshMenuByType()
        self:AdjustPos(param.pos)
        self._touchPos = param.pos
      end
    end,
    [AIDefine.msg.CLICK_EMPTY] = function()
      self._fuiNode:setVisible(false)
    end,
    [AIDefine.msg.CLOSE_TREE_LIST] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [AIDefine.msg.CLOSE_ITEMMENU] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [AIDefine.msg.AFTER_CLOSE_SELECTOR] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end,
    [AIDefine.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self._fuiNode:setVisible(false)
    end
  }
  return switch
end
