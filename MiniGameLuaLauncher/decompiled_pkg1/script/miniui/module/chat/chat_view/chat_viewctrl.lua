local chat_viewCtrl = Class("chat_viewCtrl", ClassList.UIBaseCtrl)

function chat_viewCtrl:Create(param)
  return ClassList.chat_viewCtrl.new(param)
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function chat_viewCtrl:Init(param)
  self.super:Init(param)
  self.schedulerKey = nil
  self.schedulerHideKey = nil
  self.schedulerUpdateKey = nil
  self.schedulerVoiceKey = nil
  self.ndelayCloseTime = 15
  self.nLongestVoiceTime = 8
  self.nFadeOutTime = 3
  self.nEditBoxMaxLen = 40
  self._roomChatMessages = {}
  self._friendMessages = {}
  self._friendUin = -1
  self.MaxMessages = 100
  self.eventHandlers = {}
  self.newRoomMsgNum = 0
  self.t_newFriendMsgNum = {}
  self.chatMsgNum = 0
  self.isInitiativeClosed = false
  self.isViewHide = false
  self.selectChatType = 1
  self.define.chatType = {
    roomChat = 1,
    friendList = 2,
    friendChat = 3
  }
  self.define.roomMsgType = {
    normal = 0,
    roomTips = 1,
    systemTips = 2
  }
  self.define.MAX_SPEECH_RECOGNIZE_TICK = 8
  self.lastPos = {x = 0, y = 0}
end

function chat_viewCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:InitUpdate()
  self.view.widgets.contentRoom_chatList:setVirtual()
  self.view.widgets.contentFriend_list:setVirtual()
  self.view.widgets.contentFriend_chatList:setVirtual()
  self:RegisterEvent(g_ChatConfig.EVENT.CHAT_MODULE_ON_RECEIVE_FRIEND_MSG, handler(self, self.OnReceiveFriendMsg))
  self:RegisterEvent(g_ChatConfig.EVENT.CHAT_MODULE_ON_RECEIVE_ROOM_MSG, handler(self, self.OnReceiveRoomMsg))
  self:RegisterEvent(g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_COMPLETED, handler(self, self.OnSpeechRecognizeCompleted))
  if not getkv("chatViewGuideStepOne") then
    self.view.widgets.layout_guide:setVisible(true)
  end
end

function chat_viewCtrl:Refresh()
  self.super:Refresh()
  local needHide = self:IsChatViewNeedHide()
  if needHide then
    GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
    return
  end
  self:SetViewDelayClose()
  self.isViewHide = false
  self.view.widgets.content:setTouchable(true)
  self.view.widgets.content:setAlpha(1)
  local msgSum = self:CalculateFriendMsgNum()
  self.view:UpdateFriendNewMsgTips(msgSum)
  if self.selectChatType == self.define.chatType.roomChat then
    self:isRoomChatListScrollEnd(true)
    standReportEvent("1014", "CHAT_NEWS_BOX", "RoomChatPublicScreen", "view")
  elseif self.selectChatType == self.define.chatType.friendChat then
    self.view:UpdateAchieveNewMsgTips(self.t_newFriendMsgNum[self._friendUin])
    standReportEvent("1014", "CHAT_NEWS_BOX", "FriendsChatPublicScreen", "view")
  end
  self.view:UpdateChatMsgNum(0)
  local notSelRoomList = self.selectChatType ~= self.define.chatType.roomChat
  self.view.widgets.content:getController("c2"):setSelectedIndex(0)
  self.view:ChangeFastChatVisivle(self.selectChatType == self.define.chatType.roomChat)
  standReportEvent("1014", "CHAT_NEWS_BOX", "-", "view")
end

function chat_viewCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
  self.schedulerKey = nil
  if self.schedulerHideKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerHideKey)
  end
  self.schedulerHideKey = nil
  self:Btn_voiceCancelClick(true)
  self.isViewHide = true
  self.view.widgets.edit_box:setFocus(false)
  self.view.widgets.friendChetEdit_box:setFocus(false)
  if GetInst("MiniUIManager"):IsShown("emoji_SelectViewAutoGen") then
    GetInst("MiniUIManager"):CloseUI("emoji_SelectViewAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("shortcut_SelectViewAutoGen") then
    GetInst("MiniUIManager"):CloseUI("shortcut_SelectViewAutoGen")
  end
  if not getkv("chatViewGuideStepTwo") then
    getglobal("ChatViewGuide"):Show()
  end
  self.view:UpdateChatMsgNum(self.chatMsgNum)
end

function chat_viewCtrl:UnregSchedulerVoiceKey()
  self.nLongestVoiceTime = 8
  if self.schedulerVoiceKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerVoiceKey)
  end
  self.schedulerVoiceKey = nil
