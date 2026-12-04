local SocialHallAutoGen = Class("SocialHallAutoGen", ClassList.MiniUICommonNodeClass)
local SocialHallCtrl, SocialHallModel, SocialHallView = GetInst("MiniUIManager"):GetMVC("SocialHallAutoGen")

function SocialHallAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SocialHallAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    if self.rootNode and param and tonumber(param.sortingOrder) then
      self.rootNode:setSortingOrder(tonumber(param.sortingOrder))
    end
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function SocialHallAutoGen:onShow()
  self.ctrl:Refresh()
end

function SocialHallAutoGen:onHide()
  setCanShowTips_PC(true)
  self.ctrl:Reset()
end

function SocialHallAutoGen:onRemove()
  setCanShowTips_PC(true)
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SocialHallAutoGen:onEscape()
  return self.ctrl:onEscape()
end

function SocialHallCtrl:RegisterUIEvents()
  local touchLocations = {
    pBegan = {x = 0, y = 0},
    pMove = {x = 0, y = 0},
    pEnd = {x = 0, y = 0},
    pSub = function(a, b)
      local subValue = {
        x = a.x - b.x,
        y = a.y - b.y
      }
      return subValue
    end,
    pReset = function(this)
      this.pBegan = {x = 0, y = 0}
      this.pMove = {x = 0, y = 0}
      this.pEnd = {x = 0, y = 0}
    end
  }
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.touchObj, UIEventType_TouchBegin, function(obj, context)
    local input = context:getInput()
    local touch_id = input:getTouchId()
    if touch_id ~= 0 then
      return
    end
    local touch = input:getTouch()
    touchLocations.pBegan = touch:getLocation()
    context:captureTouch()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.touchObj, UIEventType_TouchMove, function(obj, context)
    local input = context:getInput()
    local touch_id = input:getTouchId()
    if touch_id ~= 0 then
      return
    end
    local touch = input:getTouch()
    local cur_pos = touch:getLocation()
    local absOffset = touchLocations.pSub(cur_pos, touchLocations.pBegan)
    local delta = touch:getDelta()
    if math.abs(absOffset.x) > 10 or 10 < math.abs(absOffset.y) then
      local moveOffset = touchLocations.pSub(touchLocations.pMove, cur_pos)
      local pos = self.view.widgets.touchObj:getPosition()
      if self.view.MiniChatListOnMove then
        self.view:MiniChatListOnMove(pos.x + delta.x, pos.y - delta.y)
      end
    end
    touchLocations.pMove = cur_pos
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.touchObj, UIEventType_TouchEnd, function(obj, context)
    local input = context:getInput()
    local touch_id = input:getTouchId()
    if touch_id ~= 0 then
      return
    end
    local touch = input:getTouch()
    local cur_pos = touch:getLocation()
    local absOffset = touchLocations.pSub(cur_pos, touchLocations.pBegan)
    if math.abs(absOffset.x) < 10 and 10 > math.abs(absOffset.y) and self.ChatMiniChatListClick then
      self:ChatMiniChatListClick(obj, context)
    end
    touchLocations:pReset()
    local pos = self.view.widgets.touchObj:getPosition()
    GetInst("SocialHallDataMgr"):SetMiniChatLastPos(pos.x, pos.y)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.chatMiniChatList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MiniChatListItemRenderer then
      self:MiniChatListItemRenderer(comp, idx + 1, obj)
    end
  end)
  for i, v in ipairs(self.view.widgets.chatChannleBtns) do
    GetInst("MiniUIEventDispatcher"):addEventListener(v, UIEventType_Click, function(obj, context)
      if self.ChatChannleClick then
        self:ChatChannleClick(obj, context)
      end
    end)
  end
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.chatFriendList, "GList.itemRenderer", function(comp, idx, obj)
    if self.FriendListItemRenderer then
      self:FriendListItemRenderer(comp, idx + 1, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.chatFriendList, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    local list = tolua.cast(obj, "miniui.GList")
    local idx = list:getChildIndex(item)
    local luaIdx = list:childIndexToItemIndex(idx) + 1
    if self.ChatFriendListClickItem then
      self:ChatFriendListClickItem(luaIdx)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.chatChatList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ChatListItemRenderer then
      self:ChatListItemRenderer(comp, idx + 1, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.stateBtn, UIEventType_Click, function(obj, context)
    if self.StateBtnClick then
      self:StateBtnClick(obj, context)
    end
  end)
  for i, v in ipairs(self.view.widgets.topBtns) do
    GetInst("MiniUIEventDispatcher"):addEventListener(v, UIEventType_Click, function(obj, context)
      if self.TopBtnClickFuc then
        self:TopBtnClickFuc(i)
      end
    end)
  end
  for k, v in pairs(self.view.widgets.chatBottomBtns) do
    GetInst("MiniUIEventDispatcher"):addEventListener(v, UIEventType_Click, function(obj, context)
      if self.ChatBottomBtnClickFuc then
        self:ChatBottomBtnClickFuc(k, obj)
      end
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sendBtn, UIEventType_Click, function(obj, context)
    if self.ChatSendBtn then
      self:ChatSendBtn(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input, UIEventType_KeyReturn, function(obj, context)
    if self.OnEnterKeyPress then
      self:OnEnterKeyPress(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input, UIEventType_GainFocus, cc.handler(self, self.ChatInput_OnFocusGain))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input, UIEventType_LostFocus, cc.handler(self, self.ChatInput_OnFocusLost))
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getRoot(), UIEventType_KeyDown, function(obj, context)
    local keyCode = context:getDataValue()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialHall")
    if ctrl then
      ctrl:setRoomMsgByUpAndDown(keyCode)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.touchBack, UIEventType_Click, function(obj, context)
    if self.closeMaxBtn then
      self:closeMaxBtn(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ReportBtn, UIEventType_Click, function(obj, context)
    if self.OnClickReportBtn then
      self:OnClickReportBtn(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.allFriendList, "GList.itemRenderer", function(comp, idx, obj)
    if self.AllFriendListItemRenderer then
      self:AllFriendListItemRenderer(comp, idx + 1, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.allFriendList, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    local list = tolua.cast(obj, "miniui.GList")
    local idx = list:getChildIndex(item)
    local luaIdx = list:childIndexToItemIndex(idx) + 1
    if self.OnAddFriendToChatList then
      self:OnAddFriendToChatList(luaIdx)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.touchLayer, UIEventType_Click, function(obj, context)
    if self.view.SetAllFriendVisible then
      self.view:SetAllFriendVisible(false)
    end
  end)
end

function SocialHallCtrl:RigisterClickEvent(sender, event, call)
  if sender then
    sender = tolua.cast(sender, "miniui.GButton")
    event = event or UIEventType_Click
    local cData = sender:getCustomData() or {}
    if cData.eventKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(sender, cData.eventKey)
      cData.eventKey = nil
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, event, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
    cData.eventKey = key
    sender:setCustomData(cData)
  end
end

function SocialHallView:GetHandleNodes()
  self.widgets = {}
  self.widgets.chat = self.root:getChild("chat")
  self.widgets.miniTips = self.widgets.chat:getChild("tips")
  self.widgets.touchObj = self.widgets.chat:getChild("touchObj")
  self.widgets.chatMiniChatList = self.widgets.chat:getChild("miniChatList")
  self.widgets.chatChannleBtns = {}
  for i = 1, 4 do
    self.widgets.chatChannleBtns[i] = self.widgets.chat:getChild("channle" .. i)
  end
  self.widgets.touchBack = self.widgets.chat:getChild("touchBack")
  self.widgets.chatFriendList = self.widgets.chat:getChild("friendList")
  self.widgets.chatComp = self.widgets.chat:getChild("chatComp")
  self.widgets.chatChatList = self.widgets.chat:getChildByPath("chatComp.chatList")
  self.widgets.chatTitle = self.widgets.chat:getChildByPath("chatComp.title")
  self.widgets.ReportBtn = self.widgets.chat:getChildByPath("chatComp.ReportBtn")
  if isAbroadEvn() then
    self.widgets.ReportBtn:setVisible(false)
  end
  self.widgets.chatBottomBtns = {}
  self.widgets.chatBottomBtns.emojiBtn = self.widgets.chat:getChildByPath("chatComp.emojiBtn")
  self.widgets.chatBottomBtns.bubbleBtn = self.widgets.chat:getChildByPath("chatComp.bubbleBtn")
  self.widgets.chatBottomBtns.translteBtn = self.widgets.chat:getChildByPath("chatComp.translteBtn")
  self.widgets.chatBottomBtns.teamBtn = self.widgets.chat:getChildByPath("chatComp.teamBtn")
  self.widgets.sendBtn = self.widgets.chat:getChildByPath("chatComp.sendBtn")
  self.widgets.input = self.widgets.chat:getChildByPath("chatComp.input")
  self.widgets.allFriendWidget = self.widgets.chat:getChild("allFriendList")
  self.widgets.allFriendList = self.widgets.chat:getChildByPath("allFriendList.friendList")
  self.widgets.touchLayer = self.widgets.chat:getChildByPath("allFriendList.touchLayer")
  self.widgets.noFriendLoader = self.widgets.chat:getChild("noFriend")
  self.widgets.stateBtn = self.root:getChild("stateBtn")
  self.widgets.topBtns = {}
  for i = 1, 4 do
    self.widgets.topBtns[i] = self.root:getChild("top" .. i)
  end
  self.widgets.showType_ctr = self.widgets.chat:getController("showType")
  self.widgets.channles_ctr = self.widgets.chat:getController("channles")
  self.widgets.listType_ctr = self.widgets.chat:getController("listType")
  self.widgets.miniTips_ctr = self.widgets.chat:getController("miniTips")
  self.widgets.noChat_ctr = self.widgets.chat:getController("noChat")
  self.widgets.edgeObj = self.widgets.chat:getChild("alig")
  self.widgets.headPool = GComponent:create()
  self.widgets.headPool:setName("__headPool")
  self.widgets.headPool:setVisible(false)
  self.root:addChild(self.widgets.headPool)
end
