local HomeLandChatCtrl = Class("HomeLandChatCtrl", ClassList.UIBaseCtrl)
local mnw = _G.mnw_my_global
local ChatCfg = _G.HomeLandChatCfg

function HomeLandChatCtrl:Create(param)
  local ctrl = mnw.interface:inherit({
    ClassList.HomeLandChatCtrl.new(param)
  })
  mnw.interface:my_print("HomeLandChatCtrl:Create..", param)
  return ctrl
end

function HomeLandChatCtrl:Test()
  self:my_print("this is test-->")
end

function HomeLandChatCtrl:Init(param)
  self.m_SpamPunishTimer = TimerFactory:newLazyTimer()
end

function HomeLandChatCtrl:isExit()
  return not self.view or not self.view.root or not self.view.root:IsShown()
end

function HomeLandChatCtrl:Start()
  self:my_print("HomeLandChatCtrl:Start")
  self:my_print("isShouQPlatform->", isShouQPlatform and isShouQPlatform())
  self.view.root:setUpdateTime(0.05)
  self.view:Start()
  self.model:setMsgList(self.model:curNavId(), self.model:curChattingFriendUin())
  self:ChangeTab(ChatCfg.NavId.HomeLand)
end

function HomeLandChatCtrl:RegisterEvents()
  this:RegisterEvent("GE_UPDATE_CHATMSG")
end

function HomeLandChatCtrl:OnLoad()
end

function HomeLandChatCtrl:OnHide()
end

function HomeLandChatCtrl:Refresh()
  self:my_print("HomeLandChatCtrl:Refresh", self:isExit())
  if self:isExit() then
    return
  end
  if not friendservice.myfriendsPulled then
    ReqMyFriendList(false)
  end
  local curNavId = self.model:curNavId()
  self:RefreshFriendList()
  if self:__canRefreshMsgView() then
    self.model:setMsgList(curNavId, self.model:curChattingFriendUin())
  end
  self:RefreshMsgListView(true)
end

function HomeLandChatCtrl:RefreshFriendList()
  self.view:RefreshFriendList(self.model:getCurFriendsData(self.model:curNavId()))
  self.view:ChangeFriendItem(self.model:curChattingFriendUin())
end

function HomeLandChatCtrl:RefreshMsgListView(bScollToBottom)
  local msgListData = self.model:getMsgList(self.model:curNavId(), self.model:curChattingFriendUin())
  self.view:RefreshMsgListView(self.model:curNavId(), msgListData, bScollToBottom)
end

function HomeLandChatCtrl:Reset()
  self.model:DoReset()
  self.view:DoReset()
end

function HomeLandChatCtrl:HandleEvent()
  self:my_print("HomeLandChatCtrl:HandleEvent ", tostring(arg1))
  if self:isExit() then
    return
  end
end

function HomeLandChatCtrl:MsgNotSendClicked()
  self:my_print("HomeLandChatCtrl:MsgNotSendClicked")
  local msgUi = this:GetParentFrame()
  local uiData = msgUi.helper:getData()
  local luaIdx = uiData.luaIdx
  local chatUin = uiData.uin
  local des_uin = uiData.des_uin
  local kId = chatUin .. tostring(uiData.not_time)
  local msglist = friendservice.chatMessages[uiData.des_uin]
  msglist = msglist or {}
  local msgIdx = luaIdx
  local msgData = deep_copy_table(msglist[msgIdx])
  if msgData == nil or next(msgData) == nil then
    self:my_print("msgData is nil..")
    return
  end
  self.model:setMsgSendFailed(kId, nil)
  msgUi.helper:ShowLoadFlag(false, false)
  table.remove(msglist, msgIdx)
  ReqSendChatMessage(msgData.src_uin, msgData.des_uin, msgData.text, msgData.show_type)
  self.view:getCurChatMsgListView():removeCellAtIndex(luaIdx - 1)
end

function HomeLandChatCtrl:FriendMsgTextClicked()
  self.view:ShowMessageFunction(this:GetParentFrame())
end

