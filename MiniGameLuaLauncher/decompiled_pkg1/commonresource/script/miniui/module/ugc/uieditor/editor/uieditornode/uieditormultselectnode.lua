local UIEditorMultSelectNode = ClassEx("UIEditorMultSelectNode", ClassList.UIEditorBaseNode)

function UIEditorMultSelectNode:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorMultSelectNode:initData(param)
  self._selectNodes = {}
  self._selectUIComponents = {}
  self._copyFrames = {}
  self._zoneAttrBegin = {}
  self._beginZoneRect = nil
  self._lastSelectId = nil
  self._mergeZoneNode = nil
  self._editorInfo = GetInst("UIEditorInfo")
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self._model:SetMultNode(self)
  self._editorInfo:SetMultNode(self)
end

function UIEditorMultSelectNode:initUI(param)
  self.parent = param.parent
  self.rootNode = GComponent:create()
  self.parent:addChild(self.rootNode)
  local size = self.parent:getSize()
  self.rootNode:setSize(size.width, size.height)
  self.rootNode:addRelation(self.parent, Width_RelationType)
  self.rootNode:addRelation(self.parent, Height_RelationType)
  self.rootNode:setName("UIEditorMultSelectNode")
  local spaceSelect = GLoader:create()
  spaceSelect:setIcon("ui://UIEditor/spaceSelect")
  spaceSelect:setVisible(false)
  spaceSelect:setFill(4)
  self.rootNode:addChild(spaceSelect)
  self.spaceSelect = spaceSelect
  local dragTip = UIPackage:createObject("UIEditor", "dragCmpTip")
  self.rootNode:addChild(dragTip)
  dragTip:setVisible(false)
  dragTip:setName("dragCmpTip")
  self.dragTip = dragTip
  self.dragTipDesc = dragTip:getChild("n44")
  self.dragTip:setSortingOrder(9999)
  self:registerMsg()
end

function UIEditorMultSelectNode:ClearUp()
  self._copyFrames = {}
  self._selectNodes = {}
  self._selectUIComponents = {}
  self._mergeZoneNode = nil
end

function UIEditorMultSelectNode:GetMegerZoneNode()
  return self._mergeZoneNode
end

function UIEditorMultSelectNode:AddUICopyFrame(id)
  if not id then
    return
  elseif self._copyFrames[id] then
    self._copyFrames[id]:SyncPos2Copy()
    return
  end
  local nodeData = self._model:getNodeById(id)
  if nodeData then
    local param = {
      nodeData = nodeData,
      parent = self._mergeZoneNode and self._mergeZoneNode.rootNode
    }
    local selCom = ClassList.UIEditorLookComponent.new(param)
    self._copyFrames[id] = selCom
  end
end

function UIEditorMultSelectNode:RemoveUICopyFrame(id)
  if not self._copyFrames[id] then
    return
  end
  local frame = self._copyFrames[id]
  if tolua.isnull(frame.rootNode) then
    self._copyFrames[id] = nil
    return
  end
  frame:RemoveSelect()
  self._copyFrames[id] = nil
end

function UIEditorMultSelectNode:SelectUI(id)
  if not id or self._selectUIComponents[id] then
    return
  end
  local editorMode = self._editorInfo:curEditorModel()
  local nodeData = self._model:getNodeById(id)
  if nodeData then
    local param = {
      manage = self,
      nodeData = nodeData,
      parent = self.rootNode,
      canDrage = editorMode == UIEditorDef.UIEDITOR_STATUS.normal
    }
    local selCom = ClassList.UIEditorComponentSel.new(param)
    self._selectUIComponents[id] = selCom
    nodeData.pComponentNode:beChoose()
  end
end

function UIEditorMultSelectNode:UNSelectUI(id)
  if not self._selectUIComponents[id] then
    return
  end
  local component = self._selectUIComponents[id]
  if tolua.isnull(component.rootNode) then
    self._selectUIComponents[id] = nil
    return
  end
  component:RemoveSelect()
  self._selectUIComponents[id] = nil
  local nodeData = self._model:getNodeById(id)
  if nodeData then
    nodeData.pComponentNode:removeChoose()
  end
end

function UIEditorMultSelectNode:GetZoneRect()
  if self._mergeZoneNode and tolua.isnull(self._mergeZoneNode) then
    return self._mergeZoneNode:GetRect()
  end
  return {
    x = 0,
    y = 0,
    width = 0,
    height = 0
  }
end

function UIEditorMultSelectNode:UpdateZoneRect()
  if self._mergeZoneNode and tolua.isnull(self._mergeZoneNode) then
    local rect = self:MergeZone(self._selectNodes)
    self._mergeZoneNode:UpdateRect(rect)
  end
end

function UIEditorMultSelectNode:UpdateSelComponents(param)
  local currentState = self._editorInfo:GetIsMultSelected()
  local removeIds = param.remove
  local selectIds = param.select
  for _, removeId in ipairs(removeIds) do
    self:UNSelectUI(removeId)
    self:RemoveUICopyFrame(removeId)
  end
  if currentState then
    local rect = self:MergeZone(selectIds)
    if not self._mergeZoneNode then
      local params = {
        rect = rect,
        manage = self,
        parent = self.rootNode,
        isBoardSelecting = self.selectParam.isBoardSelecting
      }
      local selCom = ClassList.UIEditorZoneSel.new(params)
      self._mergeZoneNode = selCom
    else
      self._mergeZoneNode:UpdateRect(rect)
    end
    for _, uiid in ipairs(selectIds) do
      self:UNSelectUI(uiid)
      self:AddUICopyFrame(uiid)
    end
    self._model:setCurrentNode()
  else
    if self._mergeZoneNode then
      if not tolua.isnull(self._mergeZoneNode.rootNode) then
        self._mergeZoneNode:RemoveSelect()
      end
      self._mergeZoneNode = nil
      self._copyFrames = {}
    end
    self:SelectUI(selectIds[1])
    self._model:setCurrentNode(selectIds[1])
  end
