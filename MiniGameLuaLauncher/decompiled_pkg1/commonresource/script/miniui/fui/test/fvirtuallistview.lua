local FDemoView = require("miniui.fui.test.FDemoView")
local FVirtualListView = ClassFUI("FVirtualListView", FDemoView)
local FMailItem = require("miniui.fui.test.FMailItem")

function FVirtualListView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FVirtualListView create")
end

function FVirtualListView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/VirtualList")
  UIConfig.horizontalScrollBar = ""
  UIConfig.verticalScrollBar = ""
  UIObjectFactory:setPackageItemExtension("ui://VirtualList/mailItem", function()
    cclog("help me")
    return FMailItem:new()
  end)
  local _view = UIPackage:createObject("VirtualList", "Main")
  local _list = _view:getChild("mailList")
  self._groot:addChild(_view)
  _view:getChild("n6"):addClickListener(function()
    _list:addSelection(500, true)
  end)
  _view:getChild("n7"):addClickListener(function()
    _list:getScrollPane():scrollTop()
  end)
  _view:getChild("n8"):addClickListener(function()
    _list:getScrollPane():scrollBottom()
  end)
  _list.itemRenderer = cc.handler(self, self.renderListItem)
  _list:setVirtual()
  _list:setNumItems(1000)
end

function FVirtualListView:renderListItem(index, obj)
  cclog("renderListItem", index)
  local item = obj
  item:setFetched(index % 3 == 0)
  item:setRead(index % 2 == 0)
  item:setTime("2021 04/32 16:24:33")
  item:setText(index .. " Mail title here")
end

return FVirtualListView
