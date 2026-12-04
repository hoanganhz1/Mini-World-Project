local FDemoView = require("miniui.fui.test.FDemoView")
local FPullToRefreshView = ClassFUI("FPullToRefreshView", FDemoView)
local ScrollPaneHeader = ClassFUI("ScrollPaneHeader", function()
  return GComponent:create()
end)

function ScrollPaneHeader:ctor()
  self:on(UIEventType_OnConstruct, cc.handler(self, self.onConstruct))
end

function ScrollPaneHeader:isReadyToRefresh()
  return self._c1:getSelectedIndex() == 1
end

function ScrollPaneHeader:onConstruct()
  self._c1 = self:getController("c1")
  self:addEventListener(UIEventType_SizeChange, cc.handler(self, self.onSizeChanged))
end

function ScrollPaneHeader:onSizeChanged(ctx)
  cclog(">onSizeChanged")
  if self._c1:getSelectedIndex() == 2 or self._c1:getSelectedIndex() == 3 then
    return
  end
  if self:getHeight() > self.sourceSize.height then
    self._c1:setSelectedIndex(1)
  else
    self._c1:setSelectedIndex(0)
  end
end

function ScrollPaneHeader:setRefreshStatus(value)
  self._c1:setSelectedIndex(value)
end

function FPullToRefreshView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FPullToRefreshView create")
end

function FPullToRefreshView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/PullToRefresh")
  UIObjectFactory:setPackageItemExtension("ui://PullToRefresh/Header", function()
    return ScrollPaneHeader:create()
  end)
  self._view = UIPackage:createObject("PullToRefresh", "Main")
  self._groot:addChild(self._view)
  self._list1 = self._view:getChild("list1")
  self._list1.itemRenderer = cc.handler(self, self.renderListItem1)
  self._list1:setVirtual()
  self._list1:setNumItems(1)
  self._list1:addEventListener(UIEventType_PullDownRelease, cc.handler(self, self.onPullDownToRefresh))
  self._list2 = self._view:getChild("list2")
  self._list2.itemRenderer = cc.handler(self, self.renderListItem2)
  self._list2:setVirtual()
  self._list2:setNumItems(1)
  self._list2:addEventListener(UIEventType_PullUpRelease, cc.handler(self, self.onPullUpToRefresh))
end

function FPullToRefreshView:renderListItem1(index, obj)
  obj:setText("Item " .. self._list1:getNumItems() - index - 1)
end

function FPullToRefreshView:renderListItem2(index, obj)
  obj:setText("Item " .. index)
end

function FPullToRefreshView:onPullDownToRefresh(ctx)
  cclog("onPullDownToRefresh")
  local header = self._list1:getScrollPane():getHeader()
  cclog(tolua.type(header))
  if header:isReadyToRefresh() then
    header:setRefreshStatus(2)
    self._list1:getScrollPane():lockHeader(header.sourceSize.height)
    header:delayCall(2, function()
      cclog("delay 2")
      self._list1:setNumItems(self._list1:getNumItems() + 5)
      header:setRefreshStatus(3)
      self._list1:getScrollPane():lockHeader(35)
      header:delayCall(2, function()
        header:setRefreshStatus(0)
        self._list1:getScrollPane():lockHeader(0)
      end)
    end)
  end
end

function FPullToRefreshView:onPullUpToRefresh(ctx)
  cclog("onPullUpToRefresh")
  local footer = self._list2:getScrollPane():getFooter()
  footer:getController("c1"):setSelectedIndex(1)
  self._list2:getScrollPane():lockFooter(footer.sourceSize.height)
  footer:delayCall(2, function()
    self._list2:setNumItems(self._list2:getNumItems() + 5)
    footer:getController("c1"):setSelectedIndex(0)
    self._list2:getScrollPane():lockFooter(0)
  end)
end

return FPullToRefreshView