end

function UIEditorMultSelectNode:MergeZone(nodeIds)
  local rect = {}
  for i = 1, #nodeIds do
    local nodeData = self._model:getNodeById(nodeIds[i])
    if nodeData then
      local leftTopX, leftTopY, rightDownX, rightDownY = nodeData:GetGlobalRect()
      if rect.x == nil or leftTopX < rect.x then
        rect.x = leftTopX
      end
      if rect.y == nil or leftTopY < rect.y then
        rect.y = leftTopY
      end
      if rect.right == nil or rightDownX > rect.right then
        rect.right = rightDownX
      end
      if rect.bom == nil or rightDownY > rect.bom then
        rect.bom = rightDownY
      end
    end
  end
  return {
    x = math.floor(rect.x),
    y = math.floor(rect.y),
    width = math.ceil(rect.right - rect.x),
    height = math.ceil(rect.bom - rect.y)
  }
end

function UIEditorMultSelectNode:IsSelected(id)
  for key, value in ipairs(self._selectNodes) do
    if value == id then
      return true
    end
  end
  return false
end

function UIEditorMultSelectNode:RemoveSelectUINode(removeIdsTab, id)
  if id then
    for idx, value in ipairs(self._selectNodes) do
      if value == id then
        table.remove(self._selectNodes, idx)
        table.insert(removeIdsTab, id)
        break
      end
    end
  else
    for idx, value in ipairs(self._selectNodes) do
      table.insert(removeIdsTab, value)
    end
    self._selectNodes = {}
  end
end

function UIEditorMultSelectNode:CanSelect(id)
  if id ~= nil then
    return true
  end
end

function UIEditorMultSelectNode:WantSelectUI(param)
  local editorMode = self._editorInfo:curEditorModel()
  if UIEditorDef.UIEDITOR_STATUS.stateChoose == editorMode then
    return
  end
  local id = param.id
  local canMultSel = param.canMultSel and UIEditorDef.UIEDITOR_STATUS.normal == editorMode
  canMultSel = canMultSel or self._editorInfo:GetIsMultCheck()
  if param.canMultSel == nil then
    canMultSel = false
  end
  if id and type(id) ~= "table" and UIEditorDef.UIEDITOR_STATUS.choose == editorMode then
    local nodeData = self._model:getNodeById(id)
    if nodeData == nil or not self._editorInfo:canChoose(nodeData.uiType) then
      return
    end
  end
  self.selectParam = param
  self:SetUINodeBeChoice(id, canMultSel)
end

function UIEditorMultSelectNode:SetUINodeBeChoice(id_ids, canMultSel)
  local removeIdsTab = {}
  local param = {}
  if type(id_ids) == "table" then
    if self.selectParam.shift then
      local oldIds = {}
      for _, id in ipairs(self._selectNodes) do
        oldIds[id] = 1
      end
      for _, id in ipairs(id_ids) do
        if oldIds[id] ~= 1 then
          table.insert(self._selectNodes, id)
          oldIds[id] = 1
        end
      end
    else
      local newIdTab = GetInst("UIEditorFunction"):ListToTab(id_ids)
      for _, id in ipairs(self._selectNodes) do
        if newIdTab[id] ~= 1 then
          table.insert(removeIdsTab, id)
        end
      end
      local ids = id_ids
      self._selectNodes = deep_copy_table(ids)
    end
  else
    local id = id_ids
    if canMultSel then
      if self:IsSelected(id) then
        self:RemoveSelectUINode(removeIdsTab, id)
      elseif id == nil then
        self:RemoveSelectUINode(removeIdsTab)
      elseif self:CanSelect(id) then
        table.insert(self._selectNodes, id)
      end
    elseif self:IsSelected(id) and #self._selectNodes == 1 then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok, {
        noTip = self.selectParam and self.selectParam.noTip
      })
      return
    else
      self:RemoveSelectUINode(removeIdsTab)
      if self:CanSelect(id) then
        table.insert(self._selectNodes, id)
      end
    end
  end
  local flg = self:CheckMultState()
  local param = {
    hasChange = flg,
    remove = removeIdsTab,
    select = self._selectNodes,
    noTip = self.selectParam.noTip,
    isBoardSelecting = self.selectParam.isBoardSelecting,
    disableCanvasOpMove = self.selectParam.disableCanvasOpMove
  }
  self:UpdateSelComponents(param)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok, param)
  self:RefreshLayerCtrlState()
  if #self._selectNodes > 0 then
    self._lastSelectId = self._selectNodes[#self._selectNodes]
  else
    GetInst("UIEditorInfo"):SetIsMultCheck(false)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_mult_check_state_change)
  end
  self.selectParam = {}
end

function UIEditorMultSelectNode:CheckMultState()
  local oldState = self._editorInfo:GetIsMultSelected()
  local newState = false
  if #self._selectNodes > 1 then
    newState = true
  end
  if newState ~= oldState then
    self._editorInfo:SetIsMultSelected(newState)
    return true
  end
