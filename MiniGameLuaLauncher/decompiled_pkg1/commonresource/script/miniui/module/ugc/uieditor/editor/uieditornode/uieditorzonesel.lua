local UIEditorZoneSel = ClassEx("UIEditorZoneSel", ClassList.UIEditorBaseNode)

function UIEditorZoneSel:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorZoneSel:initData(param)
  self.parent = param.parent
  self.originalRect = param.rect
  self.currentRect = deep_copy_table(self.originalRect)
  self.editorInfo = GetInst("UIEditorInfo")
  self.selectImgs = {}
  self.lines = {}
  self.isDraging = false
  self.curChangeSizeMode = UIEditorDef.SIZE_CHANGE_MODE.free
  self.drageNodes = {}
  self.touchIdx = -1
  self.curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
  self.canTouch = UIEditorDef.UIEDITOR_STATUS.choose ~= self.curEditorModel and UIEditorDef.UIEDITOR_STATUS.stateChoose ~= self.curEditorModel
end

function UIEditorZoneSel:initUI(param)
  local rootNode = UIPackage:createObject("UIEditor", "zoneSel")
  self.rootNode = rootNode
  self:registerMsg()
  local name = "mergeZone_sel"
  self.rootNode:setName(name)
  for i = 1, 4 do
    local selImage = rootNode:getChild("line" .. i)
    table.insert(self.lines, selImage)
    selImage:setSortingOrder(200 + i)
  end
  for index = 18, 21 do
    local selImage = rootNode:getChild("n" .. index)
    table.insert(self.selectImgs, selImage)
    selImage:setSortingOrder(500 + index)
  end
  self.parent:addChild(rootNode)
  for i = 1, 4 do
    local dragNode = rootNode:getChild("drag" .. i)
    table.insert(self.drageNodes, dragNode)
  end
  self.moveShowNode = rootNode:getChild("moveBtn")
  self.moveNode = rootNode:getChild("moveIcon")
  self.moveShowNode:setVisible(self.canTouch)
  self.moveNode:setVisible(self.canTouch)
  self.light = rootNode:getChild("op_light")
  self.light:setSortingOrder(401)
  self:UpdateRect()
  self:RefreshOpNodes()
  self:SyncNodePos()
  self:drageEventReg()
  self:RegistTouchEvent(self.rootNode)
  self:RegistTouchEvent(self.moveNode)
  self:SetBgScale()
  self:ChangeTouchable()
  if param.isBoardSelecting then
    for _, lineNode in ipairs(self.lines) do
      lineNode:setVisible(false)
    end
    for _, selImage in ipairs(self.selectImgs) do
      selImage:setVisible(false)
    end
    for _, dragNode in ipairs(self.drageNodes) do
      dragNode:setVisible(false)
    end
    self.moveShowNode:setVisible(false)
  end
  self.keyDownListener = GetInst("UGCCommon"):RegKeyboardEvents(nil, function(keyCode, isDown, param)
    return self:keyCodeCallBack(keyCode, isDown)
  end)
  if not self.rootNode then
    Log("[UIEditorZoneSel:initUI]: self.rootNode is null")
    return
  end
end

function UIEditorZoneSel:OnExit()
  self.parent = nil
  self.nodeData = nil
  GetInst("UGCCommon"):unRegKeyboradEvent(self.keyDownListener)
end

function UIEditorZoneSel:keyCodeCallBack(keyCode, isDown)
  if keyCode == InputKeyCode.SDLK_LCTRL or keyCode == InputKeyCode.SDLK_RCTRL or keyCode == InputKeyCode.SDLK_LSHIFT or keyCode == InputKeyCode.SDLK_RSHIFT then
    self:ChangeTouchable()
  end
end

function UIEditorZoneSel:ChangeTouchable()
  local lCtrlDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LCTRL)
  local rCtrlDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RCTRL)
  local lshiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_LSHIFT)
  local rshiftIsDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_RSHIFT)
  local isCheck = self.editorInfo:GetIsMultCheck()
  if lCtrlDown or rCtrlDown or lshiftIsDown or rshiftIsDown or isCheck then
    self.rootNode:setTouchable(false)
  else
    self.rootNode:setTouchable(true)
  end
end

function UIEditorZoneSel:UpdateRect(rect)
  if rect then
    self.currentRect = deep_copy_table(rect)
  end
  rect = rect or self.currentRect
  self.rootNode:setPosition(rect.x, rect.y)
  self.rootNode:setSize(rect.width, rect.height)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_attr_change, rect)
  self.moveShowNode:setPosition(rect.width / 2, rect.height + 35)
  self:SyncNodePos()
  self:SetBgScale()
