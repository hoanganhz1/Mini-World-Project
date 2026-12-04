local SceneTreeMainCtrl = Class("SceneTreeMainCtrl", ClassList.UIBaseCtrl)

function SceneTreeMainCtrl:Create(param)
  return ClassList.SceneTreeMainCtrl.new(param)
end

function SceneTreeMainCtrl:Init(param)
end

function SceneTreeMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.startClickTime = 0
  self.startClickPos = nil
  self.isDrag = false
  self.isSlide = false
  self.widgets = self.view.widgets
  self.nodeList = {}
  self._msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
  self._undoBtnList = {}
  self._redoBtnList = {}
  self:RegisetEvent()
end

function SceneTreeMainCtrl:EventTab()
  local events = {
    [SceneTreeDefine.common.show_scenetree] = function(eventName, param)
      GetInst("SceneTreeInterface"):EnterSceneTreeMode(param)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SCENETREE_SIDEBAR)
      self:OnShow(param)
    end,
    [SceneTreeDefine.common.hide_scenetree] = function(eventName, param)
      GetInst("SceneTreeInterface"):QuitSceneTreeMode()
      self:OnHide()
    end,
    [SceneTreeDefine.common.select_changed] = function(eventName, param)
      self:OnSelectChanged()
    end,
    [SceneTreeDefine.common.show_inspector] = function(eventName, param)
      self:OnShowInspector()
    end,
    [SceneTreeDefine.common.hide_inspector] = function(eventName, param)
      self:OnHideInspector()
    end,
    [SceneTreeDefine.common.delete_node] = function(eventName, param)
      self:OnDeleteNode(param)
    end,
    [SceneTreeDefine.common.create_node] = function(eventName, param)
      self:OnCreateNode(param)
    end,
    [SceneTreeDefine.common.copy_node] = function(eventName, param)
      self:OnCopyNode()
    end,
    [SceneTreeDefine.common.cmd_update] = function(eventName, param)
      self:OnCmdUpdate()
    end,
    [SceneTreeDefine.common.rename_node] = function(eventName, param)
      self:OnRenameNode()
    end,
    [SceneTreeDefine.common.back_from_create_frame] = function(eventName, param)
      GetInst("SceneTreeInterface"):OpenSelectEffect()
      self:OnHideInspector()
    end,
    [SceneTreeDefine.common.window_lostfocus] = function(eventName, param)
      self:OnWindowLostFocus()
    end,
    [SceneTreeDefine.common.register_undo_redo_btn] = function(eventName, param)
      self:RegisterUndoRedoBtn(param)
    end,
    [SceneTreeDefine.common.unregister_undo_redo_btn] = function(eventName, param)
      self:UnRegisterUndoRedoBtn(param)
    end,
    [SceneTreeDefine.common.updata_num] = function(eventName, param)
      self:UpdateCmdLeftNum(param)
    end
  }
  return events
end

function SceneTreeMainCtrl:RegisetEvent()
  self.widgets.btn.multiselect:addClickListener(function(context)
    self:OnBtnMultiselectClicked()
    context:stopPropagation()
  end, 100)
  self.widgets.btn.shrink:addClickListener(function(context)
    self:OnBtnShrinkClicked()
    context:stopPropagation()
  end, 100)
  self.widgets.btn.triggernew:addClickListener(function(context)
    self:OnBtnTriggernewClicked()
    context:stopPropagation()
  end, 100)
  self.widgets.btn.mask:addClickListener(function(context)
    self:OnBtnMaskClicked()
    context:stopPropagation()
  end, 100)
  self.widgets.menu.btn1:addClickListener(function(context)
    self:OnMenuBtn1Clicked()
    self.view:CloseMenu()
    context:stopPropagation()
  end, 100)
  self.widgets.menu.btn2:addClickListener(function(context)
    self:OnMenuBtn2Clicked()
    self.view:CloseMenu()
    context:stopPropagation()
  end, 100)
  self.widgets.menu.btn3:addClickListener(function(context)
    self:OnMenuBtn3Clicked()
    self.view:CloseMenu()
    context:stopPropagation()
  end, 100)
  self.widgets.menu.btn4:addClickListener(function(context)
    self:OnMenuBtn4Clicked()
    self.view:CloseMenu()
    context:stopPropagation()
  end, 100)
  self.widgets.menu.btn5:addClickListener(function(context)
    self:OnMenuBtn5Clicked()
    self.view:CloseMenu()
    context:stopPropagation()
  end, 100)
  self.widgets.menu.btn6:addClickListener(function(context)
    self:OnMenuBtn6Clicked()
    self.view:CloseMenu()
    context:stopPropagation()
  end, 100)
  self.widgets.btn.cancel:addClickListener(function(context)
    self:OnBtnCancelClicked()
    context:stopPropagation()
  end, 100)
  self.widgets.btn.entry:addClickListener(function(context)
    self:OnBtnEntryClicked()
    context:stopPropagation()
  end, 100)
  self.widgets.btn.empty:addClickListener(function(context)
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    context:stopPropagation()
  end, 100)
  self.widgets.itemList:addClickListener(function(context)
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    context:stopPropagation()
  end, 100)
  GetInst("MiniUIComponents"):setCallback(self.widgets.itemList, "GTree.treeNodeRender", function(comp, node, obj)
    self:renderTreeNode(node, obj)
  end)
  self._msgHandler:dispatcher(SceneTreeDefine.common.register_undo_redo_btn, {
    undoBtn = self.widgets.btn.revoke1,
    redoBtn = self.widgets.btn.recovery1
  })
  self._msgHandler:dispatcher(SceneTreeDefine.common.register_undo_redo_btn, {
    undoBtn = self.widgets.btn.revoke2,
    redoBtn = self.widgets.btn.recovery2
  })
