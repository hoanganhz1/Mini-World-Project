local UIEditorBrawingBoard = ClassEx("UIEditorBrawingBoard", ClassList.UIEditorBaseNode)

function UIEditorBrawingBoard:Init(param)
  self:initData(param)
  self:initUI()
end

function UIEditorBrawingBoard:initData(param)
  self.parent = param.parent
  self.model = param.model
  self.hasInit = false
  self.curScale = 1
  self:initCfg()
  self.uiWidth = self.model:getUINodeData().attrs.width
  self.uiHeight = self.model:getUINodeData().attrs.height
  self.bgSize = {
    width = self.uiWidth * self.bgSizeScale,
    height = self.uiHeight * self.bgSizeScale
  }
end

function UIEditorBrawingBoard:initCfg()
  self.defScale = 0.8
  self.bgSizeScale = 2
  self.bgMinScale = 0.5
  self.bgMaxScale = 2
  self.btnStepScale = 0.1
  self.isAdaptation = false
  self.fullScreenSize = UIEditorDef:getRootSize()
  self.colorCfg = {
    {
      r = 204,
      g = 204,
      b = 204
    },
    {
      r = 51,
      g = 51,
      b = 51
    },
    {
      r = 255,
      g = 255,
      b = 255
    }
  }
  local setCfg = ns_version.uieditor_set
  if setCfg then
    self.defScale = setCfg.defScale or self.defScale
    self.bgSizeScale = setCfg.bgSizeScale or self.bgSizeScale
    self.bgMinScale = setCfg.bgMinScale or self.bgMinScale
    self.bgMaxScale = setCfg.bgMaxScale or self.bgMaxScale
    self.btnStepScale = setCfg.btnStepScale or self.btnStepScale
    self.colorCfg = setCfg.colorCfg or self.colorCfg
  end
end

function UIEditorBrawingBoard:initUI()
  local gridNode = UIPackage:createObject("UIEditor", "backgroundGrid")
  gridNode:setSize(self.bgSize.width, self.bgSize.height)
  self.parent:addChild(gridNode)
  gridNode:setName("backgroundGrid")
  self.gridNode = gridNode
  local rootNode = UIPackage:createObject("UIEditor", "background")
  self.rootNode = rootNode
  self.rootNode:setSize(self.bgSize.width, self.bgSize.height)
  rootNode:setName("UIEditorBrawingBoard")
  g_developerUI:StandReportEvent("UIEDIT_MAININTERFACE", "-", "view")
  self:addEventMsg()
  self.parent:addChild(rootNode)
  self:registerMsg()
  local canvas = self.rootNode:getChild("n10")
  self.canvas = canvas
  canvas:setSize(self.uiWidth, self.uiHeight)
  self.colorBg = canvas:getChild("bkg")
  local model = self.model
  self.mainNodes = {}
  for key, value in pairs(UIEditorDef.TREE_ITEM_TYPE) do
    if value < 31 then
      local node = canvas:getChild("widget_" .. tostring(value))
      if node then
        self.mainNodes[value] = node
      end
    end
  end
  for key, value in pairs(UIEditorDef.TREE_ITEM_TYPE) do
    if value < 31 then
      self:setVisibleCtrl({
        uiType = value,
        visible = model:getMainUIVisible(value)
      })
    end
  end
  self:ScreenSizeChange()
  self:setScale(self.defScale)
  local posX = -self.bgSize.width / 2 * self.defScale + self.fullScreenSize.width / 2
  local posY = -self.bgSize.height / 2 * self.defScale + self.fullScreenSize.height / 2 + 60 * self.defScale
  self:setRootPos(posX, posY)
  local setVal = model:getSetVal(UIEditorDef.SET_VAL_KEY.project_bg_color)
  self:changeColor(setVal and tonumber(setVal) or 1)
  self.hasInit = true
  if not self.rootNode then
    Log("[UIEditorBrawingBoard:initUI]: self.rootNode is null")
    return
  end
end

function UIEditorBrawingBoard:ScreenSizeChange()
  self.fullScreenSize = UIEditorDef:getRootSize()
  MiniLog("self.fullScreenSize", self.fullScreenSize.width, self.fullScreenSize.height)
  local width = self.uiWidth + self.fullScreenSize.width / self.curScale
  local height = self.uiHeight + self.fullScreenSize.height / self.curScale
  self.bgSize = {width = width, height = height}
  self.gridNode:setSize(self.fullScreenSize.width, self.fullScreenSize.height)
  self.rootNode:setSize(self.bgSize.width, self.bgSize.height)
  local posX = -self.bgSize.width / 2 * self.defScale + self.fullScreenSize.width / 2
  local posY = -self.bgSize.height / 2 * self.defScale + self.fullScreenSize.height / 2 + 60 * self.defScale
  if self.isAdaptation and self.adaptationPosX and self.adaptationPosY then
    posX = self.adaptationPosX
    posY = self.adaptationPosY
  end
  self:setRootPos(posX, posY)
