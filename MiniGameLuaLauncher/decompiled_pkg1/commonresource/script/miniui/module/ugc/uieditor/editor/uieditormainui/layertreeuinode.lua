local LayerTreeUINode = ClassEx("LayerTreeUINode", ClassList.UIEditorBaseNode)

function LayerTreeUINode:Init(param)
  self:initData(param)
  self:initUI()
end

function LayerTreeUINode:initData(param)
  self.parent = param.parent
  self.model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self._editorInfo = GetInst("UIEditorInfo")
  self.multNode = self.model:GetMultNode()
  self.SHOW_MODE = {
    NORMAL = 1,
    EXCHANGE = 2,
    CHECK = 3,
    SELECT = 4
  }
  self.data = {}
  self.nodeList = {}
  self.mainUIList = {}
  self.selectMap = {}
  self.visible = true
  self.exchangeSwitch = false
  self.uiIcon = {
    [UIEditorDef.TREE_ITEM_TYPE.MAIN] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.BLOOD] = "ui://UIEditor/property_icon_blood",
    [UIEditorDef.TREE_ITEM_TYPE.MAP] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.SHOP] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.INVITE] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.CHAT] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.CAMERA] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.REDPAPER] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.SCORE] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.NEWSCORE] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.MOUNT] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.OBJECT] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.OPERATION] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.STATUS] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.HPBAR] = "ui://UIEditor/property_icon_blood",
    [UIEditorDef.TREE_ITEM_TYPE.HUNGER] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.BUFF] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.OXYGEN] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.ROCKER] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.JUMP] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.SNEAK] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.ACTION] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.SIGHT] = "ui://UIEditor/property_icon_pic",
    [UIEditorDef.TREE_ITEM_TYPE.POINTS] = "ui://UIEditor/property_icon_switch",
    [UIEditorDef.TREE_ITEM_TYPE.TIME] = "ui://UIEditor/property_icon_switch"
  }
  self.componentIcon = {
    [UICOMPONENT_TEXTURE] = "ui://UIEditor/property_icon_pic",
    [UICOMPONENT_LABEL] = "ui://UIEditor/property_icon_text",
    [UICOMPONENT_INPUT] = "ui://UIEditor/property_icon_input",
    [UICOMPONENT_BUTTON] = "ui://UIEditor/property_icon_switch"
  }
end

function LayerTreeUINode:OnExit()
  self.data = {}
  self.nodeList = {}
  self.mainUIList = {}
  self.selectMap = {}
  self.model = nil
  self.parent = nil
  print("LayerTreeUINode:OnExit")
end

function LayerTreeUINode:initUI()
  local rootNode = UIPackage:createObject("UIEditor", "treeMainView")
  rootNode:setName("LayerTreeUINode")
  self.parent:addChild(rootNode)
  rootNode:makeFullScreen()
  rootNode:addRelation(self.parent, Width_RelationType)
  rootNode:addRelation(self.parent, Height_RelationType)
  self.rootNode = rootNode
  self:registerMsg()
  self.attribute_box = self.rootNode:getChild("n0")
  self.controller = self.attribute_box:getController("state")
  self.close_button = self.attribute_box:getChild("closeButton")
  self.button_sure = self.attribute_box:getChild("button_sure")
  self.button_cancel = self.attribute_box:getChild("button_cancel")
  self.multCtrl = self.attribute_box:getChild("n4")
  self.titleText = self.attribute_box:getChild("title")
  self.list = tolua.cast(self.attribute_box:getChild("mailList"), "miniui.GTree")
  if self.list and self.list:getScrollPane() then
    GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.list)
  end
  local listLayerCtrlNode = self.attribute_box:getChild("n12")
  listLayerCtrlNode:setName("listLayerCtrlNode")
  self.attribute_box:addChild(listLayerCtrlNode)
  listLayerCtrlNode:setVisible(false)
  self.treeNodesMoveTip = listLayerCtrlNode:getChild("tip")
  self.listLayerCtrlNode = listLayerCtrlNode
  self:AddEventListener(self.list, UIEventType_ClickItem, function(context)
    self:onClickNode(context)
  end)
  self:SetCallBack(self.list, "GTree.treeNodeRender", function(comp, node, obj)
    self:renderTreeNode(node, obj)
  end)
  self:AddEventListener(self.close_button, UIEventType_Click, function(context)
    self:setVisible(false)
    if self.exchangeSwitch then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_quit_exchange_layer)
    end
    local param = {standby1 = "5"}
    g_developerUI:StandReportEvent("UIEDIT_SETTINGSPANEL", "Close", "click", param)
  end)
  self:AddEventListener(self.button_sure, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_exit_clicked, {ok = true})
  end)
  self:AddEventListener(self.multCtrl, UIEventType_Click, function(context)
    GetInst("UIEditorInfo"):SetIsMultCheck(not GetInst("UIEditorInfo"):GetIsMultCheck())
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_mult_check_state_change)
    if GetInst("UIEditorInfo"):GetIsMultCheck() then
      GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "EnterMultipleChoice", "click", {standby1 = "1"})
    else
      GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "ExitMultipleChoice", "click", {standby1 = "1"})
    end
  end)
  self:AddEventListener(self.button_cancel, UIEventType_Click, function(context)
    if self.exchangeSwitch then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_quit_exchange_layer)
    end
  end)
  self.attribute_box:setTouchable(true)
  self:AddEventListener(self.attribute_box, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
  end)
  self:refreshUI()
