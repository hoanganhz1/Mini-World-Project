local PixelMapMarkerLogic = ClassEx("PixelMapMarkerLogic")
PixelMapMarkerLogic.__private = {}
local __private = PixelMapMarkerLogic.__private

function PixelMapMarkerLogic:Init(param)
  self.ctrl = param.ctrl
  self.model = param.model
  self.view = param.view
  local owid = CurWorld:getOWID()
  local mapId = CurWorld:getCurMapID()
  local path = "data/" .. "pixelMapMarker/w" .. owid .. "/" .. "m_" .. mapId
  self.m_localData = GetInst("LocalDataManager"):CreatePlayerData("root", path):SetEncryptFlag("xxtea_64")
  self.m_localDataChunk = self.m_localData:GetDataChunk()
  if not self.m_localDataChunk.markData then
    self.m_localDataChunk.markData = {}
  end
  if not self.m_localDataChunk.officialMarkerDataFill then
    self.m_localDataChunk.officialMarkerDataFill = {}
  end
  self.m_officialMaker = {}
  self.m_data2Node = {}
  self.m_timer = nil
  self.m_movingTraceNode = nil
  self.m_maxLimit = 60
  self.m_curShowMarkerBindData = nil
  self.m_tmpMakerBindData = nil
  self.m_markerConfigNodes = {}
  self.m_counter = 0
  self.m_curMapScale = 1
  self.m_markNodeCache = {}
  self.m_traceNodeCache = {}
  self.m_isChangeedName = false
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

function PixelMapMarkerLogic:Start()
  PixelMapInterface:InitOfficialMaker(self.m_officialMaker)
  __private.initUI(self)
  __private.regListener(self)
  __private.regUpdate(self)
end

function PixelMapMarkerLogic:OnRemove()
  GetInst("MiniUIScheduler"):unreg(self.m_timer)
  self.m_localData:Save(true)
  self.m_localDataChunk = nil
  self.m_localData = nil
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "refresh_map_tick", self.m_refreshCallBack)
  self.m_refreshCallBack = nil
end

function PixelMapMarkerLogic:OnMapChange(pType, pParam)
  if pType == "size" or pType == "pos" then
    __private.refreshTraceNode(self)
    if pType == "size" then
      self.m_curMapScale = pParam.scale
      __private.refreshMarkerVisibleByScale(self, pParam.scale)
    end
  end
end

function PixelMapMarkerLogic:OnESCCall()
  local curCtrlIndex = self.view.root:getController("c1"):getSelectedIndex()
  if curCtrlIndex == 0 then
    PixelMapInterface:HideMiniMap()
  elseif curCtrlIndex == 1 then
    self.view.root:getController("c1"):setSelectedIndex(0)
  elseif curCtrlIndex == 2 then
    __private.popClose(self)
  elseif curCtrlIndex == 3 then
    __private.popClose(self)
  end
end

function __private:refreshMarkerVisibleByScale(pCurScale)
  for k, bindData in pairs(self.m_data2Node) do
    __private.refreshOneMarkerVisibleByScale(self, bindData, pCurScale)
  end
end

function __private:refreshOneMarkerVisibleByScale(pBindData, pCurScale)
  if pCurScale >= pBindData.data.zoomMin and pCurScale <= pBindData.data.zoomMax then
    pBindData.markerNode:setVisible(true)
  else
    pBindData.markerNode:setVisible(false)
  end
end

function __private:refreshByTypes(pTypes)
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
      __private.refreshMarkerCounterNode(self)
    end
  end
end

function __private:delMarkerByType(pType)
  for i = #self.m_data2Node, 1, -1 do
    if self.m_data2Node[i].data.type == pType then
      local bindData = table.remove(self.m_data2Node, i)
      __private.delMarkerNode(self, bindData.markerNode)
      if bindData.traceNode then
        __private.delTraceNode(self, bindData.traceNode)
      end
      if self.m_curShowMarkerBindData == bindData then
        __private.hideMarkerInfoEdit(self)
        self.m_curShowMarkerBindData = nil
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
  __private.refreshMarkerCounterNode(self)
end

function __private:regUpdate()
  local function _update()
    self.m_counter = self.m_counter + 1
    
    if not GetInst("MiniUIManager"):IsShown("pixelmapAutoGen") then
      return
    end
    if AccountManager:getMultiPlayer() > 0 and self.m_counter % 20 == 0 then
      __private.refreshOtherPlayer(self)
      __private.refreshByTypes(self, MRT_Boss)
    end
  end
  
  self.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.view.root, _update, 0.01, -1, nil, false)