end

function UIEditorZoneSel:GetMenuTipsPos()
  local rect = self.currentRect
  local pos1 = self.rootNode:localToGlobal({x = 0, y = 0})
  local pos2 = self.rootNode:localToGlobal({
    x = rect.width,
    y = rect.height
  })
  return {
    minX = pos1.x,
    minY = pos1.y,
    maxX = pos2.x,
    maxY = pos2.y
  }
end

function UIEditorZoneSel:GetRect()
  return deep_copy_table(self.currentRect)
end

function UIEditorZoneSel:SyncNodePos()
  for i = 1, 4 do
    local pos = self.selectImgs[i]:getPosition()
    self.drageNodes[i]:setPosition(pos.x, pos.y)
  end
  local pos = self.moveShowNode:getPosition()
  self.moveNode:setPosition(pos.x, pos.y)
end

function UIEditorZoneSel:RefreshOpNodes()
  local rect = self.currentRect
  if rect.width < 71 or 71 > rect.height then
    self.moveNode:setVisible(true)
  else
    self.moveNode:setVisible(false)
  end
  for _, img in ipairs(self.selectImgs) do
    img:setVisible(true)
  end
  for _, drag in ipairs(self.drageNodes) do
    drag:setVisible(true)
  end
  self.light:setVisible(false)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.drag_tip_hide)
end

function UIEditorZoneSel:OpNodeCtrlWhenTouch(idx)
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
  if idx == 5 then
    target = self.selectImgs[4]
  end
  if target then
    local pos = target:getPosition()
    self.light:setVisible(idx <= 4)
    self.light:setPosition(pos.x, pos.y)
    self.light:relations():clearAll()
    self.light:addRelation(target, Left_Left_RelationType)
    self.light:addRelation(target, Top_Top_RelationType)
  end
end

function UIEditorZoneSel:RefreshOpDesc()
  local strDesc
  local rect = self.currentRect
  if self.drageIdx >= 1 and self.drageIdx <= 4 then
    strDesc = string.format("W:%d  H:%d", math.floor(rect.width), math.floor(rect.height))
  elseif self.drageIdx == 5 then
    strDesc = string.format("X:%d  Y:%d", math.floor(rect.x), math.floor(rect.y))
  end
  if strDesc then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.drag_tip_update_desc, {
      text = strDesc,
      node = self.light
    })
  end
end

function UIEditorZoneSel:RegistTouchEvent(uiNode)
  self:AddEventListener(uiNode, UIEventType_TouchBegin, function(content)
    self.beginPos = content:getInput():getPosition()
    self.hasMove = false
    self.isDraging = true
    self.drageIdx = 5
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_begin)
    self.editorInfo:setDragingNodeStatus(true)
    self:OpNodeCtrlWhenTouch(5)
    content:stopPropagation()
  end)
  self:AddEventListener(uiNode, UIEventType_TouchMove, function(content)
    local curPos = content:getInput():getPosition()
    if not self.beginPos or math.abs(curPos.x - self.beginPos.x) >= 1 or 1 <= math.abs(curPos.y - self.beginPos.y) then
      function self:moveFunc()
        self:CalValueChange(curPos, UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_move)
        
        self:RefreshOpDesc()
        self.hasMove = true
      end
      
      self:TimerForMove()
    end
    content:stopPropagation()
  end)
  self:AddEventListener(uiNode, UIEventType_TouchEnd, function(content)
    if not self.beginPos then
      return
    end
    local curPos = content:getInput():getPosition()
    self.isDraging = false
    self.editorInfo:setDragingNodeStatus(false)
    self:TimerForMove(true)
    self:CalValueChange(curPos, UIEditorMsg.UIEDITOR_MSG.select_ui_zone_drag_end)
    self:OpNodeCtrlWhenTouch()
    self:RefreshOpNodes()
    self:SyncNodePos()
    self.drageIdx = 0
    self.beginPos = nil
    content:stopPropagation()
  end)
  self:AddEventListener(uiNode, UIEventType_Click, function(content)
    content:stopPropagation()
    if not self.hasMove then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok)
    end
    self.hasMove = false
  end)
end

function UIEditorZoneSel:InitWidthHeightPre()
  local rect = self.currentRect
  if rect.height <= 0 or 0 >= rect.width then
    self.curWidthHeightPre = 1
  else
    self.curWidthHeightPre = rect.width / rect.height
  end
