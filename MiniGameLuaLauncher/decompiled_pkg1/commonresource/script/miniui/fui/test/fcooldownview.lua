local FDemoView = require("miniui.fui.test.FDemoView")
local FCooldownView = ClassFUI("FCooldownView", FDemoView)

function FCooldownView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FCooldownView create")
end

function FCooldownView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/Cooldown")
  UIConfig.horizontalScrollBar = ""
  UIConfig.verticalScrollBar = ""
  self._view = UIPackage:createObject("Cooldown", "Main")
  self._view:on(UIEventType_Exit, cc.handler(self, self.onExit))
  self._view:on(UIEventType_Enter, cc.handler(self, self.onEnter))
  self._view:on(UIEventType_OnDestroy, cc.handler(self, self.onDestroy))
  self._groot:addChild(self._view)
  local btn0 = self._view:getChild("b0")
  local btn1 = self._view:getChild("b1")
  btn0:getChild("icon"):setIcon("FairyGuiRes/icons/k0.png")
  btn1:getChild("icon"):setIcon("FairyGuiRes/icons/k1.png")
  GTween:to(0, 100, 5):setTarget(btn0, Progress_TweenPropType):setRepeat(-1)
  GTween:to(10, 0, 10):setTarget(btn1, Progress_TweenPropType):setRepeat(-1)
end

function FCooldownView:onExit()
  cclog("> onExit")
end

function FCooldownView:onEnter()
  cclog("> onEnter")
end

function FCooldownView:onDestroy()
  cclog("> onDestroy")
end

return FCooldownView
