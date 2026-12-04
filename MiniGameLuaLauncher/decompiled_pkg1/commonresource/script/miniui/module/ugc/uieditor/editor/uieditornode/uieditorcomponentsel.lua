local UIEditorComponentSel = ClassEx("UIEditorComponentSel", ClassList.UIEditorBaseNode)

function UIEditorComponentSel:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorComponentSel:initData(param)
  self.parent = param.parent
  self.nodeData = param.nodeData
  self.editorInfo = GetInst("UIEditorInfo")
  self.selectImgs = {}
  self.isDraging = fals
  self.curChangeSizeMode = UIEditorDef.SIZE_CHANGE_MODE.free
  self.curWidthHeightPre = 1
  self.drageNodes = {}
  local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
  self.isEditorMod = UIEditorDef.UIEDITOR_STATUS.choose ~= curEditorModel and UIEditorDef.UIEDITOR_STATUS.stateChoose ~= curEditorModel
end

function UIEditorComponentSel:initUI(param)
  local rootNode = UIPackage:createObject("UIEditor", "selectCom")
  self.rootNode = rootNode
  self:registerMsg()
  self.rootNode:setName(self.nodeData.id .. "_sel")
  local frameBox = rootNode:getChild("n17")
  local sizeOffset = self:getSizeOffset()
  frameBox:setPosition(-sizeOffset / 2, -sizeOffset / 2)
  self.frameBox = frameBox
  rootNode:setSortingOrder(19)
  self.parent:addChild(rootNode)
  for index = 18, 25 do
    local selImage = rootNode:getChild("n" .. index)
    selImage:setVisible(false)
    table.insert(self.selectImgs, selImage)
  end
  for i = 1, 8 do
    local dragNode = rootNode:getChild("drag" .. i)
    table.insert(self.drageNodes, dragNode)
  end
  self.rotateShowNode = rootNode:getChild("rotateIcon")
  self.rotateNode = rootNode:getChild("rotateBtn")
  self.moveShowNode = rootNode:getChild("moveIcon")
  self.moveNode = rootNode:getChild("moveBtn")
  self.light = rootNode:getChild("op_light")
  self.mid = rootNode:getChild("mid")
  self:calRootPos()
  self:drageEventReg()
  self:CtrlUIEventReg()
  self:RefreshOpNodes()
  self:SyncNodePos()
end

function UIEditorComponentSel:OnExit()
  self.parent = nil
  self.nodeData = nil
  self.realParent = nil
end

function UIEditorComponentSel:getAngleByPos(p1, p2)
  local p = {}
  p.x = p2.x - p1.x
  p.y = p2.y - p1.y
  local r = math.atan2(p.y, p.x) * 180 / math.pi
  return r
end

function UIEditorComponentSel:getDistance(pos1, pos2)
  local pos = {
    x = pos2.x - pos1.x,
    y = pos2.y - pos1.y
  }
  return math.sqrt(pos.x * pos.x + pos.y * pos.y)
end

function UIEditorComponentSel:RefreshOpNodes()
  local nodeData = self.nodeData
  if nodeData == nil then
    MiniLog("Error!", debug.traceback())
  end
  local width = nodeData.attrs.width
  local height = nodeData.attrs.height
  local value1, value2 = 40, 70
  local flg = {
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8
  }
  local ctrl = {1}
  if width > value1 and width <= value2 and height > value2 then
    flg = {
      1,
      3,
      4,
      5,
      6,
      8
    }
    ctrl = {1, 2}
  elseif width > value2 and height > value1 and height <= value2 then
    flg = {
      1,
      2,
      3,
      6,
      7,
      8
    }
    ctrl = {1, 2}
  elseif width > value1 and width <= value2 and height > value1 and height <= value2 then
    flg = {
      1,
      3,
      6,
      8
    }
    ctrl = {1, 2}
  elseif width <= value1 and height <= value1 then
    flg = {8}
    ctrl = {1, 2}
  elseif width <= value1 or height <= value1 then
    flg = {1, 8}
    ctrl = {1, 2}
  end
  for _, img in ipairs(self.selectImgs) do
    img:setVisible(false)
  end
  for _, drag in ipairs(self.drageNodes) do
    drag:setVisible(false)
  end
  if self.isEditorMod then
    for _, index in ipairs(flg) do
      local img = self.selectImgs[index]
      local drag = self.drageNodes[index]
      img:setVisible(true)
      drag:setVisible(true)
    end
  end
  local controler = self.rootNode:getController("twoBtnCtrl")
  if not self.isEditorMod then
    controler:setSelectedIndex(2)
  elseif 1 < #ctrl then
    controler:setSelectedIndex(1)
  else
    controler:setSelectedIndex(0)
  end
  self.light:setVisible(false)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.drag_tip_hide)
