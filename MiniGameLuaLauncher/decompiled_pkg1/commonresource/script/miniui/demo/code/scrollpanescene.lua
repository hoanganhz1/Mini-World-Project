local ScrollPaneScene = Class("ScrollPaneScene", ClassList.MiniUISceneTemplate)

function ScrollPaneScene:load(param)
  UIPackage:addPackage("miniui/demo/ScrollPane")
  UIConfig:setHorizontalScrollBar("")
  UIConfig:setVerticalScrollBar("")
  local _view = UIPackage:createObject("ScrollPane", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  self._view = _view
  Director:getInstance():replaceScene(self.scene)
end

function ScrollPaneScene:continueInit(param)
  local _view = self._view
  if _view then
    self._list = tolua.cast(_view:getChild("list"), "miniui.GList")
    GetInst("MiniUIComponents"):setCallback(self._list, "GList.itemRenderer", function(comp, idx, obj)
      GetInst("MiniUISceneMgr"):getSceneInst("ScrollPaneScene"):renderListItem(comp, idx, obj)
    end)
    self._list:setVirtual()
    self._list:setNumItems(1000)
    GetInst("MiniUIEventDispatcher"):addEventListener(self._list, UIEventType_TouchBegin, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("ScrollPaneScene"):onClickList(context)
    end)
  end
end

function ScrollPaneScene:renderListItem(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  item:setTitle("Item " .. idx)
  item:getScrollPane():setPosX(0)
  local b0 = item:getChild("b0")
  GetInst("MiniUIEventDispatcher"):addEventListener(b0, UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("ScrollPaneScene"):onClickStick(context)
  end)
  local b1 = item:getChild("b1")
  GetInst("MiniUIEventDispatcher"):addEventListener(b1, UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("ScrollPaneScene"):onClickDelete(context)
  end)
end

function ScrollPaneScene:onClickStick(context)
  local _txt = self._view:getChild("txt")
  local _name = tolua.cast(context:getSender(), "miniui.GObject"):getParent():getText()
  if _txt then
    _txt:setText("Stick " .. _name)
  end
end

function ScrollPaneScene:onClickDelete(context)
  local _txt = self._view:getChild("txt")
  local _name = tolua.cast(context:getSender(), "miniui.GObject"):getParent():getText()
  if _txt then
    _txt:setText("Delete " .. _name)
  end
end

function ScrollPaneScene:onClickList(context)
  local _groot = self.scene:getRoot()
  local cnt = self._list:numChildren()
  for i = 0, cnt - 1 do
    local item = tolua.cast(self._list:getChildAt(i), "miniui.GButton")
    if item:getScrollPane():getPosX() ~= 0 then
      if tolua.cast(item:getChild("b0"), "miniui.GComponent"):isAncestorOf(_groot:getTouchTarget()) or tolua.cast(item:getChild("b1"), "miniui.GComponent"):isAncestorOf(_groot:getTouchTarget()) then
        return
      end
      item:getScrollPane():setPosX(0, true)
      item:getScrollPane():cancelDragging()
      self._list:getScrollPane():cancelDragging()
      break
    end
  end
end