end

function LayerTreeUINode:refreshUI()
  local view = self.rootNode
  self:UpdateListMode()
  self.list:removeChildrenToPool()
  local children
  if self.model and self.model.getUINodeData then
    local data = self.model:getUINodeData()
    children = data.children
  end
  self:InitTreelist(children)
  self:ExpandSelectNode()
end

function LayerTreeUINode:InitTreelist(children)
  if not children then
    return
  end
  self.nodeList = {}
  for index, nodeData in pairs(children) do
    self:AddTreeNode(nodeData, self.list:getRootNode(), true, false)
  end
  self.mainUIList = {}
  local mainRoot = self.model:getMainUINodeData()
  if isAbroadEvn() and mainRoot then
    mainRoot[UIEditorDef.TREE_ITEM_TYPE.REDPAPER] = nil
  end
  self:AddTreeNode(mainRoot, self.list:getRootNode(), true, true)
end

function LayerTreeUINode:AddTreeNode(nodeData, root, parent_visible, bMainUI)
  local children = nodeData.children
  nodeData.tree = nodeData.tree or {}
  nodeData.tree.parent_visible = parent_visible
  nodeData.tree.havechild = nil ~= children and 0 < #children
  nodeData.attrs.tree_icon = self:getIconByInfo(bMainUI, nodeData.uiType)
  local topNode = GTreeNode:create(true)
  topNode:setData(nodeData.id)
  root:addChild(topNode)
  if bMainUI then
    self.mainUIList[nodeData.id] = topNode
  else
    self.nodeList[nodeData.id] = topNode
  end
  local setVisible = nodeData.attrs.visible and parent_visible
  if nil ~= children then
    for index, childnode in pairs(children) do
      self:AddTreeNode(childnode, topNode, setVisible, bMainUI)
    end
  end
end

