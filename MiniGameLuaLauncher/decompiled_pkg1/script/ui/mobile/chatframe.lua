function ChatInputFrame_OnShow()
  if CurWorld:getOWID() == NewbieWorldId or CurWorld:getOWID() == NewbieWorldId2 then
    this:Hide()
    
    return
  end
  UIFrameMgr:setCurEditBox(getglobal("ChatInputBox"))
  ProtectModeChatFrameTip()
end

function ChatInputFrame_OnHide()
end

function ChatInputBox_OnEnterPressed()
  local editbox = getglobal("ChatInputBox")
  getglobal("ChatInputFrame"):Hide()
  UIFrameMgr:setCurEditBox(nil)
  local text = editbox:GetText()
  editbox:Clear()
  getglobal("ChatInputFrame"):Hide()
  UIFrameMgr:setCurEditBox(nil)
  if ns_data.IsGameFunctionProhibited("ch", 10581, 10582) then
    return
  end
  editbox:AddStringToHistory(text)
  if ClientCurGame then
    if if_open_google_translate_room(ClientCurGame:getHostUin()) then
      ClientCurGame:sendChat(text, 0, 0, get_game_lang())
    else
      ClientCurGame:sendChat(text)
    end
  end
end

function ChatContentFrame_OnLoad()
end

ChatDisplayTime = 0

function ChatContentFrameAddGameEvent()
  SubscribeGameEvent(nil, GameEventType.UpdateChatMsg, function(content)
  end)
end

