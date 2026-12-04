local string = _G.string
local table = _G.table
local tonumber = _G.tonumber
local tostring = _G.tostring
local getglobal = _G.getglobal
local showPicNoStretch = _G.showPicNoStretch
local deep_copy_table = _G.deep_copy_table
local ReqMapInfo = _G.ReqMapInfo
local Log = _G.Log
local GetS = _G.GetS
ChattingFriendUin = -1
local emojis = {
  sTitle = GetS(20285),
  {code = "#A106", icon = "qinqin.png"},
  {
    code = "#A101",
    icon = "xieyanxiao.png"
  },
  {code = "#A104", icon = "xianqi.png"},
  {code = "#A102", icon = "baimu.png"},
  {
    code = "#A103",
    icon = "shengqi.png"
  },
  {code = "#A105", icon = "daku.png"},
  {code = "#A107", icon = "xihuan.png"},
  {
    code = "#A108",
    icon = "wabikong.png"
  },
  {
    code = "#A109",
    icon = "dianzan.png"
  },
  {code = "#A110", icon = "haixiu.png"},
  {code = "#A111", icon = "liulei.png"},
  {code = "#A112", icon = "keai.png"},
  {
    code = "#A113",
    icon = "shouqibao.png"
  },
  {code = "#A114", icon = "kun.png"},
  {code = "#A115", icon = "jingya.png"},
  {code = "#A116", icon = "yun.png"},
  {
    code = "#A117",
    icon = "shaojiao.png"
  },
  {code = "#A118", icon = "bye.png"}
}
_G.FreeChatEmojiCfg = emojis
MaxFriends = 120
local MaxMessages = 50
FriendFrame_FirstShow = true
local m_nCurrentFriendEntry = 0
FriendFrame_CurTabIndex = nil
NeedUpdateMyFriendList = false
NeedUpdateChatMessages = false
NeedUpdateFollowingPlayers = false
NeedUpdateFansPlayers = false
NeedUpdateAddingFriends = false
NeedUpdateQQAuthOrize = false
NeedUpdateBlacklist = false
NeedUpdateMyGroupList = false
IsMyFriendsRefreshing = false
IsFriendChatFameRefreshing = false
IsFriendStatusRefrash = false
SelectFriendRefreshIndex = 0
IsRoomBlacklistView = false
local FriendEntryHeights = {
  [FriendMgr.DlgType_MyFriends] = 105,
  [FriendMgr.DlgType_MyQQFriends] = 105,
  [FriendMgr.DlgType_RecentPlaymate] = 105,
  [FriendMgr.DlgType_NearbyFriends] = 105,
  [FriendMgr.DlgType_FollowingPlayers] = 105,
  [FriendMgr.DlgType_AddingFriends] = 105,
  [FriendMgr.DlgType_QQAuthorizeBox] = 110,
  [FriendMgr.DlgType_BlackListPanel] = 105
}
local FriendRedDotListeners = {}
local FriendMergeRedDotListeners = {}
friendStatisticID = nil
friendStatisticSrc = nil
recentPlaymate = {
  player_Max = 20,
  playerUins = {},
  playersData = {},
  cacheRecentInfo = {},
  load = function()
    if recentPlaymate.playerUins then
    end
  end,
  setPlayerUin = function(uin, time, version)
    local isFriend = IsMyFriend(uin)
    if isFriend then
      return
    end
    if recentPlaymate.playerUins then
      for k, v in pairs(recentPlaymate.playerUins) do
        if v == uin then
          table.remove(recentPlaymate.playerUins, k)
          table.insert(recentPlaymate.playerUins, 1, uin)
          recentPlaymate.cacheRecentInfo[uin] = recentPlaymate.cacheRecentInfo[uin] or {}
          recentPlaymate.cacheRecentInfo[uin].playTime = time
          recentPlaymate.cacheRecentInfo[uin].roomName = RoomInteractiveData.curRoomName
          if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
            recentPlaymate.cacheRecentInfo[uin].roomName = GetS(28850)
          end
          recentPlaymate.cacheRecentInfo[uin].version = version
          return
        end
      end
    end
    local num = #recentPlaymate.playerUins
    if num >= recentPlaymate.player_Max then
      local t_uin = recentPlaymate.playerUins[recentPlaymate.player_Max]
      table.remove(recentPlaymate.playerUins, recentPlaymate.player_Max)
      recentPlaymate.cacheRecentInfo[t_uin] = nil
      recentPlaymate.playersData[t_uin] = nil
    end
    table.insert(recentPlaymate.playerUins, 1, uin)
    recentPlaymate.cacheRecentInfo[uin] = recentPlaymate.cacheRecentInfo[uin] or {}
    recentPlaymate.cacheRecentInfo[uin].playTime = time
    recentPlaymate.cacheRecentInfo[uin].roomName = RoomInteractiveData.curRoomName
    if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
      recentPlaymate.cacheRecentInfo[uin].roomName = GetS(28850)
    end
    recentPlaymate.cacheRecentInfo[uin].version = version
    return true
  end,
  removePlayerByUin = function(uin)
    if recentPlaymate.playerUins then
      for k, v in pairs(recentPlaymate.playerUins) do
        if v == uin then
          table.remove(recentPlaymate.playerUins, k)
          recentPlaymate.cacheRecentInfo[uin] = nil
          recentPlaymate.playersData[uin] = nil
          RecentPlaymate_SwitchIn()
        end
      end
    end
  end
}
local ChatMsgFlagList = {}
local ChatMsgNotSendList = {}
local ChatMsgNotSendRedList = {}

function SetStatisticIdAndSrc(statisticid, str)
  friendStatisticID = statisticid
  friendStatisticSrc = str
end

function if_open_translate_friend_chat()
  if isAbroadEvn() and gFunc_if_open_abroadenv_translate_friend_chat then
    return gFunc_if_open_abroadenv_translate_friend_chat()
  else
    return if_open_google_translate_friend_chat()
  end
end

function FriendFrame_OnLoad()
  UITemplateBaseFuncMgr:registerFunc("FriendFrameHelpBtn", FriendFrameHelpBtn_OnClick, "\229\165\189\229\143\139\229\184\174\229\138\169\230\140\137\233\146\174")
  UITemplateBaseFuncMgr:registerFunc("FriendFrameCloseBtn", FriendFrameCloseBtn_OnClick, "\229\165\189\229\143\139\229\133\179\233\151\173\230\140\137\233\146\174")
  getglobal("FriendFrameTitleName"):SetText(GetS(209))
  FriendFrame_AddGameEvent()
  if IsShouQChannel(GetClientInfo():getApiId()) then
    getglobal("FriendFrameTabsQQAuthorizeBtn"):Show()
  else
    getglobal("FriendFrameTabsQQAuthorizeBtn"):Hide()
  end
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.ReturnToLoginFrame_Logout, FriendFrameCloseBtn_OnClick)
end

function FriendFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.UpdateRoom, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateRoom, context)
    arg1 = GameEventType.UpdateRoom
    FriendFrame_OnEvent()
  end)
end

function FriendFrame_OnEvent()
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  if getglobal("FriendFrame"):IsShown() then
    if not IsFriendStatusRefrash then
      return
    end
    if arg1 == "GIE_UPDATE_ROOM" then
      local ge = GameEventQue:getCurEvent()
      local result = ge.body.room.result
      print("hh FriendFrame_OnEvent GIE_UPDATE_ROOM, result=", result)
      if result == 1 then
        ShowFriendStatusRefresh()
      end
      SelectFriendRefreshIndex = 0
      IsFriendStatusRefrash = false
    end
  end
end

function FriendFrame_OnUpdate()
  if getglobal("FriendFrame"):IsShown() then
    if NeedUpdateFollowingPlayers and getglobal(FriendMgr.DlgType_FollowingPlayers):IsShown() then
      UpdateFollowingPlayers()
    end
    if NeedUpdateAddingFriends and getglobal("ApplyAddFrame"):IsShown() then
      FriendMgr:UpdateAddingFriendListView()
    end
    if NeedUpdateQQAuthOrize and getglobal("FriendFrameQQAuthorizeFrame"):IsShown() then
      UpdateQQAuthorize()
    end
    if NeedUpdateMyGroupList and getglobal(FriendMgr.DlgType_MyGroups):IsShown() then
      UpdateMyGroupsListLayout()
    end
    UpdateShareMapDownBtnUI()
    if getglobal("FriendChatFrame"):IsShown() then
      UpdateUI_WaterMark("FriendChatFrameWaterMarkFrameFont")
      getglobal("FriendFrameWaterMarkFrameFont"):SetText("")
    else
      UpdateUI_WaterMark("FriendFrameWaterMarkFrameFont")
    end
  end
end

function BlackListPanel_OnUpdate()
  if NeedUpdateBlacklist and getglobal(FriendMgr.DlgType_BlackListPanel):IsShown() then
    ShowBlacklistDetail()
  end
end

function FriendFrameCloseBtn_OnClick()
  FriendMgr:ReportFriendStandData("FRIEND_TOP", "Close", "click")
  if getglobal("FriendFrame"):IsShown() then
    getglobal("FriendFrame"):Hide()
  end
end

function FriendFrameTabsAddFriendsBtn_OnClick()
  GetInst("ActivityAddFriendsManager"):OpenAddFriendsView()
end

function UpdateQQAuthorizeBtnState()
  getglobal("FriendFrameTabsQQAuthorizeBtn"):Hide()
  if IsShouQChannel(GetClientInfo():getApiId()) and not SdkManager:checkQQLogin(false) then
    getglobal("FriendFrameTabsQQAuthorizeBtn"):Show()
  end
end

function FriendEntryBasicInfoTemplate_OnClick()
  local parentFrame = this:GetParentFrame()
  local index = FriendMgr:GetItemClientUserDataID(parentFrame)
  local fridData = friendservice.myfriends[index]
  if string.find(parentFrame:GetName(), FriendMgr.DlgType_AddingFriends) then
    fridData = friendservice.askingAddFriendUsers[index]
  end
  print("kekeke FriendEntryBasicInfoTemplate_OnClick", fridData)
  if fridData and fridData.needpull then
    local uin = tonumber(fridData.uin)
    local uinPrev = 1000000000
    if uin < uinPrev then
      uin = uinPrev + uin
    end
    local code, ret = BuddyManager:query_friend_info(uin)
    if code == ErrorCode.OK then
      OnFriendInfo(ret)
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
  end
end

function FriendEntryBasicInfoTemplateHead_OnClick()
  local parentFrame = this:GetParentFrame():GetParentFrame()
  local index = FriendMgr:GetItemClientUserDataID(parentFrame)
  if FriendMgr:SetHeadOutFameShow(parentFrame:GetName(), parentFrame:GetClientString()) then
    return
  end
  if string.find(parentFrame:GetName(), "MyFriendsEntry") then
    local frienduin = tonumber(parentFrame:GetClientString())
    if frienduin and frienduin ~= GetMiniCaptainUin() then
      SearchPlayerByUin(frienduin)
      standReportEvent("43", "FRIEND_PERSONAL_INFO_TOP", "-", "view")
    end
  elseif string.find(parentFrame:GetName(), "MyQQFriendsEntry") then
    local uin = tonumber(parentFrame:GetClientString())
    if uin and uin ~= GetMiniCaptainUin() then
      SearchPlayerByUin(uin)
    end
  elseif string.find(parentFrame:GetName(), "NearbyFriendsEntry") then
    local fridData = friendservice.nearbyFriends[index]
    SearchPlayerByUin(fridData.uin)
  elseif string.find(parentFrame:GetName(), "RecentPlaymateEntry") then
    local uin = recentPlaymate.playerUins[index]
    if uin then
      SearchPlayerByUin(uin)
    end
  elseif string.find(parentFrame:GetName(), "FollowingPlayersEntry") then
    local fridData = friendservice.followingPlayers[index]
    SearchPlayerByUin(fridData.uin)
  elseif string.find(parentFrame:GetName(), "AddingFriendsEntry") then
    if friendservice.clientType == FriendMgr.Add_Apply_Groups then
      return
    end
    local fridData = friendservice.askingAddFriendUsers[index]
    if fridData then
      SearchPlayerByUin(fridData.uin)
      ApplyAddFrameClose_OnClick()
    else
      local uin = friendservice.askingAddFriendUnreadUinSet[index]
      local code, ret = BuddyManager:query_friend_info(uin)
      if code == ErrorCode.OK then
        OnFriendInfo(ret)
      else
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      end
    end
  end
end

function FriendTabBtnTemplate_OnClick()
  local index = this:GetClientID()
  FriendSwitchTabs(index)
end

function FriendFrameTabsAddFriendBtn_OnClick()
end

function FriendFrameTabsQQAuthorizeBtn_OnClick()
  FriendSwitchTabs(6)
end

function FriendInitTabs()
  local friendFrameTabsName = FriendMgr.DlgType_FriendFrame .. "Tabs"
  getglobal(friendFrameTabsName .. "Tab1Txt"):SetText(GetS(4719))
  getglobal(friendFrameTabsName .. "Tab2Txt"):SetText(GetS(31001))
  getglobal(friendFrameTabsName .. "Tab3Txt"):SetText(GetS(9326))
  getglobal(friendFrameTabsName .. "Tab4Txt"):SetText(GetS(4721))
  getglobal(friendFrameTabsName .. "Tab5Txt"):SetText(GetS(4722))
  getglobal(friendFrameTabsName .. "Tab6Txt"):SetText(GetS(9325))
  getglobal(friendFrameTabsName .. "Tab7Txt"):SetText(GetS(35204))
end

function FriendSwitchTabs(index)
  if not friendservice.test and (index == 3 or index == 4 or index == 5) then
    ShowGameTips(GetS(4746), 3)
    index = FriendFrame_CurTabIndex
  end
  local friendFrameName = FriendMgr.DlgType_FriendFrame
  if FriendFrame_CurTabIndex ~= index then
    FriendMgr:SetHeadOutFameHide()
    CancelAllDownloadingThumbnails()
    FriendFrame_CurTabIndex = index
    getglobal(FriendMgr.DlgType_MyFriends):Hide()
    getglobal(FriendMgr.DlgType_MyQQFriends):Hide()
    getglobal(FriendMgr.DlgType_RecentPlaymate):Hide()
    getglobal(FriendMgr.DlgType_NearbyFriends):Hide()
    getglobal(FriendMgr.DlgType_FollowingPlayers):Hide()
    getglobal(FriendMgr.DlgType_BlackListPanel):Hide()
    getglobal(FriendMgr.DlgType_MyGroups):Hide()
    getglobal(friendFrameName .. "TabsBlacklistClearBtn"):Hide()
    getglobal(friendFrameName .. "TabsSearchBkg"):Hide()
    getglobal(friendFrameName .. "TabsSearchEdit"):Hide()
    getglobal(friendFrameName .. "TabsSearchEdit"):SetText("")
    getglobal(friendFrameName .. "TabsSearchBtn"):Hide()
    getglobal(friendFrameName .. "TabsAddFriendListBtn"):Show()
    getglobal(friendFrameName .. "TabsAddFriendBtn"):Show()
    getglobal(friendFrameName .. "TabsRefreshBtn"):Show()
    getglobal(friendFrameName .. "TabsAddGroupsBtn"):Hide()
    getglobal(friendFrameName .. "TabsInvitationQQFriendsBtn"):Hide()
    getglobal(friendFrameName .. "TabsInvitationQQFriendsBtn"):Hide()
    getglobal(FriendMgr:GetFriendFollowingTabName()):Hide()
    getglobal(friendFrameName .. "TabsFriendCountText"):Hide()
    getglobal(friendFrameName .. "QQAuthorizeFrame"):Hide()
    getglobal(friendFrameName .. "Go2Top"):Hide()
    if getglobal(friendFrameName .. "ContFrame1"):GetHeight() < 594 then
      getglobal(friendFrameName .. "ContFrame1"):SetSize(1072, 594)
      getglobal(friendFrameName .. "ContFrame1"):SetPoint("topleft", friendFrameName, "topleft", 194, 116)
    end
    if index == 1 then
      getglobal(FriendMgr.DlgType_MyFriends):Show()
      GetChatModel():SetChatType(index)
      MapDownloadReportMgr:SetFriendDownloadType(ReportDefine.friendDefine.Friend)
      getglobal(friendFrameName .. "TabsSearchBkg"):Show()
      getglobal(friendFrameName .. "TabsSearchEdit"):Show()
      getglobal(friendFrameName .. "TabsSearchBtn"):Show()
      getglobal(friendFrameName .. "TabsFriendCountText"):Show()
      MyFriends_OnSwitchIn()
    elseif index == 2 then
      GetChatModel():SetChatType(index)
      getglobal(FriendMgr.DlgType_MyGroups):Show()
      getglobal(friendFrameName .. "TabsAddFriendBtn"):Hide()
      getglobal(friendFrameName .. "TabsAddGroupsBtn"):Show()
      getglobal(friendFrameName .. "TabsRefreshBtn"):Hide()
      MyGroups_OnSwitchIn()
    elseif index == 3 then
      getglobal(FriendMgr.DlgType_RecentPlaymate):Show()
      MapDownloadReportMgr:SetFriendDownloadType(ReportDefine.friendDefine.Playmate)
      RecentPlaymate_SwitchIn()
      SetStatisticIdAndSrc(6000, FriendMgr.DlgType_RecentPlaymate)
    elseif index == 4 then
      getglobal(FriendMgr.DlgType_NearbyFriends):Show()
      NearbyFriend_OnSwitchIn()
      SetStatisticIdAndSrc(6000, "NearbyFriend")
    elseif index == 5 then
      getglobal(FriendMgr.DlgType_FollowingPlayers):Show()
      MapDownloadReportMgr:SetFriendDownloadType(ReportDefine.friendDefine.Attention)
      FollowingPlayers_OnSwitchIn()
      SetStatisticIdAndSrc(6000, "FlollowingPlaysAddFriend")
    elseif index == 6 then
      getglobal(FriendMgr.DlgType_BlackListPanel):Show()
      getglobal(friendFrameName .. "TabsBlacklistClearBtn"):Show()
      getglobal(friendFrameName .. "TabsAddFriendBtn"):Hide()
      ShowBlacklistDetail()
      MapDownloadReportMgr:SetFriendDownloadType(ReportDefine.friendDefine.BlackList)
    elseif index == 7 then
      getglobal(friendFrameName .. "TabsAddFriendBtn"):Hide()
      getglobal(friendFrameName .. "TabsAddFriendListBtn"):Hide()
      getglobal(friendFrameName .. "TabsInvitationQQFriendsBtn"):Show()
      getglobal(FriendMgr.DlgType_MyQQFriends):Show()
      MapDownloadReportMgr:SetFriendDownloadType(ReportDefine.friendDefine.QQFriend)
      UpdateMyQQFriendList()
    end
    for i = 1, 7 do
      if i == index then
        getglobal(friendFrameName .. "TabsTab" .. i .. "Normal"):Hide()
        getglobal(friendFrameName .. "TabsTab" .. i .. "Selected"):Show()
        getglobal(friendFrameName .. "TabsTab" .. i .. "Txt"):SetTextColor(255, 153, 63)
      else
        getglobal(friendFrameName .. "TabsTab" .. i .. "Normal"):Show()
        getglobal(friendFrameName .. "TabsTab" .. i .. "Selected"):Hide()
        getglobal(friendFrameName .. "TabsTab" .. i .. "Txt"):SetTextColor(158, 225, 231)
      end
    end
  end
end

function MyFriends_OnSwitchIn()
  UpdateMyFriendList()
  SetMyFriendGo2TopBtnState(false)
end

function MyFriend_Go2Top_OnClick()
  SetMyFriendGo2TopBtnState(true)
end

function SetMyFriendGo2TopBtnState(bMoveTop)
  local gotoTopBtn = getglobal("FriendFrameGo2Top")
  local dlgType = FriendMgr.DlgType_MyFriends
  local listView = FriendMgr:GetListView(dlgType)
  if listView and gotoTopBtn then
    local bChange = false
    if bMoveTop then
      gotoTopBtn:Hide()
      bChange = true
    else
      local curOffsetY = listView:getCurOffsetY()
      local panelHeight = FriendMgr:GetListViewPanelTotalSize(dlgType).height
      local viewHeight = listView:GetRealHeight2()
      if curOffsetY < -10 and panelHeight > viewHeight then
        if not gotoTopBtn:IsShownSelf() then
          bChange = true
          gotoTopBtn:Show()
        end
      elseif gotoTopBtn:IsShownSelf() then
        bChange = true
        gotoTopBtn:Hide()
      end
    end
    if not bChange then
      return
    end
    local size = FriendMgr:GetListViewSize(dlgType)
    local params = copy_table(size)
    if gotoTopBtn:IsShown() then
      params.height = params.height - 25
    end
    FriendMgr:SetListViewSize(listView, params)
    if bMoveTop then
      listView:scrollToTop()
    end
    gotoTopBtn:SetPoint("bottom", listView:GetName(), "top", 0, -4)
  end
end

function MyFriendEntryTemplateDeleteBtn_OnClick()
  local uin = FriendMgr:GetItemStringID(this:GetParentFrame())
  if uin then
    MyFriend_DeleteFriendByUin(uin)
  end
end

function MyFriend_DeleteFriendByUin(uin)
  Log("MyFriend_DeleteFriendByIndex: uin = " .. uin)
  MessageBox(1, GetS(36), function(btn, uin)
    if btn == "left" then
      ReqDeleteFriend(uin)
      FriendMgr:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "DeleteInterface", "click", {standby1 = 1, standby3 = uin})
    elseif btn == "right" then
      FriendMgr:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "DeleteInterface", "click", {standby1 = 2, standby3 = uin})
    end
  end, uin)
end

function MyFriendEntryTemplateChatBtn_OnClick(index)
  local fridData
  if index then
    fridData = FriendMgr:GetDataWithTypeIndex(FriendMgr.DlgType_MyFriends, index)
  else
    local parentFrame = this:GetParentFrame()
    fridData, index = FriendMgr:GetDataWithID(FriendMgr.DlgType_MyFriends, FriendMgr:GetItemStringID(parentFrame))
    if FriendMgr:GetApplyingTotalNum() > 0 then
      index = index - 1
    end
  end
  if index and fridData then
    local reportData = {
      standby1 = 1,
      standby3 = fridData.uin
    }
    LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\229\143\150\230\182\136 uin=", fridData.uin)
    FriendMgr:ReportFriendStandData("FRIEND_FRIEND_CONTENT", "Chat", "click", reportData)
    m_nCurrentFriendEntry = index
    Log("MyFriendEntryTemplateChatBtn_OnClick, index = " .. index)
    FriendChat_OpenFrame(1100)
    FriendChat_EnterChat(fridData)
    CheckUserSouGouState()
  end
end

function MyFriendListSorter(src, des)
  if src.apply_num and not des.apply_num then
    return true
  end
  if not src.apply_num and des.apply_num then
    return false
  end
  if src.is_online and not des.is_online then
    return true
  end
  if not src.is_online and des.is_online then
    return false
  end
  if not src.is_online and not des.is_online then
    return MyFriendListSorterOffline(src, des)
  end
  return MyFriendListSorterOnline(src, des)
end

function MyFriendListSorterOnline(src, des)
  if friendservice.myfriendsUnreadUinSet[src.uin] and not friendservice.myfriendsUnreadUinSet[des.uin] then
    return true
  end
  if not friendservice.myfriendsUnreadUinSet[src.uin] and friendservice.myfriendsUnreadUinSet[des.uin] then
    return false
  end
  if friendservice.myfriendsUnreadUinSet[src.uin] and friendservice.myfriendsUnreadUinSet[des.uin] then
    if (src.last_chat or 0) > (des.last_chat or 0) then
      return true
    end
    if (src.last_chat or 0) < (des.last_chat or 0) then
      return false
    end
  end
  if src.is_ingame and not des.is_ingame then
    return true
  end
  if not src.is_ingame and des.is_ingame then
    return false
  end
  if GetInst("MembersSysMgr"):IsMemberByUin(src.uin) and not GetInst("MembersSysMgr"):IsMemberByUin(des.uin) then
    return true
  end
  if not GetInst("MembersSysMgr"):IsMemberByUin(src.uin) and GetInst("MembersSysMgr"):IsMemberByUin(des.uin) then
    return false
  end
  return src.name < des.name
end

function MyFriendListSorterOffline(src, des)
  if friendservice.myfriendsUnreadUinSet[src.uin] and not friendservice.myfriendsUnreadUinSet[des.uin] then
    return true
  end
  if not friendservice.myfriendsUnreadUinSet[src.uin] and friendservice.myfriendsUnreadUinSet[des.uin] then
    return false
  end
  if (src.lastLoginTime or 0) > (des.lastLoginTime or 0) then
    return true
  end
  if (src.lastLoginTime or 0) < (des.lastLoginTime or 0) then
    return false
  end
  return src.name < des.name
end

function MyFriendListSorterByLine(src, des)
  if src.apply_num and not des.apply_num then
    return true
  end
  if not src.apply_num and des.apply_num then
    return false
  end
  if src.is_online and not des.is_online then
    return true
  end
  if not src.is_online and des.is_online then
    return false
  end
  if src.is_ingame and not des.is_ingame then
    return true
  end
  if not src.is_ingame and des.is_ingame then
    return false
  end
  return src.name < des.name
end

function IsSortMyFriendsListByLine()
  local ListLen = #friendservice.myfriends
  for i = 1, ListLen do
    local fridData = friendservice.myfriends[i]
    if friendservice.myfriendsUnreadUinSet[fridData.uin] then
      return
    end
  end
  table.sort(friendservice.myfriends, MyFriendListSorterByLine)
end