end

function UIEditorComponentSel:GetMenuTipsPos()
  local nodeData = self.nodeData
  local width = nodeData.attrs.width
  local height = nodeData.attrs.height + 70
  local pos0 = self.rootNode:localToGlobal(nodeData:GetPosByPivotToLocalToGlobal({x = 0, y = -10}))
  local pos1 = self.rootNode:localToGlobal(nodeData:GetPosByPivotToLocalToGlobal({x = width, y = -10}))
  local pos2 = self.rootNode:localToGlobal(nodeData:GetPosByPivotToLocalToGlobal({x = 0, y = height}))
  local pos3 = self.rootNode:localToGlobal(nodeData:GetPosByPivotToLocalToGlobal({x = width, y = height}))
  local minX = math.min(pos0.x, pos1.x, pos2.x, pos3.x)
  local maxX = math.max(pos0.x, pos1.x, pos2.x, pos3.x)
  local minY = math.min(pos0.y, pos1.y, pos2.y, pos3.y)
  local maxY = math.max(pos0.y, pos1.y, pos2.y, pos3.y)
  return {
    minX = minX,
    minY = minY,
    maxX = maxX,
    maxY = maxY
  }
end

function UIEditorComponentSel:calRootPos()
  local parent = self.parent
  local tmpParent = self.nodeData.pComponentNode and self.nodeData.pComponentNode.rootNode
  local nodeData = self.nodeData
  if not tolua.cast(tmpParent, "miniui.GObject") then
    print("the Node is moved", debug.traceback())
    self:removeSelf()
    return
  end
  local width = nodeData.attrs.width
  local height = nodeData.attrs.height
  local offset = 0
  if nodeData.uiType == UICOMPONENT_INPUT then
    offset = 6
  end
  local pos = tmpParent:localToGlobal({x = 0, y = offset})
  local pos1 = tmpParent:localToGlobal({
    x = 0,
    y = height + offset
  })
  local pos2 = tmpParent:localToGlobal({x = width, y = offset})
  pos = parent:globalToLocal(pos)
  pos1 = parent:globalToLocal(pos1)
  pos2 = parent:globalToLocal(pos2)
  self.rootNode:setPosition(pos.x, pos.y)
  local angle = math.floor(self:getAngleByPos(pos, pos2) + 0.5)
  local width = self:getDistance(pos, pos2)
  local height = self:getDistance(pos, pos1)
  self.frameBoxSize = {width = width, height = height}
  self.rootNode:setSize(width, height)
  self.rootNode:setRotation(angle)
  self.rootNode:setPivot(nodeData.attrs.pivotX, nodeData.attrs.pivotY, true)
  self.moveShowNode:setPosition(width / 2 + 32, height + 45)
  local pos = self.moveShowNode:getPosition()
  self.moveNode:setPosition(pos.x, pos.y)
end

