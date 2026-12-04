local FDemoView = require("miniui.fui.test.FDemoView")
local FModalWaitingView = ClassFUI("FModalWaitingView", FDemoView)

function FModalWaitingView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FModalWaitingView create")
end

function FModalWaitingView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/ModalWaiting")
  UIConfig.globalModalWaiting = "ui://ModalWaiting/GlobalModalWaiting"
  UIConfig.windowModalWaiting = "ui://ModalWaiting/WindowModalWaiting"
  self._view = UIPackage:createObject("ModalWaiting", "Main")
  self._groot:addChild(self._view)
  self._testWin = Window:create()
  self._testWin:retain()
  self._testWin:setContentPane(UIPackage:createObject("ModalWaiting", "TestWin"))
  self._testWin:getContentPane():getChild("n1"):addClickListener(function()
    self._testWin:showModalWait()
    self._testWin:delayCall(3, function()
      self._testWin:closeModalWait()
    end)
  end)
  self._view:getChild("n0"):addClickListener(function()
    self._testWin:show()
  end)
  self._groot:showModalWait()
  self._testWin:delayCall(3, function()
    self._groot:closeModalWait()
  end)
end

return FModalWaitingView
