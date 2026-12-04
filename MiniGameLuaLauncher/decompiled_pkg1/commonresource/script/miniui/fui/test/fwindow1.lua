local FWindow1 = ClassFUI("FWindow1", function()
  return Window:create()
end)

function FWindow1:ctor()
  cclog(tolua.type(self))
  self:addEventListener(UIEventType_OnInit, function(ctx)
    cclog("OnInit")
    self:setContentPane(UIPackage:createObject("Basics", "WindowA"))
    self:center()
  end)
  self:addEventListener(UIEventType_OnShown, function(ctx)
    local list = self:getContentPane():getChild("n6")
    cclog(tolua.type(list))
    list:removeChildrenToPool()
    for index = 0, 5 do
      local item = list:addItemFromPool()
      item:setTitle(tostring(index))
      item:setIcon("ui://Basics/r4")
    end
  end)
end

return FWindow1
