local PixelMapShowLogic = ClassEx("PixelMapShowLogic")
PixelMapShowLogic.__private = {}
local __private = PixelMapShowLogic.__private

function PixelMapShowLogic:Init(param)
  self.ctrl = param.ctrl
  self.model = param.model
  self.view = param.view
  if WorldMgr and WorldMgr.getSurviveGameConfig then
    local config = WorldMgr:getSurviveGameConfig()
    self.MAX_SHOW = config.pixelMapConfig.unitMax
  end
  self.m_allMapUnits = {}
  self.UNIT_MAP_DIM = 512
  self.MAX_SCALE = 4
  self.MIN_SCALE = 0.4
  self.m_perScale = (self.MAX_SCALE - self.MIN_SCALE) / 100
  self.m_maskTex = PixelMapMgr:GetInstanceLua():GetCurrentPixelMap():GetRangeMaskTextrureData()
  self.m_mapRootOriUIPos = {}
  local x, y, z = CoordDivBlock(CurMainPlayer:getPosition(0, 0, 0))
  local orix, oriz = PixelMapCommon:Chunk32ToBlock(PixelMapCommon:BlockToChunk32(x)), PixelMapCommon:Chunk32ToBlock(PixelMapCommon:BlockToChunk32(z))
  local screenW, screenH = self.ctrl:GetCurrentSceneWH()
  self.m_mapRootOriUIPos.x, self.m_mapRootOriUIPos.y = screenW / 2 - (x - orix), screenH / 2 - (self.UNIT_MAP_DIM - (z - oriz) - 1)
  self.view.mm_map_window:setPosition(self.m_mapRootOriUIPos.x, self.m_mapRootOriUIPos.y)
  self.m_mapRootOriBlockPos = {
    x = orix,
    y = oriz + self.UNIT_MAP_DIM - 1
  }
  self.m_playerBlockPos = {x = x, y = z}
  self.m_playerUIPos = {
    x = x - orix,
    y = self.UNIT_MAP_DIM - (z - oriz) - 1
  }
  self.view.mm_map_window._luaOriSize = self.view.mm_map_window:getSize()
  self.m_timer = nil
  self.view.mm_Slider1:setValue(1 / self.m_perScale)
  self.m_mapIsMoveing = nil
end

function PixelMapShowLogic:Start()
  __private.initMainMap(self)
  __private.initMark(self)
  __private.listenMoveEvent(self)
  __private.listenScale(self)
  __private.initPlayerFlag(self)
  __private.initElesMapInfo(self)
  __private.regUpdate(self)
end

function PixelMapShowLogic:AddChild(pNode, pBlockX, pBlockY, pOrder)
  if not pOrder or pOrder < 1 then
    pOrder = 1
  end
  local x, y = __private.block2uiMapPos(self, pBlockX, pBlockY)
  self.view.mm_map_follow:addChild(pNode)
  pNode:addRelation(self.view.mm_map_follow, Left_Left_RelationType, true)
  pNode:addRelation(self.view.mm_map_follow, Top_Top_RelationType, true)
  pNode:addRelation(self.view.mm_map_follow, Size_RelationType, true)
  pNode:setPosition(x, y)
  pNode:setSortingOrder(pOrder)
end

function PixelMapShowLogic:OnRemove()
  self.m_maskTex = nil
  if self.m_sceneSCKey then
    local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    GetInst("MiniUIEventDispatcher"):removeEventListener(scence, self.m_sceneSCKey)
    self.m_sceneSCKey = nil
  end
  GetInst("MiniUIScheduler"):unreg(self.m_timer)
end

function PixelMapShowLogic:MoveMapBlockPosToScreenCenterAction(pBlockX, pBlockZ, pCallBack)
  self.m_mapIsMoveing = {
    x = pBlockX,
    z = pBlockZ,
    callBack = pCallBack
  }
end

function PixelMapShowLogic:BlockPos2ScreenPos(pX, pZ)
  return __private.block2uiScreenPos(self, pX, pZ)
end

function PixelMapShowLogic:SceenPos2BlockPos(pX, pZ)
  return __private.uiScreen2lblockPos(self, pX, pZ)
end