function LayerTreeUINode:renderTreeNode(node, obj)
  local cell = node:getCell()
  local nodeDataID = node:getData()
  local nodeData = self.model:getNodeById(nodeDataID) or self.model:getMainUINodeById(nodeDataID)
  if not nodeData then
    return
  end
  cell:setText(nodeData.name)
  cell:setIcon(nodeData.attrs.tree_icon)
  cell:setCustomData(nodeDataID)
  local arrow = cell:getChild("arrow")
  if arrow then
    arrow:setVisible(nodeData.tree.havechild)
  end
  local arrowBtn = cell:getChild("arrow_btn")
  if arrowBtn then
    arrowBtn:setVisible(nodeData.tree.havechild)
    if nodeData.tree.havechild then
      self:AddEventListener(arrowBtn, UIEventType_Click, function(context)
        node:setExpaned(not node:isExpanded())
      end)
    end
  end
  local button_more = cell:getChild("button_more")
  local buttonCheck = cell:getChild("button_check")
  local button_select = cell:getChild("button_select")
  local button_exchange = cell:getChild("button_exchange")
  buttonCheck:setVisible(true)
  local title = cell:getChild("title")
  title:setAlpha(1)
  local icon = cell:getChild("icon")
  icon:setAlpha(1)
  cell:setName("ui:" .. nodeDataID)
  if self.mode == self.SHOW_MODE.SELECT then
    if not GetInst("UIEditorInfo"):canChoose(nodeData.uiType) or self.model:isMainUI(nodeData.id) then
      title:setAlpha(0.5)
      icon:setAlpha(0.5)
    end
  elseif self.model == self.SHOW_MODE.EXCHANGE then
    local flg = self.formNodeChildIDs[nodeDataID] ~= 1 and nil == self.mainUIList[nodeDataID]
    button_exchange:setVisible(flg)
  end
  self:CellBeSelected(cell, nodeData)
  self:AddEventListener(button_more, UIEventType_Click, function(context)
    self:OnButtonMoreDown(button_more, context, nodeData)
    context:stopPropagation()
  end)
  local touchBegin
  self:AddEventListener(button_select, UIEventType_TouchBegin, function(context)
    if self.mode == self.SHOW_MODE.EXCHANGE then
      context:stopPropagation()
      return
    end
    touchBegin = context:getInput():getPosition()
    MiniLog("offsetY begin:", nodeDataID, touchBegin.x, touchBegin.y)
    self.layerCtrlTargetInfo = nil
    self.touchCtrlLayer = false
    local flg = self.multNode:CheckUIIsSelect(nodeData.id)
    if flg then
      self:RegisterLongTouchTimer()
      self.longTouchBegin = context:getInput():getPosition()
    end
  end)
  self:AddEventListener(button_select, UIEventType_TouchMove, function(context)
    local curPos = context:getInput():getPosition()
    if self.longTouchBegin and not self.touchCtrlLayer then
      self.longTouchCurPos = curPos
      if math.abs(self.longTouchBegin.x, curPos.x) > 10 or math.abs(self.longTouchBegin.x, curPos.x) > 10 then
        self:UnRegisterLongTouchTimer()
        self.touchCtrlLayer = false
      else
        context:stopPropagation()
        context:getInput():getProcessor():swallowTouch(context:getInput():getTouchId())
        return
      end
    end
    if self.touchCtrlLayer then
      self:TreeNodesMove(curPos)
      context:stopPropagation()
      context:getInput():getProcessor():swallowTouch(context:getInput():getTouchId())
    elseif touchBegin then
      MiniLog("offsetY move:", curPos.x, curPos.y)
      if math.abs(curPos.y, touchBegin.y) > 30 then
        MiniLog("offsetY:", curPos.y, touchBegin.y)
        touchBegin = nil
      end
    end
  end)
  self:AddEventListener(button_select, UIEventType_TouchEnd, function(context)
    self:UnRegisterLongTouchTimer()
    MiniLog("offsetY end:", nodeDataID)
    if not touchBegin then
      return
    end
    if self.mode == self.SHOW_MODE.EXCHANGE then
      context:stopPropagation()
      return
    end
    if self.touchCtrlLayer then
      local curPos = context:getInput():getPosition()
      self:TreeNodesMoveEnd(curPos)
    elseif not self.mainUIList[nodeData.id] then
      self:ClickSelectButton(nodeData)
    end
    self.touchCtrlLayer = false
    self.longTouchBegin = nil
    self.longTouchCurPos = nil
    context:stopPropagation()
  end)
  self:AddEventListener(button_exchange, UIEventType_Click, function(context)
    self:OnButtonMove(button_exchange, self.formid, nodeData)
    context:stopPropagation()
  end)
  self:AddEventListener(buttonCheck, UIEventType_Click, function(context)
    if self.mode == self.SHOW_MODE.EXCHANGE then
      context:stopPropagation()
      return
    end
    if not self.mainUIList[nodeData.id] then
      self:ClickSelectButton(nodeData)
    end
    context:stopPropagation()
  end)
  self:SetCellButtonsVisible(cell, nil ~= self.mainUIList[nodeDataID], nodeDataID)
  self:ShowEyes(cell, nodeData)
  self:ShowLayerNumber(cell, nodeData)
end

function LayerTreeUINode:UnRegisterLongTouchTimer()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function LayerTreeUINode:RegisterLongTouchTimer()
  self:UnRegisterLongTouchTimer()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.4 < dtime then
      self:UnRegisterLongTouchTimer()
      GetClientInfo():vibrate(20)
      self.touchCtrlLayer = true
      self:CreateMoveNodes(self.longTouchCurPos or self.longTouchBegin)
    end
  end, 0.1, -1, 0.1, false)
end

