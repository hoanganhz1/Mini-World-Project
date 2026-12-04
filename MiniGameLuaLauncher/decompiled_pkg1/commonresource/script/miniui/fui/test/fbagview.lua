local BagWindow = require("miniui.fui.test.BagWindow")
local FDemoView = require("miniui.fui.test.FDemoView")
local FBagView = ClassFUI("FBagView", FDemoView)

function FBagView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FBagView create")
end

function FBagView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/Bag")
  UIConfig.horizontalScrollBar = ""
  UIConfig.verticalScrollBar = ""
  self._view = UIPackage:createObject("Bag", "Main")
  self._groot:addChild(self._view)
  self._bagWindow = BagWindow:create()
  self._bagWindow:retain()
  self._view:getChild("bagBtn"):addClickListener(function()
    self._bagWindow:show()
  end)
end

return FBagView
