local FDemoView = require("miniui.fui.test.FDemoView")
local FGuideView = ClassFUI("FGuideView", FDemoView)

function FGuideView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FGuideView create")
end

function FGuideView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/Guide")
  UIConfig.horizontalScrollBar = ""
  UIConfig.verticalScrollBar = ""
  self._view = UIPackage:createObject("Guide", "Main")
  self._groot:addChild(self._view)
  self._guideLayer = UIPackage:createObject("Guide", "GuideLayer")
  self._guideLayer:makeFullScreen()
  self._guideLayer:addRelation(self._groot, Size_RelationType)
  self._guideLayer:retain()
  local bagBtn = self._view:getChild("bagBtn")
  bagBtn:addClickListener(function(ctx)
    self._guideLayer:removeFromParent()
  end)
  self._view:getChild("n2"):onClick(function(ctx)
    self._groot:addChild(self._guideLayer)
    local size = bagBtn:getSize()
    local rect = bagBtn:transformRect(cc.rect(0, 0, size.width, size.height), self._guideLayer)
    local window = self._guideLayer:getChild("window")
    window:setSize(rect.width, rect.height)
    GTween:to(window:getPosition(), cc.p(rect.x, rect.y), 0.5):setTarget(window, Position_TweenPropType)
  end)
end

return FGuideView