end

function UIEditorZoneSel:TouchBegin(content, idx)
  if not self.canTouch then
    return
  end
  self.drageIdx = idx
  self.isDraging = true
  self.editorInfo:setDragingNodeStatus(true)
  self:InitWidthHeightPre()
  self:OpNodeCtrlWhenTouch(idx)
  self.beginPos = content:getInput():getPosition()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_begin, {
    idx = self.drageIdx
  })
  content:stopPropagation()
end

function UIEditorZoneSel:TouchMove(content, index)
  local curPos = content:getInput():getPosition()
  if not self.beginPos or math.abs(curPos.x - self.beginPos.x) >= 1 or 1 <= math.abs(curPos.y - self.beginPos.y) then
    function self:moveFunc()
      self:CalValueChange(curPos, UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_move)
      
      self:RefreshOpDesc()
    end
    
    self:TimerForMove()
  end
  content:stopPropagation()
end

function UIEditorZoneSel:TimerForMove(isStop)
  if isStop then
    if self.moveScheduler then
      GetInst("MiniUIScheduler"):unreg(self.moveScheduler)
      self.moveScheduler = nil
      self.moveFunc = nil
    end
  elseif not self.moveScheduler then
    self.moveScheduler = GetInst("MiniUIScheduler"):regGloabel(function()
      if self.moveFunc then
        self:moveFunc()
        self.moveFunc = nil
      end
    end, 0.05, 10000000, 0, false)
  end
end

function UIEditorZoneSel:TouchEnd(content, index)
  if not self.beginPos then
    return
  end
  local curPos = content:getInput():getPosition()
  self:CalValueChange(curPos, UIEditorMsg.UIEDITOR_MSG.select_ui_zone_ctrl_end)
  self:TimerForMove(true)
  self.drageIdx = -1
  self.isDraging = false
  self.editorInfo:setDragingNodeStatus(false)
  self:OpNodeCtrlWhenTouch()
  self:RefreshOpNodes()
  self:SyncNodePos()
  content:stopPropagation()
end

function UIEditorZoneSel:drageEventReg()
  for index = 1, 4 do
    local node = self.drageNodes[index]
    self:AddEventListener(node, UIEventType_TouchBegin, function(content)
      self:TouchBegin(content, index)
    end)
    self:AddEventListener(node, UIEventType_TouchMove, function(content)
      self:TouchMove(content, index)
    end)
    self:AddEventListener(node, UIEventType_TouchEnd, function(content)
      self:TouchEnd(content, index)
    end)
  end
end

function UIEditorZoneSel:CalValueChange(curPos, eventId)
  local pivot = self:getPivot()
  if not pivot then
    return
  end
  local localBeginPos = self.parent:globalToLocal(self.beginPos)
  local localCurPos = self.parent:globalToLocal(curPos)
  local offsetX = localCurPos.x - localBeginPos.x
  local offsetY = localCurPos.y - localBeginPos.y
  local currentRect = self.currentRect
  local newPosX = currentRect.x + offsetX * pivot.x
  local newPosY = currentRect.y + offsetY * pivot.y
  local oldWidth = currentRect.width
  local oldHeight = currentRect.height
  local newWidth = oldWidth + offsetX * pivot.w
  local newHeight = oldHeight + offsetY * pivot.h
  if 0 <= newWidth and 0 <= newHeight then
    if self.drageIdx < 5 then
      local tmpWidth = 0 < oldWidth and oldWidth or 1
      local tmpHeight = 0 < oldHeight and oldHeight or 1
      local sWidth = newWidth / tmpWidth
      local sHeight = newHeight / tmpHeight
      local sameSize = sWidth > sHeight and sWidth or sHeight
      if sWidth <= 1 then
        sameSize = sWidth > sHeight and sHeight or sWidth
      end
      newWidth = sameSize * tmpWidth
      newHeight = newWidth / self.curWidthHeightPre
      local oldPos = self.rootNode:localToGlobal({
        x = pivot.relativeP[1] * oldWidth,
        y = pivot.relativeP[2] * oldHeight
      })
      oldPos = self.parent:globalToLocal(oldPos)
      currentRect.width = newWidth
      currentRect.height = newHeight
      self.rootNode:setSize(newWidth, newHeight)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_zone_confirm_global, {
        scale = newWidth / oldWidth
      })
      local newPos = self.rootNode:localToGlobal({
        x = pivot.relativeP[1] * currentRect.width,
        y = pivot.relativeP[2] * currentRect.height
      })
      newPos = self.parent:globalToLocal(newPos)
      local invX = oldPos.x - newPos.x
      local invY = oldPos.y - newPos.y
      currentRect.x = currentRect.x + invX
      currentRect.y = currentRect.y + invY
    else
      currentRect.x = newPosX
      currentRect.y = newPosY
    end
    self.rootNode:setPosition(currentRect.x, currentRect.y)
    self:SetBgScale()
    self:dispatcher(eventId)
  else
    self:dispatcher(eventId)
  end
  self.beginPos = curPos