function MergeNoPullFriendsUinList()
  local t = {}
  print("kekeke MergeNoPullFriendsUinList", friendservice.myfrienduins)
  for uin, _ in pairs(friendservice.myfrienduins) do
    local fridData = GetFriendDataByUin(uin)
    if fridData == nil then
      local r = LuaInterface:lshift(1, friendservice.friend_relation.friend_eachother)
      local fridData = CreateFriendData()
      fridData.name = FriendMgr:GetNullName()
      fridData.uin = uin
      fridData.gender = 0
      fridData.is_online = false
      fridData.is_ingame = false
      fridData.is_inteam = false
      fridData.headurl = nil
      fridData.headskin = nil
      fridData.headmodel = 0
      fridData.headframe = nil
      fridData.relation = DecodeRelation(r)
      fridData.needpull = 1
      table.insert(t, fridData)
    else
      fridData.needpull = 2
    end
  end
  for i = 1, #t do
    table.insert(friendservice.myfriends, t[i])
  end
  print("kekeke MergeNoPullFriendsUinList2222222222222", friendservice.myfriends)
  t = {}
  for uin, _ in pairs(friendservice.askingAddFriendUnreadUinSet) do
    local fridData = GetAskingAddFriendUserByUin(uin)
    if fridData == nil then
      local r = LuaInterface:lshift(1, friendservice.friend_relation.friend_beapply)
      local fridData = CreateFriendData()
      fridData.name = FriendMgr:GetNullName()
      fridData.uin = uin
      fridData.gender = 0
      fridData.is_online = false
      fridData.is_ingame = false
      fridData.is_inteam = false
      fridData.headurl = nil
      fridData.headskin = nil
      fridData.headmodel = 0
      fridData.headframe = nil
      fridData.relation = DecodeRelation(r)
      fridData.needpull = 1
      table.insert(t, fridData)
    else
      fridData.needpull = 2
    end
  end
  for i = 1, #t do
    table.insert(friendservice.askingAddFriendUsers, t[i])
  end
  t = {}
  if friendservice.followinguins then
    for uin, _ in pairs(friendservice.followinguins) do
      local fridData = GetFlowingPlayerData and GetFlowingPlayerData(uin) or nil
      if fridData == nil then
        local r = LuaInterface:lshift(1, friendservice.friend_relation.friend_toattention)
        local fridData = CreateFriendData()
        fridData.name = FriendMgr:GetNullName()
        fridData.uin = uin
        fridData.gender = 0
        fridData.is_online = false
        fridData.is_ingame = false
        fridData.is_inteam = false
        fridData.headurl = nil
        fridData.headskin = nil
        fridData.headmodel = 0
        fridData.headframe = nil
        fridData.relation = DecodeRelation(r)
        fridData.needpull = 1
        table.insert(t, fridData)
      else
        fridData.needpull = 2
      end
    end
    for i = 1, #t do
      table.insert(friendservice.followingPlayers, t[i])
    end
  end
  t = {}
  if friendservice.fansuins then
    for uin, _ in pairs(friendservice.fansuins) do
      local fridData = GetFansPlayerData and GetFansPlayerData(uin) or nil
      if fridData == nil then
        local r = LuaInterface:lshift(1, friendservice.friend_relation.friend_beattention)
        local fridData = CreateFriendData()
        fridData.name = FriendMgr:GetNullName()
        fridData.uin = uin
        fridData.gender = 0
        fridData.is_online = false
        fridData.is_ingame = false
        fridData.is_inteam = false
        fridData.headurl = nil
        fridData.headskin = nil
        fridData.headmodel = 0
        fridData.headframe = nil
        fridData.relation = DecodeRelation(r)
        fridData.needpull = 1
        table.insert(t, fridData)
      else
        fridData.needpull = 2
      end
    end
    for i = 1, #t do
      table.insert(friendservice.fansPlayers, t[i])
    end
  end
end

function MyFriendsRefreshUpdate()
  if IsMyFriendsRefreshing then
    return
  end
  IsMyFriendsRefreshing = true
  threadpool:work(function()
    while true do
      if NeedUpdateMyFriendList then
        table.sort(friendservice.myfriends, MyFriendListSorter)
        if getglobal(FriendMgr.DlgType_MyFriends):IsShown() then
          UpdateMyFriendList()
        elseif isShouQPlatform() and IsShowQQFriendView() then
          UpdateMyQQFriendList()
        end
      end
      threadpool:wait(1)
    end
  end)
end

function FriendChatFrameMainListRefreshUpdate()
  if IsFriendChatFameRefreshing then
    return
  end
  print("FriendChatFrameMainListRefreshUpdate")
  IsFriendChatFameRefreshing = true
  threadpool:work(function()
    while true do
      local chatListName = "FriendChatFrameMainList"
      if getglobal(chatListName):IsShown() then
        local chatListItemName = chatListName .. "Item"
        for i = 1, MaxFriends do
          if HasUIFrame(chatListItemName .. i) == false then
            break
          end
          local fridUi = getglobal(chatListItemName .. i)
          local box = getglobal(chatListName)
          local top = fridUi:GetRealTop()
          local boxtop = box:GetRealTop()
          if fridUi:IsShown() and top - boxtop <= 540 then
            local fridData = friendservice.myfriends[i]
            if fridData and fridData.needpull and fridData.needpull < 3 then
              fridData.needpull = fridData.needpull + 1
              local code, ret = BuddyManager:query_friend_info(fridData.uin)
              if getglobal(chatListName):IsShown() then
                if code == ErrorCode.OK then
                  OnFriendInfo(ret)
                elseif code == ErrorCode.ACCOUNT_DB_NOT_FOUND then
                  UpdateFriendEntry(fridUi, nil)
                else
                  ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                end
              end
            end
          end
        end
      end
      threadpool:wait(2)
    end
  end)
end

function ListSortVip(list)
  local listCount = #list
  if listCount <= 0 then
    return {}
  end
  local reorgList = {}
  local onl_v_List = {}
  local onl_List = {}
  local of_v_List = {}
  local ofl_List = {}
  for index, value in ipairs(list) do
    local uin = value.uin
    if uin == GetMiniCaptainUin() then
      table.insert(reorgList, value)
    elseif value.is_online then
      if GetInst("MembersSysMgr"):IsMemberByUin(uin) then
        table.insert(onl_v_List, value)
      else
        table.insert(onl_List, value)
      end
    elseif GetInst("MembersSysMgr"):IsMemberByUin(uin) then
      table.insert(of_v_List, value)
    else
      table.insert(ofl_List, value)
    end
  end
  
  local function insertFunc(mergeTab, sourceTab)
    for i, v in ipairs(sourceTab) do
      table.insert(mergeTab, v)
    end
  end
  
  insertFunc(reorgList, onl_v_List)
  insertFunc(reorgList, onl_List)
  insertFunc(reorgList, of_v_List)
  insertFunc(reorgList, ofl_List)
  list = reorgList
  return reorgList
end

function UpdateMyFriendList(sort)
  print("UpdateMyFriendList:", sort)
  NeedUpdateMyFriendList = false
  if sort then
    table.sort(friendservice.myfriends, MyFriendListSorter)
  end
  EnsureHasMiniCaption()
  getglobal("FriendFrameTabsFriendCountText"):SetText(#friendservice.myfriends .. "/" .. MaxFriends)
  local dlgType = FriendMgr.DlgType_MyFriends
  FriendMgr:SetDataWithType(dlgType, FriendMgr:GetOriginDataWithType(dlgType))
  local bReset = FriendMgr:GetListViewReset(dlgType)
  FriendMgr:RefreshListView(dlgType, {
    area_refresh = not bReset
  })
  local count = #FriendMgr:GetDataWithType(dlgType)
  FriendMgr:RefreshListEmptyView(dlgType, count <= 0)
  if getglobal("FriendChatFrame"):IsShown() then
    FrameChat_UpdateFriendList(true)
  end
  UpdateRedTags()
end

function UpdateRedTags()
  local needSave = false
  local dlgType = FriendMgr.DlgType_MyFriends
  FriendMgr:UpdateViewInItems(dlgType)
  dlgType = FriendMgr.DlgType_SearchFriendFrame
  FriendMgr:UpdateViewInItems(dlgType)
  dlgType = FriendMgr.DlgType_MyFriends
  local friendDatas = FriendMgr:GetOriginDataWithType(dlgType)
  local frienduin
  for i = 1, #friendDatas do
    frienduin = friendDatas[i].uin
    if frienduin and 0 < frienduin then
      local bContinue = true
      if bContinue then
        if getglobal("FriendFrame"):IsShown() and FriendFrame_CurTabIndex == 1 and ChattingFriendUin == frienduin and SetChatMessageReaded(frienduin, true) then
          needSave = true
        end
        local chatCellRedTag = getglobal("FriendChatFrameMainListItem" .. i .. "BasicInfoRedTag")
        if friendservice.myfriendsUnreadUinSet[frienduin] then
          if getglobal("FriendChatFrame"):IsShown() then
            chatCellRedTag:Show()
          end
        elseif ChatMsgNotSendRedList[frienduin] then
          if getglobal("FriendChatFrame"):IsShown() then
            chatCellRedTag:Show()
          end
        elseif getglobal("FriendChatFrame"):IsShown() then
          chatCellRedTag:Hide()
        end
        local redDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.FriendChat, frienduin)
        NewRedDotMgr:UpdateUI()
      end
    end
  end
  updateFriendBtnRedTag()
  if needSave then
    friendservice.save()
  end
end

function updateMyGroupBtnRedTag()
end

function updateFriendBtnRedTag()
  local count1 = 0
  for uin, value in pairs(friendservice.myfriendsUnreadUinSet) do
    if not IsMyFriend(uin) then
      friendservice.myfriendsUnreadUinSet[uin] = nil
    elseif value then
      count1 = count1 + 1
    end
  end
  if getglobal("FriendFrame"):IsShown() and getglobal("ApplyAddFrame"):IsShown() then
    if friendservice.clientType == FriendMgr.Add_Apply_Friends then
      friendservice.askingAddFriendUnreadUinSet = {}
    else
      friendservice.askingGroupRedFlag = false
    end
  end
  local count2 = 0
  for uin, value in pairs(friendservice.askingAddFriendUnreadUinSet) do
    if value then
      count2 = count2 + 1
    end
  end
  local count3 = 0
  print("UpdateRedTags unreadQQAuthorize", friendservice.unreadQQAuthorize)
  if IsShouQChannel(GetClientInfo():getApiId()) and not SdkManager:checkQQLogin(false) and friendservice.unreadQQAuthorize then
    count3 = 1
  end
  if 0 < count3 then
    getglobal("FriendFrameTabsQQAuthorizeBtnRedTag"):Show()
  else
    getglobal("FriendFrameTabsQQAuthorizeBtnRedTag"):Hide()
  end
  local haveUnReadGroupMsg = checkIsHaveUnReadGroupMsg()
  if 0 < count1 + count2 + count3 or haveUnReadGroupMsg then
    ShowMiniLobbyBuddyRedTag()
    getglobal("GongNengFrameFriendBtnRedTag"):Show()
  else
    HideMiniLobbyBuddyRedTag()
    getglobal("GongNengFrameFriendBtnRedTag"):Hide()
  end
  updateMyGroupBtnRedTag()
end

function onUpdateRedDotApply()
  local redDot_groupApply = NewRedDotMgr:GetRedDotData(NewRedDotConst.E_DataType.FriendGroupApply)
  local redDot_friendApply = NewRedDotMgr:GetRedDotData(NewRedDotConst.E_DataType.FriendApply)
  local redDotNum = redDot_groupApply.redDotNum + redDot_friendApply.redDotNum
  NewRedDotMgr:UpdateOldUI(getglobal("FriendFrameTabsAddFriendListBtn"), redDot_friendApply.redDotType, redDotNum)
  LogRedDot("\229\165\189\229\143\139-\231\148\179\232\175\183\230\149\176\233\135\143\229\136\183\230\150\176 \229\165\189\229\143\139=", redDot_friendApply.redDotNum, ",\231\190\164\231\187\132=", redDot_groupApply.redDotNum)
end

function onUpdateRedDotAllTab(tabIdx)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.FriendMyFriend)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.FriendMyGroup)
end

function onUpdateRedDotTab(dataType, redDotType, redDotNum, userData)
  local msgTag
  if dataType == NewRedDotConst.E_MergeDataType.FriendMyFriend then
    msgTag = friendservice.msgTag.Chat
    NewRedDotMgr:UpdateOldUI(getglobal("FriendFrameTabsTab1"), redDotType, redDotNum)
    LogRedDot("\229\165\189\229\143\139-\229\165\189\229\143\139\233\161\181\231\173\190-\231\186\162\231\130\185\230\149\176\233\135\143=", redDotNum)
  elseif dataType == NewRedDotConst.E_MergeDataType.FriendMyGroup then
    msgTag = friendservice.msgTag.Group
    NewRedDotMgr:UpdateOldUI(getglobal("FriendFrameTabsTab2"), redDotType, redDotNum)
    LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132\233\161\181\231\173\190-\231\186\162\231\130\185\230\149\176\233\135\143=", redDotNum)
  end
  if msgTag and userData and userData.isCancel and userData.opId then
    friendservice:clearOfflineMsgList(msgTag, userData.opId)
    friendservice:saveOfflineMsgList(msgTag)
  end
end

local g_FriendShareMaps = {}
local g_IsDownLoadingShareMaps = false
m_tFriendShareAvatarSeatInfos = {}
local m_nShareAvatarSeatId = 0
local ACTOR_ATTACHED_TO_MODEL_INDEX = 0
local FILE_AVATAR_SHARE_SEAT_INFO = "shareavatarseatinfo"
local MAP_SHARE_TYPE_MINIWORKS = 0
local MAP_SHARE_TYPE_BATTLE_VICTORY = 1
local MAP_SHARE_TYPE_BATTLE_FAILURE = 2
local m_nCurrentMapShareType = MAP_SHARE_TYPE_MINIWORKS

function SetCurrentFriendEntry(index)
  m_nCurrentFriendEntry = index
end

function GetCurrentFriendEntry()
  return m_nCurrentFriendEntry
end

local function URLShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tostring(tMsg.extend_data))
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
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
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry] and friendservice.myfriends[m_nCurrentFriendEntry].uin
  if not nUin then
    return
  end
  local szFilename = "urlsharemsg" .. nMsgFrameId .. "uin" .. nUin .. ".png_"
  local szFilepath = "/data/http/thumbs/" .. szFilename
  btnThumbnail:SetClientUserData(0, t_share_data.ShareType.URL)
  if tShareParams.imageUrl and 0 < string.len(tShareParams.imageUrl) then
    btnThumbnail:Hide()
    if gFunc_isStdioFileExist(szFilepath) then
      gFunc_deleteStdioFile(szFilepath)
    end
    Log("URLShareMsgHandle(): szCacheFilepath = " .. tostring(szCacheFilepath))
    
    function downloadCallback()
      setkv(szFilename, szFilepath)
      Log("downloadCallback(): szFilepath = " .. tostring(szFilepath))
      Log("downloadCallback(): tostring(uiThumbnailBtnPic) = " .. tostring(uiThumbnailBtnPic))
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
  return true
end