function UIEditorComponentSel:SyncNodePos()
  threadpool:work(function()
    for i = 1, 8 do
      local pos = self.selectImgs[i]:getPosition()
      self.drageNodes[i]:setPosition(pos.x, pos.y)
    end
    local pos = self.rotateShowNode:getPosition()
    self.rotateNode:setPosition(pos.x, pos.y)
    local pos = self.moveShowNode:getPosition()
    self.moveNode:setPosition(pos.x, pos.y)
  end)
end

function UIEditorComponentSel:OpNodeCtrlWhenTouch(idx)
  idx = idx or 100
  local target
  for index, selImage in ipairs(self.selectImgs) do
    selImage:setVisible(index == idx)
    if index == idx then
      target = selImage
    end
  end
  for index, drag in ipairs(self.drageNodes) do
    drag:setVisible(index == idx)
  end
  local controler = self.rootNode:getController("twoBtnCtrl")
  controler:setSelectedIndex(2)
  if idx == 9 then
    target = self.selectImgs[8]
  elseif idx == 10 then
    local pivotX = self.nodeData.attrs.pivotX
    local pivotY = self.nodeData.attrs.pivotY
    local value = pivotY * 1000 + pivotX * 10
    local pivotDatas = {
      v_0 = 1,
      v_5 = 2,
      v_10 = 3,
      v_500 = 4,
      v_505 = -1,
      v_510 = 5,
      v_1000 = 6,
      v_1005 = 7,
      v_1010 = 8
    }
    local key = "v_" .. value
    if pivotDatas[key] ~= -1 then
      target = self.selectImgs[pivotDatas[key]]
    else
      target = self.mid
    end
  end
  if target then
    local pos = target:getPosition()
    self.light:setVisible(idx <= 8)
    self.light:setPosition(pos.x, pos.y)
    self.light:relations():clearAll()
    self.light:addRelation(target, Left_Left_RelationType)
    self.light:addRelation(target, Top_Top_RelationType)
  end
end

function UIEditorComponentSel:RefreshOpDesc()
  local strDesc
  local attrs = self.nodeData.attrs
  if self.drageIdx >= 1 and self.drageIdx <= 8 then
    strDesc = string.format("W:%d  H:%d", math.floor(attrs.width), math.floor(attrs.height))
  elseif self.drageIdx == 9 then
    strDesc = string.format("X:%d  Y:%d", math.floor(attrs.x), math.floor(attrs.y))
  elseif self.drageIdx == 10 then
    strDesc = string.format("%s:%d\194\176", GetS(12305), math.floor(attrs.angle))
  end
  if strDesc then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.drag_tip_update_desc, {
      text = strDesc,
      node = self.light
    })
  end
end

function UIEditorComponentSel:RegistTouchEvent(uiNode)
  self:AddEventListener(uiNode, UIEventType_TouchBegin, function(content)
    self.beginPos = content:getInput():getPosition()
    self.drageIdx = 9
    self.isDraging = true
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin)
    self.editorInfo:setDragingNodeStatus(true)
    self:OpNodeCtrlWhenTouch(self.drageIdx)
    content:stopPropagation()
  end)
  self:AddEventListener(uiNode, UIEventType_TouchMove, function(content)
    if self.isDraging then
      local curPos = content:getInput():getPosition()
      if not self.beginPos or math.abs(curPos.x - self.beginPos.x) >= 5 or 5 <= math.abs(curPos.y - self.beginPos.y) then
        self:calSizeChange(curPos, UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_move)
        self:RefreshOpDesc()
      end
      content:stopPropagation()
    end
  end)
  self:AddEventListener(uiNode, UIEventType_TouchEnd, function(content)
    if not self.isDraging then
      return
    end
    local curPos = content:getInput():getPosition()
    self.isDraging = false
    self.editorInfo:setDragingNodeStatus(false)
    self:calSizeChange(curPos, UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end_ctl)
    self:RefreshOpNodes()
    self:SyncNodePos()
    self.drageIdx = 0
    content:stopPropagation()
    self.beginPos = nil
  end)
  self:AddEventListener(uiNode, UIEventType_Click, function(content)
    content:stopPropagation()
  end)
