local FWindow1 = require("miniui.fui.test.FWindow1")
local FWindow2 = require("miniui.fui.test.FWindow2")
local FDemoView = require("miniui.fui.test.FDemoView")
local FBasicsView = ClassFUI("FBasicsView", FDemoView)

function FBasicsView:ctor()
  print("FBasicsView create")
  self._groot = GRoot:getInstance()
  self._demoObjects = {}
end

function FBasicsView:continueInit()
  UIConfig.buttonSound = "ui://Basics/click"
  UIConfig.verticalScrollBar = "ui://Basics/ScrollBar_VT"
  UIConfig.horizontalScrollBar = "ui://Basics/ScrollBar_HZ"
  UIConfig.tooltipsWin = "ui://Basics/WindowFrame"
  UIConfig.popupMenu = "ui://Basics/PopupMenu"
  UIPackage:addPackage("FairyGuiRes/UI/Basics")
  local view = UIPackage:createObject("Basics", "Main")
  self._groot:addChild(view)
  local backBtn = view:getChild("btn_Back")
  backBtn:setVisible(false)
  backBtn:addClickListener(function(ctx)
    cclog("click back")
    self._cc:setSelectedIndex(0)
    backBtn:setVisible(false)
  end)
  self.backBtn = backBtn
  self._demoContainer = view:getChild("container")
  self._cc = view:getController("c1")
  local cnt = view:numChildren()
  for index = 0, cnt - 1 do
    local obj = view:getChildAt(index)
    cclog("obj", tolua.type(obj))
    if obj:getGroup() and obj:getGroup().name == "btns" then
      cclog(obj:getGroup().name)
      obj:addClickListener(cc.handler(self, self.runDemo))
    end
  end
end

function FBasicsView:runDemo(ctx)
  local name = ctx:getSender().name
  local type = name:sub(5, name:len())
  local obj = UIPackage:createObject("Basics", "Demo_" .. type)
  self._demoObjects[type] = obj
  self._demoContainer:removeChildren()
  self._demoContainer:addChild(obj)
  self._cc:setSelectedIndex(1)
  self.backBtn:setVisible(true)
  cclog("type:", type)
  if type == "Text" then
    self:playText()
  elseif type == "Depth" then
    self:playDepth()
  elseif type == "Window" then
    self:playWindow()
  elseif type == "Drag&Drop" then
    self:playDragDrop()
  elseif type == "Popup" then
    self:playPopup()
  elseif type == "ProgressBar" then
    self:playProgress()
  end
end

function FBasicsView:playText()
  local obj = self._demoObjects.Text
  obj:getChild("n12"):on(UIEventType_ClickLink, function(ctx)
    local t = ctx:getSender()
    cclog(ctx:getDataValue(), tolua.type(ctx))
    local text = ctx:getDataValue()
    t:setText("[img]ui://Basics/pet[/img][color=#FF0000]You click the link[/color]:" .. text)
  end)
  obj:getChild("n25"):addClickListener(function(ctx)
    obj:getChild("n24"):setText(obj:getChild("n22"):getText())
  end)
end

function FBasicsView:playDepth()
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
  local startPos = fixedObj:getPosition()
  obj:getChild("btn0"):onClick(function(ctx)
    local graph = GGraph:create()
    startPos.x = startPos.x + 10
    startPos.y = startPos.y + 10
    graph:setPosition(startPos.x, startPos.y)
    graph:drawRect(150, 150, 1, cc.c4f(0, 0, 0, 1), cc.c4f(1, 0, 0, 1))
    obj:getChild("n22"):addChild(graph)
  end)
  obj:getChild("btn1"):onClick(function(ctx)
    local graph = GGraph:create()
    startPos.x = startPos.x + 10
    startPos.y = startPos.y + 10
    graph:setPosition(startPos.x, startPos.y)
    graph:drawRect(150, 150, 1, cc.c4f(0, 0, 0, 1), cc.c4f(0, 1, 0, 1))
    graph:setSortingOrder(200)
    obj:getChild("n22"):addChild(graph)
  end)
end

function FBasicsView:playDragDrop()
  cclog("playDragDrop")
  local obj = self._demoObjects["Drag&Drop"]
  obj:getChild("a"):setDraggable(true)
  local b = obj:getChild("b")
  b:setDraggable(true)
  b:addEventListener(UIEventType_DragStart, function(ctx)
    cclog("DragStart")
    ctx:preventDefault()
    DragDropManager:getInstance():startDrag(b:getIcon(), b:getIcon(), ctx:getInput():getTouchId())
  end)
  local c = obj:getChild("c")
  c:setIcon("")
  c:addEventListener(UIEventType_Drop, function(ctx)
    c:setIcon(ctx:getDataValue())
  end)
  local bounds = obj:getChild("n7")
  local rect = bounds:transformRect(cc.rect(0, 0, bounds:getWidth(), bounds:getHeight()), self._groot)
  rect.x = rect.x - obj:getParent():getX()
  local d = obj:getChild("d")
  d:setDraggable(true)
  d:setDragBounds(rect)
end

function FBasicsView:playWindow()
  local obj = self._demoObjects.Window
  if self._winA == nil then
    self._winA = FWindow1:new()
    self._winA:retain()
    self._winB = FWindow2:new()
    self._winB:retain()
    obj:getChild("n0"):onClick(function(ctx)
      cclog("click n0")
      self._winA:show()
    end)
    obj:getChild("n1"):onClick(function(ctx)
      cclog("click n1")
      self._winB:show()
    end)
  end
end

function FBasicsView:playPopup()
  if self._pm == nil then
    self._pm = PopupMenu:create()
    self._pm:retain()
    self._pm:addItem("Item 1", cc.handler(self, self.onClickMenu))
    self._pm:addItem("Item 2", cc.handler(self, self.onClickMenu))
    self._pm:addItem("Item 3", cc.handler(self, self.onClickMenu))
    self._pm:addItem("Item 4", cc.handler(self, self.onClickMenu))
  end
  if not self._popupCom then
    self._popupCom = UIPackage:createObject("Basics", "Component12")
    self._popupCom:retain()
    self._popupCom:center()
  end
  local obj = self._demoObjects.Popup
  obj:getChild("n0"):onClick(function(ctx)
    self._pm:show(ctx:getSender(), DOWN_PopupDirection)
  end)
  obj:getChild("n1"):onClick(function(ctx)
    self._groot:showPopup(self._popupCom)
  end)
  obj:on(UIEventType_RightClick, function(ctx)
    self._pm:show()
  end)
end

function FBasicsView:onClickMenu()
  cclog("click menu")
end

function FBasicsView:playProgress()
  local obj = self._demoObjects.ProgressBar
  local scheduler = Director:getInstance():getScheduler()
  local timerId = scheduler:scheduleScriptFunc(cc.handler(self, self.onPlayProgress), 0.02, false)
  obj:on(UIEventType_Exit, function(ctx)
    cclog("obj exit event")
    scheduler:unscheduleScriptEntry(timerId)
  end)
end

function FBasicsView:onPlayProgress(dt)
  local obj = self._demoObjects.ProgressBar
  local cnt = obj:numChildren()
  for i = 0, cnt - 1 do
    local child = obj:getChildAt(i)
    if child then
      child:setValue(child:getValue() + 1)
      if child:getValue() > child:getMax() then
        child:setValue(child:getMin())
      end
    end
  end
end

return FBasicsView