end

function chat_viewCtrl:Remove()
  self:UnRegisterAllEvent()
  if self.schedulerUpdateKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerUpdateKey)
  end
  self.schedulerUpdateKey = nil
end

function chat_viewCtrl:RegisterEvent(eventname, callfunc)
  SandboxLua.eventDispatcher:CreateEvent(nil, eventname)
  self.eventHandlers[eventname] = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventname, callfunc)
end

function chat_viewCtrl:UnRegisterAllEvent()
  for eventname, eventHandler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventname, eventHandler)
  end
end

function chat_viewCtrl:FGUIHandleEvent(eventName)
end

function chat_viewCtrl:ContentBtn_closeClick()
  self.isInitiativeClosed = true
  self:HideChatView()
  standReportEvent("1014", "CHAT_NEWS_BOX", "CloseChatNewsBox", "click")
  self:Btn_voiceCancelClick()
end

function chat_viewCtrl:InitUpdate()
  self.schedulerUpdateKey = GetInst("MiniUIScheduler"):regGloabel(function()
    if self.isViewHide or self._friendUin <= 0 then
      return
    end
    self.view:UpdateNotSendBtn()
    if NeedUpdateChatMessages then
      self.view.widgets.contentFriend_chatList:refreshVirtualList()
    end
  end, 0.5, nil, 0, false)
end

function chat_viewCtrl:SetViewDelayClose()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self.isInitiativeClosed = false
    self:HideChatView()
  end, 0, 0, self.ndelayCloseTime, false)
end

function chat_viewCtrl:HideChatView()
  if not self.isInitiativeClosed then
    self.view.widgets.content:setTouchable(false)
    GTween:to(1, 0, self.nFadeOutTime):setTarget(self.view.widgets.content, Alpha_TweenPropType):setRepeat(0)
    if self.schedulerHideKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerHideKey)
    end
    self.schedulerHideKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
      GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
    end, 0, 0, self.nFadeOutTime, false)
  else
    GetInst("MiniUIManager"):HideUI("chat_viewAutoGen")
  end
end

function chat_viewCtrl:ContentRollOver()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
end

function chat_viewCtrl:ContentRollOut()
  self:SetViewDelayClose()
end

function chat_viewCtrl:OnReceiveFriendMsg(context)
  local param = context:GetParamData()
  local content = param.content
  local uin = param.uin
  local time = param.time
  if uin ~= AccountManager:getUin() then
    self.t_newFriendMsgNum[uin] = (self.t_newFriendMsgNum[uin] or 0) + 1
    if uin ~= self._friendUin or self.isViewHide then
      self:CalculateRightMsgNum()
      if self.isViewHide then
        self.view:UpdateChatMsgNum(self.chatMsgNum)
      end
    end
  end
  self.view.widgets.contentFriend_list:refreshVirtualList()
  if 0 >= self._friendUin or uin ~= AccountManager:getUin() and self._friendUin ~= uin then
    return
  end
  if uin == AccountManager:getUin() then
    self._friendMessages = friendservice.chatMessages[self._friendUin]
  else
    self._friendMessages = friendservice.chatMessages[uin]
  end
  while #self._friendMessages >= self.MaxMessages do
    table.remove(self._friendMessages, 1)
  end
  self:UpdateFriendChatMessages()
end

function chat_viewCtrl:OnReceiveRoomMsg(context)
  local param = context:GetParamData()
  local t_translate = param.jsonTranslate and JSON:decode(param.jsonTranslate) or {}
  local chattype = param.chattype
  local speaker = param.speaker
  local content = param.content
  local sp_uin = param.sp_uin
  local doNotFilter = param.doNotFilter
  local extend = param.extend
  if chattype == self.define.chatType.friendChat then
    return
  end
  print("chat_viewCtrl:onReceiveRoomMsg", t_translate, chattype, speaker, content, sp_uin, doNotFilter)
  self:addMsg(t_translate, chattype, speaker, content, sp_uin, doNotFilter, extend)
  if not self.isInitiativeClosed and self.isViewHide then
    GetInst("MiniUIManager"):ShowUI("chat_viewAutoGen")
  end
  return MNSandbox.SandboxResult(nil, true)
end

function chat_viewCtrl:OnSpeechRecognizeCompleted(context)
  local param = context:GetParamData()
  local content = param.content
  local szPlayerMsg = ""
  local strlen, bdef = getStringLength(content, self.nEditBoxMaxLen * 3)
  if bdef then
    szPlayerMsg = string.sub(content, 1, strlen)
  else
    szPlayerMsg = content
  end
  if self.selectChatType == self.define.chatType.friendChat then
    self.view.widgets.friendChetEdit_box:setText(szPlayerMsg)
  else
    self.view.widgets.edit_box:setText(szPlayerMsg)
    self.view:ChangeFastChatVisivle(true)
  end
