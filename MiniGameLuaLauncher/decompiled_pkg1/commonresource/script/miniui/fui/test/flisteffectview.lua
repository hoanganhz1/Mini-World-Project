local FMailItem = require("miniui.fui.test.FMailItem")
local FDemoView = require("miniui.fui.test.FDemoView")
local FListEffectView = ClassFUI("FListEffectView", FDemoView)

function FListEffectView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FListEffectView create")
end

function FListEffectView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/Extension")
  UIConfig.horizontalScrollBar = ""
  UIConfig.verticalScrollBar = ""
  UIObjectFactory:setPackageItemExtension("ui://Extension/mailItem", function()
    return FMailItem:create()
  end)
  self._view = UIPackage:createObject("Extension", "Main")
  self._groot:addChild(self._view)
  self._list = self._view:getChild("mailList")
  for i = 0, 9 do
    local item = self._list:addItemFromPool()
    item:setFetched(i % 3 == 0)
    item:setRead(i % 2 == 0)
    item:setTime("5 Nov 2015 16:24:33")
    item:setTitle("Mail title here")
  end
  self._list:ensureBoundsCorrect()
  local delay = 1
  for i = 0, 9 do
    local item = self._list:getChildAt(i)
    if self._list:isChildInView(item) then
      item:playEffect(delay)
      delay = delay + 0.2
    else
      break
    end
  end
end

return FListEffectView