function HomeLandChatCtrl:HomeLandMsgTextClicked()
  self.view:ShowMessageFunction(this:GetParentFrame():GetParentFrame())
end

function HomeLandChatCtrl:GetFriendMsgTextContent(msgFrame)
  local uin = self.model:curChattingFriendUin()
  local msglist = friendservice.chatMessages[uin] or {}
  local index = msgFrame:GetClientID() + 1
  local content = {}
  content.index = 1
  content.list = {}
  local count = 0
  local maxCount = 6
  local contentList = {}
  for i = index, 1, -1 do
    local data = msglist[i]
    if data and not data.isSystemMsg and count < maxCount then
      count = count + 1
      table.insert(contentList, 1, {
        data.uin,
        data.text
      })
    end
  end
  content.index = count
  local count = 0
  local maxCount = 5
  for i = index + 1, index + 5 do
    local data = msglist[i]
    if data and not data.isSystemMsg and count < maxCount then
      count = count + 1
      table.insert(contentList, {
        data.uin,
        data.text
      })
    end
  end
  content.list = contentList
  return JSON:encode(content)
end

function HomeLandChatCtrl:FriendMsgReportClicked()
  self:my_print("HomeLandChatCtrl:MsgReportClicked")
  local msgFrame = this:GetParentFrame():GetParentFrame()
  local msgData = msgFrame.helper:getData()
  local content = self:GetFriendMsgTextContent(msgFrame)
  local url_decode_jsonStr = url_decode(msgData.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local t_extend = JSON:decode(base64_decode_jsonStr)
  if t_extend == nil then
    return
  end
  local titleStr = GetS(10517) .. "#c1ec832" .. t_extend.nickname
  local chatTime = msgData.time or os.time()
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
  self.view:ShowMessageFunction(nil)
end

function HomeLandChatCtrl:GetHomeLandTextContent(msgFrame)
  local uin = self.model:curChattingFriendUin()
  local msglist = self.model:getMsgList(self.model:curNavId(), self.model:curChattingFriendUin()) or {}
  local index = msgFrame:GetClientID() + 1
  local content = {}
  content.index = 1
  content.list = {}
  local count = 0
  local maxCount = 6
  local contentList = {}
  for i = index, 1, -1 do
    local data = msglist[i]
    if data and data.type ~= "sys_msg" and count < maxCount then
      count = count + 1
      table.insert(contentList, 1, {
        data.uin,
        data.content
      })
    end
  end
  content.index = count
  local count = 0
  local maxCount = 5
  for i = index + 1, index + 5 do
    local data = msglist[i]
    if data and data.type ~= "sys_msg" and count < maxCount then
      count = count + 1
      table.insert(contentList, {
        data.uin,
        data.content
      })
    end
  end
  content.list = contentList
  return JSON:encode(content)
end

function HomeLandChatCtrl:HomeLandMsgReportClicked()
  self.view:ShowMessageFunction(nil)
  local msgUi = this:GetParentFrame():GetParentFrame():GetParentFrame()
  local msgData = msgUi.helper:getData()
  local content = msgData.content
  if self.model:curNavId() == ChatCfg.NavId.HomeLand then
    content = self:GetHomeLandTextContent(msgUi)
  end
  local nickName = msgData.speaker
  local chatTime = msgData.time or os.time()
  local titleStr = GetS(10517) .. "#c1ec832" .. nickName
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    if ClientCurGame then
      local roomId = GetGameInfo():GetCurrentRentRoomId()
      GetInst("UIManager"):Open("CloudServerReportingSys", {
        tid = 113,
        opUin = msgData.uin,
        nickname = nickName,
        chatType = 4,
        chatExt = roomId,
        content = content,
        chatTime = chatTime,
        title = titleStr,
        exitCleaning = true
      })
    end
  else
    GetInst("UIManager"):Open("CloudServerReportingSys", {
      tid = 113,
      opUin = msgData.uin,
      nickname = nickName,
      chatType = 5,
      content = content,
      chatTime = chatTime,
      title = titleStr,
      exitCleaning = true
    })
  end
end

function HomeLandChatCtrl:MsgTranslateClicked()
  self.view:ShowMessageFunction(nil)
  local msgFrame = this:GetParentFrame():GetParentFrame()
  local isHomeLand = false
  if not msgFrame.helper then
    isHomeLand = true
    msgFrame = this:GetParentFrame():GetParentFrame():GetParentFrame()
  end
  local msgList = self.model:getMsgList(self.model:curNavId())
  local msgData = msgFrame.helper:getData()
  local msg = msgList[msgData.luaIdx]
  if msgData.translate and msgData.translate[1] and msgData.translate[1].translatedText ~= "" then
    msgData.translate[1].isShow = not msgData.translate[1].isShow
    if msg and msg.translate and msg.translate[1] then
      msg.translate[1].isShow = msgData.translate[1].isShow
    end
    if not isHomeLand then
      friendservice.save()
    end
  else
    msgData.translate = {}
    if msg then
      local msg_text = msg.text
      if isHomeLand then
        msg_text = msgData.content
      end
      local text, srcLang = Google_Language_Translate(msg_text, get_game_lang_str())
      if text ~= "" then
        table.insert(msg.translate, {
          translatedText = text,
          sourceLanguage = srcLang,
          isShow = true
        })
        msgData.translate = msg.translate
      else
        ShowGameTipsWithoutFilter(GetS(2037), 3)
      end
      if not isHomeLand then
        friendservice.save()
      end
    else
      self:my_print("MsgTranslateClicked msg nil ->", isHomeLand, msgData)
    end
  end
  if msgFrame.helper then
    msgFrame.helper:DoTranslate(msgData.translate)
  end
end

function HomeLandChatCtrl:HomeLandMsgTranslateClicked()
end

function HomeLandChatCtrl:MsgCopyClicked()
  self:my_print("HomeLandChatCtrl:MsgCopyClicked")
  self.view:ShowMessageFunction(nil)
  local isHomeLand = false
  local msgFrame = this:GetParentFrame():GetParentFrame()
  if not msgFrame.helper then
    isHomeLand = true
    msgFrame = this:GetParentFrame():GetParentFrame():GetParentFrame()
  end
  local msgData = msgFrame.helper:getData()
  if msgData and GetClientInfo() then
    if not isHomeLand then
      GetClientInfo():clickCopy(msgData.text)
    else
      GetClientInfo():clickCopy(msgData.content)
    end
    ShowGameTipsWithoutFilter(GetS(739), 3)
  end
end

function HomeLandChatCtrl:CloseBtnClicked()
  Homeland_StandReportSingleEvent("MINI_MY_HOMELAND_FRIENDS_LIST", "Close", "click")
  GetInst("UIManager"):Close(self.define.uiName)
end

function HomeLandChatCtrl:NavBarClicked()
  local clickId = this:GetClientID()
  if self.model:curNavId() ~= clickId then
    local NavItemEvent = {
      [ChatCfg.NavId.HomeLand] = "Homeland",
      [ChatCfg.NavId.Mini] = "MiniFriends",
      [ChatCfg.NavId.QQ] = "QQFriends"
    }
    Homeland_StandReportSingleEvent(ChatCfg.Report.CID, NavItemEvent[clickId], "click")
    self:ChangeTab(clickId)
  end
end

function HomeLandChatCtrl:ChangeTab(id)
  self:my_print("HomeLandChatCtrl:ChangeTab:", id)
  self.model:setCurNavId(id)
  self.view:ChangeTab(id)
  if id == ChatCfg.NavId.HomeLand then
    Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "Homeland", "view")
    Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "ChatInput", "view")
    Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "Emoticon", "view")
    Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "Send", "view")
  else
    if id == ChatCfg.NavId.Mini then
      Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "MiniFriends", "view")
    end
    self.model:DoSetDefaultCurChattingUin()
  end
  self:Refresh()