function LayerTreeUINode:CreateMoveNodes(gPos)
  self.listLayerCtrlNode:setVisible(true)
  local pos = self.listLayerCtrlNode:globalToLocal(gPos)
  self.treeNodesMoveTip:setPosition(pos.x + 20, pos.y + 20)
  self.formNodeChildIDs = {}
  local ids = self.multNode:GetSelectIds()
  self.treeNodesMoveTip:getChild("n4"):setText(tostring(#ids))
  for _, id in ipairs(ids) do
    self.formNodeChildIDs[id] = 1
    local nodeData = self.model:getNodeById(id)
    if nodeData then
      local recursion
      
      function recursion(tmpNodeData)
        if tmpNodeData and tmpNodeData.id then
          self.formNodeChildIDs[tmpNodeData.id] = 1
        end
        local children = tmpNodeData and tmpNodeData.children or {}
        for _, node in pairs(children) do
          self.formNodeChildIDs[node.id] = 1
          recursion(node)
        end
      end
      
      recursion(nodeData)
    end
  end
end

function LayerTreeUINode:TreeNodesMove(gPos)
  local newPos = self.listLayerCtrlNode:globalToLocal(gPos)
  self.treeNodesMoveTip:setPosition(newPos.x + 20, newPos.y + 20)
  local pos = self.list:globalToLocal(gPos)
  local children = self.list:getChildren()
  if pos.x < 0 or pos.x > self.list:getSize().width or #children == 0 then
    return
  end
  local childPos
  pos = children[1]:globalToLocal(gPos)
  local offsetY = 6
  local targetId, childIdx
  local isInsertBefore, isInsertAfter = false, false
  local cellSize = children[1]:getSize()
  for idx, child in ipairs(children) do
    child = tolua.cast(child, "miniui.GComponent")
    childPos = child:getPosition()
    if childPos.y - offsetY < pos.y and childPos.y + cellSize.height > pos.y then
      targetId = child:getCustomData()
      if childPos.y + offsetY / 2 >= pos.y then
        isInsertBefore = true
      end
      childIdx = idx
      break
    elseif pos.y > childPos.y + cellSize.height and pos.y < childPos.y + cellSize.height + offsetY then
      targetId = child:getCustomData()
      isInsertAfter = true
      childIdx = idx
      break
    end
  end
  self:ResetTargetCellColor()
  self.layerCtrlTargetInfo = nil
  local targetTreeNode = self.nodeList[targetId]
  if not targetTreeNode then
    self:RemoveInsertUI()
    return
  end
  if childIdx and childIdx + 1 < #children and isInsertAfter then
    local childAfter = children[childIdx + 1]
    local afterNodeId = childAfter:getCustomData()
    local afterTreeNode = self.nodeList[afterNodeId]
    if afterTreeNode then
      local afterNodeData = self.model:getNodeById(afterNodeId)
      local targetNodeData = self.model:getNodeById(targetId)
      if afterNodeData and targetNodeData and afterNodeData.parent == targetNodeData then
        isInsertBefore = true
        isInsertAfter = false
        childIdx = childIdx + 1
        targetId = afterNodeId
      end
    end
  end
  if not isInsertBefore and not isInsertAfter then
    self:RemoveInsertUI()
    if not self.formNodeChildIDs[targetId] then
      local bkg = children[childIdx]:getChild("bkg")
      if bkg then
        bkg:setColor({
          r = 150,
          g = 180,
          b = 255
        })
      end
      self.list:selectNode(targetTreeNode)
      self.layerCtrlTargetInfo = {
        targetId = targetId,
        opType = UIEditorDef.EXCHANGE_OP.CHILD
      }
    end
  else
    if isInsertBefore then
      if 1 < childIdx then
        local childBefore = children[childIdx - 1]
        local beforeNodeId = childBefore:getCustomData()
        local beforeTreeNode = self.nodeList[beforeNodeId]
        if self.formNodeChildIDs[beforeNodeId] and self.formNodeChildIDs[targetId] or not beforeTreeNode then
          return
        end
      end
      self.layerCtrlTargetInfo = {
        targetId = targetId,
        opType = UIEditorDef.EXCHANGE_OP.UP
      }
    else
      if childIdx < #children then
        local childAfter = children[childIdx + 1]
        local afterNodeId = childAfter:getCustomData()
        local afterTreeNode = self.nodeList[afterNodeId]
        if afterTreeNode and self.formNodeChildIDs[afterNodeId] and self.formNodeChildIDs[targetId] then
          return
        end
      end
      self.layerCtrlTargetInfo = {
        targetId = targetId,
        opType = UIEditorDef.EXCHANGE_OP.DOWN
      }
    end
    if not self.layerCtrlInsertUI or tolua.isnull(self.layerCtrlInsertUI) then
      local lineUi = UIPackage:createObject("UIEditor", "insertLine")
      children[childIdx]:addChild(lineUi)
      lineUi:setName("insertLine")
      self.layerCtrlInsertUI = lineUi
    else
      self.layerCtrlInsertUI:retain()
      children[childIdx]:addChild(self.layerCtrlInsertUI)
      self.layerCtrlInsertUI:release()
    end
    if isInsertAfter then
      self.layerCtrlInsertUI:setPosition(0, cellSize.height + 3)
    elseif childIdx == 1 then
      self.layerCtrlInsertUI:setPosition(0, 0)
    else
      self.layerCtrlInsertUI:setPosition(0, -3)
    end
  end
end

function LayerTreeUINode:TreeNodesMoveEnd(gPos)
  self:ResetTargetCellColor()
  if self.layerCtrlTargetInfo then
    local ids = GetInst("UIEditorFunction"):GetIdsForLayerCtrl()
    local params = {
      ids = ids,
      opType = self.layerCtrlTargetInfo.opType,
      targetId = self.layerCtrlTargetInfo.targetId
    }
    threadpool:work(function()
      threadpool:wait(0)
      self:RemoveInsertUI()
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_layer_ctrl, params)
    end)
  end
  self.listLayerCtrlNode:setVisible(false)
  self.layerCtrlTargetInfo = nil
end

function LayerTreeUINode:RemoveInsertUI()
  if self.layerCtrlInsertUI and not tolua.isnull(self.layerCtrlInsertUI) then
    self.layerCtrlInsertUI:removeFromParent()
    self.layerCtrlInsertUI = nil
  end
end

function LayerTreeUINode:ResetTargetCellColor()
  if self.layerCtrlTargetInfo and self.layerCtrlTargetInfo.opType == UIEditorDef.EXCHANGE_OP.CHILD then
    local tmpId = self.layerCtrlTargetInfo.targetId
    local targetTreeNode = self.nodeList[tmpId]
    if targetTreeNode then
      local cell = targetTreeNode:getCell()
      if cell then
        local bkg = cell:getChild("bkg")
        if bkg then
          bkg:setColor({
            r = 255,
            g = 255,
            b = 255
          })
        end
      end
    end
  end
end

function LayerTreeUINode:ShowEyes(node, nodeData)
  if node then
    local eye2 = node:getChild("eye2")
    if eye2 then
      local b_visible = nodeData.attrs.visible
      eye2:setVisible(not b_visible)
      node:setAlpha(b_visible and 1 or 0.6)
    end
  end
end

function LayerTreeUINode:SetEyes(node, visible)
  if node then
    local eye2 = node:getChild("eye2")
    if eye2 then
      eye2:setVisible(not visible)
      node:setAlpha(visible and 1 or 0.6)
    end
  end
end

function LayerTreeUINode:ShowLayerNumber(node, nodeData)
  local indent = node:getChild("indent")
  if indent and indent.getWidth and indent.getMaxSize then
    local width = indent:getWidth()
    local max_size = indent:getMaxSize()
    local layer_number = node:getChild("layer_number")
    if layer_number then
      if width >= max_size.width then
        local num = self:GetLayerNumber(nodeData, 0)
        layer_number:setVisible(true)
        layer_number:setText(num)
      else
        layer_number:setVisible(false)
      end
    end
  end
end

function LayerTreeUINode:GetLayerNumber(nodeData, num)
  local self_num = num
  if nodeData.parent then
    self_num = self_num + 1
    return self:GetLayerNumber(nodeData.parent, self_num)
  else
    return self_num
  end
end

function LayerTreeUINode:getIconByInfo(bMainUI, uiType)
  local iconUrl = self.componentIcon[UICOMPONENT_TEXTURE]
  if bMainUI then
    iconUrl = self.uiIcon[uiType]
  elseif self.componentIcon[uiType] then
    iconUrl = self.componentIcon[uiType]
  end
  return iconUrl
end

function LayerTreeUINode:setVisible(visible)
  self.visible = visible
  if self.rootNode then
    self.rootNode:setVisible(visible)
  end
  if visible then
    local param = {standby1 = "5"}
    g_developerUI:StandReportEvent("UIEDIT_SETTINGSPANEL", "-", "view", param)
    self:refreshUI()
    local bg = self.rootNode:getChildByPath("n0.bg")
    local gPos = bg:localToGlobal({x = 0, y = 0})
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_adaptation_layertree, gPos.x)
  else
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_reset_canvas)
  end
