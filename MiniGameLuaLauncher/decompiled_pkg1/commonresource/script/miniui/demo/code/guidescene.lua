local GuideScene = Class("GuideScene", ClassList.MiniUISceneTemplate)

function GuideScene:load(param)
  UIPackage:addPackage("miniui/demo/Guide")
  local _view = UIPackage:createObject("Guide", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function GuideScene:reset()
  self.scene = nil
  self._guideLayer:release()
  self._guideLayer = nil
end

function GuideScene:continueInit(param)
  local _groot = self.scene:getRoot()
  local _view = _groot:getChildAt(0)
  if not _view then
    return
  end
  self._guideLayer = UIPackage:createObject("Guide", "GuideLayer")
  self._guideLayer:makeFullScreen()
  self._guideLayer:addRelation(_groot, Size_RelationType)
  self._guideLayer:retain()
  local bagBtn = _view:getChild("bagBtn")
  GetInst("MiniUIEventDispatcher"):addEventListener(bagBtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("GuideScene"):onBagBtnClick(context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("n2"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("GuideScene"):onN2Click(context)
  end)
end

function GuideScene:onBagBtnClick(context)
  self._guideLayer:removeFromParent()
end

function GuideScene:onN2Click()
  local _groot = self.scene:getRoot()
  local _view = _groot:getChildAt(0)
  if not _view then
    return
  end
  local bagBtn = _view:getChild("bagBtn")
  _groot:addChild(self._guideLayer)
  local rect = bagBtn:transformRect({
    x = 0,
    y = 0,
    width = bagBtn:getSize().width,
    height = bagBtn:getSize().height
  }, self._guideLayer)
  local window = self._guideLayer:getChild("window")
  window:setSize(math.floor(rect.width), math.floor(rect.height))
  GTween:to(window:getPosition(), {
    x = rect.x,
    y = rect.y
  }, 0.5):setTarget(window, Position_TweenPropType)
end
