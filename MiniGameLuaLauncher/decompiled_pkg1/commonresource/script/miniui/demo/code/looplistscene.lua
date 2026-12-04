local LoopListScene = Class("LoopListScene", ClassList.MiniUISceneTemplate)

function LoopListScene:load(param)
  UIPackage:addPackage("miniui/demo/LoopList")
  local _view = UIPackage:createObject("LoopList", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function LoopListScene:continueInit(param)
  local _root = self.scene:getRoot()
  local _view = _root:getChildAt(0)
  if _view then
    self._list = tolua.cast(_view:getChild("list"), "miniui.GList")
    GetInst("MiniUIComponents"):setCallback(self._list, "GList.itemRenderer", function(comp, idx, obj)
      GetInst("MiniUISceneMgr"):getSceneInst("LoopListScene"):renderListItem(comp, idx, obj)
    end)
    self._list:setVirtualAndLoop()
    self._list:setNumItems(5)
    GetInst("MiniUIEventDispatcher"):addEventListener(self._list, UIEventType_Scroll, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("LoopListScene"):doSpecialEffect()
    end)
    self:doSpecialEffect(nil)
  end
end

function LoopListScene:doSpecialEffect()
  local _root = self.scene:getRoot()
  local _view = _root:getChildAt(0)
  local midX = self._list:getScrollPane():getPosX() + self._list:getViewWidth() / 2
  local cnt = self._list:numChildren()
  for i = 1, cnt do
    local obj = self._list:getChildAt(i - 1)
    local dist = math.abs(midX - obj:getX() - obj:getWidth() / 2)
    if dist > obj:getWidth() then
      obj:setScale(1, 1)
    else
      local ss = 1 + (1 - dist / obj:getWidth()) * 0.24
      obj:setScale(ss, ss)
    end
  end
  tolua.cast(_view:getChild("n3"), "miniui.GBasicTextField"):setText(tostring((self._list:getFirstChildInView() + 1) % self._list:getNumItems()))
end

function LoopListScene:renderListItem(comp, index, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  item:setPivot(0.5, 0.5)
  item:setIcon("ui://LoopList/n" .. index + 1)
end
