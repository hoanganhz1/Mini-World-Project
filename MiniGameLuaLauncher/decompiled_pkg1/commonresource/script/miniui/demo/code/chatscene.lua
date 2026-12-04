local ChatScene = Class("ChatScene", ClassList.MiniUISceneTemplate)

function ChatScene:load()
  UIPackage:addPackage("miniui/demo/Basics")
  UIPackage:addPackage("miniui/demo/Emoji")
  self._view = UIPackage:createObject("Emoji", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(self._view)
  Director:getInstance():replaceScene(self.scene)
  self._list = self._view:getChild("list")
  self._list:setVirtual()
  self._input = self._view:getChild("input")
  GetInst("MiniUIEventDispatcher"):addEventListener(self._view:getChild("btnSend"), UIEventType_Click, function()
    GetInst("MiniUISceneMgr"):getSceneInst("ChatScene"):onClickSendBtn()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self._view:getChild("btnEmoji"), UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("ChatScene"):onClickEmojiBtn(context)
  end)
  GetInst("MiniUIComponents"):setCallback(self._list, "GList.itemProvider", function(comp, idx, obj)
    return GetInst("MiniUISceneMgr"):getSceneInst("ChatScene"):getListItemResource(idx)
  end)
  GetInst("MiniUIComponents"):setCallback(self._list, "GList.itemRenderer", function(comp, idx, obj)
    GetInst("MiniUISceneMgr"):getSceneInst("ChatScene"):renderListItem(idx, obj)
  end)
  self._messages = {}
  AssociateCtrl:init()
  AssociateCtrl:setView(self._input)
  AssociateCtrl:setTextCallback(function()
    self:refreshShowText()
  end)
  self._emojiUI = UIPackage:createObject("Emoji", "EmojiSelectUI")
  self._emojiUI:retain()
  GetInst("MiniUIEventDispatcher"):addEventListener(self._emojiUI:getChild("list"), UIEventType_ClickItem, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("ChatScene"):onClickEmoji(context)
  end)
  self._showList = tolua.cast(self._view:getChild("cliplist"), "miniui.GList")
  self._showText = tolua.cast(self._view:getChild("showtext"), "miniui.GRichTextField")
  self._showText:retain()
  self._showText:removeFromParent()
  self._showList:addChild(self._showText)
  self._showText:release()
  self._showText:setPosition(0, 0)
  GetInst("MiniUIEventDispatcher"):addEventListener(self._showList, UIEventType_Click, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("ChatScene"):onClickShowText(context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self._input, UIEventType_LostFocus, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("ChatScene"):onLostFocus(context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self._input, UIEventType_GainFocus, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("ChatScene"):onGainFocus(context)
  end)
end

function ChatScene:onClickSendBtn()
  local msg = self._input:getText()
  if msg == "" then
    return
  end
  self:addMsg("yourself", "r0", msg, true)
  self._input:setText("")
  self:refreshShowText()
end

function ChatScene:onClickEmojiBtn(context)
  GRoot:getInstance():showPopup(self._emojiUI, context:getSender(), UP_PopupDirection)
end

function ChatScene:onClickEmoji(context)
  local item = context:getData()
  item = tolua.cast(item, "miniui.GObject")
  self._input:setText(string.format("%s[:%s]", self._input:getText(), item:getText()))
  GRoot:getInstance():hidePopup(self._emojiUI)
  self:refreshShowText()
end

function ChatScene:onClickShowText(context)
  self._input:setVisible(true)
  self._input:setFocus(true)
end

function ChatScene:onLostFocus(context)
  self._input:setVisible(false)
  self._showList:setVisible(true)
  self:refreshShowText()
end

function ChatScene:refreshShowText()
  local msg = self._input:getText()
  local _, text = AssociateCtrl:parseText(msg)
  text = EmojiParser:parseText(text)
  self._showText:setText(text)
end

function ChatScene:onGainFocus(context)
  self._showList:setVisible(false)
  self._input:setVisible(true)
end

function ChatScene:addMsg(sender, senderIcon, msg, fromMe)
  local isScrollBottom = self._list:getScrollPane():isBottomMost()
  local newMessage = {}
  newMessage.sender = sender
  newMessage.senderIcon = senderIcon
  newMessage.msg = msg
  newMessage.fromMe = fromMe
  table.insert(self._messages, newMessage)
  if newMessage.fromMe and (#self._messages == 1 or math.random() / 32767 < 0.5) then
    local replyMessage = {}
    replyMessage.sender = "miniui"
    replyMessage.senderIcon = "r1"
    replyMessage.fromMe = false
    local datalist = AssociateCtrl:parseText(newMessage.msg)
    if #datalist == 0 then
      replyMessage.msg = "Today is a good day. [:cool]"
    else
      local users = {
        "You are calling user "
      }
      for i, v in ipairs(datalist) do
        users[#users + 1] = string.format("'%s %d' ", v.name, v.uid)
      end
      replyMessage.msg = table.concat(users)
    end
    table.insert(self._messages, replyMessage)
  end
  while #self._messages > 100 do
    table.remove(self._messages, 1)
  end
  self._list:setNumItems(#self._messages)
  if isScrollBottom then
    self._list:getScrollPane():scrollBottom(true)
  end
end

function ChatScene:renderListItem(index, obj)
  index = index + 1
  local item = tolua.cast(obj, "miniui.GButton")
  local msg = self._messages[index]
  local tf = tolua.cast(item:getChild("msg"), "miniui.GRichTextField")
  tf:setText("")
  tf:setWidth(tf:getInitSize().width)
  local _, text = AssociateCtrl:parseText(msg.msg)
  text = EmojiParser:parseText(text)
  tf:setText(text)
  tf:setWidth(tf:getTextSize().width)
  item:setIcon("ui://Emoji/" + msg.senderIcon)
  if not msg.fromMe then
    local name = tolua.cast(item:getChild("name"), "miniui.GTextField")
    name:setText(msg.sender)
  end
end

function ChatScene:getListItemResource(index)
  index = index + 1
  local msg = self._messages[index]
  if msg.fromMe then
    return "ui://Emoji/chatRight"
  else
    return "ui://Emoji/chatLeft"
  end
end
