local TeamupChatCtrl = Class("TeamupChatCtrl", ClassList.UIBaseCtrl)

function TeamupChatCtrl:Create(param)
  return ClassList.TeamupChatCtrl.new(param)
end

function TeamupChatCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function TeamupChatCtrl:Init(param)
  self.super:Init(param)
  self.define.SysMsgType = {
    TimeShow = 1,
    AntiFraud = 2,
    TeamTransfer = 3,
    TeamAdd = 4,
    TeamKick = 5,
    TeamQuit = 6
  }
  self.define.ani_controller = "showframe"
  self.define.direction_controller = "direction"
  self.define.msg_controller = "msgtype"
  self.define.warning_Height = 85
  self.define.system_Height = 28
  self.define.item_defaultHeight = 103
  self.define.bkgPos_Height = 36
  self.define.msg_Width = 400
  self.data = {}
  self.data.curTeamId = 0
  self.curSpeechTickTime = 0
  self.data.msglist = {}
  self.maxLen = NewCommentSystemInputMaxLength()
end

function TeamupChatCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:ShowChatInfo()
  self:registerScheduler()
end

function TeamupChatCtrl:Refresh()
  self.super:Refresh()
  local data = GetInst("TeamupService"):GetTeamupData()
  self.data.curTeamId = data.id or 0
  self.view:ShowChatView(1)
  self:InitChatMessages()
  standReportEvent("1005", "MESSAGE_LIST", "-", "view")
  standReportEvent("1005", "MESSAGE_LIST", "Send", "view")
  GetInst("TeamupChatDataManager"):SetNewMessageNum(0)
  if GetInst("MiniUIManager"):IsShown("TeamupMin") and GetInst("MiniUIManager"):GetCtrl("TeamupMin") then
    GetInst("MiniUIManager"):GetCtrl("TeamupMin"):UpdateMessageNum()
  end
end

function TeamupChatCtrl:Reset()
  self.super:Reset()
  self.view:ShowChatView(0)
  GetInst("ChatHelper"):CancelSpeechRecognize()
  self.view:Teamup_SetSpeechRecognizePanelVisible(false)
  self:RemoveEvent()
  self:unRegisterScheduler()
end

function TeamupChatCtrl:InitEvent()
  self.SpeechStartEventHandler = nil
  self.SpeechCompleteEventHandler = nil
  self.SpeechFailEventHandler = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_START)
  self.SpeechStartEventHandler = SandboxLua.eventDispatcher:SubscribeEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_START, function(context)
    self.view:Teamup_SetSpeechRecognizePanelVisible(true)
    self.curSpeechTickTime = MAX_SPEECH_RECOGNIZE_TICK
    self.view:Teamup_SetSpeechRecognizeTips(self.curSpeechTickTime)
    standReportEvent("1005", "SPEECH_TO_TEXT", "EndTalk", "view")
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_COMPLETED)
  self.SpeechCompleteEventHandler = SandboxLua.eventDispatcher:SubscribeEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_COMPLETED, function(context)
    standReportEvent("1005", "SPEECH_TO_TEXT", "Success", "success")
    local param = context:GetParamData()
    local content = param.content
    if content == "" then
      ShowGameTips(GetS(8000033))
    end
    self.view.widgets.chatEdit:setText(content)
    self.view:Teamup_SetSpeechRecognizePanelVisible(false)
    self.view.widgets.bottomBtn_DelTxt:setVisible(true)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_FAIL)
  self.SpeechFailEventHandler = SandboxLua.eventDispatcher:SubscribeEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_FAIL, function(context)
    GetInst("ChatHelper"):CancelSpeechRecognize()
    self.view:Teamup_SetSpeechRecognizePanelVisible(false)
  end)
end

function TeamupChatCtrl:RemoveEvent()
  if self.SpeechStartEventHandler then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_START, self.SpeechStartEventHandler)
    self.SpeechStartEventHandler = nil
  end
  if self.SpeechCompleteEventHandler then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_COMPLETED, self.SpeechCompleteEventHandler)
    self.SpeechCompleteEventHandler = nil
  end
  if self.SpeechFailEventHandler then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, g_ChatConfig.EVENT.CHAT_SPEECH_RECOGNIZE_FAIL, self.SpeechFailEventHandler)
    self.SpeechFailEventHandler = nil
  end
end