end

function SceneTreeMainCtrl:UnRegisterEvent()
  self._msgHandler:unregByEventTab(self._EventList)
end

function SceneTreeMainCtrl:UnRegisterUIEvents()
  self._msgHandler:dispatcher(SceneTreeDefine.common.unregister_undo_redo_btn, {
    undoBtn = self.widgets.btn.revoke1,
    redoBtn = self.widgets.btn.recovery1
  })
  self._msgHandler:dispatcher(SceneTreeDefine.common.unregister_undo_redo_btn, {
    undoBtn = self.widgets.btn.revoke2,
    redoBtn = self.widgets.btn.recovery2
  })
end

function SceneTreeMainCtrl:OnShow(param)
  self.model:UpdateData(param)
  self.view:ShowView()
  self.view:CloseEntry()
  self.view:CloseMenu()
  self:InitView()
  local sceneNode = self.model:GetCurNode()
  if sceneNode then
    local instanceid = sceneNode:GetInstanceId()
    self:OnSelectChanged()
    self.view:FreshTitle(sceneNode.name)
  else
    self.view:FreshTitle(GetS(300575))
  end
end

function SceneTreeMainCtrl:InitView()
  self.model:SetSceneTreeMode(SceneTreeDefine.SceneTreeMode.Normal)
  self.widgets.itemList:removeChildrenToPool()
  local curNode = self.model:GetCurNode()
  self.nodeList = {}
  if curNode then
    self:AddTreeNode(curNode, self.widgets.itemList:getRootNode(), true, true)
    self:ExpandSelectNode()
    self.view:FreshView(curNode, self.model:GetSceneTreeMode())
  end
end

function SceneTreeMainCtrl:FreshView()
  local curNode = self.model:GetCurNode()
  self.view:FreshView(curNode, self.model:GetSceneTreeMode(), self.model:GetIsShrink())
  for k, v in pairs(self.nodeList) do
    self:renderTreeNode(v)
  end
  self:OnSelectChanged()
end

function SceneTreeMainCtrl:AddTreeNode(nodeData, root, parent_visible, isroot)
  if not nodeData.instanceid then
    return
  end
  local children = nodeData.children
  nodeData.visible = nodeData.visible or true
  nodeData.tree = nodeData.tree or {}
  nodeData.tree.parent_visible = parent_visible
  local index = nodeData:GetSortInParent() - 1
  local topNode = GTreeNode:create(true)
  topNode:setData(nodeData.instanceid)
  local treeRoot = tolua.cast(root, "miniui.GTreeNode")
  if treeRoot and index <= treeRoot:numChildren() and not isroot then
    treeRoot:addChildAt(topNode, index)
  else
    root:addChild(topNode)
  end
  self.widgets.itemList:selectNode(topNode)
  self.nodeList[nodeData.instanceid] = topNode
  local setVisible = nodeData.visible and parent_visible
  if nil ~= children then
    for index, childnode in pairs(children) do
      self:AddTreeNode(childnode, topNode, setVisible)
    end
  end
end

function SceneTreeMainCtrl:ExpandSelectNode()
  local selectNodes = self.model:GetSelectNode()
  for key, sceneNode in pairs(selectNodes) do
    local id = key
    local node = self.nodeList[id]
    if node then
      self.widgets.itemList:selectNode(node, true)
    end
  end
end

function SceneTreeMainCtrl:OnHide()
  self.view:CloseView()
  self.view:CloseEntry()
  self.nodeList = {}
  local curNode = self.model:GetCurNode()
  if curNode and curNode:GetInstanceId() then
    local instanceid = curNode:GetInstanceId()
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    if self.model:getNodeById(instanceid) then
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, instanceid)
    end
  end
  self.model:ResetData()
end

function SceneTreeMainCtrl:Refresh()
end

function SceneTreeMainCtrl:Reset()
end

function SceneTreeMainCtrl:Remove()
  self:UnRegisterEvent()
  GetInst("SceneTreeInterface"):QuitSceneTreeMode()
  self.nodeList = {}
  self:UnRegisterUIEvents()
end

