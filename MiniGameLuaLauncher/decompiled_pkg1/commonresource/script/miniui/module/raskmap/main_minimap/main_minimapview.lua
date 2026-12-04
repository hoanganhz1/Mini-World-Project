local main_minimapView = ClassEx("main_minimapView", ClassList.UIBaseView)
main_minimapView.__private = {}
local __private = main_minimapView.__private

function main_minimapView:Create(param)
  return ClassList.main_minimapView.new(param)
end

function main_minimapView:SetMapRotEnable(rotEnable)
  if type(rotEnable) ~= "boolean" then
    return
  end
  self.mapRotEnable = rotEnable
end

function main_minimapView:GetMapRotEnable()
  return self.mapRotEnable
end

function main_minimapView:Init(param)
  __private.getHandle(self)
  self.UNIT_MAP_DIM = 512
  self.MARKE_SIZE = {width = 30, height = 30}
  self.m_iconScale = 0.3
  self.MAX_SHOW = 5
  self.RADIUS = 85
  self.mapRotEnable = true
  self.root:SetFrameLevel(1)
  self.root:SetFrameStrata(FS_PARENT)
  __private.refreshRadarPos(self)
  self.m_curRadarSteering = GetIWorldConfig():getGameData("radarSteering")
  self.m_lastPlayerRot = CurMainPlayer:getCamera().m_RotateYaw
  local x, y, z = CoordDivBlock(CurMainPlayer:getPosition(0, 0, 0))
  self.m_lastPlayerPos = {
    x = x,
    y = y,
    z = z
  }
  local orix, oriz = PixelMapCommon:Chunk32ToBlock(PixelMapCommon:BlockToChunk32(x)), PixelMapCommon:Chunk32ToBlock(PixelMapCommon:BlockToChunk32(z))
  local mX, mY = self.m_ViewSize.width / 2 - (x - orix), self.m_ViewSize.height / 2 - (self.UNIT_MAP_DIM - (z - oriz) - 1)
  self.mm_map:setPosition(mX, mY)
  self.m_ui002BlockPos = {
    x = orix,
    y = oriz + self.UNIT_MAP_DIM - 1
  }
  __private.refreshPivot(self)
  self.m_allMapUnits = {}
  local owid = CurWorld:getOWID()
  local mapId = CurWorld:getCurMapID()
  local path = "data/" .. "pixelMapMarker/w" .. owid .. "/" .. "m_" .. mapId
  self.m_localData = GetInst("LocalDataManager"):CreatePlayerData("root", path):SetEncryptFlag("xxtea_64")
  self.m_localDataChunk = self.m_localData:GetDataChunk()
  if not self.m_localDataChunk.markData then
    self.m_localDataChunk.markData = {}
  end
  
  function self.m_coustomDataChangeNotify(pMarkerData, pChangeType, pIsOfficalData)
    if not pIsOfficalData then
      __private.customMarkerDataChange(self, pMarkerData, pChangeType)
    else
      __private.customOfficialMarkerDataChange(self, pMarkerData, pChangeType)
    end
  end
  
  self.m_localData:RegDataChangeManualCallBack(self.m_coustomDataChangeNotify)
  self.m_officialMaker = {}
  PixelMapInterface:InitOfficialMaker(self.m_officialMaker)
  self.m_data2Node = {}
  self.m_markNodeCache = {}
  self.m_traceNodeCache = {}
  self.m_dataDriveNodeConfig = {
    {
      changeTpye = MRT_Birth,
      strType = "Birth",
      getData = function(pData)
        PixelMapInterface:InitOfficialMakerBorth(pData)
      end
    },
    {
      changeTpye = MRT_Death,
      strType = "Death",
      getData = function(pData)
        PixelMapInterface:InitOfficialMakerDeath(pData)
      end
    },
    {
      changeTpye = MRT_StarStation,
      strType = "StarStation",
      getData = function(pData)
        PixelMapInterface:InitOfficialMakerStation(pData)
      end
    },
    {
      changeTpye = MRT_Totem,
      strType = "Totem",
      getData = function(pData)
        PixelMapInterface:InitOfficialMakerTotem(pData)
      end
    },
    {
      changeTpye = MRT_Portal,
      strType = "Portal",
      getData = function(pData)
        PixelMapInterface:InitOfficialMakerTransfer(pData)
      end
    },
    {
      changeTpye = MRT_Boss,
      strType = "Boss",
      getData = function(pData)
        PixelMapInterface:InitOfficialMakerBoss(pData)
      end
    },
    {
      changeTpye = MRT_Death_Jar,
      strType = "DeathJar",
      getData = function(pData)
        PixelMapInterface:InitOfficialMakerDeathJar(pData)
      end
    },
    {
      changeTpye = MRT_Death_Jar,
      strType = "DeathJarNewest",
      getData = function(pData)
        PixelMapInterface:InitOfficialMakerDeathJar(pData)
      end
    }
  }
  SandboxLua.eventDispatcher:CreateEvent(nil, "refresh_map_tick")
  self.m_refreshCallBack = SandboxLua.eventDispatcher:SubscribeEvent(nil, "refresh_map_tick", function(context)
    if ClientCurGame == nil then
      return
    end
    local paramData = context:GetParamData()
    __private.refreshByTypes(self, paramData.type)
  end)
