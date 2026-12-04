local BagScene = Class("BagScene", ClassList.MiniUISceneTemplate)

function BagScene:load(param)
  UIPackage:addPackage("miniui/demo/Bag")
  UIConfig:setHorizontalScrollBar("")
  UIConfig:setVerticalScrollBar("")
  local _view = UIPackage:createObject("Bag", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function BagScene:reset()
  self.scene = nil
  self._bagWindow:release()
  self._bagWindow = nil
end

function BagScene:continueInit(param)
  local _root = self.scene:getRoot()
  local _view = _root:getChildAt(0)
  if _view then
    self._bagWindow = Window:create()
    self._bagWindow:setContentPane(UIPackage:createObject("Bag", "BagWin"))
    self._bagWindow:center()
    self._bagWindow:setModal(true)
    local _contentPane = self._bagWindow:getContentPane()
    local _list = tolua.cast(_contentPane:getChild("list"), "miniui.GList")
    GetInst("MiniUIEventDispatcher"):addEventListener(_list, UIEventType_ClickItem, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("BagScene"):onClickItem(context)
    end)
    GetInst("MiniUIComponents"):setCallback(_list, "GList.itemRenderer", function(comp, idx, obj)
      GetInst("MiniUISceneMgr"):getSceneInst("BagScene"):renderListItem(idx, obj)
    end)
    _list:setNumItems(45)
    self._bagWindow:retain()
    GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("bagBtn"), UIEventType_Click, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("BagScene"):onBagBtnClick(context)
    end)
  end
end

function BagScene:renderListItem(index, obj)
  index = index or arg1
  obj = obj or tolua.cast(arg2, "miniui.GButton")
  local strIcon = "ui/rideicons/343" .. math.random(1, 10) - 1 .. ".png"
  obj:setIcon(strIcon)
  obj:setText("" .. math.random(1, 100))
end

function BagScene:onClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local _contentPane = self._bagWindow:getContentPane()
  local n11 = _contentPane:getChild("n11")
  if n11 then
    local strIcon = item:getIcon() or ""
    n11:setIcon(strIcon)
  end
  local n13 = tolua.cast(_contentPane:getChild("n13"), "miniui.GBasicTextField")
  if n13 then
    local strText = item:getText() or ""
    n13:setText(strText)
  end
end

function BagScene:onBagBtnClick()
  self._bagWindow:show()
end