end

function LayerTreeUINode:isVisible()
  return self.visible
end

function LayerTreeUINode:ExpandSelectNode()
  local ids = self.multNode:GetSelectIds()
  for _, id in ipairs(ids) do
    local node = self.nodeList[id]
    if node then
      self.list:selectNode(node)
    end
  end
end

function LayerTreeUINode:CellBeSelected(cell, nodeData)
  local flg = self.multNode:CheckUIIsSelect(nodeData.id)
  local bkg = cell:getChild("bkg")
  if bkg then
    if flg then
      bkg:setColor({
        r = 217,
        g = 246,
        b = 255
      })
      self.selectMap[nodeData.id] = 1
      cell:getChild("button_check"):setIcon("ui://UIEditor/btn_on")
    else
      bkg:setColor({
        r = 255,
        g = 255,
        b = 255
      })
      cell:getChild("button_check"):setIcon("ui://UIEditor/btn_off")
    end
  end
end

function LayerTreeUINode:SelectUI(param)
  for id, _ in pairs(self.selectMap) do
    local treeNode = self.nodeList[id]
    if treeNode then
      local cell = treeNode:getCell()
      if cell and not tolua.isnull(cell) then
        local bkg = cell:getChild("bkg")
        if bkg then
          bkg:setColor({
            r = 255,
            g = 255,
            b = 255
          })
        end
        cell:getChild("button_check"):setIcon("ui://UIEditor/btn_off")
      end
    end
  end
  local ids = self.multNode:GetSelectIds()
  for _, id in pairs(ids) do
    local treeNode = self.nodeList[id]
    if treeNode then
      local cell = treeNode:getCell()
      local nodeDataID = treeNode:getData()
      local nodeData = self.model:getNodeById(nodeDataID)
      if cell and not tolua.isnull(cell) and nodeData then
        local bkg = cell:getChild("bkg")
        if bkg then
          bkg:setColor({
            r = 217,
            g = 246,
            b = 255
          })
          self.selectMap[id] = 1
        end
        self:CellBeSelected(cell, nodeData)
      end
    end
  end
  self:ExpandSelectNode()
