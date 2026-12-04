local FDemoView = require("miniui.fui.test.FDemoView")
local FScrollPaneView = ClassFUI("FScrollPaneView", FDemoView)

function FScrollPaneView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FScrollPaneView create")
end

function FScrollPaneView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/ScrollPane")
  UIConfig.horizontalScrollBar = ""
  UIConfig.verticalScrollBar = ""
  self._view = UIPackage:createObject("ScrollPane", "Main")
  self._groot:addChild(self._view)
  self._list = self._view:getChild("list")
  self._list.itemRenderer = cc.handler(self, self.renderListItem)
  self._list:setVirtual()
  self._list:setNumItems(1000)
  self._list:addEventListener(UIEventType_TouchBegin, cc.handler(self, self.onClickList))
end

function FScrollPaneView:renderListItem(index, obj)
  local item = obj
  item:setTitle("Item " .. index)
  item:getScrollPane():setPosX(0)
  local addrStr = string.gsub(tostring(self), "table: ", "")
  local eventTag = tonumber(addrStr)
  item:getChild("b0"):addClickListener(cc.handler(self, self.onClickStick), eventTag)
  item:getChild("b1"):addClickListener(cc.handler(self, self.onClickDelete), eventTag)
end

function FScrollPaneView:onClickStick(context)
  local obj = tolua.cast(context:getSender(), "miniui.GObject")
  self._view:getChild("txt"):setText("Stick " .. obj:getParent():getText())
end

function FScrollPaneView:onClickDelete(context)
  local obj = tolua.cast(context:getSender(), "miniui.GObject")
  self._view:getChild("txt"):setText("Delete " .. obj:getParent():getText())
end

function FScrollPaneView:onClickList(context)
  local cnt = self._list:numChildren()
  for i = 0, cnt - 1 do
    local item = self._list:getChildAt(i)
    if item:getScrollPane():getPosX() ~= 0 then
      if item:getChild("b0"):isAncestorOf(self._groot:getTouchTarget()) or item:getChild("b1"):isAncestorOf(self._groot:getTouchTarget()) then
        return
      end
      item:getScrollPane():setPosX(0, true)
      item:getScrollPane():cancelDragging()
      self._list:getScrollPane():cancelDragging()
      break
    end
  end
end

return FScrollPaneView