function SceneTreeMainCtrl:renderTreeNode(node, obj)
  local cell = node:getCell()
  if not cell then
    return
  end
  local instanceid = node:getData()
  local sceneNode = self.model:getNodeById(instanceid)
  if not sceneNode then
    return
  end
  cell:setText(sceneNode.name)
  cell:setCustomData(instanceid)
  cell:getChild("line_up"):setVisible(false)
  cell:getChild("line_down"):setVisible(false)
  if self.model:GetSceneTreeMode() == SceneTreeDefine.SceneTreeMode.SortOrder then
    cell:getChild("btnIcon"):setVisible(false)
    cell:getChild("menuset"):setVisible(false)
    if not self.model:IsSelectNode(instanceid) then
      cell:getChild("btnIcon2"):setVisible(true)
      cell:getChild("menuset2"):setVisible(true)
    else
      cell:getChild("btnIcon2"):setVisible(false)
      cell:getChild("menuset2"):setVisible(false)
    end
  elseif self.model:GetSceneTreeMode() == SceneTreeDefine.SceneTreeMode.MultiSelect then
    cell:getChild("btnIcon"):setVisible(false)
    cell:getChild("menuset"):setVisible(false)
    cell:getChild("btnIcon2"):setVisible(false)
    cell:getChild("menuset2"):setVisible(false)
  else
    cell:getChild("btnIcon"):setVisible(true)
    cell:getChild("menuset"):setVisible(true)
    cell:getChild("btnIcon2"):setVisible(false)
    cell:getChild("menuset2"):setVisible(false)
  end
  local btnItem = tolua.cast(cell, "miniui.GButton")
  if btnItem.touchbegin_cb_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnItem, btnItem.touchbegin_cb_key)
    btnItem.touchbegin_cb_key = nil
  end
  if btnItem.touchmove_cb_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnItem, btnItem.touchmove_cb_key)
    btnItem.touchmove_cb_key = nil
  end
  if btnItem.touchend_cb_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnItem, btnItem.touchend_cb_key)
    btnItem.touchend_cb_key = nil
  end
  if btnItem.click_cb_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnItem, btnItem.click_cb_key)
    btnItem.click_cb_key = nil
  end
  btnItem.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(btnItem, UIEventType_Click, function(obj, context)
    context:stopPropagation()
  end)
  btnItem.touchbegin_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(btnItem, UIEventType_TouchBegin, function(obj, context)
    self.startClickTime = os.clock()
    self.startClickPos = context:getInput():getPosition()
    self.curPos = self.startClickPos
    self.isDrag = false
    self.isSlide = false
    self.isSelect = false
    self.isClicked = false
    if self.model:GetCurNode() ~= sceneNode then
      self:RegisterLongTouchTimer(node)
    end
  end)
  btnItem.touchmove_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(btnItem, UIEventType_TouchMove, function(obj, context)
    local curTime = os.clock()
    self.curPos = context:getInput():getPosition()
    local curPos = self.curPos
    if not self.isSlide and not self.isDrag and curTime - self.startClickTime < 0.3 and (curPos.x - self.startClickPos.x) * (curPos.x - self.startClickPos.x) + (curPos.y - self.startClickPos.y) * (curPos.y - self.startClickPos.y) > 100 then
      self.isSlide = true
      self:UnRegisterLongTouchTimer()
    end
    if not self.isSlide and not self.isDrag and curTime - self.startClickTime > 0.3 then
      self.isDrag = true
      self:OnListItemClicked(node, context)
    end
    if self.isSelect then
      self:TreeNodesMove(curPos)
      context:stopPropagation()
      context:getInput():getProcessor():swallowTouch(context:getInput():getTouchId())
    end
  end)
  btnItem.touchend_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(btnItem, UIEventType_TouchEnd, function(obj, context)
    if self.targetMoveData then
      if not self.isClicked and not self.isSlide then
        self:OnListItemClicked(node, context)
        self.isClicked = true
      end
      if self.targetMoveData.targetId == instanceid then
        self.targetMoveData = nil
        self:UpdateInsertState()
        context:stopPropagation()
        return
      end
      local curNode = self.model:GetCurNode()
      if curNode:GetInstanceId() == self.targetMoveData.targetId and self.targetMoveData.insertType ~= SceneTreeDefine.NodeMoveMode.AsChild then
        self.targetMoveData = nil
        self:UpdateInsertState()
        context:stopPropagation()
        return
      end
      local targetNode = self.model:getNodeById(self.targetMoveData.targetId)
      local nodes = self.model:GetEnableEditNode(SceneTreeDefine.SceneTreeUIOpType.Move)
      if self.targetMoveData.insertType == SceneTreeDefine.NodeMoveMode.AsChild then
        for index, value in ipairs(nodes) do
          if self:GetNodeTreeHeight(value) + targetNode:GetLevel() > 5 then
            self.targetMoveData = nil
            self:UpdateInsertState()
            context:stopPropagation()
            return
          end
        end
      end
      self:OnDeleteNode({listNodes = nodes})
      if type(nodes) == "table" and self.targetMoveData.targetId then
        local proj = GetInst("SceneProjectMgr"):GetCurProject()
        local oldData = {}
        local newData = {}
        for index, value in ipairs(nodes) do
          local parent = value:GetParent()
          table.insert(oldData, {
            objId = value:GetInstanceId(),
            parentid = parent and parent:GetInstanceId(),
            sortIndex = value:GetSortInParent()
          })
        end
        for index, value in ipairs(nodes) do
          proj:MoveNodeTo(value, targetNode, self.targetMoveData.insertType)
        end
        for index, value in ipairs(nodes) do
          local parent = value:GetParent()
          table.insert(newData, {
            objId = value:GetInstanceId(),
            parentid = parent and parent:GetInstanceId(),
            sortIndex = value:GetSortInParent()
          })
        end
        local curCmd = ClassList.ScenetreeCmdNodeSortOrder.new({oldData = oldData, newData = newData})
        GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
        GetInst("SceneProjectMgr"):SaveCurProject()
      end
      self.targetMoveData = nil
      self:OnCreateNode({listNodes = nodes})
    elseif not self.isClicked and not self.isSlide then
      self:OnListItemClicked(node, context, true)
      self.isClicked = true
    end
    self.isDrag = false
    self.isSlide = false
    self:UnRegisterLongTouchTimer()
  end)
  local btnExpand = cell:getChild("btnExpand")
  if btnExpand.click_cb_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnExpand, btnExpand.click_cb_key)
    btnExpand.click_cb_key = nil
  end
  if btnExpand.click_cb_key2 then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnExpand, btnExpand.click_cb_key2)
    btnExpand.click_cb_key2 = nil
  end
  btnExpand.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(btnExpand, UIEventType_TouchEnd, function(obj, context)
    self:OnBtnExpandClicked(node)
    context:stopPropagation()
  end)
  btnExpand.click_cb_key2 = GetInst("MiniUIEventDispatcher"):addEventListener(btnExpand, UIEventType_TouchBegin, function(obj, context)
    context:stopPropagation()
  end)
  local menu = cell:getChild("menuset")
  if menu.click_cb_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(menu, menu.click_cb_key)
    menu.click_cb_key = nil
  end
  menu.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(menu, UIEventType_Click, function(obj, context)
    if obj then
      local offx = menu:getWidth()
      local pos = menu:localToGlobal({
        x = offx,
        y = menu:getHeight()
      })
      self.model:SetEditNode(sceneNode)
      self:OpenMenu(pos, SceneTreeDefine.SceneTreeMode.Normal, self.model:GetCurNode() == sceneNode)
    end
  end)
  local orderMenu = cell:getChild("menuset2")
  if orderMenu.click_cb_key2 then
    GetInst("MiniUIEventDispatcher"):removeEventListener(orderMenu, orderMenu.click_cb_key2)
    orderMenu.click_cb_key2 = nil
  end
  orderMenu.click_cb_key2 = GetInst("MiniUIEventDispatcher"):addEventListener(orderMenu, UIEventType_Click, function(obj, context)
    if obj then
      local offx = orderMenu:getWidth()
      local pos = orderMenu:localToGlobal({
        x = offx,
        y = orderMenu:getHeight()
      })
      self.model:SetTargetNode(sceneNode)
      local level = sceneNode:GetLevel()
      local nodes = self.model:GetEnableEditNode(SceneTreeDefine.SceneTreeUIOpType.Move)
      local hideAsChild = false
      if nodes then
        for index, value in ipairs(nodes) do
          if value:GetParent() and value:GetParent() == sceneNode then
            hideAsChild = true
            break
          end
        end
      end
      self:OpenMenu(pos, SceneTreeDefine.SceneTreeMode.SortOrder, self.model:GetCurNode() == sceneNode, level, hideAsChild)
    end
    context:stopPropagation()
  end)
  local arrow = cell:getChild("arrow")
  local btnExpand = cell:getChild("btnExpand")
  if sceneNode.children and #sceneNode.children > 0 then
    arrow:setVisible(true)
    btnExpand:setVisible(true)
    if not node:isExpanded() then
      arrow:setRotation(-90)
    else
      arrow:setRotation(0)
    end
  else
    btnExpand:setVisible(false)
    arrow:setVisible(false)
  end
  local selectcontroller = cell:getController("c1")
  if self.model:IsSelectNode(instanceid) then
    selectcontroller:setSelectedIndex(1)
  else
    selectcontroller:setSelectedIndex(0)
  end
  local statecontroller = cell:getController("state")
  if self.model:GetSceneTreeMode() == SceneTreeDefine.SceneTreeMode.MultiSelect then
    statecontroller:setSelectedIndex(1)
  else
    statecontroller:setSelectedIndex(0)
  end