end

function HomeLandChatCtrl:OnClickSendMsg()
  self:my_print("HomeLandChatCtrl:OnClickSendMsg..")
  
  local function callback()
    self:__sendChatMsg()
  end
  
  local funType = self.model:curNavId() == ChatCfg.NavId.HomeLand and AccountSafetyCheck.FunType.INMAP_CHAR or AccountSafetyCheck.FunType.FRIEND_CHAR
  if false == AccountSafetyCheck:FunCheck(funType, callback) then
    return
  end
  if ns_data.IsGameFunctionProhibited("ch", 9789, 9802) then
    return
  end
  callback()
end

function HomeLandChatCtrl:BottomChatEditOnFocusLost()
end

function HomeLandChatCtrl:BottomChatEditOnEnterPressed()
  Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "ChatInput", "click")
  self:OnClickSendMsg()
end

function HomeLandChatCtrl:EmojiBtnClicked()
  Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "Emoticon", "click")
  self.view:ShowEmojFrame()
end

function HomeLandChatCtrl:EmojMaskClicked()
  self.view:ShowEmojFrame(false)
end

function HomeLandChatCtrl:EmojClicked()
  local index = this:GetClientID()
  local e = ChatCfg.Emojis[index]
  if e then
    self.view:setEditBoxText(e.code)
  end
  statisticsGameEvent(1002, "%d", index)
  self.view:ShowEmojFrame(false)
