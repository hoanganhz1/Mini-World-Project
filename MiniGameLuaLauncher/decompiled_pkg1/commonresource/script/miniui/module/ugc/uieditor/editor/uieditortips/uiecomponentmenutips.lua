local UIEComponentMenuTips = ClassEx("UIEComponentMenuTips", ClassList.UIEditorBaseNode)

function UIEComponentMenuTips:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEComponentMenuTips:initData(param)
  self.parent = param.parent
  self._editorInfo = GetInst("UIEditorInfo")
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self._multNode = self._model:GetMultNode()
  self.tipsTypeDef = {
    SIGNAL = 1,
    MULT = 2,
    MOBILE = 3
  }
  self.descChildKey = "theSplitLine"
  self._tipsType = self.tipsTypeDef.SIGNAL
  self.menuType = {
    copy = 1,
    delete = 2,
    trigger = 3,
    multCheck = 4,
    property = 5
  }
  self._signalMenus = {
    {
      msg = self.menuType.copy,
      name = 12559,
      iconIdx = "toast_icon_copy"
    },
    {
      msg = self.menuType.delete,
      name = 12574,
      iconIdx = "toast_icon_delete"
    },
    {
      msg = self.menuType.trigger,
      name = 13001,
      iconIdx = "toast_icon_trigger"
    },
    {
      msg = self.menuType.property,
      name = 1105,
      iconIdx = "toast_icon_property"
    }
  }
  self._multMenus = {
    {
      msg = self.menuType.copy,
      name = 12559,
      iconIdx = "toast_icon_copy"
    },
    {
      msg = self.menuType.delete,
      name = 12574,
      iconIdx = "toast_icon_delete"
    },
    {
      msg = self.menuType.property,
      name = 1105,
      iconIdx = "toast_icon_property"
    }
  }
  self._mobileMenus = {
    {
      msg = self.menuType.copy,
      name = 12559,
      iconIdx = "toast_icon_copy"
    },
    {
      msg = self.menuType.delete,
      name = 12574,
      iconIdx = "toast_icon_delete"
    },
    {
      msg = self.menuType.trigger,
      name = 13001,
      iconIdx = "toast_icon_trigger"
    },
    {
      msg = self.menuType.multCheck,
      name = 300047,
      iconIdx = "toast_icon_multiple"
    },
    {
      msg = self.menuType.property,
      name = 1105,
      iconIdx = "toast_icon_property"
    }
  }
end

function UIEComponentMenuTips:initUI(param)
  local tipRoot = GComponent:create()
  tipRoot:setPosition(0, 0)
  tipRoot:setName("menuTips")
  local tipBackground = UIPackage:createObject("UIEditor", "menuTips")
  tipRoot:addChild(tipBackground)
  self.rootNode = tipRoot
  local content = GComponent:create()
  content:setPosition(0, 0)
  content:setName("tipsContent")
  tipRoot:addChild(content)
  self.content = content
  self.background = tipBackground
  self.parent:addChild(tipRoot)
  self.n2 = tipBackground:getChild("n2")
  self.rootNode:setTouchable(true)
  self:AddEventListener(self.rootNode, UIEventType_TouchBegin, function(context)
    context:captureTouch()
    context:stopPropagation()
  end)
  self:AddEventListener(self.rootNode, UIEventType_TouchEnd, function(context)
    context:stopPropagation()
  end)
  self:registerMsg()
  self.rootNode:setVisible(false)
  self:Hotfix()
end

function UIEComponentMenuTips:RefreshTipsType()
  self._tipsType = self.tipsTypeDef.MOBILE
  if self._editorInfo:GetIsMultSelected() then
    self._tipsType = self.tipsTypeDef.MULT
  end
end

function UIEComponentMenuTips:FilterMenu(param)
  local tab
  if self._tipsType == self.tipsTypeDef.SIGNAL then
    tab = self._signalMenus
  elseif self._tipsType == self.tipsTypeDef.MULT then
    tab = self._multMenus
  elseif self._tipsType == self.tipsTypeDef.MOBILE then
    tab = self._mobileMenus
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
  
  if self._tipsType == self.tipsTypeDef.MOBILE then
    if self._editorInfo:GetIsMultCheck() then
      removeMsg(self.menuType.multCheck)
    end
    if self._editorInfo:GetIsMultSelected() then
      removeMsg(self.menuType.trigger)
    end
  end
  if self._tipsType == self.tipsTypeDef.SIGNAL or self._tipsType == self.tipsTypeDef.MOBILE then
    local nodeData = self._model:getCurrentNodeData()
    if nodeData and nodeData:GetUIType() ~= UICOMPONENT_BUTTON then
      removeMsg(self.menuType.trigger)
    end
  end
  return cfg
end

