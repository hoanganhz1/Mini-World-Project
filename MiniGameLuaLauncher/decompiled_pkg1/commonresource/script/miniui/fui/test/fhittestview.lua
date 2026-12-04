local FDemoView = require("miniui.fui.test.FDemoView")
local FHitTestView = ClassFUI("FHitTestView", FDemoView)

function FHitTestView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FHitTestView create")
end

function FHitTestView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/HitTest")
  self._view = UIPackage:createObject("HitTest", "Main")
  self._groot:addChild(self._view)
end

return FHitTestView