end

function HomeLandChatCtrl:FriendItemHeadClicked()
  local friendItemFrame = this:GetParentFrame():GetParentFrame()
  if friendItemFrame and friendItemFrame.helper then
    local data = friendItemFrame.helper:getData()
    if data and data.uin then
      GetInst("UIManager"):Close("HomeLandChat")
      SearchPlayerByUin(data.uin)
    end
  end
end

function HomeLandChatCtrl:TipBtnClicked()
  self:my_print("HomeLandChatCtrl:TipBtnClicked")
end

function HomeLandChatCtrl:Update()
  if self:isExit() then
    return
  end
  if not self.myLastUpdateTime then
    self.myLastUpdateTime = 0
  end
  if not self.myCurUpdateTime then
    self.myCurUpdateTime = 0
  end
  self.myCurUpdateTime = self.myCurUpdateTime + arg1
  if self.myCurUpdateTime - self.myLastUpdateTime > 1 then
    self:UpdateRedTagAndLoadingFlag()
    self.myLastUpdateTime = self.myCurUpdateTime
  end
  self:__DoUpdateLoadFlag()
  self.view:ScaleAdjust()
  if not self.model:isNeedRefreshView() then
    return
  end
  self.model:setNeedRefreshView(false)
  self:Refresh()
end

function HomeLandChatCtrl:DoAddChatMsg(msg)
  if msg then
  end
end

function HomeLandChatCtrl:RespChatContentFrameEvent()
  self:my_print("HomeLandChatCtrl:RespChatContentFrameEvent")
  if self.model:curNavId() == ChatCfg.NavId.HomeLand then
    self:__doRefreshChatMsgListViewLastCell(true, false, true)
  else
    self:UpdateRedTagAndLoadingFlag()
  end
end

function HomeLandChatCtrl:ReqSendChatMsg(msg)
  if msg then
    self:__doRefreshChatMsgListViewLastCell(true, false, true)
  end
end

function HomeLandChatCtrl:RespSendChatMsg(msg)
  if msg then
    self.view:RespSendChatMsg(msg)
  end
end

function HomeLandChatCtrl:OnFriendNotify(fridData)
  self:my_print("HomeLandChatCtrl:OnFriendNotify:", fridData)
  if self.model:curNavId() ~= ChatCfg.NavId.HomeLand then
    self:RefreshFriendList()
  end
end

function HomeLandChatCtrl:OnQQFriendInfoRefresh()
  if isShouQPlatform and isShouQPlatform() and self.model:curNavId() == ChatCfg.NavId.QQ then
    self:RefreshFriendList()
  end
end