end

function UIEditorComponentSel:drageEventReg()
  for index = 1, 8 do
    local node = self.drageNodes[index]
    self:AddEventListener(node, UIEventType_TouchBegin, function(content)
      self:touchBegin(content, index)
    end)
    self:AddEventListener(node, UIEventType_TouchMove, function(content)
      self:touchMove(content, index)
    end)
    self:AddEventListener(node, UIEventType_TouchEnd, function(content)
      self:touchEnd(content, index)
    end)
    self:AddEventListener(node, UIEventType_Click, function(content)
      content:stopPropagation()
    end)
  end
end

function UIEditorComponentSel:CtrlUIEventReg()
  local node = self.rotateNode
  self:AddEventListener(node, UIEventType_TouchBegin, function(content)
    if not self.isEditorMod then
      return
    end
    self.rotateIng = true
    self.drageIdx = 10
    self.editorInfo:setRotationNode(true)
    self.startRotationPos = content:getInput():getPosition()
    self.oldAngle = self.nodeData.attrs.angle
    self.nodePos = self.nodeData.pComponentNode.rootNode:getPosition()
    local parentNode = self.nodeData.parent
    self.startRotationLocalPos = parentNode:GetPosByPivotGlobalToLocal(parentNode.pComponentNode.rootNode:globalToLocal(self.startRotationPos))
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_start)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
    self:OpNodeCtrlWhenTouch(10)
    content:captureTouch()
    content:stopPropagation()
  end)
  self:AddEventListener(node, UIEventType_TouchMove, function(content)
    if self.rotateIng then
      local curPos = content:getInput():getPosition()
      if self.editorInfo:isRotationNode() and (math.abs(curPos.x - self.startRotationPos.x) >= 5 or math.abs(curPos.x - self.startRotationPos.x) >= 5) then
        self:calAngle(curPos)
        self:RefreshOpDesc()
      end
      content:stopPropagation()
    end
  end)
  self:AddEventListener(node, UIEventType_TouchEnd, function(content)
    if self.rotateIng then
      self.rotateIng = false
      local curPos = content:getInput():getPosition()
      self.editorInfo:setRotationNode(false)
      self:calAngle(curPos, true)
      self:OpNodeCtrlWhenTouch()
      self:RefreshOpNodes()
      self:SyncNodePos()
      self.editorInfo:setRotationNode(false)
      content:stopPropagation()
    end
  end)
  self:AddEventListener(node, UIEventType_Click, function(content)
    content:stopPropagation()
  end)
  self:RegistTouchEvent(self.moveNode)
end

function UIEditorComponentSel:calAngle(curPos, isEnd)
  local data = self.nodeData
  if data and data.pComponentNode and self.oldAngle then
    local parentNode = data.parent
    curPos = parentNode:GetPosByPivotGlobalToLocal(parentNode.pComponentNode.rootNode:globalToLocal(curPos))
    local newAngle = self:getAngle(self.nodePos, self.startRotationLocalPos, curPos)
    local retAngle = self.oldAngle + newAngle
    retAngle = math.floor(retAngle + 0.5) % 360
    if isEnd then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_end, retAngle)
    else
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag, retAngle)
    end
  end
end

function UIEditorComponentSel:getAngle(cen, first, second)
  local a = self:getDistance(cen, first)
  local b = self:getDistance(first, second)
  local c = self:getDistance(cen, second)
  local cosB = (a * a + c * c - b * b) / (2 * a * c)
  cosB = 1 <= cosB and 1 or cosB
  local rad = math.acos(cosB)
  local angle = math.deg(rad)
  local cenToFirst = {
    x = first.x - cen.x,
    y = first.y - cen.y
  }
  local cenToSecond = {
    x = second.x - cen.x,
    y = second.y - cen.y
  }
  local result = cenToFirst.x * cenToSecond.y - cenToFirst.y * cenToSecond.x
  angle = result < 0 and -angle or angle
  return angle