end

function SceneTreeMainCtrl:OpenMenu(pos, openType, isRoot, level, hideAsChild)
  level = level or 1
  local selectNodes = self.model:GetSelectNode()
  local count = 0
  if selectNodes then
    for key, value in pairs(selectNodes) do
      count = count + 1
      if 1 < count then
        break
      end
    end
  end
  if selectNodes and count == 1 then
    self.view:OpenMenu(pos, openType, isRoot, level, hideAsChild)
  end
end

function SceneTreeMainCtrl:OnBtnMultiselectClicked()
  if self.model:GetSceneTreeMode() ~= SceneTreeDefine.SceneTreeMode.MultiSelect then
    self.model:SetSceneTreeMode(SceneTreeDefine.SceneTreeMode.MultiSelect)
  else
    local selectList = {}
    for k, v in pairs(self.nodeList) do
      local otherNode = v:getCell()
      local id = v:getData()
      if otherNode and id then
        local btnCheck = otherNode:getChild("btnCheck")
        if btnCheck:isSelected() then
          table.insert(selectList, id)
        end
      end
    end
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    for index, value in ipairs(selectList) do
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, value, true)
    end
    self.model:SetSceneTreeMode(SceneTreeDefine.SceneTreeMode.Normal)
  end
  self:FreshView()