function HomeLandChatCtrl:OnRecvFriendMsg(data)
  if data and data.cmd then
    self:my_print("HomeLandChatCtrl:OnRecvFriendMsg:", data.cmd, data.send_time, data.src_uin, data.des_uin)
  end
  if data and data.cmd == "chat_notify" then
    if friendservice.myfriendsPulled then
      local from = tonumber(data.src_uin)
      local to = tonumber(data.des_uin)
      if to ~= AccountManager:getUin() then
        return
      end
      if self:__canRefreshMsgView() then
        self.model:setMsgList(self.model:curNavId(), self.model:curChattingFriendUin())
        if self.model:curNavId() == ChatCfg.NavId.HomeLand then
        elseif self.model:curChattingFriendUin() == from then
          self:RefreshMsgListView(true)
          return
        end
        self:UpdateRedTagAndLoadingFlag()
      end
    else
      self:my_print("Warning:HomeLandChatCtrl:OnRecvFriendMsg friendservice.myfriendsPulled!!")
    end
  end
end

function HomeLandChatCtrl:UpdateRedTagAndLoadingFlag()
  local qqRedList = {}
  local navRedTagList = {}
  for _, navId in pairs(ChatCfg.NavId) do
    navRedTagList[navId] = false
  end
  local needSave = false
  local loadingAnimList = self.model:loadingFlagAnimList()
  if not self.timeCountList then
    self.timeCountList = {}
  end
  for kId, v in pairs(loadingAnimList) do
    if not self.timeCountList[kId] then
      self.timeCountList[kId] = 0
    end
    if self.timeCountList[kId] >= 10 then
      self.model:setMsgSendFailed(kId, true)
      loadingAnimList[kId] = nil
    end
    self.timeCountList[kId] = self.timeCountList[kId] + 1
  end
  
  local function getRedTagList(list)
    local redList = {}
    for k, v in pairs(list) do
      local fUin = v.uin
      if self.model:getIgnoreState(fUin) then
        SetChatMessageReaded(fUin, true)
        needSave = true
      end
      if friendservice.myfriendsUnreadUinSet[fUin] then
        redList[fUin] = true
      elseif self.model:isUinHadSendFailed(fUin) then
        redList[fUin] = true
      end
      if redList[fUin] and fUin == self.model:curChattingFriendUin() then
        redList[fUin] = nil
        if friendservice.myfriendsUnreadUinSet[fUin] then
          friendservice.myfriendsUnreadUinSet[fUin] = nil
          needSave = true
        end
      end
    end
    return redList
  end
  
  if isShouQPlatform and isShouQPlatform() then
    qqRedList = getRedTagList(GetQQFriendList())
  end
  local friendRedTagList = getRedTagList(self.model:getCurFriendsData(ChatCfg.NavId.Mini))
  if 0 < table.num_pairs(qqRedList) then
    navRedTagList[ChatCfg.NavId.QQ] = true
  end
  if 0 < table.num_pairs(friendRedTagList) then
    navRedTagList[ChatCfg.NavId.Mini] = true
  end
  navRedTagList[ChatCfg.NavId.HomeLand] = self.model:isHomeLandChatHadRedTag()
  if needSave then
    friendservice.save()
  end
  if 0 < table.num_pairs(navRedTagList) or 0 < table.num_pairs(qqRedList) or 0 < table.num_pairs(friendRedTagList) then
    self.view:UpdateRedTag(navRedTagList, qqRedList, friendRedTagList)
  end
end

function HomeLandChatCtrl:ScrollViewDidScroll(tableview)
  if not tableview then
    return
  end
  local tableViewName = tableview:GetName()
  if string.find(tableViewName, ChatCfg.UiName.Relative.FriendListView) then
    self.view:ChangeFriendItem(self.model:curChattingFriendUin())
  end
end

function HomeLandChatCtrl:TableCellTouched(tableview, cell)
  if not cell then
    return
  end
  local cellName = cell:GetName()
  if string.find(cellName, ChatCfg.UiName.Relative.FriendListView) then
    if cell == self.lastFriendCell and cell.helper and self.lastFriendCell.helper and cell.helper:getData().uin == self.lastFriendCell.helper:getData().uin then
      self:my_print("TableCellTouched had touchded.")
      return
    end
    self.lastFriendCell = cell
    self:__FriendListTableCellTouched(tableview, cell)
  end
end

