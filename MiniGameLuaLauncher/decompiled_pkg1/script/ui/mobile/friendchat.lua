local m_FriendChatParam = {ListOffsetY = 96}
IsTrackBtnClick = false
CurrentTabIndex = 1
CurrentGroupIndex = 1
CurrentTabIndex_Group = 1
CurGroupMemberIndex = 1
local Max_Group_Number = 15
Max_Group_Member_Number = 500
Max_Group_Messages = 50
local msgUIList = {}
local GroupChatMsgFlagList = {}
local GroupChatMsgNotSendList = {}
local GroupChatMsgNotSendRedList = {}
local lastChoosedFriendIndex

function FriendChat_OpenFrame(framelevel, tableIndex)
  Log("FriendChat_OpenFrame:")
  if framelevel then
    getglobal("FriendChatFrame"):SetFrameLevel(framelevel)
  end
  tableIndex = tableIndex or 1
  FriendChat_FriendTabBtnTemplate_OnClick(tableIndex, true)
  getglobal("FriendChatFrame"):Show()
end

function FriendChat_OpenFrameByUin(framelevel, tableIndex, uin)
  FriendChat_OpenFrame(framelevel, tableIndex)
  if framelevel then
    getglobal("ChatEmojiFrameMask"):SetFrameLevel(framelevel + 900)
    getglobal("ChatEmojiFrame"):SetFrameLevel(framelevel + 1900)
    InitEmojis("ChatEmojiFrameEmojiBtn")
  end
  if not uin then
    return
  end
  if ChattingFriendUin ~= uin then
    Log("Enter:")
    ChattingFriendUin = uin
    getglobal("FriendChatFrameMainChat"):Show()
    if ChattingFriendUin == GetMiniCaptainUin() then
      getglobal("FriendChatFrameMainMiniCaption"):Show()
      getglobal("FriendChatFrameMainBottom"):Hide()
    else
      getglobal("FriendChatFrameMainMiniCaption"):Hide()
      getglobal("FriendChatFrameMainBottom"):Show()
    end
    friendservice.haveReadChatTips = true
    FrameChat_UpdateFriendList()
    ReqChatMessages(ChattingFriendUin)
    SetChatMessageReaded(ChattingFriendUin)
    UpdateRedTags()
    friendservice.save()
  end
end

function FriendChat_LoginRoomServer(bIsLan)
  print("FriendChat_LoginRoomServer, bIsLan = ", bIsLan)
  if AccountManager:loginRoomServer(bIsLan) then
    print("Successful:")
  end
end

function FriendChatFrameClose_OnClick()
  local uinBk = ChattingFriendUin
  getglobal("FriendChatFrame"):Hide()
  for i = 1, 50 do
    local uiModelView = getglobal("ChatMessagesMsg" .. i .. "ShareFrameModel")
    local tActorBody = uiModelView:getActorBody(0)
    if tActorBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        uiModelView:detachActorBody(tActorBody, 0)
      else
        tActorBody:detachUIModelView(uiModelView, 0)
      end
    end
  end
  local desid = uinBk
  local destype = "friend"
  if CurrentTabIndex == 2 then
    destype = "group"
    if friendservice.group and CurrentGroupIndex and friendservice.group[CurrentGroupIndex] then
      desid = friendservice.group[CurrentGroupIndex].groupid
    else
      desid = -1
    end
  end
  ReportReadMsgTimeForFriendAndGroup(desid, destype)
end

function FriendChatFrame_OnLoad()
  FriendChatFrame_AddGameEvent()
  FriendChat_FriendListLayout()
  FriendChat_GroupListLayout()
  FriendChat_TabBtnLayout()
  if #msgUIList == 0 then
    for i = 1, Max_Group_Messages do
      msgUIList[i] = getglobal("ChatMessagesMsg" .. i)
    end
  end
end

function FriendChatFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.UpdateRoom, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateRoom, context)
    arg1 = GameEventType.UpdateRoom
    FriendChatFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RsconnectResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RsconnectResult, context)
    arg1 = GameEventType.RsconnectResult
    FriendChatFrame_OnEvent()
  end)
end

function FriendChatFrame_OnEvent()
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  if getglobal("FriendFrame"):IsShown() then
    Log("FriendChatFrame_OnEvent:")
    if arg1 == "GIE_RSCONNECT_RESULT" then
      local ge = GameEventQue:getCurEvent()
      local result = ge.body.roomseverdata.result
      print("GIE_RSCONNECT_RESULT-from Friend result=", result)
      if result == 9 then
        if EnterHomeLandInfo and EnterHomeLandInfo.step == HomeLandInterativeStep.DONE then
          LogGameEvent("\232\191\155\229\133\165\229\174\182\229\155\173\232\191\135\231\168\139\228\184\173\228\184\141\229\138\160\229\133\165\229\136\171\231\154\132\230\136\191\233\151\180")
          return
        end
        InsertStandReportGameJoinParamArg({
          sceneid = "31",
          cardid = "FRIEND_CHAT_CONTENT",
          compid = "Card",
          standby2 = friendUin,
          standby4 = GetCloudServerZone()
        })
        GetInst("ReportGameDataManager"):NewGameJoinParam("31", "FRIEND_FRIEND_CONTENT", "Card")
        if not AccountManager:requestJoinWorld() then
          ShowGameTips(GetS(146), 3)
          return
        end
        local roomDesc = AccountManager:getIthRoom(0)
        local gamelabel = roomDesc and roomDesc.gamelabel or 0
        local statisticsParam = GetRoomParamByRoomDesc(roomDesc)
        StatisticsTools:joinRoom(false, gamelabel, SAID_JoinRoomEx, statisticsParam.roomID, statisticsParam.roomType, statisticsParam.roomOwnner)
        if roomDesc then
          if Room_Data.cur_password ~= "" then
            Room_Data.password_record[roomDesc.owneruin] = Room_Data.cur_password
            Room_Data.cur_password = ""
          end
          RoomInteractiveData.curMapwid = 0
          RoomInteractiveData.connect_mode = nil
          RoomInteractiveData.curRoomName = roomDesc.roomname
          local createType = AllRoomManager:GetRoomLabel(roomDesc.gamelabel, roomDesc.worldtype)
          RoomInteractiveData.cur_gameLabel = createType
        end
        reportGameJoinCall(1, roomDesc)
        ReportGameJoinLoadCall(1, roomDesc)
        if roomDesc and roomDesc.map_type then
          local cid = tostring(roomDesc.map_type)
          newlobby_SaveMapHistory(cid)
        end
        UIFrameMgr:hideAllFrame()
        ShowLoadingFrame()
      elseif result == 10 then
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(566), 3)
      elseif result == 11 then
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(567), 3)
        getglobal("LinkRoomPassWordFrame"):Show()
      elseif result == 12 then
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(568), 3)
      elseif result == 13 then
        ShowLoadLoopFrame(false)
        local detailreason = ge.body.roomseverdata.detailreason
        if detailreason == -3 then
          ShowGameTips(GetS(282), 3)
        elseif RoomErr_NetReqExecuteFail == detailreason then
          ShowGameTips(GetS(1101), 3)
        else
          ShowGameTips(GetS(4034, detailreason), 3)
        end
      elseif result == 14 then
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(8033), 3)
      elseif result == 15 then
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(573), 3)
      elseif result == 16 then
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(573), 3)
      elseif result == 17 then
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(3630), 3)
      elseif result == 18 then
        ShowLoadLoopFrame(false)
        ShowGameTips(GetS(10549), 3)
      end
    elseif arg1 == "GIE_UPDATE_ROOM" then
      if not IsTrackBtnClick then
        return
      end
      Log("GIE_UPDATE_ROOM:")
      local ge = GameEventQue:getCurEvent()
      local result = ge.body.room.result
      if result == 1 then
        FriendChat_OnRespFriendRoom()
      end
      IsTrackBtnClick = false
    end
  end
end

function FriendChatFrame_OnUpdate()
  if not getglobal("FriendFrame"):IsShown() then
    if NeedUpdateMyFriendList and getglobal("FriendChatFrame"):IsShown() then
    elseif NeedUpdateFollowingPlayers and getglobal(FriendMgr.DlgType_FollowingPlayers):IsShown() then
    elseif NeedUpdateAddingFriends and getglobal(FriendMgr.DlgType_AddingFriends):IsShown() then
    elseif not NeedUpdateQQAuthOrize or getglobal("FriendFrameQQAuthorizeFrame"):IsShown() then
    end
    UpdateShareMapDownBtnUI()
  end
end

function FriendChatFrame_OnShow()
  Friend_SetBoxDealMsg(false)
  HideNoneGroupInfo()
  InitMiniCaption()
  local eventTb = {}
  if friendservice.groupchat_switch then
    local str = #friendservice.group .. "/" .. Max_Group_Number
    getglobal("FriendChatFrameMainTab2Num"):SetText(str)
    eventTb.stanby1 = #friendservice.group
  else
    eventTb.stanby1 = #FriendMgr:GetOriginDataWithType(FriendMgr.DlgType_MyFriends)
  end
  if getglobal("FriendChatFrameMainFuncFrame"):IsShown() then
    getglobal("FriendChatFrameMainFuncFrame"):Hide()
  end
  getglobal("FriendChatFrameMainChatPatternBkg"):SetBlendAlpha(0.9)
  getglobal("FriendChatFrameMainEmptyTxt_NoneGroup1"):SetBlendAlpha(0.5)
  FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "-", "view", eventTb)
  if not isAbroadEvn() then
    FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Read", "view")
  end
  FriendChatFrameMainListRefreshUpdate()
  FriendChatFrame_SetChatTips()
end

function FriendChatFrame_OnHide()
  Friend_SetBoxDealMsg(true)
  getglobal("FriendChatFrame"):SetFrameLevel(810)
  for i = 1, 50 do
    local tActorBody = UIActorBodyManager:getChatShareBody(ChattingFriendUin, i)
    if tActorBody then
      local uiModelView = getglobal("ChatMessagesMsg" .. i .. "ShareFrameModel")
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        uiModelView:detachActorBody(tActorBody, 0)
        uiModelView:detachActorBody(tActorBody, 1)
      else
        tActorBody:detachUIModelView(uiModelView, 0)
        tActorBody:detachUIModelView(uiModelView, 1)
      end
    end
  end
  ChattingFriendUin = -1
end

function FriendChat_FriendListLayout()
  Log("FriendChat_FriendListLayout:")
  local boxUI = "FriendChatFrameMainList"
  local planeUI = boxUI .. "Plane"
  local y = 10
  for i = 1, 999 do
    local itemUI = boxUI .. "Item" .. i
    if not HasUIFrame(itemUI) then
      break
    end
    local item = getglobal(itemUI)
    item:SetPoint("top", planeUI, "top", 0, y)
    y = y + m_FriendChatParam.ListOffsetY
    local head = getglobal(itemUI .. "BasicInfoHead")
    head:Disable()
  end
end

function FriendChat_TabBtnLayout()
  local firstUI = "FriendChatFrameMainTab"
  local nameIDs = {209, 20610}
  for i = 1, 2 do
    local btnUI = firstUI .. i
    local name = getglobal(btnUI .. "Name")
    name:SetText(GetS(nameIDs[i]))
  end
end

function FriendChat_FriendTabBtnTemplate_OnClick(id, forceRefresh)
  if id then
  else
    id = this:GetClientID()
  end
  for i = 1, 2 do
    local firstUI = "FriendChatFrameMainTab"
    local btnUI = firstUI .. i
    local name = getglobal(btnUI .. "Name")
    local num = getglobal(btnUI .. "Num")
    local checked = getglobal(btnUI .. "Selected")
    if i == id then
      checked:Show()
      name:SetTextColor(255, 135, 26)
      num:SetTextColor(255, 135, 26)
    else
      checked:Hide()
      name:SetTextColor(142, 135, 120)
      num:SetTextColor(142, 135, 120)
    end
  end
  if not forceRefresh and CurrentTabIndex == id then
    return
  else
    CurrentTabIndex = id
    GetChatModel():SetChatType(id)
  end
  if id == 1 then
    HideNoneGroupInfo()
    getglobal("FriendChatFrameMainList"):Show()
    getglobal("FriendChatFrameMainGroupChatList"):Hide()
    if ChattingFriendUin == GetMiniCaptainUin() then
      getglobal("FriendChatFrameMainMiniCaption"):Show()
      getglobal("FriendChatFrameMainBottom"):Hide()
      getglobal("FriendChatFrameMainChatQuestionTip"):Show()
      if friendservice.chatMessages[ChattingFriendUin] and #friendservice.chatMessages[ChattingFriendUin] > 0 then
        getglobal("FriendChatFrameMainChatQuestionTip"):Hide()
      end
    else
      getglobal("FriendChatFrameMainChatQuestionTip"):Hide()
      getglobal("FriendChatFrameMainMiniCaption"):Hide()
      getglobal("FriendChatFrameMainBottom"):Show()
    end
    FrameChat_UpdateFriendList()
    UpdateChatMessages(true)
    for i = 1, MaxFriends do
      local itemUI = "FriendChatFrameMainListItem" .. i
      if HasUIFrame(itemUI) == false then
        break
      end
      local t_ShowFriendList = friendservice.myfriends
      if t_ShowFriendList and i <= #t_ShowFriendList then
        local fridData = t_ShowFriendList[i]
        if ChattingFriendUin == fridData.uin and not isAbroadEvn() then
          standReportEvent(31, "FRIEND_CHAT_CONTENT", "chat_user", "view", {
            standby1 = 1,
            standby3 = fridData.uin
          })
        end
      end
    end
  else
    getglobal("FriendChatFrameMainChatQuestionTip"):Hide()
    getglobal("FriendChatFrameMainList"):Hide()
    getglobal("FriendChatFrameMainGroupChatList"):Show()
    getglobal("FriendChatFrameMainBottom"):Show()
    getglobal("FriendChatFrameMainMiniCaption"):Hide()
    if #friendservice.group == 0 then
      getglobal("FriendChatFrameMainBottom"):Hide()
    else
      getglobal("FriendChatFrameMainBottom"):Show()
    end
    if friendservice.needReqForLastTenGroupChatMsg then
      friendservice.needReqForLastTenGroupChatMsg = false
      ReqLastTenGroupChatMessage()
    end
    StartReqestLordInfoThread()
  end
end

function FrameChat_UpdateFriendList(sort)
  print("FrameChat_UpdateFriendList:", sort)
  print(friendservice.myfriends)
  local count = 0
  local t_ShowFriendList = friendservice.myfriends
  if isShouQPlatform() then
    local tmpList = {}
    if IsShowQQFriendView() then
      local friendUinList = GetQQFriendList()
      for i = 1, #friendUinList do
        local uin = friendUinList[i]
        local fridData = GetQQFriendDataByUin(uin)
        if fridData then
          table.insert(tmpList, fridData)
        end
      end
    else
      tmpList = GetFriendList()
    end
    t_ShowFriendList = tmpList
  end
  local choosedFriendIndex
  table.sort(t_ShowFriendList, MyFriendListSorter)
  for index, value in ipairs(t_ShowFriendList) do
    local uin = value.uin
    if uin == GetMiniCaptainUin() then
      table.remove(t_ShowFriendList, index)
      table.insert(t_ShowFriendList, 1, value)
      break
    end
  end
  for i = 1, MaxFriends do
    local itemUI = "FriendChatFrameMainListItem" .. i
    if HasUIFrame(itemUI) == false then
      break
    end
    local fridUi = getglobal(itemUI)
    if i <= #t_ShowFriendList then
      count = count + 1
      local fridData = t_ShowFriendList[i]
      fridUi:Show()
      if fridData.needpull == 1 then
        UpdateFriendEntry(fridUi, nil)
        getglobal(itemUI .. "BasicInfoUin"):SetText(getShortUin(fridData.uin or 0))
      else
        UpdateFriendEntry(fridUi, fridData)
      end
      if not fridData.is_online and fridData.uin ~= GetMiniCaptainUin() then
        getglobal(itemUI .. "BasicInfoGenderIcon"):SetGray(true)
        getglobal(itemUI .. "BasicInfoHeadIcon"):SetGray(true)
        getglobal(itemUI .. "BasicInfoHeadFrameNormal"):SetGray(true)
        getglobal(itemUI .. "BasicInfoHeadFramePushedBG"):SetGray(true)
        getglobal(itemUI .. "BasicInfoHeadBkg"):SetGray(true)
        getglobal(itemUI .. "BasicInfoStatus"):SetTextColor(135, 132, 122)
        getglobal(itemUI .. "BasicInfoName"):SetTextColor(135, 132, 122)
        getglobal(itemUI .. "BasicInfoUin"):SetTextColor(135, 132, 122)
        getglobal(itemUI .. "BasicInfoBkg"):SetTextureTemplate("TemplateBigBkg12")
      else
        getglobal(itemUI .. "BasicInfoGenderIcon"):SetGray(false)
        getglobal(itemUI .. "BasicInfoHeadIcon"):SetGray(false)
        getglobal(itemUI .. "BasicInfoHeadFrameNormal"):SetGray(false)
        getglobal(itemUI .. "BasicInfoHeadFramePushedBG"):SetGray(false)
        getglobal(itemUI .. "BasicInfoHeadBkg"):SetGray(false)
        getglobal(itemUI .. "BasicInfoStatus"):SetTextColor(18, 162, 76)
        getglobal(itemUI .. "BasicInfoName"):SetTextColor(73, 70, 63)
        getglobal(itemUI .. "BasicInfoUin"):SetTextColor(73, 70, 63)
        getglobal(itemUI .. "BasicInfoBkg"):SetTextureTemplate("TemplateBigBkg6")
      end
      if fridData.uin == GetMiniCaptainUin() then
        choosedFriendIndex = 1
        getglobal(itemUI .. "BasicInfoGenderIcon"):Hide()
        getglobal(itemUI .. "BasicInfoStatus"):Hide()
      else
        getglobal(itemUI .. "BasicInfoGenderIcon"):Show()
        getglobal(itemUI .. "BasicInfoStatus"):Show()
      end
      if ChattingFriendUin == fridData.uin then
        choosedFriendIndex = i
        standReportEvent(31, "FRIEND_CHAT_CONTENT", "chat_user", "view", {
          standby1 = 1,
          standby3 = fridData.uin
        })
        getglobal(itemUI .. "BasicInfoChecked"):Show()
      else
        getglobal(itemUI .. "BasicInfoChecked"):Hide()
      end
    elseif fridUi:IsShown() then
      fridUi:Hide()
    end
  end
  local totalHeight = count * m_FriendChatParam.ListOffsetY + 10
  local FriendChatFrameMainList = getglobal("FriendChatFrameMainList")
  getglobal("FriendChatFrameMainListPlane"):SetHeight(math.max(totalHeight, FriendChatFrameMainList:GetRealHeight2()))
  FriendChat_SetFriendNumTxt()
end

function FriendChat_EnterChat(fridData, enterGroupDirectly)
  print("FriendChat_EnterChat:")
  print("ChattingFriendUin = " .. ChattingFriendUin)
  if not fridData or not fridData.uin then
    return
  end
  if ChattingFriendUin ~= fridData.uin then
    Log("Enter:")
    ChattingFriendUin = fridData.uin
    getglobal("FriendChatFrameMainChat"):Show()
    if ChattingFriendUin == GetMiniCaptainUin() then
      getglobal("FriendChatFrameMainMiniCaption"):Show()
      getglobal("FriendChatFrameMainBottom"):Hide()
      getglobal("FriendChatFrameMainChatQuestionTip"):Show()
      if friendservice.chatMessages[ChattingFriendUin] and #friendservice.chatMessages[ChattingFriendUin] > 0 then
        getglobal("FriendChatFrameMainChatQuestionTip"):Hide()
      end
      FriendChatFrameMiniCaption_OnShow()
    else
      getglobal("FriendChatFrameMainChatQuestionTip"):Hide()
      getglobal("FriendChatFrameMainMiniCaption"):Hide()
      getglobal("FriendChatFrameMainBottom"):Show()
    end
    friendservice.haveReadChatTips = true
    FrameChat_UpdateFriendList()
    if not enterGroupDirectly then
      threadpool:work(function()
        ReqChatMessages(ChattingFriendUin)
        SetChatMessageReaded(ChattingFriendUin)
        UpdateRedTags()
        friendservice.save()
        NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendChat, fridData.uin)
        NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendChat, nil, {
          opId = fridData.uin,
          isCancel = true
        })
        NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendAccept, fridData.uin)
        NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendAccept)
      end)
    end
  end
end

function FriendChat_BasicInfoTemplate_OnClick()
  local parentFrame = this:GetParentFrame()
  local index = parentFrame:GetClientID()
  local nCurrentFriendEntry = GetCurrentFriendEntry()
  local fridData = friendservice.myfriends[index]
  if isShouQPlatform() then
    if IsShowQQFriendView() then
      fridData = GetQQFriendDataByIndex(index)
    else
      fridData = GetFriendList()[index]
    end
  end
  UpdateChatMsgNotSendRedList(fridData.uin, false)
  if nCurrentFriendEntry ~= index then
    for i = 1, 50 do
      local uiModelView = getglobal("ChatMessagesMsg" .. i .. "ShareFrameModel")
      local udActorBody = uiModelView:getActorBody(0)
      if udActorBody then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          uiModelView:detachActorBody(udActorBody, 0)
        else
          udActorBody:detachUIModelView(uiModelView, 0)
        end
      end
    end
  end
  SetCurrentFriendEntry(index)
  print("kekeke FriendChat_BasicInfoTemplate_OnClick", fridData)
  if fridData and fridData.needpull and fridData.needpull < 3 then
    Log("222:")
    local uin = tonumber(fridData.uin)
    fridData.needpull = fridData.needpull + 1
    local code, ret = BuddyManager:query_friend_info(uin)
    if code == ErrorCode.OK then
      OnFriendInfo(ret)
      if fridData and fridData.uin ~= ChattingFriendUin then
        FriendChat_EnterChat(fridData)
      end
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
  elseif string.find(parentFrame:GetName(), "MainListItem") then
    Log("333:")
    if fridData and fridData.uin ~= ChattingFriendUin then
      ReportReadMsgTimeForFriendAndGroup(ChattingFriendUin, "friend")
      FriendChat_EnterChat(fridData)
    end
  end
end

function ShowOrHideFrames(frames, isshow)
  if frames == nil then
    return
  end
  for k, v in ipairs(frames) do
    if isshow then
      v:Show()
    else
      v:Hide()
    end
  end
end

function FriendChatFrameMainChatTipsTxt_OnClick()
  if IsOverseasVer() or isAbroadEvn() then
    OpenSafeTipsView()
  else
    Log("call FriendChatFrameMainChatTipsTxt_OnClick")
    JumpToAntiFraud()
  end
end

