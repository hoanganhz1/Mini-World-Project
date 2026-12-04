local chat_viewAutoGen = Class("chat_viewAutoGen", ClassList.MiniUICommonNodeClass)
local chat_viewCtrl, chat_viewModel, chat_viewView = GetInst("MiniUIManager"):GetMVC("chat_viewAutoGen")

function chat_viewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("chat_viewAutoGen", {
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

function chat_viewAutoGen:onShow()
  self.ctrl:Refresh()
end

function chat_viewAutoGen:onHide()
  self.ctrl:Reset()
end

function chat_viewAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function chat_viewCtrl:RegisterUIEvents()
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.contentRoom_chatList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentRoom_chatListItemRenderer then
      self:ContentRoom_chatListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentRoom_chatList, UIEventType_Scroll, function(obj, context)
    if self.isRoomChatListScrollEnd then
      self:isRoomChatListScrollEnd()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentFriend_list, UIEventType_ClickItem, function(obj, context)
    if self.ContentFriend_listClickItem then
      self:ContentFriend_listClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.contentFriend_list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentFriend_listItemRenderer then
      self:ContentFriend_listItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.contentFriend_chatList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentFriend_chatListItemRenderer then
      self:ContentFriend_chatListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentFriend_chatList, UIEventType_Scroll, function(obj, context)
    if self.friendChatListScrollEnd then
      self:friendChatListScrollEnd()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_room, UIEventType_Click, function(obj, context)
    if self.ContentBtn_roomClick then
      self:ContentBtn_roomClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_frient, UIEventType_Click, function(obj, context)
    if self.ContentBtn_frientClick then
      self:ContentBtn_frientClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_move, UIEventType_Click, function(obj, context)
    if self.ContentBtn_moveClick then
      self:ContentBtn_moveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_emoji, UIEventType_Click, function(obj, context)
    if self.ContentBtn_emojiClick then
      self:ContentBtn_emojiClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_fast, UIEventType_Click, function(obj, context)
    if self.ContentBtn_fastClick then
      self:ContentBtn_fastClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_send, UIEventType_Click, function(obj, context)
    if self.ContentBtn_sendClick then
      self:ContentBtn_sendClick()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_close, UIEventType_Click, function(obj, context)
    if self.ContentBtn_closeClick then
      self:ContentBtn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_returnFriend, UIEventType_Click, function(obj, context)
    if self.Btn_returnFiendClick then
      self:Btn_returnFiendClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_voice, UIEventType_Click, function(obj, context)
    if self.Btn_voiceClick then
      self:Btn_voiceClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_voiceCancel, UIEventType_Click, function(obj, context)
    if self.Btn_voiceCancelClick then
      self:Btn_voiceCancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_voiceOver, UIEventType_Click, function(obj, context)
    if self.Btn_btn_voiceOverClick then
      self:Btn_btn_voiceOverClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_newMsgTis, UIEventType_Click, function(obj, context)
    if self.Btn_jumpToListEnd then
      self:Btn_jumpToListEnd(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_move, UIEventType_TouchBegin, function(obj, context)
    if self.contentBtn_moveTouchBegin then
      self:contentBtn_moveTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_move, UIEventType_TouchMove, function(obj, context)
    self:OnTouchMove(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.contentBtn_move, UIEventType_TouchEnd, function(obj, context)
    if self.contentBtn_moveTouchEnd then
      self:contentBtn_moveTouchEnd(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_box, UIEventType_TextChange, function(obj, context)
    if self.onEditBoxTextChange then
      self:onEditBoxTextChange()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.friendChetEdit_box, UIEventType_TextChange, function(obj, context)
    if self.onFriendChatEditBoxTextChange then
      self:onFriendChatEditBoxTextChange()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.content, UIEventType_RollOver, function(obj, context)
    if self.ContentRollOver then
      self:ContentRollOver()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.content, UIEventType_RollOut, function(obj, context)
    if self.ContentRollOut then
      self:ContentRollOut()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_box, UIEventType_KeyReturn, function(obj, context)
    if self.ContentBtn_sendClick then
      self:ContentBtn_sendClick()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.friendChetEdit_box, UIEventType_KeyReturn, function(obj, context)
    if self.ContentBtn_sendClick then
      self:ContentBtn_sendClick()
    end
  end)
end

function chat_viewView:GetHandleNodes()
  self.root:SetFrameLevel(2600)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:makeFullScreen()
  self.widgets = {}
  self.widgets.content = self.root:getChild("content")
  self.widgets.contentRoom_chatList = self.root:getChildByPath("content.room_chatList")
  self.widgets.contentFriend_list = self.root:getChildByPath("content.friend_list")
  self.widgets.contentFriend_chatList = self.root:getChildByPath("content.friend_chatList")
  self.widgets.contentBtn_room = self.root:getChildByPath("content.btn_room")
  self.widgets.contentBtn_frient = self.root:getChildByPath("content.btn_frient")
  self.widgets.contentBtn_frient2 = self.root:getChildByPath("content.btn_frient2")
  self.widgets.contentBtn_move = self.root:getChildByPath("content.btn_move")
  self.widgets.contentBtn_emoji = self.root:getChildByPath("content.btn_emoji")
  self.widgets.contentBtn_fast = self.root:getChildByPath("content.btn_fast")
  self.widgets.contentBtn_send = self.root:getChildByPath("content.btn_send")
  self.widgets.contentBtn_close = self.root:getChildByPath("content.btn_close")
  self.widgets.btn_returnFriend = self.root:getChildByPath("content.btn_returnFriend")
  self.widgets.btn_voice = self.root:getChildByPath("content.btn_voice")
  self.widgets.btn_voiceCancel = self.root:getChildByPath("content.btn_voiceCancel")
  self.widgets.btn_voiceOver = self.root:getChildByPath("content.btn_voiceOver")
  self.widgets.btn_newMsgTis = self.root:getChildByPath("content.btn_newMsgTis")
  self.widgets.edit_box = self.root:getChildByPath("content.roomChatEdit_box")
  self.widgets.friendChetEdit_box = self.root:getChildByPath("content.friendChetEdit_box")
  self.widgets.layout_guide = self.root:getChildByPath("content.layout_guide")
  self.widgets.txt_friendName = self.root:getChildByPath("content.txt_friendName")
  self.widgets.bg_msgNum = self.root:getChildByPath("content.bg_msgNum")
  self.widgets.txt_msgNum = self.widgets.btn_newMsgTis:getChild("txt_msgNum")
  self.widgets.txt_recording = self.root:getChildByPath("content.txt_recording")
end