end

function __private:initUI()
  __private.initMarkerInfoItem(self)
  for k, v in pairs(self.m_officialMaker) do
    __private.createAndInitMarkerNode(self, v)
  end
  for k, v in pairs(self.m_localDataChunk.markData) do
    __private.createAndInitMarkerNode(self, v)
  end
  __private.refreshDisplayState(self)
  __private.refreshTraceNode(self)
  __private.refreshMarkerCounterNode(self)
end

function __private:createAndInitMarkerNode(pMarkerData, pIsTmp)
  local node = __private.createMarkerNode(self)
  node:getChild("loader_point"):setIcon(pMarkerData.iconName)
  node:setName(pMarkerData.name)
  node:getChild("name"):setText(pMarkerData.name)
  node:getChild("name"):setVisible(false)
  if pMarkerData.pixelMapScale then
    node:setScale(pMarkerData.pixelMapScale, pMarkerData.pixelMapScale)
  end
  self.ctrl:AddChildToMap(node, pMarkerData.posX, pMarkerData.posZ)
  node:setSortingOrder(pMarkerData.level - 1)
  node:setSortingOrder(pMarkerData.level)
  local bindData = {
    data = pMarkerData,
    markerNode = node,
    traceNode = nil
  }
  if not pIsTmp then
    table.insert(self.m_data2Node, bindData)
  end
  if pMarkerData.isTrace then
    node:getChild("trackAction"):setVisible(true)
    __private.creatTracePoint(self, bindData)
  else
    node:getChild("trackAction"):setVisible(false)
  end
  if not pIsTmp then
    node.__clickKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_Click, function(obj, context)
      local curCtrlIndex = self.view.root:getController("c1"):getSelectedIndex()
      if curCtrlIndex == 0 then
      elseif curCtrlIndex == 1 then
      elseif curCtrlIndex == 2 then
        if self.m_tmpMakerBindData then
          __private.delOneMarkerAllByBindData(self, self.m_tmpMakerBindData)
        else
          __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
          self.m_curShowMarkerBindData = nil
        end
      elseif curCtrlIndex == 3 then
        if self.m_tmpMakerBindData then
          __private.delOneMarkerAllByBindData(self, self.m_tmpMakerBindData)
        else
          __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
          self.m_curShowMarkerBindData = nil
        end
      else
        error("error curCtrlIndex")
      end
      if bindData.data.type == "CustomMark" then
        __private.selectMarkerNode(self, bindData)
        self.m_curShowMarkerBindData = bindData
        __private.showMarkerInfoEdit(self, bindData)
      elseif bindData.data.isCanUI then
        __private.selectMarkerNode(self, bindData)
        self.m_curShowMarkerBindData = bindData
        __private.showOfficialMarkerInfoEdit(self, bindData)
      else
        self.view.root:getController("c1"):setSelectedIndex(0)
      end
    end)
  end
  __private.refreshOneMarkerVisibleByScale(self, bindData, self.m_curMapScale)
  node.__bindData = bindData
  return bindData
end

function __private:selectMarkerNode(pBindData)
  pBindData.markerNode:getController("c1"):setSelectedIndex(1)
  pBindData.markerNode:getChild("name"):setVisible(true)
end

function __private:unselectMarkerNode(pBindData)
  pBindData.markerNode:getController("c1"):setSelectedIndex(0)
  pBindData.markerNode:getChild("name"):setVisible(false)
end

function __private:refreshMarkerNode(pBindData)
  local node = pBindData.markerNode
  local pMarkerData = pBindData.data
  node:getChild("loader_point"):setIcon(pMarkerData.iconName)
  node:setName(pMarkerData.name)
  node:getChild("name"):setText(pMarkerData.name)
  self.ctrl:AddChildToMap(node, pMarkerData.posX, pMarkerData.posZ)
  node:getChild("trackAction"):setVisible(pMarkerData.isTrace)
  if pMarkerData.isTrace and not pBindData.traceNode then
    __private.creatTracePoint(self, pBindData)
  elseif not pMarkerData.isTrace and pBindData.traceNode then
    __private.delTraceNode(self, pBindData.traceNode)
    pBindData.traceNode = nil
  end
end