end

function UIEditorMultSelectNode:UpdateSelectUIByUiid(param)
  local uiid = param.uiid
  if uiid then
    local selUi = self._selectUIComponents[uiid]
    if not selUi or tolua.isnull(selUi.rootNode) then
      return
    end
    selUi:calRootPos()
  end
end

function UIEditorMultSelectNode:CheckUIIsSelect(uiid)
  if uiid then
    for idx, value in ipairs(self._selectNodes) do
      if value == uiid then
        return true
      end
    end
  end
  return false
end

function UIEditorMultSelectNode:GetSelectIds()
  return self._selectNodes or {}
end

function UIEditorMultSelectNode:GetLastSelectId()
  return self._lastSelectId
end

function UIEditorMultSelectNode:GetMenuTipsPos()
  if #self._selectNodes > 1 then
    if self._mergeZoneNode and not tolua.isnull(self._mergeZoneNode.rootNode) then
      return self._mergeZoneNode:GetMenuTipsPos()
    end
  elseif table.num_pairs(self._selectUIComponents) > 0 then
    local uiid, selCom = next(self._selectUIComponents)
    return selCom:GetMenuTipsPos()
  end
  return nil
end

function UIEditorMultSelectNode:RecordZoneUIAttr()
  self._zoneAttrBegin = self:CopyZoneUIAttr()
end

function UIEditorMultSelectNode:CopyZoneUIAttr()
  local ret = {}
  local nodeIds = self._selectNodes
  for i = 1, #nodeIds do
    local nodeData = self._model:getNodeById(nodeIds[i])
    ret[nodeData.id] = {
      x = nodeData.attrs.x,
      y = nodeData.attrs.y,
      width = nodeData.attrs.width,
      height = nodeData.attrs.height
    }
  end
  return ret
end

function UIEditorMultSelectNode:SyncUINodeFromLookComponent()
  local _, sortIds = GetInst("UIEditorFunction"):GetChildresIndexByIds(self._selectNodes)
  local frames = self._copyFrames
  for _, id in ipairs(sortIds) do
    frames[id]:SyncPos2UI()
  end
end

function UIEditorMultSelectNode:EndCtrl()
  if table.num_pairs(self._zoneAttrBegin) > 0 then
    local params = self:CreateCmdCommParam()
    params.oldData = self._zoneAttrBegin
    params.newData = self:CopyZoneUIAttr()
    local cmdDrag = ClassList.UIEditorCmdMultDrag.new(params)
    self:ExecuteCmd(cmdDrag)
  end
  self._zoneAttrBegin = {}
end

function UIEditorMultSelectNode:ExecuteCmd(cmd)
  local mgr = self._editorInfo:GetCmdManager()
  mgr:ExecuteCmd(cmd)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_revoke, {
    isCanRevoke = mgr:IsCanRevoke(),
    isCanCancelRevoke = mgr:IsCanCancelRevoke()
  })
end

function UIEditorMultSelectNode:Revoke()
  local mgr = self._editorInfo:GetCmdManager()
  mgr:Revoke()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_revoke, {
    isCanRevoke = mgr:IsCanRevoke(),
    isCanCancelRevoke = mgr:IsCanCancelRevoke()
  })
end

function UIEditorMultSelectNode:CancelRevoke()
  local mgr = self._editorInfo:GetCmdManager()
  mgr:CancelRevoke()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.change_revoke, {
    isCanRevoke = mgr:IsCanRevoke(),
    isCanCancelRevoke = mgr:IsCanCancelRevoke()
  })
end

function UIEditorMultSelectNode:CreateCmdCommParam()
  local params = {}
  params.id = self._selectNodes
  params.optState = self._model:GetCurrentState()
  params.editorCtrl = self._editorInfo:GetEditorCtrl()
  params.multNode = self
  return params
end

function UIEditorMultSelectNode:Alignment(eventName)
  if self._editorInfo:GetIsMultSelected() then
    self:RecordZoneUIAttr()
    self:AlignmentMult(eventName)
    self:EndCtrl()
  else
    self:AlignmentSingle(eventName)
  end
end

