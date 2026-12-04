local ListEffectScene = Class("ListEffectScene", ClassList.MiniUISceneTemplate)

function ListEffectScene:load(param)
  UIPackage:addPackage("miniui/demo/Extension")
  local _view = UIPackage:createObject("Extension", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function ListEffectScene:continueInit(param)
  local _root = self.scene:getRoot()
  local _view = _root:getChildAt(0)
  if _view then
    local _list = _view:getChild("mailList")
    for i = 1, 10 do
      local index = i - 1
      local item = tolua.cast(_list:addItemFromPool(), "miniui.GButton")
      local _timeText = item:getChild("timeText")
      _timeText = _timeText and tolua.cast(_timeText, "miniui.GBasicTextField")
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
    _list:ensureBoundsCorrect()
    local delay = 1
    for i = 1, 10 do
      local item = _list:getChildAt(i - 1)
      if _list:isChildInView(item) then
        local _trans = item:getTransition("t0")
        item:setVisible(false)
        GetInst("MiniUIComponents"):run(_trans, "Transition.play", nil, 1, delay)
        delay = delay + 0.2
      else
        break
      end
    end
  end
end
