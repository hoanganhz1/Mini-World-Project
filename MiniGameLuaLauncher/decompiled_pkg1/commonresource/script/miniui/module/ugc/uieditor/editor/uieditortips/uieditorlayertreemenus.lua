local UIEditorLayerTreeMenus = ClassEx("UIEditorLayerTreeMenus", ClassList.UIEditorBaseNode)

function UIEditorLayerTreeMenus:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorLayerTreeMenus:initData(param)
  self.parent = param.parent
  self._editorInfo = GetInst("UIEditorInfo")
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self._multNode = self._model:GetMultNode()
  self.tipsType = 0
end

function UIEditorLayerTreeMenus:initUI(param)
  local rootNode = UIPackage:createObject("UIEditor", "treeTips")
  rootNode:setPosition(0, 0)
  rootNode:setName("LayerTreeMenus")
  self.parent:addChild(rootNode)
  self.rootNode = rootNode
  self:registerMsg()
  self.rootNode:setVisible(false)
  self.buttons = {}
  for i = 1, 6 do
    local button = self.rootNode:getChild("button" .. i)
    self:AddEventListener(button, UIEventType_Click, function(context)
      self:ButtonTouch(i)
    end)
    table.insert(self.buttons, button)
  end
  local cfg = {
    UIEditorDef.EXCHANGE_OP.DOWN,
    UIEditorDef.EXCHANGE_OP.UP,
    UIEditorDef.EXCHANGE_OP.CHILD
  }
  for i = 1, 3 do
    local button = self.rootNode:getChild("button_deep" .. i)
    self:AddEventListener(button, UIEventType_Click, function(context)
      self:ButtonTouch2(i, cfg[i])
    end)
  end
end

function UIEditorLayerTreeMenus:ButtonTouch(idx)
  if idx == 1 then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_add_node_clicked)
  elseif idx == 2 then
    if not self.bGameMainUI and self._editorInfo:GetIsMultSelected() then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_mult_hide_show, {
        uiids = self.multUiids,
        visible = not self.attrIsVisible
      })
    else
      local nodeData = self.nodeData
      nodeData.attrs.visible = not self.attrIsVisible
      if nodeData.attrs.visible and nodeData.uiType == UIEditorDef.TREE_ITEM_TYPE.MAIN or nodeData.attrs.visible and nodeData.uiType == UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT or nodeData.attrs.visible and nodeData.uiType == UIEditorDef.TREE_ITEM_TYPE.STATUS or nodeData.attrs.visible and nodeData.uiType == UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION or nodeData.attrs.visible and nodeData.uiType == UIEditorDef.TREE_ITEM_TYPE.OPERATION then
        for key, value in pairs(nodeData.children) do
          value.attrs.visible = nodeData.attrs.visible
          if value.children then
            for key2, value2 in pairs(value.children) do
              value2.attrs.visible = nodeData.attrs.visible
            end
          end
        end
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked_ctl, self.nodeData)
    end
  elseif idx == 3 then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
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
      self:OnButtonDeleteSure(self.uiid)
    end
  elseif idx == 4 then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_exchange_layer, self.uiid)
  elseif idx == 5 then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
    if self._editorInfo:GetIsMultSelected() then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_frame_show)
    else
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_edit, self.uiid)
    end
    GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "ElementAttributes", "click", {standby1 = "1"})
  elseif idx == 6 then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_save_as_template)
    GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "SaveTemplate", "click")
  end
end

function UIEditorLayerTreeMenus:OnButtonDeleteSure()
  if self._editorInfo:GetIsMultSelected() then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_mult_delete)
  elseif self._model:getCurrentNodeData() then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete_ctl, self.uiid)
  end
  GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "DeleteElement", "click", {standby1 = "1"})
end

function UIEditorLayerTreeMenus:ButtonTouch2(idx, opType)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
  if self.fromUiid and self.toUiid and opType then
    local param = {
      op = opType,
      toUiid = self.toUiid,
      moveUiid = self.fromUiid
    }
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_change_node_parent, param)
  end
end

function UIEditorLayerTreeMenus:ShowComponentMenu(param)
  local isHide = false
  local hideUiids = {}
  local showUiids = {}
  local ids = self._multNode:GetSelectIds()
  local data = self._model:getCurrentNodeData()
  if self._editorInfo:GetIsMultSelected() then
    for _, id in ipairs(ids) do
      local tmpNodeData = self._model:getNodeById(id)
      if tmpNodeData.attrs.visible then
        isHide = true
        table.insert(hideUiids, id)
      else
        table.insert(showUiids, id)
      end
    end
  elseif data then
    if data.attrs.visible then
      isHide = true
      table.insert(hideUiids, data:GetId())
    else
      table.insert(showUiids, data:GetId())
    end
  end
  self.bGameMainUI = param.bGameMainUI
  local button2 = self.buttons[2]
  if 0 < #hideUiids + #showUiids or self.bGameMainUI then
    button2:setTouchable(true)
    button2:setTitleColor({
      r = 255,
      g = 255,
      b = 255
    })
  else
    button2:setTouchable(false)
    button2:setTitleColor({
      r = 162,
      g = 162,
      b = 162
    })
  end
  if self.bGameMainUI then
    isHide = self._model:getMainUIVisible(self.nodeData.uiType)
  end
  local text = isHide and GetS(12572) or GetS(12573)
  button2:setTitle(text)
  button2:setIcon(isHide and "ui://UIEditor/toast_icon_hide" or "ui://UIEditor/toast_icon_visible")
  self.attrIsVisible = isHide
  self.multUiids = isHide and hideUiids or showUiids
end

function UIEditorLayerTreeMenus:ShowExchangeMenu(param)
  self.toUiid = param.uiid
  self.fromUiid = param.fromUiid
end

function UIEditorLayerTreeMenus:Show(param)
  local uiid = param.uiid
  local bGameMainUI = param.bGameMainUI
  self.uiid = uiid
  self.nodeData = param.nodeData
  self.rootNode:setVisible(true)
  local controller = self.rootNode:getController("TreeTips")
  if controller then
    if param.moreBtn then
      if bGameMainUI then
        controller:setSelectedIndex(1)
      elseif self._editorInfo:GetIsMultSelected() then
        controller:setSelectedIndex(3)
      else
        controller:setSelectedIndex(0)
      end
      self:ShowComponentMenu(param)
    else
      controller:setSelectedIndex(2)
      self:ShowExchangeMenu(param)
    end
  end
  local pos = param.pos
  local size = self.rootNode:getSize()
  local winSize = GRoot:getInstance():getSize()
  local setPos = {
    x = pos.x - 115,
    y = pos.y + 40
  }
  if setPos.y + size.height > winSize.height then
    setPos.y = winSize.height - size.height
  end
  self.rootNode:setPosition(setPos.x, setPos.y)
end

function UIEditorLayerTreeMenus:Hide(param)
  self.rootNode:setVisible(false)
end

function UIEditorLayerTreeMenus:DoMsgHandler()
  local switch = {}
  return switch
end