end

function UIEditorComponentSel:touchBegin(content, idx)
  local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
  if UIEditorDef.UIEDITOR_STATUS.choose == curEditorModel or UIEditorDef.UIEDITOR_STATUS.stateChoose == curEditorModel then
    return
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_touch_begin, {idx = idx})
  local node = self.drageNodes[idx]
  self.drageIdx = idx
  self.beginPos = content:getInput():getPosition()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin)
  self:OpNodeCtrlWhenTouch(idx)
  self.isDraging = true
  self.editorInfo:setDragingNodeStatus(true)
  local nodeData = self.nodeData
  if nodeData then
    local val = GetInst("UIEditorModelManager"):GetLastSizeChangeMode()
    self.curChangeSizeMode = (not val or val == 0) and UIEditorDef.SIZE_CHANGE_MODE.free or UIEditorDef.SIZE_CHANGE_MODE.percent
    if 0 >= nodeData.attrs.height or 0 >= nodeData.attrs.width then
      self.curWidthHeightPre = 1
    else
      self.curWidthHeightPre = nodeData.attrs.width / nodeData.attrs.height
    end
  end
  content:stopPropagation()
end

function UIEditorComponentSel:touchMove(content, index)
  if self.isDraging then
    local curPos = content:getInput():getPosition()
    threadpool:work(function()
      if not self.beginPos or math.abs(curPos.x - self.beginPos.x) >= 5 or 5 <= math.abs(curPos.y - self.beginPos.y) then
        self:calSizeChange(curPos, UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_move)
        self:RefreshOpDesc()
      end
    end)
  end
end

function UIEditorComponentSel:touchEnd(content, idx)
  if self.isDraging then
    local curPos = content:getInput():getPosition()
    threadpool:work(function()
      self.isDraging = false
      self.editorInfo:setDragingNodeStatus(false)
      self:calSizeChange(curPos, UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end_ctl)
      self:OpNodeCtrlWhenTouch()
      self:RefreshOpNodes()
      self:SyncNodePos()
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_touch_end)
    end)
    content:stopPropagation()
  end
end

function UIEditorComponentSel:getPivot(idx)
  local cfg = {
    {
      w = -1,
      h = -1,
      relativeP = {1, 1}
    },
    {
      w = 0,
      h = -1,
      relativeP = {0.5, 1}
    },
    {
      w = 1,
      h = -1,
      relativeP = {0, 1}
    },
    {
      w = -1,
      h = 0,
      relativeP = {1, 0.5}
    },
    {
      w = 1,
      h = 0,
      relativeP = {0, 0.5}
    },
    {
      w = -1,
      h = 1,
      relativeP = {1, 0}
    },
    {
      w = 0,
      h = 1,
      relativeP = {0.5, 0}
    },
    {
      w = 1,
      h = 1,
      relativeP = {0, 0}
    },
    {
      w = 0,
      h = 0,
      relativeP = {0, 0}
    }
  }
  return cfg[idx]
end