end

function UIEditorBrawingBoard:setPosForSnapShoot()
  self:setScale(1)
  local posX = -self.bgSize.width / 2 * self.curScale + self.fullScreenSize.width / 2
  local posY = -self.bgSize.height / 2 * self.curScale + self.fullScreenSize.height / 2
  self:setRootPos(posX, posY)
end

function UIEditorBrawingBoard:getMidpos()
  local fullScreenSize = UIEditorDef:getRootSize()
  local midPos = {
    x = fullScreenSize.width / 2,
    y = fullScreenSize.height / 2
  }
  local retPos = self.canvas:globalToLocal(midPos)
  return retPos
end

function UIEditorBrawingBoard:getRelationPos(gPos)
  local retPos = {x = 0, y = 0}
  if not (gPos and gPos.x) or not gPos.y then
    return retPos
  end
  retPos = self.canvas:globalToLocal(gPos)
  return retPos
end

function UIEditorBrawingBoard:MoveCanvas(offsetX, offsetY)
  local pos = self.rootNode:getPosition()
  self.rootNode:setPosition(pos.x + offsetX, pos.y + offsetY)
end

function UIEditorBrawingBoard:changeColor(index)
  if 1 <= index and index <= #self.colorCfg then
    self.colorBg:setColor(self.colorCfg[index])
  end
end

function UIEditorBrawingBoard:beChoose()
  self.rootNode:setDraggable(true)
end

function UIEditorBrawingBoard:removeChoose()
  self.rootNode:setDraggable(false)
end

function UIEditorBrawingBoard:setSizeByScale()
  local width = self.uiWidth + self.fullScreenSize.width / self.curScale
  local height = self.uiHeight + self.fullScreenSize.height / self.curScale
  self.bgSize = {width = width, height = height}
  self.rootNode:setSize(self.bgSize.width, self.bgSize.height)
end

function UIEditorBrawingBoard:touchBegin(context)
  self.touchIds = self.touchIds or {}
  self.touchPos = self.touchPos or {}
  local _input = context:getInput()
  local touchId = _input:getTouchId()
  local pos = _input:getPosition()
  print("touch id begin:", touchId)
  local flg = false
  for index, id in ipairs(self.touchIds) do
    if id == touchId then
      flg = true
      break
    end
  end
  if not flg then
    table.insert(self.touchIds, touchId)
  end
  self.touchPos[touchId] = {oldPos = pos, curPos = pos}
  self.isMultSelect = false
  if #self.touchIds > 1 then
    self:touchsEnd()
    if #self.touchIds == 2 then
      self.multTouchBeginScale = self.curScale
    end
  else
    self.rootPos = self.rootNode:getPosition()
    self.beginPos = _input:getPosition()
    self.isTouchBegin = true
    local spaceDown = GetInst("UGCCommon"):GetKeyCodeDown(InputKeyCode.SDLK_SPACE)
    if spaceDown then
      self.isMultSelect = true
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_multi_select_begin, {
        pos = self.beginPos
      })
    else
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_begin)
    end
  end
  self.isMultTouch = #self.touchIds > 1
  self.hasMove = false
end

function UIEditorBrawingBoard:touchsMove(context)
  local _input = context:getInput()
  local touchId = _input:getTouchId()
  local pos = _input:getPosition()
  if self.isMultTouch then
    if self.touchPos[touchId] then
      self.touchPos[touchId].curPos = pos
    end
    self:calTouchScale()
  else
    if self.touchPos[touchId] then
      self.touchPos[touchId].oldPos = pos
      self.touchPos[touchId].curPos = pos
    end
    if not self.isTouchBegin then
      return
    end
    local curPos = _input:getPosition()
    if self.beginPos and math.abs(curPos.x - self.beginPos.x) <= 4 and 4 >= math.abs(curPos.y - self.beginPos.y) then
      return
    end
    if self.isMultSelect then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_multi_select_move, {pos = pos})
    else
      if self:setRootPos(curPos.x - self.beginPos.x + self.rootPos.x, curPos.y - self.beginPos.y + self.rootPos.y) then
        self.beginPos = curPos
        self.rootPos = self.rootNode:getPosition()
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_move)
    end
    self.hasMove = true
  end