function __private:regUpdate()
  local updateCounter = 0
  
  local function _update()
    updateCounter = updateCounter + 1
    if not GetInst("MiniUIManager"):IsShown("pixelmapAutoGen") then
      return
    end
    if self.m_mapIsMoveing then
      local screenW, screenH = self.ctrl:GetCurrentSceneWH()
      local speed = 40
      if not self.m_movePerX or updateCounter % 10 == 0 then
        local curX, curZ = __private.block2uiScreenPos(self, self.m_mapIsMoveing.x, self.m_mapIsMoveing.z)
        local targetX, targetZ = screenW / 2, screenH / 2
        local x, y = targetX - curX, targetZ - curZ
        local l = math.sqrt(x * x + y * y)
        local cos, sin = x / l, y / l
        self.m_movePerX, self.m_movePerZ = speed * cos, speed * sin
      end
      local curX, curZ = __private.block2uiScreenPos(self, self.m_mapIsMoveing.x, self.m_mapIsMoveing.z)
      local isEnd = false
      if math.pow(curX - screenW / 2, 2) + math.pow(curZ - screenH / 2, 2) < math.pow(speed + 0.1, 2) then
        isEnd = true
      else
        __private.moveMap(self, self.m_movePerX, self.m_movePerZ)
      end
      if isEnd then
        self.m_mapIsMoveing.callBack()
        self.m_mapIsMoveing = nil
        self.m_movePerX = nil
        self.m_movePerZ = nil
        __private.loadCurrentViewMap(self)
        __private.AdjustMapPos(self)
      elseif updateCounter % 5 == 0 then
        __private.loadCurrentViewMap(self)
        __private.AdjustMapPos(self)
      end
    end
    if updateCounter % 10 == 0 then
      __private.refreshTime(self)
    end
  end
  
  self.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, _update, 0.01, -1, nil, false)
end

function __private:initMainMap()
  __private.loadCurrentViewMap(self)
end

function __private:initMark()
  self.view.mm_window:setTexture(self.m_maskTex)
  __private.refreshMask(self)
end

function __private:initPlayerFlag()
  if CurMainPlayer then
    local angle2 = CurMainPlayer:getCamera().m_RotateYaw
    self.view.mm_position:addRelation(self.view.mm_window, Left_Center_RelationType, true)
    self.view.mm_position:addRelation(self.view.mm_window, Top_Middle_RelationType, true)
    local screenW, screenH = self.ctrl:GetCurrentSceneWH()
    self.view.mm_position:setPosition(screenW / 2, screenH / 2)
    self.view.mm_position:setRotation(angle2)
  end
end

function __private:changeStr(text)
  local resultText = string.gsub(text, "(#[RGBKYW][^#]+)", "%1#n")
  if string.find(resultText, "#[RGBKYW]") then
    resultText = resultText .. "#n"
  end
  resultText = string.gsub(resultText, "#n#n", "#n")
  resultText = string.gsub(resultText, "#n#n", "#n")
  resultText = string.gsub(resultText, "#n(#[rbPL])(.-)(#[RGBKYW])", "%1%2#n%3")
  resultText = GenerateUBBStr(resultText)
  return resultText
end

function __private:initElesMapInfo()
  local targetMapId = CurMainPlayer:getCurWorldMapId()
  local MapId = self.view.root:getChild("title_map")
  if MapId then
    if targetMapId == 0 then
      MapId:setText(GetS(80003))
    end
    if targetMapId == 1 then
      MapId:setText(GetS(80004))
    end
    if targetMapId == 2 then
      MapId:setText(GetS(80005))
    end
  end
  __private.refreshTime(self)
  local lightNum = CurMainPlayer:getBlockLight()
  local light = self.view.root:getChild("title_light")
  if light then
    light:setText(lightNum)
  end
  local coord = self.view.root:getChild("r_title_zb")
  local height = self.view.root:getChild("r_title_gd")
  local coordX = CurMainPlayer:getBlockX()
  local coordZ = CurMainPlayer:getBlockZ()
  local coordY = CurMainPlayer:getBlockY()
  if coord then
    local text = __private.changeStr(self, GetS(80201, coordX, coordZ))
    coord:setText(text)
  end
  if height then
    local text = __private.changeStr(self, GetS(80202, coordY))
    height:setText(text)
  end
end

function __private:refreshTime()
  if not ClientCurGame.getGameTimeHour then
    return
  end
  local surviveDayNum = CurMainPlayer:getSurviveDay()
  local text = __private.changeStr(self, GetS(80203, surviveDayNum))
  self.view.mm_r_title_day:setText(text)
  local hour = ClientCurGame:getGameTimeHour()
  local min = ClientCurGame:getGameTimeMinute()
  self.view.mm_title_time:setText(hour .. ":" .. min)