end

function SceneTreeMainCtrl:OnBtnShrinkClicked()
  self.view:CloseView()
  self.view:ShowEntry()
  self.model:SetIsShrink(true)
end

function SceneTreeMainCtrl:OnBtnTriggernewClicked()
  self:OnSelectChanged()
  local node = self.model:GetEnableEditNode(SceneTreeDefine.SceneTreeUIOpType.Add)
  if node and node:GetInstanceObj() then
    GetInst("SceneTreeInterface"):SetWaitAddNode(node)
  else
    GetInst("SceneTreeInterface"):SetWaitAddNode(nil)
  end
  local params = {
    mode = SceneEditorUIDef.EDIT_MODE.SCENE_TREE
  }
  params.menufilter = {
    [16] = SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL
  }
  params.from = SceneEditorUIDef.PLAY_OBJMODE_FROM.OBJLIST_SCENETREE
  
  function params.callback(objId)
    GetInst("SceneTreeInterface"):OpenSelectEffect()
    local incomingParam = self.model:GetRootParam()
    GetInst("SceneTreeInterface"):EnterSceneTreeMode(incomingParam)
    if objId then
      local node = self.model:getNodeById(objId)
      local curRoot = self.model:GetCurNode()
      if not curRoot then
        local data = {
          uuid = node.uuid
        }
        self._msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
        return
      end
      if GetInst("SceneTreeInterface"):GetWaitAddNode() then
        local waitAddNode = GetInst("SceneTreeInterface"):GetWaitAddNode()
        local waitAddNodeId = waitAddNode:GetInstanceId()
        if node and self.nodeList[waitAddNodeId] then
          self:AddTreeNode(node, self.nodeList[waitAddNodeId], true)
        end
      end
    elseif GetInst("SceneTreeInterface"):GetWaitAddNode() then
      local waitAddNode = GetInst("SceneTreeInterface"):GetWaitAddNode()
      local waitAddNodeId = waitAddNode:GetInstanceId()
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, waitAddNodeId)
    end
    GetInst("SceneTreeInterface"):SetWaitAddNode(nil)
    self.view:ShowView()
    self.view:CloseEntry()
    self.view:CloseMenu()
    self:FreshView()
  end
  
  self.view:CloseView()
  self.view:CloseEntry()
  GetInst("SceneTreeInterface"):CloseSelectEffect()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.enter_objplace_mode, params)
end

function SceneTreeMainCtrl:OnBtnMaskClicked()
  self.view:CloseMenu()
end

function SceneTreeMainCtrl:OnMenuBtn1Clicked()
  local selectNodes = self.model:GetSelectNode()
  local count = 0
  local sceneNode
  if selectNodes then
    for key, value in pairs(selectNodes) do
      count = count + 1
      sceneNode = value
      if 1 < count then
        break
      end
    end
  end
  if count == 1 then
    local data = {
      instanceid = sceneNode:GetInstanceId() or 0,
      uuid = sceneNode.uuid,
      resourceName = sceneNode.name,
      menuType = 7
    }
    GetInst("WorldObjDataManager"):SetCurMenuSelectObj(data)
    local param = {
      midCallback = function(str)
        str = string.gsub(str, "^%s*(.-)%s*$", "%1")
        if str and type(str) == "string" and str ~= "" then
          local data = GetInst("WorldObjDataManager"):TriggerObjRename(str)
          if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
            local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
            msgHandler:dispatcher(SceneTreeDefine.common.rename_node)
          end
        end
      end,
      showText = ""
    }
    param.showText = sceneNode.name
    GetInst("ComDiaLogMgr"):ShowInputDialog(param)
  end
end

function SceneTreeMainCtrl:OnMenuBtn2Clicked()
  local param = {
    type = "emptyNode",
    objId = -1,
    fromMenu = true
  }
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_delete, param)
end

function SceneTreeMainCtrl:OnMenuBtn3Clicked()
  self.model:SetSceneTreeMode(SceneTreeDefine.SceneTreeMode.SortOrder)
  self:FreshView()
end

function SceneTreeMainCtrl:OnMenuBtn4Clicked()
  local targetNode = self.model:GetTargetNode()
  local nodes = self.model:GetEnableEditNode(SceneTreeDefine.SceneTreeUIOpType.Move)
  if type(nodes) == "table" and targetNode then
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    local oldData = {}
    local newData = {}
    for index, value in ipairs(nodes) do
      local parent = value:GetParent()
      table.insert(oldData, {
        objId = value:GetInstanceId(),
        parentid = parent and parent:GetInstanceId(),
        sortIndex = value:GetSortInParent()
      })
    end
    for index, value in ipairs(nodes) do
      proj:MoveNodeTo(value, targetNode, SceneTreeDefine.NodeMoveMode.Down)
    end
    for index, value in ipairs(nodes) do
      local parent = value:GetParent()
      table.insert(newData, {
        objId = value:GetInstanceId(),
        parentid = parent and parent:GetInstanceId(),
        sortIndex = value:GetSortInParent()
      })
    end
    local curCmd = ClassList.ScenetreeCmdNodeSortOrder.new({oldData = oldData, newData = newData})
    GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
    GetInst("SceneProjectMgr"):SaveCurProject()
  end
  self:InitView()