function UIEditorMultSelectNode:AlignmentMult(eventName)
  local value1, value2, curValue, targetVal
  for _, uiid in pairs(self._selectNodes) do
    local nodeData = self._model:getNodeById(uiid)
    if nodeData then
      local rect = {
        nodeData:GetGlobalRect()
      }
      if UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_left == eventName then
        curValue = rect[1]
        if targetVal == nil or targetVal > curValue then
          targetVal = curValue
        end
      elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_h_center == eventName then
        local posX = rect[1]
        local posX2 = rect[3]
        if value1 == nil or value1 > posX then
          value1 = posX
        end
        if value2 == nil or value2 < posX2 then
          value2 = posX2
        end
      elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_right == eventName then
        curValue = rect[3]
        if targetVal == nil or targetVal < curValue then
          targetVal = curValue
        end
      elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_top == eventName then
        curValue = rect[2]
        if targetVal == nil or targetVal > curValue then
          targetVal = curValue
        end
      elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_v_center == eventName then
        local posY = rect[2]
        local posY2 = rect[4]
        if value1 == nil or value1 > posY then
          value1 = posY
        end
        if value2 == nil or value2 < posY2 then
          value2 = posY2
        end
      elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_bottom == eventName then
        curValue = rect[4]
        if targetVal == nil or targetVal < curValue then
          targetVal = curValue
        end
      end
    end
  end
  if UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_h_center == eventName or UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_v_center == eventName then
    targetVal = (value2 - value1) / 2 + value1
  end
  local _, sortIds = GetInst("UIEditorFunction"):GetChildresIndexByIds(self._selectNodes)
  for _, id in ipairs(sortIds) do
    local frame = self._copyFrames[id]
    local boxOffset = frame:GetBoxOffset()
    local nodeData = self._model:getNodeById(id)
    local rect = {
      nodeData:GetGlobalRect()
    }
    if UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_left == eventName then
      local pos = self.rootNode:localToGlobal({x = targetVal, y = 0})
      pos = self._mergeZoneNode.rootNode:globalToLocal(pos)
      pos = cc.pAdd(pos, boxOffset[1])
      frame.rootNode:setX(pos.x)
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_h_center == eventName then
      local width = rect[3] - rect[1]
      local pos = self.rootNode:localToGlobal({
        x = targetVal - width / 2,
        y = 0
      })
      pos = self._mergeZoneNode.rootNode:globalToLocal(pos)
      pos = cc.pAdd(pos, boxOffset[1])
      frame.rootNode:setX(pos.x)
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_right == eventName then
      local width = rect[3] - rect[1]
      local pos = self.rootNode:localToGlobal({
        x = targetVal - width,
        y = 0
      })
      pos = self._mergeZoneNode.rootNode:globalToLocal(pos)
      pos = cc.pAdd(pos, boxOffset[1])
      frame.rootNode:setX(pos.x)
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_top == eventName then
      local pos = self.rootNode:localToGlobal({x = 0, y = targetVal})
      pos = self._mergeZoneNode.rootNode:globalToLocal(pos)
      pos = cc.pAdd(pos, boxOffset[1])
      frame.rootNode:setY(pos.y)
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_v_center == eventName then
      local height = rect[4] - rect[2]
      local pos = self.rootNode:localToGlobal({
        x = 0,
        y = targetVal - height / 2
      })
      pos = self._mergeZoneNode.rootNode:globalToLocal(pos)
      pos = cc.pAdd(pos, boxOffset[1])
      frame.rootNode:setY(pos.y)
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_bottom == eventName then
      local height = rect[4] - rect[2]
      local pos = self.rootNode:localToGlobal({
        x = 0,
        y = targetVal - height
      })
      pos = self._mergeZoneNode.rootNode:globalToLocal(pos)
      pos = cc.pAdd(pos, boxOffset[1])
      frame.rootNode:setY(pos.y)
    end
    frame:SyncPos2UI()
  end
  self:UpdateZoneRect()
end

