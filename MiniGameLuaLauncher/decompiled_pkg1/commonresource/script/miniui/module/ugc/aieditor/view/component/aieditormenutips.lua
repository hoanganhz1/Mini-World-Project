local AIEditorMenuTips = ClassEx("AIEditorMenuTips")

function AIEditorMenuTips:Create(param)
  return ClassList.AIEditorMenuTips.new(param)
end

function AIEditorMenuTips:Init(param)
  self._helper = GetInst("AIEditorUIHelper")
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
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
    CUSTOM_MESSAGE_MANAGE = 6,
    CUSTOM_VATRLIB = 7,
    UNLINK_LINE = 8
  }
  self.descChildKey = "theSplitLine"
  self._hasFlipY = false
  self._tipsType = self.tipsTypeDef.CANVAS_MANAGE
  self._topMenus = {
    {
      msg = AIDefine.msg.MENU_BTN_PASTE_BLOCK,
      name = 300161,
      iconIdx = 9
    },
    {
      msg = AIDefine.msg.MENU_BTN_CLEAR_WORKSPACE,
      name = 300160,
      iconIdx = 4
    },
    {
      msg = AIDefine.msg.MENU_BTN_COMMENTS_WORKSPACE,
      name = 300159,
      iconIdx = 5
    }
  }
  self._blockMenus = {
    {
      msg = AIDefine.msg.MENU_BTN_COPY_NODE,
      name = 9400100,
      iconIdx = 3
    },
    {
      msg = AIDefine.msg.MENU_BTN_COPY_NODE_AND_CHILD,
      name = 9400101,
      iconIdx = 9
    },
    {
      msg = AIDefine.msg.MENU_BTN_UNLINK_NODE,
      name = 9400102,
      iconIdx = 8
    },
    {
      msg = AIDefine.msg.MENU_BTN_DELETE_NODE,
      name = 9400103,
      iconIdx = 4
    },
    {
      msg = AIDefine.msg.MENU_BTN_DELETE_NODE_AND_CHILD,
      name = 9400104,
      iconIdx = 4
    },
    {
      msg = AIDefine.msg.MENU_BTN_COMMENTS_BLOCK,
      name = 9400105,
      iconIdx = 5
    },
    {
      msg = AIDefine.msg.MENU_BTN_CTRL_DESC,
      name = 300186,
      iconIdx = 10
    }
  }
  self._lineMenus = {
    {
      msg = AIDefine.msg.MENU_BTN_UNLINK_LINE,
      name = 9400102,
      iconIdx = 8
    }
  }
  self._customBlockMenus = {
    {
      msg = AIDefine.msg.MENU_BTN_ADD_NUMBER_PARAM,
      name = 300179,
      iconIdx = 10
    },
    {
      msg = AIDefine.msg.MENU_BTN_ADD_STRING_PARAM,
      name = 300180,
      iconIdx = 11
    },
    {
      msg = AIDefine.msg.MENU_BTN_ADD_DESC_PARAM,
      name = 300181,
      iconIdx = 9
    },
    {
      msg = AIDefine.msg.MENU_BTN_DELETE_PARAM,
      name = 300166,
      iconIdx = 4
    }
  }
  self._blockCommentsMenus = {
    {
      msg = AIDefine.msg.MENU_BTN_DELETE_COMMENTS,
      name = 300166,
      iconIdx = 4
    }
  }
  self._globalCommentsMenus = {
    {
      msg = AIDefine.msg.MENU_BTN_COPY_COMMENTS,
      name = 300163,
      iconIdx = 3
    },
    {
      msg = AIDefine.msg.MENU_BTN_COPY_AND_PASTE_COMMENTS,
      name = 300162,
      iconIdx = 2
    },
    {
      msg = AIDefine.msg.MENU_BTN_DELETE_COMMENTS,
      name = 300166,
      iconIdx = 4
    }
  }
  self._varEditmenus = {
    {
      msg = AIDefine.msg.SHOW_CUSTOM_VIEW,
      name = "",
      iconIdx = 6
    },
    {
      msg = AIDefine.msg.SHOW_CUSTOMVAR_Detail,
      name = "",
      iconIdx = 2
    },
    {
      msg = AIDefine.msg.DELETE_CUSTOM_VAR,
      name = "",
      iconIdx = 4
    },
    {
      msg = AIDefine.msg.SHOW_VAR_REQ,
      name = "",
      iconIdx = 5
    }
  }
  self:CreateFuiNode()
end

function AIEditorMenuTips:OnRefresh()
  self:RegisetEvent()
end

function AIEditorMenuTips:OnReset()
end

function AIEditorMenuTips:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
end

function AIEditorMenuTips:SetTipsType(ty)
  self._tipsType = ty
end

