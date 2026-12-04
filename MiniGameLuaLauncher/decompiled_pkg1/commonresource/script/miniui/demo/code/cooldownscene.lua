local CooldownScene = Class("CooldownScene", ClassList.MiniUISceneTemplate)

function CooldownScene:load(param)
  UIPackage:addPackage("miniui/demo/Cooldown")
  local _view = UIPackage:createObject("Cooldown", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function CooldownScene:continueInit(param)
  local _root = self.scene:getRoot()
  local _view = _root:getChildAt(0)
  if not _view then
    return
  end
  local btn0 = tolua.cast(_view:getChild("b0"), "miniui.GProgressBar")
  local btn1 = tolua.cast(_view:getChild("b1"), "miniui.GProgressBar")
  btn0:getChild("icon"):setIcon("icons/k0.png")
  btn1:getChild("icon"):setIcon("icons/k1.png")
  GTween:to(0, 100, 5):setTarget(btn0, Progress_TweenPropType):setRepeat(-1)
  GTween:to(10, 0, 10):setTarget(btn1, Progress_TweenPropType):setRepeat(-1)
end
