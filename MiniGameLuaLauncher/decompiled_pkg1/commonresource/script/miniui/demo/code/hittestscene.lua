local HitTestScene = Class("HitTestScene", ClassList.MiniUISceneTemplate)

function HitTestScene:load(param)
  UIPackage:addPackage("miniui/demo/HitTest")
  local _view = UIPackage:createObject("HitTest", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end