end

function __private:refreshMask()
  __private.AdjustMaskPos(self)
end

function __private:loadCurrentViewMap()
  local range = __private.getCurrentViewMapUnits(self)
  local pixelmap = PixelMapMgr:GetInstanceLua():GetCurrentPixelMap()
  if pixelmap then
    for x = range.x0, range.x1 do
      for y = range.y0, range.y1 do
        local tex = pixelmap:GetTextrureData(x, y)
        if tex then
          local loader, isNew = __private.getOrCreateLoader(self, x, y)
          if isNew then
            loader:setTexture(tex)
          end
        end
      end
    end
  end
end

function __private:getCurrentViewMapUnits()
  local screenW, screenH = self.ctrl:GetCurrentSceneWH()
  local blockVect00 = __private.uiScreen2lblockPos(self, {x = 0, y = screenH})
  local blockVect11 = __private.uiScreen2lblockPos(self, {x = screenW, y = 0})
  local mapMinX = PixelMapCommon:BlockToChunk32(blockVect00.x)
  local mapMinY = PixelMapCommon:BlockToChunk32(blockVect00.y)
  local mapMaxX = PixelMapCommon:BlockToChunk32(blockVect11.x)
  local mapMaxY = PixelMapCommon:BlockToChunk32(blockVect11.y)
  return {
    x0 = mapMinX,
    y0 = mapMinY,
    x1 = mapMaxX,
    y1 = mapMaxY
  }
end

function __private:getNodeMapUnitName(x, y)
  return x .. "_" .. y
end

function __private:getOrCreateLoader(x, y)
  local isNew = false
  local nodeName = __private.getNodeMapUnitName(self, x, y)
  local parentNode = self.view.mm_map_window
  local loader = self.view.mm_map_window:getChild(nodeName)
  if not loader then
    __private.checkAndDelFarNode(self)
    loader = tolua.cast(GLoader:create(), "miniui.GLoader")
    local size = self.view.mm_map_window:getSize()
    loader:setSize(size.width, size.height)
    loader:setName(nodeName)
    parentNode:addChild(loader)
    loader:addRelation(parentNode, Left_Left_RelationType, true)
    loader:addRelation(parentNode, Top_Top_RelationType, true)
    loader:addRelation(parentNode, Size_RelationType, false)
    loader:setFill(5)
    local posx, posy = __private.getUIPosByMapUnitPos(self, x, y)
    loader:setPosition(posx, posy)
    self.m_allMapUnits[#self.m_allMapUnits + 1] = {
      x = x,
      y = y,
      node = loader
    }
    isNew = true
  end
  return loader, isNew
end

function __private:checkAndDelFarNode()
  if #self.m_allMapUnits > self.MAX_SHOW then
    local screenW, screenH = self.ctrl:GetCurrentSceneWH()
    local bx, by = __private.uiScreen2lblockPos(self, screenW / 2, screenH / 2)
    local centerX, centerY = PixelMapCommon:BlockToChunk32(bx), PixelMapCommon:BlockToChunk32(by)
    table.sort(self.m_allMapUnits, function(a, b)
      return math.pow(a.x - centerX, 2) + math.pow(a.y - centerY, 2) < math.pow(b.x - centerX, 2) + math.pow(b.y - centerY, 2)
    end)
    local pixelmap = PixelMapMgr:GetInstanceLua():GetCurrentPixelMap()
    for i = #self.m_allMapUnits, self.MAX_SHOW, -1 do
      self.m_allMapUnits[i].node:removeFromParent()
      table.remove(self.m_allMapUnits, i)
    end
  end
end

function __private:getUIPosByMapUnitPos(x, y)
  local _x, _y, _z = CoordDivBlock(CurMainPlayer:getPosition(0, 0, 0))
  _x = PixelMapCommon:BlockToChunk32(_x)
  _z = PixelMapCommon:BlockToChunk32(_z)
  local size = self.view.mm_map_window:getSize()
  return (x - _x) * size.width, (_z - y) * size.width
end

function __private:moveMap(x, y)
  self.view.mm_map_window:setPosition(self.view.mm_map_window:getX() + x, self.view.mm_map_window:getY() + y)
  self.ctrl:OnMapChange("pos")
  __private.AdjustMapPos(self)