function UIEComponentMenuTips:Show(param)
  self:RefreshTipsType()
  local cfg = self:FilterMenu(param)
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
      child = UIPackage:createObject("UIEditor", "menuTipsBtn")
      self.content:addChild(child)
      self:AddEventListener(child, UIEventType_Click, function(context)
        self:MenuClick(child.msg, context, child)
      end)
    end
    if msg == self.menuType.property then
      desPos = posX
      posX = posX + 16
      hasBlockDesc = true
      child:setTitleColor({
        r = 51,
        g = 205,
        b = 255
      })
    else
      child:setTitleColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
    child.msg = msg
    child:setVisible(true)
    child:setPosition(posX, 0)
    child:setTitle(value.strName or GetS(value.name))
    child:setIcon("ui://UIEditor/" .. value.iconIdx)
    posX = posX + 84
  end
  for i = #cfg + 1, childrenNum do
    children[i]:setVisible(false)
  end
  if hasBlockDesc then
    local line = UIPackage:createObject("UIEditor", "menuTipsline")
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
  self:AdjustPos()
  self.rootNode:setVisible(true)
end

function UIEComponentMenuTips:AdjustPos()
  local rect = self._multNode:GetMenuTipsPos()
  if rect then
    local screenSize = GRoot:getInstance():getSize()
    local size = self.background:getSize()
    local midX = rect.minX + (rect.maxX - rect.minX) / 2
    local minX, maxX = midX - size.width / 2, size.width / 2 + midX
    local minY, maxY = rect.minY - size.height, rect.maxY + size.height
    local setPosX = midX
    if minX < 0 then
      setPosX = size.width / 2
    elseif maxX > screenSize.width then
      setPosX = screenSize.width - size.width / 2
    end
    self.rootNode:setSize(size.width, 108)
    if minY < 0 then
      self.background:setScaleY(-1)
      self.background:setPosition(size.width / 2, 0)
      self.content:setPosition(0, 34)
      if maxY <= screenSize.height then
        self.rootNode:setPosition(setPosX - size.width / 2, rect.maxY)
      else
        self.rootNode:setPosition(setPosX - size.width / 2, 120)
      end
    else
      self.background:setScaleY(1)
      self.background:setPosition(size.width / 2, size.height)
      self.content:setPosition(0, 16)
      self.rootNode:setPosition(setPosX - size.width / 2, rect.minY - size.height)
    end
    self.n2:setX(midX - setPosX + size.width / 2)
  end
end

function UIEComponentMenuTips:MenuClick(msg, context, obj)
  if msg == self.menuType.copy then
    self:OnCopyDown()
  elseif msg == self.menuType.delete then
    self:OnDeleteDown()
  elseif msg == self.menuType.trigger then
    self:OnTriggerDown()
  elseif msg == self.menuType.multCheck then
    self:OnMultCheckDown()
  elseif msg == self.menuType.property then
    self:OnEditDown()
  end
end

function UIEComponentMenuTips:OnCopyDown()
  if self._editorInfo:GetIsMultSelected() then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_mult_copy_and_paste)
  elseif #self._multNode:GetSelectIds() == 1 then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_copy)
  end
  GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "ElementCopy", "click")
end

function UIEComponentMenuTips:OnDeleteDown()
  local hasChild = false
  local data = self._model:getCurrentNodeData()
  local ids = self._multNode:GetSelectIds()
  if data then
    hasChild = data.children and #data.children > 0
  elseif 0 < #ids then
    for _, id in ipairs(ids) do
      local nodeData = self._model:getNodeById(id)
      if nodeData and nodeData.children and #nodeData.children > 0 then
        hasChild = true
        break
      end
    end
  end
  if hasChild then
    local param = {
      text = GetS(305050),
      callBack = function()
        self:OnButtonDeleteSure()
      end
    }
    GetInst("VisualCodeInterface"):OpenConfirmTip(param)
  else
    self:OnButtonDeleteSure()
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
end

function UIEComponentMenuTips:OnButtonDeleteSure(param)
  if self._editorInfo:GetIsMultSelected() then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_mult_delete)
  elseif self._model:getCurrentNodeData() then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete_ctl, self._model:getCurrentNodeData().id)
  end
  GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "DeleteElement", "click", {standby1 = "2"})
end

function UIEComponentMenuTips:OnTriggerDown()
  local pageId = self._model.data.uiid
  local data = self._model:getCurrentNodeData()
  local hideTrigger = false
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    hideTrigger = true
  end
  local param = {
    pid = pageId,
    btnid = data.id,
    leftTabBtnIndex = 2,
    hideTrigger = hideTrigger
  }
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_element_script, param)
  GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "ElementAddCode", "click")
end

function UIEComponentMenuTips:OnMultCheckDown()
  GetInst("UIEditorInfo"):SetIsMultCheck(true)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_mult_check_state_change)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
  GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "EnterMultipleChoice", "click", {standby1 = "2"})
end

function UIEComponentMenuTips:OnEditDown()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
  if self._editorInfo:GetIsMultSelected() then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_frame_show)
  else
    local data = self._model:getCurrentNodeData()
    if data then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_edit, data.id)
    end
  end
  GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "ElementAttributes", "click", {standby1 = "2"})
end

function UIEComponentMenuTips:Hide()
  self.rootNode:setVisible(false)
end

function UIEComponentMenuTips:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end_ctl] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_end] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_end] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_bg_scale] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_move] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_end] = function(eventName, param)
      if self.rootNode:isVisible() then
        self:AdjustPos()
      end
    end
  }
  return switch
end