function FriendChatFrameMainBottomFuncBtn_OnClick()
  print("friendservice.groupchat_switch", friendservice.groupchat_switch)
  getglobal("FriendChatFrameMainFuncFrame"):Show()
  FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "view")
  local t_funcbutton = {
    [1] = {
      getglobal("FriendChatFrameMainFuncFrameDelBtn"),
      getglobal("FriendChatFrameMainFuncFrameFollowBtn"),
      getglobal("FriendChatFrameMainFuncFrameIgnoreBtn"),
      getglobal("FriendChatFrameMainFuncFrameCreateGroupChatBtn")
    },
    [2] = {
      getglobal("MainFuncFrameGroupDeleteBtn"),
      getglobal("MainFuncFrameGroupGotoTopBtn"),
      getglobal("MainFuncFrameGroupIgnoreBtn"),
      getglobal("MainFuncFrameGroupDetailBtn"),
      getglobal("MainFuncFrameAddToGroupChatBtn")
    }
  }
  ShowOrHideFrames(t_funcbutton[1], false)
  ShowOrHideFrames(t_funcbutton[2], false)
  local btnPoint = 10
  if CurrentTabIndex == 1 then
    if not friendservice.groupchat_switch then
      getglobal("FriendChatFrameMainFuncFrameCreateGroupChatBtn"):Hide()
    else
      btnPoint = btnPoint + 10
      getglobal("FriendChatFrameMainFuncFrameCreateGroupChatBtn"):Show()
      getglobal("FriendChatFrameMainFuncFrameCreateGroupChatBtn"):SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
      if not isAbroadEvn() then
        FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "view", {standby1 = 4})
      end
    end
    for i = 1, #friendservice.myfriends do
      if friendservice.myfriends[i].uin == ChattingFriendUin then
        if friendservice.myfriends[i].is_online then
          getglobal("FriendChatFrameMainFuncFrameIgnoreBtn"):Show()
          if not isAbroadEvn() then
            FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "view", {standby1 = 2})
          end
          btnPoint = btnPoint + 50 + 10
          getglobal("FriendChatFrameMainFuncFrameIgnoreBtn"):SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
          break
        end
        getglobal("FriendChatFrameMainFuncFrameIgnoreBtn"):Hide()
        break
      end
    end
    btnPoint = btnPoint + 50 + 10
    getglobal("FriendChatFrameMainFuncFrameFollowBtn"):Show()
    FriendChat_UpdateIgnoreBtnState()
    getglobal("FriendChatFrameMainFuncFrameFollowBtn"):SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
    if not isAbroadEvn() then
      FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "view", {standby1 = 3})
    end
    if isShouQPlatform() and IsShowQQFriendView() then
      getglobal("FriendChatFrameMainFuncFrameDelBtn"):Hide()
    else
      btnPoint = btnPoint + 50 + 10
      getglobal("FriendChatFrameMainFuncFrameDelBtn"):Show()
      if not isAbroadEvn() then
        FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "view", {standby1 = 1})
      end
      getglobal("FriendChatFrameMainFuncFrameDelBtn"):SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
    end
  elseif 0 < #friendservice.group then
    local groupData = friendservice.group[CurrentGroupIndex]
    local lordid = groupData.lord
    if AccountManager:getUin() == lordid then
      getglobal("MainFuncFrameGroupDeleteBtnName"):SetText(GetS(20638))
    else
      getglobal("MainFuncFrameGroupDeleteBtnName"):SetText(GetS(20637))
    end
    btnPoint = btnPoint + 10
    t_funcbutton[2][5]:SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
    t_funcbutton[2][5]:Show()
    FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "view", {standby1 = 4})
    btnPoint = btnPoint + 50 + 10
    t_funcbutton[2][4]:SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
    t_funcbutton[2][4]:Show()
    FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "view", {standby1 = 3})
    btnPoint = btnPoint + 50 + 10
    GroupChat_UpdateIgnoreBtnState()
    t_funcbutton[2][3]:SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
    t_funcbutton[2][3]:Show()
    btnPoint = btnPoint + 50 + 10
    GroupChat_UpdateGotoTopBtnState()
    t_funcbutton[2][2]:SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
    t_funcbutton[2][2]:Show()
    FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "view", {standby1 = 2})
    btnPoint = btnPoint + 50 + 10
    t_funcbutton[2][1]:SetPoint("bottom", "FriendChatFrameMainFuncFrameBkg", "bottom", 0, -btnPoint)
    t_funcbutton[2][1]:Show()
    FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "view", {standby1 = 1})
  end
  getglobal("FriendChatFrameMainFuncFrameBkg"):SetHeight(btnPoint + 50 + 20)
end

function FriendChat_UpdateIgnoreBtnState()
  Log("FriendChat_UpdateIgnoreBtnState:")
  local name = getglobal("FriendChatFrameMainFuncFrameIgnoreBtnName")
  if FriendFrame_GetIgnoreState(ChattingFriendUin) then
    name:SetText(GetS(9313))
  else
    name:SetText(GetS(9311))
  end
end

function FriendChatFrameMainBottomSeeBtn_OnClick()
  local needSave = false
  MessageBox(5, GetS(9317), function(btn)
    if btn == "left" then
      if CurrentTabIndex == 1 then
        for i = 1, #friendservice.myfriends do
          local fridData = friendservice.myfriends[i]
          if SetChatMessageReaded(fridData.uin, true) then
            needSave = true
          end
        end
        if needSave then
          friendservice.save()
        end
        UpdateRedTags()
      elseif #friendservice.group > 0 then
        for i = 1, #friendservice.group do
          local groupid = friendservice.group[i].groupid
          local length = 0
          if friendservice.groupmsg.msg[groupid] and friendservice.groupmsg.msg[groupid].list then
            length = #friendservice.groupmsg.msg[groupid].list
          end
          if 0 < length then
            friendservice.groupmsg.msg[groupid].lastReadTime = friendservice.groupmsg.msg[groupid].list[length].time
          end
          if SetGroupMessageUnReadedState(groupid, false) then
            needSave = true
          end
        end
        if needSave then
          friendservice.save()
        end
        friendservice.savegroup_msg_manual()
        UpdateGroupRedPoints()
      end
      local reportData = {
        standby1 = 1,
        standby2 = CurrentTabIndex or 1
      }
      FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Read", "click", reportData)
    end
  end)
end

function FriendChatFrameMainBottomEmojiBtn_OnClick()
  getglobal("ChatEmojiFrameMask"):Show()
  getglobal("ChatEmojiFrame"):SetPoint("bottomleft", "FriendChatFrameMainBottomEmojiBtn", "bottomleft", -45, -54)
  standReportEvent("31", "FRIEND_CHAT_CONTENT", "Expression", "view")
end

function FriendChatFrameMainBottomChatEdit_OnFocusLost()
end

function FriendChatFrameMainBottomChatEdit_OnEnterPressed()
  FriendChatSendBtn_OnClick()
end

function FriendChatSendBtn_OnClick()
  if not isAbroadEvn() then
    FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Chat", "click", {
      standby1 = 1,
      standby2 = CurrentTabIndex or 1
    })
  end
  local funType = AccountSafetyCheck.FunType.FRIEND_CHAR
  if CurrentGroupIndex and CurrentTabIndex ~= 1 and CurrentGroupIndex ~= 0 then
    funType = AccountSafetyCheck.FunType.GROUPS_CHAR
  end
  if false == AccountSafetyCheck:FunCheck(funType, FriendChatSendBtn_OnClick) then
    return
  end
  if ns_data.IsGameFunctionProhibited("ch", 9789, 9802) then
    return
  end
  if getglobal("FriendChatFrame"):IsShown() then
    if if_open_OnlineFilterCheckSwitch() and isQQGamePc() then
      FriendChatInQQGameSendBtn_OnClick()
    else
      FriendChatFrameMainBottomSendBtn_OnClick()
    end
  end
end

function FriendChatFrameMainBottomSendBtn_OnClick()
  if not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.FRIEND_CHAT_MSG) then
    return
  end
  local text = getglobal("FriendChatFrameMainBottomChatEdit"):GetText()
  if CheckFilterString(text) then
    getglobal("FriendChatFrameMainBottomChatEdit"):SetText("")
    return
  end
  if CurrentTabIndex == 1 then
    if string_trim(text) ~= "" and ChattingFriendUin > 1000 then
      standReportEvent(31, "FRIEND_CHAT_CONTENT", "msg_send", "click", {standby2 = 1, standby3 = ChattingFriendUin})
      ReqSendChatMessage(AccountManager:getUin(), ChattingFriendUin, text)
    end
  elseif CurrentGroupIndex and CurrentGroupIndex ~= 0 then
    if string_trim(text) == "" then
      return
    end
    if CheckGroupChatForbbiden() then
      return
    end
    local groupid = friendservice.group[CurrentGroupIndex].groupid
    local uin = AccountManager:getUin()
    if friendservice.group[CurrentGroupIndex].forbiddenList[uin] then
      ShowGameTips(GetS(20622))
    else
      standReportEvent(31, "FRIEND_CHAT_CONTENT", "msg_send", "click", {
        standby2 = 2,
        standby3 = friendservice.group[CurrentGroupIndex].groupname
      })
      ReqSendGroupChatMessage(groupid, text)
    end
  end
  getglobal("FriendChatFrameMainBottomChatEdit"):SetText("")
end

function FriendChatInQQGameSendBtn_OnClick()
  local text = getglobal("FriendChatFrameMainBottomChatEdit"):GetText()
  
  local function callback(ret)
    local afterchecklist = JSON:decode(ret)
    print("afterchecklist = ", afterchecklist)
    local text_result_list_ = afterchecklist.text_result_list_
    local check_ret_ = text_result_list_[1].check_ret_
    print("check_ret_ = ", check_ret_)
    if check_ret_ == 1 then
      getglobal("FriendChatFrameMainBottomChatEdit"):SetText("")
      ShowGameTips(GetS(10544))
      return
    end
    FriendChatFrameMainBottomSendBtn_OnClick()
  end
  
  local textlist = {
    [1] = text
  }
  ReqOnlineFilterCheck(callback, 1, textlist)
end

function FriendChatFrameMainFuncFrame_OnClick()
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
end

function FriendChatFrameMainFuncFrame_OnShow()
  if not isAbroadEvn() then
    FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "view")
  end
end

function FriendChatFrameMainFuncFrameDelBtn_OnClick()
  Log("ChattingFriendUin = " .. ChattingFriendUin)
  MyFriend_DeleteFriendByUin(ChattingFriendUin)
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "click", {standby1 = 1})
end

function FriendChatFrameMainFuncFrameIgnoreBtn_OnClick()
  FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "click", {standby1 = 3})
  if FriendFrame_GetIgnoreState(ChattingFriendUin) then
    FriendChat_SetIgnoreState(ChattingFriendUin, false)
  else
    FriendChat_SetIgnoreState(ChattingFriendUin, true)
  end
  FriendChat_UpdateIgnoreBtnState()
  NeedUpdateMyFriendList = true
end

function FriendChat_LoadIgnoreHistory()
  if ns_data.friend_ignore_list then
  else
    ns_data.friend_ignore_list = getkv("fil", "fil") or {}
  end
end

function FriendChat_SetIgnoreState(uin, bState)
  Log("FriendChat_SetIgnoreState:")
  if uin then
    Log("uin = " .. uin)
    FriendChat_LoadIgnoreHistory()
    ns_data.friend_ignore_list[uin] = {}
    ns_data.friend_ignore_list[uin].state = bState
    setkv("fil", ns_data.friend_ignore_list, "fil")
  end
end

function FriendChat_ChangeIgnoreState(uin)
  Log("FriendChat_ChangeIgnoreState:")
  if uin then
    Log("uin = " .. uin)
    FriendChat_LoadIgnoreHistory()
    local state = FriendFrame_GetIgnoreState(uin)
    state = not state
    FriendChat_SetIgnoreState(uin, state)
  end
end

function FriendFrame_GetIgnoreState(uin)
  if uin then
    FriendChat_LoadIgnoreHistory()
    if ns_data.friend_ignore_list then
      for k, v in pairs(ns_data.friend_ignore_list) do
        if k == uin then
          print("[FriendFrame_GetIgnoreState]finded: uin=", uin, v.state)
          return v.state
        end
      end
    end
  end
  return false
end

function CreateFriendRoomRequest(_path)
  local _server = AccountManager:getRoomServerUrl()
  local builder = {
    server = _server,
    path = _path,
    url = _server .. _path,
    authparams = "",
    addparam = function(self, name, value, url_escape)
      if #self.authparams > 0 then
        self.url = self.url .. "&"
        self.authparams = self.authparams .. "&"
      else
        self.url = self.url .. "?"
      end
      if url_escape then
        self.url = self.url .. name .. "=" .. gFunc_urlEscape(value)
      else
        self.url = self.url .. name .. "=" .. value
      end
      self.authparams = self.authparams .. name .. "=" .. value
      return self
    end,
    finish = function(self)
      local md5 = gFunc_getmd5(self.authparams .. "f5711eb1640712de051e5aedc35329c3")
      self.url = self.url .. "&auth=" .. md5
      print("friend req = " .. self.url)
      return self.url
    end
  }
  return builder
end

function FriendChatFrameMainFuncFrameFollowBtn_OnClick()
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "click", {standby1 = 2})
  FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "MoreFollow", "click", {
    standby4 = GetCloudServerZone(),
    object_uin = ChattingFriendUin
  })
  InsertStandReportGameJoinParamArg({
    sceneid = "31",
    cardid = "FRIEND_CHAT_CONTENT",
    compid = "MoreFollow"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("31", "FRIEND_CHAT_CONTENT", "MoreFollow")
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    return
  end
  IsTrackBtnClick = true
  GetInst("ReportPathMgr"):SetFollowUin(ChattingFriendUin)
  FriendChat_ReqFriendRoomByUin(ChattingFriendUin)
end

local errCode = -1

function SetErrCode(code)
  errCode = code
end

function GetFriendRoomPlayers(uin)
  local ret = GetInst("RoomService"):ReqQueryFriendRoom(uin, {outtime = 15, showLoadLoop = true})
  if ret and ret.result == 0 then
    local owner_uin = ret.owner_uin
    print("Harkey131 GetFriendRoomPlayers ret: ", ret)
    local roomInfo = GetInst("RoomService"):ReqRoomInfoByUinSync(uin, owner_uin)
    if roomInfo then
      return roomInfo.cur_count
    end
  else
    local isOk, ret = pcall(function()
      local roomDesc = GetInst("RoomService"):ReqQuickUpPlayerRoomInfo(uin)
      if roomDesc then
        print("Harkey14 roomDesc: ", roomDesc)
        return roomDesc.player_num
      end
    end)
  end
  return 1
end

function FriendChat_ReqFriendRoomByUin(uin, userdata)
  local checker_uin = AccountManager:getUin()
  if IsUserOuterChecker(checker_uin) and not DeveloperAdCheckerUser(checker_uin) then
    tryReport_JoinByInvite_fail({
      errorCode = "outer checker"
    })
    ShowGameTips(GetS(100300), 3)
    return
  end
  print("FriendChat_ReqFriendRoomByUin: " .. uin)
  local fridData = GetFriendDataByUin(uin)
  local roomID
  if fridData and not fridData.is_online then
    tryReport_JoinByInvite_fail({errorCode = "offline"})
    return
  end
  if fridData and fridData.ingame_exdata then
    roomID = fridData.ingame_exdata.roomID
  end
  local roomType = GetInst("RoomService"):GetRoomTypeByID(roomID)
  local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(uin)
  if homeWorldId == roomID then
    EnterFriendHomeMap(uin)
    return
  end
  local roomTypeErrMsg = tostring(uin) .. "," .. tostring(roomID) .. "," .. tostring(roomType) .. ";"
  if roomType == AllRoomManager.RoomType.Normal then
    local roomlist, loginSuc = GetInst("RoomService"):ReqRoomListByUinSync(tonumber(roomID), -1, true, {connect_mode = "any"})
    roomlist = roomlist or {}
    if not loginSuc then
      ShowGameTips(GetS(146), 3)
      roomTypeErrMsg = roomTypeErrMsg .. "login failed;"
      tryReport_JoinByInvite_fail({
        errorCode = "normal, login roomserver failed"
      })
    end
    local roomDesc = roomlist[1]
    if roomDesc then
      GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
      IsTrackBtnClick = false
      return
    else
      roomTypeErrMsg = roomTypeErrMsg .. "no desc;"
    end
  elseif roomType == AllRoomManager.RoomType.CloudServer then
    if fridData and fridData.ingame_exdata and fridData.ingame_exdata.isCloudArchive then
      local roomUin, rid = getRoomUinAndRoomID(roomID)
      InsertStandReportGameOpenParamArg({
        sceneid = 31,
        cardid = "FRIEND_FRIEND_CONTENT",
        compid = "Follow"
      })
      GetInst("CloudArchiveService"):ReqLoadCloudArchiveInfo(roomUin, roomID, function(roomInfo)
        SetEnterMainMenuBy("Friends")
        GetInst("CloudArchiveService"):EnterCloudArchiveGame(roomInfo)
      end)
      return
    else
      local roomUin, rid = getRoomUinAndRoomID(roomID)
      if roomUin and rid then
        local roomlist, loginSuc = GetInst("RoomService"):ReqRoomListByUinSync(roomUin, rid, true, {connect_mode = "any"})
        roomlist = roomlist or {}
        if not loginSuc then
          ShowGameTips(GetS(146), 3)
          roomTypeErrMsg = roomTypeErrMsg .. "login failed;"
          tryReport_JoinByInvite_fail({
            errorCode = "CloudServer, login roomserver failed"
          })
        end
        local roomDesc = roomlist[1]
        if roomDesc then
          GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
          IsTrackBtnClick = false
          return
        else
          roomTypeErrMsg = roomTypeErrMsg .. "no desc;"
        end
      end
    end
  elseif roomType == AllRoomManager.RoomType.QuickupCloudServer then
    local csroomdesc = GetInst("RoomService"):ReqQueryQuickupCSRoom(roomID)
    if csroomdesc then
      csroomdesc.lcl_outTime = os.time() + 3
      errCode = -1
      GetInst("RoomService"):EnterRoomByDesc(index, false, csroomdesc)
      IsTrackBtnClick = false
      if errCode ~= -1 then
        ShowGameTips("errCode " .. errCode)
      end
      return
    else
      roomTypeErrMsg = roomTypeErrMsg .. "no desc;"
    end
  end
  local ret = GetInst("RoomService"):ReqQueryFriendRoom(uin, {outtime = 15, showLoadLoop = true})
  if ret and ret.result == 0 then
    local map_type = ret.map_type
    local owner_uin = ret.owner_uin
    roomTypeErrMsg = roomTypeErrMsg .. "owner=" .. tostring(owner_uin) .. ";"
    local roomDesc
    local roomlist, loginSuc = GetInst("RoomService"):ReqRoomListByUinSync(owner_uin, -1, true, {connect_mode = "any"})
    roomlist = roomlist or {}
    if not loginSuc then
      ShowGameTips(GetS(146), 3)
      roomTypeErrMsg = roomTypeErrMsg .. "login failed2;"
      tryReport_JoinByInvite_fail({
        errorCode = "step2, login roomserver failed"
      })
    else
      roomDesc = roomlist[1]
    end
    if roomlist.errorTip and roomlist.errorTip ~= "" then
      roomTypeErrMsg = roomTypeErrMsg .. "reqerr:" .. roomlist.errorTip .. ";"
    end
    if roomDesc then
      local friendCanTraceValue = RoomInteractiveData.RoomInfoMgr:getFridTraceVale(ret.can_trace)
      roomDesc.can_trace = ret.can_trace or 0
      local firdIsOwner = owner_uin == uin
      local roomType = GetInst("RoomService"):GetRoomType(roomDesc)
      roomTypeErrMsg = roomTypeErrMsg .. "rt2:" .. tostring(roomType) .. ";"
      if friendCanTraceValue == 1 and owner_uin ~= uin then
        local ownerRet = GetInst("RoomService"):ReqQueryFriendRoom(owner_uin, {outtime = 15, showLoadLoop = true})
        if ownerRet and ownerRet.result == 0 then
          roomDesc.can_trace = ownerRet.can_trace or 0
        end
        roomTypeErrMsg = roomTypeErrMsg .. "not owner;"
      end
      local ingame_exdata = RoomInteractiveData.RoomInfoMgr:parseRoomDescToShare(roomDesc, firdIsOwner)
      if ingame_exdata.canFriendTrace then
        threadpool:work(function()
          statisticsGameEventNew(6003, owner_uin, map_type)
        end)
        GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
        IsTrackBtnClick = false
        return
      else
        roomTypeErrMsg = roomTypeErrMsg .. "canttrace " .. tostring(roomDesc.can_trace) .. "," .. tostring(roomDesc.owner_can_trace) .. ";"
      end
    end
  else
    roomTypeErrMsg = roomTypeErrMsg .. "no desc2;"
  end
  if uin and roomID and string.len(roomID) >= 36 then
    roomTypeErrMsg = roomTypeErrMsg .. "try quickup;"
    local isOk, ret = pcall(function()
      local roomDesc = GetInst("RoomService"):ReqQuickUpPlayerRoomInfo(uin)
      if roomDesc then
        roomDesc.lcl_outTime = os.time() + 3
        errCode = -1
        GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
        if errCode ~= -1 then
          ShowGameTips("errCode " .. errCode)
        end
        return true
      end
    end)
    if isOk and ret then
      IsTrackBtnClick = false
      return
    else
      roomTypeErrMsg = roomTypeErrMsg .. ",failed," .. tostring(isOk) .. "," .. tostring(ret)
    end
  end
  tryReport_JoinByInvite_fail({errorCode = roomTypeErrMsg})
  ShowGameTips(GetS(9319), 3)
  IsTrackBtnClick = false
end

function FriendChat_RespFriendRoomByUin(retstr, userdata)
  ShowLoadLoopFrame(false)
  local ret = JSON:decode(retstr)
  print("FriendChat_RespFriendRoomByUin ", ret)
  if ret and ret.result == 0 then
    if G_CheckABTestSwitchOfAllCloud() then
      ShowGameTips("\229\138\160\229\133\165\229\164\177\232\180\165", 3)
      tryReport_JoinByInvite_fail({errorCode = "joinFaile"})
      return
    end
    print(ret)
    local map_type = ret.map_type
    local owner_uin = ret.owner_uin
    local can_trace = ret.can_trace
    print("map_type = ", map_type, "owner_uin = ", owner_uin)
    if can_trace and can_trace == 1 then
      print("FriendChat_RespFriendRoomByUin:111:")
      ShowLoadLoopFrame(true, "file:friendchat -- func:FriendChat_RespFriendRoomByUin")
      if AccountManager:requestRoomListByUin(owner_uin) then
        ShowLoadLoopFrame(false)
        threadpool:work(function()
          statisticsGameEventNew(6003, owner_uin, map_type)
        end)
      else
        ShowGameTips(GetS(146), 3)
        tryReport_JoinByInvite_fail({errorCode = 146})
      end
    else
      print("FriendChat_RespFriendRoomByUin:222:")
      ShowGameTips(GetS(9331), 3)
      tryReport_JoinByInvite_fail({errorCode = 9331})
      IsTrackBtnClick = false
    end
    return
  end
  errCode = -1
  if userdata and userdata.desuin then
    local isOk, ret = pcall(function()
      local roomDesc = GetInst("RoomService"):ReqQuickUpPlayerRoomInfo(userdata.desuin)
      if roomDesc then
        roomDesc.lcl_outTime = os.time() + 3
        GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
        return true
      else
        print("Harkey roomDesc is null")
      end
    end)
    if isOk and ret then
      return
    end
  else
    standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
      standby3 = "userdata or desuin is nil"
    })
    print("Harkey userdata or desuin is null")
  end
  tryReport_JoinByInvite_fail({errorCode = 9319})
  IsTrackBtnClick = false
  if userdata and userdata.btnUI then
    local btn = getglobal(userdata.btnUI)
    local parentUI = btn:GetParentFrame():GetName()
    local statue = getglobal(parentUI .. "BasicInfoStatus")
    if errCode ~= -1 then
      ShowGameTips("errCode " .. errCode)
      print("Harkey errCode: ", errCode)
      statue:SetText(GetS(4715))
    else
      ShowGameTips(GetS(9319), 3)
      statue:SetText(GetS(9316))
      btn:Hide()
      btn:SetClientID(1)
    end
  end