local function SkinShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams then
    return false
  end
  if tShareParams.shareType ~= t_share_data.ShareType.SKIN and tShareParams.shareType ~= t_share_data.ShareType.CHAMELEON then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("SkinShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelBkg = getglobal(szUiShareFrameName .. "ModelBkg")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry].uin
  local nSkinId = tShareParams.skinId
  if not nSkinId then
    return false
  end
  local tSkinDef = RoleSkinCsv:get(nSkinId)
  if not tSkinDef then
    return false
  end
  if nSkinId == 30 then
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
  local udSkinBody = UIActorBodyManager:getSkinBodyWithoutCache(nSkinId)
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
  return true
end

local function WeaponSkinShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams then
    return false
  end
  if tShareParams.shareType ~= t_share_data.ShareType.WEAPON then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("WeaponSkinShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelBkg = getglobal(szUiShareFrameName .. "ModelBkg")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry] and friendservice.myfriends[m_nCurrentFriendEntry].uin
  if not nUin then
    return
  end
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
  return true
end

local function RideShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.RIDE then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("RideShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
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
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry].uin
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
  local udHorseBody = UIActorBodyManager:getHorseBody(nHorseId + nHorseLevel, false)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    uiModelView:attachActorBody(udHorseBody, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  else
    udHorseBody:attachUIModelView(uiModelView, ACTOR_ATTACHED_TO_MODEL_INDEX, false)
  end
  local scale = 0.5
  local horseDef = DefMgr:getHorseDef(nHorseId + nHorseLevel)
  if horseDef and 0 < horseDef.ShopUIScale then
    scale = scale * horseDef.ShopUIScale
  end
  udHorseBody:setScale(scale)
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
  return true
end

function HideRideShareFrameUi(szUiShareFrameName)
  local getglobal = getglobal
  local uiHpIcon = getglobal(szUiShareFrameName .. "HpIcon")
  local uiHp = getglobal(szUiShareFrameName .. "Hp")
  local uiSpeedIcon = getglobal(szUiShareFrameName .. "SpeedIcon")
  local uiSpeed = getglobal(szUiShareFrameName .. "Speed")
  local uiJumpIcon = getglobal(szUiShareFrameName .. "JumpIcon")
  local uiJump = getglobal(szUiShareFrameName .. "Jump")
  uiHpIcon:Hide()
  uiHp:Hide()
  uiSpeedIcon:Hide()
  uiSpeed:Hide()
  uiJumpIcon:Hide()
  uiJump:Hide()
  for i = 1, 3 do
    getglobal(szUiShareFrameName .. "Skill" .. i):Hide()
  end
end

local function RoleShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.ROLE then
    return false
  end
  if not tShareParams.roleId and nRodeIndex ~= nil then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("RoleShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local btnMore = getglobal(szUiShareFrameName .. "MoreBtn")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry].uin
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
  return true
end

local function AvatarShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.AVATAR then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local szUiShareFrameName = szUiMsgFrameName .. "ShareFrame"
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("AvatarShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiShareFrame = getglobal(szUiShareFrameName)
  local uiShareText = getglobal(szUiShareFrameName .. "Text")
  local uiModelView = getglobal(szUiShareFrameName .. "Model")
  local btnGoto = getglobal(szUiShareFrameName .. "GotoBtn")
  local btnMore = getglobal(szUiShareFrameName .. "MoreBtn")
  local nUin = friendservice.myfriends[m_nCurrentFriendEntry].uin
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
  return true
end

function OnSaveAvatarShareSeatInfo(nDesUin, tMsg, nMsgIndex)
  local szMsgHeadText = "ShareAvatar,id="
  if tMsg and tMsg.text and string.len(tMsg.text) > 0 and string.find(tMsg.text, szMsgHeadText, 0, false) then
    local nAvatarId = string.sub(tMsg.text, string.len(szMsgHeadText) + 1, -1)
    nAvatarId = nAvatarId or 1
    if not m_tFriendShareAvatarSeatInfos then
      m_tFriendShareAvatarSeatInfos = {}
    end
    local tShareAvatarSeatInfo = m_tFriendShareAvatarSeatInfos[nDesUin]
    if tShareAvatarSeatInfo == nil then
      local jsonSeatInfo = getkv(nDesUin, FILE_AVATAR_SHARE_SEAT_INFO)
      Log("OnSaveAvatarShareSeatInfo(): jsonSeatInfo = " .. tostring(jsonSeatInfo))
      Log("\n")
      if jsonSeatInfo and string.len(jsonSeatInfo) > 0 then
        tShareAvatarSeatInfo = JSON:decode(jsonSeatInfo)
      else
        tShareAvatarSeatInfo = {}
      end
    end
    local tAvatarSeatInfo
    if AccountManager:getUin() == tMsg.uin then
      tAvatarSeatInfo = deep_copy_table(GetUinSeatInfo(tMsg.uin, nAvatarId))
    else
      tAvatarSeatInfo = deep_copy_table(GetUinSeatInfo(nDesUin, nAvatarId))
    end
    tShareAvatarSeatInfo[nMsgIndex] = tAvatarSeatInfo
    setkv(nDesUin, JSON:encode(tShareAvatarSeatInfo), FILE_AVATAR_SHARE_SEAT_INFO)
    if m_tFriendShareAvatarSeatInfos then
      m_tFriendShareAvatarSeatInfos[nDesUin] = tShareAvatarSeatInfo
    end
  end
end

local function VictoryMapShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.BATTLE_VICTORY then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("VictoryMapShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  local szUiShareMapFrameName = szUiMsgFrameName .. "ShareMapFrame"
  local uiShareMapFrame = getglobal(szUiShareMapFrameName)
  local uiPic = getglobal(szUiShareMapFrameName .. "Pic")
  local nFromowid = tShareParams.fromowid
  if nFromowid == 0 then
    return false
  end
  uiMsgText:SetText(GetS(9327), 61, 69, 70)
  local owids = {nFromowid}
  local szUiShareMapFrameName = uiShareMapFrame:GetName()
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  return true
end

local function AchieveShareMsgHandle(uiMsgFrame, tMsg)
  print("AchieveShareMsgHandle()", tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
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
  return true
end

local function FailureMapShareMsgHandle(uiMsgFrame, tMsg)
  if not tMsg.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local tShareParams = JSON:decode(base64_decode_jsonStr)
  if not tShareParams or tShareParams.shareType ~= t_share_data.ShareType.BATTLE_FAILURE then
    return false
  end
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local nMsgFrameId = tonumber(uiMsgFrame:GetClientID())
  print("FailureMapShareMsgHandle(): nMsgFrameId = " .. tostring(nMsgFrameId) .. " | " .. base64_decode_jsonStr)
  local getglobal = getglobal
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  local szUiShareMapFrameName = szUiMsgFrameName .. "ShareMapFrame"
  local uiShareMapFrame = getglobal(szUiShareMapFrameName)
  local uiPic = getglobal(szUiShareMapFrameName .. "Pic")
  local nFromowid = tShareParams.fromowid
  if nFromowid == 0 then
    return false
  end
  uiMsgText:SetText(GetS(9327), 61, 69, 70)
  local owids = {nFromowid}
  local szUiShareMapFrameName = uiShareMapFrame:GetName()
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  return true
end

local function MapShareMsgHandle(uiMsgFrame, tMsg)
  local getglobal = getglobal
  local nFromowid = 0
  local szMsgHeadText = "ShareMap,wid="
  local szUiMsgFrameName = uiMsgFrame:GetName()
  getglobal(szUiMsgFrameName .. "Bkg"):Show()
  if not tMsg.extend_data and tMsg.text and not string.find(tMsg.text, szMsgHeadText) then
    return false
  end
  if tMsg.extend_data then
    local url_decode_jsonStr = ns_http.func.url_decode(tMsg.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local tShareParams = JSON:decode(base64_decode_jsonStr)
    if tShareParams and tShareParams.shareType == t_share_data.ShareType.MAP then
      nFromowid = tShareParams.fromowid
    end
  end
  if (not nFromowid or nFromowid == 0) and tMsg.text and string.find(tMsg.text, szMsgHeadText) then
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
  uiMsgText:SetText(GetS(9327), 61, 69, 70)
  local owids = {nFromowid}
  local userdata = {_ShareMapObjName = szUiShareMapFrameName, _msgData = tMsg}
  ReqMapInfo(owids, RespFriendsShareMaps, userdata)
  return true
end

function RespFriendsShareMaps(aMaps, userdata)
  if aMaps and aMaps[1] and userdata then
    local getglobal = getglobal
    local map = aMaps[1]
    local szUiShareMapFrameName = userdata._ShareMapObjName
    local uiShareMapFrame = getglobal(szUiShareMapFrameName)
    local uiMsgFrame = uiShareMapFrame:GetParentFrame()
    local szUiMsgFrameName = uiMsgFrame:GetName()
    local uiTopText = getglobal(szUiShareMapFrameName .. "TopText")
    local uiBottomText = getglobal(szUiShareMapFrameName .. "BottomText")
    local uiPic = getglobal(szUiShareMapFrameName .. "Pic")
    uiShareMapFrame:Show()
    getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
    getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
    getglobal(szUiMsgFrameName .. "Bkg"):Hide()
    local mapname = map.name or ""
    getglobal(szUiShareMapFrameName .. "Name"):SetText(mapname)
    if userdata._msgData and userdata._msgData.extend_data then
      local url_decode_jsonStr = ns_http.func.url_decode(userdata._msgData.extend_data)
      local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
      local tShareParams = JSON:decode(base64_decode_jsonStr)
      if tShareParams then
        if tShareParams.shareType == t_share_data.ShareType.BATTLE_VICTORY then
          uiShareMapFrame:SetHeight(200)
          uiTopText:Show()
          uiTopText:SetText(GetS(1516, map.name))
          uiPic:SetPoint("topleft", uiTopText:GetName(), "bottomleft", 0, 0)
        elseif tShareParams.shareType == t_share_data.ShareType.BATTLE_FAILURE then
          uiShareMapFrame:SetHeight(200)
          uiTopText:Show()
          uiTopText:SetText(GetS(1517, map.name))
          uiPic:SetPoint("topleft", uiTopText:GetName(), "bottomleft", 0, 0)
        elseif tShareParams.shareType == t_share_data.ShareType.MAP then
          uiTopText:Hide()
          uiShareMapFrame:SetHeight(137)
          uiPic:SetPoint("topleft", szUiShareMapFrameName, "topleft", 8, 8)
        end
      end
    else
      uiTopText:Hide()
      uiShareMapFrame:SetHeight(137)
      uiPic:SetPoint("topleft", szUiShareMapFrameName, "topleft", 8, 8)
    end
    local gameLabel = tonumber(map.label) or 0
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(map.worldtype or 0)
    end
    SetRoomTag(getglobal(szUiShareMapFrameName .. "LabelIcon"), getglobal(szUiShareMapFrameName .. "LabelName"), gameLabel)
    GetMapThumbnail(map, szUiShareMapFrameName .. "Pic")
    local authorName = map.author_name or ""
    getglobal(szUiShareMapFrameName .. "AuthorName"):SetText(authorName)
    local download_num = map.download_count or 0
    if lang_show_as_K() and 1000 < download_num then
      getglobal(szUiShareMapFrameName .. "Down"):SetText(string.format("%0.1f", download_num / 1000) .. "K")
    elseif 10000 < download_num then
      getglobal(szUiShareMapFrameName .. "Down"):SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
    else
      getglobal(szUiShareMapFrameName .. "Down"):SetText(tostring(download_num))
    end
    local funcBtn = getglobal(szUiShareMapFrameName .. "FuncBtn")
    UpdateShareMapBtnDownloadState(funcBtn, map)
    local index = uiShareMapFrame:GetParentFrame():GetClientID()
    Log("LLTODO:RespFriendsShareMaps, index = " .. index)
    table.insert(g_FriendShareMaps, {
      _map = map,
      _btnObj = funcBtn,
      _index = index,
      _friendUin = ChattingFriendUin
    })
  else
  end
end

function UpdateShareMapBtnDownloadState(funcBtnUi, map)
  local funcBtnName = funcBtnUi:GetName()
  Log("UpdateShareMapBtnDownloadState " .. funcBtnName)
  local state = GetMapDownloadBtnState(map)
  local getglobal = getglobal
  if not string.find(funcBtnName, "ArchiveInfoFrameExBodyRightFuncBtn") then
    getglobal(funcBtnName .. "ProgressTex"):SetWidth(90 * (state.progress / 100))
  else
    getglobal(funcBtnName .. "ProgressTex"):SetWidth(180 * (state.progress / 100))
  end
  local size = map.size or 0
  Log("UpdateFuncBtnDownloadState size:" .. size)
  getglobal(funcBtnName .. "Size"):SetText(string.format("%0.2f", size / 1048576) .. "M")
  local PicDown = getglobal(funcBtnName .. "PicDown")
  local Normal = getglobal(funcBtnName .. "Normal")
  local PushedBG = getglobal(funcBtnName .. "PushedBG")
  local ProgressBarBkg = getglobal(funcBtnName .. "ProgressBarBkg")
  local ProgressTex = getglobal(funcBtnName .. "ProgressTex")
  local Size = getglobal(funcBtnName .. "Size")
  local Enter = getglobal(funcBtnName .. "Name1")
  local Down = getglobal(funcBtnName .. "Name2")
  local Pause = getglobal(funcBtnName .. "Name3")
  local texXmlFile = "ui/mobile/texture2/common.xml"
  Normal:SetTextureHuiresXml(texXmlFile)
  PushedBG:SetTextureHuiresXml(texXmlFile)
  if state.buttontype == DOWNBTN_DOWNLOAD then
    PicDown:Show()
    PicDown:SetTexUV("icon_download_black")
    Normal:SetTexUV("mngf_btn03")
    PushedBG:SetTexUV("mngf_btn03")
    Normal:SetTextureTemplate("TemplateBkg9")
    PushedBG:SetTextureTemplate("TemplateBkg9")
    ProgressBarBkg:Hide()
    ProgressTex:Hide()
    Size:Show()
    Down:Show()
    Enter:Hide()
    Pause:Hide()
  elseif state.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    PicDown:Show()
    PicDown:SetTexUV("icon_download_black")
    Normal:SetTexUV("mngf_btn03")
    PushedBG:SetTexUV("mngf_btn03")
    ProgressBarBkg:Show()
    ProgressTex:Show()
    Size:Show()
    Down:Show()
    Enter:Hide()
    Pause:Hide()
  elseif state.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    PicDown:Show()
    PicDown:SetTextureHuiresXml("ui/mobile/texture0/videotape.xml")
    PicDown:SetTexUV("icon_stop")
    Normal:SetTexUV("mngf_btn04")
    PushedBG:SetTexUV("mngf_btn04")
    Normal:SetTextureTemplate("TemplateBkg21")
    PushedBG:SetTextureTemplate("TemplateBkg21")
    ProgressBarBkg:Show()
    ProgressTex:Show()
    Size:Show()
    Pause:Show()
    Down:Hide()
    Enter:Hide()
  elseif state.buttontype == DOWNBTN_ENTERWORLD then
    PicDown:Hide()
    Normal:SetTexUV("icon_intomap")
    PushedBG:SetTexUV("icon_intomap")
    Normal:SetTextureTemplate("TemplateBkg15")
    PushedBG:SetTextureTemplate("TemplateBkg15")
    ProgressBarBkg:Hide()
    ProgressTex:Hide()
    Size:Hide()
    Enter:Show()
    Down:Hide()
    Pause:Hide()
  end
end

function GetShareMapByUIIndex(index, firendUin)
  Log("GetShareMapByUIIndex, index = " .. index .. ", firendUin=" .. firendUin)
  if 0 < index and g_FriendShareMaps and 0 < firendUin then
    local length = #g_FriendShareMaps
    Log("length = " .. length)
    for i = 1, length do
      if g_FriendShareMaps[i]._index == index and g_FriendShareMaps[i]._friendUin == firendUin then
        Log("GetShareMapByUIIndex Successful ")
        return g_FriendShareMaps[i]._map
      end
    end
  end
end

function avatarSkinIdToStr(tModelIdList)
  local skinIdToStr = ""
  if tModelIdList ~= nil then
    for k, v in pairs(tModelIdList) do
      if k == 1 and v then
        skinIdToStr = v
      elseif v then
        skinIdToStr = skinIdToStr .. "," .. v
      end
    end
  else
    print("avatarSkinQueryStatistics tModelIdList is nil")
  end
  return skinIdToStr
end

function ChatMsgShareFrameURLThumbnailBtn_OnClick()
  local nShareType = this:GetClientUserData(0)
  if not nShareType or nShareType ~= t_share_data.ShareType.URL then
    return
  end
  local szFilepath = this:GetClientString()
  if not szFilepath or 0 >= string.len(szFilepath) then
    return
  end
  ZoneOpenPicDisplayFrame(szFilepath)
end

function ChatMsgShareFrameGotoBtn_OnClick()
  local shareTypeStr = ""
  local modelId = ""
  local ShareType = t_share_data.ShareType
  local nShareType = this:GetClientUserData(0)
  print("----buy event----" .. nShareType)
  HideMiniLobby()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  if nShareType == ShareType.MAP then
  elseif nShareType == ShareType.SKIN or nShareType == ShareType.CHAMELEON then
    local nSkinId = this:GetClientUserData(1)
    ShopJumpTabView(shoptabDta.skinLib)
    shareTypeStr = "skin"
    modelId = tostring(nSkinId)
    GetInst("UIManager"):Open("ShopSkinDisplay", {skinId = nSkinId, tabType = 2})
  elseif nShareType == ShareType.RIDE then
    local nRideIndex = this:GetClientUserData(1)
    ShopJumpTabView(shoptabDta.mounts)
    GetInst("UIManager"):GetCtrl("ShopMounts"):SelectRide(nRideIndex, false, true)
    shareTypeStr = "ride"
    modelId = tostring(nRideIndex)
  elseif nShareType == ShareType.ROLE then
    local nRoleIndex = this:GetClientUserData(1)
    ShopJumpTabView(shoptabDta.role)
    GetInst("UIManager"):GetCtrl("ShopRole"):SelectRole(nRoleIndex, false)
    shareTypeStr = "role"
    modelId = tostring(nRoleIndex)
  elseif nShareType == ShareType.AVATAR then
    local nMsgUin = this:GetClientUserData(2)
    if m_tFriendShareAvatarSeatInfos then
      local tShareAvatarSeatInfo = m_tFriendShareAvatarSeatInfos[nMsgUin]
      if tShareAvatarSeatInfo == nil then
        tShareAvatarSeatInfo = {}
        m_tFriendShareAvatarSeatInfos[nMsgUin] = tShareAvatarSeatInfo
      end
      if tShareAvatarSeatInfo then
        local nMsgFrameId = this:GetClientID()
        local tAvatarSeatInfo = deep_copy_table(tShareAvatarSeatInfo[nMsgFrameId])
        ShopJumpTabView(shoptabDta.customSkinLib)
        GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):JumpWithShare(tAvatarSeatInfo)
      end
    end
  elseif nShareType == ShareType.WEAPON then
    local nSkinId = this:GetClientUserData(1)
    shareTypeStr = "weapon"
    modelId = tostring(nSkinId)
    local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(nSkinId)
    if weaponDef then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/c_shop"
      })
      GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef})
    end
  elseif nShareType == ShareType.URL then
    local szUrl = this:GetClientString()
    if szUrl and 0 < string.len(szUrl) then
      open_http_link(szUrl)
    else
      ShowGameTips(GetS(4037), 3)
    end
    return
  end
  if shareTypeStr and shareTypeStr ~= "" and modelId and modelId ~= "" then
    statisticsGameEvent(1902, "%s", shareTypeStr, "%s", modelId)
    shareTypeStr = ""
    modelId = ""
  else
    print("shareTypeStr or modelId is nil")
  end
  local nCurrentFriendEntry = m_nCurrentFriendEntry
  
  local function funcOnPostHide()
    MyFriendEntryTemplateChatBtn_OnClick(nCurrentFriendEntry)
  end
  
  getglobal("FriendChatFrame"):Hide()
end

function ChatMsgShareFrameMoreBtn_OnClick()
  statisticsGameEvent(1903)
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.customSkinLib)
  local nCurrentFriendEntry = m_nCurrentFriendEntry
  
  local function funcOnPostHide()
    getglobal("FriendFrame"):Show()
    MyFriendEntryTemplateChatBtn_OnClick(nCurrentFriendEntry)
  end
  
  getglobal("FriendChatFrame"):Hide()
end

function ChatMsgShareMapFrameFuncBtn_OnClick()
  Log("ChatMsgShareMapFrameFuncBtn_OnClick")
  local index = this:GetParentFrame():GetParentFrame():GetClientID()
  local map = GetShareMapByUIIndex(index, ChattingFriendUin)
  local funcBtnName = this:GetName()
  local Enter = getglobal(funcBtnName .. "Name1")
  local Down = getglobal(funcBtnName .. "Name2")
  local Pause = getglobal(funcBtnName .. "Name3")
  if map then
    if Enter:IsShown() then
      if EnterDownloadedMap(map) then
        HideMapDetailInfo()
        ShowLoadLoopFrame(false)
        HideMiniLobby()
        getglobal("FriendFrame"):Hide()
        getglobal("FriendChatFrame"):Hide()
        ShowLoadingFrame()
      end
    elseif Down:IsShown() then
      statisticsGameEvent(1904)
      local options = {}
      DownloadMap(map, options)
    elseif Pause:IsShown() then
      StopDownloadMap(map)
    end
    UpdateShareMapBtnDownloadState(this, map)
  end
end

function UpdateShareMapDownBtnUI()
  if g_FriendShareMaps then
    local sum = #g_FriendShareMaps
    for i = 1, sum do
      local map = g_FriendShareMaps[i]._map
      local btnObj = g_FriendShareMaps[i]._btnObj
      local funcBtnName = btnObj:GetName()
      if map and btnObj then
        local state = GetMapDownloadBtnState(map)
        local Enter = getglobal(funcBtnName .. "Name1")
        local Down = getglobal(funcBtnName .. "Name2")
        local Pause = getglobal(funcBtnName .. "Name3")
        if Pause:IsShown() then
          UpdateShareMapBtnDownloadState(btnObj, map)
        else
          if Down:IsShown() and state.buttontype ~= DOWNBTN_DOWNLOAD then
            UpdateShareMapBtnDownloadState(btnObj, map)
          else
          end
        end
      end
    end
  end
end

function url_encode(s)
  s = string.gsub(s, "([^%w%.%- ])", function(c)
    return string.format("%%%02X", string.byte(c))
  end)
  return string.gsub(s, " ", "+")
end

function url_decode(s)
  s = string.gsub(s, "%%(%x%x)", function(h)
    return string.char(tonumber(h, 16))
  end)
  return s
end

function InviteJoinRoomMsgHandle(uiMsgFrame, msgData)
  local ret = true
  local szMsgHeadText = "ShareMap,wid="
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local joinRoomUI = getglobal(szUiMsgFrameName .. "InviteJoinRoom")
  local uiHeadBkg = szUiMsgFrameName .. "HeadBkg"
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  if msgData.extend_data then
    print("kekeke InviteJoinRoomMsgHandle", uiMsgFrame:GetName(), msgData)
    local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local t_extend = JSON:decode(base64_decode_jsonStr)
    if t_extend and (t_extend.Type == "InviteJoinRoom" or t_extend.Type == "InviteJoinRoomA") then
      local eventTb = {standby2 = CurrentTabIndex}
      joinRoomUI:Show()
      getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
      getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Hide()
      uiMsgText:SetText("", 61, 69, 70)
      local isGardenInviteMsg = false
      if gFunc_GetHomeGardenWorldIDByUin then
        local gardenWorldId = gFunc_GetHomeGardenWorldIDByUin(getShortUin(t_extend.RoomUin))
        if gardenWorldId == tonumber(t_extend.WorldID) then
          isGardenInviteMsg = true
        end
      end
      if msgData.uin == AccountManager:getUin() then
        eventTb.stanby1 = 1
        joinRoomUI:SetPoint("topright", szUiMsgFrameName .. "HeadBkg", "topleft", -20, -5)
      else
        eventTb.stanby1 = 2
        joinRoomUI:SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 20, -5)
      end
      local fridData = GetFriendDataByUin(msgData.uin)
      local titleStr = ""
      if fridData then
        titleStr = GetS(1198, ReplaceFilterString(fridData.name))
        getglobal(joinRoomUI:GetName() .. "Title"):SetText(titleStr)
      end
      local roomNameStr = GetS(1199, t_extend.RoomName or "")
      getglobal(joinRoomUI:GetName() .. "RoomName"):SetText(roomNameStr)
      local uin = getShortUin(t_extend.RoomUin)
      local roomNumStr = GetS(1200, uin)
      getglobal(joinRoomUI:GetName() .. "RoomUin"):SetText(roomNumStr)
      local roomVerStr = GetS(1202)
      local myVer = math.floor(GetClientInfo():clientVersion() / 256)
      local roomVer = math.floor(t_extend.RoomVer / 256)
      if myVer ~= roomVer then
        roomVerStr = roomVerStr .. "#cEE5012" .. GetClientInfo():clientVersionToStr(t_extend.RoomVer) .. "#n"
      else
        roomVerStr = roomVerStr .. "#c268F2E" .. GetClientInfo():clientVersionToStr(t_extend.RoomVer) .. "#n"
      end
      getglobal(joinRoomUI:GetName() .. "RoomVer"):SetText(roomVerStr)
      local playerNumStr = t_extend.PlayerNum .. "/" .. t_extend.PlayerMaxNum
      getglobal(joinRoomUI:GetName() .. "PlayerNum"):SetText(GetS(1201, playerNumStr))
      local tag = "[debugInviteMsg]InviteJoinRoomMsgHandle"
      print(tag, "-titile=", titleStr)
      print(tag, "-roomName=", roomNameStr)
      print(tag, "-roomNum=", roomNumStr)
      print(tag, "-roomVer=", roomVerStr)
      print(tag, "-playerNum=", playerNumStr)
      print(tag, "--------end")
      if isGardenInviteMsg then
        if fridData then
          getglobal(joinRoomUI:GetName() .. "Title"):SetText(GetS(42001, ReplaceFilterString(fridData.name)))
        end
        local roomName = GetS(42002, t_extend.InviterName)
        getglobal(joinRoomUI:GetName() .. "RoomName"):SetText(GetS(1199, roomName))
        getglobal(joinRoomUI:GetName() .. "RoomUin"):SetText(verText)
        getglobal(joinRoomUI:GetName() .. "RoomVer"):SetText(GetS(1201, playerNumText))
        getglobal(joinRoomUI:GetName() .. "PlayerNum"):SetText("")
      end
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(0, t_extend.RoomUin)
      getglobal(joinRoomUI:GetName() .. "JoinBtn"):SetClientUserData(1, t_extend.RoomVer)
      if t_extend.RoomType and t_extend.RoomType == "Rent_Room" then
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
  return ret
end

function InviteJoinTeamMsgHandle(uiMsgFrame, msgData)
  local ret = true
  local szMsgHeadText = "ShareMap,wid="
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local joinTeamUI = getglobal(szUiMsgFrameName .. "InviteJoinTeam")
  local uiHeadBkg = szUiMsgFrameName .. "HeadBkg"
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  if msgData.extend_data then
    print("kekeke InviteJoinTeamMsgHandle", uiMsgFrame:GetName(), msgData)
    local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local t_extend = JSON:decode(base64_decode_jsonStr)
    if t_extend and t_extend.Type == "InviteJoinTeam" then
      joinTeamUI:Show()
      getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
      getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Hide()
      uiMsgText:SetText("", 61, 69, 70)
      if msgData.uin == AccountManager:getUin() then
        joinTeamUI:SetPoint("topright", szUiMsgFrameName .. "HeadBkg", "topleft", -20, -5)
      else
        joinTeamUI:SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 20, -5)
      end
      local titleStr
      local fridData = GetFriendDataByUin(msgData.uin)
      if fridData then
        titleStr = HandleString(GetS(26116), ReplaceFilterString(fridData.name))
      else
        titleStr = GetS(26117)
      end
      getglobal(joinTeamUI:GetName() .. "Title"):SetText(titleStr)
      getglobal(joinTeamUI:GetName() .. "TeamName"):SetText("")
      local timeStr = os.date("%Y-%m-%d %H:%M:%S", t_extend.InviteTime)
      local inviteStr
      if get_game_lang() == gb_enumLang.LANGUAGE_ARA then
        local timeTitleStr = GetS(26118)
        local timeTitleStrArr = string.split(timeTitleStr, " #")
        if timeTitleStrArr and #timeTitleStrArr == 2 then
          timeTitleStr = timeTitleStrArr[1]
        end
        timeStr = "#c0aaa1a" .. tostring(timeStr) .. "  #n"
        inviteStr = timeTitleStr .. timeStr
        getglobal(joinTeamUI:GetName() .. "InviteTime2"):SetText(timeTitleStr)
        getglobal(joinTeamUI:GetName() .. "InviteTime"):SetText(timeStr)
      else
        local timeTitleStr = GetS(26118, tostring(timeStr))
        inviteStr = timeTitleStr
        getglobal(joinTeamUI:GetName() .. "InviteTime"):SetText(timeTitleStr)
        getglobal(joinTeamUI:GetName() .. "InviteTime2"):SetText("")
      end
      local teamVerStr = GetS(528) .. ": "
      local myVer = math.floor(GetClientInfo():clientVersion() / 256)
      local teamVer = math.floor(t_extend.TeamVer / 256)
      if myVer ~= teamVer then
        teamVerStr = teamVerStr .. "#cEE5012" .. GetClientInfo():clientVersionToStr(t_extend.TeamVer) .. "#n"
      else
        teamVerStr = teamVerStr .. "#c268F2E" .. GetClientInfo():clientVersionToStr(t_extend.TeamVer) .. "#n"
      end
      getglobal(joinTeamUI:GetName() .. "TeamVer"):SetText(teamVerStr)
      local playerNumStr = t_extend.PlayerNum .. "/" .. t_extend.PlayerMaxNum
      playerNumStr = HandleString(GetS(26119), playerNumStr)
      getglobal(joinTeamUI:GetName() .. "PlayerNum"):SetText(playerNumStr)
      getglobal(joinTeamUI:GetName() .. "JoinBtn"):SetClientUserData(0, t_extend.InviteRspUin)
      getglobal(joinTeamUI:GetName() .. "JoinBtn"):SetClientUserData(1, t_extend.InviteTime)
      getglobal(joinTeamUI:GetName() .. "JoinBtn"):SetClientUserData(2, t_extend.TeamVer)
      local tag = "[debugInviteMsg]InviteJoinTeamMsgHandle"
      print(tag, "-title=", titleStr)
      print(tag, "-inviteTime=", inviteStr)
      print(tag, "-TeamVer=", teamVerStr)
      print(tag, "-playerNum=", playerNumStr)
    else
      ret = false
      joinTeamUI:Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Show()
    end
  else
    ret = false
    joinTeamUI:Hide()
    getglobal(szUiMsgFrameName .. "Bkg"):Show()
  end
  return ret
end

function InviteDouluoteamShareMsgHandle(uiMsgFrame, msgData)
  local ret = true
  local szMsgHeadText = "ShareMap,wid="
  local szUiMsgFrameName = uiMsgFrame:GetName()
  local joinTeamUI = getglobal(szUiMsgFrameName .. "InviteJoinDouluoTeam")
  local uiHeadBkg = szUiMsgFrameName .. "HeadBkg"
  local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
  if msgData.extend_data then
    print("InviteDouluoteamShareMsgHandle", uiMsgFrame:GetName(), msgData)
    local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local t_extend = JSON:decode(base64_decode_jsonStr)
    if t_extend and t_extend.shareType == t_share_data.ShareType.DOULUO_TEAM then
      if GetClientInfo():clientVersion() < 65566 then
        ret = false
        joinTeamUI:Hide()
        getglobal(szUiMsgFrameName .. "Bkg"):Show()
      else
        joinTeamUI:Show()
        getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
        getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
        getglobal(szUiMsgFrameName .. "Bkg"):Hide()
        uiMsgText:SetText("", 61, 69, 70)
        joinTeamUI:SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 20, -5)
        local titleStr
        local fridData = GetFriendDataByUin(msgData.uin)
        msgData.text = GetS(103358)
        if fridData then
          titleStr = HandleString("#n@1" .. msgData.text, ReplaceFilterString(fridData.name))
        else
          titleStr = HandleString("#n@1" .. msgData.text, GetS(9797))
        end
        getglobal(joinTeamUI:GetName() .. "Title"):SetText(titleStr)
        local inviteStr = HandleString(GetS(102637), os.date("%Y-%m-%d %H:%M:%S", t_extend.inviteTime))
        getglobal(joinTeamUI:GetName() .. "InviteTime"):SetText(inviteStr)
        local versionStr = GetClientInfo():clientVersionToStr(t_extend.teamVer)
        local verText
        local myVer = math.floor(GetClientInfo():clientVersion() / 256)
        local teamVer = math.floor(t_extend.teamVer / 256)
        if myVer ~= teamVer then
          verText = GetS(55702, versionStr)
        else
          verText = GetS(55703, versionStr)
        end
        getglobal(joinTeamUI:GetName() .. "InviteVer"):SetText(verText)
        local playerNumStr = t_extend.playerNum .. "/" .. t_extend.playerMaxNum
        playerNumStr = GetS(1201, playerNumStr)
        getglobal(joinTeamUI:GetName() .. "PlayerNum"):SetText(playerNumStr)
        local tag = "[debugInviteMsg]InviteDouluoteamShareMsgHandle"
        print(tag, "-title=", titleStr)
        print(tag, "-inviteTime=", inviteStr)
        print(tag, "-TeamVer=", versionStr)
        print(tag, "-playerNum=", playerNumStr)
        getglobal(joinTeamUI:GetName() .. "JoinBtn"):SetClientUserData(0, msgData.uin)
      end
    else
      ret = false
      joinTeamUI:Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Show()
    end
  else
    ret = false
    joinTeamUI:Hide()
    getglobal(szUiMsgFrameName .. "Bkg"):Show()
  end
  return ret
end

function InviteGuardShareMsgHandle(uiMsgFrame, msgData)
  local szUiMsgFrameName = uiMsgFrame:GetName()
  if not msgData.extend_data then
    getglobal(szUiMsgFrameName .. "Bkg"):Show()
    return false
  else
    local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local t_extend = JSON:decode(base64_decode_jsonStr)
    if not t_extend or t_extend.shareType ~= t_share_data.ShareType.GREATEWALL_GUARD then
      getglobal(szUiMsgFrameName .. "Bkg"):Show()
      return false
    else
      print("InviteGuardShareMsgHandle", uiMsgFrame:GetName(), msgData)
      local joinTeamUI = getglobal(szUiMsgFrameName .. "InviteJoinGreatewallGuard")
      local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
      joinTeamUI:Show()
      getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
      getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
      getglobal(szUiMsgFrameName .. "Bkg"):Hide()
      uiMsgText:SetText("", 61, 69, 70)
      joinTeamUI:SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 20, -5)
      local fridData = GetFriendDataByUin(msgData.uin)
      local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
      if CltVersion and 68352 <= CltVersion then
        msgData.text = GetS(102653)
      end
      local titleStr
      if fridData then
        titleStr = HandleString("#n@1" .. msgData.text, ReplaceFilterString(fridData.name))
      else
        titleStr = HandleString("#n@1" .. msgData.text, GetS(9797))
      end
      getglobal(joinTeamUI:GetName() .. "Title"):SetText(titleStr)
      local inviteStr = HandleString(GetS(102637), os.date("%Y-%m-%d %H:%M:%S", t_extend.inviteTime))
      getglobal(joinTeamUI:GetName() .. "InviteTime"):SetText(inviteStr)
      local versionStr = GetS(102654)
      local myVer = math.floor(GetClientInfo():clientVersion() / 256)
      local teamVer = math.floor(t_extend.teamVer / 256)
      if myVer ~= teamVer then
        versionStr = versionStr .. "#cEE5012" .. GetClientInfo():clientVersionToStr(t_extend.teamVer) .. "#n"
      else
        versionStr = versionStr .. "#c268F2E" .. GetClientInfo():clientVersionToStr(t_extend.teamVer) .. "#n"
      end
      getglobal(joinTeamUI:GetName() .. "InviteVer"):SetText(versionStr)
      local playerNumStr = t_extend.playerNum .. "/" .. t_extend.playerMaxNum
      getglobal(joinTeamUI:GetName() .. "PlayerNum"):SetText(HandleString(GetS(102655), playerNumStr))
      getglobal(joinTeamUI:GetName() .. "JoinBtn"):SetClientUserData(0, msgData.uin)
      local tag = "[debugInviteMsg]InviteGuardShareMsgHandle"
      print(tag, "-title=", titleStr)
      print(tag, "-inviteTime=", inviteStr)
      print(tag, "-TeamVer=", versionStr)
      print(tag, "-playerNum=", playerNumStr)
      return true
    end
  end
