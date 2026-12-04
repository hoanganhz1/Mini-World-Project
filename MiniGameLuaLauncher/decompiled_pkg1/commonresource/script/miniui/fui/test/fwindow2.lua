local FWindow2 = ClassFUI("FWindow2", function()
  return Window:create()
end)

function FWindow2:ctor()
  print(tolua.type(self))
  self:addEventListener(UIEventType_OnInit, cc.handler(self, self.onInit))
  self.doShowAnimationDelegate = cc.handler(self, self.doShowAnimation)
  self.doHideAnimationDelegate = cc.handler(self, self.doHideAnimation)
end

function FWindow2:onInit()
  cclog("FWindow2.OnInit")
  self:setContentPane(UIPackage:createObject("Basics", "WindowB"))
  self:center()
end

function FWindow2:doShowAnimation()
  self:setScale(0.1, 0.1)
  self:setPivot(0.5, 0.5)
  GTween:to(self:getScale(), cc.p(1, 1), 0.3):setTarget(self, Scale_TweenPropType):onComplete(cc.handler(self, self.onShown))
end

function FWindow2:doHideAnimation()
  GTween:to(self:getScale(), cc.p(0.1, 0.1), 0.3):setTarget(self, Scale_TweenPropType):onComplete(cc.handler(self, self.hideImmediately))
end

function FWindow2:onShown()
  cclog("FWindow2.onShow")
  self:getContentPane():getTransition("t1"):play()
end

function FWindow2:onHide()
  cclog("FWindow2.onHide()")
  self:getContentPane():getTransition("t1"):stop()
  self:doHideAnimation()
end

return FWindow2