function ChatContentFrameEvent(tanslate, type, sp, contents, doNotFilter, filterInfo, extend)
  if IsHideUI then
    getglobal("ChatContentFrame"):Hide()
  elseif IsInHomeLandMap() then
    Homeland_StandReport_MainUIView("SystemEventDisplay", "view")
    if HomeLandChatCall then
      HomeLandChatCall("DoRefresh", "chat_content_frame_event")
    end
    local chattype = type
    local speaker = ReplaceFilterString(sp)
    local content = contents
    local adjustContent = ""
    print("homemap chat content event----:chattype:", chattype, " speaker:", speaker, " content:", content)
    if content ~= "" and (chattype == 0 or chattype == 1 or chattype == 3 or chattype == 5) then
      if not doNotFilter then
        content = DefMgr:filterString(content)
      end
      if chattype == 0 or chattype == 3 then
        Log("homemap chat type:" .. chattype)
        if speaker == "" then
          Log("homemap speaker" .. speaker)
          local nickName = ReplaceFilterString(AccountManager:getNickName())
          adjustContent = AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. "#c64de32" .. nickName .. getSpectatorIconStr(AccountManager:getUin()) .. "\239\188\154#n" .. content
        else
          local nickName = ReplaceFilterString(AccountManager:getNickName())
          adjustContent = "#cf4b222" .. speaker .. "\239\188\154#n" .. content
          local uin
          if nickName == speaker then
            uin = AccountManager:getUin()
            adjustContent = "#c64de32" .. speaker .. "\239\188\154#n" .. content
          else
            uin = GetRoomPlayerUin2Name(speaker)
          end
          if uin ~= 0 then
            if ReportChatCon:CheckUinBlacklist(uin) then
              return
            end
            if IsMaskPlayersSpeaking(uin) then
              return
            end
            adjustContent = "#cf4b222" .. speaker .. getSpectatorIconStr(uin) .. "\239\188\154#n" .. content
            adjustContent = AccountManager:getBlueVipIconStr(uin) .. adjustContent
          end
        end
      else
        adjustContent = content
      end
    elseif chattype == 2 then
      adjustContent = content
    end
    if HomeSysMsg == nil then
      HomeSysMsg = {}
    end
    if type == 3 and filterInfo then
      local isExist = false
      for i = 1, #HomeSysMsg do
        if HomeSysMsg[i].msgType == type and HomeSysMsg[i].filterInfo and HomeSysMsg[i].filterInfo.time == filterInfo.time and HomeSysMsg[i].filterInfo.src_uin == filterInfo.src_uin and HomeSysMsg[i].content == adjustContent then
          return
        end
      end
    end
    table.insert(HomeSysMsg, #HomeSysMsg + 1, {
      msgType = type,
      speaker = sp,
      content = adjustContent,
      filterInfo = filterInfo
    })
    AdjustHomeSysMsg()
    getglobal("HomeChatContentFrame"):Show()
    ChatDisplayTime = 10
    getglobal("HomeChatContentFrameBkg"):SetBlendAlpha(1)
    for i = 1, #HomeSysMsgUI do
      if HomeSysMsgUI[i] then
        HomeSysMsgUI[i].TagBkg:SetBlendAlpha(1)
        HomeSysMsgUI[i].MsgTag:SetBlendAlpha(1)
        HomeSysMsgUI[i].Content:SetAlpha(1)
      end
    end
  else
    if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
      return
    end
    local chattype = type
    local speaker = ReplaceFilterString(sp)
    local content = contents
    print("chat content event----:chattype:", chattype, " speaker:", speaker, " content:", content)
    local extendJson = ""
    if extend then
      extendJson = JSON:encode(extend)
    end
    local sb_cont = MNSandbox.SandboxContext():SetData_Number("chattype", chattype):SetData_String("speaker", speaker):SetData_String("content", content):SetData_Bool("doNotFilter", doNotFilter):SetData_Number("sp_uin", filterInfo and filterInfo.src_uin and filterInfo.src_uin or 0):SetData_String("extend", extendJson)
    if tanslate then
      sb_cont:SetData_String("jsonTranslate", JSON:encode(tanslate))
    end
    local resultObj = SandboxLua.eventDispatcher:Emit(nil, g_ChatConfig.EVENT.CHAT_MODULE_ON_RECEIVE_ROOM_MSG, sb_cont)
    if resultObj:IsExecSuccessed() then
      return
    end
    if content ~= "" and (chattype == 0 or chattype == 1 or chattype == 5) then
      local systips = getglobal("ChatContentText")
      if not doNotFilter then
        content = DefMgr:filterString(content)
      end
      if chattype == 0 then
        Log("chat type:" .. chattype)
        if speaker == "" then
          Log("speaker" .. speaker)
          local nickName = ReplaceFilterString(AccountManager:getNickName())
          local text = AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. "#c64de32" .. nickName .. getSpectatorIconStr(AccountManager:getUin()) .. "\239\188\154#n" .. content
          systips:AddText(text, 255, 255, 255)
        else
          local nickName = ReplaceFilterString(AccountManager:getNickName())
          local translateContent = content
          Log("chat message translate")
          if ClientCurGame and ClientCurGame.getHostUin and if_open_google_translate_room(ClientCurGame:getHostUin()) and tanslate.translatedText ~= nil and tanslate.translatedText ~= "" then
            Log("translated-----")
            translateContent = tanslate.translatedText
          end
          local text = "#cf4b222" .. speaker .. "\239\188\154#n" .. translateContent
          local uin
          if nickName == speaker then
            uin = AccountManager:getUin()
            text = "#c64de32" .. speaker .. "\239\188\154#n" .. translateContent
          else
            uin = GetRoomPlayerUin2Name(speaker)
          end
          if uin ~= 0 then
            if ReportChatCon:CheckUinBlacklist(uin) then
              return
            end
            if IsMaskPlayersSpeaking(uin) then
              return
            end
            text = "#L" .. speaker .. getSpectatorIconStr(uin) .. "#n\239\188\154#n#cffffff" .. translateContent
            text = AccountManager:getBlueVipIconStr(uin) .. text
            systips:SetLinkTextColor(244, 178, 34)
          end
          systips:AddText(text, 255, 255, 255)
        end
      else
        local text = content
        systips:AddText(text, 244, 178, 34)
      end
      systips:SetDispPos(systips:GetStartDispPos())
      maxviewlines = systips:GetAccurateViewLines()
      nNum = systips:GetTextLines() - maxviewlines
      systips:SetDispPos(systips:GetStartDispPos())
      systips:ScrollEnd()
    elseif chattype == 2 then
      local systips = getglobal("ChatContentText")
      local text = content
      systips:SetText(text, 255, 255, 255)
      systips:SetDispPos(systips:GetStartDispPos())
      maxviewlines = systips:GetAccurateViewLines()
      nNum = systips:GetTextLines() - maxviewlines
      for i = 1, nNum do
        systips:ScrollDown()
      end
    end
    if not getglobal("RoomUIFrame"):IsShown() and ClientCurGame:isInGame() and (chattype == 0 or chattype == 1 or chattype == 2 or chattype == 5) then
      print("ChatContentFrame, show1111")
      getglobal("ChatContentFrame"):Show()
      local bkg = getglobal("ChatContentFrameBkg")
      local text = getglobal("ChatContentText")
      bkg:SetBlendAlpha(0.25)
      text:SetAlpha(1)
      ChatDisplayTime = 10
      if isEducationalVersion then
        bkg:SetBlendAlpha(0.5)
        ChatDisplayTime = 20
      end
    end
  end
end

function ChatContentFrame_OnEvent()
  if arg1 == "GE_UPDATE_CHATMSG" then
    Log("ChatContentFrame_OnEvent")
    return
  end