end

function LayerTreeUINode:refreshChangeEditorMode(mode)
  if not self.nodeList then
    return
  end
  for index, node in pairs(self.nodeList) do
    if node then
      local cell = node:getCell()
      local nodeDataID = node:getData()
      local nodeData = self.model:getNodeById(nodeDataID)
      if cell and nodeData then
        local title = cell:getChild("title")
        local icon = cell:getChild("icon")
        if mode == UIEditorDef.UIEDITOR_STATUS.choose then
          if not GetInst("UIEditorInfo"):canChoose(nodeData.uiType) then
            title:setAlpha(0.5)
            icon:setAlpha(0.5)
          else
            icon:setAlpha(1)
            title:setAlpha(1)
          end
        else
          title:setAlpha(1)
          icon:setAlpha(1)
        end
      end
    end
  end
  for index, node in pairs(self.mainUIList) do
    if node then
      local cell = node:getCell()
      local nodeDataID = node:getData()
      local nodeData = self.model:getMainUINodeById(nodeDataID)
      if cell and nodeData then
        local title = cell:getChild("title")
        local icon = cell:getChild("icon")
        if mode == UIEditorDef.UIEDITOR_STATUS.choose then
          title:setAlpha(0.5)
          icon:setAlpha(0.5)
        else
          title:setAlpha(1)
          icon:setAlpha(1)
        end
      end
    end
  end
end

function LayerTreeUINode:OnNodeShowOrHide(param)
  if param and param.tree then
    self:SetNodeShowOrHide(param, param.tree.parent_visible)
  end
end

function LayerTreeUINode:SetNodeShowOrHide(nodeData, parent_visible)
  local node = self.nodeList[nodeData.id]
  node = node or self.mainUIList[nodeData.id]
  if node and nodeData then
    nodeData.tree.parent_visible = parent_visible
    local cell = node:getCell()
    self:ShowEyes(cell, nodeData)
    local self_visible = nodeData.attrs.visible
  end