end

function __private:listenMoveEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.mm_forTouch, UIEventType_TouchMove, function(obj, context)
    if self.m_mapIsMoveing then
      return
    end
    local inputEvent = context:getInput()
    local touch = inputEvent:getTouch()
    if touch then
      local delta = touch:getDelta()
      __private.moveMap(self, delta.x, -delta.y)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.mm_forTouch, UIEventType_TouchEnd, function(obj, context)
    if self.m_mapIsMoveing then
      return
    end
    __private.loadCurrentViewMap(self)
  end)
end

function __private:listenScale()
  local function changeScroll(ppSensitivity)
    local slider = self.view.mm_Slider1
    
    local oldValue = slider:getValue()
    local newValue = oldValue + ppSensitivity
    if newValue < 0 then
      newValue = 0
    elseif 100 < newValue then
      newValue = 100
    end
    slider:setValue(newValue)
    return newValue
  end
  
  local function scrollValue2Scale()
    local value = self.view.mm_Slider1:getValue()
    return self.MIN_SCALE + self.m_perScale * value
  end
  
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_MouseWheel, function(obj, context)
    if self.m_mapIsMoveing then
      return
    end
    local delta = context:getInput():getMouseWheelDelta()
    local pos = context:getInput():getPosition()
    local sensitivity = 5
    if 0 < delta then
      sensitivity = -sensitivity
    end
    changeScroll(sensitivity)
    local scale = scrollValue2Scale()
    __private.mapScale(self, scale, pos.x, pos.y)
  end)
  local enlargeBtn = self.view.root:getChild("btn_increase")
  local scrollBar = self.view.root:getChild("Slider1")
  local narrowBtn = self.view.root:getChild("btn_narrow")
  if enlargeBtn then
    GetInst("MiniUIEventDispatcher"):addEventListener(enlargeBtn, UIEventType_Click, function(obj, context)
      if self.m_mapIsMoveing then
        return
      end
      changeScroll(5)
      local scale = scrollValue2Scale()
      __private.mapScale(self, scale)
    end)
  end
  if narrowBtn then
    GetInst("MiniUIEventDispatcher"):addEventListener(narrowBtn, UIEventType_Click, function(obj, context)
      if self.m_mapIsMoveing then
        return
      end
      changeScroll(-5)
      local scale = scrollValue2Scale()
      __private.mapScale(self, scale)
    end)
  end
  if scrollBar then
    GetInst("MiniUIEventDispatcher"):addEventListener(scrollBar, UIEventType_Changed, function(obj, context)
      if self.m_mapIsMoveing then
        return
      end
      local scale = scrollValue2Scale()
      __private.mapScale(self, scale)
    end)
  end
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.m_sceneSCKey = GetInst("MiniUIEventDispatcher"):addEventListener(scence, UIEventType_SizeChange, function(obj, context)
    __private.AdjustMaskPos(self)
  end)
end

function __private:mapScale(pScale, pMouseX, pMouseY)
  local mainMapPos = self.view.mm_map_window:getPosition()
  if not self.view.mm_map_window._luaOriSize then
    self.view.mm_map_window._luaOriSize = {}
    local OriSize = self.view.mm_map_window:getSize()
    self.view.mm_map_window._luaOriSize.width = OriSize.width
    self.view.mm_map_window._luaOriSize.height = OriSize.height
  end
  if not self.view.mm_map_window._luaCurrentSizeScale then
    self.view.mm_map_window._luaCurrentSizeScale = 1
  end
  self.view.mm_map_window._luaCurrentSizeScale = pScale
  if pMouseX then
    local anchorX = (pMouseX - mainMapPos.x) / self.view.mm_map_window:getSize().width
    local anchorY = (pMouseY - mainMapPos.y) / self.view.mm_map_window:getSize().height
    self.view.mm_map_window:setPivot(anchorX, anchorY)
  else
    local screenW, screenH = self.ctrl:GetCurrentSceneWH()
    local anchorX = (screenW / 2 - mainMapPos.x) / self.view.mm_map_window:getSize().width
    local anchorY = (screenH / 2 - mainMapPos.y) / self.view.mm_map_window:getSize().height
    self.view.mm_map_window:setPivot(anchorX, anchorY)
  end
  self.view.mm_map_window:setSize(__private.float2Int(self, self.view.mm_map_window._luaOriSize.width * pScale), __private.float2Int(self, self.view.mm_map_window._luaOriSize.height * pScale))
  __private.AdjustMapPos(self)
  __private.loadCurrentViewMap(self)
  self.ctrl:OnMapChange("size", {
    scale = self.view.mm_map_window._luaCurrentSizeScale or 1
  })
