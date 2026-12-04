local FDemoView = require("miniui.fui.test.FDemoView")
local FChatView = ClassFUI("FChatView", FDemoView)

local function rand_0_1()
  return math.random(1, 100) / 100
end

local Message = ClassFUI("Message")

function Message:ctor()
  self.sender = nil
  self.senderIcon = nil
  self.msg = nil
  self.fromMe = nil
end

local function onTag_Emoji(tagName, endLua, attr)
  cclog("onTag_Emoji", tagName, endLua, attr)
  local str = tagName:sub(2, #tagName)
  str = string.lower(str)
  local replacement = string.format("<img src='ui://Emoji/%s'/>", str)
  return replacement
end

function FChatView:ctor()
  self._groot = GRoot:getInstance()
  cclog("FChatView create")
  self._messages = {}
  self.ubbparser = UBBParserLua:new()
  print(">self.ubbparser", tolua.type(self.ubbparser))
  local tags = {
    "88",
    "am",
    "bs",
    "bz",
    "ch",
    "cool",
    "dhq",
    "dn",
    "fd",
    "gz",
    "han",
    "hx",
    "hxiao",
    "hxiu"
  }
  for index, value in ipairs(tags) do
    self.ubbparser:setTagParser(":" .. value, onTag_Emoji)
  end
end

function FChatView:continueInit()
  UIPackage:addPackage("FairyGuiRes/UI/Emoji")
  UIConfig.verticalScrollBar = ""
  self._view = UIPackage:createObject("Emoji", "Main")
  self._groot:addChild(self._view)
  self._list = self._view:getChild("list")
  self._list:setVirtual()
  self._list.itemProvider = cc.handler(self, self.getListItemResource)
  self._list.itemRenderer = cc.handler(self, self.renderListItem)
  self._input = self._view:getChild("input")
  self._input:addEventListener(UIEventType_Submit, cc.handler(self, self.onSubmit))
  self._view:getChild("btnSend"):addClickListener(cc.handler(self, self.onClickSendBtn))
  self._view:getChild("btnEmoji"):addClickListener(cc.handler(self, self.onClickEmojiBtn))
  self._emojiSelectUI = UIPackage:createObject("Emoji", "EmojiSelectUI")
  self._emojiSelectUI:retain()
  self._emojiSelectUI:getChild("list"):addEventListener(UIEventType_ClickItem, cc.handler(self, self.onClickEmoji))
end

function FChatView:onClickSendBtn(context)
  local msg = self._input:getText()
  if #msg <= 0 then
    return
  end
  self:addMsg("Rainbow", "r0", msg, true)
  self._input:setText("")
end

function FChatView:onClickEmojiBtn(context)
  self._groot:showPopup(self._emojiSelectUI, context:getSender(), UP_PopupDirection)
end

function FChatView:onClickEmoji(context)
  local item = context:getData()
  cclog("self._input:getText()", self._input:getText())
  cclog("item", item, tolua.type(item))
  local text = tolua.cast(item, "miniui.GTextField"):getText()
  cclog("item:getText()", text)
  self._input:setText(self._input:getText() .. "[:" .. text .. "]")
end

function FChatView:onSubmit(context)
  self:onClickSendBtn()
end

function FChatView:renderListItem(index, obj)
  index = index + 1
  cclog("renderListItem: index", index)
  local item = obj
  local msg = self._messages[index]
  cclog("msg", msg)
  if not msg.fromMe then
    item:getChild("name"):setText(msg.sender)
  end
  item:setIcon("ui://Emoji/" .. msg.senderIcon)
  local tf = item:getChild("msg")
  tf:setText("")
  tf:setWidth(tf.initSize.width)
  tf:setText(self.ubbparser:parse(msg.msg))
  tf:setWidth(tf:getTextSize().width)
end

function FChatView:getListItemResource(index)
  index = index + 1
  local msg = self._messages[index]
  if msg.fromMe then
    return "ui://Emoji/chatRight"
  else
    return "ui://Emoji/chatLeft"
  end
end

function FChatView:addMsg(sender, senderIcon, msg, fromMe)
  local isScrollBottom = self._list:getScrollPane():isBottomMost()
  local newMessage = Message:new()
  newMessage.sender = sender
  newMessage.senderIcon = senderIcon
  newMessage.msg = msg
  newMessage.fromMe = fromMe
  table.insert(self._messages, newMessage)
  if newMessage.fromMe and (#self._messages == 1 or rand_0_1() < 0.5) then
    local replyMessage = Message:new()
    replyMessage.sender = "FairyGUI"
    replyMessage.senderIcon = "r1"
    replyMessage.msg = "Today is a good day. [:cool]"
    replyMessage.fromMe = false
    table.insert(self._messages, replyMessage)
  end
  self._list:setNumItems(#self._messages)
  if isScrollBottom then
    self._list:getScrollPane():scrollBottom(true)
  end
end

return FChatView