function __private:initMarkerInfoItem()
  local popups_addpoint = self.view.root:getChild("popups_addpoint")
  local n = 48
  for k, v in pairs(defaultCustomMarkerConfig) do
    n = n + 1
    local item = popups_addpoint:getChild("n" .. n)
    if item then
      local icon = item:getChild("n47")
      icon:setIcon(v.iconName)
      GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
        local bindData = self.m_curShowMarkerBindData or self.m_tmpMakerBindData
        if self.m_curShowMarkerBindData then
        elseif not self.m_isChangeedName then
          bindData.data.name = v.name
        end
        bindData.data.iconName = v.iconName
        __private.refreshMarkerInfoEdit(self, bindData)
        __private.refreshMarkerNode(self, bindData)
        if self.m_curShowMarkerBindData then
          self.m_localData:NotifyDataChange(bindData.data, "edit")
        end
      end)
      self.m_markerConfigNodes[v.iconName] = item
    end
  end
  local title = popups_addpoint:getChild("title_enter")
  if title then
    GetInst("MiniUIEventDispatcher"):addEventListener(title, UIEventType_LostFocus, function(obj, context)
      local name = title:getText()
      local bindData = self.m_curShowMarkerBindData or self.m_tmpMakerBindData
      if not bindData then
        return
      end
      if DefMgr:checkFilterString(name) then
        title:setText(bindData.data.name)
        ShowGameTips(GetS(121), 3)
        return
      end
      bindData.data.name = name
      __private.refreshMarkerInfoEdit(self, bindData)
      __private.refreshMarkerNode(self, bindData)
      self.m_isChangeedName = true
    end)
  end
end

function __private:initMakerEdit(pMarkerData)
  local popups_addpoint = self.view.root:getChild("popups_addpoint")
  if pMarkerData.isTrace then
    popups_addpoint:getController("c1"):setSelectedIndex(2)
  else
    popups_addpoint:getController("c1"):setSelectedIndex(1)
  end
end