end

function __private:AdjustMapPos()
  self.view.mm_map_window:setPosition(__private.float2Int(self, self.view.mm_map_window:getX()), __private.float2Int(self, self.view.mm_map_window:getY()))
  __private.AdjustAllMap(self)
  __private.AdjustMaskPos(self)
end

function __private:AdjustMaskPos()
  local adjustX, adjustY = PixelMapCommon:BlockToChunk(self.m_playerBlockPos.x) * 16, PixelMapCommon:BlockToChunk(self.m_playerBlockPos.y) * 16
  local vectBlock = {
    x = adjustX - self.UNIT_MAP_DIM / 2,
    y = adjustY + self.UNIT_MAP_DIM / 2 - 1
  }
  local vectUI = __private.block2uiScreenPos(self, vectBlock)
  self.view.mm_window:setPosition(math.ceil(vectUI.x), math.ceil(vectUI.y))
  __private.changeMaskTransform(self)
  local nodes = {
    self.view.mm_window,
    self.view.mm_right,
    self.view.mm_top,
    self.view.mm_bottom,
    self.view.mm_left
  }
  for k, node in pairs(nodes) do
    node:setSize(__private.float2Int(self, node:getWidth()), __private.float2Int(self, node:getHeight()))
    node:setPosition(__private.float2Int(self, node:getX()), __private.float2Int(self, node:getY()))
  end
end

function __private:getMapSizeScale()
  return self.view.mm_map_window:getWidth() / self.view.mm_map_window._luaOriSize.width
end

function __private:paramConvertForPos(pValue1, pValue2)
  if type(pValue1) == "number" then
    return pValue1, pValue2
  else
    return pValue1.x, pValue1.y
  end
end

function __private:returnConvertForPos(pValue1, pValue2, pX, pY)
  if type(pValue1) == "number" then
    return pX, pY
  else
    return {x = pX, y = pY}
  end
end

function __private:ori2ScaleMapPos(pValue1, pValue2)
  local scale = __private.getMapSizeScale(self)
  local x, y = __private.paramConvertForPos(self, pValue1, pValue2)
  x, y = x * scale, y * scale
  return __private.returnConvertForPos(self, pValue1, pValue2, x, y)
end

function __private:scale2OriMapPos(pValue1, pValue2)
  local scale = __private.getMapSizeScale(self)
  local x, y = __private.paramConvertForPos(self, pValue1, pValue2)
  x, y = x / scale, y / scale
  return __private.returnConvertForPos(self, pValue1, pValue2, x, y)
end

function __private:ui2blockMapPosRaw(pX, pY)
  local UI00_blockPos = {
    x = self.m_playerBlockPos.x - self.m_playerUIPos.x,
    y = self.m_playerBlockPos.y + self.m_playerUIPos.y
  }
  return UI00_blockPos.x + pX, UI00_blockPos.y - pY
end

function __private:ui2blockMapPos(pValue1, pValue2)
  pValue1, pValue2 = __private.scale2OriMapPos(self, pValue1, pValue2)
  local x, y = __private.paramConvertForPos(self, pValue1, pValue2)
  x, y = __private.ui2blockMapPosRaw(self, x, y)
  return __private.returnConvertForPos(self, pValue1, pValue2, x, y)
end

function __private:block2uiMapPosRaw(pX, pY)
  local UI00_blockPos = {
    x = self.m_playerBlockPos.x - self.m_playerUIPos.x,
    y = self.m_playerBlockPos.y + self.m_playerUIPos.y
  }
  return pX - UI00_blockPos.x, UI00_blockPos.y - pY
end

function __private:block2uiMapPos(pValue1, pValue2)
  local x, y = __private.paramConvertForPos(self, pValue1, pValue2)
  x, y = __private.block2uiMapPosRaw(self, x, y)
  x, y = __private.ori2ScaleMapPos(self, x, y)
  return __private.returnConvertForPos(self, pValue1, pValue2, x, y)
end

