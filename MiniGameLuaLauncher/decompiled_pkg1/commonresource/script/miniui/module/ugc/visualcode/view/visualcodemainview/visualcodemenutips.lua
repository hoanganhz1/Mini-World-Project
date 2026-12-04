local VisualCodeMenuTips = ClassEx("VisualCodeMenuTips")

function VisualCodeMenuTips:Create(param)
  return ClassList.VisualCodeMenuTips.new(param)
end

function VisualCodeMenuTips:Init(param)
  self._helper = GetInst("VisualCodeUIHelper")
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._parentNode = param.parent
  self._fuiNode = nil
  self.tipsTypeDef = {
    CANVAS_MANAGE = 1,
    BLOCK_MANAGE = 2,
    CUSTOM_BLOCK_MANAGE = 3,
    BLOCK_COMMENTS_MANAGER = 4,
    GLOBAL_COMMENTS_MANAGER = 5,
    CUSTOM_MESSAGE_MANAGE = 6
  }
  self.descChildKey = "theSplitLine"
  self._hasFlipY = false
  self._tipsType = self.tipsTypeDef.CANVAS_MANAGE
  self._topMenus = {
    {
      msg = VisualCodeDef.msg.MENU_BTN_ARRANGE_WORKSPACE,
      name = 300158,
      iconIdx = 1
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_PASTE_BLOCK,
      name = 300161,
      iconIdx = 2
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_PASTE_COMMENTS,
      name = 300161,
      iconIdx = 2
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_CLEAR_WORKSPACE,
      name = 300160,
      iconIdx = 4
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_COMMENTS_WORKSPACE,
      name = 300159,
      iconIdx = 5
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_BLOCKS_TO_TEMPLATE,
      name = 25217,
      iconIdx = 3
    }
  }
  self._blockMenus = {
    {
      msg = VisualCodeDef.msg.MENU_BTN_COPY_BLOCK,
      name = 300163,
      iconIdx = 3
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_COPY_AND_PASTE_BLOCK,
      name = 300162,
      iconIdx = 2
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_DELETE_BLOCK,
      name = 300166,
      iconIdx = 4
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_COMMENTS_BLOCK,
      name = 300164,
      iconIdx = 5
    },
    {
      msg = VisualCodeDef.msg.SWITCH_BLOCK,
      name = 33146,
      iconIdx = 12
    },
    {
      msg = VisualCodeDef.msg.SHOW_CUSTOM_VIEW,
      name = 3900,
      iconIdx = 6
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_ANSWER_SNAPSHOT,
      name = 300347,
      iconIdx = 14
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_BLOCK_REFS,
      name = 300394,
      iconIdx = 15
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_CTRL_DESC,
      name = 300186,
      iconIdx = 10
    }
  }
  self._customBlockMenus = {
    {
      msg = VisualCodeDef.msg.MENU_BTN_ADD_NUMBER_PARAM,
      name = 300179,
      iconIdx = 7
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_ADD_STRING_PARAM,
      name = 300180,
      iconIdx = 8
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_ADD_DESC_PARAM,
      name = 300181,
      iconIdx = 9
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_DELETE_PARAM,
      name = 300166,
      iconIdx = 4
    }
  }
  self._blockCommentsMenus = {
    {
      msg = VisualCodeDef.msg.MENU_BTN_DELETE_COMMENTS,
      name = 300166,
      iconIdx = 4
    }
  }
  self._globalCommentsMenus = {
    {
      msg = VisualCodeDef.msg.MENU_BTN_COPY_COMMENTS,
      name = 300163,
      iconIdx = 3
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_COPY_AND_PASTE_COMMENTS,
      name = 300162,
      iconIdx = 2
    },
    {
      msg = VisualCodeDef.msg.MENU_BTN_DELETE_COMMENTS,
      name = 300166,
      iconIdx = 4
    }
  }
  self:CreateFuiNode()
end

function VisualCodeMenuTips:OnRefresh()
  self:RegisetEvent()