end

function SceneTreeMainCtrl:OnMenuBtn5Clicked()
  local targetNode = self.model:GetTargetNode()
  local nodes = self.model:GetEnableEditNode(SceneTreeDefine.SceneTreeUIOpType.Move)
  if type(nodes) == "table" and targetNode then
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    local oldData = {}
    local newData = {}
    for index, value in ipairs(nodes) do
      local parent = value:GetParent()
      table.insert(oldData, {
        objId = value:GetInstanceId(),
        parentid = parent and parent:GetInstanceId(),
        sortIndex = value:GetSortInParent()
      })
    end
    for index, value in ipairs(nodes) do
      proj:MoveNodeTo(value, targetNode, SceneTreeDefine.NodeMoveMode.Up)
    end
    for index, value in ipairs(nodes) do
      local parent = value:GetParent()
      table.insert(newData, {
        objId = value:GetInstanceId(),
        parentid = parent and parent:GetInstanceId(),
        sortIndex = value:GetSortInParent()
      })
    end
    local curCmd = ClassList.ScenetreeCmdNodeSortOrder.new({oldData = oldData, newData = newData})
    GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
    GetInst("SceneProjectMgr"):SaveCurProject()
  end
  self:InitView()
end

function SceneTreeMainCtrl:OnMenuBtn6Clicked()
  local targetNode = self.model:GetTargetNode()
  local nodes = self.model:GetEnableEditNode(SceneTreeDefine.SceneTreeUIOpType.Move)
  if type(nodes) == "table" and targetNode then
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    local oldData = {}
    local newData = {}
    for index, value in ipairs(nodes) do
      local parent = value:GetParent()
      table.insert(oldData, {
        objId = value:GetInstanceId(),
        parentid = parent and parent:GetInstanceId(),
        sortIndex = value:GetSortInParent()
      })
    end
    for index, value in ipairs(nodes) do
      proj:MoveNodeTo(value, targetNode, SceneTreeDefine.NodeMoveMode.AsChild)
    end
    for index, value in ipairs(nodes) do
      local parent = value:GetParent()
      table.insert(newData, {
        objId = value:GetInstanceId(),
        parentid = parent and parent:GetInstanceId(),
        sortIndex = value:GetSortInParent()
      })
    end
    local curCmd = ClassList.ScenetreeCmdNodeSortOrder.new({oldData = oldData, newData = newData})
    GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
    GetInst("SceneProjectMgr"):SaveCurProject()
  end
  self:InitView()
end

function SceneTreeMainCtrl:OnListItemClicked(obj, context, singleSelect)
  if self.model:GetSceneTreeMode() ~= SceneTreeDefine.SceneTreeMode.Normal then
    return
  end
  local id = obj:getData()
  if not singleSelect and self.model:IsSelectNode(id) then
    return
  end
  local lCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
  local rCtrlIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
  local ctrlIsDown = lCtrlIsDown or rCtrlIsDown
  local data = {
    menuType = SceneEditorUIDef.OBJTYPE.NODE,
    instanceid = id
  }
  GetInst("WorldObjDataManager"):SetCuritemSelectObj(data, true, ctrlIsDown)
end

function SceneTreeMainCtrl:OnBtnCancelClicked()
  self.model:SetSceneTreeMode(SceneTreeDefine.SceneTreeMode.Normal)
  self:FreshView()
end

function SceneTreeMainCtrl:OnItemExpandBtnClicked(index)
  self.model:SetNodeExpand(index, not self.model:IsNodeExpand(index))
  self:FreshView()
end

function SceneTreeMainCtrl:OnBtnEntryClicked()
  self.view:ShowView()
  self.view:CloseEntry()
  self.model:SetIsShrink(false)
end

function SceneTreeMainCtrl:OnRevokeBtnClicked()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.back)
end

function SceneTreeMainCtrl:OnRecoveryBtnClicked()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.forward)
end

function SceneTreeMainCtrl:OnBtnExpandClicked(node)
  node:setExpaned(not node:isExpanded())
end

function SceneTreeMainCtrl:OnItemCheckBtnClicked(obj, node)
  obj:setSelected(not obj:isSelected())
end

function SceneTreeMainCtrl:OnSelectChanged()
  local curGame = ClientGameMgr:getCurGame()
  if curGame and curGame.GetSelectSceneNode then
    local selectNodeArry = curGame:GetSelectSceneNode()
    local arraySize = selectNodeArry:size()
    self.model:ClearSelectNodes()
    if arraySize == 0 then
      self.view:CloseMenu()
    end
    if arraySize == 0 and self.model:GetSceneTreeMode() == SceneTreeDefine.SceneTreeMode.SortOrder then
      self.model:SetSceneTreeMode(SceneTreeDefine.SceneTreeMode.Normal)
      self:FreshView()
      return
    end
    for index = 0, arraySize - 1 do
      local selectNode = selectNodeArry[index]
      if selectNode and selectNode.objid then
        local sceneNode = self.model:getNodeById(selectNode.objid)
        self.model:AddSelectNode(sceneNode)
      end
    end
    for k, v in pairs(self.nodeList) do
      local otherNode = v:getCell()
      if otherNode then
        local c1 = otherNode:getController("c1")
        if self.model:IsSelectNode(k) then
          c1:setSelectedIndex(1)
        else
          c1:setSelectedIndex(0)
        end
        local btnCheck = otherNode:getChild("btnCheck")
        btnCheck:setSelected(self.model:IsSelectNode(k))
      end
    end
  end
  self:ExpandSelectNode()
