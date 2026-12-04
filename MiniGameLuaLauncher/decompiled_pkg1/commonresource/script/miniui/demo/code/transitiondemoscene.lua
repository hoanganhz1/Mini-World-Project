local TransitionDemoScene = Class("TransitionDemoScene", ClassList.MiniUISceneTemplate)

function TransitionDemoScene:load(param)
  UIPackage:addPackage("miniui/demo/Transition")
  local _view = UIPackage:createObject("Transition", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function TransitionDemoScene:reset()
  for index = 1, 6 do
    local _i = "_g" .. index
    if self[_i] then
      self[_i]:release()
    end
  end
  self.scene = nil
end

function TransitionDemoScene:continueInit()
  local _groot = self.scene:getRoot()
  local _view = _groot:getChildAt(0)
  self._btnGroup = _view:getChild("g0")
  self._g1 = UIPackage:createObject("Transition", "BOSS")
  self._g1:retain()
  self._g2 = UIPackage:createObject("Transition", "BOSS_SKILL")
  self._g2:retain()
  self._g3 = UIPackage:createObject("Transition", "TRAP")
  self._g3:retain()
  self._g4 = UIPackage:createObject("Transition", "GoodHit")
  self._g4:retain()
  self._g5 = UIPackage:createObject("Transition", "PowerUp")
  self._g5:retain()
  GetInst("MiniUIComponents"):setCallback(self._g5:getTransition("t0"), "Transition.setHook", function()
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):playNum()
  end, "play_num_now")
  self._g6 = UIPackage:createObject("Transition", "PathDemo")
  self._g6:retain()
  GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("btn0"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):onBtn0Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("btn1"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):onBtn1Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("btn2"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):onBtn2Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("btn3"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):onBtn3Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("btn4"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):onBtn4Click()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("btn5"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):onBtn5Click()
  end)
  self._startValue = 0
  self._endValue = 0
end

function TransitionDemoScene:onBtn0Click()
  self:__play(self._g1)
end

function TransitionDemoScene:onBtn1Click()
  self:__play(self._g2)
end

function TransitionDemoScene:onBtn2Click()
  self:__play(self._g3)
end

function TransitionDemoScene:onBtn3Click()
  self:__play4()
end

function TransitionDemoScene:onBtn4Click()
  self:__play5()
end

function TransitionDemoScene:onBtn5Click()
  self:__play(self._g6)
end

function TransitionDemoScene:__play(target)
  local _groot = self.scene:getRoot()
  self._btnGroup:setVisible(false)
  _groot:addChild(target)
  local t = target:getTransition("t0")
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):__playCallback()
  end)
  self.rememberTarget = target
end

function TransitionDemoScene:__playCallback()
  self._btnGroup:setVisible(true)
  if self.rememberTarget then
    local _groot = self.scene:getRoot()
    _groot:removeChild(self.rememberTarget)
    self.rememberTarget = nil
  end
end

function TransitionDemoScene:__play4()
  local _groot = self.scene:getRoot()
  self._btnGroup:setVisible(false)
  self._g4:setPosition(_groot:getWidth() - self._g4:getWidth() - 20, 100)
  _groot:addChild(self._g4)
  local t = self._g4:getTransition("t0")
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):__playCallback()
  end, 3, 0)
  self.rememberTarget = self._g4
end

function TransitionDemoScene:__play5()
  local _groot = self.scene:getRoot()
  self._btnGroup:setVisible(false)
  self._g5:setPosition(20, _groot:getHeight() - self._g5:getHeight() - 100)
  _groot:addChild(self._g5)
  local t = self._g5:getTransition("t0")
  self._startValue = 10000
  local add = 1000 + math.random(1, 2000)
  self._endValue = self._startValue + add
  local n_value = self._g5:getChild("value")
  if n_value and n_value.setText then
    n_value:setText(tostring(self._startValue))
  end
  local n_add_value = self._g5:getChild("add_value")
  if n_add_value and n_add_value.setText then
    n_add_value:setText(tostring(add))
  end
  GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):__playCallback()
  end)
  self.rememberTarget = self._g5
end

function TransitionDemoScene:playNum()
  local tween = GTween:to(self._startValue, self._endValue, 0.3)
  GetInst("MiniUIComponents"):run(t, "GTweener.onUpdate", function()
    GetInst("MiniUISceneMgr"):getSceneInst("TransitionDemoScene"):onPlayNumUpdate(tween)
  end)
end

function TransitionDemoScene:onPlayNumUpdate(tweener)
  if tweener then
    local x = 0
    local value = tweener:getValue()
    if value and value.getx then
      x = value:getx()
    end
    local n_value = self._g5:getChild("value")
    if n_value and n_value.setText then
      n_value:setText("" .. math.floor(x))
    end
  end
end
