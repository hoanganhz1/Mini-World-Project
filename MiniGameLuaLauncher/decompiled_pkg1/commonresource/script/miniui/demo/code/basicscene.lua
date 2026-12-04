local BasicsScene = Class("BasicsScene", ClassList.MiniUISceneTemplate)

function BasicsScene:load()
  UIPackage:addPackage("miniui/demo/Basics")
  self._view = UIPackage:createObject("Basics", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(self._view)
  Director:getInstance():replaceScene(self.scene)
  UIConfig:setButtonSound("ui://Basics/click")
  UIConfig:setVerticalScrollBar("ui://Basics/ScrollBar_VT")
  UIConfig:setHorizontalScrollBar("ui://Basics/ScrollBar_HZ")
  UIConfig:setTooltipsWin("ui://Basics/WindowFrame")
  UIConfig:setPopupMenu("ui://Basics/PopupMenu")
end

function BasicsScene:reset()
  self._demoObjects = {}
  self._winA = nil
  self._winB = nil
  self._pm = nil
  self._popupCom = nil
  self.scene = nil
end

function BasicsScene:continueInit()
  self._demoObjects = {}
  self._winA = nil
  self._winB = nil
  self._pm = nil
  self._popupCom = nil
  self.isPassword = false
  self._backBtn = self._view:getChild("btn_Back")
  self._backBtn:setVisible(false)
  GetInst("MiniUIEventDispatcher"):addEventListener(self._backBtn, UIEventType_Click, function()
    GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onClickBack()
  end)
  self._demoContainer = self._view:getChild("container")
  self._cc = self._view:getController("c1")
  local cnt = self._view:numChildren()
  for i = 1, cnt do
    local obj = self._view:getChildAt(i - 1)
    local _group = obj.getGroup and obj:getGroup()
    local _name
    if _group then
      _name = _group:getName()
      if _name == "btns" then
        GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
          GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):runDemo(context)
        end)
      end
    end
  end
end

function BasicsScene:onClickPassword(obj)
  self.isPassword = not self.isPassword
  obj:getChild("password"):setPassword(self.isPassword)
  if self.isPassword then
    obj:getChild("password"):Show()
  else
    obj:getChild("password"):Hide()
  end
end

function BasicsScene:onClickBack()
  self._cc:setSelectedIndex(0)
  self._backBtn:setVisible(false)
end

function BasicsScene:runDemo(context)
  if not context or not context.getSender then
    return
  end
  local _name = context:getSender():getName()
  _name = string.sub(_name, 5)
  local obj = UIPackage:createObject("Basics", "Demo_" .. _name)
  self._demoContainer:removeChildren()
  self._demoContainer:addChild(obj)
  self._cc:setSelectedIndex(1)
  self._backBtn:setVisible(true)
  self._demoObjects = {}
  self._demoObjects[_name] = obj
  if _name == "Text" then
    self:playText()
  elseif _name == "Depth" then
    self:playDepth()
  elseif _name == "Window" then
    self:playWindow()
  elseif _name == "Drag&Drop" then
    self:playDragDrop()
  elseif _name == "Popup" then
    self:playPopup()
  elseif _name == "ProgressBar" then
    self:PlayProgressByCallback()
  elseif _name == "Loader3D" then
    self:ShowModelView()
  end
end

function BasicsScene:playText()
  local obj = self._demoObjects.Text
  local n25 = obj:getChild("n25")
  GetInst("MiniUIEventDispatcher"):addEventListener(n25, UIEventType_Click, function()
    GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onTextClick()
  end)
  local n12 = obj:getChild("n12")
  if n12 then
    GetInst("MiniUIEventDispatcher"):addEventListener(n12, UIEventType_ClickLink, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onRichTextClick(context)
    end)
  end
  local switchPassword = obj:getChild("switchPassword")
  if switchPassword then
    GetInst("MiniUIEventDispatcher"):addEventListener(switchPassword, UIEventType_Click, function()
      self:onClickPassword(obj)
    end)
  end
end