end

function UIEditorBrawingBoard:touchsEnd(context)
  if context and context.getInput and self.touchPos and self.touchIds then
    local touchId = context:getInput():getTouchId()
    for index, id in ipairs(self.touchIds) do
      if id == touchId then
        table.remove(self.touchIds, index)
        break
      end
    end
    self.touchPos[touchId] = nil
    self.isMultTouch = #self.touchIds > 1
  end
  if not self.isTouchBegin then
    return
  end
  if context then
    local curPos = context:getInput():getPosition()
    if self.isMultSelect then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_multi_select_end, {pos = curPos})
    else
      self:setRootPos(curPos.x - self.beginPos.x + self.rootPos.x, curPos.y - self.beginPos.y + self.rootPos.y)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_end)
    end
  end
  self.isTouchBegin = false
end

function UIEditorBrawingBoard:calTouchScale()
  if self.isMultTouch then
    local touchId1 = self.touchIds[1]
    local touchId2 = self.touchIds[2]
    if touchId1 and touchId2 then
      local touchP1 = self.touchPos[touchId1]
      local touchP2 = self.touchPos[touchId2]
      local oldDis = self:getDistance(touchP1.oldPos, touchP2.oldPos)
      local newDis = self:getDistance(touchP1.curPos, touchP2.curPos)
      local scaleDiff = newDis / oldDis - 1
      if 0 < scaleDiff then
        scaleDiff = scaleDiff * 0.3
      end
      local newScale = scaleDiff + self.multTouchBeginScale
      newScale = math.floor(newScale * 100)
      local smallScale = newScale % 5
      local bigScale = math.floor(newScale / 5)
      if smallScale ~= 0 and 0 < scaleDiff then
        bigScale = bigScale + 1
      end
      local endScale = bigScale * 5 / 100
      if not self:setScale(endScale) then
        touchP1.oldPos = touchP1.curPos
        touchP2.oldPos = touchP2.curPos
        self.multTouchBeginScale = self.curScale
      end
    end
  end
end

function UIEditorBrawingBoard:getDistance(pos1, pos2)
  local pos = {
    x = pos2.x - pos1.x,
    y = pos2.y - pos1.y
  }
  return math.sqrt(pos.x * pos.x + pos.y * pos.y)
end

function UIEditorBrawingBoard:addEventMsg()
  local rootNode = self.rootNode
  self:AddEventListener(rootNode, UIEventType_Click, function(context)
    if not self.hasMove then
      self:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
    end
    context:stopPropagation()
  end)
  local beginPos, rootPos
  self:AddEventListener(rootNode, UIEventType_TouchBegin, function(context)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_creator_node)
    self:touchBegin(context)
    context:captureTouch()
    context:stopPropagation()
  end)
  self:AddEventListener(rootNode, UIEventType_TouchMove, function(context)
    self:touchsMove(context)
    context:stopPropagation()
  end)
  self:AddEventListener(rootNode, UIEventType_TouchEnd, function(context)
    self:touchsEnd(context)
    context:stopPropagation()
  end)
  self:AddEventListener(rootNode, UIEventType_MouseWheel, function(context)
    local delta = context:getInput():getMouseWheelDelta()
    self:smallChangeScale(delta <= 0)
  end)
end

function UIEditorBrawingBoard:showChooseNode(nodeData)
  nodeData = nodeData or self.model:getCurrentNodeData()
  if nodeData and nodeData.pComponentNode then
    local tmpParent = nodeData.pComponentNode.rootNode
    local width = nodeData.attrs.width
    local height = nodeData.attrs.height
    local allPos = {}
    allPos[1] = tmpParent:localToGlobal({x = 0, y = 0})
    allPos[2] = tmpParent:localToGlobal({x = width, y = 0})
    allPos[3] = tmpParent:localToGlobal({x = 0, y = height})
    allPos[4] = tmpParent:localToGlobal({x = width, y = 0})
    local minX, maxX, minY, maxY
    for index, pos in ipairs(allPos) do
      minX = (not minX or minX > pos.x) and pos.x or minX
      maxX = (not maxX or maxX < pos.x) and pos.x or maxX
      minY = (not minY or minY > pos.y) and pos.y or minY
      maxY = (not maxY or maxY < pos.y) and pos.y or maxY
    end
    local rootMinX = self.fullScreenSize.width - self.bgSize.width * self.curScale
    local rootMinY = self.fullScreenSize.height - self.bgSize.height * self.curScale
    if minX > self.fullScreenSize.width or minY > self.fullScreenSize.height or maxX < 0 or maxY < 0 then
      local pos = self.rootNode:getPosition()
      local newPos = {
        x = pos.x,
        y = pos.y
      }
      if maxX < 0 then
        newPos.x = -minX + pos.x
      elseif minX > self.fullScreenSize.width then
        newPos.x = pos.x - maxX + self.fullScreenSize.width
      end
      if maxY < 0 then
        newPos.y = -minY + pos.y
      elseif minY > self.fullScreenSize.height then
        newPos.y = pos.y - maxY + self.fullScreenSize.height
      end
      self:setRootPos(newPos.x, newPos.y)
      return true
    end
  end
