local ChatEmojiAutoGen = Class("ChatEmojiAutoGen", ClassList.MiniUICommonNodeClass)
local ChatEmojiCtrl, ChatEmojiModel, ChatEmojiView = GetInst("MiniUIManager"):GetMVC("ChatEmojiAutoGen")

function ChatEmojiAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ChatEmojiAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function ChatEmojiAutoGen:onShow()
  self.ctrl:Refresh()
end

function ChatEmojiAutoGen:onHide()
  self.ctrl:Reset()
end

function ChatEmojiAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ChatEmojiCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    local list = tolua.cast(obj, "miniui.GList")
    local luaIdx = list:getChildIndex(item) + 1
    if self.ListClickItem then
      self:ListClickItem(luaIdx)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  for i, v in ipairs(self.view.widgets.tabs) do
    if v then
      GetInst("MiniUIEventDispatcher"):addEventListener(v, UIEventType_Click, function(obj, context)
        if self.TabButtonClick then
          self:TabButtonClick()
        end
      end)
    end
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.touchLayer, UIEventType_Click, function(obj, context)
    if self.CloseView then
      self:CloseView()
    end
  end)
end

function ChatEmojiView:GetHandleNodes()
  self.widgets = {}
  self.widgets.touchLayer = self.root:getChild("touchLayer")
  self.widgets.aligeNode = self.root:getChild("aligeNode")
  self.widgets.selectCtrl = self.widgets.aligeNode:getController("select")
  self.widgets.list = self.widgets.aligeNode:getChild("list")
  self.widgets.tabs = {
    self.widgets.aligeNode:getChild("tab1"),
    self.widgets.aligeNode:getChild("tab2"),
    self.widgets.aligeNode:getChild("tab3")
  }
end