function UIEditorMultSelectNode:AveragePos(eventName)
  local function GetValue(uiid)
    local nodeData = self._model:getNodeById(uiid)
    
    if nodeData then
      local rect = {
        nodeData:GetGlobalRect()
      }
      if eventName == UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_h then
        return rect[1]
      else
        return rect[2]
      end
    end
    return 0
  end
  
  local function GetLength(uiid)
    local nodeData = self._model:getNodeById(uiid)
    if nodeData then
      local rect = {
        nodeData:GetGlobalRect()
      }
      if eventName == UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_h then
        return rect[3] - rect[1]
      else
        return rect[4] - rect[2]
      end
    end
    return 0
  end
  
  local function SetValue(frame, beginPos)
    local boxOffset = frame:GetBoxOffset()
    local pos
    if eventName == UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_h then
      pos = self.rootNode:localToGlobal({x = beginPos, y = 0})
    else
      pos = self.rootNode:localToGlobal({x = 0, y = beginPos})
    end
    pos = self._mergeZoneNode.rootNode:globalToLocal(pos)
    pos = cc.pAdd(pos, boxOffset[1])
    if eventName == UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_h then
      return frame.rootNode:setX(pos.x)
    else
      return frame.rootNode:setY(pos.y)
    end
  end
  
  local min = {}
  local max = {}
  local posData = {}
  for uiid, frame in pairs(self._copyFrames) do
    local value = GetValue(uiid)
    local length = GetLength(uiid)
    if min.value == nil or value < min.value then
      min.value = value
      min.uiid = uiid
    end
    if max.value == nil or value > max.value then
      max.value = value
      max.uiid = uiid
    end
    posData[uiid] = {value = value, length = length}
  end
  local nodeList = deep_copy_table(self._selectNodes)
  table.sort(nodeList, function(a, b)
    if a == min.uiid then
      return true
    elseif b == max.uiid then
      return true
    elseif posData[a].value < posData[b].value then
      return true
    elseif posData[a].value == posData[b].value then
      if posData[a].length < posData[b].length then
        return true
      elseif posData[a].length == posData[b].length then
        local numA = tonumber(string.sub(a, (string.find(a, "_") or 0) + 1))
        local numB = tonumber(string.sub(b, (string.find(b, "_") or 0) + 1))
        if numA < numB then
          return true
        end
      end
    end
  end)
  local allWidth = 0
  for i = 1, #nodeList - 1 do
    local before = nodeList[i]
    local second = nodeList[i + 1]
    allWidth = allWidth + posData[second].value - posData[before].value - posData[before].length
  end
  self:RecordZoneUIAttr()
  local offset = allWidth / (#nodeList - 1)
  local beforeUiid = nodeList[1]
  local beforeValue = posData[beforeUiid].value + posData[beforeUiid].length
  for i = 2, #nodeList - 1 do
    local uiid = nodeList[i]
    local begin = beforeValue + offset
    SetValue(self._copyFrames[uiid], begin)
    beforeValue = begin + posData[uiid].length
  end
  local _, sortIds = GetInst("UIEditorFunction"):GetChildresIndexByIds(self._selectNodes)
  for _, id in ipairs(sortIds) do
    self._copyFrames[id]:SyncPos2UI()
  end
  self:UpdateZoneRect()
  self:EndCtrl()
end

function UIEditorMultSelectNode:AlignmentSingle(eventName)
  local nodeData = self._model:getCurrentNodeData()
  if nodeData and nodeData.parent then
    if UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_left == eventName then
      local parent = nodeData.parent
      local parentGRect = {
        parent:GetGlobalRect()
      }
      local nodeGRect = {
        nodeData:GetGlobalRect()
      }
      local pos1 = self.rootNode:localToGlobal({
        x = parentGRect[1],
        y = 0
      })
      local pos2 = self.rootNode:localToGlobal({
        x = nodeGRect[1],
        y = 0
      })
      local pos3 = parent.pComponentNode.rootNode:globalToLocal({
        x = pos1.x,
        y = 0
      })
      local pos4 = parent.pComponentNode.rootNode:globalToLocal({
        x = pos2.x,
        y = 0
      })
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {
        x = nodeData.attrs.x + pos3.x - pos4.x,
        y = nodeData.attrs.y + pos3.y - pos4.y
      })
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_h_center == eventName then
      local parent = nodeData.parent
      local parentGRect = {
        parent:GetGlobalRect()
      }
      local nodeGRect = {
        nodeData:GetGlobalRect()
      }
      local midPosX = (parentGRect[3] - parentGRect[1]) / 2 + parentGRect[1] - (nodeGRect[3] - nodeGRect[1]) / 2
      local pos1 = self.rootNode:localToGlobal({x = midPosX, y = 0})
      local pos2 = self.rootNode:localToGlobal({
        x = nodeGRect[1],
        y = 0
      })
      local pos3 = parent.pComponentNode.rootNode:globalToLocal({
        x = pos1.x,
        y = 0
      })
      local pos4 = parent.pComponentNode.rootNode:globalToLocal({
        x = pos2.x,
        y = 0
      })
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {
        x = nodeData.attrs.x + pos3.x - pos4.x,
        y = nodeData.attrs.y + pos3.y - pos4.y
      })
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_right == eventName then
      local parent = nodeData.parent
      local parentGRect = {
        parent:GetGlobalRect()
      }
      local nodeGRect = {
        nodeData:GetGlobalRect()
      }
      local pos1 = self.rootNode:localToGlobal({
        x = parentGRect[3],
        y = 0
      })
      local pos2 = self.rootNode:localToGlobal({
        x = nodeGRect[3],
        y = 0
      })
      local pos3 = parent.pComponentNode.rootNode:globalToLocal({
        x = pos1.x,
        y = 0
      })
      local pos4 = parent.pComponentNode.rootNode:globalToLocal({
        x = pos2.x,
        y = 0
      })
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {
        x = nodeData.attrs.x + pos3.x - pos4.x,
        y = nodeData.attrs.y + pos3.y - pos4.y
      })
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_top == eventName then
      local parent = nodeData.parent
      local parentGRect = {
        parent:GetGlobalRect()
      }
      local nodeGRect = {
        nodeData:GetGlobalRect()
      }
      local pos1 = self.rootNode:localToGlobal({
        x = 0,
        y = parentGRect[2]
      })
      local pos2 = self.rootNode:localToGlobal({
        x = 0,
        y = nodeGRect[2]
      })
      local pos3 = parent.pComponentNode.rootNode:globalToLocal({
        x = 0,
        y = pos1.y
      })
      local pos4 = parent.pComponentNode.rootNode:globalToLocal({
        x = 0,
        y = pos2.y
      })
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {
        x = nodeData.attrs.x + pos3.x - pos4.x,
        y = nodeData.attrs.y + pos3.y - pos4.y
      })
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_v_center == eventName then
      local parent = nodeData.parent
      local parentGRect = {
        parent:GetGlobalRect()
      }
      local nodeGRect = {
        nodeData:GetGlobalRect()
      }
      local midPosY = (parentGRect[4] - parentGRect[2]) / 2 + parentGRect[2] - (nodeGRect[4] - nodeGRect[2]) / 2
      local pos1 = self.rootNode:localToGlobal({x = 0, y = midPosY})
      local pos2 = self.rootNode:localToGlobal({
        x = 0,
        y = nodeGRect[2]
      })
      local pos3 = parent.pComponentNode.rootNode:globalToLocal({
        x = 0,
        y = pos1.y
      })
      local pos4 = parent.pComponentNode.rootNode:globalToLocal({
        x = 0,
        y = pos2.y
      })
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {
        x = nodeData.attrs.x + pos3.x - pos4.x,
        y = nodeData.attrs.y + pos3.y - pos4.y
      })
    elseif UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_bottom == eventName then
      local parent = nodeData.parent
      local parentGRect = {
        parent:GetGlobalRect()
      }
      local nodeGRect = {
        nodeData:GetGlobalRect()
      }
      local pos1 = self.rootNode:localToGlobal({
        x = 0,
        y = parentGRect[4]
      })
      local pos2 = self.rootNode:localToGlobal({
        x = 0,
        y = nodeGRect[4]
      })
      local pos3 = parent.pComponentNode.rootNode:globalToLocal({
        x = 0,
        y = pos1.y
      })
      local pos4 = parent.pComponentNode.rootNode:globalToLocal({
        x = 0,
        y = pos2.y
      })
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {
        x = nodeData.attrs.x + pos3.x - pos4.x,
        y = nodeData.attrs.y + pos3.y - pos4.y
      })
    end
  end