end

function VisualCodeMenuTips:OnReset()
end

function VisualCodeMenuTips:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function VisualCodeMenuTips:SetTipsType(ty)
  self._tipsType = ty
end

function VisualCodeMenuTips:CreateFuiNode()
  local tipRoot = GComponent:create()
  tipRoot:setPosition(0, 0)
  tipRoot:setName("tipsRoot")
  local tipBackground = UIPackage:createObject("ugc_visualcode", "menuTips")
  tipRoot:addChild(tipBackground)
  local content = GComponent:create()
  content:setPosition(0, 0)
  content:setName("tipsContent")
  tipRoot:addChild(content)
  self.content = content
  self.background = tipBackground
  self._parentNode:addChild(tipRoot)
  self._fuiNode = tipRoot
  self.n1 = tipBackground:getChild("n1")
  self.n0 = tipBackground:getChild("n0")
  self.n2 = tipBackground:getChild("n2")
end

function VisualCodeMenuTips:FilterMenu(hasDelete)
  local tab
  if self._tipsType == self.tipsTypeDef.CANVAS_MANAGE then
    tab = self._topMenus
  elseif self._tipsType == self.tipsTypeDef.BLOCK_MANAGE then
    tab = self._blockMenus
  elseif self._tipsType == self.tipsTypeDef.BLOCK_COMMENTS_MANAGER then
    tab = self._blockCommentsMenus
  elseif self._tipsType == self.tipsTypeDef.GLOBAL_COMMENTS_MANAGER then
    tab = self._globalCommentsMenus
  else
    tab = self._customBlockMenus
  end
  local cfg = table.clone(tab)
  
  local function removeMsg(msg)
    for index, value in ipairs(cfg) do
      if value.msg == msg then
        table.remove(cfg, index)
        break
      end
    end
  end
  
  local function getMsg(msg)
    for index, value in ipairs(cfg) do
      if value.msg == msg then
        return value
      end
    end
  end
  
  if self._tipsType == self.tipsTypeDef.CANVAS_MANAGE then
    local copyInfo = GetInst("VisualCodeUIHelper"):GetCopyInfo()
    if not copyInfo or not copyInfo.blockData then
      removeMsg(VisualCodeDef.msg.MENU_BTN_PASTE_BLOCK)
    end
    if not GetInst("VisualCodeUIHelper"):GetCopyComments() then
      removeMsg(VisualCodeDef.msg.MENU_BTN_PASTE_COMMENTS)
    end
    if not UGCGetInst("UGCRemoteConfig"):GetIsCanUseCreateTemplete() then
      removeMsg(VisualCodeDef.msg.MENU_BTN_BLOCKS_TO_TEMPLATE)
    end
  elseif self._tipsType == self.tipsTypeDef.BLOCK_MANAGE then
    if self._blockType ~= VSBlockType.Function then
      removeMsg(VisualCodeDef.msg.SHOW_CUSTOM_VIEW)
    end
    if self._blockType ~= VSBlockType.Event and self._blockType ~= VSBlockType.Function and self._blockType ~= VSBlockType.TriggerBlock then
      removeMsg(VisualCodeDef.msg.SWITCH_BLOCK)
    else
      local block = GetInst("VisualCodeCreater"):GetLuaNode(self._blockId)
      if block and not block:GetSwitch() then
        local msg = getMsg(VisualCodeDef.msg.SWITCH_BLOCK)
        if msg then
          msg.name = 33147
          msg.iconIdx = 13
        end
      end
    end
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local vcBlock = MainWorkspace:GetBlockById(self._blockId)
    if vcBlock and vcBlock:GetCreateComments() then
      removeMsg(VisualCodeDef.msg.MENU_BTN_COMMENTS_BLOCK)
    end
    if AccountManager:getUin() >= 10000 then
      removeMsg(VisualCodeDef.msg.MENU_BTN_ANSWER_SNAPSHOT)
    end
    if not GetInst("BlockRefsMgr"):HasBlockRefs(self._blockId) then
      removeMsg(VisualCodeDef.msg.MENU_BTN_BLOCK_REFS)
    end
  elseif self._tipsType == self.tipsTypeDef.CUSTOM_BLOCK_MANAGE or self._tipsType == self.tipsTypeDef.CUSTOM_MESSAGE_MANAGE then
    if hasDelete then
      local cfgTmp = {}
      for index, value in ipairs(cfg) do
        if value.msg == VisualCodeDef.msg.MENU_BTN_DELETE_PARAM then
          table.insert(cfgTmp, value)
          break
        end
      end
      cfg = cfgTmp
    else
      removeMsg(VisualCodeDef.msg.MENU_BTN_DELETE_PARAM)
    end
    if self._tipsType == self.tipsTypeDef.CUSTOM_MESSAGE_MANAGE then
      removeMsg(VisualCodeDef.msg.MENU_BTN_ADD_DESC_PARAM)
    end
  end
  return cfg