function AIEditorMenuTips:CreateFuiNode()
  local tipRoot = GComponent:create()
  tipRoot:setPosition(0, 0)
  tipRoot:setName("tipsRoot")
  local tipBackground = UIPackage:createObject("ugc_aieditor", "menuTips")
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

function AIEditorMenuTips:FilterMenu(hasDelete)
  local tab
  if self._tipsType == self.tipsTypeDef.CANVAS_MANAGE then
    tab = self._topMenus
  elseif self._tipsType == self.tipsTypeDef.BLOCK_MANAGE then
    tab = self._blockMenus
  elseif self._tipsType == self.tipsTypeDef.BLOCK_COMMENTS_MANAGER then
    tab = self._blockCommentsMenus
  elseif self._tipsType == self.tipsTypeDef.GLOBAL_COMMENTS_MANAGER then
    tab = self._globalCommentsMenus
  elseif self._tipsType == self.tipsTypeDef.CUSTOM_VATRLIB then
    tab = self._varEditmenus
  elseif self._tipsType == self.tipsTypeDef.UNLINK_LINE then
    tab = self._lineMenus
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
    local copyInfo = GetInst("AIEditorUIHelper"):GetCopyInfo()
    if not copyInfo or not copyInfo.blockData then
      removeMsg(AIDefine.msg.MENU_BTN_PASTE_BLOCK)
    end
    if not GetInst("AIEditorUIHelper"):GetCopyComments() then
      removeMsg(AIDefine.msg.MENU_BTN_PASTE_COMMENTS)
    end
  elseif self._tipsType == self.tipsTypeDef.BLOCK_MANAGE then
    local project = GetInst("AIProjectManager"):GetCurProject()
    local vcBlock = project:FindNodeFast(self._blockId)
    if vcBlock and vcBlock:GetCreateComments() then
      removeMsg(AIDefine.msg.MENU_BTN_COMMENTS_BLOCK)
    end
    if self._blockType == AIDefine.AIBlockType.Value or self._blockType == AIDefine.AIBlockType.Variable then
      removeMsg(AIDefine.msg.MENU_BTN_COPY_NODE_AND_CHILD)
      removeMsg(AIDefine.msg.MENU_BTN_UNLINK_NODE)
      removeMsg(AIDefine.msg.MENU_BTN_DELETE_NODE_AND_CHILD)
    elseif self._nodeType == AIDefine.NodeType.Root then
      removeMsg(AIDefine.msg.MENU_BTN_COPY_NODE)
      removeMsg(AIDefine.msg.MENU_BTN_COPY_NODE_AND_CHILD)
      removeMsg(AIDefine.msg.MENU_BTN_DELETE_NODE)
      removeMsg(AIDefine.msg.MENU_BTN_UNLINK_NODE)
      removeMsg(AIDefine.msg.MENU_BTN_DELETE_NODE_AND_CHILD)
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

function AIEditorMenuTips:RefreshMenuByType(hasDelete)
  local cfg = self:FilterMenu(hasDelete)
  if #cfg == 0 then
    self:Visible(false)
  end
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
      child = UIPackage:createObject("ugc_aieditor", "menuTipsBtn")
      self.content:addChild(child)
      child:addEventListener(UIEventType_Click, function(context)
        self:MenuClick(child.msg, context, child)
      end, 101)
    end
    if msg == AIDefine.msg.MENU_BTN_CTRL_DESC then
      desPos = posX
      posX = posX + 16
      hasBlockDesc = true
    end
    child.msg = msg
    child:setVisible(true)
    child:setPosition(posX, 0)
    local strs = ""
    if value.name and value.name ~= "" then
      strs = GetS(value.name)
    end
    child:setTitle(strs)
    child:setIcon("ui://ugc_aieditor/menu" .. (value.iconIdx or index))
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
  self.background:setSize(posX, self._tipsType == self.tipsTypeDef.CUSTOM_VATRLIB and 80 or 108)
  self.content:setSize(posX, 72)
  if self._tipsType == self.tipsTypeDef.BLOCK_MANAGE then
    self:CtrlBlockDescWindow()
  end
end

function AIEditorMenuTips:AdjustPos(pos)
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
    self._fuiNode:addEventListener(UIEventType_TouchBegin, function(context)
      context:captureTouch()
      context:stopPropagation()
    end, 101)
    self._fuiNode:addEventListener(UIEventType_TouchEnd, function(context)
      context:stopPropagation()
    end, 101)
  end
end