end

function FriendChat_OnRespFriendRoom()
  Log("FriendChat_OnRespFriendRoom:")
  local roomNum = AccountManager:getNumRoom()
  if 0 < roomNum then
    Log("roomNum = " .. roomNum)
    local roomDesc = AccountManager:getIthRoom(0)
    if roomDesc then
      local cid = g_getCidByroomDesc(roomDesc)
      GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eCid, cid)
      if roomDesc.connect_mode == 0 then
        Log("111:")
        CurChooseRoomIdx = 1
        if roomDesc.password and roomDesc.password ~= "" then
          Log("222:")
          print(Room_Data.password_record)
          if Room_Data.password_record[roomDesc.owneruin] then
            Log("444:")
            LinkRoomStartGame(Room_Data.password_record[roomDesc.owneruin])
          else
            getglobal("LinkRoomPassWordFrame"):Show()
          end
        else
          Log("333:")
          LinkRoomStartGame("")
        end
      else
        ShowGameTips(GetS(9319), 3)
        tryReport_JoinByInvite_fail({errorCode = 9319})
      end
    else
      ShowGameTips(GetS(25828), 3)
      tryReport_JoinByInvite_fail({errorCode = 25828})
    end
  else
    tryReport_JoinByInvite_fail({
      errorCode = "roomNum is 0"
    })
  end
end

function MyFriendEntryTemplateTrackBtn_OnClick()
  if _G.using_friend_tracking then
    return
  end
  local parentFrame = this:GetParentFrame()
  local fridData, _ = FriendMgr:GetDataWithID(FriendMgr.DlgType_MyFriends, FriendMgr:GetItemStringID(parentFrame))
  if fridData and fridData.ingame_exdata and not fridData.ingame_exdata.canJoin then
    local fd = GetFriendDataByUin(tonumber(fridData.ingame_exdata.roomID))
    local isFull = false
    if fd then
      isFull = tonumber(fd.ingame_exdata.curPlayer) == tonumber(fd.ingame_exdata.maxPlayerNum)
    else
      isFull = tonumber(fridData.ingame_exdata.curPlayer) == tonumber(fridData.ingame_exdata.maxPlayerNum)
    end
    if isFull then
      ShowGameTips(GetS(55134))
    else
      ShowGameTips(GetS(55136))
    end
    return
  end
  _G.using_friend_tracking = true
  local loopTag = "TemplateTrackBtn_OnClick "
  ShowLoadLoopFrame2(true, loopTag, 10)
  local friendUin = fridData and fridData.uin or nil
  statisticsGameEventNew(6002, friendUin or 0)
  local ingame_exdata = fridData.ingame_exdata
  if GetInst("SocialHallDataMgr") and ingame_exdata and ingame_exdata.isSocialHallRoom then
    if (tonumber(ingame_exdata.curPlayerNum) or 0) >= (tonumber(ingame_exdata.maxPlayerNum) or 0) then
      ShowGameTips(GetS(55134))
      ShowLoadLoopFrame2(false, loopTag)
      _G.using_friend_tracking = nil
      return
    end
    GetInst("SocialHallDataMgr"):RecordSocialRoom(ingame_exdata.roomtype, ingame_exdata.roomID)
    local rptInfo = {
      sceneid = 31,
      cardid = "FRIEND_FRIEND_CONTENT",
      compid = "Follow"
    }
    GetInst("SocialHallDataMgr"):ReqjoinDesSocialScene(ingame_exdata.roomID, rptInfo)
    _G.using_friend_tracking = nil
    return
  end
  GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eJoinByFriend, {
    sID = 31,
    cID = "FRIEND_FRIEND_CONTENT",
    oID = "Follow",
    event = "click",
    uin = friendUin,
    cloudServerZone = GetCloudServerZone()
  })
  FriendMgr:ReportFriendStandData("FRIEND_LIST", "Card", "click", {standby3 = friendUin})
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    tryReport_JoinByInvite_fail({errorCode = "ingame"})
    local reportData = {
      standby1 = 2,
      standby2 = ErrorCode.FAILED
    }
    if not isAbroadEvn() then
      FriendMgr:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "Card", "click", reportData)
    end
    ShowLoadLoopFrame2(false, loopTag)
    _G.using_friend_tracking = nil
    return
  end
  if fridData then
    print("OK:")
    local userdata = {
      btnUI = this:GetName()
    }
    IsTrackBtnClick = true
    standReportEvent(31, "FRIEND_FRIEND_CONTENT", "room_invite_error", "active", {
      standby1 = tostring(fridData.is_ingame) .. fridData.uin
    })
    FriendChat_ReqFriendRoomByUin(fridData.uin, userdata)
    SetEnterMainMenuBy("Friends")
  else
    GetInst("blackboardMgr"):clear(GameEnum.eBlackboardKey.eJoinByFriend)
  end
  GetInst("ReportPathMgr"):SetFollowUin(fridData.uin)
  InsertStandReportGameJoinParamArg({
    sceneid = 31,
    cardid = "FRIEND_FRIEND_CONTENT",
    compid = "Follow"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("31", "FRIEND_FRIEND_CONTENT", "Follow")
  _G.using_friend_tracking = nil
  ShowLoadLoopFrame2(false, loopTag)
  if setReportParamsCache then
    setReportParamsCache("31", "FRIEND_FRIEND_CONTENT", "Follow", g_stat_game_src.friend_follow_to_join)
  end
end

function MyFriendEntryTemplateTeamupBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local uin = FriendMgr:GetItemStringID(parentFrame)
  if uin == GetMiniCaptainUin() then
    return
  end
  local fridData, _ = FriendMgr:GetDataWithID(FriendMgr.DlgType_MyFriends, uin)
  if not fridData then
    return
  end
  local bInGaming = fridData.is_ingame or false
  if bInGaming then
    return
  end
  local bOnline = fridData.is_online or false
  if not bOnline then
    return
  end
  local bInteam = fridData.is_inteam or false
  local teamupSer = GetInst("TeamupService")
  if bInteam then
    local myVer = math.floor(GetClientInfo():clientVersion() / 256)
    local friendVer = math.floor(fridData.clt_ver / 256)
    local diffResult = FriendMgr:DiffTwoVersionFunc(myVer, friendVer)
    if diffResult ~= 0 then
      ShowGameTips(GetS(diffResult))
      return
    end
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    local curMembersNum = 1
    local teamNum = 4
    if fridData.inteam_exdata then
      if fridData.inteam_exdata.curMembersNum then
        curMembersNum = tonumber(fridData.inteam_exdata.curMembersNum)
      end
      if fridData.inteam_exdata.teamNum then
        teamNum = tonumber(fridData.inteam_exdata.teamNum)
      end
    end
    if teamNum == curMembersNum then
      ShowGameTips(GetS(111361))
      return
    end
    local joinType = 1
    local from = 1
    local teamId = 0
    if fridData.inteam_exdata and fridData.inteam_exdata.teamId then
      teamId = fridData.inteam_exdata.teamId
    end
    local param = {team_id = teamId}
    GetInst("TeamupPreSetService"):ReqJoinTeamSync(param, joinType, 1)
    standReportEvent("31", "FRIEND_FRIEND_CONTENT", "TeamFollowButton", "click", {standby1 = teamId})
  else
    local myVer = math.floor(GetClientInfo():clientVersion() / 256)
    local friendVer = math.floor(fridData.clt_ver / 256)
    local diffResult = FriendMgr:DiffTwoVersionFunc(myVer, friendVer)
    if diffResult ~= 0 then
      ShowGameTips(GetS(diffResult))
      return
    end
    local bInvited = FriendMgr:IsMemberInvitedToTeam(uin)
    if bInvited then
    else
      local sb1 = 1
      if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
        local members = teamupSer:GetTeamupData()
        if not members or 4 <= #members then
          ShowGameTips(GetS(26037))
          return
        end
        teamupSer:reqTeamInvite(uin)
        FriendMgr:SetFriendInvitedUin(uin)
        sb1 = 1
      else
        GetInst("TeamupInterface"):CreateTeamAndInviteFriend(uin)
        sb1 = 2
      end
      standReportEvent("31", "FRIEND_FRIEND_CONTENT", "TeamInvitationButton", "click", {standby1 = sb1, standby2 = uin})
    end
  end
end

function OnUpdateRoomErr(errMsg)
  if errMsg then
    FriendMgr:ReportFriendStandData("FRIEND_LIST", "Card", "client_room_err", {standby3 = errMsg})
  end
end

local MiniCaptionTypeIndex

function MiniCaptionQuestionBtnTemplate_OnClick()
  local a = this:GetClientString()
  local msg = {
    uin = GetMiniCaptainUin(),
    text = a,
    time = os.time()
  }
  AddChatMessage(msg.uin, msg)
  UpdateChatMessages(true)
  getglobal("FriendChatFrameMainMiniCaptionQuestion"):Hide()
end

function UpdateMiniCaptionQuestions()
  ShowLoadLoopFrame(false)
  local fqa_index = MiniCaptionTypeIndex
  if MiniCaptionTypeIndex == 2 then
    fqa_index = 1
  end
  local arrowIndex = MiniCaptionTypeIndex
  if not IsOpenGotoNewVersionGame() then
    arrowIndex = arrowIndex - 1
  end
  if ChattingFriendUin == GetMiniCaptainUin() then
    if ns_advert.server_fqa and #ns_advert.server_fqa > 0 then
      local t = ns_advert.server_fqa[fqa_index]
      for i = 1, 10 do
        local btn = getglobal("FriendChatFrameMainMiniCaptionQuestionBtn" .. i)
        if i <= #t then
          btn:Show()
          getglobal(btn:GetName() .. "Name"):SetText(t[i].q)
          btn:SetClientString(t[i].a)
        else
          btn:Hide()
        end
      end
      getglobal("FriendChatFrameMainMiniCaptionQuestion"):Show()
      getglobal("FriendChatFrameMainMiniCaptionQuestionArrow"):SetPoint("topleft", "FriendChatFrameMainMiniCaptionQuestion", "bottomleft", 30 + (arrowIndex - 1) * 180, 0)
      if GetInst("MiniUIManager") then
        GetInst("MiniUIManager"):PushNoMvcUIViewTemplateToHistory("FriendChatFrameMainMiniCaptionQuestion")
      end
    else
      ShowGameTips(GetS(146), 3)
    end
  end
end

function InitMiniCaption()
  local t_TypeSid = {
    110106,
    3519,
    3521,
    30016
  }
  for i = 1, 4 do
    getglobal("FriendChatFrameMainMiniCaptionTypeBtn" .. i .. "Name"):SetText(GetS(t_TypeSid[i]))
  end
  if not IsOpenGotoNewVersionGame() then
    getglobal("FriendChatFrameMainMiniCaptionTypeBtn1"):Hide()
    getglobal("FriendChatFrameMainMiniCaptionTypeBtn2"):SetPoint("topleft", "FriendChatFrameMainMiniCaption", "topleft", 0, 0)
  else
    getglobal("FriendChatFrameMainMiniCaptionTypeBtn1"):Show()
    getglobal("FriendChatFrameMainMiniCaptionTypeBtn2"):SetPoint("topleft", "FriendChatFrameMainMiniCaptionTypeBtn1", "topright", 16, 0)
  end
  for i = 1, 5 do
    for j = 1, 2 do
      local index = 2 * (i - 1) + j
      local btn = getglobal("FriendChatFrameMainMiniCaptionQuestionBtn" .. index)
      btn:SetPoint("topleft", "FriendChatFrameMainMiniCaptionQuestion", "topleft", (j - 1) * 288 + 20, (i - 1) * 57 + 19)
    end
  end
end

function MiniCaptionTypeBtnTemplate_OnClick(index)
  if index then
  else
    index = this:GetClientID()
  end
  MiniCaptionTypeIndex = index
  if getglobal("FriendChatFrameMainMiniCaptionQuestion"):IsShown() then
    getglobal("FriendChatFrameMainMiniCaptionQuestion"):Hide()
  elseif index == 1 then
    GotoDownloadNewVersionGame(1)
    FriendMgr:ReportFriendStandData("FRIEND_CHAT_DEFAULT", "Update", "click")
  elseif index == 4 then
    local new_player_wiki = ns_version.new_player_wiki
    if new_player_wiki and new_player_wiki.url then
      open_http_link(new_player_wiki.url, "posting")
    end
    FriendMgr:ReportFriendStandData("FRIEND_CHAT_DEFAULT", "NewData", "click")
    return
  elseif index then
    if index == 2 then
      FriendMgr:ReportFriendStandData("FRIEND_CHAT_DEFAULT", "NewQuestion", "click")
    elseif index == 3 then
      FriendMgr:ReportFriendStandData("FRIEND_CHAT_DEFAULT", "ContactUs", "click")
    end
    Log("MiniCaptionTypeBtnTemplate_OnClick: index = " .. index)
    if ns_advert.server_fqa then
      UpdateMiniCaptionQuestions()
    else
      ShowLoadLoopFrame(true, "file:friendchat -- func:MiniCaptionTypeBtnTemplate_OnClick")
      WWW_file_getFQA(UpdateMiniCaptionQuestions)
    end
  end
end

function FriendChat_GetOnlineNum()
  Log("FriendChat_GetOnlineNum:")
  local sumNum = 0
  if friendservice and friendservice.myfriends then
    for i = 1, #friendservice.myfriends do
      if friendservice.myfriends[i].is_online then
        sumNum = sumNum + 1
      end
    end
  end
  return sumNum
end

function FriendChat_SetFriendNumTxt()
  local txt = getglobal("FriendChatFrameMainTab1Num")
  local onlineNum = FriendChat_GetOnlineNum()
  local sumNum = #friendservice.myfriends
  local str = onlineNum .. "/" .. sumNum
  txt:SetText(str)
end

local t_friendsInvitable = {}

function MyGroups_OnSwitchIn()
  if friendservice.groupchat_switch then
    UpdateMyGroupsListLayout()
  end
  local reportData = {
    standby1 = #FriendMgr:GetOriginDataWithType(FriendMgr.DlgType_MyGroups)
  }
  FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "-", "view", reportData)
  if not isAbroadEvn() then
    FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "AddGroup", "view")
  end
end

function UpdateMyGroupsListLayout()
  if FriendFrame_CurTabIndex ~= 2 then
    return
  end
  NeedUpdateMyGroupList = false
  SortGroupListByLastChatTime()
  print("UpdateMyGroupsListLayout", friendservice.group)
  if #friendservice.group > 0 and not getglobal(FriendMgr.DlgType_MyGroups):IsShown() then
    getglobal(FriendMgr.DlgType_MyGroups):Show()
  end
  local dlgType = FriendMgr.DlgType_MyGroups
  FriendMgr:SetDataWithType(dlgType, FriendMgr:GetOriginDataWithType(dlgType))
  FriendMgr:RefreshListView(dlgType)
  local count = #FriendMgr:GetDataWithType(dlgType)
  FriendMgr:RefreshListEmptyView(dlgType, count <= 0)
end

function MyGroupEntryTemplateChatBtn_OnClick(index)
  if friendservice.groupchat_switch then
    if not index then
      local parentFrame = this:GetParentFrame()
      local groupId = FriendMgr:GetItemStringID(parentFrame)
      index = FriendMgr:GetItemClientUserDataID(parentFrame)
      if FriendMgr:GetApplyingTotalNum() > 0 then
        index = index - 1
      end
      if groupId == 0 then
        index = index - 1
      end
    end
    CurrentGroupIndex = index
    local group = friendservice.group[CurrentGroupIndex]
    FriendChat_OpenFrame(nil, 2)
    if group then
      standReportEvent("31", "FRIEND_GROUP_CONTENT", "Chat", "click", {
        standby3 = group.groupname
      })
      ChattingFriendUin = group.groupid
      UpdateGroupChatMessages(group.groupid, true)
      if not isAbroadEvn() then
        local reportData = {standby1 = 2, standby2 = ChattingFriendUin}
        FriendMgr:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "Chat", "click", reportData)
      end
      local groupId = group.groupid
      LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\137\147\229\188\128\232\129\138\229\164\169\233\161\181\233\157\1621 groupId=", groupId)
      NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendGroupChat, groupId)
      NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupChat, nil, {opId = groupId, isCancel = true})
      NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendGroupAccept, groupId)
      NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupAccept)
      FriendMgr:UpdateMyGroupCell(groupId)
    end
    if not isAbroadEvn() then
      local eventTb = {
        standby1 = "2",
        standby2 = tostring(group.groupid or -1)
      }
      FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Chat", "click", eventTb)
    end
  end
  FriendChat_SetFriendNumTxt()
end

function MyGroupEntryChatHeadBtn_OnClick()
  if friendservice.groupchat_switch then
    local parentFrame = this:GetParentFrame():GetParentFrame()
    local groupId = FriendMgr:GetItemStringID(parentFrame)
    local index = FriendMgr:GetItemClientUserDataID(parentFrame)
    if groupId == 0 then
      index = index - 1
    end
    MyGroupEntryTemplateChatBtn_OnClick(index)
  end
end

function GroupChatMemberHeadBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local idx = parentFrame:GetClientID()
  if CurrentGroupIndex <= #friendservice.group then
    local chosenUin = tonumber(friendservice.group[CurrentGroupIndex].members[idx])
    if chosenUin then
      SearchPlayerByUin(chosenUin)
      UIFrameMgr:BringFrameAboveFrame("PlayerExhibitionCenter", "GroupFriendFrame")
    end
  end
end

function FriendChat_GroupListLayout()
  local boxUI = "FriendChatFrameMainGroupChatList"
  local planeUI = boxUI .. "Plane"
  local y = 10
  for i = 1, Max_Group_Number do
    local itemUI = boxUI .. "Item" .. i
    if not HasUIFrame(itemUI) then
      break
    end
    local item = getglobal(itemUI)
    item:SetPoint("top", planeUI, "top", 0, y)
    y = y + 96
  end
end

function FriendChatFrameMainGroupChatList_OnShow()
  FrameChat_UpdateGroupChatList(nil, true)
  if #friendservice.group == 0 then
    return
  elseif #friendservice.group == 1 then
    CurrentGroupIndex = 1
  end
  if HasUIFrame("FriendChatFrameMainGroupChatListItem" .. CurrentGroupIndex .. "BasicInfoChecked") then
    getglobal("FriendChatFrameMainGroupChatListItem" .. CurrentGroupIndex .. "BasicInfoChecked"):Hide()
  end
  if HasUIFrame("FriendChatFrameMainGroupChatListItem" .. CurrentGroupIndex .. "BasicInfoChecked") then
    getglobal("FriendChatFrameMainGroupChatListItem" .. CurrentGroupIndex .. "BasicInfoChecked"):Show()
  end
  local groupdata = friendservice.group[CurrentGroupIndex]
  if groupdata then
    UpdateGroupChatMessages(groupdata.groupid, true)
  end
end