end

function UIEditorMultSelectNode:AdjustLayer(eventName)
  local idsmap = {}
  for _, id in ipairs(self._selectNodes) do
    idsmap[id] = 1
  end
  local tab2 = {}
  local parentIds = {}
  for _, id in ipairs(self._selectNodes) do
    local nodeData = self._model:getNodeById(id)
    if nodeData and nodeData.parent and not tab2[nodeData.parent.id] then
      table.insert(parentIds, nodeData.parent.id)
      tab2[nodeData.parent.id] = 1
    end
  end
  local oldInfos = {}
  local changeParentList = {}
  local _, sortIds = GetInst("UIEditorFunction"):GetChildresIndexByIds(parentIds)
  for _, parentId in ipairs(sortIds) do
    local nodeData = self._model:getNodeById(parentId)
    if nodeData then
      local idxs = {}
      local children = nodeData.children or {}
      if eventName == UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_back or eventName == UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_back then
        for idx, child in ipairs(children) do
          if idsmap[child.id] == 1 then
            if 0 < #idxs then
              local theIdx = 1
              if eventName == UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_back then
                theIdx = #idxs
              end
              local info = {
                uiid = child.id,
                parentId = parentId,
                index = idxs[theIdx] - 1
              }
              table.insert(changeParentList, info)
              table.remove(idxs, theIdx)
              table.insert(idxs, idx)
              local oldInfo = {
                uiid = child.id,
                parentId = parentId,
                index = idx - 1
              }
              table.insert(oldInfos, 1, oldInfo)
            end
          else
            table.insert(idxs, idx)
          end
        end
      else
        local num = #children
        for idx = num, 1, -1 do
          local child = children[idx]
          if idsmap[child.id] == 1 then
            if 0 < #idxs then
              local theIdx = 1
              if eventName == UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_front then
                theIdx = #idxs
              end
              local info = {
                uiid = child.id,
                parentId = parentId,
                index = idxs[theIdx] - 1
              }
              table.insert(changeParentList, info)
              table.remove(idxs, theIdx)
              table.insert(idxs, idx)
              local oldInfo = {
                uiid = child.id,
                parentId = parentId,
                index = idx - 1
              }
              table.insert(oldInfos, 1, oldInfo)
            end
          else
            table.insert(idxs, idx)
          end
        end
      end
    end
  end
  local params = self:CreateCmdCommParam()
  params.oldData = oldInfos
  params.newData = changeParentList
  local cmdDrag = ClassList.UIEditorCmdMultLayerChange.new(params)
  self:ExecuteCmd(cmdDrag)
end

function UIEditorMultSelectNode:RefreshLayerCtrlState()
  local front, back, frontStep, backStep = false, false, false, false
  local idsmap = {}
  for _, id in ipairs(self._selectNodes) do
    idsmap[id] = 1
  end
  local tab2 = {}
  local parentIds = {}
  for _, id in ipairs(self._selectNodes) do
    local nodeData = self._model:getNodeById(id)
    if nodeData and nodeData.parent and not tab2[nodeData.parent.id] then
      table.insert(parentIds, nodeData.parent.id)
      tab2[nodeData.parent.id] = 1
    end
  end
  local _, sortIds = GetInst("UIEditorFunction"):GetChildresIndexByIds(parentIds)
  for _, id in ipairs(sortIds) do
    local nodeData = self._model:getNodeById(id)
    if nodeData then
      local offset = 0
      local children = nodeData.children or {}
      if not front then
        for idx, child in ipairs(children) do
          if idsmap[child.id] == 1 then
            offset = offset + 1
            if idx > offset then
              front = true
              frontStep = true
            end
          end
        end
      end
      if not back then
        offset = 0
        local num = #children
        for i = #children, 1, -1 do
          local child = children[i]
          if idsmap[child.id] == 1 then
            offset = offset + 1
            if offset <= num - i then
              back = true
              backStep = true
            end
          end
        end
      end
    end
  end
  local param = {
    back = front,
    front = back,
    backStep = frontStep,
    frontStep = backStep
  }
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_state_update, param)
end

function UIEditorMultSelectNode:CopyNodes()
  local model = self._model
  model:MakeStateInfoCache(model:GetCurrentState())
  local _, sortIds = GetInst("UIEditorFunction"):GetChildresIndexByIds(self._selectNodes)
  local infos = {}
  for _, id in ipairs(sortIds) do
    local nodeData = model:getNodeById(id)
    if nodeData and nodeData.parent then
      local info = {}
      info.id = id
      info.parentId = nodeData.parent.id
      info.childIndex = 1
      info.nodeStates = {}
      for key, value in pairs(model.data.stateDatas) do
        local findNode, parent, index = model:GetNodeStateById(id, value)
        if index then
          info.childIndex = index
        end
        info.nodeStates[key] = model:NodeDataClone(findNode)
      end
      table.insert(infos, info)
    end
  end
  self.pastesInfos = infos
end

function UIEditorMultSelectNode:PasteNodes()
  local infos = self.pastesInfos
  if infos then
    local params = self:CreateCmdCommParam()
    params.pasteData = infos
    local cmdDrag = ClassList.UIEditorCmdMultPaste.new(params)
    self:ExecuteCmd(cmdDrag)
  end
  self.pastesInfos = nil
