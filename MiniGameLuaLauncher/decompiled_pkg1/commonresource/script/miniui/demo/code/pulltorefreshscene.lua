local PullToRefreshScene = Class("PullToRefreshScene", ClassList.MiniUISceneTemplate)

function PullToRefreshScene:load(param)
  UIPackage:addPackage("miniui/demo/PullToRefresh")
  local _view = UIPackage:createObject("PullToRefresh", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function PullToRefreshScene:continueInit(param)
  local _root = self.scene:getRoot()
  local _view = _root:getChildAt(0)
  if _view then
    self._list1 = tolua.cast(_view:getChild("list1"), "miniui.GList")
    GetInst("MiniUIComponents"):setCallback(self._list1, "GList.itemRenderer", function(comp, idx, obj)
      GetInst("MiniUISceneMgr"):getSceneInst("PullToRefreshScene"):renderListItem1(comp, idx, obj)
    end)
    self._list1:setVirtual()
    self._list1:setNumItems(1)
    GetInst("MiniUIEventDispatcher"):addEventListener(self._list1, UIEventType_PullDownRelease, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("PullToRefreshScene"):onPullDownToRefresh()
    end)
    self._header1 = self._list1:getScrollPane():getHeader()
    GetInst("MiniUIEventDispatcher"):addEventListener(self._header1, UIEventType_SizeChange, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("PullToRefreshScene"):onList1SizeChanged()
    end)
    self._c1 = self._header1:getController("c1")
    self._list2 = tolua.cast(_view:getChild("list2"), "miniui.GList")
    GetInst("MiniUIComponents"):setCallback(self._list2, "GList.itemRenderer", function(comp, idx, obj)
      GetInst("MiniUISceneMgr"):getSceneInst("PullToRefreshScene"):renderListItem2(comp, idx, obj)
    end)
    self._list2:setVirtual()
    self._list2:setNumItems(1)
    GetInst("MiniUIEventDispatcher"):addEventListener(self._list2, UIEventType_PullUpRelease, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("PullToRefreshScene"):onPullUpToRefresh()
    end)
  end
end

function PullToRefreshScene:renderListItem1(comp, index, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  obj:setText("Item " .. self._list1:getNumItems() - index - 1)
end

function PullToRefreshScene:renderListItem2(comp, index, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  obj:setText("Item " .. index)
end

function PullToRefreshScene:onPullDownToRefresh()
  if self._c1:getSelectedIndex() == 1 then
    self._c1:setSelectedIndex(2)
    self._list1:getScrollPane():lockHeader(self._header1:getSourceSize().height)
    
    local function callback1()
      self._c1:setSelectedIndex(0)
      self._list1:getScrollPane():lockHeader(0)
    end
    
    local function callback2()
      self._list1:setNumItems(self._list1:getNumItems() + 5)
      self._c1:setSelectedIndex(3)
      self._list1:getScrollPane():lockHeader(35)
      GetInst("MiniUIScheduler"):reg(self._list1, callback1, 2, 1, 0, false)
    end
    
    GetInst("MiniUIScheduler"):reg(self._list1, callback2, 2, 1, 0, false)
  end
end

function PullToRefreshScene:onPullUpToRefresh()
  local footer = tolua.cast(self._list2:getScrollPane():getFooter(), "miniui.GComponent")
  footer:getController("c1"):setSelectedIndex(1)
  self._list2:getScrollPane():lockFooter(footer:getSourceSize().height)
  GetInst("MiniUIScheduler"):reg(self._list2, function()
    self._list2:setNumItems(self._list2:getNumItems() + 5)
    footer:getController("c1"):setSelectedIndex(0)
    self._list2:getScrollPane():lockFooter(0)
  end, 2, 1, 0, false)
end

function PullToRefreshScene:onList1SizeChanged()
  if self._c1:getSelectedIndex() == 2 or self._c1:getSelectedIndex() == 3 then
    return
  end
  if self._header1:getHeight() > self._header1:getSourceSize().height then
    self._c1:setSelectedIndex(1)
  else
    self._c1:setSelectedIndex(0)
  end
end