end

function VisualCodeMenuTips:RefreshMenuByType(hasDelete)
  local cfg = self:FilterMenu(hasDelete)
  local posX, desPos = 16, 0
  local hasBlockDesc = false
  local children = self.content:getChildren()
  local childrenNum = #children
  if 0 < childrenNum and children[childrenNum]:getName() == self.descChildKey then
    children[childrenNum]:removeFromParent()
    childrenNum = childrenNum - 1
  end
  for index, value in ipairs(cfg) do
    local msg = value.msg
    local child
    if index <= childrenNum then
      child = children[index]
    else
      child = UIPackage:createObject("ugc_visualcode", "menuTipsBtn")
      self.content:addChild(child)
      FuiRegEventAutoRecycle(child, UIEventType_Click, cc.handler(self, function(this, context)
        this:MenuClick(child.msg, context, child)
      end))
    end
    if msg == VisualCodeDef.msg.MENU_BTN_CTRL_DESC then
      desPos = posX
      posX = posX + 16
      hasBlockDesc = true
    end
    child.msg = msg
    child:setVisible(true)
    child:setPosition(posX, 0)
    child:setTitle(value.strName or GetS(value.name))
    child:setIcon("ui://ugc_visualcode/menu" .. (value.iconIdx or index))
    posX = posX + 84
  end
  for i = #cfg + 1, childrenNum do
    children[i]:setVisible(false)
  end
  if hasBlockDesc then
    local line = UIPackage:createObject("ugc_visualcode", "line")
    self.content:addChild(line)
    line:setPosition(desPos, 0)
    line:setName(self.descChildKey)
  end
  posX = posX + 16 - 20
  self.background:setWidth(posX)
  self.content:setSize(posX, 72)
  if self._tipsType == self.tipsTypeDef.BLOCK_MANAGE then
    self:CtrlBlockDescWindow()
  end
end

function VisualCodeMenuTips:AdjustPos(pos)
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
      self.background:setScaleY(-1)
      self.background:setPosition(size.width / 2, 0)
      self.content:setPosition(0, 34)
      self._fuiNode:setPosition(setPosX - size.width / 2, pos.y)
    else
      self.background:setScaleY(1)
      self.background:setPosition(size.width / 2, size.height)
      self.content:setPosition(0, 16)
      self._fuiNode:setPosition(setPosX - size.width / 2, pos.y - size.height)
    end
    self.n0:setX(pos.x - setPosX + size.width / 2)
    self.n1:setX(pos.x - setPosX + size.width / 2)
    self.n2:setX(pos.x - setPosX + size.width / 2)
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