end

function UIEditorBrawingBoard:setRootPos(oldEndPosX, oldEndPosY)
  if not oldEndPosX or not oldEndPosY then
    local pos = self.rootNode:getPosition()
    oldEndPosX = pos.x
    oldEndPosY = pos.y
  end
  local minX = -self.bgSize.width * self.curScale + self.fullScreenSize.width
  local endPosX = 0 < oldEndPosX and 0 or oldEndPosX
  endPosX = minX > endPosX and minX or endPosX
  local minY = -self.bgSize.height * self.curScale + self.fullScreenSize.height
  local endPosY = 0 < oldEndPosY and 0 or oldEndPosY
  endPosY = minY > endPosY and minY or endPosY
  self.rootNode:setPosition(endPosX, endPosY)
  return oldEndPosX ~= endPosX or oldEndPosY ~= endPosY
end

function UIEditorBrawingBoard:recodePoint()
  local nodeData = self.model:getCurrentNodeData()
  if nodeData then
    local width = nodeData.attrs.width
    local height = nodeData.attrs.height
    self.recordGlobalPos = nodeData.pComponentNode.rootNode:localToGlobal({
      x = width / 2,
      y = height / 2
    })
  else
    local fullSize = UIEditorDef:getRootSize()
    self.recordGlobalPos = {
      x = fullSize.width / 2,
      y = fullSize.height / 2
    }
  end
  self.recordLocalPos = self.rootNode:globalToLocal(self.recordGlobalPos)
end

function UIEditorBrawingBoard:adjustPosChangeScale(oldSize, size)
  if self.recordGlobalPos and self.recordLocalPos then
    self.recordLocalPos = {
      x = self.recordLocalPos.x + (size.width - oldSize.width) / 2,
      y = self.recordLocalPos.y + (size.height - oldSize.height) / 2
    }
    local newGlobalPos = self.rootNode:localToGlobal(self.recordLocalPos)
    local dx = self.recordGlobalPos.x - newGlobalPos.x
    local dy = self.recordGlobalPos.y - newGlobalPos.y
    local pos = self.rootNode:getPosition()
    local dif = self.rootNode:getParent():globalToLocal({x = dx, y = dy})
    self:setRootPos(pos.x + dif.x, pos.y + dif.y)
  end
end

function UIEditorBrawingBoard:setScale(scale)
  local retFlg = true
  if scale < self.bgMinScale then
    retFlg = false
    scale = self.bgMinScale
  end
  if scale > self.bgMaxScale + 0.005 then
    retFlg = false
    scale = self.bgMaxScale
  end
  if self.curScale ~= scale and scale >= self.bgMinScale and scale <= self.bgMaxScale + 0.005 then
    self:recodePoint()
    local oldSize = self.bgSize
    self.curScale = scale
    self.rootNode:setScale(scale, scale)
    self:setSizeByScale()
    self:adjustPosChangeScale(oldSize, self.bgSize)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_bg_scale, self.curScale)
    GetInst("UIEditorInfo"):SetCanvasScale(self.curScale)
  end
  return retFlg
end

function UIEditorBrawingBoard:getScale()
  return self.curScale
end

function UIEditorBrawingBoard:btnChangeScale(isBig)
  local val = math.floor(self.curScale * 100 + 0.5)
  local tmpScale = val % 10
  local endScale = self.curScale + (isBig and self.btnStepScale or -self.btnStepScale)
  if tmpScale ~= 0 then
    local bigScale = math.floor(val / 10)
    endScale = (bigScale + (isBig and 1 or 0)) / 10
  end
  self:setScale(endScale)
end

function UIEditorBrawingBoard:smallChangeScale(isBig)
  local dScale = isBig and 0.05 or -0.05
  self:setScale(self.curScale + dScale)
end