end

function main_minimapView:initUi(param)
  __private.regListener(self)
  __private.initMap(self)
  __private.initmarker(self)
  __private.initEles(self)
  __private.regUpdate(self)
end

function main_minimapView:OnRemove()
  self.m_localData:UnRegDataChangeManualCallBack(self.m_coustomDataChangeNotify)
  GetInst("LocalDataManager"):RemoveFromCache(self.m_localData)
  self.m_localDataChunk = nil
  self.m_localData = nil
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "refresh_map_tick", self.m_refreshCallBack)
  self.m_refreshCallBack = nil
  if self.m_sceneSCKey then
    local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    GetInst("MiniUIEventDispatcher"):removeEventListener(scence, self.m_sceneSCKey)
    self.m_sceneSCKey = nil
  end
  GetInst("MiniUIScheduler"):unreg(self.m_timer)
  self.m_timer = nil
end

function __private:refreshRadarPos()
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.m_screenSize = {
    width = scence:getWidth(),
    height = scence:getHeight()
  }
  self.m_ViewSize = self.root:getSize()
  local rightOffset, TopOffset = 40, 20
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    rightOffset = 33
    TopOffset = 67
  end
  local edge = UIFrameMgr:GetScreenEdge()
  if 0 < edge and Director:getInstance():getGLView() and Director:getInstance():getGLView().getScaleX then
    edge = edge / Director:getInstance():getGLView():getScaleX()
  end
  rightOffset = rightOffset + edge
  self.root:setPosition(self.m_screenSize.width - self.m_ViewSize.width - rightOffset, TopOffset)
end

function __private:refreshByTypes(pTypes)
  if MapInfoRefreshCenter:HasType(MRT_SelfTransform, pTypes) then
    __private.refreshSelfTransform(self)
  else
    for k, config in pairs(self.m_dataDriveNodeConfig) do
      if MapInfoRefreshCenter:HasType(config.changeTpye, pTypes) then
        __private.delMarkerByType(self, config.strType)
        local data = {}
        config.getData(data)
        for k, v in pairs(data) do
          PixelMapInterface:FillMakerData(v)
          __private.createAndInitMarkerNode(self, v)
        end
        __private.refreshTraceNode(self)
      end
    end
  end
end

function __private:delMarkerByType(pType)
  if #self.m_data2Node > 0 then
    for i = #self.m_data2Node, 1, -1 do
      if self.m_data2Node[i].data.type == pType then
        local bindData = table.remove(self.m_data2Node, i)
        __private.delMarkerNode(self, bindData.markerNode)
        if bindData.traceNode then
          __private.delTraceNode(self, bindData.traceNode)
        end
      end
    end
  end
end

function __private:refreshOtherPlayer()
  __private.delMarkerByType(self, "OtherPlayer")
  local data = {}
  PixelMapInterface:InitOfficialMakerOtherPlayer(data)
  for k, v in pairs(data) do
    PixelMapInterface:FillMakerData(v)
    __private.createAndInitMarkerNode(self, v)
  end
  __private.refreshTraceNode(self)
end

function __private:isTransformChange()
  local isXZChange = false
  local isYChange = false
  local isRotChange = false
  local curX, curY, curZ = CoordDivBlock(CurMainPlayer:getPosition(0, 0, 0))
  if curX ~= self.m_lastPlayerPos.x or curZ ~= self.m_lastPlayerPos.z then
    isXZChange = true
    self.m_lastPlayerPos.x = curX
    self.m_lastPlayerPos.z = curZ
  end
  if curY ~= self.m_lastPlayerPos.y then
    isYChange = true
    self.m_lastPlayerPos.y = curY
  end
  local angle = CurMainPlayer:getCamera().m_RotateYaw
  if self.m_lastPlayerRot ~= angle then
    isRotChange = true
    self.m_lastPlayerRot = angle
  end
  return isXZChange, isYChange, isRotChange
