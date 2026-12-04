local UIEditorLookComponent = ClassEx("UIEditorLookComponent", ClassList.UIEditorBaseNode)

function UIEditorLookComponent:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorLookComponent:initData(param)
  self.parent = param.parent
  self.nodeData = param.nodeData
  self.editorInfo = GetInst("UIEditorInfo")
  local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
  self.isNotEditorMod = UIEditorDef.UIEDITOR_STATUS.choose ~= curEditorModel and UIEditorDef.UIEDITOR_STATUS.stateChoose ~= curEditorModel
  self._globalRecord = {}
end

function UIEditorLookComponent:initUI()
  local rootNode = UIPackage:createObject("UIEditor", "ComponentCopy")
  self.rootNode = rootNode
  self.parent:addChild(rootNode)
  self:registerMsg()
  self.rootNode:setName(self.nodeData.id .. "_copy")
  self:RegistTouchEvent(self.rootNode)
  self:SyncPos2Copy()
  if not self.rootNode then
    Log("[UIEditorLookComponent:initUI]: self.rootNode is null")
    return
  end
end

function UIEditorLookComponent:OnExit()
  self.parent = nil
  self.nodeData = nil
  self.realParent = nil
end

function UIEditorLookComponent:getAngleByPos(p1, p2)
  local p = {}
  p.x = p2.x - p1.x
  p.y = p2.y - p1.y
  local r = math.atan2(p.y, p.x) * 180 / math.pi
  return r
end

function UIEditorLookComponent:getDistance(pos1, pos2)
  local pos = {
    x = pos2.x - pos1.x,
    y = pos2.y - pos1.y
  }
  return math.sqrt(pos.x * pos.x + pos.y * pos.y)
end

function UIEditorLookComponent:RegistTouchEvent(uiNode)
  self:AddEventListener(uiNode, UIEventType_TouchBegin, function(content)
    self.beginPos = content:getInput():getPosition()
    self.isMove = false
  end)
  self:AddEventListener(uiNode, UIEventType_TouchMove, function(content)
    local newPos = content:getInput():getPosition()
    if self.beginPos and (math.abs(newPos.x - self.beginPos.x) > 5 or 5 < math.abs(newPos.y - self.beginPos.y)) then
      self.isMove = true
    end
  end)
  self:AddEventListener(uiNode, UIEventType_Click, function(content)
    if not self.isMove then
      local lCtrlDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
      local rCtrlDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
      local lshiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LSHIFT)
      local rshiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RSHIFT)
      local isCheck = self.editorInfo:GetIsMultCheck()
      if lCtrlDown or rCtrlDown or lshiftIsDown or rshiftIsDown or isCheck then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
          id = self.nodeData.id,
          noTip = true,
          canMultSel = true
        })
        content:stopPropagation()
      end
    end
    self.isMove = false
    self.beginPos = nil
  end)
end

function UIEditorLookComponent:SyncPos2Copy()
  local parent = self.parent
  local nodeData = self.nodeData
  local uiNode = self.nodeData.pComponentNode and self.nodeData.pComponentNode.rootNode
  if tolua.isnull(uiNode) then
    print("the Node is moved", debug.traceback())
    self:removeSelf()
    return
  end
  local width = nodeData.attrs.width
  local height = nodeData.attrs.height
  local pos = uiNode:localToGlobal(nodeData:GetPosByPivotToLocalToGlobal({x = 0, y = 0}))
  local pos1 = uiNode:localToGlobal(nodeData:GetPosByPivotToLocalToGlobal({x = 0, y = height}))
  local pos2 = uiNode:localToGlobal(nodeData:GetPosByPivotToLocalToGlobal({x = width, y = 0}))
  pos = parent:globalToLocal(pos)
  pos1 = parent:globalToLocal(pos1)
  pos2 = parent:globalToLocal(pos2)
  self.rootNode:setPosition(pos.x, pos.y)
  local angle = math.floor(self:getAngleByPos(pos, pos2) + 0.5)
  self.rootNode:setSize(self:getDistance(pos, pos2), self:getDistance(pos, pos1))
  self.rootNode:setRotation(angle)
  self:CalOuterBoxOffset()