end

function UIEditorMultSelectNode:DeleteNodes()
  if #self._selectNodes > 1 then
    local _, sortIds = GetInst("UIEditorFunction"):GetChildresIndexByIds(self._selectNodes)
    local params = self:CreateCmdCommParam()
    params.uiids = deep_copy_table(sortIds)
    local cmdDrag = ClassList.UIEditorCmdMultDelete.new(params)
    self:ExecuteCmd(cmdDrag)
  end
end

function UIEditorMultSelectNode:CopyAndPaseNodes()
  self:CopyNodes()
  self:PasteNodes()
end

function UIEditorMultSelectNode:UpdateDragTip(params)
  local node = params.node
  if node and not tolua.isnull(node) then
    local gPos = node:localToGlobal({x = 0, y = 0})
    local lPos = self.rootNode:globalToLocal(gPos)
    self.dragTip:setPosition(lPos.x + 60, lPos.y - 80)
    self.dragTipDesc:setText(params and params.text or "")
    self.dragTip:setVisible(true)
  end
end

function UIEditorMultSelectNode:HideDragTip()
  self.dragTip:setVisible(false)
end

function UIEditorMultSelectNode:BoardMultSelectBegin(param)
  local gpos = param.pos
  local pos = self.rootNode:globalToLocal(gpos)
  self.spaceSelect:setPosition(pos.x, pos.y)
  self.spaceSelect:setSize(1, 1)
  self:WantSelectUI({})
  self.filterIds = GetInst("UIEditorFunction"):NotVisibleIdTable()
  self.boardMultSelBeginPos = pos
  self.boardMultSelCurPos = pos
  self.isIngBoardSelect = true
end

function UIEditorMultSelectNode:BoardMultSelectMove(param)
  if self.isIngBoardSelect then
    local gpos = param.pos
    local pos = self.rootNode:globalToLocal(gpos)
    if math.abs(pos.x - self.boardMultSelCurPos.x) < 4 and 4 > math.abs(pos.y - self.boardMultSelCurPos.y) then
      return
    end
    local width = pos.x - self.boardMultSelBeginPos.x
    local height = pos.y - self.boardMultSelBeginPos.y
    local piovtx = width < 0 and 1 or 0
    local piovty = height < 0 and 1 or 0
    self.spaceSelect:setPivot(piovtx, piovty, true)
    self.spaceSelect:setSize(math.abs(width), math.abs(height))
    local rect = {
      {
        x = self.boardMultSelBeginPos.x,
        y = self.boardMultSelBeginPos.y
      },
      {
        x = self.boardMultSelBeginPos.x + width,
        y = self.boardMultSelBeginPos.y + height
      }
    }
    if piovtx == 1 then
      rect[1].x, rect[2].x = rect[2].x, rect[1].x
    end
    if piovty == 1 then
      rect[1].y, rect[2].y = rect[2].y, rect[1].y
    end
    self.boardSelectRect = rect
    if math.abs(width) > 4 or math.abs(height) > 4 then
      self.spaceSelect:setVisible(true)
    end
    self:TimerForBoardSelect()
    
    function self:schedulerFunc()
      if self.spaceSelect:isVisible() then
        local ids = GetInst("UIEditorFunction"):GetIdsByMultSelectRect(rect, self.filterIds) or {}
        self:WantSelectUI({
          id = ids,
          isBoardSelecting = true,
          noTip = true
        })
      end
    end
    
    self.boardMultSelCurPos = pos
  end
end

function UIEditorMultSelectNode:TimerForBoardSelect(isStop)
  if isStop then
    if self.boardScheduler then
      GetInst("MiniUIScheduler"):unreg(self.boardScheduler)
      self.boardScheduler = nil
      self.schedulerFunc = nil
    end
  elseif not self.boardScheduler then
    self.boardScheduler = GetInst("MiniUIScheduler"):regGloabel(function()
      if self.schedulerFunc then
        self:schedulerFunc()
        self.schedulerFunc = nil
      end
    end, 0.2, 10000000, 0, false)
  end
end

function UIEditorMultSelectNode:BoardMultSelectEnd(param)
  self:TimerForBoardSelect(true)
  self.spaceSelect:setVisible(false)
  self.isIngBoardSelect = false
  self.filterIds = {}
end