end

function ChatContentFrame_OnUpdate()
  if IsInHomeLandMap() then
    return
  end
  ChatDisplayTime = ChatDisplayTime - arg1
  local bkg = getglobal("ChatContentFrameBkg")
  local text = getglobal("ChatContentText")
  if ChatDisplayTime <= 3 then
    local alpha1 = bkg:GetBlendAlpha()
    alpha1 = alpha1 - 0.25 * arg1 / 3
    if alpha1 < 0 then
      alpha1 = 0
    end
    bkg:SetBlendAlpha(alpha1)
    local alpha2 = text:GetAlpha()
    alpha2 = alpha2 - 1 * arg1 / 3
    if alpha2 < 0 then
      alpha2 = 0
    end
    text:SetAlpha(alpha2)
    if ChatDisplayTime <= 0 then
      this:Hide()
      bkg:SetBlendAlpha(0.25)
      text:SetAlpha(1)
    end
  end
end

function Accelkey_AltGroup(szFrame, nIndex)
end

function ReqCheckSendChat(content, fromStr, isRoomOw)
  local needCheck = true
  if ClientCurGame:isInGame() and ClientCurGame:getCurOpenContanierIndex() == SIGNS_START_INDEX or isAbroadEvn() or not if_open_chat3rdCheck() then
    needCheck = false
  end
  if string.find(content, "^&%d$") == 1 then
    needCheck = false
  end
  if needCheck then
    local desUinList = ""
    local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
    if myBriefInfo then
      desUinList = myBriefInfo.uin
    end
    local num = ClientCurGame:getNumPlayerBriefInfo()
    if 0 < num then
      desUinList = desUinList .. ","
    end
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo then
        desUinList = desUinList .. briefInfo.uin
        if i ~= num then
          desUinList = desUinList .. ","
        end
      end
    end
    ReqCheckString(content, {
      content = content,
      type = "SendChat",
      isroomow = isRoomOw,
      from = fromStr
    }, desUinList, "in_map_chat")
  else
    RespCheckSendChat(content, {
      content = content,
      type = "SendChat",
      isroomow = isRoomOw,
      from = fromStr
    })
  end
end

function RespCheckSendChat(content, extendData)
  if extendData.isroomow ~= nil then
    if if_open_google_translate_room(ClientCurGame:getHostUin()) then
      ClientCurGame:sendChat(content, 0, 0, get_game_lang())
    else
      ClientCurGame:sendChat(content, 0, 0, 1)
    end
    statisticsGameEvent(53002, "%s", "sendChatText", "%d", extendData.isroomow)
  else
    ClientCurGame:sendChat(content)
  end
  NewBattlePassEventOnTrigger("sendchat")
  MAReportTask(EnumMATaskParam.MapMessage)
end

function HomeChatContentFrame_OnLoad()
  HomeSysMsgUI = {}
  for i = 1, 10 do
    HomeSysMsgUI[i] = {
      Item = getglobal("HomeChatMessagesMsg" .. i),
      TagBkg = getglobal("HomeChatMessagesMsg" .. i .. "TagBkg"),
      MsgTag = getglobal("HomeChatMessagesMsg" .. i .. "Tag"),
      Content = getglobal("HomeChatMessagesMsg" .. i .. "Content")
    }
  end
end

function HomeChatContentFrame_OnUpdate()
  if not IsInHomeLandMap() or #HomeSysMsg < 1 then
    getglobal("HomeChatContentFrame"):Hide()
    return
  end
  local alphaTagBkg = HomeSysMsgUI[1].TagBkg:GetBlendAlpha()
  local alphaMsgTag = HomeSysMsgUI[1].MsgTag:GetBlendAlpha()
  local alphaContent = HomeSysMsgUI[1].Content:GetAlpha()
  ChatDisplayTime = ChatDisplayTime - arg1
  if ChatDisplayTime <= 3 then
    alphaTagBkg = alphaTagBkg - 0.25 * arg1 / 3
    if alphaTagBkg < 0 then
      alphaTagBkg = 0
    end
    alphaMsgTag = alphaMsgTag - 1 * arg1 / 3
    if alphaMsgTag < 0 then
      alphaMsgTag = 0
    end
    alphaContent = alphaContent - 1 * arg1 / 3
    if alphaContent < 0 then
      alphaContent = 0
      getglobal("HomeChatContentFrame"):Hide()
      if getglobal("HomelandFarmTipFrame"):GetClientString() ~= "" then
        getglobal("HomelandFarmTipFrame"):Show()
      end
    end
    for i = 1, #HomeSysMsgUI do
      if HomeSysMsgUI[i] then
        HomeSysMsgUI[i].TagBkg:SetBlendAlpha(alphaTagBkg)
        HomeSysMsgUI[i].MsgTag:SetBlendAlpha(alphaMsgTag)
        HomeSysMsgUI[i].Content:SetAlpha(alphaContent)
      end
    end
    if ChatDisplayTime <= 0 then
      getglobal("HomeChatContentFrame"):Hide()
      for i = 1, #HomeSysMsgUI do
        if HomeSysMsgUI[i] then
          HomeSysMsgUI[i].TagBkg:SetBlendAlpha(1)
          HomeSysMsgUI[i].MsgTag:SetBlendAlpha(1)
          HomeSysMsgUI[i].Content:SetAlpha(1)
        end
      end
    end
  end