end

function chat_viewCtrl:UpdateEditBoxStatus(isOnFocus)
  if self.selectChatType == self.define.chatType.roomChat then
    self.view.widgets.edit_box:setFocus(isOnFocus)
  elseif self.selectChatType == self.define.chatType.friendChat then
    self.view.widgets.friendChetEdit_box:setFocus(isOnFocus)
  end
end

function chat_viewCtrl:ContentBtn_roomClick()
  self.selectChatType = self.define.chatType.roomChat
  self.view.widgets.content:getController("c1"):setSelectedIndex(0)
  self.view.widgets.content:getController("c2"):setSelectedIndex(0)
  self.view:ChangeFastChatVisivle(true)
  self:isRoomChatListScrollEnd(true)
  self._friendUin = -1
  standReportEvent("1014", "CHAT_NEWS_BOX", "RoomTap", "click")
  standReportEvent("1014", "CHAT_NEWS_BOX", "RoomChatPublicScreen", "view")
  self:Btn_voiceCancelClick()
end

function chat_viewCtrl:ContentBtn_frientClick()
  self.selectChatType = self.define.chatType.friendList
  self.view.widgets.content:getController("c1"):setSelectedIndex(1)
  self._friendUin = -1
  self:RefreshFriendData()
  standReportEvent("1014", "CHAT_NEWS_BOX", "FriendsTap", "click")
  self:Btn_voiceCancelClick()
end

function chat_viewCtrl:Btn_returnFiendClick()
  self:ContentBtn_frientClick()
end

function chat_viewCtrl:RefreshFriendData()
  local friendlist = GetFriendList()
  self.model:ClearTblFriends()
  table.sort(friendlist, MyFriendListSorter)
  for key, value in pairs(friendlist or {}) do
    if value.uin ~= 1000 then
      table.insert(self.model:GetTblFriends(), value)
    end
  end
  self.view.widgets.contentFriend_list:setNumItems(#self.model:GetTblFriends())
end

function chat_viewCtrl:contentBtn_moveTouchBegin(obj, context)
  if context.getInput then
    local evt = context:getInput()
    context:captureTouch()
    if evt and evt.getPosition then
      self.lastPos = evt:getPosition()
    end
  end
  setkv("chatViewGuideStepOne", 1)
  self.view.widgets.layout_guide:setVisible(false)
end

function chat_viewCtrl:contentBtn_moveTouchEnd(obj, context)
  standReportEvent("1014", "CHAT_NEWS_BOX", "Drag", "click")
end

function chat_viewCtrl:OnTouchMove(obj, context)
  if context and context.getInput then
    local evt = context:getInput()
    if evt and evt.getPosition then
      local pos = evt:getPosition()
      if self.lastPos and next(self.lastPos) ~= nil then
        local y = self.view.widgets.content:getPosition().y - self.lastPos.y + pos.y
        local x = self.view.widgets.content:getPosition().x - self.lastPos.x + pos.x
        local moveSpace = 25
        local miny = 0
        local minx = moveSpace
        if y < miny then
          y = miny
        end
        if x < minx then
          x = minx
        end
        local maxy = GetScreenHeight() - (self.view.widgets.content:getHeight() + moveSpace or 0)
        local maxx = GetScreenWidth() - (self.view.widgets.content:getWidth() - moveSpace or 0)
        if y > maxy then
          y = maxy
        end
        if x > maxx then
          x = maxx
        end
        self.view.widgets.content:setPosition(x, y)
      end
      self.lastPos = evt:getPosition()
    end
  end
end

function chat_viewCtrl:onEditBoxTextChange()
  self.view:ChangeFastChatVisivle(true)
  self.view:SetEditBoxMaxLen(self.view.widgets.edit_box)
end

function chat_viewCtrl:onFriendChatEditBoxTextChange()
  self.view:SetEditBoxMaxLen(self.view.widgets.friendChetEdit_box)
end

function chat_viewCtrl:ContentBtn_sendClick(sendText, bNotClear)
  if self._friendUin > 0 then
    local szPlayerMsg = sendText or self.view.widgets.friendChetEdit_box:getText()
    if GetInst("CreditScoreService"):CheckLimitAction(2) then
      return
    end
    if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.FRIEND_CHAR, handler(self, self.ContentBtn_sendClick)) then
      return
    end
    if not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.FRIEND_CHAT_MSG) then
      return
    end
    if CheckFilterString(szPlayerMsg) then
      self.view.widgets.friendChetEdit_box:setText("")
      return
    end
    if string_trim(szPlayerMsg) == "" or self._friendUin <= 1000 then
      return
    end
    GetInst("ChatHelper"):SendFriendMsg(self._friendUin, szPlayerMsg)
    if not bNotClear then
      self.view.widgets.friendChetEdit_box:setText("")
    end
    standReportEvent("1003", "CHAT_INPUT_BOX", "SendMSG", "click")
  else
    sendText = StructureInterRoomSendText(sendText)
    local szPlayerMsg = sendText or self.view.widgets.edit_box:getText()
    if GetInst("CreditScoreService") and GetInst("CreditScoreService"):CheckLimitAction(2) then
      return
    end
    if szPlayerMsg == nil or type(szPlayerMsg) ~= "string" or #szPlayerMsg <= 0 then
      return
    end
    if CurMainPlayer and CurMainPlayer.onInputContent then
      CurMainPlayer:onInputContent(szPlayerMsg)
    end
    local content = ReplaceFilterString(szPlayerMsg)
    SpamPreventionPresenter:requestSendChat(content, "NewInputContent")
    if not bNotClear then
      self.view.widgets.edit_box:setText("")
    end
    self.view:ChangeFastChatVisivle(true)
  end