function HomeLandChatCtrl:TableCellAtIndex(tableView, index)
  local tName = tableView:GetName()
  local curNavId = self.model:curNavId()
  local fData
  if tName == self.view:getCurFriendListViewName() then
    local dataList = self.model:getCurFriendsData(curNavId)
    fData = dataList[index + 1]
  elseif tName == self.view:getCurChatMsgListViewName() then
    local dataList = self.model:getMsgList(self.model:curNavId())
    fData = dataList[index + 1]
  end
  return self.view:TableCellAtIndex(tableView, index, fData)
end

function HomeLandChatCtrl:NumberOfCellsInTableView(tableView)
  local tName = tableView:GetName()
  if tName == self.view:getCurFriendListViewName() then
    return #self.model:getCurFriendsData(self.model:curNavId())
  elseif tName == self.view:getCurChatMsgListViewName() then
    return #self.model:getMsgList(self.model:curNavId())
  end
  return 0
end

function HomeLandChatCtrl:TableCellSizeForIndex(tableView, index)
  local fData
  local tName = tableView:GetName()
  local curNavId = self.model:curNavId()
  if tName == self.view:getCurFriendListViewName() then
    local dataList = self.model:getCurFriendsData(curNavId)
    fData = dataList[index + 1] or {}
  elseif tName == self.view:getCurChatMsgListViewName() then
    local dataList = self.model:getMsgList(curNavId)
    fData = dataList[index + 1] or {}
  end
  do
    local _, _, _, height = self.view:TableCellSizeForIndex(tableView, index, fData)
  end
  return self.view:TableCellSizeForIndex(tableView, index, fData)
end

function HomeLandChatCtrl:TableCellWillRecycle(tableView, cell)
  self.view:TableCellWillRecycle(tableView, cell)
end

function HomeLandChatCtrl:MiniCaptonTypeBtnClicked()
  local index = this:GetClientID()
  local questionFrame = self.view:getUiByName(ChatCfg.UiName.MiniCaptionQuestion)
  if self.lastQuestionTypeBtn == this and questionFrame:IsShown() then
    questionFrame:Hide()
  elseif index == 4 then
    local new_player_wiki = ns_version.new_player_wiki
    if new_player_wiki and new_player_wiki.url then
      open_http_link(new_player_wiki.url, "posting")
    end
    questionFrame:Hide()
    return
  else
    self.lastQuestionTypeBtn = this
    if index then
      local ctrl = self
      
      local function funcCallback()
        ctrl.view:UpdateMiniCaptionQuestions(index, GetMiniCaptainUin())
      end
      
      if ns_advert.server_fqa then
        funcCallback()
      else
        ShowLoadLoopFrame(true, "file:HomeLandChatCtrl -- func:MiniCaptonTypeBtnClicked")
        WWW_file_getFQA(funcCallback)
      end
    end
  end
end

function HomeLandChatCtrl:MiniCaptionQuestionBtnClicked()
  self:my_print("HomeLandChatCtrl:MiniCaptionQuestionBtnClicked..")
  local a = this:GetClientString()
  local msg = {
    uin = GetMiniCaptainUin(),
    text = a,
    time = os.time()
  }
  AddChatMessage(msg.uin, msg)
  local curNavId = self.model:curNavId()
  self.model:setMsgList(curNavId, self.model:curChattingFriendUin())
  self:RefreshMsgListView(true)
  local parentFrame = this:GetParentFrame()
  parentFrame:Hide()
end