end

function ChatMsgInviteJoinTeamJoinBtn_OnClick(parm)
  local inviteRspUin = parm and parm.inviteRspUin or this:GetClientUserData(0)
  local inviteTime = parm and parm.inviteTime or this:GetClientUserData(1)
  local teamVer = parm and parm.teamVer or this:GetClientUserData(2)
  local myVer = math.floor(GetClientInfo():clientVersion() / 256)
  teamVer = math.floor(teamVer / 256)
  if ClientCurGame and ClientCurGame:isInGame() and not RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    ShowGameTips(GetS(26120), 3)
    return
  end
  if myVer ~= teamVer then
    ShowGameTips(GetS(26121), 3)
    return
  end
  local curTime = AccountManager:getSvrTime()
  if 1800 < curTime - inviteTime then
    ShowGameTips(GetS(28814), 3)
    return
  end
  if setReportParamsCache then
    setReportParamsCache("31", "FRIEND_CHAT_CONTENT", "room_invite_receive", g_stat_game_src.friend_chat_to_join)
  end
  GetInst("TeamupService"):reqTeamInviteResp(inviteRspUin, true, function(isOK)
    if isOK then
      getglobal("FriendChatFrame"):Hide()
    end
  end)
end

function ChatMsgInviteJoinGuardJoinBtn_OnClick()
  local inviteUin = this:GetClientUserData(0)
  local param = {}
  param.invite_uin = inviteUin
  GetInst("ActivityAnniversaryService"):ReqJoinGuardTeam(function(rec)
    if rec.ret == 0 then
      ShowGameTips(GetS(102638))
      getglobal("FriendChatFrame"):Hide()
      GetInst("ActivityAnniversaryManager"):OpenAnniversaryMainView(1)
    elseif rec.ret == 102650 then
      ShowGameTips(GetS(102650))
    elseif rec.ret == 102651 then
      ShowGameTips(GetS(102651))
    else
      ShowGameTips(rec.msg)
    end
  end, param)
end

function ChatMsgInviteDouluoTeamJoinBtn_OnClick()
  if GetInst("ActivityDouluoManager"):isEnd() then
    ShowGameTips(GetS(103362))
    return
  end
  local inviteUin = this:GetClientUserData(0)
  local param = {}
  param.invite_uin = inviteUin
  local skinModel = AccountManager:getRoleSkinModel()
  local skinId = 0
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      skinId = skinDef.ID
    end
  end
  local module = AccountManager:getRoleModel()
  param.role_module = tostring(module) .. "_" .. skinId
  param.role_name = AccountManager:getNickName()
  GetInst("ActivityDouluoService"):ReqJoinTeam(param, function(rec)
    if rec.ret == 0 then
      ShowGameTips(GetS(103361))
      getglobal("FriendChatFrame"):Hide()
      getglobal("FriendFrame"):Hide()
      GetInst("ActivityDouluoManager"):OpenMainUI()
    elseif rec.ret == 102650 then
      ShowGameTips(GetS(103360))
    elseif rec.ret == 102651 then
      ShowGameTips(GetS(103425))
    else
      ShowGameTips(rec.msg)
    end
  end)
end

function GetMiniCaptainUin()
  local uin = 1000
  if IsOverseasVer() or isAbroadEvn() then
    uin = 1000001000
  end
  return uin
end

local function CheckMsgFromNewVersion(msgData)
  if not msgData or not msgData.extend_data then
    return false
  end
  local url_decode_jsonStr = ns_http.func.url_decode(msgData.extend_data)
  local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
  local t_extend = JSON:decode(base64_decode_jsonStr)
  if t_extend and t_extend.src_user_version == 2 then
    return true
  end
  return false
end

function get_game_lang_str(value)
  local game_Str = "en"
  local index = value or get_game_lang()
  local t_gameStr = {
    "zh-cn",
    "en",
    "zh-tw",
    "th",
    "es",
    "pt",
    "fr",
    "ja",
    "ar",
    "ko",
    "vi",
    "ru",
    "tr",
    "it",
    "de",
    "id"
  }
  if index < #t_gameStr then
    return t_gameStr[index + 1]
  else
    return game_Str
  end
end

function TranslateLanguageSource(str)
  Log("sssss  " .. str)
  local t_gameStr = {
    ["zh-CN"] = GetS(2040, GetS(2041)),
    en = GetS(2040, GetS(2042)),
    ["zh-TW"] = GetS(2040, GetS(2043)),
    th = GetS(2040, GetS(2044)),
    es = GetS(2040, GetS(2045)),
    pt = GetS(2040, GetS(2046)),
    fr = GetS(2040, GetS(2047)),
    ja = GetS(2040, GetS(2048)),
    ar = GetS(2040, GetS(2049)),
    ko = GetS(2040, GetS(2050)),
    vi = GetS(2040, GetS(2051)),
    ru = GetS(2040, GetS(2052)),
    tr = GetS(2040, GetS(2053)),
    it = GetS(2040, GetS(2054)),
    de = GetS(2040, GetS(2055)),
    id = GetS(2040, GetS(2056))
  }
  if t_gameStr[str] then
    Log("language source = " .. t_gameStr[str])
    return t_gameStr[str]
  else
    return GetS(2040, GetS(2042))
  end
end

local function checkChatMessageIsNotifyMsg(msgData)
  if msgData and msgData.extend_data then
    local url_decode_jsonStr = ns_http.func.url_decode(tostring(msgData.extend_data))
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local tShareParams = JSON:decode(base64_decode_jsonStr)
    return tShareParams and tShareParams.isNotifyMsg
  end
end

function MessageTextBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local msglist
  if CurrentTabIndex == 1 then
    msglist = friendservice.chatMessages[ChattingFriendUin]
  else
    local groupid = friendservice.group[CurrentGroupIndex].groupid
    msglist = friendservice.groupmsg.msg[groupid].list
  end
  msglist = msglist or {}
  local firstMsgIndex = math.max(#msglist - MaxMessages + 1, 1)
  for i = 1, MaxMessages do
    local msgUi = getglobal("ChatMessagesMsg" .. i .. "MessageFunction")
    local textFrame = getglobal("ChatMessagesMsg" .. i .. "Text")
    local msgIndex = firstMsgIndex + i - 1
    local bkg = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionBkg")
    local t_report = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionTextReport")
    local t_copy = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionTextCopy")
    local t_translate = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionTextTranslate")
    local btn_report = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionReport")
    local btn_copy = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionCopy")
    local btn_translate = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionTranslate")
    local arrow = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionDownArrow")
    local img_line1 = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionLine1")
    local img_line2 = getglobal("ChatMessagesMsg" .. i .. "MessageFunctionLine2")
    img_line1:Show()
    img_line2:Show()
    if msgIndex <= #msglist then
      local msgData = msglist[msgIndex]
      if index == i then
        if msgData.isSystemMsg then
          return
        end
        if msgUi:IsShown() then
          msgUi:Hide()
        else
          local bCanTranslate = if_open_translate_friend_chat() and CurrentTabIndex ~= 2 and (not gFunc_if_str_need_translate or gFunc_if_str_need_translate(msgData.text)) and not checkChatMessageIsNotifyMsg(msgData)
          local bCanReport = msgData.uin ~= AccountManager:getUin()
          if bCanTranslate and bCanReport then
            btn_report:Show()
            t_report:Show()
            btn_translate:Show()
            t_translate:Show()
            img_line1:Show()
            img_line2:Show()
            bkg:SetWidth(228)
            msgUi:SetWidth(228)
            arrow:SetPoint("topleft", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "bottomleft", 106, -6)
            btn_copy:SetPoint("top", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "top", 0, 8)
            t_copy:SetPoint("top", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "top", 0, 39)
          elseif bCanTranslate then
            btn_report:Hide()
            t_report:Hide()
            btn_translate:Show()
            t_translate:Show()
            img_line1:Hide()
            img_line2:Show()
            bkg:SetWidth(154)
            msgUi:SetWidth(154)
            arrow:SetPoint("topleft", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "bottomleft", 106, -6)
            btn_copy:SetPoint("topleft", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "topleft", 24, 8)
            t_copy:SetPoint("topleft", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "topleft", 24, 39)
          elseif bCanReport then
            btn_report:Show()
            t_report:Show()
            btn_translate:Hide()
            t_translate:Hide()
            img_line1:Show()
            img_line2:Hide()
            bkg:SetWidth(154)
            msgUi:SetWidth(154)
            arrow:SetPoint("topleft", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "bottomleft", 106, -6)
            btn_copy:SetPoint("topright", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "topright", -24, 8)
            t_copy:SetPoint("topright", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "topright", -24, 39)
          else
            btn_report:Hide()
            t_report:Hide()
            btn_translate:Hide()
            t_translate:Hide()
            img_line1:Hide()
            img_line2:Hide()
            bkg:SetWidth(77)
            msgUi:SetWidth(77)
            arrow:SetPoint("topleft", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "bottomleft", 30, -6)
            btn_copy:SetPoint("topright", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "topright", -24, 8)
            t_copy:SetPoint("topright", "ChatMessagesMsg" .. i .. "MessageFunctionBkg", "topright", -24, 39)
          end
          msgUi:Show()
        end
      else
        msgUi:Hide()
      end
    end
  end
end

function MessageTextReportBtn_OnClick()
  local msglist, groupid
  if CurrentTabIndex == 1 then
    msglist = friendservice.chatMessages[ChattingFriendUin] or {}
  else
    if friendservice.group[CurrentGroupIndex] then
      groupid = friendservice.group[CurrentGroupIndex].groupid
    end
    if friendservice.groupmsg.msg[groupid] then
      msglist = friendservice.groupmsg.msg[groupid].list or {}
    else
      msglist = {}
    end
  end
  local parentFrame = this:GetParentFrame():GetParentFrame()
  local index = parentFrame:GetClientID()
  local firstMsgIndex = math.max(#msglist - MaxMessages + 1, 1)
  local msgData = msglist[firstMsgIndex + index - 1]
  if not msgData or msgData.isSystemMsg then
    return
  end
  local msgUi = getglobal("ChatMessagesMsg" .. index .. "MessageFunction")
  if msgUi:IsShown() then
    msgUi:Hide()
  end
  local chatTime = msgData.time or os.time()
  local content = MessageTextReportGetContent(msglist, index, firstMsgIndex)
  if groupid then
    local memberData = GetGroupMemberData(msgData.uin)
    local titleStr = GetS(10517) .. "#c1ec832" .. memberData.name
    GetInst("UIManager"):Open("CloudServerReportingSys", {
      tid = 113,
      opUin = msgData.uin,
      nickname = memberData.name,
      chatType = 2,
      chatExt = groupid,
      content = content,
      chatTime = chatTime,
      title = titleStr,
      exitCleaning = true
    })
  elseif msgData.extend_data then
    local url_decode_jsonStr = url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local t_extend = JSON:decode(base64_decode_jsonStr)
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
end

function MessageTextReportGetContent(msglist, index, firstMsgIndex)
  local content = {}
  content.index = 1
  content.list = {}
  local count = 0
  local maxCount = 6
  local contentList = {}
  for i = index, 1, -1 do
    local data = msglist[firstMsgIndex + i - 1]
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
    local data = msglist[firstMsgIndex + i - 1]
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

function MessageTextCopyBtn_OnClick()
  local index = this:GetParentFrame():GetParentFrame():GetClientID()
  local msglist
  if CurrentTabIndex == 1 then
    msglist = friendservice.chatMessages[ChattingFriendUin]
  else
    local groupid = friendservice.group[CurrentGroupIndex].groupid
    msglist = friendservice.groupmsg.msg[groupid].list
  end
  msglist = msglist or {}
  local firstMsgIndex = math.max(#msglist - MaxMessages + 1, 1)
  local clickMsgIndex = firstMsgIndex + index - 1
  for i = 1, MaxMessages do
    local msgUi = getglobal("ChatMessagesMsg" .. i)
    local msgIndex = firstMsgIndex + i - 1
    if msgIndex <= #msglist then
      local msgData = msglist[msgIndex]
      if clickMsgIndex == msgIndex then
        GetClientInfo():clickCopy(msgData.text)
        ShowGameTips(GetS(739), 3)
        break
      end
    end
  end
  local msgUi = getglobal("ChatMessagesMsg" .. index .. "MessageFunction")
  if msgUi:IsShown() then
    msgUi:Hide()
  end
end

function MessageTextTranslateBtn_OnClick()
  local index = this:GetParentFrame():GetParentFrame():GetClientID()
  local msglist
  if CurrentTabIndex == 1 then
    msglist = friendservice.chatMessages[ChattingFriendUin]
  else
    local groupid = friendservice.group[CurrentGroupIndex].groupid
    msglist = friendservice.groupmsg.msg[groupid].list
  end
  msglist = msglist or {}
  local firstMsgIndex = math.max(#msglist - MaxMessages + 1, 1)
  local clickMsgIndex = firstMsgIndex + index - 1
  for i = 1, MaxMessages do
    local msgUi = getglobal("ChatMessagesMsg" .. i)
    local msgIndex = firstMsgIndex + i - 1
    if msgIndex <= #msglist then
      local msgData = msglist[msgIndex]
      if clickMsgIndex == msgIndex then
        if isAbroadEvn() then
          local currentLangId = get_game_lang()
          if msgData.translate and msgData.translate[currentLangId] and msgData.translate[currentLangId].translatedText ~= "" then
            msgData.translate[currentLangId].isShow = not msgData.translate[currentLangId].isShow
            break
          else
            msgData.translate = msgData.translate or {}
            local text = gFunc_Language_Translate(msgData.text, currentLangId)
            if text and text ~= "" then
              msgData.translate[currentLangId] = {translatedText = text, isShow = true}
              break
            end
            ShowGameTips(GetS(2037), 3)
            break
          end
        else
          local translateSrcUI = getglobal(msgUi:GetName() .. "TranslateSrc")
          if msgData.translate and next(msgData.translate) ~= nil and msgData.translate[1].translatedText ~= "" then
            if msgData.translate[1].isShow then
              translateSrcUI:Hide()
              msgData.translate[1].isShow = false
              break
            end
            translateSrcUI:Show()
            msgData.translate[1].isShow = true
            break
          else
            msgData.translate = {}
            local text, srcLang = Google_Language_Translate(msgData.text, get_game_lang_str())
            if text ~= "" then
              table.insert(msgData.translate, {
                translatedText = text,
                sourceLanguage = srcLang,
                isShow = true
              })
              break
            end
            ShowGameTips(GetS(2037), 3)
            break
          end
        end
      end
    end
  end
  if CurrentTabIndex == 1 then
    friendservice.save()
    UpdateChatMessages()
  else
    local groupid = friendservice.group[CurrentGroupIndex].groupid
    UpdateGroupChatMessages(groupid, true)
  end
  local msgUi = getglobal("ChatMessagesMsg" .. index .. "MessageFunction")
  if msgUi:IsShown() then
    msgUi:Hide()
  end
end

function ChatMsgTranslationDetectBtn_OnClick()
end

function ChatMsgTranslationBtn_OnClick()
  Log("keke ChatMsgTranslationBtn")
  local index = this:GetParentFrame():GetClientID()
  local msglist = friendservice.chatMessages[ChattingFriendUin]
  msglist = msglist or {}
  local firstMsgIndex = math.max(#msglist - MaxMessages + 1, 1)
  for i = 1, MaxMessages do
    local msgUi = getglobal("ChatMessagesMsg" .. i)
    local msgIndex = firstMsgIndex + i - 1
    if msgIndex <= #msglist then
      local msgData = msglist[msgIndex]
      if index == msgIndex then
        if msgData.translate and next(msgData.translate) ~= nil and msgData.translate[1].translatedText ~= "" then
          if msgData.translate[1].isShow then
            msgData.translate[1].isShow = false
            break
          end
          msgData.translate[1].isShow = true
          break
        else
          msgData.translate = {}
          local text, srcLang = Google_Language_Translate(msgData.text, get_game_lang_str())
          if text ~= "" then
            table.insert(msgData.translate, {
              translatedText = text,
              sourceLanguage = srcLang,
              isShow = true
            })
            break
          end
          ShowGameTips(GetS(2037), 3)
          break
        end
      end
    end
  end
  friendservice.save()
  UpdateChatMessages()
end

local https_header = "Content-Type: application/json;charset=utf-8"
local google_api_key = "AIzaSyBwIWOdHfg1u7l3MVeFwsqAxBj8Y8TKV-U"
local translateDetectURL = "https://translation.googleapis.com/language/translate/v2/detect" .. "?key=" .. google_api_key
local translateTextURL = "https://translation.googleapis.com/language/translate/v2" .. "?key=" .. google_api_key
local languageDetectResult = {}
local languageTranslateResult = {}

function Google_Language_Translate(translateText, targetLanguage, srcLanguage)
  Log("------------------------google language translate begin----------------------")
  local postData = {}
  local translated_text = ""
  local detectedSourceLanguage = ""
  if srcLanguage then
    postData.source = srcLanguage
  else
    postData.source = ""
  end
  if targetLanguage then
    postData.target = targetLanguage
  else
    postData.target = get_game_lang_str()
  end
  postData.q = translateText
  postData.format = "text"
  ns_http.func.rpc_string_raw_https(translateTextURL, translateResultCallbakc, nil, true, JSON:encode(postData), https_header)
  for i = 1, 15 do
    if languageTranslateResult and next(languageTranslateResult) ~= nil and languageTranslateResult.data ~= nil then
      translated_text = languageTranslateResult.data.translations[1].translatedText
      detectedSourceLanguage = languageTranslateResult.data.translations[1].detectedSourceLanguage
      languageTranslateResult = {}
      break
    end
    threadpool:wait(0.5)
  end
  if translated_text == "" and translateText ~= "" then
    Log("translate text failure")
  end
  return ReplaceFilterString(translated_text), detectedSourceLanguage
end

function sourceLanguageDetectCallback(ret)
  if ret then
    local result = JSON:decode(ret)
    languageDetectResult = result
    Log("language detect success")
  else
    Log("language detect failure")
  end
end

function translateResultCallbakc(ret)
  if ret then
    local result = JSON:decode(ret)
    languageTranslateResult = result
    Log("language translate success")
  else
    Log("language translate failure")
  end
end

local curSelectTag = 0

function SetNeedChangeFrameSelectTag(id)
  curSelectTag = id
end

function GetNeedChangeFrameSelectTag()
  return curSelectTag
end

function GetNeedChangeFrameLevelNode()
  local frames = {
    [1] = {
      {
        nodeName = "PlayerExhibitionCenter",
        frameLevels = {2500, 1002}
      },
      {
        nodeName = "PlayerCenterSetFrame",
        frameLevels = {3100, 1004}
      },
      {
        nodeName = "ZoneHeadEdit",
        frameLevels = {6000, 1006}
      }
    },
    [2] = {
      {
        nodeName = "FriendChatFrame",
        frameLevels = {810, 810}
      }
    },
    [3] = {},
    [4] = {
      {
        nodeName = "HomeLandChat",
        frameLevels = {2000, 1002}
      }
    },
    [5] = {
      {
        nodeName = "TeamupMain",
        frameLevels = {1502, 1002},
        isFui = true
      },
      {
        nodeName = "TeamupChat",
        frameLevels = {1504, 1004},
        isFui = true,
        hasSubFrameLevel = true,
        subFrameLevels = {1502, 1002}
      },
      {
        nodeName = "TeamupFriendlist",
        frameLevels = {1503, 1003},
        isFui = true
      }
    }
  }
  return frames[curSelectTag]
end

function onOpenShopSetFrameLevel()
  local nodes = GetNeedChangeFrameLevelNode()
  if nodes then
    for k, v in pairs(nodes) do
      if v.isFui then
        local node = GetInst("MiniUIManager"):GetUI(v.nodeName .. "AutoGen")
        if node and node.ctrl.view and GetInst("MiniUIManager"):IsShown(v.nodeName) then
          local root = node.ctrl.view.root
          if root then
            root:SetFrameLevel(v.frameLevels[2])
            if GetNeedChangeFrameSelectTag() == 5 and v.hasSubFrameLevel and node.ctrl.view.SetSubFrameLevel then
              node.ctrl.view:SetSubFrameLevel(v.subFrameLevels[2])
            end
          end
        end
      elseif HasUIFrame(v.nodeName) and getglobal(v.nodeName):IsShown() then
        getglobal(v.nodeName):SetFrameLevel(v.frameLevels[2])
      end
    end
  end
end

function onCloseShopSetFrameLevel()
  local nodes = GetNeedChangeFrameLevelNode()
  if nodes then
    for k, v in pairs(nodes) do
      if v.isFui then
        local node = GetInst("MiniUIManager"):GetUI(v.nodeName .. "AutoGen")
        if node and node.ctrl.view and GetInst("MiniUIManager"):IsShown(v.nodeName) then
          local root = node.ctrl.view.root
          if root then
            root:SetFrameLevel(v.frameLevels[1])
            if GetNeedChangeFrameSelectTag() == 5 and v.hasSubFrameLevel and node.ctrl.view.SetSubFrameLevel then
              node.ctrl.view:SetSubFrameLevel(v.subFrameLevels[1])
            end
          end
        end
      elseif HasUIFrame(v.nodeName) and getglobal(v.nodeName):IsShown() then
        getglobal(v.nodeName):SetFrameLevel(v.frameLevels[1])
      end
    end
  end
end

function InitEmojis(firstUI, relativeTo)
  print("InitEmojis:")
  print("firstUI = ", firstUI)
  print("relativeTo = ", relativeTo)
  if relativeTo then
    print("111:")
  elseif string.find(firstUI, "ChatEmojiFrame") then
    print("222:")
    relativeTo = "ChatEmojiFrameBkg"
  elseif string.find(firstUI, "DynamicEmojiFrame") then
    print("333:")
    relativeTo = "DynamicEmojiFrameDialog"
  else
    print("444:")
    return
  end
  for i = 1, #emojis do
    local btnUI = firstUI .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local e = emojis[i]
    local x = 5 + (i - 1) % 6 * 70
    local y = (math.ceil(i / 6) - 1) * 73
    getglobal(btnUI .. "Normal"):SetTexUV(e.icon)
    getglobal(btnUI .. "PushedBG"):SetTexUV(e.icon)
    getglobal(btnUI):SetPoint("topleft", relativeTo, "topleft", x, y)
  end
end

function EmojiBtnTemplate_OnClick()
  local index = this:GetClientID()
  local e = emojis[index]
  getglobal("FriendChatFrameMainBottomChatEdit"):AddText(e.code)
  getglobal("ChatEmojiFrameMask"):Hide()
  statisticsGameEvent(1002, "%d", index)
  if isAbroadEvn() then
    standReportEvent("31", "FRIEND_CHAT_CONTENT", "OrdinaryExpression", "click", {standby1 = index, standby2 = CurrentTabIndex})
  end
end

function FriendFrameChatQuitChatBtn_OnClick()
end

function FriendFrameChatSendBtn_OnClick()
  local text = getglobal("FriendFrameChatChatEdit"):GetText()
  if CheckFilterString(text) then
    return
  end
  if string_trim(text) ~= "" and ChattingFriendUin > 1000 then
    ReqSendChatMessage(AccountManager:getUin(), ChattingFriendUin, text)
  end
  getglobal("FriendFrameChatChatEdit"):SetText("")
end

function FriendFrameChatChatEdit_OnFocusLost()
end

function FriendFrameChatChatEdit_OnEnterPressed()
  FriendFrameChatSendBtn_OnClick()
end

function FriendFrameChatEmojiBtn_OnClick()
  getglobal("ChatEmojiFrameMask"):Show()
end

function ChatEmojiFrameCloseBtn_OnClick()
  getglobal("ChatEmojiFrameMask"):Hide()
end

function ChatEmojiFrameMask_OnClick()
  getglobal("ChatEmojiFrameMask"):Hide()
end

function PhonePlayers_OnSwitchIn()
  if not MINIW__CheckHasPermission(DevicePermission_Contacts) then
    if GetClientInfo():isAndroid() then
      MessageBox(4, GetS(4760))
    else
      MessageBox(4, GetS(4761))
    end
  else
    ReqPhonePlayerData()
  end
  UpdatePhonePlayers()
end

function UpdatePhonePlayers()
  local count = 0
  for i = 1, 999 do
    if HasUIFrame("PhonePlayersEntry" .. i) == false then
      break
    end
    local fridUi = getglobal("PhonePlayersEntry" .. i)
    if i <= #friendservice.phonePlayers then
      count = count + 1
      local fridData = friendservice.phonePlayers[i]
      fridUi:Show()
      UpdateFriendEntry(fridUi, fridData)
      if fridData.uin == nil or fridData.uin < 1000 then
        getglobal(fridUi:GetName() .. "BasicInfoUin"):SetText(GetS(4757))
        getglobal(fridUi:GetName() .. "InviteBtn"):Show()
        getglobal(fridUi:GetName() .. "ViewBtn"):Hide()
      else
        getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
        getglobal(fridUi:GetName() .. "ViewBtn"):Show()
      end
      getglobal(fridUi:GetName() .. "BasicInfoGenderIcon"):Hide()
      getglobal(fridUi:GetName() .. "BasicInfoStatus"):Hide()
      getglobal(fridUi:GetName() .. "BasicInfoChecked"):Hide()
    else
      fridUi:Hide()
      UpdateFriendEntry(fridUi, nil)
    end
  end
  local totalHeight = count * (FriendEntryHeights.MyFriends + 6)
  if HasMorePhonePlayerData() then
    getglobal("PhonePlayersMoreBtn"):Show()
    getglobal("PhonePlayersMoreBtn"):SetPoint("top", "PhonePlayersPlane", "top", 0, totalHeight + 12)
    totalHeight = totalHeight + 74
  else
    getglobal("PhonePlayersMoreBtn"):Hide()
  end
  getglobal("PhonePlayersPlane"):SetSize(1105, math.max(totalHeight, 566))
  if count == 0 then
    getglobal("PhonePlayersEmptyBkg"):Show()
    getglobal("PhonePlayersEmptyTxt"):Show()
  else
    getglobal("PhonePlayersEmptyBkg"):Hide()
    getglobal("PhonePlayersEmptyTxt"):Hide()
  end
end

function PhonePlayersMoreBtn_OnClick()
  ReqPhonePlayerData()
end

function PhoneFriendEntryTemplateInviteBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local fridData = friendservice.phonePlayers[index]
  local phoneNumber = fridData.phone
  local message = GetS(4766, fridData.name)
  MINIW__SendTextMessage(phoneNumber, message)
end

function PhoneFriendEntryTemplateViewBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local fridData = friendservice.phonePlayers[index]
  SearchPlayerByUin(fridData.uin)
end

function NearbyFriend_OnSwitchIn()
  ReqNearbyFriend(true)
  UpdateNearbyFriendList()
  local reportData = {
    standby1 = #FriendMgr:GetOriginDataWithType(FriendMgr.DlgType_RecentPlaymate)
  }
  FriendMgr:ReportFriendStandData("FRIEND_NEARBY_CONTENT", "-", "view", reportData)
end

function NearbyFriendEntryTemplateViewBtn_OnClick()
  local index = FriendMgr:GetItemClientUserDataID(this:GetParentFrame())
  local fridData = friendservice.nearbyFriends[index]
  SearchPlayerByUin(fridData.uin)
end

function UpdateNearbyFriendList(num_pulled)
  local dlgType = FriendMgr.DlgType_NearbyFriends
  FriendMgr:SetDataWithType(dlgType, FriendMgr:GetOriginDataWithType(dlgType))
  FriendMgr:RefreshListView(dlgType)
  local count = #FriendMgr:GetDataWithType(dlgType)
  FriendMgr:RefreshListEmptyView(dlgType, count <= 0)
end

function NearbyFriendsMoreBtn_OnClick()
  if friendservice.nearbyFriendsPages == 0 then
    ReqNearbyFriend(true)
  else
    ReqNearbyFriend(false)
  end
end

function FollowingPlayers_OnSwitchIn()
  UpdateFollowingPlayers()
  local tags = FriendMgr:GetFollowingTag()
  tags.FirstShow = false
  local reportData = {
    standby1 = #FriendMgr:GetOriginDataWithType(FriendMgr.DlgType_FollowingPlayers)
  }
  FriendMgr:ReportFriendStandData("FRIEND_FOLLOW_CONTENT", "-", "view", reportData)
end

function UpdateFollowingPlayers()
  NeedUpdateFollowingPlayers = false
  local tags = FriendMgr:GetFollowingTag()
  FriendMgr:FriendFollowingBtnTemplate_OnClick(tags.SelIndex)
end

function FollowingPlayers_OnShow()
  FollowingPlayersRefreshUpdate()
end

function FollowingPlayers_OnHide()
end

function FollowingPlayersRefreshUpdate()
end

function AddingFriends_OnSwitchIn()
  Log("AddingFriends_OnSwitchIn")
  GenerateMyQRCode()
  SetAddFriendMessagesReaded()
end

function FriendFrameSearchFriendFrameSearchEdit_OnFocusLost()
  local searchText = getglobal("SearchFriendFrameSearchEdit"):GetText()
  FriendMgr:StartSearchFuzzyData(FriendMgr.DlgType_SearchFriendFrame, searchText)
end

function FriendFrameSearchFriendFrameSearchEdit_OnEnterPressed()
  local searchText = getglobal("SearchFriendFrameSearchEdit"):GetText()
  FriendMgr:StartSearchFuzzyData(FriendMgr.DlgType_SearchFriendFrame, searchText)
end

function FriendFrameSearchFriendFrameSearchBtn_OnClick()
  local searchText = getglobal("SearchFriendFrameSearchEdit"):GetText()
  FriendMgr:StartSearchFuzzyData(FriendMgr.DlgType_SearchFriendFrame, searchText)
end

function AddingFriendsRefreshUpdate()
end

function AddingFriendEntryTemplateYesBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  if friendservice.clientType == FriendMgr.Add_Apply_Groups then
    local groupId = FriendMgr:GetItemStringID(parentFrame)
    local index = FriendMgr:GetItemClientUserDataID(parentFrame)
    local groupData = friendservice.groupApply[index]
    print("AddingFriendEntryTemplateYesBtn_OnClick", groupData)
    if groupId and groupData then
      local groupName = groupData.GroupName or ""
      standReportEvent("3101", "FRIENDAPPLY_GROUP", "Accept", "click", {standby3 = groupName})
      standReportEvent("3101", "FRIENDAPPLY_GROUP", "Accept", "friend_accept", {
        object_uin = groupId,
        cid = G_GetFromMapid(),
        game_session_id = get_game_session_id() or "nil",
        standby1 = 2
      })
      local targetUin = groupData.Invitor or 0
      
      local function doAgreeGroupCallback()
        local usingNewVersion = friendservice.UserVersionList[targetUin] == 2
        if usingNewVersion and IsOpenGotoNewVersionGame() then
          MessageBox(60, GetS(110112), function(btn)
            if btn == "right" then
              GotoDownloadNewVersionGame(8)
            end
          end)
        else
          if groupData.Type == "Invite" then
            ReqAgreeGroupApply(groupId)
          end
          table.remove(friendservice.groupApply, index)
          NeedUpdateAddingFriends = true
          NeedUpdateMyFriendList = true
          NeedUpdateMyGroupList = true
          updateFriendBtnRedTag()
        end
      end
      
      if not IsOpenGotoNewVersionGame() or friendservice.UserVersionList[targetUin] then
        doAgreeGroupCallback()
      else
        ReqPlayerDatas({targetUin}, doAgreeGroupCallback, {targetUin}, {usecache = false})
      end
    end
  else
    local uin = FriendMgr:GetItemStringID(parentFrame)
    local fridData = FriendMgr:GetDataWithID(FriendMgr.DlgType_AddingFriends, uin)
    if fridData and next(fridData) then
      local targetUin = fridData.uin or 0
      Reporters.ApplyFrame_Friend_accept_report(uin)
      
      local function doAgreeFriendCallback()
        local usingNewVersion = friendservice.UserVersionList[targetUin] == 2
        if usingNewVersion and IsOpenGotoNewVersionGame() then
          MessageBox(60, GetS(110111), function(btn)
            if btn == "right" then
              GotoDownloadNewVersionGame(7)
            end
          end)
        else
          ReqAgreeAddFriend(targetUin, function()
            standReportEvent("3101", "FRIENDAPPLY_FRIEND", "Accept", "friend_accept", {
              object_uin = targetUin,
              cid = G_GetFromMapid(),
              game_session_id = get_game_session_id() or "nil",
              standby1 = 1
            })
          end)
        end
      end
      
      if not IsOpenGotoNewVersionGame() or friendservice.UserVersionList[targetUin] then
        doAgreeFriendCallback()
      else
        ReqPlayerDatas({targetUin}, doAgreeFriendCallback, {targetUin}, {usecache = false})
      end
    end
  end
end

function AddingFriendEntryTemplateNoBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  if friendservice.clientType == FriendMgr.Add_Apply_Groups then
    local groupId = FriendMgr:GetItemStringID(parentFrame)
    local index = FriendMgr:GetItemClientUserDataID(parentFrame)
    local groupData = friendservice.groupApply[index]
    if groupId and groupData then
      if groupData.Type == "Invite" then
        ReqRefuseGroupApply(groupData.GroupID)
        standReportEvent("3101", "FRIENDAPPLY_GROUP", "Reject", "friend_reject", {
          object_uin = groupId,
          cid = G_GetFromMapid(),
          game_session_id = get_game_session_id() or "nil",
          standby1 = 2
        })
        standReportEvent("3101", "FRIENDAPPLY_GROUP", "Reject", "click", {
          standby3 = groupData.GroupName
        })
      else
        ReqAgreeGroupMsg(groupData.GroupID)
      end
      table.remove(friendservice.groupApply, index)
      NeedUpdateAddingFriends = true
      NeedUpdateMyFriendList = true
      NeedUpdateMyGroupList = true
      updateFriendBtnRedTag()
    end
  else
    local uin = FriendMgr:GetItemStringID(parentFrame)
    local fridData = FriendMgr:GetDataWithID(FriendMgr.DlgType_AddingFriends, uin)
    if fridData and next(fridData) then
      ReqRejectAddFriend(fridData.uin, function()
        standReportEvent("3101", "FRIENDAPPLY_FRIEND", "Reject", "friend_reject", {
          object_uin = fridData.uin,
          cid = G_GetFromMapid(),
          game_session_id = get_game_session_id() or "nil",
          standby1 = 1
        })
      end)
    end
  end
end

function ReqRefuseGroupApply(groupid)
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "reject_group_apply"):addparam("group_id", groupid):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friend -- func:ReqRefuseGroupApply")
  ns_http.func.rpc_string_raw(url, RespRefuseGroupApply)
end

function RespRefuseGroupApply(retdata)
  local retvalue = JSON:decode(retdata)
  print("RespAgreeGroupApply", retdata)
  ShowLoadLoopFrame(false)
  if retvalue.ret == ErrorCode.OK then
    ShowGameTips(GetS(31041), 3)
  elseif retvalue.ret == 4 then
    ShowGameTips(GetS(31052), 3)
  elseif retvalue.ret == 17 then
    ShowGameTips(GetS(31042), 3)
  end
end

function ReqAgreeGroupApply(groupid)
  local src_uin = AccountManager:getUin()
  local des_uins = uin
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "agree_group_apply"):addparam("group_id", groupid):addparam("des_uin", des_uins):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ShowLoadLoopFrame(true, "file:friend -- func:ReqAgreeGroupApply")
  ns_http.func.rpc_string_raw(url, RespAgreeGroupApply)
end

function RespAgreeGroupApply(retdata)
  local retvalue = JSON:decode(retdata)
  print("RespAgreeGroupApply", retdata)
  ShowLoadLoopFrame(false)
  if retvalue and retvalue.ret == ErrorCode.OK then
    ShowGameTips(GetS(31040), 3)
  elseif retvalue.ret == 4 then
    ShowGameTips(GetS(31052), 3)
  elseif retvalue and retvalue.ret == 17 then
    ShowGameTips(GetS(31042), 3)
  end
end

function ReqAgreeGroupMsg(groupid)
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "del_group_quit_list"):addparam("group_id", groupid):addparam("json", 1):finish()
  ShowLoadLoopFrame(true, "file:friend -- func:ReqAgreeGroupMsg")
  ns_http.func.rpc_string_raw(url, RespAgreeGroupMsg)
end

function RespAgreeGroupMsg(retdata)
  local retvalue = JSON:decode(retdata)
  print("RespAgreeGroupMsg", retdata)
  ShowLoadLoopFrame(false)
end

function FriendFrameApplyAddFrameClearBtn_OnClick()
  MessageBox(5, GetS(4732), function(btn)
    if btn == "left" then
      if friendservice.clientType == FriendMgr.Add_Apply_Friends then
        ReqRejectAllAddFriend()
      else
        ReqRejectAllAddGroup()
      end
    end
  end)
end

function AddUinAsFriend(uin, reqcallback)
  if CanAddUinAsFriend(uin) then
    ReqAddFriend(uin, reqcallback)
  end
end

function SearchPlayerByUin(uin)
  if not uin then
    return false
  end
  uin = getLongUin(uin)
  ShowLoadLoopFrame(true, "file:friend -- func:SearchPlayerByUin")
  ns_playercenter.uin = AccountManager:getUin()
  ns_playercenter.func.WWW_get_player_profile(uin, function(ret_)
    ShowLoadLoopFrame(false)
    if ret_ and ret_.ret == 0 and ret_.profile then
      if ret_.profile.RoleInfo then
        PlayerCenterFrame_setTarget(uin)
        local ns_playercenter = _G.ns_playercenter
        ns_playercenter.server_ret_pool = ns_playercenter.server_ret_pool or {}
        ns_playercenter.server_ret_pool[uin] = ret_
        OpenNewPlayerCenter(uin)
        SearchPlayerByUin_SortFrameLevel()
      elseif ret_.profile.unregister_time and 0 < ret_.profile.unregister_time then
        ShowGameTips(GetS(9219))
      else
        ShowGameTips(GetS(525))
      end
    else
      ShowGameTips(GetS(4737), 3)
    end
  end)
  return true
end

function SearchPlayerByUin_SortFrameLevel()
  local needSortLevel = {
    [1] = {
      "CreateRoomInviteFriend"
    },
    [2] = {
      "NewCreateRoomAutoGen"
    }
  }
  if IsUIFrameShown("PlayerExhibitionCenter") then
    local PlayerExhibitionCenter = getglobal("PlayerExhibitionCenter")
    local playerCenterLevel = PlayerExhibitionCenter:GetFrameLevel()
    local MiniUiManager = GetInst("MiniUIManager")
    for level, frameNames in pairs(needSortLevel) do
      for _, frameName in ipairs(frameNames) do
        if string.endswith(frameName, "AutoGen") then
          local code = MiniUiManager:GetUI(frameName)
          if code then
            code.ctrl.view.root:SetFrameLevel(playerCenterLevel - level)
          end
        elseif IsUIFrameShown(frameName) then
          getglobal(frameName):SetFrameLevel(playerCenterLevel - level)
        end
      end
    end
  end
end

function FriendFrameAddFriendFrame_OnShow()
  AddingFriendsRefreshUpdate()
end

function QQAuthorize_OnSwitchIn()
  Log("QQAuthorize_OnSwitchIn")
  SetQQAuthorizeReaded()
  UpdateQQAuthorize()
end

function UpdateQQAuthorize()
  NeedUpdateQQAuthOrize = false
  if #friendservice.qq_authorize > 0 then
    getglobal("QQAuthorizeEmpty"):Hide()
    getglobal(FriendMgr.DlgType_QQAuthorizeBox):Show()
    getglobal("FriendFrameQQAuthorizeFrameClearBtn"):Show()
    getglobal("FriendFrameQQAuthorizeFrameMsgCountText"):Show()
    getglobal("FriendFrameQQAuthorizeFrameMsgCountText"):SetText(GetS(4727, #friendservice.qq_authorize))
    local dlgType = FriendMgr.DlgType_QQAuthorizeBox
    FriendMgr:SetDataWithType(dlgType, FriendMgr:GetOriginDataWithType(dlgType))
    FriendMgr:RefreshListView(dlgType)
  else
    getglobal("QQAuthorizeEmpty"):Show()
    getglobal(FriendMgr.DlgType_QQAuthorizeBox):Hide()
    getglobal("FriendFrameQQAuthorizeFrameClearBtn"):Hide()
    getglobal("FriendFrameQQAuthorizeFrameMsgCountText"):Hide()
  end
end

function RespPersonalMsgByQQAuthorize(ret, extend)
  if ret then
    Log("Resp_GetProductionPageIntroduce: " .. "ret = ")
    print(ret)
    print(extend)
    if ret.ret == 0 and ret.profile then
      local headIcon = getglobal(extend .. "HeadIcon")
      local headFrameNormal = extend .. "HeadFrameNormal"
      local headFramePushedBG = extend .. "HeadFramePushedBG"
      local genderUi = getglobal(extend .. "GenderIcon")
      if ret.profile.header and ret.profile.header.url then
        SetUserHeadIconByUrl(ret.profile.header.url, ret.profile.header.checked, uin, headIcon)
      else
        local model = ret.profile.RoleInfo.Model or 0
        local skinid = ret.profile.RoleInfo.SkinID or 0
        headIcon:SetTexture("ui/roleicons/" .. GetHeadIconIndex(model, skinid) .. ".png")
      end
      changeHeadFrameTxtPic(ret.profile.head_frame_id or 1, headFrameNormal)
      changeHeadFrameTxtPic(ret.profile.head_frame_id or 1, headFramePushedBG)
      local gender = ret.profile.gender or 0
      if gender == 1 then
        genderUi:SetSize(25, 25)
        genderUi:SetTexUV("icon_male")
      elseif gender == 2 then
        genderUi:SetSize(25, 25)
        genderUi:SetTexUV("icon_female")
      else
        genderUi:SetSize(28, 10)
        genderUi:SetTexUV("icon_sex")
      end
    end
  end
end

function FriendFrameQQAuthorizeFrameClearBtn_OnClick()
  MessageBox(5, GetS(4732), function(btn)
    if btn == "left" then
      friendservice.qq_authorize = {}
      NeedUpdateQQAuthOrize = true
    end
  end)
end

function FriendFrameQQAuthorizeFrameAuthorizeBtn_OnClick()
  friendservice.qq_authorize = {}
  NeedUpdateQQAuthOrize = true
  SdkManager:sdkLogin()
end

function UpdateFriendEntry(fridUi, fridData, params)
  local fridUiName = fridUi:GetName()
  local BasicInfo = FriendMgr:GetChildByIns(fridUi, "BasicInfo")
  local BasicInfoName = getglobal(BasicInfo:GetName() .. "Name")
  if fridData then
    local nameStr = ReplaceFilterString(fridData.name)
    if isShouQPlatform() and IsShowQQFriendView() and getglobal(FriendMgr.DlgType_MyQQFriends):IsShown() then
      local curFridData = GetQQFriendDataByUin(fridData.uin)
      if curFridData and curFridData.QQNickName and curFridData.QQNickName ~= "" then
        local MiniNickname = ReplaceFilterString(fridData.name) or ""
        local QQNickName = ReplaceFilterString(curFridData.QQNickName) or ""
        local MiniNicknameWidth = BasicInfoName:GetTextExtentWidth(MiniNickname)
        local QQNickNameWidth = BasicInfoName:GetTextExtentWidth(QQNickName)
        local BasicInfoNameWidth = BasicInfoName:GetWidth()
        if BasicInfoNameWidth < MiniNicknameWidth + QQNickNameWidth then
          local sublen = 15
          if QQNickNameWidth > BasicInfoNameWidth / 2 then
            QQNickName = GetFriendSubNickName(QQNickName, sublen)
          end
        end
        nameStr = MiniNickname .. "(" .. QQNickName .. ")"
      end
    end
    local color = {
      r = 73,
      g = 70,
      b = 63
    }
    local n_bcolor = true
    if params and params.n_bcolor ~= nil then
      n_bcolor = params.n_bcolor
    end
    if n_bcolor and not fridData.is_online and fridData.uin ~= GetMiniCaptainUin() then
      color = {
        r = 135,
        g = 132,
        b = 122
      }
    end
    local realName = G_VipNamePreFixEntrency(BasicInfoName, fridData.uin, nameStr, color)
    if BasicInfoName:GetTextExtentWidth(nameStr) > 250 then
      BasicInfoName:SetSelfScale(0.9)
    else
      BasicInfoName:SetSelfScale(1)
    end
    local extWidth = BasicInfoName:GetTextExtentWidth(nameStr)
    if getglobal(BasicInfo:GetName() .. "Uin"):IsShownSelf() then
      getglobal(BasicInfo:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(fridData.uin or 0)))
    end
    local gender = fridData.gender or 0
    if gender == 1 then
      getglobal(BasicInfo:GetName() .. "GenderIcon"):SetSize(25, 25)
      getglobal(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_male")
    elseif gender == 2 then
      getglobal(BasicInfo:GetName() .. "GenderIcon"):SetSize(25, 25)
      getglobal(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_female")
    else
      getglobal(BasicInfo:GetName() .. "GenderIcon"):SetSize(28, 10)
      getglobal(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_sex")
    end
    if fridData.uin and fridData.uin ~= 1000001000 then
      local countryFlagUI = getglobal(fridUiName .. "BasicInfoCountry")
      AreaFlagMgr:RefreshCountryFlag(fridData.uin, countryFlagUI)
    end
    if HasUIFrame(fridUiName .. "TrackBtn") then
      getglobal(fridUiName .. "TrackBtn"):Hide()
    end
    if fridData.is_online then
      local ingame_exdata = fridData.ingame_exdata
      local isInCollaborationMode = false
      local canTrace = false
      local canJoin = 1
      local roomTeamMode = false
      if ingame_exdata and next(ingame_exdata) then
        isInCollaborationMode = ingame_exdata.roomConnectMode == 1
        canTrace = ingame_exdata.canFriendTrace
        canJoin = ingame_exdata.canJoin
        roomTeamMode = ingame_exdata.teamMode
      end
      if getglobal(BasicInfo:GetName() .. "Status"):IsShownSelf() then
        if fridData.is_ingame then
          if canTrace then
            getglobal(BasicInfo:GetName() .. "Status"):SetText(GetS(28812))
          elseif roomTeamMode then
            getglobal(BasicInfo:GetName() .. "Status"):SetText(GetS(111366))
          else
            getglobal(BasicInfo:GetName() .. "Status"):SetText(GetS(28811))
          end
        else
          getglobal(BasicInfo:GetName() .. "Status"):SetText(GetS(4715))
        end
      end
      if HasUIFrame(fridUiName .. "TrackBtn") and fridData.uin ~= GetMiniCaptainUin() then
        local trackBtn = getglobal(fridUiName .. "TrackBtn")
        local id = trackBtn:GetClientID()
        local trackBtnNormal = getglobal(fridUiName .. "TrackBtnNormal")
        if canTrace then
          trackBtn:Show()
          print("Harkey121 btnshow", ingame_exdata)
          if not canJoin then
            trackBtn:SetGray(true)
          else
            trackBtn:SetGray(false)
          end
        end
        local isInGarden = friend_getInGarden(fridData)
        if fridData.is_ingame and not isInGarden then
          trackBtn:SetClientID(0)
        elseif id and id == 1 or isInGarden then
          trackBtn:Hide()
          if getglobal(BasicInfo:GetName() .. "Status"):IsShownSelf() then
            getglobal(BasicInfo:GetName() .. "Status"):SetText(GetS(9316))
          end
        end
      end
    else
      if getglobal(BasicInfo:GetName() .. "Status"):IsShownSelf() then
        getglobal(BasicInfo:GetName() .. "Status"):SetText(GetS(4716))
      end
      if HasUIFrame(fridUiName .. "TrackBtn") and fridData.uin ~= GetMiniCaptainUin() then
        local trackBtn = getglobal(fridUiName .. "TrackBtn")
        trackBtn:SetClientID(0)
      end
    end
    UpdateFriendHeadButton(BasicInfo:GetName() .. "Head", fridData)
  else
    BasicInfoName:SetText(FriendMgr:GetNullName())
    getglobal(BasicInfo:GetName() .. "GenderIcon"):SetSize(28, 10)
    getglobal(BasicInfo:GetName() .. "GenderIcon"):SetTexUV("icon_sex")
    if getglobal(BasicInfo:GetName() .. "Status"):IsShownSelf() then
      getglobal(BasicInfo:GetName() .. "Status"):SetText(GetS(4716))
    end
    getglobal(BasicInfo:GetName() .. "Head" .. "Icon"):SetTexture("items/hand.png")
  end
end

function GetFriendSubNickName(name, sublen)
  if not name then
    return
  end
  local length = 0
  for i = 1, sublen do
    local curByte = string.byte(name, i)
    if not curByte then
      return string.sub(name, 1, length) .. "..."
    end
    if 0 < curByte and curByte <= 127 then
      length = length + 1
    elseif 192 <= curByte and curByte < 223 then
      length = length + 2
    elseif 224 <= curByte and curByte < 239 then
      length = length + 3
    elseif 240 <= curByte and curByte <= 247 then
      length = length + 4
    end
    if sublen <= length then
      break
    end
  end
  local subName = string.sub(name, 1, length) .. "..."
  return subName
end

function GetFriendHeadIconIndex(fridData)
  if fridData.headskin and fridData.headskin > 0 then
    local skinDef = RoleSkinCsv:get(fridData.headskin)
    if skinDef ~= nil then
      return skinDef.Head
    end
  end
  if fridData.headmodel and 0 < fridData.headmodel then
    return fridData.headmodel
  else
    return 1
  end
end

function UpdateFriendHeadButton(headbutton, fridData)
  Log("UpdateFriendHeadButton " .. headbutton)
  if fridData.headurl and fridData.headurl ~= "" then
    getglobal(headbutton .. "Icon"):SetTexUV(0, 0, 0, 0)
    HeadCtrl:SetPlayerHead(headbutton .. "Icon", 1, fridData.headurl)
  else
    HeadCtrl:SetPlayerHeadByUin(headbutton .. "Icon", fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
  end
  if t_exhibition:CheckProfileBlackStat(fridData.uin) then
    getglobal(headbutton .. "Icon"):SetTextureCentrally("ui/snap_jubao.png")
  end
  HeadFrameCtrl:SetPlayerheadFrame(headbutton .. "Frame", fridData.headframe)
end

function UpdateFriendHead(headicon, headframe, fridData)
  fridData = fridData or {}
  if fridData.headurl and fridData.headurl ~= "" then
    HeadCtrl:SetPlayerHead(headicon, 1, fridData.headurl)
  else
    HeadCtrl:SetPlayerHeadByUin(headicon, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
  end
  if fridData.headframe and fridData.headframe > 0 then
    changeHeadFrameTxtPic(fridData.headframe, headframe)
  else
    changeHeadFrameTxtPic(1, headframe)
  end
  if t_exhibition:CheckProfileBlackStat(fridData.uin) then
    getglobal(headicon):SetTextureCentrally("ui/snap_jubao.png")
  end
end

function FriendFrameHelpBtn_OnClick()
  getglobal("FriendHelpFrame"):Show()
  getglobal("FriendHelpFrameBoxContent"):SetText(GetS(4764), 73, 70, 63)
end

function FriendHelpFrame_OnLoad()
  getglobal("FriendHelpFrameTitleName"):SetText(GetS(4765))
end

function FriendHelpFrame_OnShow()
  local lines = getglobal("FriendHelpFrameBoxContent"):GetTextLines()
  if lines <= 14 then
    getglobal("FriendHelpFrameBoxPlane"):SetSize(890, 460)
    getglobal("FriendHelpFrameBoxContent"):SetSize(890, 460)
  else
    getglobal("FriendHelpFrameBoxPlane"):SetSize(890, 460 + (lines - 14) * 30)
    getglobal("FriendHelpFrameBoxContent"):SetSize(890, 460 + (lines - 14) * 30)
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("FriendHelpFrame", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        getglobal("FriendHelpFrame"):Hide()
      end
    }, true, true)
  end
end

function FriendHelpFrameClose_OnClick()
  getglobal("FriendHelpFrame"):Hide()
end

function ApplyAddFrameClose_OnClick()
  getglobal("ApplyAddFrame"):Hide()
end

function AddFriendListBtn_OnClick()
  if FriendMgr:IsDlgShow(FriendMgr.DlgType_MyFriends) then
    friendservice.clientType = FriendMgr.Add_Apply_Friends
  elseif FriendMgr:IsDlgShow(FriendMgr.DlgType_MyGroups) then
    friendservice.clientType = FriendMgr.Add_Apply_Groups
  end
  local applyGroupNum = FriendMgr:GetApplyingNum(FriendMgr.Add_Apply_Groups)
  local applyFriendNum = FriendMgr:GetApplyingNum(FriendMgr.Add_Apply_Friends)
  if 0 < applyFriendNum then
    friendservice.clientType = FriendMgr.Add_Apply_Friends
  elseif 0 < applyGroupNum then
    friendservice.clientType = FriendMgr.Add_Apply_Groups
  end
  local redTagFlag = 0
  local redTag = FriendMgr:GetChildByIns(this, "RedTag")
  if redTag and redTag:IsShown() then
    redTagFlag = 1
  end
  FriendMgr:ReportFriendStandData("FRIEND_TOP", "FriendApply", "click", {standby1 = redTagFlag})
  getglobal("ApplyAddFrame"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ApplyAddFrame", {enableEscapeClose = true, onAccelKey_Escape = ApplyAddFrameClose_OnClick}, true, true)
  end
  NeedUpdateAddingFriends = true
end

function ApplyAddFrame_OnShow()
  Friend_SetBoxDealMsg(false)
  if friendservice.clientType == FriendMgr.Add_Apply_Friends then
    SetAddFriendMessagesReaded()
    standReportEvent("3101", "FRIENDAPPLY_FRIEND", "page", "view")
  else
    friendservice.askingGroupRedFlag = false
    UpdateRedTags()
    standReportEvent("3101", "FRIENDAPPLY_GROUP", "page", "view")
  end
  FriendAndGroupRequestBtn_UpdateState()
  local isOpen = friendservice.isOpenAutoEnterGroup or GetClientInfo():getGameData("AutoAddGroup")
  if isOpen then
    friendservice.isOpenAutoEnterGroup = isOpen
    SetSwitchBtnState("ApplyAddFrameGroupAutoIntoSwitch", isOpen)
  end
  if friendservice.groupchat_switch then
    getglobal("ApplyAddFrameGroupBtn"):Show()
    if friendservice.clientType == FriendMgr.Add_Apply_Groups then
      getglobal("ApplyAddFrameGroupAutoIntoSwitch"):Show()
      getglobal("ApplyAddFrameAutoGroup"):Show()
    else
      getglobal("ApplyAddFrameGroupAutoIntoSwitch"):Hide()
      getglobal("ApplyAddFrameAutoGroup"):Hide()
    end
  else
    getglobal("ApplyAddFrameGroupBtn"):Hide()
    getglobal("ApplyAddFrameGroupAutoIntoSwitch"):Hide()
    getglobal("ApplyAddFrameAutoGroup"):Hide()
  end
  friendservice.friendBubbleDisplayFlag = friendservice.friendBubbleDisplayFlag or {
    false,
    false,
    false
  }
  friendservice.friendBubbleDisplayFlag[3] = false
  RemoveTipsForFriendBubble()
  RemoveTipsForOldFriendBubble()
end

function ApplyAddFrame_OnHide()
  Friend_SetBoxDealMsg(true)
  friendservice.clientType = FriendMgr.Add_Apply_Friends
end

function Friend_SetBoxDealMsg(bIsDeal)
  print("Friend_SetBoxDealMsg:", bIsDeal)
  getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_MyFriends)):setDealMsg(bIsDeal)
  getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_RecentPlaymate)):setDealMsg(bIsDeal)
  getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_FollowingPlayers)):setDealMsg(bIsDeal)
  getglobal(FriendMgr:GetListViewName(FriendMgr.DlgType_MyGroups)):setDealMsg(bIsDeal)
end

function BlacklistRemoveTemplate_OnClick()
  local id = FriendMgr:GetItemClientUserDataID(this:GetParentFrame())
  local blackData = friendservice.blacklist[id]
  if blackData then
    ReqRemoveBlacklist(blackData.uin)
  end
  FriendMgr:ReportFriendStandData("FRIEND_BLACKLIST_CONTENT", "Reset", "click")
end

function BlacklistClear_OnClick()
  ReqClearBlacklist()
  FriendMgr:ReportFriendStandData("FRIEND_BLACKLIST_CONTENT", "ResetAll", "click")
end

function BlacklistAdd_OnClick()
  if RentPermitCtrl:AddPlayerToBlacklist() then
    return
  end
  if #friendservice.blacklist >= 30 then
    ShowGameTips(GetS(9324), 3)
    return
  end
  MessageBox(5, GetS(9323), function(btn, uin)
    if btn == "left" then
      local briefInfo = RoomInteractiveData.curOptionFuncBriefInfo
      if briefInfo then
        ReqAddBlacklist(briefInfo.uin)
      end
    end
  end, uin)
end

function Playmate_Goto_Download_OnClick()
  GotoDownloadNewVersionGame(6)
  FriendMgr:ReportFriendStandData("FRIEND_RECENTLY_CONTENT", "Update", "click", {
    standby3 = this:GetParentFrame():GetClientString()
  })
end

function AddFriendBtn_OnClick()
  FriendMgr:ReportFriendStandData("FRIEND_TOP", "ADDfriend", "click")
  getglobal(FriendMgr.DlgType_SearchFriendFrame):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("FriendMgr.DlgType_SearchFriendFrame", {enableEscapeClose = true, onAccelKey_Escape = SearchFriendFrameCloseBtn_OnClick}, true, true)
  end
end

function SearchFriendFrameCloseBtn_OnClick()
  getglobal(FriendMgr.DlgType_SearchFriendFrame):Hide()
  MapDownloadReportMgr:SetFriendDownloadType(ReportDefine.friendDefine.AddFriend)
end

function QRCodeBtn_OnClick()
  FriendMgr:ReportFriendStandData("FRIEND_ADDFRIENDS_CONTENT", "QRcode", "click")
  getglobal("FriendQRCodeFrame"):Show()
  AddingFriends_OnSwitchIn()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("FriendQRCodeFrame", {enableEscapeClose = true, onAccelKey_Escape = FriendQRCodeFrameCloseBtn_OnClick}, true, true)
  end
end

function FriendQRCodeFrameCloseBtn_OnClick()
  getglobal("FriendQRCodeFrame"):Hide()
end

function InvitationQQFriendsBtn_OnClick()
  if isShouQPlatform() then
    local env = get_game_env()
    local shareUrl = ""
    if ns_version.shouq_share_url then
      print("--QQShare1--", ns_version.shouq_share_url)
      shareUrl = ns_version.shouq_share_url
    else
      shareUrl = "https://www.mini1.cn/download-shareqq/download_share.html"
    end
    local title = GetS(9336)
    local text = GetS(9337, AccountManager:getNickName(), AccountManager:getUin())
    print("--QQShare2--", shareUrl)
    if isAndroidShouQ() then
      SdkManager:startMiniwShare("fx_qq", "", shareUrl, title, text)
    else
      SdkManager:startOnlineShare("fx_qq", "", shareUrl, title, text)
    end
    statisticsGameEventNew(1910, 1)
  end
end

local l_RoomPlayerNum = 0
local l_BlacklistNum = 0

function QueryAndKickPlayerInBlackList()
  if not IsRoomOwner() then
    return
  end
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local blackNum = #friendservice.blacklist
  if num == l_RoomPlayerNum and blackNum == l_BlacklistNum then
    return
  else
    l_RoomPlayerNum = num
    l_BlacklistNum = blackNum
  end
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo then
      for i = 1, #friendservice.blacklist do
        local blackData = friendservice.blacklist[i]
        if briefInfo.uin == blackData.uin then
          PermitsCallModuleScript("setPlayerMute", blackData.uin)
          BlacklistKickPlayer(blackData.uin)
        end
      end
    end
  end
end

function BlacklistKickPlayer(uin)
  local briefInfo = ClientCurGame:findPlayerInfoByUin(uin)
  if briefInfo then
    AccountManager:sendToClientKickInfo(5, briefInfo.uin)
    table.insert(RoomInteractiveData.t_KickInfo, {
      uin = briefInfo.uin,
      name = briefInfo.nickname,
      time = 0.5
    })
  end
end

local l_gamePlaymate = {}
local l_gamePlayNum = 0
local l_gamePlayDirty = false
local alrReportFlag = {}

function UpdatePlaymateInGame()
  local num = ClientCurGame:getNumPlayerBriefInfo()
  if not ClientCurGame:isInGame() and not AccountManager:getMultiPlayer() > 0 then
    return
  end
  if num > l_gamePlayNum then
    local afterJoinFridUins = {}
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo then
        if not l_gamePlaymate[briefInfo.uin] then
          local version = math.floor(GetClientInfo():clientVersion() / 256) * 256
          local isDirty = recentPlaymate.setPlayerUin(briefInfo.uin, os.time(), version)
          if isDirty then
            l_gamePlayDirty = isDirty
          end
        end
        l_gamePlaymate[briefInfo.uin] = true
        if not alrReportFlag[briefInfo.uin] then
          reportFriendJoinEvent(briefInfo.uin)
          alrReportFlag[briefInfo.uin] = true
          local myUin = AccountManager:getUin()
          if alrReportFlag[myUin] and briefInfo.uin and IsMyFriend(briefInfo.uin) then
            GetInst("OnlineFriendDataMgr"):UpdateFriendTimes(GetInst("OnlineFriendDataMgr"):GetTypes().togetherPlay, briefInfo.uin)
            table.insert(afterJoinFridUins, briefInfo.uin)
          end
        end
      end
    end
    if 0 < #afterJoinFridUins then
      GetInst("SocialHallDataMgr"):ReqSyncInteractiveData(afterJoinFridUins, GetInst("SocialHallDataMgr").InteractiveType.togetherPlay)
    end
  elseif num < l_gamePlayNum then
    l_gamePlaymate = {}
    alrReportFlag = {}
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo then
        l_gamePlaymate[briefInfo.uin] = true
        alrReportFlag[briefInfo.uin] = true
      end
    end
  end
  alrReportFlag[AccountManager:getUin()] = true
  l_gamePlayNum = num
end

function reportFriendJoinEvent(playerUin)
  local myUin = AccountManager:getUin()
  if IsMyFriend(playerUin) then
    local eventId = "friend_join_1"
    if alrReportFlag[myUin] then
      eventId = "friend_join_2"
    end
    local senceId = "1001"
    if IsRoomOwner() or IsCloudServerRoomOwner() then
      senceId = "1003"
    end
    local worldid = 0
    if WorldMgr and WorldMgr.getFromWorldID then
      worldid = WorldMgr:getFromWorldID()
    end
    local standReportJoinParam
    if eventId == "friend_join_2" then
      standReportJoinParam = {}
      standReportJoinParam.sceneid = "13"
      standReportJoinParam.cardid = "CREAT_ROOM_CONTAINER"
      standReportJoinParam.compid = "GameStart"
    else
      standReportJoinParam = GetInst("ReportGameDataManager"):GetGameRecordSwitchParam() or {}
    end
    local eventTb = {
      cid = worldid,
      standby1 = playerUin,
      standby2 = tostring(standReportJoinParam.sceneid) .. "#" .. tostring(standReportJoinParam.cardid) .. "#" .. tostring(standReportJoinParam.compid)
    }
    standReportEvent(senceId, "FRIEND_JOIN_ROOM", "FriendJoin", eventId, eventTb)
  end
end

function reportFriendLeaveEvent(playerUin)
  if playerUin and IsMyFriend(playerUin) then
    local eventId = "friend_exit"
    local senceId = "1001"
    if IsRoomOwner() or IsCloudServerRoomOwner() then
      senceId = "1003"
    end
    local worldid = 0
    if WorldMgr and WorldMgr.getFromWorldID then
      worldid = WorldMgr:getFromWorldID()
    end
    local rptInfo = GetLastGameOpenJoinRptInfo() or {}
    local eventTb = {
      cid = worldid,
      standby1 = playerUin,
      standby2 = tostring(rptInfo.sID) .. "#" .. tostring(rptInfo.cID) .. "#" .. tostring(rptInfo.oID)
    }
    standReportEvent(senceId, "FRIEND_JOIN_ROOM", "FriendJoin", eventId, eventTb)
  end
end

function ClearCurGamePlaymateCache()
  if l_gamePlayDirty then
    ReqPlayerDatas(recentPlaymate.playerUins, respGetPlaymate, recentPlaymate.playerUins, {usecache = false})
  end
  l_gamePlaymate = {}
  l_gamePlayNum = 0
  l_gamePlayDirty = false
  alrReportFlag = {}
end

function respGetPlaymate(uin_datas, data)
  if data then
    for i = 1, #data do
      local uin = data[i]
      local playmateData = uin_datas[uin]
      if playmateData then
        recentPlaymate.playersData[uin] = {}
        recentPlaymate.playersData[uin] = playmateData
        recentPlaymate.playersData[uin].l_recentInfo = recentPlaymate.cacheRecentInfo[uin] or {}
      end
    end
  end
  setkv("recentPlaymate", table_tostring(recentPlaymate.playersData))
end

function ReloadRecentPlaymate()
  recentPlaymate.playerUins = {}
  recentPlaymate.playersData = {}
  recentPlaymate.cacheRecentInfo = {}
  recentPlaymate.playersData = safe_string2table(getkv("recentPlaymate")) or {}
  for key, value in pairs(recentPlaymate.playersData) do
    table.insert(recentPlaymate.playerUins, key)
    value.l_recentInfo = value.l_recentInfo or {}
    recentPlaymate.cacheRecentInfo[key] = value.l_recentInfo
  end
  table.sort(recentPlaymate.playerUins, function(a, b)
    local ta = recentPlaymate.cacheRecentInfo[a].playTime or 0
    local tb = recentPlaymate.cacheRecentInfo[b].playTime or 0
    return ta > tb
  end)
  if #recentPlaymate.playerUins > recentPlaymate.player_Max then
    for index = #recentPlaymate.playerUins, 1, -1 do
      if index > recentPlaymate.player_Max then
        local t_uin = recentPlaymate.playerUins[index]
        if t_uin then
          table.remove(recentPlaymate.playerUins, index)
          recentPlaymate.cacheRecentInfo[t_uin] = nil
          recentPlaymate.playersData[t_uin] = nil
        end
      end
    end
  end
  ReqPlayerDatas(recentPlaymate.playerUins, respGetPlaymate, recentPlaymate.playerUins, {usecache = false})
end

function ShowBlacklistDetail()
  NeedUpdateBlacklist = false
  local dlgType = FriendMgr.DlgType_BlackListPanel
  FriendMgr:SetDataWithType(dlgType, FriendMgr:GetOriginDataWithType(dlgType))
  FriendMgr:RefreshListView(dlgType)
  local count = #FriendMgr:GetDataWithType(dlgType)
  FriendMgr:RefreshListEmptyView(dlgType, count <= 0)
  local reportData = {
    standby1 = #FriendMgr:GetOriginDataWithType(FriendMgr.DlgType_BlackListPanel)
  }
  FriendMgr:ReportFriendStandData("FRIEND_BLACKLIST_CONTENT", "-", "view", reportData)
end

function Friend_Isblack(src_uin, des_uin)
  Log("src_uin:" .. src_uin .. ",des_uin:" .. des_uin)
  local l_uin = AccountManager:getUin()
  local t_blacklist = friendservice.blacklist
  if t_blacklist ~= nil and l_uin == src_uin then
    for k, v in pairs(t_blacklist) do
      if v.uin == des_uin and v.relation then
        return v.relation.is_black
      end
    end
  end
  return false
end

function FriendStatusRefrash_OnClick()
  if not string.find(this:GetName(), "MyFriendsEntry") then
    return
  end
  local id = this:GetParentFrame():GetClientID()
  if 0 < id then
    SelectFriendRefreshIndex = id
    FriendStatusRefresh(id)
  else
    return
  end
end

function FriendStatusRefresh(index)
  if not FriendMgr:CheckRefreshLimit() then
    return
  end
  local fridData = friendservice.myfriends[index]
  if isShouQPlatform() then
    fridData = GetFriendList()[index]
  end
  if fridData then
    FriendRefresh_ReqFriendRoomByUin(fridData.uin, index)
  end
  IsFriendStatusRefrash = true
end

function FriendRefresh_ReqFriendRoomByUin(uin, index)
  local url = CreateFriendRoomRequest("/server/room"):addparam("cmd", "query_friend_room"):addparam("des_uin", uin):addparam("src_uin", AccountManager:getUin()):finish()
  ShowLoadLoopFrame(true, "file:friend -- func:FriendRefresh_ReqFriendRoomByUin")
  ns_http.func.rpc_string_raw(url, FriendRefresh_RsepFriendRoom, index)
end

function FriendRefresh_RsepFriendRoom(retstr, index)
  ShowLoadLoopFrame(false)
  local ret = JSON:decode(retstr)
  print("FriendRefresh_RsepFriendRoom", ret)
  local roomDesc
  local fridData = friendservice.myfriends[SelectFriendRefreshIndex]
  if not fridData then
    return
  end
  if ret and ret.result == 0 then
    local map_type = ret.map_type
    local owner_uin = ret.owner_uin
    ShowLoadLoopFrame(true, "file:friend -- func:FriendRefresh_RsepFriendRoom")
    if AccountManager:requestRoomListByUin(owner_uin) then
      ShowLoadLoopFrame(false)
    else
      ShowGameTips(GetS(146), 3)
    end
    return
  end
  IsFriendStatusRefrash = false
  SelectFriendRefreshIndex = 0
end

function ShowFriendStatusRefresh()
  local roomNum = AccountManager:getNumRoom()
  local fridUi = getglobal("MyFriendsEntry" .. SelectFriendRefreshIndex)
  if not fridUi then
    return
  end
  local textFrame = getglobal(fridUi:GetName() .. "BasicInfoStatus")
  if roomNum and 0 < roomNum then
    local roomDesc = AccountManager:getIthRoom(0)
    if roomDesc and SelectFriendRefreshIndex > 0 then
      local content = roomDesc.nplayers .. "/" .. roomDesc.maxplayers
      if textFrame then
        if roomDesc.connect_mode == 1 then
          getglobal(fridUi:GetName() .. "TrackBtn"):Hide()
          textFrame:SetText(GetS(4712))
        else
          getglobal(fridUi:GetName() .. "TrackBtn"):Show()
          textFrame:SetText(GetS(9318, roomDesc.roomname, content))
        end
        getglobal(fridUi:GetName() .. "BasicInfoGenderIcon"):SetGray(false)
        getglobal(fridUi:GetName() .. "BasicInfoHeadIcon"):SetGray(false)
        getglobal(fridUi:GetName() .. "BasicInfoHeadFrameNormal"):SetGray(false)
        getglobal(fridUi:GetName() .. "BasicInfoHeadFramePushedBG"):SetGray(false)
        getglobal(fridUi:GetName() .. "BasicInfoHeadBkg"):SetGray(false)
        getglobal(fridUi:GetName() .. "BasicInfoStatus"):SetTextColor(18, 162, 76)
        getglobal(fridUi:GetName() .. "BasicInfoUin"):SetTextColor(73, 70, 63)
        getglobal(fridUi:GetName() .. "BasicInfoBkg"):SetTextureTemplate("TemplateBigBkg6")
      end
    end
  end
end

function friend_getInGarden(fridData)
  local roomID
  if fridData and fridData.ingame_exdata then
    roomID = fridData.ingame_exdata.roomID
  end
  local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(fridData.uin)
  MiniLog("homeWorldId is", homeWorldId)
  MiniLog("roomID is", roomID)
  if tonumber(homeWorldId) == tonumber(roomID) then
    return true
  end
  return false
end

function ShowFriendStatus()
  local fridData = friendservice.myfriends[SelectFriendRefreshIndex]
  local code, ret = BuddyManager:query_friend_info(fridData.uin, true)
  if code == ErrorCode.OK then
    fridData = ParseFriendData(ret)
    AddOrUpdateMyFriend(fridData)
  end
  local fridUi = getglobal("MyFriendsEntry" .. SelectFriendRefreshIndex)
  if not fridUi then
    return
  end
  local textFrame = getglobal(fridUi:GetName() .. "BasicInfoStatus")
  getglobal(fridUi:GetName() .. "TrackBtn"):Hide()
  if fridData then
    if not fridData.is_online and fridData.uin ~= GetMiniCaptainUin() then
      textFrame:SetText(GetS(4716))
      NeedUpdateMyFriendList = true
      getglobal(fridUi:GetName() .. "BasicInfoGenderIcon"):SetGray(true)
      getglobal(fridUi:GetName() .. "BasicInfoHeadIcon"):SetGray(true)
      getglobal(fridUi:GetName() .. "BasicInfoHeadFrameNormal"):SetGray(true)
      getglobal(fridUi:GetName() .. "BasicInfoHeadFramePushedBG"):SetGray(true)
      getglobal(fridUi:GetName() .. "BasicInfoHeadBkg"):SetGray(true)
      getglobal(fridUi:GetName() .. "BasicInfoStatus"):SetTextColor(135, 132, 122)
      getglobal(fridUi:GetName() .. "BasicInfoUin"):SetTextColor(135, 132, 122)
      getglobal(fridUi:GetName() .. "BasicInfoBkg"):SetTextureTemplate("TemplateBigBkg12")
    else
      textFrame:SetText(GetS(9316))
      getglobal(fridUi:GetName() .. "BasicInfoGenderIcon"):SetGray(false)
      getglobal(fridUi:GetName() .. "BasicInfoHeadIcon"):SetGray(false)
      getglobal(fridUi:GetName() .. "BasicInfoHeadFrameNormal"):SetGray(false)
      getglobal(fridUi:GetName() .. "BasicInfoHeadFramePushedBG"):SetGray(false)
      getglobal(fridUi:GetName() .. "BasicInfoHeadBkg"):SetGray(false)
      getglobal(fridUi:GetName() .. "BasicInfoStatus"):SetTextColor(18, 162, 76)
      getglobal(fridUi:GetName() .. "BasicInfoUin"):SetTextColor(73, 70, 63)
      getglobal(fridUi:GetName() .. "BasicInfoBkg"):SetTextureTemplate("TemplateBigBkg6")
    end
  end
end

function FriendAndGroupRequestBtn_OnClick()
  local needClientType = FriendMgr.Add_Apply_Friends
  if string.find(this:GetName(), "Friend") then
    needClientType = FriendMgr.Add_Apply_Friends
  elseif string.find(this:GetName(), "Group") then
    needClientType = FriendMgr.Add_Apply_Groups
  end
  if needClientType ~= friendservice.clientType then
    friendservice.clientType = needClientType
    NeedUpdateAddingFriends = true
    FriendAndGroupRequestBtn_UpdateState()
    if friendservice.clientType == FriendMgr.Add_Apply_Friends then
      standReportEvent("3101", "FRIENDAPPLY_FRIEND", "page", "view")
    elseif friendservice.clientType == FriendMgr.Add_Apply_Groups then
      standReportEvent("3101", "FRIENDAPPLY_GROUP", "page", "view")
    end
  end
end

function FriendAndGroupRequestBtn_UpdateState()
  if friendservice.clientType == FriendMgr.Add_Apply_Friends then
    getglobal("ApplyAddFrameAutoGroup"):Hide()
    getglobal("ApplyAddFrameGroupAutoIntoSwitch"):Hide()
    getglobal("ApplyAddFrameFriendBtnChecked"):Show()
    getglobal("ApplyAddFrameGroupBtnChecked"):Hide()
    getglobal("ApplyAddFrameFriendBtnName"):SetTextColor(76, 76, 76)
    getglobal("ApplyAddFrameGroupBtnName"):SetTextColor(191, 228, 227)
  else
    getglobal("ApplyAddFrameAutoGroup"):Show()
    getglobal("ApplyAddFrameGroupAutoIntoSwitch"):Show()
    getglobal("ApplyAddFrameGroupBtnChecked"):Show()
    getglobal("ApplyAddFrameFriendBtnChecked"):Hide()
    getglobal("ApplyAddFrameFriendBtnName"):SetTextColor(191, 228, 227)
    getglobal("ApplyAddFrameGroupBtnName"):SetTextColor(76, 76, 76)
  end
  if friendservice.clientType == FriendMgr.Add_Apply_Groups then
    LogRedDot("\229\165\189\229\143\139-\229\143\150\230\182\136\231\187\132\231\148\179\232\175\183\231\186\162\231\130\185")
    NewRedDotMgr:CancelRedDot(NewRedDotConst.E_DataType.FriendGroupApply)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupApply)
  end
  if friendservice.clientType == FriendMgr.Add_Apply_Friends then
    LogRedDot("\229\165\189\229\143\139-\229\143\150\230\182\136\229\165\189\229\143\139\231\148\179\232\175\183\231\186\162\231\130\185")
    NewRedDotMgr:CancelRedDot(NewRedDotConst.E_DataType.FriendApply)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendApply)
  end