end

function chat_viewCtrl:ContentBtn_emojiClick(obj, context)
  local x = self.view.widgets.content:getX() + self.view.widgets.contentBtn_emoji:getX() + 10
  local y = self.view.widgets.content:getY()
  GetInst("MiniUIManager"):OpenUI("emoji_SelectView", "miniui/miniworld/Chat", "emoji_SelectViewAutoGen", {
    postion = {x = x, y = y},
    callback = function(emoji, idx, content)
      self:onClickEmoji(emoji, idx, content)
    end
  })
  standReportEvent("1014", "CHAT_NEWS_BOX", "EmoticonButton", "click")
end

function chat_viewCtrl:onClickEmoji(emojisInfo, selectPage, content)
  local info = emojisInfo
  if info.autoSend then
    self:ContentBtn_sendClick(content, true)
    local playernum = ClientCurGame and ClientCurGame:getNumPlayerBriefInfo() or 1
    FriendMgr:ReportInterStandData(emojisInfo, 1, playernum)
  elseif self.selectChatType == self.define.chatType.friendChat then
    self.view.widgets.friendChetEdit_box:setText(string.format("%s%s", self.view.widgets.friendChetEdit_box:getText(), content))
  else
    self.view.widgets.edit_box:setText(string.format("%s%s", self.view.widgets.edit_box:getText(), content))
  end
  GetInst("MiniUIManager"):CloseUI("emoji_SelectViewAutoGen")
  self.view:ChangeFastChatVisivle(self.selectChatType == self.define.chatType.roomChat)
  local chatType = self.selectChatType == self.define.chatType.roomChat and 1 or 2
  if selectPage == 1 then
    standReportEvent("1014", "CHAT_NEWS_BOX", "OrdinaryExpression", "click", {
      standby1 = info.code,
      standby2 = chatType
    })
  elseif selectPage == 2 then
    standReportEvent("1014", "CHAT_NEWS_BOX", "VipEmoticons", "click", {
      standby1 = info.code,
      standby2 = chatType
    })
  elseif selectPage == 3 then
    standReportEvent("1014", "CHAT_NEWS_BOX", "DynamicEmoticons", "click", {
      standby1 = info.code,
      standby2 = chatType
    })
  end
end

function chat_viewCtrl:ContentBtn_fastClick(obj, context)
  local x = self.view.widgets.content:getX() + self.view.widgets.content:getWidth() + 10
  local y = self.view.widgets.content:getY()
  GetInst("MiniUIManager"):OpenUI("shortcut_SelectView", "miniui/miniworld/Chat", "shortcut_SelectViewAutoGen", {
    postion = {x = x, y = y},
    callback = function(idx)
      self:onClickShortCut(idx)
    end
  })
  standReportEvent("1014", "CHAT_NEWS_BOX", "ShortcutButton", "click")
end

function chat_viewCtrl:onClickShortCut(curIndex)
  local key = "&"
  local text = key .. curIndex
  SpamPreventionPresenter:requestSendChat(text)
  standReportEvent("1014", "CHAT_NEWS_BOX", "ShortcutList", "click")
end