function AIEditorMenuTips:MenuClick(msg, context, obj)
  if msg then
    if msg == AIDefine.msg.MENU_BTN_CLEAR_WORKSPACE then
      local param = {
        text = GetS(300185),
        callBack = function()
          self:SendMenuMsg(msg)
        end
      }
      GetInst("VisualCodeInterface"):OpenConfirmTip(param)
      self._fuiNode:setVisible(false)
      return
    elseif msg == AIDefine.msg.MENU_BTN_DELETE_BLOCK then
      GetInst("MiniUIManager"):CloseUI("AIDescTipAutoGen")
    elseif msg == AIDefine.msg.MENU_BTN_CTRL_DESC then
      self._helper._blockShowDesc = not self._helper._blockShowDesc
      self:CtrlBlockDescWindow()
      return
    elseif msg == VisualCodeDef.msg.MENU_BTN_COPY_COMMENTS or msg == VisualCodeDef.msg.MENU_BTN_COPY_AND_PASTE_COMMENTS or msg == VisualCodeDef.msg.MENU_BTN_PASTE_COMMENTS or msg == VisualCodeDef.msg.MENU_BTN_DELETE_COMMENTS then
      self._msgHandler:dispatcher(msg, {
        id = self._commentsId,
        typ = self._commentsType,
        pos = self._touchPos
      })
      self._fuiNode:setVisible(false)
      return
    elseif msg == AIDefine.msg.SHOW_CUSTOM_VIEW then
      local param = {
        type = AIDefine.customType.VAR,
        allowChangeType = false,
        isEdit = true,
        id = self.m_param.varID,
        iscloud = false,
        scope = type(self.m_param.varID) == "string" and AIDefine.AIVarlibType.BlackBorad or AIDefine.AIVarlibType.GameVarlib
      }
      local project = GetInst("AIProjectManager"):GetCurProject()
      local aivardef
      if project then
        aivardef = project:GetVariableByUUid(self.m_param.varID)
        if aivardef then
          local cfg = GetInst("AIEditorFactory"):GetVarEditCfg(aivardef.Type)
          if cfg then
            param.name = aivardef.name
            param.def = aivardef.defaultval
            param.varType = cfg.ID
          end
        else
          aivardef = GetInst("AIEditorSelectorVarlibData"):GetVarlibDef(self.m_param.varID)
          if aivardef then
            param.name = aivardef.name
            param.def = aivardef.def
            param.varType = GetInst("AIEditorSelectorVarlibData"):GetVarEditIndex(aivardef.checktype)
          end
        end
      end
      if param.name then
        self._msgHandler:dispatcher(AIDefine.msg.SHOW_CUSTOM_VIEW, param)
      end
      self._fuiNode:setVisible(false)
      return
    elseif msg == AIDefine.msg.SHOW_CUSTOMVAR_Detail then
      local param = {
        visible = true,
        varID = self.m_param.varID
      }
      self._msgHandler:dispatcher(AIDefine.msg.SHOW_CUSTOMVAR_Detail, param)
      self._fuiNode:setVisible(false)
      return
    elseif msg == AIDefine.msg.DELETE_CUSTOM_VAR then
      self._fuiNode:setVisible(false)
      local cfgdef = GetInst("AIEditorFactory"):GetVarlibDef(self.m_param.varID)
      if cfgdef then
        local project = GetInst("AIProjectManager"):GetCurProject()
        local paramid = GetInst("AIEditorFactory"):GetVarParamID(cfgdef.checktype)
        local itemqute = project:FindVarQuote(paramid, cfgdef.id)
        local param = {
          varID = cfgdef.id,
          paramID = paramid,
          itemref = itemqute
        }
        self._msgHandler:dispatcher(AIDefine.msg.SHOW_VAR_DELETE_TIP, {
          itemref = itemqute,
          name = cfgdef.name,
          callback = function()
            if type(cfgdef.id) == "string" then
              project:DeleteVariable(param.paramID, param.varID)
            else
              local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
              if SSLibVar and SSLibVar:DelVar(param.varID) then
                local wid = CurWorld:getOWID()
                SSLibVar:Save(wid)
              end
            end
            self._msgHandler:dispatcher(AIDefine.msg.DELETE_CUSTOM_VAR, param)
          end
        })
      end
      return
    elseif msg == AIDefine.msg.SHOW_VAR_REQ then
      self._msgHandler:dispatcher(AIDefine.msg.OPEN_BLOCK_WIKI_VIEW, {
        luaBlock = self.m_param.luaBlock,
        blockWikiRoot = self.m_param.blockWikiRoot
      })
      self._fuiNode:setVisible(false)
      return
    end
    self:SendMenuMsg(msg)
  end
end

function AIEditorMenuTips:SendMenuMsg(msg)
  local param = {
    blockId = self._blockId,
    gPos = self._touchPos,
    uuid = self._blockId,
    isInput = self._isInput
  }
  self._msgHandler:dispatcher(msg, param)
  self._fuiNode:setVisible(false)
end

function AIEditorMenuTips:RegisetEvent()
end

