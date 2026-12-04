local FDemoView = require("miniui.fui.test.FDemoView")
local FLoopListView = ClassFUI("FLoopListView", FDemoView)

function FLoopListView:ctor()
  self._groot = GRoot:getInstance()
  print("FLoopListView create")
end

function FLoopListView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/LoopList")
  UIConfig.horizontalScrollBar = ""
  UIConfig.verticalScrollBar = ""
  self._view = UIPackage:createObject("LoopList", "Main")
  self._groot:addChild(self._view)
  self._list = self._view:getChild("list")
  self._list.itemRenderer = cc.handler(self, self.renderListItem)
  self._list:setVirtualAndLoop()
  self._list:setNumItems(5)
  self._list:on(UIEventType_Scroll, cc.handler(self, self.doSpecialEffect))
  self:doSpecialEffect()
end

function FLoopListView:renderListItem(index, obj)
  cclog("renderListItem", index)
  obj:setPivot(0.5, 0.5)
  obj:setIcon("ui://LoopList/n" .. index + 1)
end

function FLoopListView:doSpecialEffect(ctx)
  cclog("doSpecialEffect")
  local midX = self._list:getScrollPane():getPosX() + self._list:getViewWidth() / 2
  local cnt = self._list:numChildren()
  for i = 0, cnt - 1 do
    local obj = self._list:getChildAt(i)
    local dist = math.abs(midX - obj:getX() - obj:getWidth() / 2)
    if dist > obj:getWidth() then
      obj:setScale(1, 1)
    else
      local ss = 1 + (1 - dist / obj:getWidth()) * 0.24
      obj:setScale(ss, ss)
    end
  end
  self._view:getChild("n3"):setText((self._list:getFirstChildInView() + 1) % self._list:getNumItems())
end

return FLoopListView