function chat_viewCtrl:Btn_voiceClick(obj, context)
  if GetClientInfo():isPC() or GetClientInfo():isApple() then
    ShowGameTips(GetS(3479))
    return
  end
  self.view.widgets.content:getController("c2"):setSelectedIndex(1)
  GetInst("ChatHelper"):OpenSpeechRecognize()
  self:UnregSchedulerVoiceKey()
  self.view.widgets.txt_recording:setText(GetS(8000028, self.nLongestVoiceTime))
  self.schedulerVoiceKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self.nLongestVoiceTime = self.nLongestVoiceTime - 1
    self.view.widgets.txt_recording:setText(GetS(8000028, self.nLongestVoiceTime))
    if self.nLongestVoiceTime <= 0 then
      self:Btn_btn_voiceOverClick()
      self.nLongestVoiceTime = 8
    end
  end, 1, nil, 0, false)
  standReportEvent("1014", "CHAT_NEWS_BOX", "CancelButton", "view")
  standReportEvent("1014", "CHAT_NEWS_BOX", "StopRecorder ", "view")
  standReportEvent("1014", "CHAT_NEWS_BOX", "SpeechToText", "click")
end

function chat_viewCtrl:Btn_voiceCancelClick(notReport)
  self.view.widgets.content:getController("c2"):setSelectedIndex(0)
  GetInst("ChatHelper"):CancelSpeechRecognize()
  self:UnregSchedulerVoiceKey()
  if not notReport then
    standReportEvent("1014", "CHAT_NEWS_BOX", "CancelButton", "click")
  end
end

function chat_viewCtrl:Btn_btn_voiceOverClick(obj, context)
  if self.define.MAX_SPEECH_RECOGNIZE_TICK - self.nLongestVoiceTime == 0 then
    self:Btn_voiceCancelClick(true)
    ShowGameTips(GetS(8000030))
    return
  end
  self.view.widgets.content:getController("c2"):setSelectedIndex(0)
  GetInst("ChatHelper"):StopSpeechRecognize()
  standReportEvent("1014", "CHAT_NEWS_BOX", "StopRecorder", "click", {
    standby1 = self.nLongestVoiceTime
  })
  self:UnregSchedulerVoiceKey()
end

function chat_viewCtrl:Btn_jumpToListEnd()
  if self.selectChatType == self.define.chatType.roomChat then
    self.view.widgets.contentRoom_chatList:getScrollPane():scrollBottom(true)
  elseif self.selectChatType == self.define.chatType.friendChat then
    self.view.widgets.contentFriend_chatList:getScrollPane():scrollBottom(true)
  end
end