function HomeLandChatCtrl:__sendChatMsg()
  local text = self.view:getEditBoxText() or ""
  if CheckFilterString(text) or string.len(text) <= 0 then
    return
  end
  if GetInst("MembersSysMgr"):CheckStringFitVipFaceCode(text) then
    self.view:setEditBoxText("")
    return
  end
  if self.model:curNavId() == ChatCfg.NavId.HomeLand then
    Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "ChatInput", "click", {ChatInput = text})
    self:__sendChatMsgHomeLand(text)
    self.view:setEditBoxText("")
  else
    local function funcSend()
      local chattingUin = self.model:curChattingFriendUin()
      
      if string_trim(text) ~= "" and chattingUin > ChatCfg.MiniCaptainUin then
        ReqSendChatMessage(AccountManager and AccountManager:getUin(), chattingUin, text)
      end
      self.view:setEditBoxText("")
    end
    
    if if_open_OnlineFilterCheckSwitch() and isQQGamePc() then
      local function callback(ret)
        local afterchecklist = JSON:decode(ret)
        
        local text_result_list_ = afterchecklist.text_result_list_
        local check_ret_ = text_result_list_[1].check_ret_
        if check_ret_ == 1 then
          self.view:setEditBoxText("")
          ShowGameTips(GetS(10544))
          return
        end
        funcSend()
      end
      
      local textlist = {
        [1] = text
      }
      ReqOnlineFilterCheck(callback, 1, textlist)
    else
      funcSend()
    end
  end
end

function HomeLandChatCtrl:__sendChatMsgHomeLand(text)
  if AccountManager:getMultiPlayer() == 0 then
    local isRoomOw = IsRoomOwner() and 1 or 2
    ReqCheckSendChat(text, nil, isRoomOw)
    return
  end
  if self:__isRoomPlayerMute() then
    return
  end
  if self:__isSpeakingTooFast() then
    ShowGameTipsWithoutFilter(GetS(1129))
    return
  end
  
  local function ___sendMsg(text)
    local isRoomOw = IsRoomOwner() and 1 or 2
    if ClientCurGame then
      self.model:setLastHomeLandSendChatTime(AccountManager:getSvrTime())
      if PermitsCallModuleScript("getSpamPreventionMode") then
        self.model:addSpamMsg(text)
      end
      ReqCheckSendChat(text, nil, isRoomOw)
      Homeland_StandReportSingleEvent(ChatCfg.Report.CID, "Send", "click")
    end
  end
  
  if self.model:hasSpammed() and not self:__canSpeakAfterSpamming() then
    local LazyTimer = self.m_SpamPunishTimer
    local iSpamMinutes = PermitsCallModuleScript("getSpamPreventionMinutes")
    if 0 < iSpamMinutes then
      if not LazyTimer:hasStarted() then
        LazyTimer:stop()
        LazyTimer:start(iSpamMinutes * 60)
      end
      local format
      local iResidualSeconds = LazyTimer:getResidualSeconds()
      local iResidualMinutesFloor = math.floor(iResidualSeconds / 60)
      if 60 <= iResidualSeconds then
        local seconds = iResidualSeconds % 60
        if seconds == 0 then
          seconds = "00"
        end
        format = iResidualMinutesFloor .. ":" .. seconds
      elseif 10 <= iResidualSeconds then
        format = "0:" .. iResidualSeconds
      else
        format = "0:0" .. iResidualSeconds
      end
      if iResidualSeconds == iSpamMinutes * 60 then
        local nickname = AccountManager:getNickName()
        if nickname and nickname ~= "" then
          ClientCurGame:sendChat(GetS(9742, nickname), 1)
        end
      end
      ShowGameTipsWithoutFilter(GetS(30025, format))
    elseif iSpamMinutes < 0 then
      ShowGameTipsWithoutFilter(GetS(30025, GetS(30019)))
    else
      ___sendMsg(text)
    end
    return
  end
  ___sendMsg(text)
end

function HomeLandChatCtrl:__handleChatMsgEvent()
end

function HomeLandChatCtrl:__FriendListTableCellTouched(tableview, cell)
  self:my_print("HomeLandChatCtrl:__FriendListTableCellTouched")
  local data
  if cell and cell.helper then
    data = cell.helper:getData()
  end
  if not data then
    return
  end
  local curNavId = self.model:curNavId()
  local selectIdx = data.luaIdx
  local selectUin = data.uin
  self.view:ChangeFriendItem(selectUin)
  self.model:setCurChattingFriendUin(selectUin)
  if self:__canRefreshMsgView() then
    self.model:setMsgList(self.model:curNavId(), self.model:curChattingFriendUin())
  end
  self:RefreshMsgListView(true)
  if cell and cell.helper and friendservice.myfriendsUnreadUinSet[cell.helper:uin()] then
    friendservice.myfriendsUnreadUinSet[cell.helper:uin()] = nil
    friendservice.save()
  end