end

function __private:refreshSelfTransform()
  local lastX, lastZ = self.m_lastPlayerPos.x, self.m_lastPlayerPos.z
  local isXZChange, isYChange, isRotChange = __private.isTransformChange(self)
  if isXZChange then
    local offsetX, offsetY = self.m_lastPlayerPos.x - lastX, self.m_lastPlayerPos.z - lastZ
    __private.moveMap(self, -offsetX, offsetY)
    __private.refreshPos(self)
  end
  if isYChange then
    __private.refreshPos(self)
  end
  if isRotChange then
    __private.refreshPlayerRot(self)
  end
end

function __private:customMarkerDataChange(pMarkerData, pChangeType)
  if pChangeType == "add" then
    __private.createAndInitMarkerNode(self, pMarkerData)
  elseif pChangeType == "del" then
    for i = #self.m_data2Node, 1, -1 do
      if self.m_data2Node[i].data == pMarkerData then
        local bindData = table.remove(self.m_data2Node, i)
        __private.delMarkerNode(self, bindData.markerNode)
        if bindData.traceNode then
          __private.delTraceNode(self, bindData.traceNode)
        end
        break
      end
    end
  elseif pChangeType == "edit" then
    for i = #self.m_data2Node, 1, -1 do
      if self.m_data2Node[i].data == pMarkerData then
        __private.refreshMarkerNode(self, self.m_data2Node[i])
        break
      end
    end
  end
end

function __private:customOfficialMarkerDataChange(pMarkerData, pChangeType)
  for i = #self.m_data2Node, 1, -1 do
    if self.m_data2Node[i].data.posX == pMarkerData.posX and self.m_data2Node[i].data.posZ == pMarkerData.posZ and self.m_data2Node[i].data.type == pMarkerData.type then
      self.m_data2Node[i].data.isTrace = pMarkerData.isTrace
      __private.refreshMarkerNode(self, self.m_data2Node[i])
      break
    end
  end
end

function __private:getHandle()
  self.mm_bkg = self.root:getChild("bkg")
  self.mm_map = self.root:getChild("n35"):getChild("map")
  self.mm_mask = self.root:getChild("n35"):getChild("mask")
  self.mm_position = self.root:getChild("position")
  self.mm_title_location = self.root:getChild("title_location")
  self.mm_title_time = self.root:getChild("title_time")
  self.mm_traceParen = self.root:getChild("traceParen")
end

function __private:regListener()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.mm_bkg, UIEventType_Click, function(obj, context)
    AccelKey_Map()
  end)
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.m_sceneSCKey = GetInst("MiniUIEventDispatcher"):addEventListener(scence, UIEventType_SizeChange, function(obj, context)
    __private.refreshRadarPos(self)
  end)
end

function __private:getCurrentViewMapUnits()
  local x00, y00 = __private.view2BlockPos(self, 0, self.m_ViewSize.height)
  local x11, y11 = __private.view2BlockPos(self, self.m_ViewSize.width, 0)
  local mapMinX = PixelMapCommon:BlockToChunk32(x00)
  local mapMinY = PixelMapCommon:BlockToChunk32(y00)
  local mapMaxX = PixelMapCommon:BlockToChunk32(x11)
  local mapMaxY = PixelMapCommon:BlockToChunk32(y11)
  return {
    x0 = mapMinX,
    y0 = mapMinY,
    x1 = mapMaxX,
    y1 = mapMaxY
  }
end

function __private:getOrCreateLoader(x, y)
  local isNew = false
  local nodeName = __private.getNodeMapUnitName(self, x, y)
  local parentNode = self.mm_map
  local loader = parentNode:getChild(nodeName)
  if not loader then
    __private.checkAndDelFarNode(self)
    loader = tolua.cast(GLoader:create(), "miniui.GLoader")
    loader:setSize(self.UNIT_MAP_DIM, self.UNIT_MAP_DIM)
    loader:setName(nodeName)
    parentNode:addChild(loader)
    loader:addRelation(parentNode, Left_Left_RelationType, true)
    loader:addRelation(parentNode, Top_Top_RelationType, true)
    loader:addRelation(parentNode, Size_RelationType, false)
    loader:setFill(1)
    local posx, posy = __private.getMapPosByUnitPos(self, x, y)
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

