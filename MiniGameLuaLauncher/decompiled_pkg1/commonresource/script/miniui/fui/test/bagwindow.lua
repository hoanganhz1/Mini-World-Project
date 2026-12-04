local BagWindow = ClassFUI("BagWindow", function()
  return Window:create()
end)

function BagWindow:ctor()
  cclog(tolua.type(self))
  self:addEventListener(UIEventType_OnInit, cc.handler(self, self.onInit))
  self:addEventListener(UIEventType_OnShown, cc.handler(self, self.onShown))
  self:addEventListener(UIEventType_OnHide, cc.handler(self, self.onHide))
  self.doHideAnimationDelegate = cc.handler(self, self.doHideAnimation)
  self.doShowAnimationDelegate = cc.handler(self, self.doShowAnimation)
end

function BagWindow:onInit()
  cclog("BagWindow.OnInit")
  self:setContentPane(UIPackage:createObject("Bag", "BagWin"))
  self:center()
  self:setModal(true)
  self._list = self:getContentPane():getChild("list")
  self._list:addEventListener(UIEventType_ClickItem, cc.handler(self, self.onClickItem))
  self._list.itemRenderer = cc.handler(self, self.renderListItem)
  self._list:setNumItems(45)
end

function BagWindow:renderListItem(index, obj)
  obj:setIcon("FairyGuiRes/icons/i" .. math.random(1, 10) - 1 .. ".png")
  obj:setText(math.random(1, 100))
end

function BagWindow:onShown()
  cclog(">onShow")
end

function BagWindow:onHide()
  cclog(">onHide")
end

function BagWindow:doShowAnimation()
  self:setScale(0.1, 0.1)
  self:setPivot(0.5, 0.5)
  GTween:to(self:getScale(), cc.p(1, 1), 0.3):setTarget(self, Scale_TweenPropType):onComplete(cc.handler(self, self.onShown))
end

function BagWindow:doHideAnimation()
  GTween:to(self:getScale(), cc.p(0.1, 0.1), 0.3):setTarget(self, Scale_TweenPropType):onComplete(cc.handler(self, self.hideImmediately))
end

function BagWindow:onClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  cclog("item", tolua.type(item), tolua.type(context))
  self:getContentPane():getChild("n11"):setIcon(item:getIcon())
  self:getContentPane():getChild("n13"):setText(item:getText())
end

return BagWindow