function FrameChat_UpdateGroupChatList(needRefreshChatMsg, notReport)
  print("FrameChat_UpdateGroupChatList")
  SortGroupListByLastChatTime()
  print("FrameChat_UpdateGroupChatList1", friendservice.group)
  for i = 1, Max_Group_Number do
    local itemUI = "FriendChatFrameMainGroupChatListItem" .. i
    if HasUIFrame(itemUI) == false then
      break
    end
    local groupui = getglobal(itemUI)
    if i <= #friendservice.group then
      print(friendservice.group[i].groupid)
      getglobal(itemUI .. "BasicInfoName"):Show()
      getglobal(itemUI .. "BasicInfoNumber"):Show()
      getglobal(itemUI .. "BasicInfoHead"):Show()
      getglobal(itemUI .. "BasicInfoCreateNewGroup"):Hide()
      getglobal(itemUI .. "BasicInfoName"):SetText(ReplaceFilterString(friendservice.group[i].groupname))
      getglobal(itemUI .. "BasicInfoNumber"):SetText("#c01C210" .. #friendservice.group[i].members .. "#n/" .. Max_Group_Member_Number)
      getglobal(itemUI .. "BasicInfoChecked"):Hide()
      local iconPath = GetGroupIconPath(friendservice.group[i])
      if iconPath then
        groupui:Show()
        getglobal(itemUI .. "BasicInfoHeadIcon"):SetTexture(iconPath)
      end
      if CurrentGroupIndex == i then
        getglobal(itemUI .. "BasicInfoChecked"):Show()
        if notReport then
          standReportEvent(31, "FRIEND_CHAT_CONTENT", "chat_user", "view", {
            standby1 = 2,
            standby3 = friendservice.group[i].groupname
          })
        end
      end
      local isAdmi = friendservice.group[i].lord == AccountManager:getUin() or false
      local admiIconObj = getglobal(itemUI .. "BasicInfoAdmiTag")
      if isAdmi then
        admiIconObj:Show()
        admiIconObj:SetPoint("bottomright", itemUI .. "BasicInfo", "bottomright", -12, -21)
      else
        admiIconObj:Hide()
      end
      local screenObj = getglobal(itemUI .. "BasicInfoScreenTag")
      if friendservice.group[i].ignoreAll then
        screenObj:Show()
        if isAdmi then
          screenObj:SetPoint("bottomright", itemUI .. "BasicInfo", "bottomright", -35, -21)
        else
          screenObj:SetPoint("bottomright", itemUI .. "BasicInfo", "bottomright", -12, -21)
        end
      else
        screenObj:Hide()
      end
      if friendservice.group[i].top == 1 then
        getglobal(itemUI .. "BasicInfoTopTagBkg"):Show()
        getglobal(itemUI .. "BasicInfoTopTagIcon"):Show()
      else
        getglobal(itemUI .. "BasicInfoTopTagBkg"):Hide()
        getglobal(itemUI .. "BasicInfoTopTagIcon"):Hide()
      end
      getglobal(itemUI .. "BasicInfoHeadIcon2"):Hide()
    else
      groupui:Hide()
    end
  end
  local length = #friendservice.group
  local totalHeight = length * m_FriendChatParam.ListOffsetY + 10
  if 0 < length and length < Max_Group_Number then
    totalHeight = totalHeight + m_FriendChatParam.ListOffsetY
  end
  local FriendChatFrameMainGroupChatList = getglobal("FriendChatFrameMainGroupChatList")
  getglobal("FriendChatFrameMainGroupChatListPlane"):SetHeight(math.max(totalHeight, FriendChatFrameMainGroupChatList:GetRealHeight2()))
  local str = #friendservice.group .. "/" .. Max_Group_Number
  getglobal("FriendChatFrameMainTab2Num"):SetText(str)
  if CurrentTabIndex == 1 then
    return
  end
  if needRefreshChatMsg and CurrentTabIndex == 2 and CurrentGroupIndex ~= nil then
    local groupid = friendservice.group[CurrentGroupIndex].groupid
    UpdateGroupChatMessages(groupid, true)
  end
  if length == 0 then
    getglobal("FriendChatFrameMainBottom"):Hide()
    ShowNoneGroupInfo()
  else
    getglobal("FriendChatFrameMainBottom"):Show()
    HideNoneGroupInfo()
    if length < Max_Group_Number then
      local itemUI = "FriendChatFrameMainGroupChatListItem" .. length + 1
      if HasUIFrame(itemUI) == false then
        return
      end
      getglobal(itemUI):Show()
      getglobal(itemUI .. "BasicInfoName"):Hide()
      getglobal(itemUI .. "BasicInfoNumber"):Hide()
      getglobal(itemUI .. "BasicInfoHead"):Hide()
      getglobal(itemUI .. "BasicInfoChecked"):Hide()
      getglobal(itemUI .. "BasicInfoCreateNewGroup"):Show()
      getglobal(itemUI .. "BasicInfoRedTag"):Hide()
      getglobal(itemUI .. "BasicInfoAdmiTag"):Hide()
      getglobal(itemUI .. "BasicInfoScreenTag"):Hide()
    end
  end
end

function UpdateGroupChatFrame(groupId)
  UpdateMyGroupsListLayout(groupId)
  FrameChat_UpdateGroupChatList()
  local groupdata = friendservice.group[CurrentGroupIndex]
  if groupdata then
    UpdateGroupChatMessages(groupdata.groupid, true)
    updateMyGroupBtnRedTag()
  end
  local groupFriendFrame = getglobal("GroupFriendFrame")
  if groupFriendFrame:IsShown() and GetChatModel():GetGroupManageFrameType() == 2 then
    groupFriendFrame:Hide()
    MainFuncFrameGroupDetailBtn_OnClick()
  end
end

function GetGroupIconPath(groupInfo)
  local id = groupInfo.iconID or nil
  local type = groupInfo.iconType or nil
  print("GetGroupIconPath", groupInfo, id, type)
  local path = "ui/roleicons/1.png"
  if not id or not type then
    return path
  end
  return IDTypeGetGroupIconPath(id, type)
end

function IDTypeGetGroupIconPath(id, type)
  local id = id or nil
  local type = type or nil
  local path = "ui/roleicons/1.png"
  if not id or not type then
    return path
  end
  if type == 2 then
    local skinDef = RoleSkinCsv:get(id)
    if skinDef then
      path = "ui/roleicons/" .. skinDef.Head .. ".png"
    end
  else
    path = "ui/roleicons/" .. id .. ".png"
  end
  print("GetGroupIconPath2", path)
  return path
end

function GroupChat_BasicInfoTemplate_OnClick()
  local parentFrame = this:GetParentFrame()
  if parentFrame:GetClientID() == #friendservice.group + 1 then
    CreateGroupChatBtn_NoneGroup_OnClick_logic()
    return
  end
  if friendservice.group[parentFrame:GetClientID()] == nil then
    return ShowGameTips("Invalid Button Click Event!!!")
  end
  if CurrentGroupIndex and HasUIFrame("FriendChatFrameMainGroupChatListItem" .. CurrentGroupIndex .. "BasicInfoChecked") then
    getglobal("FriendChatFrameMainGroupChatListItem" .. CurrentGroupIndex .. "BasicInfoChecked"):Hide()
  end
  CurrentGroupIndex = parentFrame:GetClientID()
  getglobal("FriendChatFrameMainGroupChatListItem" .. CurrentGroupIndex .. "BasicInfoChecked"):Show()
  local groupdata = friendservice.group[CurrentGroupIndex]
  if groupdata then
    local groupId = groupdata.groupid
    LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\137\147\229\188\128\232\129\138\229\164\169\233\161\181\233\157\1622 groupId=", groupId)
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendGroupChat, groupId)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupChat, nil, {opId = groupId, isCancel = true})
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendGroupAccept, groupId)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupAccept)
    FriendMgr:UpdateMyGroupCell(groupId)
    ChattingFriendUin = groupId
    UpdateGroupChatMessages(groupId, true)
  end
end

function FriendChatFrameMainFuncFrameCreateGroupChatBtn_OnClick()
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  if #friendservice.group >= Max_Group_Number then
    return ShowGameTips(GetS(20633))
  end
  local fridData = friendservice.myfriends[nCurrentFriendEntry]
  print("FriendChatFrameMainFuncFrameCreateGroupChatBtn_OnClick2", fridData)
  if fridData.uin == GetMiniCaptainUin() then
    return
  else
    local groupName = GetS(20611, AccountManager:getNickName())
    local memberlist = AccountManager:getUin() .. "," .. fridData.uin
    ReqCreateChatGroup(groupName, fridData)
  end
end

function createGroupChatSuccess(groupid)
  updateGroupTabBtn(1)
  CurrentGroupIndex = FindGroupChatIndex(groupid)
  UpdateGroupDetailInfo()
  getglobal("GroupFriendFrame"):Show()
  if getglobal("FriendChatFrame"):IsShown() then
    FriendChat_FriendTabBtnTemplate_OnClick(2)
  end
end

function UpdateGroupDetailInfo()
  local Max_Group_Member_Number = GetMax_Group_Member_Number()
  local CurrentGroupIndex = GetCurrentGroupIndex()
  local boxUI = "GroupFriendFrameMemberList"
  local planeUI = boxUI .. "Plane"
  local offsetY = 10
  if CurrentGroupIndex == 0 then
    return print("UpdateGroupDetailInfo failed,groupid index does not exists", CurrentGroupIndex)
  end
  local groupInfo = GetChatModel():GetManageGroupInfo()
  local memberlist = groupInfo.members or {}
  print("UpdateGroupDetailInfo", groupInfo)
  if #memberlist == 0 then
    getglobal("GroupFriendFrameInviteBtn"):Hide()
  else
    getglobal("GroupFriendFrameTitleName"):SetText(GetS(20620))
    getglobal(boxUI):SetHeight(360)
    for i = 1, Max_Group_Member_Number do
      local memberUI = boxUI .. "Member" .. i
      if HasUIFrame(memberUI) == false then
        break
      end
      local button = getglobal(memberUI)
      if i > #memberlist then
        button:Hide()
      else
        if i % 2 == 0 then
          offsetY = (i / 2 - 1) * 97
          button:SetPoint("topright", planeUI, "topright", 0, offsetY)
        else
          offsetY = (math.ceil(i / 2) - 1) * 97
          button:SetPoint("topleft", planeUI, "topleft", 0, offsetY)
        end
        local memberData = GetGroupMemberData(memberlist[i])
        local name = memberData.name
        SetGroupMembersIcon(memberlist[i], memberUI .. "Head")
        getglobal(memberUI .. "Name"):SetText(ReplaceFilterString(name))
        local country = getglobal(memberUI .. "CountryFlag")
        if country then
          AreaFlagMgr:RefreshCountryFlag(memberlist[i], country)
          AreaFlagMgr:AdapterFlagPosition(ReplaceFilterString(name), getglobal(memberUI .. "Name"), country, -4)
        end
        button:Show()
        if memberlist[i] == AccountManager:getUin() then
          getglobal(memberUI .. "OperateBtn"):Hide()
        else
          getglobal(memberUI .. "OperateBtn"):Show()
        end
        if groupInfo.lord and memberlist[i] == groupInfo.lord then
          getglobal(memberUI .. "GraedIcon"):SetTexUV("icon_group_owner")
          getglobal(memberUI .. "GraedName"):SetText(GetS(31007))
        else
          getglobal(memberUI .. "GraedIcon"):SetTexUV("icon_group_member")
          getglobal(memberUI .. "GraedName"):SetText(GetS(31008))
        end
        getglobal(memberUI .. "HeadIcon2"):Hide()
        getglobal(memberUI .. "DeleteBtn"):Hide()
      end
    end
    getglobal("GroupFriendFrameInviteBtn"):Show()
    local totalHeight = math.ceil(#memberlist / 2) * 97 + 10
    local targetHeight = math.max(totalHeight, 580)
    getglobal("GroupFriendFrameMemberListPlane"):SetHeight(targetHeight)
  end
  getglobal("GroupFriendFrameName"):SetText(ReplaceFilterString(groupInfo.groupname))
  getglobal("GroupFriendFrameNum"):SetText(#memberlist .. "/" .. Max_Group_Member_Number)
  local headiconPath = GetGroupIconPath(groupInfo)
  if headiconPath then
    getglobal("GroupFriendFrameHead"):Show()
    getglobal("GroupFriendFrameAddHead"):Hide()
    getglobal("GroupFriendFrameHeadIcon"):SetTexture(headiconPath)
  end
  getglobal("GroupFriendFrameAddHead"):Hide()
  getglobal("GroupFriendFrameHead"):Show()
  getglobal("GroupFriendFrameConfirmNewBtn"):Hide()
  getglobal("GroupFriendFrameBkg1"):SetHeight(583)
end

function MainFuncFrameAddToGroupChatBtn_OnClick()
  FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "click", {standby1 = 4})
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  if friendservice.group[CurrentGroupIndex] == nil then
    return
  end
  if #friendservice.group[CurrentGroupIndex].members >= Max_Group_Member_Number then
    ShowGameTips(GetS(20632))
    return
  end
  GetChatModel():SetGroupManageFrameType(2)
  GetChatModel():SetManageGroupInfo(friendservice.group[CurrentGroupIndex])
  if checkHasInvitableFriends() then
    getglobal("GroupChatInviteFriendFrame"):Show()
  else
    ShowGameTips(GetS(20624))
  end
end

function MainFuncFrameGroupDetailBtn_OnClick()
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  GetChatModel():SetGroupManageFrameType(2)
  GetChatModel():SetManageGroupInfo(friendservice.group[CurrentGroupIndex])
  print("MainFuncFrameGroupDetailBtn_OnClick", friendservice.group[CurrentGroupIndex])
  updateGroupTabBtn(1)
  UpdateGroupDetailInfo()
  getglobal("GroupFriendFrame"):Show()
  FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "click", {standby1 = 3})
end

function GroupChat_UpdateIgnoreBtnState()
  Log("GroupChat_UpdateIgnoreBtnState:")
  local name = getglobal("MainFuncFrameGroupIgnoreBtnName")
  if friendservice.group[CurrentGroupIndex] and friendservice.group[CurrentGroupIndex].ignoreAll then
    name:SetText(GetS(9313))
    name:SetTextColor(51, 55, 55)
  else
    name:SetText(GetS(9311))
    name:SetTextColor(51, 55, 55)
  end
end

function GroupChat_UpdateGotoTopBtnState()
  local name = getglobal("MainFuncFrameGroupGotoTopBtnName")
  print("GroupChat_UpdateGotoTopBtnState", friendservice.group[CurrentGroupIndex])
  if friendservice.group[CurrentGroupIndex] and friendservice.group[CurrentGroupIndex].top == 1 then
    name:SetText(GetS(31027))
    name:SetTextColor(51, 55, 55)
  else
    name:SetText(GetS(31026))
    name:SetTextColor(51, 55, 55)
  end
end

function MainFuncFrameGroupIgnoreBtn_OnClick()
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  local ignore = 1
  if friendservice.group[CurrentGroupIndex].ignoreAll then
    ignore = 0
  end
  local groupid = friendservice.group[CurrentGroupIndex].groupid
  ReqIgnoreGroup(groupid, ignore)
end

function MainFuncFrameGroupGotoTopBtn_OnClick()
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  local groupData = friendservice.group[CurrentGroupIndex]
  local groupid = groupData.groupid
  if groupData then
    local isTop = 1
    if groupData.top == 1 then
      isTop = 0
    end
    ReqGotoTopGroup(groupid, isTop)
  end
  FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "click", {standby1 = 2})
end

function MainFuncFrameGroupDeleteBtn_OnClick()
  FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "Operation", "click", {standby1 = 1})
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  if friendservice.group[CurrentGroupIndex] then
    local groupid = friendservice.group[CurrentGroupIndex].groupid
    if isGroupLord(AccountManager:getUin()) then
      MessageBox(34, GetS(20628), function(btn, groupid)
        if btn == "left" then
          ReqDismissChatGroup(groupid)
        end
      end, groupid)
    else
      MessageBox(5, GetS(31010), function(btn, groupid)
        if btn == "left" then
          ReqKickChatGroup(groupid)
        end
      end, groupid)
    end
  end
end

function GroupFriendFrameClose_OnClick()
  getglobal("GroupFriendFrame"):Hide()
end

function GroupFriendFrame_OnLoad()
  getglobal("GroupFriendFrameTabBtn1Name"):SetText(GetS(3454))
  getglobal("GroupFriendFrameTabBtn1CheckedName"):SetText(GetS(3454))
  getglobal("GroupFriendFrameTabBtn2Name"):SetText(GetS(412))
  getglobal("GroupFriendFrameTabBtn2CheckedName"):SetText(GetS(412))
  getglobal("GroupFriendFrameSaveTipsText"):SetText(GetS(31051))
end

function GroupFriendFrame_OnShow()
  callGlobalFuncByName("Reporters", "GroupFriendFrame_OnShow_report")
  local mFrameType = GetChatModel():GetGroupManageFrameType()
  if mFrameType == 1 then
    UpdateCreateGroupDetailInfo()
  elseif mFrameType == 2 then
    threadpool:work(function()
      local lvGroupFriendFrameMemberList = getglobal("GroupFriendFrameMemberList")
      while lvGroupFriendFrameMemberList:IsShown() do
        if not CurrentGroupIndex then
          return
        end
        local groupData = friendservice.group[CurrentGroupIndex]
        if not groupData then
          return
        end
        local listForReq = {}
        for i = 1, #groupData.members do
          local uin = groupData.members[i]
          local memberData = GetGroupMemberData(uin)
          memberData = memberData or CreateGroupMemberData(uin)
          friendservice.groupmembers[uin] = memberData
          if memberData.needpull and memberData.needpull < 3 then
            table.insert(listForReq, uin)
            memberData.needpull = memberData.needpull + 1
          end
        end
        for i = 1, 5 do
          if listForReq[i] then
            print("request for groupchat memberinfo")
            local code, ret = BuddyManager:query_friend_info(listForReq[i])
            if code == ErrorCode.OK then
              OnGroupMemberInfo(ret)
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        end
        threadpool:wait(2)
      end
    end)
  end
end

function GroupFriendFrame_OnHide()
  FriendGroupClient.NewCreateInfo = nil
  GetChatModel():ResetGroupToBeInvited()
  if GetChatModel():GetGroupManageFrameType() == 2 then
    local mgInfo = GetChatModel():GetManageGroupInfo()
    local gInfo = friendservice.group[CurrentGroupIndex]
    if mgInfo.iconID ~= gInfo.iconID or mgInfo.iconType ~= gInfo.iconType or mgInfo.groupname ~= gInfo.groupname then
      ReqUpdateInfoChatGroup(mgInfo)
    end
    print("GroupFriendFrame_OnHide1", mgInfo)
    print("GroupFriendFrame_OnHide2", friendservice.group[CurrentGroupIndex])
  end
  getglobal("GroupFriendFrameOperateBox"):Hide()
end

function GroupFriendTabTemplate_OnClick()
  updateGroupTabBtn(this:GetClientID())
end

function updateGroupTabBtn(id)
  local gFrameType = GetChatModel():GetGroupManageFrameType()
  local groupdata
  if gFrameType == 1 then
    groupdata = FriendGroupClient.NewCreateInfo
  else
    groupdata = GetChatModel():GetManageGroupInfo()
  end
  if gFrameType ~= 1 and id == 2 and not isGroupLord(AccountManager:getUin()) then
    ShowGameTips(GetS(20627), 3)
    return
  end
  for i = 1, 2 do
    local firstUI = "GroupFriendFrameTabBtn"
    local btnUI = firstUI .. i
    local name = getglobal(btnUI .. "Name")
    local checkName = getglobal(btnUI .. "CheckedName")
    local checked = getglobal(btnUI .. "CheckedBG")
    if i == id then
      checked:Show()
      checkName:SetTextColor(255, 135, 28)
      checkName:Show()
      name:Hide()
    else
      checked:Hide()
      name:SetTextColor(142, 135, 119)
      checkName:Hide()
      name:Show()
    end
  end
  if id == CurrentTabIndex_Group then
    return
  else
    CurrentTabIndex_Group = id
  end
  if CurrentTabIndex_Group == 1 then
    getglobal("GroupFriendFrameMemberList"):Show()
    getglobal("GroupFriendFrameInviteBtn"):Show()
    getglobal("GroupFriendFrameEditEntryBtn"):Show()
    getglobal("GroupFriendFrameNum"):Show()
    getglobal("GroupFriendFrameMemFont"):Show()
    getglobal("GroupFriendFrameName"):Show()
    getglobal("GroupFriendFrameNumIcon"):Show()
    getglobal("GroupFriendFrameNameBkg"):Show()
    getglobal("GroupFriendFrameHeadIcon"):Show()
    getglobal("GroupFriendFrameHeadIconBkg"):Show()
    getglobal("GroupFriendFrame_Authority"):Hide()
    getglobal("GroupFriendFrameLine1"):Show()
    getglobal("GroupFriendFrameLine2"):Hide()
    getglobal("GroupFriendFrameBkg01"):Show()
    getglobal("GroupFriendFrameHead"):Hide()
    getglobal("GroupFriendFrameAddHead"):Show()
    if gFrameType == 1 then
      UpdateCreateGroupDetailInfo()
    else
      UpdateGroupDetailInfo()
    end
  else
    getglobal("GroupFriendFrameMemberList"):Hide()
    getglobal("GroupFriendFrameInviteBtn"):Hide()
    getglobal("GroupFriendFrameEditEntryBtn"):Hide()
    getglobal("GroupFriendFrameNum"):Hide()
    getglobal("GroupFriendFrameMemFont"):Hide()
    getglobal("GroupFriendFrameName"):Hide()
    getglobal("GroupFriendFrameNumIcon"):Hide()
    getglobal("GroupFriendFrameNameBkg"):Hide()
    getglobal("GroupFriendFrameHeadIcon"):Hide()
    getglobal("GroupFriendFrameHeadIconBkg"):Hide()
    getglobal("GroupFriendFrame_Authority"):Show()
    getglobal("GroupFriendFrameLine1"):Hide()
    getglobal("GroupFriendFrameLine2"):Show()
    getglobal("GroupFriendFrameBkg01"):Hide()
    getglobal("GroupFriendFrameHead"):Hide()
    getglobal("GroupFriendFrameAddHead"):Hide()
    local state
    if groupdata and groupdata.isAllowMemberInvite == 0 then
      state = 1
    else
      state = 0
    end
    SetSwitchBtnState("GroupFriendFrame_AuthorityAuthoritySwitch", state)
  end
end

function GroupChatMemberTemplateBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local idx = parentFrame:GetClientID()
  local selfUin = AccountManager:getUin()
  local chosenUin = tonumber(friendservice.group[CurrentGroupIndex].members[idx])
  if selfUin ~= chosenUin then
    updateGroupChatOperateBox(idx)
    CurGroupMemberIndex = idx
    if idx % 2 == 1 then
      getglobal("GroupFriendFrameOperateBoxTalkBkg"):SetPoint("center", "GroupFriendFrameOperateBox", "center", -165, 0)
    else
      getglobal("GroupFriendFrameOperateBoxTalkBkg"):SetPoint("center", "GroupFriendFrameOperateBox", "center", 260, 0)
    end
    getglobal("GroupFriendFrameOperateBox"):Show()
  end
end

function UpdateGroupChatInviteFriendFrame()
  t_friendsInvitable = {}
  local memberList = GetGroupInvitedAndHasMember()
  print("UpdateGroupChatInviteFriendFrame", memberList)
  local friendlist = friendservice.myfriends
  if isShouQPlatform() then
    friendlist = GetFriendList()
  end
  for i = 1, #friendlist do
    local fridData = friendlist[i]
    if fridData.uin ~= GetMiniCaptainUin() then
      local friendVer = math.floor(fridData.clt_ver / 256)
      if memberList and isMemberInGroup(memberList, fridData.uin) then
      elseif fridData.needpull or fridData.clt_ver > 5888 then
        table.insert(t_friendsInvitable, fridData)
      end
    end
  end
  for i = 1, MaxFriends do
    local fridUi = getglobal("GroupChatInviteFriendItem" .. i)
    if i <= #t_friendsInvitable then
      local fridData = t_friendsInvitable[i]
      fridUi:Show()
      fridUi:SetClientID(fridData.uin)
      local inviteBtn = getglobal(fridUi:GetName() .. "InviteBtn")
      local inviteNormal = getglobal(fridUi:GetName() .. "InviteBtnNormal")
      if fridData.needpull and fridData.needpull < 3 then
        getglobal(fridUi:GetName() .. "Name"):SetText(FriendMgr:GetNullName())
        getglobal(fridUi:GetName() .. "HeadIcon"):SetTexture("items/hand.png")
        inviteBtn:Disable()
        inviteNormal:SetGray(true)
      else
        UpdateFriendHeadButton(fridUi:GetName() .. "Head", fridData)
        getglobal(fridUi:GetName() .. "Name"):SetText(ReplaceFilterString(fridData.name) or "")
        inviteBtn:Enable()
        inviteNormal:SetGray(false)
      end
      getglobal(fridUi:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(fridData.uin or 0)))
    elseif fridUi:IsShown() then
      fridUi:Hide()
    end
  end
  local planeHight = #t_friendsInvitable * 119
  if planeHight < 580 then
    planeHight = 580
  end
  getglobal("GroupChatInviteFriendScrollViewPlane"):SetSize(924, planeHight)
end

function checkHasInvitableFriends()
  local friendsInvitable = {}
  local memberList = GetGroupInvitedAndHasMember()
  print("checkHasInvitableFriends", memberList)
  for i = 1, #friendservice.myfriends do
    local fridData = friendservice.myfriends[i]
    if fridData.uin ~= GetMiniCaptainUin() then
      local friendVer = math.floor(fridData.clt_ver / 256)
      if memberList and isMemberInGroup(memberList, fridData.uin) then
      elseif fridData.needpull or fridData.clt_ver > 5888 then
        table.insert(friendsInvitable, fridData)
      end
    end
  end
  if 0 < #friendsInvitable then
    return true
  else
    return false
  end
end

function GetGroupInvitedAndHasMember()
  local memberList = {}
  local gFrameType = GetChatModel():GetGroupManageFrameType()
  local groupId, groupData, tempMem
  if gFrameType == 1 then
    tempMem = FriendGroupClient.NewCreateInfo.members
  else
    groupId = friendservice.group[CurrentGroupIndex] and friendservice.group[CurrentGroupIndex].groupid or nil
    groupData = GetGroupDataByGroupId(groupId)
    tempMem = GetChatModel():GetGroupBeenInvited(groupId)
  end
  if tempMem then
    for i = 1, #tempMem do
      table.insert(memberList, tempMem[i])
    end
  end
  print("GetGroupInvitedAndHasMember1", tempMem, memberList)
  if groupData and groupData.members then
    for i = 1, #groupData.members do
      local isHave = false
      for j = 1, #memberList do
        if memberList[j] == groupData.members[i] then
          isHave = true
          break
        end
      end
      if not isHave then
        table.insert(memberList, groupData.members[i])
      end
    end
  end
  print("GetGroupInvitedAndHasMember2", tempMem, groupData)
  return memberList