end

function UIEditorZoneSel:ApapterNewRect(newRect)
  local currentRect = self.currentRect
  local offsetX = newRect.x - currentRect.x
  local offsetY = newRect.y - currentRect.y
  local widthOffset = newRect.width - currentRect.width
  local hegihtOffset = newRect.height - currentRect.height
  if widthOffset ~= 0 or hegihtOffset ~= 0 then
    self:InitWidthHeightPre()
    local newWidth = newRect.width
    local newHeight = newRect.height
    local oldWidth = currentRect.width
    local oldHeight = currentRect.height
    local tmpWidth = 0 < oldWidth and oldWidth or 1
    local tmpHeight = 0 < oldHeight and oldHeight or 1
    local sWidth = newWidth / tmpWidth
    local sHeight = newHeight / tmpHeight
    local sameSize = sWidth > sHeight and sWidth or sHeight
    if sWidth < 1 or sHeight < 1 then
      sameSize = sWidth > sHeight and sHeight or sWidth
    end
    newWidth = sameSize * tmpWidth
    newHeight = newWidth / self.curWidthHeightPre
    if newWidth <= 0 then
      newWidth = 1
    end
    if newHeight <= 0 then
      newHeight = 1
    end
    currentRect.width = newWidth
    currentRect.height = newHeight
    self.rootNode:setSize(newWidth, newHeight)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_zone_confirm_global, {
      scale = newWidth / oldWidth
    })
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui_attr_change, {width = newWidth, height = newHeight})
    self:SetBgScale()
  elseif offsetX ~= 0 or offsetY ~= 0 then
    currentRect.x = newRect.x
    currentRect.y = newRect.y
    self.rootNode:setPosition(currentRect.x, currentRect.y)
  end
end

function UIEditorZoneSel:getPivot()
  local cfg = {
    {
      w = -1,
      h = -1,
      x = 1,
      y = 1,
      relativeP = {1, 1}
    },
    {
      w = 1,
      h = -1,
      x = 0,
      y = 1,
      relativeP = {0, 1}
    },
    {
      w = -1,
      h = 1,
      x = 1,
      y = 0,
      relativeP = {1, 0}
    },
    {
      w = 1,
      h = 1,
      x = 0,
      y = 0,
      relativeP = {0, 0}
    },
    {
      w = 0,
      h = 0,
      x = 1,
      y = 1
    }
  }
  return cfg[self.drageIdx]
end

function UIEditorZoneSel:RemoveSelect()
  self.rootNode:removeFromParent()
end

function UIEditorZoneSel:SetBgScale()
  local scale = GetInst("UIEditorInfo"):GetCanvasScale() or 1
  if scale then
    local size = {
      width = self.currentRect.width,
      height = self.currentRect.height
    }
    self.lines[1]:setSize(size.width * scale, 2)
    self.lines[4]:setSize(size.width * scale, 2)
    self.lines[2]:setSize(size.height * scale, 2)
    self.lines[3]:setSize(size.height * scale, 2)
    self.lines[3]:setX(size.width)
    for i = 1, 4 do
      self.lines[i]:setScale(1 / scale, 1 / scale)
      self.selectImgs[i]:setScale(1 / scale, 1 / scale)
    end
    self.moveShowNode:setScale(1 / scale, 1 / scale)
  end
end

function UIEditorZoneSel:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_bg_scale] = function(eventName, param)
      self:SetBgScale(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_multi_select_end] = function(eventName, param)
      for _, lineNode in ipairs(self.lines) do
        lineNode:setVisible(true)
      end
      for _, selImage in ipairs(self.selectImgs) do
        selImage:setVisible(true)
      end
      for _, dragNode in ipairs(self.drageNodes) do
        dragNode:setVisible(true)
      end
      self.moveShowNode:setVisible(true)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_mult_check_state_change] = function(eventName, param)
      self:ChangeTouchable()
    end
  }
  return switch
end