function __private:getNodeMapUnitName(x, y)
  return x .. "_" .. y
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

function __private:initMap()
  __private.loadCurrentViewMap(self)
end

function __private:initmarker()
  for k, v in pairs(self.m_officialMaker) do
    __private.createAndInitMarkerNode(self, v)
  end
  for k, v in pairs(self.m_localDataChunk.markData) do
    __private.createAndInitMarkerNode(self, v)
  end
end

function __private:createAndInitMarkerNode(pMarkerData)
  local node = __private.createMarkerNode(self)
  node:getChild("loader_point"):setIcon(pMarkerData.iconName)
  node:setName(pMarkerData.name)
  node:getChild("name"):setText(pMarkerData.name)
  node:getChild("name"):setVisible(false)
  node:setScale(self.m_iconScale, self.m_iconScale)
  node:setPosition(__private.block2MapPos(self, pMarkerData.posX, pMarkerData.posZ))
  self.mm_map:addChild(node)
  node:setSortingOrder(pMarkerData.level - 1)
  node:setSortingOrder(pMarkerData.level)
  local bindData = {
    data = pMarkerData,
    markerNode = node,
    traceNode = nil
  }
  if pMarkerData.isRadarTrace or pMarkerData.isTrace then
    node:getChild("trackAction"):setVisible(true)
    __private.creatTracePoint(self, bindData)
  end
  node.__bindData = bindData
  table.insert(self.m_data2Node, bindData)
  __private.refreshTraceNode(self)
  return bindData
end

function __private:refreshMarkerNode(pBindData)
  local node = pBindData.markerNode
  local pMarkerData = pBindData.data
  node:getChild("loader_point"):setIcon(pMarkerData.iconName)
  node:setName(pMarkerData.name)
  node:getChild("name"):setText(pMarkerData.name)
  node:setPosition(__private.block2MapPos(self, pMarkerData.posX, pMarkerData.posZ))
  node:getChild("trackAction"):setVisible(pMarkerData.isTrace or pMarkerData.isRadarTrace)
  if (pMarkerData.isTrace or pMarkerData.isRadarTrace) and not pBindData.traceNode then
    __private.creatTracePoint(self, pBindData)
  elseif not pMarkerData.isTrace and not pMarkerData.isRadarTrace and pBindData.traceNode then
    __private.delTraceNode(self, pBindData.traceNode)
    pBindData.traceNode = nil
  end
end

function __private:refreshTraceNode()
  for k, bindData in pairs(self.m_data2Node) do
    __private.refreshOneTraceNode(self, bindData)
  end
end

function __private:refreshOneTraceNode(pBindData)
  if not pBindData.traceNode then
    return
  end
  local viewCenterPos = {
    x = self.m_ViewSize.width / 2,
    y = self.m_ViewSize.height / 2
  }
  
  local function isIn(ppX, ppY)
    return math.pow(viewCenterPos.x - ppX, 2) + math.pow(viewCenterPos.y - ppY, 2) < self.RADIUS * self.RADIUS
  end
  
  local function getAngleAndPos(curX, curY)
    local x, y = curX - viewCenterPos.x, curY - viewCenterPos.y
    local l = math.sqrt(x * x + y * y)
    local ppCos, ppSin = x / l, y / l
    local cosAngle = math.deg(math.cos(math.abs(ppCos)))
    local rAngle, rX, rY = 0, 0, 0
    local y_x_rate = math.abs(ppSin / ppCos)
    if -1 <= ppCos and ppCos < 0 and -1 < ppSin and ppSin <= 0 then
      rAngle = 90 + cosAngle
    elseif 0 <= ppCos and ppCos < 1 and -1 <= ppSin and ppSin < 0 then
      rAngle = 270 - cosAngle
    elseif 0 < ppCos and ppCos <= 1 and 0 <= ppSin and ppSin < 1 then
      rAngle = 270 + cosAngle
    elseif -1 < ppCos and ppCos <= 0 and 0 < ppSin and ppSin <= 1 then
      rAngle = 90 - cosAngle
    else
      print("error")
    end
    rX = viewCenterPos.x + self.RADIUS * ppCos
    rY = viewCenterPos.y + self.RADIUS * ppSin
    return rAngle, rX, rY
  end
  
  local curX, curY = __private.Block2ViewPos(self, pBindData.data.posX, pBindData.data.posZ)
  if isIn(curX, curY) then
    pBindData.traceNode:setVisible(false)
  else
    pBindData.traceNode:setVisible(true)
    local angle, _x, _y = getAngleAndPos(curX, curY)
    pBindData.traceNode:setPosition(_x, _y)
    pBindData.traceNode:setRotation(angle)
  end