end

function GroupFriendFrameInviteBtn_OnClick()
  callGlobalFuncByName("Reporters", "GroupFriendFrameInviteBtn_OnClick_report")
  if checkHasInvitableFriends() then
    getglobal("GroupChatInviteFriendFrame"):Show()
  else
    ShowGameTips(GetS(20624))
  end
end

function GroupFriendFrameConfirmNewBtn_OnClick()
  callGlobalFuncByName("Reporters", "GroupFriendFrameConfirmNewBtn_OnClick_report")
  
  local function loopMessageBox(isShowAgree)
    MessageBox(5, GetS(31050), function(btn)
      if btn == "left" then
        local isAgree = getglobal("GroupFriendFrameConfirmNewBtn"):GetClientID()
        if isAgree == 1 then
          print("GroupFriendFrameConfirmNewBtn_OnClick", FriendGroupClient.NewCreateInfo)
          ReqCreateChatGroup(FriendGroupClient.NewCreateInfo.groupname, FriendGroupClient.NewCreateInfo.members, FriendGroupClient.NewCreateInfo)
          getglobal("GroupFriendFrame"):Hide()
        else
          ShowGameTips(GetS(16320))
          threadpool:delay(0.01, function()
            loopMessageBox(false)
          end)
        end
      end
      GroupFriendFrame_ShowAgreement(false)
    end)
    getglobal("MessageBoxFrameLeftBtnName"):SetText(GetS(31049))
    GroupFriendFrame_ShowAgreement(true, isShowAgree)
  end
  
  loopMessageBox(false)
  getglobal("GroupFriendFrameConfirmNewBtn"):SetClientID(0)
end

function GroupFriendFrame_ShowAgreement(isShow, isShowAgree)
  local agreementTemplate = getglobal("GroupFriendFrameAgreement")
  if isShow then
    agreementTemplate:Show()
    agreementTemplate:SetPoint("bottomleft", "MessageBoxFrameChenDi", "bottomleft", 71, -87)
    getglobal("GroupFriendFrameAgreementTips"):SetText(GetS(31048))
    if isShowAgree then
      getglobal("GroupFriendFrameAgreementFg"):Show()
    else
      getglobal("GroupFriendFrameAgreementFg"):Hide()
    end
  else
    agreementTemplate:Hide()
  end
end

function GroupFriendFrame_AgreementCheckBtnClicked()
  local fg = getglobal("GroupFriendFrameAgreementFg")
  if fg:IsShown() then
    fg:Hide()
    getglobal("GroupFriendFrameConfirmNewBtn"):SetClientID(0)
  else
    fg:Show()
    getglobal("GroupFriendFrameConfirmNewBtn"):SetClientID(1)
  end
end

function GroupFriendFrameHead_OnClick()
  local gFrameType = GetChatModel():GetGroupManageFrameType()
  if gFrameType ~= 1 and not isGroupLord(AccountManager:getUin()) then
    ShowGameTips(GetS(20627), 3)
    return
  end
  
  local function callback(id, type)
    print("GroupFriendFrameHead_OnClick", id, type)
    if id and type then
      if gFrameType == 1 then
        FriendGroupClient.NewCreateInfo.iconID = id
        FriendGroupClient.NewCreateInfo.iconType = type
        getglobal("GroupFriendFrameHeadIcon"):SetTexture(GetGroupIconPath(FriendGroupClient.NewCreateInfo))
      elseif gFrameType == 2 then
        GetChatModel():GetManageGroupInfo().iconID = id
        GetChatModel():GetManageGroupInfo().iconType = type
        getglobal("GroupFriendFrameHeadIcon"):SetTexture(GetGroupIconPath(GetChatModel():GetManageGroupInfo()))
      end
      getglobal("GroupFriendFrameHead"):Show()
      getglobal("GroupFriendFrameAddHead"):Hide()
    end
  end
  
  local param = {}
  param.callback = callback
  GetInst("UIManager"):Open("GroupChatSelectIcon", param)
end

function GroupChatInviteFriendFrameCloseBtn_OnClick()
  getglobal("GroupChatInviteFriendFrame"):Hide()
end

function GroupChatInviteFriendFrame_OnLoad()
  for i = 1, MaxFriends do
    local inviteFriend = getglobal("GroupChatInviteFriendItem" .. i)
    inviteFriend:SetPoint("top", "GroupChatInviteFriendScrollViewPlane", "top", 0, 10 + (i - 1) * 119)
  end
end

function GroupChatInviteFriendFrame_OnShow()
  callGlobalFuncByName("Reporters", "GroupChatInviteFriendFrame_OnShow_report")
  UpdateGroupChatInviteFriendFrame()
  if #t_friendsInvitable == 0 then
    return
  end
  threadpool:work(function()
    local sv = getglobal("GroupChatInviteFriendScrollView")
    while sv:IsShown() do
      for i = 1, MaxFriends do
        local fridUi = getglobal("GroupChatInviteFriendItem" .. i)
        local box = sv
        local top = fridUi:GetRealTop()
        local boxtop = box:GetRealTop()
        if fridUi:IsShown() and top - boxtop <= 450 then
          local uin = fridUi:GetClientID()
          local fridData = GetFriendDataByUin(uin)
          if fridData and fridData.needpull and fridData.needpull <= 3 then
            print("kekeke MyOnlineFriendsRefreshUpdate", fridData)
            fridData.needpull = fridData.needpull + 1
            local code, ret = BuddyManager:query_friend_info(fridData.uin)
            if not sv:IsShown() then
              return
            end
            if code == ErrorCode.OK then
              OnFriendInfo(ret)
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        end
      end
      threadpool:wait(2)
    end
  end)
end

function GroupChatInviteFriendFrame_OnHide()
  if GetChatModel():GetGroupManageFrameType() == 2 then
    local groupInfo = GetChatModel():GetManageGroupInfo()
    local tobeInv = GetChatModel():GetGroupToBeInvited()
    print("GroupChatInviteFriendFrame_OnHide", tobeInv)
    if 0 < #tobeInv then
      ReqInviteToChatGroup(groupInfo.groupid, tobeInv)
      GetChatModel():IntoGroupBeenInvited(groupInfo.groupid, tobeInv)
      print("GroupChatInviteFriendFrame_OnHide2", GetChatModel():GetGroupBeenInvited(groupInfo.groupid))
    end
    GetChatModel():ResetGroupToBeInvited()
  end
end

function ResponseGroupChatAutoJoin(retdata, uin, usecache)
  if not usecache then
    if not g_HttpMergeData.query_user_groups then
      g_HttpMergeData.query_user_groups = {}
    end
    if not g_HttpMergeData.query_user_groups[uin] then
      g_HttpMergeData.query_user_groups[uin] = {}
    end
    g_HttpMergeData.query_user_groups[uin].data = retdata
    g_HttpMergeData.query_user_groups[uin].time = os.time()
  end
  print("ResponseGroupChatAutoJoin")
  ShowLoadLoopFrame(false)
  local retvalue = JSON:decode(retdata)
  print("ResponseGroupChatAutoJoin", retvalue.setting)
  if retvalue.setting then
    print("ResponseGroupChatAutoJoin1", retvalue.setting)
    friendservice.isOtherOpenAutoEnterGroup = retvalue.setting.auto_join
  end
end

function RespSendGroupApplyChatGroup(retdata)
  print("RespSendGroupApplyChatGroup", retdata)
  ShowLoadLoopFrame(false)
  local retvalue = JSON:decode(retdata)
  print("RespSendGroupApplyChatGroup", retvalue)
  if retvalue.ret == ErrorCode.OK then
    ShowGameTips("\233\130\128\232\175\183\230\136\144\229\138\1591111", 3)
  elseif retvalue.ret == 21 then
    ShowGameTips("\233\130\128\232\175\183\229\183\178\231\187\143\229\173\152\229\156\168", 3)
  end
end

function GroupChat_InviteFriendTemplateBtn_OnClick()
  local groupInfo = GetChatModel():GetManageGroupInfo()
  local gFrameType = GetChatModel():GetGroupManageFrameType()
  print("GroupChat_InviteFriendTemplateBtn_OnClick", gFrameType, groupInfo)
  if gFrameType ~= 1 and groupInfo.isAllowMemberInvite == 1 and not isGroupLord(AccountManager:getUin()) then
    ShowGameTips(GetS(20627), 3)
    return
  end
  if groupInfo and groupInfo.members and #groupInfo.members >= Max_Group_Member_Number then
    ShowGameTips(GetS(20632))
    return
  end
  local parentFrame = this:GetParentFrame()
  local friUin = parentFrame:GetClientID()
  if 1000 < friUin then
    local idx
    for i = 1, #t_friendsInvitable do
      if t_friendsInvitable[i].uin == friUin then
        idx = i
      end
    end
    if idx then
      local fridUi = getglobal("GroupChatInviteFriendItem" .. idx)
      local inviteBtn = getglobal(fridUi:GetName() .. "InviteBtn")
      local inviteNormal = getglobal(fridUi:GetName() .. "InviteBtnNormal")
      inviteBtn:Disable()
      inviteNormal:SetGray(true)
      AddOrUpdateGroupMemberData(friUin)
      callGlobalFuncByName("Reporters", "GroupChat_InviteFriendTemplateBtn_OnClick_report", friUin)
      if gFrameType == 1 then
        print("GroupChat_InviteFriendTemplateBtn_OnClick", FriendGroupClient.NewCreateInfo.members)
        table.insert(FriendGroupClient.NewCreateInfo.members, friUin)
        UpdateCreateGroupDetailInfo()
      elseif gFrameType == 2 then
        print("GroupChat_InviteFriendTemplateBtn_OnClick2", friUin)
        GetChatModel():IntoGroupToBeInvited(friUin)
        print("GroupChat_InviteFriendTemplateBtn_OnClick3", GetChatModel():GetGroupToBeInvited())
      end
      ShowGameTips(GetS(31009))
    end
  end
end

function GroupFriendFrameOperateBox_OnClick()
  getglobal("GroupFriendFrameOperateBox"):Hide()
end

local GroupFriendFrameOperateBoxBtns_GroupHolder, GroupFriendFrameOperateBoxBtns_Member
local GroupFriendFrameOperateBoxBtnsPosY = {
  10,
  70,
  140,
  200,
  270,
  330,
  400,
  460
}

function GroupFriendFrameOperateBox_OnLoad()
  GroupFriendFrameOperateBoxBtns_GroupHolder = {
    [1] = getglobal("GroupFriendFrameOperateBoxCheckBtn"),
    [2] = getglobal("GroupFriendFrameOperateBoxIgnoreBtn"),
    [3] = getglobal("GroupFriendFrameOperateBoxChaseBtn"),
    [4] = getglobal("GroupFriendFrameOperateBoxForbiddenBtn"),
    [5] = getglobal("GroupFriendFrameOperateBoxAddFriendBtn"),
    [6] = getglobal("GroupFriendFrameOperateBoxReportBtn"),
    [7] = getglobal("GroupFriendFrameOperateBoxTransferBtn"),
    [8] = getglobal("GroupFriendFrameOperateBoxKickBtn")
  }
  GroupFriendFrameOperateBoxBtns_Member = {
    [1] = GroupFriendFrameOperateBoxBtns_GroupHolder[1],
    [2] = GroupFriendFrameOperateBoxBtns_GroupHolder[2],
    [3] = GroupFriendFrameOperateBoxBtns_GroupHolder[3],
    [4] = GroupFriendFrameOperateBoxBtns_GroupHolder[5],
    [5] = GroupFriendFrameOperateBoxBtns_GroupHolder[6]
  }
end

function isGroupLord(uin)
  if friendservice.group[CurrentGroupIndex] then
    return friendservice.group[CurrentGroupIndex].lord == uin
  else
    return false
  end
end

function findGroupLordIndex(index)
  if friendservice.group[index].members then
    for i = 1, #friendservice.group[index].members do
      if friendservice.group[index].lord == tonumber(friendservice.group[index].members[i]) then
        return i
      end
    end
  end
  return 0
end

function updateGroupChatOperateBox(id)
  local memberlist = friendservice.group[CurrentGroupIndex].members
  if memberlist == nil or memberlist[id] == nil then
    return ShowGameTips("Wrong Parameter!!!")
  end
  CurGroupMemberIndex = id
  local uin = friendservice.group[CurrentGroupIndex].members[id]
  if friendservice.group[CurrentGroupIndex].ignoreList and friendservice.group[CurrentGroupIndex].ignoreList[uin] then
    getglobal("GroupFriendFrameOperateBoxIgnoreBtnName"):SetText(GetS(9313))
  else
    getglobal("GroupFriendFrameOperateBoxIgnoreBtnName"):SetText(GetS(20613))
  end
  if isGroupLord(AccountManager:getUin()) then
    getglobal("GroupFriendFrameOperateBoxLine3"):Show()
    getglobal("GroupFriendFrameOperateBox"):SetHeight(519)
    getglobal("GroupFriendFrameOperateBoxTalkBkg"):SetHeight(519)
    for i = 1, 8 do
      GroupFriendFrameOperateBoxBtns_GroupHolder[i]:Show()
      GroupFriendFrameOperateBoxBtns_GroupHolder[i]:SetPoint("top", "GroupFriendFrameOperateBoxTalkBkg", "top", 0, GroupFriendFrameOperateBoxBtnsPosY[i])
    end
  else
    getglobal("GroupFriendFrameOperateBoxLine3"):Hide()
    getglobal("GroupFriendFrameOperateBox"):SetHeight(330)
    getglobal("GroupFriendFrameOperateBoxTalkBkg"):SetHeight(330)
    GroupFriendFrameOperateBoxBtns_GroupHolder[4]:Hide()
    GroupFriendFrameOperateBoxBtns_GroupHolder[7]:Hide()
    GroupFriendFrameOperateBoxBtns_GroupHolder[8]:Hide()
    for i = 1, 5 do
      GroupFriendFrameOperateBoxBtns_Member[i]:SetPoint("top", "GroupFriendFrameOperateBoxTalkBkg", "top", 0, GroupFriendFrameOperateBoxBtnsPosY[i])
    end
  end
  local friendData = GetFriendDataByUin(uin)
  if friendData then
    getglobal("GroupFriendFrameOperateBoxAddFriendBtnName"):SetText(GetS(20621))
    getglobal("GroupFriendFrameOperateBoxAddFriendBtnPic"):SetTexUV("icon_chat")
  else
    getglobal("GroupFriendFrameOperateBoxAddFriendBtnName"):SetText(GetS(3035))
    getglobal("GroupFriendFrameOperateBoxAddFriendBtnPic"):SetTexUV("icon_add")
  end
  if friendservice.group[CurrentGroupIndex].forbiddenList[uin] then
    getglobal("GroupFriendFrameOperateBoxForbiddenBtnName"):SetText(GetS(20623))
  else
    getglobal("GroupFriendFrameOperateBoxForbiddenBtnName"):SetText(GetS(20614))
  end
end

function GroupFriendFrameOperateBox_CheckBtn_OnClick()
  if CurGroupMemberIndex then
    local uin = friendservice.group[CurrentGroupIndex].members[CurGroupMemberIndex]
    if uin then
      UIFrameMgr:BringFrameAboveFrame("PlayerExhibitionCenter", "GroupFriendFrame")
      getglobal("GroupFriendFrameOperateBox"):Hide()
      SearchPlayerByUin(uin)
    end
  end
end

function GroupFriendFrameOperateBox_IgnoreBtn_OnClick()
  if CurGroupMemberIndex then
    local uin = friendservice.group[CurrentGroupIndex].members[CurGroupMemberIndex]
    local ignoreState = 1
    if friendservice.group[CurrentGroupIndex].ignoreList[uin] then
      ignoreState = 0
    end
    ReqIgnoreSomeGroupMember(uin, ignoreState)
  end
end

function GroupFriendFrameOperateBox_ChaseBtn_OnClick()
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    return
  end
  IsTrackBtnClick = true
  local uin = friendservice.group[CurrentGroupIndex].members[CurGroupMemberIndex]
  if uin then
    FriendChat_ReqFriendRoomByUin(uin)
  end
end

function GroupFriendFrameOperateBox_ForbiddenBtn_OnClick()
  if friendservice.group[CurrentGroupIndex].isAllowMemberInvite == 1 and not isGroupLord(AccountManager:getUin()) then
    ShowGameTips(GetS(20627), 3)
    return
  end
  local groupData = friendservice.group[CurrentGroupIndex]
  local uin = groupData.members[CurGroupMemberIndex]
  if uin then
    local state = 1
    if groupData.forbiddenList[uin] then
      state = 0
    end
    ReqGroupChatSetSilent(groupData.groupid, uin, state)
  end
end

function GroupFriendFrameOperateBox_AddFriendBtn_OnClick()
  getglobal("GroupFriendFrameOperateBox"):Hide()
  local uin = friendservice.group[CurrentGroupIndex].members[CurGroupMemberIndex]
  if uin then
    local friendData = GetFriendDataByUin(uin)
    if isShouQPlatform() then
      if friendData and friendData.relation and friendData.relation.is_qq then
        FriendFrame_CurTabIndex = 7
      else
        FriendFrame_CurTabIndex = 1
      end
    end
    if friendData then
      ChattingFriendUin = friendData.uin
      getglobal("GroupFriendFrame"):Hide()
      FriendChat_FriendTabBtnTemplate_OnClick(1)
      FrameChat_UpdateFriendList()
    else
      AddUinAsFriend(uin)
    end
  end
end

function DismissChatGroup(groupID)
  getglobal("GroupFriendFrameOperateBox"):Hide()
  local groupIndex = FindGroupChatIndex(groupID)
  if 0 < groupIndex then
    table.remove(friendservice.group, groupIndex)
  end
  if 0 < #friendservice.group then
    CurrentGroupIndex = 1
  else
    CurrentGroupIndex = 0
  end
end

function GroupFriendFrameOperateBox_ReportBtn_OnClick(destUin)
  getglobal("GroupFriendFrameOperateBox"):Hide()
  local uin
  if destUin then
    uin = destUin
  else
    uin = friendservice.group[CurrentGroupIndex].members[CurGroupMemberIndex]
  end
  if uin then
    local memberData = GetGroupMemberData(uin)
    if memberData then
      local nickname = memberData.name or ""
      InformControl:AddInformInfo(102, uin, nickname, 0, GetS(10517) .. "#c1ec832" .. nickname .. "(" .. uin .. ")"):Enqueue()
    end
  end
end

function GroupFriendFrameOperateBox_TransferBtn_OnClick()
  getglobal("GroupFriendFrameOperateBox"):Hide()
  local groupinfo = friendservice.group[CurrentGroupIndex]
  local uin = groupinfo.members[CurGroupMemberIndex]
  if isGroupLord(AccountManager:getUin()) then
    ReqChangLordChatGroup(groupinfo.groupid, uin)
  end
end

function ChangeNewLordForGroup(extendData)
  getglobal("GroupFriendFrameOperateBox"):Hide()
  local groupIndex = FindGroupChatIndex(extendData.GroupID)
  if 0 < groupIndex then
    friendservice.group[groupIndex].lord = tonumber(extendData.Newlord)
    resortGroupMembers(extendData.GroupID)
    if getglobal("FriendChatFrame"):IsShown() then
      FrameChat_UpdateGroupChatList()
    end
    if groupIndex == CurrentGroupIndex and getglobal("GroupFriendFrame"):IsShown() then
      UpdateGroupDetailInfo()
    end
    AddNewGroupChatSystemMessage(CreateGroupChatSystemMsg(3, extendData.GroupID, extendData.NewlordName, nil, extendData.send_time))
    UpdateGroupChatMessages(extendData.GroupID, true)
  end
end

function GroupFriendFrameOperateBox_KickBtn_OnClick()
  getglobal("GroupFriendFrameOperateBox"):Hide()
  if not isGroupLord(AccountManager:getUin()) then
    return ShowGameTips("Not Group Lord!!!")
  end
  local groupinfo = friendservice.group[CurrentGroupIndex]
  local uin = groupinfo.members[CurGroupMemberIndex]
  MessageBox(5, GetS(31039), function(btn, groupid)
    if btn == "left" then
      ReqKickChatGroup(groupinfo.groupid, uin)
    end
  end, groupid)
end

function DeleteGroupMember(groupid, kickuin)
  print("DeleteGroupMember:", groupid, kickuin)
  getglobal("GroupFriendFrameOperateBox"):Hide()
  local groupIndex = FindGroupChatIndex(groupid)
  print("groupIndex = ", groupIndex)
  if 0 < groupIndex then
    print("111:")
    if tonumber(kickuin) == tonumber(AccountManager:getUin()) or friendservice.group[groupIndex].lord == kickuin then
      print("222:")
      table.remove(friendservice.group, groupIndex)
      friendservice.groupmsg.msg[groupid] = nil
      if #friendservice.group == 0 then
        CurrentGroupIndex = nil
        if getglobal("FriendChatFrame"):IsShown() then
          FrameChat_UpdateGroupChatList()
          if CurrentTabIndex == 2 then
            ShowNoneGroupInfo()
          end
        end
      else
        CurrentGroupIndex = 1
        if getglobal("FriendChatFrame"):IsShown() then
          FrameChat_UpdateGroupChatList(true)
        end
      end
    else
      local groupinfo = friendservice.group[groupIndex]
      for i = 1, #groupinfo.members do
        if groupinfo.members[i] == kickuin then
          table.remove(groupinfo.members, i)
          GetChatModel():RemoveFromGroupBeenInvited(groupid, kickuin)
          GetChatModel():SetManageGroupInfo(friendservice.group[groupIndex])
          AddNewGroupChatSystemMessage(CreateGroupChatSystemMsg(7, groupid, GetGroupMemberData(tonumber(kickuin)).name, nil))
          UpdateGroupChatMessages(groupid, true)
          if getglobal("FriendChatFrame"):IsShown() then
            FrameChat_UpdateGroupChatList()
          end
          return
        end
      end
    end
  end
end

function resortGroupMembers(groupid)
  local groupData = GetGroupDataByGroupId(groupid)
  if groupData then
    local lordid = groupData.lord
    local lordIdx
    for k, v in ipairs(groupData.members) do
      if v == lordid then
        lordIdx = k
      end
    end
    if lordIdx then
      local temp = table.remove(groupData.members, lordIdx)
      table.insert(groupData.members, 1, temp)
    end
  end
end

function isMemberInGroup(members, uin)
  for i = 1, #members do
    if tonumber(members[i]) == tonumber(uin) then
      return true
    end
  end
  return false
end