function __private:refreshMarkerInfoEdit(pBindData)
  local isAdd = pBindData == self.m_tmpMakerBindData
  local popups_addpoint = self.view.root:getChild("popups_addpoint")
  if isAdd then
    popups_addpoint:getController("c1"):setSelectedIndex(0)
    popups_addpoint:getChild("frame"):getChild("title"):getChild("title"):setText(GetS(80209))
  else
    __private.initMakerEdit(self, pBindData.data)
    popups_addpoint:getChild("frame"):getChild("title"):getChild("title"):setText(GetS(80208))
  end
  local title = popups_addpoint:getChild("title_enter")
  title:setText(pBindData.data.name)
  for iconName, item in pairs(self.m_markerConfigNodes) do
    if iconName == pBindData.data.iconName then
      item:getController("c1"):setSelectedIndex(1)
    else
      item:getController("c1"):setSelectedIndex(0)
    end
  end
  local pointNum_popUp = popups_addpoint:getChild("title_flagged")
  if self.m_localDataChunk then
    pointNum_popUp:setText(GetS(80234, #self.m_localDataChunk.markData, self.m_maxLimit))
  end
  local coorNode = popups_addpoint:getChild("r_title_zb")
  coorNode:setText(self.ctrl.m_langConifg.coord .. "(" .. pBindData.data.posX .. "," .. pBindData.data.posZ .. ")")
end

function __private:refreshOfficialMarkerInfoEdit(pBindData)
  local data = pBindData.data
  local popups_point = self.view.root:getChild("popups_point")
  popups_point:getChild("frame"):getChild("title"):getChild("title"):setText(data.name)
  popups_point:getChild("loader_point"):setIcon(data.iconName)
  popups_point:getChild("title_detail"):setText(data.desc)
  popups_point:getChild("r_title_zb"):setText(self.ctrl.m_langConifg.coord .. "(" .. data.posX .. "," .. data.posZ .. ")")
  if data.isTrace then
    popups_point:getController("c1"):setSelectedIndex(1)
  else
    popups_point:getController("c1"):setSelectedIndex(0)
  end
end

function __private:showMarkerInfoEdit(pBindData)
  self.view.root:getController("c1"):setSelectedIndex(2)
  __private.refreshMarkerInfoEdit(self, pBindData)
  self.m_isChangeedName = false
end

function __private:showOfficialMarkerInfoEdit(pBindData)
  self.view.root:getController("c1"):setSelectedIndex(3)
  __private.refreshOfficialMarkerInfoEdit(self, pBindData)
end

function __private:hideMarkerInfoEdit()
  self.view.root:getController("c1"):setSelectedIndex(0)
end

function __private:creatTracePoint(pBindData)
  local markerData = pBindData.data
  local x, y, icon, name = markerData.posX, markerData.posZ, markerData.iconName, markerData.name
  local trackPoint = __private.createTraceNode(self)
  trackPoint:getChild("loader_point"):setIcon(icon)
  self.view.root:addChild(trackPoint)
  trackPoint:setName("trackPoint")
  trackPoint:setVisible(false)
  pBindData.traceNode = trackPoint
  trackPoint.__bindData = pBindData
  trackPoint.__clickKey = GetInst("MiniUIEventDispatcher"):addEventListener(trackPoint, UIEventType_Click, function(obj, context)
    __private.moveTraceNodeToCenter(self, trackPoint)
  end)
end

function __private:moveTraceNodeToCenter(pNode)
  if not self.m_movingTraceNode then
    self.m_movingTraceNode = pNode
    self.ctrl:MoveMapBlockPosToScreenCenterAction(pNode.__bindData.data.posX, pNode.__bindData.data.posZ, function()
      self.m_movingTraceNode = nil
    end)
  end
end

function __private:refreshOneTraceNode(pBindData)
  if not pBindData.traceNode then
    return
  end
  local screenW, screenH = self.ctrl:GetCurrentSceneWH()
  
  local function isIn(ppX, ppY, ppRect)
    if ppX < ppRect.width and ppX >= ppRect.x and ppY < ppRect.height and ppY >= ppRect.y then
      return true
    else
      return false
    end
  end
  
  local function getAngleAndPos(curX, curY)
    local targetX, targetZ = screenW / 2, screenH / 2
    local x, y = curX - targetX, curY - targetZ
    local l = math.sqrt(x * x + y * y)
    local ppCos, ppSin = x / l, y / l
    local edgeW, edgeH = 50, 50
    local halfSceenW, halfSceenH = screenW / 2, screenH / 2
    local cosAngle = math.deg(math.acos(math.abs(ppCos)))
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
    local s13 = math.sqrt(screenW * screenW + screenH * screenH)
    local standCos = screenW / s13
    local standSin = screenH / s13
    if ppCos >= -standCos and ppCos < 0 and -1 < ppSin and ppSin <= -standSin then
      rX = halfSceenW - halfSceenH / y_x_rate
      rY = 0
    elseif 0 <= ppCos and ppCos < standCos and -1 <= ppSin and ppSin < -standSin then
      rX = halfSceenW + halfSceenH / y_x_rate
      rY = 0
    elseif ppCos >= standCos and ppCos < 1 and ppSin >= -standSin and ppSin < 0 then
      rX = screenW - 1
      rY = halfSceenH - halfSceenW * y_x_rate
    elseif ppCos > standCos and ppCos < 1 and 0 <= ppSin and ppSin < standSin then
      rX = screenW - 1
      rY = halfSceenH + halfSceenW * y_x_rate
    elseif 0 < ppCos and ppCos <= standCos and ppSin >= standSin and ppSin < 1 then
      rX = halfSceenW + halfSceenH / y_x_rate
      rY = screenH - 1
    elseif ppCos > -standCos and ppCos <= 0 and ppSin > standSin and ppSin <= 1 then
      rX = halfSceenW - halfSceenH / y_x_rate
      rY = screenH - 1
    elseif -1 <= ppCos and ppCos <= -standCos and 0 < ppSin and ppSin <= standSin then
      rX = 0
      rY = halfSceenH + halfSceenW * y_x_rate
    elseif -1 <= ppCos and ppCos < -standCos and ppSin > -standSin and ppSin <= 0 then
      rX = 0
      rY = halfSceenH - halfSceenW * y_x_rate
    end
    if edgeW > rX then
      rX = edgeW
    end
    if rX > screenW - edgeW then
      rX = screenW - edgeW
    end
    if edgeH > rY then
      rY = edgeH
    end
    if rY > screenH - edgeH then
      rY = screenH - edgeH
    end
    return rAngle, rX, rY
  end
  
  local curX, curY = self.ctrl:BlockPos2ScreenPos(pBindData.data.posX, pBindData.data.posZ)
  if isIn(curX, curY, {
    x = 0,
    y = 0,
    width = screenW,
    height = screenH
  }) then
    pBindData.traceNode:setVisible(false)
  else
    pBindData.traceNode:setVisible(true)
    local angle, _x, _y = getAngleAndPos(curX, curY)
    pBindData.traceNode:setPosition(_x, _y)
    pBindData.traceNode:setRotation(angle)
  end
end

function __private:refreshTraceNode()
  for k, bindData in pairs(self.m_data2Node) do
    __private.refreshOneTraceNode(self, bindData)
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

function __private:refreshMarkerCounterNode()
  local curCount = #self.m_localDataChunk.markData
  local text = __private.changeStr(self, GetS(80204, curCount, self.m_maxLimit))
  self.view.mm_pointNum:setText(text)
end

function __private:regListener()
  if self.view.mm_forTouch then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.mm_forTouch, UIEventType_Click, function(obj, context)
      local curCtrlIndex = self.view.root:getController("c1"):getSelectedIndex()
      if curCtrlIndex == 0 then
        local bX, bZ = self.ctrl:SceenPos2BlockPos(context:getInput():getX(), context:getInput():getY())
        bX = math.ceil(bX)
        bZ = math.ceil(bZ)
        local tmpData = {
          type = "CustomMark",
          posX = bX,
          posZ = bZ
        }
        PixelMapInterface:FillMakerData(tmpData)
        self.m_tmpMakerBindData = __private.createAndInitMarkerNode(self, tmpData, true)
        __private.selectMarkerNode(self, self.m_tmpMakerBindData)
        __private.showMarkerInfoEdit(self, self.m_tmpMakerBindData)
      elseif curCtrlIndex == 1 then
        self.view.root:getController("c1"):setSelectedIndex(0)
        return
      elseif curCtrlIndex == 2 then
        if self.m_tmpMakerBindData then
          local bX, bZ = self.ctrl:SceenPos2BlockPos(context:getInput():getX(), context:getInput():getY())
          bX = math.ceil(bX)
          bZ = math.ceil(bZ)
          self.m_tmpMakerBindData.data.posX = bX
          self.m_tmpMakerBindData.data.posZ = bZ
          __private.refreshMarkerNode(self, self.m_tmpMakerBindData)
          __private.refreshMarkerInfoEdit(self, self.m_tmpMakerBindData)
        else
          if self.m_curShowMarkerBindData then
            __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
            self.m_curShowMarkerBindData = nil
          end
          __private.hideMarkerInfoEdit(self)
        end
      elseif curCtrlIndex == 3 then
        if self.m_curShowMarkerBindData then
          __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
          self.m_curShowMarkerBindData = nil
        end
        self.view.root:getController("c1"):setSelectedIndex(0)
      else
        error("error curCtrlIndex")
      end
    end)
  end
  local popups_addpoint = self.view.root:getChild("popups_addpoint")
  local btn_Close2 = popups_addpoint:getChild("frame"):getChild("title"):getChild("btn")
  if btn_Close2 then
    GetInst("MiniUIEventDispatcher"):addEventListener(btn_Close2, UIEventType_Click, function(obj, context)
      __private.popClose(self)
    end)
  end
  local btn_Tip = self.view.root:getChild("btn_question")
  if btn_Tip then
    GetInst("MiniUIEventDispatcher"):addEventListener(btn_Tip, UIEventType_Click, function(obj, context)
      self.view.root:getController("c1"):setSelectedIndex(1)
    end)
  end
  local btnSure = self.view.root:getChild("popups_addpoint"):getChild("n42")
  GetInst("MiniUIEventDispatcher"):addEventListener(btnSure, UIEventType_Click, function(obj, context)
    if #self.m_localDataChunk.markData >= self.m_maxLimit then
      ShowGameTips(self.ctrl.m_langConifg.moreMarkerTip)
      return
    end
    table.insert(self.m_localDataChunk.markData, self.m_tmpMakerBindData.data)
    self.m_localData:NotifyDataChange(self.m_tmpMakerBindData.data, "add")
    __private.createAndInitMarkerNode(self, self.m_tmpMakerBindData.data)
    __private.refreshMarkerCounterNode(self)
    __private.hideMarkerInfoEdit(self)
    if self.m_tmpMakerBindData.data then
      local name = self.m_tmpMakerBindData.data.name
      local pos = "(" .. self.m_tmpMakerBindData.data.posX .. "," .. self.m_tmpMakerBindData.data.posZ .. ")"
      local num = "(" .. #self.m_localDataChunk.markData .. "," .. self.m_maxLimit .. ")"
      self.ctrl:StandbyReport("SCREEN_MAP_2D", "MarkPoint-Confirm", "click", {
        standby4 = name,
        standby5 = pos,
        standby6 = tostring(num)
      })
    end
    __private.delMarkerNode(self, self.m_tmpMakerBindData.markerNode)
    self.m_tmpMakerBindData = nil
  end)
  local btnDelete = self.view.root:getChild("popups_addpoint"):getChild("n41")
  GetInst("MiniUIEventDispatcher"):addEventListener(btnDelete, UIEventType_Click, function(obj, context)
    if self.m_curShowMarkerBindData then
      local name = self.m_curShowMarkerBindData.data.name
      local pos = "(" .. self.m_curShowMarkerBindData.data.posX .. "," .. self.m_curShowMarkerBindData.data.posZ .. ")"
      local num = "(" .. #self.m_localDataChunk.markData - 1 .. "," .. self.m_maxLimit .. ")"
      self.ctrl:StandbyReport("SCREEN_MAP_2D", "MarkPoint-Cancel", "click", {
        standby4 = name,
        standby5 = pos,
        standby6 = num
      })
    end
    __private.delOneMarkerAllByBindData(self, self.m_curShowMarkerBindData)
    __private.hideMarkerInfoEdit(self)
    __private.refreshMarkerCounterNode(self)
  end)
  local btnTrace = self.view.root:getChild("popups_addpoint"):getChild("n40")
  GetInst("MiniUIEventDispatcher"):addEventListener(btnTrace, UIEventType_Click, function(obj, context)
    self.m_curShowMarkerBindData.data.isTrace = true
    self.m_localData:NotifyDataChange(self.m_curShowMarkerBindData.data, "edit")
    __private.refreshMarkerNode(self, self.m_curShowMarkerBindData)
    __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
    __private.hideMarkerInfoEdit(self)
    self.m_curShowMarkerBindData = nil
  end)
  local btnCancelTrace = self.view.root:getChild("popups_addpoint"):getChild("cancelTraceBtn")
  GetInst("MiniUIEventDispatcher"):addEventListener(btnCancelTrace, UIEventType_Click, function(obj, context)
    self.m_curShowMarkerBindData.data.isTrace = false
    self.m_localData:NotifyDataChange(self.m_curShowMarkerBindData.data, "edit")
    __private.refreshMarkerNode(self, self.m_curShowMarkerBindData)
    __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
    __private.hideMarkerInfoEdit(self)
    self.m_curShowMarkerBindData = nil
  end)
  local popups_point = self.view.root:getChild("popups_point")
  local officeMarkerCloseBtn = popups_point:getChild("frame"):getChild("title"):getChild("btn")
  GetInst("MiniUIEventDispatcher"):addEventListener(officeMarkerCloseBtn, UIEventType_Click, function(obj, context)
    __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
    self.view.root:getController("c1"):setSelectedIndex(0)
    self.m_curShowMarkerBindData = nil
  end)
  local officeMarkerTrackBtn = popups_point:getChild("track")
  GetInst("MiniUIEventDispatcher"):addEventListener(officeMarkerTrackBtn, UIEventType_Click, function(obj, context)
    self.m_curShowMarkerBindData.data.isTrace = true
    __private.setCustomOfficialData(self, self.m_curShowMarkerBindData.data.posX, self.m_curShowMarkerBindData.data.posZ, self.m_curShowMarkerBindData.data.type, "isTrace", true)
    self.m_localData:NotifyDataChange(self.m_curShowMarkerBindData.data, "edit", true)
    __private.refreshMarkerNode(self, self.m_curShowMarkerBindData)
    __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
    self.view.root:getController("c1"):setSelectedIndex(0)
    self.m_curShowMarkerBindData = nil
  end)
  local officeMarkerNotTrackBtn = popups_point:getChild("nottrack")
  GetInst("MiniUIEventDispatcher"):addEventListener(officeMarkerNotTrackBtn, UIEventType_Click, function(obj, context)
    self.m_curShowMarkerBindData.data.isTrace = false
    __private.setCustomOfficialData(self, self.m_curShowMarkerBindData.data.posX, self.m_curShowMarkerBindData.data.posZ, self.m_curShowMarkerBindData.data.type, "isTrace", false)
    self.m_localData:NotifyDataChange(self.m_curShowMarkerBindData.data, "edit", true)
    __private.refreshMarkerNode(self, self.m_curShowMarkerBindData)
    __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
    self.view.root:getController("c1"):setSelectedIndex(0)
    self.m_curShowMarkerBindData = nil
  end)
  local otherSeebtn = self.view.root:getChild("btn_display")
  if otherSeebtn then
    GetInst("MiniUIEventDispatcher"):addEventListener(otherSeebtn, UIEventType_Changed, function(obj, context)
      CurMainPlayer:SetExposePosToOther(not CurMainPlayer:CanExposePosToOther())
      __private.refreshDisplayState(self)
      if CurMainPlayer:CanExposePosToOther() then
        ShowGameTips(GetS(80206))
      else
        ShowGameTips(GetS(80207))
      end
    end)
  end
end

function __private:refreshDisplayState()
  if AccountManager:getMultiPlayer() > 0 then
    self.view.root:getChild("n25"):setVisible(true)
    self.view.root:getChild("btn_display"):setVisible(true)
    self.view.root:getChild("title_display"):setVisible(true)
  else
    self.view.root:getChild("n25"):setVisible(false)
    self.view.root:getChild("btn_display"):setVisible(false)
    self.view.root:getChild("title_display"):setVisible(false)
  end
  local otherSeebtn = self.view.root:getChild("btn_display")
  self.view.root:getChild("title_display"):setText(GetS(80205))
  if CurMainPlayer:CanExposePosToOther() then
    otherSeebtn:getController("button"):setSelectedIndex(1)
  else
    otherSeebtn:getController("button"):setSelectedIndex(0)
  end
end

function __private:popClose()
  if self.m_curShowMarkerBindData then
    __private.unselectMarkerNode(self, self.m_curShowMarkerBindData)
    self.m_curShowMarkerBindData = nil
  else
    __private.delOneMarkerAllByBindData(self, self.m_tmpMakerBindData)
  end
  __private.hideMarkerInfoEdit(self)
end

function __private:createMarkerNode()
  if #self.m_markNodeCache == 0 then
    return UIPackage:createObject("adventure", "icon_point")
  else
    local node = table.remove(self.m_markNodeCache, 1)
    node:setVisible(true)
    node:getChild("name"):setVisible(false)
    node:getController("c1"):setSelectedIndex(0)
    return node
  end
end

function __private:delMarkerNode(pNode)
  if pNode == nil then
    return
  end
  if pNode.__clickKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(pNode, pNode.__clickKey)
    pNode.__clickKey = nil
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
  if pNode.__clickKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(pNode, pNode.__clickKey)
    pNode.__clickKey = nil
  end
  pNode.__bindData = nil
  pNode:setVisible(false)
  table.insert(self.m_traceNodeCache, pNode)
end

function __private:delOneMarkerAllByBindData(pBindData)
  if not pBindData then
    return
  end
  for k, v in pairs(self.m_localDataChunk.markData) do
    if v == pBindData.data then
      table.remove(self.m_localDataChunk.markData, k)
      self.m_localData:NotifyDataChange(v, "del")
      break
    end
  end
  for k, v in pairs(self.m_data2Node) do
    if v == pBindData then
      table.remove(self.m_data2Node, k)
      break
    end
  end
  __private.delMarkerNode(self, pBindData.markerNode)
  __private.delTraceNode(self, pBindData.traceNode)
  if pBindData == self.m_curShowMarkerBindData then
    self.m_curShowMarkerBindData = nil
  end
  if pBindData == self.m_tmpMakerBindData then
    self.m_tmpMakerBindData = nil
  end
end

function __private:setCustomOfficialData(pX, pZ, pType, pWhat, pValue)
  local data = __private.getCustomOfficialData(self, pX, pZ, pType)
  if data then
    data[pWhat] = pValue
  else
    if #self.m_localDataChunk.officialMarkerDataFill > 10 then
      ShowGameTips("custom official marker too more!")
      return
    end
    data = {
      posX = pX,
      posZ = pZ,
      type = pType,
      [pWhat] = pValue
    }
    table.insert(self.m_localDataChunk.officialMarkerDataFill, data)
  end
end

function __private:getCustomOfficialData(pX, pZ, pType)
  return _G.PixelMapInterface:FindCustomOfficialData(self.m_localDataChunk.officialMarkerDataFill, pX, pZ, pType)
end