end

function GroupChat_OnUpdateList(extendData)
  if extendData then
    local data = CreateGroupChatServersMsg(1, extendData)
    print("GroupChat_OnUpdateList2", data)
    for i = 1, #friendservice.groupApply do
      local aData = friendservice.groupApply[i]
      if aData.GroupID == data.GroupID then
        table.remove(friendservice.groupApply, i)
        break
      end
    end
    table.insert(friendservice.groupApply, data)
    LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\229\143\151\233\130\128\232\175\183\229\138\160\229\133\165 uin=", data.Creator, ",group=", data.GroupName)
    NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.FriendGroupApply, data.GroupID)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupApply)
    friendservice.askingGroupRedFlag = true
    AddOrUpdateGroupMemberData(data.Invitor)
    AddOrUpdateGroupMemberData(data.Creator)
    print("GroupChat_OnUpdateList1", friendservice.groupApply)
  end
  NeedUpdateAddingFriends = true
  NeedUpdateMyFriendList = true
  NeedUpdateMyGroupList = true
end

function FriendCreateGroupChatBtn_OnClick()
  CreateGroupChatBtn_NoneGroup_OnClick()
end

function CreateGroupChatServersMsg(type, data)
  local msg = {}
  local msgType = {
    [1] = function()
      msg.Type = data.Type
      msg.GroupID = data.GroupID
      msg.Creator = data.GroupCreator
      msg.GroupName = data.GroupName
      msg.Invitor = data.Inviter
      msg.IconId = data.group_iconid or 1
      msg.IconType = data.group_icontype or 1
      msg.MemberNum = data.MemberNum or 1
      return msg
    end,
    [2] = function()
      msg.Type = "DissolveGroup"
      msg.GroupID = data.group_id
      msg.GroupCreator = data.creator
      msg.MemberNum = data.member_num
      msg.GroupName = data.group_name
      msg.KickUins = data.creator
      return msg
    end,
    [3] = function()
      msg.Type = "KickGroup"
      msg.GroupID = data.group_id
      msg.GroupCreator = data.creator
      msg.MemberNum = data.member_num
      msg.GroupName = data.group_name
      msg.KickUins = AccountManager:getUin()
      return msg
    end,
    [4] = function()
      msg.Type = "Invite"
      msg.GroupID = data.group_id
      msg.Creator = data.creator
      msg.GroupName = data.group_name
      msg.Invitor = data.invitor
      msg.IconId = data.group_iconid or 1
      msg.IconType = data.group_icontype or 1
      msg.MemberNum = data.MemberNum or 1
      return msg
    end
  }
  msg = msgType[type]()
  return msg