function groupChat_getHeadIconFullPath(uin)
  if AccountManager:getUin() == uin then
    local head_path_ = getkv("head_pic_cache")
    if not (head_path_ and 0 < #head_path_) or not gFunc_isStdioFileExist(head_path_) then
      local headIdx = GetHeadIconIndex()
      head_path_ = "ui/roleicons/" .. headIdx .. ".png"
    end
    return head_path_
  else
    local memberData = GetGroupMemberData(uin)
    if memberData and memberData.headidx then
      return "ui/roleicons/" .. memberData.headidx .. ".png"
    else
      print("\228\184\141\229\143\175\232\131\189\230\137\167\232\161\140\229\136\176\232\191\153\233\135\140  groupChat_getHeadIconFullPath")
      return "ui/roleicons/1.png"
    end
  end
end

function GroupChat_OnCreateGroup(extendData)
  local groupid = tonumber(extendData.group_id)
  print("GroupChat_OnCreateGroup1", extendData)
  if groupid == nil then
    return ShowGameTips("\232\175\165\231\190\164\231\187\132id\228\184\186\231\169\186\229\128\188\239\188\140\228\184\141\229\144\136\230\160\188")
  elseif FindGroupChatIndex(groupid) > 0 then
    print("GroupChat_OnCreateGroup2")
    return
  else
    local lord = extendData.GroupCreator or extendData.Lord
    print("GroupChat_OnCreateGroup3", lord, CurrentGroupIndex)
    local groupData = CreateGroupData(groupid, extendData.GroupName, lord, extendData)
    print("GroupChat_OnCreateGroup4", groupData)
    local mName = ""
    mName = GroupChatGrouMemberAndInfoUpdate(groupData, extendData.MemberList)
    if mName then
      mName = mName .. AccountManager:getNickName()
    else
      mName = AccountManager:getNickName()
    end
    UpdateGroupMemberList(groupData, lord)
    print("GroupChat_OnCreateGroup5", groupData)
    AddGroupItemToGroupList(groupData)
    GroupRadioHeadInfo(groupid)
    if not CurrentGroupIndex or CurrentGroupIndex == 0 then
      CurrentGroupIndex = 1
    end
    resortGroupMembers(groupid)
    if lord == AccountManager:getUin() then
    end
    if getglobal("FriendChatFrame"):IsShown() then
      FrameChat_UpdateGroupChatList()
    end
    if FriendFrame_CurTabIndex == 2 then
      UpdateMyGroupsListLayout()
    end
    friendservice.savegroup_member()
    print("GroupChat_OnCreateGroup6", mName)
    AddNewGroupChatSystemMessage(CreateGroupChatSystemMsg(1, groupid, AccountManager:getNickName(), mName, extendData.send_time))
    UpdateGroupChatMessages(groupid, true)
  end
end

function GroupChat_OnGroupNameChanged(groupid, name)
  local groupid = tonumber(groupid)
  if groupid == nil then
    return ShowGameTips("\232\175\165\231\190\164\231\187\132id\228\184\186\231\169\186\229\128\188\239\188\140\228\184\141\229\144\136\230\160\188")
  end
  local groupData = GetGroupDataByGroupId(groupid)
  if not groupData then
    return ShowGameTips("\232\175\165\231\190\164\231\187\132\228\184\141\229\173\152\229\156\168")
  elseif name == nil or name == "" then
    return ShowGameTips("\230\178\161\230\156\137\231\190\164\229\144\141\231\167\176")
  else
    groupData.groupname = name
    if getglobal("FriendChatFrame"):IsShown() then
      FrameChat_UpdateGroupChatList()
    end
  end
end

function GroupChat_OnLeaveGroup(extendData)
  print("GroupChat_OnLeaveGroup:", extendData)
  DeleteGroupMember(extendData.GroupID, extendData.KickUins)
  table.insert(friendservice.groupApply, extendData)
end

function GroupChat_OnInviteToGroup(extendData)
  local groupid = tonumber(extendData.group_id) or tonumber(extendData.GroupID)
  local lorduin = tonumber(extendData.GroupCreator) or tonumber(extendData.Lord)
  print("GroupChat_OnInviteToGroup", extendData)
  local groupData = GetGroupDataByGroupId(groupid)
  local memname = ""
  if groupData then
    GroupChatGrouMemberAndInfoUpdate(groupData, extendData.MemberList)
    memname = GetGroupMemberData(extendData.invitee).name
  else
    local group_data = CreateGroupData(groupid, extendData.GroupName, lorduin, extendData)
    print("GroupChat_OnInviteToGroup1", group_data)
    GroupChatGrouMemberAndInfoUpdate(group_data, extendData.MemberList)
    memname = AccountManager:getNickName()
    UpdateGroupMemberList(group_data, lorduin)
    AddOrUpdateGroupMemberData(lorduin)
    AddGroupItemToGroupList(group_data)
  end
  GroupRadioHeadInfo(groupid)
  if getglobal("FriendChatFrame"):IsShown() then
    FrameChat_UpdateGroupChatList()
    if extendData.uin1 == AccountManager:getUin() and getglobal("GroupFriendFrame"):IsShown() then
      UpdateGroupDetailInfo()
    end
  end
  print("GroupChat_OnInviteToGroup2", memname)
  AddNewGroupChatSystemMessage(CreateGroupChatSystemMsg(2, groupid, memname, GetGroupMemberData(lorduin).name, extendData.send_time))
  UpdateGroupChatMessages(groupid, true)
end

function GroupChatGrouMemberAndInfoUpdate(groupData, MemberList)
  local memname = ""
  if groupData and MemberList and type(MemberList) == "table" then
    for i = 1, #MemberList do
      UpdateGroupMemberList(groupData, MemberList[i])
      AddOrUpdateGroupMemberData(MemberList[i])
      if MemberList[i] ~= AccountManager:getUin() then
        local memberdata = GetGroupMemberData(MemberList[i])
        memname = memberdata and memberdata.name or memname
        memname = memname .. ","
      end
    end
  end
  return memname
end

function GroupChat_OnSetSilent(extendData)
  local groupData = GetGroupDataByGroupId(extendData.GroupID)
  if groupData then
    if extendData.ForbiddenState == 1 then
      groupData.forbiddenList[extendData.ForbiddenUin] = true
    else
      groupData.forbiddenList[extendData.ForbiddenUin] = nil
    end
    AddNewGroupChatSystemMessage(CreateGroupChatSystemMsg(5, extendData.GroupID, GetGroupMemberData(tonumber(extendData.ForbiddenUin)).name, nil, extendData.send_time))
    UpdateGroupChatMessages(extendData.GroupID, true)
    if getglobal("GroupFriendFrameOperateBox"):IsShown() then
      local curr_groupid = friendservice.group[CurrentGroupIndex].groupid
      if extendData.GroupID == curr_groupid and isGroupLord(AccountManager:getUin()) then
        updateGroupChatOperateBox(CurGroupMemberIndex)
      end
    end
  end
end

function GroupFriendFrameEditEntryBtn_OnClick()
  local selfUin = AccountManager:getUin()
  local groupData
  local gFrameType = GetChatModel():GetGroupManageFrameType()
  if gFrameType == 1 then
    groupData = FriendGroupClient.NewCreateInfo
  elseif gFrameType == 2 then
    groupData = friendservice.group[CurrentGroupIndex]
  end
  if groupData then
    local groupLord = groupData.lord
    if groupLord == selfUin then
      local edit = getglobal("ChangGroupNameFrameContentNameEdit")
      edit:Clear()
      getglobal("ChangGroupNameFrame"):Show()
      SetCurEditBox("ChangGroupNameFrameContentNameEdit")
    end
  end
end

function ChangGroupNameFrame_OnEnterPressed()
  ChangGroupNameFrameModifyBtn_OnClick()
end

function ChangGroupNameFrameModifyBtn_OnClick()
  local edit = getglobal("ChangGroupNameFrameContentNameEdit")
  local editText = edit:GetText()
  if editText == "" then
    ShowGameTips(GetS(45), 3)
    return
  end
  if CheckFilterString(editText) then
    return
  end
  if string.find(editText, "#") then
    ShowGameTips(GetS(358), 3)
    return
  end
  local gFrameType = GetChatModel():GetGroupManageFrameType()
  if gFrameType == 1 then
    FriendGroupClient.NewCreateInfo.groupname = editText
  elseif gFrameType == 2 then
    GetChatModel():GetManageGroupInfo().groupname = editText
  end
  getglobal("GroupFriendFrameName"):SetText(ReplaceFilterString(editText))
  getglobal("ChangGroupNameFrame"):Hide()
end

function ChangGroupNameFrameCancelBtn_OnClick()
  getglobal("ChangGroupNameFrame"):Hide()
end

function GroupChat_OnChangeGroupName(extendData)
  getglobal("ChangGroupNameFrame"):Hide()
  local groupData = GetGroupDataByGroupId(extendData.GroupID)
  print("GroupChat_OnChangeGroupName", groupData)
  if groupData and extendData then
    if groupData.groupname ~= extendData.GroupName then
      groupData.groupname = extendData.GroupName
      AddNewGroupChatSystemMessage(CreateGroupChatSystemMsg(6, extendData.GroupID, extendData.GroupName, nil, extendData.send_time))
      UpdateGroupChatMessages(extendData.group_id, true)
    end
    groupData.iconType = extendData.iconType
    groupData.iconID = extendData.iconID
    local groupIdx = FindGroupChatIndex(extendData.GroupID)
    if 0 < groupIdx and groupIdx == CurrentGroupIndex and getglobal("GroupFriendFrame"):IsShown() then
      getglobal("GroupFriendFrameName"):SetText(ReplaceFilterString(extendData.GroupName))
    end
  end
end

function ShowNoneGroupInfo()
  local msgUIList = GetMsgUIList()
  local Max_Group_Messages = GetMaxGroupMessages()
  if 0 <= #msgUIList then
    for i = 1, Max_Group_Messages do
      if msgUIList[i] then
        msgUIList[i]:Hide()
      end
    end
  end
  getglobal("FriendChatFrameMainIcon_NoneGroup"):Show()
  getglobal("FriendChatFrameMainEmptyTxt_NoneGroup1"):Show()
  getglobal("FriendChatFrameMainEmptyTxt_NoneGroup2"):Show()
  getglobal("FriendChatFrameMainCreateGroupChatBtn_NoneGroup"):Show()
  getglobal("FriendChatFrameMainChatNoGroupIcon"):Show()
  getglobal("FriendChatFrameMainChatNoGourpText"):Show()
end

function HideNoneGroupInfo()
  getglobal("FriendChatFrameMainIcon_NoneGroup"):Hide()
  getglobal("FriendChatFrameMainEmptyTxt_NoneGroup1"):Hide()
  getglobal("FriendChatFrameMainEmptyTxt_NoneGroup2"):Hide()
  getglobal("FriendChatFrameMainCreateGroupChatBtn_NoneGroup"):Hide()
  getglobal("FriendChatFrameMainChatNoGroupIcon"):Hide()
  getglobal("FriendChatFrameMainChatNoGourpText"):Hide()
end

local CreateGroupChatBtn_NoneGroup_OnClick_Time = 0
FriendGroupClient = {
  NewCreateInfo = {}
}

function CreateGroupChatBtn_NoneGroup_OnClick_logic()
  if not isAbroadEvn() then
    FriendMgr:ReportFriendStandData("FRIEND_GROUPCHAT_CONTENT", "AddGroup", "click")
  end
  if #friendservice.group >= Max_Group_Number then
    return ShowGameTips(GetS(20633))
  end
  local time = os.time()
  if CreateGroupChatBtn_NoneGroup_OnClick_Time == 0 or 3 < time - CreateGroupChatBtn_NoneGroup_OnClick_Time then
    CreateGroupChatBtn_NoneGroup_OnClick_Time = time
    local groupName = GetS(20611, AccountManager:getNickName())
    local uin = AccountManager:getUin()
    GetChatModel():SetGroupManageFrameType(1)
    GetChatModel():ResetGroupToBeInvited()
    FriendGroupClient.NewCreateInfo = {}
    FriendGroupClient.NewCreateInfo.lord = uin
    FriendGroupClient.NewCreateInfo.groupname = groupName
    FriendGroupClient.NewCreateInfo.isAllowMemberInvite = 0
    FriendGroupClient.NewCreateInfo.members = {}
    table.insert(FriendGroupClient.NewCreateInfo.members, uin)
    print("CreateGroupChatBtn_NoneGroup_OnClick_logic", FriendGroupClient.NewCreateInfo)
    CurrentTabIndex_Group = 0
    getglobal("GroupFriendFrameBkg1"):SetHeight(492)
    getglobal("GroupFriendFrameConfirmNewBtn"):Show()
    updateGroupTabBtn(1)
    UpdateCreateGroupDetailInfo()
    getglobal("GroupFriendFrame"):Show()
  else
    return ShowGameTipsWithoutFilter(GetS(31028))
  end
end

function CreateGroupChatBtn_NoneGroup_OnClick()
  callGlobalFuncByName("Reporters", "CreateGroupChatBtn_NoneGroup_OnClick_report")
  CreateGroupChatBtn_NoneGroup_OnClick_logic()
end

function FriendCreateGroupChatBtn_OnClick()
  CreateGroupChatBtn_NoneGroup_OnClick_logic()
  table.insert(FriendGroupClient.NewCreateInfo.members, ChattingFriendUin)
  UpdateCreateGroupDetailInfo()
  getglobal("FriendChatFrameMainFuncFrame"):Hide()
  FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "Operation", "click", {standby1 = 4})
end

function GroupChatMemberDeleteTemplateBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local idx = parentFrame:GetClientID()
  local selfUin = AccountManager:getUin()
  local members = FriendGroupClient.NewCreateInfo.members
  local chosenUin = tonumber(members[idx])
  if selfUin ~= chosenUin then
    local temp = {}
    for i = 1, #members do
      if members[i] ~= chosenUin then
        table.insert(temp, members[i])
      end
    end
    FriendGroupClient.NewCreateInfo.members = temp
    UpdateCreateGroupDetailInfo()
  end
end