end

function __private:creatTracePoint(pBindData)
  local markerData = pBindData.data
  local x, y, icon, name = markerData.posX, markerData.posZ, markerData.iconName, markerData.name
  local trackPoint = __private.createTraceNode(self)
  trackPoint:getChild("loader_point"):setIcon(icon)
  self.mm_traceParen:addChild(trackPoint)
  trackPoint:setName(name)
  trackPoint:setVisible(false)
  trackPoint:setScale(self.m_iconScale, self.m_iconScale)
  pBindData.traceNode = trackPoint
  trackPoint.__bindData = pBindData
end

function __private:initEles()
  __private.refreshPlayerRot(self)
  __private.refreshPos(self)
  __private.refreshTime(self)
end

function __private:regUpdate()
  local updateCounter = 0
  
  local function _update()
    updateCounter = updateCounter + 1
    if not GetInst("MiniUIManager"):IsShown("main_minimapAutoGen") then
      return
    end
    if updateCounter % 20 == 0 then
      __private.refreshTime(self)
    end
    if updateCounter % 4 == 0 then
      __private.refreshByTypes(self, MRT_Boss)
    end
    if 0 < AccountManager:getMultiPlayer() and updateCounter % 4 == 0 then
      __private.refreshOtherPlayer(self)
    end
    if #self.m_allMapUnits == 0 then
      __private.loadCurrentViewMap(self)
    end
    local curSteering = GetIWorldConfig():getGameData("radarSteering")
    if curSteering ~= self.m_curRadarSteering then
      self.m_curRadarSteering = curSteering
      __private.refreshPivot(self)
      __private.refreshPlayerRot(self)
    end
  end
  
  self.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, _update, 0.05, -1, nil, false)
end

function __private:refreshTime()
  if not ClientCurGame or not ClientCurGame.getGameTimeHour then
    return
  end
  local hour = ClientCurGame:getGameTimeHour()
  local min = ClientCurGame:getGameTimeMinute()
  self.mm_title_time:setText(hour .. ":" .. min)
  if not CurWorld:isDaytime() then
    self.root:getController("c1"):setSelectedIndex(1)
  else
    self.root:getController("c1"):setSelectedIndex(0)
  end
end

function __private:refreshPos()
  self.mm_title_location:setText(self.m_lastPlayerPos.x .. "," .. self.m_lastPlayerPos.y .. "," .. self.m_lastPlayerPos.z)
end

function __private:refreshPlayerRot()
  if not self.mapRotEnable then
    return
  end
  if self.m_curRadarSteering == 1 then
    self.mm_position:setRotation(self.m_lastPlayerRot)
    self.mm_map:setRotation(0)
    self.mm_traceParen:setRotation(0)
  else
    self.mm_position:setRotation(0)
    self.mm_map:setRotation(-self.m_lastPlayerRot)
    self.mm_traceParen:setRotation(-self.m_lastPlayerRot)
  end
end

function __private:refreshPivot()
  if self.m_curRadarSteering == 0 then
    local mapX, mapY = __private.block2MapPos(self, self.m_lastPlayerPos.x, self.m_lastPlayerPos.z)
    local anchorX = mapX / self.mm_map:getSize().width
    local anchorY = mapY / self.mm_map:getSize().height
    self.mm_map:setPivot(anchorX, anchorY)
  else
    self.mm_map:setPivot(0, 0)
  end
end

function __private:moveMap(x, y)
  self.mm_map:setPosition(self.mm_map:getX() + x, self.mm_map:getY() + y)
  __private.refreshPivot(self)
  __private.loadCurrentViewMap(self)
  __private.refreshTraceNode(self)
end

function __private:checkAndDelFarNode()
  if #self.m_allMapUnits > self.MAX_SHOW then
    local bx, by = __private.view2BlockPos(self, self.m_ViewSize.width / 2, self.m_ViewSize.height / 2)
    local centerX, centerY = PixelMapCommon:BlockToChunk32(bx), PixelMapCommon:BlockToChunk32(by)
    table.sort(self.m_allMapUnits, function(a, b)
      return math.pow(a.x - centerX, 2) + math.pow(a.y - centerY, 2) < math.pow(b.x - centerX, 2) + math.pow(b.y - centerY, 2)
    end)
    for i = #self.m_allMapUnits, self.MAX_SHOW, -1 do
      self.m_allMapUnits[i].node:removeFromParent()
      table.remove(self.m_allMapUnits, i)
    end
  end
