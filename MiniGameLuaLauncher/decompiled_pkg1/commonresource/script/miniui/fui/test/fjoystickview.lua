local JoystickModule = require("miniui.fui.test.JoystickModule")
local FDemoView = require("miniui.fui.test.FDemoView")
local FJoystickView = ClassFUI("FJoystickView", FDemoView)

function FJoystickView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FJoystickView create")
end

function FJoystickView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/Joystick")
  self._view = UIPackage:createObject("Joystick", "Main")
  self._groot:addChild(self._view)
  self._joystick = JoystickModule:create(self._view)
  self._joystick:retain()
  local tf = self._view:getChild("n9")
  self._joystick:addEventListener(JoystickModule.MOVE, function(ctx)
    tf:setText(ctx:getDataValue())
  end)
  self._joystick:addEventListener(JoystickModule.END, function(ctx)
    tf:setText("")
  end)
end

return FJoystickView