end

function ChatMessagesLoadFlag_OnLoad()
  this:setUpdateTime(0.05)
end

function ChatMessagesLoadFlag_OnUpdate()
  GroupChatMessagesLoadFlag_OnUpdate()
  SelfChatMessagesLoadFlag_OnUpdate()
end

function SelfChatMessagesLoadFlag_OnUpdate()
  if not ChatMsgFlagList then
    return
  end
  for k, val in pairs(ChatMsgFlagList) do
    for i, v in pairs(val) do
      if v then
        if k == ChattingFriendUin then
          ChatMessagesLoadFlagRotate(v.name)
        end
        if v.time_count == nil then
          v.time_count = 0
        end
        if v.time_count >= 10 then
          ChatMessageNotSend(v.data)
          if k == ChattingFriendUin and not getglobal("FriendChatFrameMainGroupChatList"):IsShown() then
            getglobal(v.name .. "NotSend"):Show()
            getglobal(v.name .. "LoadFlagImg"):Hide()
          else
            UpdateChatMsgNotSendRedList(k, true)
            UpdateRedTags()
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

function ChatMessagesLoadFlagRotate(name)
  if not name then
    return
  end
  local obj = getglobal(name .. "LoadFlagImg")
  getglobal(name .. "NotSend"):Hide()
  if not obj:IsShown() then
    obj:Show()
  end
  local angle = obj:GetAngle()
  angle = angle + 10
  if 360 < angle then
    angle = 0
  end
  obj:SetAngle(angle)
end

function ChatMessageNotSend(msg)
  if not ChatMsgNotSendList then
    return
  end
  if not msg.not_time then
    return
  end
  ChatMsgNotSendList[ChattingFriendUin .. msg.not_time] = msg
  SaveNotSendChatMessage(msg.des_uin, msg)
end

function ChatMessageNotSendGet(id)
  if ChatMsgNotSendList and id then
    return ChatMsgNotSendList[id]
  end
  return nil
end

function ChatMessageNotSendDelete(id)
  if ChatMsgNotSendList and id then
    ChatMsgNotSendList[id] = nil
  end
end

function ChatMessageNotSend_OnClick()
  if getglobal("FriendChatFrameMainGroupChatList"):IsShown() then
    GroupChatMessageNotSend_OnClick()
  else
    SelfChatMessageNotSend_OnClick()
  end
end

function SelfChatMessageNotSend_OnClick()
  local parentFrame = this:GetParentFrame()
  local index = parentFrame:GetClientID()
  local msglist = friendservice.chatMessages[ChattingFriendUin]
  msglist = msglist or {}
  local firstMsgIndex = math.max(#msglist - MaxMessages + 1, 1)
  local msgData = deep_copy_table(msglist[firstMsgIndex + index - 1])
  local msgUi = getglobal("ChatMessagesMsg" .. index)
  local szUiMsgFrameName = msgUi:GetName()
  if msgData == nil or next(msgData) == nil then
    return
  end
  ChatMessageNotSendDelete(ChattingFriendUin .. msgData.not_time)
  getglobal(szUiMsgFrameName .. "NotSend"):Hide()
  table.remove(msglist, firstMsgIndex + index - 1)
  ReqSendChatMessage(msgData.src_uin, msgData.des_uin, msgData.text, msgData.show_type)
end

function UpdateChatMsgNotSendRedList(uin, bool)
  if not ChatMsgNotSendRedList or not uin then
    return
  end
  ChatMsgNotSendRedList[uin] = bool
end

function MyQQFriendListSorter(src_uin, des_uin)
  local src = GetQQFriendDataByUin(src_uin)
  local des = GetQQFriendDataByUin(des_uin)
  if not src or not des then
    return false
  end
  if src.is_online and not des.is_online then
    return true
  end
  if not src.is_online and des.is_online then
    return false
  end
  if src.is_ingame and not des.is_ingame then
    return false
  end
  if not src.is_ingame and des.is_ingame then
    return true
  end
  local src_water, des_water
  local waterNum = AccountManager:getWater(src.uin)
  local wormsNum = AccountManager:getWorms(src.uin)
  if (AccountManager:can_water(src.uin) or AccountManager:can_bug(src.uin)) and (waterNum ~= 0 or wormsNum ~= 0) then
    src_water = true
  end
  waterNum = AccountManager:getWater(des.uin)
  wormsNum = AccountManager:getWorms(des.uin)
  if (AccountManager:can_water(des.uin) or AccountManager:can_bug(des.uin)) and (0 < waterNum or 0 < wormsNum) then
    des_water = true
  end
  if src_water and not des_water then
    return true
  end
  if not src_water and des_water then
    return false
  end
  if (src.last_chat or 0) > (des.last_chat or 0) then
    return true
  end
  if (src.last_chat or 0) < (des.last_chat or 0) then
    return false
  end
  return (src.name or "") > (des.name or "")
end

function UpdateMyQQFriendList(sort)
  NeedUpdateMyFriendList = false
  if sort then
    tableQsort(friendservice.myQQfriendUins, MyQQFriendListSorter)
  end
  local dlgType = FriendMgr.DlgType_MyQQFriends
  FriendMgr:SetDataWithType(dlgType, FriendMgr:GetOriginDataWithType(dlgType))
  FriendMgr:RefreshListView(dlgType)
  local count = #FriendMgr:GetDataWithType(dlgType)
  FriendMgr:RefreshListEmptyView(dlgType, count <= 0)
  UpdateQQFriendRedTags()
end

function IsShowQQFriendView()
  if FriendFrame_CurTabIndex == 7 then
    return true
  end
  return false
end

function MyFriendEntryTemplateWateringBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  local fridData, _ = FriendMgr:GetDataWithID(FriendMgr.DlgType_MyFriends, FriendMgr:GetItemStringID(parentFrame))
  if fridData and fridData.uin then
    HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
    FriendChestBtnTemplate_OnClick(tonumber(fridData.uin))
  end
end

local QQFriendDropDownRefreshSpace = 0

function MyQQFriendDropDownRefresh()
  local friendList = getglobal("MyQQFriendsEntry")
  local friendListHeight = friendList:GetHeight()
  local friendPlaneHeight = getglobal("MyQQFriendsPlane"):GetHeight()
  local curOffsetY = friendList:getCurOffsetY()
  local curQQFriendNum = GetCurQQFriendNum()
  local curQQFriendMaxNum = GetQQFriendMaxNum()
  local curTime = os.time()
  local spaceTime = curTime - QQFriendDropDownRefreshSpace
  if curQQFriendNum < curQQFriendMaxNum and 20 < spaceTime and -curOffsetY > (friendPlaneHeight - friendListHeight) / 3 then
    QQFriendDropDownRefreshSpace = os.time()
    ReqMyQQFriendList({callback = UpdateMyQQFriendList})
  end
end

function UpdateQQFriendRedTags()
  print("UpdateQQFriendRedTags")
  local needSave = false
  for i = 1, MaxFriends do
    if HasUIFrame("MyQQFriendsEntry" .. i) == false then
      break
    end
    local fridUi = getglobal("MyQQFriendsEntry" .. i)
    local frienduin = tonumber(fridUi:GetClientString())
    local fridNum = GetCurQQFriendNum()
    if i <= fridNum and frienduin and 0 < frienduin then
      SetIgnoreStateUnreadUin(frienduin)
      if getglobal("FriendFrame"):IsShown() and IsShowQQFriendView() and ChattingFriendUin == frienduin and SetChatMessageReaded(frienduin, true) then
        needSave = true
      end
      if friendservice.myfriendsUnreadUinSet[frienduin] then
        if getglobal("MyQQFriendsEntry" .. i .. "ChatBtn"):IsShown() then
          getglobal("MyQQFriendsEntry" .. i .. "ChatBtnRedTag"):Show()
        end
        if getglobal("FriendChatFrame"):IsShown() then
          getglobal("FriendChatFrameMainListItem" .. i .. "BasicInfoRedTag"):Show()
        end
      else
        local idx = i
        if getglobal("MyQQFriendsEntry" .. idx .. "ChatBtnRedTag"):IsShown() then
          getglobal("MyQQFriendsEntry" .. idx .. "ChatBtnRedTag"):Hide()
        end
        if getglobal("MyQQFriendsEntry" .. idx .. "BasicInfoRedTag"):IsShown() then
          getglobal("MyQQFriendsEntry" .. idx .. "BasicInfoRedTag"):Hide()
        end
        if ChatMsgNotSendRedList[frienduin] then
          if getglobal("FriendChatFrame"):IsShown() then
            getglobal("FriendChatFrameMainListItem" .. i .. "BasicInfoRedTag"):Show()
          end
        elseif getglobal("FriendChatFrame"):IsShown() then
          getglobal("FriendChatFrameMainListItem" .. i .. "BasicInfoRedTag"):Hide()
        end
      end
    elseif getglobal("MyQQFriendsEntry" .. i .. "ChatBtnRedTag"):IsShown() then
      getglobal("MyQQFriendsEntry" .. i .. "ChatBtnRedTag"):Hide()
    end
  end
  if needSave then
    friendservice.save()
  end
end

function CanShowAskAddFriendFrame()
  local noshowDate = getkv("noShowAddFriendFrameDate")
  if noshowDate then
    local secondOfToday = os.time({
      day = noshowDate.day,
      month = noshowDate.month,
      year = noshowDate.year,
      hour = 23,
      min = 59,
      sec = 59
    })
    print("merci CanShowAskAddFriendFrame ", AccountManager:getSvrTime(), secondOfToday, noshowDate)
    if secondOfToday < AccountManager:getSvrTime() then
      return true
    else
      return false
    end
  end
  return false
end

function AddAskAddFriendPop(data)
  if ClientCurGame and ClientCurGame:isInGame() then
    table.insert(friendservice.popMsg, data)
  end
end

function RemoveAskAddFriendPop()
  if ClientCurGame and ClientCurGame:isInGame() and #friendservice.popMsg > 0 then
    friendservice.showAskAddFriend = false
    table.remove(friendservice.popMsg, 1)
  end
end

function AddApplyfriendMsg(_data)
  if g_CommonInviteData.applyFriend_notNotify_startTime > 0 and getServerTime() - g_CommonInviteData.applyFriend_notNotify_startTime < 300 then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() and (GetGameSetData_IgnoreFriendAdd() ~= 2 or g_VersionCfg_IgnoreFriendAdd(G_GetFromMapid())) then
    table.insert(g_CommonInviteData.msg, {
      type = "Applyfriend",
      data = _data,
      current_mapid = G_GetFromMapid()
    })
    if not GetInst("MiniUIManager"):IsShown("common_invite") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):OpenUI("common_invite", "miniui/miniworld/common_invite", "common_inviteAutoGen")
    end
  end
end

function GetScanQRCodeSwitch()
  if ns_version and ns_version.scan_qr_code then
    return check_apiid_ver_conditions(ns_version.scan_qr_code.add_friends)
  end
  return false
end

function SearchFriendFrame_OnShow()
  FriendMgr:ReportFriendStandData("FRIEND_ADDFRIENDS_CONTENT", "-", "view")
  Friend_SetBoxDealMsg(false)
  local dlgType = FriendMgr.DlgType_SearchFriendFrame
  local searcFrameName = dlgType
  if GetClientInfo():isPC() or not GetScanQRCodeSwitch() then
    getglobal(searcFrameName .. "QRCodeScannerBtn"):Hide()
    getglobal(searcFrameName .. "QRCodeBtn"):SetPoint("top", searcFrameName .. "SearchBkg", "bottom", 0, 19)
  else
    getglobal(searcFrameName .. "QRCodeScannerBtn"):Show()
    getglobal(searcFrameName .. "QRCodeBtn"):SetPoint("top", searcFrameName .. "SearchBkg", "bottom", -125, 19)
  end
  FriendMgr:StartPullRecommendData(dlgType)
end

function SearchFriendFrame_OnHide()
  Friend_SetBoxDealMsg(true)
  getglobal("SearchFriendFrameSearchEdit"):SetText("")
  local dlgType = FriendMgr.DlgType_SearchFriendFrame
  FriendMgr:SetDataWithType(dlgType, {})
  FriendMgr:SetUinsPage({})
  FriendMgr:RefreshListView(dlgType)
  FriendMgr:RefreshListEmptyView(dlgType, false)
  FriendMgr:SetSearchCenterTitleVisible(false)
end

function _G.__routefriends__(msgid, uinlist, joinable, roomid)
  threadpool:work(function()
    local msg = "__routefriends__:" .. msgid .. ", uinlist:" .. uinlist .. ", joinable:" .. joinable .. ", roomid:" .. roomid
    print("print:" .. msg)
    BuddyManager:routefriends(msgid, uinlist, joinable, roomid)
    print("after call __routefriends__")
  end)
end

function MakeReSendChatMsgContent(msgData)
  local content = msgData.text
  if msgData.interCode then
    local param = {
      content = msgData.text,
      extend_data = msgData.interCode
    }
    content = JSON:encode(param)
  elseif msgData.extend_data then
    local url_decode_jsonStr = url_decode(msgData.extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local t_extend = JSON:decode(base64_decode_jsonStr)
    if t_extend and t_extend.interCode then
      local param = {
        content = msgData.text,
        extend_data = t_extend.interCode
      }
      content = JSON:encode(param)
    end
  end
  return content
end

function removeFriendRedDotListeners()
  if FriendRedDotListeners then
    LogRedDot("\229\165\189\229\143\139-\229\143\150\230\182\136\231\186\162\231\130\185\231\155\145\229\144\172")
    for dataType, key in pairs(FriendRedDotListeners) do
      NewRedDotMgr:UnRegRedDotRefresh(dataType, key)
      FriendRedDotListeners[dataType] = nil
    end
  end
end

function addFriendRedDotListeners()
  removeFriendRedDotListeners()
  LogRedDot("\229\165\189\229\143\139-\230\183\187\229\138\160\231\186\162\231\130\185\231\155\145\229\144\172")
  if FriendRedDotListeners then
    for dataType, key in pairs(FriendRedDotListeners) do
      NewRedDotMgr:UnRegRedDotRefresh(dataType, key)
      FriendRedDotListeners[dataType] = nil
    end
  end
  FriendRedDotListeners = {}
  FriendRedDotListeners[NewRedDotConst.E_DataType.FriendApply] = NewRedDotMgr:RegRedDotRefresh(NewRedDotConst.E_DataType.FriendApply, onUpdateRedDotApply)
  FriendRedDotListeners[NewRedDotConst.E_DataType.FriendGroupApply] = NewRedDotMgr:RegRedDotRefresh(NewRedDotConst.E_DataType.FriendGroupApply, onUpdateRedDotApply)
  if FriendMergeRedDotListeners then
    for dataType, key in pairs(FriendMergeRedDotListeners) do
      NewRedDotMgr:UnRegMergeRedDotRefresh(dataType, key)
      FriendMergeRedDotListeners[dataType] = nil
    end
  end
  local keyMyFriend = NewRedDotMgr:RegMergeRedDotRefresh(NewRedDotConst.E_MergeDataType.FriendMyFriend, onUpdateRedDotTab)
  FriendMergeRedDotListeners[NewRedDotConst.E_MergeDataType.FriendMyFriend] = keyMyFriend
  local keyMyGroup = NewRedDotMgr:RegMergeRedDotRefresh(NewRedDotConst.E_MergeDataType.FriendMyGroup, onUpdateRedDotTab)
  FriendMergeRedDotListeners[NewRedDotConst.E_MergeDataType.FriendMyGroup] = keyMyGroup
end

function gResetFriendFirstShow()
  print("\233\135\141\231\189\174\233\166\150\230\172\161\230\137\147\229\188\128\229\165\189\229\143\139UI\230\160\135\232\174\176\228\189\141", gDebugTraceback())
  FriendFrame_FirstShow = true
end

function FriendFrame_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(true)
  end
  ListSortVip(friendservice.followingPlayers or {})
  ListSortVip(friendservice.fansPlayers or {})
  ListSortVip(recentPlaymate.playersData or {})
  FriendMgr:ReportFriendStandData("FRIEND_TOP", "-", "view")
  ReportEventToAppsFlyer("31", "FRIEND_TOP", "-", "view")
  local standby1 = 0
  if GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eAnyRedPoint) then
    standby1 = 1
  end
  standReportEvent("31", "FRIEND_FRIEND_CONTENT", "Page", "view", {
    standby1 = standby1,
    standby2 = #GetFriendList() - 1
  })
  if not isAbroadEvn() then
    standReportEvent("31", "FRIEND_TOP", "page", "view")
  end
  MapDownloadReportMgr:SetFrameName(ReportDefine.frameDefine.FriendFrame)
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("FriendFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  HideMiniLobby()
  if FriendFrame_FirstShow then
    FriendFrame_FirstShow = false
    addFriendRedDotListeners()
    if friendservice.is_show_fujin then
      if not friendservice.is_show_fujin() then
        getglobal("FriendFrameTabsTab4"):Hide()
      end
    elseif GetClientInfo():isPC() or IsOverseasVer() then
      getglobal("FriendFrameTabsTab4"):Hide()
    end
    if friendservice.groupchat_switch then
      getglobal("FriendFrameTabsTab2"):Show()
    else
      getglobal("FriendFrameTabsTab2"):Hide()
    end
    if isIOSShouQ() and iOSShouQConfig(2, false) or isAndroidShouQ() then
      threadpool:work(function()
        ReqMyQQFriendList({callback = UpdateMyQQFriendList})
      end)
      getglobal("FriendFrameTabsTab7"):Show()
      InitFriendListLayout("MyQQFriends")
      Homechest_WaterCtrl:Init()
    else
      getglobal("FriendFrameTabsTab7"):Hide()
    end
    local tabs = {
      "FriendFrameTabsTab1",
      "FriendFrameTabsTab7",
      "FriendFrameTabsTab2",
      "FriendFrameTabsTab3",
      "FriendFrameTabsTab4",
      "FriendFrameTabsTab5",
      "FriendFrameTabsTab6"
    }
    if iOSShouQConfig(2, true) then
      tabs = {
        "FriendFrameTabsTab7",
        "FriendFrameTabsTab1",
        "FriendFrameTabsTab2",
        "FriendFrameTabsTab3",
        "FriendFrameTabsTab4",
        "FriendFrameTabsTab5",
        "FriendFrameTabsTab6"
      }
    end
    local firstTab = getglobal(tabs[1])
    firstTab:SetPoint("topleft", "FriendFrameTabs", "topleft", 0, 55)
    DoLayout_ListV(tabs, 5)
    local tipsText = getglobal("FriendChatFrameMainChatTipsTxt")
    tipsText:SetPoint("left", "FriendChatFrameMainChatTipsBtn", "left", 45, 2)
    if IsOverseasVer() or isAbroadEvn() then
      tipsText:SetText(GetS(4718) .. "#r#n" .. GetS(31051), 73, 70, 63)
    else
      tipsText:SetText(GetS(4718) .. "#r#n" .. GetS(100704), 73, 70, 63)
    end
    if not friendservice.test then
      getglobal("FriendFrameTabsTab2Lock"):Show()
      getglobal("FriendFrameTabsTab3Lock"):Show()
      getglobal("FriendFrameTabsTab4Lock"):Show()
    end
    InitEmojis("ChatEmojiFrameEmojiBtn")
    FriendInitTabs()
    if isIOSShouQ() and iOSShouQConfig(2, false) or isAndroidShouQ() then
      FriendSwitchTabs(7)
    else
      FriendSwitchTabs(1)
    end
  end
  if not friendservice.myfriendsPulled then
    ReqMyFriendList(true)
  end
  FriendMgr:InitTestData()
  Log("LLDO:Sort:FriendList:begin:")
  UpdateMyFriendList(true)
  Log("LLDO:Sort:FriendList:end:")
  if isShouQPlatform() and IsShowQQFriendView() then
    UpdateMyQQFriendList(true)
  end
  UpdateQQAuthorizeBtnState()
  if not ClientCurGame:isInGame() then
    FriendChat_LoginRoomServer(false)
  end
  ReqPlayerDatas(recentPlaymate.playerUins, respGetPlaymate, recentPlaymate.playerUins, {usecache = false})
  friendservice.friendBubbleDisplayFlag = friendservice.friendBubbleDisplayFlag or {
    false,
    false,
    false
  }
  friendservice.friendBubbleDisplayFlag[1] = false
  friendservice.friendBubbleDisplayFlag[2] = false
  RemoveTipsForFriendBubble()
  RemoveTipsForOldFriendBubble()
  UpdateRedTags()
  if FriendFrame_CurTabIndex == 1 and not getglobal(FriendMgr.DlgType_MyFriends):IsShown() then
    getglobal(FriendMgr.DlgType_MyFriends):Show()
  end
  MyFriendsRefreshUpdate()
  onUpdateRedDotApply()
  onUpdateRedDotAllTab()
end

local function onRespLanguageTranslate(rsp, userdata)
  local print = print
  local translation
  local target = userdata.target
  local langId = userdata.langId
  local callback = userdata.callback
  local result = JSON:decode(rsp)
  if not result then
    local errMsg = GetS(30195) .. "(friendSystemError:0)"
    print(errMsg)
    ShowGameTipsWithoutFilter(errMsg, 3)
  elseif result.code == ErrorCode.OK then
    local targetData = result.data and result.data[target]
    if targetData then
      translation = targetData.ctx
    end
  else
    translation = userdata.sourceText
  end
  if callback then
    callback(translation, langId)
  end
end

function gFunc_ReqLanguageTranslate(strText, callback, targetLanguageId)
  if not callback then
    return
  end
  local url = url_addParams("s2_" .. g_http_root_map .. "/miniw/chat_translation/?act=chat_translate")
  local header = "Content-Type: application/json;charset=utf-8"
  local langId = tonumber(targetLanguageId) or get_game_lang()
  local target = tostring(langId)
  local strPreTranslate = gFunc_str_pre_translate(strText)
  local postdata = {target = target, txt = strPreTranslate}
  local userdata = {
    sourceText = strText,
    target = target,
    langId = langId,
    callback = callback
  }
  ns_http.func.rpc_do_http_post2(url, onRespLanguageTranslate, userdata, JSON:encode(postdata), header)
end

function gFunc_Language_Translate(strText, targetLanguageId)
  local seq = gen_gid()
  local timeout = 10
  strText = strText:gsub("^%s*(.-)%s*$", "%1") or ""
  gFunc_ReqLanguageTranslate(strText, function(...)
    threadpool:notify(seq, ErrorCode.OK, ...)
  end, targetLanguageId)
  local code, str, langId = threadpool:wait(seq, timeout)
  if code == ErrorCode.OK then
    return str, langId
  else
    return nil
  end
end

function PlaymateAdd_OnClick()
  statisticsGameEvent(6004)
  local id = FriendMgr:GetItemClientUserDataID(this:GetParentFrame())
  local playmateData = recentPlaymate.playerUins[id]
  if playmateData then
    ReqAddFriend(playmateData, function()
      standReportEvent("31", "FRIEND_RECENTLY_CONTENT", "FriendApply", "friend_add", {
        object_uin = playmateData,
        cid = G_GetFromMapid(),
        game_session_id = get_game_session_id() or "nil",
        standby1 = 1
      })
    end)
  end
  FriendMgr:ReportFriendStandData("FRIEND_RECENTLY_CONTENT", "ADDfriend", "click", {standby3 = playmateData})
end

function RecentPlaymate_SwitchIn()
  local reportData = {
    standby1 = #FriendMgr:GetOriginDataWithType(FriendMgr.DlgType_RecentPlaymate)
  }
  FriendMgr:ReportFriendStandData("FRIEND_RECENTLY_CONTENT", "-", "view", reportData)
  local allUins = recentPlaymate.playerUins
  local num = #allUins
  local allPlayerData = recentPlaymate.playersData
  local allNum = 0
  for i, v in pairs(allPlayerData) do
    allNum = allNum + 1
  end
  if num > allNum then
    ReqPlayerDatas(allUins, respGetPlaymate, allUins, {usecache = false})
    return
  end
  local dlgType = FriendMgr.DlgType_RecentPlaymate
  FriendMgr:SetDataWithType(dlgType, FriendMgr:GetOriginDataWithType(dlgType))
  FriendMgr:RefreshListView(dlgType)
  local count = #FriendMgr:GetDataWithType(dlgType)
  FriendMgr:RefreshListEmptyView(dlgType, count <= 0)
end

function ChatMsgInviteJoinRoomJoinBtn_OnClick()
  local uin = this:GetClientUserData(0)
  local roomVer = this:GetClientUserData(1)
  local room_id = this:GetClientUserData(2)
  local pw = this:GetClientString()
  local guestInCollaborationMode = this:GetClientUserData(3)
  local msgTime = this:GetClientUserData(4) or 0
  local worldID = this:GetClientUserDataLL(0) or 1
  GetInst("ReportPathMgr"):SetInviteUin(uin)
  print("kekeke ChatMsgInviteJoinRoomJoinBtn_OnClick", uin, pw, roomVer, guestInCollaborationMode, worldID)
  local myVer = math.floor(GetClientInfo():clientVersion() / 256)
  local roomVer = math.floor(roomVer / 256)
  if uin == AccountManager:getUin() then
    return
  end
  local frindData = GetFriendDataByUin(uin)
  local eventTb = {
    standby1 = tostring(CurrentTabIndex or 1),
    standby2 = tostring(uin == AccountManager:getUin() and "1" or "2")
  }
  GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eJoinByFriend, {
    sID = 31,
    cID = "FRIEND_CHAT_CONTENT",
    oID = "room_invite_receive",
    event = "click",
    uin = uin,
    cloudServerZone = GetCloudServerZone()
  })
  InsertStandReportGameJoinParamArg({
    sceneid = 31,
    cardid = "FRIEND_CHAT_CONTENT",
    compid = "room_invite_receive"
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("31", "FRIEND_CHAT_CONTENT", "room_invite_receive")
  if setReportParamsCache then
    setReportParamsCache("31", "FRIEND_CHAT_CONTENT", "room_invite_receive", g_stat_game_src.friend_chat_to_join)
  end
  local eventTb = {
    standby1 = tostring(CurrentTabIndex or 1),
    standby2 = tostring(uin == AccountManager:getUin() and "1" or "2")
  }
  if not isAbroadEvn() then
    FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "ChatMessage", "click", eventTb)
  end
  if myVer ~= roomVer then
    if myVer < roomVer then
      ShowUploadVersionMsg()
    end
    ShowGameTips(GetS(572), 3)
    tryReport_JoinByInvite_fail({errorCode = 572})
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    tryReport_JoinByInvite_fail({errorCode = 1204})
    return
  end
  local checker_uin = AccountManager:getUin()
  if IsUserOuterChecker(checker_uin) and not DeveloperAdCheckerUser(checker_uin) then
    ShowGameTips(GetS(100300), 3)
    tryReport_JoinByInvite_fail({errorCode = 100300})
    return
  end
  local rtb = {
    sceneid = "31",
    cardid = "FRIEND_CHAT_CONTENT",
    compid = "",
    cid = worldID
  }
  if room_id == -2 then
    RentPermitCtrl:EnterInviteRoom(uin, room_id, pw, roomVer, rtb)
    return
  end
  if guestInCollaborationMode == 1 then
    local curTime = AccountManager:getSvrTime()
    if 60 < curTime - msgTime then
      ShowGameTips("\232\175\165\233\130\128\232\175\183\230\182\136\230\129\175\229\183\178\232\191\135\230\156\159", 3)
      return
    end
    local addTime = GetAddFriendTime(uin)
    if not IsMyFriend(uin) or not addTime then
      MessageBox(4, GetS(25822))
      tryReport_JoinByInvite_fail({errorCode = 25822})
      return
    end
    local day = 7
    if ns_version and ns_version.mapRoomInviteFriend and ns_version.mapRoomInviteFriend.day then
      day = ns_version.mapRoomInviteFriend.day
    end
    local timeDay = math.floor((curTime - addTime) / 86400)
    if timeDay < 1 then
      timeDay = 1
    end
    if day > timeDay then
      local msg = GetS(25827, day, timeDay)
      MessageBox(4, msg)
      tryReport_JoinByInvite_fail({errorCode = 25827})
      return
    end
  end
  ShowLoadLoopFrame3(true, "file:friend -- func:ChatMsgInviteJoinRoomJoinBtn_OnClick")
  ShowGameTips(GetS(1205), 3)
  local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(uin)
  GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eCid, homeWorldId)
  if homeWorldId == worldID then
    EnterFriendHomeMap(uin, pw)
  else
    t_autojump_service.play_together.anchorUin = uin
    t_autojump_service.play_together.password = pw
    t_autojump_service.play_together.type = "inviteroom"
    t_autojump_service.play_together.worldId = worldID
    t_autojump_service.play_together.GuestInCollaborationModeArr[worldID] = guestInCollaborationMode == 1
    t_autojump_service.play_together.LoginRoomServer()
  end