end

function SceneTreeMainCtrl:OnDeleteNode(param)
  if not GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    return
  end
  local curNode = self.model:GetCurNode()
  if not curNode then
    return
  end
  local listNodes = param.listNodes
  if listNodes and 0 < #listNodes then
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    if proj then
      if GetInst("SceneTreeInterface"):IsSceneProject(proj) then
        local scene = proj:GetScene()
        if scene and not scene:FindChild(curNode.uuid) then
          local mainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
          if mainFrame and mainFrame:BackActionCall() then
            return
          end
        end
      else
        local root = proj:GetRoot()
        if not root or root.uuid ~= curNode.uuid then
          local data = {uuid = 0}
          self._msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
        end
      end
    end
    for i, node in ipairs(listNodes) do
      local id = node:GetInstanceId()
      if id and self.nodeList[id] then
        local treeNode = self.nodeList[id]
        local parent = treeNode:getParent()
        if parent then
          local childIndex = parent:getChildIndex(treeNode)
          if 0 <= childIndex then
            parent:removeChildAt(childIndex)
          end
        end
        self.nodeList[id] = nil
      end
    end
    for key, value in pairs(self.nodeList) do
      local treeNode = tolua.cast(value, "miniui.GTreeNode")
      if not treeNode then
        self.nodeList[key] = nil
      else
        local sceneNode = self.model:getNodeById(key)
        if sceneNode and sceneNode:GetInstanceObj() then
          self:renderTreeNode(treeNode)
        else
          local parent = treeNode:getParent()
          if parent then
            local childIndex = parent:getChildIndex(treeNode)
            if 0 <= childIndex then
              parent:removeChildAt(childIndex)
            end
          end
          self.nodeList[key] = nil
        end
      end
    end
  end
end

function SceneTreeMainCtrl:OnCopyNode()
  if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    self:InitView()
  end
end

function SceneTreeMainCtrl:OnCmdUpdate()
  if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    local incomingParam = self.model:GetRootParam()
    self.model:UpdateData(incomingParam)
    self:InitView()
  end
end

function SceneTreeMainCtrl:OnRenameNode()
  if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    self:FreshView()
    local sceneNode = self.model:GetCurNode()
    if sceneNode and sceneNode.name then
      self.view:FreshTitle(sceneNode.name)
    end
  end
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj and GetInst("SceneTreeInterface"):IsScenePrefab(proj) then
    local sceneNode = self.model:GetCurNode()
    if sceneNode and sceneNode.name then
      proj.name = sceneNode.name
    end
  end
end

function SceneTreeMainCtrl:OnShowInspector()
  self.view:CloseView()
  self.view:CloseEntry()
end

function SceneTreeMainCtrl:OnHideInspector()
  if GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    local isShrink = self.model:GetIsShrink()
    self.view:ShowView(isShrink)
    self:FreshView()
  end
end

function SceneTreeMainCtrl:TreeNodesMove(gPos)
  local pos = self.widgets.itemList:globalToLocal(gPos)
  local children = self.widgets.itemList:getChildren()
  if pos.x < 0 or pos.x > self.widgets.itemList:getSize().width or #children == 0 then
    return
  end
  local childPos
  pos = children[1]:globalToLocal(gPos)
  local offsetY = 5
  local targetId = 0
  local insertType = 0
  local cellSize = children[1]:getSize()
  for idx, child in ipairs(children) do
    child = tolua.cast(child, "miniui.GComponent")
    childPos = child:getPosition()
    if childPos.y + offsetY <= pos.y and childPos.y + cellSize.height - offsetY >= pos.y then
      targetId = child:getCustomData()
      insertType = SceneTreeDefine.NodeMoveMode.AsChild
      break
    elseif childPos.y + offsetY > pos.y and childPos.y - offsetY <= pos.y then
      targetId = child:getCustomData()
      insertType = SceneTreeDefine.NodeMoveMode.Up
      break
    elseif childPos.y + cellSize.height - offsetY < pos.y and childPos.y + cellSize.height + offsetY >= pos.y then
      targetId = child:getCustomData()
      insertType = SceneTreeDefine.NodeMoveMode.Down
      break
    end
  end
  if 0 < targetId and 0 < insertType then
    self.targetMoveData = {targetId = targetId, insertType = insertType}
  else
    self.targetMoveData = nil
  end
  self:UpdateInsertState()
end