function __private:uiScreen2lblockPos(pValue1, pValue2)
  local x, y = __private.paramConvertForPos(self, pValue1, pValue2)
  local vect2 = self.view.mm_map_window:globalToLocal({x = x, y = y})
  vect2 = __private.ui2blockMapPos(self, vect2)
  return __private.returnConvertForPos(self, pValue1, pValue2, vect2.x, vect2.y)
end

function __private:block2uiScreenPos(pValue1, pValue2)
  pValue1, pValue2 = __private.block2uiMapPos(self, pValue1, pValue2)
  local x, y = __private.paramConvertForPos(self, pValue1, pValue2)
  local vect2 = self.view.mm_map_window:localToGlobal({x = x, y = y})
  return __private.returnConvertForPos(self, pValue1, pValue2, vect2.x, vect2.y)
end

function __private:float2Int(pValue)
  local up = math.ceil(pValue)
  if 0.5 < up - pValue then
    return math.floor(pValue)
  else
    return up
  end
end

function __private:changeMaskTransform()
  local centerSize = self.view.mm_window:getSize()
  local centerPos = self.view.mm_window:getPosition()
  local screenW, screenH = self.ctrl:GetCurrentSceneWH()
  
  local function isSizeOk(w, h)
    local ok = 0 < w and 0 < h
    if ok then
      w = w > screenW and screenW or w
      h = h > screenH and screenH or h
      return ok, w, h
    end
    return ok
  end
  
  local topW, topH = screenW, centerPos.y
  local sizeOK, w, h = isSizeOk(topW, topH)
  if sizeOK then
    self.view.mm_top:setSize(topW, topH)
  else
    self.view.mm_top:setSize(0, 0)
  end
  local bottomW, bottomH = screenW, screenH - centerPos.y - centerSize.height
  local sizeOK, w, h = isSizeOk(bottomW, bottomH)
  if sizeOK then
    local y = centerPos.y + centerSize.height
    self.view.mm_bottom:setPosition(0, y)
    self.view.mm_bottom:setSize(bottomW, bottomH)
  else
    self.view.mm_bottom:setSize(0, 0)
  end
  local leftW, leftH = centerPos.x, centerSize.height
  local sizeOK, w, h = isSizeOk(leftW, leftH)
  if sizeOK then
    local x, y = 0, centerPos.y
    self.view.mm_left:setPosition(x, y)
    self.view.mm_left:setSize(leftW, leftH)
  else
    self.view.mm_left:setSize(0, 0)
  end
  local rightW, rightH = screenW - centerPos.x - centerSize.width, centerSize.height
  local sizeOK, w, h = isSizeOk(rightW, rightH)
  if sizeOK then
    local x, y = centerPos.x + centerSize.width, centerPos.y
    self.view.mm_right:setPosition(x, y)
    self.view.mm_right:setSize(rightW, rightH)
  else
    self.view.mm_right:setSize(0, 0)
  end
end

function __private:PrintPosAndSize(pObject, pIsRecurve)
  local levelSign = "__"
  local strT = {}
  
  local function printNode(ppObject, ppLevel, ppIsRecurve)
    local treeStr = "\n"
    local levelStr = ""
    for i = 0, ppLevel do
      levelStr = levelStr .. levelSign
    end
    local name = ppObject:getName()
    local size = ppObject:getSize()
    local pos = ppObject:getPosition()
    local isPivotAsAnchor = ppObject:isPivotAsAnchor() and "true" or "false"
    local pivot = ppObject:getPivot()
    local scaleX = ppObject:getScaleX()
    local scaleY = ppObject:getScaleY()
    treeStr = treeStr .. levelStr .. "name:" .. name .. "\n"
    treeStr = treeStr .. levelStr .. "size:" .. size.width .. "_" .. size.height .. "\n"
    treeStr = treeStr .. levelStr .. "pos:" .. pos.x .. "_" .. pos.y .. "\n"
    treeStr = treeStr .. levelStr .. "scale:" .. scaleX .. "_" .. scaleY .. "\n"
    treeStr = treeStr .. levelStr .. "anchor:" .. pivot.x .. "_" .. pivot.y .. "_" .. isPivotAsAnchor .. ""
    table.insert(strT, treeStr)
    if ppIsRecurve and ppObject.getChildren then
      local objects = ppObject:getChildren()
      for k, v in pairs(objects) do
        printNode(v, ppLevel + 1, ppIsRecurve)
      end
    end
  end
  
  printNode(pObject, 1, pIsRecurve)
  for k, v in pairs(strT) do
    print(v)
  end