function UpdateCreateGroupDetailInfo()
  local boxUI = "GroupFriendFrameMemberList"
  local planeUI = boxUI .. "Plane"
  local offsetY = 10
  local memberlist = FriendGroupClient.NewCreateInfo.members
  local groupName = FriendGroupClient.NewCreateInfo.groupname
  print("UpdateCreateGroupDetailInfo==>1", memberlist)
  if #memberlist == 0 then
    getglobal("GroupFriendFrameInviteBtn"):Hide()
  else
    getglobal("GroupFriendFrameTitleName"):SetText(GetS(20640))
    getglobal(boxUI):SetHeight(275)
    for i = 1, Max_Group_Member_Number do
      local memberUI = boxUI .. "Member" .. i
      if HasUIFrame(memberUI) == false then
        break
      end
      local button = getglobal(memberUI)
      if i > #memberlist then
        button:Hide()
      else
        if i % 2 == 0 then
          offsetY = (i / 2 - 1) * 97
          button:SetPoint("topright", planeUI, "topright", 0, offsetY)
        else
          offsetY = (math.ceil(i / 2) - 1) * 97
          button:SetPoint("topleft", planeUI, "topleft", 0, offsetY)
        end
        local name, headicon
        if memberlist[i] == AccountManager:getUin() then
          name = AccountManager:getNickName()
          getglobal(memberUI .. "DeleteBtn"):Hide()
          getglobal(memberUI .. "GraedIcon"):SetTexUV("icon_group_owner")
          getglobal(memberUI .. "GraedName"):SetText(GetS(31007))
          SetGroupMembersIcon(memberlist[i], memberUI .. "Head")
        else
          local fridData = GetFriendDataByUin(memberlist[i])
          name = fridData.name
          SetGroupMembersIcon(memberlist[i], memberUI .. "Head")
          getglobal(memberUI .. "DeleteBtn"):Show()
          getglobal(memberUI .. "GraedIcon"):SetTexUV("icon_group_member")
          getglobal(memberUI .. "GraedName"):SetText(GetS(31008))
        end
        getglobal(memberUI .. "OperateBtn"):Hide()
        getglobal(memberUI .. "Name"):SetText(ReplaceFilterString(name))
        getglobal(memberUI .. "HeadIcon2"):Hide()
        button:Show()
      end
    end
  end
  getglobal("GroupFriendFrameInviteBtn"):Show()
  print("===========================>>>>>", FriendGroupClient.NewCreateInfo)
  if FriendGroupClient.NewCreateInfo and FriendGroupClient.NewCreateInfo.iconID and FriendGroupClient.NewCreateInfo.iconType then
    getglobal("GroupFriendFrameHeadIcon"):SetTexture(GetGroupIconPath(FriendGroupClient.NewCreateInfo))
    getglobal("GroupFriendFrameHead"):Show()
    getglobal("GroupFriendFrameAddHead"):Hide()
  end
  if #memberlist % 2 == 0 then
    totalHeight = #memberlist / 2 * 97
  else
    totalHeight = math.ceil(#memberlist / 2) * 97
  end
  getglobal("GroupFriendFrameMemberListPlane"):SetHeight(math.max(totalHeight, 267))
  getglobal("GroupFriendFrameName"):SetText(ReplaceFilterString(groupName))
  getglobal("GroupFriendFrameNum"):SetText(#memberlist .. "/" .. Max_Group_Member_Number)
end

local ACTOR_ATTACHED_TO_MODEL_INDEX = 0

local function GroupURLShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if tShareParams and tShareParams.shareType then
    tShareParams.shareType = tonumber(tShareParams.shareType)
  end
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.URL then
    return false
  end
  tShareParams = tShareParams or {}
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiURLFrameName = szUiMsgFrameName .. "URLFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiURLFrameName)
  local uiShareTitle = getglobal(szUiURLFrameName .. "Title")
  local uiShareDivider = getglobal(szUiURLFrameName .. "Divider")
  local uiShareText = getglobal(szUiURLFrameName .. "Text")
  local btnGoto = getglobal(szUiURLFrameName .. "GotoBtn")
  local btnThumbnail = getglobal(szUiURLFrameName .. "ThumbnailBtn")
  local uiThumbnailBtnPic = getglobal(szUiURLFrameName .. "ThumbnailBtnPic")
  local nUin = tMsg.uin
  local szFilename = "urlsharemsg" .. nMsgFrameId .. "uin" .. nUin .. ".png_"
  local szFilepath = "/data/http/thumbs/" .. szFilename
  btnThumbnail:SetClientUserData(0, t_share_data.ShareType.URL)
  if tShareParams.imageUrl and 0 < string.len(tShareParams.imageUrl) then
    btnThumbnail:Hide()
    if gFunc_isStdioFileExist(szFilepath) then
      gFunc_deleteStdioFile(szFilepath)
    end
    
    function downloadCallback()
      setkv(szFilename, szFilepath)
      uiThumbnailBtnPic:SetTexture(szFilepath)
      btnThumbnail:SetClientString(szFilepath)
      showPicNoStretch(uiThumbnailBtnPic:GetName())
      btnThumbnail:Show()
    end
    
    ns_http.func.downloadPng(tShareParams.imageUrl, szFilepath, nil, nil, downloadCallback)
    btnThumbnail:SetClientString(szFilepath)
  else
    uiThumbnailBtnPic:SetTexture("ui/mobile/texture2/bigtex/dnfx_gongyi.png")
    btnThumbnail:SetClientString("ui/mobile/texture2/bigtex/dnfx_gongyi.png")
    showPicNoStretch(uiThumbnailBtnPic:GetName())
    btnThumbnail:Show()
  end
  if 0 < string.len(tShareParams.title) then
    uiShareTitle:SetText(tShareParams.title)
    uiShareTitle:Show()
    uiShareDivider:Show()
    uiShareText:SetPoint("top", uiShareDivider:GetName(), "bottom", 0, 12)
  else
    uiShareTitle:Hide()
    uiShareDivider:Hide()
    uiShareText:SetPoint("topright", szUiURLFrameName, "topright", -12, 30)
  end
  uiShareText:SetText(tostring(tShareParams.content))
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  if tShareParams.url then
    btnGoto:SetClientString(tShareParams.url)
  end
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupSkinShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if not tShareParams then
    return false
  end
  if tShareParams.shareType ~= t_share_data.ShareType.SKIN and tShareParams.shareType ~= t_share_data.ShareType.CHAMELEON then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelBkg = getglobal(szUiShareFrameName .. "ModelBkg")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local nUin = tMsg.uin
  print("GroupSkinShareMsgHandle1", tMsg)
  local nSkinId = tShareParams.skinId
  if not nSkinId then
    return false
  end
  local tSkinDef = RoleSkinCsv:get(nSkinId)
  if not tSkinDef then
    return false
  end
  print("GroupSkinShareMsgHandle2", tSkinDef)
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorBody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local udSkinBody = UIActorBodyManager:newShareSkinBody(nUin, nMsgFrameId, nSkinId)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udSkinBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  else
    udSkinBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  end
  uiModelView:playActorAnim(100108, 0)
  if tSkinDef.ShowTimeEffect ~= nil then
    uiModelView:playEffect(tSkinDef.ShowTimeEffect, 0)
  end
  local szFormat = GetS(1511, tSkinDef.Name)
  szFormat = szFormat .. "\n" .. tSkinDef.Desc
  uiShareText:SetText(szFormat)
  uiShareText:SetHeight(96)
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  btnGoto:SetPoint("bottomright", szUiShareFrameName, "bottomright", -105, -8)
  btnGoto:SetClientUserData(1, nSkinId)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupRideShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.RIDE then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelBkg = getglobal(szUiShareFrameName .. "ModelBkg")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local uiHpIcon = getglobal(szUiShareFrameName .. "HpIcon")
  local uiHp = getglobal(szUiShareFrameName .. "Hp")
  local uiSpeedIcon = getglobal(szUiShareFrameName .. "SpeedIcon")
  local uiSpeed = getglobal(szUiShareFrameName .. "Speed")
  local uiJumpIcon = getglobal(szUiShareFrameName .. "JumpIcon")
  local uiJump = getglobal(szUiShareFrameName .. "Jump")
  local nUin = tMsg.uin
  local nHorseId = tShareParams.rideId
  if nHorseId == nil or nHorseId <= 0 then
    nHorseId = GetRideIdByIndex(1)
  end
  local nHorseLevel = tShareParams.rideLevel or AccountManager:getAccountData():getHorseLevel(nHorseId)
  if nHorseLevel == -1 then
    nHorseLevel = 1
  end
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorBody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local udHorseBody = UIActorBodyManager:newShareHorseBody(nUin, nMsgFrameId, nHorseId + nHorseLevel)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udHorseBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  else
    udHorseBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  end
  udHorseBody:setScale(0.5)
  uiModelView:setRotateAngle(40)
  uiModelView:playActorAnim(100108, 0)
  local tStoreHorseDef = DefMgr:getStoreHorseByID(nHorseId + nHorseLevel)
  if tStoreHorseDef == nil then
    return false
  end
  local tMonsterDef = MonsterCsv:get(tStoreHorseDef.BaseHorseID + nHorseLevel)
  local tHorseDef = DefMgr:getHorseDef(tStoreHorseDef.BaseHorseID + nHorseLevel)
  if tMonsterDef and tMonsterDef.Effect and tMonsterDef.Effect ~= "" then
    uiModelView:playEffect(tMonsterDef.Effect, 0)
  end
  if tHorseDef then
    uiHp:SetText(tHorseDef.MinHP)
    uiSpeed:SetText(tHorseDef.MinLandSpeed)
    uiJump:SetText(tHorseDef.MinJumpHeight)
    uiHpIcon:Show()
    uiHp:Show()
    uiSpeedIcon:Show()
    uiSpeed:Show()
    uiJumpIcon:Show()
    uiJump:Show()
  end
  for i = 1, 3 do
    local uiSkill = getglobal(szUiShareFrameName .. "Skill" .. i)
    local uiSkillIcon = getglobal(szUiShareFrameName .. "Skill" .. i .. "Icon")
    local uiSkillName = getglobal(szUiShareFrameName .. "Skill" .. i .. "Name")
    local tHorseAbilityDef = DefMgr:getHorseAbilityDef(tStoreHorseDef.Skill[i - 1])
    if tHorseAbilityDef then
      uiSkill:SetClientID(tStoreHorseDef.Skill[i - 1])
      uiSkillIcon:SetTexture("ui/rideskillicons/" .. tHorseAbilityDef.Icon .. ".png")
      uiSkillName:SetText(tHorseAbilityDef.Name)
      uiSkill:Show()
      if i == 2 then
        local uiSkillOne = getglobal(szUiShareFrameName .. "Skill1")
        uiSkillOne:SetPoint("topleft", uiHp:GetName(), "bottomright", -6, 2)
      elseif i == 3 then
        local uiSkillOne = getglobal(szUiShareFrameName .. "Skill1")
        uiSkillOne:SetPoint("topleft", uiHpIcon:GetName(), "bottomright", 2, 2)
      end
    else
      uiSkill:Hide()
    end
  end
  local szFormat = GetS(1513, tMonsterDef.Name)
  uiShareText:SetText(szFormat)
  uiShareText:SetHeight(21)
  uiShareText:SetPoint("topright", szUiShareFrameName, "topright", -12, 12)
  uiShareText:SetWidth(337)
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  btnGoto:SetClientUserData(1, nHorseId)
  btnGoto:SetClientUserData(2, nHorseLevel)
  btnGoto:SetPoint("bottomright", szUiShareFrameName, "bottomright", -105, -8)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupRoleShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.ROLE then
    return false
  end
  if not tShareParams.roleId and nRodeIndex ~= nil then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local btnMore = getglobal(szUiShareFrameName .. "MoreBtn")
  local nUin = tMsg.uin
  local nRodeIndex = tShareParams.roleIndex
  local nStorePlayerIndice = tShareParams.roleId
  if not tShareParams.roleId then
    if GetInst("UIManager"):GetCtrl("ShopRole") then
      nStorePlayerIndice = GetInst("UIManager"):GetCtrl("ShopRole"):GetRoleIdByIndex(nRodeIndex)
    else
      GetInst("UIManager"):Open("ShopRole")
      GetInst("UIManager"):Close("ShopRole")
      nStorePlayerIndice = GetInst("UIManager"):GetCtrl("ShopRole"):GetRoleIdByIndex(nRodeIndex)
    end
    if not nStorePlayerIndice then
      return false
    end
  end
  local nGeniusLevel = AccountManager:getAccountData():getGenuisLv(nStorePlayerIndice)
  if nGeniusLevel < 0 then
    nGeniusLevel = 0
  end
  local tRoleDef = DefMgr:getRoleDef(nStorePlayerIndice, nGeniusLevel)
  if tRoleDef == nil then
    return false
  end
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorBody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local udRoleBody = UIActorBodyManager:newShareRoleBody(nUin, nMsgFrameId, nStorePlayerIndice - 1)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udRoleBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  else
    udRoleBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  end
  uiModelView:playEffect(1038, 0)
  uiModelView:playActorAnim(100108, 0)
  local szFormat = GetS(1512, tRoleDef.Name)
  szFormat = szFormat .. "\n" .. tRoleDef.Name .. "\239\188\154" .. tRoleDef.Desc
  uiShareText:SetText(szFormat)
  uiShareText:SetHeight(120)
  uiShareText:SetPoint("topright", szUiShareFrameName, "topright", -12, 12)
  uiShareText:SetWidth(337)
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  btnGoto:SetClientUserData(1, nRodeIndex)
  btnGoto:SetPoint("bottomright", szUiShareFrameName, "bottomright", -105, -8)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupAvatarShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.AVATAR then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local btnMore = getglobal(szUiShareFrameName .. "MoreBtn")
  local nUin = tMsg.uin
  if not tShareParams.seatInfo or not tShareParams.avatarId then
    return false
  end
  print("AvatarShareMsgHandle(): tShareParams.seatInfo = ", table.tostring(tShareParams.seatInfo))
  local tAvatarSeatInfo = tShareParams.seatInfo
  tAvatarSeatInfo = SeatInfoRecover(tShareParams.seatInfo)
  print("AvatarShareMsgHandle(): tAvatarSeatInfo = ", tostring(tAvatarSeatInfo))
  local nAvatarId
  if not tAvatarSeatInfo then
    nAvatarId = tShareParams.avatarId
    nAvatarId = nAvatarId or 0
    if tMsg.uin == AccountManager:getUin() then
      tAvatarSeatInfo = deep_copy_table(GetUinSeatInfo(tMsg.uin, nAvatarId))
    else
      tAvatarSeatInfo = deep_copy_table(GetUinSeatInfo(nUin, nAvatarId))
    end
  end
  print("AvatarShareMsgHandle(): tAvatarSeatInfo = ", tostring(tAvatarSeatInfo))
  if m_tFriendShareAvatarSeatInfos == nil then
    m_tFriendShareAvatarSeatInfos = {}
  end
  local tShareAvatarSeatInfo = m_tFriendShareAvatarSeatInfos[nUin]
  if tShareAvatarSeatInfo == nil or next(tShareAvatarSeatInfo) == nil then
    tShareAvatarSeatInfo = {}
  end
  tShareAvatarSeatInfo[nMsgFrameId] = tAvatarSeatInfo
  m_tFriendShareAvatarSeatInfos[nUin] = tShareAvatarSeatInfo
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorBody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(tAvatarSeatInfo)
  local udAvatarBody
  if 0 < skin_id then
    udAvatarBody = UIActorBodyManager:newShareSkinBody(nUin, nMsgFrameId, skin_id)
  else
    udAvatarBody = UIActorBodyManager:newShareAvatarBody(nUin, nMsgFrameId, nMsgFrameId)
  end
  udAvatarBody = SeatInfoSetAvatarBody(udAvatarBody, deep_copy_table(tAvatarSeatInfo), tMsg.uin)
  uiModelView:setRotateAngle(40)
  if udAvatarBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:attachActorBody(udAvatarBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
    else
      udAvatarBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
    end
  end
  local szFormat = GetS(1514)
  if tAvatarSeatInfo and tAvatarSeatInfo.skin and tAvatarSeatInfo.skin[0] and tAvatarSeatInfo.skin[0].cfg and tAvatarSeatInfo.skin[0].cfg.Sex and tAvatarSeatInfo.skin[0].cfg.Sex == 2 then
    szFormat = GetS(1515)
  else
    szFormat = GetS(1514)
  end
  getglobal(szUiMsgFrameName .. "Text"):Hide()
  uiShareText:SetText(szFormat)
  uiShareText:SetPoint("topright", szUiShareFrameName, "topright", -12, 12)
  uiShareText:SetWidth(337)
  btnGoto:SetClientID(nMsgFrameId)
  btnGoto:SetClientUserData(0, t_share_data.ShareType.AVATAR)
  btnGoto:SetClientUserData(2, nUin)
  btnGoto:SetPoint("bottomleft", szUiShareFrameName, "bottomleft", 149, -8)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupAchieveShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  print("AchieveShareMsgHandle()", tMsg)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.ACHIEVE then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareAchieveFrame"
  local getglobal = getglobal
  local ui_frame = getglobal(szUiShareFrameName .. "Frame")
  local ui_icon = getglobal(szUiShareFrameName .. "Icon")
  local ui_Mask = getglobal(szUiShareFrameName .. "Mask")
  local ui_Text = getglobal(szUiShareFrameName .. "Text")
  local id = tShareParams.id
  local level = tShareParams.level
  local title = tShareParams.title
  local icon_Res = UIAchievementMgr:GetIconResources(id)
  local frame_Res = UIAchievementMgr:GetFrameResources(level)
  ui_Mask:Hide()
  if icon_Res ~= nil then
    ui_icon:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
    ui_icon:SetTexUV(icon_Res.icon_name .. ".png")
  end
  if frame_Res ~= nil then
    ui_frame:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
    ui_frame:SetTexUV(frame_Res .. ".png")
  end
  if level == 4 then
    ui_Mask:Show()
    ui_Mask:SetTexture("ui/mobile/effect/ico_medalf_4.png")
    ui_Mask:SetUVAnimation(100, true)
  elseif level == 5 then
    ui_Mask:Show()
    ui_Mask:SetTexture("ui/mobile/effect/ico_medalf_5.png")
    ui_Mask:SetUVAnimation(100, true)
  end
  ui_Text:SetText(GetS(20606, GetS(title)))
  local uiShareFrame = getglobal(szUiShareFrameName)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupWeaponSkinShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if not tShareParams then
    return false
  end
  if tShareParams.shareType ~= t_share_data.ShareType.WEAPON then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelBkg = getglobal(szUiShareFrameName .. "ModelBkg")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local nUin = tMsg.uin
  local nSkinId = tShareParams.skinId
  if not nSkinId then
    return false
  end
  local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(nSkinId)
  if not weaponDef then
    return false
  end
  local udOldActorBody = UIActorBodyManager:getChatShareBody(nUin, nMsgFrameId)
  if udOldActorBody == nil then
    udOldActorBody = uiModelView:getActorBody(ACTOR_ATTACHED_TO_MODEL_INDEX)
  end
  if udOldActorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      uiModelView:detachActorBody(udOldActorBody, ACTOR_ATTACHED_TO_MODEL_INDEX)
    else
      udOldActorBody:detachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX)
    end
  end
  local zipPath = string.format("%sdata/http/weapon/2000_%d.zip", GetClientInfo():getDataDir(), weaponDef.SkinID)
  local omodPath = string.format("2000_%d/%d.omod", weaponDef.SkinID, weaponDef.SkinID)
  local texPath = string.format("2000_%d/%d.png_", weaponDef.SkinID, weaponDef.SkinID)
  local udSkinBody = UIActorBodyManager:getItemsBody(zipPath, omodPath, texPath, tostring(nMsgFrameId))
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udSkinBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  else
    udSkinBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  end
  if weaponDef.Resize == 0 then
    weaponDef.Resize = 2.5
  end
  local posX = 0
  if weaponDef.EffectType == 2 or weaponDef.EffectType == 3 then
    posX = -40
    udSkinBody:setScale(0.4 * weaponDef.Resize)
  else
    udSkinBody:setScale(0.6 * weaponDef.Resize)
  end
  uiModelView:setActorPosition(posX, 40 + weaponDef.Highly, 0)
  uiModelView:setRotateAngle(90)
  local szFormat = GetS(120275, weaponDef.Name)
  szFormat = szFormat .. "\n" .. weaponDef.Desc
  uiShareText:SetText(szFormat)
  uiShareText:SetHeight(96)
  btnGoto:SetClientUserData(0, tShareParams.shareType)
  btnGoto:SetPoint("bottomright", szUiShareFrameName, "bottomright", -105, -8)
  btnGoto:SetClientUserData(1, nSkinId)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupVictoryMapShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.BATTLE_VICTORY then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  local szUiShareMapFrameName = szUiMsgFrameName .. "ShareMapFrame"
  local uiShareMapFrame = getglobal(szUiShareMapFrameName)
  local uiPic = getglobal(szUiShareMapFrameName .. "Pic")
  local nFromowid = tShareParams.fromowid
  if nFromowid == 0 then
    return false
  end
  uiMsgText:SetText(GetS(9327), 144, 101, 63)
  local owids = {nFromowid}
  local szUiShareMapFrameName = uiShareMapFrame:GetName()
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  local uiShareFrame = getglobal(szUiShareMapFrameName)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupFailureMapShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  if not tMsg.extend_data then
    return false
  end
  local tShareParams = JSON:decode(tMsg.extend_data)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.BATTLE_FAILURE then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  local getglobal = getglobal
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  local szUiShareMapFrameName = szUiMsgFrameName .. "ShareMapFrame"
  local uiShareMapFrame = getglobal(szUiShareMapFrameName)
  local uiPic = getglobal(szUiShareMapFrameName .. "Pic")
  local nFromowid = tShareParams.fromowid
  if nFromowid == 0 then
    return false
  end
  uiMsgText:SetText(GetS(9327), 144, 101, 63)
  local owids = {nFromowid}
  local szUiShareMapFrameName = uiShareMapFrame:GetName()
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  local uiShareFrame = getglobal(szUiShareMapFrameName)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

local function GroupMapShareMsgHandle(uiMsgFrame, tMsg, msgLocal)
  local getglobal = getglobal
  local nFromowid = 0
  local szMsgHeadText = "ShareMap,wid="
  local szUiMsgFrameName = uiMsgFrame:GetName()
  getglobal(szUiMsgFrameName .. "Bkg"):Show()
  if not tMsg.extend_data and not string.find(tMsg.text, szMsgHeadText) then
    return false
  end
  if tMsg.extend_data then
    local tShareParams = JSON:decode(tMsg.extend_data)
    if tShareParams and tShareParams.shareType == t_share_data.ShareType.MAP then
      nFromowid = tShareParams.fromowid
    end
  end
  if (not nFromowid or nFromowid == 0) and string.find(tMsg.text, szMsgHeadText) then
    nFromowid = tonumber(string.sub(tMsg.text, string.len(szMsgHeadText) + 1, -1)) or 0
  end
  if not nFromowid or nFromowid == 0 then
    return false
  end
  local szUiShareMapFrameName = szUiMsgFrameName .. "ShareMapFrame"
  local uiShareMapFrame = getglobal(szUiShareMapFrameName)
  local uiHeadBkg = szUiMsgFrameName .. "HeadBkg"
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  getglobal(szUiMsgFrameName .. "Bkg"):Show()
  uiMsgText:SetText(GetS(9327), 144, 101, 63)
  local owids = {nFromowid}
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  local uiShareFrame = getglobal(szUiShareMapFrameName)
  if msgLocal then
    uiShareFrame:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    uiShareFrame:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return true
end

function GroupInviteJoinRoomMsgHandle(uiMsgFrame, msgData, msgLocal)
  local ret = true
  local szMsgHeadText = "ShareMap,wid="
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local joinRoomUI = getglobal(szUiMsgFrameName .. "InviteJoinRoom")
  local uiHeadBkg = szUiMsgFrameName .. "HeadBkg"
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  if msgData.extend_data then
    print("kekeke InviteJoinRoomMsgHandle", uiMsgFrame:GetName(), msgData)
    local t_extend = msgData.extend_data
    if t_extend and (t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA") then
      joinRoomUI:Show()
      getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
      getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Hide()
      uiMsgText:SetText("", 144, 101, 63)
      local title = "\232\191\155\229\133\165\230\136\191\233\151\180"
      if msgData.uin == AccountManager:getUin() then
        title = AccountManager:getNickName()
        joinRoomUI:SetPoint("topright", szUiMsgFrameName .. "HeadBkg", "topleft", -20, -5)
      else
        local fridData = GetGroupMemberData(msgData.uin)
        title = fridData and fridData.name or FriendMgr:GetNullName()
        joinRoomUI:SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 20, -5)
      end
      if title then
        getglobal(joinRoomUI:GetName() .. "Title"):SetText(GetS(1198, ReplaceFilterString(title)))
      end
      local frindData = GetFriendDataByUin(msgData.uin)
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetGray(false)
      getglobal(joinRoomUI:GetName() .. "RoomName"):SetText(GetS(1199, t_extend.RoomName))
      local uin = getShortUin(t_extend.RoomUin)
      getglobal(joinRoomUI:GetName() .. "RoomUin"):SetText(GetS(1200, uin))
      local verText = GetS(1202)
      local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
      local roomVer = math.floor(t_extend.RoomVer / 256)
      if myVer ~= roomVer then
        verText = verText .. "#cEE5012" .. GetClientInfo():clientVersionToStr(t_extend.RoomVer) .. "#n"
      else
        verText = verText .. "#c268F2E" .. GetClientInfo():clientVersionToStr(t_extend.RoomVer) .. "#n"
      end
      getglobal(joinRoomUI:GetName() .. "RoomVer"):SetText(verText)
      local playerNumText = t_extend.PlayerNum .. "/" .. t_extend.PlayerMaxNum
      getglobal(joinRoomUI:GetName() .. "PlayerNum"):SetText(GetS(1201, playerNumText))
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(0, t_extend.RoomUin or 0)
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(1, t_extend.RoomVer)
      if t_extend.RoomType == "Rent_Room" then
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(2, t_extend.RoomId)
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientString(t_extend.Password)
      elseif t_extend.RoomType == "Onekey_Rent_Room" then
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(2, -2)
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientString(t_extend.Password)
      else
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(2, -1)
        getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientString(t_extend.Password)
      end
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(3, t_extend.GuestInCollaborationMode and 1 or 0)
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(4, msgData.time)
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserDataLL(0, t_extend.WorldID or 1)
      local eventTb = {
        standby1 = "2",
        standby2 = tostring(msgData.uin == AccountManager:getUin() and "1" or "2")
      }
      standReportEvent("31", "FRIEND_CHAT_CONTENT", "", "view", eventTb)
    else
      ret = false
      joinRoomUI:Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Show()
    end
  else
    ret = false
    joinRoomUI:Hide()
    getglobal(szUiMsgFrameName .. "Bkg"):Show()
  end
  if msgLocal then
    joinRoomUI:SetPoint("topleft", szUiMsgFrameName, "topleft", 144, 50)
  else
    joinRoomUI:SetPoint("topright", szUiMsgFrameName, "topright", -138, 50)
  end
  return ret
end

function UpdateGroupChatMessages(groupid, scollToBottom)
  print("UpdateGroupChatMessages")
  getglobal("FriendChatFrameMainChat"):Show()
  local groupIdx = FindGroupChatIndex(groupid)
  if CurrentTabIndex == 1 or groupIdx ~= CurrentGroupIndex then
    return
  end
  local getglobal = getglobal
  if not getglobal("FriendChatFrameMain"):IsShown() then
    return
  end
  UpdateGroupRedPoints(groupid)
  print("UpdateGroupChatMessages2")
  local y = 0
  local msglist
  if not friendservice.groupmsg.msg or not friendservice.groupmsg.msg[groupid] then
    msglist = {}
  else
    msglist = friendservice.groupmsg.msg[groupid].list
  end
  msglist = msglist or {}
  print("UpdateGroupChatMessages2-1", msglist)
  print("msgUIList", msgUIList)
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  for i = 1, Max_Group_Messages do
    local msgUi = msgUIList[i]
    if msgUi then
      if i <= #msglist then
        local msgData = msglist[i]
        msgUi:Show()
        local szUiMsgFrameName = msgUi:GetName()
        getglobal(szUiMsgFrameName .. "URLFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareAchieveFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareMapFrame"):Hide()
        getglobal(szUiMsgFrameName .. "InviteJoinRoom"):Hide()
        getglobal(szUiMsgFrameName .. "ShareFrameMoreBtn"):Hide()
        getglobal(szUiMsgFrameName .. "Text"):Show()
        getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
        getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
        getglobal(szUiMsgFrameName .. "CheckBtn"):Hide()
        getglobal(szUiMsgFrameName .. "TranslateBkg"):Hide()
        getglobal(szUiMsgFrameName .. "TranslateText"):Hide()
        local loadflagimg = getglobal(szUiMsgFrameName .. "LoadFlagImg")
        local notsend = getglobal(szUiMsgFrameName .. "NotSend")
        loadflagimg:Hide()
        notsend:Hide()
        local bkg = getglobal(szUiMsgFrameName .. "Bkg")
        bkg:SetPoint("topleft", szUiMsgFrameName, "topleft", 185, 50)
        local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
        local uiSysMsgText = getglobal(szUiMsgFrameName .. "SysText")
        local datetime = getglobal(szUiMsgFrameName .. "DateTime")
        datetime:Hide()
        msgData.time = Group_ChangeSendTimeToSecond(msgData.time)
        local time = os.date("*t", msgData.time) or 0
        local time_str = 0
        if time then
          time_str = string.format("%d-%d-%d      %d:%02d:%02d", time.year, time.month, time.day, time.hour, time.min, time.sec)
          print("time_str = ", time_str)
        end
        local uiArrowLeft = getglobal(szUiMsgFrameName .. "ShareMapFrameArrowLeftForGroupChat")
        uiArrowLeft:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        uiArrowLeft:SetTexUV("img_page_arrow.png")
        uiArrowLeft:setUvType(0)
        local uiArrowRight = getglobal(szUiMsgFrameName .. "ShareMapFrameArrowRightForGroupChat")
        uiArrowRight:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        uiArrowRight:SetTexUV("img_page_arrow.png")
        uiArrowRight:setUvType(4)
        local translateSrcUI = getglobal(szUiMsgFrameName .. "TranslateSrc")
        translateSrcUI:Hide()
        local msgIsR = true
        local headBkg = getglobal(szUiMsgFrameName .. "HeadBkg")
        if msgData.isSystemMsg then
          getglobal(szUiMsgFrameName .. "HeadIcon"):Hide()
          getglobal(szUiMsgFrameName .. "HeadBkg"):Hide()
          getglobal(szUiMsgFrameName .. "HeadNormal"):Hide()
          getglobal(szUiMsgFrameName .. "HeadPushedBG"):Hide()
          getglobal(szUiMsgFrameName .. "RoleNameLeft"):Hide()
          getglobal(szUiMsgFrameName .. "RoleNameRight"):Hide()
          bkg:Hide()
          uiArrowLeft:Hide()
          uiArrowRight:Hide()
          uiMsgText:Hide()
          translateSrcUI:Hide()
          datetime:Hide()
          uiSysMsgText:Show()
          if msgData.isAntiFraud then
            uiSysMsgText:SetText(msgData.text or "", 181, 181, 181)
          else
            uiSysMsgText:SetText(ReplaceFilterString(msgData.text or ""), 181, 181, 181)
          end
          if msgData.isTime then
            uiSysMsgText:SetText(time_str, 181, 181, 181)
          end
        else
          getglobal(szUiMsgFrameName .. "HeadIcon"):Show()
          getglobal(szUiMsgFrameName .. "HeadBkg"):Show()
          getglobal(szUiMsgFrameName .. "HeadNormal"):Show()
          getglobal(szUiMsgFrameName .. "HeadPushedBG"):Show()
          bkg:Show()
          uiMsgText:Show()
          uiSysMsgText:Hide()
          uiMsgText:SetPoint("top", szUiMsgFrameName .. "Bkg", "top", 0, 15)
          if if_open_google_translate_friend_chat() then
            if msgData.translate and next(msgData.translate) ~= nil then
              if msgData.translate[1].isShow then
                uiMsgText:SetText(ReplaceFilterString(msgData.translate[1].translatedText) or "", 144, 101, 63)
                translateSrcUI:SetText(TranslateLanguageSource(msgData.translate[1].sourceLanguage))
                translateSrcUI:Show()
              else
                uiMsgText:SetText(ReplaceFilterString(msgData.text) or "", 144, 101, 63)
              end
            else
              uiMsgText:SetText(ReplaceFilterString(msgData.text) or "", 144, 101, 63)
            end
          else
            uiMsgText:SetText(ReplaceFilterString(msgData.text) or "", 144, 101, 63)
          end
          if msgData.uin == AccountManager:getUin() then
            bkg:SetPoint("topleft", szUiMsgFrameName, "topleft", 255, 50)
            headBkg:SetPoint("topright", szUiMsgFrameName, "topright", -10, 10)
            uiArrowLeft:Hide()
            uiArrowRight:Show()
            getglobal(szUiMsgFrameName .. "RoleNameLeft"):Hide()
            getglobal(szUiMsgFrameName .. "RoleNameRight"):Show()
            msgIsR = true
            local memberData = GetGroupMemberData(msgData.uin)
            if memberData then
              getglobal(szUiMsgFrameName .. "RoleNameRight"):SetText(ReplaceFilterString(memberData.name))
            else
              getglobal(szUiMsgFrameName .. "RoleNameRight"):SetText("")
            end
            SetGroupMembersIcon(msgData.uin, szUiMsgFrameName .. "Head")
            if GroupChatMsgFlagList[groupid] == nil then
              GroupChatMsgFlagList[groupid] = {}
            end
            if msgData.is_success == false then
              if GroupChatMessageNotSendGet(groupid .. msgData.not_time) or msgData.not_send == true then
                loadflagimg:Hide()
                notsend:Show()
                GroupChatMsgFlagList[groupid][groupid .. msgData.not_time] = nil
              else
                loadflagimg:Show()
                notsend:Hide()
                if GroupChatMsgFlagList[groupid][groupid .. msgData.not_time] == nil then
                  GroupChatMsgFlagList[groupid][groupid .. msgData.not_time] = {}
                end
                GroupChatMsgFlagList[groupid][groupid .. msgData.not_time].name = szUiMsgFrameName
                GroupChatMsgFlagList[groupid][groupid .. msgData.not_time].data = msgData
              end
            else
              loadflagimg:Hide()
              notsend:Hide()
              if msgData.not_time then
                GroupChatMsgFlagList[groupid][groupid .. msgData.not_time] = nil
                ChatMessageNotSendDelete(groupid .. msgData.not_time)
              end
            end
          else
            bkg:SetPoint("topright", szUiMsgFrameName, "topright", -250, 50)
            headBkg:SetPoint("topleft", szUiMsgFrameName, "topleft", 10, 10)
            uiArrowLeft:Show()
            uiArrowRight:Hide()
            getglobal(szUiMsgFrameName .. "RoleNameLeft"):Show()
            getglobal(szUiMsgFrameName .. "RoleNameRight"):Hide()
            msgIsR = false
            local memberData = GetGroupMemberData(msgData.uin)
            if memberData then
              getglobal(szUiMsgFrameName .. "RoleNameLeft"):SetText(ReplaceFilterString(memberData.name))
            else
              getglobal(szUiMsgFrameName .. "RoleNameLeft"):SetText("")
            end
            SetGroupMembersIcon(msgData.uin, szUiMsgFrameName .. "Head")
          end
        end
        local usingNewVersion = msgData.src_user_version == 2
        local extHeight = 0
        if usingNewVersion and msgData.uin ~= AccountManager:getUin() then
          getglobal(szUiMsgFrameName .. "CheckBtn"):Show()
          extHeight = 90
        end
        local textHeight, uiText
        if msgData.isSystemMsg then
          uiText = uiSysMsgText
        else
          uiText = uiMsgText
        end
        if 0 < screenScaleY then
          textHeight = uiText:GetTotalHeight() / screenScaleY
        end
        if textHeight == 0 then
          textHeight = 26 / screenScaleY
        end
        textHeight = textHeight + extHeight
        uiText:SetSize(367, textHeight)
        bkg:SetSize(390, textHeight + 28)
        msgUi:SetSize(762, textHeight + 85)
        msgUi:SetPoint("top", "ChatMessagesPlane", "top", 0, y)
        loadflagimg:SetPoint("left", szUiMsgFrameName, "topleft", 215, 50 + (textHeight + 28) / 2)
        notsend:SetPoint("left", szUiMsgFrameName, "topleft", 215, 50 + (textHeight + 28) / 2)
        getglobal(szUiMsgFrameName .. "URLFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareAchieveFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareMapFrame"):Hide()
        getglobal(szUiMsgFrameName .. "InviteJoinRoom"):Hide()
        getglobal(szUiMsgFrameName .. "ShareFrameMoreBtn"):Hide()
        HideRideShareFrameUi(szUiMsgFrameName .. "ShareFrame")
        print("UpdateGroupChatMessages4", msgUi, msgData, msgIsR)
        local eventTb = {}
        local bReport = false
        eventTb.standby1 = 2
        if msgData.uin == AccountManager:getUin() then
          eventTb.standby1 = 1
        end
        eventTb.standby2 = 2
        if msgData.extend_data then
          if GroupURLShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "URLFrame"):Show()
            textHeight = 179
          elseif GroupSkinShareMsgHandle(msgUi, msgData, msgIsR) then
            print("UpdateGroupChatMessages5")
            getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
            textHeight = 179
          elseif GroupRideShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
            textHeight = 179
          elseif GroupRoleShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
            textHeight = 179
          elseif GroupAchieveShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "ShareAchieveFrame"):Show()
            textHeight = 179
          elseif GroupAvatarShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
            getglobal(szUiMsgFrameName .. "ShareFrameMoreBtn"):Show()
            textHeight = 179
          elseif GroupVictoryMapShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "ShareMapFrame"):Show()
            textHeight = 179
          elseif GroupFailureMapShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "ShareMapFrame"):Show()
            textHeight = 179
          elseif GroupMapShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "ShareMapFrame"):Show()
            textHeight = 112
          elseif GroupInviteJoinRoomMsgHandle(msgUi, msgData, msgIsR) then
            bReport = true
            eventTb.standby3 = 1
            getglobal(szUiMsgFrameName .. "InviteJoinRoom"):Show()
            textHeight = 130
          elseif GroupWeaponSkinShareMsgHandle(msgUi, msgData, msgIsR) then
            getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
            textHeight = 179
          else
            getglobal(szUiMsgFrameName .. "Text"):Show()
            local uiArrowLeft = getglobal(szUiMsgFrameName .. "ArrowLeft")
            uiArrowLeft:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
            uiArrowLeft:SetTexUV("img_page_arrow.png")
            uiArrowLeft:setUvType(0)
            local uiArrowRight = getglobal(szUiMsgFrameName .. "ArrowRight")
            uiArrowRight:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
            uiArrowRight:SetTexUV("img_page_arrow.png")
            uiArrowRight:setUvType(4)
          end
        end
        y = y + math.max(textHeight + 85, 106)
        if bReport then
          FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "ChatMessage", "view", eventTb)
        end
      else
        msgUi:Hide()
      end
    end
  end
  local chatMessagesFrame = getglobal("ChatMessages")
  local chatMessagesHeight = chatMessagesFrame:GetRealHeight()
  getglobal("ChatMessagesPlane"):SetHeight(math.max(y, chatMessagesHeight))
  if scollToBottom then
    chatMessagesFrame:setCurOffsetY(screenScaleY * math.min(0, chatMessagesHeight / screenScaleY - y))
  end
  if 1 <= #msglist then
    local length = #msglist
    local msgData = friendservice.groupmsg.msg[groupid]
    msgData.lastReadTime = msgData.list[length].time
    friendservice.savegroup_msg_manual()
  end
  threadpool:work(function()
    local frameFriendChatFrameMain = getglobal("FriendChatFrameMain")
    while frameFriendChatFrameMain:IsShown() and CurrentTabIndex == 2 and CurrentGroupIndex == groupIdx do
      local groupData = friendservice.group[CurrentGroupIndex]
      if not groupData then
        return
      end
      local listForReq = {}
      for i = 1, #groupData.members do
        local uin = groupData.members[i]
        local memberData = GetGroupMemberData(uin)
        memberData = memberData or CreateGroupMemberData(uin)
        friendservice.groupmembers[uin] = memberData
        if memberData.needpull and memberData.needpull < 3 then
          table.insert(listForReq, uin)
          memberData.needpull = memberData.needpull + 1
        end
      end
      for i = 1, 5 do
        if listForReq[i] then
          print("request for groupchat memberinfo")
          local code, ret = BuddyManager:query_friend_info(listForReq[i])
          if code == ErrorCode.OK then
            OnGroupMemberInfo(ret)
          else
            ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
          end
        end
      end
      threadpool:wait(2)
    end
  end)
  print("UpdateGroupChatMessages2-2", msglist)