end

function HomeLandChatCtrl:__doRefreshChatMsgListViewLastCell(isInsertCell, isUpdateCell, isScroll)
  if not self:__canRefreshMsgView() then
    self:my_print("__doRefreshChatMsgListViewLastCell had refresh.")
    return
  end
  self.model:setMsgList(self.model:curNavId(), self.model:curChattingFriendUin())
  self:RefreshMsgListView(isScroll)
  return
end

function HomeLandChatCtrl:__DoUpdateLoadFlag()
  local loadingAnimList = self.model:loadingFlagAnimList()
  local uinSendFailedList = self.model:getMsgSendFailedList()
  if table.num_pairs(loadingAnimList) > 0 or table.num_pairs(uinSendFailedList) > 0 then
    self.view:UpdateLoadFlag(loadingAnimList, uinSendFailedList)
  end
end

function HomeLandChatCtrl:__canRefreshMsgView()
  return self.model:canRefreshMsgView()
end

function HomeLandChatCtrl:OnPermitsChange()
  local iLastSpamPreventionMinutes = self.m_iLastSpamPreventionMinutes
  local iCurSpamPreventionMinutes = PermitsCallModuleScript("getSpamPreventionMinutes")
  if iLastSpamPreventionMinutes == iCurSpamPreventionMinutes then
    return
  end
  iLastSpamPreventionMinutes = iLastSpamPreventionMinutes or 0
  iCurSpamPreventionMinutes = iCurSpamPreventionMinutes or 0
  local LazyTimer = self.m_SpamPunishTimer
  self.m_iLastSpamPreventionMinutes = iCurSpamPreventionMinutes
  if iLastSpamPreventionMinutes == 0 then
  elseif iCurSpamPreventionMinutes == 0 then
    self.model:clearSpamMsg()
    LazyTimer:stop()
  elseif 0 < iLastSpamPreventionMinutes and iCurSpamPreventionMinutes < 0 then
    LazyTimer:pause()
  elseif iLastSpamPreventionMinutes < 0 and 0 < iCurSpamPreventionMinutes then
    if LazyTimer:hasStarted() then
      LazyTimer:resume()
    else
      LazyTimer:start(iCurSpamPreventionMinutes * 60)
    end
  end
end

function HomeLandChatCtrl:__canSpeakAfterSpamming()
  if not PermitsCallModuleScript("getSpamPreventionMode") then
    return true
  end
  local iSpamMinutes = PermitsCallModuleScript("getSpamPreventionMinutes")
  if iSpamMinutes < 0 then
    return false
  elseif 0 < iSpamMinutes then
    local LazyTimer = self.m_SpamPunishTimer
    local hasStarted = LazyTimer:hasStarted()
    if LazyTimer:hasStarted() and 0 < LazyTimer:getResidualSeconds() then
      return false
    elseif not LazyTimer:hasStarted() then
      return false
    else
      LazyTimer:stop()
    end
  end
  self.model:clearSpamMsg()
  return true
end

function HomeLandChatCtrl:__isRoomPlayerMute()
  local allmute = ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and PermitsCallModuleScript("getCSPlayerPermits", 0, CS_PERMIT_MUTE) or PermitsCallModuleScript("getPlayerPermits", 0, CS_PERMIT_MUTE)
  if allmute == 1 then
    ShowGameTipsWithoutFilter(GetS(9684))
    return true
  end
  local value = ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and PermitsCallModuleScript("getCSPlayerPermits", AccountManager:getUin(), CS_PERMIT_MUTE) or PermitsCallModuleScript("getPlayerPermits", AccountManager:getUin(), CS_PERMIT_MUTE)
  if value == 1 then
    ShowGameTipsWithoutFilter(GetS(20622))
    return true
  end
  return false
end

function HomeLandChatCtrl:__isSpeakingTooFast()
  return AccountManager:getSvrTime() - self.model:getLastHomeLandSendChatTime() <= 0
end