end

function HideAllHomeLandMsg()
  if HomeSysMsgUI then
    for i = 1, #HomeSysMsgUI do
      if HomeSysMsgUI[i] and HomeSysMsgUI[i].Item then
        HomeSysMsgUI[i].Item:Hide()
      end
    end
  end
end

function SetHomeSysMsgUiAhpha(item, alpha)
  if item then
    item.TagBkg:SetBlendAlpha(alpha)
    item.MsgTag:SetBlendAlpha(alpha)
    item.Content:SetAlpha(alpha)
  end
end

function AdjustHomeSysMsg()
  HideAllHomeLandMsg()
  local MaxItemCount = 10
  local MsxHeight = 175
  local totalHeight, height = 0, 0
  local count = #HomeSysMsg
  local ChatContentText = getglobal("HomeChatContentFrameTest")
  local firstLine = 0
  local msg = ""
  for i = count, 1, -1 do
    ChatContentText:SetText(HomeSysMsg[i].content, 255, 255, 255)
    height = ChatContentText:GetTotalHeight()
    firstLine = ChatContentText:GetLineHeight(1)
    totalHeight = totalHeight + height + 5
    HomeSysMsg[i].height = height
    HomeSysMsg[i].firstLineHeight = firstLine
  end
  local startY = totalHeight - MsxHeight
  startY = math.max(startY, 0)
  local slidingY = 10
  local tag = GetS(41493)
  local name = ""
  local height = 0
  local reUseIndex = 1
  for i = 1, count do
    local ItemUi
    if HomeSysMsg[i] then
      if HomeSysMsg[i].msgType == 0 then
        tag = GetS(41200)
      elseif HomeSysMsg[i].msgType == 2 then
        tag = GetS(41493)
      elseif HomeSysMsg[i].msgType == 3 then
        tag = GetS(209)
      end
      height = 3 + HomeSysMsg[i].firstLineHeight - 19
      local item = HomeSysMsgUI[i]
      local bReUse = false
      if not item then
        item = HomeSysMsgUI[reUseIndex]
        bReUse = true
      end
      if item then
        local index = i
        if MaxItemCount < index then
          index = reUseIndex
        end
        item.TagBkg:SetPoint("topleft", "HomeChatMessagesMsg" .. index, "topleft", 10, height)
        item.MsgTag:SetText(tag)
        item.Content:SetText(HomeSysMsg[i].content, 255, 255, 255)
        item.Item:SetSize(315, HomeSysMsg[i].height)
        local itemSlidingY = count <= 1 and math.max(slidingY - startY, 3) or slidingY - startY
        item.Item:SetPoint("topleft", "HomeChatContentFrame", "topleft", 0, itemSlidingY)
        item.Item:Show()
        SetHomeSysMsgUiAhpha(item, 1)
        if bReUse then
          reUseIndex = reUseIndex + 1
          if MaxItemCount < reUseIndex then
            reUseIndex = 1
          end
        end
      end
      slidingY = slidingY + HomeSysMsg[i].height + 5
    elseif HomeSysMsgUI[i] then
      HomeSysMsgUI[i].Content:SetText("", 255, 255, 255)
      HomeSysMsgUI[i].Item:Hide()
    end
  end
  getglobal("HomeChatMessages"):setCurOffsetY(slidingY)
  local uiCount = #HomeSysMsgUI
  local msgLen = #HomeSysMsg
  local startIdx = msgLen - uiCount
  if 0 < startIdx then
    local tmpList = {}
    for i = startIdx + 1, msgLen do
      table.insert(tmpList, HomeSysMsg[i])
    end
    HomeSysMsg = tmpList
  end
end

function ChatContentFrame_OnClick(parm)
  local userinfo = GetRoomUserInfo(parm or arg1)
  if next(userinfo) then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/userInfoInteract"
    })
    GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", userinfo)
  end
  standReportEvent("1003", "CHAT_FLOAT", "Username", "click")
end