end

function UpdateChatMessages(scollToBottom)
  local getglobal = getglobal
  Log("UpdateChatMessages:")
  if not getglobal("FriendChatFrameMain"):IsShown() then
    return
  end
  local fridData = GetFriendDataByUin(ChattingFriendUin)
  local y = 0
  local msglist = friendservice.chatMessages[ChattingFriendUin]
  msglist = msglist or {}
  local firstMsgIndex = math.max(#msglist - MaxMessages + 1, 1)
  g_FriendShareMaps = {}
  if GetInst("UIManager"):GetCtrl("ShopMounts") then
    GetInst("UIManager"):GetCtrl("ShopMounts"):LoadRideHorseIdList()
  end
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  for i = 1, MaxMessages do
    local msgUi = getglobal("ChatMessagesMsg" .. i)
    local msgIndex = firstMsgIndex + i - 1
    if msgIndex <= #msglist then
      local msgData = msglist[msgIndex]
      msgUi:Show()
      local szUiMsgFrameName = msgUi:GetName()
      if msgData.isSystemMsg then
        getglobal(szUiMsgFrameName .. "Bkg"):Hide()
        getglobal(szUiMsgFrameName .. "HeadBkg"):Hide()
        getglobal(szUiMsgFrameName .. "HeadIcon"):Hide()
        getglobal(szUiMsgFrameName .. "HeadNormal"):Hide()
        getglobal(szUiMsgFrameName .. "HeadPushedBG"):Hide()
        getglobal(szUiMsgFrameName .. "DateTime"):Hide()
        getglobal(szUiMsgFrameName .. "TranslateSrc"):Hide()
        getglobal(szUiMsgFrameName .. "RoleNameLeft"):Hide()
        getglobal(szUiMsgFrameName .. "RoleNameRight"):Hide()
        getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
        getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
        getglobal(szUiMsgFrameName .. "ArrowLeftForGroupChat"):Hide()
        getglobal(szUiMsgFrameName .. "ArrowRightForGroupChat"):Hide()
        getglobal(szUiMsgFrameName .. "ShareMapFrame"):Hide()
        getglobal(szUiMsgFrameName .. "Text"):Hide()
        getglobal(szUiMsgFrameName .. "SysText"):Hide()
        getglobal(szUiMsgFrameName .. "MessageFunction"):Hide()
        getglobal(szUiMsgFrameName .. "HeadBtn"):Hide()
        getglobal(szUiMsgFrameName .. "LoadFlag"):Hide()
        getglobal(szUiMsgFrameName .. "NotSend"):Hide()
        getglobal(szUiMsgFrameName .. "URLFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareAchieveFrame"):Hide()
        getglobal(szUiMsgFrameName .. "InviteJoinRoom"):Hide()
        getglobal(szUiMsgFrameName .. "InviteJoinTeam"):Hide()
        getglobal(szUiMsgFrameName .. "InviteJoinDouluoTeam"):Hide()
        getglobal(szUiMsgFrameName .. "CheckBtn"):Hide()
        getglobal(szUiMsgFrameName .. "TranslateBkg"):Hide()
        getglobal(szUiMsgFrameName .. "TranslateText"):Hide()
        getglobal(szUiMsgFrameName .. "Bkg"):SetPoint("topleft", szUiMsgFrameName, "topleft", 185, 50)
        local textHeight = 0
        do
          local uiSysMsgText = getglobal(szUiMsgFrameName .. "SysText")
          uiSysMsgText:Show()
          if msgData.isAntiFraud then
            uiSysMsgText:SetText(msgData.text or "", 181, 181, 181)
          else
            uiSysMsgText:SetText(ReplaceFilterString(msgData.text or ""), 181, 181, 181)
          end
          local sysTextHeight = uiSysMsgText:GetTotalHeight() == 0 and 26 or uiSysMsgText:GetTotalHeight()
          if 0 < screenScaleY then
            sysTextHeight = sysTextHeight / screenScaleY
          end
          uiSysMsgText:SetSize(367, sysTextHeight)
          textHeight = textHeight + sysTextHeight
        end
        msgUi:SetPoint("top", "ChatMessagesPlane", "top", 0, y)
        msgUi:SetSize(762, textHeight + 76)
        y = y + math.max(textHeight + 76, 106)
      else
        local bkg = getglobal(szUiMsgFrameName .. "Bkg")
        local uiMsgText = getglobal(szUiMsgFrameName .. "Text")
        local datetime = getglobal(szUiMsgFrameName .. "DateTime")
        local checkBtn = getglobal(szUiMsgFrameName .. "CheckBtn")
        checkBtn:Hide()
        local time_str = TimerApi.getLocalTime("%Y-%m-%d      %H:%M:%S", msgData.time or 0)
        datetime:SetText(time_str)
        getglobal(szUiMsgFrameName .. "SysText"):Hide()
        getglobal(szUiMsgFrameName .. "HeadIcon"):Show()
        getglobal(szUiMsgFrameName .. "HeadBkg"):Show()
        getglobal(szUiMsgFrameName .. "HeadIcon"):Show()
        getglobal(szUiMsgFrameName .. "HeadNormal"):Show()
        getglobal(szUiMsgFrameName .. "HeadPushedBG"):Show()
        bkg:Show()
        uiMsgText:Show()
        datetime:Show()
        getglobal(szUiMsgFrameName .. "RoleNameLeft"):Hide()
        getglobal(szUiMsgFrameName .. "RoleNameRight"):Hide()
        uiMsgText:SetPoint("top", szUiMsgFrameName .. "Bkg", "top", 0, 45)
        getglobal(szUiMsgFrameName .. "ArrowLeftForGroupChat"):Hide()
        getglobal(szUiMsgFrameName .. "ArrowRightForGroupChat"):Hide()
        local isCaptain = msgData.uin == GetMiniCaptainUin()
        local showMsg = isCaptain and msgData.text or ReplaceFilterString(msgData.text) or ""
        local translateSrcUI = getglobal(szUiMsgFrameName .. "TranslateSrc")
        translateSrcUI:Hide()
        local translateBkg = getglobal(szUiMsgFrameName .. "TranslateBkg")
        translateBkg:Hide()
        local translateText = getglobal(szUiMsgFrameName .. "TranslateText")
        translateText:Hide()
        local translateTotalHeight = 0
        if isAbroadEvn() then
          uiMsgText:SetText(showMsg, 61, 69, 70)
          if if_open_translate_friend_chat() then
            local currentLangId = get_game_lang()
            local currentTranslate = msgData.translate and msgData.translate[currentLangId]
            if currentTranslate and msgData.translate[currentLangId].isShow then
              local showMsgTranslate = msgData.translate[currentLangId].translatedText
              translateText:SetText(showMsgTranslate or "", 61, 69, 70)
              translateText:Show()
              translateBkg:Show()
              local translateTextHeight = translateText:GetTotalHeight()
              translateTextHeight = translateTextHeight == 0 and 26 or translateTextHeight
              if 0 < screenScaleY then
                translateTextHeight = translateTextHeight / screenScaleY
              end
              local translateBkgHeight = translateTextHeight + 20
              translateTotalHeight = translateBkgHeight + 20
              translateText:SetSize(367, translateTextHeight)
              translateBkg:SetSize(390, translateBkgHeight)
            end
          end
        elseif if_open_translate_friend_chat() then
          if msgData.translate and next(msgData.translate) ~= nil then
            if msgData.translate[1].isShow then
              local showMsgTranslate = msgData.translate[1].translatedText
              showMsgTranslate = isCaptain and showMsgTranslate or ReplaceFilterString(showMsgTranslate)
              uiMsgText:SetText(showMsgTranslate or "", 61, 69, 70)
              translateSrcUI:SetText(TranslateLanguageSource(msgData.translate[1].sourceLanguage))
              translateSrcUI:Show()
            else
              uiMsgText:SetText(showMsg, 61, 69, 70)
            end
          else
            uiMsgText:SetText(showMsg, 61, 69, 70)
          end
        else
          uiMsgText:SetText(showMsg, 61, 69, 70)
        end
        if ChatMsgFlagList[ChattingFriendUin] == nil then
          ChatMsgFlagList[ChattingFriendUin] = {}
        end
        if msgData.is_success == false then
          if ChatMessageNotSendGet(ChattingFriendUin .. msgData.not_time) or msgData.not_send == true then
            getglobal(szUiMsgFrameName .. "LoadFlagImg"):Hide()
            getglobal(szUiMsgFrameName .. "NotSend"):Show()
            ChatMsgFlagList[ChattingFriendUin][szUiMsgFrameName] = nil
          else
            getglobal(szUiMsgFrameName .. "LoadFlagImg"):Show()
            getglobal(szUiMsgFrameName .. "NotSend"):Hide()
            ChatMsgFlagList[ChattingFriendUin][szUiMsgFrameName] = {name = szUiMsgFrameName, data = msgData}
          end
        else
          getglobal(szUiMsgFrameName .. "LoadFlagImg"):Hide()
          getglobal(szUiMsgFrameName .. "NotSend"):Hide()
          ChatMsgFlagList[ChattingFriendUin][szUiMsgFrameName] = nil
          if msgData.not_time then
            ChatMessageNotSendDelete(ChattingFriendUin .. msgData.not_time)
          end
        end
        local usingNewVersion = CheckMsgFromNewVersion(msgData)
        local extHeight = 0
        if usingNewVersion and msgData.uin ~= AccountManager:getUin() then
          checkBtn:Show()
          extHeight = 90
        end
        local textHeight = 0
        if 0 < screenScaleY then
          textHeight = uiMsgText:GetTotalHeight() / screenScaleY
        end
        if textHeight == 0 then
          textHeight = 26 / screenScaleY
        end
        textHeight = textHeight + extHeight
        uiMsgText:SetSize(367, textHeight)
        bkg:SetSize(390, textHeight + 57)
        msgUi:SetSize(762, textHeight + 76 + translateTotalHeight)
        msgUi:SetPoint("top", "ChatMessagesPlane", "top", 0, y)
        getglobal(szUiMsgFrameName .. "NotSend"):SetPoint("left", szUiMsgFrameName, "topleft", 215, (textHeight + 78) / 2)
        getglobal(szUiMsgFrameName .. "LoadFlagImg"):SetPoint("left", szUiMsgFrameName, "topleft", 215, (textHeight + 78) / 2)
        local headBkg = getglobal(szUiMsgFrameName .. "HeadBkg")
        if msgData.uin == AccountManager:getUin() then
          headBkg:SetPoint("topright", szUiMsgFrameName, "topright", -10, 10)
          getglobal(szUiMsgFrameName .. "ArrowLeft"):Hide()
          getglobal(szUiMsgFrameName .. "ArrowRight"):Show()
          bkg:SetPoint("topleft", szUiMsgFrameName, "topleft", 258, 10)
          HeadCtrl:CurrentHeadIcon(szUiMsgFrameName .. "HeadIcon")
          HeadFrameCtrl:CurrentHeadFrame(szUiMsgFrameName .. "HeadNormal")
          HeadFrameCtrl:CurrentHeadFrame(szUiMsgFrameName .. "HeadPushedBG")
        else
          headBkg:SetPoint("topleft", szUiMsgFrameName, "topleft", 10, 10)
          getglobal(szUiMsgFrameName .. "ArrowLeft"):Show()
          bkg:SetPoint("topleft", szUiMsgFrameName, "topleft", 120, 10)
          getglobal(szUiMsgFrameName .. "ArrowRight"):Hide()
          if fridData then
            if fridData.headurl and fridData.headurl ~= "" then
              HeadCtrl:SetPlayerHead(szUiMsgFrameName .. "HeadIcon", 1, fridData.headurl)
            else
              local head = GetFriendHeadIconIndex(fridData)
              HeadCtrl:SetPlayerHeadByUin(szUiMsgFrameName .. "HeadIcon", fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
            end
            HeadFrameCtrl:SetPlayerheadFrame(szUiMsgFrameName .. "Head", fridData.headframe)
          end
        end
        if msgData.uin == AccountManager:getUin() then
          getglobal(szUiMsgFrameName .. "ShareMapFrame"):SetPoint("topright", szUiMsgFrameName .. "HeadBkg", "topleft", -18, 0)
          getglobal(szUiMsgFrameName .. "ShareFrame"):SetPoint("topright", szUiMsgFrameName .. "HeadBkg", "topleft", -18, 0)
          getglobal(szUiMsgFrameName .. "URLFrame"):SetPoint("topright", szUiMsgFrameName .. "HeadBkg", "topleft", -18, 0)
          getglobal(szUiMsgFrameName .. "ShareAchieveFrame"):SetPoint("topright", szUiMsgFrameName .. "HeadBkg", "topleft", -18, 0)
        else
          getglobal(szUiMsgFrameName .. "ShareMapFrame"):SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 18, 0)
          getglobal(szUiMsgFrameName .. "ShareFrame"):SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 18, 0)
          getglobal(szUiMsgFrameName .. "URLFrame"):SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 18, 0)
          getglobal(szUiMsgFrameName .. "ShareAchieveFrame"):SetPoint("topleft", szUiMsgFrameName .. "HeadBkg", "topright", 18, 0)
        end
        local uiArrowLeft = getglobal(szUiMsgFrameName .. "ArrowLeft")
        uiArrowLeft:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        uiArrowLeft:SetTexUV("img_page_arrow.png")
        uiArrowLeft:setUvType(4)
        local uiArrowRight = getglobal(szUiMsgFrameName .. "ArrowRight")
        uiArrowRight:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        uiArrowRight:SetTexUV("img_page_arrow.png")
        uiArrowRight:setUvType(0)
        getglobal(szUiMsgFrameName .. "URLFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareAchieveFrame"):Hide()
        getglobal(szUiMsgFrameName .. "ShareMapFrame"):Hide()
        getglobal(szUiMsgFrameName .. "InviteJoinRoom"):Hide()
        getglobal(szUiMsgFrameName .. "InviteJoinTeam"):Hide()
        getglobal(szUiMsgFrameName .. "InviteJoinDouluoTeam"):Hide()
        getglobal(szUiMsgFrameName .. "ShareFrameMoreBtn"):Hide()
        HideRideShareFrameUi(szUiMsgFrameName .. "ShareFrame")
        local uiArrowLeft = getglobal(szUiMsgFrameName .. "ShareMapFrameArrowLeftForGroupChat")
        local uiArrowRight = getglobal(szUiMsgFrameName .. "ShareMapFrameArrowRightForGroupChat")
        uiArrowLeft:Hide()
        uiArrowRight:Hide()
        msgData.isShare = true
        local eventTb = {}
        local bReport = false
        eventTb.standby1 = 2
        if msgData.uin == AccountManager:getUin() then
          eventTb.standby1 = 1
        end
        eventTb.standby2 = 1
        if URLShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "URLFrame"):Show()
          textHeight = 149
        elseif SkinShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
          textHeight = 149
        elseif WeaponSkinShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
          textHeight = 149
        elseif RideShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
          textHeight = 149
        elseif RoleShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
          textHeight = 149
        elseif AchieveShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareAchieveFrame"):Show()
          textHeight = 149
        elseif AvatarShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareFrame"):Show()
          getglobal(szUiMsgFrameName .. "ShareFrameMoreBtn"):Show()
          textHeight = 149
        elseif VictoryMapShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareMapFrame"):Show()
          textHeight = 149
        elseif FailureMapShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareMapFrame"):Show()
          textHeight = 149
        elseif MapShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "ShareMapFrame"):Show()
          textHeight = 136
        elseif InviteJoinRoomMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "InviteJoinRoom"):Show()
          textHeight = 100
          bReport = true
          eventTb.standby3 = 1
        elseif InviteGuardShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "InviteJoinGreatewallGuard"):Show()
          textHeight = 100
        elseif InviteDouluoteamShareMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "InviteJoinDouluoTeam"):Show()
          textHeight = 100
        elseif InviteJoinTeamMsgHandle(msgUi, msgData) then
          getglobal(szUiMsgFrameName .. "InviteJoinTeam"):Show()
          textHeight = 100
          bReport = true
          eventTb.standby3 = 1
        else
          msgData.isShare = false
          getglobal(szUiMsgFrameName .. "Text"):Show()
          local uiArrowLeft = getglobal(szUiMsgFrameName .. "ArrowLeft")
          uiArrowLeft:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
          uiArrowLeft:SetTexUV("img_page_arrow.png")
          uiArrowLeft:setUvType(0)
          local uiArrowRight = getglobal(szUiMsgFrameName .. "ArrowRight")
          uiArrowRight:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
          uiArrowRight:SetTexUV("img_page_arrow.png")
          uiArrowRight:setUvType(4)
        end
        y = y + math.max(textHeight + 76, 106) + translateTotalHeight
        if bReport and not isAbroadEvn() then
          FriendMgr:ReportFriendStandData("FRIEND_CHAT_CONTENT", "ChatMessage", "view", eventTb)
        end
      end
    elseif msgUi:IsShown() then
      msgUi:Hide()
    end
  end
  local chatMessagesFrame = getglobal("ChatMessages")
  local chatMessagesHeight = chatMessagesFrame:GetRealHeight2()
  getglobal("ChatMessagesPlane"):SetHeight(math.max(y, chatMessagesHeight))
  if scollToBottom then
    chatMessagesFrame:setCurOffsetY(screenScaleY * math.min(0, chatMessagesHeight - y))
  end
end

function FriendFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(false)
  end
  getglobal(FriendMgr.DlgType_FriendFrame .. "TabsSearchEdit"):SetText("")
  if not ClientCurGame:isInGame() then
    if showRoomFrameFromCloudServer then
      showRoomFrameFromCloudServer = false
    elseif GetInst("MainV2Config"):isUseMainV2() and not MainLobbyMgr:GetLobbyUI() then
    else
      ShowMiniLobby(false, {
        from = G_V2LobbyConstants.EUIType.Friend
      })
    end
  elseif IsRoomBlacklistView then
    IsRoomBlacklistView = false
    getglobal("RoomUIFrame"):Show()
  end
  friendservice.save()
  CancelAllDownloadingThumbnails()
  UpdateRedTags()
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
  if ClientCurGame and ClientCurGame:isInGame() then
    print("FriendFrame_OnHide1")
    ClientCurGame:setOperateUI(false)
  end
  getglobal(FriendMgr.DlgType_MyFriends):Hide()
  clearLastReportUin()
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "FriendFrame"
  })
end