end

function UpdateGroupMemberInfoInGroupChatFrame(memberData)
  print("UpdateGroupMemberInfoInGroupChatFrame,uin: ", memberData.uin)
  if not getglobal("FriendChatFrameMain"):IsShown() then
    return
  end
  if not CurrentTabIndex == 2 then
    return
  end
  local groupid = friendservice.group[CurrentGroupIndex].groupid
  local msglist
  if not friendservice.groupmsg.msg or not friendservice.groupmsg.msg[groupid] then
    msglist = {}
  else
    msglist = friendservice.groupmsg.msg[groupid].list
  end
  msglist = msglist or {}
  for i = 1, #msglist do
    if msglist[i].uin == memberData.uin then
      local msgUi = msgUIList[i]
      if msgUi then
        local szUiMsgFrameName = msgUi:GetName()
        getglobal(szUiMsgFrameName .. "HeadIcon"):SetTexture(groupChat_getHeadIconFullPath(memberData.uin))
      end
    end
  end
end

function Group_ChangeSendTimeToSecond(send_time)
  print("Group_ChangeSendTimeToSecond: send_time = ", send_time)
  if send_time then
    if 1558000000000 < send_time then
      send_time = math.floor(send_time / 1000)
    end
    print("resurt send_time = ", send_time)
    return send_time
  end
  return 0
end

function UpdateGroupRedPoints(groupid)
  print("UpdateGroupRedPoints:")
  local needSave = false
  local haveUnReadMsg = false
  local haveUnReadMsgGroupIds = {}
  for i = 1, #friendservice.group do
    local redtagUI = "FriendChatFrameMainGroupChatListItem" .. i .. "BasicInfoRedTag"
    if HasUIFrame(redtagUI) == false then
      break
    end
    local groupid = friendservice.group[i].groupid
    local groupidx = FindGroupChatIndex(groupid)
    local redtag = getglobal(redtagUI)
    if getglobal("FriendChatFrameMain"):IsShown() and CurrentTabIndex == 2 and groupid == friendservice.group[CurrentGroupIndex].groupid then
      print("UpdateGroupRedPoints: CurrentGroupIndex = ", CurrentGroupIndex)
      if SetGroupMessageUnReadedState(groupid, false) then
        needSave = true
      end
    end
    if friendservice.groupUnreadIdSet and friendservice.groupUnreadIdSet[groupid] then
      redtag:Show()
      haveUnReadMsg = true
      table.insert(haveUnReadMsgGroupIds, groupid)
    else
      redtag:Hide()
    end
  end
  if needSave then
    friendservice.save()
  end
  local groupidx = FindGroupChatIndex(groupid)
  if groupidx == 0 then
    return
  end
  local groupData = friendservice.group[groupidx]
  local ignore = true
  if groupData and groupData.ignoreAll then
    ignore = false
  end
  FriendMgr:UpdateViewInItems(FriendMgr.DlgType_MyGroups)
  if ignore and haveUnReadMsg or checkIsHaveUnReadFriendMsg() then
    ShowMiniLobbyBuddyRedTag()
  else
    HideMiniLobbyBuddyRedTag()
  end
  updateMyGroupBtnRedTag()
end

function SetGroupMessageUnReadedState(groupid, isUnReaded)
  print("SetGroupMessageUnReadedState:", groupid, isUnReaded, gDebugTraceback())
  if not groupid then
    return
  end
  local bRet = false
  if friendservice.groupUnreadIdSet[groupid] then
    if not isUnReaded then
      print("111")
      bRet = true
    end
  elseif isUnReaded then
    print("222")
    bRet = true
  end
  friendservice.groupUnreadIdSet[groupid] = isUnReaded
  LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\155\180\230\150\176 groupId=", groupid, ",isUnReaded=", isUnReaded)
  return bRet
end

function checkIsHaveUnReadGroupMsg()
  print("checkIsHaveUnReadGroupMsg:")
  for i = 1, #friendservice.group do
    local groupid = friendservice.group[i].groupid
    if friendservice.groupUnreadIdSet[groupid] then
      return true
    end
  end
  return false
end

function checkIsHaveUnReadFriendMsg()
  print("checkIsHaveUnReadFriendMsg:")
  local count1 = 0
  for uin, value in pairs(friendservice.myfriendsUnreadUinSet) do
    if value then
      count1 = count1 + 1
    end
  end
  if getglobal("FriendFrame"):IsShown() and getglobal("ApplyAddFrame"):IsShown() and friendservice.clientType == FriendMgr.Add_Apply_Friends then
    friendservice.askingAddFriendUnreadUinSet = {}
  end
  local count2 = 0
  for uin, value in pairs(friendservice.askingAddFriendUnreadUinSet) do
    if value then
      count2 = count2 + 1
    end
  end
  local count3 = 0
  if IsShouQChannel(GetClientInfo():getApiId()) and not SdkManager:checkQQLogin(false) and friendservice.unreadQQAuthorize then
    count3 = 1
  end
  if 0 < count1 + count2 + count3 then
    return true
  else
    return false
  end
end

function SortGroupListByLastChatTime()
  print("SortGroupListByLastChatTime:")
  local group = friendservice.group
  local groupmsg = friendservice.groupmsg
  if not CurrentGroupIndex or CurrentGroupIndex == 0 then
    return
  end
  if group and "table" == type(group) and next(group) then
    for i = 1, #group do
      local groupid = group[i].groupid
      group[i].lastChatTime = 0
      print("groupid = ", groupid)
      if friendservice.groupmsg and friendservice.groupmsg.msg and friendservice.groupmsg.msg[groupid] and friendservice.groupmsg.msg[groupid].list then
        local msgCount = #friendservice.groupmsg.msg[groupid].list
        if 0 < msgCount then
          local lastChatTime = friendservice.groupmsg.msg[groupid].list[msgCount].time or 0
          lastChatTime = Group_ChangeSendTimeToSecond(lastChatTime)
          group[i].lastChatTime = lastChatTime
          print("222: lastChatTime = ", group[i].lastChatTime)
        end
      end
    end
    local curSelectGroupId = group[CurrentGroupIndex].groupid
    
    local function sortFunc(group1, group2)
      if group1 and group2 then
        if group1.top == group2.top then
          if group1.lastChatTime == group2.lastChatTime then
            return false
          else
            return group1.lastChatTime > group2.lastChatTime
          end
        elseif group1.top == 1 then
          return true
        elseif group2.top == 1 then
          return false
        end
      end
      return false
    end
    
    table.sort(group, sortFunc)
    print("curSelectGroupId:old:", curSelectGroupId)
    for i = 1, #group do
      if curSelectGroupId == group[i].groupid then
        CurrentGroupIndex = i
      end
    end
    print("curSelectGroupId:new:", curSelectGroupId)
  end
end

function StartReqestLordInfoThread()
  threadpool:work(function()
    local frameFriendChatFrameMain = getglobal("FriendChatFrameMain")
    while frameFriendChatFrameMain:IsShown() and CurrentTabIndex == 2 and #friendservice.group > 0 do
      for i = 1, #friendservice.group do
        local lordid = friendservice.group[i].lord
        if lordid then
          local memberData = GetGroupMemberData(lordid)
          memberData = memberData or CreateGroupMemberData(lordid)
          friendservice.groupmembers[lordid] = memberData
          if memberData.needpull and memberData.needpull < 3 then
            print("request for lord info")
            memberData.needpull = memberData.needpull + 1
            local code, ret = BuddyManager:query_friend_info(lordid)
            if code == ErrorCode.OK then
              OnGroupMemberInfo(ret)
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        end
      end
      threadpool:wait(2)
    end
  end)
end

function GroupChatRoleHead_OnClick()
  if CurrentTabIndex == 1 then
    return
  end
  local parentFrame = this:GetParentFrame()
  local index = parentFrame:GetClientID()
  local groupid = friendservice.group[CurrentGroupIndex].groupid
  local msgData = friendservice.groupmsg.msg[groupid].list[index]
  if msgData and not msgData.isSystemMsg then
    local uin = msgData.uin
    if uin and uin ~= AccountManager:getUin() then
      SearchPlayerByUin(uin)
    end
  end
end

function ChatMsgNewVersionCheckBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local index = parentFrame:GetClientID()
  local msglist = friendservice.chatMessages[ChattingFriendUin]
  msglist = msglist or {}
  local msgData = msglist[index] or {}
  local isShare = msgData.isShare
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

function UpdateChatRequestListRedTag()
end

function GetChatModel()
  if not GetInst("UIManager") or not GetInst("UIManager"):GetCtrl("Chat") then
    local param = {}
    param.disableOperateUI = true
    GetInst("UIManager"):Open("Chat", param)
  end
  return GetInst("UIManager"):GetCtrl("Chat").model
end

function GroupChatMessageNotSend(msg)
  if not GroupChatMsgNotSendList then
    return
  end
  if not msg.not_time then
    return
  end
  GroupChatMsgNotSendList[friendservice.group[CurrentGroupIndex].groupid .. msg.not_time] = msg
  SaveNotSendGroupChatMessage(friendservice.group[CurrentGroupIndex].groupid, msg)
end

function GroupChatMessageNotSendGet(id)
  if GroupChatMsgNotSendList and id then
    return GroupChatMsgNotSendList[id]
  end
  return nil
end

function GroupChatMessageNotSendDelete(id)
  if GroupChatMsgNotSendList and id then
    GroupChatMsgNotSendList[id] = nil
  end
end

function UpdateGroupChatMsgNotSendRedList(uin, bool)
  if not ChatMsgNotSendRedList or not uin then
    return
  end
  ChatMsgNotSendRedList[uin] = bool
end

function GroupChatMessagesLoadFlag_OnUpdate()
  if not GroupChatMsgFlagList or friendservice.group[CurrentGroupIndex] == nil then
    return
  end
  local groupid = friendservice.group[CurrentGroupIndex].groupid
  for k, val in pairs(GroupChatMsgFlagList) do
    for i, v in pairs(val) do
      if v then
        if k == groupid then
          ChatMessagesLoadFlagRotate(v.name)
        end
        if v.time_count == nil then
          v.time_count = 0
        end
        if v.time_count >= 10 then
          GroupChatMessageNotSend(v.data)
          if k == groupid and getglobal("FriendChatFrameMainGroupChatList"):IsShown() then
            getglobal(v.name .. "NotSend"):Show()
            getglobal(v.name .. "LoadFlagImg"):Hide()
          else
            UpdateGroupChatMsgNotSendRedList(k, true)
          end
          val[i] = nil
        else
          v.time_count = v.time_count + arg1
          getglobal(v.name .. "NotSend"):Hide()
          getglobal(v.name .. "LoadFlagImg"):Show()
        end
      end
    end
  end
end

function GroupChatMessageNotSend_OnClick()
  local parentFrame = this:GetParentFrame()
  local index = parentFrame:GetClientID()
  local groupid = friendservice.group[CurrentGroupIndex].groupid
  local msglist
  if not friendservice.groupmsg.msg or not friendservice.groupmsg.msg[groupid] then
    msglist = {}
  else
    msglist = friendservice.groupmsg.msg[groupid].list
  end
  local firstMsgIndex = math.max(#msglist - Max_Group_Messages + 1, 1)
  local msgData = deep_copy_table(msglist[firstMsgIndex + index - 1])
  local msgUi = getglobal("ChatMessagesMsg" .. index)
  local szUiMsgFrameName = msgUi:GetName()
  if msgData == nil or next(msgData) == nil then
    return
  end
  GroupChatMessageNotSendDelete(groupid .. msgData.not_time)
  getglobal(szUiMsgFrameName .. "NotSend"):Hide()
  GroupChatMsgFlagList[groupid][groupid .. msgData.not_time] = nil
  table.remove(msglist, firstMsgIndex + index - 1)
  ReqSendGroupChatMessage(groupid, msgData.text, msgData.shareData, msgData.Type)
end

function CheckUserSouGouState()
  return 0
end

function SouGouFrame_OnShow()
  local text = getglobal("CheckChatSouGouFrameTipsTxt")
end

function SouGouFrameCloseBtn_OnClick()
  getglobal("CheckChatSouGouFrame"):Hide()
end

function SouGouFrameConfirmBtn_OnClick()
  SouGouFrameCloseBtn_OnClick()
end

function SouGouFrameStrategyBtn_OnClick()
  open_http_link("https://api.miniworldbox.com/post/2910239")
end

function GotoDownloadNewVersionGame(tp)
  local url = ""
  local url_list = {
    ClientUrl:GetUrlString("HttpsSenAccess", "r/rs"),
    ClientUrl:GetUrlString("HttpsSenAccess", "r/Ns"),
    ClientUrl:GetUrlString("HttpsSenAccess", "r/Ss"),
    ClientUrl:GetUrlString("HttpsSenAccess", "r/Vs"),
    ClientUrl:GetUrlString("HttpsSenAccess", "r/4s"),
    ClientUrl:GetUrlString("HttpsSenAccess", "r/8s"),
    ClientUrl:GetUrlString("HttpsSenAccess", "r/us"),
    ClientUrl:GetUrlString("HttpsSenAccess", "r/gs")
  }
  url = url_list[tp] or ClientUrl:GetUrlString("HttpsMiniChat", "")
  if url ~= "" then
    open_http_link(url)
  end
end

function IsOpenGotoNewVersionGame()
  if ns_version and ns_version.diversion and type(ns_version.diversion) == "table" then
    return ns_version.diversion.onshow == 1
  end
  return false
end

function GetMsgUIList()
  return msgUIList
end

function GetMaxGroupMessages()
  return Max_Group_Messages
end

function GetMax_Group_Member_Number()
  return Max_Group_Member_Number
end

function GetCurrentGroupIndex()
  return CurrentGroupIndex
end

function FriendChatFrameMiniCaption_OnShow()
  FriendMgr:ReportFriendStandData("FRIEND_CHAT_DEFAULT", "-", "view")
end

function FriendChatFrame_SetChatTips()
  local tipsText = getglobal("FriendChatFrameMainChatTipsTxt")
  tipsText:SetPoint("left", "FriendChatFrameMainChatTipsBtn", "left", 45, 2)
  if IsOverseasVer() or isAbroadEvn() then
    tipsText:SetText(GetS(4718) .. "#r#n" .. GetS(31051), 73, 70, 63)
  else
    tipsText:SetText(GetS(4718) .. "#r#n" .. GetS(100704), 73, 70, 63)
  end
end