function chat_viewCtrl:addMsg(t_translate, chattype, speaker, content, sp_uin, doNotFilter, extend)
  local isScrollBottom = self.view.widgets.contentRoom_chatList:getScrollPane():isBottomMost()
  local newMessage = {}
  newMessage.t_translate = t_translate
  newMessage.chattype = chattype
  newMessage.speaker = speaker
  newMessage.content = TransferStrToEmoji(content)
  newMessage.sp_uin = sp_uin
  newMessage.doNotFilter = doNotFilter
  newMessage.time = getServerTime()
  newMessage.extend = extend
  table.insert(self._roomChatMessages, newMessage)
  while #self._roomChatMessages > self.MaxMessages do
    table.remove(self._roomChatMessages, 1)
  end
  self.view.widgets.contentRoom_chatList:setNumItems(#self._roomChatMessages)
  if isScrollBottom or sp_uin == AccountManager:getUin() then
    self.view.widgets.contentRoom_chatList:getScrollPane():scrollBottom(true)
  end
  local isSelRoomList = self.selectChatType == self.define.chatType.roomChat
  if (not (isScrollBottom and isSelRoomList) or self.isViewHide) and (sp_uin ~= AccountManager:getUin() or chattype == self.define.roomMsgType.roomTips) then
    self.newRoomMsgNum = self.newRoomMsgNum + 1
  else
    self.newRoomMsgNum = 0
  end
  self:CalculateRightMsgNum()
  if self.isViewHide then
    self.view:UpdateChatMsgNum(self.chatMsgNum)
  end
  if isSelRoomList then
    self.view:UpdateAchieveNewMsgTips(self.newRoomMsgNum)
  else
    self.view:UpdateRoomNewMsgTips(self.newRoomMsgNum)
  end
end

function chat_viewCtrl:ContentRoom_chatListItemRenderer(comp, index, obj)
  index = index + 1
  local msg = self._roomChatMessages[index]
  self.view:ContentRoom_chatListItemRenderer(obj, msg, index)
  local item = tolua.cast(obj, "miniui.GComponent")
  local msgClick = item:getChild("msg")
  self:RemoveListener(msgClick)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(msgClick, UIEventType_ClickLink, function(obj, context)
    ChatContentFrame_OnClick(msg.speaker)
  end)
  msgClick:setCustomData({
    eventKey = tonumber(key)
  })
  if index == #self._roomChatMessages then
    self:isRoomChatListScrollEnd(true)
  end
end

function chat_viewCtrl:isRoomChatListScrollEnd(isActive)
  local isScrollBottom = self.view.widgets.contentRoom_chatList:getScrollPane():isBottomMost()
  local isSelRoomList = self.selectChatType == self.define.chatType.roomChat
  if isScrollBottom and isSelRoomList then
    self.newRoomMsgNum = 0
    self:CalculateRightMsgNum()
  end
  self.view:UpdateAchieveNewMsgTips(self.newRoomMsgNum)
  self.view:UpdateRoomNewMsgTips(self.newRoomMsgNum)
  if not isActive then
    standReportEvent("1014", "CHAT_NEWS_BOX", "RoomChatPublicScreen", "click")
  end
end

function chat_viewCtrl:ContentFriend_listItemRenderer(comp, index, obj)
  threadpool:work(function()
    index = index + 1
    local t_friendData = self.model:GetTblFriends()
    local fridData = t_friendData[index]
    if fridData and fridData.needpull and fridData.needpull < 3 and not fridData.headframe then
      fridData.needpull = fridData.needpull + 1
      local code, ret = BuddyManager:query_friend_info(fridData.uin)
      if code == ErrorCode.OK then
        OnFriendInfo(ret)
      end
    end
    local node = tolua.cast(self.view.root, "miniui.GObject")
    if not node or not self.view.root then
      return
    end
    self.view:ContentFriend_listItemRenderer(obj, fridData, self.t_newFriendMsgNum)
  end)
end

function chat_viewCtrl:ContentFriend_listClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local contentFriend_list = self.view.widgets.contentFriend_list
  local gird_index = contentFriend_list:getChildIndex(item) + 1
  local itemIndex = contentFriend_list:childIndexToItemIndex(gird_index) or 1
  local t_friendData = self.model:GetTblFriends()
  self.view.widgets.content:getController("c1"):setSelectedIndex(2)
  self.selectChatType = self.define.chatType.friendChat
  self.view.widgets.content:getController("c2"):setSelectedIndex(0)
  self._friendMessages = {}
  self._friendUin = t_friendData[itemIndex].uin
  threadpool:work(function()
    ReqChatMessages(self._friendUin)
    local node = tolua.cast(self.view.root, "miniui.GObject")
    if not node or not self.view.root then
      return
    end
    self._friendMessages = friendservice.chatMessages[self._friendUin]
    self.view.widgets.contentFriend_chatList:setNumItems(#self._friendMessages)
    self.view.widgets.contentFriend_chatList:scrollToView(#self._friendMessages - 1, false)
    local friendData = GetFriendDataByUin(self._friendUin)
    local MiniNickname = ReplaceFilterString(friendData.name) or ""
    self.view.widgets.txt_friendName:setText(MiniNickname)
    self.t_newFriendMsgNum[self._friendUin] = 0
    self.view.widgets.contentFriend_list:refreshVirtualList()
    local msgSum = self:CalculateFriendMsgNum()
    self:CalculateRightMsgNum()
    self.view:UpdateFriendNewMsgTips(msgSum)
    self.view:ChangeFastChatVisivle(false)
  end)
  standReportEvent("1014", "CHAT_NEWS_BOX", "FriendsChatPublicScreen", "view")
end

function chat_viewCtrl:UpdateFriendChatMessages()
  if not self._friendMessages or next(self._friendMessages) == nil then
    return
  end
  local node = tolua.cast(self.view.root, "miniui.GObject")
  if not node or not self.view.root then
    return
  end
  local isScrollBottom = self.view.widgets.contentFriend_chatList:getScrollPane():isBottomMost()
  self.view.widgets.contentFriend_chatList:setNumItems(#self._friendMessages)
  if isScrollBottom then
    self.view.widgets.contentFriend_chatList:getScrollPane():scrollBottom(isScrollBottom)
    self.t_newFriendMsgNum[self._friendUin] = 0
    self:CalculateRightMsgNum()
  end
  self.view:UpdateAchieveNewMsgTips(self.t_newFriendMsgNum[self._friendUin])
end

function chat_viewCtrl:friendChatListScrollEnd()
  local isScrollBottom = self.view.widgets.contentFriend_chatList:getScrollPane():isBottomMost()
  if isScrollBottom then
    self.t_newFriendMsgNum[self._friendUin] = 0
    self.view:UpdateAchieveNewMsgTips(self.t_newFriendMsgNum[self._friendUin])
    local msgSum = self:CalculateFriendMsgNum()
    self.view:UpdateFriendNewMsgTips(msgSum)
    self:CalculateRightMsgNum()
  end
  standReportEvent("1014", "CHAT_NEWS_BOX", "FriendsChatPublicScreen", "click")
end

function chat_viewCtrl:ContentFriend_chatListItemRenderer(comp, index, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  if not self._friendMessages[index] then
    return
  end
  self.view:ContentFriend_chatListItemRenderer(obj, self._friendMessages[index])
  if index == #self._friendMessages then
    self:friendChatListScrollEnd()
  end
  local btn_jump = item:getChild("btn_jump")
  self:RemoveListener(btn_jump)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_jump, UIEventType_Click, function(obj, context)
    self:ChatMsgShareFrameGotoBtn_OnClick(self._friendMessages[index])
  end)
  btn_jump:setCustomData({
    eventKey = tonumber(key)
  })
  local msg = item:getChild("msg")
  local btn_report = item:getChild("btn_report")
  local btn_copy = item:getChild("btn_copy")
  local btn_notSend = item:getChild("btn_notSend")
  self:RemoveListener(msg)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(msg, UIEventType_Click, function(obj, context)
    self.view:UpdateCopyAndReportBtn(index, self._friendMessages[index])
  end)
  msg:setCustomData({
    eventKey = tonumber(key)
  })
  self:RemoveListener(btn_report)
  local msgData = self._friendMessages[index]
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_report, UIEventType_Click, function(obj, context)
    local chatTime = msgData.time or os.time()
    local firstMsgIndex = math.max(#self._friendMessages - self.MaxMessages + 1, 1)
    local content = MessageTextReportGetContent(self._friendMessages, index, firstMsgIndex)
    local t_extend = self:GetMsgExtend(msgData)
    if t_extend then
      local titleStr = GetS(10517) .. "#c1ec832" .. t_extend.nickname
      GetInst("UIManager"):Open("CloudServerReportingSys", {
        tid = 113,
        opUin = msgData.uin,
        nickname = t_extend.nickname,
        chatType = 1,
        content = content,
        chatTime = chatTime,
        title = titleStr,
        exitCleaning = true
      })
    elseif get_game_env() == 1 then
      error("debug message : no extend_data configed")
    end
    self.view:UpdateCopyAndReportBtn(index, self._friendMessages[index])
  end)
  btn_report:setCustomData({
    eventKey = tonumber(key)
  })
  self:RemoveListener(btn_copy)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_copy, UIEventType_Click, function(obj, context)
    GetClientInfo():clickCopy(self._friendMessages[index].text)
    ShowGameTips(GetS(739), 3)
    self.view:UpdateCopyAndReportBtn(index, self._friendMessages[index])
  end)
  btn_copy:setCustomData({
    eventKey = tonumber(key)
  })
  self:RemoveListener(btn_notSend)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_notSend, UIEventType_Click, function(obj, context)
    self:SelfChatMessageNotSend_OnClick(index)
  end)
  btn_notSend:setCustomData({
    eventKey = tonumber(key)
  })
end

function chat_viewCtrl:SelfChatMessageNotSend_OnClick(index)
  local msgData = self._friendMessages[index]
  if msgData == nil or next(msgData) == nil then
    return
  end
  table.remove(self._friendMessages, index)
  self.view.widgets.contentFriend_chatList:refreshVirtualList()
  ReqSendChatMessage(msgData.src_uin, msgData.des_uin, msgData.text, msgData.show_type)
end

function chat_viewCtrl:ChatMsgShareFrameGotoBtn_OnClick(msgData)
  local t_share_data = _G.t_share_data
  local t_extend = self:GetMsgExtend(msgData)
  if not t_extend then
    return
  end
  local shareType = t_extend.shareType
  local usingNewVersion = self.view:CheckMsgFromNewVersion(msgData)
  if usingNewVersion and msgData.uin ~= AccountManager:getUin() then
    self:ChatMsgNewVersionClick(msgData)
    return
  end
  if shareType == t_share_data.ShareType.URL then
    local szUrl = t_extend.url
    if szUrl and string.len(szUrl) > 0 then
      open_http_link(szUrl)
    else
      ShowGameTips(GetS(4037), 3)
    end
  elseif shareType == t_share_data.ShareType.SKIN or shareType == t_share_data.ShareType.CHAMELEON then
    local nSkinId = t_extend.skinId
    if not nSkinId then
      return
    end
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.skinLib)
    GetInst("UIManager"):Open("ShopSkinDisplay", {skinId = nSkinId, tabType = 2})
  elseif shareType == t_share_data.ShareType.WEAPON then
    local nSkinId = t_extend.skinId
    if not nSkinId then
      return
    end
    shareTypeStr = "weapon"
    modelId = tostring(nSkinId)
    local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(nSkinId)
    if weaponDef then
      UIPackage:addPackage("miniui/miniworld/c_shop")
      GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef})
    end
  elseif shareType == t_share_data.ShareType.RIDE then
    local nRideIndex = t_extend.rideId
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.mounts)
    GetInst("UIManager"):GetCtrl("ShopMounts"):SelectRide(nRideIndex, false, true)
  elseif shareType == t_share_data.ShareType.ROLE then
    local nRoleIndex = t_extend.roleIndex
    if not nRoleIndex then
      return
    end
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.role)
    GetInst("UIManager"):GetCtrl("ShopRole"):SelectRole(nRoleIndex, false)
  elseif shareType == t_share_data.ShareType.AVATAR then
    if not t_extend.seatInfo or not t_extend.avatarId then
      return false
    end
    local tAvatarSeatInfo = t_extend.seatInfo
    tAvatarSeatInfo = SeatInfoRecover(t_extend.seatInfo)
    local nAvatarId
    if not tAvatarSeatInfo then
      nAvatarId = t_extend.avatarId
      nAvatarId = nAvatarId or 0
      tAvatarSeatInfo = deep_copy_table(GetUinSeatInfo(msgData.uin, nAvatarId))
    end
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.customSkinLib)
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):JumpWithShare(tAvatarSeatInfo)
  elseif shareType == t_share_data.ShareType.MAP or shareType == t_share_data.ShareType.BATTLE_VICTORY or shareType == t_share_data.ShareType.BATTLE_FAILURE then
    local owid = t_extend.fromowid
    
    local function RespShowMiniWorksMapDetailByMapID(maps)
      if maps and 0 < #maps then
        local map = maps[1]
        if map.open == 2 then
          ShowGameTips(GetS(9170))
        else
          ShowMiniWorksMapDetail(map, nil, nil, {standby1 = 4})
        end
      else
        ShowGameTips(GetS(9170))
      end
    end
    
    if owid then
      ReqMapInfo({owid}, RespShowMiniWorksMapDetailByMapID)
    end
  elseif shareType == t_share_data.ShareType.GREATEWALL_GUARD then
  elseif t_extend.Type == "InviteJoinTeam" then
    local parm = {}
    parm.inviteRspUin = t_extend.InviteRspUin
    parm.inviteTime = t_extend.InviteTime
    parm.teamVer = t_extend.TeamVer
    ChatMsgInviteJoinTeamJoinBtn_OnClick(parm)
  elseif t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA" then
    local parm = {}
    parm.uin = t_extend.RoomUin
    parm.roomVer = t_extend.RoomVer
    if t_extend.RoomType and t_extend.RoomType == "Rent_Room" then
      parm.room_id = t_extend.RoomId
    elseif t_extend.RoomType == "Onekey_Rent_Room" then
      parm.room_id = -2
    else
      parm.room_id = -1
    end
    parm.pw = t_extend.Password
    parm.guestInCollaborationMode = t_extend.GuestInCollaborationMode and 1 or 0
    parm.msgTime = msgData.time
    parm.worldID = t_extend.WorldID
    ChatMsgInviteJoinRoomJoinBtn_OnClick(parm)
  end
