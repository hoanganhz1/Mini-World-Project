local UIEditorSetNode = ClassEx("UIEditorSetNode", ClassList.UIEditorBaseNode)

function UIEditorSetNode:Init(param)
  self:initData(param)
  self:initUI()
end

function UIEditorSetNode:initData(param)
  param = param or {}
  self.parent = param.parent
  self.model = param.model
end

function UIEditorSetNode:initUI()
  self.rootNode = GComponent:create()
  self.rootNode:setName("UIEditorSetNode")
  self:registerMsg()
  self:Hotfix()
  self.parent:addChild(self.rootNode)
  self:loadUI()
end

function UIEditorSetNode:loadUI()
  local tmpTab = {}
  tmpTab[1] = ClassList.ProjectPropertyNode.new({
    parent = self.rootNode,
    model = self.model
  })
  tmpTab[2] = ClassList.PropertyUIController.new({
    parent = self.rootNode,
    model = self.model
  })
  tmpTab[3] = ClassList.LayerTreeUINode.new({
    parent = self.rootNode,
    model = self.model
  })
  tmpTab[4] = ClassList.PropertyMultiSelectUINode.new({
    parent = self.rootNode,
    model = self.model
  })
  tmpTab[5] = ClassList.StatusOpNode.new({
    parent = self.rootNode,
    model = self.model
  })
  self.nodeTab = tmpTab
  self:showNode(0)
end

function UIEditorSetNode:OnExit()
  self.nodeTab = {}
  self.model = nil
  self.parent = nil
  print("UIEditorSetNode:OnExit")
end

function UIEditorSetNode:showNode(tag)
  local tmpTab = self.nodeTab
  for index, value in pairs(tmpTab or {}) do
    value:setVisible(index == tag)
  end
end

function UIEditorSetNode:hideNode(tag)
  local tmpTab = self.nodeTab
  for index, value in pairs(tmpTab or {}) do
    if index == tag then
      value:setVisible(false)
    end
  end
end

function UIEditorSetNode:isNodeShow(tag)
  if self.nodeTab[tag] then
    return self.nodeTab[tag]:isVisible()
  end
  return false
end

function UIEditorSetNode:escKeyboardTouch()
  for index, view in pairs(self.nodeTab) do
    if view:isVisible() then
      return view:escKeyboardTouch()
    end
  end
end

function UIEditorSetNode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_ui_edit] = function(eventName, param)
      self:showNode(2)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_data_ok] = function(eventName, param)
      local bShow = self:isNodeShow(2)
      if bShow and param then
        self:showNode(2)
      else
        self:hideNode(2)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_layers] = function(eventName, param)
      self:showNode(3)
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_editor_mode] = function(eventName, param, param2)
      if param == UIEditorDef.UIEDITOR_STATUS.choose or param2 and param2.snapNode then
        self:showNode(3)
      elseif param == UIEditorDef.UIEDITOR_STATUS.stateChoose then
        self:showNode(5)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_setting] = function(eventName, param)
      self:showNode(1)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_delete] = function(eventName, param)
      self:hideNode(2)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_frame_show] = function(eventName, param)
      self:showNode(4)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_frame_hide] = function(eventName, param)
      self:hideNode(4)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_status_op] = function(eventName, param)
      self:showNode(5)
    end
  }
  return switch
end