end

function LayerTreeUINode:GetNodeData(id)
  local nodeData = self.model:getNodeById(id)
  nodeData = nodeData or self.model:getMainUINodeById(id)
  return nodeData
end

function LayerTreeUINode:SetCellButtonsVisible(cell, isGameMainUI, uiid)
  local mode = self.mode
  local control = cell:getController("state")
  if control then
    control:setSelectedIndex(mode - 1)
  end
  local checkBox = cell:getChild("button_check")
  local button_more = cell:getChild("button_more")
  local button_exchange = cell:getChild("button_exchange")
  if not isGameMainUI then
    checkBox:setVisible(mode == self.SHOW_MODE.CHECK)
    button_more:setVisible(mode == self.SHOW_MODE.NORMAL)
    button_exchange:setVisible(mode == self.SHOW_MODE.EXCHANGE)
    if mode == self.SHOW_MODE.EXCHANGE then
      local flg = self.formNodeChildIDs[uiid] ~= 1
      local button_exchange = cell:getChild("button_exchange")
      button_exchange:setVisible(flg)
    end
  else
    checkBox:setVisible(false)
    button_more:setVisible(mode == self.SHOW_MODE.NORMAL)
    button_exchange:setVisible(false)
  end
end

function LayerTreeUINode:UpdateListMode()
  self.mode = self.SHOW_MODE.NORMAL
  local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
  self.titleText:setText(GetS(100959))
  if UIEditorDef.UIEDITOR_STATUS.choose == curEditorModel then
    self.mode = self.SHOW_MODE.SELECT
  elseif GetInst("UIEditorInfo"):GetIsMultCheck() then
    self.mode = self.SHOW_MODE.CHECK
  elseif self.exchangeSwitch then
    self.mode = self.SHOW_MODE.EXCHANGE
    self.titleText:setText(GetS(12571))
  end
  if self.SHOW_MODE.NORMAL == self.mode then
    self.formid = nil
    self.formNodeChildIDs = {}
  end
  if self.controller then
    self.controller:setSelectedIndex(self.mode - 1)
  end
end

function LayerTreeUINode:RefreshNodeListMode()
  self:UpdateListMode()
  local mode = self.mode
  for uiid, treeNode in pairs(self.nodeList or {}) do
    local cell = treeNode:getCell()
    local nodeData = self.model:getNodeById(uiid)
    if cell and nodeData then
      self:CellBeSelected(cell, nodeData)
      self:SetCellButtonsVisible(cell, false, uiid)
    end
  end
  for uiid, treeNode in pairs(self.mainUIList or {}) do
    local cell = treeNode:getCell()
    if cell and treeNode then
      self:SetCellButtonsVisible(cell, true, uiid)
    end
  end
end

function LayerTreeUINode:ShowExchange(param)
  self.formid = param
  self.formNodeChildIDs = {
    [self.formid] = 1
  }
  local nodeData = self.model:getNodeById(self.formid)
  if nodeData then
    local recursion
    
    function recursion(tmpNodeData)
      local children = tmpNodeData and tmpNodeData.children or {}
      for _, node in pairs(children) do
        self.formNodeChildIDs[node.id] = 1
        recursion(node)
      end
    end
    
    recursion(nodeData)
  end
  self.exchangeSwitch = true
  self:RefreshNodeListMode()
end

function LayerTreeUINode:onClickNode(context)
  local node = tolua.cast(context:getData(), "miniui.GObject"):treeNode()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
end