end

function __private:AdjustAllMap()
  self.view.mm_map_window:setSize(__private.float2Int(self, self.view.mm_map_window:getWidth()), __private.float2Int(self, self.view.mm_map_window:getHeight()))
  self.view.mm_map_window:setPosition(__private.float2Int(self, self.view.mm_map_window:getX()), __private.float2Int(self, self.view.mm_map_window:getY()))
  local size = self.view.mm_map_window:getSize()
  for k, v in pairs(self.m_allMapUnits) do
    local node = v.node
    node:setSize(size.width, size.height)
    node:setPosition(__private.getUIPosByMapUnitPos(self, v.x, v.y))
  end
  local nodes = {
    self.view.mm_window,
    self.view.mm_right,
    self.view.mm_top,
    self.view.mm_bottom,
    self.view.mm_left
  }
  for k, node in pairs(nodes) do
    node:setSize(__private.float2Int(self, node:getWidth()), __private.float2Int(self, node:getHeight()))
    node:setPosition(__private.float2Int(self, node:getX()), __private.float2Int(self, node:getY()))
  end
end

function PixelMapShowLogic:updateCircle(name, x, y, r, color)
  local node = self.view.mm_map_follow:getChild(name)
  if node then
    local curX, curY = __private.block2uiMapPos(self, x / 100, y / 100)
    local xx = x + r
    local curE, _ = __private.block2uiMapPos(self, xx / 100, y / 100)
    local drr = (curE - curX) * 2
    node:setPosition(curX, curY)
    node:drawEllipse(drr, drr, 2, {
      r = color.a,
      g = color.g,
      b = color.b,
      a = 1
    }, {
      r = color.a,
      g = color.g,
      b = color.b,
      a = 0.5
    })
  end
end

function PixelMapShowLogic:updateLine(name, sx, sz, ex, ez, color)
  local node = self.view.mm_map_follow:getChild(name)
  if node then
    local curX, curY = __private.block2uiMapPos(self, sx / 100, sz / 100)
    local eurx, eurz = __private.block2uiMapPos(self, ex / 100, ez / 100)
    local dx = eurx - curX
    local dz = eurz - curY
    local drr = math.sqrt(dx * dx + dz * dz)
    local linw = 2
    node:setPosition(curX, curY + linw / 2)
    node:drawRect(drr, linw, 0, {
      r = color.a,
      g = color.g,
      b = color.b,
      a = 1
    }, {
      r = color.a,
      g = color.g,
      b = color.b,
      a = 0.5
    })
    node:setRotation(math.deg(math.atan2(dz, dx)))
  end
end

function PixelMapShowLogic:updateRectangle(name, sx, sz, w, h, color)
  local node = self.view.mm_map_follow:getChild(name)
  if node then
    local curX, curY = __private.block2uiMapPos(self, sx / 100, sz / 100)
    local eurx, eurz = __private.block2uiMapPos(self, (sx + w) / 100, (sz + h) / 100)
    local ax = curX > eurx and 1 or 0
    local az = curY > eurz and 1 or 0
    node:setPivot(ax, az, true)
    node:setPosition(curX, curY)
    node:drawRect(math.abs(eurx - curX), math.abs(eurz - curY), 0, {
      r = color.a,
      g = color.g,
      b = color.b,
      a = 1
    }, {
      r = color.a,
      g = color.g,
      b = color.b,
      a = 1
    })
  end
end

function PixelMapShowLogic:newShape(name, visible, type)
  local node = GGraph:create()
  node:setName(name)
  node:setVisible(visible)
  node:setSortingOrder(1000)
  if type == 2 then
    node:setPivot(0.5, 0.5, true)
  elseif type == 0 then
    node:setPivot(0, 0.5, true)
  else
    node:setPivot(0, 0, true)
  end
  self.view.mm_map_follow:addChild(node)
end

function PixelMapShowLogic:showShape(name, showflag)
  if self.view.mm_map_follow:getChild(name) then
    self.view.mm_map_follow:getChild(name):setVisible(showflag)
  end
end

function PixelMapShowLogic:deleteShape(name)
  local node = self.view.mm_map_follow:getChild(name)
  if node then
    self.view.mm_map_follow:removeChild(node)
  end
end
