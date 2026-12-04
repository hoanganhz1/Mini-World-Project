local ChatFrameAutoGen = Class("ChatFrameAutoGen", ClassList.MiniUICommonNodeClass)
local ChatFrameCtrl, ChatFrameModel, ChatFrameView = GetInst("MiniUIManager"):GetMVC("ChatFrameAutoGen")

function ChatFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ChatFrameAutoGen", {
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

function ChatFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function ChatFrameAutoGen:onHide()
  self.ctrl:Reset()
end

function ChatFrameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ChatFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.miniChatList, UIEventType_ClickItem, function(obj, context)
    if self.MiniChatListClickItem then
      self:MiniChatListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.miniChatList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MiniChatListItemRenderer then
      self:MiniChatListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.channel1, UIEventType_Click, function(obj, context)
    if self.Channel1Click then
      self:Channel1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.channel2, UIEventType_Click, function(obj, context)
    if self.Channel2Click then
      self:Channel2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.channel3, UIEventType_Click, function(obj, context)
    if self.Channel3Click then
      self:Channel3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.channel4, UIEventType_Click, function(obj, context)
    if self.Channel4Click then
      self:Channel4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.friendList, UIEventType_ClickItem, function(obj, context)
    if self.FriendListClickItem then
      self:FriendListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.friendList, "GList.itemRenderer", function(comp, idx, obj)
    if self.FriendListItemRenderer then
      self:FriendListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.chatList, UIEventType_ClickItem, function(obj, context)
    if self.ChatListClickItem then
      self:ChatListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.chatList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ChatListItemRenderer then
      self:ChatListItemRenderer(comp, idx, obj)
    end
  end)
end

function ChatFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.miniChatList = self.root:getChild("miniChatList")
  self.widgets.channel1 = self.root:getChild("channel1")
  self.widgets.channel2 = self.root:getChild("channel2")
  self.widgets.channel3 = self.root:getChild("channel3")
  self.widgets.channel4 = self.root:getChild("channel4")
  self.widgets.friendList = self.root:getChild("friendList")
  self.widgets.chatList = self.root:getChild("chatList")
end