function BasicsScene:onRichTextClick(context)
  local t = context:getSender()
  t:setText("[img]ui://Basics/pet[/img][color=#FF0000]You click the link[/color]:" .. context:getDataValue():asString())
end

function BasicsScene:onTextClick()
  local obj = self._demoObjects.Text
  local n22 = tolua.cast(obj:getChild("n22"), "miniui.GBasicTextField")
  local n24 = tolua.cast(obj:getChild("n24"), "miniui.GBasicTextField")
  if n24.setText and n22.getText then
    n24:setText(n22:getText())
  end
end

local startPos

function BasicsScene:playDepth()
  local obj = self._demoObjects.Depth
  local testContainer = obj:getChild("n22")
  local fixedObj = testContainer:getChild("n0")
  fixedObj:setSortingOrder(100)
  fixedObj:setDraggable(true)
  local numChildren = testContainer:numChildren()
  local i = 0
  while numChildren > i do
    local child = testContainer:getChildAt(i)
    if child ~= fixedObj then
      testContainer:removeChildAt(i)
      numChildren = numChildren - 1
    else
      i = i + 1
    end
  end
  startPos = fixedObj:getPosition()
  local btn0 = obj:getChild("btn0")
  if btn0 then
    GetInst("MiniUIEventDispatcher"):addEventListener(btn0, UIEventType_Click, function()
      GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onDepthBtn0Click()
    end)
  end
  local btn1 = obj:getChild("btn1")
  if btn1 then
    GetInst("MiniUIEventDispatcher"):addEventListener(btn1, UIEventType_Click, function()
      GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onDepthBtn1Click()
    end)
  end
end

function BasicsScene:onDepthBtn0Click()
  local obj = self._demoObjects.Depth
  local graph = GGraph:create()
  startPos.x = startPos.x + 10
  startPos.y = startPos.y + 10
  graph:setPosition(startPos.x, startPos.y)
  graph:drawRect(150, 150, 1, {
    r = 0,
    g = 0,
    b = 0,
    a = 1
  }, {
    r = 1,
    g = 0,
    b = 0,
    a = 1
  })
  obj:getChild("n22"):addChild(graph)
end

function BasicsScene:onDepthBtn1Click()
  local obj = self._demoObjects.Depth
  local graph = GGraph:create()
  startPos.x = startPos.x + 10
  startPos.y = startPos.y + 10
  graph:setPosition(startPos.x, startPos.y)
  graph:drawRect(150, 150, 1, {
    r = 0,
    g = 0,
    b = 0,
    a = 1
  }, {
    r = 0,
    g = 1,
    b = 0,
    a = 1
  })
  graph:setSortingOrder(200)
  obj:getChild("n22"):addChild(graph)
end