end

function chat_viewCtrl:GetMsgExtend(tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tostring(tMsg.extend_data))
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local t_extend = JSON:decode(base64_decode_jsonStr)
  return t_extend
end

function chat_viewCtrl:ChatMsgNewVersionClick(msgData)
  local isShare = msgData and msgData.isShare or nil
  local tp = 3
  if ChattingFriendUin == GetMiniCaptainUin() then
    if isShare then
      tp = 2
    else
      tp = 3
    end
  elseif isShare then
    tp = 5
  else
    tp = 4
  end
  GotoDownloadNewVersionGame(tp)
end

function chat_viewCtrl:GetFriend_chatListItemRenderer(comp, index, obj)
  index = index + 1
  local msgData = self._friendMessages[index]
  if msgData.isSystemMsg then
    return "ui://Chat/friend_chatCenter"
  elseif msgData.uin == AccountManager:getUin() then
    return "ui://Chat/friend_chatRight"
  else
    return "ui://Chat/friend_chatLeft"
  end
end

function chat_viewCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function chat_viewCtrl:IsChatViewNeedHide()
  local isHide = false
  if WorldMgr and WorldMgr:isNewSandboxNodeGame() then
  else
    if getglobal("RoomUIFrame"):IsShown() or MiniUI_GameSettlement.IsShown() or IsInHomeLandMap and IsInHomeLandMap() then
      isHide = true
    end
    if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
      isHide = true
    end
  end
  return isHide
end

function chat_viewCtrl:CalculateRightMsgNum()
  local msgSum = self:CalculateFriendMsgNum()
  self.view:UpdateFriendNewMsgTips(msgSum)
  self.chatMsgNum = msgSum + self.newRoomMsgNum
end

function chat_viewCtrl:CalculateFriendMsgNum()
  local msgSum = 0
  for key, value in pairs(self.t_newFriendMsgNum) do
    msgSum = msgSum + value
  end
  return msgSum
end
