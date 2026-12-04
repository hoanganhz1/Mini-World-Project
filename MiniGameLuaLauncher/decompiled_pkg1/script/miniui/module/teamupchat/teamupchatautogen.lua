local TeamupChatAutoGen = Class("TeamupChatAutoGen", ClassList.MiniUICommonNodeClass)
local TeamupChatCtrl, TeamupChatModel, TeamupChatView = GetInst("MiniUIManager"):GetMVC("TeamupChatAutoGen")

function TeamupChatAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeamupChatAutoGen", {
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

function TeamupChatAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeamupChatAutoGen:onHide()
  self.ctrl:Reset()
end

function TeamupChatAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeamupChatCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.chatList_Messages, UIEventType_ClickItem, function(obj, context)
    if self.ChatList_MessagesClickItem then
      self:ChatList_MessagesClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.chatList_Messages, "GList.itemRenderer", function(comp, idx, obj)
    if self.ChatList_MessagesItemRenderer then
      self:ChatList_MessagesItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bottomBtn_Emoji, UIEventType_Click, function(obj, context)
    if self.BottomBtn_EmojiClick then
      self:BottomBtn_EmojiClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bottomBtn_Bubble, UIEventType_Click, function(obj, context)
    if self.BottomBtn_BubbleClick then
      self:BottomBtn_BubbleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bottomBtn_SpeechRecognize, UIEventType_Click, function(obj, context)
    if self.BottomBtn_SpeechRecognizeClick then
      self:BottomBtn_SpeechRecognizeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bottomBtn_Cancel, UIEventType_Click, function(obj, context)
    if self.BottomBtn_CancelClick then
      self:BottomBtn_CancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bottomBtn_send, UIEventType_Click, function(obj, context)
    if self.BottomBtn_sendClick then
      self:BottomBtn_sendClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.bottomBtn_DelTxt, UIEventType_Click, function(obj, context)
    if self.BottomBtn_DelTxtClick then
      self:BottomBtn_DelTxtClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Expand, UIEventType_Click, function(obj, context)
    if self.Btn_ExpandClick then
      self:Btn_ExpandClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.chat_edit, UIEventType_KeyReturn, function(obj, context)
    if self.BottomBtn_sendClick then
      self:BottomBtn_sendClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.chat_edit, UIEventType_TextChange, function(obj, context)
    if self.Input_TextChange then
      self:Input_TextChange(obj, context)
    end
  end)
end

function TeamupChatView:GetHandleNodes()
  self.widgets = {}
  self.widgets.chatList_Messages = self.root:getChildByPath("Chat.list_Messages")
  self.widgets.bottomBtn_Emoji = self.root:getChildByPath("Bottom.btn_Emoji")
  self.widgets.bottomBtn_Bubble = self.root:getChildByPath("Bottom.btn_Bubble")
  self.widgets.bottomBtn_SpeechRecognize = self.root:getChildByPath("Bottom.btn_SpeechRecognize")
  self.widgets.bottomBtn_Cancel = self.root:getChildByPath("Bottom.btn_Cancel")
  self.widgets.bottomBtn_send = self.root:getChildByPath("Bottom.btn_send")
  self.widgets.bottomBtn_DelTxt = self.root:getChildByPath("Bottom.btn_DelTxt")
  self.widgets.btn_Expand = self.root:getChild("btn_Expand")
  self.widgets.chat_edit = self.root:getChildByPath("Bottom.chat_edit")
end