function SceneTreeMainCtrl:UpdateInsertState()
  for key, value in pairs(self.nodeList) do
    local node = value:getCell()
    if node then
      node:getChild("line_up"):setVisible(false)
      node:getChild("line_down"):setVisible(false)
      local selectcontroller = node:getController("c1")
      if self.model:IsSelectNode(key) then
        selectcontroller:setSelectedIndex(1)
      else
        selectcontroller:setSelectedIndex(0)
      end
      if self.targetMoveData and self.targetMoveData.targetId == key then
        if self.targetMoveData.insertType == SceneTreeDefine.NodeMoveMode.AsChild then
          selectcontroller:setSelectedIndex(2)
        elseif self.targetMoveData.insertType == SceneTreeDefine.NodeMoveMode.Down then
          node:getChild("line_down"):setVisible(true)
        elseif self.targetMoveData.insertType == SceneTreeDefine.NodeMoveMode.Up then
          node:getChild("line_up"):setVisible(true)
        end
      end
    end
  end
end

function SceneTreeMainCtrl:UnRegisterLongTouchTimer()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
  self.isSelect = false
end

function SceneTreeMainCtrl:RegisterLongTouchTimer(node)
  self:UnRegisterLongTouchTimer()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.3 < dtime and not self.isSelect then
      GetClientInfo():vibrate(20)
      self.isSelect = true
      self:OnListItemClicked(node)
    end
    self:AdaptListSroll()
  end, 0.1, -1, 0.1, false)
end

function SceneTreeMainCtrl:AdaptListSroll()
  local pos = self.widgets.itemList:globalToLocal(self.curPos)
  if pos.y < 0 then
    self.widgets.itemList:getScrollPane():scrollUp(0.1)
  elseif pos.y > self.widgets.itemList:getSize().height then
    self.widgets.itemList:getScrollPane():scrollDown(0.1)
  end
end

function SceneTreeMainCtrl:OnWindowLostFocus()
  self.isDrag = false
  self.isSlide = false
  if self.isSelect then
    self.targetMoveData = nil
    self:UpdateInsertState()
  end
  self:UnRegisterLongTouchTimer()
end

function SceneTreeMainCtrl:RegisterUndoRedoBtn(param)
  if not param.undoBtn or not param.redoBtn then
    return
  end
  param.undoBtn:addClickListener(function(context)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "MINI_ADVANCEDMODECONSTRRCT_FUNCTIONBUTTON", "Undo", "click")
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.back)
    context:stopPropagation()
  end, 100)
  table.insert(self._undoBtnList, param.undoBtn)
  param.redoBtn:addClickListener(function(context)
    GetInst("UGCCommon"):UGCStandReportEvent("5008", "MINI_ADVANCEDMODECONSTRRCT_FUNCTIONBUTTON", "Redo", "click")
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.cmd.forward)
    context:stopPropagation()
  end, 100)
  table.insert(self._redoBtnList, param.redoBtn)
  local back = GetInst("SceneEditorCmdManager"):GetBackLeftNum() or 0
  local forward = GetInst("SceneEditorCmdManager"):GetForwardLeftNum() or 0
  param.undoBtn:setAlpha(back == 0 and 0.5 or 1)
  param.redoBtn:setAlpha(back == 0 and 0.5 or 1)
end

function SceneTreeMainCtrl:UnRegisterUndoRedoBtn(param)
  if not param.undoBtn or not param.redoBtn then
    return
  end
  for i, undoBtn in ipairs(self._undoBtnList) do
    if undoBtn == param.undoBtn then
      table.remove(self._undoBtnList, i)
      break
    end
  end
  for i, redoBtn in ipairs(self._redoBtnList) do
    if redoBtn == param.redoBtn then
      table.remove(self._redoBtnList, i)
      break
    end
  end
end

function SceneTreeMainCtrl:UpdateCmdLeftNum(param)
  local back = param.back or 0
  local forward = param.forward or 0
  for _, undoBtn in ipairs(self._undoBtnList) do
    if not tolua.isnull(undoBtn) then
      undoBtn:setAlpha(back == 0 and 0.5 or 1)
    end
  end
  for _, redoBtn in ipairs(self._redoBtnList) do
    if not tolua.isnull(redoBtn) then
      redoBtn:setAlpha(forward == 0 and 0.5 or 1)
    end
  end
end

function SceneTreeMainCtrl:OnCreateNode(params)
  if not GetInst("SceneTreeInterface"):IsInSceneTreeMode() then
    return
  end
  local listNodes = params.listNodes or {}
  local node = listNodes[1]
  local curRoot = self.model:GetCurNode()
  if not curRoot and node then
    local data = {
      uuid = node.uuid
    }
    self._msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
    return
  end
  for index, value in ipairs(listNodes) do
    local parent = value:GetParent()
    local id = value:GetInstanceId()
    if parent and self.nodeList[parent:GetInstanceId()] and not self.nodeList[id] then
      self:AddTreeNode(value, self.nodeList[parent:GetInstanceId()], true)
    end
  end
  self:FreshView()
end

function SceneTreeMainCtrl:GetNodeTreeHeight(node)
  local level = 1
  if node.children and #node.children > 0 then
    for index, value in ipairs(node.children) do
      local tmp = level + self:GetNodeTreeHeight(value)
      if level < tmp then
        level = tmp
      end
    end
  end
  return level
end
