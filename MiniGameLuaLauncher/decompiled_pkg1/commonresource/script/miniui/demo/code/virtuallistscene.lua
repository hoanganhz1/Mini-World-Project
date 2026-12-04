local VirtualListScene = Class("VirtualListScene", ClassList.MiniUISceneTemplate)

function VirtualListScene:load(param)
  UIPackage:addPackage("miniui/demo/VirtualList")
  local _view = UIPackage:createObject("VirtualList", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function VirtualListScene:continueInit(param)
  local _root = self.scene:getRoot()
  local _view = _root:getChildAt(0)
  if _view then
    GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("n6"), UIEventType_Click, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("VirtualListScene"):onN6Click()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("n7"), UIEventType_Click, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("VirtualListScene"):onN7Click()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("n8"), UIEventType_Click, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("VirtualListScene"):onN8Click()
    end)
    self._list = _view:getChild("mailList")
    GetInst("MiniUIComponents"):setCallback(self._list, "GList.itemRenderer", function(comp, idx, obj)
      GetInst("MiniUISceneMgr"):getSceneInst("VirtualListScene"):renderListItem(comp, idx, obj)
    end)
    self._list:setVirtual()
    self._list:setNumItems(1000)
  end
end

function VirtualListScene:onN6Click()
  if self._list then
    self._list:addSelection(500, true)
  end
end

function VirtualListScene:onN7Click()
  if self._list then
    self._list:getScrollPane():scrollTop()
  end
end

function VirtualListScene:onN8Click()
  if self._list then
    self._list:getScrollPane():scrollBottom()
  end
end

function VirtualListScene:renderListItem(comp, index, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local _timeText = tolua.cast(item:getChild("timeText"), "miniui.GBasicTextField")
  local _readController = item:getController("IsRead")
  local _fetchController = item:getController("c1")
  if 0 == index % 3 then
    _fetchController:setSelectedIndex(1)
  else
    _fetchController:setSelectedIndex(0)
  end
  if 0 == index % 2 then
    _readController:setSelectedIndex(1)
  else
    _readController:setSelectedIndex(0)
  end
  if _timeText and _timeText.setText then
    _timeText:setText("5 Nov 2015 16:24:33")
  end
  if item.setText then
    item:setText(index .. " Mail title here")
  end
end