end

function __private:getMapPosByUnitPos(x, y)
  local bX, bY = PixelMapCommon:Chunk32ToBlock(x), PixelMapCommon:Chunk32ToBlock(y)
  bY = bY + self.UNIT_MAP_DIM - 1
  return __private.block2MapPos(self, bX, bY)
end

function __private:map2BlockPos(pX, pY)
  return self.m_ui002BlockPos.x + pX, self.m_ui002BlockPos.y - pY
end

function __private:block2MapPos(pX, pY)
  return pX - self.m_ui002BlockPos.x, self.m_ui002BlockPos.y - pY
end

function __private:view2BlockPos(pX, pY)
  local x, y = self.mm_map:getX(), self.mm_map:getY()
  local mapX, mapY = pX - x, pY - y
  return __private.map2BlockPos(self, mapX, mapY)
end

function __private:Block2ViewPos(pX, pY)
  local pos = self.mm_map:getPosition()
  local mapX, mapY = __private.block2MapPos(self, pX, pY)
  return pos.x + mapX, pos.y + mapY
end

function __private:createMarkerNode()
  if #self.m_markNodeCache == 0 then
    local node = UIPackage:createObject("adventure", "icon_point")
    return node
  else
    local node = table.remove(self.m_markNodeCache, 1)
    node:setVisible(true)
    return node
  end
end

function __private:delMarkerNode(pNode)
  if pNode == nil then
    return
  end
  pNode.__bindData = nil
  pNode:setVisible(false)
  table.insert(self.m_markNodeCache, pNode)
end

function __private:createTraceNode()
  if #self.m_traceNodeCache == 0 then
    return UIPackage:createObject("adventure", "icon_point_map")
  else
    local node = table.remove(self.m_traceNodeCache, 1)
    node:setVisible(true)
    return node
  end
end

function __private:delTraceNode(pNode)
  if pNode == nil then
    return
  end
  pNode.__bindData = nil
  pNode:setVisible(false)
  table.insert(self.m_traceNodeCache, pNode)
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
    treeStr = treeStr .. levelStr .. "name:" .. name .. "\n"
    local size = ppObject:getSize()
    local pos = ppObject:getPosition()
    treeStr = treeStr .. levelStr .. "size:" .. size.width .. "_" .. size.height .. "\n"
    treeStr = treeStr .. levelStr .. "pos:" .. pos.x .. "_" .. pos.y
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

function main_minimapView:updateCircle(name, x, y, r, color)
  local node = self.mm_map:getChild(name)
  if node then
    local curX, curY = __private.block2MapPos(self, x / 100, y / 100)
    local xx = x + r
    local curE, _ = __private.block2MapPos(self, xx / 100, y / 100)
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

function main_minimapView:updateLine(name, sx, sz, ex, ez, color)
  local node = self.mm_map:getChild(name)
  if node then
    local curX, curY = __private.block2MapPos(self, sx / 100, sz / 100)
    local eurx, eurz = __private.block2MapPos(self, ex / 100, ez / 100)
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

function main_minimapView:updateRectangle(name, sx, sz, w, h, color)
  local node = self.mm_map:getChild(name)
  if node then
    local curX, curY = __private.block2MapPos(self, sx / 100, sz / 100)
    local eurx, eurz = __private.block2MapPos(self, (sx + w) / 100, (sz + h) / 100)
    local ax = 0
    local az = 0
    if curX > eurx then
      ax = 1
    end
    if curY > eurz then
      az = 1
    end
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

function main_minimapView:newShape(name, visible, type)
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
  self.mm_map:addChild(node)
end

function main_minimapView:showShape(name, showflag)
  if self.mm_map:getChild(name) then
    self.mm_map:getChild(name):setVisible(showflag)
  end
end

function main_minimapView:deleteShape(name)
  local node = self.mm_map:getChild(name)
  if node then
    self.mm_map:removeChild(node)
  end
end

function main_minimapView:updateColor(name, color)
  local node = self.mm_map:getChild(name)
  if node then
    node:setColor(color)
  end
end
