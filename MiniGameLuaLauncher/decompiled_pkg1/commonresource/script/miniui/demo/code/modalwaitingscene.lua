local ModalWaitingScene = Class("ModalWaitingScene", ClassList.MiniUISceneTemplate)

function ModalWaitingScene:load(param)
  UIPackage:addPackage("miniui/demo/ModalWaiting")
  local _view = UIPackage:createObject("ModalWaiting", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
  UIConfig:setGlobalModalWaiting("ui://ModalWaiting/GlobalModalWaiting")
  UIConfig:setWindowModalWaiting("ui://ModalWaiting/WindowModalWaiting")
end

function ModalWaitingScene:reset()
  self.scene = nil
  self._testWin:release()
  self._testWin = nil
end

function ModalWaitingScene:continueInit(param)
  local _groot = self.scene:getRoot()
  local _view = _groot:getChildAt(0)
  if _view then
    self._testWin = Window:create()
    self._testWin:retain()
    self._testWin:setContentPane(UIPackage:createObject("ModalWaiting", "TestWin"))
    GetInst("MiniUIEventDispatcher"):addEventListener(self._testWin:getContentPane():getChild("n1"), UIEventType_Click, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("ModalWaitingScene"):onN1Click()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(_view:getChild("n0"), UIEventType_Click, function(obj, context)
      GetInst("MiniUISceneMgr"):getSceneInst("ModalWaitingScene"):onN0Click()
    end)
    _groot:showModalWait()
    GetInst("MiniUIScheduler"):reg(_groot, function()
      _groot:closeModalWait()
    end, 3, 1, 0, false)
  end
end

function ModalWaitingScene:onN1Click()
  self._testWin:showModalWait()
  GetInst("MiniUIScheduler"):reg(self._testWin, function()
    self._testWin:closeModalWait()
  end, 3, 1, 0, false)
end

function ModalWaitingScene:onN0Click()
  self._testWin:show()
end