function LayerTreeUINode:RefreshSelectNumber()
  local uiEditorInfo = GetInst("UIEditorInfo")
  local multNode = uiEditorInfo:GetMultNode()
  if uiEditorInfo:GetIsMultCheck() then
    local list = multNode:GetSelectIds()
    local strText = string.format("\229\183\178\233\128\137%s\228\184\170", #list)
    self.titleText:setText(strText)
  else
    self.titleText:setText(GetS(100959))
  end
end

function LayerTreeUINode:OnButtonMoreDown(obj, context, nodeData)
  local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
  if UIEditorDef.UIEDITOR_STATUS.normal ~= curEditorModel then
    return
  end
  local bGameMainUI = self.model:isMainUI(nodeData.id)
  local uiid = nodeData.id
  if not bGameMainUI then
    local lCtrlDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
    local rCtrlDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
    local lshiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LSHIFT)
    local rshiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RSHIFT)
    local isCheck = self._editorInfo:GetIsMultCheck()
    local flg = lCtrlDown or rCtrlDown or lshiftIsDown or rshiftIsDown or isCheck
    local isSelect = self.multNode:CheckUIIsSelect(uiid)
    if not isSelect then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
        id = nodeData.id,
        noTip = true,
        canMultSel = flg
      })
      if lCtrlDown or rCtrlDown or lshiftIsDown or rshiftIsDown then
        GetInst("UIEditorFunction"):SendReportChangeSceneIdByMapType("MINI_UI_MAINSCENE", "EnterMultipleChoice", "click", {standby1 = "3"})
      end
    end
  end
  local pos = obj:localToGlobal({x = 0, y = 0})
  local param = {
    pos = pos,
    moreBtn = true,
    uiid = nodeData.id,
    nodeData = nodeData,
    bGameMainUI = bGameMainUI
  }
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_treeproperty_popup, param)
end

function LayerTreeUINode:ClickSelectButton(nodeData)
  if not nodeData then
    return
  end
  local id = nodeData.id
  local isShift = false
  local shiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LSHIFT) or GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RSHIFT)
  if shiftIsDown then
    local lastId = self.multNode:GetLastSelectId()
    if lastId then
      local tempData = self.model:getNodeById(lastId)
      if tempData then
        local sortTab = GetInst("UIEditorFunction"):GetLengthByIds({id, lastId})
        if sortTab[id] and sortTab[lastId] then
          local tmp
          if sortTab[id] < sortTab[lastId] then
            tmp = GetInst("UIEditorFunction"):GetIdsBetweenTwoId(id, lastId)
          else
            tmp = GetInst("UIEditorFunction"):GetIdsBetweenTwoId(lastId, id)
          end
          if tmp and 0 < #tmp then
            isShift = true
            if sortTab[id] < sortTab[lastId] then
              local ids = {}
              for i = #tmp - 1, 1, -1 do
                table.insert(ids, tmp[i])
              end
              id = ids
            else
              id = tmp
            end
          end
        end
      end
    end
  end
  local ctrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
  if id then
    local param = {}
    param.id = id
    param.noTip = true
    param.shift = isShift
    param.canMultSel = shiftIsDown or ctrlIsDown or self._editorInfo:GetIsMultCheck()
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, param)
  end
end

function LayerTreeUINode:OnButtonMove(obj, fromid, nodeData)
  local pos = obj:localToGlobal({x = 0, y = 0})
  local param = {
    pos = pos,
    exchange = true,
    fromUiid = fromid,
    nodeData = nodeData,
    uiid = nodeData:GetId()
  }
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_treeproperty_popup, param)
end

function LayerTreeUINode:OnMoveStart()
  if self.attribute_box then
    self.attribute_box:setAlpha(0.2)
  end
end

function LayerTreeUINode:OnMoveEnd()
  if self.attribute_box then
    self.attribute_box:setAlpha(1)
  end
end

function LayerTreeUINode:escKeyboardTouch()
  self:setVisible(false)
  return true
end

function LayerTreeUINode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2] = function(eventName, param)
      if not self.visible then
        return
      end
      self:refreshUI()
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok] = function(eventName, param)
      self:SelectUI(param)
      self:RefreshSelectNumber()
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_exchange_layer] = function(eventName, param)
      self:ShowExchange(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_change_node_parent_ok] = function(eventName, param)
      self.exchangeSwitch = false
      self:RefreshNodeListMode()
      self:refreshUI()
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked] = function(eventName, param)
      self:OnNodeShowOrHide(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin] = function(eventName, param)
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end] = function(eventName, param)
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_start] = function(eventName, param)
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_end] = function(eventName, param)
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_editor_mode] = function(eventName, param)
      self:UpdateListMode()
      self:refreshChangeEditorMode(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_delete] = function(eventName, param)
      self:refreshUI()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_copy_end] = function(eventName, param)
      self:refreshUI()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_pgtate_set] = function(eventName, param)
      self:refreshUI()
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_mult_check_state_change] = function(eventName, param)
      self:RefreshNodeListMode()
      self:RefreshSelectNumber()
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_quit_exchange_layer] = function(eventName, param)
      self.exchangeSwitch = false
      self:RefreshNodeListMode()
    end
  }
  return switch
end