function UIEditorBrawingBoard:setVisibleCtrl(param)
  if param then
    local uiType = param.id
    uiType = uiType or param.uiType
    local visible = param.visible
    if param.attrs then
      visible = param.attrs.visible
    end
    if self.mainNodes[uiType] then
      if uiType ~= UIEditorDef.TREE_ITEM_TYPE.POINTS and uiType ~= UIEditorDef.TREE_ITEM_TYPE.TIME then
        self.mainNodes[uiType]:setVisible(visible)
      end
      if uiType == UIEditorDef.TREE_ITEM_TYPE.SCORE then
        local list = {POINTS = 21, TIME = 22}
        for index, value in pairs(list) do
          if value < 31 then
            self.mainNodes[value]:setVisible(visible)
          end
        end
      end
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.MAIN then
      for index, value in pairs(UIEditorDef.TREE_ITEM_TYPE) do
        if value < 31 then
          self.mainNodes[value]:setVisible(visible)
        end
      end
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT then
      local list = {
        MAP = 4,
        SHOP = 5,
        INVITE = 6,
        CHAT = 9,
        CAMERA = 10,
        REDPAPER = 11
      }
      for index, value in pairs(list) do
        if value < 31 then
          self.mainNodes[value]:setVisible(visible)
        end
      end
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.STATUS then
      local list = {
        HPBAR = 12,
        HUNGER = 13,
        BUFF = 14,
        OXYGEN = 15
      }
      for index, value in pairs(list) do
        if value < 31 then
          self.mainNodes[value]:setVisible(visible)
        end
      end
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION then
      local list = {
        MOUNT = 8,
        ROCKER = 16,
        JUMP = 17,
        SNEAK = 18,
        ACTION = 19
      }
      for index, value in pairs(list) do
        if value < 31 then
          self.mainNodes[value]:setVisible(visible)
        end
      end
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.NEWSCORE then
      local list = {POINTS = 21, TIME = 22}
      for index, value in pairs(list) do
        if value < 31 then
          self.mainNodes[value]:setVisible(visible)
        end
      end
    end
  end
  if isAbroadEvn() then
    local redpaperNode = self.mainNodes[UIEditorDef.TREE_ITEM_TYPE.REDPAPER]
    if redpaperNode then
      redpaperNode:setVisible(false)
    end
  end
end

function UIEditorBrawingBoard:resetCanvas()
  if not self.isAdaptation then
    return
  end
  self.isAdaptation = false
  self.adaptationPosX = nil
  self.adaptationPosY = nil
  self:setScale(self.defScale)
  local posX = -self.bgSize.width / 2 * self.curScale + self.fullScreenSize.width / 2
  local posY = -self.bgSize.height / 2 * self.curScale + self.fullScreenSize.height / 2
  self:setRootPos(posX, posY)
end

function UIEditorBrawingBoard:AdaptationLayerTreeUI(gLayerTreeX)
  if gLayerTreeX - 100 <= 0 then
    return
  end
  if self.curScale > 1.000001 then
    return
  end
  self.isAdaptation = true
  local width = gLayerTreeX - 100
  local height = self.fullScreenSize.height
  local canvasSize = self.canvas:getSize()
  local scale = width / canvasSize.width
  self:setScale(scale)
  local parent = self.rootNode:getParent()
  local rootSize = self.rootNode:getSize()
  local rootPos = self.rootNode:getPosition()
  local gPos = parent:localToGlobal({
    x = rootPos.x + rootSize.width / 2 * scale,
    y = rootPos.y + rootSize.height / 2 * scale
  })
  local offsetX = width / 2 - gPos.x
  local offsetY = height / 2 - gPos.y
  self:setRootPos(rootPos.x + offsetX + 50, rootPos.y + offsetY)
  self.adaptationPosX = rootPos.x + offsetX + 50
  self.adaptationPosY = rootPos.y + offsetY
end

function UIEditorBrawingBoard:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok] = function(eventName, param)
      if param then
        self:removeChoose()
      end
      if param and param.disableCanvasOpMove then
        return
      end
      if self:showChooseNode() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_opmove_end)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked] = function(eventName, param)
      self:setVisibleCtrl(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_bg_small] = function(eventName, param)
      self:btnChangeScale(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_bg_big] = function(eventName, param)
      self:btnChangeScale(true)
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_editor_mode] = function(eventName, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_adjust_canvas_pos] = function(evnetName, param)
      if param and param.offsetX and param.offsetY then
        self:MoveCanvas(param.offsetX, param.offsetY)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_adaptation_layertree] = function(evnetName, param)
      if param then
        self:AdaptationLayerTreeUI(param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.brawing_board_reset_canvas] = function(evnetName, param)
      self:resetCanvas()
    end
  }
  return switch
end