function TeamupChatCtrl:registerScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regGloabel(function(dt)
    if self.curSpeechTickTime > 0 and tonumber(dt) then
      self.curSpeechTickTime = self.curSpeechTickTime - dt
      self.view:Teamup_SetSpeechRecognizeTips(self.curSpeechTickTime)
      if self.curSpeechTickTime <= 0 then
        self.view:Teamup_SetSpeechRecognizePanelState(2)
        self:Teamup_SpeechRecognizeOver_OnClick()
      end
    end
  end, 0.05, -1, nil, false)
end

function TeamupChatCtrl:unRegisterScheduler()
  if not self.schedHandler then
    return
  end
  GetInst("MiniUIScheduler"):unreg(self.schedHandler)
  self.schedHandler = nil
end

function TeamupChatCtrl:ShowChatInfo()
  self.view:Teamup_SetSpeechRecognizePanelVisible(false)
  if check_apiid_ver_conditions(ns_version.speechRecognizeCfg) and GetClientInfo():isAndroid() then
    self.view.widgets.chatEditBkg:setWidth(270)
    self.view.widgets.chatEdit:setWidth(235)
    self.view.widgets.bottomBtn_SpeechRecognize:setVisible(true)
    standReportEvent("1005", "TEAM_MATCH_CONTAINER", "SpeechToTextButton", "view")
    self:InitEvent()
  else
    self.view.widgets.chatEditBkg:setWidth(305)
    self.view.widgets.chatEdit:setWidth(270)
    self.view.widgets.bottomBtn_SpeechRecognize:setVisible(false)
  end
end

function TeamupChatCtrl:FGUIHandleEvent(eventName)
end

function TeamupChatCtrl:BottomBtn_SpeechRecognizeClick()
  standReportEvent("1005", "TEAM_MATCH_CONTAINER", "SpeechToTextButton", "click")
  GetInst("ChatHelper"):OpenSpeechRecognize()
end

function TeamupChatCtrl:Teamup_SpeechRecognizeOver_OnClick()
  standReportEvent("1005", "SPEECH_TO_TEXT", "EndTalk", "click", {
    standby1 = MAX_SPEECH_RECOGNIZE_TICK - self.curSpeechTickTime
  })
  if MAX_SPEECH_RECOGNIZE_TICK - math.ceil(self.curSpeechTickTime) < 1 then
    standReportEvent("1005", "SPEECH_TO_TEXT", "Error", "view")
    GetInst("ChatHelper"):CancelSpeechRecognize()
    ShowGameTips(GetS(8000030))
    self.view:Teamup_SetSpeechRecognizePanelVisible(false)
    return
  end
  GetInst("ChatHelper"):StopSpeechRecognize("1005")
  self.view:Teamup_SetSpeechRecognizePanelState(2)
  self.view.widgets.progressBar:setWidth(270)
  self.curSpeechTickTime = 0
  standReportEvent("1005", "SPEECH_TO_TEXT", "Identifying", "view")
end

function TeamupChatCtrl:BottomBtn_CancelClick()
  GetInst("ChatHelper"):CancelSpeechRecognize()
  self.view:Teamup_SetSpeechRecognizePanelVisible(false)
  self.curSpeechTickTime = 0
  standReportEvent("1005", "SPEECH_TO_TEXT", "Cancel", "click")
end

function TeamupChatCtrl:BottomBtn_DelTxtClick()
  self.view.widgets.chatEdit:setText("")
  self.view.widgets.bottomBtn_DelTxt:setVisible(false)
  self.view:Teamup_SetSpeechRecognizePanelVisible(false)
end

function TeamupChatCtrl:Btn_ExpandClick(obj, context)
  threadpool:work(function()
    if GetInst("MiniUIManager"):GetCtrl("TeamupMain") then
      GetInst("MiniUIManager"):GetCtrl("TeamupMain"):updateLastMessage(true)
    end
    self.view:ShowChatView(0)
    threadpool:wait(0.22)
    GetInst("MiniUIManager"):CloseUI("TeamupChatAutoGen")
  end)
end

function TeamupChatCtrl:BottomBtn_EmojiClick(obj, context)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/common"
  })
  local param = {
    tabs = {1, 2},
    aligment = obj,
    emojiClickCall = function(data, idx, content)
      local curInput = self.view.widgets.chatEdit:getText()
      self.view.widgets.chatEdit:setText(curInput .. data.code)
    end
  }
  GetInst("MiniUIManager"):OpenUI("ChatEmoji", "miniui/miniworld/ChatEmoji", "ChatEmojiAutoGen", param)