end

function UIEditorLookComponent:SyncPos2UI()
  local attrs = self.nodeData.attrs
  local size = self.rootNode:getSize()
  local gPos = self.rootNode:localToGlobal({
    x = size.width * attrs.pivotX,
    y = size.height * attrs.pivotY
  })
  local lPos = self.nodeData.parent:GetPosByPivotGlobalToLocal(self.nodeData.pComponentNode.rootNode:getParent():globalToLocal(gPos))
  local scaleX = self.nodeData.attrs.scaleX or 1
  local scaleY = self.nodeData.attrs.scaleY or 1
  local size = self.rootNode:getSize()
  local width = size.width / scaleX
  local height = size.height / scaleY
  self.nodeData:SetSize(width, height)
  self.nodeData:SetPosition(lPos.x, lPos.y)
  self.nodeData.pComponentNode:CalGlobalRect()
  local editorCtrl = self.editorInfo:GetEditorCtrl()
  editorCtrl:changeChildAttrBySizeChange(self.nodeData)
end

function UIEditorLookComponent:CalOuterBoxOffset()
  local size = self.rootNode:getSize()
  local pos = self.rootNode:getPosition()
  local pos1 = self.rootNode:localToGlobal({x = 0, y = 0})
  local pos2 = self.rootNode:localToGlobal({
    x = 0,
    y = size.height
  })
  local pos3 = self.rootNode:localToGlobal({
    x = size.width,
    y = 0
  })
  local pos4 = self.rootNode:localToGlobal({
    x = size.width,
    y = size.height
  })
  local pos5
  local minX = math.min(pos1.x, pos2.x, pos3.x, pos4.x)
  local minY = math.min(pos1.y, pos2.y, pos3.y, pos4.y)
  local maxX = math.max(pos1.x, pos2.x, pos3.x, pos4.x)
  local maxY = math.max(pos1.y, pos2.y, pos3.y, pos4.y)
  pos1 = {x = minX, y = minY}
  pos2 = {x = maxX, y = minY}
  pos3 = {x = minX, y = maxY}
  pos4 = {x = maxX, y = maxY}
  pos5 = {
    x = minX + (maxX - minX) / 2,
    y = minY + (maxY - minY) / 2
  }
  local parent = self.parent
  pos1 = parent:globalToLocal(pos1)
  pos4 = parent:globalToLocal(pos4)
  pos5 = parent:globalToLocal(pos5)
  self.boxOffset = {
    cc.pSub(pos, pos1),
    cc.pSub(pos, pos4),
    cc.pSub(pos, pos5)
  }
  self.boxPos = {}
end

function UIEditorLookComponent:GetBoxOffset()
  return self.boxOffset
end

function UIEditorLookComponent:calAngle(curPos, isEnd)
  local data = self.nodeData
  if data and data.pComponentNode and self.oldAngle then
    curPos = self.nodeData.parent.pComponentNode.rootNode:globalToLocal(curPos)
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

function UIEditorLookComponent:getAngle(cen, first, second)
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

function UIEditorLookComponent:RecordGlobalPos()
end

function UIEditorLookComponent:ConfirmGlobalPos(param)
  local scale = param and param.scale or 1
  local size = self.rootNode:getSize()
  local pos = self.rootNode:getPosition()
  local x = pos.x * scale
  local y = pos.y * scale
  local width = size.width * scale
  local height = size.height * scale
  self.rootNode:setPosition(x, y)
  self.rootNode:setSize(width, height)
  self:SyncPos2UI()
  self:CalOuterBoxOffset()
end

function UIEditorLookComponent:removeSelf()
  self.rootNode:removeFromParent()
end

function UIEditorLookComponent:RemoveSelect()
  self:removeSelf()
end

function UIEditorLookComponent:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_record_global] = function(eventName, param)
      self:RecordGlobalPos()
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_zone_confirm_global] = function(eventName, param)
      self:ConfirmGlobalPos(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_end] = function(eventName, param)
    end
  }
  return switch
end