function UIEditorComponentSel:calSizeChange2(curPos, eventId)
  local data = self.nodeData
  local pivot = self:getPivot(self.drageIdx)
  if data and data.pComponentNode and pivot then
    local tmpRootNode = self.rootNode
    local oldPos = self.rootNode:getPosition()
    local oldSize = self.rootNode:getSize()
    local posX = oldPos.x
    local posY = oldPos.y
    local width = oldSize.width
    local height = oldSize.height
    local gCurPos = tmpRootNode:globalToLocal(curPos)
    local gBeginPos = tmpRootNode:globalToLocal(self.beginPos)
    local offsetX = gCurPos.x - gBeginPos.x
    local offsetY = gCurPos.y - gBeginPos.y
    local newWidth = width + offsetX * pivot.w
    local newHeight = height + offsetY * pivot.h
    if (self.drageIdx == 1 or self.drageIdx == 3 or self.drageIdx == 6 or self.drageIdx == 8) and UIEditorDef.SIZE_CHANGE_MODE.percent == self.curChangeSizeMode then
      local tmpWidth = 0 < width and width or 1
      local tmpHeight = 0 < height and height or 1
      local sWidth = newWidth / tmpWidth
      local sHeight = newHeight / tmpHeight
      local sameSize = sWidth > sHeight and sWidth or sHeight
      if sWidth < 1 or sHeight < 1 then
        sameSize = sWidth > sHeight and sHeight or sWidth
      end
      newWidth = math.floor(sameSize * tmpWidth)
      newHeight = math.floor(newWidth / self.curWidthHeightPre)
    end
    local oldPos = tmpRootNode:localToGlobal({
      x = pivot.relativeP[1] * width,
      y = pivot.relativeP[2] * height
    })
    local newPos = tmpRootNode:localToGlobal({
      x = pivot.relativeP[1] * math.floor(newWidth),
      y = pivot.relativeP[2] * math.floor(newHeight)
    })
    local invX = oldPos.x - newPos.x
    local invY = oldPos.y - newPos.y
    local newPosX = posX + invX
    local newPosY = posY + invY
    if self.drageIdx == 9 then
      newPosX = posX + offsetX
      newPosY = posY + offsetY
      newWidth = width
      newHeight = height
    end
    if eventId == UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end then
      newPosX = math.floor(newPosX)
      newPosY = math.floor(newPosY)
    end
    if 0 <= newWidth and 0 <= newHeight then
      self.rootNode:setSize(newWidth, newHeight)
      self.rootNode:setPosition(newPosX, newPosY)
      threadpool:wait(0.1)
      local pos = self.nodeData.pComponentNode.rootNode:getPosition()
      newPosX = pos.x
      newPosY = pos.y
      local size = self.nodeData.pComponentNode.rootNode:getSize()
      newWidth = size.width
      newHeight = size.height
      self:dispatcher(eventId, {
        width = math.floor(newWidth),
        height = math.floor(newHeight),
        x = newPosX,
        y = newPosY
      })
    else
      self:dispatcher(eventId, {
        width = width,
        height = height,
        x = posX,
        y = posY
      })
    end
    self.beginPos = curPos
  end
end