end

function TeamupChatCtrl:BottomBtn_sendClick(obj, context)
  threadpool:work(function()
    if self.view.widgets.SpeechRecognizePanel:isVisible() then
      self:Teamup_SpeechRecognizeOver_OnClick()
      return
    end
    standReportEvent("1005", "MESSAGE_LIST", "Send", "click")
    if Check_Safety_Platform_Switch("teamup_chat", 100274) then
      return
    end
    if GetInst("CreditScoreService"):CheckLimitAction(GetInst("CreditScoreService"):GetTypeTbl().chat) then
      return
    end
    local funType = AccountSafetyCheck.FunType.GROUPS_CHAR
    if false == AccountSafetyCheck:FunCheck(funType, self:handler(self, self.BottomBtn_sendClick)) then
      return
    end
    if not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.FRIEND_CHAT_MSG) then
      return
    end
    if ns_data.IsGameFunctionProhibited("ct2", 9789, 9802) then
      return
    end
    local editText = self.view.widgets.chatEdit:getText()
    if GetInst("MembersSysMgr"):CheckStringFitVipFaceCode(editText) then
      self.view.widgets.chatEdit:setText("")
      return
    end
    self:ReqSendGroupChatMessage(editText)
    if self.view.widgets.bottomBtn_DelTxt:isVisible() then
      self.view.widgets.bottomBtn_DelTxt:setVisible(false)
      standReportEvent("1005", "SPEECH_TO_TEXT", "Send", "click")
    end
  end)
end

function TeamupChatCtrl:ReqSendGroupChatMessage(text)
  local senddata = {
    message = text,
    extra = "",
    is_sensitive = 0
  }
  local bubble_id = GetInst("ChatBubbleMgr"):GetCurrentUsingBubble()
  senddata.extra = GetInst("TeamupChatDataManager"):PackChatBubbleExtra(bubble_id)
  GetInst("TeamupChatDataManager"):reqTeamChat(senddata, function(state, ret)
    if ret.code ~= 0 then
      ShowGameTips(ret.msg)
    end
    self.view.widgets.chatEdit:setText("")
  end)
end

function TeamupChatCtrl:InitChatMessages()
  local msgs = GetInst("TeamupChatDataManager"):GetChatMessage(self.data.curTeamId)
  local newmsgs = deep_copy_table(msgs)
  local ubbStr = ""
  if IsOverseasVer() or isAbroadEvn() then
    ubbStr = GenerateUBBStr(GetS(4718) .. "#r#n" .. GetS(31051))
  else
    ubbStr = GenerateUBBStr("#ca8aeaf" .. GetS(111382) .. "#n")
  end
  local warningmsg = {isSysMsg = false, text = ubbStr}
  table.insert(newmsgs, 1, warningmsg)
  self.data.msglist = newmsgs
  self.view.widgets.chatList_Messages:setVirtual()
  self.view.widgets.chatList_Messages:setNumItems(#self.data.msglist)
  self.view.widgets.chatList_Messages:getScrollPane():scrollBottom(true)
end

function TeamupChatCtrl:UpdateAddChatMessages(teamid, msgData)
  if self.data.curTeamId == tonumber(teamid) then
    table.insert(self.data.msglist, msgData)
    self.view.widgets.chatList_Messages:setNumItems(#self.data.msglist)
    self.view.widgets.chatList_Messages:getScrollPane():scrollBottom(true)
  end
end

function TeamupChatCtrl:ChatList_MessagesItemRenderer(comp, idx, obj)
  if next(self.data.msglist) then
    local index = idx + 1
    self.view:ShowChatContent(obj, index, self.data.msglist)
  end
end

function TeamupChatCtrl:BottomBtn_BubbleClick(obj, context)
  SetNeedChangeFrameSelectTag(5)
  GetInst("ChatBubbleMgr"):OpenChatBubble(obj)
end

function TeamupChatCtrl:Input_TextChange(obj, context)
  local text = self.view.widgets.chat_edit:getText()
  local len = Utf8StringLen(text)
  if len > self.maxLen then
    self.view.widgets.chat_edit:setText(Utf8StringSub(text, self.maxLen))
  end
end
