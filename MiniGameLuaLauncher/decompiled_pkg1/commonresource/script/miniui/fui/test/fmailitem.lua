local FMailItem = ClassFUI("FMailItem", function()
  return GButton:create()
end)

function FMailItem:ctor()
  cclog(tolua.type(self))
  self:on(UIEventType_OnConstruct, cc.handler(self, self.onConstruct))
end

function FMailItem:onConstruct()
  cclog("> onConstruct event")
  self.timeText = self:getChild("timeText")
  self.readController = self:getController("IsRead")
  self.fetchController = self:getController("c1")
  self.trans = self:getTransition("t0")
  cclog("self.timeText", self.timeText)
  cclog("self.readController", self.readController)
  cclog("self.fetchController", self.fetchController)
  cclog("self.trans", self.trans)
end

function FMailItem:setTime(value)
  self.timeText:setText(value)
end

function FMailItem:setRead(value)
  self.readController:setSelectedIndex(value and 1 or 0)
end

function FMailItem:setFetched(value)
  self.fetchController:setSelectedIndex(value and 1 or 0)
end

function FMailItem:playEffect(delay)
  self:setVisible(false)
  self.trans:play(1, delay)
end

return FMailItem