function AIEditorMenuTips:CtrlBlockDescWindow()
  GetInst("MiniUIManager"):CloseUI("AIDescTipAutoGen")
  if self._helper._blockShowDesc then
    local param = {
      blockId = self._blockId,
      blockType = self._blockType,
      blockDefId = self._blockDefId
    }
    GetInst("VisualCodeInterface"):OpenUI("BlockDescTip", "miniui/miniworld/ugc_visualcode", "AIDescTipAutoGen", param)
  else
    GetInst("MiniUIManager"):CloseUI("AIDescTipAutoGen")
  end
  self:ChangeBlockDescStatus()
end

function AIEditorMenuTips:ChangeBlockDescStatus()
  local children = self.content:getChildren()
  for _, child in ipairs(children) do
    if child.msg == AIDefine.msg.MENU_BTN_CTRL_DESC then
      child = tolua.cast(child, "miniui.GButton")
      child:setTitle(self._helper._blockShowDesc and GetS(300187) or GetS(300186))
      child:setIcon("ui://ugc_visualcode/menu" .. (self._helper._blockShowDesc and 11 or 10))
      break
    end
  end
end

function AIEditorMenuTips:Visible(flg)
  self._fuiNode:setVisible(flg)
  if not flg then
    GetInst("MiniUIManager"):CloseUI("AIDescTipAutoGen")
  end
end

function AIEditorMenuTips:EventTab()
  local switch = {
    [AIDefine.msg.SHOW_TOP_MENU] = function(eventName, param)
      GetClientInfo():vibrate(20)
      self:Visible(true)
      self:SetTipsType(self.tipsTypeDef.CANVAS_MANAGE)
      self:RefreshMenuByType()
      self:AdjustPos(param.pos)
      self._touchPos = param.pos
    end,
    [AIDefine.msg.SHOW_BLOCK_MENU] = function(eventName, param)
      GetClientInfo():vibrate(20)
      self:Visible(true)
      self._blockId = param.blockId
      self._blockType = param.blockType
      self._blockDefId = param.blockDefId
      self._nodeType = param.nodeType
      self:SetTipsType(self.tipsTypeDef.BLOCK_MANAGE)
      self:RefreshMenuByType()
      self:AdjustPos(param.pos)
      self._touchPos = param.pos
    end,
    [AIDefine.msg.SHOW_CUSTOMBLOCK_MENU] = function(eventName, param)
      if param and param.type then
        if param.type == AIDefine.customType.VAR then
          self:Visible(true)
          self:SetTipsType(self.tipsTypeDef.CUSTOM_BLOCK_MANAGE)
          self:RefreshMenuByType(param.hasDelete)
          self:AdjustPos(param.pos)
          self._touchPos = param.pos
        elseif param.type == AIDefine.customType.MESSAGE then
          self:Visible(true)
          self:SetTipsType(self.tipsTypeDef.CUSTOM_MESSAGE_MANAGE)
          self:RefreshMenuByType(param.hasDelete)
          self:AdjustPos(param.pos)
          self._touchPos = param.pos
        end
      end
    end,
    [AIDefine.msg.SHOW_UNLINK_LINE] = function(eventName, param)
      self._blockId = param.blockId
      self:Visible(true)
      self:SetTipsType(self.tipsTypeDef.UNLINK_LINE)
      self:RefreshMenuByType()
      self:AdjustPos(param.pos)
      self._isInput = param.isInput
    end,
    [AIDefine.msg.CLOSE_BLOCK_TEMPLETE_LIST] = function()
      self:Visible(false)
    end,
    [AIDefine.msg.BLOCK_TEMPLETE_LIST_OPEND] = function()
      self:Visible(false)
    end,
    [AIDefine.msg.CLOSE_CUSTOMBLOCK_MENU] = function()
      self:Visible(false)
    end,
    [AIDefine.msg.CLOSE_CUSTOM_VIEW] = function(eventName, param)
      self:Visible(false)
    end,
    [AIDefine.msg.CLOSE_BLOCK_DESC_WINDOW] = function()
      self._helper._blockShowDesc = false
      self:ChangeBlockDescStatus()
    end,
    [AIDefine.msg.SHOW_COMMENTS_MENU] = function(eventName, param)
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
    [AIDefine.msg.CLOSE_COMMENTS_MENU] = function(eventName, param)
      self:Visible(false)
    end,
    [AIDefine.msg.SHOW_VAR_MENU] = function(eventName, param)
      GetClientInfo():vibrate(20)
      self:Visible(true)
      self:SetTipsType(self.tipsTypeDef.CUSTOM_VATRLIB)
      self:RefreshMenuByType()
      self:AdjustPos(param.pos)
      self._touchPos = param.pos
      self.m_param = param
    end
  }
  return switch
end
