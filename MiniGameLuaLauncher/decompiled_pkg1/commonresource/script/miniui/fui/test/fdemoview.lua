require("miniui.cocos.functions")
require("miniui.cocos.GObjectEx")
local FDemoView = ClassFUI("FDemoView")

function FDemoView:ctor()
  self._groot = GRoot:getInstance()
  self._groot:SetFrameStrata(FS_MEDIUM)
  self._groot:SetFrameLevel(1000)
end

function FDemoView:continueInit()
end

function FDemoView:getScene()
  return self._scene
end

function FDemoView:init()
  cclog("w,h", self._groot:getHeight(), self._groot:getWidth())
  self:continueInit()
  local groot = self._groot
  local closeButton = UIPackage:createObject("MainMenu", "CloseButton")
  closeButton:setPosition(groot:getWidth() - closeButton:getWidth() - 10, groot:getHeight() - closeButton:getHeight() - 10)
  closeButton:addRelation(groot, Right_Right_RelationType)
  closeButton:addRelation(groot, Bottom_Bottom_RelationType)
  closeButton:setSortingOrder(100000)
  groot:addChild(closeButton)
  closeButton:onClick(function(ctx)
    cclog("click button")
    if self.__cname == "FMenuView" then
      self._groot:removeChildren()
    else
      local FMenuView = require("miniui.fui.test.FMenuView")
      local view = FMenuView:new()
      view:run()
    end
  end)
end

function FDemoView:run()
  self._groot:removeChildren()
  cclog(" groot's children count", self._groot:numChildren())
  self:init()
end

return FDemoView