function BasicsScene:playWindow()
  local obj = self._demoObjects.Window
  if not self._winA then
    self._winA = Window:create()
    self._winA:retain()
    self._winA:setContentPane(UIPackage:createObject("Basics", "WindowA"))
    self._winA:center()
    self._winB = Window:create()
    self._winB:retain()
    self._winB:setContentPane(UIPackage:createObject("Basics", "WindowB"))
    self._winB:center()
    GetInst("MiniUIEventDispatcher"):addEventListener(obj:getChild("n0"), UIEventType_Click, function()
      GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onWindown0Click()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(obj:getChild("n1"), UIEventType_Click, function()
      GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onWindown1Click()
    end)
  end
end

function BasicsScene:onWindown0Click()
  if self._winA then
    self._winA:show()
  end
end

function BasicsScene:onWindown1Click()
  if self._winB then
    self._winB:show()
  end
end

function BasicsScene:playDragDrop()
  local obj = self._demoObjects["Drag&Drop"]
  obj:getChild("a"):setDraggable(true)
  local b = obj:getChild("b")
  b:setDraggable(true)
  GetInst("MiniUIEventDispatcher"):addEventListener(b, UIEventType_DragStart, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onDragDropbDragStart(context)
  end)
  local c = obj:getChild("c")
  c:setIcon("")
  GetInst("MiniUIEventDispatcher"):addEventListener(c, UIEventType_Drop, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onDragDropcDrop(context)
  end)
  local bounds = obj:getChild("n7")
  local _groot = self.scene:getRoot()
  local rect = bounds:transformRect({
    x = 0,
    y = 0,
    width = bounds:getSize().width,
    height = bounds:getSize().height
  }, _groot)
  local d = obj:getChild("d")
  d:setDraggable(true)
  if rect and rect.x then
    rect.x = rect.x - obj:getParent():getX()
    d:setDragBounds(rect)
  end
end

function BasicsScene:onDragDropbDragStart(context)
  local obj = self._demoObjects["Drag&Drop"]
  local b = obj:getChild("b")
  context:preventDefault()
  local _input = context:getInput()
  if _input.getTouchId then
    DragDropManager:getInstance():startDrag(b:getIcon(), b:getIcon(), _input:getTouchId())
  end
end

function BasicsScene:onDragDropcDrop(context)
  local obj = self._demoObjects["Drag&Drop"]
  local c = obj:getChild("c")
  c:setIcon(context:getDataValue())
end

function BasicsScene:playPopup()
  if not self._pm then
    self._pm = PopupMenu:create("ui://Basics/PopupMenu")
    if self._pm then
      self._pm:retain()
      
      local function callback(obj, context)
        GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onClickMenu(obj, context)
      end
      
      GetInst("MiniUIEventDispatcher"):addEventListener(self._pm:addItem("Item 1"), UIEventType_ClickMenu, callback)
      GetInst("MiniUIEventDispatcher"):addEventListener(self._pm:addItem("Item 2"), UIEventType_ClickMenu, callback)
      GetInst("MiniUIEventDispatcher"):addEventListener(self._pm:addItem("Item 3"), UIEventType_ClickMenu, callback)
      GetInst("MiniUIEventDispatcher"):addEventListener(self._pm:addItem("Item 4"), UIEventType_ClickMenu, callback)
    end
  end
  if not self._popupCom then
    self._popupCom = UIPackage:createObject("Basics", "Component12")
    self._popupCom:retain()
    self._popupCom:center()
  end
  local obj = self._demoObjects.Popup
  GetInst("MiniUIEventDispatcher"):addEventListener(obj:getChild("n0"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onPopupMenun0Click(context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj:getChild("n1"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onPopupMenun1Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_RightClick, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("BasicsScene"):onPopupMenuClick()
  end)
end

function BasicsScene:onClickMenu(obj, context)
  Log("click " .. obj:getText())
end

function BasicsScene:onPopupMenun0Click(context)
  if not self._pm then
    return
  end
  self._pm:show(context:getSender(), DOWN_PopupDirection)
end

function BasicsScene:onPopupMenun1Click()
  GRoot:getInstance():showPopup(self._popupCom)
end

function BasicsScene:onPopupMenuClick()
  if not self._pm then
    return
  end
  self._pm:show()
end

function BasicsScene:PlayProgressByCallback()
  local this = self
  local comp = self._demoObjects.ProgressBar
  local handleScheduler = GetInst("MiniUIScheduler"):reg(comp, function()
    this:OnPlayProgress()
  end, 0.02)
end

function BasicsScene:OnPlayProgress()
  local comp = self._demoObjects.ProgressBar
  
  local function valueAdd(compV)
    local num = compV:numChildren()
    for i = 0, num - 1 do
      local compChild = compV:getChildAt(i)
      if compChild.getValue then
        local nextValue = compChild:getValue() + 1
        if nextValue > compChild:getMax() then
          nextValue = 0
        end
        compChild:setValue(nextValue)
      end
    end
  end
  
  valueAdd(comp)
end

function BasicsScene:ShowModelView()
  local comp = self._demoObjects.Loader3D:getChild("loader3d")
  if not comp.getOrInitModelView then
    return
  end
  local player = UIActorBodyManager:getAvatarBody(97, false)
  local view = comp:getOrInitModelView()
  if view then
    view:setBackground("ui/models/140105.omod")
    view:addBackgroundEffect("particles/Ribbon.ent", 0, 80, 150)
    view:attachActorBody(player)
  end
  local effect_step = 0
  GetInst("MiniUIScheduler"):reg(comp, function()
    player:stopEffect(effect_step)
    effect_step = (effect_step + 1) % 46
    player:playEffect(effect_step)
  end, 2)
  local list = self._demoObjects.Loader3D:getChild("list")
  if list then
    for i = 1, 3 do
      local listItem = list:getChildAt(i - 1)
      if listItem then
        local loader = listItem:getChild("loader3d")
        if loader then
          local lview = loader:getOrInitModelView()
          if lview then
            lview:attachActorBody(UIActorBodyManager:getAvatarBody(97 + i, false))
          end
        end
      end
    end
  end
  local modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0
  }
  local start_pos = {x = 0, y = 0}
  local view_radius = 5000
  GetInst("MiniUIEventDispatcher"):addEventListener(comp, UIEventType_TouchBegin, function(obj, context)
    local viewUI = view
    modelViewData.yawAngle = viewUI:getCameraYaw()
    modelViewData.pitchAngle = viewUI:getCameraPitch()
    local pos = viewUI:getCameraPosition()
    modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = pos.x, pos.y, pos.z
    modelViewData.rotateDir = ""
    start_pos = context:getInput():getPosition()
    context:captureTouch()
    Log("FUIModelView Touch Test ---- Begin --- start_pos:x " .. start_pos.x .. " ,y " .. start_pos.y)
    Log("FUIModelView Touch Test ---- Begin --- modelViewData:cameraX " .. modelViewData.cameraX .. " ,cameraY " .. modelViewData.cameraY .. " ,cameraZ " .. modelViewData.cameraZ .. " ,yawAngle " .. modelViewData.yawAngle .. " ,pitchAngle " .. modelViewData.pitchAngle)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(comp, UIEventType_TouchMove, function(obj, context)
    local cur_pos = context:getInput():getPosition()
    Log("FUIModelView Touch Test ---- Move --- cur_pos: x " .. cur_pos.x .. " ,y " .. cur_pos.y)
    local viewUI = view
    local viewData = modelViewData
    local deltaY = cur_pos.y - start_pos.y
    local deltaX = cur_pos.x - start_pos.x
    if viewData.rotateDir == "" then
      if math.abs(deltaY) > math.abs(deltaX) then
        viewData.rotateDir = "vertical"
      elseif math.abs(deltaY) < math.abs(deltaX) then
        viewData.rotateDir = "horizontal"
      end
    end
    if viewData.rotateDir == "vertical" then
      local angleY = viewData.pitchAngle + deltaY
      viewUI:setCameraAngle(viewData.yawAngle, angleY, 0)
      local r = view_radius
      local y = math.sin(math.rad(angleY)) * r
      local tmpR = math.cos(math.rad(angleY)) * r
      local z = math.cos(math.rad(viewData.yawAngle)) * tmpR
      local x = math.sin(math.rad(viewData.yawAngle)) * tmpR
      viewUI:setCameraPosition(-x, y + 1000, -z)
      Log("FUIModelView Touch Test ---- Move --- angleY " .. angleY .. ", y " .. y)
      Log("FUIModelView Touch Test ---- Move --- camera pos x " .. -x .. ", y " .. y + 1000 .. ", z" .. -z)
    elseif viewData.rotateDir == "horizontal" then
      local angleX = viewData.yawAngle + deltaX
      viewUI:setCameraAngle(angleX, viewData.pitchAngle, 0)
      local r = view_radius
      local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      viewUI:setCameraPosition(-x, viewData.cameraY, -z)
      Log("FUIModelView Touch Test ---- Move --- angleX " .. angleX .. ", x " .. x .. ", z " .. z)
      Log("FUIModelView Touch Test ---- Move --- camera pos x " .. -x .. ", y " .. viewData.cameraY .. ", z" .. -z)
    end
  end)
end