function VisualCodeMenuTips:MenuClick(msg, context, obj)
  if msg then
    if msg == VisualCodeDef.msg.MENU_BTN_CLEAR_WORKSPACE then
      local param = {
        text = GetS(300185),
        callBack = function()
          self:SendMenuMsg(msg)
        end
      }
      GetInst("VisualCodeInterface"):OpenConfirmTip(param)
      self._fuiNode:setVisible(false)
      return
    elseif msg == VisualCodeDef.msg.MENU_BTN_DELETE_BLOCK then
      if self._blockType == VSBlockType.Function then
        local info = GetInst("VCFunctionMgr"):GetFuncCallWorkspaceList(self._blockId)
        if info and 0 < #info then
          local param = {
            info = info,
            callBack = function()
              self:SendMenuMsg(msg)
            end
          }
          GetInst("VisualCodeInterface"):OpenUI("deleteFunctionTip", "miniui/miniworld/ugc_visualcode", "deleteFunctionTipAutoGen", param)
          self._fuiNode:setVisible(false)
        else
          local param = {
            text = "\231\161\174\232\174\164\229\136\160\233\153\164\229\135\189\230\149\176?",
            callBack = function()
              self:SendMenuMsg(msg)
            end
          }
          GetInst("VisualCodeInterface"):OpenConfirmTip(param)
          self._fuiNode:setVisible(false)
        end
        return
      else
        GetInst("MiniUIManager"):CloseUI("BlockDescTipAutoGen")
      end
    elseif msg == VisualCodeDef.msg.MENU_BTN_CTRL_DESC then
      self._helper._blockShowDesc = not self._helper._blockShowDesc
      self:CtrlBlockDescWindow()
      return
    elseif msg == VisualCodeDef.msg.MENU_BTN_ANSWER_SNAPSHOT then
      local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
      local vcParam = GetInst("VisualCodeUIHelper"):GetEnterParam()
      GetInst("CodeAnswerMgr"):CreateCodeAnswer({
        actorType = vcParam.actorType,
        actorId = vcParam.actorId,
        workspaceId = MainWorkspace:GetId(),
        blockId = self._blockId,
        name = ""
      })
      self._fuiNode:setVisible(false)
      return
    elseif msg == VisualCodeDef.msg.MENU_BTN_BLOCK_REFS then
      GetInst("BlockRefsMgr"):ShowCtrl(self._blockId)
      self._fuiNode:setVisible(false)
      return
    elseif msg == VisualCodeDef.msg.MENU_BTN_COPY_COMMENTS or msg == VisualCodeDef.msg.MENU_BTN_COPY_AND_PASTE_COMMENTS or msg == VisualCodeDef.msg.MENU_BTN_PASTE_COMMENTS or msg == VisualCodeDef.msg.MENU_BTN_DELETE_COMMENTS then
      self._msgHandler:dispatcher(msg, {
        id = self._commentsId,
        typ = self._commentsType,
        pos = self._touchPos
      })
      self._fuiNode:setVisible(false)
      return
    end
    self:SendMenuMsg(msg)
  end
end

function VisualCodeMenuTips:SendMenuMsg(msg)
  local param = {
    blockId = self._blockId,
    gPos = self._touchPos
  }
  self._msgHandler:dispatcher(msg, param)
  self._fuiNode:setVisible(false)
end

function VisualCodeMenuTips:RegisetEvent()
end

function VisualCodeMenuTips:CtrlBlockDescWindow()
  GetInst("MiniUIManager"):CloseUI("BlockDescTipAutoGen")
  if self._helper._blockShowDesc then
    local param = {
      blockId = self._blockId,
      blockType = self._blockType,
      blockDefId = self._blockDefId
    }
    GetInst("VisualCodeInterface"):OpenUI("BlockDescTip", "miniui/miniworld/ugc_visualcode", "BlockDescTipAutoGen", param)
  else
    GetInst("MiniUIManager"):CloseUI("BlockDescTipAutoGen")
  end
  self:ChangeBlockDescStatus()
end

function VisualCodeMenuTips:ChangeBlockDescStatus()
  local children = self.content:getChildren()
  for _, child in ipairs(children) do
    if child.msg == VisualCodeDef.msg.MENU_BTN_CTRL_DESC then
      child = tolua.cast(child, "miniui.GButton")
      child:setTitle(self._helper._blockShowDesc and GetS(300187) or GetS(300186))
      child:setIcon("ui://ugc_visualcode/menu" .. (self._helper._blockShowDesc and 11 or 10))
      break
    end
  end