function UIEditorMultSelectNode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.select_ui] = function(eventName, param)
      self:WantSelectUI(param or {})
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_delete] = function(eventName, param)
      self:WantSelectUI(param or {})
    end,
    [UIEditorMsg.UIEDITOR_MSG.update_select_ui] = function(eventName, param)
      self:UpdateSelectUIByUiid(param or {})
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin] = function(eventName, param)
      if self._mergeZoneNode and not tolua.isnull(self._mergeZoneNode.rootNode) then
        self._beginZoneRect = self._mergeZoneNode:GetRect()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_changing] = function(eventName, param)
      if self._mergeZoneNode and self._beginZoneRect then
        local rect = deep_copy_table(self._mergeZoneNode:GetRect())
        rect.x = param.x or rect.x
        rect.y = param.y or rect.y
        rect.width = param.width or rect.width
        rect.height = param.height or rect.height
        self._mergeZoneNode:ApapterNewRect(rect)
        self:SyncUINodeFromLookComponent()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end] = function(eventName, param)
      if self._beginZoneRect then
        local params = self:CreateCmdCommParam()
        params.oldData = self._beginZoneRect
        params.newData = self._mergeZoneNode:GetRect()
        params.newData.x = math.floor(params.newData.x)
        params.newData.y = math.floor(params.newData.y)
        params.newData.width = math.floor(params.newData.width)
        params.newData.height = math.floor(params.newData.height)
        local cmdDrag = ClassList.UIEditorCmdMultAttrChange.new(params)
        self:ExecuteCmd(cmdDrag)
      end
      self._beginZoneRect = nil
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_begin] = function(eventName, param)
      self:RecordZoneUIAttr()
      for _, uiid in ipairs(self._selectNodes) do
        local nodeData = self._model:getNodeById(uiid)
        if nodeData then
          self._editorInfo:GetEditorCtrl():SyncRelation(nodeData)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_move] = function(eventName, param)
      self:SyncUINodeFromLookComponent()
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_end] = function(eventName, param)
      self:EndCtrl()
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_update_size_ctrl] = function(eventName, param)
      if table.num_pairs(self._selectNodes) > 0 then
        local params = self:CreateCmdCommParam()
        local oldRect = self._mergeZoneNode:GetRect()
        params.oldData = oldRect
        params.newData = {
          x = param.x or oldRect.x,
          y = param.y or oldRect.y,
          width = param.width or oldRect.width,
          height = param.height or oldRect.height
        }
        local cmdDrag = ClassList.UIEditorCmdMultAttrChange.new(params)
        self:ExecuteCmd(cmdDrag)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_begin] = function(eventName, param)
      self:RecordZoneUIAttr()
      for _, uiid in ipairs(self._selectNodes) do
        local nodeData = self._model:getNodeById(uiid)
        if nodeData then
          self._editorInfo:GetEditorCtrl():SyncRelation(nodeData)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_move] = function(eventName, param)
      self:SyncUINodeFromLookComponent()
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_end] = function(eventName, param)
      self:EndCtrl()
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_left] = function(eventName, param)
      self:Alignment(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_h_center] = function(eventName, param)
      self:Alignment(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_right] = function(eventName, param)
      self:Alignment(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_top] = function(eventName, param)
      self:Alignment(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_v_center] = function(eventName, param)
      self:Alignment(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_bottom] = function(eventName, param)
      self:Alignment(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_h] = function(eventName, param)
      self:AveragePos(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_v] = function(eventName, param)
      self:AveragePos(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_front] = function(eventName, param)
      self:AdjustLayer(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_back] = function(eventName, param)
      self:AdjustLayer(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_front] = function(eventName, param)
      self:AdjustLayer(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_back] = function(eventName, param)
      self:AdjustLayer(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_mult_copy] = function(eventName, param)
      self:CopyNodes()
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_mult_delete] = function(eventName, param)
      self:DeleteNodes(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_mult_cut] = function(eventName, param)
      self.CopyNodes()
      self:DeleteNodes(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_mult_paste] = function(eventName, param)
      self:PasteNodes(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_mult_copy_and_paste] = function(eventName, param)
      self:CopyAndPaseNodes(eventName)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_mult_hide_show] = function(eventName, param)
      local params = self:CreateCmdCommParam()
      params.uiids = param.uiids
      params._visible = param.visible
      local cmdDrag = ClassList.UIEditorCmdMultVisible.new(params)
      self:ExecuteCmd(cmdDrag)
    end,
    [UIEditorMsg.UIEDITOR_MSG.drag_tip_update_desc] = function(eventName, param)
      self:UpdateDragTip(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.drag_tip_hide] = function(eventName, param)
      self:HideDragTip(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_multi_select_begin] = function(eventName, param)
      self:BoardMultSelectBegin(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_multi_select_move] = function(eventName, param)
      self:BoardMultSelectMove(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_multi_select_end] = function(eventName, param)
      self:BoardMultSelectEnd(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_layer_ctrl] = function(eventName, eventParam)
      local params = self:CreateCmdCommParam()
      params.oldData = {}
      params.newData = {}
      local ids = eventParam.ids
      local tmpIds = {}
      for i = #ids, 1, -1 do
        table.insert(tmpIds, ids[i])
      end
      ids = tmpIds
      local fillIn = -1
      local fillEnd = 1
      for i, id in ipairs(ids or {}) do
        local toUiid, newIndex, oldParentId, oldIndex = self._model:getChangeParentParam(id, eventParam.targetId, eventParam.opType)
        if not toUiid then
          local nodeData = self._model:getNodeById(id)
          local curIndex = nodeData.parent.pDevUINode:GetChildIndex(nodeData.pDevUINode)
          toUiid, newIndex, oldParentId, oldIndex = nodeData.parent.id, curIndex, nodeData.parent.id, curIndex
        end
        if toUiid then
          if oldParentId == toUiid then
            if newIndex <= oldIndex then
              fillIn = fillIn + 1
              oldIndex = oldIndex + fillIn
            elseif newIndex > oldIndex then
              fillEnd = fillEnd - 1
              newIndex = newIndex + fillEnd
            end
          end
          if oldIndex == -1 or newIndex == -1 then
            local a = 1
          end
          table.insert(params.oldData, 1, {
            to = oldParentId,
            index = oldIndex,
            move = id
          })
          table.insert(params.newData, {
            to = toUiid,
            index = newIndex,
            move = id
          })
        end
      end
      local cmdDrag = ClassList.UIEditorCmdMultChangeParent.new(params)
      self:ExecuteCmd(cmdDrag)
    end
  }
  return switch
end