function UIEditorComponentSel:calSizeChange(curPos, eventId)
  local data = self.nodeData
  local pivot = self:getPivot(self.drageIdx)
  if data and data.pComponentNode and pivot then
    local tmpRootNode = data.pComponentNode.rootNode
    local posX = data.attrs.x
    local posY = data.attrs.y
    local width = data.attrs.width
    local height = data.attrs.height
    local gCurPos = tmpRootNode:globalToLocal(curPos)
    local gBeginPos = tmpRootNode:globalToLocal(self.beginPos)
    local offsetX = gCurPos.x - gBeginPos.x
    local offsetY = gCurPos.y - gBeginPos.y
    local newWidth = width + offsetX * pivot.w
    local newHeight = height + offsetY * pivot.h
    local newPosX, newPosY
    if self.drageIdx ~= 9 then
      if (self.drageIdx == 1 or self.drageIdx == 3 or self.drageIdx == 6 or self.drageIdx == 8) and UIEditorDef.SIZE_CHANGE_MODE.percent == self.curChangeSizeMode then
        local tmpWidth = 0 < width and width or 1
        local tmpHeight = 0 < height and height or 1
        local sWidth = newWidth / tmpWidth
        local sHeight = newHeight / tmpHeight
        local sameSize = sWidth > sHeight and sWidth or sHeight
        if sWidth <= 1 then
          sameSize = sWidth > sHeight and sHeight or sWidth
        end
        newWidth = math.floor(sameSize * tmpWidth)
        newHeight = math.floor(newWidth / self.curWidthHeightPre)
      end
      local pos1 = data:GetPosByPivotToLocalToGlobal({
        x = pivot.relativeP[1] * width,
        y = pivot.relativeP[2] * height
      })
      local oldPos = tmpRootNode:localToGlobal(pos1)
      local offsetWidth = math.floor(newWidth - width)
      local offsetHeight = math.floor(newHeight - height)
      local pos2 = data:GetPosByPivotToLocalToGlobal({
        x = pivot.relativeP[1] * math.floor(newWidth) - self.nodeData.attrs.pivotX * offsetWidth,
        y = pivot.relativeP[2] * math.floor(newHeight) - self.nodeData.attrs.pivotY * offsetHeight
      })
      local newPos = tmpRootNode:localToGlobal(pos2)
      local invX = oldPos.x - newPos.x
      local invY = oldPos.y - newPos.y
      if data.parent and data.parent.pComponentNode then
        local oldPosParent = data.parent.pComponentNode.rootNode:globalToLocal(oldPos)
        local newPosParent = data.parent.pComponentNode.rootNode:globalToLocal(newPos)
        oldPosParent = data.parent:GetPosByPivotGlobalToLocal(oldPosParent)
        newPosParent = data.parent:GetPosByPivotGlobalToLocal(newPosParent)
        invX = oldPosParent.x - newPosParent.x
        invY = oldPosParent.y - newPosParent.y
      end
      newPosX = posX + invX
      newPosY = posY + invY
    else
      local gCurPos = tmpRootNode:getParent():globalToLocal(curPos)
      local gBeginPos = tmpRootNode:getParent():globalToLocal(self.beginPos)
      local offsetX = gCurPos.x - gBeginPos.x
      local offsetY = gCurPos.y - gBeginPos.y
      newPosX = posX + offsetX
      newPosY = posY + offsetY
      newWidth = width
      newHeight = height
    end
    if eventId == UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end then
      newPosX = math.floor(newPosX)
      newPosY = math.floor(newPosY)
    end
    if 0 <= newWidth and 0 <= newHeight then
      self:dispatcher(eventId, {
        width = math.floor(newWidth),
        height = math.floor(newHeight),
        x = newPosX,
        y = newPosY
      })
    else
      self:dispatcher(eventId, {
        width = width,
        height = height,
        x = posX,
        y = posY
      })
    end
    self.beginPos = curPos
  end
end

function UIEditorComponentSel:getSizeOffset()
  local nodeData = self.nodeData
  local uiType = nodeData.uiType
  if UICOMPONENT_TEXTURE == uiType then
    return 2
  elseif UICOMPONENT_BUTTON == uiType then
    return 2
  elseif UICOMPONENT_LABEL == uiType then
    return 8
  elseif UICOMPONENT_INPUT == uiType then
    return 8
  end
  return 4
end

function UIEditorComponentSel:removeSelf()
  self.rootNode:removeFromParent()
end

function UIEditorComponentSel:RemoveSelect()
  self:removeSelf()
end

function UIEditorComponentSel:SetBgScale()
  local scale = GetInst("UIEditorInfo"):GetCanvasScale()
  if scale then
    for i = 1, 8 do
      self.selectImgs[i]:setScale(1 / scale, 1 / scale)
    end
    self.moveShowNode:setScale(1 / scale, 1 / scale)
    self.rotateShowNode:setScale(1 / scale, 1 / scale)
  end
end

function UIEditorComponentSel:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_bg_scale] = function(eventName, param)
      self:calRootPos()
      self:SetBgScale()
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_move] = function(eventName, param)
      self:calRootPos()
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_end] = function(eventName, param)
      self:calRootPos()
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      self.drageIdx = 9
      self:OpNodeCtrlWhenTouch(9)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_move] = function(eventName, param)
      self:RefreshOpDesc()
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      self:OpNodeCtrlWhenTouch()
      self:RefreshOpNodes()
      self:SyncNodePos()
      self.drageIdx = -1
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.drag_tip_hide)
    end
  }
  return switch
end