end

function VisualCodeMenuTips:Visible(flg)
  self._fuiNode:setVisible(flg)
  if not flg then
    GetInst("MiniUIManager"):CloseUI("BlockDescTipAutoGen")
  end
end

function VisualCodeMenuTips:EventTab()
  local switch = {
    [VisualCodeDef.msg.SHOW_TOP_MENU] = function(eventName, param)
      GetClientInfo():vibrate(20)
      self:Visible(true)
      self:SetTipsType(self.tipsTypeDef.CANVAS_MANAGE)
      self:RefreshMenuByType()
      self:AdjustPos(param.pos)
      self._touchPos = param.pos
    end,
    [VisualCodeDef.msg.SHOW_BLOCK_MENU] = function(eventName, param)
      GetClientInfo():vibrate(20)
      self:Visible(true)
      self._blockId = param.blockId
      self._blockType = param.blockType
      self._blockDefId = param.blockDefId
      self:SetTipsType(self.tipsTypeDef.BLOCK_MANAGE)
      self:RefreshMenuByType()
      self:AdjustPos(param.pos)
      self._touchPos = param.pos
    end,
    [VisualCodeDef.msg.SHOW_CUSTOMBLOCK_MENU] = function(eventName, param)
      if param and param.type then
        if param.type == VisualCodeDef.customType.BLOCK then
          self:Visible(true)
          self:SetTipsType(self.tipsTypeDef.CUSTOM_BLOCK_MANAGE)
          self:RefreshMenuByType(param.hasDelete)
          self:AdjustPos(param.pos)
          self._touchPos = param.pos
        elseif param.type == VisualCodeDef.customType.MESSAGE then
          self:Visible(true)
          self:SetTipsType(self.tipsTypeDef.CUSTOM_MESSAGE_MANAGE)
          self:RefreshMenuByType(param.hasDelete)
          self:AdjustPos(param.pos)
          self._touchPos = param.pos
        end
      end
    end,
    [VisualCodeDef.msg.CLOSE_BLOCK_TEMPLETE_LIST] = function()
      self:Visible(false)
    end,
    [VisualCodeDef.msg.BLOCK_TEMPLETE_LIST_OPEND] = function()
      self:Visible(false)
    end,
    [VisualCodeDef.msg.FORCE_BLOCK] = function()
      self:Visible(false)
    end,
    [VisualCodeDef.msg.CLICK_SWITCH_EVENT_LIST] = function()
      self:Visible(false)
    end,
    [VisualCodeDef.msg.CLOSE_CUSTOMBLOCK_MENU] = function()
      self:Visible(false)
    end,
    [VisualCodeDef.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self:Visible(false)
    end,
    [VisualCodeDef.msg.CLOSE_BLOCK_DESC_WINDOW] = function()
      self._helper._blockShowDesc = false
      self:ChangeBlockDescStatus()
    end,
    [VisualCodeDef.msg.SHOW_COMMENTS_MENU] = function(eventName, param)
      GetClientInfo():vibrate(20)
      self:Visible(true)
      self._commentsId = param.id
      self._commentsType = param.typ
      self._touchPos = param.pos
      if self._commentsType == VisualCodeDef.CommentsType.blockComments then
        self:SetTipsType(self.tipsTypeDef.BLOCK_COMMENTS_MANAGER)
      elseif self._commentsType == VisualCodeDef.CommentsType.globalComments then
        self:SetTipsType(self.tipsTypeDef.GLOBAL_COMMENTS_MANAGER)
      end
      self:RefreshMenuByType()
      self:AdjustPos(param.pos)
    end,
    [VisualCodeDef.msg.CLOSE_COMMENTS_MENU] = function(eventName, param)
      self:Visible(false)
    end
  }
  return switch
end
