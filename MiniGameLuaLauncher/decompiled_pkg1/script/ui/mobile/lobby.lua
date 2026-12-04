local L0_1, L1_1, L2_1, L3_1, L4_1, L5_1, L6_1, L7_1, L8_1, L9_1, L10_1, L11_1, L12_1, L13_1, L14_1, L15_1, L16_1, L17_1, L18_1, L19_1, L20_1, L21_1, L22_1, L23_1, L24_1, L25_1, L26_1, L27_1, L28_1, L29_1, L30_1, L31_1, L32_1, L33_1, L34_1, L35_1, L36_1, L37_1, L38_1, L39_1, L40_1, L41_1, L42_1, L43_1, L44_1, L45_1, L46_1, L47_1, L48_1, L49_1, L50_1, L51_1, L52_1, L53_1, L54_1, L55_1, L56_1, L57_1, L58_1
L0_1 = true
IsOpenTrack = L0_1
L0_1 = 0
FastOnlineWID = L0_1
L0_1 = {}
curShareMapInfo = L0_1
L0_1 = 0
MiniWorksMapShare_CurrentWid = L0_1
L0_1 = 0
L1_1 = {}
L2_1 = 15
L3_1 = {}
L4_1 = true
L5_1 = _G
L5_1 = L5_1.getglobal
L6_1 = true
ArchiveAppealSwitch = L6_1
L6_1 = false
IsCreatingColloborationModeRoom = L6_1
L6_1 = 1

function L7_1(A0_2)
  local L1_2
  archiveMapowid = A0_2
end

SetArchiveMapowid = L7_1

function L7_1()
  local L0_2, L1_2
  L0_2 = archiveMapowid
  return L0_2
end

GetArchiveMapowid = L7_1

function L7_1(A0_2)
  local L1_2
  MiniWorksMapShare_CurrentMap = A0_2
end

SetMiniWorksMapShare_CurrentMap = L7_1

function L7_1()
  local L0_2, L1_2
  L0_2 = MiniWorksMapShare_CurrentMap
  return L0_2
end

GetMiniWorksMapShare_CurrentMap = L7_1

function L7_1(A0_2)
  local L1_2
  if A0_2 == "MiniWorksMapShare_CurrentWid" then
    L1_2 = MiniWorksMapShare_CurrentWid
    return L1_2
  elseif A0_2 == "MiniWorksMapShare_CurrentUserUin" then
    L1_2 = MiniWorksMapShare_CurrentUserUin
    return L1_2
  elseif A0_2 == "MiniWorksMapShare_CurrentMap" then
    L1_2 = MiniWorksMapShare_CurrentMap
    return L1_2
  elseif A0_2 == "MiniWorksMap_CommentNumForOnce" then
    L1_2 = MiniWorksMap_CommentNumForOnce
    return L1_2
  end
end

GetMiniWorksInfo = L7_1

function L7_1(A0_2, A1_2)
  if A0_2 == "MiniWorksMapShare_CurrentWid" then
    MiniWorksMapShare_CurrentWid = A1_2
  elseif A0_2 == "MiniWorksMapShare_CurrentUserUin" then
    MiniWorksMapShare_CurrentUserUin = A1_2
  elseif A0_2 == "MiniWorksMapShare_CurrentMap" then
    MiniWorksMapShare_CurrentMap = A1_2
  elseif A0_2 == "MiniWorksMap_CommentNumForOnce" then
    MiniWorksMap_CommentNumForOnce = A1_2
  end
end

SetMiniWorksInfo = L7_1

function L7_1(...)
  local L1_2, L2_2, L3_2
  L1_2 = IsNoArchiveLimitUser
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = 999
    return L1_2
  end
  L1_2 = IsNoArchiveLimitApiId
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = 999
    return L1_2
  end
  L1_2 = IsUserOuterChecker
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getUin
  L2_2, L3_2 = L2_2(L3_2)
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    L1_2 = 999
    return L1_2
  end
  L1_2 = ns_version
  if L1_2 then
    L1_2 = ns_version
    L1_2 = L1_2.downArchiveMaxNum
    if L1_2 then
      L1_2 = tonumber
      L2_2 = ns_version
      L2_2 = L2_2.downArchiveMaxNum
      return L1_2(L2_2)
    end
  end
  L1_2 = 50
  return L1_2
end

DownArchiveMaxNum = L7_1

function L7_1(...)
  local L1_2, L2_2, L3_2
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getDownWorldNum
  L1_2 = L1_2(L2_2)
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getDownRecordNum
  L2_2 = L2_2(L3_2)
  L1_2 = L1_2 + L2_2
  return L1_2
end

GetDownArchiveNum = L7_1

function L7_1(A0_2)
  local L1_2, L2_2
  L1_2 = A0_2 or nil
  if not A0_2 then
    L1_2 = AccountManager
    L2_2 = L1_2
    L1_2 = L1_2.getUin
    L1_2 = L1_2(L2_2)
  end
  L2_2 = L1_2 <= 2000
  return L2_2
end

IsNoArchiveLimitUser = L7_1

function L7_1(A0_2)
  local L1_2
  L1_2 = false
  return L1_2
end

IsNoArchiveLimitApiId = L7_1
L7_1 = false

function L8_1()
  local L0_2, L1_2
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.isPC
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "VipQQBtnTipsPC"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  end
end

GongNengFrameQQBlueVipBtn_OnMouseEnter = L8_1

function L8_1()
  local L0_2, L1_2
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.isPC
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "VipQQBtnTipsPC"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
end

GongNengFrameQQBlueVipBtn_OnMouseLeave = L8_1

function L8_1()
  local L0_2, L1_2
  L0_2 = false
  isQQBlueVipBtnLongPressing = L0_2
end

GongNengFrameQQBlueVipBtn_OnMouseDown = L8_1

function L8_1()
  local L0_2, L1_2
  L0_2 = arg1
  if 0.7 < L0_2 then
    L0_2 = isQQBlueVipBtnLongPressing
    if not L0_2 then
      L0_2 = true
      isQQBlueVipBtnLongPressing = L0_2
      L0_2 = getglobal
      L1_2 = "VipQQHelpTipsMobile"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
    end
  end
end

GongNengFrameQQBlueVipBtn_MouseDownUpdate = L8_1

function L8_1()
  local L0_2, L1_2
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.isPC
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = ShowVipQQFrame
    L0_2()
  else
    L0_2 = isQQBlueVipBtnLongPressing
    if L0_2 then
      L0_2 = false
      isQQBlueVipBtnLongPressing = L0_2
    else
      L0_2 = ShowVipQQFrame
      L0_2()
    end
  end
end

GongNengFrameQQBlueVipBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L0_2 = SocialRoomMatchService
  if L0_2 then
    L0_2 = SocialRoomMatchService
    L1_2 = L0_2
    L0_2 = L0_2.IsPartyGameMatching
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = SocialRoomMatchService
      L1_2 = L0_2
      L0_2 = L0_2.ReqStopMatch
      L0_2(L1_2)
    end
  end
  L0_2 = RoomInteractiveData
  L1_2 = L0_2
  L0_2 = L0_2.IsSocialHallRoom
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = nil
    L1_2 = GetInst
    L2_2 = "MiniUIManager"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.GetCtrl
    L3_2 = "SocialRoomSimple"
    L1_2 = L1_2(L2_2, L3_2)
    if L1_2 then
      L3_2 = L1_2
      L2_2 = L1_2.GetBubbleType
      L2_2 = L2_2(L3_2)
      L0_2 = L2_2
    end
    L2_2 = {}
    L3_2 = G_GetFromMapid
    L3_2 = L3_2()
    L2_2.cid = L3_2
    L3_2 = ClientCurGame
    L4_2 = L3_2
    L3_2 = L3_2.getNumPlayerBriefInfo
    L3_2 = L3_2(L4_2)
    L3_2 = L3_2 + 1
    L2_2.standby1 = L3_2
    L2_2.standby2 = L0_2
    L3_2 = standReportEvent
    L4_2 = "1003"
    L5_2 = "SOCIA_HALL_CONTAINER"
    L6_2 = "TeamButton"
    L7_2 = "click"
    L8_2 = L2_2
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2)
  end
  L0_2 = RoomFrameBottomEnterTeam_OnClick
  L1_2 = true
  L0_2(L1_2)
end

GongNengFrameTeamBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.GetAppId
  L0_2 = L0_2(L1_2)
  L1_2 = isQQGame
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = getglobal
    L2_2 = "GongNengFrameQQBlueVipBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = ShowMiniLobbyQQBlueVipBtn
    L1_2()
    L1_2 = VipQQ_CanTakeAnyReward
    L1_2 = L1_2()
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnNormal"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetTexUV
      L3_2 = "gztq_icon02"
      L1_2(L2_2, L3_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnPushedBG"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetTexUV
      L3_2 = "gztq_icon02"
      L1_2(L2_2, L3_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnUVAnimationTex"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Show
      L1_2(L2_2)
      L1_2 = SetMiniLobbyQQBlueVipBtnBg
      L2_2 = "gztq_icon02"
      L3_2 = "gztq_icon02"
      L1_2(L2_2, L3_2)
    else
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnNormal"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetTexUV
      L3_2 = "gztq_icon04"
      L1_2(L2_2, L3_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnPushedBG"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetTexUV
      L3_2 = "gztq_icon04"
      L1_2(L2_2, L3_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnUVAnimationTex"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
      L1_2 = SetMiniLobbyQQBlueVipBtnBg
      L2_2 = "gztq_icon04"
      L3_2 = "gztq_icon04"
      L1_2(L2_2, L3_2)
    end
  elseif L0_2 == 109 then
    L1_2 = getglobal
    L2_2 = "GongNengFrameQQBlueVipBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = ShowMiniLobbyQQBlueVipBtn
    L1_2()
    L1_2 = VipQQ_CanTakeNewComerReward
    L1_2 = L1_2()
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnNormal"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetTexUV
      L3_2 = "gztq_icon02_yellow"
      L1_2(L2_2, L3_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnPushedBG"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetTexUV
      L3_2 = "gztq_icon02_yellow"
      L1_2(L2_2, L3_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtnUVAnimationTex"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Show
      L1_2(L2_2)
      L1_2 = SetMiniLobbyQQBlueVipBtnBg
      L2_2 = "gztq_icon02_yellow"
      L3_2 = "gztq_icon02_yellow"
      L1_2(L2_2, L3_2)
    else
      L1_2 = VipQQ_CanTakeAnyReward
      L1_2 = L1_2()
      if L1_2 then
        L1_2 = getglobal
        L2_2 = "GongNengFrameQQBlueVipBtnNormal"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.SetTexUV
        L3_2 = "gztq_icon06"
        L1_2(L2_2, L3_2)
        L1_2 = getglobal
        L2_2 = "GongNengFrameQQBlueVipBtnPushedBG"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.SetTexUV
        L3_2 = "gztq_icon06"
        L1_2(L2_2, L3_2)
        L1_2 = getglobal
        L2_2 = "GongNengFrameQQBlueVipBtnUVAnimationTex"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.Show
        L1_2(L2_2)
        L1_2 = SetMiniLobbyQQBlueVipBtnBg
        L2_2 = "gztq_icon06"
        L3_2 = "gztq_icon06"
        L1_2(L2_2, L3_2)
      else
        L1_2 = getglobal
        L2_2 = "GongNengFrameQQBlueVipBtnNormal"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.SetTexUV
        L3_2 = "gztq_icon05"
        L1_2(L2_2, L3_2)
        L1_2 = getglobal
        L2_2 = "GongNengFrameQQBlueVipBtnPushedBG"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.SetTexUV
        L3_2 = "gztq_icon05"
        L1_2(L2_2, L3_2)
        L1_2 = getglobal
        L2_2 = "GongNengFrameQQBlueVipBtnUVAnimationTex"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.Hide
        L1_2(L2_2)
        L1_2 = SetMiniLobbyQQBlueVipBtnBg
        L2_2 = "gztq_icon05"
        L3_2 = "gztq_icon05"
        L1_2(L2_2, L3_2)
      end
    end
  else
    L1_2 = IsShouQChannel
    L2_2 = L0_2
    L1_2 = L1_2(L2_2)
    if L1_2 then
    else
      L1_2 = getglobal
      L2_2 = "GongNengFrameQQBlueVipBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
      L1_2 = HideMiniLobbyQQBlueVipBtn
      L1_2()
    end
  end
end

GongNengFrameVipBtnRefresh = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.isFreeze
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 762
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
    return
  end
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetCtrl
  L2_2 = "Shop"
  L3_2 = "uiCtrlOpenList"
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  if L0_2 then
    return
  end
  L0_2 = GongNengFrameMenuArrow_OnClick
  L0_2()
  L0_2 = GetInst
  L1_2 = "ShopDataManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.getTabData
  L0_2 = L0_2(L1_2)
  L1_2 = ShopJumpTabView
  L2_2 = L0_2.commend
  L1_2(L2_2)
  L1_2 = statisticsGameEvent
  L2_2 = 701
  L3_2 = "%s"
  L4_2 = "OnClick"
  L5_2 = "%lls"
  L6_2 = "GongNengStoreBtn"
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
  L1_2 = standReportEvent
  L2_2 = "1003"
  L3_2 = "MORE_TELESCOPIC_BAR"
  L4_2 = "Shop"
  L5_2 = "click"
  L1_2(L2_2, L3_2, L4_2, L5_2)
end

GongNengFrameStoreGNBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = GongNengFrameMenuArrow_OnClick
  L0_2()
  L0_2 = getglobal
  L1_2 = "FriendFrame"
  L0_2 = L0_2(L1_2)
  L2_2 = L0_2
  L1_2 = L0_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    return
  end
  L2_2 = L0_2
  L1_2 = L0_2.Show
  L1_2(L2_2)
  L1_2 = statisticsGameEvent
  L2_2 = 701
  L3_2 = "%s"
  L4_2 = "OnClick"
  L5_2 = "%lls"
  L6_2 = "GongNengFriendBtn"
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
  L1_2 = callGlobalFuncByName
  L2_2 = "Reporters"
  L3_2 = "GongNengFrameFriendBtn_OnClick_report"
  L1_2(L2_2, L3_2)
  L1_2 = standReportEvent
  L2_2 = "1003"
  L3_2 = "MORE_TELESCOPIC_BAR"
  L4_2 = "Friend"
  L5_2 = "click"
  L1_2(L2_2, L3_2, L4_2, L5_2)
end

GongNengFrameFriendBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = GongNengFrameMenuArrow_OnClick
  L0_2()
  L0_2 = getglobal
  L1_2 = "SiftFrame"
  L0_2 = L0_2(L1_2)
  L2_2 = L0_2
  L1_2 = L0_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
  else
    L1_2 = ActivityMainCtrl
    L1_2 = L1_2.def
    if L1_2 then
      L1_2 = ActivityMainCtrl
      L1_2 = L1_2.def
      L1_2 = L1_2.type
      if L1_2 then
        L1_2 = ActivityMainCtrl
        L2_2 = L1_2
        L1_2 = L1_2.Active
        L3_2 = ActivityMainCtrl
        L3_2 = L3_2.def
        L3_2 = L3_2.type
        L3_2 = L3_2.sift
        L4_2 = false
        L1_2(L2_2, L3_2, L4_2)
    end
    else
      L1_2 = ActivityMainCtrl
      L2_2 = L1_2
      L1_2 = L1_2.Init
      L1_2(L2_2)
    end
  end
  L1_2 = statisticsGameEvent
  L2_2 = 701
  L3_2 = "%s"
  L4_2 = "OnClick"
  L5_2 = "%lls"
  L6_2 = "GongNengActivityBtn"
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
  L1_2 = standReportEvent
  L2_2 = "1003"
  L3_2 = "MORE_TELESCOPIC_BAR"
  L4_2 = "Activity"
  L5_2 = "click"
  L1_2(L2_2, L3_2, L4_2, L5_2)
end

GongNengFrameActivityGNBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = isQQGamePc
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = SdkManager
    L1_2 = L0_2
    L0_2 = L0_2.BrowserShowWebpage
    L2_2 = ClientUrl
    L3_2 = L2_2
    L2_2 = L2_2.GetUrlString
    L4_2 = "HttpGameDetailInner"
    L5_2 = ""
    L2_2, L3_2, L4_2, L5_2 = L2_2(L3_2, L4_2, L5_2)
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
  end
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.GetAppId
  L0_2 = L0_2(L1_2)
  if L0_2 == 121 then
    L0_2 = SdkManager
    L1_2 = L0_2
    L0_2 = L0_2.BrowserShowWebpage
    L2_2 = ClientUrl
    L3_2 = L2_2
    L2_2 = L2_2.GetUrlString
    L4_2 = "HttpQueryData4399"
    L5_2 = ""
    L2_2, L3_2, L4_2, L5_2 = L2_2(L3_2, L4_2, L5_2)
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
  end
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.GetAppId
  L0_2 = L0_2(L1_2)
  if L0_2 == 122 then
    L0_2 = SdkManager
    L1_2 = L0_2
    L0_2 = L0_2.BrowserShowWebpage
    L2_2 = ClientUrl
    L3_2 = L2_2
    L2_2 = L2_2.GetUrlString
    L4_2 = "HttpQueryData7k7k"
    L5_2 = ""
    L2_2, L3_2, L4_2, L5_2 = L2_2(L3_2, L4_2, L5_2)
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
  end
end

GongNengFrameGamedataGNBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = print
  L1_2 = "InteractiveGuideMarkFinish"
  L0_2(L1_2)
  L0_2 = NewbieGuideManager
  if L0_2 then
    L0_2 = NewbieGuideManager
    L1_2 = L0_2
    L0_2 = L0_2.SetGuideFinishFlag
    L2_2 = NewbieGuideManager
    L2_2 = L2_2.GUIDE_ROOM_SET
    L3_2 = true
    L0_2(L1_2, L2_2, L3_2)
    L0_2 = NewbieGuideManager
    L1_2 = L0_2
    L0_2 = L0_2.SetGuideFlagByPos
    L2_2 = NewbieGuideManager
    L2_2 = L2_2.GUIDE_ROOM_SET
    L0_2(L1_2, L2_2)
  end
end

InteractiveGuideMarkFinish = L8_1

function L8_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "InteractiveGuideFrame"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "InteractiveGuideFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = InteractiveGuideMarkFinish
  L0_2()
end

InteractiveGuideCloseBtn_OnClick = L8_1

function L8_1(...)
  local L1_2, L2_2
  L1_2 = InteractiveBtn_OnClick
  L2_2 = ...
  L1_2(L2_2)
  L1_2 = InteractiveGuideCloseBtn_OnClick
  L1_2()
end

InteractiveBtn_obj_OnClick = L8_1

function L8_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = IsStandAloneMode
  L1_2 = L1_2()
  if L1_2 then
    return
  end
  L1_2 = statisticsGameEvent
  L2_2 = 1800
  L1_2(L2_2)
  L1_2 = getglobal
  L2_2 = "MapFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = getglobal
    L2_2 = "MapFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
  L1_2 = RoomInteractiveData
  if L1_2 then
    L1_2 = RoomInteractiveData
    L2_2 = L1_2
    L1_2 = L1_2.IsSocialHallRoom
    L1_2 = L1_2(L2_2)
    if L1_2 then
      return
    end
  end
  L1_2 = ClientCurGame
  if L1_2 then
    L1_2 = ClientCurGame
    L2_2 = L1_2
    L1_2 = L1_2.isInGame
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = AccountManager
      L2_2 = L1_2
      L1_2 = L1_2.getMultiPlayer
      L1_2 = L1_2(L2_2)
      if 0 < L1_2 then
        if A0_2 and "faq" == A0_2 then
          L1_2 = friendservice
          L1_2 = L1_2.enabled
          if L1_2 then
            L1_2 = getglobal
            L2_2 = "FriendFrame"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.Show
            L1_2(L2_2)
          else
            L1_2 = getglobal
            L2_2 = "FriendUIFrame"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.Show
            L1_2(L2_2)
          end
          L1_2 = getglobal
          L2_2 = "FriendUIFrameLeftAttention"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Show
          L1_2(L2_2)
        else
          L1_2 = getglobal
          L2_2 = "RoomUIFrame"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Show
          L1_2(L2_2)
        end
      else
        L1_2 = friendservice
        L1_2 = L1_2.enabled
        if L1_2 then
          L1_2 = getglobal
          L2_2 = "FriendFrame"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Show
          L1_2(L2_2)
        else
          L1_2 = getglobal
          L2_2 = "FriendUIFrame"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Show
          L1_2(L2_2)
        end
        L1_2 = getglobal
        L2_2 = "FriendUIFrameLeftAttention"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.Show
        L1_2(L2_2)
      end
      L1_2 = RoleAttrFrameCloseBtn_OnClick
      L1_2()
  end
  else
    L1_2 = friendservice
    L1_2 = L1_2.enabled
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "FriendFrame"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Show
      L1_2(L2_2)
    else
      L1_2 = getglobal
      L2_2 = "FriendUIFrame"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Show
      L1_2(L2_2)
    end
    L1_2 = getglobal
    L2_2 = "FriendUIFrameLeftAttention"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  end
  if A0_2 == "mobpush_friend_interface" then
    L1_2 = standReportEvent
    L2_2 = "9923"
    L3_2 = "BACKFLOW"
    L4_2 = "Friend"
    L5_2 = "view"
    L6_2 = {}
    L6_2.standby1 = 1
    L6_2.standby2 = 0
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
  end
end

InteractiveBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2
  L0_2 = getglobal
  L1_2 = "InteractiveGuideFrame"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "InteractiveGuideFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = NewbieGuideManager
  if L0_2 then
    L0_2 = NewbieGuideManager
    L1_2 = L0_2
    L0_2 = L0_2.GetGuideFinishFlag
    L2_2 = NewbieGuideManager
    L2_2 = L2_2.GUIDE_ROOM_SET
    L0_2 = L0_2(L1_2, L2_2)
    if not L0_2 then
      L0_2 = ClientCurGame
      if L0_2 then
        L0_2 = ROOM_SERVER_RENT
        L1_2 = GetGameInfo
        L1_2 = L1_2()
        L2_2 = L1_2
        L1_2 = L1_2.GetRoomHostType
        L1_2 = L1_2(L2_2)
        if L0_2 ~= L1_2 then
          L0_2 = GetIsHost
          L1_2 = AccountManager
          L2_2 = L1_2
          L1_2 = L1_2.getUin
          L1_2, L2_2 = L1_2(L2_2)
          L0_2 = L0_2(L1_2, L2_2)
          if L0_2 then
            goto lbl_39
          end
        end
        do return end
        ::lbl_39::
        L0_2 = AccountManager
        L1_2 = L0_2
        L0_2 = L0_2.getMultiPlayer
        L0_2 = L0_2(L1_2)
        if 0 ~= L0_2 then
          L0_2 = GetInst
          L1_2 = "lobbyInterface"
          L0_2 = L0_2(L1_2)
          L1_2 = L0_2
          L0_2 = L0_2.GetEnterSecRoomMode
          L2_2 = G_GetFromMapid
          L2_2 = L2_2()
          L0_2 = L0_2(L1_2, L2_2)
          if 0 ~= L0_2 then
            goto lbl_54
          end
        end
        do return end
        ::lbl_54::
        L0_2 = getglobal
        L1_2 = "InteractiveGuideFrame"
        L0_2 = L0_2(L1_2)
        if L0_2 then
          L0_2 = getglobal
          L1_2 = "InteractiveGuideFrame"
          L0_2 = L0_2(L1_2)
          L1_2 = L0_2
          L0_2 = L0_2.Show
          L0_2(L1_2)
        end
        L0_2 = SurviveGame_AddQuitFunc
        L1_2 = InteractiveGuideMarkFinish
        L0_2(L1_2)
      end
    end
  end
end

InteractiveBtn_OnShow = L8_1

function L8_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "InteractiveGuideFrame"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "InteractiveGuideFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
end

InteractiveBtn_OnHide = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = GetInst
  L1_2 = "ExitGameMenuInterface"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.ShowExit
  L0_2(L1_2)
  L0_2 = standReportEvent
  L1_2 = "1003"
  L2_2 = "MINI_GAMEOPEN_GAME_1"
  L3_2 = "SettingButton"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
end

GongNengFrameSetGNBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = standReportEvent
  L1_2 = "1003"
  L2_2 = "MINI_GAMEROOM_GAME_1"
  L3_2 = "Devtool"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.AddPackage
  L2_2 = {}
  L3_2 = "miniui/miniworld/commonTexture"
  L2_2[1] = L3_2
  L0_2(L1_2, L2_2)
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.OpenUI
  L2_2 = "devToolsMain"
  L3_2 = "miniui/miniworld/ugc_devTools"
  L4_2 = "DevToolsAutoGen"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = IsUGCEditMode
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = GetInst
    L1_2 = "UGCCommon"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.StandReportEventUGCMain
    L2_2 = "MAIN_EDITING_SCENE"
    L3_2 = "DeveloperTool"
    L4_2 = "click"
    L0_2(L1_2, L2_2, L3_2, L4_2)
  end
end

GongNengFrameRuleSetGNBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = standReportEvent
  L1_2 = "1003"
  L2_2 = "MINI_GAMEROOM_GAME_1"
  L3_2 = "Plugin"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = EnableDeveloper
  if L0_2 then
    L0_2 = CurWorld
    if L0_2 then
      L0_2 = CurWorld
      L0_2 = L0_2.getOWID
      if L0_2 then
        L0_2 = ArchiveInfoFrameEditModBtn_OnClick
        L1_2 = CurWorld
        L2_2 = L1_2
        L1_2 = L1_2.getOWID
        L1_2, L2_2, L3_2, L4_2 = L1_2(L2_2)
        L0_2(L1_2, L2_2, L3_2, L4_2)
      end
    end
  end
end

GongNengFramePluginLibBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = standReportEvent
  L1_2 = "1003"
  L2_2 = "MINI_GAMEROOM_GAME_1"
  L3_2 = "Resource"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = ResourceCenterNewVersionSwitch
  if not L0_2 then
    L0_2 = getglobal
    L1_2 = "MapModelLibFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  else
    L0_2 = statisticsGameEventNew
    L1_2 = 1112
    L2_2 = 3
    L0_2(L1_2, L2_2)
    L0_2 = GetInst
    L1_2 = "ResourceDataManager"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetIsFromLobby
    L2_2 = ResourceCenterOpenFrom
    L2_2 = L2_2.FromMap
    L0_2(L1_2, L2_2)
    L0_2 = GetInst
    L1_2 = "UIManager"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Open
    L2_2 = "ResourceCenter"
    L3_2 = {}
    L3_2.UpdateView = true
    L0_2(L1_2, L2_2, L3_2)
  end
  L0_2 = getglobal
  L1_2 = "GongNengFrameModelLibBtnRedTag"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = statisticsUIInGame
  L1_2 = 30017
  L2_2 = EnterRoomType
  L0_2(L1_2, L2_2)
end

GongNengFrameModelLibBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = standReportEvent
  L1_2 = "1003"
  L2_2 = "MINI_GAMEOPEN_GAME_1"
  L3_2 = "ShareButton"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = standReportEvent
  L1_2 = "9701"
  L2_2 = "SHAREBOX_MAP"
  L3_2 = "Mapshare"
  L4_2 = "click"
  L5_2 = {}
  L6_2 = GetReportMapType
  L6_2, L7_2, L8_2, L9_2 = L6_2()
  L5_2[1] = L6_2
  L5_2[2] = L7_2
  L5_2[3] = L8_2
  L5_2[4] = L9_2
  L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = ShowGameTipsWithoutFilter
    L1_2 = GetS
    L2_2 = 50211
    L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L1_2(L2_2)
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
    return
  end
  L0_2 = SetShareScene
  L1_2 = "GameScreenshot"
  L0_2(L1_2)
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.findWorldDesc
  L2_2 = CurWorld
  L3_2 = L2_2
  L2_2 = L2_2.getOWID
  L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L2_2(L3_2)
  L0_2 = L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  if L0_2 then
    L1_2 = L0_2.fromowid
    if L1_2 ~= 1752346657768 then
      L1_2 = CurWorld
      L2_2 = L1_2
      L1_2 = L1_2.getOWID
      L1_2 = L1_2(L2_2)
      if L1_2 ~= 1752346657768 then
        goto lbl_49
      end
    end
    L1_2 = Zhishu201803_out_share_OnClick
    L1_2()
    return
  end
  ::lbl_49::
  L1_2 = nil
  if L0_2 then
    L2_2 = L0_2.realowneruin
    if L2_2 ~= nil then
      L2_2 = L0_2.realowneruin
      L3_2 = AccountManager
      L4_2 = L3_2
      L3_2 = L3_2.getUin
      L3_2 = L3_2(L4_2)
      if L2_2 ~= L3_2 then
        L1_2 = L0_2.fromowid
    end
  end
  else
    L2_2 = CurWorld
    L3_2 = L2_2
    L2_2 = L2_2.getOWID
    L2_2 = L2_2(L3_2)
    L1_2 = L2_2
  end
  L2_2 = ClientCurGame
  if L2_2 then
    L2_2 = ClientCurGame
    L3_2 = L2_2
    L2_2 = L2_2.isInGame
    L2_2 = L2_2(L3_2)
    if L2_2 then
      L2_2 = G_GetFromMapid
      if L2_2 then
        L2_2 = G_GetFromMapid
        L2_2 = L2_2()
        L1_2 = L2_2
      end
    end
  end
  L2_2 = FristScreenshotRedTagTips
  if L2_2 then
    L2_2 = getglobal
    L3_2 = "GongNengFrameScreenshotBtnRedTag"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Hide
    L2_2(L3_2)
    L2_2 = false
    FristScreenshotRedTagTips = L2_2
  end
  L2_2 = ShareToDynamic
  L3_2 = L2_2
  L2_2 = L2_2.SetActionParameter
  L4_2 = 25
  L5_2 = L1_2
  L2_2(L3_2, L4_2, L5_2)
  L2_2 = {}
  L2_2.from = "map"
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getNickName
  L3_2 = L3_2(L4_2)
  L2_2.author = L3_2
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getUin
  L3_2 = L3_2(L4_2)
  L2_2.authorid = L3_2
  L2_2.mapid = L1_2
  L3_2 = CheckCurMapIsOpen
  L3_2 = L3_2()
  if not L3_2 then
    L2_2.bInGame = true
    L4_2 = GetInst
    L5_2 = "MiniUIManager"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.AddPackage
    L6_2 = {}
    L7_2 = "miniui/miniworld/common"
    L8_2 = "miniui/miniworld/c_miniwork"
    L9_2 = "miniui/miniworld/c_minilobby"
    L6_2[1] = L7_2
    L6_2[2] = L8_2
    L6_2[3] = L9_2
    L4_2(L5_2, L6_2)
    L4_2 = GetInst
    L5_2 = "MiniUIManager"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.OpenUI
    L6_2 = "MapDescShare"
    L7_2 = "miniui/miniworld/share"
    L8_2 = "MapDescShareAutoGen"
    L9_2 = L2_2
    L4_2(L5_2, L6_2, L7_2, L8_2, L9_2)
  else
    L4_2 = threadpool
    L5_2 = L4_2
    L4_2 = L4_2.work
    
    function L6_2()
      local L0_3, L1_3, L2_3
      L0_3 = ReqMapInfo
      L1_3 = {}
      L2_3 = id
      L1_3[1] = L2_3
      
      function L2_3(A0_4)
        local L1_4, L2_4, L3_4, L4_4, L5_4, L6_4
        L1_4 = param
        L1_4.BackIco = ""
        if A0_4 then
          L1_4 = #A0_4
          if 0 < L1_4 then
            L1_4 = A0_4[1]
            L2_4 = param
            L3_4 = L1_4.name
            L2_4.mapid = L3_4
            L2_4 = param
            L3_4 = L1_4.author_name
            L2_4.author = L3_4
            L2_4 = param
            L3_4 = getShortUin
            L4_4 = L1_4.author_uin
            L3_4 = L3_4(L4_4)
            L2_4.authorid = L3_4
            L2_4 = param
            L2_4.map = L1_4
            L2_4 = param
            L3_4 = GetCurrentCSRoomId
            L3_4 = L3_4()
            L2_4.roomid = L3_4
            L2_4 = param
            L2_4.bInGame = true
          end
        end
        L1_4 = GetInst
        L2_4 = "MiniUIManager"
        L1_4 = L1_4(L2_4)
        L2_4 = L1_4
        L1_4 = L1_4.AddPackage
        L3_4 = {}
        L4_4 = "miniui/miniworld/common"
        L5_4 = "miniui/miniworld/c_miniwork"
        L6_4 = "miniui/miniworld/c_minilobby"
        L3_4[1] = L4_4
        L3_4[2] = L5_4
        L3_4[3] = L6_4
        L1_4(L2_4, L3_4)
        L1_4 = GetInst
        L2_4 = "MiniUIManager"
        L1_4 = L1_4(L2_4)
        L2_4 = L1_4
        L1_4 = L1_4.OpenUI
        L3_4 = "MapDescShare"
        L4_4 = "miniui/miniworld/share"
        L5_4 = "MapDescShareAutoGen"
        L6_4 = param
        L1_4(L2_4, L3_4, L4_4, L5_4, L6_4)
      end
      
      L0_3(L1_3, L2_3)
    end
    
    L4_2(L5_2, L6_2)
  end
end

GongNengFrameScreenshotBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L2_2 = "main_cameraAutoGen"
  return L0_2(L1_2, L2_2)
end

IsShowTakePhotoMode = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = PixelMapInterface
  L1_2 = L0_2
  L0_2 = L0_2.IsShowMiniMap
  L0_2 = L0_2(L1_2)
  if L0_2 then
    return
  end
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = ShowGameTipsWithoutFilter
    L1_2 = GetS
    L2_2 = 50211
    L1_2, L2_2, L3_2, L4_2, L5_2, L6_2 = L1_2(L2_2)
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2)
    return
  end
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.CloseUI
  L2_2 = "TeamupMinAutoGen"
  L0_2(L1_2, L2_2)
  L0_2 = GongNengFrame_ReportEventCameraButton
  L1_2 = "click"
  L0_2(L1_2)
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.AddPackage
  L2_2 = {}
  L3_2 = "miniui/miniworld/common"
  L4_2 = "miniui/miniworld/c_share_upgrade"
  L2_2[1] = L3_2
  L2_2[2] = L4_2
  L0_2(L1_2, L2_2)
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.OpenUI
  L2_2 = "main_camera"
  L3_2 = "miniui/miniworld/share_upgrade"
  L4_2 = "main_cameraAutoGen"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = RoomInteractiveData
  L1_2 = L0_2
  L0_2 = L0_2.IsSocialHallRoom
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = {}
    L1_2 = G_GetFromMapid
    L1_2 = L1_2()
    L0_2.cid = L1_2
    L1_2 = standReportEvent
    L2_2 = "1003"
    L3_2 = "SOCIA_HALL_CONTAINER"
    L4_2 = "CameraButton"
    L5_2 = "click"
    L6_2 = L0_2
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
  end
end

GongNengFrameOpenCameraModeBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = SetShareScene
  L1_2 = "GameScreenshot"
  L0_2(L1_2)
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.findWorldDesc
  L2_2 = CurWorld
  L3_2 = L2_2
  L2_2 = L2_2.getOWID
  L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2 = L2_2(L3_2)
  L0_2 = L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2)
  if L0_2 then
    L1_2 = L0_2.fromowid
    if L1_2 ~= 1752346657768 then
      L1_2 = CurWorld
      L2_2 = L1_2
      L1_2 = L1_2.getOWID
      L1_2 = L1_2(L2_2)
      if L1_2 ~= 1752346657768 then
        goto lbl_28
      end
    end
    L1_2 = Zhishu201803_out_share_OnClick
    L1_2()
    return
  end
  ::lbl_28::
  L1_2 = HideAllUI
  L1_2()
  L1_2 = GetInst
  L2_2 = "MiniUIManager"
  L1_2 = L1_2(L2_2)
  L1_2 = L1_2.uilist
  L1_2 = L1_2.main_cameraAutoGen
  if L1_2 then
    L2_2 = L1_2.node
    if L2_2 then
      L2_2 = L1_2.node
      L3_2 = L2_2
      L2_2 = L2_2.setVisible
      L4_2 = false
      L2_2(L3_2, L4_2)
    end
  end
  L2_2 = GetInst
  L3_2 = "QQMusicPlayerManager"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "QQMusicPlayerManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.HideUI
    L2_2(L3_2)
  end
  L2_2 = nil
  if L0_2 then
    L3_2 = L0_2.realowneruin
    if L3_2 ~= nil then
      L3_2 = L0_2.realowneruin
      L4_2 = AccountManager
      L5_2 = L4_2
      L4_2 = L4_2.getUin
      L4_2 = L4_2(L5_2)
      if L3_2 ~= L4_2 then
        L2_2 = L0_2.fromowid
    end
  end
  else
    L3_2 = CurWorld
    L4_2 = L3_2
    L3_2 = L3_2.getOWID
    L3_2 = L3_2(L4_2)
    L2_2 = L3_2
  end
  L3_2 = GetDefaultShareUrl
  L3_2 = L3_2()
  L4_2 = ""
  L5_2 = GetS
  L6_2 = 1505
  L5_2 = L5_2(L6_2)
  L6_2 = ClientCurGame
  if L6_2 then
    L6_2 = ClientCurGame
    L7_2 = L6_2
    L6_2 = L6_2.isInGame
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = ClientCurGame
      L7_2 = L6_2
      L6_2 = L6_2.setOperateUI
      L8_2 = true
      L6_2(L7_2, L8_2)
    end
  end
  L6_2 = StartCameraModeScreenshotShare
  L7_2 = L2_2
  L8_2 = L3_2
  L9_2 = L4_2
  L10_2 = L5_2
  L6_2(L7_2, L8_2, L9_2, L10_2)
  L6_2 = ShareToDynamic
  L7_2 = L6_2
  L6_2 = L6_2.SetActionParameter
  L8_2 = 25
  L9_2 = L2_2
  L6_2(L7_2, L8_2, L9_2)
end

GongNengFrameCameraModeTakePicBtn_OnClick = L8_1

function L8_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L2_2 = A0_2 or nil
  if not A0_2 then
    L2_2 = 0
  end
  L3_2 = ClientUrl
  L4_2 = L3_2
  L3_2 = L3_2.GetUrlString
  L5_2 = "HttpDeveloperCenter"
  L3_2 = L3_2(L4_2, L5_2)
  L4_2 = "s4_"
  L5_2 = L3_2
  L6_2 = "/register/?&portrait=1&from_client="
  L7_2 = L2_2
  L4_2 = L4_2 .. L5_2 .. L6_2 .. L7_2
  L5_2 = env
  if L5_2 == 10 then
    L5_2 = ns_version
    L5_2 = L5_2.creator_indentify_overside
    if L5_2 then
      L5_2 = ns_version
      L5_2 = L5_2.creator_indentify_overside
      L5_2 = L5_2.webUrl
    end
    L6_2 = type
    L7_2 = L5_2
    L6_2 = L6_2(L7_2)
    if L6_2 == "string" then
      L6_2 = #L5_2
      L3_2 = L5_2 or L3_2
      if not (0 < L6_2) or not L5_2 then
      end
    end
  end
  if A1_2 then
    L5_2 = L4_2
    L6_2 = "&referer="
    L7_2 = A1_2
    L4_2 = L5_2 .. L6_2 .. L7_2
  end
  L5_2 = _G
  L5_2 = L5_2.container
  L5_2 = L5_2.conn
  if L5_2 then
    L6_2 = L5_2.token
    if L6_2 then
      L6_2 = L5_2.token
      if L6_2 ~= "" then
        L6_2 = L4_2
        L7_2 = "&tk="
        L8_2 = L5_2.token
        L4_2 = L6_2 .. L7_2 .. L8_2
      end
    end
  end
  L6_2 = open_http_link
  L7_2 = L4_2
  L6_2(L7_2)
end

OpenDeveloperLink = L8_1

function L8_1(A0_2)
  local L1_2, L2_2
  L1_2 = openDeveloperStore
  L2_2 = 2
  L1_2(L2_2)
end

ShowDeveloperStore = L8_1

function L8_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L2_2 = {}
  L3_2 = string
  L3_2 = L3_2.split
  L4_2 = A0_2
  L5_2 = "#"
  L3_2 = L3_2(L4_2, L5_2)
  L4_2 = L3_2[2]
  if L4_2 then
    L4_2 = string
    L4_2 = L4_2.split
    L5_2 = L3_2[2]
    L6_2 = ","
    L4_2 = L4_2(L5_2, L6_2)
    L5_2 = 1
    L6_2 = #L4_2
    L7_2 = 1
    for L8_2 = L5_2, L6_2, L7_2 do
      L9_2 = L4_2[L8_2]
      L10_2 = string
      L10_2 = L10_2.split
      L11_2 = L9_2
      L12_2 = "|"
      L10_2 = L10_2(L11_2, L12_2)
      L11_2 = #L10_2
      if L11_2 == 2 then
        L11_2 = {}
        L12_2 = tonumber
        L13_2 = L10_2[1]
        L12_2 = L12_2(L13_2)
        L11_2.GroupID = L12_2
        L12_2 = tonumber
        L13_2 = L10_2[2]
        L12_2 = L12_2(L13_2)
        L11_2.Pos = L12_2
        L12_2 = table
        L12_2 = L12_2.insert
        L13_2 = L2_2
        L14_2 = L11_2
        L12_2(L13_2, L14_2)
      else
        L11_2 = print
        L12_2 = "format error!"
        L11_2(L12_2)
      end
    end
    L5_2 = #L2_2
    if L5_2 == 0 then
      L5_2 = print
      L6_2 = "format error!"
      L5_2(L6_2)
    end
    L5_2 = GetInst
    L6_2 = "DevelopStoreDataManager"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetHidePropType
    L7_2 = {}
    L7_2.Skin = false
    L7_2.Buy = true
    L7_2.Exchange = false
    L7_2.Welfare = false
    L7_2.Vip = false
    L5_2(L6_2, L7_2)
    L5_2 = OPEN_DEVSTORE_FROM
    L5_2 = L5_2.UiTrigger
    gOpenDeveloperStoreFrom = L5_2
    L5_2 = openDeveloperStore
    L6_2 = 2
    L7_2 = L2_2
    L8_2 = A1_2
    L5_2(L6_2, L7_2, L8_2)
  end
end

ShowDeveloperStoreTab = L8_1

function L8_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L1_2 = ns_version
  L1_2 = L1_2.triggerStoreSwitch
  if L1_2 then
    L1_2 = check_apiid_ver_conditions
    L2_2 = ns_version
    L2_2 = L2_2.triggerStoreSwitch
    L1_2 = L1_2(L2_2)
    if L1_2 and not A0_2 then
      L1_2 = ShowGameTips
      L2_2 = GetS
      L3_2 = 100801
      L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2 = L2_2(L3_2)
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
      L1_2 = AccountManager
      L2_2 = L1_2
      L1_2 = L1_2.getUin
      L1_2 = L1_2(L2_2)
      if not L1_2 then
        L1_2 = 0
      end
      L2_2 = {}
      L3_2 = tostring
      L4_2 = GetFromMapid
      L4_2, L5_2, L6_2, L7_2, L8_2 = L4_2()
      L3_2 = L3_2(L4_2, L5_2, L6_2, L7_2, L8_2)
      L2_2.cid = L3_2
      L3_2 = standReportEvent
      L4_2 = "1003"
      L5_2 = "PROP_SHIELD_DETAILS"
      L6_2 = "-"
      L7_2 = "view"
      L8_2 = L2_2
      L3_2(L4_2, L5_2, L6_2, L7_2, L8_2)
      return
    end
  end
  L1_2 = openDeveloperStore
  L2_2 = 2
  L1_2(L2_2)
end

TriggerShowDeveloperStore = L8_1

function L8_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L1_2 = standReportEvent
  L2_2 = "1003"
  L3_2 = "MINI_GAMEOPEN_GAME_1"
  L4_2 = "ShopEntranceButton"
  L5_2 = "click"
  L1_2(L2_2, L3_2, L4_2, L5_2)
  L1_2 = IsStandAloneMode
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = ShowGameTipsWithoutFilter
    L2_2 = GetS
    L3_2 = 50211
    L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2 = L2_2(L3_2)
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
    return
  end
  L1_2 = CurWorld
  L2_2 = L1_2
  L1_2 = L1_2.isGameMakerMode
  L1_2 = L1_2(L2_2)
  if not L1_2 then
    L1_2 = CurWorld
    L2_2 = L1_2
    L1_2 = L1_2.isGameMakerRunMode
    L1_2 = L1_2(L2_2)
    if not L1_2 then
      return
    end
  end
  L1_2 = A0_2 or L1_2
  if not A0_2 then
    L1_2 = 3
  end
  L2_2 = statisticsGameEventNew
  L3_2 = 31027
  L4_2 = L1_2
  L2_2(L3_2, L4_2)
  L2_2 = 0
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getUin
  L3_2 = L3_2(L4_2)
  L4_2 = IsRoomOwner
  L4_2 = L4_2()
  if not L4_2 then
    L4_2 = AccountManager
    L5_2 = L4_2
    L4_2 = L4_2.getMultiPlayer
    L4_2 = L4_2(L5_2)
    if L4_2 ~= 0 then
      goto lbl_186
    end
  end
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getCurWorldDesc
  L4_2 = L4_2(L5_2)
  if not L4_2 then
    return
  end
  L2_2 = L4_2.fromowid
  L5_2 = L4_2.fromowid
  if L5_2 == 0 then
    L2_2 = L4_2.worldid
  end
  L5_2 = ChangeRedPointRecords
  L6_2 = L3_2
  L7_2 = L2_2
  L5_2(L6_2, L7_2)
  L5_2 = getglobal
  L6_2 = "GongNengFrameDeveloperStoreBtnRedTag"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.IsShown
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = getglobal
    L6_2 = "GongNengFrameDeveloperStoreBtnRedTag"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
  end
  L5_2 = getFromOwid
  L6_2 = L2_2
  L5_2 = L5_2(L6_2)
  L6_2 = false
  if L5_2 == L3_2 then
    L7_2 = AccountManager
    L8_2 = L7_2
    L7_2 = L7_2.dev_developer_info
    L9_2 = L3_2
    L7_2 = L7_2(L8_2, L9_2)
    L8_2 = ErrorCode
    L8_2 = L8_2.OK
    L6_2 = L7_2 == L8_2
    if not L6_2 then
      L8_2 = isEducationalVersion
      if L8_2 then
        L8_2 = ShowIdentificationDialog_Edu
        L9_2 = L7_2
        L8_2(L9_2)
        return
      end
      L8_2 = if_open_creator_creator_remind
      L8_2 = L8_2()
      if L8_2 then
        L8_2 = statisticsGameEventNew
        L9_2 = 31030
        L10_2 = L1_2
        L8_2(L9_2, L10_2)
        L8_2 = MessageBox
        L9_2 = 32
        L10_2 = GetS
        L11_2 = 21681
        L10_2 = L10_2(L11_2)
        
        function L11_2(A0_3)
          local L1_3, L2_3
          if A0_3 == "right" then
            L1_3 = OpenDeveloperLink
            L2_3 = 2
            L1_3(L2_3)
          end
        end
        
        L8_2(L9_2, L10_2, L11_2)
      else
        L8_2 = MessageBox
        L9_2 = 4
        L10_2 = GetS
        L11_2 = 21681
        L10_2, L11_2 = L10_2(L11_2)
        L8_2(L9_2, L10_2, L11_2)
      end
      return
    end
  else
    L7_2 = L4_2.passportflag
    if L7_2 ~= nil then
      L7_2 = L4_2.passportflag
      if L7_2 == 0 then
        L7_2 = AccountManager
        L8_2 = L7_2
        L7_2 = L7_2.dev_developer_info
        L9_2 = L5_2
        L7_2 = L7_2(L8_2, L9_2)
        L8_2 = ErrorCode
        L8_2 = L8_2.OK
        if L7_2 == L8_2 then
          L8_2 = AccountManager
          L9_2 = L8_2
          L8_2 = L8_2.syncWorldDesc
          L10_2 = L2_2
          L11_2 = 2
          L8_2(L9_2, L10_2, L11_2)
        else
          L8_2 = ErrorCode
          L8_2 = L8_2.TIMEOUT
          if L7_2 == L8_2 then
            L8_2 = ShowGameTips
            L9_2 = GetS
            L10_2 = 37
            L9_2, L10_2, L11_2 = L9_2(L10_2)
            L8_2(L9_2, L10_2, L11_2)
            return
          else
            L8_2 = ShowGameTips
            L9_2 = GetS
            L10_2 = 23023
            L9_2, L10_2, L11_2 = L9_2(L10_2)
            L8_2(L9_2, L10_2, L11_2)
            return
          end
        end
      end
    end
  end
  L7_2 = CurWorld
  L8_2 = L7_2
  L7_2 = L7_2.isGameMakerMode
  L7_2 = L7_2(L8_2)
  if L7_2 then
    if L5_2 == L3_2 and L6_2 then
      L7_2 = IsRoomOwner
      L7_2 = L7_2()
      if not L7_2 then
        L7_2 = openDeveloperStore
        L8_2 = 1
        L7_2(L8_2)
    end
    else
      L7_2 = openDeveloperStore
      L8_2 = 2
      L7_2(L8_2)
    end
  else
    L7_2 = openDeveloperStore
    L8_2 = 2
    L7_2(L8_2)
    goto lbl_273
    ::lbl_186::
    L2_2 = DeveloperFromOwid
    L4_2 = WorldMgr
    if L4_2 then
      L4_2 = WorldMgr
      L5_2 = L4_2
      L4_2 = L4_2.getTempType
      L4_2 = L4_2(L5_2)
      if L4_2 then
        goto lbl_196
      end
    end
    L4_2 = 0
    ::lbl_196::
    L5_2 = WorldMgr
    if L5_2 then
      L5_2 = WorldMgr
      L6_2 = L5_2
      L5_2 = L5_2.getWoldPwid
      L5_2 = L5_2(L6_2)
      if L5_2 then
        goto lbl_205
      end
    end
    L5_2 = 0
    ::lbl_205::
    if L4_2 == 1 and 0 < L5_2 then
      L6_2 = isEducationalVersion
      if L6_2 then
        L6_2 = ShowWebView_Edu
        L6_2()
      end
      L6_2 = ShowGameTips
      L7_2 = GetS
      L8_2 = 34420
      L7_2 = L7_2(L8_2)
      L8_2 = 3
      L6_2(L7_2, L8_2)
      return
    end
    L6_2 = ChangeRedPointRecords
    L7_2 = L3_2
    L8_2 = L2_2
    L6_2(L7_2, L8_2)
    L6_2 = getglobal
    L7_2 = "GongNengFrameDeveloperStoreBtnRedTag"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.IsShown
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = getglobal
      L7_2 = "GongNengFrameDeveloperStoreBtnRedTag"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Hide
      L6_2(L7_2)
    end
    L6_2 = CurWorld
    L7_2 = L6_2
    L6_2 = L6_2.getDeveloperFlag
    L6_2 = L6_2(L7_2)
    if L6_2 == 0 then
      L7_2 = getFromOwid
      L8_2 = L2_2
      L7_2 = L7_2(L8_2)
      L8_2 = AccountManager
      L9_2 = L8_2
      L8_2 = L8_2.dev_developer_info
      L10_2 = L7_2
      L8_2 = L8_2(L9_2, L10_2)
      L9_2 = ErrorCode
      L9_2 = L9_2.TIMEOUT
      if L8_2 == L9_2 then
        L9_2 = ShowGameTips
        L10_2 = GetS
        L11_2 = 37
        L10_2, L11_2 = L10_2(L11_2)
        L9_2(L10_2, L11_2)
        return
      else
        L9_2 = ErrorCode
        L9_2 = L9_2.OK
        if L8_2 ~= L9_2 then
          L9_2 = ShowGameTips
          L10_2 = GetS
          L11_2 = 23023
          L10_2, L11_2 = L10_2(L11_2)
          L9_2(L10_2, L11_2)
          return
        end
      end
    end
    L7_2 = openDeveloperStore
    L8_2 = 2
    L7_2(L8_2)
  end
  ::lbl_273::
end

GongNengFrameDeveloperStoreBtn_OnClick = L8_1

function L8_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  CmtWorldDesc = L1_2
  if not A0_2 then
    L1_2 = getglobal
    L2_2 = "GongNengFrameOpenCommentBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
  L1_2 = isEnableNewCommonSystem
  if L1_2 then
    L1_2 = isEnableNewCommonSystem
    L1_2 = L1_2()
    if L1_2 then
      L1_2 = UIEditorDef
      L2_2 = L1_2
      L1_2 = L1_2.isMainUICanShow
      L3_2 = UIEditorDef
      L3_2 = L3_2.TREE_ITEM_TYPE
      L3_2 = L3_2.MAP
      L1_2 = L1_2(L2_2, L3_2)
      if L1_2 then
        L1_2 = G_GetFromMapid
        L1_2 = L1_2()
        L2_2 = AccountManager
        L3_2 = L2_2
        L2_2 = L2_2.findWorldDesc
        L4_2 = L1_2
        L2_2 = L2_2(L3_2, L4_2)
        if L2_2 then
          CmtWorldDesc = L2_2
          if A0_2 then
            L3_2 = A0_2
            L4_2 = CmtWorldDesc
            L3_2(L4_2)
            return
          end
          L3_2 = IsCanShowComment
          L4_2 = CmtWorldDesc
          L3_2 = L3_2(L4_2)
          if L3_2 then
            L3_2 = getglobal
            L4_2 = "GongNengFrameOpenCommentBtn"
            L3_2 = L3_2(L4_2)
            L4_2 = L3_2
            L3_2 = L3_2.Show
            L3_2(L4_2)
            L3_2 = WolrdGameTopBtnLayout
            L3_2()
          end
        else
          L3_2 = ReqMapInfo
          L4_2 = {}
          L5_2 = L1_2
          L4_2[1] = L5_2
          
          function L5_2(A0_3)
            local L1_3, L2_3
            if A0_3 then
              L1_3 = #A0_3
              if 0 < L1_3 then
                L1_3 = CreateWorldDescFromMap
                L2_3 = A0_3[1]
                L1_3 = L1_3(L2_3)
                CmtWorldDesc = L1_3
                L1_3 = callback
                if L1_3 then
                  L1_3 = callback
                  L2_3 = CmtWorldDesc
                  L1_3(L2_3)
                  return
                end
                L1_3 = IsCanShowComment
                L2_3 = CmtWorldDesc
                L1_3 = L1_3(L2_3)
                if L1_3 then
                  L1_3 = getglobal
                  L2_3 = "GongNengFrameOpenCommentBtn"
                  L1_3 = L1_3(L2_3)
                  L2_3 = L1_3
                  L1_3 = L1_3.Show
                  L1_3(L2_3)
                  L1_3 = WolrdGameTopBtnLayout
                  L1_3()
                end
              end
            end
          end
          
          L3_2(L4_2, L5_2)
        end
      end
    end
  end
end

IsShowCommentBtn = L8_1

function L8_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  if A0_2 then
    L1_2 = A0_2.owneruin
    L2_2 = A0_2.realowneruin
    L3_2 = A0_2.OpenSvr
    L4_2 = A0_2.open
    L5_2 = get_game_env
    L5_2 = L5_2()
    L6_2 = L2_2 ~= 0 and L2_2 ~= 1 and L1_2 ~= L2_2
    L7_2 = nil
    if L4_2 == 1 then
      L7_2 = 0
    elseif L4_2 == 2 then
      L7_2 = 1
    end
    if L5_2 < 10 and L4_2 == 1 and not L6_2 and L3_2 == 2 then
      L7_2 = 4
    end
    if L5_2 < 10 and L4_2 == 1 and not L6_2 and L3_2 == 0 then
      L7_2 = 6
    end
    if L7_2 == 0 or L7_2 == 1 then
      L8_2 = true
      return L8_2
    end
    if L6_2 then
      L8_2 = true
      return L8_2
    end
    L8_2 = false
    return L8_2
  end
  L1_2 = false
  return L1_2
end

IsCanShowComment = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  
  function L0_2()
    local L0_3, L1_3, L2_3, L3_3, L4_3, L5_3, L6_3
    L0_3 = CmtWorldDesc
    ArchiveWorldDesc = L0_3
    L0_3 = CmtWorldDesc
    if L0_3 then
      L0_3 = MapRewardClass
      L1_3 = L0_3
      L0_3 = L0_3.SetMapsReward
      L2_3 = CmtWorldDesc
      L2_3 = L2_3.fromowid
      L3_3 = CmtWorldDesc
      L3_3 = L3_3.realowneruin
      L4_3 = CmtWorldDesc
      L4_3 = L4_3.realNickName
      L5_3 = CmtWorldDesc
      L5_3 = L5_3.ownerIconFrame
      L0_3(L1_3, L2_3, L3_3, L4_3, L5_3)
    end
    L0_3 = GetInst
    L1_3 = "MiniUIManager"
    L0_3 = L0_3(L1_3)
    L1_3 = L0_3
    L0_3 = L0_3.OpenUI
    L2_3 = "independentPage"
    L3_3 = "miniui/miniworld/commentSystem"
    L4_3 = "IndependentPageAutoGen"
    L5_3 = {}
    L6_3 = CmtWorldDesc
    L5_3.ArchiveWorldDesc = L6_3
    L0_3(L1_3, L2_3, L3_3, L4_3, L5_3)
  end
  
  L1_2 = standReportEvent
  L2_2 = "1003"
  L3_2 = "MINI_GAMEROOM_GAME_1"
  L4_2 = "Comment"
  L5_2 = "click"
  L1_2(L2_2, L3_2, L4_2, L5_2)
  L1_2 = IsShowCommentBtn
  L2_2 = L0_2
  L1_2(L2_2)
end

GongNengFrameOpenComment_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = ""
  L0_2 = "\229\189\149\229\131\143\228\191\157\229\173\152\230\136\144\229\138\159"
  L1_2 = ShowGameTips
  L2_2 = L0_2
  L3_2 = 3
  L1_2(L2_2, L3_2)
  goto lbl_13
  L0_2 = "\229\189\149\229\131\143\229\173\152\229\130\168\228\189\141\231\189\174\229\183\178\230\187\161\239\188\140\228\191\157\229\173\152\229\164\177\232\180\165"
  L1_2 = ShowGameTips
  L2_2 = L0_2
  L3_2 = 3
  L1_2(L2_2, L3_2)
  ::lbl_13::
end

SaveRecordingVideo = L8_1

function L8_1()
  local L0_2, L1_2
end

GongNengFrameModBtn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "Activity4399Frame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "Activity4399Frame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  else
    L0_2 = getglobal
    L1_2 = "Activity4399Frame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  end
end

GongNengFrameActivity4399Btn_OnClick = L8_1

function L8_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.setUpdateTime
  L2_2 = 0.1
  L0_2(L1_2, L2_2)
  L0_2 = getglobal
  L1_2 = "GongNengFrameTriggerRunTimeInfoBtnBkgRed"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetModAlpha
  L2_2 = true
  L0_2(L1_2, L2_2)
  L0_2 = getglobal
  L1_2 = "GongNengFrameTriggerRunTimeInfoBtnBkgRed"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetColor
  L2_2 = 255
  L3_2 = 74
  L4_2 = 55
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = getglobal
  L1_2 = "GongNengFrameTriggerRunTimeInfoBtnIcon"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetModAlpha
  L2_2 = true
  L0_2(L1_2, L2_2)
  L0_2 = getglobal
  L1_2 = "GongNengFrameTriggerRunTimeInfoBtnIcon"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetColor
  L2_2 = 237
  L3_2 = 237
  L4_2 = 237
  L0_2(L1_2, L2_2, L3_2, L4_2)
end

GongNengFrame_OnLoad = L8_1
L8_1 = 60
L9_1 = 3
L10_1 = 60
L11_1 = 5

function L12_1()
  local L0_2, L1_2, L2_2
  L0_2 = getglobal
  L1_2 = "FriendUIFrameRightChat"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L0_2 = getOfflineChatTime
    L1_2 = arg1
    L0_2 = L0_2 - L1_2
    getOfflineChatTime = L0_2
    L0_2 = getOfflineChatTime
    if L0_2 <= 0 then
      L0_2 = BuddyManager
      L1_2 = L0_2
      L0_2 = L0_2.getOfflineChat
      L0_2(L1_2)
      L0_2 = 60
      getOfflineChatTime = L0_2
    end
  end
  L0_2 = getVipRewardInfoTotalTime
  if 0 <= L0_2 then
    L0_2 = getVipRewardInfoTotalTime
    L1_2 = arg1
    L0_2 = L0_2 - L1_2
    getVipRewardInfoTotalTime = L0_2
    L0_2 = getVipRewardInfoCountdown
    L1_2 = arg1
    L0_2 = L0_2 - L1_2
    getVipRewardInfoCountdown = L0_2
    L0_2 = getVipRewardInfoCountdown
    if L0_2 <= 0 then
      L0_2 = GongNengFrameVipBtnRefresh
      L0_2()
      L0_2 = 3
      getVipRewardInfoCountdown = L0_2
    end
  end
  L0_2 = updateRedTagFrames
  L0_2 = L0_2 - 1
  updateRedTagFrames = L0_2
  L0_2 = updateRedTagFrames
  if L0_2 <= 0 then
    L0_2 = 5
    updateRedTagFrames = L0_2
    L0_2 = false
    L1_2 = getglobal
    L2_2 = "GongNengFrameActivityGNBtnRedTag"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.IsShownSelf
    L1_2 = L1_2(L2_2)
    if not L1_2 then
      L1_2 = getglobal
      L2_2 = "GongNengFrameFriendBtnRedTag"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.IsShownSelf
      L1_2 = L1_2(L2_2)
      if not L1_2 then
        goto lbl_62
      end
    end
    L0_2 = true
    ::lbl_62::
    if L0_2 then
      L1_2 = getglobal
      L2_2 = "GongNengFrameMenuArrowRedTag"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Show
      L1_2(L2_2)
    else
      L1_2 = getglobal
      L2_2 = "GongNengFrameMenuArrowRedTag"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
    end
    L1_2 = WolrdGameTopBtnLayout
    L1_2()
  end
  L0_2 = IsVideoRecording
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = UpdateVideoRecordTime
    L0_2()
  end
end

GongNengFrame_OnUpdate = L12_1
L12_1 = false

function L13_1(A0_2)
  local L1_2
  GNFrame_VipBtnForceHide = A0_2
end

GongNengFrame_SetVipBtnForceHide = L13_1

function L13_1()
  local L0_2, L1_2
  L0_2 = ShowQQVipBtn
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "GongNengFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.IsShown
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "GongNengFrameQQBlueVipBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
    else
      L0_2 = getglobal
      L1_2 = "GongNengFrameQQBlueVipBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
    end
  else
    L0_2 = getglobal
    L1_2 = "GongNengFrameQQBlueVipBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = GongNengFrame_DoLayout
  L0_2()
  L0_2 = GNFrame_VipBtnForceHide
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "GongNengFrameQQBlueVipBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
end

GongNengFrame_OnBtnVisibleChange = L13_1
L13_1 = {}
L14_1 = "GongNengFrameFriendBtn"
L15_1 = "GongNengFrameActivityGNBtn"
L16_1 = "GongNengFrameStoreGNBtn"
L17_1 = "GongNengFrameGameDataBtn"
L18_1 = "GongNengFrameQQBlueVipBtn"
L19_1 = "GongNengFrame7k7kBlueVipBtn"
L20_1 = "GongNengFrameModBtn"
L13_1[1] = L14_1
L13_1[2] = L15_1
L13_1[3] = L16_1
L13_1[4] = L17_1
L13_1[5] = L18_1
L13_1[6] = L19_1
L13_1[7] = L20_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = CountShownObjs
  L1_2 = GongNengFrameMenu_Buttons
  L0_2 = L0_2(L1_2)
  L1_2 = 0
  L2_2 = getglobal
  L3_2 = "GongNengFrameMenu"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.SetSize
  L4_2 = 73
  L5_2 = L0_2 + 1
  L6_2 = 80 + L1_2
  L5_2 = L5_2 * L6_2
  L5_2 = L5_2 - 10
  L2_2(L3_2, L4_2, L5_2)
  L2_2 = DoLayout_ListV_InContainer
  L3_2 = "GongNengFrameMenu"
  L4_2 = GongNengFrameMenu_Buttons
  L5_2 = 70
  L6_2 = L1_2
  L2_2(L3_2, L4_2, L5_2, L6_2)
end

GongNengFrame_DoLayout = L14_1

function L14_1(A0_2)
  local L1_2, L2_2, L3_2
  if A0_2 then
    L1_2 = getglobal
    L2_2 = "GongNengFrameMenuArrowNormal"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetTexUV
    L3_2 = "img_icon_board"
    L1_2(L2_2, L3_2)
    L1_2 = getglobal
    L2_2 = "GongNengFrameMenuArrowPushedBG"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetTexUV
    L3_2 = "img_icon_board"
    L1_2(L2_2, L3_2)
    L1_2 = getglobal
    L2_2 = "GongNengFrameMenu"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = GongNengFrame_DoLayout
    L1_2()
  else
    L1_2 = getglobal
    L2_2 = "GongNengFrameMenuArrowNormal"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetTexUV
    L3_2 = "img_icon_board"
    L1_2(L2_2, L3_2)
    L1_2 = getglobal
    L2_2 = "GongNengFrameMenuArrowPushedBG"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetTexUV
    L3_2 = "img_icon_board"
    L1_2(L2_2, L3_2)
    L1_2 = getglobal
    L2_2 = "GongNengFrameMenu"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
end

SwitchGongNengFrameMenu = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = standReportEvent
  L1_2 = "1003"
  L2_2 = "MINI_GAMEOPEN_GAME_1"
  L3_2 = "MoreTelescopicBar"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = getglobal
  L1_2 = "GongNengFrameMenu"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = SwitchGongNengFrameMenu
    L1_2 = false
    L0_2(L1_2)
  else
    L0_2 = SwitchGongNengFrameMenu
    L1_2 = true
    L0_2(L1_2)
    L0_2 = {}
    L1_2 = "-"
    L2_2 = "Friend"
    L3_2 = "Activity"
    L4_2 = "Shop"
    L0_2[1] = L1_2
    L0_2[2] = L2_2
    L0_2[3] = L3_2
    L0_2[4] = L4_2
    L1_2 = ipairs
    L2_2 = L0_2
    L1_2, L2_2, L3_2 = L1_2(L2_2)
    for L4_2, L5_2 in L1_2, L2_2, L3_2 do
      L6_2 = standReportEvent
      L7_2 = "1003"
      L8_2 = "MORE_TELESCOPIC_BAR"
      L9_2 = L5_2
      L10_2 = "view"
      L6_2(L7_2, L8_2, L9_2, L10_2)
    end
    L1_2 = GetInst
    L2_2 = "SpringFestivalManager"
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = GetInst
      L2_2 = "SpringFestivalManager"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SendInfo
      L1_2(L2_2)
    end
  end
end

GongNengFrameMenuArrow_OnClick = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = ClientCurGame
  L1_2 = L0_2
  L0_2 = L0_2.isInGame
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = CurWorld
    if L0_2 then
      L0_2 = CurWorld
      L1_2 = L0_2
      L0_2 = L0_2.getOWID
      L0_2 = L0_2(L1_2)
      L1_2 = {}
      L1_2.owid = L0_2
      L2_2 = GetInst
      L3_2 = "UIManager"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.Open
      L4_2 = "DeveloperRuntimeInfo"
      L5_2 = L1_2
      L2_2(L3_2, L4_2, L5_2)
    end
  end
end

GongNengFrameTriggerRunTimeInfoBtn_OnClick = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = {}
  L0_2.disableOperateUI = true
  L1_2 = GetInst
  L2_2 = "UIManager"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Open
  L3_2 = "scriptprint"
  L4_2 = L0_2
  L1_2(L2_2, L3_2, L4_2)
end

GongNengFrameTriggerPrintLogBtn_OnClick = L14_1

function L14_1(A0_2, A1_2)
  local L2_2, L3_2
  if A0_2 and A1_2 then
    L2_2 = GongNengFrameTriggerRunTimeInfoBtn_UpdateState
    L3_2 = true
    L2_2(L3_2)
  end
end

GongNengFrameTriggerRunTimeInfoBtn_ErrorCallback = L14_1

function L14_1(A0_2)
  local L1_2, L2_2, L3_2
  L1_2 = getglobal
  L2_2 = "GongNengFrameTriggerRunTimeInfoBtnBkgRed"
  L1_2 = L1_2(L2_2)
  if A0_2 then
    L3_2 = L1_2
    L2_2 = L1_2.Show
    L2_2(L3_2)
  else
    L3_2 = L1_2
    L2_2 = L1_2.Hide
    L2_2(L3_2)
  end
end

GongNengFrameTriggerRunTimeInfoBtn_UpdateState = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2
  L0_2 = {}
  L1_2 = "GongNengFrameTeamBtn"
  L2_2 = "GongNengFrameRuleSetGNBtn"
  L3_2 = "GongNengFrameModelLibBtn"
  L4_2 = "GongNengFrameScreenshotBtn"
  L5_2 = "GongNengFramePluginLibBtn"
  L6_2 = "GongNengFrameDeveloperStoreBtn"
  L7_2 = "GongNengFrameOpenCommentBtn"
  L8_2 = "GongNengFrameTriggerRunTimeInfoBtn"
  L9_2 = "GongNengFrameTriggerPrintLogBtn"
  L10_2 = "GongNengFrameDeveloperCodeBtn"
  L11_2 = "GongNengFrameUILibBtn"
  L12_2 = "GongNengFrameOpenCameraModeBtn"
  L13_2 = "GongNengFrameOpenWikiBtn"
  L0_2[1] = L1_2
  L0_2[2] = L2_2
  L0_2[3] = L3_2
  L0_2[4] = L4_2
  L0_2[5] = L5_2
  L0_2[6] = L6_2
  L0_2[7] = L7_2
  L0_2[8] = L8_2
  L0_2[9] = L9_2
  L0_2[10] = L10_2
  L0_2[11] = L11_2
  L0_2[12] = L12_2
  L0_2[13] = L13_2
  L1_2 = {}
  L1_2.GongNengFrameTeamBtn = 1
  L1_2.GongNengFrameDeveloperStoreBtn = 2
  L1_2.GongNengFrameOpenCameraModeBtn = 2
  L2_2 = 12
  L3_2 = -240
  L4_2 = RoomInteractiveData
  if L4_2 then
    L4_2 = RoomInteractiveData
    L5_2 = L4_2
    L4_2 = L4_2.IsSocialHallRoom
    L4_2 = L4_2(L5_2)
    if L4_2 then
      L3_2 = -62
      L4_2 = 1
      L5_2 = #L0_2
      L6_2 = 1
      for L7_2 = L4_2, L5_2, L6_2 do
        L8_2 = L0_2[L7_2]
        L9_2 = getglobal
        L10_2 = L8_2
        L9_2 = L9_2(L10_2)
        if L9_2 then
          L10_2 = L1_2[L8_2]
          if L10_2 == 1 then
            L11_2 = L9_2
            L10_2 = L9_2.Show
            L10_2(L11_2)
          else
            L10_2 = L1_2[L8_2]
            if not L10_2 then
              L11_2 = L9_2
              L10_2 = L9_2.Hide
              L10_2(L11_2)
            end
          end
        end
      end
  end
  else
    L4_2 = 1
    L5_2 = #L0_2
    L6_2 = 1
    for L7_2 = L4_2, L5_2, L6_2 do
      L8_2 = L0_2[L7_2]
      L9_2 = getglobal
      L10_2 = L8_2
      L9_2 = L9_2(L10_2)
      if L9_2 then
        L10_2 = L1_2[L8_2]
        if L10_2 == 1 then
          L11_2 = L9_2
          L10_2 = L9_2.Hide
          L10_2(L11_2)
        end
      end
    end
  end
  L4_2 = 1
  L5_2 = #L0_2
  L6_2 = 1
  for L7_2 = L4_2, L5_2, L6_2 do
    L8_2 = L0_2[L7_2]
    L9_2 = getglobal
    L10_2 = L8_2
    L9_2 = L9_2(L10_2)
    if L9_2 then
      L11_2 = L9_2
      L10_2 = L9_2.IsShown
      L10_2 = L10_2(L11_2)
      if L10_2 then
        L11_2 = L9_2
        L10_2 = L9_2.SetPoint
        L12_2 = "topright"
        L13_2 = "GongNengFrame"
        L14_2 = "topright"
        L15_2 = L3_2
        L16_2 = L2_2
        L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
        L3_2 = L3_2 - 61
      end
    end
  end
end

WolrdGameTopBtnLayout = L14_1

function L14_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = IsUGCEditMode
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = CurWorld
    if L1_2 then
      L1_2 = CurWorld
      L2_2 = L1_2
      L1_2 = L1_2.isGameMakerMode
      L1_2 = L1_2(L2_2)
      if L1_2 then
        return
      end
    end
  end
  L1_2 = ""
  L2_2 = IsRoomOwner
  L2_2 = L2_2()
  if not L2_2 then
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.getMultiPlayer
    L2_2 = L2_2(L3_2)
    if L2_2 ~= 0 then
      goto lbl_26
    end
  end
  L1_2 = "1003"
  goto lbl_27
  ::lbl_26::
  L1_2 = "1001"
  ::lbl_27::
  if A0_2 == "click" then
    L2_2 = standReportEvent
    L3_2 = L1_2
    L4_2 = "MINI_GAMEOPEN_GAME_1"
    L5_2 = "CameraButton"
    L6_2 = A0_2
    L2_2(L3_2, L4_2, L5_2, L6_2)
  end
end

GongNengFrame_ReportEventCameraButton = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = print
  L1_2 = "call GongNengFrame_OnShow"
  L0_2(L1_2)
  L0_2 = isEducationalVersion
  if L0_2 then
    L0_2 = ClientCurGame
    if not L0_2 then
      return
    end
  end
  L0_2 = ClientCurGame
  if not L0_2 then
    return
  end
  L0_2 = ClientCurGame
  if L0_2 then
    L0_2 = ClientCurGame
    L1_2 = L0_2
    L0_2 = L0_2.isInGame
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = CurWorld
      if L0_2 then
        L0_2 = CurWorld
        L1_2 = L0_2
        L0_2 = L0_2.getOWID
        L0_2 = L0_2(L1_2)
        L1_2 = NewbieWorldId
        if L0_2 ~= L1_2 then
          L0_2 = CurWorld
          L1_2 = L0_2
          L0_2 = L0_2.getOWID
          L0_2 = L0_2(L1_2)
          L1_2 = NewbieWorldId2
          if L0_2 ~= L1_2 then
            goto lbl_44
          end
        end
        L0_2 = getglobal
        L1_2 = "GongNengFrame"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.Hide
        L0_2(L1_2)
        return
      end
    end
  end
  ::lbl_44::
  L0_2 = GetIWorldConfig
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.getGameData
  L2_2 = "hideui"
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 == 1 then
    L0_2 = ClientCurGame
    L1_2 = L0_2
    L0_2 = L0_2.isInGame
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "GongNengFrame"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      return
    end
  end
  L0_2 = IsMiniLobbyShown
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "GongNengFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    return
  end
  L0_2 = IsUGCEditing
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = UGCModeMgr
    L1_2 = L0_2
    L0_2 = L0_2.GetGameType
    L0_2 = L0_2(L1_2)
    L1_2 = UGCGAMETYPE_BUILD
    if L0_2 == L1_2 then
      L0_2 = GetInst
      L1_2 = "MiniUIManager"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.GetCtrl
      L2_2 = "ResourceBagMain"
      L0_2 = L0_2(L1_2, L2_2)
      if L0_2 then
        L2_2 = L0_2
        L1_2 = L0_2.IsBagShown
        L1_2 = L1_2(L2_2)
        if L1_2 then
          L1_2 = getglobal
          L2_2 = "GongNengFrame"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Hide
          L1_2(L2_2)
        end
      end
    end
  end
  L0_2 = getglobal
  L1_2 = "GongNengFrameMenuArrow"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  L0_2 = IsShowCommentBtn
  L0_2()
  L0_2 = getglobal
  L1_2 = "GongNengFrameStoreGNBtnUVAnimationTex"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetUVAnimation
  L2_2 = 200
  L3_2 = true
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = getglobal
  L1_2 = "GongNengFrameStoreGNBtnUVAnimationTex"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.GetAppId
  L0_2 = L0_2(L1_2)
  if L0_2 ~= 121 then
    L0_2 = GetClientInfo
    L0_2 = L0_2()
    L1_2 = L0_2
    L0_2 = L0_2.GetAppId
    L0_2 = L0_2(L1_2)
    if L0_2 ~= 122 then
      L0_2 = isQQGamePc
      L0_2 = L0_2()
      if not L0_2 then
        goto lbl_139
      end
    end
  end
  L0_2 = getglobal
  L1_2 = "GongNengFrameGameDataBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  ::lbl_139::
  L0_2 = ClientCurGame
  L1_2 = L0_2
  L0_2 = L0_2.isInGame
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = ShowDeveloperStoreBtn
    L0_2()
  end
  L0_2 = GongNengFrameDeveloperCodeBtn_Show
  L0_2()
  L0_2 = IsShowVip7k7kBtn
  L1_2 = getglobal
  L2_2 = "GongNengFrame7k7kBlueVipBtn"
  L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L1_2(L2_2)
  L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L0_2 = refreshAdMarket
  L0_2()
  L0_2 = GongNengFrame_OnBtnVisibleChange
  L0_2()
  L0_2 = getglobal
  L1_2 = "GongNengFrameQQBlueVipBtnUVAnimationTex"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetUVAnimation
  L2_2 = 200
  L3_2 = true
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = GongNengFrameVipBtnRefresh
  L0_2()
  L0_2 = false
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getCurWorldDesc
  L1_2 = L1_2(L2_2)
  L2_2 = ClientCurGame
  if L2_2 then
    L2_2 = ClientCurGame
    L3_2 = L2_2
    L2_2 = L2_2.isInGame
    L2_2 = L2_2(L3_2)
    if L2_2 then
      L2_2 = CurWorld
      if L2_2 then
        L2_2 = CurWorld
        L3_2 = L2_2
        L2_2 = L2_2.isGameMakerMode
        L2_2 = L2_2(L3_2)
        if L2_2 then
          L2_2 = AccountManager
          L3_2 = L2_2
          L2_2 = L2_2.getMultiPlayer
          L2_2 = L2_2(L3_2)
          if L2_2 == 0 and L1_2 then
            L2_2 = L1_2.realowneruin
            L3_2 = AccountManager
            L4_2 = L3_2
            L3_2 = L3_2.getUin
            L3_2 = L3_2(L4_2)
            if L2_2 == L3_2 then
              L2_2 = L1_2.worldtype
              if L2_2 ~= 9 then
                L0_2 = true
              end
            end
          end
        end
      end
    end
  end
  L2_2 = IsInHomeLandMap
  L2_2 = L2_2()
  if L2_2 then
    L0_2 = false
  end
  L2_2 = CurWorld
  if L2_2 then
    L2_2 = CurWorld
    L3_2 = L2_2
    L2_2 = L2_2.isGodMode
    L2_2 = L2_2(L3_2)
    if L2_2 then
      L2_2 = getglobal
      L3_2 = "GongNengFrameModelLibBtn"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.Show
      L2_2(L3_2)
      if L0_2 then
        L2_2 = getglobal
        L3_2 = "GongNengFrameModelLibBtn"
        L2_2 = L2_2(L3_2)
        L3_2 = L2_2
        L2_2 = L2_2.SetPoint
        L4_2 = "right"
        L5_2 = "GongNengFrameRuleSetGNBtn"
        L6_2 = "left"
        L7_2 = -7
        L8_2 = 0
        L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
      else
        L2_2 = getglobal
        L3_2 = "GongNengFrameModelLibBtn"
        L2_2 = L2_2(L3_2)
        L3_2 = L2_2
        L2_2 = L2_2.SetPoint
        L4_2 = "right"
        L5_2 = "GongNengFrameRuleSetGNBtn"
        L6_2 = "right"
        L7_2 = -7
        L8_2 = 0
        L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
      end
  end
  else
    L2_2 = getglobal
    L3_2 = "GongNengFrameModelLibBtn"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Hide
    L2_2(L3_2)
  end
  L2_2 = CurWorld
  if L2_2 then
    L2_2 = CurWorld
    L3_2 = L2_2
    L2_2 = L2_2.isGameMakerMode
    L2_2 = L2_2(L3_2)
    if L2_2 then
      L2_2 = GongNengFrameUILibBtn_Show
      L2_2()
  end
  else
    L2_2 = getglobal
    L3_2 = "GongNengFrameUILibBtn"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Hide
    L2_2(L3_2)
  end
  L2_2 = getglobal
  L3_2 = "GongNengFrameModelLibBtn"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.IsShown
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L2_2 = getglobal
    L3_2 = "GongNengFrameScreenshotBtn"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.SetPoint
    L4_2 = "right"
    L5_2 = "GongNengFrameModelLibBtn"
    L6_2 = "left"
    L7_2 = -7
    L8_2 = 0
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
  elseif L0_2 then
    L2_2 = getglobal
    L3_2 = "GongNengFrameScreenshotBtn"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.SetPoint
    L4_2 = "right"
    L5_2 = "GongNengFrameRuleSetGNBtn"
    L6_2 = "right"
    L7_2 = -7
    L8_2 = 0
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
  else
    L2_2 = getglobal
    L3_2 = "GongNengFrameScreenshotBtn"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.SetPoint
    L4_2 = "right"
    L5_2 = "GongNengFrameRuleSetGNBtn"
    L6_2 = "right"
    L7_2 = -7
    L8_2 = 0
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
  end
  L2_2 = FristScreenshotRedTagTips
  if L2_2 then
    L2_2 = getglobal
    L3_2 = "GongNengFrameScreenshotBtnRedTag"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Show
    L2_2(L3_2)
  else
    L2_2 = getglobal
    L3_2 = "GongNengFrameScreenshotBtnRedTag"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Hide
    L2_2(L3_2)
  end
  L2_2 = UIEditorDef
  L3_2 = L2_2
  L2_2 = L2_2.isMainUICanShow
  L4_2 = UIEditorDef
  L4_2 = L4_2.TREE_ITEM_TYPE
  L4_2 = L4_2.MAP
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L2_2 = getglobal
    L3_2 = "GongNengFrameScreenshotBtn"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Show
    L2_2(L3_2)
    L2_2 = getglobal
    L3_2 = "GongNengFrameOpenCameraModeBtn"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Show
    L2_2(L3_2)
  end
  L2_2 = RentPermitCtrl
  L2_2 = L2_2.rentRoomInfo
  L3_2 = CurWorld
  if L3_2 then
    L3_2 = CurWorld
    L4_2 = L3_2
    L3_2 = L3_2.getOWID
    L3_2 = L3_2(L4_2)
    if L3_2 then
      goto lbl_350
    end
  end
  L3_2 = 0
  ::lbl_350::
  L4_2 = L2_2.isCloudArchive
  if not L4_2 then
    L4_2 = IsNewbieWorld
    L5_2 = L3_2
    L4_2 = L4_2(L5_2)
    if not L4_2 then
      goto lbl_378
    end
  end
  L4_2 = getglobal
  L5_2 = "GongNengFrameScreenshotBtn"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "GongNengFrameOpenCommentBtn"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "GongNengFrameDeveloperStoreBtn"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "GongNengFrameDeveloperStoreBtnRedTag"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  ::lbl_378::
  L4_2 = ShowVideoRecordBtn
  L4_2()
  L4_2 = RefreshLobbyMiniBaseDrainageBt
  L4_2()
  L4_2 = getglobal
  L5_2 = "GongNengFrameTriggerRunTimeInfoBtn"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = CurWorld
  if L4_2 then
    L4_2 = CurWorld
    L5_2 = L4_2
    L4_2 = L4_2.isGameMakerRunMode
    L4_2 = L4_2(L5_2)
    if L4_2 then
      L4_2 = IsNewbieWorld
      L5_2 = WorldMgr
      L6_2 = L5_2
      L5_2 = L5_2.getWorldId
      L5_2, L6_2, L7_2, L8_2, L9_2 = L5_2(L6_2)
      L4_2 = L4_2(L5_2, L6_2, L7_2, L8_2, L9_2)
      if not L4_2 then
        L4_2 = ScriptSupportDebug
        if L4_2 then
          L4_2 = ScriptSupportDebug
          L5_2 = L4_2
          L4_2 = L4_2.getDebugOnOff
          L4_2 = L4_2(L5_2)
          if L4_2 then
            L4_2 = getglobal
            L5_2 = "GongNengFrameTriggerRunTimeInfoBtn"
            L4_2 = L4_2(L5_2)
            L5_2 = L4_2
            L4_2 = L4_2.Show
            L4_2(L5_2)
            L4_2 = GongNengFrameTriggerRunTimeInfoBtn_UpdateState
            L5_2 = false
            L4_2(L5_2)
            L4_2 = ScriptSupportDebug
            L5_2 = L4_2
            L4_2 = L4_2.setCallback_errorlog
            L6_2 = GongNengFrameTriggerRunTimeInfoBtn_ErrorCallback
            L4_2(L5_2, L6_2)
          end
        end
      end
    end
  end
  L4_2 = getglobal
  L5_2 = "GongNengFrameTriggerPrintLogBtn"
  L4_2 = L4_2(L5_2)
  L6_2 = L4_2
  L5_2 = L4_2.Hide
  L5_2(L6_2)
  L5_2 = CurWorld
  if L5_2 then
    L5_2 = CurWorld
    L6_2 = L5_2
    L5_2 = L5_2.isGameMakerRunMode
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L5_2 = IsRoomOwner
      L5_2 = L5_2()
      if not L5_2 then
        L5_2 = AccountManager
        L6_2 = L5_2
        L5_2 = L5_2.getMultiPlayer
        L5_2 = L5_2(L6_2)
        if L5_2 ~= 0 then
          goto lbl_453
        end
      end
      L5_2 = GetClientInfo
      L5_2 = L5_2()
      L6_2 = L5_2
      L5_2 = L5_2.getApiId
      L5_2 = L5_2(L6_2)
      goto lbl_453
      if L5_2 == 999 then
        L7_2 = L4_2
        L6_2 = L4_2.Show
        L6_2(L7_2)
      end
    end
  end
  ::lbl_453::
  L5_2 = AccountManager
  L5_2 = L5_2.check_standalone
  if L5_2 then
    L5_2 = AccountManager
    L6_2 = L5_2
    L5_2 = L5_2.check_standalone
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L5_2 = HideGameGongNengBtn
      L5_2()
    end
  end
  L5_2 = CurWorld
  if L5_2 then
    L5_2 = nil
    L6_2 = CurWorld
    L7_2 = L6_2
    L6_2 = L6_2.isSurviveMode
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = WikiConfigEnum
      L5_2 = L6_2.SurvivalModel
    else
      L6_2 = CurWorld
      L7_2 = L6_2
      L6_2 = L6_2.isCreativeMode
      L6_2 = L6_2(L7_2)
      if L6_2 then
        L6_2 = WikiConfigEnum
        L5_2 = L6_2.CreateModel
      else
        L6_2 = CurWorld
        L7_2 = L6_2
        L6_2 = L6_2.isGameMakerMode
        L6_2 = L6_2(L7_2)
        if L6_2 then
          L6_2 = WikiConfigEnum
          L5_2 = L6_2.DevelopeEditModel
        else
          L6_2 = CurWorld
          L7_2 = L6_2
          L6_2 = L6_2.isGameMakerRunMode
          L6_2 = L6_2(L7_2)
          if L6_2 then
            L6_2 = WikiConfigEnum
            L5_2 = L6_2.DevelopePlayModel
          end
        end
      end
    end
    if L5_2 then
      L6_2 = IsOpenWikiBtnShow
      L7_2 = L5_2
      L6_2 = L6_2(L7_2)
      if L6_2 then
        L6_2 = IsNewbieWorld
        L7_2 = CurWorld
        L8_2 = L7_2
        L7_2 = L7_2.getOWID
        L7_2, L8_2, L9_2 = L7_2(L8_2)
        L6_2 = L6_2(L7_2, L8_2, L9_2)
        if not L6_2 then
          L6_2 = getglobal
          L7_2 = "GongNengFrameOpenWikiBtn"
          L6_2 = L6_2(L7_2)
          L7_2 = L6_2
          L6_2 = L6_2.Show
          L6_2(L7_2)
      end
    end
    else
      L6_2 = getglobal
      L7_2 = "GongNengFrameOpenWikiBtn"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Hide
      L6_2(L7_2)
    end
  end
  L5_2 = WolrdGameTopBtnLayout
  L5_2()
  L5_2 = IsUGCEditMode
  L5_2 = L5_2()
  if not L5_2 then
    L5_2 = IsUIFrameShown
    L6_2 = "ToolModeFrame"
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L5_2 = GetInst
      L6_2 = "UIManager"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.Close
      L7_2 = "ToolModeFrame"
      L5_2(L6_2, L7_2)
    end
    if L0_2 then
      L5_2 = print
      L6_2 = "\230\152\190\231\164\186\229\183\165\229\133\183\230\168\161\229\188\143\231\149\140\233\157\162:"
      L5_2(L6_2)
      L5_2 = {}
      L5_2.disableOperateUI = true
      L6_2 = GetInst
      L7_2 = "UIManager"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Open
      L8_2 = "ToolModeFrame"
      L9_2 = L5_2
      L6_2(L7_2, L8_2, L9_2)
    end
    L5_2 = gIsSingleGame
    if L5_2 then
      L5_2 = getglobal
      L6_2 = "GongNengFrameScreenshotBtn"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.Hide
      L5_2(L6_2)
      L5_2 = getglobal
      L6_2 = "GongNengFrameOpenCameraModeBtn"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.Hide
      L5_2(L6_2)
      L5_2 = getglobal
      L6_2 = "GongNengFrameMenuArrow"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.Hide
      L5_2(L6_2)
    end
  end
  L5_2 = GongNengFramePluginPkgTipsShow
  L5_2()
  L5_2 = IsInCloudArchiveMap
  L5_2 = L5_2()
  if L5_2 then
    L5_2 = getglobal
    L6_2 = "GongNengFrameOpenCameraModeBtn"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
  end
  L5_2 = MiniBaseManager
  L6_2 = L5_2
  L5_2 = L5_2.isMiniBaseGame
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = getglobal
    L6_2 = "GongNengFrameScreenshotBtn"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
    L5_2 = getglobal
    L6_2 = "GongNengFrameOpenCameraModeBtn"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
    L5_2 = getglobal
    L6_2 = "GongNengFrameMenuArrow"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
  end
  L5_2 = isEducationalVersion
  if L5_2 then
    L5_2 = RefreshLobbyFrameForEdu
    L5_2()
  end
  L5_2 = GetInst
  L6_2 = "UGCCommon"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.UIEnterWorldShow
  L5_2(L6_2)
  L5_2 = ShowUILibCheckFrame
  L5_2()
  L5_2 = getglobal
  L6_2 = "PlayerArchiveSlots"
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L7_2 = L5_2
    L6_2 = L5_2.IsShown
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = GetInst
      L7_2 = "UIManager"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Close
      L8_2 = "PlayerArchiveSlots"
      L6_2(L7_2, L8_2)
    end
  end
  L6_2 = getglobal
  L7_2 = "GongNengFrameSettingBtn"
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.Show
  L6_2(L7_2)
  L6_2 = RoomInteractiveData
  if L6_2 then
    L6_2 = RoomInteractiveData
    L7_2 = L6_2
    L6_2 = L6_2.IsSocialHallRoom
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = getglobal
      L7_2 = "GongNengFrameDeveloperStoreBtn"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Hide
      L6_2(L7_2)
      L6_2 = getglobal
      L7_2 = "GongNengFrameSettingBtn"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Hide
      L6_2(L7_2)
      L6_2 = getglobal
      L7_2 = "GongNengFrameMenuArrow"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Hide
      L6_2(L7_2)
      L6_2 = GetInst
      L7_2 = "SocialHallDataMgr"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.ShowSocialView
      L6_2(L7_2)
      L6_2 = WolrdGameTopBtnLayout
      L6_2()
      L6_2 = SocialHallActivityManager
      L7_2 = L6_2
      L6_2 = L6_2.OnEnterSocialHall
      L6_2(L7_2)
  end
  else
    L6_2 = threadpool
    L7_2 = L6_2
    L6_2 = L6_2.work
    
    function L8_2()
      local L0_3, L1_3
      L0_3 = DealDeveloperStoreBtn
      L0_3()
      L0_3 = WolrdGameTopBtnLayout
      L0_3()
    end
    
    L6_2(L7_2, L8_2)
  end
  L6_2 = checkRoomExitBtnConditions
  L6_2 = L6_2()
  if not L6_2 then
    L6_2 = IsStandAloneMode
    L6_2 = L6_2()
    if not L6_2 then
      goto lbl_687
    end
  end
  L6_2 = print
  L7_2 = "exitBtnCfg showFontExit"
  L6_2(L7_2)
  L6_2 = ShowFontExitBtnInMap
  L6_2()
  ::lbl_687::
  L6_2 = WolrdGameTopBtnLayout
  L6_2()
end

GongNengFrame_OnShow = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = getglobal
  L1_2 = "GongNengFrameExitBtn"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L1_2 = PixelMapInterface
    L2_2 = L1_2
    L1_2 = L1_2.UseNewSmallMap
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L2_2 = L0_2
      L1_2 = L0_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -2
      L7_2 = 12
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameSettingBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -2
      L7_2 = 70
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameMenuArrow"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -2
      L7_2 = 134
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "PlayAchievementBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -2
      L7_2 = 198
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "AdventureNoteBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -2
      L7_2 = 201
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameMenu"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "top"
      L4_2 = "GongNengFrame"
      L5_2 = "topright"
      L6_2 = -38
      L7_2 = 135
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "InteractiveBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "GongNengFrame"
      L5_2 = "topright"
      L6_2 = -39
      L7_2 = 243
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "MultiChatBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "center"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -138
      L7_2 = 271
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "ChangeViewBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -73
      L7_2 = 201
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "MicSwitchBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -204
      L7_2 = 125
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "GVoiceJoinRoomBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -200
      L7_2 = 125
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
    else
      L2_2 = L0_2
      L1_2 = L0_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -17
      L7_2 = 12
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameSettingBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "GongNengFrame"
      L5_2 = "topright"
      L6_2 = -17
      L7_2 = 70
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameMenuArrow"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "GongNengFrame"
      L5_2 = "topright"
      L6_2 = -17
      L7_2 = 134
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "PlayAchievementBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "GongNengFrame"
      L5_2 = "topright"
      L6_2 = -17
      L7_2 = 198
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "GongNengFrameMenu"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "top"
      L4_2 = "GongNengFrame"
      L5_2 = "topright"
      L6_2 = -47
      L7_2 = 135
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "InteractiveBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "GongNengFrame"
      L5_2 = "topright"
      L6_2 = -79
      L7_2 = 198
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "MultiChatBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "center"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -170
      L7_2 = 225
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "ChangeViewBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -83
      L7_2 = 140
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "AdventureNoteBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -17
      L7_2 = 198
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "MicSwitchBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -210
      L7_2 = 125
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
      L1_2 = getglobal
      L2_2 = "GVoiceJoinRoomBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -240
      L7_2 = 125
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
    end
    L1_2 = RoomInteractiveData
    L2_2 = L1_2
    L1_2 = L1_2.IsSocialHallRoom
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "ChangeViewBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.SetPoint
      L3_2 = "topright"
      L4_2 = "PlayMainFrame"
      L5_2 = "topright"
      L6_2 = -42
      L7_2 = 216
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
    end
    L1_2 = getglobal
    L2_2 = "Compass"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetPoint
    L3_2 = "topright"
    L4_2 = "PlayMainFrame"
    L5_2 = "topright"
    L6_2 = -23
    L7_2 = 0
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
  end
end

ShowFontExitBtnInMap = L14_1

function L14_1()
  local L0_2, L1_2
  L0_2 = ClientCurGame
  if L0_2 then
    L0_2 = GetSSTimer
    L0_2 = L0_2()
    if L0_2 <= 0 then
      L0_2 = ClientCurGame
      L1_2 = L0_2
      L0_2 = L0_2.isInGame
      L0_2 = L0_2(L1_2)
      if L0_2 then
        L0_2 = SetSSTimerUI
        L0_2()
    end
    else
      L0_2 = ClientCurGame
      L1_2 = L0_2
      L0_2 = L0_2.isInGame
      L0_2 = L0_2(L1_2)
      if not L0_2 then
        L0_2 = SetSSTimerUI
        L0_2()
      end
    end
  end
  L0_2 = getglobal
  L1_2 = "GongNengFrameDeveloperStoreBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = GetInst
  L1_2 = "SocialHallDataMgr"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = GetInst
    L1_2 = "SocialHallDataMgr"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.QuitSocialView
    L0_2(L1_2)
  end
end

GongNengFrame_OnHide = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = Log
  L1_2 = "stage="
  L2_2 = ClientCurGame
  L3_2 = L2_2
  L2_2 = L2_2.getName
  L2_2 = L2_2(L3_2)
  L1_2 = L1_2 .. L2_2
  L0_2(L1_2)
  L0_2 = ClientCurGame
  L1_2 = L0_2
  L0_2 = L0_2.getName
  L0_2 = L0_2(L1_2)
  if L0_2 == "MainMenuStage" then
    L0_2 = WWW_get_cf_info
    L0_2()
  end
  L0_2 = IsEnableNewAccountSystem
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = LoginMainUIInit
    L0_2()
  end
  L0_2 = ActivityMainCtrl
  L1_2 = L0_2
  L0_2 = L0_2.CheckRedTag
  L0_2(L1_2)
  L0_2 = PhtoneBindingAwardClass
  if L0_2 then
    L0_2 = PhtoneBindingAwardClass
    L1_2 = L0_2
    L0_2 = L0_2.UpdatePhtoneBindingRedTag
    L0_2(L1_2)
  end
end

refreshAdMarket = L14_1

function L14_1()
  local L0_2, L1_2, L2_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getCurWorldDesc
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L1_2 = L0_2.OpenCode
    if L1_2 then
      L1_2 = L0_2.OpenCode
      if L1_2 == 1 then
        L1_2 = AccountManager
        L2_2 = L1_2
        L1_2 = L1_2.getMultiPlayer
        L1_2 = L1_2(L2_2)
        if not (0 < L1_2) then
          L1_2 = getglobal
          L2_2 = "GongNengFrameDeveloperCodeBtn"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Show
          L1_2(L2_2)
      end
    end
    else
      L1_2 = getglobal
      L2_2 = "GongNengFrameDeveloperCodeBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
    end
  end
end

GongNengFrameDeveloperCodeBtn_Show = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = {}
  L1_2 = CurWorld
  L2_2 = L1_2
  L1_2 = L1_2.getOWID
  L1_2 = L1_2(L2_2)
  L0_2.owid = L1_2
  L1_2 = GetInst
  L2_2 = "MiniUIManager"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.OpenUI
  L3_2 = "developerScriptEditor"
  L4_2 = "miniui/miniworld/ugc_developerScriptEdtior"
  L5_2 = "DeveloperScriptEditorAutoGen"
  L6_2 = L0_2
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
end

GongNengFrameDeveloperCodeBtn_OnClick = L14_1

function L14_1()
  local L0_2, L1_2
  L0_2 = UIEditorDef
  if L0_2 then
    L0_2 = UIEditorDef
    L1_2 = L0_2
    L0_2 = L0_2.gongNengBtnSwitch
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "GongNengFrameUILibBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
    end
  end
end

GongNengFrameUILibBtn_Show = L14_1

function L14_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = standReportEvent
  L1_2 = "1003"
  L2_2 = "MINI_GAMEROOM_GAME_1"
  L3_2 = "UIedit"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = GetInst
  L1_2 = "ResourceDataManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetIsFromLobby
  L2_2 = ResourceCenterOpenFrom
  L2_2 = L2_2.FromMap
  L0_2(L1_2, L2_2)
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Open
  L2_2 = "ResourceCenter"
  L3_2 = {}
  L3_2.UpdateView = true
  L3_2.SelectUILib = true
  L0_2(L1_2, L2_2, L3_2)
end

GongNengFrameUILibBtn_OnClick = L14_1

function L14_1()
  local L0_2, L1_2, L2_2
  L0_2 = CurWorld
  if L0_2 then
    L0_2 = nil
    L1_2 = CurWorld
    L2_2 = L1_2
    L1_2 = L1_2.isSurviveMode
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = WikiConfigEnum
      L0_2 = L1_2.SurvivalModel
    else
      L1_2 = CurWorld
      L2_2 = L1_2
      L1_2 = L1_2.isCreativeMode
      L1_2 = L1_2(L2_2)
      if L1_2 then
        L1_2 = WikiConfigEnum
        L0_2 = L1_2.CreateModel
      else
        L1_2 = CurWorld
        L2_2 = L1_2
        L1_2 = L1_2.isGameMakerMode
        L1_2 = L1_2(L2_2)
        if L1_2 then
          L1_2 = WikiConfigEnum
          L0_2 = L1_2.DevelopeEditModel
        else
          L1_2 = CurWorld
          L2_2 = L1_2
          L1_2 = L1_2.isGameMakerRunMode
          L1_2 = L1_2(L2_2)
          if L1_2 then
            L1_2 = WikiConfigEnum
            L0_2 = L1_2.DevelopePlayModel
          end
        end
      end
    end
    if L0_2 then
      L1_2 = OpenWiki
      L2_2 = L0_2
      L1_2(L2_2)
    end
  end
end

GongNengFrameOpenWikiBtn_OnClick = L14_1
L14_1 = true
FirstOpenLobbyFrame = L14_1
L14_1 = {}
t_LoadWorldList = L14_1
L14_1 = 325
ARCHIVE_MAX = L14_1
L14_1 = -1
SelectArchiveIndex = L14_1
L14_1 = -1
DeleteMapIndex = L14_1
L14_1 = 0
DeleteMapFormWid = L14_1
L14_1 = -1
ShareingMapIndex = L14_1
L14_1 = false
IsDownWorld = L14_1
L14_1 = true
IsNeedReset = L14_1
L14_1 = 0
Translate_ArchiveIndex = L14_1
L14_1 = nil
ArchiveWorldDesc = L14_1
L14_1 = 0
ArchiveWorldDescWorldId = L14_1
L14_1 = nil
CurArchiveMap = L14_1
L14_1 = 0
CurArchiveMapWorldId = L14_1
L14_1 = {}
CurArchiveMapOptions = L14_1
L14_1 = 0
gCurrentSelectWorldId = L14_1

function L14_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  if A0_2 == "ArchiveWorldDesc" then
    L1_2 = ArchiveWorldDescWorldId
    if L1_2 ~= 0 then
      L1_2 = GetCleanedMapDataByWorldId
      L2_2 = ArchiveWorldDescWorldId
      L1_2 = L1_2(L2_2)
      if L1_2 then
        return L1_2
      end
      L2_2 = AccountManager
      L3_2 = L2_2
      L2_2 = L2_2.findWorldDesc
      L4_2 = ArchiveWorldDescWorldId
      return L2_2(L3_2, L4_2)
    else
      L1_2 = ArchiveWorldDesc
      return L1_2
    end
  elseif A0_2 == "CurArchiveMap" then
    L1_2 = CurArchiveMap
    return L1_2
  elseif A0_2 == "CurArchiveMapOptions" then
    L1_2 = CurArchiveMapOptions
    return L1_2
  elseif A0_2 == "" then
  end
end

GetCurArchiveMapInfo = L14_1
L14_1 = "CLEAN_DOWNLOAD_MAP_LIST"

function L15_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = getkv
  L1_2 = CLEAN_DOWNLOAD_MAP_LIST
  L0_2 = L0_2(L1_2)
  L1_2 = print
  L2_2 = "get clean MapList is "
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
  if L0_2 then
    L1_2 = json2table
    L2_2 = L0_2
    return L1_2(L2_2)
  else
    L1_2 = {}
    return L1_2
  end
  L1_2 = {}
  return L1_2
end

GetCleanedMapData = L15_1

function L15_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  L1_2 = setkv
  L2_2 = CLEAN_DOWNLOAD_MAP_LIST
  L3_2 = table2json
  L4_2 = A0_2
  L3_2, L4_2 = L3_2(L4_2)
  L1_2(L2_2, L3_2, L4_2)
end

SetCleanedMapData = L15_1

function L15_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L1_2 = GetCleanedMapData
  L1_2 = L1_2()
  L2_2 = ipairs
  L3_2 = L1_2
  L2_2, L3_2, L4_2 = L2_2(L3_2)
  for L5_2, L6_2 in L2_2, L3_2, L4_2 do
    L7_2 = tonumber
    L8_2 = L6_2.worldid
    L7_2 = L7_2(L8_2)
    L8_2 = tonumber
    L9_2 = A0_2
    L8_2 = L8_2(L9_2)
    if L7_2 == L8_2 then
      L7_2 = L6_2.saveMapInfo
      if L7_2 then
        L7_2 = json2table
        L8_2 = L6_2.saveMapInfo
        return L7_2(L8_2)
      end
    end
  end
end

GetCleanedMapDataByWorldId = L15_1

function L15_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L1_2 = print
  L2_2 = "remove world Id is "
  L3_2 = A0_2
  L1_2(L2_2, L3_2)
  L1_2 = GetCleanedMapData
  L1_2 = L1_2()
  L2_2 = #L1_2
  L3_2 = 1
  L4_2 = -1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = json2table
    L7_2 = L1_2[L5_2]
    L7_2 = L7_2.saveMapInfo
    L6_2 = L6_2(L7_2)
    L6_2 = L6_2.fromowid
    L7_2 = tonumber
    L8_2 = A0_2
    L7_2 = L7_2(L8_2)
    if L6_2 == L7_2 then
      L7_2 = table
      L7_2 = L7_2.remove
      L8_2 = L1_2
      L9_2 = L5_2
      L7_2(L8_2, L9_2)
    end
  end
  L2_2 = SetCleanedMapData
  L3_2 = L1_2
  L2_2(L3_2)
  L2_2 = GetInst
  L3_2 = "UIManager"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetCtrl
  L4_2 = "lobbyMapArchiveList"
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L4_2 = L2_2
    L3_2 = L2_2.RefreshArchiveMapList
    L3_2(L4_2)
  end
end

RemoveCleanedMapData = L15_1

function L15_1(A0_2, A1_2)
  local L2_2
  if A0_2 == "ArchiveWorldDesc" then
    ArchiveWorldDesc = A1_2
    L2_2 = ArchiveWorldDesc
    L2_2 = L2_2.worldid
    ArchiveWorldDescWorldId = L2_2
  elseif A0_2 == "CurArchiveMap" then
    CurArchiveMap = A1_2
    L2_2 = CurArchiveMap
    L2_2 = L2_2.worldid
    CurArchiveMapWorldId = L2_2
  elseif A0_2 == "CurArchiveMapOptions" then
    CurArchiveMapOptions = A1_2
  elseif A0_2 == "" then
  end
end

SetCurArchiveMapInfo = L15_1
L15_1 = nil
L16_1 = nil
L17_1 = nil
L18_1 = 0
L19_1 = 1
L20_1 = {}
L20_1.switchown = true
L20_1.switchother = true
L20_1.switchownVideo = true
L20_1.switchotherVideo = true
t_LobbyFrameData = L20_1

function L20_1()
  local L0_2, L1_2
  L0_2 = FilterState
  if L0_2 == 1 then
    L0_2 = t_LobbyFrameData
    L0_2.switchown = true
    L0_2 = t_LobbyFrameData
    L0_2.switchother = true
    L0_2 = t_LobbyFrameData
    L0_2.switchownVideo = true
    L0_2 = t_LobbyFrameData
    L0_2.switchotherVideo = true
  else
    L0_2 = FilterState
    if L0_2 == 2 then
      L0_2 = t_LobbyFrameData
      L0_2.switchown = true
      L0_2 = t_LobbyFrameData
      L0_2.switchother = false
      L0_2 = t_LobbyFrameData
      L0_2.switchownVideo = false
      L0_2 = t_LobbyFrameData
      L0_2.switchotherVideo = false
    else
      L0_2 = FilterState
      if L0_2 == 3 then
        L0_2 = t_LobbyFrameData
        L0_2.switchown = false
        L0_2 = t_LobbyFrameData
        L0_2.switchother = true
        L0_2 = t_LobbyFrameData
        L0_2.switchownVideo = false
        L0_2 = t_LobbyFrameData
        L0_2.switchotherVideo = false
      else
        L0_2 = FilterState
        if L0_2 == 4 then
          L0_2 = t_LobbyFrameData
          L0_2.switchown = false
          L0_2 = t_LobbyFrameData
          L0_2.switchother = false
          L0_2 = t_LobbyFrameData
          L0_2.switchownVideo = true
          L0_2 = t_LobbyFrameData
          L0_2.switchotherVideo = false
        else
          L0_2 = FilterState
          if L0_2 == 5 then
            L0_2 = t_LobbyFrameData
            L0_2.switchown = false
            L0_2 = t_LobbyFrameData
            L0_2.switchother = false
            L0_2 = t_LobbyFrameData
            L0_2.switchownVideo = false
            L0_2 = t_LobbyFrameData
            L0_2.switchotherVideo = true
          end
        end
      end
    end
  end
end

updateLobbyFrameData = L20_1

function L20_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetName
  L1_2 = L1_2(L2_2)
  L2_2 = this
  L3_2 = L2_2
  L2_2 = L2_2.GetParentFrame
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetName
  L2_2 = L2_2(L3_2)
  L3_2 = getglobal
  L4_2 = L1_2
  L5_2 = "Name"
  L4_2 = L4_2 .. L5_2
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.GetText
  L3_2 = L3_2(L4_2)
  L4_2 = getglobal
  L5_2 = L1_2
  L6_2 = "NameRight"
  L5_2 = L5_2 .. L6_2
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.GetText
  L4_2 = L4_2(L5_2)
  if L2_2 == "LobbyFrameArchiveFrameRecordList" then
    L5_2 = getglobal
    L6_2 = "LobbyFrameArchiveFrameRecordTitleName"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = string
    L7_2 = L7_2.gsub
    L8_2 = L3_2
    L9_2 = "      "
    L10_2 = ""
    L7_2 = L7_2(L8_2, L9_2, L10_2)
    L5_2(L6_2, L7_2)
    L5_2 = getglobal
    L6_2 = "LobbyFrameArchiveFrameRecordTitleNameRight"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = L4_2
    L5_2(L6_2, L7_2)
    L5_2 = ShowRecordList
    L6_2 = false
    L5_2(L6_2)
    L5_2 = this
    L6_2 = L5_2
    L5_2 = L5_2.GetClientID
    L5_2 = L5_2(L6_2)
    FilterState = L5_2
    L5_2 = -1
    SelectArchiveIndex = L5_2
    L5_2 = HideMapDetailInfo
    L5_2()
    L5_2 = updateLobbyFrameData
    L5_2()
    L5_2 = UpdateArchive
    L5_2()
    L5_2 = SetDefaultArchiveBtn
    L5_2()
  end
end

Record_Filter_OnClick = L20_1

function L20_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetValue
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = "LobbyFrameArchiveFrameRecordBar"
  L2_2 = L2_2(L3_2)
  if 299 <= L1_2 then
    L1_2 = 303
    L4_2 = L2_2
    L3_2 = L2_2.SetValue
    L5_2 = L1_2
    L3_2(L4_2, L5_2)
  elseif L1_2 <= 4 then
    L1_2 = 0
    L4_2 = L2_2
    L3_2 = L2_2.SetValue
    L5_2 = L1_2
    L3_2(L4_2, L5_2)
  end
  L3_2 = getglobal
  L4_2 = "LobbyFrameArchiveFrameRecordList"
  L3_2 = L3_2(L4_2)
  L5_2 = L3_2
  L4_2 = L3_2.setCurOffsetY
  L6_2 = -L1_2
  L4_2(L5_2, L6_2)
end

RecordBar_OnValueChanged = L20_1

function L20_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = getglobal
  L2_2 = "LobbyFrameArchiveFrameRecordList"
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = "LobbyFrameArchiveFrameRecordBar"
  L2_2 = L2_2(L3_2)
  L4_2 = L1_2
  L3_2 = L1_2.getCurOffsetY
  L3_2 = L3_2(L4_2)
  L5_2 = L2_2
  L4_2 = L2_2.SetValue
  L6_2 = -L3_2
  L4_2(L5_2, L6_2)
end

RecordSlide_OnMouseWheel = L20_1

function L20_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetName
  L1_2 = L1_2(L2_2)
  L2_2 = this
  L3_2 = L2_2
  L2_2 = L2_2.GetParentFrame
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetName
  L2_2 = L2_2(L3_2)
  L3_2 = getglobal
  L4_2 = L1_2
  L5_2 = "Down"
  L4_2 = L4_2 .. L5_2
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.IsShown
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = ShowRecordList
    L4_2 = true
    L3_2(L4_2)
  else
    L3_2 = ShowRecordList
    L4_2 = false
    L3_2(L4_2)
  end
  L3_2 = IsUIFrameShown
  L4_2 = "ArchiveUseAction"
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = GetInst
    L4_2 = "UIManager"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Close
    L5_2 = "ArchiveUseAction"
    L3_2(L4_2, L5_2)
  end
end

RecordSelect_OnClick = L20_1

function L20_1()
  local L0_2, L1_2
  L0_2 = ShowRecordList
  L1_2 = false
  L0_2(L1_2)
end

HideRecordList_onClick = L20_1

function L20_1(A0_2)
  local L1_2, L2_2
  if A0_2 then
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameRecordTitleDown"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameRecordTitleUp"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameRecordList"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameRecordListBkg"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameHideRecordList"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  else
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameRecordTitleUp"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameRecordTitleDown"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameRecordList"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameRecordListBkg"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameHideRecordList"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
end

ShowRecordList = L20_1
L20_1 = {}
L21_1 = "MyArchiveSwitch"
L22_1 = "DownArchiveSwitch"
L23_1 = "MyVideotapeSwitch"
L24_1 = "DownVideoSwitch"
L20_1[1] = L21_1
L20_1[2] = L22_1
L20_1[3] = L23_1
L20_1[4] = L24_1

function L21_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFilterFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
end

ArchiveFrameFilterBtn_OnClick = L21_1

function L21_1()
  local L0_2, L1_2
end

ArchiveInfoFilterFrame_OnLoad = L21_1

function L21_1()
  local L0_2, L1_2
  L0_2 = HideMapDetailInfo
  L0_2()
  L0_2 = UpdateArchive
  L0_2()
  L0_2 = SetDefaultArchiveBtn
  L0_2()
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFilterFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

ArchiveInfoFilterFrameOKBtn_OnClick = L21_1

function L21_1()
  local L0_2, L1_2
end

ArchiveInfoFilterFrame_OnShow = L21_1

function L21_1()
  local L0_2, L1_2
end

ArchiveInfoFilterFrame_OnHide = L21_1

function L21_1(A0_2)
  local L1_2, L2_2
  L1_2 = t_LobbyFrameData
  L1_2 = L1_2.switchown
  if L1_2 then
    L1_2 = A0_2.realowneruin
    if L1_2 ~= 0 then
      L1_2 = A0_2.realowneruin
      if L1_2 ~= 1 then
        L1_2 = A0_2.owneruin
        L2_2 = A0_2.realowneruin
        if L1_2 ~= L2_2 then
          goto lbl_20
        end
      end
    end
    L1_2 = A0_2.worldtype
    if L1_2 ~= 9 then
      L1_2 = true
      return L1_2
    end
  end
  ::lbl_20::
  L1_2 = t_LobbyFrameData
  L1_2 = L1_2.switchother
  if L1_2 then
    L1_2 = A0_2.realowneruin
    if L1_2 ~= 0 then
      L1_2 = A0_2.realowneruin
      if L1_2 ~= 1 then
        L1_2 = A0_2.owneruin
        L2_2 = A0_2.realowneruin
        if L1_2 ~= L2_2 then
          L1_2 = A0_2.worldtype
          if L1_2 ~= 9 then
            L1_2 = true
            return L1_2
          end
        end
      end
    end
  end
  L1_2 = t_LobbyFrameData
  L1_2 = L1_2.switchownVideo
  if L1_2 then
    L1_2 = A0_2.realowneruin
    if L1_2 ~= 0 then
      L1_2 = A0_2.realowneruin
      if L1_2 ~= 1 then
        L1_2 = A0_2.owneruin
        L2_2 = A0_2.realowneruin
        if L1_2 ~= L2_2 then
          goto lbl_58
        end
      end
    end
    L1_2 = A0_2.worldtype
    if L1_2 == 9 then
      L1_2 = true
      return L1_2
    end
  end
  ::lbl_58::
  L1_2 = t_LobbyFrameData
  L1_2 = L1_2.switchotherVideo
  if L1_2 then
    L1_2 = A0_2.realowneruin
    if L1_2 ~= 0 then
      L1_2 = A0_2.realowneruin
      if L1_2 ~= 1 then
        L1_2 = A0_2.owneruin
        L2_2 = A0_2.realowneruin
        if L1_2 ~= L2_2 then
          L1_2 = A0_2.worldtype
          if L1_2 == 9 then
            L1_2 = true
            return L1_2
          end
        end
      end
    end
  end
  L1_2 = false
  return L1_2
end

CanShowArchive = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = {}
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getNumWorld
  L1_2 = L1_2(L2_2)
  L2_2 = 1
  L3_2 = ARCHIVE_MAX
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    if L5_2 <= L1_2 then
      L6_2 = AccountManager
      L7_2 = L6_2
      L6_2 = L6_2.getMyWorldList
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.getWorldDesc
      L8_2 = L5_2 - 1
      L6_2 = L6_2(L7_2, L8_2)
      if L6_2 then
        L7_2 = CanShowArchive
        L8_2 = L6_2
        L7_2 = L7_2(L8_2)
        if L7_2 then
          L7_2 = table
          L7_2 = L7_2.insert
          L8_2 = L0_2
          L9_2 = {}
          L9_2.index = L5_2
          L9_2.info = L6_2
          L7_2(L8_2, L9_2)
        end
      end
    else
      break
    end
  end
  return L0_2
end

GetArchiveData = L21_1

function L21_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  if not A0_2 then
    L1_2 = nil
    return L1_2
  end
  L1_2 = A0_2 + 1
  L2_2 = GetArchiveData
  L2_2 = L2_2()
  if L2_2 then
    L3_2 = next
    L4_2 = L2_2
    L3_2 = L3_2(L4_2)
    if L3_2 ~= nil then
      L3_2 = #L2_2
      if L1_2 <= L3_2 then
        L3_2 = L2_2[L1_2]
        return L3_2
      end
    end
  end
  L3_2 = nil
  return L3_2
end

GetOneArchiveData = L21_1

function L21_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L1_2 = 1
  L2_2 = ARCHIVE_MAX
  L3_2 = 1
  for L4_2 = L1_2, L2_2, L3_2 do
    L5_2 = getglobal
    L6_2 = "ArchiveBtn"
    L7_2 = L4_2
    L6_2 = L6_2 .. L7_2
    L5_2 = L5_2(L6_2)
    L7_2 = L5_2
    L6_2 = L5_2.GetClientID
    L6_2 = L6_2(L7_2)
    if L6_2 == A0_2 then
      return L4_2
    end
  end
  L1_2 = -1
  return L1_2
end

GetIndexForClientId = L21_1

function L21_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L1_2 = GetArchiveData
  L1_2 = L1_2()
  L2_2 = #L1_2
  L3_2 = 1
  L4_2 = ARCHIVE_MAX
  L5_2 = 1
  for L6_2 = L3_2, L4_2, L5_2 do
    if L6_2 <= L2_2 then
      L7_2 = L1_2[L6_2]
      L7_2 = L7_2.info
      if L7_2 then
        L8_2 = L7_2.worldid
        if A0_2 == L8_2 then
          return L6_2
        end
      end
    end
  end
  L3_2 = -1
  return L3_2
end

GetIndexForWorldId = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParent
  L0_2 = L0_2(L1_2)
  L1_2 = getglobal
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = "ArchiveBox"
  L2_2 = L2_2(L3_2)
  L4_2 = L2_2
  L3_2 = L2_2.cellAtIndex
  L5_2 = L1_2 + 1
  L3_2 = L3_2(L4_2, L5_2)
  if L3_2 then
    L5_2 = L3_2
    L4_2 = L3_2.GetName
    L4_2 = L4_2(L5_2)
    if L4_2 then
      goto lbl_24
    end
  end
  L4_2 = nil
  ::lbl_24::
  if not L4_2 and 3 <= L1_2 then
    L5_2 = getglobal
    L6_2 = L0_2
    L7_2 = "FunctionTipsBkg"
    L6_2 = L6_2 .. L7_2
    L5_2 = L5_2(L6_2)
    L7_2 = L5_2
    L6_2 = L5_2.GetHeight
    L6_2 = L6_2(L7_2)
    if L6_2 == 180 then
      L6_2 = getglobal
      L7_2 = L0_2
      L8_2 = "FunctionTipsLeftArrow"
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetPoint
      L8_2 = "left"
      L9_2 = L0_2
      L10_2 = "FunctionTips"
      L9_2 = L9_2 .. L10_2
      L10_2 = "right"
      L11_2 = -56
      L12_2 = 73
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
      L6_2 = getglobal
      L7_2 = L0_2
      L8_2 = "FunctionTips"
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetPoint
      L8_2 = "topright"
      L9_2 = L0_2
      L10_2 = "topright"
      L11_2 = -56
      L12_2 = -73
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
    else
      L6_2 = getglobal
      L7_2 = L0_2
      L8_2 = "FunctionTipsLeftArrow"
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetPoint
      L8_2 = "left"
      L9_2 = L0_2
      L10_2 = "FunctionTips"
      L9_2 = L9_2 .. L10_2
      L10_2 = "right"
      L11_2 = -56
      L12_2 = 133
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
      L6_2 = getglobal
      L7_2 = L0_2
      L8_2 = "FunctionTips"
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetPoint
      L8_2 = "topright"
      L9_2 = L0_2
      L10_2 = "topright"
      L11_2 = -56
      L12_2 = -133
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
    end
  else
    if 3 <= L1_2 then
      L5_2 = getglobal
      L6_2 = L4_2
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.IsShown
      L5_2 = L5_2(L6_2)
      if not L5_2 then
        L5_2 = getglobal
        L6_2 = L0_2
        L7_2 = "FunctionTipsBkg"
        L6_2 = L6_2 .. L7_2
        L5_2 = L5_2(L6_2)
        L7_2 = L5_2
        L6_2 = L5_2.GetHeight
        L6_2 = L6_2(L7_2)
        if L6_2 == 180 then
          L6_2 = getglobal
          L7_2 = L0_2
          L8_2 = "FunctionTipsLeftArrow"
          L7_2 = L7_2 .. L8_2
          L6_2 = L6_2(L7_2)
          L7_2 = L6_2
          L6_2 = L6_2.SetPoint
          L8_2 = "left"
          L9_2 = L0_2
          L10_2 = "FunctionTips"
          L9_2 = L9_2 .. L10_2
          L10_2 = "right"
          L11_2 = -56
          L12_2 = 73
          L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
          L6_2 = getglobal
          L7_2 = L0_2
          L8_2 = "FunctionTips"
          L7_2 = L7_2 .. L8_2
          L6_2 = L6_2(L7_2)
          L7_2 = L6_2
          L6_2 = L6_2.SetPoint
          L8_2 = "topright"
          L9_2 = L0_2
          L10_2 = "topright"
          L11_2 = -56
          L12_2 = -73
          L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
        else
          L6_2 = getglobal
          L7_2 = L0_2
          L8_2 = "FunctionTipsLeftArrow"
          L7_2 = L7_2 .. L8_2
          L6_2 = L6_2(L7_2)
          L7_2 = L6_2
          L6_2 = L6_2.SetPoint
          L8_2 = "left"
          L9_2 = L0_2
          L10_2 = "FunctionTips"
          L9_2 = L9_2 .. L10_2
          L10_2 = "right"
          L11_2 = -56
          L12_2 = 133
          L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
          L6_2 = getglobal
          L7_2 = L0_2
          L8_2 = "FunctionTips"
          L7_2 = L7_2 .. L8_2
          L6_2 = L6_2(L7_2)
          L7_2 = L6_2
          L6_2 = L6_2.SetPoint
          L8_2 = "topright"
          L9_2 = L0_2
          L10_2 = "topright"
          L11_2 = -56
          L12_2 = -133
          L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
        end
    end
    else
      L5_2 = getglobal
      L6_2 = L0_2
      L7_2 = "FunctionTipsLeftArrow"
      L6_2 = L6_2 .. L7_2
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.SetPoint
      L7_2 = "left"
      L8_2 = L0_2
      L9_2 = "FunctionTips"
      L8_2 = L8_2 .. L9_2
      L9_2 = "right"
      L10_2 = -56
      L11_2 = 0
      L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
      L5_2 = getglobal
      L6_2 = L0_2
      L7_2 = "FunctionTips"
      L6_2 = L6_2 .. L7_2
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.SetPoint
      L7_2 = "topright"
      L8_2 = L0_2
      L9_2 = "topright"
      L10_2 = -56
      L11_2 = 0
      L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
    end
  end
  L5_2 = getglobal
  L6_2 = L0_2
  L7_2 = "FunctionTips"
  L6_2 = L6_2 .. L7_2
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Show
  L5_2(L6_2)
  L5_2 = AccountManager
  L6_2 = L5_2
  L5_2 = L5_2.getMyWorldList
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.getWorldDesc
  L7_2 = L1_2
  L5_2 = L5_2(L6_2, L7_2)
  if L5_2 then
    L6_2 = IsNewbieWorld
    L7_2 = L5_2.worldid
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = getglobal
      L7_2 = L0_2
      L8_2 = "FunctionTipsUpdate"
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Hide
      L6_2(L7_2)
    end
  end
  L6_2 = IsMapDetailInfoShown
  L6_2 = L6_2()
  if L6_2 then
    L6_2 = HideMapDetailInfo
    L6_2()
  end
  L6_2 = ns_version
  L6_2 = L6_2.upload_limit
  if L6_2 then
    L6_2 = ns_version
    L6_2 = L6_2.upload_limit
    L6_2 = L6_2.tree_level
    if L6_2 then
      L6_2 = ns_version
      L6_2 = L6_2.upload_limit
      L6_2 = L6_2.tree_level
      if L6_2 == -1 then
        L6_2 = getglobal
        L7_2 = L0_2
        L8_2 = "FunctionTipsShareName"
        L7_2 = L7_2 .. L8_2
        L6_2 = L6_2(L7_2)
        L7_2 = L6_2
        L6_2 = L6_2.SetTextColor
        L8_2 = 195
        L9_2 = 195
        L10_2 = 195
        L6_2(L7_2, L8_2, L9_2, L10_2)
        L6_2 = getglobal
        L7_2 = L0_2
        L8_2 = "FunctionTipsUpdateName"
        L7_2 = L7_2 .. L8_2
        L6_2 = L6_2(L7_2)
        L7_2 = L6_2
        L6_2 = L6_2.SetTextColor
        L8_2 = 195
        L9_2 = 195
        L10_2 = 195
        L6_2(L7_2, L8_2, L9_2, L10_2)
    end
  end
  else
    L6_2 = getglobal
    L7_2 = L0_2
    L8_2 = "FunctionTipsShareName"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.SetTextColor
    L8_2 = 255
    L9_2 = 255
    L10_2 = 255
    L6_2(L7_2, L8_2, L9_2, L10_2)
    L6_2 = getglobal
    L7_2 = L0_2
    L8_2 = "FunctionTipsUpdateName"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.SetTextColor
    L8_2 = 255
    L9_2 = 255
    L10_2 = 255
    L6_2(L7_2, L8_2, L9_2, L10_2)
  end
  L6_2 = SelectArchiveIndex
  if not (L6_2 < 0) then
    L6_2 = SelectArchiveIndex
    if L6_2 == L1_2 then
      goto lbl_285
    end
  end
  L6_2 = ArchiveContent_OnClick
  L6_2()
  ::lbl_285::
end

ArchiveLeftArrowBtn_OnClick = L21_1

function L21_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2
  if A0_2 then
    L3_2 = A0_2
    L2_2 = A0_2.GetParentFrame
    L2_2 = L2_2(L3_2)
    L1_2 = L2_2
  else
    L2_2 = this
    L3_2 = L2_2
    L2_2 = L2_2.GetParentFrame
    L2_2 = L2_2(L3_2)
    L1_2 = L2_2
  end
  L2_2 = print
  L3_2 = "ArchiveContent_OnClick"
  L5_2 = L1_2
  L4_2 = L1_2.GetName
  L4_2 = L4_2(L5_2)
  L6_2 = L1_2
  L5_2 = L1_2.GetParent
  L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2 = L5_2(L6_2)
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2)
  if L1_2 ~= nil then
    L3_2 = L1_2
    L2_2 = L1_2.GetParent
    L2_2 = L2_2(L3_2)
    if L2_2 ~= nil then
      L3_2 = L1_2
      L2_2 = L1_2.GetParentFrame
      L2_2 = L2_2(L3_2)
      if L2_2 ~= nil then
        L4_2 = L2_2
        L3_2 = L2_2.GetClientID
        L3_2 = L3_2(L4_2)
        if L3_2 == 0 then
          L3_2 = CreateMapGuideStep
          if L3_2 == 3 then
            L3_2 = CreateMapGuideStep
            L3_2 = L3_2 + 1
            CreateMapGuideStep = L3_2
            L3_2 = CreateMapGuide
            L3_2()
          end
        end
        L3_2 = SetHightLightArchiveBtn
        L5_2 = L1_2
        L4_2 = L1_2.GetParent
        L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2 = L4_2(L5_2)
        L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2)
        L3_2 = GetOneArchiveData
        L5_2 = L2_2
        L4_2 = L2_2.GetClientID
        L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2 = L4_2(L5_2)
        L3_2 = L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2)
        if not L3_2 then
          return
        end
        if L3_2 then
          L4_2 = AccountManager
          L5_2 = L4_2
          L4_2 = L4_2.getMyWorldList
          L4_2 = L4_2(L5_2)
          L5_2 = L4_2
          L4_2 = L4_2.getWorldDesc
          L6_2 = L3_2.index
          L6_2 = L6_2 - 1
          L4_2 = L4_2(L5_2, L6_2)
          ArchiveWorldDesc = L4_2
          L4_2 = ArchiveWorldDesc
          L4_2 = L4_2.worldid
          ArchiveWorldDescWorldId = L4_2
          L4_2 = ArchiveWorldDesc
          if not L4_2 then
            return
          end
          L4_2 = SetArchiveMapowid
          if L4_2 then
            L4_2 = ArchiveWorldDesc
            L4_2 = L4_2.fromowid
            if L4_2 == 0 then
              L4_2 = SetArchiveMapowid
              L5_2 = ArchiveWorldDesc
              L5_2 = L5_2.worldid
              L4_2(L5_2)
            else
              L4_2 = SetArchiveMapowid
              L5_2 = ArchiveWorldDesc
              L5_2 = L5_2.fromowid
              L4_2(L5_2)
            end
          end
          L4_2 = ArchiveWorldDesc
          L4_2 = L4_2.worldid
          gCurrentSelectWorldId = L4_2
          L4_2 = gCurrentSelectWorldId
          gCreateRoomWorldID = L4_2
          L5_2 = L2_2
          L4_2 = L2_2.GetRealTop
          L4_2 = L4_2(L5_2)
          L5_2 = getglobal
          L6_2 = "ArchiveInfoFrame"
          L5_2 = L5_2(L6_2)
          L7_2 = L5_2
          L6_2 = L5_2.SetClientUserData
          L8_2 = 0
          L9_2 = L4_2
          L6_2(L7_2, L8_2, L9_2)
          L7_2 = L2_2
          L6_2 = L2_2.GetName
          L6_2 = L6_2(L7_2)
          ArchiveForBtnName = L6_2
          L7_2 = L5_2
          L6_2 = L5_2.Show
          L6_2(L7_2)
          L6_2 = PEC_SetJumpToFrameName
          L7_2 = "LobbyFrame"
          L6_2(L7_2)
          L6_2 = getglobal
          L7_2 = "ArchiveInfoFrameEditMaterialBtnName"
          L6_2 = L6_2(L7_2)
          L7_2 = 0
          L8_2 = ""
          L9_2 = AccountManager
          L10_2 = L9_2
          L9_2 = L9_2.GetNotDefaultModMaterialUUID
          L11_2 = ArchiveWorldDesc
          L11_2 = L11_2.worldid
          L12_2 = L8_2
          L13_2 = L7_2
          L9_2, L10_2 = L9_2(L10_2, L11_2, L12_2, L13_2)
          L7_2 = L10_2
          L8_2 = L9_2
          if L8_2 == "" then
            L10_2 = L6_2
            L9_2 = L6_2.Hide
            L9_2(L10_2)
          else
            L9_2 = AccountManager
            L10_2 = L9_2
            L9_2 = L9_2.getModDescByUUID
            L11_2 = L8_2
            L9_2 = L9_2(L10_2, L11_2)
            if L9_2 and L7_2 == 1 then
              L10_2 = getglobal
              L11_2 = "ArchiveInfoFrameEditMaterialBtnNameTitle"
              L10_2 = L10_2(L11_2)
              L11_2 = L10_2
              L10_2 = L10_2.SetText
              L12_2 = L9_2.name
              L10_2(L11_2, L12_2)
              L11_2 = L6_2
              L10_2 = L6_2.Show
              L10_2(L11_2)
            else
              L11_2 = L6_2
              L10_2 = L6_2.Hide
              L10_2(L11_2)
            end
          end
        end
        L4_2 = getglobal
        L5_2 = "ArchiveInfoFrameEditMaterialBtnGuide"
        L4_2 = L4_2(L5_2)
        L6_2 = L4_2
        L5_2 = L4_2.IsShown
        L5_2 = L5_2(L6_2)
        if L5_2 then
          L6_2 = L4_2
          L5_2 = L4_2.Hide
          L5_2(L6_2)
        end
        L5_2 = getglobal
        L6_2 = "ArchiveInfoFrameMultiLangBtn"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.Hide
        L5_2(L6_2)
        L5_2 = getglobal
        L6_2 = "ArchiveInfoFrameLangSelectBtn"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.Hide
        L5_2(L6_2)
        L5_2 = ArchiveWorldDesc
        L5_2 = L5_2.realowneruin
        if L5_2 ~= 0 then
          L5_2 = ArchiveWorldDesc
          L5_2 = L5_2.worldtype
          if L5_2 ~= 9 then
            L5_2 = ArchiveWorldDesc
            L5_2 = L5_2.owneruin
            L6_2 = ArchiveWorldDesc
            L6_2 = L6_2.realowneruin
            if L5_2 ~= L6_2 then
              L5_2 = getglobal
              L6_2 = "ArchiveInfoFrameMultiLangBtn"
              L5_2 = L5_2(L6_2)
              L6_2 = L5_2
              L5_2 = L5_2.Hide
              L5_2(L6_2)
              L5_2 = ArchiveWorldDesc
              L5_2 = L5_2.translate_supportlang
              L6_2 = math
              L6_2 = L6_2.pow
              L7_2 = 2
              L8_2 = ArchiveWorldDesc
              L8_2 = L8_2.translate_sourcelang
              L6_2 = L6_2(L7_2, L8_2)
              L5_2 = L5_2 - L6_2
              if 0 < L5_2 then
                L6_2 = getglobal
                L7_2 = "ArchiveInfoFrameLangSelectBtn"
                L6_2 = L6_2(L7_2)
                L7_2 = L6_2
                L6_2 = L6_2.Show
                L6_2(L7_2)
              else
                L6_2 = getglobal
                L7_2 = "ArchiveInfoFrameLangSelectBtn"
                L6_2 = L6_2(L7_2)
                L7_2 = L6_2
                L6_2 = L6_2.Hide
                L6_2(L7_2)
              end
            else
              L5_2 = if_open_google_translate_author_self
              L5_2 = L5_2()
              if L5_2 then
                L5_2 = getglobal
                L6_2 = "ArchiveInfoFrameMultiLangBtn"
                L5_2 = L5_2(L6_2)
                L6_2 = L5_2
                L5_2 = L5_2.Show
                L5_2(L6_2)
                L5_2 = getglobal
                L6_2 = "ArchiveInfoFrameEditModBtn"
                L5_2 = L5_2(L6_2)
                L6_2 = L5_2
                L5_2 = L5_2.IsShown
                L5_2 = L5_2(L6_2)
                if L5_2 then
                  L5_2 = getglobal
                  L6_2 = "ArchiveInfoFrameMultiLangBtn"
                  L5_2 = L5_2(L6_2)
                  L6_2 = L5_2
                  L5_2 = L5_2.SetPoint
                  L7_2 = "topright"
                  L8_2 = "ArchiveInfoFrame"
                  L9_2 = "topleft"
                  L10_2 = -10
                  L11_2 = 324
                  L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
                else
                  L5_2 = getglobal
                  L6_2 = "ArchiveInfoFrameMultiLangBtn"
                  L5_2 = L5_2(L6_2)
                  L6_2 = L5_2
                  L5_2 = L5_2.SetPoint
                  L7_2 = "topright"
                  L8_2 = "ArchiveInfoFrame"
                  L9_2 = "topleft"
                  L10_2 = -10
                  L11_2 = 227
                  L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
                end
              else
                L5_2 = getglobal
                L6_2 = "ArchiveInfoFrameMultiLangBtn"
                L5_2 = L5_2(L6_2)
                L6_2 = L5_2
                L5_2 = L5_2.Hide
                L5_2(L6_2)
              end
            end
          end
        end
      end
    end
  end
  L2_2 = IsUIFrameShown
  L3_2 = "ArchiveUseAction"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Close
    L4_2 = "ArchiveUseAction"
    L2_2(L3_2, L4_2)
    return
  end
end

ArchiveContent_OnClick = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  if L0_2 ~= nil then
    L2_2 = L0_2
    L1_2 = L0_2.GetParent
    L1_2 = L1_2(L2_2)
    if L1_2 ~= nil then
      L2_2 = L0_2
      L1_2 = L0_2.GetParentFrame
      L1_2 = L1_2(L2_2)
      if L1_2 ~= nil then
        L3_2 = L1_2
        L2_2 = L1_2.GetParentFrame
        L2_2 = L2_2(L3_2)
        if L2_2 ~= nil then
          L3_2 = GetOneArchiveData
          L5_2 = L2_2
          L4_2 = L2_2.GetClientID
          L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2 = L4_2(L5_2)
          L3_2 = L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
          if L3_2 then
            L4_2 = AccountManager
            L5_2 = L4_2
            L4_2 = L4_2.getMyWorldList
            L4_2 = L4_2(L5_2)
            L5_2 = L4_2
            L4_2 = L4_2.getWorldDesc
            L6_2 = L3_2.index
            L6_2 = L6_2 - 1
            L4_2 = L4_2(L5_2, L6_2)
            L5_2 = L4_2.owneruin
            L6_2 = L4_2.realowneruin
            if L6_2 ~= 0 then
              L5_2 = L4_2.realowneruin
            end
            L6_2 = ShowGameTipsWithoutFilter
            L7_2 = GetS
            L8_2 = 9713
            L9_2 = L5_2
            L10_2 = "-"
            L11_2 = L4_2.cloudServerID
            L9_2 = L9_2 .. L10_2 .. L11_2
            L7_2, L8_2, L9_2, L10_2, L11_2 = L7_2(L8_2, L9_2)
            L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
          end
        end
      end
    end
  end
end

ArchiveCSIDBtn_OnClick = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getActive
  L0_2 = L0_2(L1_2)
  L1_2 = getglobal
  L2_2 = "LobbyFrameAccountBtnIcon"
  L1_2 = L1_2(L2_2)
  L2_2 = Very_Active_Value
  if L0_2 >= L2_2 then
    L3_2 = L1_2
    L2_2 = L1_2.SetTexUV
    L4_2 = "icon_lock_open.png"
    L2_2(L3_2, L4_2)
  else
    L3_2 = L1_2
    L2_2 = L1_2.SetTexUV
    L4_2 = "icon_lock.png"
    L2_2(L3_2, L4_2)
  end
end

AccountBtnUpdate = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.setUpdateTime
  L2_2 = 0.05
  L0_2(L1_2, L2_2)
  L0_2 = isEnableNewLobby
  if L0_2 then
    L0_2 = isEnableNewLobby
    L0_2 = L0_2()
    if not L0_2 then
      L0_2 = LobbyFrame_AddGameEvent
      L0_2()
    end
  end
  L0_2 = true
  FirstOpenLobbyFrame = L0_2
  L0_2 = true
  IsNeedReset = L0_2
  L0_2 = getglobal
  L1_2 = "LobbyFrameRoleView"
  L0_2 = L0_2(L1_2)
  L2_2 = L0_2
  L1_2 = L0_2.setCameraWidthFov
  L3_2 = 30
  L1_2(L2_2, L3_2)
  L2_2 = L0_2
  L1_2 = L0_2.setCameraLookAt
  L3_2 = 0
  L4_2 = 220
  L5_2 = -1200
  L6_2 = 0
  L7_2 = 128
  L8_2 = 0
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
  L2_2 = L0_2
  L1_2 = L0_2.setActorPosition
  L3_2 = 0
  L4_2 = 0
  L5_2 = -320
  L1_2(L2_2, L3_2, L4_2, L5_2)
  L1_2 = GetClientInfo
  L1_2 = L1_2()
  L2_2 = L1_2
  L1_2 = L1_2.GetAppId
  L1_2 = L1_2(L2_2)
  if L1_2 ~= 3 then
    L2_2 = gIsSingleGame
    if not L2_2 then
      goto lbl_52
    end
  end
  L2_2 = getglobal
  L3_2 = "LobbyFrameAccountBtn"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Hide
  L2_2(L3_2)
  goto lbl_57
  ::lbl_52::
  L2_2 = getglobal
  L3_2 = "LobbyFrameAccountBtn"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Show
  L2_2(L3_2)
  ::lbl_57::
  L2_2 = true
  L3_2 = GetClientInfo
  L3_2 = L3_2()
  L4_2 = L3_2
  L3_2 = L3_2.isPC
  L3_2 = L3_2(L4_2)
  if not L3_2 then
  end
  L2_2 = false
  L3_2 = GetIWorldConfig
  L3_2 = L3_2()
  L4_2 = L3_2
  L3_2 = L3_2.setGameData
  L5_2 = "hideui"
  L6_2 = 0
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameArchiveFrameRecordListF1"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetPoint
  L5_2 = "top"
  L6_2 = "LobbyFrameArchiveFrameRecordList"
  L7_2 = "top"
  L8_2 = 0
  L9_2 = 0
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameArchiveFrameRecordListT1"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetPoint
  L5_2 = "top"
  L6_2 = "LobbyFrameArchiveFrameRecordList"
  L7_2 = "top"
  L8_2 = 0
  L9_2 = 51
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameArchiveFrameRecordListF2"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetPoint
  L5_2 = "top"
  L6_2 = "LobbyFrameArchiveFrameRecordList"
  L7_2 = "top"
  L8_2 = 0
  L9_2 = 83
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameArchiveFrameRecordListF3"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetPoint
  L5_2 = "top"
  L6_2 = "LobbyFrameArchiveFrameRecordList"
  L7_2 = "top"
  L8_2 = 0
  L9_2 = 134
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameArchiveFrameRecordListT2"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetPoint
  L5_2 = "top"
  L6_2 = "LobbyFrameArchiveFrameRecordList"
  L7_2 = "top"
  L8_2 = 0
  L9_2 = 185
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameArchiveFrameRecordListF4"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetPoint
  L5_2 = "top"
  L6_2 = "LobbyFrameArchiveFrameRecordList"
  L7_2 = "top"
  L8_2 = 0
  L9_2 = 217
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameArchiveFrameRecordListF5"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetPoint
  L5_2 = "top"
  L6_2 = "LobbyFrameArchiveFrameRecordList"
  L7_2 = "top"
  L8_2 = 0
  L9_2 = 268
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L3_2 = GetIWorldConfig
  L3_2 = L3_2()
  L4_2 = L3_2
  L3_2 = L3_2.getGameData
  L5_2 = "InviteSwitch"
  L3_2 = L3_2(L4_2, L5_2)
  if L3_2 == 0 then
    L4_2 = GetIWorldConfig
    L4_2 = L4_2()
    L5_2 = L4_2
    L4_2 = L4_2.setGameData
    L6_2 = "InviteSwitch"
    L7_2 = 1
    L4_2(L5_2, L6_2, L7_2)
  end
end

LobbyFrame_OnLoad = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.WorldListChange
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.WorldListChange
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.WorldListChange
    arg1 = L1_3
    L1_3 = LobbyFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.WorldChange
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.WorldChange
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.WorldChange
    arg1 = L1_3
    L1_3 = LobbyFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.NetAnomaly
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.NetAnomaly
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.NetAnomaly
    arg1 = L1_3
    L1_3 = LobbyFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.NetChange
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.NetChange
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.NetChange
    arg1 = L1_3
    L1_3 = LobbyFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.AppBackPressed
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.AppBackPressed
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.AppBackPressed
    arg1 = L1_3
    L1_3 = LobbyFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.RsconnectResult
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.RsconnectResult
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.RsconnectResult
    arg1 = L1_3
    L1_3 = LobbyFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.MapLoadedResult
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.MapLoadedResult
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.MapLoadedResult
    arg1 = L1_3
    L1_3 = LobbyFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.GameResumeFront
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.GameResumeFront
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.GameResumeFront
    arg1 = L1_3
    L1_3 = LobbyFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
end

LobbyFrame_AddGameEvent = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L0_2 = {}
  L1_2 = {}
  L1_2.textid = 7516
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getNumWorld
  L2_2 = L2_2(L3_2)
  L1_2.num = L2_2
  L2_2 = {}
  L2_2.textid = 289
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getMyWorldList
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.getMyCreateWorldNum
  L3_2 = L3_2(L4_2)
  L2_2.num = L3_2
  L3_2 = {}
  L3_2.textid = 7514
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getMyWorldList
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.getMyCreateRecordNum
  L4_2 = L4_2(L5_2)
  L3_2.num = L4_2
  L4_2 = {}
  L4_2.textid = 888
  L5_2 = AccountManager
  L6_2 = L5_2
  L5_2 = L5_2.getMyWorldList
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.getDownWorldNum
  L5_2 = L5_2(L6_2)
  L4_2.num = L5_2
  L5_2 = {}
  L5_2.textid = 7515
  L6_2 = AccountManager
  L7_2 = L6_2
  L6_2 = L6_2.getMyWorldList
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.getDownRecordNum
  L6_2 = L6_2(L7_2)
  L5_2.num = L6_2
  L0_2[1] = L1_2
  L0_2[2] = L2_2
  L0_2[3] = L3_2
  L0_2[4] = L4_2
  L0_2[5] = L5_2
  L1_2 = ipairs
  L2_2 = L0_2
  L1_2, L2_2, L3_2 = L1_2(L2_2)
  for L4_2, L5_2 in L1_2, L2_2, L3_2 do
    if 1 == L4_2 then
      L6_2 = getglobal
      L7_2 = "LobbyFrameArchiveFrameRecordListF"
      L8_2 = L4_2
      L9_2 = "Name"
      L7_2 = L7_2 .. L8_2 .. L9_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetText
      L8_2 = GetS
      L9_2 = L5_2.textid
      L8_2, L9_2, L10_2, L11_2, L12_2 = L8_2(L9_2)
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
      L6_2 = getglobal
      L7_2 = "LobbyFrameArchiveFrameRecordListF"
      L8_2 = L4_2
      L9_2 = "NameRight"
      L7_2 = L7_2 .. L8_2 .. L9_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetText
      L8_2 = tostring
      L9_2 = L5_2.num
      L8_2, L9_2, L10_2, L11_2, L12_2 = L8_2(L9_2)
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
      L6_2 = getglobal
      L7_2 = "LobbyFrameArchiveFrameRecordListF"
      L8_2 = L4_2
      L9_2 = "Name"
      L7_2 = L7_2 .. L8_2 .. L9_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetTextColor
      L8_2 = 255
      L9_2 = 255
      L10_2 = 255
      L6_2(L7_2, L8_2, L9_2, L10_2)
      L6_2 = getglobal
      L7_2 = "LobbyFrameArchiveFrameRecordListF"
      L8_2 = L4_2
      L9_2 = "NameRight"
      L7_2 = L7_2 .. L8_2 .. L9_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetTextColor
      L8_2 = 255
      L9_2 = 255
      L10_2 = 255
      L6_2(L7_2, L8_2, L9_2, L10_2)
    else
      L6_2 = getglobal
      L7_2 = "LobbyFrameArchiveFrameRecordListF"
      L8_2 = L4_2
      L9_2 = "Name"
      L7_2 = L7_2 .. L8_2 .. L9_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetText
      L8_2 = "      "
      L9_2 = GetS
      L10_2 = L5_2.textid
      L9_2 = L9_2(L10_2)
      L8_2 = L8_2 .. L9_2
      L6_2(L7_2, L8_2)
      L6_2 = getglobal
      L7_2 = "LobbyFrameArchiveFrameRecordListF"
      L8_2 = L4_2
      L9_2 = "NameRight"
      L7_2 = L7_2 .. L8_2 .. L9_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetText
      L8_2 = tostring
      L9_2 = L5_2.num
      L8_2, L9_2, L10_2, L11_2, L12_2 = L8_2(L9_2)
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
    end
  end
  L1_2 = getglobal
  L2_2 = "LobbyFrameArchiveFrameRecordTitleName"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = GetS
  L4_2 = FilterState
  L4_2 = L0_2[L4_2]
  L4_2 = L4_2.textid
  L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L3_2(L4_2)
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
  L1_2 = getglobal
  L2_2 = "LobbyFrameArchiveFrameRecordTitleNameRight"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = tostring
  L4_2 = FilterState
  L4_2 = L0_2[L4_2]
  L4_2 = L4_2.num
  L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L3_2(L4_2)
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
  L1_2 = {}
  L2_2 = {}
  L2_2.textid = 32016
  L3_2 = GetCreateArchiveNum
  L3_2 = L3_2()
  L2_2.num = L3_2
  L3_2 = CreateArchiveMaxNum
  L3_2 = L3_2()
  L2_2.max = L3_2
  L3_2 = {}
  L3_2.textid = 32017
  L4_2 = GetDownArchiveNum
  L4_2 = L4_2()
  L3_2.num = L4_2
  L4_2 = DownArchiveMaxNum
  L4_2 = L4_2()
  L3_2.max = L4_2
  L1_2[1] = L2_2
  L1_2[2] = L3_2
  L0_2 = L1_2
  L1_2 = ipairs
  L2_2 = L0_2
  L1_2, L2_2, L3_2 = L1_2(L2_2)
  for L4_2, L5_2 in L1_2, L2_2, L3_2 do
    L6_2 = GetS
    L7_2 = L5_2.textid
    L6_2 = L6_2(L7_2)
    L7_2 = L5_2.num
    L8_2 = L5_2.max
    if L7_2 > L8_2 then
      L7_2 = L6_2
      L8_2 = "  #ce91514("
      L9_2 = L5_2.num
      L10_2 = "/"
      L11_2 = L5_2.max
      L12_2 = ")"
      L6_2 = L7_2 .. L8_2 .. L9_2 .. L10_2 .. L11_2 .. L12_2
    else
      L7_2 = L6_2
      L8_2 = "  ("
      L9_2 = L5_2.num
      L10_2 = "/"
      L11_2 = L5_2.max
      L12_2 = ")"
      L6_2 = L7_2 .. L8_2 .. L9_2 .. L10_2 .. L11_2 .. L12_2
    end
    L7_2 = getglobal
    L8_2 = "LobbyFrameArchiveFrameRecordListT"
    L9_2 = L4_2
    L10_2 = "Name"
    L8_2 = L8_2 .. L9_2 .. L10_2
    L7_2 = L7_2(L8_2)
    L8_2 = L7_2
    L7_2 = L7_2.SetText
    L9_2 = L6_2
    L10_2 = 142
    L11_2 = 135
    L12_2 = 119
    L7_2(L8_2, L9_2, L10_2, L11_2, L12_2)
  end
  L0_2 = nil
end

UpdateLobbyFrameArchiveFrameRecordList = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = GetInst
  L1_2 = "UIEvtHook"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.EventHook
  L2_2 = arg1
  L3_2 = GameEventQue
  L4_2 = L3_2
  L3_2 = L3_2.getCurEvent
  L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2 = L3_2(L4_2)
  L0_2 = L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2)
  if L0_2 then
    return
  end
  L0_2 = getglobal
  L1_2 = "LobbyFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = arg1
  if L1_2 == "GE_WORLDLIST_CHANGE" then
    L1_2 = ArchiveWorldDesc
    if L1_2 ~= nil then
      L1_2 = GetCurArchiveMapInfo
      L2_2 = "ArchiveWorldDesc"
      L1_2 = L1_2(L2_2)
      ArchiveWorldDesc = L1_2
    end
    L2_2 = L0_2
    L1_2 = L0_2.IsShown
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = IsNeedReset
      if not L1_2 then
        L1_2 = GetArchiveData
        L1_2 = L1_2()
        gAchiveDataList = L1_2
        return
      end
      L1_2 = GameEventQue
      L2_2 = L1_2
      L1_2 = L1_2.getCurEvent
      L1_2 = L1_2(L2_2)
      L2_2 = UpdateArchive
      L2_2()
      L2_2 = SelectArchiveIndex
      if not (L2_2 < 0) then
        L2_2 = DeleteMapIndex
        L3_2 = SelectArchiveIndex
        if L2_2 ~= L3_2 then
          goto lbl_53
        end
      end
      L2_2 = SetHightLightArchiveBtn
      L3_2 = nil
      L2_2(L3_2)
      goto lbl_78
      ::lbl_53::
      L2_2 = DeleteMapIndex
      if L2_2 ~= -1 then
        L2_2 = DeleteMapIndex
        L3_2 = SelectArchiveIndex
        if L2_2 < L3_2 then
          L2_2 = SelectArchiveIndex
          L2_2 = L2_2 - 1
          SelectArchiveIndex = L2_2
        end
      end
      L2_2 = getglobal
      L3_2 = "ArchiveBox"
      L2_2 = L2_2(L3_2)
      L4_2 = L2_2
      L3_2 = L2_2.cellAtIndex
      L5_2 = SelectArchiveIndex
      L3_2 = L3_2(L4_2, L5_2)
      L4_2 = SetHightLightArchiveBtn
      if L3_2 then
        L6_2 = L3_2
        L5_2 = L3_2.GetName
        L5_2 = L5_2(L6_2)
        if L5_2 then
          goto lbl_77
        end
      end
      L5_2 = nil
      ::lbl_77::
      L4_2(L5_2)
      ::lbl_78::
      L2_2 = DeleteMapIndex
      if 0 <= L2_2 then
        L2_2 = SetDefaultArchiveBtn
        L2_2()
        L2_2 = RemoveRecordMapList
        L3_2 = DeleteMapFormWid
        L2_2(L3_2)
        L2_2 = -1
        DeleteMapIndex = L2_2
        L2_2 = 0
        DeleteMapFormWid = L2_2
        L2_2 = StatisticsTools
        L3_2 = L2_2
        L2_2 = L2_2.gameEvent
        L4_2 = "DelMap"
        L2_2(L3_2, L4_2)
      end
      L2_2 = UpdateLobbyFrameArchiveFrameRecordList
      L2_2()
    else
      L1_2 = GetArchiveData
      L1_2 = L1_2()
      gAchiveDataList = L1_2
    end
  else
    L1_2 = arg1
    if L1_2 == "GE_WORLD_CHANGE" then
      L1_2 = GameEventQue
      L2_2 = L1_2
      L1_2 = L1_2.getCurEvent
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2.body
      L2_2 = L2_2.worldchange
      L2_2 = L2_2.owid
      L3_2 = UpdateWorld
      L4_2 = L2_2
      L3_2(L4_2)
    else
      L1_2 = arg1
      if L1_2 == "GIE_NET_ANOMALY" then
        L1_2 = getglobal
        L2_2 = "LoadLoopFrame"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.IsShown
        L1_2 = L1_2(L2_2)
        if L1_2 then
          L1_2 = ShowLoadLoopFrame
          L2_2 = false
          L1_2(L2_2)
        end
      else
        L1_2 = arg1
        if L1_2 == "GIE_NET_CHANGE" then
          L1_2 = CanUseNet
          L1_2 = L1_2()
          if L1_2 then
            L1_2 = GetClientInfo
            L1_2 = L1_2()
            L2_2 = L1_2
            L1_2 = L1_2.getNetworkState
            L1_2 = L1_2(L2_2)
            if L1_2 == 0 then
              L2_2 = ShowGameTips
              L3_2 = GetS
              L4_2 = 161
              L3_2 = L3_2(L4_2)
              L4_2 = 3
              L2_2(L3_2, L4_2)
            end
          end
        else
          L1_2 = arg1
          if L1_2 == "GIE_APPBACK_PRESSED" then
            L1_2 = getglobal
            L2_2 = "GameSetFrame"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.IsShown
            L1_2 = L1_2(L2_2)
            if L1_2 then
              L1_2 = getglobal
              L2_2 = "GameSetFrame"
              L1_2 = L1_2(L2_2)
              L2_2 = L1_2
              L1_2 = L1_2.Hide
              L1_2(L2_2)
            else
              L1_2 = getglobal
              L2_2 = "FeedBackFrame"
              L1_2 = L1_2(L2_2)
              L2_2 = L1_2
              L1_2 = L1_2.IsShown
              L1_2 = L1_2(L2_2)
              if L1_2 then
                L1_2 = getglobal
                L2_2 = "FeedBackFrame"
                L1_2 = L1_2(L2_2)
                L2_2 = L1_2
                L1_2 = L1_2.Hide
                L1_2(L2_2)
              else
                L1_2 = getglobal
                L2_2 = "SetMenuFrame"
                L1_2 = L1_2(L2_2)
                L2_2 = L1_2
                L1_2 = L1_2.IsShown
                L1_2 = L1_2(L2_2)
                if L1_2 then
                  L1_2 = getglobal
                  L2_2 = "SetMenuFrame"
                  L1_2 = L1_2(L2_2)
                  L2_2 = L1_2
                  L1_2 = L1_2.Hide
                  L1_2(L2_2)
                else
                  L1_2 = CurWorld
                  if L1_2 then
                    L1_2 = CurWorld
                    L2_2 = L1_2
                    L1_2 = L1_2.getOWID
                    L1_2 = L1_2(L2_2)
                    L2_2 = NewbieWorldId2
                    if L1_2 == L2_2 then
                      L1_2 = PlayMainFrameGuideSkip_OnClick
                      L1_2()
                  end
                  else
                    L1_2 = GetInst
                    L2_2 = "MiniUIManager"
                    L1_2 = L1_2(L2_2)
                    if L1_2 then
                      L1_2 = GetInst
                      L2_2 = "MiniUIManager"
                      L1_2 = L1_2(L2_2)
                      L2_2 = L1_2
                      L1_2 = L1_2.GetUI
                      L3_2 = "ForseGuideMain"
                      L1_2 = L1_2(L2_2, L3_2)
                      if L1_2 then
                        L1_2 = MessageBox
                        L2_2 = 5
                        L3_2 = GetS
                        L4_2 = 86034
                        L3_2 = L3_2(L4_2)
                        
                        function L4_2(A0_3)
                          local L1_3, L2_3, L3_3
                          if A0_3 == "left" then
                            L1_3 = GetInst
                            L2_3 = "ForceGuideStepControl"
                            L1_3 = L1_3(L2_3)
                            if L1_3 then
                              L3_3 = L1_3
                              L2_3 = L1_3.ExitGuide
                              L2_3(L3_3)
                            end
                          end
                        end
                        
                        L1_2(L2_2, L3_2, L4_2)
                    end
                    else
                      L1_2 = getglobal
                      L2_2 = "SetMenuFrame"
                      L1_2 = L1_2(L2_2)
                      L2_2 = L1_2
                      L1_2 = L1_2.Show
                      L1_2(L2_2)
                    end
                  end
                end
              end
            end
          else
            L1_2 = arg1
            if L1_2 == "GIE_RSCONNECT_RESULT" then
            else
              L1_2 = arg1
              if L1_2 == "GE_MAP_LOADED_RESULT" then
                L1_2 = GameEventQue
                L2_2 = L1_2
                L1_2 = L1_2.getCurEvent
                L1_2 = L1_2(L2_2)
                L2_2 = L1_2.body
                L2_2 = L2_2.maploadedresult
                L2_2 = L2_2.result
                L3_2 = L1_2.body
                L3_2 = L3_2.maploadedresult
                L3_2 = L3_2.fromowid
                L4_2 = print
                L5_2 = "kekeke GE_MAP_LOADED_RESULT"
                L6_2 = L2_2
                L7_2 = L3_2
                L4_2(L5_2, L6_2, L7_2)
                L4_2 = CheckRecordedFromWidByUin
                L5_2 = AccountManager
                L6_2 = L5_2
                L5_2 = L5_2.getUin
                L5_2, L6_2, L7_2, L8_2, L9_2, L10_2 = L5_2(L6_2)
                L4_2, L5_2 = L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2)
                if L2_2 == 1 and L3_2 then
                  L6_2 = tonumber
                  L7_2 = L3_2
                  L6_2 = L6_2(L7_2)
                  if 1 < L6_2 then
                    L6_2 = type
                    L7_2 = L5_2
                    L6_2 = L6_2(L7_2)
                    if L6_2 == "table" then
                      L6_2 = tostring
                      L7_2 = EncodeFromWid
                      L8_2 = L3_2
                      L7_2, L8_2, L9_2, L10_2 = L7_2(L8_2)
                      L6_2 = L6_2(L7_2, L8_2, L9_2, L10_2)
                      if L6_2 ~= nil then
                        L7_2 = table
                        L7_2 = L7_2.insert
                        L8_2 = L5_2.map_time
                        L9_2 = L6_2
                        L7_2(L8_2, L9_2)
                        L7_2 = print
                        L8_2 = "kekeke GE_MAP_LOADED_RESULT2:"
                        L9_2 = L5_2.map_time
                        L10_2 = L6_2
                        L7_2(L8_2, L9_2, L10_2)
                        L7_2 = print
                        L8_2 = "kekeke GE_MAP_LOADED_RESULT3:"
                        L9_2 = mapservice
                        L9_2 = L9_2.mapFromWidList
                        L7_2(L8_2, L9_2)
                        L7_2 = SaveMapFromWidFile
                        L7_2()
                      end
                    end
                  end
                end
              else
                L1_2 = arg1
                if L1_2 == "GE_GAME_RESUME_FRONT" then
                  L1_2 = AccountManager
                  L2_2 = L1_2
                  L1_2 = L1_2.performResumeUpdateMyWorldList
                  L1_2(L2_2)
                  L1_2 = GetInst
                  L2_2 = "TeamupService"
                  L1_2 = L1_2(L2_2)
                  L2_2 = L1_2
                  L1_2 = L1_2.DecodeTeamInviteInfo
                  L1_2(L2_2)
                  L1_2 = GetInst
                  L2_2 = "MusicNumShareManager"
                  L1_2 = L1_2(L2_2)
                  if L1_2 then
                    L1_2 = GetInst
                    L2_2 = "MusicNumShareManager"
                    L1_2 = L1_2(L2_2)
                    L2_2 = L1_2
                    L1_2 = L1_2.OnResume
                    L1_2(L2_2)
                  end
                  L1_2 = GetInst
                  L2_2 = "ActivityMoneyGodManager"
                  L1_2 = L1_2(L2_2)
                  if L1_2 then
                    L1_2 = GetInst
                    L2_2 = "ActivityMoneyGodManager"
                    L1_2 = L1_2(L2_2)
                    L2_2 = L1_2
                    L1_2 = L1_2.OnResume
                    L1_2(L2_2)
                  end
                  L1_2 = GetInst
                  L2_2 = "ActivityAwakenManager"
                  L1_2 = L1_2(L2_2)
                  if L1_2 then
                    L1_2 = GetInst
                    L2_2 = "ActivityAwakenManager"
                    L1_2 = L1_2(L2_2)
                    L2_2 = L1_2
                    L1_2 = L1_2.OnResume
                    L1_2(L2_2)
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end

LobbyFrame_OnEvent = L21_1

function L21_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2
  L1_2 = getglobal
  L2_2 = "LobbyFrameArchiveFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = GetArchiveData
    L1_2 = L1_2()
    gAchiveDataList = L1_2
    L1_2 = nil
    L2_2 = getglobal
    L3_2 = "ArchiveBox"
    L2_2 = L2_2(L3_2)
    L3_2 = 1
    L4_2 = gAchiveDataList
    L4_2 = #L4_2
    L5_2 = 1
    for L6_2 = L3_2, L4_2, L5_2 do
      L7_2 = gAchiveDataList
      L7_2 = L7_2[L6_2]
      L7_2 = L7_2.info
      L9_2 = L2_2
      L8_2 = L2_2.cellAtIndex
      L10_2 = L6_2 - 1
      L8_2 = L8_2(L9_2, L10_2)
      L1_2 = L8_2
      if L1_2 and L7_2 then
        L9_2 = L1_2
        L8_2 = L1_2.GetClientUserDataLL
        L10_2 = 0
        L8_2 = L8_2(L9_2, L10_2)
        L10_2 = L1_2
        L9_2 = L1_2.GetName
        L9_2 = L9_2(L10_2)
        if A0_2 == L8_2 then
          L10_2 = L7_2.worldid
          if A0_2 == L10_2 then
            L10_2 = UpdateArchiveBtnInfo
            L11_2 = {}
            L12_2 = L6_2 - 1
            L11_2.index = L12_2
            L13_2 = L1_2
            L12_2 = L1_2.GetName
            L12_2 = L12_2(L13_2)
            L11_2.name = L12_2
            L12_2 = gAchiveDataList
            L12_2 = L12_2[L6_2]
            L11_2.data = L12_2
            L12_2 = false
            L10_2(L11_2, L12_2)
            break
          end
          L10_2 = UpdateArchive
          L10_2()
          break
        end
      end
    end
  end
end

UpdateWorld = L21_1

function L21_1(A0_2)
  local L1_2, L2_2
  L1_2 = pcall
  
  function L2_2()
    local L0_3, L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3, L9_3, L10_3
    L1_3 = getglobal
    L2_3 = "ArchiveBox"
    L1_3 = L1_3(L2_3)
    L2_3 = 1
    L3_3 = gAchiveDataList
    L3_3 = #L3_3
    L4_3 = 1
    for L5_3 = L2_3, L3_3, L4_3 do
      L6_3 = gAchiveDataList
      L6_3 = L6_3[L5_3]
      L6_3 = L6_3.info
      L7_3 = L6_3.worldid
      L8_3 = owid
      if L7_3 == L8_3 then
        L8_3 = L1_3
        L7_3 = L1_3.cellAtIndex
        L9_3 = L5_3 - 1
        L7_3 = L7_3(L8_3, L9_3)
        L0_3 = L7_3
        if L0_3 then
          L7_3 = UpdateArchiveBtnInfo
          L8_3 = {}
          L9_3 = L5_3 - 1
          L8_3.index = L9_3
          L10_3 = L0_3
          L9_3 = L0_3.GetName
          L9_3 = L9_3(L10_3)
          L8_3.name = L9_3
          L9_3 = gAchiveDataList
          L9_3 = L9_3[L5_3]
          L8_3.data = L9_3
          L9_3 = false
          L7_3(L8_3, L9_3)
        end
      end
    end
  end
  
  L1_2(L2_2)
end

OnlineBackupUpdateWorld = L21_1

function L21_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = 1
  L1_2 = ARCHIVE_MAX
  L2_2 = 1
  for L3_2 = L0_2, L1_2, L2_2 do
    L4_2 = AccountManager
    L5_2 = L4_2
    L4_2 = L4_2.getMyWorldList
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.getNumWorld
    L4_2 = L4_2(L5_2)
    if L3_2 == L4_2 then
      return L3_2
    end
  end
  L0_2 = nil
  return L0_2
end

GetNewestIndex = L21_1
L21_1 = nil

function L22_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getNoviceGuideState
  L2_2 = "guidebackup"
  L0_2 = L0_2(L1_2, L2_2)
  if not L0_2 then
    L0_2 = ArchiveBackupGuideIndex
    if L0_2 ~= nil then
      goto lbl_21
    end
  end
  L0_2 = getglobal
  L1_2 = "ArchiveBackupGuide1"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "ArchiveBackupGuide2"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  do return end
  ::lbl_21::
  L0_2 = getglobal
  L1_2 = "ArchiveBox"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.getCurOffsetY
  L0_2 = L0_2(L1_2)
  L1_2 = math
  L1_2 = L1_2.abs
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  L2_2 = UIFrameMgr
  L3_2 = L2_2
  L2_2 = L2_2.GetScreenScaleY
  L2_2 = L2_2(L3_2)
  L2_2 = 108 * L2_2
  if L1_2 < L2_2 then
  else
    L1_2 = getglobal
    L2_2 = "ArchiveBackupGuide1"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "ArchiveBackupGuide2"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
end

UpdateArchiveBackupGuideDisp = L22_1

function L22_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  ArchiveBackupGuideIndex = L0_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getNoviceGuideState
  L2_2 = "guidebackup"
  L0_2 = L0_2(L1_2, L2_2)
  if not L0_2 then
    L0_2 = 1
    L1_2 = AccountManager
    L2_2 = L1_2
    L1_2 = L1_2.getMyWorldList
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.getNumWorld
    L1_2 = L1_2(L2_2)
    L2_2 = 1
    for L3_2 = L0_2, L1_2, L2_2 do
      L4_2 = AccountManager
      L5_2 = L4_2
      L4_2 = L4_2.getMyWorldList
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.getWorldDesc
      L6_2 = L3_2 - 1
      L4_2 = L4_2(L5_2, L6_2)
      L5_2 = IsNewbieWorld
      L6_2 = L4_2.worldid
      L5_2 = L5_2(L6_2)
      if not L5_2 then
        L5_2 = WorldBackupMgr
        L6_2 = L5_2
        L5_2 = L5_2.checkWorldHasBackup
        L7_2 = L4_2.worldid
        L5_2 = L5_2(L6_2, L7_2)
        if L5_2 then
          L5_2 = AccountManager
          L6_2 = L5_2
          L5_2 = L5_2.setNoviceGuideState
          L7_2 = "guidebackup"
          L8_2 = true
          L5_2(L6_2, L7_2, L8_2)
          break
        else
          ArchiveBackupGuideIndex = L3_2
          break
        end
      end
    end
  end
  L0_2 = UpdateArchiveBackupGuideDisp
  L0_2()
end

UpdateArchiveBackupGuideAll = L22_1

function L22_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = gIsSingleGame
  if L0_2 then
    return
  end
  L0_2 = print
  L1_2 = "checkRealNameAuth(): ns_data.hasCheckRealNameAuth = "
  L2_2 = ns_data
  L2_2 = L2_2.hasCheckRealNameAuth
  L0_2(L1_2, L2_2)
  L0_2 = ns_data
  L0_2 = L0_2.hasCheckRealNameAuth
  if not L0_2 then
    L0_2 = ns_data
    L0_2.hasCheckRealNameAuth = 1
    L0_2 = AccountManager
    L0_2 = L0_2.get_antiaddiction_def
    if L0_2 then
      L0_2 = AccountManager
      L1_2 = L0_2
      L0_2 = L0_2.get_antiaddiction_def
      L0_2 = L0_2(L1_2)
      L1_2 = print
      L2_2 = "checkRealNameAuth(): def = "
      L3_2 = L0_2
      L1_2(L2_2, L3_2)
      if L0_2 then
        L1_2 = type
        L2_2 = L0_2
        L1_2 = L1_2(L2_2)
        if L1_2 == "table" then
          L1_2 = print
          L2_2 = "checkRealNameAuth(): def.ForceAuth = "
          L3_2 = L0_2.ForceAuth
          L1_2(L2_2, L3_2)
          L1_2 = print
          L2_2 = "checkRealNameAuth(): def.AntiAddiction = "
          L3_2 = L0_2.AntiAddiction
          L1_2(L2_2, L3_2)
          L1_2 = print
          L2_2 = "checkRealNameAuth(): def.Auth = "
          L3_2 = L0_2.Auth
          L1_2(L2_2, L3_2)
          L1_2 = L0_2.AntiAddiction
          if L1_2 then
            L1_2 = L0_2.AntiAddiction
            L1_2 = L1_2 == 1
            FcmSwitch = L1_2
          else
            L1_2 = true
            FcmSwitch = L1_2
          end
          L1_2 = L0_2.Auth
          if L1_2 then
            L1_2 = L0_2.Auth
            L1_2 = 0 < L1_2
            RealNameAuthSwitch = L1_2
          else
            L1_2 = true
            RealNameAuthSwitch = L1_2
          end
          L1_2 = L0_2.ForceAuth
          if L1_2 then
            L1_2 = L0_2.ForceAuth
            L1_2 = L1_2 == 2
            ForceRealNameAuthSwitch = L1_2
          else
            L1_2 = true
            ForceRealNameAuthSwitch = L1_2
          end
          L1_2 = UpdateRealNameAuthFrameState
          L2_2 = "LobbyFrame_OnShow"
          L1_2(L2_2)
        end
      end
    end
  end
end

checkRealNameAuth = L22_1

function L22_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getUin
  L0_2 = L0_2(L1_2)
  L1_2 = g_http_common
  L2_2 = "/miniw/achieve?act=query_all_achieve_task&op_uin="
  L3_2 = L0_2
  L4_2 = "&"
  L5_2 = http_getS1
  L5_2 = L5_2()
  L1_2 = L1_2 .. L2_2 .. L3_2 .. L4_2 .. L5_2
  L2_2 = ns_http
  L2_2 = L2_2.func
  L2_2 = L2_2.rpc
  L3_2 = L1_2
  L4_2 = RespSelfAchieveInfo
  L5_2 = {}
  L6_2 = ext_callback
  L5_2.callback = L6_2
  L6_2 = nil
  L7_2 = true
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
end

ReqSelfAchieveInfo = L22_1

function L22_1(A0_2)
  local L1_2, L2_2
  if A0_2 then
    L1_2 = A0_2.ret
    if L1_2 == 0 then
      L1_2 = ns_data
      L2_2 = A0_2.total_achieve
      if not L2_2 then
        L2_2 = 0
      end
      L1_2.self_total_achieve = L2_2
    end
  end
end

RespSelfAchieveInfo = L22_1
L22_1 = true

function L23_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = 0
  gCurrentSelectWorldId = L0_2
  L0_2 = false
  IsCreatingColloborationModeRoom = L0_2
  L0_2 = UpdateLobbyFrameArchiveFrameRecordList
  L0_2()
  L0_2 = checkRealNameAuth
  L0_2()
  L0_2 = SetLobbyFrameModelView
  L0_2()
  L0_2 = SetLobbyFrameHeadInfo
  L0_2()
  L0_2 = ShowRecordList
  L1_2 = false
  L0_2(L1_2)
  L0_2 = HideMapDetailInfo
  L0_2()
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getNoviceGuideState
  L2_2 = "createmap"
  L0_2 = L0_2(L1_2, L2_2)
  if not L0_2 then
    L0_2 = getglobal
    L1_2 = "CreateArchiveCreateRedTag"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  else
    L0_2 = getglobal
    L1_2 = "CreateArchiveCreateRedTag"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = updateLobbyFrameData
  L0_2()
  L0_2 = UpdateArchive
  L0_2()
  L0_2 = SetDefaultArchiveBtn
  L0_2()
  L0_2 = GetChannelConfig
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.getVersionParamInt
  L2_2 = "AccountOpBtn"
  L3_2 = 1
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  if L0_2 == 1 then
    L0_2 = gIsSingleGame
    if not L0_2 then
      L0_2 = getglobal
      L1_2 = "LobbyFrameAccountBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
  end
  else
    L0_2 = getglobal
    L1_2 = "LobbyFrameAccountBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = NewbieGuideManager
  if L0_2 then
    L0_2 = NewbieGuideManager
    L1_2 = L0_2
    L0_2 = L0_2.IsSwitch
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = threadpool
      L1_2 = L0_2
      L0_2 = L0_2.delay
      L2_2 = 0.5
      
      function L3_2()
        local L0_3, L1_3
        L0_3 = NewbieGuideManager
        L1_3 = L0_3
        L0_3 = L0_3.StartShowMapCreateHelp
        L0_3(L1_3)
      end
      
      L0_2(L1_2, L2_2, L3_2)
  end
  else
    L0_2 = CreateMapGuide
    L0_2()
  end
  L0_2 = UpdateLobbyForIosReview
  L0_2()
  L0_2 = ResourceCenterInitResLib
  L0_2()
  L0_2 = ModMgr
  L1_2 = L0_2
  L0_2 = L0_2.checkUserModDir
  L0_2(L1_2)
  L0_2 = ShopInit
  L0_2()
  L0_2 = LobbyFrame21ADBtnCanShow
  L0_2()
  L0_2 = AdvertCommonHandle
  L1_2 = L0_2
  L0_2 = L0_2.ShowAdvert
  L2_2 = 22
  L3_2 = ADVERT_PLAYTYPE
  L3_2 = L3_2.AUTOSHOW_DIALOG
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetCtrl
  L2_2 = "AccountGameMode"
  L3_2 = "uiCtrlOpenList"
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  if L0_2 then
    L0_2 = GetInst
    L1_2 = "UIManager"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.GetCtrl
    L2_2 = "AccountGameMode"
    L0_2 = L0_2(L1_2, L2_2)
    L1_2 = L0_2
    L0_2 = L0_2.Refresh
    L0_2(L1_2)
  end
  L0_2 = LobbyFrame_BuriedDatapoints
  L0_2()
  L0_2 = UIAchievementMgr
  L1_2 = L0_2
  L0_2 = L0_2.GetAchievementPanelData
  L0_2 = L0_2(L1_2)
  L0_2 = L0_2.achieveValue
  L1_2 = L0_2.Num
  if L1_2 then
    L1_2 = L0_2.Num
    if 0 < L1_2 then
      L1_2 = ns_data
      L2_2 = L0_2.Num
      L1_2.self_total_achieve = L2_2
  end
  else
    L1_2 = ReqSelfAchieveInfo
    L1_2()
  end
  L1_2 = IsUserOuterChecker
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getUin
  L2_2, L3_2, L4_2, L5_2 = L2_2(L3_2)
  L1_2 = L1_2(L2_2, L3_2, L4_2, L5_2)
  if L1_2 then
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameMyModsBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameClearAllBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  else
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameMyModsBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameArchiveFrameClearAllBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
  L1_2 = ARMotionCapture
  L2_2 = L1_2
  L1_2 = L1_2.GetSeatOpenState
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = getglobal
    L2_2 = "LobbyFrameUseActionBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "LobbyFrameUseActionBtnPermitPoint"
    L1_2 = L1_2(L2_2)
    L2_2 = CanCurUseRoleSupportARAction
    L2_2 = L2_2()
    if L2_2 then
      L3_2 = L1_2
      L2_2 = L1_2.Hide
      L2_2(L3_2)
    else
      L3_2 = L1_2
      L2_2 = L1_2.Show
      L2_2(L3_2)
    end
  else
    L1_2 = getglobal
    L2_2 = "LobbyFrameUseActionBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
  L1_2 = WWW_get_building_bag_unlock_info
  L1_2()
  L1_2 = LobbyFrame_FirstShow
  if L1_2 then
    L1_2 = false
    LobbyFrame_FirstShow = L1_2
    L1_2 = WWW_GetMuteData
    L1_2()
  end
  L1_2 = CheckNeedShowExternalRecommend
  L1_2()
  L1_2 = standReportEvent
  L2_2 = "32"
  L3_2 = "MINI_OLDGAMEOPEN_GAME_1"
  L4_2 = "-"
  L5_2 = "view"
  L1_2(L2_2, L3_2, L4_2, L5_2)
  L1_2 = SetEnterMainMenuBy
  L2_2 = "standalone"
  L1_2(L2_2)
end

LobbyFrame_OnShow = L23_1

function L23_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = IsInIosSpecialReview
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "LobbyFrameCloseBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "LobbyFrameRoleView"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "LobbyFrameAccountBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "LobbyFrameBkg"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetTexture
    L2_2 = "ui/login_bg2.png"
    L0_2(L1_2, L2_2)
    L0_2 = getglobal
    L1_2 = "LobbyFrameArchiveFrameMyModsBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = InteractiveBtn_ShowOrHide
    L1_2 = flase
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "GongNengFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "GongNengFrameStoreGNBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "GongNengFrameStoreGNBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetPoint
    L2_2 = "topright"
    L3_2 = "GongNengFrame"
    L4_2 = "topright"
    L5_2 = -10
    L6_2 = 9
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2)
    L0_2 = getglobal
    L1_2 = "GongNengFrameActivityGNBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "LobbyFrameArchiveFrameDownArchive"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = CheckIosOverseaForGuangDongGamers
  L0_2()
end

UpdateLobbyForIosReview = L23_1

function L23_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "LobbyFrameRoleView"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.getRotateAngle
  L0_2 = L0_2(L1_2)
  InitModelViewAngle = L0_2
  L0_2 = getglobal
  L1_2 = "LobbyFrameViewJumpStore"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

LobbyFrameRotateView_OnMouseDown = L23_1

function L23_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "LobbyFrameViewJumpStore"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
end

LobbyFrameRotateView_OnMouseUp = L23_1

function L23_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = getglobal
  L1_2 = "LobbyFrameRoleView"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.getActorPosX
  L0_2 = L0_2(L1_2)
  L1_2 = getglobal
  L2_2 = "LobbyFrameRoleView"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getActorPosY
  L1_2 = L1_2(L2_2)
  L2_2 = arg1
  L3_2 = L0_2 - 170
  if L2_2 > L3_2 then
    L2_2 = arg1
    L3_2 = L0_2 + 170
    if L2_2 < L3_2 then
      L2_2 = arg2
      L3_2 = L1_2 - 410
      if L2_2 > L3_2 then
        L2_2 = arg2
        L3_2 = L1_2 + 30
        if L2_2 < L3_2 then
          L2_2 = arg1
          L3_2 = arg3
          L2_2 = L2_2 - L3_2
          L2_2 = L2_2 * 1
          if 360 < L2_2 then
            L2_2 = L2_2 - 360
          end
          if L2_2 < -360 then
            L2_2 = L2_2 + 360
          end
          L3_2 = InitModelViewAngle
          L2_2 = L2_2 + L3_2
          L3_2 = ActorAnimCtrl
          L3_2.IsAngle = false
          L3_2 = getglobal
          L4_2 = "LobbyFrameRoleView"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.setRotateAngle
          L5_2 = L2_2
          L3_2(L4_2, L5_2)
        end
      end
    end
  end
end

LobbyFrameRotateView_OnMouseMove = L23_1

function L23_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = GetPlayer2Model
  L0_2 = L0_2()
  if L0_2 == nil then
    return
  end
  L1_2 = Log
  L2_2 = "Lobby1"
  L1_2(L2_2)
  L1_2 = getglobal
  L2_2 = "LobbyFrameBkg"
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = "LobbyFrameRoleView"
  L2_2 = L2_2(L3_2)
  L4_2 = L1_2
  L3_2 = L1_2.SetTexture
  L5_2 = "ui/mobile/texture0/bigtex/dtxx_beijingtu.png"
  L3_2(L4_2, L5_2)
  L3_2 = lobbyIsAvtModel
  if L3_2 then
    L3_2 = UIActorBodyManager
    L4_2 = L3_2
    L3_2 = L3_2.getAvatarBody
    L5_2 = 97
    L6_2 = false
    L3_2 = L3_2(L4_2, L5_2, L6_2)
    L0_2 = L3_2
  end
  L3_2 = MODELVIEW_DECOUPLE_FROM_ACTORBODY
  if L3_2 then
    L4_2 = L2_2
    L3_2 = L2_2.attachActorBody
    L5_2 = L0_2
    L6_2 = 0
    L7_2 = false
    L3_2(L4_2, L5_2, L6_2, L7_2)
  else
    L4_2 = L0_2
    L3_2 = L0_2.attachUIModelView
    L5_2 = L2_2
    L6_2 = 0
    L7_2 = false
    L3_2(L4_2, L5_2, L6_2, L7_2)
  end
  L4_2 = L0_2
  L3_2 = L0_2.setScale
  L5_2 = 1.2
  L3_2(L4_2, L5_2)
  if L0_2 then
    L3_2 = t_exhibition
    L3_2 = L3_2.mood_icon
    if L3_2 then
      L3_2 = t_exhibition
      L3_2 = L3_2.mood_icon
      if L3_2 ~= "" then
        L3_2 = print
        L4_2 = "mood_icon = "
        L5_2 = t_exhibition
        L5_2 = L5_2.mood_icon
        L4_2 = L4_2 .. L5_2
        L3_2(L4_2)
        L3_2 = ZoneGetModeViewAnimId
        L4_2 = t_exhibition
        L4_2 = L4_2.mood_icon
        L3_2, L4_2 = L3_2(L4_2)
        L5_2 = lobbyIsAvtModel
        if L5_2 then
          L5_2 = UIActorBodyManager
          L6_2 = L5_2
          L5_2 = L5_2.getAvatarBody
          L7_2 = 97
          L8_2 = false
          L5_2 = L5_2(L6_2, L7_2, L8_2)
          L0_2 = L5_2
        else
          L5_2 = GetPlayer2Model
          L5_2 = L5_2()
          L0_2 = L5_2
        end
        if L0_2 == nil then
          return
        end
        L6_2 = L0_2
        L5_2 = L0_2.stopAnimBySeqId
        L7_2 = L3_2
        L5_2(L6_2, L7_2)
        if L4_2 and "" ~= L4_2 then
          L5_2 = print
          L6_2 = "ZoneStopPlayAnim:222:"
          L7_2 = ", effect = "
          L8_2 = L4_2
          L6_2 = L6_2 .. L7_2 .. L8_2
          L5_2(L6_2)
          L5_2 = getglobal
          L6_2 = t_exhibition
          L7_2 = L6_2
          L6_2 = L6_2.getModelViewUiName
          L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2)
          L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2)
          L7_2 = L5_2
          L6_2 = L5_2.IsShown
          L6_2 = L6_2(L7_2)
          if L6_2 then
            L7_2 = L5_2
            L6_2 = L5_2.stopEffect
            L8_2 = L4_2
            L9_2 = 0
            L6_2(L7_2, L8_2, L9_2)
          end
        end
      end
    end
  end
  L4_2 = L2_2
  L3_2 = L2_2.setRotateAngle
  L5_2 = 0
  L3_2(L4_2, L5_2)
  L4_2 = L2_2
  L3_2 = L2_2.playActorAnim
  L5_2 = 100108
  L6_2 = 0
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameRotateView"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Hide
  L3_2(L4_2)
  L4_2 = L0_2
  L3_2 = L0_2.setAnimSwitchIsCall
  L5_2 = true
  L3_2(L4_2, L5_2)
  L4_2 = L2_2
  L3_2 = L2_2.playEffect
  L5_2 = 1038
  L6_2 = 0
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getRoleSkinModel
  L3_2 = L3_2(L4_2)
  if 0 < L3_2 then
    L4_2 = RoleSkinCsv
    L5_2 = L4_2
    L4_2 = L4_2.get
    L6_2 = L3_2
    L4_2 = L4_2(L5_2, L6_2)
    if L4_2 ~= nil then
      L5_2 = L4_2.ShowTimeEffect
      if L5_2 ~= nil then
        L6_2 = L2_2
        L5_2 = L2_2.playEffect
        L7_2 = L4_2.ShowTimeEffect
        L8_2 = 0
        L5_2(L6_2, L7_2, L8_2)
      end
      L5_2 = ""
      L6_2 = L4_2.BackgroundPic
      if L6_2 ~= "" then
        L6_2 = string
        L6_2 = L6_2.format
        L7_2 = "ui/mobile/texture2/bigtex/%s.png"
        L8_2 = L4_2.BackgroundPic
        L6_2 = L6_2(L7_2, L8_2)
        L5_2 = L6_2
        L7_2 = L1_2
        L6_2 = L1_2.SetTexture
        L8_2 = L5_2
        L6_2(L7_2, L8_2)
      end
      L6_2 = L4_2.BackgroundAnim
      if L6_2 ~= "" then
        L6_2 = string
        L6_2 = L6_2.format
        L7_2 = "ui/models/%s.omod"
        L8_2 = L4_2.BackgroundAnim
        L6_2 = L6_2(L7_2, L8_2)
        L5_2 = L6_2
        L7_2 = L2_2
        L6_2 = L2_2.setBackground
        L8_2 = L5_2
        L6_2(L7_2, L8_2)
      else
        L7_2 = L2_2
        L6_2 = L2_2.setBackground
        L8_2 = ""
        L6_2(L7_2, L8_2)
      end
    end
  end
end

SetLobbyFrameModelView = L23_1

function L23_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getRoleModel
  L0_2 = L0_2(L1_2)
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getRoleSkinModel
  L1_2 = L1_2(L2_2)
  if 0 < L1_2 then
    L2_2 = RoleSkinCsv
    L3_2 = L2_2
    L2_2 = L2_2.get
    L4_2 = L1_2
    L2_2 = L2_2(L3_2, L4_2)
    if L2_2 ~= nil then
      L0_2 = L2_2.Head
    end
  end
  L2_2 = getglobal
  L3_2 = "LobbyFrameHeadInfoRoleName"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.SetText
  L4_2 = ReplaceFilterString
  L5_2 = AccountManager
  L6_2 = L5_2
  L5_2 = L5_2.getNickName
  L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2 = L5_2(L6_2)
  L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2 = L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
  L2_2 = getglobal
  L3_2 = "LobbyFrameHeadInfoUin"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.SetText
  L4_2 = GetS
  L5_2 = 359
  L4_2 = L4_2(L5_2)
  L5_2 = GetMyUin
  L5_2 = L5_2()
  L4_2 = L4_2 .. L5_2
  L2_2(L3_2, L4_2)
  L2_2 = getglobal
  L3_2 = "LobbyFrameHeadInfoVipIcon1"
  L2_2 = L2_2(L3_2)
  L3_2 = getglobal
  L4_2 = "LobbyFrameHeadInfoVipIcon2"
  L3_2 = L3_2(L4_2)
  L4_2 = UpdateAccountVipIcons
  L5_2 = L2_2
  L6_2 = L3_2
  L4_2 = L4_2(L5_2, L6_2)
  L5_2 = getglobal
  L6_2 = "LobbyFrameHeadInfoRoleName"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.SetPoint
  L7_2 = "topleft"
  L8_2 = "LobbyFrameHeadInfo"
  L9_2 = "topleft"
  L10_2 = L4_2.nextUiOffsetX
  L10_2 = 80 + L10_2
  L11_2 = 16
  L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
  L5_2 = GetClientInfo
  L5_2 = L5_2()
  L6_2 = L5_2
  L5_2 = L5_2.GetAppId
  L5_2 = L5_2(L6_2)
  if L5_2 ~= 122 then
    L5_2 = GetClientInfo
    L5_2 = L5_2()
    L6_2 = L5_2
    L5_2 = L5_2.GetAppId
    L5_2 = L5_2(L6_2)
    if L5_2 ~= 999 then
      goto lbl_126
    end
  end
  L5_2 = GetClientInfo
  L5_2 = L5_2()
  L6_2 = L5_2
  L5_2 = L5_2.is7k7kVip
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = getglobal
    L6_2 = "LobbyFrameHeadInfo7k7kVipIcon"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetTexUV
    L7_2 = "vip_7k7k_1"
    L5_2(L6_2, L7_2)
    L5_2 = getglobal
    L6_2 = "LobbyFrameHeadInfo7k7kVipIcon"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Show
    L5_2(L6_2)
    L5_2 = getglobal
    L6_2 = "LobbyFrameHeadInfoRoleName"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetPoint
    L7_2 = "topleft"
    L8_2 = "LobbyFrameHeadInfo"
    L9_2 = "topleft"
    L10_2 = 104
    L11_2 = 16
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
  else
    L5_2 = GetClientInfo
    L5_2 = L5_2()
    L6_2 = L5_2
    L5_2 = L5_2.is7k7kYearVip
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L5_2 = getglobal
      L6_2 = "LobbyFrameHeadInfo7k7kVipIcon"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.SetTexUV
      L7_2 = "vip_7k7k_2"
      L5_2(L6_2, L7_2)
      L5_2 = getglobal
      L6_2 = "LobbyFrameHeadInfo7k7kVipIcon"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.Show
      L5_2(L6_2)
      L5_2 = getglobal
      L6_2 = "LobbyFrameHeadInfoRoleName"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.SetPoint
      L7_2 = "topleft"
      L8_2 = "LobbyFrameHeadInfo"
      L9_2 = "topleft"
      L10_2 = 104
      L11_2 = 16
      L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
    else
    end
  end
  ::lbl_126::
  L5_2 = HeadCtrl
  L6_2 = L5_2
  L5_2 = L5_2.CurrentHeadIcon
  L7_2 = "LobbyFrameHeadBtnIcon"
  L5_2(L6_2, L7_2)
  L5_2 = HeadFrameCtrl
  L6_2 = L5_2
  L5_2 = L5_2.CurrentHeadFrame
  L7_2 = "LobbyFrameHeadBtnIconFrame"
  L5_2(L6_2, L7_2)
end

SetLobbyFrameHeadInfo = L23_1
L23_1 = 0
gHeadInfoClickCount = L23_1

function L23_1()
  local L0_2, L1_2, L2_2
  L0_2 = gHeadInfoClickCount
  L0_2 = L0_2 + 1
  gHeadInfoClickCount = L0_2
  L0_2 = gHeadInfoClickCount
  if L0_2 == 2 then
    L0_2 = MapConvertManager
    if L0_2 then
      L0_2 = MapConvertManager
      L0_2 = L0_2.ToolIsOpen
      if L0_2 then
        L0_2 = MapConvertManager
        L1_2 = L0_2
        L0_2 = L0_2.ToolIsOpen
        L0_2 = L0_2(L1_2)
        if L0_2 then
          L0_2 = getShortUin
          L1_2 = AccountManager
          L2_2 = L1_2
          L1_2 = L1_2.getUin
          L1_2, L2_2 = L1_2(L2_2)
          L0_2 = L0_2(L1_2, L2_2)
          L1_2 = GetClientInfo
          L1_2 = L1_2()
          L2_2 = L1_2
          L1_2 = L1_2.getApiId
          L1_2 = L1_2(L2_2)
          if L1_2 == 999 then
            L1_2 = getglobal
            L2_2 = "ArchiveInfoFrameConvertBtn"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.Show
            L1_2(L2_2)
            L1_2 = getglobal
            L2_2 = "LobbyFrameArchiveFrameCheckAll"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.Show
            L1_2(L2_2)
            L1_2 = getglobal
            L2_2 = "LobbyFrameArchiveFrameOneKeyBtn"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.Show
            L1_2(L2_2)
            L1_2 = getglobal
            L2_2 = "LobbyFrameArchiveFrameOneKeyDelBtn"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.Show
            L1_2(L2_2)
            L1_2 = getglobal
            L2_2 = "LobbyFrameArchiveFrameProgress"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.Show
            L1_2(L2_2)
            L1_2 = UpdateArchive
            L1_2()
          end
        end
      end
    end
  end
end

LobbyFrameHeadInfo_OnClick = L23_1

function L23_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = IsCreatingColloborationModeRoom
  if not L0_2 then
    L0_2 = nil
    gCreateRoomWorldID = L0_2
  end
  L0_2 = sendEventReports
  L0_2()
  L0_2 = getglobal
  L1_2 = "LoadLoopFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = ShowLoadLoopFrame
    L1_2 = false
    L0_2(L1_2)
  end
  L0_2 = GetPlayer2Model
  L0_2 = L0_2()
  L1_2 = getglobal
  L2_2 = "LobbyFrameRoleView"
  L1_2 = L1_2(L2_2)
  L3_2 = L1_2
  L2_2 = L1_2.stopEffect
  L4_2 = 1038
  L5_2 = 0
  L2_2(L3_2, L4_2, L5_2)
  L3_2 = L1_2
  L2_2 = L1_2.detachActorBody
  L2_2(L3_2)
  L3_2 = L1_2
  L2_2 = L1_2.IsShown
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L3_2 = L1_2
    L2_2 = L1_2.Hide
    L2_2(L3_2)
  end
  L2_2 = isEducationalVersion
  if L2_2 == false then
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.avatar_seat_current
    L2_2 = L2_2(L3_2)
    if not (L2_2 and 0 < L2_2) or L2_2 <= 20 then
    end
  end
  L2_2 = IsMapDetailInfoShown
  L2_2 = L2_2()
  if L2_2 then
    L2_2 = HideMapDetailInfo
    L2_2()
  end
  L2_2 = IsUIFrameShown
  L3_2 = "ArchiveUseAction"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Close
    L4_2 = "ArchiveUseAction"
    L2_2(L3_2, L4_2)
    return
  end
end

LobbyFrame_OnHide = L23_1

function L23_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Open
  L2_2 = "ArchiveUseAction"
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L1_2 = IsMapDetailInfoShown
    L1_2 = L1_2()
    if L1_2 then
      L1_2 = HideMapDetailInfo
      L1_2()
    end
    L1_2 = CanCurUseRoleSupportARAction
    L1_2 = L1_2()
    if not L1_2 then
      L1_2 = ShowGameTipsWithoutFilter
      L2_2 = GetS
      L3_2 = 20454
      L2_2, L3_2 = L2_2(L3_2)
      L1_2(L2_2, L3_2)
    end
  end
end

LobbyFrameUseActionBtn_OnClick = L23_1

function L23_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L1_2 = 23
  L2_2 = 0
  L3_2 = 0
  L4_2 = GetArchiveData
  L4_2 = L4_2()
  L5_2 = 0
  L6_2 = IsDownWorld
  if L6_2 then
    L6_2 = 1
    L7_2 = ARCHIVE_MAX
    L8_2 = 1
    for L9_2 = L6_2, L7_2, L8_2 do
      L10_2 = #L4_2
      if L9_2 == L10_2 then
        L3_2 = L9_2
      end
    end
  else
    L6_2 = 1
    L7_2 = ARCHIVE_MAX
    L8_2 = 1
    for L9_2 = L6_2, L7_2, L8_2 do
      L10_2 = #L4_2
      if L9_2 <= L10_2 then
        L10_2 = L4_2[L9_2]
        L10_2 = L10_2.info
        L11_2 = L10_2.logintime
        if L2_2 < L11_2 then
          L2_2 = L10_2.logintime
          L3_2 = L9_2
          L5_2 = 1
        end
      end
    end
  end
  if A0_2 then
    L3_2 = A0_2
  end
  if 0 < L3_2 then
    L6_2 = getglobal
    L7_2 = "ArchiveBox"
    L6_2 = L6_2(L7_2)
    L8_2 = L6_2
    L7_2 = L6_2.cellAtIndex
    L9_2 = L3_2 - 1
    L7_2 = L7_2(L8_2, L9_2)
    L8_2 = SetHightLightArchiveBtn
    if L7_2 then
      L10_2 = L7_2
      L9_2 = L7_2.GetName
      L9_2 = L9_2(L10_2)
      if L9_2 then
        goto lbl_55
      end
    end
    L9_2 = nil
    ::lbl_55::
    L8_2(L9_2)
    L8_2 = L3_2 - 1
    SelectArchiveIndex = L8_2
    L8_2 = DeleteMapIndex
    if L8_2 then
      L8_2 = DeleteMapIndex
      if 0 <= L8_2 then
        L8_2 = #L4_2
        L9_2 = DeleteMapIndex
        if L8_2 > L9_2 then
          L8_2 = DeleteMapIndex
          SelectArchiveIndex = L8_2
          L8_2 = DeleteMapIndex
          L8_2 = L8_2 + 2
          idx = L8_2
        else
          L8_2 = #L4_2
          L9_2 = DeleteMapIndex
          if L8_2 == L9_2 then
            L8_2 = DeleteMapIndex
            L8_2 = L8_2 - 1
            SelectArchiveIndex = L8_2
            L8_2 = DeleteMapIndex
            L8_2 = L8_2 + 2
            idx = L8_2
          end
        end
        if L7_2 then
          L8_2 = SelectArchiveIndex
          L8_2 = L8_2 + 1
          if L3_2 ~= L8_2 then
            L8_2 = getglobal
            L10_2 = L7_2
            L9_2 = L7_2.GetName
            L9_2 = L9_2(L10_2)
            L10_2 = "SlidingFrameHeightlight"
            L9_2 = L9_2 .. L10_2
            L8_2 = L8_2(L9_2)
            L9_2 = getglobal
            L11_2 = L7_2
            L10_2 = L7_2.GetName
            L10_2 = L10_2(L11_2)
            L11_2 = "SlidingFrameContentTagBkg"
            L10_2 = L10_2 .. L11_2
            L9_2 = L9_2(L10_2)
            L10_2 = getglobal
            L12_2 = L7_2
            L11_2 = L7_2.GetName
            L11_2 = L11_2(L12_2)
            L12_2 = "SlidingFrameContentTagName"
            L11_2 = L11_2 .. L12_2
            L10_2 = L10_2(L11_2)
            if L8_2 then
              L12_2 = L8_2
              L11_2 = L8_2.Hide
              L11_2(L12_2)
            end
            if L9_2 then
              L12_2 = L9_2
              L11_2 = L9_2.Hide
              L11_2(L12_2)
            end
            if L10_2 then
              L12_2 = L10_2
              L11_2 = L10_2.Hide
              L11_2(L12_2)
            end
          end
        end
      end
    end
    if L5_2 == 1 then
      L8_2 = SelectArchiveIndex
      L8_2 = L8_2 + 2
      if L8_2 <= 4 then
        L10_2 = L6_2
        L9_2 = L6_2.scrollToTop
        L9_2(L10_2)
      else
        L9_2 = #L4_2
        if L3_2 == L9_2 then
          L10_2 = L6_2
          L9_2 = L6_2.scrollToBottom
          L9_2(L10_2)
        else
          L9_2 = SelectArchiveIndex
          L9_2 = L9_2 + 1
          L11_2 = L6_2
          L10_2 = L6_2.scrollTo
          L12_2 = 4 - L9_2
          L12_2 = L12_2 * 114
          L12_2 = L12_2 + 57
          L10_2(L11_2, L12_2)
        end
      end
    end
  else
    L6_2 = SetHightLightArchiveBtn
    L7_2 = nil
    L6_2(L7_2)
    L6_2 = -1
    SelectArchiveIndex = L6_2
  end
end

SetDefaultArchiveBtn = L23_1
L23_1 = false
gLoadOtherUserWorlds = L23_1

function L23_1()
  local L0_2, L1_2
  L0_2 = false
  gLoadOtherUserWorlds = L0_2
end

ResetOtherUserFlag = L23_1

function L23_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = GetArchiveData
  L0_2 = L0_2()
  gAchiveDataList = L0_2
  L0_2 = gAchiveDataList
  L0_2 = #L0_2
  L1_2 = gLoadOtherUserWorlds
  if not L1_2 and 0 < L0_2 then
    L1_2 = {}
    L2_2 = 1
    L3_2 = L0_2
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      L6_2 = gAchiveDataList
      L6_2 = L6_2[L5_2]
      L6_2 = L6_2.info
      L7_2 = IsDownloadMap
      L8_2 = L6_2
      L7_2 = L7_2(L8_2)
      if L7_2 then
        L7_2 = table
        L7_2 = L7_2.insert
        L8_2 = L1_2
        L9_2 = {}
        L10_2 = L6_2.fromowid
        L9_2.fromowid = L10_2
        L10_2 = L6_2.worldid
        L9_2.owid = L10_2
        L10_2 = L6_2.shareVersion
        L9_2.ver = L10_2
        L7_2(L8_2, L9_2)
      else
        L7_2 = table
        L7_2 = L7_2.insert
        L8_2 = L1_2
        L9_2 = {}
        L10_2 = L6_2.worldid
        L9_2.fromowid = L10_2
        L10_2 = L6_2.worldid
        L9_2.owid = L10_2
        L10_2 = L6_2.shareVersion
        L9_2.ver = L10_2
        L7_2(L8_2, L9_2)
      end
    end
    L2_2 = #L1_2
    if 0 < L2_2 then
      function L2_2()
        local L0_3, L1_3
        
        L0_3 = true
        gLoadOtherUserWorlds = L0_3
      end
      
      L3_2 = ReqOtherUserWorldStatus
      L4_2 = L1_2
      L5_2 = L2_2
      L3_2(L4_2, L5_2)
    else
      L2_2 = true
      gLoadOtherUserWorlds = L2_2
    end
  end
end

LoadOtherUserWorlds = L23_1

function L23_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = GetArchiveData
  L0_2 = L0_2()
  gAchiveDataList = L0_2
  L0_2 = gAchiveDataList
  L0_2 = #L0_2
  L1_2 = gLoadOtherUserWorlds
  if not L1_2 and 0 < L0_2 then
    L1_2 = LoadOtherUserWorlds
    L1_2()
  end
  L1_2 = {}
  L2_2 = CheckRecordedFromWidByUin
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getUin
  L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2 = L3_2(L4_2)
  L2_2 = L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
  if L0_2 == 0 then
    L3_2 = getglobal
    L4_2 = "LobbyFrameArchiveFrameNoneIcon"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "LobbyFrameArchiveFrameNoneTitle"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "LobbyFrameArchiveFrameArchiveChenDi"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
  else
    L3_2 = getglobal
    L4_2 = "LobbyFrameArchiveFrameNoneIcon"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "LobbyFrameArchiveFrameNoneTitle"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "LobbyFrameArchiveFrameArchiveChenDi"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
  end
  L3_2 = getglobal
  L4_2 = "ArchiveBox"
  L3_2 = L3_2(L4_2)
  L5_2 = L3_2
  L4_2 = L3_2.GetRealWidth2
  L4_2 = L4_2(L5_2)
  L6_2 = L3_2
  L5_2 = L3_2.GetRealHeight2
  L5_2 = L5_2(L6_2)
  L7_2 = L3_2
  L6_2 = L3_2.initData
  L8_2 = L4_2
  L9_2 = L5_2
  L10_2 = 5
  L11_2 = 1
  L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
  if not L2_2 then
    L6_2 = table
    L6_2 = L6_2.insert
    L7_2 = mapservice
    L7_2 = L7_2.mapFromWidList
    L8_2 = {}
    L9_2 = tostring
    L10_2 = AccountManager
    L11_2 = L10_2
    L10_2 = L10_2.getUin
    L10_2, L11_2 = L10_2(L11_2)
    L9_2 = L9_2(L10_2, L11_2)
    L8_2.uin = L9_2
    L8_2.map_time = L1_2
    L6_2(L7_2, L8_2)
    L6_2 = SaveMapFromWidFile
    L6_2()
  end
  L6_2 = getglobal
  L7_2 = "CreateArchiveCreate"
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.SetWidth
  L8_2 = 358
  L6_2(L7_2, L8_2)
  L6_2 = getglobal
  L7_2 = "CreateArchiveJumpWorks"
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.Show
  L6_2(L7_2)
end

UpdateArchive = L23_1

function L23_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L3_2 = A0_2
  L2_2 = A0_2.dequeueCell
  L4_2 = 0
  L2_2, L3_2 = L2_2(L3_2, L4_2)
  L4_2 = gAchiveDataList
  L5_2 = A1_2 + 1
  L4_2 = L4_2[L5_2]
  if not L2_2 then
    L5_2 = UIFrameMgr
    L6_2 = L5_2
    L5_2 = L5_2.CreateFrameByTemplate
    L7_2 = "Frame"
    L8_2 = "ArchiveBtn"
    L9_2 = L3_2
    L8_2 = L8_2 .. L9_2
    L9_2 = "ArchiveTemplate"
    L10_2 = "ArchiveBox"
    L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
    L2_2 = L5_2
  else
    L6_2 = L2_2
    L5_2 = L2_2.Show
    L5_2(L6_2)
  end
  L5_2 = UpdateArchiveBtnInfo
  L6_2 = {}
  L6_2.index = A1_2
  L8_2 = L2_2
  L7_2 = L2_2.GetName
  L7_2 = L7_2(L8_2)
  L6_2.name = L7_2
  L6_2.data = L4_2
  L7_2 = true
  L5_2(L6_2, L7_2)
  return L2_2
end

ArchiveBox_tableCellAtIndex = L23_1

function L23_1(A0_2)
  local L1_2, L2_2, L3_2
  L1_2 = GetArchiveData
  L1_2 = L1_2()
  gAchiveDataList = L1_2
  L1_2 = 0
  L2_2 = type
  L3_2 = gAchiveDataList
  L2_2 = L2_2(L3_2)
  if L2_2 == "table" then
    L2_2 = tonumber
    L3_2 = gAchiveDataList
    L3_2 = #L3_2
    L2_2 = L2_2(L3_2)
    L1_2 = L2_2 or L1_2
    if not L2_2 then
      L1_2 = 0
    end
  end
  return L1_2
end

ArchiveBox_numberOfCellsInTableView = L23_1

function L23_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2
  L2_2 = 8
  L3_2 = 5
  L4_2 = 620
  L5_2 = 109
  return L2_2, L3_2, L4_2, L5_2
end

ArchiveBox_tableCellSizeForIndex = L23_1

function L23_1(A0_2, A1_2)
  local L2_2, L3_2
  if A1_2 then
    L3_2 = A1_2
    L2_2 = A1_2.Hide
    L2_2(L3_2)
  end
end

ArchiveBox_tableCellWillRecycle = L23_1

function L23_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L1_2 = getglobal
  L2_2 = "ArchiveBox"
  L1_2 = L1_2(L2_2)
  L3_2 = L1_2
  L2_2 = L1_2.cellAtIndex
  L4_2 = SelectArchiveIndex
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L3_2 = getglobal
    L5_2 = L2_2
    L4_2 = L2_2.GetName
    L4_2 = L4_2(L5_2)
    L5_2 = "SlidingFrameHeightlight"
    L4_2 = L4_2 .. L5_2
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L5_2 = L3_2
      L4_2 = L3_2.Hide
      L4_2(L5_2)
    end
  end
  if A0_2 ~= nil then
    L3_2 = getglobal
    L4_2 = A0_2
    L3_2 = L3_2(L4_2)
    L5_2 = L3_2
    L4_2 = L3_2.GetClientID
    L4_2 = L4_2(L5_2)
    SelectArchiveIndex = L4_2
  else
    L3_2 = -1
    SelectArchiveIndex = L3_2
  end
  L3_2 = SelectArchiveIndex
  if L3_2 == -1 or A0_2 == nil then
    return
  end
  L3_2 = getglobal
  L4_2 = A0_2
  L5_2 = "SlidingFrameHeightlight"
  L4_2 = L4_2 .. L5_2
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Show
  L3_2(L4_2)
end

SetHightLightArchiveBtn = L23_1

function L23_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2, L33_2, L34_2, L35_2, L36_2, L37_2, L38_2, L39_2, L40_2, L41_2, L42_2, L43_2, L44_2, L45_2, L46_2, L47_2, L48_2, L49_2, L50_2, L51_2, L52_2, L53_2, L54_2, L55_2, L56_2, L57_2, L58_2, L59_2, L60_2, L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2
  L2_2 = getglobal
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getMyWorldList
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.getWorldDesc
  L5_2 = A0_2.data
  L5_2 = L5_2.index
  L5_2 = L5_2 - 1
  L3_2 = L3_2(L4_2, L5_2)
  if not L3_2 then
    return
  end
  L4_2 = L3_2.worldname
  L5_2 = L3_2.multilangname
  L6_2 = gCurrentSelectWorldId
  L7_2 = L3_2.worldid
  if L6_2 == L7_2 then
    ArchiveWorldDesc = L3_2
    L6_2 = L3_2.worldid
    ArchiveWorldDescWorldId = L6_2
  end
  L6_2 = 0
  L7_2 = AccountManager
  L8_2 = L7_2
  L7_2 = L7_2.getMyWorldList
  L7_2 = L7_2(L8_2)
  L7_2 = L7_2.getRecentlyOpenedWorldId
  if L7_2 then
    L7_2 = AccountManager
    L8_2 = L7_2
    L7_2 = L7_2.getMyWorldList
    L7_2 = L7_2(L8_2)
    L8_2 = L7_2
    L7_2 = L7_2.getRecentlyOpenedWorldId
    L7_2 = L7_2(L8_2)
    L6_2 = L7_2
  end
  L7_2 = A0_2.name
  L8_2 = L2_2
  L9_2 = L7_2
  L8_2 = L8_2(L9_2)
  L9_2 = L8_2
  L8_2 = L8_2.SetClientUserDataLL
  L10_2 = 0
  L11_2 = L3_2.worldid
  L8_2(L9_2, L10_2, L11_2)
  L8_2 = L2_2
  L9_2 = L7_2
  L10_2 = "ShareTag"
  L9_2 = L9_2 .. L10_2
  L8_2 = L8_2(L9_2)
  L9_2 = L2_2
  L10_2 = L7_2
  L11_2 = "DownTag"
  L10_2 = L10_2 .. L11_2
  L9_2 = L9_2(L10_2)
  L10_2 = L2_2
  L11_2 = L7_2
  L12_2 = "RestrictTag"
  L11_2 = L11_2 .. L12_2
  L10_2 = L10_2(L11_2)
  L11_2 = L2_2
  L12_2 = L7_2
  L13_2 = "InReviewTag"
  L12_2 = L12_2 .. L13_2
  L11_2 = L11_2(L12_2)
  L12_2 = L2_2
  L13_2 = L7_2
  L14_2 = "SavedTag"
  L13_2 = L13_2 .. L14_2
  L12_2 = L12_2(L13_2)
  L13_2 = L2_2
  L14_2 = L7_2
  L15_2 = "SlidingFrameContentModelPic"
  L14_2 = L14_2 .. L15_2
  L13_2 = L13_2(L14_2)
  L14_2 = L2_2
  L15_2 = L7_2
  L16_2 = "SlidingFrameContentName"
  L15_2 = L15_2 .. L16_2
  L14_2 = L14_2(L15_2)
  L15_2 = L2_2
  L16_2 = L7_2
  L17_2 = "SlidingFrameContentFail"
  L16_2 = L16_2 .. L17_2
  L15_2 = L15_2(L16_2)
  L16_2 = L2_2
  L17_2 = L7_2
  L18_2 = "SlidingFrameContentShotPic"
  L17_2 = L17_2 .. L18_2
  L16_2 = L16_2(L17_2)
  L17_2 = L2_2
  L18_2 = L7_2
  L19_2 = "SlidingFrameContentTime"
  L18_2 = L18_2 .. L19_2
  L17_2 = L17_2(L18_2)
  L18_2 = L2_2
  L19_2 = L7_2
  L20_2 = "SlidingFrameContentLoadDesc"
  L19_2 = L19_2 .. L20_2
  L18_2 = L18_2(L19_2)
  L19_2 = L2_2
  L20_2 = L7_2
  L21_2 = "FunctionTipsDelete"
  L20_2 = L20_2 .. L21_2
  L19_2 = L19_2(L20_2)
  L20_2 = L2_2
  L21_2 = L7_2
  L22_2 = "FunctionTipsShare"
  L21_2 = L21_2 .. L22_2
  L20_2 = L20_2(L21_2)
  L21_2 = L2_2
  L22_2 = L7_2
  L23_2 = "FunctionTipsAuthor"
  L22_2 = L22_2 .. L23_2
  L21_2 = L21_2(L22_2)
  L22_2 = L2_2
  L23_2 = L7_2
  L24_2 = "FunctionTipsCancelUpload"
  L23_2 = L23_2 .. L24_2
  L22_2 = L22_2(L23_2)
  L23_2 = L2_2
  L24_2 = L7_2
  L25_2 = "FunctionTipsUpload"
  L24_2 = L24_2 .. L25_2
  L23_2 = L23_2(L24_2)
  L24_2 = L2_2
  L25_2 = L7_2
  L26_2 = "FunctionTipsUploadPause"
  L25_2 = L25_2 .. L26_2
  L24_2 = L24_2(L25_2)
  L25_2 = L2_2
  L26_2 = L7_2
  L27_2 = "FunctionTipsCancel"
  L26_2 = L26_2 .. L27_2
  L25_2 = L25_2(L26_2)
  L26_2 = L2_2
  L27_2 = L7_2
  L28_2 = "FunctionTipsUpdate"
  L27_2 = L27_2 .. L28_2
  L26_2 = L26_2(L27_2)
  L27_2 = L2_2
  L28_2 = L7_2
  L29_2 = "FunctionTipsAutonymCheck"
  L28_2 = L28_2 .. L29_2
  L27_2 = L27_2(L28_2)
  L28_2 = L2_2
  L29_2 = L7_2
  L30_2 = "FunctionTipsBackup"
  L29_2 = L29_2 .. L30_2
  L28_2 = L28_2(L29_2)
  L29_2 = L2_2
  L30_2 = L7_2
  L31_2 = "FunctionTipsBackupName"
  L30_2 = L30_2 .. L31_2
  L29_2 = L29_2(L30_2)
  L30_2 = L2_2
  L31_2 = L7_2
  L32_2 = "FunctionTipsBackupIcon"
  L31_2 = L31_2 .. L32_2
  L30_2 = L30_2(L31_2)
  L31_2 = L2_2
  L32_2 = L7_2
  L33_2 = "FunctionTipsLoad"
  L32_2 = L32_2 .. L33_2
  L31_2 = L31_2(L32_2)
  L32_2 = L2_2
  L33_2 = L7_2
  L34_2 = "FunctionTipsLoadPause"
  L33_2 = L33_2 .. L34_2
  L32_2 = L32_2(L33_2)
  L33_2 = L2_2
  L34_2 = L7_2
  L35_2 = "FunctionTipsBkg"
  L34_2 = L34_2 .. L35_2
  L33_2 = L33_2(L34_2)
  L34_2 = L2_2
  L35_2 = L7_2
  L36_2 = "SlidingFramebg112ProgressBarBkg"
  L35_2 = L35_2 .. L36_2
  L34_2 = L34_2(L35_2)
  L35_2 = L2_2
  L36_2 = L7_2
  L37_2 = "SlidingFramebg112UploadProgressTex"
  L36_2 = L36_2 .. L37_2
  L35_2 = L35_2(L36_2)
  L36_2 = L2_2
  L37_2 = L7_2
  L38_2 = "LoadProgressBarBkg"
  L37_2 = L37_2 .. L38_2
  L36_2 = L36_2(L37_2)
  L37_2 = L2_2
  L38_2 = L7_2
  L39_2 = "LoadProgressTex"
  L38_2 = L38_2 .. L39_2
  L37_2 = L37_2(L38_2)
  L38_2 = L2_2
  L39_2 = L7_2
  L40_2 = "SlidingFrameContentOpDesc"
  L39_2 = L39_2 .. L40_2
  L38_2 = L38_2(L39_2)
  L39_2 = L2_2
  L40_2 = L7_2
  L41_2 = "SlidingFrameContentTag"
  L40_2 = L40_2 .. L41_2
  L39_2 = L39_2(L40_2)
  L40_2 = L2_2
  L41_2 = L7_2
  L42_2 = "SlidingFrameContentTagIcon"
  L41_2 = L41_2 .. L42_2
  L40_2 = L40_2(L41_2)
  L41_2 = L2_2
  L42_2 = L7_2
  L43_2 = "SlidingFrameContentModIcon"
  L42_2 = L42_2 .. L43_2
  L41_2 = L41_2(L42_2)
  L42_2 = L2_2
  L43_2 = L7_2
  L44_2 = "SlidingFrameContentBackupState"
  L43_2 = L43_2 .. L44_2
  L42_2 = L42_2(L43_2)
  L43_2 = L2_2
  L44_2 = L7_2
  L45_2 = "SlidingFrameContentMaterialIcon"
  L44_2 = L44_2 .. L45_2
  L43_2 = L43_2(L44_2)
  L44_2 = L2_2
  L45_2 = L7_2
  L46_2 = "SlidingFrameContentCSIDBtn"
  L45_2 = L45_2 .. L46_2
  L44_2 = L44_2(L45_2)
  L45_2 = L2_2
  L46_2 = L7_2
  L47_2 = "SlidingFrameContentCSIDBtnName"
  L46_2 = L46_2 .. L47_2
  L45_2 = L45_2(L46_2)
  L46_2 = L2_2
  L47_2 = L7_2
  L48_2 = "SlidingFrameHeightlight"
  L47_2 = L47_2 .. L48_2
  L46_2 = L46_2(L47_2)
  L47_2 = L2_2
  L48_2 = L7_2
  L49_2 = "FunctionTipsEditorOpen"
  L48_2 = L48_2 .. L49_2
  L47_2 = L47_2(L48_2)
  L48_2 = L2_2
  L49_2 = L7_2
  L50_2 = "SlidingFrameContentCodeIcon"
  L49_2 = L49_2 .. L50_2
  L48_2 = L48_2(L49_2)
  L49_2 = L2_2
  L50_2 = L7_2
  L51_2 = "SlidingFrameContentTempIcon"
  L50_2 = L50_2 .. L51_2
  L49_2 = L49_2(L50_2)
  L50_2 = L2_2
  L51_2 = L7_2
  L52_2 = "SlidingFrameContentTempIconText"
  L51_2 = L51_2 .. L52_2
  L50_2 = L50_2(L51_2)
  L51_2 = L2_2
  L52_2 = L7_2
  L53_2 = "SlidingFrameContentTempMapTagBkg"
  L52_2 = L52_2 .. L53_2
  L51_2 = L51_2(L52_2)
  L52_2 = L2_2
  L53_2 = L7_2
  L54_2 = "SlidingFrameContentTempMapTagName"
  L53_2 = L53_2 .. L54_2
  L52_2 = L52_2(L53_2)
  L53_2 = L2_2
  L54_2 = L7_2
  L55_2 = "FunctionTips"
  L54_2 = L54_2 .. L55_2
  L53_2 = L53_2(L54_2)
  L54_2 = L53_2
  L53_2 = L53_2.Hide
  L53_2(L54_2)
  L53_2 = A0_2.index
  if L53_2 ~= nil then
    L53_2 = SelectArchiveIndex
    L54_2 = A0_2.index
    if L53_2 == L54_2 then
      L54_2 = L46_2
      L53_2 = L46_2.Show
      L53_2(L54_2)
  end
  else
    L54_2 = L46_2
    L53_2 = L46_2.Hide
    L53_2(L54_2)
  end
  L54_2 = L33_2
  L53_2 = L33_2.SetHeight
  L55_2 = 180
  L53_2(L54_2, L55_2)
  L53_2 = L2_2
  L55_2 = L26_2
  L54_2 = L26_2.GetName
  L54_2 = L54_2(L55_2)
  L55_2 = "Name"
  L54_2 = L54_2 .. L55_2
  L53_2 = L53_2(L54_2)
  L54_2 = L53_2
  L53_2 = L53_2.SetText
  L55_2 = GetS
  L56_2 = 30005
  L55_2, L56_2, L57_2, L58_2, L59_2, L60_2, L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L55_2(L56_2)
  L53_2(L54_2, L55_2, L56_2, L57_2, L58_2, L59_2, L60_2, L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
  L53_2 = L2_2
  L54_2 = L7_2
  L55_2 = "SlidingFrameContentTagBkg"
  L54_2 = L54_2 .. L55_2
  L53_2 = L53_2(L54_2)
  L54_2 = L2_2
  L55_2 = L7_2
  L56_2 = "SlidingFrameContentTagName"
  L55_2 = L55_2 .. L56_2
  L54_2 = L54_2(L55_2)
  L55_2 = A0_2.index
  if L55_2 ~= nil then
    L55_2 = L3_2.worldid
    if L6_2 == L55_2 then
      L56_2 = L53_2
      L55_2 = L53_2.Show
      L55_2(L56_2)
      L56_2 = L54_2
      L55_2 = L54_2.Show
      L55_2(L56_2)
  end
  else
    L56_2 = L53_2
    L55_2 = L53_2.Hide
    L55_2(L56_2)
    L56_2 = L54_2
    L55_2 = L54_2.Hide
    L55_2(L56_2)
  end
  L55_2 = L3_2.OpenCode
  if L55_2 == 1 then
    L56_2 = L48_2
    L55_2 = L48_2.Show
    L55_2(L56_2)
  else
    L56_2 = L48_2
    L55_2 = L48_2.Hide
    L55_2(L56_2)
  end
  L55_2 = L3_2.cloudServerID
  L57_2 = L44_2
  L56_2 = L44_2.Hide
  L56_2(L57_2)
  if L55_2 and 0 < L55_2 then
    L57_2 = L44_2
    L56_2 = L44_2.Show
    L56_2(L57_2)
    L56_2 = L3_2.owneruin
    L57_2 = L3_2.realowneruin
    if L57_2 ~= 0 then
      L56_2 = L3_2.realowneruin
    end
    L58_2 = L45_2
    L57_2 = L45_2.SetText
    L59_2 = L56_2
    L60_2 = "-"
    L61_2 = L55_2
    L59_2 = L59_2 .. L60_2 .. L61_2
    L57_2(L58_2, L59_2)
  end
  L56_2 = L3_2.fromowid
  if L56_2 == 0 then
    L56_2 = L3_2.worldid
  end
  L57_2 = BreakLawMapControl
  L58_2 = L57_2
  L57_2 = L57_2.VerifyMapID
  L59_2 = L56_2
  L57_2 = L57_2(L58_2, L59_2)
  L58_2 = MapAppealStatus
  L59_2 = L56_2
  L58_2 = L58_2(L59_2)
  L60_2 = L10_2
  L59_2 = L10_2.Hide
  L59_2(L60_2)
  L60_2 = L11_2
  L59_2 = L11_2.Hide
  L59_2(L60_2)
  L59_2 = L3_2.open
  if 0 < L59_2 then
    L60_2 = L8_2
    L59_2 = L8_2.Show
    L59_2(L60_2)
  else
    L60_2 = L8_2
    L59_2 = L8_2.Hide
    L59_2(L60_2)
  end
  L60_2 = L37_2
  L59_2 = L37_2.SetWidth
  L61_2 = 0
  L59_2(L60_2, L61_2)
  L60_2 = L35_2
  L59_2 = L35_2.SetWidth
  L61_2 = 0
  L59_2(L60_2, L61_2)
  L60_2 = L15_2
  L59_2 = L15_2.Hide
  L59_2(L60_2)
  L60_2 = L9_2
  L59_2 = L9_2.Hide
  L59_2(L60_2)
  L60_2 = L12_2
  L59_2 = L12_2.Hide
  L59_2(L60_2)
  L60_2 = L19_2
  L59_2 = L19_2.SetPoint
  L61_2 = "top"
  L62_2 = L7_2
  L63_2 = "FunctionTipsBkg"
  L62_2 = L62_2 .. L63_2
  L63_2 = "top"
  L64_2 = 0
  L65_2 = 120
  L59_2(L60_2, L61_2, L62_2, L63_2, L64_2, L65_2)
  L59_2 = IsNewbieWorld
  L60_2 = L3_2.worldid
  L59_2 = L59_2(L60_2)
  if L59_2 then
    L60_2 = L19_2
    L59_2 = L19_2.SetPoint
    L61_2 = "top"
    L62_2 = L7_2
    L63_2 = "FunctionTipsBkg"
    L62_2 = L62_2 .. L63_2
    L63_2 = "top"
    L64_2 = 0
    L65_2 = 0
    L59_2(L60_2, L61_2, L62_2, L63_2, L64_2, L65_2)
    L60_2 = L19_2
    L59_2 = L19_2.Show
    L59_2(L60_2)
    L60_2 = L38_2
    L59_2 = L38_2.Show
    L59_2(L60_2)
    L59_2 = GetClientInfo
    L59_2 = L59_2()
    L60_2 = L59_2
    L59_2 = L59_2.isPC
    L59_2 = L59_2(L60_2)
    if L59_2 then
      L60_2 = L38_2
      L59_2 = L38_2.SetText
      L61_2 = GetS
      L62_2 = 3898
      L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L61_2(L62_2)
      L59_2(L60_2, L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
    else
      L60_2 = L38_2
      L59_2 = L38_2.SetText
      L61_2 = GetS
      L62_2 = 507
      L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L61_2(L62_2)
      L59_2(L60_2, L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
    end
    L60_2 = L17_2
    L59_2 = L17_2.Hide
    L59_2(L60_2)
    L60_2 = L20_2
    L59_2 = L20_2.Hide
    L59_2(L60_2)
    L60_2 = L21_2
    L59_2 = L21_2.Hide
    L59_2(L60_2)
    L60_2 = L22_2
    L59_2 = L22_2.Hide
    L59_2(L60_2)
    L60_2 = L23_2
    L59_2 = L23_2.Hide
    L59_2(L60_2)
    L60_2 = L28_2
    L59_2 = L28_2.Hide
    L59_2(L60_2)
    L60_2 = L47_2
    L59_2 = L47_2.Hide
    L59_2(L60_2)
    L60_2 = L24_2
    L59_2 = L24_2.Hide
    L59_2(L60_2)
    L60_2 = L25_2
    L59_2 = L25_2.Hide
    L59_2(L60_2)
    L60_2 = L31_2
    L59_2 = L31_2.Hide
    L59_2(L60_2)
    L60_2 = L32_2
    L59_2 = L32_2.Hide
    L59_2(L60_2)
    L60_2 = L34_2
    L59_2 = L34_2.Hide
    L59_2(L60_2)
    L60_2 = L35_2
    L59_2 = L35_2.Hide
    L59_2(L60_2)
    L60_2 = L36_2
    L59_2 = L36_2.Hide
    L59_2(L60_2)
    L60_2 = L37_2
    L59_2 = L37_2.Hide
    L59_2(L60_2)
    L60_2 = L16_2
    L59_2 = L16_2.Show
    L59_2(L60_2)
    L60_2 = L18_2
    L59_2 = L18_2.Hide
    L59_2(L60_2)
  else
    L59_2 = L3_2.realowneruin
    if L59_2 ~= 0 then
      L59_2 = L3_2.realowneruin
      if L59_2 ~= 1 then
        L59_2 = L3_2.owneruin
        L60_2 = L3_2.realowneruin
        if L59_2 ~= L60_2 then
          L60_2 = L9_2
          L59_2 = L9_2.Show
          L59_2(L60_2)
          L59_2 = L3_2.openpushtype
          if L59_2 < 4 then
            L60_2 = L21_2
            L59_2 = L21_2.Show
            L59_2(L60_2)
            L60_2 = L17_2
            L59_2 = L17_2.Show
            L59_2(L60_2)
            L60_2 = L31_2
            L59_2 = L31_2.Hide
            L59_2(L60_2)
            L60_2 = L32_2
            L59_2 = L32_2.Hide
            L59_2(L60_2)
            L60_2 = L36_2
            L59_2 = L36_2.Hide
            L59_2(L60_2)
            L60_2 = L37_2
            L59_2 = L37_2.Hide
            L59_2(L60_2)
            L60_2 = L18_2
            L59_2 = L18_2.Hide
            L59_2(L60_2)
          else
            L60_2 = L21_2
            L59_2 = L21_2.Hide
            L59_2(L60_2)
            L60_2 = L17_2
            L59_2 = L17_2.Hide
            L59_2(L60_2)
            L60_2 = L18_2
            L59_2 = L18_2.Show
            L59_2(L60_2)
            L60_2 = L36_2
            L59_2 = L36_2.Show
            L59_2(L60_2)
            L60_2 = L37_2
            L59_2 = L37_2.Show
            L59_2(L60_2)
            L59_2 = L3_2.openpushprocess
            L61_2 = L37_2
            L60_2 = L37_2.SetWidth
            L62_2 = 0.68 * L59_2
            L60_2(L61_2, L62_2)
            L60_2 = L3_2.openpushtype
            if L60_2 ~= 4 then
              L60_2 = L3_2.openpushtype
              if L60_2 ~= 5 then
                goto lbl_543
              end
            end
            L61_2 = L32_2
            L60_2 = L32_2.Show
            L60_2(L61_2)
            L61_2 = L31_2
            L60_2 = L31_2.Hide
            L60_2(L61_2)
            L61_2 = L8_2
            L60_2 = L8_2.Hide
            L60_2(L61_2)
            L60_2 = L3_2.openpushtype
            if L60_2 == 4 then
              L60_2 = GetS
              L61_2 = 508
              L60_2 = L60_2(L61_2)
              L61_2 = L59_2
              L62_2 = "%"
              L60_2 = L60_2 .. L61_2 .. L62_2
              L62_2 = L18_2
              L61_2 = L18_2.SetText
              L63_2 = L60_2
              L61_2(L62_2, L63_2)
            else
              L61_2 = L18_2
              L60_2 = L18_2.SetText
              L62_2 = GetS
              L63_2 = 509
              L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
              L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
              goto lbl_565
              ::lbl_543::
              L60_2 = L3_2.openpushtype
              if L60_2 == 6 then
                L61_2 = L31_2
                L60_2 = L31_2.Show
                L60_2(L61_2)
                L61_2 = L32_2
                L60_2 = L32_2.Hide
                L60_2(L61_2)
                L61_2 = L8_2
                L60_2 = L8_2.Hide
                L60_2(L61_2)
                L60_2 = AccountManager
                L61_2 = L60_2
                L60_2 = L60_2.checkLoadWorld
                L62_2 = L3_2.worldid
                L60_2 = L60_2(L61_2, L62_2)
                L61_2 = GetS
                L62_2 = 510
                L61_2 = L61_2(L62_2)
                L62_2 = L60_2
                L63_2 = "%"
                L61_2 = L61_2 .. L62_2 .. L63_2
                L63_2 = L18_2
                L62_2 = L18_2.SetText
                L64_2 = L61_2
                L62_2(L63_2, L64_2)
              end
            end
          end
          ::lbl_565::
          L60_2 = L19_2
          L59_2 = L19_2.Show
          L59_2(L60_2)
          L60_2 = L16_2
          L59_2 = L16_2.Show
          L59_2(L60_2)
          L60_2 = L34_2
          L59_2 = L34_2.Hide
          L59_2(L60_2)
          L60_2 = L35_2
          L59_2 = L35_2.Hide
          L59_2(L60_2)
          L60_2 = L20_2
          L59_2 = L20_2.Hide
          L59_2(L60_2)
          L60_2 = L25_2
          L59_2 = L25_2.Hide
          L59_2(L60_2)
          L60_2 = L26_2
          L59_2 = L26_2.Hide
          L59_2(L60_2)
          L60_2 = L27_2
          L59_2 = L27_2.Hide
          L59_2(L60_2)
          L60_2 = L22_2
          L59_2 = L22_2.Hide
          L59_2(L60_2)
          L60_2 = L23_2
          L59_2 = L23_2.Hide
          L59_2(L60_2)
          L60_2 = L28_2
          L59_2 = L28_2.Show
          L59_2(L60_2)
          L60_2 = L24_2
          L59_2 = L24_2.Hide
          L59_2(L60_2)
          L60_2 = L38_2
          L59_2 = L38_2.Hide
          L59_2(L60_2)
          L60_2 = L47_2
          L59_2 = L47_2.Hide
          L59_2(L60_2)
      end
    end
    else
      L59_2 = L3_2.openpushtype
      if L59_2 == 1 then
        L60_2 = L20_2
        L59_2 = L20_2.Hide
        L59_2(L60_2)
        L60_2 = L21_2
        L59_2 = L21_2.Hide
        L59_2(L60_2)
        L60_2 = L23_2
        L59_2 = L23_2.Hide
        L59_2(L60_2)
        L60_2 = L25_2
        L59_2 = L25_2.Hide
        L59_2(L60_2)
        L60_2 = L26_2
        L59_2 = L26_2.Hide
        L59_2(L60_2)
        L60_2 = L27_2
        L59_2 = L27_2.Hide
        L59_2(L60_2)
        L60_2 = L31_2
        L59_2 = L31_2.Hide
        L59_2(L60_2)
        L60_2 = L32_2
        L59_2 = L32_2.Hide
        L59_2(L60_2)
        L60_2 = L36_2
        L59_2 = L36_2.Hide
        L59_2(L60_2)
        L60_2 = L37_2
        L59_2 = L37_2.Hide
        L59_2(L60_2)
        L60_2 = L18_2
        L59_2 = L18_2.Hide
        L59_2(L60_2)
        L60_2 = L19_2
        L59_2 = L19_2.Hide
        L59_2(L60_2)
        L60_2 = L17_2
        L59_2 = L17_2.Show
        L59_2(L60_2)
        L60_2 = L22_2
        L59_2 = L22_2.Show
        L59_2(L60_2)
        L60_2 = L24_2
        L59_2 = L24_2.Show
        L59_2(L60_2)
        L60_2 = L34_2
        L59_2 = L34_2.Show
        L59_2(L60_2)
        L60_2 = L35_2
        L59_2 = L35_2.Show
        L59_2(L60_2)
        L60_2 = L35_2
        L59_2 = L35_2.SetWidth
        L61_2 = L3_2.openpushprocess
        L61_2 = 1 * L61_2
        L59_2(L60_2, L61_2)
      else
        L59_2 = L3_2.openpushtype
        if L59_2 == 2 then
          L60_2 = L20_2
          L59_2 = L20_2.Hide
          L59_2(L60_2)
          L60_2 = L21_2
          L59_2 = L21_2.Hide
          L59_2(L60_2)
          L60_2 = L24_2
          L59_2 = L24_2.Hide
          L59_2(L60_2)
          L60_2 = L25_2
          L59_2 = L25_2.Hide
          L59_2(L60_2)
          L60_2 = L26_2
          L59_2 = L26_2.Hide
          L59_2(L60_2)
          L60_2 = L27_2
          L59_2 = L27_2.Hide
          L59_2(L60_2)
          L60_2 = L31_2
          L59_2 = L31_2.Hide
          L59_2(L60_2)
          L60_2 = L32_2
          L59_2 = L32_2.Hide
          L59_2(L60_2)
          L60_2 = L36_2
          L59_2 = L36_2.Hide
          L59_2(L60_2)
          L60_2 = L37_2
          L59_2 = L37_2.Hide
          L59_2(L60_2)
          L60_2 = L18_2
          L59_2 = L18_2.Hide
          L59_2(L60_2)
          L60_2 = L19_2
          L59_2 = L19_2.Hide
          L59_2(L60_2)
          L60_2 = L23_2
          L59_2 = L23_2.Show
          L59_2(L60_2)
          L60_2 = L17_2
          L59_2 = L17_2.Show
          L59_2(L60_2)
          L60_2 = L22_2
          L59_2 = L22_2.Show
          L59_2(L60_2)
          L60_2 = L34_2
          L59_2 = L34_2.Show
          L59_2(L60_2)
          L60_2 = L35_2
          L59_2 = L35_2.Show
          L59_2(L60_2)
          L60_2 = L35_2
          L59_2 = L35_2.SetWidth
          L61_2 = L3_2.openpushprocess
          L61_2 = 0.68 * L61_2
          L59_2(L60_2, L61_2)
        else
          L59_2 = L3_2.open
          if 0 < L59_2 then
            L59_2 = L3_2.openpushtype
            if 4 <= L59_2 then
              L60_2 = L20_2
              L59_2 = L20_2.Hide
              L59_2(L60_2)
              L60_2 = L21_2
              L59_2 = L21_2.Hide
              L59_2(L60_2)
              L60_2 = L22_2
              L59_2 = L22_2.Hide
              L59_2(L60_2)
              L60_2 = L23_2
              L59_2 = L23_2.Hide
              L59_2(L60_2)
              L60_2 = L24_2
              L59_2 = L24_2.Hide
              L59_2(L60_2)
              L60_2 = L25_2
              L59_2 = L25_2.Hide
              L59_2(L60_2)
              L60_2 = L26_2
              L59_2 = L26_2.Hide
              L59_2(L60_2)
              L60_2 = L27_2
              L59_2 = L27_2.Hide
              L59_2(L60_2)
              L60_2 = L34_2
              L59_2 = L34_2.Hide
              L59_2(L60_2)
              L60_2 = L35_2
              L59_2 = L35_2.Hide
              L59_2(L60_2)
              L60_2 = L17_2
              L59_2 = L17_2.Hide
              L59_2(L60_2)
              L60_2 = L18_2
              L59_2 = L18_2.Show
              L59_2(L60_2)
              L60_2 = L19_2
              L59_2 = L19_2.Show
              L59_2(L60_2)
              L60_2 = L36_2
              L59_2 = L36_2.Show
              L59_2(L60_2)
              L60_2 = L37_2
              L59_2 = L37_2.Show
              L59_2(L60_2)
              L59_2 = AccountManager
              L60_2 = L59_2
              L59_2 = L59_2.checkLoadWorld
              L61_2 = L3_2.worldid
              L59_2 = L59_2(L60_2, L61_2)
              L61_2 = L37_2
              L60_2 = L37_2.SetWidth
              L62_2 = 0.68 * L59_2
              L60_2(L61_2, L62_2)
              L60_2 = L3_2.openpushtype
              if L60_2 ~= 4 then
                L60_2 = L3_2.openpushtype
                if L60_2 ~= 5 then
                  goto lbl_750
                end
              end
              L61_2 = L32_2
              L60_2 = L32_2.Show
              L60_2(L61_2)
              L61_2 = L31_2
              L60_2 = L31_2.Hide
              L60_2(L61_2)
              L60_2 = L3_2.openpushtype
              if L60_2 == 4 then
                L60_2 = GetS
                L61_2 = 508
                L60_2 = L60_2(L61_2)
                L61_2 = L59_2
                L62_2 = "%"
                L60_2 = L60_2 .. L61_2 .. L62_2
                L62_2 = L18_2
                L61_2 = L18_2.SetText
                L63_2 = L60_2
                L61_2(L62_2, L63_2)
              else
                L61_2 = L18_2
                L60_2 = L18_2.SetText
                L62_2 = GetS
                L63_2 = 509
                L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
                L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
                goto lbl_1086
                ::lbl_750::
                L60_2 = L3_2.openpushtype
                if L60_2 == 6 then
                  L61_2 = L31_2
                  L60_2 = L31_2.Show
                  L60_2(L61_2)
                  L61_2 = L32_2
                  L60_2 = L32_2.Hide
                  L60_2(L61_2)
                  L60_2 = AccountManager
                  L61_2 = L60_2
                  L60_2 = L60_2.checkLoadWorld
                  L62_2 = L3_2.worldid
                  L60_2 = L60_2(L61_2, L62_2)
                  L61_2 = GetS
                  L62_2 = 510
                  L61_2 = L61_2(L62_2)
                  L62_2 = L60_2
                  L63_2 = "%"
                  L61_2 = L61_2 .. L62_2 .. L63_2
                  L63_2 = L18_2
                  L62_2 = L18_2.SetText
                  L64_2 = L61_2
                  L62_2(L63_2, L64_2)
                end
              end
            else
              L59_2 = L3_2.open
              if L59_2 == 2 then
                L60_2 = L19_2
                L59_2 = L19_2.Hide
                L59_2(L60_2)
                L60_2 = L20_2
                L59_2 = L20_2.Hide
                L59_2(L60_2)
                L60_2 = L21_2
                L59_2 = L21_2.Hide
                L59_2(L60_2)
                L60_2 = L22_2
                L59_2 = L22_2.Hide
                L59_2(L60_2)
                L60_2 = L23_2
                L59_2 = L23_2.Hide
                L59_2(L60_2)
                L60_2 = L24_2
                L59_2 = L24_2.Hide
                L59_2(L60_2)
                L60_2 = L31_2
                L59_2 = L31_2.Hide
                L59_2(L60_2)
                L60_2 = L32_2
                L59_2 = L32_2.Hide
                L59_2(L60_2)
                L60_2 = L34_2
                L59_2 = L34_2.Hide
                L59_2(L60_2)
                L60_2 = L35_2
                L59_2 = L35_2.Hide
                L59_2(L60_2)
                L60_2 = L36_2
                L59_2 = L36_2.Hide
                L59_2(L60_2)
                L60_2 = L37_2
                L59_2 = L37_2.Hide
                L59_2(L60_2)
                L60_2 = L18_2
                L59_2 = L18_2.Hide
                L59_2(L60_2)
                L60_2 = L25_2
                L59_2 = L25_2.Show
                L59_2(L60_2)
                L60_2 = L12_2
                L59_2 = L12_2.Show
                L59_2(L60_2)
                L60_2 = L17_2
                L59_2 = L17_2.Show
                L59_2(L60_2)
                L60_2 = L8_2
                L59_2 = L8_2.Hide
                L59_2(L60_2)
                L59_2 = if_open_mapupload_autonymcheck
                L59_2 = L59_2()
                if L59_2 then
                  L59_2 = AccountSafetyCheck
                  L60_2 = L59_2
                  L59_2 = L59_2.MiniAutonymCheckState
                  L59_2 = L59_2(L60_2)
                  if not L59_2 then
                    goto lbl_822
                  end
                end
                L60_2 = L26_2
                L59_2 = L26_2.Show
                L59_2(L60_2)
                L60_2 = L27_2
                L59_2 = L27_2.Hide
                L59_2(L60_2)
                goto lbl_826
                ::lbl_822::
                L60_2 = L26_2
                L59_2 = L26_2.Hide
                L59_2(L60_2)
                L60_2 = L27_2
                L59_2 = L27_2.Show
                L59_2(L60_2)
                ::lbl_826::
                L59_2 = L3_2.openpushtype
                if L59_2 == 3 then
                  L60_2 = L31_2
                  L59_2 = L31_2.Show
                  L59_2(L60_2)
                  L60_2 = L26_2
                  L59_2 = L26_2.Hide
                  L59_2(L60_2)
                  L60_2 = L27_2
                  L59_2 = L27_2.Hide
                  L59_2(L60_2)
                  L60_2 = L25_2
                  L59_2 = L25_2.Hide
                  L59_2(L60_2)
                  L60_2 = L19_2
                  L59_2 = L19_2.Show
                  L59_2(L60_2)
                end
              else
                L59_2 = L3_2.openpushtype
                if L59_2 == 0 then
                  L60_2 = L19_2
                  L59_2 = L19_2.Hide
                  L59_2(L60_2)
                  L60_2 = L20_2
                  L59_2 = L20_2.Hide
                  L59_2(L60_2)
                  L60_2 = L21_2
                  L59_2 = L21_2.Hide
                  L59_2(L60_2)
                  L60_2 = L22_2
                  L59_2 = L22_2.Hide
                  L59_2(L60_2)
                  L60_2 = L23_2
                  L59_2 = L23_2.Hide
                  L59_2(L60_2)
                  L60_2 = L24_2
                  L59_2 = L24_2.Hide
                  L59_2(L60_2)
                  L60_2 = L31_2
                  L59_2 = L31_2.Hide
                  L59_2(L60_2)
                  L60_2 = L32_2
                  L59_2 = L32_2.Hide
                  L59_2(L60_2)
                  L60_2 = L34_2
                  L59_2 = L34_2.Hide
                  L59_2(L60_2)
                  L60_2 = L35_2
                  L59_2 = L35_2.Hide
                  L59_2(L60_2)
                  L60_2 = L36_2
                  L59_2 = L36_2.Hide
                  L59_2(L60_2)
                  L60_2 = L37_2
                  L59_2 = L37_2.Hide
                  L59_2(L60_2)
                  L60_2 = L18_2
                  L59_2 = L18_2.Hide
                  L59_2(L60_2)
                  L60_2 = L25_2
                  L59_2 = L25_2.Show
                  L59_2(L60_2)
                  L60_2 = L26_2
                  L59_2 = L26_2.Show
                  L59_2(L60_2)
                  L60_2 = L27_2
                  L59_2 = L27_2.Hide
                  L59_2(L60_2)
                  L60_2 = L27_2
                  L59_2 = L27_2.Hide
                  L59_2(L60_2)
                  L60_2 = L17_2
                  L59_2 = L17_2.Show
                  L59_2(L60_2)
                else
                  L59_2 = L3_2.openpushtype
                  if L59_2 == 3 then
                    L60_2 = L20_2
                    L59_2 = L20_2.Hide
                    L59_2(L60_2)
                    L60_2 = L21_2
                    L59_2 = L21_2.Hide
                    L59_2(L60_2)
                    L60_2 = L22_2
                    L59_2 = L22_2.Hide
                    L59_2(L60_2)
                    L60_2 = L23_2
                    L59_2 = L23_2.Hide
                    L59_2(L60_2)
                    L60_2 = L24_2
                    L59_2 = L24_2.Hide
                    L59_2(L60_2)
                    L60_2 = L25_2
                    L59_2 = L25_2.Hide
                    L59_2(L60_2)
                    L60_2 = L26_2
                    L59_2 = L26_2.Hide
                    L59_2(L60_2)
                    L60_2 = L27_2
                    L59_2 = L27_2.Hide
                    L59_2(L60_2)
                    L60_2 = L31_2
                    L59_2 = L31_2.Show
                    L59_2(L60_2)
                    L60_2 = L32_2
                    L59_2 = L32_2.Hide
                    L59_2(L60_2)
                    L60_2 = L34_2
                    L59_2 = L34_2.Hide
                    L59_2(L60_2)
                    L60_2 = L35_2
                    L59_2 = L35_2.Hide
                    L59_2(L60_2)
                    L60_2 = L36_2
                    L59_2 = L36_2.Hide
                    L59_2(L60_2)
                    L60_2 = L37_2
                    L59_2 = L37_2.Hide
                    L59_2(L60_2)
                    L60_2 = L18_2
                    L59_2 = L18_2.Hide
                    L59_2(L60_2)
                    L60_2 = L19_2
                    L59_2 = L19_2.Show
                    L59_2(L60_2)
                    L60_2 = L17_2
                    L59_2 = L17_2.Show
                    L59_2(L60_2)
                  end
                end
              end
            end
          else
            L59_2 = L3_2.open
            if L59_2 == 0 then
              L59_2 = L3_2.openpushtype
              if L59_2 == 0 then
                L60_2 = L21_2
                L59_2 = L21_2.Hide
                L59_2(L60_2)
                L60_2 = L23_2
                L59_2 = L23_2.Hide
                L59_2(L60_2)
                L60_2 = L25_2
                L59_2 = L25_2.Hide
                L59_2(L60_2)
                L60_2 = L26_2
                L59_2 = L26_2.Hide
                L59_2(L60_2)
                L60_2 = L27_2
                L59_2 = L27_2.Hide
                L59_2(L60_2)
                L60_2 = L31_2
                L59_2 = L31_2.Hide
                L59_2(L60_2)
                L60_2 = L32_2
                L59_2 = L32_2.Hide
                L59_2(L60_2)
                L60_2 = L36_2
                L59_2 = L36_2.Hide
                L59_2(L60_2)
                L60_2 = L37_2
                L59_2 = L37_2.Hide
                L59_2(L60_2)
                L60_2 = L18_2
                L59_2 = L18_2.Hide
                L59_2(L60_2)
                L60_2 = L22_2
                L59_2 = L22_2.Hide
                L59_2(L60_2)
                L60_2 = L24_2
                L59_2 = L24_2.Hide
                L59_2(L60_2)
                L60_2 = L34_2
                L59_2 = L34_2.Hide
                L59_2(L60_2)
                L60_2 = L35_2
                L59_2 = L35_2.Hide
                L59_2(L60_2)
                L60_2 = L19_2
                L59_2 = L19_2.Show
                L59_2(L60_2)
                L60_2 = L20_2
                L59_2 = L20_2.Show
                L59_2(L60_2)
                L60_2 = L17_2
                L59_2 = L17_2.Show
                L59_2(L60_2)
              else
                L59_2 = L3_2.openpushtype
                if L59_2 == 3 then
                  L60_2 = L20_2
                  L59_2 = L20_2.Hide
                  L59_2(L60_2)
                  L60_2 = L21_2
                  L59_2 = L21_2.Hide
                  L59_2(L60_2)
                  L60_2 = L24_2
                  L59_2 = L24_2.Hide
                  L59_2(L60_2)
                  L60_2 = L25_2
                  L59_2 = L25_2.Hide
                  L59_2(L60_2)
                  L60_2 = L26_2
                  L59_2 = L26_2.Hide
                  L59_2(L60_2)
                  L60_2 = L27_2
                  L59_2 = L27_2.Hide
                  L59_2(L60_2)
                  L60_2 = L31_2
                  L59_2 = L31_2.Hide
                  L59_2(L60_2)
                  L60_2 = L32_2
                  L59_2 = L32_2.Hide
                  L59_2(L60_2)
                  L60_2 = L36_2
                  L59_2 = L36_2.Hide
                  L59_2(L60_2)
                  L60_2 = L37_2
                  L59_2 = L37_2.Hide
                  L59_2(L60_2)
                  L60_2 = L18_2
                  L59_2 = L18_2.Hide
                  L59_2(L60_2)
                  L60_2 = L23_2
                  L59_2 = L23_2.Hide
                  L59_2(L60_2)
                  L60_2 = L22_2
                  L59_2 = L22_2.Hide
                  L59_2(L60_2)
                  L60_2 = L34_2
                  L59_2 = L34_2.Hide
                  L59_2(L60_2)
                  L60_2 = L35_2
                  L59_2 = L35_2.Hide
                  L59_2(L60_2)
                  L60_2 = L19_2
                  L59_2 = L19_2.Show
                  L59_2(L60_2)
                  L60_2 = L17_2
                  L59_2 = L17_2.Show
                  L59_2(L60_2)
                else
                  L59_2 = L3_2.openpushtype
                  if 4 <= L59_2 then
                    L60_2 = L20_2
                    L59_2 = L20_2.Hide
                    L59_2(L60_2)
                    L60_2 = L21_2
                    L59_2 = L21_2.Hide
                    L59_2(L60_2)
                    L60_2 = L22_2
                    L59_2 = L22_2.Hide
                    L59_2(L60_2)
                    L60_2 = L23_2
                    L59_2 = L23_2.Hide
                    L59_2(L60_2)
                    L60_2 = L24_2
                    L59_2 = L24_2.Hide
                    L59_2(L60_2)
                    L60_2 = L25_2
                    L59_2 = L25_2.Hide
                    L59_2(L60_2)
                    L60_2 = L26_2
                    L59_2 = L26_2.Hide
                    L59_2(L60_2)
                    L60_2 = L27_2
                    L59_2 = L27_2.Hide
                    L59_2(L60_2)
                    L60_2 = L34_2
                    L59_2 = L34_2.Hide
                    L59_2(L60_2)
                    L60_2 = L35_2
                    L59_2 = L35_2.Hide
                    L59_2(L60_2)
                    L60_2 = L17_2
                    L59_2 = L17_2.Hide
                    L59_2(L60_2)
                    L60_2 = L18_2
                    L59_2 = L18_2.Show
                    L59_2(L60_2)
                    L60_2 = L19_2
                    L59_2 = L19_2.Show
                    L59_2(L60_2)
                    L60_2 = L36_2
                    L59_2 = L36_2.Show
                    L59_2(L60_2)
                    L60_2 = L37_2
                    L59_2 = L37_2.Show
                    L59_2(L60_2)
                    L59_2 = AccountManager
                    L60_2 = L59_2
                    L59_2 = L59_2.checkLoadWorld
                    L61_2 = L3_2.worldid
                    L59_2 = L59_2(L60_2, L61_2)
                    L61_2 = L37_2
                    L60_2 = L37_2.SetWidth
                    L62_2 = 0.68 * L59_2
                    L60_2(L61_2, L62_2)
                    L60_2 = L3_2.openpushtype
                    if L60_2 ~= 4 then
                      L60_2 = L3_2.openpushtype
                      if L60_2 ~= 5 then
                        goto lbl_1066
                      end
                    end
                    L61_2 = L32_2
                    L60_2 = L32_2.Show
                    L60_2(L61_2)
                    L61_2 = L31_2
                    L60_2 = L31_2.Hide
                    L60_2(L61_2)
                    L60_2 = L3_2.openpushtype
                    if L60_2 == 4 then
                      L60_2 = GetS
                      L61_2 = 508
                      L60_2 = L60_2(L61_2)
                      L61_2 = L59_2
                      L62_2 = "%"
                      L60_2 = L60_2 .. L61_2 .. L62_2
                      L62_2 = L18_2
                      L61_2 = L18_2.SetText
                      L63_2 = L60_2
                      L61_2(L62_2, L63_2)
                    else
                      L61_2 = L18_2
                      L60_2 = L18_2.SetText
                      L62_2 = GetS
                      L63_2 = 509
                      L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
                      L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
                      goto lbl_1086
                      ::lbl_1066::
                      L60_2 = L3_2.openpushtype
                      if L60_2 == 6 then
                        L61_2 = L31_2
                        L60_2 = L31_2.Show
                        L60_2(L61_2)
                        L61_2 = L32_2
                        L60_2 = L32_2.Hide
                        L60_2(L61_2)
                        L60_2 = AccountManager
                        L61_2 = L60_2
                        L60_2 = L60_2.checkLoadWorld
                        L62_2 = L3_2.worldid
                        L60_2 = L60_2(L61_2, L62_2)
                        L61_2 = GetS
                        L62_2 = 510
                        L61_2 = L61_2(L62_2)
                        L62_2 = L60_2
                        L63_2 = "%"
                        L61_2 = L61_2 .. L62_2 .. L63_2
                        L63_2 = L18_2
                        L62_2 = L18_2.SetText
                        L64_2 = L61_2
                        L62_2(L63_2, L64_2)
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
      ::lbl_1086::
      L60_2 = L38_2
      L59_2 = L38_2.Hide
      L59_2(L60_2)
      L60_2 = L28_2
      L59_2 = L28_2.Show
      L59_2(L60_2)
      L59_2 = L3_2.openpushtype
      if L59_2 ~= 3 then
        L59_2 = L3_2.worldtype
        if L59_2 ~= 5 then
          L59_2 = L3_2.worldtype
          if L59_2 ~= 4 then
            goto lbl_1114
          end
        end
        L60_2 = L33_2
        L59_2 = L33_2.SetHeight
        L61_2 = 240
        L59_2(L60_2, L61_2)
        L60_2 = L47_2
        L59_2 = L47_2.SetPoint
        L61_2 = "top"
        L62_2 = L7_2
        L63_2 = "FunctionTipsBkg"
        L62_2 = L62_2 .. L63_2
        L63_2 = "top"
        L64_2 = 0
        L65_2 = 180
        L59_2(L60_2, L61_2, L62_2, L63_2, L64_2, L65_2)
        L60_2 = L47_2
        L59_2 = L47_2.Show
        L59_2(L60_2)
      else
        ::lbl_1114::
        L60_2 = L47_2
        L59_2 = L47_2.Hide
        L59_2(L60_2)
      end
    end
  end
  L59_2 = get_game_env
  L59_2 = L59_2()
  L60_2 = L2_2
  L62_2 = L10_2
  L61_2 = L10_2.GetName
  L61_2 = L61_2(L62_2)
  L62_2 = "Name"
  L61_2 = L61_2 .. L62_2
  L60_2 = L60_2(L61_2)
  L61_2 = L60_2
  L60_2 = L60_2.SetText
  L62_2 = GetS
  L63_2 = 16266
  L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
  L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
  L60_2 = L2_2
  L62_2 = L11_2
  L61_2 = L11_2.GetName
  L61_2 = L61_2(L62_2)
  L62_2 = "Name"
  L61_2 = L61_2 .. L62_2
  L60_2 = L60_2(L61_2)
  L61_2 = L60_2
  L60_2 = L60_2.SetText
  L62_2 = GetS
  L63_2 = 20309
  L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
  L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
  L60_2 = L3_2.open
  if L60_2 ~= 0 then
    if L57_2 == 1 or L58_2 == 0 then
      L60_2 = L2_2
      L62_2 = L11_2
      L61_2 = L11_2.GetName
      L61_2 = L61_2(L62_2)
      L62_2 = "Name"
      L61_2 = L61_2 .. L62_2
      L60_2 = L60_2(L61_2)
      L61_2 = L60_2
      L60_2 = L60_2.SetText
      L62_2 = GetS
      L63_2 = 10656
      L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
      L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
      L61_2 = L12_2
      L60_2 = L12_2.Hide
      L60_2(L61_2)
      L61_2 = L8_2
      L60_2 = L8_2.Hide
      L60_2(L61_2)
      L61_2 = L11_2
      L60_2 = L11_2.Show
      L60_2(L61_2)
      L61_2 = L10_2
      L60_2 = L10_2.Hide
      L60_2(L61_2)
      L60_2 = L3_2.openpushtype
      if L60_2 ~= 3 then
        L61_2 = L25_2
        L60_2 = L25_2.Hide
        L60_2(L61_2)
        L61_2 = L26_2
        L60_2 = L26_2.Show
        L60_2(L61_2)
        L60_2 = L2_2
        L62_2 = L26_2
        L61_2 = L26_2.GetName
        L61_2 = L61_2(L62_2)
        L62_2 = "Name"
        L61_2 = L61_2 .. L62_2
        L60_2 = L60_2(L61_2)
        L61_2 = L60_2
        L60_2 = L60_2.SetText
        L62_2 = GetS
        L63_2 = 10651
        L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
        L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
        L61_2 = L33_2
        L60_2 = L33_2.SetHeight
        L62_2 = 130
        L60_2(L61_2, L62_2)
      end
    else
      if L57_2 ~= 2 and L58_2 ~= 2 then
        L60_2 = L3_2.OpenSvr
        if L60_2 ~= 4 then
          L60_2 = L3_2.OpenSvr
          if L60_2 ~= 14 then
            goto lbl_1207
          end
        end
      end
      L61_2 = L12_2
      L60_2 = L12_2.Hide
      L60_2(L61_2)
      L61_2 = L8_2
      L60_2 = L8_2.Hide
      L60_2(L61_2)
      L61_2 = L11_2
      L60_2 = L11_2.Hide
      L60_2(L61_2)
      L61_2 = L10_2
      L60_2 = L10_2.Show
      L60_2(L61_2)
      goto lbl_1298
      ::lbl_1207::
      if L59_2 < 10 then
        L60_2 = L3_2.open
        if L60_2 == 1 then
          L60_2 = IsDownloadMap
          L61_2 = L3_2
          L60_2 = L60_2(L61_2)
          if not L60_2 then
            L60_2 = L3_2.OpenSvr
            if L60_2 ~= 0 then
              L60_2 = L3_2.OpenSvr
              if L60_2 ~= 9 then
                goto lbl_1276
              end
            end
            L60_2 = L3_2.OpenSvr
            if L60_2 == 9 then
              L60_2 = L2_2
              L62_2 = L11_2
              L61_2 = L11_2.GetName
              L61_2 = L61_2(L62_2)
              L62_2 = "Name"
              L61_2 = L61_2 .. L62_2
              L60_2 = L60_2(L61_2)
              L61_2 = L60_2
              L60_2 = L60_2.SetText
              L62_2 = GetS
              L63_2 = 10656
              L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
              L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
            end
            L61_2 = L12_2
            L60_2 = L12_2.Hide
            L60_2(L61_2)
            L61_2 = L8_2
            L60_2 = L8_2.Hide
            L60_2(L61_2)
            L61_2 = L11_2
            L60_2 = L11_2.Show
            L60_2(L61_2)
            L61_2 = L10_2
            L60_2 = L10_2.Hide
            L60_2(L61_2)
            L60_2 = L3_2.openpushtype
            if L60_2 == 0 then
              L61_2 = L25_2
              L60_2 = L25_2.Hide
              L60_2(L61_2)
              L61_2 = L26_2
              L60_2 = L26_2.Show
              L60_2(L61_2)
              L61_2 = L47_2
              L60_2 = L47_2.SetPoint
              L62_2 = "top"
              L63_2 = L7_2
              L64_2 = "FunctionTipsBkg"
              L63_2 = L63_2 .. L64_2
              L64_2 = "top"
              L65_2 = 0
              L66_2 = 120
              L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2)
              L60_2 = L2_2
              L62_2 = L26_2
              L61_2 = L26_2.GetName
              L61_2 = L61_2(L62_2)
              L62_2 = "Name"
              L61_2 = L61_2 .. L62_2
              L60_2 = L60_2(L61_2)
              L61_2 = L60_2
              L60_2 = L60_2.SetText
              L62_2 = GetS
              L63_2 = 10651
              L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
              L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
              L61_2 = L33_2
              L60_2 = L33_2.SetHeight
              L62_2 = 180
              L60_2(L61_2, L62_2)
              goto lbl_1298
              ::lbl_1276::
              L60_2 = L3_2.OpenSvr
              if L60_2 == 2 then
                L61_2 = L12_2
                L60_2 = L12_2.Hide
                L60_2(L61_2)
                L61_2 = L8_2
                L60_2 = L8_2.Hide
                L60_2(L61_2)
                L61_2 = L11_2
                L60_2 = L11_2.Hide
                L60_2(L61_2)
                L61_2 = L10_2
                L60_2 = L10_2.Show
                L60_2(L61_2)
                L60_2 = L2_2
                L62_2 = L10_2
                L61_2 = L10_2.GetName
                L61_2 = L61_2(L62_2)
                L62_2 = "Name"
                L61_2 = L61_2 .. L62_2
                L60_2 = L60_2(L61_2)
                L61_2 = L60_2
                L60_2 = L60_2.SetText
                L62_2 = GetS
                L63_2 = 25811
                L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L62_2(L63_2)
                L60_2(L61_2, L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
              end
            end
          end
        end
      end
    end
  end
  ::lbl_1298::
  L60_2 = IsNewbieWorld
  L61_2 = L3_2.worldid
  L60_2 = L60_2(L61_2)
  if L60_2 then
    L61_2 = L40_2
    L60_2 = L40_2.Hide
    L60_2(L61_2)
    L61_2 = L39_2
    L60_2 = L39_2.Hide
    L60_2(L61_2)
  else
    L61_2 = L40_2
    L60_2 = L40_2.Show
    L60_2(L61_2)
    L61_2 = L39_2
    L60_2 = L39_2.Show
    L60_2(L61_2)
    if L3_2 == nil then
      return
    end
    L60_2 = 0
    if L3_2 ~= nil then
      L60_2 = L3_2.gameLabel
    end
    if L60_2 ~= 0 then
      L61_2 = L3_2.worldtype
      if L61_2 ~= 9 then
        goto lbl_1328
      end
    end
    L61_2 = GetLabel2Owtype
    L62_2 = L3_2.worldtype
    L61_2 = L61_2(L62_2)
    L60_2 = L61_2
    ::lbl_1328::
    L61_2 = SetRoomTag
    L62_2 = L40_2
    L63_2 = L39_2
    L64_2 = L60_2
    L61_2(L62_2, L63_2, L64_2)
    L61_2 = L3_2.owneruin
    L62_2 = L3_2.realowneruin
    if L61_2 == L62_2 then
      L61_2 = L3_2.worldtype
      if L61_2 == 4 then
        L62_2 = L39_2
        L61_2 = L39_2.SetText
        L63_2 = GetS
        L64_2 = 3807
        L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L63_2(L64_2)
        L61_2(L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
      else
        L61_2 = L3_2.worldtype
        if L61_2 == 5 then
          L62_2 = L39_2
          L61_2 = L39_2.SetText
          L63_2 = GetS
          L64_2 = 3806
          L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L63_2(L64_2)
          L61_2(L62_2, L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
        end
      end
    end
  end
  L60_2 = Snapshot
  L61_2 = L60_2
  L60_2 = L60_2.getSnapshotTexture
  L62_2 = L3_2.worldid
  L60_2 = L60_2(L61_2, L62_2)
  L62_2 = L16_2
  L61_2 = L16_2.SetTextureHuires
  L63_2 = L60_2
  L61_2(L62_2, L63_2)
  L61_2 = SetGameModelIcon
  L62_2 = L13_2
  L63_2 = L3_2.worldtype
  L61_2(L62_2, L63_2)
  L61_2 = SetVideoModeIcon
  L62_2 = L30_2
  L63_2 = L29_2
  L64_2 = L3_2.worldtype
  L61_2(L62_2, L63_2, L64_2)
  L61_2 = L3_2.worldtype
  if L61_2 == 2 then
    L62_2 = L20_2
    L61_2 = L20_2.Hide
    L61_2(L62_2)
    L61_2 = L3_2.flag
    if L61_2 == 32 then
      L62_2 = L15_2
      L61_2 = L15_2.Show
      L61_2(L62_2)
    end
  end
  L61_2 = gIsSingleGame
  if L61_2 then
    L62_2 = L20_2
    L61_2 = L20_2.Hide
    L61_2(L62_2)
    L61_2 = IsNewbieWorld
    L62_2 = L3_2.worldid
    L61_2 = L61_2(L62_2)
    if not L61_2 then
      L62_2 = L19_2
      L61_2 = L19_2.SetPoint
      L63_2 = "top"
      L64_2 = L7_2
      L65_2 = "FunctionTipsBkg"
      L64_2 = L64_2 .. L65_2
      L65_2 = "top"
      L66_2 = 0
      L67_2 = 60
      L61_2(L62_2, L63_2, L64_2, L65_2, L66_2, L67_2)
    end
  end
  L61_2 = L4_2
  L62_2 = L3_2.owneruin
  L63_2 = L3_2.realowneruin
  if L62_2 ~= L63_2 then
    L62_2 = isEducationalVersion
    if not L62_2 and L5_2 then
      L62_2 = get_game_env
      L62_2 = L62_2()
      if 10 <= L62_2 then
        L62_2 = get_game_lang
        L62_2 = L62_2()
        L63_2 = print
        L64_2 = "lang_now = "
        L65_2 = L62_2
        L63_2(L64_2, L65_2)
        L63_2 = print
        L64_2 = "nameText = "
        L65_2 = L61_2
        L63_2(L64_2, L65_2)
        L63_2 = SignManagerGetInstance
        L63_2 = L63_2()
        L64_2 = L63_2
        L63_2 = L63_2.parseTextFromLanguageJson
        L65_2 = L5_2
        L66_2 = L62_2
        L63_2 = L63_2(L64_2, L65_2, L66_2)
        L61_2 = L63_2
        if L61_2 then
          L63_2 = #L61_2
          if 0 < L63_2 then
            goto lbl_1436
          end
        end
        L61_2 = L4_2
      end
    end
  end
  ::lbl_1436::
  L62_2 = IsIgnoreReplace
  L63_2 = L61_2
  L64_2 = {}
  L64_2.CheckMiniAccountNick = true
  L62_2 = L62_2(L63_2, L64_2)
  if not L62_2 then
    L62_2 = ReplaceFilterString
    L63_2 = L61_2
    L62_2 = L62_2(L63_2)
    L61_2 = L62_2
  end
  L63_2 = L14_2
  L62_2 = L14_2.SetText
  L64_2 = L61_2
  L65_2 = 73
  L66_2 = 70
  L67_2 = 63
  L62_2(L63_2, L64_2, L65_2, L66_2, L67_2)
  L62_2 = IsNewbieWorld
  L63_2 = L3_2.worldid
  L62_2 = L62_2(L63_2)
  if not L62_2 then
    L62_2 = WorldBackupMgr
    L63_2 = L62_2
    L62_2 = L62_2.checkWorldHasBackup
    L64_2 = L3_2.worldid
    L62_2 = L62_2(L63_2, L64_2)
    if L62_2 then
      L63_2 = L42_2
      L62_2 = L42_2.Show
      L62_2(L63_2)
      L63_2 = L42_2
      L62_2 = L42_2.SetText
      L64_2 = GetS
      L65_2 = 4030
      L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L64_2(L65_2)
      L62_2(L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
  end
  else
    L63_2 = L42_2
    L62_2 = L42_2.Hide
    L62_2(L63_2)
  end
  L62_2 = L3_2.logintime
  if L62_2 == 0 then
    L63_2 = L17_2
    L62_2 = L17_2.SetText
    L64_2 = GetS
    L65_2 = 512
    L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2 = L64_2(L65_2)
    L62_2(L63_2, L64_2, L65_2, L66_2, L67_2, L68_2, L69_2, L70_2)
  else
    L62_2 = os
    L62_2 = L62_2.time
    L62_2 = L62_2()
    L63_2 = math
    L63_2 = L63_2.floor
    L64_2 = L3_2.logintime
    L64_2 = L64_2 / 86400
    L63_2 = L63_2(L64_2)
    L63_2 = L63_2 * 86400
    L64_2 = L62_2 - L63_2
    if 86400 <= L64_2 then
      L64_2 = GetApartDay
      L65_2 = L62_2
      L66_2 = L63_2
      L64_2 = L64_2(L65_2, L66_2)
      if L64_2 == 1 then
        L65_2 = L17_2
        L64_2 = L17_2.SetText
        L66_2 = GetS
        L67_2 = 513
        L66_2 = L66_2(L67_2)
        L67_2 = GetS
        L68_2 = 516
        L67_2 = L67_2(L68_2)
        L66_2 = L66_2 .. L67_2
        L64_2(L65_2, L66_2)
      else
        L65_2 = L17_2
        L64_2 = L17_2.SetText
        L66_2 = GetApartDay
        L67_2 = L62_2
        L68_2 = L63_2
        L66_2 = L66_2(L67_2, L68_2)
        L67_2 = GetS
        L68_2 = 514
        L67_2 = L67_2(L68_2)
        L68_2 = GetS
        L69_2 = 516
        L68_2 = L68_2(L69_2)
        L66_2 = L66_2 .. L67_2 .. L68_2
        L64_2(L65_2, L66_2)
      end
    else
      L65_2 = L17_2
      L64_2 = L17_2.SetText
      L66_2 = os
      L66_2 = L66_2.date
      L67_2 = "%H"
      L68_2 = L3_2.logintime
      L66_2 = L66_2(L67_2, L68_2)
      L67_2 = ":"
      L68_2 = os
      L68_2 = L68_2.date
      L69_2 = "%M"
      L70_2 = L3_2.logintime
      L68_2 = L68_2(L69_2, L70_2)
      L69_2 = GetS
      L70_2 = 516
      L69_2 = L69_2(L70_2)
      L66_2 = L66_2 .. L67_2 .. L68_2 .. L69_2
      L64_2(L65_2, L66_2)
    end
  end
  L62_2 = ModMgr
  L63_2 = L62_2
  L62_2 = L62_2.isExistMod
  L64_2 = L3_2.worldid
  L65_2 = true
  L62_2 = L62_2(L63_2, L64_2, L65_2)
  if L62_2 then
    L62_2 = IsNewbieWorld
    L63_2 = L3_2.worldid
    L62_2 = L62_2(L63_2)
    if not L62_2 then
      L63_2 = L41_2
      L62_2 = L41_2.Show
      L62_2(L63_2)
  end
  else
    L63_2 = L41_2
    L62_2 = L41_2.Hide
    L62_2(L63_2)
  end
  L62_2 = 0
  L63_2 = ""
  L64_2 = AccountManager
  L65_2 = L64_2
  L64_2 = L64_2.GetNotDefaultModMaterialUUID
  L66_2 = L3_2.worldid
  L67_2 = L63_2
  L68_2 = L62_2
  L64_2, L65_2 = L64_2(L65_2, L66_2, L67_2, L68_2)
  L62_2 = L65_2
  L63_2 = L64_2
  if L63_2 == "" then
    L65_2 = L43_2
    L64_2 = L43_2.Hide
    L64_2(L65_2)
  else
    L64_2 = IsNewbieWorld
    L65_2 = L3_2.worldid
    L64_2 = L64_2(L65_2)
    if not L64_2 then
      L64_2 = L3_2.owneruin
      L65_2 = AccountManager
      L66_2 = L65_2
      L65_2 = L65_2.getUin
      L65_2 = L65_2(L66_2)
      if L64_2 == L65_2 and L62_2 ~= 0 then
        goto lbl_1590
      end
    end
    L65_2 = L43_2
    L64_2 = L43_2.Hide
    L64_2(L65_2)
    goto lbl_1592
    ::lbl_1590::
    L65_2 = L43_2
    L64_2 = L43_2.Show
    L64_2(L65_2)
  end
  ::lbl_1592::
  L64_2 = L3_2.OpenCode
  if L64_2 then
    L64_2 = L3_2.OpenCode
    if L64_2 == 1 then
      L65_2 = L48_2
      L64_2 = L48_2.Show
      L64_2(L65_2)
  end
  else
    L65_2 = L48_2
    L64_2 = L48_2.Hide
    L64_2(L65_2)
  end
  L64_2 = L3_2.TempType
  if 0 < L64_2 then
    L64_2 = L3_2.worldtype
    if L64_2 ~= 9 then
      L64_2 = {}
      L65_2 = 34407
      L66_2 = 34406
      L64_2[1] = L65_2
      L64_2[2] = L66_2
      L65_2 = L3_2.TempType
      L65_2 = L64_2[L65_2]
      if L65_2 then
        L66_2 = GetS
        L67_2 = L65_2
        L66_2 = L66_2(L67_2)
        if L66_2 then
          goto lbl_1623
        end
      end
      L66_2 = ""
      ::lbl_1623::
      L68_2 = L50_2
      L67_2 = L50_2.SetText
      L69_2 = L66_2
      L67_2(L68_2, L69_2)
      L68_2 = L49_2
      L67_2 = L49_2.Show
      L67_2(L68_2)
      L68_2 = L50_2
      L67_2 = L50_2.Show
      L67_2(L68_2)
  end
  else
    L65_2 = L49_2
    L64_2 = L49_2.Hide
    L64_2(L65_2)
    L65_2 = L50_2
    L64_2 = L50_2.Hide
    L64_2(L65_2)
  end
  L65_2 = L51_2
  L64_2 = L51_2.Hide
  L64_2(L65_2)
  L65_2 = L52_2
  L64_2 = L52_2.Hide
  L64_2(L65_2)
  L64_2 = L2_2
  L65_2 = "ArchiveInfoFrameConvertBtn"
  L64_2 = L64_2(L65_2)
  if L64_2 then
    L64_2 = L2_2
    L65_2 = "ArchiveInfoFrameConvertBtn"
    L64_2 = L64_2(L65_2)
    L65_2 = L64_2
    L64_2 = L64_2.IsShownSelf
    L64_2 = L64_2(L65_2)
    if L64_2 then
      L64_2 = L2_2
      L65_2 = L7_2
      L66_2 = "SlidingFrameCheckBox"
      L65_2 = L65_2 .. L66_2
      L64_2 = L64_2(L65_2)
      if L64_2 then
        L65_2 = ArchiveCarry_DataGet
        L66_2 = "check"
        L67_2 = L3_2.worldid
        L65_2 = L65_2(L66_2, L67_2)
        L67_2 = L64_2
        L66_2 = L64_2.Show
        L66_2(L67_2)
        L66_2 = ArchiveCarry_ViewSetCheckBox
        L67_2 = L64_2
        L68_2 = L65_2
        L66_2(L67_2, L68_2)
        L66_2 = ArchiveCarry_DataGet
        L67_2 = "code"
        L68_2 = L3_2.worldid
        L66_2 = L66_2(L67_2, L68_2)
        L67_2 = ArchiveCarry_ViewSetResultText
        L68_2 = L2_2
        L69_2 = L7_2
        L68_2 = L68_2(L69_2)
        L69_2 = L66_2
        L70_2 = L66_2 == nil
        L67_2(L68_2, L69_2, L70_2)
      end
    end
  end
end

UpdateArchiveBtnInfo = L23_1

function L23_1(A0_2, A1_2)
  local L2_2, L3_2
  L2_2 = math
  L2_2 = L2_2.floor
  L3_2 = A0_2 - A1_2
  L3_2 = L3_2 / 86400
  L2_2 = L2_2(L3_2)
  if 7 < L2_2 then
    L2_2 = 7
  end
  return L2_2
end

GetApartDay = L23_1
L23_1 = 2
L24_1 = L23_1
L25_1 = 0
L26_1 = 1
L27_1 = 0.1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = UpdateArchiveBackupGuideDisp
  L0_2()
  L0_2 = sendEventReports
  L0_2()
  L0_2 = getglobal
  L1_2 = "ArchiveBox"
  L0_2 = L0_2(L1_2)
  L2_2 = L0_2
  L1_2 = L0_2.cellAtIndex
  L3_2 = 0
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    L2_2 = getglobal
    L4_2 = L1_2
    L3_2 = L1_2.GetName
    L3_2 = L3_2(L4_2)
    L4_2 = "SlidingFrameFingerGuide"
    L3_2 = L3_2 .. L4_2
    L2_2 = L2_2(L3_2)
    if L2_2 then
      goto lbl_22
    end
  end
  L2_2 = nil
  ::lbl_22::
  if L2_2 then
    L3_2 = getglobal
    L5_2 = L2_2
    L4_2 = L2_2.GetName
    L4_2 = L4_2(L5_2)
    L5_2 = "Finger"
    L4_2 = L4_2 .. L5_2
    L3_2 = L3_2(L4_2)
    if L3_2 then
      goto lbl_33
    end
  end
  L3_2 = nil
  ::lbl_33::
  L4_2 = getglobal
  L5_2 = "ArchiveInfoFrameIntroduceStarGameBtnFinger"
  L4_2 = L4_2(L5_2)
  if L2_2 and L3_2 then
    L6_2 = L2_2
    L5_2 = L2_2.IsShown
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L5_2 = FingerScale
      L6_2 = ScaleSpeed
      L5_2 = L5_2 + L6_2
      FingerScale = L5_2
      L5_2 = FingerScale
      if 1.3 < L5_2 then
        L5_2 = 1.3
        FingerScale = L5_2
        L5_2 = -0.05
        ScaleSpeed = L5_2
      else
        L5_2 = FingerScale
        if L5_2 < 1 then
          L5_2 = 1
          FingerScale = L5_2
          L5_2 = 0.05
          ScaleSpeed = L5_2
        end
      end
      L5_2 = FingerScale
      L5_2 = 100 * L5_2
      L6_2 = FingerScale
      L6_2 = 100 * L6_2
      L8_2 = L3_2
      L7_2 = L3_2.SetSize
      L9_2 = L5_2
      L10_2 = L6_2
      L7_2(L8_2, L9_2, L10_2)
    end
  end
  L6_2 = L4_2
  L5_2 = L4_2.IsShown
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = FingerScale
    L6_2 = ScaleSpeed
    L5_2 = L5_2 + L6_2
    FingerScale = L5_2
    L5_2 = FingerScale
    if 1.3 < L5_2 then
      L5_2 = 1.3
      FingerScale = L5_2
      L5_2 = -0.05
      ScaleSpeed = L5_2
    else
      L5_2 = FingerScale
      if L5_2 < 1 then
        L5_2 = 1
        FingerScale = L5_2
        L5_2 = 0.05
        ScaleSpeed = L5_2
      end
    end
    L5_2 = FingerScale
    L5_2 = 100 * L5_2
    L6_2 = FingerScale
    L6_2 = 100 * L6_2
    L8_2 = L4_2
    L7_2 = L4_2.SetSize
    L9_2 = L5_2
    L10_2 = L6_2
    L7_2(L8_2, L9_2, L10_2)
  end
  L5_2 = UpdateUI_WaterMark
  L6_2 = "LobbyFrameWaterMarkFrameFont"
  L5_2(L6_2)
end

LobbyFrame_OnUpdate = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = g_DeveloperInfo
  if L0_2 then
    L0_2 = g_DeveloperInfo
    L0_2 = L0_2.DeltaArchiveNum
    if not L0_2 then
      L0_2 = 0
    end
    return L0_2
  else
    L0_2 = SynloadDeveloperInfo
    L0_2()
    L0_2 = g_DeveloperInfo
    if L0_2 then
      L0_2 = g_DeveloperInfo
      L0_2 = L0_2.DeltaArchiveNum
      if not L0_2 then
        L0_2 = 0
      end
      return L0_2
    end
  end
  L0_2 = 0
  return L0_2
end

GetDeveloperDeltaArchiveNum = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = HomeChestMgr
  L1_2 = L0_2
  L0_2 = L0_2.getSelfChestTreeLevel
  L0_2 = L0_2(L1_2)
  if 0 < L0_2 then
    L1_2 = L0_2 - 1
    return L1_2
  end
  L1_2 = 0
  return L1_2
end

GetHomeChestAwardArchiveNum = L28_1

function L28_1()
  local L0_2, L1_2, L2_2
  L0_2 = g_BoughtArchiveNum
  if not L0_2 then
    L0_2 = ReqSyncWorldListFromServer
    L1_2 = AccountManager
    L2_2 = L1_2
    L1_2 = L1_2.getUin
    L1_2, L2_2 = L1_2(L2_2)
    L0_2(L1_2, L2_2)
  end
end

RequestBoughtArchiveNum = L28_1

function L28_1(A0_2)
  local L1_2
  L1_2 = A0_2 or nil
  if not A0_2 then
    L1_2 = 0
  end
  g_BoughtArchiveNum = L1_2
end

SetBoughtArchiveNum = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = g_BoughtArchiveNum
  if not L0_2 then
    L0_2 = 0
  end
  return L0_2
end

GetBoughtArchiveNum = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = 200
  return L0_2
end

GetBuyArchiveNumLimit = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = 10
  return L0_2
end

GetBuyArchivePrice = L28_1

function L28_1(...)
  local L1_2, L2_2, L3_2, L4_2
  L1_2 = IsStandAloneMode
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = 999
    return L1_2
  end
  L1_2 = IsNoArchiveLimitUser
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = 999
    return L1_2
  end
  L1_2 = IsNoArchiveLimitApiId
  L1_2 = L1_2()
  if not L1_2 then
    L1_2 = isEducationalVersion
    if not L1_2 then
      goto lbl_22
    end
  end
  L1_2 = 999
  do return L1_2 end
  ::lbl_22::
  L1_2 = IsUserOuterChecker
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getUin
  L2_2, L3_2, L4_2 = L2_2(L3_2)
  L1_2 = L1_2(L2_2, L3_2, L4_2)
  if L1_2 then
    L1_2 = 999
    return L1_2
  end
  L1_2 = 30
  L2_2 = GetInst
  L3_2 = "MainV2Config"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.isUseMainV2Module
  L4_2 = G_V2LobbyConstants
  L4_2 = L4_2.EUIType
  L4_2 = L4_2.Survival
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L2_2 = GetDeveloperDeltaArchiveNum
    L2_2 = L2_2()
    L2_2 = 200 + L2_2
    L3_2 = GetHomeChestAwardArchiveNum
    L3_2 = L3_2()
    L2_2 = L2_2 + L3_2
    L3_2 = GetBoughtArchiveNum
    L3_2 = L3_2()
    L1_2 = L2_2 + L3_2
  else
    L2_2 = GetDeveloperDeltaArchiveNum
    L2_2 = L2_2()
    L2_2 = 30 + L2_2
    L3_2 = GetHomeChestAwardArchiveNum
    L3_2 = L3_2()
    L2_2 = L2_2 + L3_2
    L3_2 = GetBoughtArchiveNum
    L3_2 = L3_2()
    L1_2 = L2_2 + L3_2
  end
  return L1_2
end

CreateArchiveMaxNum = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = GetDeveloperDeltaArchiveNum
  L0_2 = L0_2()
  L0_2 = 30 + L0_2
  L1_2 = GetHomeChestAwardArchiveNum
  L1_2 = L1_2()
  L0_2 = L0_2 + L1_2
  L1_2 = GetBoughtArchiveNum
  L1_2 = L1_2()
  L0_2 = L0_2 + L1_2
  return L0_2
end

GetUploadArchiveMaxNum = L28_1

function L28_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getMyCreateWorldNum
  L1_2 = L1_2(L2_2)
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getMyCreateRecordNum
  L2_2 = L2_2(L3_2)
  L3_2 = IsUIFrameShown
  L4_2 = "lobbyMapArchiveList"
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = GetInst
    L4_2 = "UIManager"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.GetCtrl
    L5_2 = "lobbyMapArchiveList"
    L3_2 = L3_2(L4_2, L5_2)
    L4_2 = L3_2
    L3_2 = L3_2.GetMyAllArchiveMapList_NoHalfCloudArchiveNum
    L3_2 = L3_2(L4_2)
  end
  if L3_2 and 0 < L3_2 then
    L1_2 = L3_2
  end
  L4_2 = L1_2 + L2_2
  return L4_2
end

GetCreateArchiveNum = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = GetCreateArchiveNum
  L0_2 = L0_2()
  L1_2 = CreateArchiveMaxNum
  L1_2 = L1_2()
  if L0_2 >= L1_2 then
    L0_2 = CanShowNotEnoughArchiveWithOperate
    
    function L1_2()
      local L0_3, L1_3
      L0_3 = LobbyFrameCreateNewWorldBtn_OnClick
      L0_3()
    end
    
    L0_2 = L0_2(L1_2)
    if L0_2 then
      return
    end
    L0_2 = GetS
    L1_2 = 10
    L0_2 = L0_2(L1_2)
    L1_2 = MessageBox
    L2_2 = 4
    L3_2 = L0_2
    L1_2(L2_2, L3_2)
    L1_2 = getglobal
    L2_2 = "MessageBoxFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetClientString
    L3_2 = "\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144"
    L1_2(L2_2, L3_2)
    return
  end
  L0_2 = ResetCreateWorldMods
  L0_2()
  L0_2 = OpenNewMiniUICreateWorld
  L0_2()
  L0_2 = HideLobby
  L0_2()
  L0_2 = SetNeedSkipOnCloseCreateWorld
  if L0_2 then
    L0_2 = SetNeedSkipOnCloseCreateWorld
    L1_2 = true
    L0_2(L1_2)
  end
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getNoviceGuideState
  L2_2 = "createmap"
  L0_2 = L0_2(L1_2, L2_2)
  if not L0_2 then
    L0_2 = Log
    L1_2 = "createmap: Set True !!!"
    L0_2(L1_2)
    L0_2 = AccountManager
    L1_2 = L0_2
    L0_2 = L0_2.setNoviceGuideState
    L2_2 = "createmap"
    L3_2 = true
    L0_2(L1_2, L2_2, L3_2)
  end
end

LobbyFrameCreateNewWorldBtn_OnClick = L28_1
L28_1 = true
IsShowRegulationsTips = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = CreateMapGuideStep
  if L0_2 == 2 then
    L0_2 = 3
    CreateMapGuideStep = L0_2
  end
  L0_2 = standReportEvent
  L1_2 = "32"
  L2_2 = "MINI_OLDGAMEOPEN_GAME_1"
  L3_2 = "CreateWorld"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = LobbyFrameCreateNewWorldBtn_OnClick
  L0_2()
  L0_2 = true
  IsShowRegulationsTips = L0_2
end

CreateArchive_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = standReportEvent
  L1_2 = "32"
  L2_2 = "MINI_OLDGAMEOPEN_GAME_1"
  L3_2 = "MoreMap"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.isLogin
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = AccountManager
    L1_2 = L0_2
    L0_2 = L0_2.getUin
    L0_2 = L0_2(L1_2)
    if not L0_2 then
      L0_2 = 0
    end
    if 1000 <= L0_2 then
  end
  else
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 25832
    L1_2, L2_2, L3_2, L4_2 = L1_2(L2_2)
    L0_2(L1_2, L2_2, L3_2, L4_2)
    return
  end
  L0_2 = HideLobby
  L0_2()
  L0_2 = getglobal
  L1_2 = "MiniWorksFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  L0_2 = setReportParamsCache
  if L0_2 then
    L0_2 = setReportParamsCache
    L1_2 = "32"
    L2_2 = "MINI_OLDGAMEOPEN_GAME_1"
    L3_2 = "MoreMap"
    L4_2 = g_stat_game_src
    L4_2 = L4_2.workshop_from_single
    L0_2(L1_2, L2_2, L3_2, L4_2)
  end
end

CreateArchiveJumpWorks_OnClick = L28_1

function L28_1()
  local L0_2, L1_2
end

LobbyFrameStartBtn_OnClick = L28_1

function L28_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2
  L2_2 = GetClientInfo
  L2_2 = L2_2()
  L3_2 = L2_2
  L2_2 = L2_2.getNetworkState
  L2_2 = L2_2(L3_2)
  if L2_2 == 0 then
    L3_2 = ShowGameTips
    L4_2 = GetS
    L5_2 = 19
    L4_2 = L4_2(L5_2)
    L5_2 = 3
    L3_2(L4_2, L5_2)
    return
  end
  if A1_2 == nil then
    L3_2 = GetOneArchiveData
    L4_2 = A0_2
    L3_2 = L3_2(L4_2)
    if L3_2 == nil then
      return
    end
    L4_2 = AccountManager
    L5_2 = L4_2
    L4_2 = L4_2.getMyWorldList
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.getWorldDesc
    L6_2 = L3_2.index
    L6_2 = L6_2 - 1
    L4_2 = L4_2(L5_2, L6_2)
    A1_2 = L4_2
  end
  if A1_2 == nil then
    return
  end
  L3_2 = GetClientInfo
  L3_2 = L3_2()
  L4_2 = L3_2
  L3_2 = L3_2.GetClientVersion
  L3_2 = L3_2(L4_2)
  L4_2 = GetClientInfo
  L4_2 = L4_2()
  L5_2 = L4_2
  L4_2 = L4_2.clientVersionFromStr
  L6_2 = A1_2.ownerCltVer
  L4_2 = L4_2(L5_2, L6_2)
  if L3_2 < L4_2 then
    L3_2 = ShowGameTips
    L4_2 = GetS
    L5_2 = 426
    L4_2 = L4_2(L5_2)
    L5_2 = 3
    L3_2(L4_2, L5_2)
    return
  end
  L3_2 = false
  IsNeedReset = L3_2
  L3_2 = StatisticsTools
  L4_2 = L3_2
  L3_2 = L3_2.gameEvent
  L5_2 = "LoadWorld"
  L3_2(L4_2, L5_2)
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.requestDownWorld
  L5_2 = A1_2.worldid
  L6_2 = 4
  L3_2(L4_2, L5_2, L6_2)
end

DownMyWorld2Net = L28_1

function L28_1()
  local L0_2, L1_2, L2_2
  L0_2 = HideLobby
  L0_2()
  L0_2 = GetInst
  L1_2 = "ShopDataManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.getTabData
  L0_2 = L0_2(L1_2)
  L1_2 = ShopJumpTabView
  L2_2 = L0_2.commend
  L1_2(L2_2)
end

LobbyFrameCollectBtn_OnClick = L28_1

function L28_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.isFreeze
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 762
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = getglobal
  L2_2 = "LoadLoopFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    return
  end
  L1_2 = nil
  if A0_2 then
    L1_2 = "LobbyFrameRoomBtn_OnClick_keepRoomFrameData"
  end
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.loginRoomServer
  L4_2 = false
  L5_2 = 0
  L6_2 = L1_2
  L2_2 = L2_2(L3_2, L4_2, L5_2, L6_2)
  if L2_2 then
    L2_2 = ShowLoadLoopFrame
    L3_2 = true
    L4_2 = "file:lobby -- func:LobbyFrameRoomBtn_OnClick"
    L2_2(L3_2, L4_2)
    L2_2 = false
    IsLanRoom = L2_2
  else
  end
end

LobbyFrameRoomBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2
  L0_2 = getglobal
  L1_2 = "LoadLoopFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    return
  end
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.loginRoomServer
  L2_2 = true
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L0_2 = ShowLoadLoopFrame
    L1_2 = true
    L2_2 = "file:lobby -- func:LobbyFrameLanRoomBtn_OnClick"
    L0_2(L1_2, L2_2)
    L0_2 = true
    IsLanRoom = L0_2
  else
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 506
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
  end
end

LobbyFrameLanRoomBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = gIsSingleGame
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "SetMenuFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
    return
  end
  L0_2 = standReportEvent
  L1_2 = "32"
  L2_2 = "MINI_OLDGAMEOPEN_GAME_1"
  L3_2 = "Close"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = HideLobby
  L0_2()
  L0_2 = IsNewHomePage
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = GetInst
    L1_2 = "UIManager"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Open
    L2_2 = "MiniContent"
    L0_2(L1_2, L2_2)
  else
    L0_2 = getglobal
    L1_2 = "MiniLobbyFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  end
  L0_2 = SetIsLocalMap
  L1_2 = false
  L0_2(L1_2)
  L0_2 = StatisticsNewWorldType
  if L0_2 == 1 then
    L0_2 = 0
    StatisticsNewWorldType = L0_2
  end
end

LobbyFrameCloseBtn_OnClick = L28_1

function L28_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L3_2 = Log
  L4_2 = "JumpArchiveMap:"
  L3_2(L4_2)
  if A0_2 then
    L3_2 = Log
    L4_2 = "Detail: 111"
    L3_2(L4_2)
    if not A1_2 then
      L3_2 = {}
      A1_2 = L3_2
    end
    L3_2 = CreateWorldDescFromMap
    L4_2 = A0_2
    L3_2 = L3_2(L4_2)
    L4_2 = PrintMapInfo
    L5_2 = A0_2
    L4_2(L5_2)
    ArchiveWorldDesc = L3_2
    CurArchiveMap = A0_2
    CurArchiveMapOptions = A1_2
    CurArchiveConnoisseurUin = A2_2
    L4_2 = {}
    L5_2 = ArchiveWorldDesc
    L4_2.ArchiveWorldDesc = L5_2
    L5_2 = CurArchiveMap
    L4_2.CurArchiveMap = L5_2
    L5_2 = CurArchiveConnoisseurUin
    L4_2.CurArchiveConnoisseurUin = L5_2
    L5_2 = SetMiniWorksInfo
    L6_2 = "MiniWorksMapShare_CurrentMap"
    L7_2 = A0_2
    L5_2(L6_2, L7_2)
    L4_2.isBanReport = true
    L5_2 = GetInst
    L6_2 = "UIManager"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Open
    L7_2 = "ArchiveInfoFrameEx"
    L8_2 = L4_2
    L5_2(L6_2, L7_2, L8_2)
    L5_2 = SetMiniWorksOneKeyEnterRoomState
    L6_2 = 1
    L5_2(L6_2)
    L5_2 = AccountManager
    L6_2 = L5_2
    L5_2 = L5_2.loginRoomServer
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L5_2 = ShowLoadLoopFrame
      L6_2 = true
      L7_2 = "OnClickPlay"
      L5_2(L6_2, L7_2)
    end
    L5_2 = threadpool
    L6_2 = L5_2
    L5_2 = L5_2.work
    
    function L7_2()
      local L0_3, L1_3, L2_3, L3_3
      L0_3 = GetInst
      L1_3 = "UIManager"
      L0_3 = L0_3(L1_3)
      L1_3 = L0_3
      L0_3 = L0_3.GetCtrl
      L2_3 = "ArchiveInfoFrameEx"
      L0_3 = L0_3(L1_3, L2_3)
      L1_3 = L0_3
      L0_3 = L0_3.FasterEnterBtnClicked
      L2_3 = true
      L0_3(L1_3, L2_3)
      L0_3 = GetInst
      L1_3 = "UIManager"
      L0_3 = L0_3(L1_3)
      L1_3 = L0_3
      L0_3 = L0_3.Close
      L2_3 = "ArchiveInfoFrameEx"
      L3_3 = param
      L0_3(L1_3, L2_3, L3_3)
    end
    
    L5_2(L6_2, L7_2)
  end
end

JumpArchiveMap = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = NewAccountSwitchCfg
  if L0_2 then
    L0_2 = NewAccountSwitchCfg
    L1_2 = L0_2
    L0_2 = L0_2.IsOpen
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = NewAccountManager
      L1_2 = L0_2
      L0_2 = L0_2.NotifyEvent
      L2_2 = NewAccountManager
      L2_2 = L2_2.DLG_ACCOUNT_MANAGER
      L3_2 = {}
      L0_2(L1_2, L2_2, L3_2)
  end
  else
    L0_2 = IsEnableNewAccountSystem
    L0_2 = L0_2()
    if L0_2 then
      L0_2 = OpenAccountManagePanel
      L1_2 = "MinilobbyAccountManage"
      L0_2(L1_2)
    else
      L0_2 = getglobal
      L1_2 = "AccountLoginFrame"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
    end
  end
end

LobbyFrameAccountBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = if_open_ar_factory
  L0_2 = L0_2()
  if not L0_2 then
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 100264
    L1_2, L2_2, L3_2 = L1_2(L2_2)
    L0_2(L1_2, L2_2, L3_2)
    return
  end
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Open
  L2_2 = "ShopARFactory"
  L3_2 = {}
  L3_2.entryType = 1
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = statisticsGameEventNew
  L1_2 = 50010
  L2_2 = 3
  L0_2(L1_2, L2_2)
end

LobbyFrameARFactoryBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2
  L0_2 = t_ad_data
  L0_2 = L0_2.canShow
  L1_2 = 21
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = OnReqWatchAD21ReceiveAwards
    L0_2()
  else
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 4980
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
  end
end

LobbyFrame21ADBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = getglobal
  L1_2 = "LobbyFrame21ADBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = t_ad_data
  L1_2 = L1_2.canShow
  L2_2 = 21
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L2_2 = L0_2
    L1_2 = L0_2.IsShown
    L1_2 = L1_2(L2_2)
    if not L1_2 then
      L2_2 = L0_2
      L1_2 = L0_2.Show
      L1_2(L2_2)
      L1_2 = StatisticsAD
      L2_2 = "show"
      L3_2 = 21
      L1_2(L2_2, L3_2)
      L1_2 = AccountManager
      L1_2 = L1_2.ad_show
      if L1_2 then
        L1_2 = AccountManager
        L2_2 = L1_2
        L1_2 = L1_2.ad_show
        L3_2 = 21
        L1_2(L2_2, L3_2)
      end
    end
  else
    L2_2 = L0_2
    L1_2 = L0_2.Hide
    L1_2(L2_2)
  end
end

LobbyFrame21ADBtnCanShow = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = CanUseNet
  L0_2 = L0_2()
  if not L0_2 then
    return
  end
  L0_2 = getglobal
  L1_2 = "MessageBoxFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  if 0 <= L1_2 then
    L2_2 = GetOneArchiveData
    L3_2 = L1_2
    L2_2 = L2_2(L3_2)
    if L2_2 == nil then
      return
    end
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.getMyWorldList
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.getWorldDesc
    L5_2 = L2_2.index
    L5_2 = L5_2 - 1
    L3_2 = L3_2(L4_2, L5_2)
    L4_2 = AccountManager
    L5_2 = L4_2
    L4_2 = L4_2.checkLoadWorld
    L6_2 = L3_2.worldid
    L4_2 = L4_2(L5_2, L6_2)
    L5_2 = getglobal
    L6_2 = "MessageBoxFrame"
    L5_2 = L5_2(L6_2)
    L6_2 = L3_2.openpushtype
    if 4 <= L6_2 then
      L6_2 = true
      IsNeedReset = L6_2
      L6_2 = MessageBox
      L7_2 = 1
      L8_2 = GetS
      L9_2 = 16
      L8_2, L9_2 = L8_2(L9_2)
      L6_2(L7_2, L8_2, L9_2)
      L7_2 = L5_2
      L6_2 = L5_2.SetClientUserData
      L8_2 = 0
      L9_2 = L1_2
      L6_2(L7_2, L8_2, L9_2)
      L7_2 = L5_2
      L6_2 = L5_2.SetClientString
      L8_2 = "\229\136\160\233\153\164\230\156\170\228\184\139\232\189\189\229\174\140\230\136\144\229\156\176\229\155\190"
      L6_2(L7_2, L8_2)
    else
      L6_2 = true
      IsNeedReset = L6_2
      L6_2 = MessageBox
      L7_2 = 1
      L8_2 = GetS
      L9_2 = 17
      L8_2, L9_2 = L8_2(L9_2)
      L6_2(L7_2, L8_2, L9_2)
      L7_2 = L5_2
      L6_2 = L5_2.SetClientUserData
      L8_2 = 0
      L9_2 = L1_2
      L6_2(L7_2, L8_2, L9_2)
      L7_2 = L5_2
      L6_2 = L5_2.SetClientString
      L8_2 = "\229\136\160\233\153\164\229\156\176\229\155\190"
      L6_2(L7_2, L8_2)
    end
    L6_2 = "ExtremityTipsFrame_Space"
    L7_2 = "_"
    L8_2 = L3_2.worldid
    L6_2 = L6_2 .. L7_2 .. L8_2
    L7_2 = setkv
    L8_2 = L6_2
    L9_2 = nil
    L7_2(L8_2, L9_2)
  end
end

ArchiveDelete_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = GetOneArchiveData
  L1_2 = SelectArchiveIndex
  L0_2 = L0_2(L1_2)
  if L0_2 == nil then
    return
  end
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getWorldDesc
  L3_2 = L0_2.index
  L3_2 = L3_2 - 1
  L1_2 = L1_2(L2_2, L3_2)
  L2_2 = L1_2.openpushtype
  if 4 <= L2_2 then
    L2_2 = ShowGameTips
    L3_2 = GetS
    L4_2 = 15
    L3_2 = L3_2(L4_2)
    L4_2 = 3
    L2_2(L3_2, L4_2)
    return
  end
  L2_2 = AccountManager
  L2_2 = L2_2.setForceOpenWorldType
  if L2_2 then
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.setForceOpenWorldType
    L4_2 = L1_2.worldid
    L5_2 = 4
    L2_2(L3_2, L4_2, L5_2)
  end
  L2_2 = ""
  L3_2 = L1_2.realowneruin
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getUin
  L4_2 = L4_2(L5_2)
  if L3_2 == L4_2 then
    L2_2 = "1"
  else
    L2_2 = "2"
  end
  L3_2 = L2_2
  L4_2 = "1"
  L2_2 = L3_2 .. L4_2
  L3_2 = L2_2
  L4_2 = tostring
  L5_2 = L1_2.worldtype
  L4_2 = L4_2(L5_2)
  L2_2 = L3_2 .. L4_2
  L3_2 = InsertStandReportGameOpenParamArg
  L4_2 = {}
  L4_2.standby1 = L2_2
  L4_2.sceneid = "32"
  L4_2.cardid = "MINI_OLDGAMEOPEN_GAME_1"
  L4_2.compid = "SinglePlayer"
  L3_2(L4_2)
  L3_2 = GetInst
  L4_2 = "ReportGameDataManager"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.NewGameLoadParam
  L5_2 = "32"
  L6_2 = "MINI_OLDGAMEOPEN_GAME_1"
  L7_2 = "SinglePlayer"
  L3_2(L4_2, L5_2, L6_2, L7_2)
  L3_2 = GetInst
  L4_2 = "ReportGameDataManager"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetGameMapOwn
  L5_2 = isMapOwner
  L6_2 = L1_2
  L5_2, L6_2, L7_2 = L5_2(L6_2)
  L3_2(L4_2, L5_2, L6_2, L7_2)
  L3_2 = GetInst
  L4_2 = "ReportGameDataManager"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetGameNetType
  L5_2 = GetInst
  L6_2 = "ReportGameDataManager"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.GetGameNetTypeDefine
  L5_2 = L5_2(L6_2)
  L5_2 = L5_2.singleMode
  L3_2(L4_2, L5_2)
  L3_2 = GetInst
  L4_2 = "ReportGameDataManager"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetGameMapMode
  L5_2 = L1_2.worldtype
  L3_2(L4_2, L5_2)
  L3_2 = RequestEnterWorld
  L4_2 = L1_2.worldid
  L5_2 = false
  
  function L6_2(A0_3)
    local L1_3, L2_3, L3_3, L4_3
    if A0_3 then
      L1_3 = EnterWorld_ExtraSet
      L2_3 = ""
      L3_3 = 1
      L1_3(L2_3, L3_3)
      L1_3 = HideLobby
      L1_3()
      L1_3 = ShowLoadingFrame
      L1_3()
      L1_3 = ns_ma
      L1_3 = L1_3.ma_play_map_set_enter
      L2_3 = {}
      L2_3.where = "single"
      L1_3(L2_3)
      L1_3 = statisticsGameEvent
      L2_3 = 8006
      L3_3 = "%d"
      L4_3 = worldInfo
      L4_3 = L4_3.worldType
      L1_3(L2_3, L3_3, L4_3)
    end
  end
  
  L3_2(L4_2, L5_2, L6_2)
end

ArchiveEditOpen_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = GetOneArchiveData
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2, L2_2, L3_2, L4_2 = L1_2(L2_2)
  L0_2 = L0_2(L1_2, L2_2, L3_2, L4_2)
  if L0_2 == nil then
    return
  end
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getWorldDesc
  L3_2 = L0_2.index
  L3_2 = L3_2 - 1
  L1_2 = L1_2(L2_2, L3_2)
  L2_2 = false
  IsNeedReset = L2_2
  L2_2 = -1
  ShareingMapIndex = L2_2
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.requestAbortOpenWorld
  L4_2 = L1_2.worldid
  L2_2(L3_2, L4_2)
end

ArchiveCancelUpload_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = ns_version
  L0_2 = L0_2.upload_limit
  if L0_2 then
    L0_2 = ns_version
    L0_2 = L0_2.upload_limit
    L0_2 = L0_2.tree_level
    if L0_2 then
      L0_2 = ns_version
      L0_2 = L0_2.upload_limit
      L0_2 = L0_2.tree_level
      if L0_2 == -1 then
        L0_2 = ShowGameTips
        L1_2 = GetS
        L2_2 = 339
        L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L1_2(L2_2)
        L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
        return
      end
    end
  end
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = ns_data
  L0_2 = L0_2.IsGameFunctionProhibited
  L1_2 = "m"
  L2_2 = 10577
  L3_2 = 10578
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  if L0_2 then
    return
  end
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.isMobile
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = CheckHasCrackTools
    L0_2 = L0_2()
    if L0_2 then
      return
    end
  end
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = GetOneArchiveData
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  if L1_2 == nil then
    return
  end
  L2_2 = ArchiveShareAccountCheck
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getMyWorldList
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.getWorldDesc
  L5_2 = L1_2.index
  L5_2 = L5_2 - 1
  L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L3_2(L4_2, L5_2)
  L2_2 = L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  if not L2_2 then
    return
  end
  Translate_ArchiveIndex = L0_2
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getWorldDesc
  L4_2 = L1_2.index
  L4_2 = L4_2 - 1
  L2_2 = L2_2(L3_2, L4_2)
  L3_2 = curShareMapInfo
  L3_2.worldid = 0
  L3_2 = curShareMapInfo
  L3_2.multilangname = ""
  L3_2 = curShareMapInfo
  L3_2.multilangdesc = ""
  if L2_2 then
    L3_2 = curShareMapInfo
    L4_2 = L2_2.worldid
    L3_2.worldid = L4_2
    L3_2 = curShareMapInfo
    L4_2 = L2_2.multilangname
    L3_2.multilangname = L4_2
    L3_2 = curShareMapInfo
    L4_2 = L2_2.multilangdesc
    L3_2.multilangdesc = L4_2
    L3_2 = print
    L4_2 = "ArchiveUpdate:multilangname = "
    L5_2 = curShareMapInfo
    L5_2 = L5_2.multilangname
    L3_2(L4_2, L5_2)
    L3_2 = print
    L4_2 = "ArchiveUpdate:multilangdesc = "
    L5_2 = curShareMapInfo
    L5_2 = L5_2.multilangdesc
    L3_2(L4_2, L5_2)
  end
  L3_2 = print
  L4_2 = "ArchiveShare_OnClick4"
  L3_2(L4_2)
  L3_2 = GetChannelConfig
  L3_2 = L3_2()
  L4_2 = L3_2
  L3_2 = L3_2.getVersionParamInt
  L5_2 = "ShareExsitMod"
  L6_2 = 1
  L3_2 = L3_2(L4_2, L5_2, L6_2)
  if L3_2 ~= 1 and L2_2 ~= nil then
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.isExistMod
    L5_2 = L2_2.worldid
    L3_2 = L3_2(L4_2, L5_2)
    if L3_2 then
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 3809
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
      return
    end
  end
  L3_2 = NewShareArchiveFrame
  if L3_2 then
    L3_2 = 0
    L4_2 = GetOneArchiveData
    L5_2 = L0_2
    L4_2 = L4_2(L5_2)
    if L4_2 then
      L5_2 = AccountManager
      L6_2 = L5_2
      L5_2 = L5_2.getMyWorldList
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.getWorldDesc
      L7_2 = L4_2.index
      L7_2 = L7_2 - 1
      L5_2 = L5_2(L6_2, L7_2)
      L2_2 = L5_2
      if L2_2 then
        L5_2 = L2_2.worldid
        if L5_2 then
          goto lbl_160
          L3_2 = L5_2 or L3_2
        end
      end
      L3_2 = 0
    end
    ::lbl_160::
    L5_2 = {}
    L5_2.archiveIndex = L0_2
    L5_2.shareType = 1
    L5_2.worldId = L3_2
    L6_2 = GetInst
    L7_2 = "UIManager"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Open
    L8_2 = "ShareArchive"
    L9_2 = L5_2
    L6_2(L7_2, L8_2, L9_2)
  else
    L3_2 = getglobal
    L4_2 = "ShareArchiveInfoFrame"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "ShareArchiveInfoFrame"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetClientUserData
    L5_2 = 0
    L6_2 = L0_2
    L3_2(L4_2, L5_2, L6_2)
    L3_2 = getglobal
    L4_2 = "ShareArchiveInfoFrame"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetClientUserData
    L5_2 = 1
    L6_2 = 1
    L3_2(L4_2, L5_2, L6_2)
  end
end

ArchiveShare_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = CanUseNet
  L0_2 = L0_2()
  if not L0_2 then
    return
  end
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.isMobile
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = CheckHasCrackTools
    L0_2 = L0_2()
    if L0_2 then
      return
    end
  end
  L0_2 = getglobal
  L1_2 = "MessageBoxFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getNumWorld
  L2_2 = L2_2(L3_2)
  if L1_2 >= L2_2 then
    return
  end
  L2_2 = GetClientInfo
  L2_2 = L2_2()
  L3_2 = L2_2
  L2_2 = L2_2.getNetworkState
  L2_2 = L2_2(L3_2)
  if L2_2 == 0 then
    L3_2 = ShowGameTips
    L4_2 = GetS
    L5_2 = 18
    L4_2 = L4_2(L5_2)
    L5_2 = 3
    L3_2(L4_2, L5_2)
  elseif L2_2 == 2 then
    if 0 <= L1_2 then
      L3_2 = MessageBox
      L4_2 = 2
      L5_2 = GetS
      L6_2 = 21
      L5_2, L6_2 = L5_2(L6_2)
      L3_2(L4_2, L5_2, L6_2)
      L4_2 = L0_2
      L3_2 = L0_2.SetClientUserData
      L5_2 = 0
      L6_2 = L1_2
      L3_2(L4_2, L5_2, L6_2)
      L4_2 = L0_2
      L3_2 = L0_2.SetClientString
      L5_2 = "\231\187\167\231\187\173\229\136\134\228\186\171"
      L3_2(L4_2, L5_2)
    end
  else
    L3_2 = ContunueShare
    L4_2 = L1_2
    L3_2(L4_2)
  end
end

ArchiveUpload_OnClick = L28_1

function L28_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L2_2 = isEnableNewLobby
  L2_2 = L2_2()
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "lobbyDataManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCurSelectedArchiveData
    L2_2 = L2_2(L3_2)
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.findWorldDesc
    L5_2 = L2_2
    L3_2 = L3_2(L4_2, L5_2)
  else
    L2_2 = GetOneArchiveData
    L3_2 = A0_2
    L2_2 = L2_2(L3_2)
    if L2_2 == nil then
      return
    end
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.getMyWorldList
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.getWorldDesc
    L5_2 = L2_2.index
    L5_2 = L5_2 - 1
    L3_2 = L3_2(L4_2, L5_2)
    L1_2 = L3_2
  end
  L2_2 = ContinueUploadMap
  L3_2 = L1_2.worldid
  L2_2(L3_2)
  ShareingMapIndex = A0_2
end

ContunueShare = L28_1

function L28_1()
  local L0_2, L1_2, L2_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getNumWorld
  L1_2 = L1_2(L2_2)
  if L0_2 >= L1_2 then
    return
  end
  L1_2 = PauseShare
  L2_2 = L0_2
  L1_2(L2_2)
end

ArchiveUploadPause_OnClick = L28_1
L28_1 = nil
VideoWorldDesc = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  if 0 <= L0_2 then
    L1_2 = GetOneArchiveData
    L2_2 = L0_2
    L1_2 = L1_2(L2_2)
    if L1_2 == nil then
      return
    end
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.getMyWorldList
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.getWorldDesc
    L4_2 = L1_2.index
    L4_2 = L4_2 - 1
    L2_2 = L2_2(L3_2, L4_2)
    L3_2 = L2_2.worldtype
    if L3_2 == 9 then
      L3_2 = GetRecordPkgManager
      L3_2 = L3_2()
      L4_2 = L3_2
      L3_2 = L3_2.canRecordVideo
      L3_2 = L3_2(L4_2)
      if L3_2 then
        VideoWorldDesc = L2_2
        L3_2 = GetInst
        L4_2 = "MiniUIManager"
        L3_2 = L3_2(L4_2)
        L4_2 = L3_2
        L3_2 = L3_2.AddPackage
        L5_2 = {}
        L6_2 = "miniui/miniworld/ugc_common"
        L5_2[1] = L6_2
        L3_2(L4_2, L5_2)
        L3_2 = GetInst
        L4_2 = "MiniUIManager"
        L3_2 = L3_2(L4_2)
        L4_2 = L3_2
        L3_2 = L3_2.GetCtrl
        L5_2 = "VideoConversionFrame"
        L3_2 = L3_2(L4_2, L5_2)
        if L3_2 then
          L3_2 = GetInst
          L4_2 = "MiniUIManager"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.GetCtrl
          L5_2 = "VideoConversionFrame"
          L3_2 = L3_2(L4_2, L5_2)
          L5_2 = L3_2
          L4_2 = L3_2.OnShow
          L6_2 = L2_2
          L4_2(L5_2, L6_2)
        else
          L3_2 = GetInst
          L4_2 = "MiniUIManager"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.OpenUI
          L5_2 = "VideoConversionFrame"
          L6_2 = "miniui/miniworld/ugc_replayTheaterFrame"
          L7_2 = "VideoConversionFrameAutoGen"
          L3_2(L4_2, L5_2, L6_2, L7_2)
          L3_2 = GetInst
          L4_2 = "MiniUIManager"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.GetCtrl
          L5_2 = "VideoConversionFrame"
          L3_2 = L3_2(L4_2, L5_2)
          L5_2 = L3_2
          L4_2 = L3_2.OnShow
          L6_2 = L2_2
          L4_2(L5_2, L6_2)
        end
    end
    else
      L3_2 = L2_2.openpushtype
      if L3_2 ~= 1 then
        L3_2 = L2_2.openpushtype
        if L3_2 ~= 2 then
          goto lbl_95
        end
      end
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 3697
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
      do return end
      ::lbl_95::
      L3_2 = L2_2.openpushtype
      if L3_2 == 3 then
        L3_2 = DownLoadWorld
        L4_2 = L2_2
        L5_2 = L0_2
        L3_2(L4_2, L5_2)
        return
      end
      L3_2 = L2_2.worldid
      L4_2 = ShowWorldBackupFrame
      L5_2 = L3_2
      L4_2(L5_2)
    end
  end
end

ArchiveBackup_OnClick = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

FunctionTipsFrameCloseBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "VideoConversionFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

VideoConversionFrameRefuseBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = GetRecordPkgManager
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.getRecordLen
  L2_2 = VideoWorldDesc
  L2_2 = L2_2.worldid
  L0_2 = L0_2(L1_2, L2_2)
  L0_2 = L0_2 / 1000
  L1_2 = GetRecordPkgManager
  L1_2 = L1_2()
  L2_2 = L1_2
  L1_2 = L1_2.getLeftSize
  L1_2 = L1_2(L2_2)
  if 0 < L1_2 then
    L1_2 = GetRecordPkgManager
    L1_2 = L1_2()
    L2_2 = L1_2
    L1_2 = L1_2.getLeftSize
    L1_2 = L1_2(L2_2)
    L2_2 = 200 + L0_2
    if L1_2 < L2_2 then
      L1_2 = MessageBox
      L2_2 = 4
      L3_2 = GetS
      L4_2 = 7505
      L3_2 = L3_2(L4_2)
      
      function L4_2(A0_3)
        local L1_3
      end
      
      L1_2(L2_2, L3_2, L4_2)
  end
  else
    L1_2 = GetRecordPkgManager
    L1_2 = L1_2()
    L2_2 = L1_2
    L1_2 = L1_2.isNewRecordVedioExist
    L3_2 = VideoWorldDesc
    L3_2 = L3_2.worldid
    L1_2 = L1_2(L2_2, L3_2)
    if not L1_2 then
      L1_2 = RequestEnterWorld
      L2_2 = VideoWorldDesc
      L2_2 = L2_2.worldid
      L3_2 = false
      
      function L4_2(A0_3)
        local L1_3, L2_3, L3_3
        if A0_3 then
          L1_3 = GetRecordPkgManager
          L1_3 = L1_3()
          L2_3 = L1_3
          L1_3 = L1_3.setEdit
          L3_3 = false
          L1_3(L2_3, L3_3)
          L1_3 = HideLobby
          L1_3()
          L1_3 = GetRecordPkgManager
          L1_3 = L1_3()
          L2_3 = L1_3
          L1_3 = L1_3.startRecordVedio
          L3_3 = VideoWorldDesc
          L3_3 = L3_3.worldid
          L1_3(L2_3, L3_3)
          L1_3 = getglobal
          L2_3 = "LoadingFrame"
          L1_3 = L1_3(L2_3)
          L2_3 = L1_3
          L1_3 = L1_3.SetFrameStrataInt
          L3_3 = 5
          L1_3(L2_3, L3_3)
        end
      end
      
      L1_2(L2_2, L3_2, L4_2)
    else
      L1_2 = ShowGameTips
      L2_2 = GetS
      L3_2 = 7589
      L2_2 = L2_2(L3_2)
      L3_2 = 3
      L1_2(L2_2, L3_2)
    end
  end
  L1_2 = getglobal
  L2_2 = "VideoConversionFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Hide
  L1_2(L2_2)
end

VideoConversionFrameAgreeBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = GetRecordPkgManager
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.getRecordLen
  L2_2 = VideoWorldDesc
  L2_2 = L2_2.worldid
  L0_2 = L0_2(L1_2, L2_2)
  L0_2 = L0_2 / 1000
  L1_2 = getglobal
  L2_2 = "VideoConversionFrameContentText"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = GetS
  L4_2 = 7584
  L5_2 = VideoWorldDesc
  L5_2 = L5_2.worldname
  L6_2 = string
  L6_2 = L6_2.format
  L7_2 = "%d"
  L8_2 = L0_2
  L6_2 = L6_2(L7_2, L8_2)
  L7_2 = "M"
  L6_2 = L6_2 .. L7_2
  L7_2 = formatTime
  L8_2 = L0_2
  L7_2 = L7_2(L8_2)
  L8_2 = GetRecordPkgManager
  L8_2 = L8_2()
  L9_2 = L8_2
  L8_2 = L8_2.getVedioPath
  L8_2, L9_2 = L8_2(L9_2)
  L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L1_2 = getglobal
  L2_2 = "ArchiveBox"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.setDealMsg
  L3_2 = false
  L1_2(L2_2, L3_2)
end

VideoConversionFrame_OnShow = L28_1

function L28_1()
  local L0_2, L1_2, L2_2
  L0_2 = getglobal
  L1_2 = "ArchiveBox"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.setDealMsg
  L2_2 = true
  L0_2(L1_2, L2_2)
end

VideoConversionFrame_OnHide = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.setNoviceGuideState
  L2_2 = "guidematmod"
  L3_2 = true
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFrameEditMaterialBtnGuide"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.findWorldDesc
  L2_2 = ArchiveWorldDescWorldId
  L0_2 = L0_2(L1_2, L2_2)
  ArchiveWorldDesc = L0_2
  L0_2 = ArchiveWorldDesc
  if L0_2 then
    L0_2 = MapMaterialFrame_BeginEdit
    L1_2 = ArchiveWorldDesc
    L1_2 = L1_2.worldid
    L0_2(L1_2)
    L0_2 = HideMapDetailInfo
    L0_2()
  end
end

ArchiveInfoFrameEditMaterialBtn_OnClick = L28_1

function L28_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.findWorldDesc
  L4_2 = ArchiveWorldDescWorldId
  L2_2 = L2_2(L3_2, L4_2)
  ArchiveWorldDesc = L2_2
  L2_2 = ArchiveWorldDesc
  if L2_2 then
    L2_2 = ArchiveWorldDesc
    L1_2 = A0_2 or L1_2
    if not A0_2 then
      L1_2 = L2_2.worldid
    end
  else
    L2_2 = CurWorld
    if L2_2 then
      L2_2 = CurWorld
      L2_2 = L2_2.getOWID
      if L2_2 then
        L2_2 = CurWorld
        L3_2 = L2_2
        L2_2 = L2_2.getOWID
        L2_2 = L2_2(L3_2)
        L1_2 = L2_2
      end
    end
  end
  if L1_2 then
    L2_2 = Log
    L3_2 = "EditMod "
    L4_2 = L1_2
    L3_2 = L3_2 .. L4_2
    L2_2(L3_2)
    L2_2 = ModEditorMgr
    L3_2 = L2_2
    L2_2 = L2_2.ensureMapHasDefualtMod
    L4_2 = L1_2
    L2_2 = L2_2(L3_2, L4_2)
    if L2_2 then
      L2_2 = ClientCurGame
      if L2_2 then
        L2_2 = ClientCurGame
        L3_2 = L2_2
        L2_2 = L2_2.isInGame
        L2_2 = L2_2(L3_2)
        if L2_2 then
          goto lbl_52
        end
      end
      L2_2 = ModMgr
      L3_2 = L2_2
      L2_2 = L2_2.loadWorldMods
      L4_2 = L1_2
      L2_2 = L2_2(L3_2, L4_2)
      ::lbl_52::
      if L2_2 then
        L2_2 = Log
        L3_2 = "loadWorldMods ok"
        L2_2(L3_2)
        L2_2 = ClearSelectedMods
        L2_2()
        L2_2 = 1
        L3_2 = ModMgr
        L4_2 = L3_2
        L3_2 = L3_2.getMapModCount
        L3_2 = L3_2(L4_2)
        L4_2 = 1
        for L5_2 = L2_2, L3_2, L4_2 do
          L6_2 = ModMgr
          L7_2 = L6_2
          L6_2 = L6_2.getMapModDescByIndex
          L8_2 = L5_2 - 1
          L6_2 = L6_2(L7_2, L8_2)
          L7_2 = table
          L7_2 = L7_2.insert
          L8_2 = MapLoadedMods
          L9_2 = L6_2.uuid
          L7_2(L8_2, L9_2)
        end
        L2_2 = ModMgr
        L3_2 = L2_2
        L2_2 = L2_2.getMapDefaultModUUID
        L2_2 = L2_2(L3_2)
        L3_2 = Log
        L4_2 = "uuid = "
        L5_2 = L2_2
        L4_2 = L4_2 .. L5_2
        L3_2(L4_2)
        L3_2 = HideMapDetailInfo
        L3_2()
        L3_2 = {}
        L3_2.editmode = 4
        L3_2.uuid = L2_2
        L3_2.isMapMod = true
        L3_2.owid = L1_2
        L3_2.isnew = true
        L3_2.enterType = 2
        L3_2.userdata = L1_2
        L4_2 = OnEditModFinish
        L3_2.callback = L4_2
        L4_2 = ModsLib_Open
        L5_2 = L3_2
        L4_2(L5_2)
      end
    end
  end
end

ArchiveInfoFrameEditModBtn_OnClick = L28_1

function L28_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L1_2 = SelectArchiveIndex
  if L1_2 ~= -1 then
    L1_2 = GetOneArchiveData
    L2_2 = SelectArchiveIndex
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L2_2 = AccountManager
      L3_2 = L2_2
      L2_2 = L2_2.getMyWorldList
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.getWorldDesc
      L4_2 = L1_2.index
      L4_2 = L4_2 - 1
      L2_2 = L2_2(L3_2, L4_2)
      ArchiveWorldDesc = L2_2
      L2_2 = ArchiveWorldDesc
      L2_2 = L2_2.worldid
      ArchiveWorldDescWorldId = L2_2
    end
  end
  L1_2 = ArchiveWorldDesc
  if L1_2 then
    L1_2 = AccountManager
    L2_2 = L1_2
    L1_2 = L1_2.getWorldSupportLang
    L3_2 = ArchiveWorldDesc
    L3_2 = L3_2.worldid
    L1_2 = L1_2(L2_2, L3_2)
    L2_2 = 0
    L3_2 = 15
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      L6_2 = LuaInterface
      L7_2 = L6_2
      L6_2 = L6_2.band
      L8_2 = L1_2
      L9_2 = math
      L9_2 = L9_2.pow
      L10_2 = 2
      L11_2 = L5_2
      L9_2, L10_2, L11_2 = L9_2(L10_2, L11_2)
      L6_2 = L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
      L7_2 = get_game_lang
      L7_2 = L7_2()
      if L5_2 ~= L7_2 then
        L7_2 = math
        L7_2 = L7_2.pow
        L8_2 = 2
        L9_2 = L5_2
        L7_2 = L7_2(L8_2, L9_2)
        if L6_2 == L7_2 then
          L7_2 = getglobal
          L8_2 = "MultiLangSelectFrameL"
          L9_2 = L5_2 + 1
          L10_2 = "TickIcon"
          L8_2 = L8_2 .. L9_2 .. L10_2
          L7_2 = L7_2(L8_2)
          L8_2 = L7_2
          L7_2 = L7_2.Show
          L7_2(L8_2)
        else
          L7_2 = getglobal
          L8_2 = "MultiLangSelectFrameL"
          L9_2 = L5_2 + 1
          L10_2 = "TickIcon"
          L8_2 = L8_2 .. L9_2 .. L10_2
          L7_2 = L7_2(L8_2)
          L8_2 = L7_2
          L7_2 = L7_2.Hide
          L7_2(L8_2)
        end
      end
    end
  end
  L1_2 = 0
  L2_2 = 0
  L3_2 = 15
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = math
    L6_2 = L6_2.pow
    L7_2 = 2
    L8_2 = L5_2
    L6_2 = L6_2(L7_2, L8_2)
    L1_2 = L1_2 + L6_2
  end
  L2_2 = math
  L2_2 = L2_2.pow
  L3_2 = 2
  L4_2 = 8
  L2_2 = L2_2(L3_2, L4_2)
  L1_2 = L1_2 - L2_2
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.translate_supportlang
  if L2_2 == L1_2 then
    L2_2 = getglobal
    L3_2 = "MultiLangSelectFrameAllBtnTickIcon"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Show
    L2_2(L3_2)
  else
    L2_2 = getglobal
    L3_2 = "MultiLangSelectFrameAllBtnTickIcon"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Hide
    L2_2(L3_2)
  end
  L2_2 = getglobal
  L3_2 = "MultiLangSelectFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Show
  L2_2(L3_2)
end

ArchiveInfoFrameMultiLangBtn_OnClick = L28_1

function L28_1(...)
  local L1_2, L2_2
  L1_2 = getglobal
  L2_2 = "SelectMapLangFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Show
  L1_2(L2_2)
end

ArchiveInfoFrameLangSelectBtn_OnClick = L28_1

function L28_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2
  L2_2 = Log
  L3_2 = "OnEditModFinish"
  L2_2(L3_2)
  L2_2 = ClientCurGame
  L3_2 = L2_2
  L2_2 = L2_2.isInGame
  L2_2 = L2_2(L3_2)
  if not L2_2 then
    L2_2 = ModMgr
    L3_2 = L2_2
    L2_2 = L2_2.unLoadCurMods
    L4_2 = A1_2
    L2_2(L3_2, L4_2)
  end
end

OnEditModFinish = L28_1

function L28_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  L1_2 = GetOneArchiveData
  L2_2 = A0_2
  L1_2 = L1_2(L2_2)
  if L1_2 == nil then
    return
  end
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getWorldDesc
  L4_2 = L1_2.index
  L4_2 = L4_2 - 1
  L2_2 = L2_2(L3_2, L4_2)
  L3_2 = PauseUploadMap
  L4_2 = L2_2.worldid
  L3_2(L4_2)
  L3_2 = -1
  ShareingMapIndex = L3_2
end

PauseShare = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getNumWorld
  L1_2 = L1_2(L2_2)
  if L0_2 >= L1_2 then
    return
  end
  L1_2 = MessageBox
  L2_2 = 5
  L3_2 = GetS
  L4_2 = 776
  L3_2, L4_2 = L3_2(L4_2)
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = getglobal
  L2_2 = "MessageBoxFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetClientUserData
  L3_2 = 0
  L4_2 = L0_2
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = getglobal
  L2_2 = "MessageBoxFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetClientString
  L3_2 = "\229\143\150\230\182\136\229\136\134\228\186\171"
  L1_2(L2_2, L3_2)
end

ArchiveCancel_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = GetOneArchiveData
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  if L1_2 == nil then
    return
  end
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getWorldDesc
  L4_2 = L1_2.index
  L4_2 = L4_2 - 1
  L2_2 = L2_2(L3_2, L4_2)
  if not L2_2 then
    return
  end
  L3_2 = get_game_env
  L3_2 = L3_2()
  if L3_2 < 10 then
    L4_2 = L2_2.open
    if L4_2 == 1 then
      L4_2 = L2_2.OpenSvr
      if L4_2 == 9 then
        L4_2 = ShowGameTips
        L5_2 = GetS
        L6_2 = 10655
        L5_2 = L5_2(L6_2)
        L6_2 = 3
        L4_2(L5_2, L6_2)
        return
      end
    end
  end
  L4_2 = delegate
  
  function L5_2()
    local L0_3, L1_3, L2_3, L3_3, L4_3
    L0_3 = worldDesc
    L0_3 = L0_3.fromowid
    if L0_3 == 0 then
      L1_3 = worldDesc
      L0_3 = L1_3.worldid
    end
    L1_3 = BreakLawMapControl
    L2_3 = L1_3
    L1_3 = L1_3.VerifyMapID
    L3_3 = L0_3
    L1_3 = L1_3(L2_3, L3_3)
    if L1_3 == 1 then
      L2_3 = true
      return L2_3
    end
    L2_3 = MapAppealStatus
    L3_3 = L0_3
    L2_3 = L2_3(L3_3)
    if L2_3 == 0 then
      L3_3 = true
      return L3_3
    end
    L3_3 = get_game_env
    L3_3 = L3_3()
    if L3_3 < 10 then
      L4_3 = worldDesc
      L4_3 = L4_3.open
      if L4_3 == 1 then
        L4_3 = worldDesc
        L4_3 = L4_3.OpenSvr
        if L4_3 == 0 then
          L4_3 = true
          return L4_3
        end
      end
    end
    L4_3 = false
    return L4_3
  end
  
  L4_2 = L4_2(L5_2)
  if L4_2 then
    L5_2 = print
    L6_2 = "=====do uncheck operator======="
    L5_2(L6_2)
    L5_2 = AccountManager
    L6_2 = L5_2
    L5_2 = L5_2.getMyWorldList
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.getNumWorld
    L5_2 = L5_2(L6_2)
    if L0_2 >= L5_2 then
      return
    end
    L5_2 = MessageBox
    L6_2 = 5
    L7_2 = GetS
    L8_2 = 10654
    L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2 = L7_2(L8_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2)
    L5_2 = getglobal
    L6_2 = "MessageBoxFrame"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetClientUserData
    L7_2 = 0
    L8_2 = L0_2
    L5_2(L6_2, L7_2, L8_2)
    L5_2 = getglobal
    L6_2 = "MessageBoxFrame"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetClientString
    L7_2 = "\230\146\164\233\148\128\229\174\161\230\160\184"
    L5_2(L6_2, L7_2)
    return
  end
  L5_2 = ns_data
  L5_2 = L5_2.IsGameFunctionProhibited
  L6_2 = "m"
  L7_2 = 10577
  L8_2 = 10578
  L5_2 = L5_2(L6_2, L7_2, L8_2)
  if L5_2 then
    return
  end
  L5_2 = ArchiveShareAccountCheck
  L6_2 = L2_2
  L5_2 = L5_2(L6_2)
  if not L5_2 then
    return
  end
  Translate_ArchiveIndex = L0_2
  L5_2 = print
  L6_2 = "worlddesclang"
  L7_2 = L2_2.worldid
  L5_2(L6_2, L7_2)
  L5_2 = GetChannelConfig
  L5_2 = L5_2()
  L6_2 = L5_2
  L5_2 = L5_2.getVersionParamInt
  L7_2 = "ShareExsitMod"
  L8_2 = 1
  L5_2 = L5_2(L6_2, L7_2, L8_2)
  if L5_2 ~= 1 and L2_2 ~= nil then
    L5_2 = AccountManager
    L6_2 = L5_2
    L5_2 = L5_2.isExistMod
    L7_2 = L2_2.worldid
    L5_2 = L5_2(L6_2, L7_2)
    if L5_2 then
      L5_2 = ShowGameTips
      L6_2 = GetS
      L7_2 = 3809
      L6_2 = L6_2(L7_2)
      L7_2 = 3
      L5_2(L6_2, L7_2)
      return
    end
  end
  L5_2 = L2_2.fromowid
  if L5_2 == 0 then
    L5_2 = L2_2.worldid
  end
  L6_2 = BreakLawMapControl
  L7_2 = L6_2
  L6_2 = L6_2.VerifyMapID
  L8_2 = L5_2
  L6_2 = L6_2(L7_2, L8_2)
  if L6_2 == 1 then
    L7_2 = ShowGameTips
    L8_2 = GetS
    L9_2 = 25810
    L8_2 = L8_2(L9_2)
    L9_2 = 3
    L7_2(L8_2, L9_2)
    return
  elseif L6_2 == 2 then
    L7_2 = ShowGameTips
    L8_2 = GetS
    L9_2 = 3634
    L8_2 = L8_2(L9_2)
    L9_2 = 3
    L7_2(L8_2, L9_2)
    return
  end
  L7_2 = MapAppealStatus
  L8_2 = L5_2
  L7_2 = L7_2(L8_2)
  if L7_2 == 2 then
    L8_2 = ShowGameTips
    L9_2 = GetS
    L10_2 = 25814
    L9_2 = L9_2(L10_2)
    L10_2 = 3
    L8_2(L9_2, L10_2)
    return
  end
  L8_2 = curShareMapInfo
  L8_2.worldid = 0
  L8_2 = curShareMapInfo
  L8_2.multilangname = ""
  L8_2 = curShareMapInfo
  L8_2.multilangdesc = ""
  if L2_2 then
    L8_2 = curShareMapInfo
    L9_2 = L2_2.worldid
    L8_2.worldid = L9_2
    L8_2 = curShareMapInfo
    L9_2 = L2_2.multilangname
    L8_2.multilangname = L9_2
    L8_2 = curShareMapInfo
    L9_2 = L2_2.multilangdesc
    L8_2.multilangdesc = L9_2
    L8_2 = print
    L9_2 = "ArchiveUpdate:multilangname = "
    L10_2 = curShareMapInfo
    L10_2 = L10_2.multilangname
    L8_2(L9_2, L10_2)
    L8_2 = print
    L9_2 = "ArchiveUpdate:multilangdesc = "
    L10_2 = curShareMapInfo
    L10_2 = L10_2.multilangdesc
    L8_2(L9_2, L10_2)
  end
  L8_2 = NewShareArchiveFrame
  if L8_2 then
    L8_2 = 0
    L9_2 = GetOneArchiveData
    L10_2 = L0_2
    L9_2 = L9_2(L10_2)
    if L9_2 then
      L10_2 = AccountManager
      L11_2 = L10_2
      L10_2 = L10_2.getMyWorldList
      L10_2 = L10_2(L11_2)
      L11_2 = L10_2
      L10_2 = L10_2.getWorldDesc
      L12_2 = L9_2.index
      L12_2 = L12_2 - 1
      L10_2 = L10_2(L11_2, L12_2)
      L2_2 = L10_2
      if L2_2 then
        L10_2 = L2_2.worldid
        if L10_2 then
          goto lbl_220
          L8_2 = L10_2 or L8_2
        end
      end
      L8_2 = 0
    end
    ::lbl_220::
    L10_2 = {}
    L10_2.archiveIndex = L0_2
    L10_2.shareType = 2
    L10_2.worldId = L8_2
    L11_2 = GetInst
    L12_2 = "UIManager"
    L11_2 = L11_2(L12_2)
    L12_2 = L11_2
    L11_2 = L11_2.Open
    L13_2 = "ShareArchive"
    L14_2 = L10_2
    L11_2(L12_2, L13_2, L14_2)
  else
    L8_2 = getglobal
    L9_2 = "ShareArchiveInfoFrame"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.SetClientUserData
    L10_2 = 0
    L11_2 = L0_2
    L8_2(L9_2, L10_2, L11_2)
    L8_2 = getglobal
    L9_2 = "ShareArchiveInfoFrame"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.SetClientUserData
    L10_2 = 1
    L11_2 = 2
    L8_2(L9_2, L10_2, L11_2)
    L8_2 = getglobal
    L9_2 = "ShareArchiveInfoFrame"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.Show
    L8_2(L9_2)
  end
end

ArchiveUpdate_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = RealNameFunc
  if L0_2 then
    L0_2 = RealNameFunc
    L0_2 = L0_2.isShowIdentityNameAuth
    if L0_2 then
      L0_2 = RealNameFunc
      L1_2 = L0_2
      L0_2 = L0_2.isShowIdentityNameAuth
      L2_2 = 8
      L0_2 = L0_2(L1_2, L2_2)
    end
  end
  if L0_2 then
    L1_2 = ShowIdentityNameAuthFrame
    L2_2 = nil
    L3_2 = nil
    L4_2 = nil
    L5_2 = nil
    L6_2 = nil
    L7_2 = L0_2
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2)
  else
    L1_2 = ShowIdentityNameAuthFrame
    L1_2()
  end
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Hide
  L1_2(L2_2)
end

ArchiveAutonymCheck_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.isFreeze
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 762
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
    return
  end
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = GetOneArchiveData
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  if L1_2 == nil then
    return
  end
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getWorldDesc
  L4_2 = L1_2.index
  L4_2 = L4_2 - 1
  L2_2 = L2_2(L3_2, L4_2)
  L3_2 = BuddyManager
  L4_2 = L3_2
  L3_2 = L3_2.requestBuddyWatch
  L5_2 = L2_2.realowneruin
  L3_2 = L3_2(L4_2, L5_2)
  if L3_2 then
    L3_2 = L2_2.realowneruin
    SearchWatchUin = L3_2
  end
end

ArchiveAuthor_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "MessageBoxFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  L2_2 = GetOneArchiveData
  L3_2 = L1_2
  L2_2 = L2_2(L3_2)
  if L2_2 == nil then
    return
  end
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getMyWorldList
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.getWorldDesc
  L5_2 = L2_2.index
  L5_2 = L5_2 - 1
  L3_2 = L3_2(L4_2, L5_2)
  L4_2 = DownLoadWorld
  L5_2 = L3_2
  L6_2 = L1_2
  L4_2(L5_2, L6_2)
end

ArchiveLoad_OnClick = L28_1

function L28_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L2_2 = math
  L2_2 = L2_2.floor
  L3_2 = GetClientInfo
  L3_2 = L3_2()
  L4_2 = L3_2
  L3_2 = L3_2.clientVersion
  L3_2 = L3_2(L4_2)
  L3_2 = L3_2 / 256
  L2_2 = L2_2(L3_2)
  L3_2 = math
  L3_2 = L3_2.floor
  L4_2 = GetClientInfo
  L4_2 = L4_2()
  L5_2 = L4_2
  L4_2 = L4_2.clientVersionFromStr
  L6_2 = A0_2.ownerCltVer
  L4_2 = L4_2(L5_2, L6_2)
  L4_2 = L4_2 / 256
  L3_2 = L3_2(L4_2)
  if L2_2 < L3_2 then
    L2_2 = GetClientInfo
    L2_2 = L2_2()
    L3_2 = L2_2
    L2_2 = L2_2.clientVersion
    L2_2 = L2_2(L3_2)
    L3_2 = GetClientInfo
    L3_2 = L3_2()
    L4_2 = L3_2
    L3_2 = L3_2.clientVersionToStr
    L5_2 = L2_2
    L3_2 = L3_2(L4_2, L5_2)
    L4_2 = print
    L5_2 = "\229\189\147\229\137\141\229\174\162\230\136\183\231\171\175\231\137\136\230\156\172\229\176\143\228\186\142\229\190\133\228\184\139\232\189\189\229\156\176\229\155\190\231\137\136\230\156\1721 clientVerStr="
    L6_2 = L3_2
    L7_2 = ",mapVerStr="
    L8_2 = A0_2.ownerCltVer
    L4_2(L5_2, L6_2, L7_2, L8_2)
    L4_2 = ShowGameTips
    L5_2 = GetS
    L6_2 = 426
    L5_2 = L5_2(L6_2)
    L6_2 = 3
    L4_2(L5_2, L6_2)
    return
  end
  L2_2 = getglobal
  L3_2 = "MessageBoxFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = isEnableNewLobby
  if L3_2 then
    L3_2 = isEnableNewLobby
    L3_2 = L3_2()
    if L3_2 then
      L3_2 = GetClientInfo
      L3_2 = L3_2()
      L4_2 = L3_2
      L3_2 = L3_2.getNetworkState
      L3_2 = L3_2(L4_2)
      if L3_2 == 0 then
        L4_2 = ShowGameTips
        L5_2 = GetS
        L6_2 = 19
        L5_2 = L5_2(L6_2)
        L6_2 = 3
        L4_2(L5_2, L6_2)
      elseif L3_2 == 2 then
        L4_2 = MessageBox
        L5_2 = 11
        L6_2 = GetS
        L7_2 = 21
        L6_2, L7_2, L8_2 = L6_2(L7_2)
        L4_2(L5_2, L6_2, L7_2, L8_2)
        L5_2 = L2_2
        L4_2 = L2_2.SetClientUserDataLL
        L6_2 = 0
        L7_2 = A0_2.worldid
        L4_2(L5_2, L6_2, L7_2)
        L5_2 = L2_2
        L4_2 = L2_2.SetClientString
        L6_2 = "\230\129\162\229\164\141\228\184\139\232\189\189\229\156\176\229\155\190\231\189\145\231\187\156\230\143\144\231\164\186"
        L4_2(L5_2, L6_2)
      else
        L4_2 = A0_2.openpushtype
        if L4_2 == 3 then
          L4_2 = GetS
          L5_2 = 160
          L4_2 = L4_2(L5_2)
          L5_2 = MessageBox
          L6_2 = 5
          L7_2 = L4_2
          L5_2(L6_2, L7_2)
          L6_2 = L2_2
          L5_2 = L2_2.SetClientUserDataLL
          L7_2 = 0
          L8_2 = A0_2.worldid
          L5_2(L6_2, L7_2, L8_2)
          L6_2 = L2_2
          L5_2 = L2_2.SetClientString
          L7_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190"
          L5_2(L6_2, L7_2)
        else
          L4_2 = AccountManager
          L5_2 = L4_2
          L4_2 = L4_2.continueDownloadWorld
          L6_2 = A0_2.worldid
          L4_2(L5_2, L6_2)
          L4_2 = false
          IsNeedReset = L4_2
        end
      end
  end
  else
    L3_2 = GetClientInfo
    L3_2 = L3_2()
    L4_2 = L3_2
    L3_2 = L3_2.getNetworkState
    L3_2 = L3_2(L4_2)
    if L3_2 == 0 then
      L4_2 = ShowGameTips
      L5_2 = GetS
      L6_2 = 19
      L5_2 = L5_2(L6_2)
      L6_2 = 3
      L4_2(L5_2, L6_2)
    elseif L3_2 == 2 then
      if 0 <= A1_2 then
        L4_2 = MessageBox
        L5_2 = 11
        L6_2 = GetS
        L7_2 = 21
        L6_2, L7_2, L8_2 = L6_2(L7_2)
        L4_2(L5_2, L6_2, L7_2, L8_2)
        L5_2 = L2_2
        L4_2 = L2_2.SetClientUserDataLL
        L6_2 = 0
        L7_2 = A0_2.worldid
        L4_2(L5_2, L6_2, L7_2)
        L5_2 = L2_2
        L4_2 = L2_2.SetClientString
        L6_2 = "\230\129\162\229\164\141\228\184\139\232\189\189\229\156\176\229\155\190\231\189\145\231\187\156\230\143\144\231\164\186"
        L4_2(L5_2, L6_2)
      end
    else
      L4_2 = A0_2.openpushtype
      if L4_2 == 3 then
        L4_2 = GetS
        L5_2 = 160
        L4_2 = L4_2(L5_2)
        L5_2 = MessageBox
        L6_2 = 5
        L7_2 = L4_2
        L5_2(L6_2, L7_2)
        L6_2 = L2_2
        L5_2 = L2_2.SetClientUserData
        L7_2 = 0
        L8_2 = A1_2
        L5_2(L6_2, L7_2, L8_2)
        L6_2 = L2_2
        L5_2 = L2_2.SetClientUserDataLL
        L7_2 = 0
        L8_2 = A0_2.worldid
        L5_2(L6_2, L7_2, L8_2)
        L6_2 = L2_2
        L5_2 = L2_2.SetClientString
        L7_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190"
        L5_2(L6_2, L7_2)
      else
        L4_2 = AccountManager
        L5_2 = L4_2
        L4_2 = L4_2.continueDownloadWorld
        L6_2 = A0_2.worldid
        L4_2(L5_2, L6_2)
        L4_2 = false
        IsNeedReset = L4_2
      end
    end
  end
end

DownLoadWorld = L28_1

function L28_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = GetOneArchiveData
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  if L1_2 == nil then
    return
  end
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getWorldDesc
  L4_2 = L1_2.index
  L4_2 = L4_2 - 1
  L2_2 = L2_2(L3_2, L4_2)
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.pauseDownloadWorld
  L5_2 = L2_2.worldid
  L3_2(L4_2, L5_2)
  L3_2 = false
  IsNeedReset = L3_2
end

ArchiveLoadPause_OnClick = L28_1

function L28_1()
  local L0_2, L1_2, L2_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Open
  L2_2 = "ArchiveHelp"
  L0_2(L1_2, L2_2)
end

LobbyFrameArchiveFrameHelpBtn_OnClick = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = UpdateArchive
  L0_2()
  L0_2 = SetDefaultArchiveBtn
  L0_2()
end

LobbyFrameArchiveFrame_OnShow = L28_1

function L28_1()
  local L0_2, L1_2
  L0_2 = IsMapDetailInfoShown
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = HideMapDetailInfo
    L0_2()
  end
end

LobbyFrameArchiveFrame_OnHide = L28_1
L28_1 = {}
L28_1.DelNoviceMap = false
L28_1.GoToGame = false
L28_1.GoToNoviceTheme = false
L28_1.GoToGameWorldName = ""
L29_1 = {}
L28_1.t_RestarExtremity = L29_1
L28_1.OpenRoom = false
L29_1 = {}
L28_1.OpenRoomEx = L29_1
L28_1.LoginRoomServer = false
L29_1 = {}
L28_1.LoginRoomServerEx = L29_1
L28_1.EnterMainMenuBy = "standalone"
L28_1.ReopenRoomInfo = nil
L28_1.ReLoadGame = nil
L29_1 = nil
L28_1.CreateTempMapInGameOwid = L29_1
L29_1 = "ReOpenShopSkinDisplay"
L30_1 = nil
L28_1[L29_1] = L30_1
L29_1 = "OpenCloudRoomID"
L30_1 = 0
L28_1[L29_1] = L30_1
L29_1 = "openAllCloudRoom"
L30_1 = false
L28_1[L29_1] = L30_1
L29_1 = "openAllCloudRoomCall"

function L30_1()
  local L0_2, L1_2
end

L28_1[L29_1] = L30_1
EnterMainMenuInfo = L28_1
L28_1 = true

function L29_1(A0_2)
  local L1_2
  FirstEnterMainMenuStage = A0_2
end

SetFirstEnterMainMenuStage = L29_1

function L29_1()
  local L0_2, L1_2
  L0_2 = FirstEnterMainMenuStage
  return L0_2
end

GetFirstEnterMainMenuStage = L29_1

function L29_1()
  local L0_2, L1_2
  L0_2 = MainMenuStage_Enter
  L0_2()
end

MainMenuGame_Enter = L29_1

function L29_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L0_2 = GetFirstEnterMainMenuStage
  L0_2 = L0_2()
  L1_2 = Log
  L2_2 = "call MainMenuStage_Enter"
  L1_2(L2_2)
  L1_2 = false
  IsCustomGameEnd = L1_2
  L1_2 = true
  FLAG_FOR_BATTLE_PASS_BATTLE_REPORT = L1_2
  L1_2 = getglobal
  L2_2 = "GongNengFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Hide
  L1_2(L2_2)
  L1_2 = GetFromSocialMapFlag
  L1_2 = L1_2()
  if not L1_2 then
    L1_2 = gb_HideLoadingFrame
    L1_2()
  end
  L1_2 = GetInst
  L2_2 = "UIManager"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Close
  L3_2 = "ToolModeFrame"
  L1_2(L2_2, L3_2)
  L1_2 = GetInst
  L2_2 = "ExternalRecommendMgr"
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = GetInst
    L2_2 = "ExternalRecommendMgr"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.ClearCurZBInfo
    L1_2(L2_2)
  end
  L1_2 = EnterMainMenuInfo
  L1_2 = L1_2.DelNoviceMap
  if L1_2 then
    L1_2 = EnterMainMenuInfo
    L1_2.DelNoviceMap = false
    L1_2 = GetIndexForWorldId
    L2_2 = NewbieWorldId
    L1_2 = L1_2(L2_2)
    L1_2 = L1_2 - 1
    DeleteMapIndex = L1_2
    L1_2 = 0
    DeleteMapFormWid = L1_2
    L1_2 = DeleteMapIndex
    if 0 <= L1_2 then
      L1_2 = AccountManager
      L2_2 = L1_2
      L1_2 = L1_2.requestDeleteWorld
      L3_2 = NewbieWorldId
      L1_2 = L1_2(L2_2, L3_2)
      if L1_2 then
      end
    end
  end
  L1_2 = {}
  L2_2 = EnterMainMenuInfo
  L2_2 = L2_2.TeamupMemberJoinRoom
  L1_2.TeamupMemberJoinRoom = L2_2
  L2_2 = EnterMainMenuInfo
  L2_2 = L2_2.GotoTraceFrid
  L1_2.GotoTraceFrid = L2_2
  L2_2 = EnterMainMenuInfo
  L2_2 = L2_2.SwitchRoom
  L1_2.SwitchRoom = L2_2
  L2_2 = EnterMainMenuInfo
  L2_2.TeamupMemberJoinRoom = nil
  L2_2 = EnterMainMenuInfo
  L2_2.GotoTraceFrid = nil
  L2_2 = EnterMainMenuInfo
  L2_2.SwitchRoom = nil
  L2_2 = false
  L3_2 = EnterMainMenuInfo
  L3_2 = L3_2.GoToGame
  if L3_2 then
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.requestCreateWorld
    L5_2 = 0
    L6_2 = EnterMainMenuInfo
    L6_2 = L6_2.GoToGameWorldName
    L7_2 = 1
    L8_2 = ""
    L9_2 = AccountManager
    L10_2 = L9_2
    L9_2 = L9_2.getRoleModel
    L9_2, L10_2, L11_2, L12_2 = L9_2(L10_2)
    L3_2 = L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
    if L3_2 then
      L3_2 = StatisticsWorldCreationEvent
      L4_2 = 0
      L3_2(L4_2)
      L3_2 = 0
      L4_2 = AccountManager
      L5_2 = L4_2
      L4_2 = L4_2.getMyWorldList
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.getNumWorld
      L4_2 = L4_2(L5_2)
      L5_2 = 1
      L6_2 = -1
      for L7_2 = L4_2, L5_2, L6_2 do
        L8_2 = AccountManager
        L9_2 = L8_2
        L8_2 = L8_2.getMyWorldList
        L8_2 = L8_2(L9_2)
        L9_2 = L8_2
        L8_2 = L8_2.getWorldDesc
        L10_2 = L7_2 - 1
        L8_2 = L8_2(L9_2, L10_2)
        L9_2 = IsNewbieWorld
        L10_2 = L8_2.worldid
        L9_2 = L9_2(L10_2)
        if not L9_2 then
          L9_2 = setkv
          L10_2 = "firstMapId"
          L11_2 = L8_2.worldid
          L12_2 = "statisticsDataFile"
          L9_2(L10_2, L11_2, L12_2)
          L3_2 = L8_2.worldid
          break
        end
      end
      L4_2 = statisticsGameEventNew
      L5_2 = 962
      L6_2 = GetClientInfo
      L6_2 = L6_2()
      L7_2 = L6_2
      L6_2 = L6_2.getDeviceID
      L6_2 = L6_2(L7_2)
      L7_2 = IsFirstEnterNoviceGuide
      if L7_2 then
        L7_2 = enterGuideAgain
        if not L7_2 then
          L7_2 = 1
          if L7_2 then
            goto lbl_140
          end
        end
      end
      L7_2 = 2
      ::lbl_140::
      L8_2 = L3_2
      L9_2 = GetClientInfo
      L9_2 = L9_2()
      L10_2 = L9_2
      L9_2 = L9_2.isFirstEnterGame
      L9_2 = L9_2(L10_2)
      if L9_2 then
        L9_2 = 1
        if L9_2 then
          goto lbl_151
        end
      end
      L9_2 = 2
      ::lbl_151::
      L10_2 = tostring
      L11_2 = get_game_lang
      L11_2, L12_2 = L11_2()
      L10_2, L11_2, L12_2 = L10_2(L11_2, L12_2)
      L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
      L4_2 = StatisticsTools
      L5_2 = L4_2
      L4_2 = L4_2.send
      L6_2 = true
      L7_2 = true
      L4_2(L5_2, L6_2, L7_2)
    end
    L3_2 = ShowLoadingFrame
    L3_2()
    L3_2 = EnterMainMenuInfo
    L3_2.GoToGame = false
    L3_2 = EnterMainMenuInfo
    L3_2.GoToGameWorldName = ""
  else
    L3_2 = EnterMainMenuInfo
    L3_2 = L3_2.t_RestarExtremity
    L3_2 = #L3_2
    if 0 < L3_2 then
      L3_2 = EnterMainMenuInfo
      L3_2 = L3_2.t_RestarExtremity
      L3_2 = L3_2[1]
      L4_2 = AccountManager
      L5_2 = L4_2
      L4_2 = L4_2.requestCreateWorld
      L6_2 = L3_2.worldType
      L7_2 = L3_2.name
      L8_2 = L3_2.terrType
      L9_2 = L3_2.seed
      L10_2 = L3_2.roleModel
      L4_2 = L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2)
      if L4_2 then
        L4_2 = StatisticsWorldCreationEvent
        L5_2 = L3_2.worldType
        L4_2(L5_2)
        L2_2 = true
      end
      L4_2 = ShowLoadingFrame
      L4_2()
      L4_2 = EnterMainMenuInfo
      L5_2 = {}
      L4_2.t_RestarExtremity = L5_2
    else
      L3_2 = EnterMainMenuInfo
      L3_2 = L3_2.OpenRoom
      if L3_2 then
        L3_2 = ShowLoadingFrame
        L3_2()
        L3_2 = EnterMainMenuInfo
        L3_2 = L3_2.OpenRoomEx
        L3_2 = L3_2.worldid
        L4_2 = EnterMainMenuInfo
        L4_2 = L4_2.OpenRoomEx
        L4_2 = L4_2.createExInfo
        L5_2 = EnterMainMenuInfo
        L5_2.OpenRoom = false
        L5_2 = EnterMainMenuInfo
        L6_2 = {}
        L5_2.OpenRoomEx = L6_2
        L5_2 = Log
        L6_2 = "OpenRoom5"
        L5_2(L6_2)
        L5_2 = OpenRoom
        L6_2 = L3_2
        L7_2 = L4_2
        L5_2(L6_2, L7_2)
        L2_2 = true
      else
        L3_2 = EnterMainMenuInfo
        L3_2 = L3_2.CreateCloudRoom
        if L3_2 then
          L3_2 = ShowLoadingFrame
          L3_2()
          L3_2 = EnterMainMenuInfo
          L3_2 = L3_2.OpenRoomEx
          L3_2 = L3_2.worldid
          L4_2 = EnterMainMenuInfo
          L4_2 = L4_2.OpenRoomEx
          L4_2 = L4_2.createExInfo
          L5_2 = EnterMainMenuInfo
          L5_2.CreateCloudRoom = false
          L5_2 = EnterMainMenuInfo
          L6_2 = {}
          L5_2.OpenRoomEx = L6_2
          L5_2 = threadpool
          L6_2 = L5_2
          L5_2 = L5_2.work
          
          function L7_2()
            local L0_3, L1_3, L2_3
            L0_3 = CreateRoomForAllCloud
            L1_3 = worldid
            L2_3 = createExInfo
            L0_3 = L0_3(L1_3, L2_3)
            if not L0_3 then
              L0_3 = getglobal
              L1_3 = "LoadingFrame"
              L0_3 = L0_3(L1_3)
              L1_3 = L0_3
              L0_3 = L0_3.IsShown
              L0_3 = L0_3(L1_3)
              if L0_3 then
                L0_3 = gb_HideLoadingFrame
                L0_3()
                L0_3 = MainMenuStage_Enter
                L0_3()
              end
            end
          end
          
          L5_2(L6_2, L7_2)
          L2_2 = true
        else
          L3_2 = EnterMainMenuInfo
          L3_2 = L3_2.LoginRoomServer
          if L3_2 then
            L3_2 = isSocialHallReconnect
            if not L3_2 then
              L3_2 = OpenRoomFrame
              L4_2 = nil
              L5_2 = true
              L3_2(L4_2, L5_2)
              L3_2 = RequestLoginRoomServer
              L3_2()
              L3_2 = next
              L4_2 = EnterMainMenuInfo
              L4_2 = L4_2.LoginRoomServerEx
              L3_2 = L3_2(L4_2)
              if L3_2 then
                L3_2 = EnterMainMenuInfo
                L3_2 = L3_2.LoginRoomServerEx
                L3_2 = L3_2.ToCreateRoom
                if L3_2 then
                  L3_2 = FastOpenOnLine
                  L4_2 = 0
                  L3_2(L4_2)
                else
                  L3_2 = GetInst
                  L4_2 = "UIManager"
                  L3_2 = L3_2(L4_2)
                  L4_2 = L3_2
                  L3_2 = L3_2.Open
                  L5_2 = "RoomMatch"
                  L6_2 = EnterMainMenuInfo
                  L6_2 = L6_2.LoginRoomServerEx
                  L3_2(L4_2, L5_2, L6_2)
                end
              end
              L3_2 = EnterMainMenuInfo
              L3_2.LoginRoomServer = false
              L3_2 = EnterMainMenuInfo
              L4_2 = {}
              L3_2.LoginRoomServerEx = L4_2
              L3_2 = GetMusicManager
              L3_2 = L3_2()
              L4_2 = L3_2
              L3_2 = L3_2.PlayMusic
              L5_2 = "sounds/music/theme1.ogg"
              L3_2(L4_2, L5_2)
          end
          else
            L3_2 = EnterMainMenuInfo
            L3_2 = L3_2.ReopenRoomInfo
            if L3_2 then
              L3_2 = EnterMainMenuInfo
              L3_2 = L3_2.ReopenRoomInfo
              L3_2 = L3_2.ReOpen
              if L3_2 then
                L3_2 = getglobal
                L4_2 = "LoadLoopFrame3"
                L3_2 = L3_2(L4_2)
                L4_2 = L3_2
                L3_2 = L3_2.Show
                L3_2(L4_2)
            end
            else
              L3_2 = EnterMainMenuInfo
              L3_2 = L3_2.ReLoadGame
              if L3_2 then
                L3_2 = EnterMainMenuInfo
                L3_2 = L3_2.ReLoadGame
                L3_2 = L3_2.owid
                L4_2 = RequestEnterWorld
                L5_2 = L3_2
                L6_2 = false
                
                function L7_2(A0_3)
                  local L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3
                  if A0_3 then
                    L1_3 = HideLobby
                    L1_3()
                    L1_3 = ShowLoadingFrame
                    L1_3()
                    L1_3 = isEducationalVersion
                    if L1_3 then
                      L1_3 = MCodeMgr
                      L2_3 = L1_3
                      L1_3 = L1_3.miniCodeCallBack
                      L3_3 = -26
                      L4_3 = JSON
                      L5_3 = L4_3
                      L4_3 = L4_3.encode
                      L6_3 = {}
                      L7_3 = 0
                      L6_3[1] = L7_3
                      L4_3, L5_3, L6_3, L7_3 = L4_3(L5_3, L6_3)
                      L1_3(L2_3, L3_3, L4_3, L5_3, L6_3, L7_3)
                    end
                  else
                    L1_3 = GetInst
                    L2_3 = "ExternalRecommendMgr"
                    L1_3 = L1_3(L2_3)
                    L2_3 = L1_3
                    L1_3 = L1_3.ClearCurZBInfo
                    L1_3(L2_3)
                  end
                end
                
                L4_2(L5_2, L6_2, L7_2)
                L4_2 = EnterMainMenuInfo
                L4_2.ReLoadGame = nil
              else
                L3_2 = EnterMainMenuInfo
                L3_2 = L3_2.CreateTempMapInGameOwid
                if L3_2 then
                  L3_2 = EnterMainMenuInfo
                  L3_2 = L3_2.CreateTempMapInGameNewWid
                  L4_2 = EnterMainMenuInfo
                  L4_2 = L4_2.ts
                  L5_2 = EnterMainMenuInfo
                  L5_2 = L5_2.sign
                  L6_2 = AccountManager
                  L7_2 = L6_2
                  L6_2 = L6_2.requestCreateWorldByTemp
                  L8_2 = EnterMainMenuInfo
                  L8_2 = L8_2.CreateTempMapInGameOwid
                  L9_2 = L3_2
                  L10_2 = GetInst
                  L11_2 = "TempMapInterface"
                  L10_2 = L10_2(L11_2)
                  L11_2 = L10_2
                  L10_2 = L10_2.CreateTempMapName
                  L12_2 = EnterMainMenuInfo
                  L12_2 = L12_2.CreateTempMapInGameOwid
                  L10_2 = L10_2(L11_2, L12_2)
                  L11_2 = L4_2
                  L12_2 = L5_2
                  L6_2 = L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
                  if L6_2 == 0 then
                    L7_2 = AccountManager
                    L8_2 = L7_2
                    L7_2 = L7_2.requestEnterWorld
                    L9_2 = L3_2 or L9_2
                    if not L3_2 then
                      L9_2 = 0
                    end
                    L7_2 = L7_2(L8_2, L9_2)
                    if L7_2 then
                      L7_2 = GetInst
                      L8_2 = "UIManager"
                      L7_2 = L7_2(L8_2)
                      L8_2 = L7_2
                      L7_2 = L7_2.HideAll
                      L7_2(L8_2)
                      L7_2 = UIFrameMgr
                      L8_2 = L7_2
                      L7_2 = L7_2.hideAllFrame
                      L7_2(L8_2)
                      L7_2 = ShowLoadingFrame
                      L7_2()
                      L7_2 = GetInst
                      L8_2 = "SimpleLocalData"
                      L7_2 = L7_2(L8_2)
                      L8_2 = L7_2
                      L7_2 = L7_2.SetTempNameIndexByOwidAdd
                      L9_2 = EnterMainMenuInfo
                      L9_2 = L9_2.CreateTempMapInGameOwid
                      L7_2(L8_2, L9_2)
                      L7_2 = GetInst
                      L8_2 = "TempMapInterface"
                      L7_2 = L7_2(L8_2)
                      L8_2 = L7_2
                      L7_2 = L7_2.statisticsUseTempResult
                      L9_2 = L3_2
                      L7_2(L8_2, L9_2)
                  end
                  else
                    L7_2 = ShowGameTips
                    L8_2 = GetS
                    L9_2 = 34441
                    L8_2 = L8_2(L9_2)
                    L9_2 = 3
                    L7_2(L8_2, L9_2)
                    L7_2 = ShowLobby
                    L7_2()
                    L7_2 = t_LobbyFrameData
                    L7_2.switchown = true
                    L7_2 = t_LobbyFrameData
                    L7_2.switchother = true
                    L7_2 = t_LobbyFrameData
                    L7_2.switchownVideo = true
                    L7_2 = t_LobbyFrameData
                    L7_2.switchotherVideo = true
                    L7_2 = getglobal
                    L8_2 = "LobbyFrameArchiveFrameRecordTitleName"
                    L7_2 = L7_2(L8_2)
                    L8_2 = L7_2
                    L7_2 = L7_2.SetText
                    L9_2 = getglobal
                    L10_2 = "LobbyFrameArchiveFrameRecordListF1Name"
                    L9_2 = L9_2(L10_2)
                    L10_2 = L9_2
                    L9_2 = L9_2.GetText
                    L9_2, L10_2, L11_2, L12_2 = L9_2(L10_2)
                    L7_2(L8_2, L9_2, L10_2, L11_2, L12_2)
                    L7_2 = getglobal
                    L8_2 = "LobbyFrameArchiveFrameRecordTitleNameRight"
                    L7_2 = L7_2(L8_2)
                    L8_2 = L7_2
                    L7_2 = L7_2.SetText
                    L9_2 = getglobal
                    L10_2 = "LobbyFrameArchiveFrameRecordListF1NameRight"
                    L9_2 = L9_2(L10_2)
                    L10_2 = L9_2
                    L9_2 = L9_2.GetText
                    L9_2, L10_2, L11_2, L12_2 = L9_2(L10_2)
                    L7_2(L8_2, L9_2, L10_2, L11_2, L12_2)
                    L7_2 = UpdateArchive
                    L7_2()
                    L7_2 = SetDefaultArchiveBtn
                    L7_2()
                    L7_2 = SetEnterMainMenuBy
                    L8_2 = "standalone"
                    L7_2(L8_2)
                    L7_2 = GetMusicManager
                    L7_2 = L7_2()
                    L8_2 = L7_2
                    L7_2 = L7_2.PlayMusic
                    L9_2 = "sounds/music/theme1.ogg"
                    L7_2(L8_2, L9_2)
                  end
                  L7_2 = EnterMainMenuInfo
                  L7_2.CreateTempMapInGameOwid = nil
                else
                  L3_2 = EnterMainMenuInfo
                  L3_2 = L3_2.JoinQuickupRent
                  if L3_2 then
                    L3_2 = EnterMainMenuInfo
                    L3_2 = L3_2.JoinQuickupRent
                    L3_2 = L3_2.func
                    if L3_2 then
                      L3_2 = threadpool
                      L4_2 = L3_2
                      L3_2 = L3_2.work
                      
                      function L5_2()
                        local L0_3, L1_3
                        L0_3 = EnterMainMenuInfo
                        L0_3 = L0_3.JoinQuickupRent
                        L0_3 = L0_3.func
                        L0_3()
                        L0_3 = EnterMainMenuInfo
                        L0_3.JoinQuickupRent = nil
                      end
                      
                      L3_2(L4_2, L5_2)
                      return
                    end
                  else
                    L3_2 = EnterMainMenuInfo
                    L3_2 = L3_2.TransitionMap
                    if L3_2 then
                      L3_2 = ShowLoadingFrame
                      L3_2()
                      L3_2 = CurArchiveMap
                      if L3_2 then
                        L3_2 = EnterMainMenuInfo
                        L4_2 = CurArchiveMap
                        L3_2.TransitionMapInfo = L4_2
                      end
                      L3_2 = EnterMainMenuInfo
                      L3_2 = L3_2.EnterMainMenuBy
                      if L3_2 == "standalone" then
                        L3_2 = SetIsLobbyEnter
                        L4_2 = true
                        L3_2(L4_2)
                      end
                      L3_2 = nil
                      CurArchiveMap = L3_2
                      L3_2 = ReqMapInfo
                      L4_2 = {}
                      L5_2 = EnterMainMenuInfo
                      L5_2 = L5_2.TransitionWorldID
                      L4_2[1] = L5_2
                      L5_2 = EnterMap
                      L3_2(L4_2, L5_2)
                      L3_2 = EnterMainMenuInfo
                      L3_2.TransitionMap = nil
                      L3_2 = EnterMainMenuInfo
                      L3_2.TransitionWorldID = nil
                    else
                      L3_2 = EnterMainMenuInfo
                      L3_2 = L3_2.RoomInvite
                      if L3_2 then
                        L3_2 = threadpool
                        L4_2 = L3_2
                        L3_2 = L3_2.work
                        
                        function L5_2()
                          local L0_3, L1_3, L2_3
                          L0_3 = EnterMainMenuInfo
                          L0_3 = L0_3.RoomInvite
                          L0_3 = L0_3.msg
                          L1_3 = CommonInviteFrame_RoomInvite
                          L2_3 = L0_3
                          L1_3(L2_3)
                          L1_3 = EnterMainMenuInfo
                          L1_3 = L1_3.RoomInvite
                          L1_3 = L1_3.func
                          L1_3()
                          L1_3 = EnterMainMenuInfo
                          L1_3.RoomInvite = nil
                        end
                        
                        L3_2(L4_2, L5_2)
                        return
                      else
                        L3_2 = EnterMainMenuInfo
                        L3_2 = L3_2.HomelandInvite
                        if L3_2 then
                          L3_2 = threadpool
                          L4_2 = L3_2
                          L3_2 = L3_2.work
                          
                          function L5_2()
                            local L0_3, L1_3, L2_3, L3_3, L4_3
                            L0_3 = EnterMainMenuInfo
                            L0_3 = L0_3.HomelandInvite
                            L0_3 = L0_3.uin
                            L1_3 = EnterMainMenuInfo
                            L1_3 = L1_3.HomelandInvite
                            L1_3 = L1_3.pw
                            L2_3 = EnterFriendHomeMap
                            L3_3 = L0_3
                            L4_3 = L1_3
                            L2_3(L3_3, L4_3)
                            L2_3 = EnterMainMenuInfo
                            L2_3 = L2_3.HomelandInvite
                            L2_3 = L2_3.func
                            L2_3()
                            L2_3 = EnterMainMenuInfo
                            L2_3.HomelandInvite = nil
                          end
                          
                          L3_2(L4_2, L5_2)
                          return
                        else
                          L3_2 = EnterMainMenuInfo
                          L3_2 = L3_2.TeamupInvite
                          if L3_2 then
                            L3_2 = threadpool
                            L4_2 = L3_2
                            L3_2 = L3_2.work
                            
                            function L5_2()
                              local L0_3, L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3
                              L0_3 = EnterMainMenuInfo
                              L0_3 = L0_3.TeamupInvite
                              L0_3 = L0_3.msg
                              L1_3 = EnterMainMenuInfo
                              L1_3.TeamupInvite = nil
                              if L0_3 then
                                L1_3 = L0_3.data
                                if L1_3 then
                                  L2_3 = L1_3.uin
                                  if L2_3 then
                                    function L2_3(A0_4)
                                      local L1_4
                                      
                                      if not A0_4 then
                                        L1_4 = ShowMiniLobby
                                        L1_4()
                                      end
                                    end
                                    
                                    L3_3 = GetInst
                                    L4_3 = "TeamupService"
                                    L3_3 = L3_3(L4_3)
                                    L4_3 = L3_3
                                    L3_3 = L3_3.reqTeamInviteResp
                                    L5_3 = L1_3.uin
                                    L6_3 = true
                                    L7_3 = L2_3
                                    L3_3(L4_3, L5_3, L6_3, L7_3)
                                  end
                                end
                              end
                            end
                            
                            L3_2(L4_2, L5_2)
                            return
                          else
                            L3_2 = L1_2.TeamupMemberJoinRoom
                            if L3_2 then
                              L3_2 = L1_2.TeamupMemberJoinRoom
                              L3_2 = L3_2.roomDesc
                              L1_2.TeamupMemberJoinRoom = nil
                              L4_2 = threadpool
                              L5_2 = L4_2
                              L4_2 = L4_2.work
                              
                              function L6_2()
                                local L0_3, L1_3, L2_3
                                L0_3 = GetInst
                                L1_3 = "TeamupService"
                                L0_3 = L0_3(L1_3)
                                L1_3 = L0_3
                                L0_3 = L0_3.IsTeamPlaying
                                L0_3 = L0_3(L1_3)
                                if L0_3 then
                                  L0_3 = ShowLoadingFrame
                                  L1_3 = nil
                                  L2_3 = 5
                                  L0_3(L1_3, L2_3)
                                  L0_3 = threadpool
                                  L1_3 = L0_3
                                  L0_3 = L0_3.wait
                                  L2_3 = 1
                                  L0_3(L1_3, L2_3)
                                  L0_3 = GetInst
                                  L1_3 = "TeamupService"
                                  L0_3 = L0_3(L1_3)
                                  L1_3 = L0_3
                                  L0_3 = L0_3.ManualLinkTeamRoom
                                  L0_3(L1_3)
                                end
                              end
                              
                              L4_2(L5_2, L6_2)
                            else
                              L3_2 = L1_2.GotoTraceFrid
                              if L3_2 then
                                L3_2 = L1_2.GotoTraceFrid
                                L1_2.GotoTraceFrid = nil
                                L4_2 = threadpool
                                L5_2 = L4_2
                                L4_2 = L4_2.work
                                
                                function L6_2()
                                  local L0_3, L1_3, L2_3, L3_3
                                  L0_3 = ShowLoadingFrame
                                  L1_3 = GetS
                                  L2_3 = 4889
                                  L1_3 = L1_3(L2_3)
                                  L2_3 = 5
                                  L0_3(L1_3, L2_3)
                                  L0_3 = threadpool
                                  L1_3 = L0_3
                                  L0_3 = L0_3.wait
                                  L2_3 = 2
                                  L0_3(L1_3, L2_3)
                                  L0_3 = FriendTraceMgr
                                  L1_3 = L0_3
                                  L0_3 = L0_3.ReqTrace
                                  L2_3 = traceInfo
                                  L2_3 = L2_3.uin
                                  L3_3 = traceInfo
                                  L3_3 = L3_3.rptInfo
                                  L0_3(L1_3, L2_3, L3_3)
                                end
                                
                                L4_2(L5_2, L6_2)
                              else
                                L3_2 = L1_2.SwitchRoom
                                if L3_2 then
                                  L3_2 = L1_2.SwitchRoom
                                  L3_2 = L3_2.roomDesc
                                  if L3_2 then
                                    L3_2 = L1_2.SwitchRoom
                                    L3_2 = L3_2.roomDesc
                                    L4_2 = L1_2.SwitchRoom
                                    L4_2 = L4_2.rptInfo
                                    L5_2 = L1_2.SwitchRoom
                                    L5_2 = L5_2.spData
                                    L6_2 = L1_2.SwitchRoom
                                    L6_2 = L6_2.isSocialHall
                                    if L6_2 then
                                      L7_2 = EnterMainMenuInfo
                                      L7_2.SocialHall = true
                                    end
                                    L1_2.SwitchRoom = nil
                                    L7_2 = threadpool
                                    L8_2 = L7_2
                                    L7_2 = L7_2.work
                                    
                                    function L9_2()
                                      local L0_3, L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3, L9_3
                                      L0_3 = ShowLoadingFrame
                                      L1_3 = GetS
                                      L2_3 = 4889
                                      L1_3 = L1_3(L2_3)
                                      L2_3 = 5
                                      L0_3(L1_3, L2_3)
                                      L0_3 = AccountManager
                                      L1_3 = L0_3
                                      L0_3 = L0_3.logoutRoomServer
                                      L0_3(L1_3)
                                      L0_3 = AccountManager
                                      L1_3 = L0_3
                                      L0_3 = L0_3.loginRoomServer
                                      L2_3 = false
                                      L3_3 = 0
                                      L4_3 = "EnterMainMenuInfo.SwitchRoom"
                                      L0_3(L1_3, L2_3, L3_3, L4_3)
                                      L0_3 = threadpool
                                      L1_3 = L0_3
                                      L0_3 = L0_3.wait
                                      L2_3 = 1
                                      L0_3(L1_3, L2_3)
                                      L0_3 = rptInfo
                                      if L0_3 then
                                        L0_3 = GetInst
                                        L1_3 = "ReportGameDataManager"
                                        L0_3 = L0_3(L1_3)
                                        L1_3 = L0_3
                                        L0_3 = L0_3.NewGameJoinParam
                                        L2_3 = rptInfo
                                        L2_3 = L2_3.sceneid
                                        L3_3 = rptInfo
                                        L3_3 = L3_3.cardid
                                        L4_3 = rptInfo
                                        L4_3 = L4_3.compid
                                        L5_3 = nil
                                        L6_3 = nil
                                        L7_3 = nil
                                        L8_3 = nil
                                        L9_3 = rptInfo
                                        L9_3 = L9_3.extraData
                                        L0_3(L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3, L9_3)
                                      end
                                      L0_3 = GetInst
                                      L1_3 = "RoomService"
                                      L0_3 = L0_3(L1_3)
                                      L1_3 = L0_3
                                      L0_3 = L0_3.EnterRoomByDesc
                                      L2_3 = 0
                                      L3_3 = false
                                      L4_3 = roomDesc
                                      L5_3 = {}
                                      L5_3.notQuery = true
                                      L6_3 = spData
                                      L5_3.spData = L6_3
                                      L0_3(L1_3, L2_3, L3_3, L4_3, L5_3)
                                    end
                                    
                                    L7_2(L8_2, L9_2)
                                  end
                                end
                              end
                            end
                            if not L0_2 then
                              L3_2 = RunTeamupFun
                              if L3_2 then
                                L3_2 = RunTeamupFun
                                L4_2 = true
                                L3_2(L4_2)
                              end
                              L3_2 = EnterMainMenuInfo
                              L3_2 = L3_2.SocialHall
                              if L3_2 then
                                L3_2 = EnterMainMenuInfo
                                L3_2 = L3_2.EnterMainMenuBy
                                if L3_2 == "TravelRoom" then
                                  L3_2 = print
                                  L4_2 = "CloudInterface EnterMainMenuBy == TravelRoom "
                                  L3_2(L4_2)
                                  L3_2 = type
                                  L4_2 = EnterMainMenuInfo
                                  L4_2 = L4_2.OpenCloudRoomID
                                  L3_2 = L3_2(L4_2)
                                  if L3_2 ~= "number" then
                                    L3_2 = EnterMainMenuInfo
                                    L3_2.OpenCloudRoomID = 0
                                    L3_2 = GetInst
                                    L4_2 = "CloudPortalInterface"
                                    L3_2 = L3_2(L4_2)
                                    L4_2 = L3_2
                                    L3_2 = L3_2.ReqTransferNow
                                    
                                    function L5_2(A0_3, A1_3)
                                      local L2_3, L3_3
                                      L2_3 = SetEnterMainMenuBy
                                      L3_3 = ""
                                      L2_3(L3_3)
                                      if not A0_3 then
                                        L2_3 = ShowMiniLobby
                                        L2_3()
                                        if A1_3 then
                                          L2_3 = ShowGameTips
                                          L3_3 = A1_3
                                          L2_3(L3_3)
                                        end
                                      end
                                    end
                                    
                                    L3_2(L4_2, L5_2)
                                  end
                                else
                                  L3_2 = ShowMiniLobby
                                  L3_2()
                                  L3_2 = EnterMainMenuInfo
                                  L3_2.SocialHall = nil
                                  L3_2 = SocialRoomMatchService
                                  if L3_2 then
                                    L3_2 = SocialRoomMatchService
                                    L4_2 = L3_2
                                    L3_2 = L3_2.Reset
                                    L3_2(L4_2)
                                  end
                                end
                              else
                                L3_2 = EnterMainMenuInfo
                                L3_2 = L3_2.GoToNoviceTheme
                                if L3_2 then
                                  L3_2 = EnterMainMenuInfo
                                  L3_2.GoToNoviceTheme = false
                                  L3_2 = SetMiniWorksCurLabel
                                  L4_2 = 4
                                  L3_2(L4_2)
                                  L3_2 = getglobal
                                  L4_2 = "MiniWorksFrame"
                                  L3_2 = L3_2(L4_2)
                                  L4_2 = L3_2
                                  L3_2 = L3_2.Show
                                  L3_2(L4_2)
                                  L3_2 = StatisticsTools
                                  L4_2 = L3_2
                                  L3_2 = L3_2.gameEvent
                                  L5_2 = "GoToMiniWorksNoviceTheme"
                                  L3_2(L4_2, L5_2)
                                else
                                  L3_2 = EnterMainMenuInfo
                                  L3_2 = L3_2.EnterMainMenuBy
                                  if L3_2 == "standalone" then
                                    L3_2 = ShowLobby
                                    L4_2 = {}
                                    L4_2.formEndGame = true
                                    L5_2 = EnterMainMenuInfo
                                    L5_2 = L5_2.EnterWorldId
                                    L4_2.selectOwid = L5_2
                                    L5_2 = EnterMainMenuInfo
                                    L5_2 = L5_2.MainFilter
                                    L4_2.mainType = L5_2
                                    L5_2 = EnterMainMenuInfo
                                    L5_2 = L5_2.SubFilter
                                    L4_2.subType = L5_2
                                    L5_2 = EnterMainMenuInfo
                                    L5_2 = L5_2.MapDetailOpen
                                    L4_2.mapDetailOpen = L5_2
                                    L5_2 = EnterMainMenuInfo
                                    L5_2 = L5_2.NotRefreshSetting
                                    L4_2.settingNotRefresh = L5_2
                                    L5_2 = EnterMainMenuInfo
                                    L5_2 = L5_2.MaterialOpen
                                    L4_2.materialOpen = L5_2
                                    L3_2(L4_2)
                                    L3_2 = t_LobbyFrameData
                                    L3_2.switchown = true
                                    L3_2 = t_LobbyFrameData
                                    L3_2.switchother = true
                                    L3_2 = t_LobbyFrameData
                                    L3_2.switchownVideo = true
                                    L3_2 = t_LobbyFrameData
                                    L3_2.switchotherVideo = true
                                    L3_2 = EnterMainMenuInfo
                                    L3_2.EnterWorldId = nil
                                    L3_2 = EnterMainMenuInfo
                                    L3_2.MainFilter = nil
                                    L3_2 = EnterMainMenuInfo
                                    L3_2.SubFilter = nil
                                    L3_2 = EnterMainMenuInfo
                                    L3_2.NotRefreshSetting = nil
                                    L3_2 = EnterMainMenuInfo
                                    L3_2.MaterialOpen = nil
                                    L3_2 = EnterMainMenuInfo
                                    L3_2.MapDetailOpen = nil
                                    L3_2 = EnterMainMenuInfo
                                    L3_2.LobbyOnline = false
                                    L3_2 = getglobal
                                    L4_2 = "LobbyFrameArchiveFrameRecordTitleName"
                                    L3_2 = L3_2(L4_2)
                                    L4_2 = L3_2
                                    L3_2 = L3_2.SetText
                                    L5_2 = getglobal
                                    L6_2 = "LobbyFrameArchiveFrameRecordListF1Name"
                                    L5_2 = L5_2(L6_2)
                                    L6_2 = L5_2
                                    L5_2 = L5_2.GetText
                                    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L5_2(L6_2)
                                    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
                                    L3_2 = getglobal
                                    L4_2 = "LobbyFrameArchiveFrameRecordTitleNameRight"
                                    L3_2 = L3_2(L4_2)
                                    L4_2 = L3_2
                                    L3_2 = L3_2.SetText
                                    L5_2 = getglobal
                                    L6_2 = "LobbyFrameArchiveFrameRecordListF1NameRight"
                                    L5_2 = L5_2(L6_2)
                                    L6_2 = L5_2
                                    L5_2 = L5_2.GetText
                                    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L5_2(L6_2)
                                    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
                                    L3_2 = UpdateArchive
                                    L3_2()
                                    L3_2 = SetDefaultArchiveBtn
                                    L3_2()
                                  else
                                    L3_2 = EnterMainMenuInfo
                                    L3_2 = L3_2.EnterMainMenuBy
                                    if L3_2 == "NewbieWorld" then
                                      L3_2 = ShowMiniLobby
                                      L3_2()
                                    else
                                      L3_2 = EnterMainMenuInfo
                                      L3_2 = L3_2.EnterMainMenuBy
                                      if L3_2 == "MiniWork" then
                                        L3_2 = GetInst
                                        L4_2 = "MainV2Config"
                                        L3_2 = L3_2(L4_2)
                                        L4_2 = L3_2
                                        L3_2 = L3_2.isUseMainV2Module
                                        L5_2 = G_V2LobbyConstants
                                        L5_2 = L5_2.EUIType
                                        L5_2 = L5_2.MoreGame
                                        L3_2 = L3_2(L4_2, L5_2)
                                        if L3_2 then
                                          L3_2 = GetInst
                                          L4_2 = "MiniUIManager"
                                          L3_2 = L3_2(L4_2)
                                          L4_2 = L3_2
                                          L3_2 = L3_2.GetCtrl
                                          L5_2 = "NewMiniWorks"
                                          L3_2 = L3_2(L4_2, L5_2)
                                          if not L3_2 then
                                            L3_2 = GetInst
                                            L4_2 = "MiniUIManager"
                                            L3_2 = L3_2(L4_2)
                                            L4_2 = L3_2
                                            L3_2 = L3_2.AddPackage
                                            L5_2 = {}
                                            L6_2 = "miniui/miniworld/common"
                                            L7_2 = "miniui/miniworld/common_comp"
                                            L8_2 = "miniui/miniworld/c_miniwork"
                                            L9_2 = "miniui/miniworld/c_hpm_common"
                                            L5_2[1] = L6_2
                                            L5_2[2] = L7_2
                                            L5_2[3] = L8_2
                                            L5_2[4] = L9_2
                                            L3_2(L4_2, L5_2)
                                            L3_2 = GetInst
                                            L4_2 = "MiniUIManager"
                                            L3_2 = L3_2(L4_2)
                                            L4_2 = L3_2
                                            L3_2 = L3_2.OpenUI
                                            L5_2 = "NewMiniWorksFrame"
                                            L6_2 = "miniui/miniworld/newMiniWorks"
                                            L7_2 = "NewMiniworksAutoGen"
                                            L8_2 = {}
                                            L3_2(L4_2, L5_2, L6_2, L7_2, L8_2)
                                          end
                                        else
                                          L3_2 = getglobal
                                          L4_2 = "MiniWorksFrame"
                                          L3_2 = L3_2(L4_2)
                                          L4_2 = L3_2
                                          L3_2 = L3_2.Show
                                          L3_2(L4_2)
                                          L3_2 = EnterMainMenuInfo
                                          L3_2 = L3_2.CommendType
                                          if L3_2 then
                                            L3_2 = GetInst
                                            L4_2 = "UIManager"
                                            L3_2 = L3_2(L4_2)
                                            L4_2 = L3_2
                                            L3_2 = L3_2.Close
                                            L5_2 = "MiniWorksCommendDetail"
                                            L3_2(L4_2, L5_2)
                                            L3_2 = GetInst
                                            L4_2 = "UIManager"
                                            L3_2 = L3_2(L4_2)
                                            L4_2 = L3_2
                                            L3_2 = L3_2.Open
                                            L5_2 = "MiniWorksCommendDetail"
                                            L6_2 = {}
                                            L7_2 = EnterMainMenuInfo
                                            L7_2 = L7_2.CommendType
                                            L6_2.commendtype = L7_2
                                            L3_2(L4_2, L5_2, L6_2)
                                            L3_2 = ShowMiniWorksMainDetail
                                            L4_2 = true
                                            L3_2(L4_2)
                                            L3_2 = EnterMainMenuInfo
                                            L3_2.CommendType = nil
                                          end
                                        end
                                      else
                                        L3_2 = EnterMainMenuInfo
                                        L3_2 = L3_2.EnterMainMenuBy
                                        if L3_2 == "PlayerCenter" then
                                          L3_2 = ShowMiniLobby
                                          L3_2()
                                          L3_2 = JumpToPlayerCenter
                                          L3_2()
                                          L3_2 = ExhibitionLeftTabBtnTemplate_OnClick
                                          L4_2 = 2
                                          L3_2(L4_2)
                                        else
                                          L3_2 = EnterMainMenuInfo
                                          L3_2 = L3_2.EnterMainMenuBy
                                          if L3_2 == "Friends" then
                                            L3_2 = ShowMiniLobby
                                            L3_2()
                                            L3_2 = MiniLobbyFrameBottomBuddy_OnClick
                                            L4_2 = true
                                            L3_2(L4_2)
                                          else
                                            L3_2 = EnterMainMenuInfo
                                            L3_2 = L3_2.EnterMainMenuBy
                                            if L3_2 == "recentlyOpenedWorldRoomEnter" then
                                              L3_2 = SetEnterMainMenuBy
                                              L4_2 = ""
                                              L3_2(L4_2)
                                              L3_2 = {}
                                              L4_2 = GetInst
                                              L5_2 = "UIManager"
                                              L4_2 = L4_2(L5_2)
                                              L5_2 = L4_2
                                              L4_2 = L4_2.Open
                                              L6_2 = "CloudServerLobby"
                                              L7_2 = L3_2
                                              L4_2(L5_2, L6_2, L7_2)
                                              L4_2 = GetInst
                                              L5_2 = "UIManager"
                                              L4_2 = L4_2(L5_2)
                                              L5_2 = L4_2
                                              L4_2 = L4_2.GetCtrl
                                              L6_2 = "CloudServerLobby"
                                              L4_2 = L4_2(L5_2, L6_2)
                                              L5_2 = L4_2
                                              L4_2 = L4_2.CloudServerLobbyTabTemplate_OnClick
                                              L6_2 = 3
                                              L4_2(L5_2, L6_2)
                                            else
                                              L3_2 = EnterMainMenuInfo
                                              L3_2 = L3_2.EnterMainMenuBy
                                              if L3_2 == "FromMiniWorksStartMulitRoom" then
                                                L3_2 = getglobal
                                                L4_2 = "LoadLoopFrame"
                                                L3_2 = L3_2(L4_2)
                                                L4_2 = L3_2
                                                L3_2 = L3_2.Hide
                                                L3_2(L4_2)
                                                L3_2 = GetIsMiniWorksGotoCenter
                                                L3_2 = L3_2()
                                                if L3_2 then
                                                  L3_2 = SetIsMiniWorksGotoCenter
                                                  L4_2 = false
                                                  L3_2(L4_2)
                                                  L3_2 = JumpToMiniWorks
                                                  L3_2()
                                                  L3_2 = {}
                                                  L4_2 = ArchiveWorldDesc
                                                  L3_2.ArchiveWorldDesc = L4_2
                                                  L4_2 = CurArchiveMap
                                                  if not L4_2 then
                                                    L4_2 = EnterMainMenuInfo
                                                    L4_2 = L4_2.TransitionMapInfo
                                                  end
                                                  L3_2.CurArchiveMap = L4_2
                                                  L4_2 = CurArchiveConnoisseurUin
                                                  L3_2.CurArchiveConnoisseurUin = L4_2
                                                  L4_2 = GetInst
                                                  L5_2 = "UIManager"
                                                  L4_2 = L4_2(L5_2)
                                                  L5_2 = L4_2
                                                  L4_2 = L4_2.Open
                                                  L6_2 = "ArchiveInfoFrameEx"
                                                  L7_2 = L3_2
                                                  L4_2(L5_2, L6_2, L7_2)
                                                else
                                                  L3_2 = GetIsPlayercenterEnter
                                                  L3_2 = L3_2()
                                                  if L3_2 then
                                                    L3_2 = SetIsPlayercenterEnter
                                                    L4_2 = false
                                                    L3_2(L4_2)
                                                    L3_2 = ShowMiniLobby
                                                    L3_2()
                                                    L3_2 = JumpToPlayerCenter
                                                    L3_2()
                                                    L3_2 = ExhibitionLeftTabBtnTemplate_OnClick
                                                    L4_2 = 2
                                                    L3_2(L4_2)
                                                  else
                                                    L3_2 = GetIsStartOnlineEnter
                                                    L3_2 = L3_2()
                                                    if L3_2 then
                                                      L3_2 = OpenRoomFrame
                                                      L3_2()
                                                    else
                                                      L3_2 = GetIsLobbyEnter
                                                      L3_2 = L3_2()
                                                      if L3_2 then
                                                        L3_2 = SetIsLobbyEnter
                                                        L4_2 = false
                                                        L3_2(L4_2)
                                                        L3_2 = ShowLobby
                                                        L4_2 = {}
                                                        L4_2.formEndGame = true
                                                        L5_2 = EnterMainMenuInfo
                                                        L5_2 = L5_2.EnterWorldId
                                                        L4_2.selectOwid = L5_2
                                                        L5_2 = EnterMainMenuInfo
                                                        L5_2 = L5_2.MainFilter
                                                        L4_2.mainType = L5_2
                                                        L5_2 = EnterMainMenuInfo
                                                        L5_2 = L5_2.SubFilter
                                                        L4_2.subType = L5_2
                                                        L5_2 = EnterMainMenuInfo
                                                        L5_2 = L5_2.MapDetailOpen
                                                        L4_2.mapDetailOpen = L5_2
                                                        L5_2 = EnterMainMenuInfo
                                                        L5_2 = L5_2.NotRefreshSetting
                                                        L4_2.settingNotRefresh = L5_2
                                                        L5_2 = EnterMainMenuInfo
                                                        L5_2 = L5_2.MaterialOpen
                                                        L4_2.materialOpen = L5_2
                                                        L3_2(L4_2)
                                                        L3_2 = EnterMainMenuInfo
                                                        L3_2.EnterWorldId = nil
                                                        L3_2 = EnterMainMenuInfo
                                                        L3_2.MainFilter = nil
                                                        L3_2 = EnterMainMenuInfo
                                                        L3_2.SubFilter = nil
                                                        L3_2 = EnterMainMenuInfo
                                                        L3_2.NotRefreshSetting = nil
                                                        L3_2 = EnterMainMenuInfo
                                                        L3_2.MaterialOpen = nil
                                                        L3_2 = EnterMainMenuInfo
                                                        L3_2.MapDetailOpen = nil
                                                        L3_2 = EnterMainMenuInfo
                                                        L3_2.LobbyOnline = false
                                                      else
                                                        L3_2 = OpenRoomFrame
                                                        L4_2 = nil
                                                        L5_2 = true
                                                        L3_2(L4_2, L5_2)
                                                        L3_2 = RequestLoginRoomServer
                                                        L3_2()
                                                      end
                                                    end
                                                  end
                                                end
                                              else
                                                L3_2 = EnterMainMenuInfo
                                                L3_2 = L3_2.EnterMainMenuBy
                                                if L3_2 == "HomeLand" then
                                                  L3_2 = OnEnterHomeLandProcess
                                                  L3_2()
                                                else
                                                  L3_2 = EnterMainMenuInfo
                                                  L3_2 = L3_2.EnterMainMenuBy
                                                  if L3_2 == "TravelRoom" then
                                                    L3_2 = type
                                                    L4_2 = EnterMainMenuInfo
                                                    L4_2 = L4_2.OpenCloudRoomID
                                                    L3_2 = L3_2(L4_2)
                                                    if L3_2 ~= "number" then
                                                      L3_2 = EnterMainMenuInfo
                                                      L3_2.OpenCloudRoomID = 0
                                                      L3_2 = GetInst
                                                      L4_2 = "CloudPortalInterface"
                                                      L3_2 = L3_2(L4_2)
                                                      L4_2 = L3_2
                                                      L3_2 = L3_2.ReqTransferNow
                                                      
                                                      function L5_2(A0_3, A1_3)
                                                        local L2_3, L3_3
                                                        L2_3 = SetEnterMainMenuBy
                                                        L3_3 = ""
                                                        L2_3(L3_3)
                                                        if not A0_3 then
                                                          L2_3 = ShowMiniLobby
                                                          L2_3()
                                                          if A1_3 then
                                                            L2_3 = ShowGameTips
                                                            L3_3 = A1_3
                                                            L2_3(L3_3)
                                                          end
                                                        end
                                                      end
                                                      
                                                      L3_2(L4_2, L5_2)
                                                    end
                                                  else
                                                    L3_2 = EnterMainMenuInfo
                                                    L3_2 = L3_2.EnterMainMenuBy
                                                    if L3_2 == "socialhall" then
                                                    else
                                                      L3_2 = EnterMainMenuInfo
                                                      L3_2 = L3_2.EnterMainMenuBy
                                                      if L3_2 == "" then
                                                        L3_2 = ShowMiniLobby
                                                        L3_2()
                                                      else
                                                        L3_2 = GetIsMiniWorksGotoCenter
                                                        L3_2 = L3_2()
                                                        if L3_2 then
                                                          L3_2 = SetIsMiniWorksGotoCenter
                                                          L4_2 = false
                                                          L3_2(L4_2)
                                                          L3_2 = JumpToMiniWorks
                                                          L3_2()
                                                          L3_2 = {}
                                                          L4_2 = ArchiveWorldDesc
                                                          L3_2.ArchiveWorldDesc = L4_2
                                                          L4_2 = CurArchiveMap
                                                          if not L4_2 then
                                                            L4_2 = EnterMainMenuInfo
                                                            L4_2 = L4_2.TransitionMapInfo
                                                            if not L4_2 then
                                                              L4_2 = {}
                                                            end
                                                          end
                                                          L3_2.CurArchiveMap = L4_2
                                                          L4_2 = CurArchiveConnoisseurUin
                                                          L3_2.CurArchiveConnoisseurUin = L4_2
                                                          L4_2 = GetInst
                                                          L5_2 = "UIManager"
                                                          L4_2 = L4_2(L5_2)
                                                          L5_2 = L4_2
                                                          L4_2 = L4_2.Open
                                                          L6_2 = "ArchiveInfoFrameEx"
                                                          L7_2 = L3_2
                                                          L4_2(L5_2, L6_2, L7_2)
                                                        else
                                                          L3_2 = GetIsPlayercenterEnter
                                                          L3_2 = L3_2()
                                                          if L3_2 then
                                                            L3_2 = SetIsPlayercenterEnter
                                                            L4_2 = false
                                                            L3_2(L4_2)
                                                            L3_2 = ShowMiniLobby
                                                            L3_2()
                                                            L3_2 = JumpToPlayerCenter
                                                            L3_2()
                                                            L3_2 = ExhibitionLeftTabBtnTemplate_OnClick
                                                            L4_2 = 2
                                                            L3_2(L4_2)
                                                          else
                                                            L3_2 = GetIsLocalMap
                                                            L3_2 = L3_2()
                                                            if L3_2 then
                                                              L3_2 = SetIsLocalMap
                                                              L4_2 = false
                                                              L3_2(L4_2)
                                                              L3_2 = JumpToLocalMap
                                                              L3_2()
                                                            else
                                                              L3_2 = OpenRoomFrame
                                                              L4_2 = nil
                                                              L5_2 = true
                                                              L3_2(L4_2, L5_2)
                                                              L3_2 = RequestLoginRoomServer
                                                              L3_2()
                                                            end
                                                          end
                                                        end
                                                      end
                                                    end
                                                  end
                                                end
                                              end
                                            end
                                          end
                                        end
                                      end
                                    end
                                  end
                                end
                              end
                              L3_2 = GetMusicManager
                              L3_2 = L3_2()
                              L4_2 = L3_2
                              L3_2 = L3_2.PlayMusic
                              L5_2 = "sounds/music/theme1.ogg"
                              L3_2(L4_2, L5_2)
                              L3_2 = gb_delayshowPopularRecommendMap_survival_map
                              if L3_2 then
                                L3_2 = IsStandAloneMode
                                L3_2 = L3_2()
                                if not L3_2 then
                                  L3_2 = false
                                  gb_delayshowPopularRecommendMap_survival_map = L3_2
                                end
                              end
                            else
                              L3_2 = SetFirstEnterMainMenuStage
                              L4_2 = false
                              L3_2(L4_2)
                            end
                          end
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end
  L3_2 = HasUIFrame
  L4_2 = "GongNengFrameRuleSetGNBtn"
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = getglobal
    L4_2 = "GongNengFrameRuleSetGNBtn"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = refreshAdMarket
    L3_2()
    L3_2 = GongNengFrame_OnBtnVisibleChange
    L3_2()
  end
  L3_2 = TamedAnimal_RequestReview
  if L3_2 == 0 then
    L3_2 = GetClientInfo
    L3_2 = L3_2()
    L4_2 = L3_2
    L3_2 = L3_2.RequestReview
    L3_2(L4_2)
    L3_2 = -1
    TamedAnimal_RequestReview = L3_2
    L3_2 = statisticsGameEvent
    L4_2 = 8002
    L5_2 = "%d"
    L6_2 = 0
    L3_2(L4_2, L5_2, L6_2)
  else
    L3_2 = TamedAnimal_RequestReview
    if L3_2 == 1 then
      L3_2 = GetClientInfo
      L3_2 = L3_2()
      L4_2 = L3_2
      L3_2 = L3_2.RequestReview
      L3_2(L4_2)
      L3_2 = -1
      TamedAnimal_RequestReview = L3_2
      L3_2 = statisticsGameEvent
      L4_2 = 8002
      L5_2 = "%d"
      L6_2 = 1
      L3_2(L4_2, L5_2, L6_2)
    else
      L3_2 = TamedAnimal_RequestReview
      if L3_2 == 2 then
        L3_2 = GetClientInfo
        L3_2 = L3_2()
        L4_2 = L3_2
        L3_2 = L3_2.RequestReview
        L3_2(L4_2)
        L3_2 = -1
        TamedAnimal_RequestReview = L3_2
        L3_2 = statisticsGameEvent
        L4_2 = 8002
        L5_2 = "%d"
        L6_2 = 2
        L3_2(L4_2, L5_2, L6_2)
      else
        L3_2 = TamedAnimal_RequestReview
        if L3_2 == 3 then
          L3_2 = GetClientInfo
          L3_2 = L3_2()
          L4_2 = L3_2
          L3_2 = L3_2.RequestReview
          L3_2(L4_2)
          L3_2 = -1
          TamedAnimal_RequestReview = L3_2
          L3_2 = statisticsGameEvent
          L4_2 = 8002
          L5_2 = "%d"
          L6_2 = 3
          L3_2(L4_2, L5_2, L6_2)
        end
      end
    end
  end
  L3_2 = threadpool
  L4_2 = L3_2
  L3_2 = L3_2.work
  
  function L5_2()
    local L0_3, L1_3, L2_3
    L0_3 = GetFirstEnterMainMenuStage
    L0_3 = L0_3()
    if not L0_3 then
      L1_3 = isEnterGame
      if not L1_3 then
        L1_3 = g_PopUpsData
        L1_3 = L1_3.curIndex
        L2_3 = g_PopUpsData
        L2_3 = L2_3.msg
        L2_3 = #L2_3
        if L1_3 < L2_3 then
          L1_3 = g_PopUpsData
          L2_3 = g_PopUpsData
          L2_3 = L2_3.curIndex
          L2_3 = L2_3 + 1
          L1_3.curIndex = L2_3
          L1_3 = UpdateGamePopUpsFrame
          L1_3()
        end
      end
    end
  end
  
  L3_2(L4_2, L5_2)
  L3_2 = HasUIFrame
  L4_2 = "CSNoticeFrame"
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = getglobal
    L4_2 = "CSNoticeFrame"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.IsShown
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L3_2 = getglobal
      L4_2 = "CSNoticeFrame"
      L3_2 = L3_2(L4_2)
      L4_2 = L3_2
      L3_2 = L3_2.Hide
      L3_2(L4_2)
    end
  end
  L3_2 = GetInst
  L4_2 = "UIManager"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Close
  L5_2 = "WaterMark"
  L3_2(L4_2, L5_2)
  L3_2 = GetInst
  L4_2 = "TeamVocieManage"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.LeveGameGame
  L3_2(L4_2)
  L3_2 = UIEditorDef
  L4_2 = L3_2
  L3_2 = L3_2.closeRootNode
  L3_2(L4_2)
  L3_2 = GetInst
  L4_2 = "QQMusicPlayerManager"
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = GetInst
    L4_2 = "QQMusicPlayerManager"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.QuitUI
    L3_2(L4_2)
  end
  L3_2 = GetInst
  L4_2 = "QQMusicTriggerManager"
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = GetInst
    L4_2 = "QQMusicTriggerManager"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.StopQQMusic
    L3_2(L4_2)
  end
  L3_2 = GetInst
  L4_2 = "MiniClubPlayerManager"
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = GetInst
    L4_2 = "MiniClubPlayerManager"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.QuitUI
    L3_2(L4_2)
  end
end

MainMenuStage_Enter = L29_1

function L29_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = GetCurLabel
  L1_2 = L1_2()
  L2_2 = getglobal
  L3_2 = "MiniWorksFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Show
  L2_2(L3_2)
  L2_2 = A0_2.CommendType
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Close
    L4_2 = "MiniWorksCommendDetail"
    L2_2(L3_2, L4_2)
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Open
    L4_2 = "MiniWorksCommendDetail"
    L5_2 = {}
    L6_2 = EnterMainMenuInfo
    L6_2 = L6_2.CommendType
    L5_2.commendtype = L6_2
    L2_2(L3_2, L4_2, L5_2)
    L2_2 = ShowMiniWorksMainDetail
    L3_2 = true
    L2_2(L3_2)
    A0_2.CommendType = nil
  else
    L2_2 = A0_2.MiWorkCurLabel
    if L2_2 then
      L2_2 = A0_2.MiWorkCurLabel
      if L2_2 == 6 then
        A0_2.MiWorkCurLabel = nil
        L2_2 = GetInst
        L3_2 = "NSearchPlatformService"
        L2_2 = L2_2(L3_2)
        L3_2 = L2_2
        L2_2 = L2_2.ShowSearchPlatform
        L2_2(L3_2)
      else
        L2_2 = MiniworksGotoLabel
        L3_2 = A0_2.MiWorkCurLabel
        L2_2(L3_2)
        L2_2 = A0_2.MiWorkCurrentIndex
        if L2_2 then
          L2_2 = JumpToTopicByIndex
          L3_2 = A0_2.MiWorkCurrentIndex
          L2_2(L3_2)
          A0_2.MiWorkCurrentIndex = nil
        end
        L2_2 = JumpToNewMiniWorksUI
        L3_2 = A0_2
        L2_2(L3_2)
        L2_2 = EnterMainMenuInfo
        L2_2 = L2_2.MiniWorkCurrentItem
        if L2_2 then
          L2_2 = GetInst
          L3_2 = "UIManager"
          L2_2 = L2_2(L3_2)
          L3_2 = L2_2
          L2_2 = L2_2.Open
          L4_2 = "MiniWorksTopicDetail"
          L5_2 = EnterMainMenuInfo
          L5_2 = L5_2.MiniWorkCurrentItem
          L2_2(L3_2, L4_2, L5_2)
          L2_2 = EnterMainMenuInfo
          L2_2.MiniWorkCurrentItem = nil
        end
        A0_2.MiWorkCurLabel = nil
      end
    else
      if L1_2 == -1 then
        L2_2 = EnterMainMenuInfo
        L2_2 = L2_2.WorksManageOpen
        if L2_2 then
          L2_2 = WorksManageBtn_OnClick
          L2_2()
          L2_2 = EnterMainMenuInfo
          L2_2.WorksManageOpen = nil
          return
        end
      end
      if L1_2 == 6 then
        L1_2 = 7
      end
      L2_2 = MiniworksGotoLabel
      L3_2 = L1_2
      L2_2(L3_2)
      L2_2 = A0_2.MiWorkCurrentIndex
      if L2_2 then
        L2_2 = JumpToTopicByIndex
        L3_2 = A0_2.MiWorkCurrentIndex
        L2_2(L3_2)
        A0_2.MiWorkCurrentIndex = nil
      end
      L2_2 = JumpToNewMiniWorksUI
      L3_2 = A0_2
      L2_2(L3_2)
      L2_2 = EnterMainMenuInfo
      L2_2 = L2_2.MiniWorkCurrentItem
      if L2_2 then
        L2_2 = GetInst
        L3_2 = "UIManager"
        L2_2 = L2_2(L3_2)
        L3_2 = L2_2
        L2_2 = L2_2.Open
        L4_2 = "MiniWorksTopicDetail"
        L5_2 = EnterMainMenuInfo
        L5_2 = L5_2.MiniWorkCurrentItem
        L2_2(L3_2, L4_2, L5_2)
        L2_2 = EnterMainMenuInfo
        L2_2.MiniWorkCurrentItem = nil
      end
    end
  end
end

ExitGoToMiniworks = L29_1

function L29_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L1_2 = GetInst
  L2_2 = "MiniUIManager"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetCtrl
  L3_2 = "NewMiniWorksMain"
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    L2_2 = A0_2.MiWorkTopicIndex1
    if L2_2 then
      L2_2 = A0_2.MiWorkTopicIndex2
      if L2_2 then
        L3_2 = L1_2
        L2_2 = L1_2.OpenTopicDetail
        L4_2 = nil
        L5_2 = nil
        L6_2 = A0_2.MiWorkTopicIndex1
        L7_2 = A0_2.MiWorkTopicIndex2
        L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
        A0_2.MiWorkTopicIndex1 = nil
        A0_2.MiWorkTopicIndex2 = nil
    end
    else
      L2_2 = A0_2.MiWorkMoreMapDetailIndex1
      if L2_2 then
        L2_2 = A0_2.MiWorkMoreMapDetailIndex2
        if L2_2 then
          L3_2 = L1_2
          L2_2 = L1_2.OpenMoreMapDetail
          L4_2 = nil
          L5_2 = nil
          L6_2 = A0_2.MiWorkMoreMapDetailIndex1
          L7_2 = A0_2.MiWorkMoreMapDetailIndex2
          L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
          A0_2.MiWorkMoreMapDetailIndex1 = nil
          A0_2.MiWorkMoreMapDetailIndex2 = nil
        end
      end
    end
  end
end

JumpToNewMiniWorksUI = L29_1

function L29_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = print
  L1_2 = "[JumpCloud]MainMenuStage_Quit"
  L0_2(L1_2)
  L0_2 = GetRecordPkgManager
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.isRecordVideo
  L0_2 = L0_2(L1_2)
  if L0_2 == false then
    L0_2 = gb_HideLoadingFrame
    L0_2()
  end
  L0_2 = getglobal
  L1_2 = "BackgroundFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.GetAppId
  L0_2 = L0_2(L1_2)
  if L0_2 == 38 or L0_2 == 39 or L0_2 == 41 or L0_2 == 42 then
    L1_2 = SdkManager
    L2_2 = L1_2
    L1_2 = L1_2.setSdkFloatMenu
    L3_2 = 2
    L1_2(L2_2, L3_2)
  end
  L1_2 = AccountManager
  L1_2 = L1_2.account
  if L1_2 then
    L1_2 = AccountManager
    L1_2 = L1_2.account
    L2_2 = L1_2
    L1_2 = L1_2.flush
    L1_2(L2_2)
  end
end

MainMenuStage_Quit = L29_1

function L29_1()
  local L0_2, L1_2
  L0_2 = print
  L1_2 = "[JumpCloud]MainMenuStage_Reload"
  L0_2(L1_2)
end

MainMenuStage_Reload = L29_1
L29_1 = {}
L30_1 = "sounds/music/bgm1.ogg"
L31_1 = "sounds/music/bgm2.ogg"
L32_1 = "sounds/music/bgm3.ogg"
L33_1 = "sounds/music/bgm4.ogg"
L34_1 = "sounds/music/bgm5.ogg"
L35_1 = "sounds/music/bgm6.ogg"
L36_1 = "sounds/music/bgm7.ogg"
L37_1 = "sounds/music/bgm8.ogg"
L29_1[1] = L30_1
L29_1[2] = L31_1
L29_1[3] = L32_1
L29_1[4] = L33_1
L29_1[5] = L34_1
L29_1[6] = L35_1
L29_1[7] = L36_1
L29_1[8] = L37_1
L30_1 = {}
L31_1 = "ReopenRoomInvitePlayers"
L32_1 = nil
L30_1[L31_1] = L32_1
L31_1 = "StatisticsData"
L32_1 = {}
L33_1 = "InGame"
L34_1 = false
L32_1[L33_1] = L34_1
L33_1 = "MultiGameLabel"
L34_1 = 0
L32_1[L33_1] = L34_1
L33_1 = "GameLabel_9002"
L34_1 = 1
L32_1[L33_1] = L34_1
L30_1[L31_1] = L32_1
EnterSurviveGameInfo = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = isPlayingAtlmanMusic
  if not L0_2 then
    L0_2 = GetMusicManager
    L0_2 = L0_2()
    L1_2 = L0_2
    L0_2 = L0_2.StopMusic
    L0_2(L1_2)
  end
  L0_2 = -1
  LastBiomeType = L0_2
  L0_2 = 0
  L1_2 = 0
  L2_2 = CurWorld
  L3_2 = L2_2
  L2_2 = L2_2.getBGMusicMode
  L4_2 = L1_2
  L2_2, L3_2 = L2_2(L3_2, L4_2)
  L1_2 = L3_2
  L0_2 = L2_2
  if L0_2 == 2 then
    L2_2 = isPlayingAtlmanMusic
    if not L2_2 then
      L2_2 = GetMusicManager
      L2_2 = L2_2()
      L3_2 = L2_2
      L2_2 = L2_2.PlayMusic
      L4_2 = t_BGMusic
      L4_2 = L4_2[L1_2]
      L5_2 = true
      L2_2(L3_2, L4_2, L5_2)
    end
    L2_2 = t_BGMusic
    L2_2 = L2_2[L1_2]
    lastMusicName = L2_2
  else
    L2_2 = CurWorld
    L3_2 = L2_2
    L2_2 = L2_2.getOWID
    L2_2 = L2_2(L3_2)
    L3_2 = NewbieWorldId
    if L2_2 == L3_2 then
      L2_2 = GetMusicManager
      L2_2 = L2_2()
      L3_2 = L2_2
      L2_2 = L2_2.PlayMusic
      L4_2 = "sounds/music/bgm5.ogg"
      L5_2 = true
      L2_2(L3_2, L4_2, L5_2)
    else
      L2_2 = 10
      MusicFrequency = L2_2
    end
  end
end

PlayBGMusicByMainWorld = L30_1
L30_1 = {}
G_SurviveGame_InfoCache = L30_1

function L30_1()
  local L0_2, L1_2, L2_2
  L0_2 = {}
  G_SurviveGame_InfoCache = L0_2
  L0_2 = G_SurviveGame_InfoCache
  L1_2 = G_GetFromMapid
  L1_2 = L1_2()
  L0_2.fromowid = L1_2
  L0_2 = G_SurviveGame_InfoCache
  L1_2 = {}
  L2_2 = {}
  L1_2.ary = L2_2
  L2_2 = {}
  L1_2.map = L2_2
  L0_2.quit_funcs = L1_2
end

SurviveGame_Enter_InitInfoCache = L30_1

function L30_1()
  local L0_2, L1_2
  L0_2 = {}
  G_SurviveGame_InfoCache = L0_2
end

SurviveGame_Quit_ClearInfoCache = L30_1

function L30_1(A0_2)
  local L1_2, L2_2, L3_2
  L1_2 = type
  L2_2 = A0_2
  L1_2 = L1_2(L2_2)
  if L1_2 == "function" then
    L1_2 = G_SurviveGame_InfoCache
    L1_2 = L1_2.quit_funcs
    if L1_2 then
      L1_2 = G_SurviveGame_InfoCache
      L1_2 = L1_2.quit_funcs
      L1_2 = L1_2.map
      L2_2 = tostring
      L3_2 = A0_2
      L2_2 = L2_2(L3_2)
      L1_2 = L1_2[L2_2]
      if not L1_2 then
        L1_2 = G_SurviveGame_InfoCache
        L1_2 = L1_2.quit_funcs
        L1_2 = L1_2.map
        L2_2 = tostring
        L3_2 = A0_2
        L2_2 = L2_2(L3_2)
        L1_2[L2_2] = true
        L1_2 = table
        L1_2 = L1_2.insert
        L2_2 = G_SurviveGame_InfoCache
        L2_2 = L2_2.quit_funcs
        L2_2 = L2_2.ary
        L3_2 = A0_2
        L1_2(L2_2, L3_2)
      end
    end
  end
end

SurviveGame_AddQuitFunc = L30_1

function L30_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2
  L2_2 = G_SurviveGame_InfoCache
  L3_2 = tostring
  L4_2 = A0_2
  L3_2 = L3_2(L4_2)
  L2_2[L3_2] = A1_2
end

SurviveGame_AddCacheData = L30_1

function L30_1(A0_2)
  local L1_2, L2_2, L3_2
  L1_2 = G_SurviveGame_InfoCache
  L2_2 = tostring
  L3_2 = A0_2
  L2_2 = L2_2(L3_2)
  L1_2 = L1_2[L2_2]
  return L1_2
end

SurviveGame_GetCacheData = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2
  L0_2 = print
  L1_2 = "call SurviveGame_Enter============="
  L0_2(L1_2)
  L0_2 = pcall
  L1_2 = SurviveGame_Enter_InitInfoCache
  L0_2(L1_2)
  L0_2 = GetInst
  L1_2 = "LuaRequireMgr"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.MapLoadingRequire
  L0_2(L1_2)
  L0_2 = MiniUI_MessageCneter
  L0_2 = L0_2.IsShown
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = print
    L1_2 = "\232\191\155\229\133\165\230\184\184\230\136\143\229\144\142\229\133\179\233\151\173\230\182\136\230\129\175\228\184\173\229\191\131"
    L0_2(L1_2)
    L0_2 = MiniUI_MessageCneter
    L0_2 = L0_2.CloseUI
    L0_2()
  end
  L0_2 = getglobal
  L1_2 = "LoadingFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = gb_HideLoadingFrame
    L0_2()
  end
  L0_2 = false
  IsCustomGameEnd = L0_2
  L0_2 = GetInst
  L1_2 = "SocialHallDataMgr"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = GetInst
    L1_2 = "SocialHallDataMgr"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.InitSystem
    L0_2(L1_2)
  end
  L0_2 = InitInvitedReopenRoomData
  L0_2()
  L0_2 = LoadPlantTreeData
  L0_2()
  L0_2 = true
  IsCommended = L0_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if not L0_2 then
    L0_2 = getglobal
    L1_2 = "ArchiveGradeBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "ArchiveGradeFinishBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = CurWorld
  if L0_2 then
    L0_2 = CurWorld
    L1_2 = L0_2
    L0_2 = L0_2.getOWID
    L0_2 = L0_2(L1_2)
    L1_2 = NewbieWorldId
    if L0_2 ~= L1_2 then
      L0_2 = PlayAchievementBtnCanShow
      L0_2 = L0_2()
      if L0_2 then
        L0_2 = 1
        AchievementFrameType = L0_2
        L0_2 = true
        IsOpenTrack = L0_2
        L0_2 = AchievementMgr
        L1_2 = L0_2
        L0_2 = L0_2.setCurTrackID
        L2_2 = 0
        L0_2(L1_2, L2_2)
        L0_2 = getglobal
        L1_2 = "PlayAchievementBtnRewardTag"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.Hide
        L0_2(L1_2)
    end
  end
  else
    L0_2 = false
    IsOpenTrack = L0_2
  end
  L0_2 = 1
  L1_2 = MAX_SHORTCUT
  L2_2 = 1
  for L3_2 = L0_2, L1_2, L2_2 do
    L4_2 = getglobal
    L5_2 = "ToolShortcut"
    L6_2 = L3_2
    L7_2 = "Icon"
    L5_2 = L5_2 .. L6_2 .. L7_2
    L4_2 = L4_2(L5_2)
    L6_2 = L4_2
    L5_2 = L4_2.SetTextureHuires
    L7_2 = GetItemIconMgr
    L7_2 = L7_2()
    L8_2 = L7_2
    L7_2 = L7_2.getNullItemIcon
    L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L7_2(L8_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
  end
  L0_2 = getglobal
  L1_2 = "PlayMainFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  L0_2 = CurWorld
  L1_2 = L0_2
  L0_2 = L0_2.getOWID
  L0_2 = L0_2(L1_2)
  L1_2 = NewbieWorldId
  if L0_2 == L1_2 then
    L0_2 = NewbieWorldId_Enter
    L0_2()
  else
    L0_2 = CurWorld
    L1_2 = L0_2
    L0_2 = L0_2.isExtremityMode
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "ExtremityTipsFrame"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
    else
      L0_2 = CurWorld
      L1_2 = L0_2
      L0_2 = L0_2.getCurMapID
      L0_2 = L0_2(L1_2)
      if L0_2 ~= 2 then
        L0_2 = getglobal
        L1_2 = "ExtremityTipsFrame"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.Hide
        L0_2(L1_2)
      end
    end
    L0_2 = GetClientInfo
    L0_2 = L0_2()
    L1_2 = L0_2
    L0_2 = L0_2.isPC
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = AccountManager
      L1_2 = L0_2
      L0_2 = L0_2.getNoviceGuideState
      L2_2 = "guidekey"
      L0_2 = L0_2(L1_2, L2_2)
      if not L0_2 then
        L0_2 = 60
        GuideKeyountdown = L0_2
      end
    end
  end
  L0_2 = CurMainPlayer
  L1_2 = L0_2
  L0_2 = L0_2.getCurShortcut
  L0_2 = L0_2(L1_2)
  if L0_2 < 0 then
    L0_2 = CurMainPlayer
    L1_2 = L0_2
    L0_2 = L0_2.setCurShortcut
    L2_2 = 0
    L0_2(L1_2, L2_2)
  end
  L0_2 = getglobal
  L1_2 = "ChatContentText"
  L0_2 = L0_2(L1_2)
  L2_2 = L0_2
  L1_2 = L0_2.GetTextLines
  L1_2 = L1_2(L2_2)
  if 0 < L1_2 then
    L1_2 = getglobal
    L2_2 = "ChatContentFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  end
  L1_2 = RoomInteractiveData
  L2_2 = L1_2
  L1_2 = L1_2.Init
  L1_2(L2_2)
  L1_2 = PlayBGMusicByMainWorld
  L1_2()
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMultiPlayer
  L1_2 = L1_2(L2_2)
  if L1_2 == 0 then
    L1_2 = isEducationalVersion
    if not L1_2 then
      L1_2 = AccountManager
      L2_2 = L1_2
      L1_2 = L1_2.findWorldDesc
      L3_2 = CurWorld
      L4_2 = L3_2
      L3_2 = L3_2.getOWID
      L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L3_2(L4_2)
      L1_2 = L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
      if L1_2 then
        L2_2 = L1_2.realowneruin
        if 1 < L2_2 then
          L2_2 = L1_2.owneruin
          L3_2 = L1_2.realowneruin
          if L2_2 ~= L3_2 then
            L2_2 = RequestCheckMapsComment
            L3_2 = L1_2.fromowid
            L2_2(L3_2)
            L2_2 = check_wid2
            L3_2 = L1_2.fromowid
            L2_2, L3_2 = L2_2(L3_2)
            L4_2 = MapRewardClass
            L5_2 = L4_2
            L4_2 = L4_2.SetPlayWid
            L6_2 = L3_2
            L4_2(L5_2, L6_2)
            L4_2 = MapRewardClass
            L5_2 = L4_2
            L4_2 = L4_2.UpWidIntoCache
            L6_2 = 2
            L4_2(L5_2, L6_2)
            L4_2 = MapRewardClass
            L5_2 = L4_2
            L4_2 = L4_2.SetAuthorUin
            L6_2 = L1_2.realowneruin
            L4_2(L5_2, L6_2)
            L4_2 = MapRewardClass
            L5_2 = L4_2
            L4_2 = L4_2.SetNickName
            L6_2 = L1_2.realNickName
            L4_2(L5_2, L6_2)
          end
        end
      end
      L2_2 = MapRewardClass
      L3_2 = L2_2
      L2_2 = L2_2.SetMapsReward
      L4_2 = L1_2.fromowid
      L5_2 = L1_2.realowneruin
      L6_2 = L1_2.realNickName
      L7_2 = L1_2.ownerIconFrame
      L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
  end
  else
    L1_2 = IsRoomOwner
    L1_2 = L1_2()
    if not L1_2 then
      L1_2 = StatisticsTools
      L2_2 = L1_2
      L1_2 = L1_2.joinRoomSucceed
      L1_2(L2_2)
      L1_2 = SandboxLua
      L1_2 = L1_2.eventDispatcher
      L2_2 = L1_2
      L1_2 = L1_2.Emit
      L3_2 = nil
      L4_2 = "EVENT_SEND_COMMON_COMPETITION_ACTIVITY_PARAM"
      L5_2 = MNSandbox
      L5_2 = L5_2.SandboxContext
      L5_2 = L5_2()
      L6_2 = L5_2
      L5_2 = L5_2.SetData_Number
      L7_2 = "code"
      L8_2 = 0
      L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L5_2(L6_2, L7_2, L8_2)
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
    end
  end
  L1_2 = StatisticsNewWorldType
  if L1_2 == 1 then
    L1_2 = IsStatisticsEnterGame
    if not L1_2 then
      L1_2 = true
      IsStatisticsEnterGame = L1_2
  end
  else
    L1_2 = StatisticsNewWorldType
    if L1_2 == 2 then
      L1_2 = StatisticsTools
      L2_2 = L1_2
      L1_2 = L1_2.gameEvent
      L3_2 = "G000033"
      L1_2(L2_2, L3_2)
      L1_2 = 0
      StatisticsNewWorldType = L1_2
    end
  end
  L1_2 = refreshAdMarket
  L1_2()
  L1_2 = CurWorld
  L2_2 = L1_2
  L1_2 = L1_2.isGameMakerMode
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = {}
    t_CreateNewItemTag = L1_2
  end
  L1_2 = ClearExtractPropTag
  L1_2()
  L1_2 = InitGodModeItemIconLoadState
  L1_2()
  L1_2 = CurWorld
  L2_2 = L1_2
  L1_2 = L1_2.isGodMode
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = LoadCreateBackpackDef
    L1_2()
  end
  L1_2 = CurWorld
  L2_2 = L1_2
  L1_2 = L1_2.isGameMakerRunMode
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = EnterSurviveGameInfo
    L1_2 = L1_2.NeedInvite
    if L1_2 then
      L1_2 = EnterSurviveGameInfo
      L1_2 = L1_2.ReopenRoomInvitePlayers
      if L1_2 then
        L1_2 = 1
        L2_2 = EnterSurviveGameInfo
        L2_2 = L2_2.ReopenRoomInvitePlayers
        L2_2 = #L2_2
        L3_2 = 1
        for L4_2 = L1_2, L2_2, L3_2 do
          L5_2 = EnterSurviveGameInfo
          L5_2 = L5_2.ReopenRoomInvitePlayers
          L5_2 = L5_2[L4_2]
          L6_2 = AccountManager
          L7_2 = L6_2
          L6_2 = L6_2.route
          L8_2 = "InviteJoinRoom"
          L9_2 = L5_2
          L10_2 = {}
          L10_2.RoomState = "load_end"
          L11_2 = GetS
          L12_2 = 4888
          L11_2 = L11_2(L12_2)
          L10_2.Msg = L11_2
          L11_2 = EnterSurviveGameInfo
          L11_2 = L11_2.PassWorld
          L10_2.PassWorld = L11_2
          L6_2(L7_2, L8_2, L9_2, L10_2)
        end
        L1_2 = EnterSurviveGameInfo
        L1_2.ReopenRoomInvitePlayers = nil
        L1_2 = EnterSurviveGameInfo
        L1_2.NeedInvite = false
      end
    end
  end
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMultiPlayer
  L1_2 = L1_2(L2_2)
  if L1_2 == 2 then
    L1_2 = t_ad_data
    L1_2.onlineRoomFailNum = 0
  end
  L1_2 = GetInst
  L2_2 = "TeamupService"
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L3_2 = L1_2
    L2_2 = L1_2.IsInTeam
    L4_2 = AccountManager
    L5_2 = L4_2
    L4_2 = L4_2.getUin
    L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L4_2(L5_2)
    L2_2 = L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
    if L2_2 then
      L3_2 = L1_2
      L2_2 = L1_2.IsLeader
      L4_2 = AccountManager
      L5_2 = L4_2
      L4_2 = L4_2.getUin
      L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L4_2(L5_2)
      L2_2 = L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
      if L2_2 then
        L2_2 = false
        L3_2 = IsRoomOwner
        L3_2 = L3_2()
        if L3_2 then
          L3_2 = RoomInteractiveData
          L3_2 = L3_2.connect_mode
          if 2 == L3_2 then
            L4_2 = L1_2
            L3_2 = L1_2.NotifyMemberDoJoinGame
            L5_2 = RoomInteractiveData
            L5_2 = L5_2.curRoomName
            L6_2 = RoomInteractiveData
            L6_2 = L6_2.curRoomPW
            L7_2 = 2
            L3_2(L4_2, L5_2, L6_2, L7_2)
            L2_2 = true
        end
        else
          L3_2 = RentPermitCtrl
          L4_2 = L3_2
          L3_2 = L3_2.IsSelfPersonalQuickUpRentRoom
          L5_2 = true
          L3_2 = L3_2(L4_2, L5_2)
          if L3_2 then
            L3_2 = RentPermitCtrl
            L4_2 = L3_2
            L3_2 = L3_2.GetRentRoomOriDesc
            L3_2 = L3_2(L4_2)
            if not L3_2 then
              L3_2 = {}
            end
            L5_2 = L1_2
            L4_2 = L1_2.NotifyMemberDoJoinCloudGame
            L6_2 = RoomInteractiveData
            L6_2 = L6_2.curRoomName
            L7_2 = RoomInteractiveData
            L7_2 = L7_2.curRoomPW
            L8_2 = L3_2
            L4_2(L5_2, L6_2, L7_2, L8_2)
            L2_2 = true
          end
        end
        L3_2 = GetInst
        L4_2 = "SocialHallDataMgr"
        L3_2 = L3_2(L4_2)
        L4_2 = L3_2
        L3_2 = L3_2.EnterMapFinish
        L5_2 = true
        L3_2(L4_2, L5_2)
        if L2_2 then
          L3_2 = SurviveGame_AddQuitFunc
          
          function L4_2()
            local L0_3, L1_3
            L0_3 = GetInst
            L1_3 = "TeamupService"
            L0_3 = L0_3(L1_3)
            if L0_3 then
              L0_3 = GetInst
              L1_3 = "TeamupService"
              L0_3 = L0_3(L1_3)
              L1_3 = L0_3
              L0_3 = L0_3.GameQuit
              L0_3(L1_3)
            end
          end
          
          L3_2(L4_2)
        end
      end
    end
  end
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMultiPlayer
  L2_2 = L2_2(L3_2)
  if 0 < L2_2 then
    L2_2 = InitMultiPlayerInfoFrame
    L2_2()
  end
  L2_2 = t_autojump_service
  if L2_2 then
    L2_2 = t_autojump_service
    L2_2 = L2_2.play_together
    L2_2 = L2_2.anchorUin
    if 0 < L2_2 then
      L2_2 = t_autojump_service
      L2_2 = L2_2.play_together
      L2_2 = L2_2.OnRespPlayTogether
      L3_2 = "success"
      L2_2(L3_2)
    end
  end
  L2_2 = EnterSurviveGameInfo
  L2_2 = L2_2.StatisticsData
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getMultiPlayer
  L3_2 = L3_2(L4_2)
  if 0 < L3_2 then
    L3_2 = "multi"
    if L3_2 then
      goto lbl_443
    end
  end
  L3_2 = "single"
  ::lbl_443::
  L2_2.GameType = L3_2
  L2_2 = EnterSurviveGameInfo
  L2_2 = L2_2.StatisticsData
  L3_2 = GetGameMapDesc
  L3_2 = L3_2()
  L2_2.GameMode = L3_2
  L2_2 = EnterSurviveGameInfo
  L2_2 = L2_2.StatisticsData
  L3_2 = IsRoomOwner
  L3_2 = L3_2()
  if L3_2 then
    L3_2 = 1
    if L3_2 then
      goto lbl_459
    end
  end
  L3_2 = 0
  ::lbl_459::
  L2_2.Host = L3_2
  L2_2 = 0
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getCurWorldDesc
  L3_2 = L3_2(L4_2)
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getMultiPlayer
  L4_2 = L4_2(L5_2)
  if L4_2 ~= 0 then
    L4_2 = IsRoomOwner
    L4_2 = L4_2()
  end
  if L4_2 and L3_2 then
    L4_2 = L3_2.realowneruin
    L5_2 = AccountManager
    L6_2 = L5_2
    L5_2 = L5_2.getUin
    L5_2 = L5_2(L6_2)
    if L4_2 == L5_2 then
      L2_2 = 1
    end
  end
  L4_2 = EnterSurviveGameInfo
  L4_2 = L4_2.StatisticsData
  L4_2.OwnMap = L2_2
  L4_2 = EnterSurviveGameInfo
  L4_2 = L4_2.StatisticsData
  L4_2.GameLabel = nil
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getMultiPlayer
  L4_2 = L4_2(L5_2)
  if L4_2 == 0 and L3_2 then
    L4_2 = EnterSurviveGameInfo
    L4_2 = L4_2.StatisticsData
    L5_2 = L3_2.gameLabel
    L4_2.GameLabel = L5_2
  end
  L4_2 = EnterSurviveGameInfo
  L4_2 = L4_2.StatisticsData
  L4_2.GameLabel_9002 = 0
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getMultiPlayer
  L4_2 = L4_2(L5_2)
  if 0 < L4_2 then
    L4_2 = EnterSurviveGameInfo
    L4_2 = L4_2.StatisticsData
    L5_2 = RoomInteractiveData
    L5_2 = L5_2.cur_gameLabel
    L4_2.GameLabel_9002 = L5_2
  end
  L4_2 = EnterSurviveGameInfo
  L4_2 = L4_2.StatisticsData
  L4_2.OWID = 0
  if L3_2 then
    L4_2 = EnterSurviveGameInfo
    L4_2 = L4_2.StatisticsData
    L5_2 = L3_2.fromowid
    L4_2.OWID = L5_2
  end
  L4_2 = EnterSurviveGameInfo
  L4_2 = L4_2.StatisticsData
  L4_2.EnterTime = 0
  L4_2 = CalcEnterGameTime
  L4_2()
  L4_2 = ns_ma
  L4_2 = L4_2.play_map_report
  L4_2()
  L4_2 = CheckShowAdvert13
  L4_2()
  L4_2 = UpdateAdvert25Btn
  L4_2()
  L4_2 = RentPermitCtrl
  L5_2 = L4_2
  L4_2 = L4_2.ShowRentNoticePopup
  L4_2(L5_2)
  L4_2 = RecentlyCSRoom
  L4_2 = L4_2.AddCSRoomToRecently
  L4_2()
  L4_2 = false
  ShowFlyTipsFlag = L4_2
  L4_2 = GetInst
  L5_2 = "UIManager"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Open
  L6_2 = "WaterMark"
  L7_2 = {}
  L7_2.disableOperateUI = true
  L4_2(L5_2, L6_2, L7_2)
  L4_2 = SingleEditorFrame_Switch_New
  if L4_2 then
    L4_2 = GetInst
    L5_2 = "ModsLibEditorItemPartMgr"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.InitAvatorBtnInfo
    L6_2 = true
    L4_2(L5_2, L6_2)
  end
  L4_2 = JsBridge
  L5_2 = L4_2
  L4_2 = L4_2.OnBrowserClose
  L4_2(L5_2)
  L4_2 = ARMotionCapture
  L5_2 = L4_2
  L4_2 = L4_2.LoadLocalMapMotionData
  L4_2(L5_2)
  L4_2 = GetInst
  L5_2 = "UIManager"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.GetCtrl
  L6_2 = "BasicSettingItemSetting"
  L4_2 = L4_2(L5_2, L6_2)
  if L4_2 then
    L4_2 = GetInst
    L5_2 = "UIManager"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.GetCtrl
    L6_2 = "BasicSettingItemSetting"
    L4_2 = L4_2(L5_2, L6_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetUpdateItemDef
    L6_2 = true
    L4_2(L5_2, L6_2)
  end
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getRoleModel
  L4_2 = L4_2(L5_2)
  L5_2 = AccountManager
  L6_2 = L5_2
  L5_2 = L5_2.getAccountData
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.getGenuisLv
  L7_2 = L4_2
  L5_2 = L5_2(L6_2, L7_2)
  L6_2 = AccountManager
  L7_2 = L6_2
  L6_2 = L6_2.getRoleSkinModel
  L6_2 = L6_2(L7_2)
  L7_2 = DefMgr
  L8_2 = L7_2
  L7_2 = L7_2.getRoleDef
  L9_2 = L4_2
  L10_2 = L5_2
  L7_2 = L7_2(L8_2, L9_2, L10_2)
  if L6_2 == 0 and L7_2 then
    L8_2 = L7_2.ID
    if L8_2 ~= 10 then
      L8_2 = L7_2.ID
      if L8_2 ~= 11 then
        L8_2 = L7_2.ID
        if L8_2 ~= 12 then
          goto lbl_617
        end
      end
    end
    L8_2 = BattlePassEventReportB
    if L8_2 then
      L8_2 = BattlePassEventReportB
      L9_2 = "play_use_nini"
      L8_2(L9_2)
    end
  end
  ::lbl_617::
  L8_2 = BattlePassInitCreateModeTick
  if L8_2 then
    L8_2 = BattlePassInitCreateModeTick
    L8_2()
  end
  L8_2 = SFActivityMgr
  if L8_2 then
    L8_2 = CurWorld
    if L8_2 then
      L8_2 = 0
      L9_2 = CurWorld
      L10_2 = L9_2
      L9_2 = L9_2.isSurviveMode
      L9_2 = L9_2(L10_2)
      if L9_2 then
        L9_2 = CurWorld
        L10_2 = L9_2
        L9_2 = L9_2.isFreeMode
        L9_2 = L9_2(L10_2)
        if not L9_2 then
          L8_2 = 1
      end
      else
        L9_2 = CurWorld
        L10_2 = L9_2
        L9_2 = L9_2.isExtremityMode
        L9_2 = L9_2(L10_2)
        if L9_2 then
          L8_2 = 2
        end
      end
      if L8_2 ~= 0 then
        L9_2 = SFActivityMgr
        L9_2 = L9_2.enterWorld
        if L9_2 then
          L9_2 = SFActivityMgr
          L10_2 = L9_2
          L9_2 = L9_2.enterWorld
          L11_2 = AccountManager
          L12_2 = L11_2
          L11_2 = L11_2.getUin
          L11_2 = L11_2(L12_2)
          L12_2 = L8_2
          L9_2(L10_2, L11_2, L12_2)
        end
      end
    end
  end
  L8_2 = IsInHomeLandMap
  if L8_2 then
    L8_2 = IsInHomeLandMap
    L8_2 = L8_2()
    if L8_2 then
      L8_2 = GetInst
      L9_2 = "HomeLandDataManager"
      L8_2 = L8_2(L9_2)
      L9_2 = L8_2
      L8_2 = L8_2.SetFirstEntryGiftToShortcut
      L8_2(L9_2)
    end
  end
  L8_2 = RefreshAchievement
  L8_2()
  L8_2 = ResetTaskTrackFrame
  L8_2()
  L8_2 = ResetTaskTrackSys
  L8_2()
  L8_2 = OpenNewBPPersistentTaskInGame
  L8_2()
  L8_2 = gb_delayshow_AdventureGuideFrame
  if L8_2 then
    L8_2 = IsNewbieWorld
    L9_2 = WorldMgr
    L10_2 = L9_2
    L9_2 = L9_2.getWorldId
    L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L9_2(L10_2)
    L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
    if not L8_2 then
      L8_2 = getglobal
      L9_2 = "AdventureGuideFrame"
      L8_2 = L8_2(L9_2)
      L9_2 = L8_2
      L8_2 = L8_2.Show
      L8_2(L9_2)
      L8_2 = GetInst
      L9_2 = "MiniUIManager"
      L8_2 = L8_2(L9_2)
      if L8_2 then
        L8_2 = GetInst
        L9_2 = "MiniUIManager"
        L8_2 = L8_2(L9_2)
        L9_2 = L8_2
        L8_2 = L8_2.PushNoMvcUIViewTemplateToHistory
        L10_2 = "AdventureGuideFrame"
        L8_2(L9_2, L10_2)
      end
    end
    L8_2 = false
    gb_delayshow_AdventureGuideFrame = L8_2
  end
  L8_2 = IsStandAloneMode
  L8_2 = L8_2()
  if not L8_2 then
    L8_2 = pcall
    
    function L9_2()
      local L0_3, L1_3, L2_3
      L0_3 = threadpool
      L1_3 = L0_3
      L0_3 = L0_3.work
      
      function L2_3()
        local L0_4, L1_4
        L0_4 = GetInst
        L1_4 = "RecentlyDataManager"
        L0_4 = L0_4(L1_4)
        L1_4 = L0_4
        L0_4 = L0_4.updatePlayRecordData
        L0_4(L1_4)
      end
      
      L0_3(L1_3, L2_3)
    end
    
    L8_2(L9_2)
  end
  L8_2 = PlatformUtility
  L9_2 = L8_2
  L8_2 = L8_2.isDevBuild
  L8_2 = L8_2(L9_2)
  if L8_2 then
    L8_2 = ClientCurGame
    if nil == L8_2 then
      L8_2 = ShowGameTipsWithoutFilter
      L9_2 = string
      L9_2 = L9_2.format
      L10_2 = "\229\188\128\229\143\145\231\142\175\229\162\131:SurviveGame_Enter\228\184\173ClientCurGame\228\184\186nil\239\188\140\229\176\134\229\189\177\229\147\141\228\187\187\229\138\161\228\184\138\230\138\165"
      L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L9_2(L10_2)
      L8_2(L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
    end
    L8_2 = WorldMgr
    if nil == L8_2 then
      L8_2 = ShowGameTipsWithoutFilter
      L9_2 = string
      L9_2 = L9_2.format
      L10_2 = "\229\188\128\229\143\145\231\142\175\229\162\131:SurviveGame_Enter\228\184\173WorldMgr\228\184\186nil\239\188\140\229\176\134\229\189\177\229\147\141\228\187\187\229\138\161\228\184\138\230\138\165"
      L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L9_2(L10_2)
      L8_2(L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
    end
  end
  L8_2 = G_GetFromMapid
  L8_2 = L8_2()
  L9_2 = type
  L10_2 = L8_2
  L9_2 = L9_2(L10_2)
  if "number" == L9_2 then
    L9_2 = GetInst
    L10_2 = "UserTaskInterface"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.PlayerEnterGame
    L11_2 = L8_2
    L9_2(L10_2, L11_2)
    L9_2 = GetInst
    L10_2 = "UserTaskInterface"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.PlayerEnterMap
    L11_2 = L8_2
    L9_2(L10_2, L11_2)
  else
    L9_2 = GetInst
    L10_2 = "UserTaskInterface"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.PlayerEnterGame
    L9_2(L10_2)
    L9_2 = GetInst
    L10_2 = "UserTaskInterface"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.PlayerEnterMap
    L9_2(L10_2)
  end
  L9_2 = RequestHomeLandInfoAfterEnter
  L9_2()
  L9_2 = ZhaiYueActivity
  L10_2 = L9_2
  L9_2 = L9_2.TriggerPlayGame
  L9_2(L10_2)
  L9_2 = WeaponSkin_HelperModule
  if L9_2 then
    L9_2 = WeaponSkin_HelperModule
    L10_2 = L9_2
    L9_2 = L9_2.OnEnterWorld
    L9_2(L10_2)
  end
  L9_2 = MiniUI_SvrMapDetail
  if L9_2 then
    L9_2 = MiniUI_SvrMapDetail
    L9_2 = L9_2.CloseUI
    L9_2()
  end
  L9_2 = GetInst
  L10_2 = "ForceGuideStepControl"
  L9_2 = L9_2(L10_2)
  if L9_2 then
    L11_2 = L9_2
    L10_2 = L9_2.GetNeedForceGuide
    L10_2 = L10_2(L11_2)
    if L10_2 then
      L10_2 = GetInst
      L11_2 = "ForceGuideStepControl"
      L10_2 = L10_2(L11_2)
      L11_2 = L10_2
      L10_2 = L10_2.EnterGuide
      L10_2(L11_2)
      L11_2 = L9_2
      L10_2 = L9_2.SetNeedForceGuide
      L12_2 = false
      L10_2(L11_2, L12_2)
    end
  end
  L10_2 = RefreshStrengthConsumptionCfg
  L10_2()
  L10_2 = GetInst
  L11_2 = "UGCCommon"
  L10_2 = L10_2(L11_2)
  L11_2 = L10_2
  L10_2 = L10_2.EnterWorld
  L10_2(L11_2)
  L10_2 = RoomInteractiveData
  L11_2 = L10_2
  L10_2 = L10_2.IsSocialHallRoom
  L10_2, L11_2, L12_2 = L10_2(L11_2)
  if L10_2 then
    L13_2 = GetInst
    L14_2 = "SocialHallDataMgr"
    L13_2 = L13_2(L14_2)
    L14_2 = L13_2
    L13_2 = L13_2.AddJoinHistory
    L15_2 = L11_2
    L16_2 = L12_2
    L13_2(L14_2, L15_2, L16_2)
    L13_2 = SurviveGame_AddQuitFunc
    
    function L14_2()
      local L0_3, L1_3
      L0_3 = GetInst
      L1_3 = "SocialHallDataMgr"
      L0_3 = L0_3(L1_3)
      L1_3 = L0_3
      L0_3 = L0_3.ClearGameData
      L0_3(L1_3)
    end
    
    L13_2(L14_2)
  end
  L13_2 = NotifyInMapMgr
  if L13_2 then
    L13_2 = NotifyInMapMgr
    L13_2 = L13_2.StartEvent
    if L13_2 then
      L13_2 = NotifyInMapMgr
      L14_2 = L13_2
      L13_2 = L13_2.StartEvent
      L13_2(L14_2)
    end
  end
  L13_2 = threadpool
  L14_2 = L13_2
  L13_2 = L13_2.work
  
  function L15_2()
    local L0_3, L1_3, L2_3, L3_3, L4_3
    L0_3 = GetMapIdAndUin
    L0_3, L1_3 = L0_3()
    L2_3 = DoUpateStoreItem
    L3_3 = L1_3
    L4_3 = L0_3
    L2_3(L3_3, L4_3)
  end
  
  L13_2(L14_2, L15_2)
  L13_2 = ReportGameStart_Success
  if L13_2 then
    L13_2 = ReportGameStart_Success
    L13_2()
  end
end

SurviveGame_Enter = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2
  L0_2 = LuaConstants
  if L0_2 then
    L0_2 = WorldMgr
    if L0_2 then
      goto lbl_8
    end
  end
  do return end
  ::lbl_8::
  L0_2 = 1
  L1_2 = WorldMgr
  L2_2 = L1_2
  L1_2 = L1_2.isEasyMode
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L0_2 = 2
  else
    L1_2 = WorldMgr
    L2_2 = L1_2
    L1_2 = L1_2.isSurviveMode
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L0_2 = 1
    end
  end
  L1_2 = LuaConstants
  L2_2 = L1_2
  L1_2 = L1_2.get
  L1_2 = L1_2(L2_2)
  L1_2 = L1_2.strengthConsumptionCfg
  L2_2 = ipairs
  L3_2 = L1_2
  L2_2, L3_2, L4_2 = L2_2(L3_2)
  for L5_2, L6_2 in L2_2, L3_2, L4_2 do
    if L0_2 == L5_2 then
      L7_2 = LuaInterface
      L8_2 = L7_2
      L7_2 = L7_2.get_lua_const
      L7_2 = L7_2(L8_2)
      L8_2 = pairs
      L9_2 = L6_2
      L8_2, L9_2, L10_2 = L8_2(L9_2)
      for L11_2, L12_2 in L8_2, L9_2, L10_2 do
        L7_2[L11_2] = L12_2
      end
    end
  end
end

RefreshStrengthConsumptionCfg = L30_1

function L30_1()
  local L0_2, L1_2
end

RefreshAchievement = L30_1

function L30_1()
  local L0_2, L1_2
  L0_2 = ShowFlyTipsFlag
  if not L0_2 then
    L0_2 = true
    ShowFlyTipsFlag = L0_2
  end
end

ShowFlyTips = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = print
  L1_2 = "CheckShowAdvert13:"
  L0_2(L1_2)
  L0_2 = CurWorld
  L1_2 = L0_2
  L0_2 = L0_2.getOWID
  L0_2 = L0_2(L1_2)
  L1_2 = NewbieWorldId
  if L0_2 ~= L1_2 then
    L0_2 = CurWorld
    L1_2 = L0_2
    L0_2 = L0_2.getOWID
    L0_2 = L0_2(L1_2)
    L1_2 = NewbieWorldId2
    if L0_2 ~= L1_2 then
      goto lbl_17
    end
  end
  do return end
  ::lbl_17::
  L0_2 = IsRoomClient
  L0_2 = L0_2()
  if not L0_2 then
    L0_2 = AccountManager
    L1_2 = L0_2
    L0_2 = L0_2.getMultiPlayer
    L0_2 = L0_2(L1_2)
    if L0_2 ~= 0 then
      goto lbl_34
    end
  end
  L0_2 = print
  L1_2 = "ok"
  L0_2(L1_2)
  L0_2 = threadpool
  L1_2 = L0_2
  L0_2 = L0_2.delay
  L2_2 = 0.2
  
  function L3_2()
    local L0_3, L1_3, L2_3, L3_3
    L0_3 = AdvertCommonHandle
    L1_3 = L0_3
    L0_3 = L0_3.ShowAdvert
    L2_3 = 13
    L3_3 = ADVERT_PLAYTYPE
    L3_3 = L3_3.AUTOSHOW
    L0_3(L1_3, L2_3, L3_3)
  end
  
  L0_2(L1_2, L2_2, L3_2)
  ::lbl_34::
end

CheckShowAdvert13 = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L0_2 = print
  L1_2 = "ShowAdvert25Btn:"
  L0_2(L1_2)
  L0_2 = "PlayMainFrameAdvert25Btn"
  L1_2 = getglobal
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = L0_2
  L4_2 = "Desc"
  L3_2 = L3_2 .. L4_2
  L2_2 = L2_2(L3_2)
  L4_2 = L1_2
  L3_2 = L1_2.Hide
  L3_2(L4_2)
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getMultiPlayer
  L3_2 = L3_2(L4_2)
  if L3_2 ~= 0 then
    return
  end
  L3_2 = CurWorld
  L4_2 = L3_2
  L3_2 = L3_2.isGodMode
  L3_2 = L3_2(L4_2)
  if L3_2 then
    return
  end
  L3_2 = CurWorld
  L4_2 = L3_2
  L3_2 = L3_2.getOWID
  L3_2 = L3_2(L4_2)
  L4_2 = NewbieWorldId
  if L3_2 ~= L4_2 then
    L3_2 = CurWorld
    L4_2 = L3_2
    L3_2 = L3_2.getOWID
    L3_2 = L3_2(L4_2)
    L4_2 = NewbieWorldId2
    if L3_2 ~= L4_2 then
      goto lbl_40
    end
  end
  do return end
  ::lbl_40::
  L3_2 = CurWorld
  if L3_2 then
    L3_2 = CurWorld
    L4_2 = L3_2
    L3_2 = L3_2.isSurviveMode
    L3_2 = L3_2(L4_2)
    if not L3_2 then
      L3_2 = CurWorld
      L4_2 = L3_2
      L3_2 = L3_2.isExtremityMode
      L3_2 = L3_2(L4_2)
      if not L3_2 then
        L3_2 = CurWorld
        L4_2 = L3_2
        L3_2 = L3_2.isCreateRunMode
        L3_2 = L3_2(L4_2)
        if not L3_2 then
          goto lbl_150
        end
      end
    end
    L3_2 = 25
    L4_2 = t_ad_data
    L4_2 = L4_2.canShow
    L5_2 = L3_2
    L4_2 = L4_2(L5_2)
    if L4_2 then
      L4_2 = AdvertCommonHandle
      L5_2 = L4_2
      L4_2 = L4_2.ProbabilityShow
      L6_2 = L3_2
      L4_2 = L4_2(L5_2, L6_2)
      if L4_2 then
        L4_2 = print
        L5_2 = "UpdateAdvert25Btn:probability ok"
        L4_2(L5_2)
        L4_2 = AccountManager
        L5_2 = L4_2
        L4_2 = L4_2.ad_position_info
        L6_2 = L3_2
        L4_2 = L4_2(L5_2, L6_2)
        if L4_2 then
          L5_2 = L4_2.extra
          if L5_2 then
            L5_2 = L4_2.extra
            L5_2 = L5_2.reward_id
            if L5_2 then
              L5_2 = L4_2.num_total
              if L5_2 then
                L5_2 = print
                L6_2 = "UpdateAdvert25Btn:ad_info ok"
                L5_2(L6_2)
                L5_2 = L4_2.finish
                if L5_2 then
                  L5_2 = L4_2.finish
                  L5_2 = L5_2.count
                  if L5_2 then
                    goto lbl_101
                  end
                end
                L5_2 = 0
                ::lbl_101::
                L6_2 = L4_2.num_total
                if not L6_2 then
                  L6_2 = 0
                end
                L7_2 = GetS
                L8_2 = 100598
                L7_2 = L7_2(L8_2)
                L8_2 = "("
                L9_2 = L5_2
                L10_2 = "/"
                L11_2 = L6_2
                L12_2 = ")"
                L7_2 = L7_2 .. L8_2 .. L9_2 .. L10_2 .. L11_2 .. L12_2
                L8_2 = print
                L9_2 = "UpdateAdvert25Btn:text = "
                L10_2 = L7_2
                L8_2(L9_2, L10_2)
                L8_2 = AdvertCommonHandle
                L9_2 = L8_2
                L8_2 = L8_2.GetRewardID
                L10_2 = L3_2
                L8_2 = L8_2(L9_2, L10_2)
                L9_2 = SetItemIcon
                L10_2 = getglobal
                L11_2 = L0_2
                L12_2 = "Icon"
                L11_2 = L11_2 .. L12_2
                L10_2 = L10_2(L11_2)
                L11_2 = L8_2
                L9_2(L10_2, L11_2)
                L10_2 = L1_2
                L9_2 = L1_2.Show
                L9_2(L10_2)
                L10_2 = L2_2
                L9_2 = L2_2.SetText
                L11_2 = L7_2
                L9_2(L10_2, L11_2)
                if L5_2 >= L6_2 then
                  L10_2 = L1_2
                  L9_2 = L1_2.Disable
                  L11_2 = false
                  L9_2(L10_2, L11_2)
                else
                  L10_2 = L1_2
                  L9_2 = L1_2.Enable
                  L11_2 = false
                  L9_2(L10_2, L11_2)
                end
                L9_2 = AD_StandReportEventShow
                L10_2 = CurWorld
                L11_2 = L10_2
                L10_2 = L10_2.getOWID
                L10_2 = L10_2(L11_2)
                L11_2 = 25
                L9_2(L10_2, L11_2)
              end
            end
          end
        end
      end
    end
  end
  ::lbl_150::
end

UpdateAdvert25Btn = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 25832
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
    return
  end
  L0_2 = 25
  L1_2 = AdvertCommonHandle
  L2_2 = L1_2
  L1_2 = L1_2.ShowAdvert
  L3_2 = L0_2
  L4_2 = ADVERT_PLAYTYPE
  L4_2 = L4_2.CLICK2SHOW
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = GetFromMapid
  L1_2 = L1_2()
  if not L1_2 then
    L1_2 = "0"
  end
  L2_2 = AD_StandReportEventShow
  L3_2 = L1_2
  L4_2 = 25
  L5_2 = true
  L2_2(L3_2, L4_2, L5_2)
end

PlayMainFrameAdvert25Btn_OnClick = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.isMobile
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = GetSceneName
    L0_2 = L0_2()
    L1_2 = 0
    L2_2 = ClientCurGame
    if L2_2 then
      L2_2 = ClientCurGame
      L3_2 = L2_2
      L2_2 = L2_2.isInGame
      L2_2 = L2_2(L3_2)
      if L2_2 then
        L2_2 = GetIWorldConfig
        L2_2 = L2_2()
        L3_2 = L2_2
        L2_2 = L2_2.getGameData
        L4_2 = "view_distance"
        L2_2 = L2_2(L3_2, L4_2)
        L1_2 = L2_2
      end
    end
  end
end

TApmMarkLevelLoad = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = ClientCurGame
  if L0_2 then
    L0_2 = ClientCurGame
    L1_2 = L0_2
    L0_2 = L0_2.isInGame
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = CurWorld
      L1_2 = L0_2
      L0_2 = L0_2.getOWID
      L0_2 = L0_2(L1_2)
      L1_2 = NewbieWorldId
      if L0_2 == L1_2 then
        L0_2 = "NewbieWorld"
        return L0_2
      else
        L0_2 = ""
        L1_2 = CurWorld
        L2_2 = L1_2
        L1_2 = L1_2.isSurviveMode
        L1_2 = L1_2(L2_2)
        if not L1_2 then
          L1_2 = CurWorld
          L2_2 = L1_2
          L1_2 = L1_2.isExtremityMode
          L1_2 = L1_2(L2_2)
          if not L1_2 then
            goto lbl_33
          end
        end
        L1_2 = L0_2
        L2_2 = "SurviveMode"
        L0_2 = L1_2 .. L2_2
        goto lbl_68
        ::lbl_33::
        L1_2 = CurWorld
        L2_2 = L1_2
        L1_2 = L1_2.isCreativeMode
        L1_2 = L1_2(L2_2)
        if L1_2 then
          L1_2 = L0_2
          L2_2 = "CreateMode"
          L0_2 = L1_2 .. L2_2
        else
          L1_2 = CurWorld
          L2_2 = L1_2
          L1_2 = L1_2.isCreateRunMode
          L1_2 = L1_2(L2_2)
          if L1_2 then
            L1_2 = L0_2
            L2_2 = "CreateRunMode"
            L0_2 = L1_2 .. L2_2
          else
            L1_2 = CurWorld
            L2_2 = L1_2
            L1_2 = L1_2.isGameMakerMode
            L1_2 = L1_2(L2_2)
            if L1_2 then
              L1_2 = L0_2
              L2_2 = "GameMakerMode"
              L0_2 = L1_2 .. L2_2
            else
              L1_2 = CurWorld
              L2_2 = L1_2
              L1_2 = L1_2.isGameMakerRunMode
              L1_2 = L1_2(L2_2)
              if L1_2 then
                L1_2 = L0_2
                L2_2 = "GameMakerRunMode"
                L0_2 = L1_2 .. L2_2
              end
            end
          end
        end
        ::lbl_68::
        L1_2 = AccountManager
        L2_2 = L1_2
        L1_2 = L1_2.getMultiPlayer
        L1_2 = L1_2(L2_2)
        if L1_2 == 0 then
          L2_2 = L0_2
          L3_2 = "_StandAlone"
          L0_2 = L2_2 .. L3_2
        elseif L1_2 == 2 then
          L2_2 = L0_2
          L3_2 = "_Client"
          L0_2 = L2_2 .. L3_2
        else
          L2_2 = L0_2
          L3_2 = "_Host"
          L0_2 = L2_2 .. L3_2
        end
        L2_2 = 0
        L3_2 = CurMainPlayer
        if L3_2 then
          L3_2 = CurMainPlayer
          L4_2 = L3_2
          L3_2 = L3_2.getSurviveDay
          L3_2 = L3_2(L4_2)
          L2_2 = L3_2
          if L2_2 <= 2 then
            L3_2 = L0_2
            L4_2 = "_2Days"
            L0_2 = L3_2 .. L4_2
          elseif L2_2 <= 5 then
            L3_2 = L0_2
            L4_2 = "_5Days"
            L0_2 = L3_2 .. L4_2
          elseif L2_2 <= 10 then
            L3_2 = L0_2
            L4_2 = "_10Days"
            L0_2 = L3_2 .. L4_2
          elseif L2_2 <= 30 then
            L3_2 = L0_2
            L4_2 = "_30Days"
            L0_2 = L3_2 .. L4_2
          else
            L3_2 = L0_2
            L4_2 = "_MoreThan30Days"
            L0_2 = L3_2 .. L4_2
          end
        end
        return L0_2
      end
  end
  else
    L0_2 = "MainMenuStage"
    return L0_2
  end
end

GetSceneName = L30_1

function L30_1()
  local L0_2, L1_2, L2_2
  L0_2 = threadpool
  L1_2 = L0_2
  L0_2 = L0_2.work
  
  function L2_2()
    local L0_3, L1_3, L2_3, L3_3
    while true do
      L0_3 = threadpool
      L1_3 = L0_3
      L0_3 = L0_3.wait
      L2_3 = "InGame"
      L3_3 = 1
      L0_3 = L0_3(L1_3, L2_3, L3_3)
      L1_3 = ErrorCode
      L1_3 = L1_3.TIMEOUT
      if L0_3 == L1_3 then
        L1_3 = EnterSurviveGameInfo
        L1_3 = L1_3.StatisticsData
        L2_3 = EnterSurviveGameInfo
        L2_3 = L2_3.StatisticsData
        L2_3 = L2_3.EnterTime
        L2_3 = L2_3 + 1
        L1_3.EnterTime = L2_3
      else
        break
      end
    end
  end
  
  L0_2(L1_2, L2_2)
end

CalcEnterGameTime = L30_1
L30_1 = {}
g_tStatictisSurviveGameTime = L30_1

function L30_1(A0_2, A1_2, A2_2, A3_2, A4_2, A5_2)
  local L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L6_2 = 1
  L7_2 = g_tStatictisSurviveGameTime
  L7_2 = #L7_2
  L8_2 = 1
  for L9_2 = L6_2, L7_2, L8_2 do
    L10_2 = g_tStatictisSurviveGameTime
    L10_2 = L10_2[L9_2]
    L10_2 = L10_2.WorldId
    if L10_2 == A0_2 then
      L10_2 = g_tStatictisSurviveGameTime
      L10_2 = L10_2[L9_2]
      L10_2 = L10_2.MapId
      if L10_2 == A1_2 then
        L10_2 = g_tStatictisSurviveGameTime
        L10_2 = L10_2[L9_2]
        L11_2 = g_tStatictisSurviveGameTime
        L11_2 = L11_2[L9_2]
        L11_2 = L11_2.Time
        L11_2 = L11_2 + 1
        L10_2.Time = L11_2
        return
      end
    end
  end
  L6_2 = table
  L6_2 = L6_2.insert
  L7_2 = g_tStatictisSurviveGameTime
  L8_2 = {}
  L8_2.WorldId = A0_2
  L8_2.MapId = A1_2
  L8_2.OwnMap = A2_2
  L8_2.ActiveDays = A3_2
  L8_2.WorldType = A4_2
  L8_2.GameType = A5_2
  L8_2.Time = 1
  L6_2(L7_2, L8_2)
end

AddStatictisSurviveGameTime = L30_1

function L30_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = print
  L1_2 = "map id is "
  L2_2 = CurWorld
  L3_2 = L2_2
  L2_2 = L2_2.getOWID
  L2_2, L3_2 = L2_2(L3_2)
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = print
  L1_2 = "EnterSurviveGameInfo.StatisticsData.EnterTime"
  L2_2 = EnterSurviveGameInfo
  L2_2 = L2_2.StatisticsData
  L2_2 = L2_2.EnterTime
  L0_2(L1_2, L2_2)
  L0_2 = ActivityManager
  L1_2 = L0_2
  L0_2 = L0_2.TriggerOnLine
  L0_2(L1_2)
end

function L31_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2
  L0_2 = ReportGameExit_Success
  L0_2()
  L0_2 = print
  L1_2 = "[JumpCloud]SurviveGame_Quit"
  L0_2(L1_2)
  L0_2 = GetInst
  L1_2 = "actionExpressionManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.CloseActionExpression
  L0_2(L1_2)
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetUI
  L2_2 = "MiniUIComposeMain"
  L0_2 = L0_2(L1_2, L2_2)
  if not L0_2 then
    L1_2 = threadpool
    L2_2 = L1_2
    L1_2 = L1_2.work
    
    function L3_2()
      local L0_3, L1_3, L2_3
      L0_3 = GetInst
      L1_3 = "MiniUIManager"
      L0_3 = L0_3(L1_3)
      L1_3 = L0_3
      L0_3 = L0_3.CloseUI
      L2_3 = "MiniUIComposeMain"
      L0_3(L1_3, L2_3)
    end
    
    L1_2(L2_2, L3_2)
  end
  L1_2 = getglobal
  L2_2 = "PlayMainFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Hide
  L1_2(L2_2)
  L1_2 = GetInst
  L2_2 = "MiniUIManager"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.CloseUI
  L3_2 = "DeathFrameAutoGen"
  L4_2 = true
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = pcall
  
  function L2_2()
    local L0_3, L1_3
    L0_3 = RoomInteractiveData
    L0_3 = L0_3.RoomInfoMgr
    L1_3 = L0_3
    L0_3 = L0_3.Clean
    L0_3(L1_3)
  end
  
  L1_2(L2_2)
  L1_2 = true
  AutoOpenPlayerInfo = L1_2
  L1_2 = GetInst
  L2_2 = "TeamVocieManage"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.isInTeamVocieRoom
  L1_2 = L1_2(L2_2)
  if not L1_2 then
    L2_2 = InformFrameClearVoiceInformPlayerList
    if L2_2 then
      L2_2 = InformFrameClearVoiceInformPlayerList
      L2_2()
    end
  end
  L2_2 = YouMeVoiceMgr
  if L2_2 then
    L2_2 = YouMeVoiceMgr
    L3_2 = L2_2
    L2_2 = L2_2.QuitMap
    L4_2 = L1_2
    L2_2(L3_2, L4_2)
  end
  L2_2 = GetInst
  L3_2 = "SpringFestivalManager"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "SpringFestivalManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.SendInfo
    L2_2(L3_2)
  end
  L2_2 = SFActivityMgr
  if L2_2 then
    L2_2 = SFActivityMgr
    L2_2 = L2_2.leaveWorld
    if L2_2 then
      L2_2 = SFActivityMgr
      L3_2 = L2_2
      L2_2 = L2_2.leaveWorld
      L2_2(L3_2)
    end
  end
  L2_2 = GetClientInfo
  L2_2 = L2_2()
  L3_2 = L2_2
  L2_2 = L2_2.getApiId
  L2_2 = L2_2(L3_2)
  if L2_2 == 38 or L2_2 == 39 or L2_2 == 41 or L2_2 == 42 then
    L3_2 = SdkManager
    L4_2 = L3_2
    L3_2 = L3_2.setSdkFloatMenu
    L5_2 = 1
    L3_2(L4_2, L5_2)
  end
  L3_2 = 1
  L4_2 = g_tStatictisSurviveGameTime
  L4_2 = #L4_2
  L5_2 = 1
  for L6_2 = L3_2, L4_2, L5_2 do
    L7_2 = g_tStatictisSurviveGameTime
    L7_2 = L7_2[L6_2]
    L8_2 = statisticsGameEvent
    L9_2 = 30009
    L10_2 = "%lld"
    L11_2 = L7_2.WorldId
    L12_2 = "%d"
    L13_2 = L7_2.MapId
    L14_2 = "%d"
    L15_2 = L7_2.OwnMap
    L16_2 = "%d"
    L17_2 = L7_2.ActiveDays
    L18_2 = "%d"
    L19_2 = L7_2.WorldType
    L20_2 = "%d"
    L21_2 = L7_2.Time
    L22_2 = "%s"
    L23_2 = L7_2.GameType
    L8_2(L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2)
  end
  L3_2 = {}
  g_tStatictisSurviveGameTime = L3_2
  L3_2 = threadpool
  L4_2 = L3_2
  L3_2 = L3_2.work
  
  function L5_2()
    local L0_3, L1_3, L2_3
    L0_3 = threadpool
    L1_3 = L0_3
    L0_3 = L0_3.wait
    L2_3 = 2
    L0_3(L1_3, L2_3)
    L0_3 = getglobal
    L1_3 = "ChatContentText"
    L0_3 = L0_3(L1_3)
    L2_3 = L0_3
    L1_3 = L0_3.Clear
    L1_3(L2_3)
    L2_3 = L0_3
    L1_3 = L0_3.clearHistory
    L1_3(L2_3)
  end
  
  L3_2(L4_2, L5_2)
  L3_2 = EnterSurviveGameInfo
  L3_2 = L3_2.StatisticsData
  if L3_2 then
    L3_2 = EnterSurviveGameInfo
    L3_2 = L3_2.StatisticsData
    L3_2 = L3_2.EnterTime
    L4_2 = threadpool
    L5_2 = L4_2
    L4_2 = L4_2.waitting
    L6_2 = "InGame"
    L4_2 = L4_2(L5_2, L6_2)
    if L4_2 then
      L4_2 = threadpool
      L5_2 = L4_2
      L4_2 = L4_2.notify
      L6_2 = "InGame"
      L7_2 = ErrorCode
      L7_2 = L7_2.FAILED
      L4_2(L5_2, L6_2, L7_2)
    end
    L4_2 = print
    L5_2 = "kekeke SurviveGame_Quit totalTime:"
    L6_2 = L3_2
    L4_2(L5_2, L6_2)
    if L3_2 and 0 <= L3_2 and L3_2 <= 86400 then
      L4_2 = 0
      L5_2 = AccountManager
      L5_2 = L5_2.get_active_days
      if L5_2 then
        L5_2 = AccountManager
        L6_2 = L5_2
        L5_2 = L5_2.get_active_days
        L5_2 = L5_2(L6_2)
        L4_2 = L5_2
        if 15 <= L4_2 then
          L4_2 = 3
        elseif 8 <= L4_2 then
          L4_2 = 2
        elseif 2 <= L4_2 then
          L4_2 = 1
        else
          L4_2 = 0
        end
      end
      L5_2 = EnterSurviveGameInfo
      L5_2 = L5_2.StatisticsData
      L5_2 = L5_2.GameType
      if L5_2 == "single" then
        L5_2 = EnterSurviveGameInfo
        L5_2 = L5_2.StatisticsData
        L5_2 = L5_2.OwnMap
        if L5_2 == 1 then
          L5_2 = 0
          L6_2 = AccountManager
          L7_2 = L6_2
          L6_2 = L6_2.findWorldDesc
          L8_2 = CurWorld
          L9_2 = L8_2
          L8_2 = L8_2.getOWID
          L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2 = L8_2(L9_2)
          L6_2 = L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2)
          if L6_2 then
            L5_2 = L6_2.worldid
          end
          L7_2 = statisticsGameEvent
          L8_2 = 9000
          L9_2 = "%s"
          L10_2 = EnterSurviveGameInfo
          L10_2 = L10_2.StatisticsData
          L10_2 = L10_2.GameMode
          L11_2 = "%d"
          L12_2 = L4_2
          L13_2 = "%d"
          L14_2 = L3_2
          L15_2 = "%d"
          L16_2 = L5_2
          L7_2(L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
        else
          L5_2 = EnterSurviveGameInfo
          L5_2 = L5_2.StatisticsData
          L5_2 = L5_2.GameLabel
          if L5_2 then
            L5_2 = EnterSurviveGameInfo
            L5_2 = L5_2.StatisticsData
            L5_2 = L5_2.OWID
            if 0 < L5_2 then
              L5_2 = statisticsGameEvent
              L6_2 = 9001
              L7_2 = "%d"
              L8_2 = EnterSurviveGameInfo
              L8_2 = L8_2.StatisticsData
              L8_2 = L8_2.GameLabel
              L9_2 = "%d"
              L10_2 = L4_2
              L11_2 = "%d"
              L12_2 = L3_2
              L13_2 = "%lld"
              L14_2 = EnterSurviveGameInfo
              L14_2 = L14_2.StatisticsData
              L14_2 = L14_2.OWID
              L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2)
            else
              L5_2 = statisticsGameEvent
              L6_2 = 9001
              L7_2 = "%d"
              L8_2 = EnterSurviveGameInfo
              L8_2 = L8_2.StatisticsData
              L8_2 = L8_2.GameLabel
              L9_2 = "%d"
              L10_2 = L4_2
              L11_2 = "%d"
              L12_2 = L3_2
              L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
            end
          end
        end
      else
        L5_2 = EnterSurviveGameInfo
        L5_2 = L5_2.StatisticsData
        L5_2 = L5_2.GameLabel_9002
        if not L5_2 then
          L5_2 = 0
        end
        L6_2 = print
        L7_2 = "GameLabel_9002: "
        L8_2 = L5_2
        L6_2(L7_2, L8_2)
        L6_2 = 0
        L7_2 = 0
        L8_2 = IsRoomClient
        L8_2 = L8_2()
        if not L8_2 then
          L8_2 = AccountManager
          L9_2 = L8_2
          L8_2 = L8_2.findWorldDesc
          L10_2 = CurWorld
          L11_2 = L10_2
          L10_2 = L10_2.getOWID
          L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2 = L10_2(L11_2)
          L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2)
          if not L8_2 then
            goto lbl_305
          end
          L9_2 = L8_2.fromowid
          if L9_2 then
            L9_2 = L8_2.fromowid
            if L9_2 ~= 0 then
              L6_2 = L8_2.fromowid
          end
          else
            L6_2 = L8_2.worldid
          end
          L9_2 = L8_2.open
          if L9_2 == 0 then
            L7_2 = 2
          else
            L9_2 = L8_2.open
            if L9_2 == 1 then
              L9_2 = L8_2.OpenSvr
              if L9_2 == 0 then
                goto lbl_297
              end
            end
            L9_2 = L8_2.OpenSvr
            if L9_2 == 9 then
              ::lbl_297::
              L7_2 = 3
            else
              L9_2 = L8_2.open
              if L9_2 == 2 then
                L7_2 = 1
              end
            end
          end
        else
          L6_2 = DeveloperFromOwid
        end
        ::lbl_305::
        if not L6_2 or 0 == L6_2 then
          L8_2 = G_SurviveGame_InfoCache
          L8_2 = L8_2.fromowid
          L6_2 = L8_2 or L6_2
          if not L8_2 then
            L6_2 = 0
          end
        end
        L8_2 = mIsLanRoom
        if L8_2 then
          L8_2 = 2
          if L8_2 then
            goto lbl_321
          end
        end
        L8_2 = 1
        ::lbl_321::
        L9_2 = GetCurrentCSRoomId
        L10_2 = true
        L9_2 = L9_2(L10_2)
        if L9_2 ~= "" then
          L8_2 = 3
        end
        L10_2 = print
        L11_2 = "SurviveGame_Quit(): fromowid"
        L12_2 = tostring
        L13_2 = L6_2
        L12_2 = L12_2(L13_2)
        L11_2 = L11_2 .. L12_2
        L10_2(L11_2)
        L10_2 = statisticsGameEventNew
        L11_2 = 9002
        L12_2 = L5_2
        L13_2 = EnterSurviveGameInfo
        L13_2 = L13_2.StatisticsData
        L13_2 = L13_2.Host
        L14_2 = EnterSurviveGameInfo
        L14_2 = L14_2.StatisticsData
        L14_2 = L14_2.OwnMap
        L15_2 = L4_2
        L16_2 = L3_2
        L17_2 = L6_2
        L18_2 = L8_2
        L19_2 = L9_2
        L20_2 = IsArchiveMapCollaborationMode
        L20_2 = L20_2()
        if L20_2 then
          L20_2 = 1
          if L20_2 then
            goto lbl_356
          end
        end
        L20_2 = 0
        ::lbl_356::
        L21_2 = L7_2
        L22_2 = EnterSurviveGameInfo
        L22_2 = L22_2.StatisticsData
        L22_2 = L22_2.GameMode
        L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2)
      end
    end
  end
  L3_2 = RoomInteractiveData
  L3_2.curRoomPW = ""
  L3_2 = ResourceCenterNewVersionSwitch
  if L3_2 then
    L3_2 = GetInst
    L4_2 = "UIManager"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.GetCtrl
    L5_2 = "ResourceCenter"
    L3_2 = L3_2(L4_2, L5_2)
    if L3_2 then
      L3_2 = GetInst
      L4_2 = "UIManager"
      L3_2 = L3_2(L4_2)
      L4_2 = L3_2
      L3_2 = L3_2.GetCtrl
      L5_2 = "ResourceCenter"
      L3_2 = L3_2(L4_2, L5_2)
      L4_2 = L3_2
      L3_2 = L3_2.clearMapNewAddModel
      L3_2(L4_2)
    end
  else
    L3_2 = clearMapNewAddModel
    L3_2()
  end
  L3_2 = RoomInteractiveData
  L3_2.curRoomName = ""
  L3_2 = RoomInteractiveData
  L3_2.curMapwid = 0
  L3_2 = RoomInteractiveData
  L3_2.connect_mode = nil
  L3_2 = ARMotionCapture
  L4_2 = L3_2
  L3_2 = L3_2.ClearMapMotionData
  L3_2(L4_2)
  L3_2 = HomelandCallModuleScript
  L4_2 = "HomelandRanchModule"
  L5_2 = "setIsUpdatedByServer"
  L6_2 = false
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = CloseNewBPPersistentTaskInGame
  L3_2()
  L3_2 = ClearCurGamePlaymateCache
  L3_2()
  L3_2 = FesivialActivity
  L4_2 = L3_2
  L3_2 = L3_2.OnLeaveGame
  L3_2(L4_2)
  L3_2 = UIEditorDef
  L4_2 = L3_2
  L3_2 = L3_2.closeRootNode
  L3_2(L4_2)
  L3_2 = ActivityPlayTimeSendServer
  L3_2()
  L3_2 = G_SurviveGame_InfoCache
  L3_2 = L3_2.quit_funcs
  if L3_2 then
    L3_2 = G_SurviveGame_InfoCache
    L3_2 = L3_2.quit_funcs
    L3_2 = L3_2.ary
    if L3_2 then
      L3_2 = ipairs
      L4_2 = G_SurviveGame_InfoCache
      L4_2 = L4_2.quit_funcs
      L4_2 = L4_2.ary
      L3_2, L4_2, L5_2 = L3_2(L4_2)
      for L6_2, L7_2 in L3_2, L4_2, L5_2 do
        L8_2 = pcall
        L9_2 = L7_2
        L8_2(L9_2)
      end
    end
  end
  L3_2 = pcall
  L4_2 = SurviveGame_Quit_ClearInfoCache
  L3_2(L4_2)
  L3_2 = GetInst
  L4_2 = "UGCCommon"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.QuitWorld
  L3_2(L4_2)
  L3_2 = NotifyInMapMgr
  if L3_2 then
    L3_2 = NotifyInMapMgr
    L3_2 = L3_2.StopEvent
    if L3_2 then
      L3_2 = NotifyInMapMgr
      L4_2 = L3_2
      L3_2 = L3_2.StopEvent
      L3_2(L4_2)
    end
  end
  L3_2 = gClearGameSessionId
  L3_2()
end

SurviveGame_Quit = L31_1

function L31_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = standReportEvent
  L1_2 = "38"
  L2_2 = "NEWPLAYER_TEACHINGMAP_GUIDE"
  L3_2 = "-"
  L4_2 = "view"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = standReportEvent
  L1_2 = "38"
  L2_2 = "NEWPLAYER_TEACHINGMAP_GUIDE"
  L3_2 = "Video"
  L4_2 = "view"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = RunCutscene
  L1_2 = 0
  L0_2(L1_2)
end

NewbieWorldId_Enter = L31_1

function L31_1()
  local L0_2, L1_2
end

ShowCurNoviceGuideTask = L31_1
L31_1 = 1
RankFlag = L31_1
L31_1 = 1

function L32_1(A0_2, A1_2, A2_2, A3_2)
  local L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2
  L4_2 = GetDownArchiveType
  L4_2 = L4_2()
  L5_2 = 1
  L6_2 = 5
  L7_2 = 1
  for L8_2 = L5_2, L6_2, L7_2 do
    L9_2 = getglobal
    L10_2 = "ArchiveFilterFrameType"
    L11_2 = L8_2
    L10_2 = L10_2 .. L11_2
    L9_2 = L9_2(L10_2)
    L10_2 = getglobal
    L11_2 = "ArchiveFilterFrameType"
    L12_2 = L8_2
    L13_2 = "Font"
    L11_2 = L11_2 .. L12_2 .. L13_2
    L10_2 = L10_2(L11_2)
    if A2_2 then
      L11_2 = #A2_2
      if L8_2 <= L11_2 and (A3_2 == 2 or A3_2 == 0) then
        L12_2 = L9_2
        L11_2 = L9_2.Show
        L11_2(L12_2)
        L12_2 = L10_2
        L11_2 = L10_2.SetText
        L13_2 = A2_2[L8_2]
        L11_2(L12_2, L13_2)
    end
    elseif L8_2 == 1 and (A3_2 == 2 or A3_2 == 0) then
      L12_2 = L9_2
      L11_2 = L9_2.Show
      L11_2(L12_2)
    else
      L12_2 = L9_2
      L11_2 = L9_2.Hide
      L11_2(L12_2)
    end
  end
  L5_2 = {}
  L6_2 = 1
  L7_2 = 9
  L8_2 = 1
  for L9_2 = L6_2, L7_2, L8_2 do
    L10_2 = getglobal
    L11_2 = "ArchiveFilterFrameFilter"
    L12_2 = L9_2
    L11_2 = L11_2 .. L12_2
    L10_2 = L10_2(L11_2)
    if A3_2 == 1 or A3_2 == 0 then
      L12_2 = L10_2
      L11_2 = L10_2.Show
      L11_2(L12_2)
      L11_2 = table
      L11_2 = L11_2.insert
      L12_2 = L5_2
      L13_2 = L9_2
      L11_2(L12_2, L13_2)
    elseif A3_2 == 3 then
      if L9_2 == 7 then
        L12_2 = L10_2
        L11_2 = L10_2.Hide
        L11_2(L12_2)
      else
        L12_2 = L10_2
        L11_2 = L10_2.Show
        L11_2(L12_2)
        L11_2 = table
        L11_2 = L11_2.insert
        L12_2 = L5_2
        L13_2 = L9_2
        L11_2(L12_2, L13_2)
      end
    else
      L12_2 = L10_2
      L11_2 = L10_2.Hide
      L11_2(L12_2)
    end
  end
  L6_2 = SetDownArchiveType
  L7_2 = A0_2
  L6_2 = L6_2(L7_2)
  L4_2 = L6_2
  RankFlag = A1_2
  L6_2 = getglobal
  L7_2 = "ArchiveFilterFrame"
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.Show
  L6_2(L7_2)
  L6_2 = getglobal
  L7_2 = "SearchArchiveBox"
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.IsShown
  L6_2 = L6_2(L7_2)
  if L6_2 then
    L6_2 = getglobal
    L7_2 = "ArchiveFilterFrameFilter1"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.SetPoint
    L8_2 = "topleft"
    L9_2 = "MiniWorksFrameConnoisseurFilter"
    L10_2 = "bottomleft"
    L11_2 = 164
    L12_2 = -5
    L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
    L6_2 = 1
    L7_2 = 9
    L8_2 = 1
    for L9_2 = L6_2, L7_2, L8_2 do
      L10_2 = getglobal
      L11_2 = "ArchiveFilterFrameFilter"
      L12_2 = L9_2
      L11_2 = L11_2 .. L12_2
      L10_2 = L10_2(L11_2)
      L11_2 = getglobal
      L12_2 = "ArchiveFilterFrameFilter"
      L13_2 = L9_2
      L14_2 = "Checked"
      L12_2 = L12_2 .. L13_2 .. L14_2
      L11_2 = L11_2(L12_2)
      L12_2 = getglobal
      L13_2 = "ArchiveFilterFrameFilter"
      L14_2 = L9_2
      L15_2 = "Font"
      L13_2 = L13_2 .. L14_2 .. L15_2
      L12_2 = L12_2(L13_2)
      L13_2 = mapservice
      L13_2 = L13_2.searchMapType
      if L9_2 == L13_2 then
        L14_2 = L11_2
        L13_2 = L11_2.Show
        L13_2(L14_2)
        L14_2 = L12_2
        L13_2 = L12_2.SetTextColor
        L15_2 = 255
        L16_2 = 255
        L17_2 = 255
        L13_2(L14_2, L15_2, L16_2, L17_2)
      else
        L14_2 = L11_2
        L13_2 = L11_2.Hide
        L13_2(L14_2)
        L14_2 = L12_2
        L13_2 = L12_2.SetTextColor
        L15_2 = 37
        L16_2 = 84
        L17_2 = 85
        L13_2(L14_2, L15_2, L16_2, L17_2)
      end
    end
  else
    L6_2 = getglobal
    L7_2 = "MiniWorksMain"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.IsShown
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = getglobal
      L7_2 = "ArchiveFilterFrameFilter1"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetPoint
      L8_2 = "top"
      L9_2 = "MiniWorksMainListFrameFilter"
      L10_2 = "bottom"
      L11_2 = 0
      L12_2 = 0
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
      L6_2 = 1
      L7_2 = 9
      L8_2 = 1
      for L9_2 = L6_2, L7_2, L8_2 do
        L10_2 = getglobal
        L11_2 = "ArchiveFilterFrameFilter"
        L12_2 = L9_2
        L11_2 = L11_2 .. L12_2
        L10_2 = L10_2(L11_2)
        L11_2 = getglobal
        L12_2 = "ArchiveFilterFrameFilter"
        L13_2 = L9_2
        L14_2 = "Checked"
        L12_2 = L12_2 .. L13_2 .. L14_2
        L11_2 = L11_2(L12_2)
        L12_2 = getglobal
        L13_2 = "ArchiveFilterFrameFilter"
        L14_2 = L9_2
        L15_2 = "Font"
        L13_2 = L13_2 .. L14_2 .. L15_2
        L12_2 = L12_2(L13_2)
        L13_2 = mapservice
        L13_2 = L13_2.searchMapType
        if L9_2 == L13_2 then
          L14_2 = L11_2
          L13_2 = L11_2.Show
          L13_2(L14_2)
          L14_2 = L12_2
          L13_2 = L12_2.SetTextColor
          L15_2 = 255
          L16_2 = 255
          L17_2 = 255
          L13_2(L14_2, L15_2, L16_2, L17_2)
        else
          L14_2 = L11_2
          L13_2 = L11_2.Hide
          L13_2(L14_2)
          L14_2 = L12_2
          L13_2 = L12_2.SetTextColor
          L15_2 = 37
          L16_2 = 84
          L17_2 = 85
          L13_2(L14_2, L15_2, L16_2, L17_2)
        end
      end
    else
      L6_2 = MiniWorksFilterOpen
      if L6_2 then
        L6_2 = getglobal
        L7_2 = "ArchiveFilterFrameFilter1"
        L6_2 = L6_2(L7_2)
        L7_2 = L6_2
        L6_2 = L6_2.SetPoint
        L8_2 = "topleft"
        L9_2 = "MiniWorksCommendDetailTopFrameFilterBtn"
        L10_2 = "bottomleft"
        L11_2 = 0
        L12_2 = -5
        L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
        L6_2 = getglobal
        L7_2 = "ArchiveFilterFrameType1"
        L6_2 = L6_2(L7_2)
        L7_2 = L6_2
        L6_2 = L6_2.SetPoint
        L8_2 = "top"
        L9_2 = "MiniWorksCommendDetailTopFrameSortBtn"
        L10_2 = "bottom"
        L11_2 = 0
        L12_2 = -5
        L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
      else
        L6_2 = IsUIFrameShown
        L7_2 = "MiniWorksTemplate"
        L6_2 = L6_2(L7_2)
        if L6_2 then
          L6_2 = getglobal
          L7_2 = "ArchiveFilterFrameFilter1"
          L6_2 = L6_2(L7_2)
          L7_2 = L6_2
          L6_2 = L6_2.SetPoint
          L8_2 = "topleft"
          L9_2 = "MiniWorksTemplateTopFrameFilterBtn"
          L10_2 = "bottomleft"
          L11_2 = 0
          L12_2 = -5
          L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
          L6_2 = getglobal
          L7_2 = "ArchiveFilterFrameType1"
          L6_2 = L6_2(L7_2)
          L7_2 = L6_2
          L6_2 = L6_2.SetPoint
          L8_2 = "top"
          L9_2 = "MiniWorksTemplateTopFrameSortBtn"
          L10_2 = "bottom"
          L11_2 = 0
          L12_2 = -5
          L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
        else
          L6_2 = IsUIFrameShown
          L7_2 = "MiniWorksFrameSearch"
          L6_2 = L6_2(L7_2)
          if L6_2 then
            L6_2 = getglobal
            L7_2 = "ArchiveFilterFrameFilter1"
            L6_2 = L6_2(L7_2)
            L7_2 = L6_2
            L6_2 = L6_2.SetPoint
            L8_2 = "topleft"
            L9_2 = "MiniWorksFrameSearchFilter"
            L10_2 = "bottomleft"
            L11_2 = 0
            L12_2 = -5
            L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
            L6_2 = 1
            L7_2 = 9
            L8_2 = 1
            for L9_2 = L6_2, L7_2, L8_2 do
              L10_2 = getglobal
              L11_2 = "ArchiveFilterFrameFilter"
              L12_2 = L9_2
              L11_2 = L11_2 .. L12_2
              L10_2 = L10_2(L11_2)
              L11_2 = getglobal
              L12_2 = "ArchiveFilterFrameFilter"
              L13_2 = L9_2
              L14_2 = "Checked"
              L12_2 = L12_2 .. L13_2 .. L14_2
              L11_2 = L11_2(L12_2)
              L12_2 = getglobal
              L13_2 = "ArchiveFilterFrameFilter"
              L14_2 = L9_2
              L15_2 = "Font"
              L13_2 = L13_2 .. L14_2 .. L15_2
              L12_2 = L12_2(L13_2)
              L13_2 = mapservice
              L13_2 = L13_2.searchMapType
              if L9_2 == L13_2 then
                L14_2 = L11_2
                L13_2 = L11_2.Show
                L13_2(L14_2)
                L14_2 = L12_2
                L13_2 = L12_2.SetTextColor
                L15_2 = 255
                L16_2 = 255
                L17_2 = 255
                L13_2(L14_2, L15_2, L16_2, L17_2)
              else
                L14_2 = L11_2
                L13_2 = L11_2.Hide
                L13_2(L14_2)
                L14_2 = L12_2
                L13_2 = L12_2.SetTextColor
                L15_2 = 37
                L16_2 = 84
                L17_2 = 85
                L13_2(L14_2, L15_2, L16_2, L17_2)
              end
            end
          else
            L6_2 = IsUIFrameShown
            L7_2 = "MiniWorksMapTemplate"
            L6_2 = L6_2(L7_2)
            if L6_2 then
              L6_2 = getglobal
              L7_2 = "ArchiveFilterFrameFilter1"
              L6_2 = L6_2(L7_2)
              L7_2 = L6_2
              L6_2 = L6_2.SetPoint
              L8_2 = "topleft"
              L9_2 = "MiniWorksMapTemplateTopFrameFilterBtn"
              L10_2 = "bottomleft"
              L11_2 = 0
              L12_2 = -5
              L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
              L6_2 = getglobal
              L7_2 = "ArchiveFilterFrameType1"
              L6_2 = L6_2(L7_2)
              L7_2 = L6_2
              L6_2 = L6_2.SetPoint
              L8_2 = "top"
              L9_2 = "MiniWorksMapTemplateTopFrameSortBtn"
              L10_2 = "bottom"
              L11_2 = 0
              L12_2 = -5
              L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
            else
              L6_2 = getglobal
              L7_2 = "ArchiveFilterFrameFilter1"
              L6_2 = L6_2(L7_2)
              L7_2 = L6_2
              L6_2 = L6_2.SetPoint
              L8_2 = "topleft"
              L9_2 = "MiniWorksFrameConnoisseurFilter"
              L10_2 = "bottomleft"
              L11_2 = 0
              L12_2 = -5
              L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
              L6_2 = getglobal
              L7_2 = "ArchiveFilterFrameType1"
              L6_2 = L6_2(L7_2)
              L7_2 = L6_2
              L6_2 = L6_2.SetPoint
              L8_2 = "top"
              L9_2 = "MiniWorksFrameConnoisseurFilter2"
              L10_2 = "bottom"
              L11_2 = 0
              L12_2 = -5
              L6_2(L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
            end
          end
        end
      end
    end
  end
  L6_2 = ipairs
  L7_2 = L5_2
  L6_2, L7_2, L8_2 = L6_2(L7_2)
  for L9_2, L10_2 in L6_2, L7_2, L8_2 do
    if 1 < L9_2 then
      L11_2 = "ArchiveFilterFrameFilter"
      L12_2 = L9_2 - 1
      L12_2 = L5_2[L12_2]
      L11_2 = L11_2 .. L12_2
      L12_2 = getglobal
      L13_2 = "ArchiveFilterFrameFilter"
      L14_2 = L10_2
      L13_2 = L13_2 .. L14_2
      L12_2 = L12_2(L13_2)
      L13_2 = L12_2
      L12_2 = L12_2.SetPoint
      L14_2 = "top"
      L15_2 = L11_2
      L16_2 = "bottom"
      L17_2 = 0
      L18_2 = -5
      L12_2(L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
    end
  end
end

ShowArchiveFilterFrame = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L0_2 = CanUseNet
  L0_2 = L0_2()
  if not L0_2 then
    return
  end
  L0_2 = GetDownArchiveType
  L0_2 = L0_2()
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  L2_2 = IsUIFrameShown
  L3_2 = "SearchArchiveBox"
  L2_2 = L2_2(L3_2)
  if not L2_2 then
    L2_2 = IsUIFrameShown
    L3_2 = "MiniWorksFrameSearch"
    L2_2 = L2_2(L3_2)
    if not L2_2 then
      L2_2 = IsUIFrameShown
      L3_2 = "MiniWorksMain"
      L2_2 = L2_2(L3_2)
      if not L2_2 then
        goto lbl_226
      end
    end
  end
  L2_2 = tonumber
  L3_2 = string
  L3_2 = L3_2.sub
  L4_2 = this
  L5_2 = L4_2
  L4_2 = L4_2.GetName
  L4_2 = L4_2(L5_2)
  L5_2 = -1
  L6_2 = -1
  L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2 = L3_2(L4_2, L5_2, L6_2)
  L2_2 = L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2)
  if L2_2 == nil then
    L2_2 = 8
  end
  L3_2 = 1
  L4_2 = 9
  L5_2 = 1
  for L6_2 = L3_2, L4_2, L5_2 do
    L7_2 = getglobal
    L8_2 = "ArchiveFilterFrameFilter"
    L9_2 = L6_2
    L8_2 = L8_2 .. L9_2
    L7_2 = L7_2(L8_2)
    L8_2 = getglobal
    L9_2 = "ArchiveFilterFrameFilter"
    L10_2 = L6_2
    L11_2 = "Checked"
    L9_2 = L9_2 .. L10_2 .. L11_2
    L8_2 = L8_2(L9_2)
    L9_2 = getglobal
    L10_2 = "ArchiveFilterFrameFilter"
    L11_2 = L6_2
    L12_2 = "Font"
    L10_2 = L10_2 .. L11_2 .. L12_2
    L9_2 = L9_2(L10_2)
    if L6_2 == L2_2 then
      L11_2 = L8_2
      L10_2 = L8_2.Show
      L10_2(L11_2)
      L11_2 = L9_2
      L10_2 = L9_2.SetTextColor
      L12_2 = 255
      L13_2 = 255
      L14_2 = 255
      L10_2(L11_2, L12_2, L13_2, L14_2)
    else
      L11_2 = L8_2
      L10_2 = L8_2.Hide
      L10_2(L11_2)
      L11_2 = L9_2
      L10_2 = L9_2.SetTextColor
      L12_2 = 37
      L13_2 = 84
      L14_2 = 85
      L10_2(L11_2, L12_2, L13_2, L14_2)
    end
  end
  L3_2 = mapservice
  L3_2.searchMapType = L2_2
  L3_2 = mapservice
  L3_2.searchMapId = L1_2
  L3_2 = {}
  L4_2 = 418
  L5_2 = 419
  L6_2 = 420
  L7_2 = 421
  L8_2 = 422
  L9_2 = 423
  L10_2 = 7570
  L11_2 = 427
  L12_2 = 3027
  L3_2[1] = L4_2
  L3_2[2] = L5_2
  L3_2[3] = L6_2
  L3_2[4] = L7_2
  L3_2[5] = L8_2
  L3_2[6] = L9_2
  L3_2[7] = L10_2
  L3_2[8] = L11_2
  L3_2[9] = L12_2
  L4_2 = getglobal
  L5_2 = "MiniWorksFrameSearchFilterType"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.SetText
  L6_2 = GetS
  L7_2 = L3_2[L2_2]
  L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2 = L6_2(L7_2)
  L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2)
  L4_2 = getglobal
  L5_2 = "ArchiveFilterFrame"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "SearchArchiveBoxRoleInfo"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "MiniWorksFrameSearch1InputEdit"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.GetText
  L4_2 = L4_2(L5_2)
  L5_2 = getglobal
  L6_2 = "MiniWorksFrameSearch"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.IsShown
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = getglobal
    L6_2 = "MiniWorksFrameSearchInputEdit"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.GetText
    L5_2 = L5_2(L6_2)
    L4_2 = L5_2
    L5_2 = getglobal
    L6_2 = "MiniWorksFrameSearchFilterType"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = GetS
    L8_2 = L3_2[L2_2]
    L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2 = L7_2(L8_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2)
    L5_2 = getglobal
    L6_2 = "ArchiveFilterFrame"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
    L5_2 = getglobal
    L6_2 = "MiniWorksFrameSearchArchiveBoxRoleInfo"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
  end
  L5_2 = getglobal
  L6_2 = "MiniWorksMain"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.IsShown
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = getglobal
    L6_2 = "MiniWorksMainListFrameInputEdit"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.GetText
    L5_2 = L5_2(L6_2)
    L4_2 = L5_2
    L5_2 = getglobal
    L6_2 = "MiniWorksMainListFrameFilterType"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = GetS
    L8_2 = L3_2[L2_2]
    L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2 = L7_2(L8_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2)
    L5_2 = getglobal
    L6_2 = "ArchiveFilterFrame"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
  end
  L5_2 = getglobal
  L6_2 = "MiniWorksFrameConnoisseur"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.IsShown
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = getglobal
    L6_2 = "MiniWorksFramePlayerFilterType"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = GetS
    L8_2 = L3_2[L2_2]
    L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2 = L7_2(L8_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2)
    L5_2 = getglobal
    L6_2 = "ArchiveFilterFrame"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
  end
  L5_2 = getglobal
  L6_2 = "MiniWorksCommendDetail"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.IsShown
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = getglobal
    L6_2 = "MiniWorksCommendDetailTopFrameFilterBtnType"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = GetS
    L8_2 = L3_2[L2_2]
    L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2 = L7_2(L8_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2)
    L5_2 = getglobal
    L6_2 = "ArchiveFilterFrame"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
  end
  if L4_2 and L4_2 ~= "" then
    L5_2 = mapservice
    L5_2 = L5_2.searchType
    if L5_2 == 1 then
      L5_2 = ReqSearchMapsByType
      L6_2 = L4_2
      L7_2 = true
      L5_2(L6_2, L7_2)
    end
  end
  do return end
  ::lbl_226::
  if 1 <= L1_2 and L1_2 <= 9 and L0_2 ~= L1_2 then
    L2_2 = SetDownArchiveType
    L3_2 = L1_2
    L2_2(L3_2)
    L2_2 = SetDownArchiveFilterBtnCheck
    L3_2 = 1
    L4_2 = L1_2
    L2_2(L3_2, L4_2)
  end
  L2_2 = getglobal
  L3_2 = "ArchiveFilterFrame"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L4_2 = L2_2
    L3_2 = L2_2.IsShown
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L3_2 = standReportEvent
      L4_2 = "3"
      L5_2 = "MINI_WORKSHOP_COLLECT_1"
      L6_2 = "ContentComboBox"
      L7_2 = "click"
      L8_2 = {}
      L9_2 = tostring
      L10_2 = L1_2
      L9_2 = L9_2(L10_2)
      L8_2.standby1 = L9_2
      L3_2(L4_2, L5_2, L6_2, L7_2, L8_2)
    end
  end
  L3_2 = ArchiveFilterFrameConfirmRefresh
  L4_2 = 1
  L3_2(L4_2)
  L3_2 = ArchiveFilterFrameCloseBtn_OnClick
  L3_2()
  L3_2 = getglobal
  L4_2 = "ConnoisseurArchiveBox"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.IsShown
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = UpdateConnoisseurArchive
    L3_2()
  end
end

DownArchiveFilterBtn_OnClick = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = CanUseNet
  L0_2 = L0_2()
  if not L0_2 then
    return
  end
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  if 1 <= L0_2 and L0_2 <= 5 then
    L1_2 = RankFlag
    if L1_2 ~= L0_2 then
      RankFlag = L0_2
      L1_2 = SetDownArchiveFilterBtnCheck
      L2_2 = 2
      L3_2 = L0_2
      L1_2(L2_2, L3_2)
    end
  end
  L1_2 = ArchiveFilterFrameConfirmRefresh
  L2_2 = 2
  L1_2(L2_2)
  L1_2 = ArchiveFilterFrameCloseBtn_OnClick
  L1_2()
end

DownArchiveFilterBtn2_OnClick = L32_1

function L32_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  if A0_2 == 1 then
    L2_2 = 1
    L3_2 = 9
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      L6_2 = getglobal
      L7_2 = "ArchiveFilterFrameFilter"
      L8_2 = L5_2
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = getglobal
      L8_2 = "ArchiveFilterFrameFilter"
      L9_2 = L5_2
      L10_2 = "Checked"
      L8_2 = L8_2 .. L9_2 .. L10_2
      L7_2 = L7_2(L8_2)
      L9_2 = L6_2
      L8_2 = L6_2.GetClientID
      L8_2 = L8_2(L9_2)
      if A1_2 == L8_2 then
        L10_2 = L7_2
        L9_2 = L7_2.Show
        L9_2(L10_2)
      else
        L10_2 = L7_2
        L9_2 = L7_2.Hide
        L9_2(L10_2)
      end
    end
  else
    L2_2 = 1
    L3_2 = 5
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      L6_2 = getglobal
      L7_2 = "ArchiveFilterFrameType"
      L8_2 = L5_2
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = getglobal
      L8_2 = "ArchiveFilterFrameType"
      L9_2 = L5_2
      L10_2 = "Checked"
      L8_2 = L8_2 .. L9_2 .. L10_2
      L7_2 = L7_2(L8_2)
      L9_2 = L6_2
      L8_2 = L6_2.GetClientID
      L8_2 = L8_2(L9_2)
      if A1_2 == L8_2 then
        L10_2 = L7_2
        L9_2 = L7_2.Show
        L9_2(L10_2)
      else
        L10_2 = L7_2
        L9_2 = L7_2.Hide
        L9_2(L10_2)
      end
    end
  end
end

SetDownArchiveFilterBtnCheck = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = 1
  L1_2 = 12
  L2_2 = 1
  for L3_2 = L0_2, L1_2, L2_2 do
    L4_2 = getglobal
    L5_2 = "ArchiveFilterFrameFilter"
    L6_2 = L3_2
    L7_2 = "Icon"
    L5_2 = L5_2 .. L6_2 .. L7_2
    L4_2 = L4_2(L5_2)
    if L4_2 then
      L5_2 = getglobal
      L6_2 = "ArchiveFilterFrameFilter"
      L7_2 = L3_2
      L8_2 = "Font"
      L6_2 = L6_2 .. L7_2 .. L8_2
      L5_2 = L5_2(L6_2)
      L6_2 = getglobal
      L7_2 = "ArchiveFilterFrameFilter"
      L8_2 = L3_2
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.GetClientID
      L6_2 = L6_2(L7_2)
      L7_2 = SetRoomTag
      L8_2 = L4_2
      L9_2 = L5_2
      L10_2 = L6_2
      L7_2(L8_2, L9_2, L10_2)
    end
  end
  L0_2 = {}
  L1_2 = 524
  L2_2 = 194
  L3_2 = 3844
  L4_2 = 193
  L5_2 = 192
  L0_2[1] = L1_2
  L0_2[2] = L2_2
  L0_2[3] = L3_2
  L0_2[4] = L4_2
  L0_2[5] = L5_2
  t_TypeNameId = L0_2
  L0_2 = 1
  L1_2 = 4
  L2_2 = 1
  for L3_2 = L0_2, L1_2, L2_2 do
    L4_2 = getglobal
    L5_2 = "ArchiveFilterFrameType"
    L6_2 = L3_2
    L7_2 = "Font"
    L5_2 = L5_2 .. L6_2 .. L7_2
    L4_2 = L4_2(L5_2)
    L6_2 = L4_2
    L5_2 = L4_2.SetText
    L7_2 = GetS
    L8_2 = t_TypeNameId
    L8_2 = L8_2[L3_2]
    L7_2, L8_2, L9_2, L10_2 = L7_2(L8_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  end
end

ArchiveFilterFrame_OnLoad = L32_1

function L32_1()
  local L0_2, L1_2, L2_2
  L0_2 = SetDownArchiveFilterBtnCheck
  L1_2 = 1
  L2_2 = DownArchiveType
  L0_2(L1_2, L2_2)
  L0_2 = SetDownArchiveFilterBtnCheck
  L1_2 = 2
  L2_2 = RankFlag
  L0_2(L1_2, L2_2)
  L0_2 = SetMiniWorksBoxsDealMsg
  L1_2 = false
  L0_2(L1_2)
end

ArchiveFilterFrame_OnShow = L32_1

function L32_1()
  local L0_2, L1_2, L2_2
  L0_2 = SetMiniWorksBoxsDealMsg
  L1_2 = true
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "ConnoisseurArchiveBox"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.setDealMsg
  L2_2 = true
  L0_2(L1_2, L2_2)
  L0_2 = UseNewMiniWorksMain
  if L0_2 then
    L0_2 = HasUIFrame
    L1_2 = "MiniWorksCommendDetail"
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "MiniWorksCommendDetail"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.IsShown
      L0_2 = L0_2(L1_2)
      if L0_2 then
        L0_2 = GetInst
        L1_2 = "UIManager"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.GetCtrl
        L2_2 = "MiniWorksCommendDetail"
        L0_2 = L0_2(L1_2, L2_2)
        L1_2 = L0_2
        L0_2 = L0_2.FilterHideNotify
        L0_2(L1_2)
      end
    end
  end
end

ArchiveFilterFrame_OnHide = L32_1

function L32_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ArchiveFilterFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

ArchiveFilterFrameCloseBtn_OnClick = L32_1

function L32_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L1_2 = MiniWorksFilterOpen
  L2_2 = getglobal
  L3_2 = "ArchiveFilterFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Hide
  L2_2(L3_2)
  if L1_2 then
    L2_2 = HasUIFrame
    L3_2 = "MiniWorksCommendDetail"
    L2_2 = L2_2(L3_2)
    if L2_2 then
      L2_2 = getglobal
      L3_2 = "MiniWorksCommendDetail"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.IsShown
      L2_2 = L2_2(L3_2)
      if L2_2 then
        L2_2 = GetInst
        L3_2 = "UIManager"
        L2_2 = L2_2(L3_2)
        L3_2 = L2_2
        L2_2 = L2_2.GetCtrl
        L4_2 = "MiniWorksCommendDetail"
        L2_2 = L2_2(L3_2, L4_2)
        L3_2 = L2_2
        L2_2 = L2_2.loadInfo
        L4_2 = DownArchiveType
        L5_2 = RankFlag
        L6_2 = true
        L7_2 = A0_2
        L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
      end
    end
  else
    L2_2 = getglobal
    L3_2 = "PlayerCenterFrame"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.IsShown
    L2_2 = L2_2(L3_2)
    if L2_2 then
      L2_2 = PlayerCenterFrame_SetFilter
      L3_2 = DownArchiveType
      L4_2 = RankFlag
      L2_2(L3_2, L4_2)
    else
      L2_2 = getglobal
      L3_2 = "MiniWorksTemplate"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.IsShown
      L2_2 = L2_2(L3_2)
      if L2_2 then
        L2_2 = GetInst
        L3_2 = "UIManager"
        L2_2 = L2_2(L3_2)
        L3_2 = L2_2
        L2_2 = L2_2.GetCtrl
        L4_2 = "MiniWorksTemplate"
        L2_2 = L2_2(L3_2, L4_2)
        L3_2 = L2_2
        L2_2 = L2_2.UpdateFilter
        L4_2 = DownArchiveType
        L5_2 = RankFlag
        L2_2(L3_2, L4_2, L5_2)
      else
        L2_2 = HasUIFrame
        L3_2 = "MapTemplateCommend"
        L2_2 = L2_2(L3_2)
        if L2_2 then
          L2_2 = getglobal
          L3_2 = "MapTemplateCommend"
          L2_2 = L2_2(L3_2)
          L3_2 = L2_2
          L2_2 = L2_2.IsShown
          L2_2 = L2_2(L3_2)
          if L2_2 then
            L2_2 = GetInst
            L3_2 = "UIManager"
            L2_2 = L2_2(L3_2)
            L3_2 = L2_2
            L2_2 = L2_2.GetCtrl
            L4_2 = "MapTemplateCommend"
            L2_2 = L2_2(L3_2, L4_2)
            L3_2 = L2_2
            L2_2 = L2_2.RefreshFilterAndSort
            L4_2 = DownArchiveType
            L5_2 = RankFlag
            L2_2(L3_2, L4_2, L5_2)
        end
        else
          L2_2 = getglobal
          L3_2 = "MiniWorksMapTemplate"
          L2_2 = L2_2(L3_2)
          L3_2 = L2_2
          L2_2 = L2_2.IsShown
          L2_2 = L2_2(L3_2)
          if L2_2 then
            L2_2 = GetInst
            L3_2 = "UIManager"
            L2_2 = L2_2(L3_2)
            L3_2 = L2_2
            L2_2 = L2_2.GetCtrl
            L4_2 = "MiniWorksMapTemplate"
            L2_2 = L2_2(L3_2, L4_2)
            L3_2 = L2_2
            L2_2 = L2_2.UpdateFilterAndSort
            L4_2 = DownArchiveType
            L5_2 = RankFlag
            L2_2(L3_2, L4_2, L5_2)
          else
            L2_2 = MiniWorksFrame_SetFilter
            L3_2 = DownArchiveType
            L4_2 = RankFlag
            L2_2(L3_2, L4_2)
            L2_2 = Miniworks_UselessReport
            L3_2 = 5
            L4_2 = DownArchiveType
            L2_2(L3_2, L4_2)
          end
        end
      end
    end
  end
end

ArchiveFilterFrameConfirmRefresh = L32_1
L32_1 = 150
Comment_Max_Num = L32_1
L32_1 = -1
DelCommentIdx = L32_1
L32_1 = {}
t_CommentList = L32_1
L32_1 = 0
CurCommentTime = L32_1
L32_1 = {}
t_GoodCommentList = L32_1
L32_1 = {}
t_ConnoisseurCommentList = L32_1
L32_1 = {}
t_DeleteCommentHistory = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.isFreeze
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 762
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
    return
  end
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientUserData
  L2_2 = 0
  L0_2 = L0_2(L1_2, L2_2)
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getUin
  L1_2 = L1_2(L2_2)
  if L0_2 == L1_2 then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 775
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = BuddyManager
  L2_2 = L1_2
  L1_2 = L1_2.requestBuddyWatch
  L3_2 = L0_2
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    SearchWatchUin = L0_2
    L1_2 = HideMapDetailInfo
    L1_2()
  end
end

CommentTemplateName_OnClick = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = DelCommentIdx
  if L0_2 < 0 then
    L0_2 = this
    L1_2 = L0_2
    L0_2 = L0_2.GetClientUserData
    L2_2 = 0
    L0_2 = L0_2(L1_2, L2_2)
    L1_2 = this
    L2_2 = L1_2
    L1_2 = L1_2.GetClientUserData
    L3_2 = 1
    L1_2 = L1_2(L2_2, L3_2)
    DelCommentIdx = L1_2
    L1_2 = AccountManager
    L2_2 = L1_2
    L1_2 = L1_2.requestOwCommentDel
    L3_2 = ArchiveWorldDesc
    L3_2 = L3_2.worldid
    L4_2 = L0_2
    L1_2(L2_2, L3_2, L4_2)
    L1_2 = getglobal
    L2_2 = "LoadLoopFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.IsShown
    L1_2(L2_2)
  end
end

CommentTemplateDel_OnClick = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2
  L0_2 = 1
  L1_2 = Comment_Max_Num
  L2_2 = 1
  for L3_2 = L0_2, L1_2, L2_2 do
    L4_2 = getglobal
    L5_2 = "Comment"
    L6_2 = L3_2
    L5_2 = L5_2 .. L6_2
    L4_2 = L4_2(L5_2)
    if L3_2 == 1 then
      L6_2 = L4_2
      L5_2 = L4_2.SetPoint
      L7_2 = "top"
      L8_2 = "OwCommentBoxPlane"
      L9_2 = "top"
      L10_2 = 0
      L11_2 = 0
      L5_2(L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
    else
      L5_2 = L3_2 - 1
      L6_2 = getglobal
      L7_2 = "Comment"
      L8_2 = L5_2
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L8_2 = L4_2
      L7_2 = L4_2.SetPoint
      L9_2 = "top"
      L11_2 = L6_2
      L10_2 = L6_2.GetName
      L10_2 = L10_2(L11_2)
      L11_2 = "bottom"
      L12_2 = 0
      L13_2 = 0
      L7_2(L8_2, L9_2, L10_2, L11_2, L12_2, L13_2)
    end
  end
  L0_2 = ArchiveInfoFrame_AddGameEvent
  L0_2()
end

ArchiveInfoFrame_OnLoad = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.OWCommentList
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.OWCommentList
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.OWCommentList
    arg1 = L1_3
    L1_3 = ArchiveInfoFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = SubscribeGameEvent
  L1_2 = nil
  L2_2 = GameEventType
  L2_2 = L2_2.OWCommentDel
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3
    L1_3 = NewEventBridgeOldEvent
    L2_3 = GameEventType
    L2_3 = L2_3.OWCommentDel
    L3_3 = A0_3
    L1_3(L2_3, L3_3)
    L1_3 = GameEventType
    L1_3 = L1_3.OWCommentDel
    arg1 = L1_3
    L1_3 = ArchiveInfoFrame_OnEvent
    L1_3()
  end
  
  L0_2(L1_2, L2_2, L3_2)
end

ArchiveInfoFrame_AddGameEvent = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = arg1
  if L0_2 == "GIE_OWCOMMENTLIST" then
    L0_2 = IsMapDetailInfoShown
    L0_2 = L0_2()
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "LoadLoopFrame"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.IsShown
      L0_2 = L0_2(L1_2)
      if L0_2 then
        L0_2 = ShowLoadLoopFrame
        L1_2 = false
        L0_2(L1_2)
      end
      L0_2 = GameEventQue
      L1_2 = L0_2
      L0_2 = L0_2.getCurEvent
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2.body
      L1_2 = L1_2.gameevent
      L1_2 = L1_2.result
      if L1_2 == -2 then
        L1_2 = AccountManager
        L2_2 = L1_2
        L1_2 = L1_2.getNumOwCommentList
        L1_2 = L1_2(L2_2)
        if L1_2 == 0 then
          L1_2 = ShowGameTips
          L2_2 = GetS
          L3_2 = 769
          L2_2 = L2_2(L3_2)
          L3_2 = 3
          L1_2(L2_2, L3_2)
        else
          L1_2 = ShowGameTips
          L2_2 = GetS
          L3_2 = 770
          L2_2 = L2_2(L3_2)
          L3_2 = 3
          L1_2(L2_2, L3_2)
        end
      else
        L1_2 = L0_2.body
        L1_2 = L1_2.gameevent
        L1_2 = L1_2.result
        if L1_2 == 0 then
          L1_2 = UpdateShareArchiveInfoComment
          L2_2 = true
          L1_2(L2_2)
        else
        end
      end
    end
  else
    L0_2 = arg1
    if L0_2 == "GIE_OWCOMMENTDEL" then
      L0_2 = IsMapDetailInfoShown
      L0_2 = L0_2()
      if L0_2 then
        L0_2 = getglobal
        L1_2 = "LoadLoopFrame"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.IsShown
        L0_2 = L0_2(L1_2)
        if L0_2 then
          L0_2 = ShowLoadLoopFrame
          L1_2 = false
          L0_2(L1_2)
        end
        L0_2 = GameEventQue
        L1_2 = L0_2
        L0_2 = L0_2.getCurEvent
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2.body
        L1_2 = L1_2.gameevent
        L1_2 = L1_2.result
        if L1_2 == 0 then
          L2_2 = ShowGameTips
          L3_2 = GetS
          L4_2 = 772
          L3_2 = L3_2(L4_2)
          L4_2 = 3
          L2_2(L3_2, L4_2)
          L2_2 = AccountManager
          L3_2 = L2_2
          L2_2 = L2_2.delOwComment
          L4_2 = DelCommentIdx
          L2_2(L3_2, L4_2)
          L2_2 = UpdateShareArchiveInfoComment
          L3_2 = false
          L2_2(L3_2)
        elseif L1_2 == -1 then
          L2_2 = ShowGameTips
          L3_2 = GetS
          L4_2 = 771
          L3_2 = L3_2(L4_2)
          L4_2 = 3
          L2_2(L3_2, L4_2)
        else
          L2_2 = ShowGameTips
          L3_2 = GetS
          L4_2 = 773
          L3_2 = L3_2(L4_2)
          L4_2 = 3
          L2_2(L3_2, L4_2)
        end
      end
      L0_2 = -1
      DelCommentIdx = L0_2
    end
  end
end

ArchiveInfoFrame_OnEvent = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = false
  L1_2 = ArchiveWorldDesc
  if L1_2 then
    L1_2 = GetInst
    L2_2 = "TempMapInterface"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.CanAsTempCreate
    L3_2 = ArchiveWorldDesc
    L3_2 = L3_2.worldid
    L1_2 = L1_2(L2_2, L3_2)
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
      L1_2 = getglobal
      L2_2 = "ArchiveInfoFrameIntroduceStarGameBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
      L0_2 = true
  end
  else
    L1_2 = getglobal
    L2_2 = "ArchiveInfoFrameIntroduceStarGameBtn_temp"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "ArchiveInfoFrameIntroduceUseTempMapBtn_temp"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_temp"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L0_2 = false
  end
  return L0_2
end

ArchiveInfoFrame_IsTempMapAndHideNotNeed = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = print
  L1_2 = "ArchiveInfoFrameIntroduceUseTempMapBtn_temp_OnClick"
  L0_2(L1_2)
  L0_2 = ArchiveWorldDesc
  if L0_2 then
    L0_2 = ArchiveWorldDesc
    L0_2 = L0_2.worldid
    if L0_2 then
      L0_2 = GetInst
      L1_2 = "TempMapInterface"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.statisticsUseTempBegin
      L2_2 = 2
      L3_2 = ArchiveWorldDesc
      L3_2 = L3_2.gwid
      L4_2 = ArchiveWorldDesc
      L4_2 = L4_2.pwid
      L5_2 = ArchiveWorldDesc
      L5_2 = L5_2.fromowid
      L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
    end
  end
  L0_2 = GetInst
  L1_2 = "TempMapInterface"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.CheckAndCreateLogic
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.worldid
  L0_2(L1_2, L2_2)
end

ArchiveInfoFrameIntroduceUseTempMapBtn_temp_OnClick = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = getglobal
  L1_2 = "MiniWorksFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetPoint
    L2_2 = "center"
    L3_2 = "MiniWorksFrame"
    L4_2 = "center"
    L5_2 = 0
    L6_2 = 0
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2)
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameMask"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  else
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetPoint
    L2_2 = "right"
    L3_2 = "LobbyFrameArchiveFrame"
    L4_2 = "left"
    L5_2 = -6
    L6_2 = 42
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2)
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameMask"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = ArchiveWorldDesc
  if L0_2 ~= nil then
    L0_2 = UpdateShareArchiveInfoIntroduce
    L0_2()
  else
    L0_2 = HideMapDetailInfo
    L0_2()
    return
  end
  L0_2 = getglobal
  L1_2 = "MiniWorksFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = SetMiniWorksBoxsDealMsg
    L1_2 = false
    L0_2(L1_2)
  end
  L0_2 = IsInIosSpecialReview
  L0_2 = L0_2()
  if not L0_2 then
    L0_2 = gIsSingleGame
    if not L0_2 then
      goto lbl_89
    end
  end
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFrameIntroduceStarGameBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetPoint
  L2_2 = "bottom"
  L3_2 = "ArchiveInfoFrame"
  L4_2 = "bottom"
  L5_2 = 0
  L6_2 = -20
  L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2)
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = ArchiveInfoFrame_IsTempMapAndHideNotNeed
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_temp"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  ::lbl_89::
  L0_2 = getglobal
  L1_2 = "MiniWorksFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L0_2 = getglobal
    L1_2 = "PlayerCenterFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.IsShown
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameEditMaterialBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameIntroduceStarGameBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_temp"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameIntroduceUseTempMapBtn_temp"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameIntroduceStarGameBtn_temp"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
    else
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameEditMaterialBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
    end
    L0_2 = AccountManager
    L1_2 = L0_2
    L0_2 = L0_2.getNoviceGuideState
    L2_2 = "guidematmod"
    L0_2 = L0_2(L1_2, L2_2)
    if not L0_2 then
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameEditMaterialBtnGuide"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
    else
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameEditMaterialBtnGuide"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
    end
    L0_2 = AccountManager
    L1_2 = L0_2
    L0_2 = L0_2.canEditMod
    L2_2 = ArchiveWorldDesc
    L2_2 = L2_2.worldid
    L0_2 = L0_2(L1_2, L2_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "ExhibitionMapFrame"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.IsShown
      L0_2 = L0_2(L1_2)
      if L0_2 == false then
        L0_2 = if_map_plugin_entrance
        L0_2 = L0_2()
        if L0_2 then
          L0_2 = getglobal
          L1_2 = "ArchiveInfoFrameEditModBtn"
          L0_2 = L0_2(L1_2)
          L1_2 = L0_2
          L0_2 = L0_2.Show
          L0_2(L1_2)
      end
    end
    else
      L0_2 = getglobal
      L1_2 = "ArchiveInfoFrameEditModBtn"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
    end
  else
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameEditMaterialBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameEditModBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = IsInIosSpecialReview
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameEditMaterialBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameEditMaterialBtnGuide"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameEditModBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = ArchiveWorldDesc
  L0_2 = L0_2.worldtype
  if L0_2 == 9 then
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameEditMaterialBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameEditModBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = gIsSingleGame
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameCommentBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameEditMaterialBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = GetClientInfo
    L0_2 = L0_2()
    L1_2 = L0_2
    L0_2 = L0_2.setPause
    L2_2 = false
    L0_2(L1_2, L2_2)
  end
end

ArchiveInfoFrame_OnShow = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFrameEditMaterialBtnGuideEffect"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetUVAnimation
  L2_2 = 100
  L3_2 = true
  L0_2(L1_2, L2_2, L3_2)
end

ArchiveInfoFrameEditMaterialBtnGuide_OnShow = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.setNoviceGuideState
  L2_2 = "guidematmod"
  L3_2 = true
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFrameEditMaterialBtnGuide"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

ArchiveInfoFrameEditMaterialBtnGuide_OnClick = L32_1

function L32_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFrameMask"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = nil
  CurArchiveMap = L0_2
  L0_2 = {}
  CurArchiveMapOptions = L0_2
  L0_2 = getglobal
  L1_2 = "MiniWorksFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = SetMiniWorksBoxsDealMsg
    L1_2 = true
    L0_2(L1_2)
  end
end

ArchiveInfoFrame_OnHide = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  
  function L0_2(A0_3, A1_3)
    local L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3
    if A0_3 == "left" then
      L2_3 = AccountManager
      L3_3 = L2_3
      L2_3 = L2_3.getMyWorldList
      L2_3 = L2_3(L3_3)
      while true do
        L4_3 = L2_3
        L3_3 = L2_3.getNumWorld
        L3_3 = L3_3(L4_3)
        if L3_3 < 0 then
          return
        end
        L5_3 = L2_3
        L4_3 = L2_3.getWorldDesc
        L6_3 = L3_3 - 1
        L4_3 = L4_3(L5_3, L6_3)
        if not L4_3 then
          return
        end
        L5_3 = L4_3.worldid
        L6_3 = AccountManager
        L7_3 = L6_3
        L6_3 = L6_3.requestDeleteWorld
        L8_3 = L5_3
        L6_3(L7_3, L8_3)
      end
    end
  end
  
  L1_2 = "\231\161\174\232\174\164\232\166\129\230\184\133\231\169\186\229\133\168\233\131\168\229\173\152\230\161\163\230\149\176\230\141\174\239\188\159\n(\232\139\165\229\173\152\230\161\163\230\149\176\230\141\174\230\175\148\232\190\131\229\164\167\239\188\140\229\143\175\232\131\189\233\156\128\232\138\177\232\180\185\232\190\131\233\149\191\231\154\132\230\151\182\233\151\180\239\188\140\232\175\183\232\128\144\229\191\131\231\173\137\229\190\133\227\128\130\227\128\130)"
  titles = L1_2
  L1_2 = MessageBox
  L2_2 = 5
  L3_2 = titles
  L4_2 = L0_2
  L5_2 = nil
  L1_2(L2_2, L3_2, L4_2, L5_2)
end

ClearAllBtn_OnClick = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = FrameStack
  L0_2 = L0_2.reset
  L1_2 = "LobbyFrame"
  L0_2(L1_2)
  L0_2 = {}
  L0_2.editmode = 2
  L1_2 = ModMgr
  L2_2 = L1_2
  L1_2 = L1_2.getUserDefaultModUUID
  L1_2 = L1_2(L2_2)
  L0_2.uuid = L1_2
  L0_2.isMapMod = false
  L0_2.isnew = true
  L0_2.enterType = 1
  L1_2 = ModsLib_Open
  L2_2 = L0_2
  L1_2(L2_2)
  L1_2 = StatisticsTools
  L2_2 = L1_2
  L1_2 = L1_2.gameEvent
  L3_2 = "ModEvent"
  L4_2 = "\231\130\185\229\135\187\230\143\146\228\187\182\229\186\147\230\140\137\233\146\174"
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getNoviceGuideState
  L3_2 = "guidemods"
  L1_2 = L1_2(L2_2, L3_2)
  if not L1_2 then
    L1_2 = AccountManager
    L2_2 = L1_2
    L1_2 = L1_2.setNoviceGuideState
    L3_2 = "guidemods"
    L4_2 = true
    L1_2(L2_2, L3_2, L4_2)
  end
end

MyModsBtn_OnClick = L32_1

function L32_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.setNoviceGuideState
  L2_2 = "guidemods"
  L3_2 = true
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = getglobal
  L1_2 = "LobbyFrameArchiveFrameMyModsBtnGuide"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

MyModsBtnGuide_OnClick = L32_1

function L32_1()
  local L0_2, L1_2
  L0_2 = HideMapDetailInfo
  L0_2()
end

ArchiveInfoFrameMask_OnClick = L32_1

function L32_1()
  local L0_2, L1_2
  L0_2 = HideMapDetailInfo
  L0_2()
end

ArchiveInfoFrameCloseBtn_OnClick = L32_1

function L32_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ArchiveInfoFrameIntroduce"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    return
  end
  L0_2 = getglobal
  L1_2 = "ExhibitionMapFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = PEC_MapFrameCell_OnClick
    L1_2 = t_exhibitionMap
    L1_2 = L1_2.curSelectMapIndex
    L0_2(L1_2)
  else
    L0_2 = UpdateShareArchiveInfoIntroduce
    L0_2()
  end
end

ArchiveInfoFrameIntroduceBtn_OnClick = L32_1
L32_1 = nil

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = SelectArchiveIndex
  if L0_2 < 0 then
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 13
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
    return
  end
  L0_2 = GetOneArchiveData
  L1_2 = SelectArchiveIndex
  L0_2 = L0_2(L1_2)
  if L0_2 == nil then
    return
  end
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getWorldDesc
  L3_2 = L0_2.index
  L3_2 = L3_2 - 1
  L1_2 = L1_2(L2_2, L3_2)
  L2_2 = L1_2.openpushtype
  if 4 <= L2_2 then
    L2_2 = ShowGameTips
    L3_2 = GetS
    L4_2 = 15
    L3_2 = L3_2(L4_2)
    L4_2 = 3
    L2_2(L3_2, L4_2)
    return
  end
  L2_2 = L1_2.openpushtype
  if L2_2 == 3 then
    L2_2 = IsNewbieWorld
    L3_2 = L1_2.worldid
    L2_2 = L2_2(L3_2)
    if L2_2 == false then
      L2_2 = L1_2.open
      if L2_2 == 0 then
        L2_2 = GetS
        L3_2 = 159
        L2_2 = L2_2(L3_2)
        L3_2 = MessageBox
        L4_2 = 4
        L5_2 = L2_2
        L3_2(L4_2, L5_2)
        L3_2 = getglobal
        L4_2 = "MessageBoxFrame"
        L3_2 = L3_2(L4_2)
        L4_2 = L3_2
        L3_2 = L3_2.SetClientString
        L5_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190"
        L3_2(L4_2, L5_2)
        return
      else
        L2_2 = L1_2.open
        if 0 < L2_2 then
          L2_2 = GetS
          L3_2 = 160
          L2_2 = L2_2(L3_2)
          L3_2 = MessageBox
          L4_2 = 5
          L5_2 = L2_2
          L3_2(L4_2, L5_2)
          L3_2 = getglobal
          L4_2 = "MessageBoxFrame"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.SetClientUserData
          L5_2 = 0
          L6_2 = SelectArchiveIndex
          L3_2(L4_2, L5_2, L6_2)
          L3_2 = getglobal
          L4_2 = "MessageBoxFrame"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.SetClientString
          L5_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190"
          L3_2(L4_2, L5_2)
          return
        end
      end
    end
  end
  L2_2 = L1_2.realowneruin
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getUin
  L3_2 = L3_2(L4_2)
  if L2_2 == L3_2 then
    L2_2 = RequestEnterWorld
    L3_2 = L1_2.worldid
    L4_2 = false
    
    function L5_2(A0_3)
      local L1_3, L2_3, L3_3
      if A0_3 then
        L1_3 = GetRecordPkgManager
        L1_3 = L1_3()
        L2_3 = L1_3
        L1_3 = L1_3.setEdit
        L3_3 = true
        L1_3(L2_3, L3_3)
        L1_3 = ShowLoadingFrame
        L1_3()
        L1_3 = HideLobby
        L1_3()
      end
    end
    
    L2_2(L3_2, L4_2, L5_2)
  else
    L2_2 = ReqSearchMapsByUin
    L3_2 = L1_2.downloaduin
    L2_2(L3_2)
    L2_2 = HideMiniLobby
    L2_2()
    L2_2 = HideLobby
    L2_2()
    L2_2 = getglobal
    L3_2 = "MiniWorksFrame"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Show
    L2_2(L3_2)
    L2_2 = MiniworksGotoLabel
    L3_2 = 6
    L2_2(L3_2)
  end
  L2_2 = statisticsGameEvent
  L3_2 = 40002
  L4_2 = "%lld"
  L5_2 = L1_2.worldid
  L2_2(L3_2, L4_2, L5_2)
end

ArchiveInfoFrameIntroduceRecordEditBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = SelectArchiveIndex
  if L0_2 < 0 then
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 13
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
    return
  end
  L0_2 = GetOneArchiveData
  L1_2 = SelectArchiveIndex
  L0_2 = L0_2(L1_2)
  if L0_2 == nil then
    return
  end
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getWorldDesc
  L3_2 = L0_2.index
  L3_2 = L3_2 - 1
  L1_2 = L1_2(L2_2, L3_2)
  L2_2 = L1_2.openpushtype
  if 4 <= L2_2 then
    L2_2 = ShowGameTips
    L3_2 = GetS
    L4_2 = 15
    L3_2 = L3_2(L4_2)
    L4_2 = 3
    L2_2(L3_2, L4_2)
    return
  end
  L2_2 = L1_2.openpushtype
  if L2_2 == 3 then
    L2_2 = IsNewbieWorld
    L3_2 = L1_2.worldid
    L2_2 = L2_2(L3_2)
    if L2_2 == false then
      L2_2 = L1_2.open
      if L2_2 == 0 then
        L2_2 = GetS
        L3_2 = 159
        L2_2 = L2_2(L3_2)
        L3_2 = MessageBox
        L4_2 = 4
        L5_2 = L2_2
        L3_2(L4_2, L5_2)
        L3_2 = getglobal
        L4_2 = "MessageBoxFrame"
        L3_2 = L3_2(L4_2)
        L4_2 = L3_2
        L3_2 = L3_2.SetClientString
        L5_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190"
        L3_2(L4_2, L5_2)
        return
      else
        L2_2 = L1_2.open
        if 0 < L2_2 then
          L2_2 = GetS
          L3_2 = 160
          L2_2 = L2_2(L3_2)
          L3_2 = MessageBox
          L4_2 = 5
          L5_2 = L2_2
          L3_2(L4_2, L5_2)
          L3_2 = getglobal
          L4_2 = "MessageBoxFrame"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.SetClientUserData
          L5_2 = 0
          L6_2 = SelectArchiveIndex
          L3_2(L4_2, L5_2, L6_2)
          L3_2 = getglobal
          L4_2 = "MessageBoxFrame"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.SetClientString
          L5_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190"
          L3_2(L4_2, L5_2)
          return
        end
      end
    end
  end
  L2_2 = RequestEnterWorld
  L3_2 = L1_2.worldid
  L4_2 = false
  
  function L5_2(A0_3)
    local L1_3, L2_3, L3_3
    if A0_3 then
      L1_3 = GetRecordPkgManager
      L1_3 = L1_3()
      L2_3 = L1_3
      L1_3 = L1_3.setEdit
      L3_3 = false
      L1_3(L2_3, L3_3)
      L1_3 = ShowLoadingFrame
      L1_3()
      L1_3 = HideLobby
      L1_3()
    end
  end
  
  L2_2(L3_2, L4_2, L5_2)
end

ArchiveInfoFrameIntroduceRecordPlayBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = print
  L1_2 = "ArchiveInfoFrameIntroduceStarGameBtn_OnClick"
  L0_2(L1_2)
  L0_2 = CreateMapGuideStep
  if L0_2 == 4 then
    L0_2 = CreateMapGuideStep
    L0_2 = L0_2 + 1
    CreateMapGuideStep = L0_2
  end
  L0_2 = UIActorBodyManager
  L1_2 = L0_2
  L0_2 = L0_2.releaseAvatarIcon
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "ExhibitionMapFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = t_exhibitionMap
    L0_2 = L0_2.getCurSelectMap
    L0_2 = L0_2()
    L1_2 = BreakLawMapControl
    L2_2 = L1_2
    L1_2 = L1_2.VerifyMapID
    L3_2 = L0_2.owid
    L1_2 = L1_2(L2_2, L3_2)
    if L1_2 == 1 then
      L2_2 = ShowGameTips
      L3_2 = GetS
      L4_2 = 10561
      L3_2 = L3_2(L4_2)
      L4_2 = 3
      L2_2(L3_2, L4_2)
      return
    elseif L1_2 == 2 then
      L2_2 = ShowGameTips
      L3_2 = GetS
      L4_2 = 3632
      L3_2 = L3_2(L4_2)
      L4_2 = 3
      L2_2(L3_2, L4_2)
      return
    end
    if L0_2 then
      L2_2 = HandleGmMapCommands
      L3_2 = L0_2
      L2_2 = L2_2(L3_2)
      if L2_2 then
        return
      end
      L2_2 = EnterDownloadedMap
      L3_2 = L0_2
      L2_2 = L2_2(L3_2)
      if L2_2 then
        L2_2 = UIFrameMgr
        L3_2 = L2_2
        L2_2 = L2_2.hideAllFrame
        L2_2(L3_2)
        L2_2 = ShowLoadingFrame
        L2_2()
      end
    end
    return
  end
  L0_2 = -1
  TamedAnimal_RequestReview = L0_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getMyWorldList
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.getNumWorld
  L0_2 = L0_2(L1_2)
  if L0_2 == 0 then
    L0_2 = LobbyFrameCreateNewWorldBtn_OnClick
    L0_2()
    return
  end
  L0_2 = nil
  L1_2 = isEnableNewLobby
  if L1_2 then
    L1_2 = isEnableNewLobby
    L1_2 = L1_2()
    if L1_2 then
      L1_2 = GetInst
      L2_2 = "lobbyDataManager"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.GetCurSelectedArchiveData
      L1_2 = L1_2(L2_2)
      L2_2 = AccountManager
      L3_2 = L2_2
      L2_2 = L2_2.findWorldDesc
      L4_2 = L1_2
      L2_2 = L2_2(L3_2, L4_2)
      L0_2 = L2_2
  end
  else
    L1_2 = SelectArchiveIndex
    if L1_2 == -1 then
      L1_2 = ShowGameTips
      L2_2 = GetS
      L3_2 = 13
      L2_2 = L2_2(L3_2)
      L3_2 = 3
      L1_2(L2_2, L3_2)
      return
    end
    L1_2 = SelectArchiveIndex
    L2_2 = ShareingMapIndex
    if L1_2 == L2_2 then
      L1_2 = GetClientInfo
      L1_2 = L1_2()
      L2_2 = L1_2
      L1_2 = L1_2.isSharingOWorld
      L1_2 = L1_2(L2_2)
      if L1_2 then
        L1_2 = ShowGameTips
        L2_2 = GetS
        L3_2 = 14
        L2_2 = L2_2(L3_2)
        L3_2 = 3
        L1_2(L2_2, L3_2)
        return
      end
    end
    L1_2 = GetOneArchiveData
    L2_2 = SelectArchiveIndex
    L1_2 = L1_2(L2_2)
    if L1_2 == nil then
      return
    end
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.getMyWorldList
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.getWorldDesc
    L4_2 = L1_2.index
    L4_2 = L4_2 - 1
    L2_2 = L2_2(L3_2, L4_2)
    L0_2 = L2_2
  end
  if not L0_2 then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 13
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = L0_2.openpushtype
  if 4 <= L1_2 then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 15
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = L0_2.fromowid
  if nil == L1_2 or L1_2 == 0 then
    L1_2 = L0_2.worldid
  end
  L2_2 = standReportEvent
  L3_2 = "32"
  L4_2 = "MINI_OLDGAMEOPEN_GAME_1"
  L5_2 = "SinglePlayer"
  L6_2 = "click"
  L7_2 = {}
  L8_2 = tostring
  L9_2 = L1_2
  L8_2 = L8_2(L9_2)
  L7_2.cid = L8_2
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
  L2_2 = ""
  L3_2 = tostring
  L4_2 = isMapOwner
  L5_2 = L0_2
  L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L4_2(L5_2)
  L3_2 = L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  L2_2 = L3_2
  L3_2 = L2_2
  L4_2 = "1"
  L2_2 = L3_2 .. L4_2
  L3_2 = L2_2
  L4_2 = tostring
  L5_2 = getMapWorldType
  L6_2 = L0_2
  L5_2, L6_2, L7_2, L8_2, L9_2 = L5_2(L6_2)
  L4_2 = L4_2(L5_2, L6_2, L7_2, L8_2, L9_2)
  L2_2 = L3_2 .. L4_2
  L3_2 = InsertStandReportGameOpenParamArg
  L4_2 = {}
  L4_2.standby1 = L2_2
  L4_2.sceneid = "32"
  L4_2.cardid = "MINI_OLDGAMEOPEN_GAME_1"
  L4_2.compid = "SinglePlayer"
  L3_2(L4_2)
  L3_2 = BreakLawMapControl
  L4_2 = L3_2
  L3_2 = L3_2.VerifyMapID
  L5_2 = L1_2
  L3_2 = L3_2(L4_2, L5_2)
  if L3_2 == 1 then
    L4_2 = ShowGameTips
    L5_2 = GetS
    L6_2 = 10561
    L5_2 = L5_2(L6_2)
    L6_2 = 3
    L4_2(L5_2, L6_2)
    return
  elseif L3_2 == 2 then
    L4_2 = ShowGameTips
    L5_2 = GetS
    L6_2 = 3632
    L5_2 = L5_2(L6_2)
    L6_2 = 3
    L4_2(L5_2, L6_2)
    return
  end
  L4_2 = L0_2.OpenSvr
  if L4_2 ~= 4 then
    L4_2 = L0_2.OpenSvr
    if L4_2 ~= 14 then
      goto lbl_233
    end
  end
  L4_2 = ShowGameTips
  L5_2 = GetS
  L6_2 = 3632
  L5_2 = L5_2(L6_2)
  L6_2 = 3
  L4_2(L5_2, L6_2)
  do return end
  ::lbl_233::
  L4_2 = L0_2.openpushtype
  if L4_2 == 3 then
    L4_2 = IsNewbieWorld
    L5_2 = L0_2.worldid
    L4_2 = L4_2(L5_2)
    if L4_2 == false then
      L4_2 = L0_2.open
      if L4_2 == 0 then
        L4_2 = GetS
        L5_2 = 159
        L4_2 = L4_2(L5_2)
        L5_2 = IsStandAloneMode
        L6_2 = ""
        L5_2 = L5_2(L6_2)
        if L5_2 then
          L5_2 = GetS
          L6_2 = 15
          L5_2 = L5_2(L6_2)
          L4_2 = L5_2
        end
        L5_2 = MessageBox
        L6_2 = 4
        L7_2 = L4_2
        L5_2(L6_2, L7_2)
        L5_2 = getglobal
        L6_2 = "MessageBoxFrame"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.SetClientString
        L7_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190"
        L5_2(L6_2, L7_2)
        return
      else
        L4_2 = L0_2.open
        if 0 < L4_2 then
          L4_2 = GetS
          L5_2 = 160
          L4_2 = L4_2(L5_2)
          L5_2 = MessageBox
          L6_2 = 5
          L7_2 = L4_2
          L5_2(L6_2, L7_2)
          L5_2 = getglobal
          L6_2 = "MessageBoxFrame"
          L5_2 = L5_2(L6_2)
          L6_2 = L5_2
          L5_2 = L5_2.SetClientUserData
          L7_2 = 0
          L8_2 = SelectArchiveIndex
          L5_2(L6_2, L7_2, L8_2)
          L5_2 = getglobal
          L6_2 = "MessageBoxFrame"
          L5_2 = L5_2(L6_2)
          L6_2 = L5_2
          L5_2 = L5_2.SetClientString
          L7_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190"
          L5_2(L6_2, L7_2)
          return
        end
      end
    end
  end
  L4_2 = CheckPassPortInfo
  L5_2 = L0_2
  L4_2 = L4_2(L5_2)
  if L4_2 ~= 0 then
    return
  end
  
  function L4_2()
    local L0_3, L1_3, L2_3, L3_3
    L0_3 = RequestEnterWorld
    L1_3 = worldInfo
    L1_3 = L1_3.worldid
    L2_3 = false
    
    function L3_3(A0_4)
      local L1_4, L2_4, L3_4, L4_4, L5_4, L6_4, L7_4, L8_4, L9_4
      if A0_4 then
        L1_4 = EnterWorld_ExtraSet
        L2_4 = ""
        L3_4 = 1
        L1_4(L2_4, L3_4)
        L1_4 = HideLobby
        L1_4()
        L1_4 = ShowLoadingFrame
        L1_4()
        L1_4 = ns_ma
        L1_4 = L1_4.ma_play_map_set_enter
        L2_4 = {}
        L2_4.where = "single"
        L1_4(L2_4)
        L1_4 = worldInfo
        L1_4 = L1_4.realowneruin
        if 1 < L1_4 then
          L1_4 = worldInfo
          L1_4 = L1_4.owneruin
          L2_4 = worldInfo
          L2_4 = L2_4.realowneruin
          if L1_4 ~= L2_4 then
            L1_4 = statisticsGameEvent
            L2_4 = 8007
            L3_4 = "%d"
            L4_4 = worldInfo
            L4_4 = L4_4.worldType
            L1_4(L2_4, L3_4, L4_4)
            L1_4 = statisticsGameEvent
            L2_4 = 8008
            L3_4 = "%d"
            L4_4 = worldInfo
            L4_4 = L4_4.gameLabel
            L1_4(L2_4, L3_4, L4_4)
            L1_4 = AccountManager
            L2_4 = L1_4
            L1_4 = L1_4.findWorldDesc
            L3_4 = worldInfo
            L3_4 = L3_4.worldid
            L1_4 = L1_4(L2_4, L3_4)
            if L1_4 then
              L1_4 = worldInfo
              L1_4 = L1_4.translate_supportlang
              L2_4 = math
              L2_4 = L2_4.pow
              L3_4 = 2
              L4_4 = worldInfo
              L4_4 = L4_4.translate_sourcelang
              L2_4 = L2_4(L3_4, L4_4)
              if L1_4 > L2_4 then
                L1_4 = statisticsGameEvent
                L2_4 = 62002
                L3_4 = "%s"
                L4_4 = tostring
                L5_4 = worldInfo
                L5_4 = L5_4.translate_currentlang
                L4_4 = L4_4(L5_4)
                L5_4 = "%s"
                L6_4 = tostring
                L7_4 = worldInfo
                L7_4 = L7_4.worldid
                L6_4 = L6_4(L7_4)
                L7_4 = "%s"
                L8_4 = tostring
                L9_4 = worldInfo
                L9_4 = L9_4.fromowid
                L8_4, L9_4 = L8_4(L9_4)
                L1_4(L2_4, L3_4, L4_4, L5_4, L6_4, L7_4, L8_4, L9_4)
              end
            end
        end
        else
          L1_4 = statisticsGameEvent
          L2_4 = 8006
          L3_4 = "%d"
          L4_4 = worldInfo
          L4_4 = L4_4.worldType
          L1_4(L2_4, L3_4, L4_4)
        end
      end
    end
    
    L0_3(L1_3, L2_3, L3_3)
  end
  
  L5_2 = setReportParamsCache
  if L5_2 then
    L5_2 = setReportParamsCache
    L6_2 = "32"
    L7_2 = "MINI_OLDGAMEOPEN_GAME_1"
    L8_2 = "SinglePlayer"
    L9_2 = g_stat_game_src
    L9_2 = L9_2.archive_save_to_single
    L5_2(L6_2, L7_2, L8_2, L9_2)
  end
  L5_2 = ns_LongTimeShareMap
  L5_2 = L5_2.warning
  L6_2 = L0_2.worldid
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = Log
    L6_2 = "self map LongTimeShareMap need warning "
    L5_2(L6_2)
    L5_2 = MessageBox
    L6_2 = 21
    L7_2 = GetS
    L8_2 = 9139
    L7_2 = L7_2(L8_2)
    
    function L8_2(A0_3)
      local L1_3, L2_3, L3_3, L4_3, L5_3, L6_3
      if A0_3 == "left" then
        L1_3 = Log
        L2_3 = "press left"
        L1_3(L2_3)
        L1_3 = RequestEnterWorld_callback
        L1_3()
      else
        L1_3 = Log
        L2_3 = "press right"
        L1_3(L2_3)
        L1_3 = GetOneArchiveData
        L2_3 = SelectArchiveIndex
        L1_3 = L1_3(L2_3)
        if L1_3 == nil then
          return
        end
        L2_3 = AccountManager
        L3_3 = L2_3
        L2_3 = L2_3.getMyWorldList
        L2_3 = L2_3(L3_3)
        L3_3 = L2_3
        L2_3 = L2_3.getWorldDesc
        L4_3 = L1_3.index
        L4_3 = L4_3 - 1
        L2_3 = L2_3(L3_3, L4_3)
        L3_3 = GetChannelConfig
        L3_3 = L3_3()
        L4_3 = L3_3
        L3_3 = L3_3.getVersionParamInt
        L5_3 = "ShareExsitMod"
        L6_3 = 1
        L3_3 = L3_3(L4_3, L5_3, L6_3)
        if L3_3 ~= 1 and L2_3 ~= nil then
          L3_3 = AccountManager
          L4_3 = L3_3
          L3_3 = L3_3.isExistMod
          L5_3 = L2_3.worldid
          L3_3 = L3_3(L4_3, L5_3)
          if L3_3 then
            L3_3 = ShowGameTips
            L4_3 = GetS
            L5_3 = 3809
            L4_3 = L4_3(L5_3)
            L5_3 = 3
            L3_3(L4_3, L5_3)
            return
          end
        end
        L3_3 = getglobal
        L4_3 = "ShareArchiveInfoFrame"
        L3_3 = L3_3(L4_3)
        L4_3 = L3_3
        L3_3 = L3_3.SetClientUserData
        L5_3 = 0
        L6_3 = SelectArchiveIndex
        L3_3(L4_3, L5_3, L6_3)
        L3_3 = getglobal
        L4_3 = "ShareArchiveInfoFrame"
        L3_3 = L3_3(L4_3)
        L4_3 = L3_3
        L3_3 = L3_3.SetClientUserData
        L5_3 = 1
        L6_3 = 2
        L3_3(L4_3, L5_3, L6_3)
        L3_3 = getglobal
        L4_3 = "ShareArchiveInfoFrame"
        L3_3 = L3_3(L4_3)
        L4_3 = L3_3
        L3_3 = L3_3.Show
        L3_3(L4_3)
      end
    end
    
    L5_2(L6_2, L7_2, L8_2)
  else
    L5_2 = L4_2
    L5_2()
  end
end

ArchiveInfoFrameIntroduceStarGameBtn_OnClick = L33_1
L33_1 = {}
ns_LongTimeShareMap = L33_1
L33_1 = ns_LongTimeShareMap
L34_1 = "set_backup_time"

function L35_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L1_2 = A0_2.realowneruin
  if 1000 <= L1_2 then
    L1_2 = A0_2.owneruin
    L2_2 = A0_2.realowneruin
    if L1_2 == L2_2 then
      L1_2 = getkv
      L2_2 = "play_history"
      L3_2 = "self_map_play"
      L1_2 = L1_2(L2_2, L3_2)
      if not L1_2 then
        L1_2 = {}
      end
      L2_2 = A0_2.worldid
      L3_2 = A0_2.worldid
      L3_2 = L1_2[L3_2]
      if not L3_2 then
        L3_2 = {}
      end
      L1_2[L2_2] = L3_2
      L2_2 = A0_2.worldid
      L2_2 = L1_2[L2_2]
      L3_2 = getServerNow
      L3_2 = L3_2()
      L2_2.backup_time = L3_2
      L2_2 = setkv
      L3_2 = "play_history"
      L4_2 = L1_2
      L5_2 = "self_map_play"
      L2_2(L3_2, L4_2, L5_2)
    end
  end
end

L33_1[L34_1] = L35_1
L33_1 = ns_LongTimeShareMap
L34_1 = "warning"

function L35_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L1_2 = getkv
  L2_2 = "play_history"
  L3_2 = "self_map_play"
  L1_2 = L1_2(L2_2, L3_2)
  if not L1_2 then
    L1_2 = {}
  end
  L2_2 = L1_2[A0_2]
  if L2_2 then
    L2_2 = L1_2[A0_2]
    L2_2 = L2_2.backup_time
    if L2_2 then
      L2_2 = L1_2[A0_2]
      L2_2 = L2_2.play_time
      if L2_2 then
        L2_2 = L1_2[A0_2]
        L2_2 = L2_2.play_time
        if 1800 <= L2_2 then
          L2_2 = L1_2[A0_2]
          L2_2 = L2_2.backup_time
          if L2_2 then
            L1_2[A0_2] = nil
            L2_2 = setkv
            L3_2 = "play_history"
            L4_2 = L1_2
            L5_2 = "self_map_play"
            L2_2(L3_2, L4_2, L5_2)
            L2_2 = true
            return L2_2
          end
        end
      end
    end
  end
  L2_2 = false
  return L2_2
end

L33_1[L34_1] = L35_1
L33_1 = ns_LongTimeShareMap
L34_1 = "set_play_time"

function L35_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = getkv
  L2_2 = "play_history"
  L3_2 = "self_map_play"
  L1_2 = L1_2(L2_2, L3_2)
  if not L1_2 then
    L1_2 = {}
  end
  L2_2 = L1_2[A0_2]
  if L2_2 then
    L2_2 = L1_2[A0_2]
    L2_2 = L2_2.backup_time
    if L2_2 then
      L2_2 = 0
      L3_2 = WorldMgr
      if L3_2 then
        L3_2 = WorldMgr
        L3_2 = L3_2.getWorldTime
        if L3_2 then
          L3_2 = WorldMgr
          L4_2 = L3_2
          L3_2 = L3_2.getWorldTime
          L3_2 = L3_2(L4_2)
          L2_2 = L3_2 + 36000
      end
      else
        L2_2 = 36000
      end
      if 36000 <= L2_2 then
        L3_2 = L1_2[A0_2]
        L4_2 = math
        L4_2 = L4_2.floor
        L5_2 = L2_2 * 0.05
        L4_2 = L4_2(L5_2)
        L3_2.play_time = L4_2
        L3_2 = setkv
        L4_2 = "play_history"
        L5_2 = L1_2
        L6_2 = "self_map_play"
        L3_2(L4_2, L5_2, L6_2)
      end
    end
  end
end

L33_1[L34_1] = L35_1

function L33_1(A0_2, A1_2, A2_2, A3_2, A4_2)
  local L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2
  if not A4_2 then
    L5_2 = GetIsRequestingEnterGame
    L5_2 = L5_2()
    if L5_2 == true then
      return
    end
  end
  L5_2 = getglobal
  L6_2 = "LoadingFrame"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.IsShown
  L5_2 = L5_2(L6_2)
  if L5_2 then
    return
  end
  L5_2 = ClientCurGame
  if L5_2 then
    L5_2 = ClientCurGame
    L5_2 = L5_2.isInGame
    if L5_2 then
      L5_2 = ClientCurGame
      L6_2 = L5_2
      L5_2 = L5_2.isInGame
      L5_2 = L5_2(L6_2)
      if L5_2 then
        return
      end
    end
  end
  L5_2 = SetIsRequestingEnterGame
  L6_2 = true
  L5_2(L6_2)
  L5_2 = BreakLawMapControl
  L6_2 = L5_2
  L5_2 = L5_2.VerifyMapID
  L7_2 = A0_2
  L5_2 = L5_2(L6_2, L7_2)
  if L5_2 == 1 then
    L6_2 = ShowGameTips
    L7_2 = GetS
    L8_2 = 10561
    L7_2 = L7_2(L8_2)
    L8_2 = 3
    L6_2(L7_2, L8_2)
    return
  elseif L5_2 == 2 then
    L6_2 = ShowGameTips
    L7_2 = GetS
    L8_2 = 3632
    L7_2 = L7_2(L8_2)
    L8_2 = 3
    L6_2(L7_2, L8_2)
    return
  end
  L6_2 = GetInst
  L7_2 = "TeamupService"
  L6_2 = L6_2(L7_2)
  if L6_2 then
    L8_2 = L6_2
    L7_2 = L6_2.IsInTeam
    L9_2 = AccountManager
    L10_2 = L9_2
    L9_2 = L9_2.getUin
    L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2 = L9_2(L10_2)
    L7_2 = L7_2(L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2)
    if L7_2 then
      L7_2 = ShowGameTips
      L8_2 = GetS
      L9_2 = 26045
      L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2 = L8_2(L9_2)
      L7_2(L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2)
      return
    end
  end
  if not A1_2 then
    A1_2 = false
  end
  L7_2 = Log
  L8_2 = "RequestEnterWorld worldid="
  L9_2 = A0_2
  L10_2 = " isMultiplayer="
  L11_2 = tostring
  L12_2 = A1_2
  L11_2 = L11_2(L12_2)
  L8_2 = L8_2 .. L9_2 .. L10_2 .. L11_2
  L7_2(L8_2)
  L7_2 = nil
  L8_2 = LuaInterface
  L9_2 = L8_2
  L8_2 = L8_2.band
  L10_2 = LMF_Default
  L11_2 = LuaInterface
  L12_2 = L11_2
  L11_2 = L11_2.bnot
  L13_2 = LMF_ParseComponents
  L11_2, L12_2, L13_2, L14_2, L15_2 = L11_2(L12_2, L13_2)
  L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2)
  L9_2 = ModMgr
  L10_2 = L9_2
  L9_2 = L9_2.loadWorldMods
  L11_2 = A0_2
  L12_2 = L8_2
  L9_2(L10_2, L11_2, L12_2)
  L9_2 = 0
  L10_2 = ModMgr
  L11_2 = L10_2
  L10_2 = L10_2.getMapModCount
  L10_2 = L10_2(L11_2)
  L10_2 = L10_2 - 1
  L11_2 = 1
  for L12_2 = L9_2, L10_2, L11_2 do
    L13_2 = ModMgr
    L14_2 = L13_2
    L13_2 = L13_2.getMapModDescByIndex
    L15_2 = L12_2
    L13_2 = L13_2(L14_2, L15_2)
    L14_2 = L13_2.modtype
    if L14_2 == 1 then
      L7_2 = L13_2.uuid
    end
  end
  L9_2 = ModMgr
  L10_2 = L9_2
  L9_2 = L9_2.unLoadCurMods
  L11_2 = A0_2
  L12_2 = false
  L9_2(L10_2, L11_2, L12_2)
  L9_2 = {}
  L9_2.worldid = A0_2
  L9_2.isMultiplayer = A1_2
  L9_2.matmodUuid = L7_2
  
  function L10_2(...)
    local L1_3, L2_3
    L1_3 = SetIsRequestingEnterGame
    L2_3 = false
    L1_3(L2_3)
    L1_3 = callback
    L2_3 = ...
    L1_3(L2_3)
  end
  
  L9_2.callback = L10_2
  L9_2.userdata = A3_2
  if L7_2 then
    L10_2 = isEducationalVersion
    if L10_2 then
      L10_2 = ifNetworkStateOK
      L10_2 = L10_2()
      if not L10_2 then
        L10_2 = OnRespGetMatModState
        L11_2 = true
        L12_2 = L9_2
        L10_2(L11_2, L12_2)
      else
        L10_2 = ReqGetMaterialModUnlocked
        L11_2 = L7_2
        L12_2 = OnRespGetMatModState
        L13_2 = L9_2
        L10_2(L11_2, L12_2, L13_2)
      end
      return
    end
    L10_2 = IsStandAloneMode
    L11_2 = ""
    L10_2 = L10_2(L11_2)
    if L10_2 then
      L10_2 = OnRespGetMatModState
      L11_2 = false
      L12_2 = L9_2
      L10_2(L11_2, L12_2)
    else
      L10_2 = ReqGetMaterialModUnlocked
      L11_2 = L7_2
      L12_2 = OnRespGetMatModState
      L13_2 = L9_2
      L10_2(L11_2, L12_2, L13_2)
    end
  else
    L10_2 = OnRespGetMatModState
    L11_2 = true
    L12_2 = L9_2
    L10_2(L11_2, L12_2)
  end
end

RequestEnterWorld = L33_1

function L33_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L2_2 = Log
  L3_2 = "OnRespGetMatModState unlocked="
  L4_2 = tostring
  L5_2 = A0_2
  L4_2 = L4_2(L5_2)
  L3_2 = L3_2 .. L4_2
  L2_2(L3_2)
  L2_2 = A1_2.worldid
  L3_2 = A1_2.isMultiplayer
  L4_2 = print
  L5_2 = "OnRespGetMatModState==1"
  L6_2 = L2_2
  L4_2(L5_2, L6_2)
  L4_2 = BreakLawMapControl
  L5_2 = L4_2
  L4_2 = L4_2.VerifyMapID
  L6_2 = L2_2
  L4_2 = L4_2(L5_2, L6_2)
  if L4_2 == 1 then
    L5_2 = ShowGameTips
    L6_2 = GetS
    L7_2 = 10561
    L6_2 = L6_2(L7_2)
    L7_2 = 3
    L5_2(L6_2, L7_2)
    return
  elseif L4_2 == 2 then
    L5_2 = ShowGameTips
    L6_2 = GetS
    L7_2 = 3632
    L6_2 = L6_2(L7_2)
    L7_2 = 3
    L5_2(L6_2, L7_2)
    return
  end
  L5_2 = ModMgr
  L6_2 = L5_2
  L5_2 = L5_2.clearDisableWorldMods
  L5_2(L6_2)
  L5_2 = CloudRoomEntranceCtrl
  L6_2 = L5_2
  L5_2 = L5_2.ClearRoomInfo
  L5_2(L6_2)
  L5_2 = AccountManager
  L6_2 = L5_2
  L5_2 = L5_2.requestEnterWorld
  L7_2 = L2_2
  L8_2 = L3_2
  L5_2 = L5_2(L6_2, L7_2, L8_2)
  if L5_2 then
    L5_2 = A1_2.callback
    if L5_2 then
      L5_2 = A1_2.callback
      L6_2 = true
      L7_2 = A1_2.userdata
      L5_2(L6_2, L7_2)
    end
    L5_2 = OWorldList
    L6_2 = L5_2
    L5_2 = L5_2.getInstance
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.getWorldType
    L7_2 = L2_2
    L5_2 = L5_2(L6_2, L7_2)
    if L5_2 == 0 then
      L6_2 = StatisticsTools
      L7_2 = L6_2
      L6_2 = L6_2.gameEvent
      L8_2 = "EnterSurviveWNum"
      L6_2(L7_2, L8_2)
    elseif L5_2 == 1 or L5_2 == 3 then
      L6_2 = StatisticsTools
      L7_2 = L6_2
      L6_2 = L6_2.gameEvent
      L8_2 = "EnterCreateWNum"
      L6_2(L7_2, L8_2)
    elseif L5_2 == 2 then
      L6_2 = StatisticsTools
      L7_2 = L6_2
      L6_2 = L6_2.gameEvent
      L8_2 = "EnterExtremityWNum"
      L6_2(L7_2, L8_2)
    elseif L5_2 == 4 then
      L6_2 = StatisticsTools
      L7_2 = L6_2
      L6_2 = L6_2.gameEvent
      L8_2 = "EnterGameMakerWNum"
      L6_2(L7_2, L8_2)
    end
  else
    L5_2 = A1_2.callback
    if L5_2 then
      L5_2 = A1_2.callback
      L6_2 = false
      L7_2 = A1_2.userdata
      L5_2(L6_2, L7_2)
    end
  end
end

OnRespGetMatModState = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = IsArchiveMapCollaborationMode
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameIntroduceStarOnlineBtnName"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetText
    L2_2 = GetS
    L3_2 = 25825
    L2_2, L3_2 = L2_2(L3_2)
    L0_2(L1_2, L2_2, L3_2)
  else
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameIntroduceStarOnlineBtnName"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetText
    L2_2 = GetS
    L3_2 = 3768
    L2_2, L3_2 = L2_2(L3_2)
    L0_2(L1_2, L2_2, L3_2)
  end
end

ArchiveInfoFrameIntroduceStarOnlineBtn_OnShow = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = IsArchiveMapCollaborationMode
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_tempName"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetText
    L2_2 = GetS
    L3_2 = 25825
    L2_2, L3_2 = L2_2(L3_2)
    L0_2(L1_2, L2_2, L3_2)
  else
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_tempName"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetText
    L2_2 = GetS
    L3_2 = 3768
    L2_2, L3_2 = L2_2(L3_2)
    L0_2(L1_2, L2_2, L3_2)
  end
end

ArchiveInfoFrameIntroduceStarOnlineBtn_temp_OnShow = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = nil
  L1_2 = IsArchiveMapCollaborationMode
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = CollaborationModeIllegalReportTime
    if L1_2 then
      L1_2 = AccountManager
      L2_2 = L1_2
      L1_2 = L1_2.getSvrTime
      L1_2 = L1_2(L2_2)
      L2_2 = CollaborationModeIllegalReportTime
      if L1_2 < L2_2 then
        L1_2 = ShowGameTipsWithoutFilter
        L2_2 = GetS
        L3_2 = 25824
        L4_2 = os
        L4_2 = L4_2.date
        L5_2 = "%Y-%m-%d %H:%M"
        L6_2 = CollaborationModeIllegalReportTime
        L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L4_2(L5_2, L6_2)
        L2_2 = L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
        L3_2 = 3
        L1_2(L2_2, L3_2)
        return
      end
    end
    L1_2 = ns_data
    L1_2 = L1_2.IsGameFunctionProhibited
    L2_2 = "cr"
    L3_2 = 25824
    L4_2 = 25824
    L1_2 = L1_2(L2_2, L3_2, L4_2)
    if L1_2 then
      return
    end
    L1_2 = AccountManager
    L2_2 = L1_2
    L1_2 = L1_2.findWorldDesc
    L3_2 = gCreateRoomWorldID
    L1_2 = L1_2(L2_2, L3_2)
    if L1_2 == nil then
      return
    end
    L0_2 = L1_2.fromowid
    if nil == L0_2 or L0_2 == 0 then
      L0_2 = L1_2.worldid
    end
    L2_2 = standReportEvent
    L3_2 = "32"
    L4_2 = "MINI_OLDGAMEOPEN_GAME_1"
    L5_2 = "FriendsPlay"
    L6_2 = "click"
    L7_2 = {}
    L8_2 = tostring
    L9_2 = L0_2
    L8_2 = L8_2(L9_2)
    L7_2.cid = L8_2
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
    L2_2 = ""
    L3_2 = tostring
    L4_2 = isMapOwner
    L5_2 = L1_2
    L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L4_2(L5_2)
    L3_2 = L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
    L2_2 = L3_2
    L3_2 = L2_2
    L4_2 = "3"
    L2_2 = L3_2 .. L4_2
    L3_2 = L2_2
    L4_2 = tostring
    L5_2 = getMapWorldType
    L6_2 = L1_2
    L5_2, L6_2, L7_2, L8_2, L9_2 = L5_2(L6_2)
    L4_2 = L4_2(L5_2, L6_2, L7_2, L8_2, L9_2)
    L2_2 = L3_2 .. L4_2
    L3_2 = InsertStandReportGameOpenParamArg
    L4_2 = {}
    L4_2.standby1 = L2_2
    L4_2.sceneid = "32"
    L4_2.cardid = "MINI_OLDGAMEOPEN_GAME_1"
    L4_2.compid = "FriendsPlay"
    L3_2(L4_2)
    L3_2 = L1_2.openpushtype
    if L3_2 == 3 then
      L3_2 = IsNewbieWorld
      L4_2 = gCreateRoomWorldID
      L3_2 = L3_2(L4_2)
      if L3_2 == false then
        L3_2 = L1_2.open
        if L3_2 == 0 then
          L3_2 = GetS
          L4_2 = 159
          L3_2 = L3_2(L4_2)
          L4_2 = MessageBox
          L5_2 = 4
          L6_2 = L3_2
          L4_2(L5_2, L6_2)
          L4_2 = getglobal
          L5_2 = "MessageBoxFrame"
          L4_2 = L4_2(L5_2)
          L5_2 = L4_2
          L4_2 = L4_2.SetClientString
          L6_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190"
          L4_2(L5_2, L6_2)
          return
        end
        L3_2 = GetS
        L4_2 = 160
        L3_2 = L3_2(L4_2)
        L4_2 = MessageBox
        L5_2 = 5
        L6_2 = L3_2
        L4_2(L5_2, L6_2)
        L4_2 = getglobal
        L5_2 = "MessageBoxFrame"
        L4_2 = L4_2(L5_2)
        L5_2 = L4_2
        L4_2 = L4_2.SetClientUserData
        L6_2 = 0
        L7_2 = SelectArchiveIndex
        L4_2(L5_2, L6_2, L7_2)
        L4_2 = getglobal
        L5_2 = "MessageBoxFrame"
        L4_2 = L4_2(L5_2)
        L5_2 = L4_2
        L4_2 = L4_2.SetClientString
        L6_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190"
        L4_2(L5_2, L6_2)
        return
      end
    end
    L3_2 = L1_2.openpushtype
    if 4 <= L3_2 then
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 15
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
      return
    end
    L3_2 = getglobal
    L4_2 = "PlayerExhibitionCenter"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.IsShown
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L3_2 = PEC_SetJumpToFrameName
      L4_2 = "RoomFrame"
      L3_2(L4_2)
    end
    L3_2 = gCreateRoomWorldID
    FastOnlineWID = L3_2
    
    function L3_2(A0_3, A1_3)
      local L2_3, L3_3, L4_3
      if A0_3 == "right" then
        L2_3 = getglobal
        L3_3 = "LoadLoopFrame"
        L2_3 = L2_3(L3_3)
        L3_3 = L2_3
        L2_3 = L2_3.IsShown
        L2_3 = L2_3(L3_3)
        if L2_3 then
          return
        end
        L2_3 = AccountManager
        L3_3 = L2_3
        L2_3 = L2_3.loginRoomServer
        L4_3 = false
        L2_3 = L2_3(L3_3, L4_3)
        if L2_3 then
          L2_3 = ShowLoadLoopFrame
          L3_3 = true
          L4_3 = "file:lobby -- func:ArchiveInfoFrameIntroduceStarOnlineBtn_OnClick"
          L2_3(L3_3, L4_3)
          L2_3 = false
          IsLanRoom = L2_3
          L2_3 = true
          IsCreatingColloborationModeRoom = L2_3
          L2_3 = OpenRoom
          L2_3()
        else
        end
      end
    end
    
    L4_2 = MessageBox
    L5_2 = 31
    L6_2 = GetS
    L7_2 = 25821
    L6_2 = L6_2(L7_2)
    L7_2 = L3_2
    L8_2 = nil
    L4_2(L5_2, L6_2, L7_2, L8_2)
  else
    L1_2 = ns_data
    L1_2 = L1_2.IsGameFunctionProhibited
    L2_2 = "r"
    L3_2 = 10572
    L4_2 = 10592
    L1_2 = L1_2(L2_2, L3_2, L4_2)
    if L1_2 then
      return
    end
    L1_2 = ArchiveWorldDesc
    L0_2 = L1_2.fromowid
    if nil == L0_2 or L0_2 == 0 then
      L1_2 = ArchiveWorldDesc
      L0_2 = L1_2.worldid
    end
    L1_2 = standReportEvent
    L2_2 = "32"
    L3_2 = "MINI_OLDGAMEOPEN_GAME_1"
    L4_2 = "MultiplePlayer"
    L5_2 = "click"
    L6_2 = {}
    L7_2 = tostring
    L8_2 = L0_2
    L7_2 = L7_2(L8_2)
    L6_2.cid = L7_2
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
    L1_2 = ArchiveWorldDesc
    L1_2 = L1_2.openpushtype
    if L1_2 == 3 then
      L1_2 = IsNewbieWorld
      L2_2 = ArchiveWorldDesc
      L2_2 = L2_2.worldid
      L1_2 = L1_2(L2_2)
      if L1_2 == false then
        L1_2 = ArchiveWorldDesc
        L1_2 = L1_2.open
        if L1_2 == 0 then
          L1_2 = GetS
          L2_2 = 159
          L1_2 = L1_2(L2_2)
          L2_2 = MessageBox
          L3_2 = 4
          L4_2 = L1_2
          L2_2(L3_2, L4_2)
          L2_2 = getglobal
          L3_2 = "MessageBoxFrame"
          L2_2 = L2_2(L3_2)
          L3_2 = L2_2
          L2_2 = L2_2.SetClientString
          L4_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190"
          L2_2(L3_2, L4_2)
          return
        end
        L1_2 = GetS
        L2_2 = 160
        L1_2 = L1_2(L2_2)
        L2_2 = MessageBox
        L3_2 = 5
        L4_2 = L1_2
        L2_2(L3_2, L4_2)
        L2_2 = getglobal
        L3_2 = "MessageBoxFrame"
        L2_2 = L2_2(L3_2)
        L3_2 = L2_2
        L2_2 = L2_2.SetClientUserData
        L4_2 = 0
        L5_2 = SelectArchiveIndex
        L2_2(L3_2, L4_2, L5_2)
        L2_2 = getglobal
        L3_2 = "MessageBoxFrame"
        L2_2 = L2_2(L3_2)
        L3_2 = L2_2
        L2_2 = L2_2.SetClientString
        L4_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190"
        L2_2(L3_2, L4_2)
        return
      end
    end
    L1_2 = ArchiveWorldDesc
    L1_2 = L1_2.openpushtype
    if 4 <= L1_2 then
      L1_2 = ShowGameTips
      L2_2 = GetS
      L3_2 = 15
      L2_2 = L2_2(L3_2)
      L3_2 = 3
      L1_2(L2_2, L3_2)
      return
    end
    L1_2 = getglobal
    L2_2 = "PlayerExhibitionCenter"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.IsShown
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = PEC_SetJumpToFrameName
      L2_2 = "RoomFrame"
      L1_2(L2_2)
    end
    L1_2 = ArchiveWorldDesc
    L1_2 = L1_2.worldid
    FastOnlineWID = L1_2
    L1_2 = ArchiveWorldDesc
    L1_2 = L1_2.fromowid
    if not L1_2 or L1_2 == 0 then
      L2_2 = ArchiveWorldDesc
      L1_2 = L2_2.worldid
    end
    L2_2 = IsDownloadMap
    L3_2 = ArchiveWorldDesc
    L2_2 = L2_2(L3_2)
    L3_2 = CheckMapOpenOnline
    L4_2 = L1_2
    L5_2 = ArchiveWorldDesc
    L5_2 = L5_2.open
    L6_2 = L2_2
    L7_2 = ArchiveWorldDesc
    L7_2 = L7_2.worldid
    L3_2 = L3_2(L4_2, L5_2, L6_2, L7_2)
    if not L3_2 then
      return
    end
    L3_2 = MultiplayerLobbyFrameRoom
    L3_2()
  end
  L1_2 = SetIsLocalMap
  L2_2 = true
  L1_2(L2_2)
  L1_2 = IsArchiveMapCollaborationMode
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = setReportParamsCache
    if L1_2 then
      L1_2 = print
      L2_2 = "\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[ArchiveInfoFrameIntroduceStarOnlineBtn_OnClick]\231\130\185\229\135\187\229\165\189\229\143\139\229\141\143\228\189\156"
      L1_2(L2_2)
      L1_2 = setReportParamsCache
      L2_2 = "32"
      L3_2 = "MINI_OLDGAMEOPEN_GAME_1"
      L4_2 = "FriendsPlay"
      L5_2 = g_stat_game_src
      L5_2 = L5_2.archive_cooperate_to_single
      L6_2 = {}
      L7_2 = tostring
      L8_2 = L0_2
      L7_2 = L7_2(L8_2)
      L6_2.cid = L7_2
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
    end
  else
    L1_2 = setEntranceLocked
    L2_2 = false
    L1_2(L2_2)
    L1_2 = setReportParamsCache
    if L1_2 then
      L1_2 = print
      L2_2 = "\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[ArchiveInfoFrameIntroduceStarOnlineBtn_OnClick]\231\130\185\229\135\187\229\164\154\228\186\186\230\184\184\230\136\143"
      L1_2(L2_2)
      L1_2 = setReportParamsCache
      L2_2 = "32"
      L3_2 = "MINI_OLDGAMEOPEN_GAME_1"
      L4_2 = "MultiplePlayer"
      L5_2 = g_stat_game_src
      L5_2 = L5_2.archive_save_to_multi
      L6_2 = {}
      L7_2 = tostring
      L8_2 = L0_2
      L7_2 = L7_2(L8_2)
      L6_2.cid = L7_2
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
      L1_2 = setEntranceLocked
      L2_2 = true
      L1_2(L2_2)
    end
  end
end

ArchiveInfoFrameIntroduceStarOnlineBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = CurArchiveMap
  if L0_2 then
    L0_2 = CurArchiveMap
    L0_2 = L0_2.owid
    if L0_2 then
      L0_2 = tostring
      L1_2 = CurArchiveMap
      L1_2 = L1_2.owid
      L0_2 = L0_2(L1_2)
      if L0_2 then
        goto lbl_15
      end
    end
  end
  L0_2 = 0
  ::lbl_15::
  L1_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L2_2 = "MINI_MAP_DETAIL_1"
  L3_2 = "MapCollect"
  L4_2 = "click"
  L5_2 = {}
  L5_2.cid = L0_2
  L1_2(L2_2, L3_2, L4_2, L5_2)
  L1_2 = getglobal
  L2_2 = "MiniWorksFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.IsShown
  L1_2 = L1_2(L2_2)
  if not L1_2 then
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.IsShown
    L1_2 = L1_2(L2_2)
    if not L1_2 then
      goto lbl_52
    end
  end
  L1_2 = CurArchiveMap
  if L1_2 then
    L1_2 = IsMapCollected
    L2_2 = CurArchiveMap
    L2_2 = L2_2.owid
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = ReqRemoveCollectMap
      L2_2 = CurArchiveMap
      L1_2(L2_2)
    else
      L1_2 = ReqAddCollectMap
      L2_2 = CurArchiveMap
      L1_2(L2_2)
    end
  end
  ::lbl_52::
  L1_2 = getglobal
  L2_2 = "ExhibitionMapFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = CurArchiveMap
    if L1_2 then
      L1_2 = IsMapCollected
      L2_2 = CurArchiveMap
      L2_2 = L2_2.owid
      L1_2 = L1_2(L2_2)
      if L1_2 then
        L1_2 = t_exhibition
        L1_2 = L1_2.isHost
        if L1_2 then
          L1_2 = t_exhibitionMap
          L1_2 = L1_2.cancelCollect
          L1_2()
        end
        L1_2 = ReqRemoveCollectMap
        L2_2 = CurArchiveMap
        L1_2(L2_2)
        L1_2 = HideMapDetailInfo
        L1_2()
      else
        L1_2 = ReqAddCollectMap
        L2_2 = CurArchiveMap
        L1_2(L2_2)
        L1_2 = HideMapDetailInfo
        L1_2()
      end
    end
  end
end

ArchiveInfoFrameIntroduceCollectBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = GetMapDownloadBtnState
  L1_2 = CurArchiveMap
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2.buttontype
  L2_2 = DOWNBTN_DOWNLOAD
  if L1_2 == L2_2 then
    L1_2 = MiniWorksArchiveInfoFrameTopFuncBtn_OnClick
    L1_2()
    L1_2 = ShowGameTips
    L2_2 = "\233\156\128\232\166\129\229\133\136\228\184\139\232\189\189\229\156\176\229\155\190"
    L3_2 = 3
    L1_2(L2_2, L3_2)
  else
    L1_2 = L0_2.buttontype
    L2_2 = DOWNBTN_ENTERWORLD
    if L1_2 == L2_2 then
      L1_2 = {}
      L2_2 = AccountManager
      L3_2 = L2_2
      L2_2 = L2_2.getMyWorldList
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.getNumWorld
      L2_2 = L2_2(L3_2)
      L3_2 = 0
      L4_2 = AccountManager
      L5_2 = L4_2
      L4_2 = L4_2.getMyWorldList
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.getNumWorld
      L4_2 = L4_2(L5_2)
      L4_2 = L4_2 - 1
      L5_2 = 1
      for L6_2 = L3_2, L4_2, L5_2 do
        L7_2 = AccountManager
        L8_2 = L7_2
        L7_2 = L7_2.getMyWorldList
        L7_2 = L7_2(L8_2)
        L8_2 = L7_2
        L7_2 = L7_2.getWorldDesc
        L9_2 = L6_2
        L7_2 = L7_2(L8_2, L9_2)
        if L7_2 == nil then
          return
        end
        L8_2 = L7_2.worldid
        L9_2 = CurArchiveMap
        L9_2 = L9_2.owid
        if L8_2 ~= L9_2 then
          L8_2 = L7_2.fromowid
          L9_2 = CurArchiveMap
          L9_2 = L9_2.owid
          if L8_2 ~= L9_2 then
            goto lbl_55
          end
        end
        L8_2 = L7_2.worldid
        L1_2.owid = L8_2
        ::lbl_55::
      end
      L3_2 = GetInst
      L4_2 = "MiniUIManager"
      L3_2 = L3_2(L4_2)
      L4_2 = L3_2
      L3_2 = L3_2.OpenUI
      L5_2 = "developerScriptEditor"
      L6_2 = "miniui/miniworld/ugc_developerScriptEdtior"
      L7_2 = "DeveloperScriptEditorAutoGen"
      L8_2 = L1_2
      L3_2(L4_2, L5_2, L6_2, L7_2, L8_2)
    else
      L1_2 = ShowGameTips
      L2_2 = "\233\156\128\232\166\129\229\133\136\228\184\139\232\189\189\229\156\176\229\155\190"
      L3_2 = 3
      L1_2(L2_2, L3_2)
    end
  end
end

ArchiveInfoFrameIntroduceCodeBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = print
  L1_2 = "ArchiveInfoFrameIntroduceTraceBtn_OnClick"
  L0_2(L1_2)
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Open
  L2_2 = "TempMapTrace"
  L3_2 = {}
  L4_2 = CurArchiveMap
  L3_2.map = L4_2
  L0_2(L1_2, L2_2, L3_2)
end

ArchiveInfoFrameIntroduceTraceBtn_OnClick = L33_1
L33_1 = 0
g_MiniWorksOneKeyEnterRoomState = L33_1

function L33_1(A0_2)
  local L1_2
  g_MiniWorksOneKeyEnterRoomState = A0_2
end

SetMiniWorksOneKeyEnterRoomState = L33_1

function L33_1()
  local L0_2, L1_2
  L0_2 = g_MiniWorksOneKeyEnterRoomState
  return L0_2
end

GetMiniWorksOneKeyEnterRoomState = L33_1

function L33_1(A0_2, A1_2, A2_2, A3_2)
  local L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L4_2 = os
  L4_2 = L4_2.time
  L4_2 = L4_2()
  L5_2 = getglobal
  L6_2 = "MiniWorksFrame"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.IsShown
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L5_2 = WorksArchiveMsgCheck
    L5_2.isWorksInto = true
    L5_2 = HasUIFrame
    L6_2 = "MiniWorksCommendDetail"
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L5_2 = getglobal
      L6_2 = "MiniWorksCommendDetail"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.IsShown
      L5_2 = L5_2(L6_2)
      if L5_2 then
        L5_2 = WorksArchiveMsgCheck
        L5_2.isdetail = true
        L5_2 = WorksArchiveMsgCheck
        L6_2 = GetInst
        L7_2 = "UIManager"
        L6_2 = L6_2(L7_2)
        L7_2 = L6_2
        L6_2 = L6_2.GetCtrl
        L8_2 = "MiniWorksCommendDetail"
        L6_2 = L6_2(L7_2, L8_2)
        L7_2 = L6_2
        L6_2 = L6_2.GetCommendType
        L6_2 = L6_2(L7_2)
        L5_2.CommendType = L6_2
    end
    else
      L5_2 = WorksArchiveMsgCheck
      L5_2.isdetail = false
    end
  end
  L5_2 = getglobal
  L6_2 = "PlayerArchiveSlots"
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L7_2 = L5_2
    L6_2 = L5_2.IsShown
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = GetInst
      L7_2 = "UIManager"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Close
      L8_2 = "PlayerArchiveSlots"
      L6_2(L7_2, L8_2)
    end
  end
  L6_2 = ClientCurGame
  if L6_2 then
    L6_2 = ClientCurGame
    L7_2 = L6_2
    L6_2 = L6_2.isInGame
    L6_2 = L6_2(L7_2)
    if L6_2 then
      L6_2 = ShowGameTips
      L7_2 = GetS
      L8_2 = 1330
      L7_2 = L7_2(L8_2)
      L8_2 = 3
      L6_2(L7_2, L8_2)
      return
    end
  end
  L6_2 = GetInst
  L7_2 = "eventMgr"
  L6_2 = L6_2(L7_2)
  L8_2 = L6_2
  L7_2 = L6_2.dispatch
  L9_2 = EnumGameEvent
  L9_2 = L9_2.MultiGame_OnEnterMap
  L10_2 = A1_2
  L7_2(L8_2, L9_2, L10_2)
  if A2_2 then
    L7_2 = SafeSetAndGetABTestMapRoom
    L7_2 = L7_2()
    if L7_2 then
      if A1_2 then
        L7_2 = SetMiniWorksOneKeyEnterRoomState
        L8_2 = 1
        L7_2(L8_2)
        L7_2 = ReqRoomByOwId
        L8_2 = A1_2
        L9_2 = false
        L10_2 = 2
        L7_2(L8_2, L9_2, L10_2)
      end
  end
  else
    L7_2 = CurArchiveMap
    if L7_2 then
      L7_2 = SetMiniWorksOneKeyEnterRoomState
      L8_2 = 1
      L7_2(L8_2)
      L7_2 = SearchSelectRoomOWByUin
      L8_2 = CurArchiveMap
      L8_2 = L8_2.author_uin
      L9_2 = CurArchiveMap
      L9_2 = L9_2.owid
      L10_2 = CurArchiveMap
      L7_2(L8_2, L9_2, L10_2)
    elseif A1_2 then
      L7_2 = WorksArchiveMsgCheck
      L7_2.isWorksInto = false
      L7_2 = RoomFrame_GetQuickMatchReportInfo
      L7_2 = L7_2()
      if not L7_2 then
        L7_2 = {}
      end
      L8_2 = {}
      L8_2.mapwid = A1_2
      L8_2.filterMapwid = 0
      L8_2.filterHostId = 0
      L9_2 = {}
      L10_2 = L7_2.sID
      L9_2.sceneid = L10_2
      L10_2 = L7_2.cID
      L9_2.cardid = L10_2
      L10_2 = L7_2.oID
      L9_2.compid = L10_2
      L10_2 = L7_2.reportSlot
      L9_2.slot = L10_2
      L8_2.reportGameJoinParam = L9_2
      L8_2.useAiAPI = true
      L8_2.loadingType = 1
      
      function L9_2(A0_3)
        local L1_3, L2_3, L3_3, L4_3
        if not A0_3 then
          L1_3 = GetIsLobbyEnter
          L1_3 = L1_3()
          if L1_3 then
            L1_3 = SetIsLobbyEnter
            L2_3 = false
            L1_3(L2_3)
          end
          L1_3 = ShowOneKeyFailedByMapID
          L2_3 = owid
          L3_3 = GetS
          L4_3 = 10642
          L3_3, L4_3 = L3_3(L4_3)
          L1_3(L2_3, L3_3, L4_3)
        end
        L1_3 = callback1
        if L1_3 then
          L1_3 = DebugGuideLog
          L2_3 = "hello time="
          L3_3 = os
          L3_3 = L3_3.time
          L3_3 = L3_3()
          L4_3 = time
          L3_3 = L3_3 - L4_3
          L1_3(L2_3, L3_3)
          L1_3 = callback1
          L2_3 = A0_3
          L1_3(L2_3)
        end
      end
      
      L8_2.callback = L9_2
      L9_2 = G_CheckABTestSwitchOfAllCloud
      L9_2 = L9_2()
      if L9_2 then
        L8_2.forceQuickUpCSRoom = true
      end
      L9_2 = GetInst
      L10_2 = "UIManager"
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Open
      L11_2 = "RoomMatch"
      L12_2 = L8_2
      L9_2(L10_2, L11_2, L12_2)
      L9_2 = InsertStandReportGameJoinParamArg
      L10_2 = {}
      L10_2.sceneid = "32"
      L10_2.cardid = "MINI_OLDGAMEOPEN_GAME_1"
      L10_2.compid = "MultiplePlayer"
      L9_2(L10_2)
    end
  end
  L7_2 = getglobal
  L8_2 = "ComeBackEntrance"
  L7_2 = L7_2(L8_2)
  L8_2 = L7_2
  L7_2 = L7_2.IsShown
  L7_2 = L7_2(L8_2)
  if L7_2 then
    L7_2 = 1
    mComeBackInlineState = L7_2
  end
  L7_2 = getglobal
  L8_2 = "ArchiveInfoFrameEx"
  L7_2 = L7_2(L8_2)
  L8_2 = L7_2
  L7_2 = L7_2.IsShown
  L7_2 = L7_2(L8_2)
  if L7_2 then
    L7_2 = GetInst
    L8_2 = "UIManager"
    L7_2 = L7_2(L8_2)
    L8_2 = L7_2
    L7_2 = L7_2.Close
    L9_2 = "ArchiveInfoFrameEx"
    L7_2(L8_2, L9_2)
  end
  L7_2 = SetEnterMainMenuBy
  L8_2 = "FromMiniWorksStartMulitRoom"
  L7_2(L8_2)
  if A0_2 then
    L7_2 = CurArchiveMap
    if L7_2 then
      L7_2 = CurArchiveMap
      L7_2 = L7_2.owid
      if L7_2 then
        L7_2 = tostring
        L8_2 = CurArchiveMap
        L8_2 = L8_2.owid
        L7_2 = L7_2(L8_2)
        if L7_2 then
          goto lbl_198
        end
      end
    end
    L7_2 = 0
  end
  ::lbl_198::
  L7_2 = AddMapHistoryByWid
  if L7_2 then
    L7_2 = CurArchiveMap
    if L7_2 then
      L7_2 = CurArchiveMap
      L7_2 = L7_2.owid
      if L7_2 then
        L7_2 = tostring
        L8_2 = CurArchiveMap
        L8_2 = L8_2.owid
        L7_2 = L7_2(L8_2)
        if L7_2 then
          goto lbl_215
        end
      end
    end
    L7_2 = 0
    ::lbl_215::
    L8_2 = AddMapHistoryByWid
    L9_2 = L7_2
    L8_2(L9_2)
  end
end

ArchiveInfoFrameTopFasterEnterOWBtn_OnClick = L33_1

function L33_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L2_2 = getglobal
  L3_2 = "MiniWorksFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.IsShown
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L2_2 = WorksArchiveMsgCheck
    L2_2.isWorksInto = true
    L2_2 = HasUIFrame
    L3_2 = "MiniWorksCommendDetail"
    L2_2 = L2_2(L3_2)
    if L2_2 then
      L2_2 = getglobal
      L3_2 = "MiniWorksCommendDetail"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.IsShown
      L2_2 = L2_2(L3_2)
      if L2_2 then
        L2_2 = WorksArchiveMsgCheck
        L2_2.isdetail = true
        L2_2 = WorksArchiveMsgCheck
        L3_2 = GetInst
        L4_2 = "UIManager"
        L3_2 = L3_2(L4_2)
        L4_2 = L3_2
        L3_2 = L3_2.GetCtrl
        L5_2 = "MiniWorksCommendDetail"
        L3_2 = L3_2(L4_2, L5_2)
        L4_2 = L3_2
        L3_2 = L3_2.GetCommendType
        L3_2 = L3_2(L4_2)
        L2_2.CommendType = L3_2
    end
    else
      L2_2 = WorksArchiveMsgCheck
      L2_2.isdetail = false
    end
  end
  L2_2 = getglobal
  L3_2 = "PlayerArchiveSlots"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L4_2 = L2_2
    L3_2 = L2_2.IsShown
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L3_2 = GetInst
      L4_2 = "UIManager"
      L3_2 = L3_2(L4_2)
      L4_2 = L3_2
      L3_2 = L3_2.Close
      L5_2 = "PlayerArchiveSlots"
      L3_2(L4_2, L5_2)
    end
  end
  L3_2 = ClientCurGame
  if L3_2 then
    L3_2 = ClientCurGame
    L4_2 = L3_2
    L3_2 = L3_2.isInGame
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 1330
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
      return
    end
  end
  L3_2 = CurArchiveMap
  if L3_2 then
    L3_2 = WorksArchiveMsgCheck
    L3_2.isWorksInto = false
    L3_2 = GetInst
    L4_2 = "UIManager"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Open
    L5_2 = "MapRoom"
    L6_2 = {}
    L7_2 = CurArchiveMap
    L6_2.mapInfo = L7_2
    L6_2.AppendReportInfo = A1_2
    L3_2(L4_2, L5_2, L6_2)
    L3_2 = getglobal
    L4_2 = "ArchiveInfoFrameEx"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.IsShown
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L3_2 = GetInst
      L4_2 = "UIManager"
      L3_2 = L3_2(L4_2)
      L4_2 = L3_2
      L3_2 = L3_2.Close
      L5_2 = "ArchiveInfoFrameEx"
      L3_2(L4_2, L5_2)
    end
  end
  L3_2 = getglobal
  L4_2 = "ComeBackEntrance"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.IsShown
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = 1
    mComeBackInlineState = L3_2
  end
end

ArchiveInfoFrameTopFilterRoomOWBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = getglobal
  L1_2 = "MiniWorksFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L0_2 = getglobal
    L1_2 = "ExhibitionMapFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.IsShown
    L0_2 = L0_2(L1_2)
    if not L0_2 then
      goto lbl_26
    end
  end
  L0_2 = CurArchiveMap
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ArchiveInfoFrameIntroduceMiniworksFuncBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = MapFuncBtn_OnClick
    L2_2 = L0_2
    L3_2 = CurArchiveMap
    L4_2 = CurArchiveMapOptions
    L1_2(L2_2, L3_2, L4_2)
  end
  ::lbl_26::
end

ArchiveInfoFrameIntroduceMiniworksFuncBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = ArchiveWorldDesc
  L0_2 = L0_2.open
  if L0_2 ~= 1 then
    L0_2 = ArchiveWorldDesc
    L0_2 = L0_2.open
    if L0_2 ~= 2 then
      L0_2 = ArchiveWorldDesc
      L0_2 = L0_2.realowneruin
      L1_2 = ArchiveWorldDesc
      L1_2 = L1_2.owneruin
      if L0_2 == L1_2 then
        L0_2 = ShowGameTips
        L1_2 = GetS
        L2_2 = 766
        L1_2 = L1_2(L2_2)
        L2_2 = 3
        L0_2(L1_2, L2_2)
        return
      end
    end
  end
  L0_2 = BreakLawMapControl
  L1_2 = L0_2
  L0_2 = L0_2.VerifyMapID
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.fromowid
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 == 1 then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 10565
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  elseif L0_2 == 2 then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 3636
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = getglobal
  L2_2 = "ArchiveInfoFrameComment"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    return
  end
  L1_2 = 0
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.realowneruin
  L3_2 = ArchiveWorldDesc
  L3_2 = L3_2.owneruin
  if L2_2 == L3_2 then
    L2_2 = ArchiveWorldDesc
    L1_2 = L2_2.worldid
  else
    L2_2 = ArchiveWorldDesc
    L1_2 = L2_2.fromowid
  end
  L2_2 = {}
  t_CommentList = L2_2
  L2_2 = 0
  CurCommentTime = L2_2
  L2_2 = 0
  L3_2 = 0
  L4_2 = getglobal
  L5_2 = "MiniWorksArchiveInfoFrame"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.IsShown
  L4_2 = L4_2(L5_2)
  if L4_2 then
    L4_2 = CurArchiveMap
    if L4_2 then
      L4_2 = CurArchiveMap
      L2_2 = L4_2.rank
      L3_2 = CurArchiveConnoisseurUin
    end
  end
  L4_2 = RequestOwCommentList
  L5_2 = L1_2
  L6_2 = L2_2
  L7_2 = L3_2
  L4_2(L5_2, L6_2, L7_2)
end

ArchiveInfoFrameCommentBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = gIsSingleGame
  if L0_2 then
    return
  end
  L0_2 = 0
  L1_2 = isEnableNewLobby
  if L1_2 then
    L1_2 = isEnableNewLobby
    L1_2 = L1_2()
    if L1_2 then
      L1_2 = GetInst
      L2_2 = "lobbyDataManager"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.GetCurSelectedArchiveData
      L1_2 = L1_2(L2_2)
      L0_2 = L1_2
  end
  else
    L1_2 = ArchiveWorldDesc
    L0_2 = L1_2.worldid
  end
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getUin
  L1_2 = L1_2(L2_2)
  L2_2 = mapservice
  L2_2 = L2_2.mapAppealList
  L2_2 = L2_2[L0_2]
  if L2_2 then
    L2_2 = mapservice
    L2_2 = L2_2.mapAppealList
    L2_2 = L2_2[L0_2]
    L2_2 = L2_2.appeal
    if L2_2 then
      L2_2 = mapservice
      L2_2 = L2_2.mapAppealList
      L2_2 = L2_2[L0_2]
      L2_2 = L2_2.appeal
      L2_2 = L2_2.stat
      if L2_2 then
        L2_2 = mapservice
        L2_2 = L2_2.mapAppealList
        L2_2 = L2_2[L0_2]
        L2_2 = L2_2.appeal
        L2_2 = L2_2.stat
        if L2_2 == 0 then
          L2_2 = ReqMapAppealQuery
          L3_2 = L1_2
          L4_2 = L0_2
          
          function L5_2(A0_3)
            local L1_3, L2_3, L3_3, L4_3
            if A0_3 then
              L1_3 = mapservice
              L1_3 = L1_3.mapAppealList
              L2_3 = worldid
              L1_3 = L1_3[L2_3]
              L1_3 = L1_3.appeal
              L1_3 = L1_3.stat
              if A0_3 ~= L1_3 then
                L1_3 = mapservice
                L1_3 = L1_3.mapAppealList
                L2_3 = worldid
                L1_3 = L1_3[L2_3]
                L1_3 = L1_3.appeal
                L1_3.stat = A0_3
                L1_3 = UpdateShareArchiveInfoIntroduce
                L1_3()
              end
              L1_3 = ""
              if A0_3 == 0 then
                L2_3 = GetS
                L3_3 = 10622
                L2_3 = L2_3(L3_3)
                L1_3 = L2_3
                L2_3 = IsOverseasVer
                L2_3 = L2_3()
                if not L2_3 then
                  L2_3 = isAbroadEvn
                  L2_3 = L2_3()
                  if not L2_3 then
                    goto lbl_38
                  end
                end
                L2_3 = GetS
                L3_3 = 10634
                L2_3 = L2_3(L3_3)
                L1_3 = L2_3
                ::lbl_38::
                L2_3 = ShowGameTips
                L3_3 = L1_3
                L4_3 = 3
                L2_3(L3_3, L4_3)
              elseif A0_3 == 1 then
              elseif A0_3 == 2 then
                L2_3 = GetS
                L3_3 = 10623
                L2_3 = L2_3(L3_3)
                L1_3 = L2_3
                L2_3 = IsOverseasVer
                L2_3 = L2_3()
                if not L2_3 then
                  L2_3 = isAbroadEvn
                  L2_3 = L2_3()
                  if not L2_3 then
                    goto lbl_64
                  end
                end
                L2_3 = GetS
                L3_3 = 10635
                L2_3 = L2_3(L3_3)
                L1_3 = L2_3
                ::lbl_64::
                L2_3 = MessageBox
                L3_3 = 4
                L4_3 = L1_3
                L2_3(L3_3, L4_3)
              end
            end
          end
          
          L2_2(L3_2, L4_2, L5_2)
        end
        return
      end
    end
  end
  L2_2 = IsOverseasVer
  L2_2 = L2_2()
  if not L2_2 then
    L2_2 = isAbroadEvn
    L2_2 = L2_2()
    if not L2_2 then
      goto lbl_70
    end
  end
  L2_2 = ReqArchiveAppeal
  L3_2 = false
  L4_2 = L0_2
  L2_2(L3_2, L4_2)
  do return end
  ::lbl_70::
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.idcard_info
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.realname_state
    L3_2 = L3_2(L4_2)
    if L3_2 == 1 then
      L3_2 = ReqArchiveAppeal
      L4_2 = false
      L5_2 = L0_2
      L3_2(L4_2, L5_2)
      return
    end
  end
  L3_2 = ShowGameTips
  L4_2 = GetS
  L5_2 = 100265
  L4_2 = L4_2(L5_2)
  L5_2 = 3
  L3_2(L4_2, L5_2)
  L3_2 = RealNameFunc
  if L3_2 then
    L3_2 = RealNameFunc
    L3_2 = L3_2.isShowIdentityNameAuth
    if L3_2 then
      L3_2 = RealNameFunc
      L4_2 = L3_2
      L3_2 = L3_2.isShowIdentityNameAuth
      L5_2 = 8
      L3_2 = L3_2(L4_2, L5_2)
    end
  end
  if L3_2 then
    L4_2 = ShowIdentityNameAuthFrame
    L5_2 = nil
    L6_2 = nil
    L7_2 = nil
    L8_2 = nil
    L9_2 = nil
    L10_2 = L3_2
    L11_2 = true
    L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
  else
    L4_2 = ShowIdentityNameAuthFrame
    L4_2()
  end
  return
end

ArchiveInfoFrameAppealBtn_OnClick = L33_1

function L33_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2
  L2_2 = print
  L3_2 = "ReqArchiveAppeal( needIdentity, worldid)"
  L4_2 = A0_2
  L5_2 = A1_2
  L2_2(L3_2, L4_2, L5_2)
  if not A0_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Open
    L4_2 = "ArchiveAppeal"
    L5_2 = {}
    
    function L6_2(A0_3)
      local L1_3, L2_3, L3_3, L4_3, L5_3, L6_3
      L1_3 = print
      L2_3 = A0_3
      L1_3(L2_3)
      L1_3 = ReqMapAppeal
      L2_3 = worldid
      L3_3 = A0_3
      L4_3 = ""
      L5_3 = ""
      L6_3 = ""
      L1_3(L2_3, L3_3, L4_3, L5_3, L6_3)
    end
    
    L5_2.callback = L6_2
    L2_2(L3_2, L4_2, L5_2)
  else
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Open
    L4_2 = "ArchiveAppealWithIdentity"
    L5_2 = {}
    
    function L6_2(A0_3)
      local L1_3, L2_3, L3_3, L4_3, L5_3, L6_3
      L1_3 = print
      L2_3 = A0_3
      L1_3(L2_3)
      L1_3 = ReqMapAppeal
      L2_3 = worldid
      L3_3 = A0_3.reason
      L4_3 = A0_3.name
      L5_3 = A0_3.identity
      L6_3 = A0_3.phone
      L1_3(L2_3, L3_3, L4_3, L5_3, L6_3)
    end
    
    L5_2.callback = L6_2
    L2_2(L3_2, L4_2, L5_2)
  end
end

ReqArchiveAppeal = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2
  L0_2 = getglobal
  L1_2 = L0_2
  L2_2 = "ArchiveInfoFrameComment"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Hide
  L1_2(L2_2)
  L1_2 = L0_2
  L2_2 = "ArchiveInfoFrameCommentBtnName"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetTextColor
  L3_2 = 142
  L4_2 = 135
  L5_2 = 120
  L1_2(L2_2, L3_2, L4_2, L5_2)
  L1_2 = L0_2
  L2_2 = "ArchiveInfoFrameCommentBtnNormal"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetTexUV
  L3_2 = "tab_sink_up_n"
  L1_2(L2_2, L3_2)
  L1_2 = L0_2
  L2_2 = "ArchiveInfoFrameIntroduce"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Show
  L1_2(L2_2)
  L1_2 = L0_2
  L2_2 = "ArchiveInfoFrameIntroduceBtnName"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetTextColor
  L3_2 = 255
  L4_2 = 135
  L5_2 = 26
  L1_2(L2_2, L3_2, L4_2, L5_2)
  L1_2 = L0_2
  L2_2 = "ArchiveInfoFrameIntroduceBtnNormal"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetTexUV
  L3_2 = "tab_sink_up_h"
  L1_2(L2_2, L3_2)
  L1_2 = Log
  L2_2 = "UpdateShareArchiveInfoIntroduce"
  L1_2(L2_2)
  L1_2 = Log
  L2_2 = "   worldid = "
  L3_2 = tostring
  L4_2 = ArchiveWorldDesc
  L4_2 = L4_2.worldid
  L3_2 = L3_2(L4_2)
  L2_2 = L2_2 .. L3_2
  L1_2(L2_2)
  L1_2 = Log
  L2_2 = "   fromowid = "
  L3_2 = tostring
  L4_2 = ArchiveWorldDesc
  L4_2 = L4_2.fromowid
  L3_2 = L3_2(L4_2)
  L2_2 = L2_2 .. L3_2
  L1_2(L2_2)
  L1_2 = Log
  L2_2 = "   owneruin = "
  L3_2 = tostring
  L4_2 = ArchiveWorldDesc
  L4_2 = L4_2.owneruin
  L3_2 = L3_2(L4_2)
  L2_2 = L2_2 .. L3_2
  L1_2(L2_2)
  L1_2 = Log
  L2_2 = "   realowneruin = "
  L3_2 = tostring
  L4_2 = ArchiveWorldDesc
  L4_2 = L4_2.realowneruin
  L3_2 = L3_2(L4_2)
  L2_2 = L2_2 .. L3_2
  L1_2(L2_2)
  L1_2 = GetCurArchiveMapInfo
  L2_2 = "ArchiveWorldDesc"
  L1_2 = L1_2(L2_2)
  ArchiveWorldDesc = L1_2
  L1_2 = ArchiveWorldDesc
  if L1_2 == nil then
    return
  end
  L1_2 = ArchiveWorldDesc
  L1_2 = L1_2.realModel
  L2_2 = HeadCtrl
  L3_2 = L2_2
  L2_2 = L2_2.SetPlayerHead
  L4_2 = "ArchiveInfoFrameIntroduceHeadBtnIcon"
  L5_2 = 2
  L6_2 = L1_2
  L2_2(L3_2, L4_2, L5_2, L6_2)
  L2_2 = L0_2
  L3_2 = "ArchiveInfoFrameIntroduceAppealBtn"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L3_2 = IsOverseasVer
    L3_2 = L3_2()
    if not L3_2 then
      L3_2 = isAbroadEvn
      L3_2 = L3_2()
      if not L3_2 then
        goto lbl_113
      end
    end
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceAppealBtnName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = GetS
    L6_2 = 10630
    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L5_2(L6_2)
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
    goto lbl_121
    ::lbl_113::
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceAppealBtnName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = GetS
    L6_2 = 10615
    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L5_2(L6_2)
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
    ::lbl_121::
    L3_2 = mapservice
    L3_2 = L3_2.mapAppealList
    L4_2 = ArchiveWorldDesc
    L4_2 = L4_2.worldid
    L3_2 = L3_2[L4_2]
    L4_2 = ArchiveAppealSwitch
    if L4_2 and L3_2 then
      L4_2 = L3_2.appeal
      if L4_2 then
        L4_2 = L3_2.appeal
        L4_2 = L4_2.stat
        if L4_2 then
          L5_2 = L2_2
          L4_2 = L2_2.Hide
          L4_2(L5_2)
          L4_2 = L3_2.appeal
          L4_2 = L4_2.stat
          if L4_2 == 0 then
            L5_2 = L2_2
            L4_2 = L2_2.Show
            L4_2(L5_2)
          else
            L4_2 = L3_2.appeal
            L4_2 = L4_2.stat
            if L4_2 ~= 2 then
              goto lbl_176
            end
            L4_2 = GetS
            L5_2 = 10623
            L4_2 = L4_2(L5_2)
            L5_2 = IsOverseasVer
            L5_2 = L5_2()
            if not L5_2 then
              L5_2 = isAbroadEvn
              L5_2 = L5_2()
              if not L5_2 then
                goto lbl_166
              end
            end
            L5_2 = GetS
            L6_2 = 10635
            L5_2 = L5_2(L6_2)
            L4_2 = L5_2
            ::lbl_166::
            L5_2 = MessageBox
            L6_2 = 4
            L7_2 = L4_2
            L5_2(L6_2, L7_2)
          end
      end
      else
        L5_2 = L2_2
        L4_2 = L2_2.Show
        L4_2(L5_2)
      end
    else
      L5_2 = L2_2
      L4_2 = L2_2.Hide
      L4_2(L5_2)
    end
  end
  ::lbl_176::
  if L1_2 then
    L3_2 = MapRewardClass
    L4_2 = L3_2
    L3_2 = L3_2.SetHeadIcon
    L5_2 = "ui/roleicons/"
    L6_2 = L1_2
    L7_2 = ".png"
    L5_2 = L5_2 .. L6_2 .. L7_2
    L3_2(L4_2, L5_2)
  end
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getUin
  L3_2 = L3_2(L4_2)
  L4_2 = ArchiveWorldDesc
  L4_2 = L4_2.realowneruin
  if L3_2 == L4_2 then
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceLinkName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = ReplaceFilterString
    L6_2 = ArchiveWorldDesc
    L6_2 = L6_2.realNickName
    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L5_2(L6_2)
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
    L3_2 = HeadFrameCtrl
    L4_2 = L3_2
    L3_2 = L3_2.CurrentHeadFrame
    L5_2 = "ArchiveInfoFrameIntroduceHeadBtnNormal"
    L3_2(L4_2, L5_2)
    L3_2 = HeadFrameCtrl
    L4_2 = L3_2
    L3_2 = L3_2.CurrentHeadFrame
    L5_2 = "ArchiveInfoFrameIntroduceHeadBtnPushedBG"
    L3_2(L4_2, L5_2)
    L3_2 = HeadCtrl
    L4_2 = L3_2
    L3_2 = L3_2.CurrentHeadIcon
    L5_2 = "ArchiveInfoFrameIntroduceHeadBtnIcon"
    L3_2(L4_2, L5_2)
  else
    L3_2 = ArchiveWorldDesc
    L3_2 = L3_2.realAVT
    if L3_2 ~= nil then
      L3_2 = ArchiveWorldDesc
      L3_2 = L3_2.realAVT
      if L3_2 ~= "" then
        L3_2 = JSON
        L4_2 = L3_2
        L3_2 = L3_2.decode
        L5_2 = ArchiveWorldDesc
        L5_2 = L5_2.realAVT
        L3_2 = L3_2(L4_2, L5_2)
        L4_2 = HeadCtrl
        L5_2 = L4_2
        L4_2 = L4_2.SetPlayerHead
        L6_2 = "ArchiveInfoFrameIntroduceHeadBtnIcon"
        L7_2 = 3
        L8_2 = L3_2
        L4_2(L5_2, L6_2, L7_2, L8_2)
      end
    end
    L3_2 = HeadFrameCtrl
    L4_2 = L3_2
    L3_2 = L3_2.SetPlayerheadFrame
    L5_2 = "ArchiveInfoFrameIntroduceHeadBtn"
    L6_2 = ArchiveWorldDesc
    L6_2 = L6_2.ownerIconFrame
    L3_2(L4_2, L5_2, L6_2)
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceLinkName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceLinkName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = "#L#c71c531"
    L6_2 = ArchiveWorldDesc
    L6_2 = L6_2.realNickName
    L7_2 = "#n"
    L5_2 = L5_2 .. L6_2 .. L7_2
    L6_2 = 247
    L7_2 = 214
    L8_2 = 166
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2)
  end
  L3_2 = changeAbroadRealowneruin
  L4_2 = ArchiveWorldDesc
  L3_2(L4_2)
  L3_2 = gIsSingleGame
  if L3_2 then
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceMiniTitle"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceMini"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
  else
    L3_2 = L0_2
    L4_2 = "ArchiveInfoFrameIntroduceMini"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = getShortUin
    L6_2 = ArchiveWorldDesc
    L6_2 = L6_2.realowneruin
    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L5_2(L6_2)
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
  end
  L3_2 = VipInfo
  L3_2 = L3_2()
  L5_2 = L3_2
  L4_2 = L3_2.LoadFromBriefInfo
  L6_2 = ArchiveWorldDesc
  L6_2 = L6_2.credit
  L4_2(L5_2, L6_2)
  L4_2 = hasUpdate2ShareVersion
  L5_2 = ArchiveWorldDesc
  L5_2 = L5_2.worldid
  L6_2 = ArchiveWorldDesc
  L6_2 = L6_2.shareVersion
  L4_2 = L4_2(L5_2, L6_2)
  if L4_2 then
    L4_2 = L0_2
    L5_2 = "ArchiveInfoFrameIntroduceShareVersion"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = GetS
    L7_2 = 503
    L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L6_2(L7_2)
    L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
  else
    L4_2 = L0_2
    L5_2 = "ArchiveInfoFrameIntroduceShareVersion"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = ""
    L4_2(L5_2, L6_2)
  end
  L4_2 = ArchiveWorldDesc
  L4_2 = L4_2.memo
  L5_2 = ArchiveWorldDesc
  if L5_2 then
    L5_2 = ArchiveWorldDesc
    L5_2 = L5_2.owneruin
    L6_2 = ArchiveWorldDesc
    L6_2 = L6_2.realowneruin
    if L5_2 ~= L6_2 then
      L5_2 = ArchiveWorldDesc
      L5_2 = L5_2.multilangdesc
      if L5_2 then
        L5_2 = get_game_env
        L5_2 = L5_2()
        if 10 <= L5_2 then
          L5_2 = get_userset_lang
          L5_2 = L5_2()
          L6_2 = print
          L7_2 = "UpdateShareArchiveInfoIntroduce:multilangdesc = "
          L8_2 = ArchiveWorldDesc
          L8_2 = L8_2.multilangdesc
          L6_2(L7_2, L8_2)
          L6_2 = SignManagerGetInstance
          L6_2 = L6_2()
          L7_2 = L6_2
          L6_2 = L6_2.parseTextFromLanguageJson
          L8_2 = ArchiveWorldDesc
          L8_2 = L8_2.multilangdesc
          L9_2 = L5_2
          L6_2 = L6_2(L7_2, L8_2, L9_2)
          L4_2 = L6_2
          if L4_2 then
            L6_2 = #L4_2
            if 0 < L6_2 then
              goto lbl_368
            end
          end
          L6_2 = ArchiveWorldDesc
          L4_2 = L6_2.memo
        end
      end
    end
  end
  ::lbl_368::
  if L4_2 == "" then
    L5_2 = L0_2
    L6_2 = "ArchiveInfoFrameIntroduceDesc"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = GetS
    L8_2 = 178
    L7_2 = L7_2(L8_2)
    L8_2 = 224
    L9_2 = 220
    L10_2 = 202
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  else
    L5_2 = L0_2
    L6_2 = "ArchiveInfoFrameIntroduceDesc"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = L4_2
    L8_2 = 224
    L9_2 = 220
    L10_2 = 202
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  end
  L5_2 = L0_2
  L6_2 = "ArchiveInfoFrameIntroduceNeedCltVer"
  L5_2 = L5_2(L6_2)
  L6_2 = L0_2
  L7_2 = "ArchiveInfoFrameIntroduceNeedCltVerBkg"
  L6_2 = L6_2(L7_2)
  L8_2 = L6_2
  L7_2 = L6_2.Hide
  L7_2(L8_2)
  L8_2 = L5_2
  L7_2 = L5_2.SetText
  L9_2 = ""
  L7_2(L8_2, L9_2)
  L7_2 = L0_2
  L8_2 = "ArchiveInfoFrameIntroduceLabelIcon"
  L7_2 = L7_2(L8_2)
  L8_2 = L0_2
  L9_2 = "ArchiveInfoFrameIntroduceLabel"
  L8_2 = L8_2(L9_2)
  L9_2 = ArchiveWorldDesc
  L9_2 = L9_2.gameLabel
  if L9_2 == 0 then
    L10_2 = GetLabel2Owtype
    L11_2 = ArchiveWorldDesc
    L11_2 = L11_2.worldtype
    L10_2 = L10_2(L11_2)
    L9_2 = L10_2
  end
  L10_2 = SetRoomTag
  L11_2 = L7_2
  L12_2 = L8_2
  L13_2 = L9_2
  L10_2(L11_2, L12_2, L13_2)
  L10_2 = ArchiveWorldDesc
  L10_2 = L10_2.owneruin
  L11_2 = ArchiveWorldDesc
  L11_2 = L11_2.realowneruin
  if L10_2 == L11_2 then
    L10_2 = ArchiveWorldDesc
    L10_2 = L10_2.worldtype
    if L10_2 == 4 then
      L11_2 = L8_2
      L10_2 = L8_2.SetText
      L12_2 = GetS
      L13_2 = 3807
      L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L12_2(L13_2)
      L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
    else
      L10_2 = ArchiveWorldDesc
      L10_2 = L10_2.worldtype
      if L10_2 == 5 then
        L11_2 = L8_2
        L10_2 = L8_2.SetText
        L12_2 = GetS
        L13_2 = 3806
        L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L12_2(L13_2)
        L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
      end
    end
  end
  L10_2 = L0_2
  L11_2 = "ArchiveInfoFrameIntroduceGrade"
  L10_2 = L10_2(L11_2)
  L11_2 = L0_2
  L12_2 = "ArchiveInfoFrameIntroduceGradeBkg"
  L11_2 = L11_2(L12_2)
  L12_2 = L0_2
  L13_2 = "ArchiveInfoFrameIntroduceGradeIcon"
  L12_2 = L12_2(L13_2)
  L13_2 = L0_2
  L14_2 = "LobbyFrameArchiveFrame"
  L13_2 = L13_2(L14_2)
  L14_2 = L13_2
  L13_2 = L13_2.IsShown
  L13_2 = L13_2(L14_2)
  if L13_2 then
    L13_2 = ArchiveWorldDesc
    L13_2 = L13_2.realowneruin
    L14_2 = ArchiveWorldDesc
    L14_2 = L14_2.owneruin
    if L13_2 == L14_2 then
      L14_2 = L10_2
      L13_2 = L10_2.Hide
      L13_2(L14_2)
      L14_2 = L11_2
      L13_2 = L11_2.Hide
      L13_2(L14_2)
      L14_2 = L12_2
      L13_2 = L12_2.Hide
      L13_2(L14_2)
  end
  else
    L14_2 = L10_2
    L13_2 = L10_2.Show
    L13_2(L14_2)
    L14_2 = L11_2
    L13_2 = L11_2.Show
    L13_2(L14_2)
    L14_2 = L12_2
    L13_2 = L12_2.Show
    L13_2(L14_2)
    L13_2 = SetArchiveGradeUI
    L14_2 = L10_2
    L15_2 = ArchiveWorldDesc
    L15_2 = L15_2.creditfloat
    L13_2(L14_2, L15_2)
  end
  L13_2 = L0_2
  L14_2 = "ArchiveInfoFrameIntroduceTagBkg"
  L13_2 = L13_2(L14_2)
  L14_2 = L0_2
  L15_2 = "ArchiveInfoFrameIntroduceTagName"
  L14_2 = L14_2(L15_2)
  L15_2 = SetRankTag
  L16_2 = L13_2
  L17_2 = L14_2
  L18_2 = ArchiveWorldDesc
  L18_2 = L18_2.ownerIconParts
  L15_2(L16_2, L17_2, L18_2)
  L15_2 = ArchiveWorldDesc
  L15_2 = L15_2.fromowid
  if nil == L15_2 or L15_2 == 0 then
    L16_2 = ArchiveWorldDesc
    L15_2 = L16_2.worldid
  end
  L16_2 = BreakLawMapControl
  L17_2 = L16_2
  L16_2 = L16_2.VerifyMapID
  L18_2 = L15_2
  L16_2 = L16_2(L17_2, L18_2)
  L17_2 = MapAppealStatus
  L18_2 = L15_2
  L17_2 = L17_2(L18_2)
  L18_2 = BreakLawMapControl
  L19_2 = L18_2
  L18_2 = L18_2.IsMapBreakLaw
  L20_2 = L15_2
  L18_2 = L18_2(L19_2, L20_2)
  if not L18_2 then
    L18_2 = IsMapNeadAppeal
    L19_2 = L15_2
    L18_2 = L18_2(L19_2)
    if not L18_2 then
      L18_2 = ArchiveWorldDesc
      L18_2 = L18_2.OpenSvr
      if L18_2 ~= 2 then
        L18_2 = L0_2
        L19_2 = "MiniWorksFrame"
        L18_2 = L18_2(L19_2)
        L19_2 = L18_2
        L18_2 = L18_2.IsShown
        L18_2 = L18_2(L19_2)
        if L18_2 then
          L18_2 = CurArchiveMap
          if L18_2 then
            L18_2 = GetMapThumbnail
            L19_2 = CurArchiveMap
            L20_2 = "ArchiveInfoFrameIntroducePic"
            L18_2(L19_2, L20_2)
        end
        else
          L18_2 = Snapshot
          L19_2 = L18_2
          L18_2 = L18_2.getSnapshotTexture
          L20_2 = ArchiveWorldDesc
          L20_2 = L20_2.worldid
          L18_2 = L18_2(L19_2, L20_2)
          L19_2 = L0_2
          L20_2 = "ArchiveInfoFrameIntroducePic"
          L19_2 = L19_2(L20_2)
          L20_2 = L19_2
          L19_2 = L19_2.SetTextureHuires
          L21_2 = L18_2
          L19_2(L20_2, L21_2)
        end
        L18_2 = L0_2
        L19_2 = "ArchiveInfoFrameIntroducePicExplain"
        L18_2 = L18_2(L19_2)
        L19_2 = L18_2
        L18_2 = L18_2.Hide
        L18_2(L19_2)
    end
  end
  else
    L18_2 = IsMapNeadAppeal
    L19_2 = L15_2
    L18_2 = L18_2(L19_2)
    if L18_2 then
      L18_2 = L0_2
      L19_2 = "ArchiveInfoFrameIntroducePic"
      L18_2 = L18_2(L19_2)
      L19_2 = L18_2
      L18_2 = L18_2.SetTexture
      L20_2 = "ui/snap_jubao.png"
      L18_2(L19_2, L20_2)
      L18_2 = L0_2
      L19_2 = "ArchiveInfoFrameIntroducePicExplain"
      L18_2 = L18_2(L19_2)
      L19_2 = L18_2
      L18_2 = L18_2.SetText
      if L17_2 == 0 then
        L20_2 = GetS
        L21_2 = 10656
        L20_2 = L20_2(L21_2)
        if L20_2 then
          goto lbl_591
        end
      end
      if L17_2 == 2 then
        L20_2 = GetS
        L21_2 = 20310
        L20_2 = L20_2(L21_2)
        if L20_2 then
          goto lbl_591
        end
      end
      L20_2 = ""
      ::lbl_591::
      L18_2(L19_2, L20_2)
      L18_2 = L0_2
      L19_2 = "ArchiveInfoFrameIntroducePicExplain"
      L18_2 = L18_2(L19_2)
      L19_2 = L18_2
      L18_2 = L18_2.Show
      L18_2(L19_2)
      L18_2 = mapservice
      L18_2 = L18_2.mapAppealList
      L18_2 = L18_2[L15_2]
      L18_2 = L18_2.appeal
      if L18_2 then
        L18_2 = mapservice
        L18_2 = L18_2.mapAppealList
        L18_2 = L18_2[L15_2]
        L18_2 = L18_2.appeal
        L18_2 = L18_2.stat
        if L18_2 then
          goto lbl_618
        end
      end
      L18_2 = L0_2
      L19_2 = "ArchiveInfoFrameIntroducePicExplain"
      L18_2 = L18_2(L19_2)
      L19_2 = L18_2
      L18_2 = L18_2.SetText
      L20_2 = GetS
      L21_2 = 10638
      L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L20_2(L21_2)
      L18_2(L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
      ::lbl_618::
      if L17_2 == 0 then
        L18_2 = L0_2
        L19_2 = "ArchiveInfoFrameIntroducePic"
        L18_2 = L18_2(L19_2)
        L19_2 = L18_2
        L18_2 = L18_2.SetTexture
        L20_2 = "ui/snap_empty.png"
        L18_2(L19_2, L20_2)
      end
    else
      L18_2 = L0_2
      L19_2 = "ArchiveInfoFrameIntroducePic"
      L18_2 = L18_2(L19_2)
      L19_2 = L18_2
      L18_2 = L18_2.SetTexture
      L20_2 = "ui/snap_jubao.png"
      L18_2(L19_2, L20_2)
      L18_2 = ArchiveWorldDesc
      L18_2 = L18_2.OpenSvr
      if L18_2 == 2 then
        L18_2 = L0_2
        L19_2 = "ArchiveInfoFrameIntroducePicExplain"
        L18_2 = L18_2(L19_2)
        L19_2 = L18_2
        L18_2 = L18_2.SetText
        L20_2 = GetS
        L21_2 = 25813
        L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L20_2(L21_2)
        L18_2(L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
      else
        L18_2 = L0_2
        L19_2 = "ArchiveInfoFrameIntroducePicExplain"
        L18_2 = L18_2(L19_2)
        L19_2 = L18_2
        L18_2 = L18_2.SetText
        if L16_2 == 1 then
          L20_2 = GetS
          L21_2 = 10656
          L20_2 = L20_2(L21_2)
          if L20_2 then
            goto lbl_665
          end
        end
        if L16_2 == 2 then
          L20_2 = GetS
          L21_2 = 20310
          L20_2 = L20_2(L21_2)
          if L20_2 then
            goto lbl_665
          end
        end
        L20_2 = ""
        ::lbl_665::
        L18_2(L19_2, L20_2)
      end
      L18_2 = L0_2
      L19_2 = "ArchiveInfoFrameIntroducePicExplain"
      L18_2 = L18_2(L19_2)
      L19_2 = L18_2
      L18_2 = L18_2.Show
      L18_2(L19_2)
    end
  end
  L18_2 = L0_2
  L19_2 = "ArchiveInfoFrameIntroduceStarGameBtn"
  L18_2 = L18_2(L19_2)
  L19_2 = L0_2
  L20_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn"
  L19_2 = L19_2(L20_2)
  L20_2 = L0_2
  L21_2 = "ArchiveInfoFrameIntroduceRecordEditBtn"
  L20_2 = L20_2(L21_2)
  L21_2 = L0_2
  L22_2 = "ArchiveInfoFrameIntroduceRecordPlayBtn"
  L21_2 = L21_2(L22_2)
  L22_2 = L0_2
  L23_2 = "ArchiveInfoFrameIntroduceRecordEditBtnName"
  L22_2 = L22_2(L23_2)
  L23_2 = ArchiveWorldDesc
  L23_2 = L23_2.worldtype
  if L23_2 == 9 then
    L24_2 = L18_2
    L23_2 = L18_2.Hide
    L23_2(L24_2)
    L24_2 = L19_2
    L23_2 = L19_2.Hide
    L23_2(L24_2)
    L23_2 = ArchiveInfoFrame_IsTempMapAndHideNotNeed
    L23_2 = L23_2()
    if L23_2 then
      L23_2 = L0_2
      L24_2 = "ArchiveInfoFrameIntroduceStarGameBtn_temp"
      L23_2 = L23_2(L24_2)
      L24_2 = L23_2
      L23_2 = L23_2.Hide
      L23_2(L24_2)
      L23_2 = L0_2
      L24_2 = "ArchiveInfoFrameIntroduceUseTempMapBtn_temp"
      L23_2 = L23_2(L24_2)
      L24_2 = L23_2
      L23_2 = L23_2.Hide
      L23_2(L24_2)
      L23_2 = L0_2
      L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_temp"
      L23_2 = L23_2(L24_2)
      L24_2 = L23_2
      L23_2 = L23_2.Hide
      L23_2(L24_2)
    end
    L23_2 = ArchiveWorldDesc
    L23_2 = L23_2.realowneruin
    L24_2 = AccountManager
    L25_2 = L24_2
    L24_2 = L24_2.getUin
    L24_2 = L24_2(L25_2)
    if L23_2 == L24_2 then
      L24_2 = L22_2
      L23_2 = L22_2.SetText
      L25_2 = GetS
      L26_2 = 7517
      L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L25_2(L26_2)
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
      L23_2 = OWorldList
      L24_2 = L23_2
      L23_2 = L23_2.getInstance
      L23_2 = L23_2(L24_2)
      L24_2 = L23_2
      L23_2 = L23_2.isWorldRecordHaveCamera
      L25_2 = ArchiveWorldDesc
      L25_2 = L25_2.worldid
      L23_2 = L23_2(L24_2, L25_2)
      if L23_2 then
        L24_2 = L20_2
        L23_2 = L20_2.Show
        L23_2(L24_2)
        L24_2 = L21_2
        L23_2 = L21_2.Show
        L23_2(L24_2)
        L24_2 = L20_2
        L23_2 = L20_2.SetPoint
        L25_2 = "bottom"
        L26_2 = "ArchiveInfoFrameIntroduce"
        L27_2 = "bottom"
        L28_2 = -115
        L29_2 = -20
        L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2)
        L24_2 = L21_2
        L23_2 = L21_2.SetPoint
        L25_2 = "bottom"
        L26_2 = "ArchiveInfoFrameIntroduce"
        L27_2 = "bottom"
        L28_2 = 115
        L29_2 = -20
        L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2)
      else
        L24_2 = L20_2
        L23_2 = L20_2.SetPoint
        L25_2 = "bottom"
        L26_2 = "ArchiveInfoFrameIntroduce"
        L27_2 = "bottom"
        L28_2 = 0
        L29_2 = -20
        L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2)
        L24_2 = L20_2
        L23_2 = L20_2.Show
        L23_2(L24_2)
        L24_2 = L21_2
        L23_2 = L21_2.Hide
        L23_2(L24_2)
      end
    else
      L24_2 = L20_2
      L23_2 = L20_2.Show
      L23_2(L24_2)
      L24_2 = L21_2
      L23_2 = L21_2.Show
      L23_2(L24_2)
      L24_2 = L22_2
      L23_2 = L22_2.SetText
      L25_2 = GetS
      L26_2 = 7562
      L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2 = L25_2(L26_2)
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
      L24_2 = L20_2
      L23_2 = L20_2.SetPoint
      L25_2 = "bottom"
      L26_2 = "ArchiveInfoFrameIntroduce"
      L27_2 = "bottom"
      L28_2 = -115
      L29_2 = -20
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2)
      L24_2 = L21_2
      L23_2 = L21_2.SetPoint
      L25_2 = "bottom"
      L26_2 = "ArchiveInfoFrameIntroduce"
      L27_2 = "bottom"
      L28_2 = 115
      L29_2 = -20
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2)
    end
  else
    L24_2 = L20_2
    L23_2 = L20_2.Hide
    L23_2(L24_2)
    L24_2 = L21_2
    L23_2 = L21_2.Hide
    L23_2(L24_2)
    L23_2 = L0_2
    L24_2 = "LobbyFrameArchiveFrame"
    L23_2 = L23_2(L24_2)
    L24_2 = L23_2
    L23_2 = L23_2.IsShown
    L23_2 = L23_2(L24_2)
    if L23_2 then
      L24_2 = L18_2
      L23_2 = L18_2.Show
      L23_2(L24_2)
      L23_2 = ArchiveInfoFrame_IsTempMapAndHideNotNeed
      L23_2 = L23_2()
      if L23_2 then
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceStarGameBtn_temp"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Show
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceUseTempMapBtn_temp"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Show
        L23_2(L24_2)
      end
      L23_2 = IsNewbieWorld
      L24_2 = ArchiveWorldDesc
      L24_2 = L24_2.worldid
      L23_2 = L23_2(L24_2)
      if not L23_2 then
        L23_2 = ArchiveWorldDesc
        L23_2 = L23_2.worldtype
        if L23_2 ~= 2 then
          goto lbl_836
        end
      end
      L24_2 = L18_2
      L23_2 = L18_2.SetPoint
      L25_2 = "bottom"
      L26_2 = "ArchiveInfoFrameIntroduce"
      L27_2 = "bottom"
      L28_2 = 0
      L29_2 = -20
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2)
      L24_2 = L19_2
      L23_2 = L19_2.Hide
      L23_2(L24_2)
      goto lbl_937
      ::lbl_836::
      L24_2 = L18_2
      L23_2 = L18_2.SetPoint
      L25_2 = "bottom"
      L26_2 = "ArchiveInfoFrameIntroduce"
      L27_2 = "bottom"
      L28_2 = -115
      L29_2 = -20
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2)
      L24_2 = L19_2
      L23_2 = L19_2.SetPoint
      L25_2 = "bottom"
      L26_2 = "ArchiveInfoFrameIntroduce"
      L27_2 = "bottom"
      L28_2 = 115
      L29_2 = -20
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2, L29_2)
      L24_2 = L19_2
      L23_2 = L19_2.Show
      L23_2(L24_2)
      L23_2 = GetClientInfo
      L23_2 = L23_2()
      L24_2 = L23_2
      L23_2 = L23_2.getNetworkState
      L23_2 = L23_2(L24_2)
      if L23_2 == 0 then
        L24_2 = L19_2
        L23_2 = L19_2.Disable
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtnNormal"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.SetGray
        L25_2 = true
        L23_2(L24_2, L25_2)
      else
        L24_2 = L19_2
        L23_2 = L19_2.Enable
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtnNormal"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.SetGray
        L25_2 = false
        L23_2(L24_2, L25_2)
      end
      L23_2 = ArchiveInfoFrame_IsTempMapAndHideNotNeed
      L23_2 = L23_2()
      if L23_2 then
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_temp"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Show
        L23_2(L24_2)
        L23_2 = GetClientInfo
        L23_2 = L23_2()
        L24_2 = L23_2
        L23_2 = L23_2.getNetworkState
        L23_2 = L23_2(L24_2)
        if L23_2 == 0 then
          L23_2 = L0_2
          L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_temp"
          L23_2 = L23_2(L24_2)
          L24_2 = L23_2
          L23_2 = L23_2.Disable
          L23_2(L24_2)
          L23_2 = L0_2
          L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_tempNormal"
          L23_2 = L23_2(L24_2)
          L24_2 = L23_2
          L23_2 = L23_2.SetGray
          L25_2 = true
          L23_2(L24_2, L25_2)
        else
          L23_2 = L0_2
          L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_temp"
          L23_2 = L23_2(L24_2)
          L24_2 = L23_2
          L23_2 = L23_2.Enable
          L23_2(L24_2)
          L23_2 = L0_2
          L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_tempNormal"
          L23_2 = L23_2(L24_2)
          L24_2 = L23_2
          L23_2 = L23_2.SetGray
          L25_2 = false
          L23_2(L24_2, L25_2)
        end
      end
    else
      L24_2 = L18_2
      L23_2 = L18_2.Hide
      L23_2(L24_2)
      L24_2 = L19_2
      L23_2 = L19_2.Hide
      L23_2(L24_2)
      L23_2 = ArchiveInfoFrame_IsTempMapAndHideNotNeed
      L23_2 = L23_2()
      if L23_2 then
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceStarGameBtn_temp"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Hide
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceUseTempMapBtn_temp"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Hide
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceStarOnlineBtn_temp"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Hide
        L23_2(L24_2)
      end
    end
  end
  ::lbl_937::
  L23_2 = L0_2
  L24_2 = "MiniWorksFrame"
  L23_2 = L23_2(L24_2)
  L24_2 = L23_2
  L23_2 = L23_2.IsShown
  L23_2 = L23_2(L24_2)
  if not L23_2 then
    L23_2 = L0_2
    L24_2 = "PlayerExhibitionCenter"
    L23_2 = L23_2(L24_2)
    L24_2 = L23_2
    L23_2 = L23_2.IsShown
    L23_2 = L23_2(L24_2)
    if not L23_2 then
      goto lbl_1030
    end
  end
  L23_2 = CurArchiveMap
  if L23_2 then
    L23_2 = CurArchiveMap
    L23_2 = L23_2.fromHttp
    if not L23_2 then
      L23_2 = L0_2
      L24_2 = "ArchiveInfoFrameIntroduceCollectBtn"
      L23_2 = L23_2(L24_2)
      L24_2 = L23_2
      L23_2 = L23_2.Show
      L23_2(L24_2)
      L23_2 = IsMapCollected
      L24_2 = CurArchiveMap
      L24_2 = L24_2.owid
      L23_2 = L23_2(L24_2)
      if L23_2 then
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceCollectBtnCancel"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Show
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceCollectBtnCollect"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Hide
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceCollectBtnNormal"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.SetTexUV
        L25_2 = "mngf_btn04"
        L23_2(L24_2, L25_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceCollectBtnPushedBG"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.SetTexUV
        L25_2 = "mngf_btn04"
        L23_2(L24_2, L25_2)
      else
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceCollectBtnCancel"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Hide
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceCollectBtnCollect"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.Show
        L23_2(L24_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceCollectBtnNormal"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.SetTexUV
        L25_2 = "icon_intomap"
        L23_2(L24_2, L25_2)
        L23_2 = L0_2
        L24_2 = "ArchiveInfoFrameIntroduceCollectBtnPushedBG"
        L23_2 = L23_2(L24_2)
        L24_2 = L23_2
        L23_2 = L23_2.SetTexUV
        L25_2 = "icon_intomap"
        L23_2(L24_2, L25_2)
      end
    else
      L23_2 = L0_2
      L24_2 = "ArchiveInfoFrameIntroduceCollectBtn"
      L23_2 = L23_2(L24_2)
      L24_2 = L23_2
      L23_2 = L23_2.Hide
      L23_2(L24_2)
    end
    L23_2 = L0_2
    L24_2 = "ArchiveInfoFrameIntroduceMiniworksFuncBtn"
    L23_2 = L23_2(L24_2)
    L25_2 = L23_2
    L24_2 = L23_2.Show
    L24_2(L25_2)
    L24_2 = UpdateFuncBtnDownloadState
    L25_2 = L23_2
    L26_2 = CurArchiveMap
    L24_2(L25_2, L26_2)
  else
    ::lbl_1030::
    L23_2 = L0_2
    L24_2 = "ArchiveInfoFrameIntroduceCollectBtn"
    L23_2 = L23_2(L24_2)
    L24_2 = L23_2
    L23_2 = L23_2.Hide
    L23_2(L24_2)
    L23_2 = L0_2
    L24_2 = "ArchiveInfoFrameIntroduceMiniworksFuncBtn"
    L23_2 = L23_2(L24_2)
    L24_2 = L23_2
    L23_2 = L23_2.Hide
    L23_2(L24_2)
  end
  L23_2 = L0_2
  L24_2 = "ArchiveInfoFrameIntroduceVipIcon1"
  L23_2 = L23_2(L24_2)
  L24_2 = L0_2
  L25_2 = "ArchiveInfoFrameIntroduceVipIcon2"
  L24_2 = L24_2(L25_2)
  L25_2 = UpdateVipIcons
  L26_2 = L3_2
  L27_2 = L23_2
  L28_2 = L24_2
  L25_2 = L25_2(L26_2, L27_2, L28_2)
  L26_2 = L0_2
  L27_2 = "ArchiveInfoFrameIntroduceName"
  L26_2 = L26_2(L27_2)
  L27_2 = L26_2
  L26_2 = L26_2.SetPoint
  L28_2 = "left"
  L29_2 = "ArchiveInfoFrameIntroduceNameTitle"
  L30_2 = "left"
  L31_2 = L25_2.nextUiOffsetX
  L31_2 = 78 + L31_2
  L32_2 = 0
  L26_2(L27_2, L28_2, L29_2, L30_2, L31_2, L32_2)
end

UpdateShareArchiveInfoIntroduce = L33_1

function L33_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L3_2 = BreakLawMapControl
  L4_2 = L3_2
  L3_2 = L3_2.VerifyMapID
  L5_2 = ArchiveWorldDesc
  L5_2 = L5_2.fromowid
  L3_2 = L3_2(L4_2, L5_2)
  if L3_2 then
    if 0 < A2_2 then
      L5_2 = A0_2
      L4_2 = A0_2.Show
      L4_2(L5_2)
      L5_2 = A1_2
      L4_2 = A1_2.Show
      L4_2(L5_2)
      if A2_2 == 1 then
        L5_2 = A0_2
        L4_2 = A0_2.SetTexUV
        L6_2 = "label_map_hot"
        L4_2(L5_2, L6_2)
        L5_2 = A1_2
        L4_2 = A1_2.SetText
        L6_2 = GetS
        L7_2 = 3842
        L6_2, L7_2, L8_2 = L6_2(L7_2)
        L4_2(L5_2, L6_2, L7_2, L8_2)
        L5_2 = A1_2
        L4_2 = A1_2.SetTextColor
        L6_2 = 3
        L7_2 = 74
        L8_2 = 123
        L4_2(L5_2, L6_2, L7_2, L8_2)
        L5_2 = A1_2
        L4_2 = A1_2.SetShadowColor
        L6_2 = 1
        L7_2 = 255
        L8_2 = 228
        L4_2(L5_2, L6_2, L7_2, L8_2)
      elseif A2_2 == 2 then
        L5_2 = A0_2
        L4_2 = A0_2.SetTexUV
        L6_2 = "label_map_selection"
        L4_2(L5_2, L6_2)
        L5_2 = A1_2
        L4_2 = A1_2.SetText
        L6_2 = GetS
        L7_2 = 3843
        L6_2, L7_2, L8_2 = L6_2(L7_2)
        L4_2(L5_2, L6_2, L7_2, L8_2)
        L5_2 = A1_2
        L4_2 = A1_2.SetTextColor
        L6_2 = 55
        L7_2 = 54
        L8_2 = 49
        L4_2(L5_2, L6_2, L7_2, L8_2)
        L5_2 = A1_2
        L4_2 = A1_2.SetShadowColor
        L6_2 = 255
        L7_2 = 230
        L8_2 = 1
        L4_2(L5_2, L6_2, L7_2, L8_2)
      elseif A2_2 == 3 then
        L5_2 = A0_2
        L4_2 = A0_2.Hide
        L4_2(L5_2)
        L5_2 = A1_2
        L4_2 = A1_2.Hide
        L4_2(L5_2)
      end
    else
      L5_2 = A0_2
      L4_2 = A0_2.Hide
      L4_2(L5_2)
      L5_2 = A1_2
      L4_2 = A1_2.Hide
      L4_2(L5_2)
    end
  else
    L5_2 = A0_2
    L4_2 = A0_2.Show
    L4_2(L5_2)
    L5_2 = A1_2
    L4_2 = A1_2.Show
    L4_2(L5_2)
    L5_2 = A0_2
    L4_2 = A0_2.SetTexUV
    L6_2 = "label_map_selection"
    L4_2(L5_2, L6_2)
    if L3_2 == 1 then
      L5_2 = A1_2
      L4_2 = A1_2.SetText
      L6_2 = GetS
      L7_2 = 20309
      L6_2, L7_2, L8_2 = L6_2(L7_2)
      L4_2(L5_2, L6_2, L7_2, L8_2)
    elseif L3_2 == 2 then
      L5_2 = A1_2
      L4_2 = A1_2.SetText
      L6_2 = GetS
      L7_2 = 20310
      L6_2, L7_2, L8_2 = L6_2(L7_2)
      L4_2(L5_2, L6_2, L7_2, L8_2)
    end
    L5_2 = A1_2
    L4_2 = A1_2.SetTextColor
    L6_2 = 255
    L7_2 = 233
    L8_2 = 85
    L4_2(L5_2, L6_2, L7_2, L8_2)
    L5_2 = A1_2
    L4_2 = A1_2.SetShadowColor
    L6_2 = 79
    L7_2 = 58
    L8_2 = 35
    L4_2(L5_2, L6_2, L7_2, L8_2)
  end
end

SetRankTag = L33_1

function L33_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2
  L2_2 = getglobal
  L3_2 = "ArchiveInfoFrameIntroduce"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Hide
  L2_2(L3_2)
  L2_2 = getglobal
  L3_2 = "ArchiveInfoFrameIntroduceBtnName"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.SetTextColor
  L4_2 = 142
  L5_2 = 135
  L6_2 = 120
  L2_2(L3_2, L4_2, L5_2, L6_2)
  L2_2 = getglobal
  L3_2 = "ArchiveInfoFrameIntroduceBtnNormal"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.SetTexUV
  L4_2 = "tab_sink_up_n"
  L2_2(L3_2, L4_2)
  L2_2 = getglobal
  L3_2 = "ArchiveInfoFrameComment"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Show
  L2_2(L3_2)
  L2_2 = getglobal
  L3_2 = "ArchiveInfoFrameCommentBtnName"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.SetTextColor
  L4_2 = 255
  L5_2 = 135
  L6_2 = 26
  L2_2(L3_2, L4_2, L5_2, L6_2)
  L2_2 = getglobal
  L3_2 = "ArchiveInfoFrameCommentBtnNormal"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.SetTexUV
  L4_2 = "tab_sink_up_h"
  L2_2(L3_2, L4_2)
  L2_2 = t_CommentList
  L2_2 = #L2_2
  if A0_2 then
    L3_2 = getglobal
    L4_2 = "OwCommentBox"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.resetOffsetPos
    L3_2(L4_2)
  end
  L3_2 = 0
  L4_2 = 1
  L5_2 = Comment_Max_Num
  L6_2 = 1
  for L7_2 = L4_2, L5_2, L6_2 do
    L8_2 = L7_2 + 1
    L9_2 = getglobal
    L10_2 = "Comment"
    L11_2 = L7_2
    L10_2 = L10_2 .. L11_2
    L9_2 = L9_2(L10_2)
    if L7_2 <= L2_2 then
      L11_2 = L9_2
      L10_2 = L9_2.Show
      L10_2(L11_2)
      L10_2 = getglobal
      L11_2 = "Comment"
      L12_2 = L7_2
      L13_2 = "Name"
      L11_2 = L11_2 .. L12_2 .. L13_2
      L10_2 = L10_2(L11_2)
      L11_2 = getglobal
      L12_2 = "Comment"
      L13_2 = L7_2
      L14_2 = "Content"
      L12_2 = L12_2 .. L13_2 .. L14_2
      L11_2 = L11_2(L12_2)
      L12_2 = getglobal
      L13_2 = "Comment"
      L14_2 = L7_2
      L15_2 = "Del"
      L13_2 = L13_2 .. L14_2 .. L15_2
      L12_2 = L12_2(L13_2)
      L13_2 = getglobal
      L14_2 = "Comment"
      L15_2 = L7_2
      L16_2 = "Time"
      L14_2 = L14_2 .. L15_2 .. L16_2
      L13_2 = L13_2(L14_2)
      L14_2 = getglobal
      L15_2 = "Comment"
      L16_2 = L7_2
      L17_2 = "Bar"
      L15_2 = L15_2 .. L16_2 .. L17_2
      L14_2 = L14_2(L15_2)
      L15_2 = getglobal
      L16_2 = "Comment"
      L17_2 = L7_2
      L18_2 = "Head"
      L16_2 = L16_2 .. L17_2 .. L18_2
      L15_2 = L15_2(L16_2)
      L16_2 = getglobal
      L17_2 = "Comment"
      L18_2 = L7_2
      L19_2 = "HeadFrame"
      L17_2 = L17_2 .. L18_2 .. L19_2
      L16_2 = L16_2(L17_2)
      L17_2 = getglobal
      L18_2 = "Comment"
      L19_2 = L7_2
      L20_2 = "Connoisseur"
      L18_2 = L18_2 .. L19_2 .. L20_2
      L17_2 = L17_2(L18_2)
      L18_2 = getglobal
      L19_2 = "Comment"
      L20_2 = L7_2
      L21_2 = "CheckLogo"
      L19_2 = L19_2 .. L20_2 .. L21_2
      L18_2 = L18_2(L19_2)
      L19_2 = getglobal
      L20_2 = "Comment"
      L21_2 = L7_2
      L22_2 = "CheckText"
      L20_2 = L20_2 .. L21_2 .. L22_2
      L19_2 = L19_2(L20_2)
      L20_2 = getglobal
      L21_2 = "Comment"
      L22_2 = L7_2
      L23_2 = "AuditTag"
      L21_2 = L21_2 .. L22_2 .. L23_2
      L20_2 = L20_2(L21_2)
      L21_2 = t_CommentList
      L21_2 = L21_2[L7_2]
      L23_2 = L11_2
      L22_2 = L11_2.clearHistory
      L22_2(L23_2)
      L23_2 = L11_2
      L22_2 = L11_2.Clear
      L22_2(L23_2)
      L23_2 = L9_2
      L22_2 = L9_2.SetClientUserData
      L24_2 = 0
      L25_2 = L21_2.uin
      L22_2(L23_2, L24_2, L25_2)
      L22_2 = "#L#cfba940"
      L23_2 = ReplaceFilterString
      L24_2 = L21_2.nickName
      L23_2 = L23_2(L24_2)
      L24_2 = "#n"
      L22_2 = L22_2 .. L23_2 .. L24_2
      L24_2 = L10_2
      L23_2 = L10_2.SetText
      L25_2 = L22_2
      L26_2 = 101
      L27_2 = 116
      L28_2 = 118
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2)
      L24_2 = L11_2
      L23_2 = L11_2.SetText
      L25_2 = L21_2.msg
      L26_2 = 224
      L27_2 = 220
      L28_2 = 202
      L23_2(L24_2, L25_2, L26_2, L27_2, L28_2)
      L24_2 = L11_2
      L23_2 = L11_2.GetTextLines
      L23_2 = L23_2(L24_2)
      L25_2 = L11_2
      L24_2 = L11_2.SetSize
      L26_2 = 315
      L27_2 = L23_2 - 1
      L27_2 = L27_2 * 26
      L27_2 = L27_2 + 19
      L24_2(L25_2, L26_2, L27_2)
      L24_2 = L23_2 - 1
      L24_2 = L24_2 * 26
      L24_2 = 92 + L24_2
      L26_2 = L9_2
      L25_2 = L9_2.SetSize
      L27_2 = 440
      L28_2 = L24_2
      L25_2(L26_2, L27_2, L28_2)
      L3_2 = L3_2 + L24_2
      L26_2 = L12_2
      L25_2 = L12_2.Hide
      L25_2(L26_2)
      L25_2 = os
      L25_2 = L25_2.date
      L26_2 = "%Y"
      L27_2 = L21_2.time
      L25_2 = L25_2(L26_2, L27_2)
      L26_2 = "/"
      L27_2 = os
      L27_2 = L27_2.date
      L28_2 = "%m"
      L29_2 = L21_2.time
      L27_2 = L27_2(L28_2, L29_2)
      L28_2 = "/"
      L29_2 = os
      L29_2 = L29_2.date
      L30_2 = "%d"
      L31_2 = L21_2.time
      L29_2 = L29_2(L30_2, L31_2)
      L25_2 = L25_2 .. L26_2 .. L27_2 .. L28_2 .. L29_2
      L27_2 = L13_2
      L26_2 = L13_2.SetText
      L28_2 = L25_2
      L26_2(L27_2, L28_2)
      L27_2 = L14_2
      L26_2 = L14_2.SetCurValue
      L28_2 = L21_2.star
      L28_2 = L28_2 / 5
      L29_2 = false
      L26_2(L27_2, L28_2, L29_2)
      L26_2 = L21_2.HasAvatar
      if L26_2 then
        L26_2 = L21_2.HasAvatar
        if 1 <= L26_2 then
          L26_2 = HeadCtrl
          L27_2 = L26_2
          L26_2 = L26_2.SetPlayerHeadByUin
          L29_2 = L15_2
          L28_2 = L15_2.GetName
          L28_2 = L28_2(L29_2)
          L29_2 = L21_2.uin
          L30_2 = L21_2.headIndex
          L31_2 = L21_2.HasAvatar
          L26_2(L27_2, L28_2, L29_2, L30_2, L31_2)
      end
      else
        L26_2 = HeadCtrl
        L27_2 = L26_2
        L26_2 = L26_2.SetPlayerHead
        L29_2 = L15_2
        L28_2 = L15_2.GetName
        L28_2 = L28_2(L29_2)
        L29_2 = 2
        L30_2 = L21_2.headIndex
        L26_2(L27_2, L28_2, L29_2, L30_2)
      end
      L26_2 = HeadFrameCtrl
      L27_2 = L26_2
      L26_2 = L26_2.SetPlayerheadFrameName
      L29_2 = L16_2
      L28_2 = L16_2.GetName
      L28_2 = L28_2(L29_2)
      L29_2 = L21_2.headFrameId
      L26_2(L27_2, L28_2, L29_2)
      L26_2 = L21_2.expert
      if L26_2 then
        L27_2 = L17_2
        L26_2 = L17_2.Show
        L26_2(L27_2)
      else
        L27_2 = L17_2
        L26_2 = L17_2.Hide
        L26_2(L27_2)
      end
      L26_2 = L21_2.black_stat
      if L26_2 == 1 then
        L27_2 = L18_2
        L26_2 = L18_2.Show
        L26_2(L27_2)
        L27_2 = L19_2
        L26_2 = L19_2.Show
        L26_2(L27_2)
        L27_2 = L11_2
        L26_2 = L11_2.Hide
        L26_2(L27_2)
      else
        L27_2 = L18_2
        L26_2 = L18_2.Hide
        L26_2(L27_2)
        L27_2 = L19_2
        L26_2 = L19_2.Hide
        L26_2(L27_2)
        L27_2 = L11_2
        L26_2 = L11_2.Show
        L26_2(L27_2)
      end
      L26_2 = L21_2.audit_tag
      if L26_2 then
        L26_2 = tonumber
        L27_2 = L21_2.audit_tag
        L26_2 = L26_2(L27_2)
        if L26_2 == 0 then
          L27_2 = L20_2
          L26_2 = L20_2.Show
          L26_2(L27_2)
      end
      else
        L27_2 = L20_2
        L26_2 = L20_2.Hide
        L26_2(L27_2)
      end
    else
      L11_2 = L9_2
      L10_2 = L9_2.Hide
      L10_2(L11_2)
    end
  end
  if A1_2 ~= nil then
    if A1_2 then
      L4_2 = getglobal
      L5_2 = "OwCommentBoxMore"
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.Show
      L4_2(L5_2)
    else
      L4_2 = getglobal
      L5_2 = "OwCommentBoxMore"
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.Hide
      L4_2(L5_2)
    end
  end
  L4_2 = getglobal
  L5_2 = "OwCommentBoxMore"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.IsShown
  L4_2 = L4_2(L5_2)
  if L4_2 then
    L3_2 = L3_2 + 30
  else
    L3_2 = L3_2 + 8
  end
  L4_2 = math
  L4_2 = L4_2.max
  L5_2 = L3_2
  L6_2 = 520
  L4_2 = L4_2(L5_2, L6_2)
  L3_2 = L4_2
  L4_2 = getglobal
  L5_2 = "OwCommentBoxPlane"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.SetSize
  L6_2 = 440
  L7_2 = L3_2
  L4_2(L5_2, L6_2, L7_2)
end

UpdateShareArchiveInfoComment = L33_1

function L33_1()
  local L0_2, L1_2
  L0_2 = RequestMoreComment
  L0_2()
end

OwCommentBoxMore_OnClick = L33_1

function L33_1()
  local L0_2, L1_2
  L0_2 = RequestMoreComment
  L0_2()
end

OwCommentBox_OnMovieFinished = L33_1

function L33_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L3_2 = "w"
  L4_2 = A0_2
  L3_2 = L3_2 .. L4_2
  L4_2 = #L3_2
  if 10 <= L4_2 then
    L4_2 = mapservice
    L4_2 = L4_2.getserver
    L4_2 = L4_2()
    L5_2 = "/miniw/map/?act=get_map_comment"
    L4_2 = L4_2 .. L5_2
    L5_2 = L4_2
    L6_2 = "&fn=w"
    L7_2 = A0_2
    L4_2 = L5_2 .. L6_2 .. L7_2
    L5_2 = CurCommentTime
    if 0 < L5_2 then
      L5_2 = L4_2
      L6_2 = "&co_time="
      L7_2 = CurCommentTime
      L4_2 = L5_2 .. L6_2 .. L7_2
    else
      L5_2 = L4_2
      L6_2 = "&top=1"
      L4_2 = L5_2 .. L6_2
      if A1_2 and (A1_2 == 3 or A1_2 == 2) then
        L5_2 = L4_2
        L6_2 = "&expert=1"
        L4_2 = L5_2 .. L6_2
        if A2_2 and 0 < A2_2 then
          L5_2 = L4_2
          L6_2 = "&op_uin="
          L7_2 = A2_2
          L4_2 = L5_2 .. L6_2 .. L7_2
        end
      end
    end
    L5_2 = UrlAddAuth
    L6_2 = L4_2
    L5_2 = L5_2(L6_2)
    L4_2 = L5_2
    
    function L5_2(A0_3)
      local L1_3, L2_3
      L1_3 = IsMapDetailInfoShown
      L1_3 = L1_3()
      if L1_3 then
        L1_3 = RespMapCommentList
        L2_3 = A0_3
        L1_3(L2_3)
      end
      L1_3 = getglobal
      L2_3 = "MiniWorksArchiveInfoFrame"
      L1_3 = L1_3(L2_3)
      L2_3 = L1_3
      L1_3 = L1_3.IsShown
      L1_3 = L1_3(L2_3)
      if L1_3 then
        L1_3 = RespNewMapInfoCommentList
        L2_3 = A0_3
        L1_3(L2_3)
      end
    end
    
    L6_2 = IsMapDetailInfoShown
    L6_2 = L6_2()
    if not L6_2 then
      L6_2 = getglobal
      L7_2 = "MiniWorksArchiveInfoFrame"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.IsShown
      L6_2 = L6_2(L7_2)
      if not L6_2 then
        goto lbl_69
      end
    end
    L6_2 = ns_http
    L6_2 = L6_2.func
    L6_2 = L6_2.rpc
    L7_2 = L4_2
    L8_2 = L5_2
    L9_2 = nil
    L10_2 = nil
    L11_2 = true
    L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
  end
  ::lbl_69::
  L4_2 = ShowLoadLoopFrame
  L5_2 = true
  L6_2 = "file:lobby -- func:RequestOwCommentList"
  L4_2(L5_2, L6_2)
end

RequestOwCommentList = L33_1

function L33_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L1_2 = getglobal
  L2_2 = "LoadLoopFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = ShowLoadLoopFrame
    L2_2 = false
    L1_2(L2_2)
  end
  L1_2 = type
  L2_2 = A0_2
  L1_2 = L1_2(L2_2)
  if L1_2 ~= "table" then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 771
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = false
  L2_2 = false
  L3_2 = #A0_2
  if L3_2 <= 0 then
    L3_2 = A0_2.expert
    if L3_2 then
      L3_2 = A0_2.expert
      L3_2 = #L3_2
      if not (L3_2 <= 0) then
        goto lbl_54
      end
    end
    L3_2 = t_CommentList
    L3_2 = #L3_2
    if 0 < L3_2 then
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 770
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
    else
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 769
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
    end
    return
  else
    ::lbl_54::
    L3_2 = #A0_2
    L4_2 = MiniWorksMap_CommentNumForOnce
    if L3_2 >= L4_2 then
      L1_2 = true
    end
    L3_2 = t_CommentList
    L3_2 = #L3_2
    if L3_2 == 0 then
      L2_2 = true
    end
  end
  L3_2 = A0_2.expert
  if L3_2 then
    L3_2 = A0_2.expert
    L3_2 = #L3_2
    if 0 < L3_2 then
      L3_2 = A0_2.expert
      L4_2 = 1
      L5_2 = #L3_2
      L6_2 = 1
      for L7_2 = L4_2, L5_2, L6_2 do
        L8_2 = L3_2[L7_2]
        L8_2 = L8_2.nickname
        if L8_2 ~= nil then
          L8_2 = table
          L8_2 = L8_2.insert
          L9_2 = t_CommentList
          L10_2 = {}
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.uin
          L10_2.uin = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.star
          L10_2.star = L11_2
          L11_2 = unescape
          L12_2 = L3_2[L7_2]
          L12_2 = L12_2.msg
          L11_2 = L11_2(L12_2)
          L10_2.msg = L11_2
          L11_2 = unescape
          L12_2 = L3_2[L7_2]
          L12_2 = L12_2.nickname
          L11_2 = L11_2(L12_2)
          L10_2.nickName = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.uin_icon
          L10_2.headIndex = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.head_frame_id
          L10_2.headFrameId = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.create_time
          L10_2.time = L11_2
          L10_2.expert = true
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.black_stat
          L10_2.black_stat = L11_2
          L11_2 = A0_2[L7_2]
          if L11_2 then
            L11_2 = A0_2[L7_2]
            L11_2 = L11_2.open_svr
            if L11_2 then
              goto lbl_121
            end
          end
          L11_2 = 1
          ::lbl_121::
          L10_2.audit_tag = L11_2
          L8_2(L9_2, L10_2)
        end
      end
    end
  end
  L3_2 = 1
  L4_2 = #A0_2
  L5_2 = 1
  for L6_2 = L3_2, L4_2, L5_2 do
    L7_2 = A0_2[L6_2]
    L7_2 = L7_2.nickname
    if L7_2 ~= nil then
      L7_2 = table
      L7_2 = L7_2.insert
      L8_2 = t_CommentList
      L9_2 = {}
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.uin
      L9_2.uin = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.star
      L9_2.star = L10_2
      L10_2 = unescape
      L11_2 = A0_2[L6_2]
      L11_2 = L11_2.msg
      L10_2 = L10_2(L11_2)
      L9_2.msg = L10_2
      L10_2 = unescape
      L11_2 = A0_2[L6_2]
      L11_2 = L11_2.nickname
      L10_2 = L10_2(L11_2)
      L9_2.nickName = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.uin_icon
      L9_2.headIndex = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.head_frame_id
      L9_2.headFrameId = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.HasAvatar
      L9_2.HasAvatar = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.create_time
      L9_2.time = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.black_stat
      L9_2.black_stat = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.open_svr
      if not L10_2 then
        L10_2 = 1
      end
      L9_2.audit_tag = L10_2
      L7_2(L8_2, L9_2)
      L7_2 = CurCommentTime
      if L7_2 ~= 0 then
        L7_2 = CurCommentTime
        L8_2 = A0_2[L6_2]
        L8_2 = L8_2.create_time
        if not (L7_2 > L8_2) then
          goto lbl_185
        end
      end
      L7_2 = A0_2[L6_2]
      L7_2 = L7_2.create_time
      CurCommentTime = L7_2
    end
    ::lbl_185::
  end
  L3_2 = UpdateShareArchiveInfoComment
  L4_2 = L2_2
  L5_2 = L1_2
  L3_2(L4_2, L5_2)
end

RespMapCommentList = L33_1

function L33_1()
  local L0_2, L1_2, L2_2
  L0_2 = getglobal
  L1_2 = "MiniWorksMapCommentBoxMore"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L0_2 = getglobal
    L1_2 = "OwCommentBoxMore"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.IsShown
    L0_2 = L0_2(L1_2)
    if not L0_2 then
      L0_2 = Log
      L1_2 = "RequestMoreComment: XXX! #t_CommentList "
      L2_2 = t_CommentList
      L2_2 = #L2_2
      L1_2 = L1_2 .. L2_2
      L0_2(L1_2)
      return
    end
  end
  L0_2 = getglobal
  L1_2 = "LoadLoopFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = Log
    L1_2 = "LoadLoopFrame IsShown"
    L0_2(L1_2)
    return
  end
  L0_2 = 0
  L1_2 = ArchiveWorldDesc
  L1_2 = L1_2.realowneruin
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.owneruin
  if L1_2 == L2_2 then
    L1_2 = ArchiveWorldDesc
    L0_2 = L1_2.worldid
  else
    L1_2 = ArchiveWorldDesc
    L0_2 = L1_2.fromowid
  end
  L1_2 = Log
  L2_2 = "LoadLoopFrame1"
  L1_2(L2_2)
  L1_2 = RequestOwCommentList
  L2_2 = L0_2
  L1_2(L2_2)
end

RequestMoreComment = L33_1

function L33_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "LoadLoopFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = ShowLoadLoopFrame
    L1_2 = false
    L0_2(L1_2)
  end
end

ArchiveInfoFrameComment_OnHide = L33_1

function L33_1()
  local L0_2, L1_2
  L0_2 = HideMapDetailInfo
  L0_2()
end

ArchiveInfoFrame_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getUin
  L0_2 = L0_2(L1_2)
  if L0_2 ~= 1 then
    L0_2 = AccountManager
    L1_2 = L0_2
    L0_2 = L0_2.getUin
    L0_2 = L0_2(L1_2)
    L1_2 = ArchiveWorldDesc
    L1_2 = L1_2.realowneruin
    if L0_2 == L1_2 then
      return
    end
  end
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.isFreeze
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = ShowGameTips
    L1_2 = GetS
    L2_2 = 762
    L1_2 = L1_2(L2_2)
    L2_2 = 3
    L0_2(L1_2, L2_2)
    return
  end
  L0_2 = ArchiveInfoFrameIntroduceLinkName_OnClick
  L0_2()
end

ArchiveInfoFrameHeadBtn_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2
  L0_2 = IsStandAloneMode
  L0_2 = L0_2()
  if L0_2 then
    return
  end
  L0_2 = arg1
  if L0_2 ~= "LeftButton" then
    L0_2 = BuddyManager
    L1_2 = L0_2
    L0_2 = L0_2.requestBuddyWatch
    L2_2 = ArchiveWorldDesc
    L2_2 = L2_2.realowneruin
    L0_2 = L0_2(L1_2, L2_2)
    if L0_2 then
      L0_2 = ArchiveWorldDesc
      L0_2 = L0_2.realowneruin
      SearchWatchUin = L0_2
      L0_2 = HideMapDetailInfo
      L0_2()
    end
  end
end

ArchiveInfoFrameIntroduceLinkName_OnClick = L33_1

function L33_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  L1_2 = arg1
  if L1_2 ~= "LeftButton" then
    L1_2 = print
    L2_2 = "2222222222"
    L3_2 = getglobal
    L4_2 = "MiniWorksFrame"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.IsShown
    L3_2, L4_2 = L3_2(L4_2)
    L1_2(L2_2, L3_2, L4_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.IsShown
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = SetIsMiniWorksGotoCenter
      L2_2 = true
      L1_2(L2_2)
      L1_2 = MiniWorksFrameCloseBtn_OnClick
      L1_2()
      L1_2 = HasUIFrame
      L2_2 = "MiniWorksCommendDetail"
      L1_2 = L1_2(L2_2)
      if L1_2 then
        L1_2 = getglobal
        L2_2 = "MiniWorksCommendDetail"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.IsShown
        L1_2 = L1_2(L2_2)
        if L1_2 then
          L1_2 = GetInst
          L2_2 = "UIManager"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Close
          L3_2 = "ArchiveInfoFrameEx"
          L1_2(L2_2, L3_2)
        end
      end
    end
    L1_2 = GetInst
    L2_2 = "MiniUIManager"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.CloseUI
    L3_2 = "ArchiveInfoDetailAutoGen"
    L1_2(L2_2, L3_2)
    if A0_2 then
      ArchiveWorldDesc = A0_2
    end
    L1_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
    L2_2 = "MINI_MAP_DETAIL_1"
    L3_2 = "PersonInformation"
    L4_2 = "click"
    L1_2(L2_2, L3_2, L4_2)
    L1_2 = OpenNewPlayerCenter
    L2_2 = ArchiveWorldDesc
    L2_2 = L2_2.realowneruin
    L1_2(L2_2)
    L1_2 = ArchiveWorldDesc
    L1_2 = L1_2.realowneruin
    SearchWatchUin = L1_2
    L1_2 = getglobal
    L2_2 = "PlayerExhibitionCenter"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.GetFrameLevel
    L1_2 = L1_2(L2_2)
    L2_2 = getglobal
    L3_2 = "RoomFrame"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.SetFrameLevel
    L4_2 = L1_2 - 2
    L2_2(L3_2, L4_2)
    L2_2 = getglobal
    L3_2 = "NSearchPlatform"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.SetFrameLevel
    L4_2 = L1_2 - 1
    L2_2(L3_2, L4_2)
  end
end

NewArchiveInfoFrameIntroduceLinkName_OnClick = L33_1

function L33_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L1_2 = "MINI_MAP_DETAIL_1"
  L2_2 = "MiniDuplicate"
  L3_2 = "click"
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = ""
  L1_2 = getShortUin
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.realowneruin
  L1_2 = L1_2(L2_2)
  L0_2 = L0_2 .. L1_2
  L1_2 = GetClientInfo
  L1_2 = L1_2()
  L2_2 = L1_2
  L1_2 = L1_2.clickCopy
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
  L1_2 = ShowGameTipsWithoutFilter
  L2_2 = L0_2
  L3_2 = " "
  L4_2 = GetS
  L5_2 = 739
  L4_2 = L4_2(L5_2)
  L2_2 = L2_2 .. L3_2 .. L4_2
  L3_2 = 3
  L1_2(L2_2, L3_2)
end

NewArchiveInfoFrameCopyUin_OnClick = L33_1
L33_1 = ""
L34_1 = 0

function L35_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L0_2 = 1
  L1_2 = 8
  L2_2 = 1
  for L3_2 = L0_2, L1_2, L2_2 do
    L4_2 = getglobal
    L5_2 = "ShareArchiveInfoFrameTypeFrameBtn"
    L6_2 = L3_2
    L7_2 = "Icon"
    L5_2 = L5_2 .. L6_2 .. L7_2
    L4_2 = L4_2(L5_2)
    L5_2 = getglobal
    L6_2 = "ShareArchiveInfoFrameTypeFrameBtn"
    L7_2 = L3_2
    L8_2 = "IconCheck"
    L6_2 = L6_2 .. L7_2 .. L8_2
    L5_2 = L5_2(L6_2)
    L6_2 = getglobal
    L7_2 = "ShareArchiveInfoFrameTypeFrameBtn"
    L8_2 = L3_2
    L9_2 = "Name"
    L7_2 = L7_2 .. L8_2 .. L9_2
    L6_2 = L6_2(L7_2)
    L7_2 = getglobal
    L8_2 = "ShareArchiveInfoFrameTypeFrameBtn"
    L9_2 = L3_2
    L8_2 = L8_2 .. L9_2
    L7_2 = L7_2(L8_2)
    L8_2 = L7_2
    L7_2 = L7_2.GetClientID
    L7_2 = L7_2(L8_2)
    L8_2 = SetRoomTag
    L9_2 = L4_2
    L10_2 = L6_2
    L11_2 = L7_2
    L12_2 = L5_2
    L8_2(L9_2, L10_2, L11_2, L12_2)
  end
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameForbiddenContext"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetText
  L2_2 = GetS
  L3_2 = 341
  L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L2_2(L3_2)
  L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
end

ShareArchiveInfoFrame_OnLoad = L35_1

function L35_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L0_2 = print
  L1_2 = "ShareArchiveInfoFrame_OnShow:"
  L0_2(L1_2)
  L0_2 = SetArchiveDealMsg
  L1_2 = false
  L0_2(L1_2)
  L0_2 = nil
  L1_2 = isEnableNewLobby
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = GetInst
    L2_2 = "lobbyDataManager"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.GetCurSelectedArchiveData
    L1_2 = L1_2(L2_2)
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.findWorldDesc
    L4_2 = L1_2
    L2_2 = L2_2(L3_2, L4_2)
    L0_2 = L2_2
  else
    L1_2 = getglobal
    L2_2 = "ShareArchiveInfoFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.GetClientUserData
    L3_2 = 0
    L1_2 = L1_2(L2_2, L3_2)
    L2_2 = GetOneArchiveData
    L3_2 = L1_2
    L2_2 = L2_2(L3_2)
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.getMyWorldList
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.getWorldDesc
    L5_2 = L2_2.index
    L5_2 = L5_2 - 1
    L3_2 = L3_2(L4_2, L5_2)
    L0_2 = L3_2
  end
  if L0_2 == nil then
    L1_2 = getglobal
    L2_2 = "ShareArchiveInfoFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    return
  end
  L1_2 = ShowTranslateBtn
  L2_2 = "mapshare_name"
  L3_2 = L0_2.worldid
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    L1_2 = ShowTranslateTextState
    L2_2 = "mapshare_name"
    L3_2 = L0_2.worldid
    L1_2(L2_2, L3_2)
  end
  L1_2 = ShowTranslateBtn
  L2_2 = "mapshare_desc"
  L3_2 = L0_2.worldid
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    L1_2 = ShowTranslateTextState
    L2_2 = "mapshare_desc"
    L3_2 = L0_2.worldid
    L1_2(L2_2, L3_2)
  end
  L1_2 = getglobal
  L2_2 = "ShareArchiveInfoFrameMapNameEdit"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = L0_2.worldname
  L1_2(L2_2, L3_2)
  L1_2 = GetLabel2Owtype
  L2_2 = L0_2.worldtype
  L1_2 = L1_2(L2_2)
  ShareArchiveType = L1_2
  L1_2 = SetShareArchiveTypeState
  L2_2 = ShareArchiveType
  L1_2(L2_2)
  L1_2 = ShareArchiveLabelInit
  L2_2 = L0_2.worldtype
  L1_2(L2_2)
  L1_2 = ""
  ShareArchiveDescTex = L1_2
  L1_2 = GetS
  L2_2 = 3042
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = "ShareArchiveInfoFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetClientUserData
  L4_2 = 1
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 == 2 then
    L2_2 = GetS
    L3_2 = 173
    L2_2 = L2_2(L3_2)
    L1_2 = L2_2
  end
  L2_2 = isEnableNewLobby
  L2_2 = L2_2()
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "MapDetailInfo"
    L5_2 = "uiCtrlOpenList"
    L2_2 = L2_2(L3_2, L4_2, L5_2)
    if L2_2 then
      L3_2 = L2_2.reFreshUploadBtnStatus
      if L3_2 then
        L4_2 = L2_2
        L3_2 = L2_2.reFreshUploadBtnStatus
        L5_2 = L1_2
        L3_2(L4_2, L5_2)
      end
    end
  else
    L2_2 = getglobal
    L3_2 = "ShareArchiveInfoFrameShareBtnName"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.SetText
    L4_2 = L1_2
    L2_2(L3_2, L4_2)
  end
  L2_2 = getglobal
  L3_2 = "ShareArchiveInfoFrameMapDescEdit"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Clear
  L2_2(L3_2)
  L2_2 = string_trim
  L3_2 = L0_2.memo
  L2_2 = L2_2(L3_2)
  if L2_2 == "" then
    L2_2 = getglobal
    L3_2 = "ShareArchiveInfoFrameMapDescGuide"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Show
    L2_2(L3_2)
  else
    L2_2 = getglobal
    L3_2 = "ShareArchiveInfoFrameMapDescGuide"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Hide
    L2_2(L3_2)
    L2_2 = getglobal
    L3_2 = "ShareArchiveInfoFrameMapDescEdit"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.SetText
    L4_2 = L0_2.memo
    L2_2(L3_2, L4_2)
  end
  L2_2 = tostring
  L3_2 = L0_2.worldid
  L2_2 = L2_2(L3_2)
  L3_2 = getkv
  L4_2 = L2_2
  L5_2 = "sharemap_option"
  L3_2 = L3_2(L4_2, L5_2)
  L4_2 = nil
  if L3_2 then
    L5_2 = JSON
    L6_2 = L5_2
    L5_2 = L5_2.decode
    L7_2 = L3_2
    L5_2 = L5_2(L6_2, L7_2)
    L4_2 = L5_2
  end
  L5_2 = getglobal
  L6_2 = "ShareArchiveInfoFrameNoContributeBtnChecked"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Show
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "ShareArchiveInfoFrameContributeActivityBtnChecked"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Hide
  L5_2(L6_2)
  L5_2 = FetchActivityInfo
  L5_2()
  L5_2 = mapservice
  L5_2 = L5_2.curActivityId
  if L5_2 ~= nil then
    L5_2 = getglobal
    L6_2 = "ShareArchiveInfoFrameContributeActivityBtn"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Show
    L5_2(L6_2)
    L5_2 = getglobal
    L6_2 = "ShareArchiveInfoFrameContributeActivityBtnName"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = mapservice
    L7_2 = L7_2.curActivityName
    L5_2(L6_2, L7_2)
    if L4_2 then
      L5_2 = L4_2.activityid
      if 0 < L5_2 then
        L5_2 = getglobal
        L6_2 = "ShareArchiveInfoFrameNoContributeBtnChecked"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.Hide
        L5_2(L6_2)
        L5_2 = getglobal
        L6_2 = "ShareArchiveInfoFrameContributeActivityBtnChecked"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.Show
        L5_2(L6_2)
      end
    end
  else
    L5_2 = getglobal
    L6_2 = "ShareArchiveInfoFrameContributeActivityBtn"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.Hide
    L5_2(L6_2)
  end
  L5_2 = getglobal
  L6_2 = "ShareArchiveInfoFrameNoContributeBtn"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Hide
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "ShareArchiveInfoFrameContributeActivityBtn"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Hide
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "ShareArchiveInfoFrameAgreementContent"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.SetText
  L7_2 = GetS
  L8_2 = 4075
  L7_2 = L7_2(L8_2)
  L8_2 = 83
  L9_2 = 95
  L10_2 = 97
  L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  L5_2 = ShareArchiveInfoFrameCanShare
  L5_2 = L5_2()
  if L5_2 then
    L6_2 = 3
    if L4_2 then
      L7_2 = L4_2.open
      if L7_2 then
        L6_2 = L4_2.open
      end
    end
    if L6_2 == 1 then
      L7_2 = SetShareArchivePrivacy
      L8_2 = "ShareArchiveInfoFrameContributeBtn"
      L7_2(L8_2)
    elseif L6_2 == 2 then
      L7_2 = SetShareArchivePrivacy
      L8_2 = "ShareArchiveInfoFrameOnlyUploadBtn"
      L7_2(L8_2)
      L7_2 = getglobal
      L8_2 = "ShareArchiveInfoFrameSelfTickIcon"
      L7_2 = L7_2(L8_2)
      L8_2 = L7_2
      L7_2 = L7_2.Show
      L7_2(L8_2)
    elseif L6_2 == 3 then
      L7_2 = SetShareArchivePrivacy
      L8_2 = "ShareArchiveInfoFrameOnlyUploadBtn"
      L7_2(L8_2)
      L7_2 = getglobal
      L8_2 = "ShareArchiveInfoFrameSelfTickIcon"
      L7_2 = L7_2(L8_2)
      L8_2 = L7_2
      L7_2 = L7_2.Hide
      L7_2(L8_2)
    end
  else
    L6_2 = SetShareArchivePrivacy
    L7_2 = "ShareArchiveInfoFrameOnlyUploadBtn"
    L6_2(L7_2)
    L6_2 = getglobal
    L7_2 = "ShareArchiveInfoFrameSelfTickIcon"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Show
    L6_2(L7_2)
  end
  L6_2 = L0_2.worldtype
  if L6_2 ~= 9 then
    L6_2 = getglobal
    L7_2 = "ShareArchiveInfoFrameAllowRecord"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Show
    L6_2(L7_2)
    L6_2 = getglobal
    L7_2 = "ShareArchiveInfoFrameAllowRecordTickIcon"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Hide
    L6_2(L7_2)
    L6_2 = getglobal
    L7_2 = "ShareArchiveInfoFrameTypeFrameBtn8"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Hide
    L6_2(L7_2)
    L6_2 = 1
    L7_2 = 7
    L8_2 = 1
    for L9_2 = L6_2, L7_2, L8_2 do
      L10_2 = getglobal
      L11_2 = "ShareArchiveInfoFrameTypeFrameBtn"
      L12_2 = L9_2
      L11_2 = L11_2 .. L12_2
      L10_2 = L10_2(L11_2)
      L11_2 = L10_2
      L10_2 = L10_2.Show
      L10_2(L11_2)
    end
  else
    L6_2 = getglobal
    L7_2 = "ShareArchiveInfoFrameTypeFrameBtn8"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Show
    L6_2(L7_2)
    L6_2 = getglobal
    L7_2 = "ShareArchiveInfoFrameAllowRecord"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Hide
    L6_2(L7_2)
    L6_2 = 1
    L7_2 = 7
    L8_2 = 1
    for L9_2 = L6_2, L7_2, L8_2 do
      L10_2 = getglobal
      L11_2 = "ShareArchiveInfoFrameTypeFrameBtn"
      L12_2 = L9_2
      L11_2 = L11_2 .. L12_2
      L10_2 = L10_2(L11_2)
      L11_2 = L10_2
      L10_2 = L10_2.Hide
      L10_2(L11_2)
    end
  end
end

ShareArchiveInfoFrame_OnShow = L35_1

function L35_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L2_2 = false
  L3_2 = check_apiid_ver_conditions
  L4_2 = ns_version
  L4_2 = L4_2.upload_limit
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = 0
    L4_2 = ns_version
    L4_2 = L4_2.upload_limit
    L4_2 = L4_2.acc_create_day
    L5_2 = tonumber
    L6_2 = L4_2
    L5_2 = L5_2(L6_2)
    L5_2 = L5_2 * 60
    L5_2 = L5_2 * 60
    L5_2 = L5_2 * 24
    L6_2 = CSMgr
    L7_2 = L6_2
    L6_2 = L6_2.getAccountCreateTime
    L6_2 = L6_2(L7_2)
    L7_2 = AccountManager
    L8_2 = L7_2
    L7_2 = L7_2.getSvrTime
    L7_2 = L7_2(L8_2)
    L7_2 = L7_2 - L6_2
    if L5_2 <= L7_2 then
      L3_2 = L3_2 + 1
    elseif A0_2 then
      if not A1_2 then
        L8_2 = ShowGameTips
        L9_2 = GetS
        L10_2 = 343
        L9_2 = L9_2(L10_2)
        L10_2 = 3
        L8_2(L9_2, L10_2)
      else
        L8_2 = ShowGameTips
        L9_2 = A1_2
        L10_2 = 3
        L8_2(L9_2, L10_2)
      end
      return L2_2
    end
    L8_2 = ns_version
    L8_2 = L8_2.upload_limit
    L8_2 = L8_2.tree_level
    L9_2 = HomeChestMgr
    L9_2 = L9_2.getSelfChestTreeLevel
    L9_2 = L9_2()
    L10_2 = tonumber
    L11_2 = L9_2
    L10_2 = L10_2(L11_2)
    L11_2 = tonumber
    L12_2 = L8_2
    L11_2 = L11_2(L12_2)
    if L10_2 >= L11_2 then
      L3_2 = L3_2 + 1
    elseif A0_2 then
      if not A1_2 then
        L10_2 = ShowGameTips
        L11_2 = GetS
        L12_2 = 342
        L11_2 = L11_2(L12_2)
        L12_2 = 3
        L10_2(L11_2, L12_2)
      else
        L10_2 = ShowGameTips
        L11_2 = A1_2
        L12_2 = 3
        L10_2(L11_2, L12_2)
      end
    end
    if L3_2 == 2 then
      L2_2 = true
    end
  end
  return L2_2
end

ShareArchiveInfoFrameCanShare = L35_1

function L35_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameNoContributeBtnChecked"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameContributeActivityBtnChecked"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

ShareArchiveInfoFrameNoContributeBtn_OnClick = L35_1

function L35_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameNoContributeBtnChecked"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameContributeActivityBtnChecked"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
end

ShareArchiveInfoFrameContributeActivityBtn_OnClick = L35_1

function L35_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "AgreementFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
end

ShareArchiveInfoFrameAgreementContent_OnClick = L35_1

function L35_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameAgreementTickIcon"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ShareArchiveInfoFrameAgreementTickIcon"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  else
    L0_2 = getglobal
    L1_2 = "ShareArchiveInfoFrameAgreementTickIcon"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  end
end

ShareArchiveInfoFrameAgreementTick_OnClick = L35_1

function L35_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameAllowRecordTickIcon"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ShareArchiveInfoFrameAllowRecordTickIcon"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  else
    L0_2 = getglobal
    L1_2 = "ShareArchiveInfoFrameAllowRecordTickIcon"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  end
end

ShareArchiveInfoFrameAllowRecordTick_OnClick = L35_1

function L35_1()
  local L0_2, L1_2, L2_2
  L0_2 = AccountSafetyCheck
  L1_2 = L0_2
  L0_2 = L0_2.FunCheck
  L2_2 = AccountSafetyCheck
  L2_2 = L2_2.FunType
  L2_2 = L2_2.DYNAMIC_PUBLISH
  L0_2 = L0_2(L1_2, L2_2)
  if false == L0_2 then
    return
  end
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameAllowShareDynamicTickIcon"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ShareArchiveInfoFrameAllowShareDynamicTickIcon"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  else
    L0_2 = getglobal
    L1_2 = "ShareArchiveInfoFrameAllowShareDynamicTickIcon"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  end
end

ShareArchiveInfoFrameAllowShareDynamicTick_OnClick = L35_1

function L35_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = SetArchiveDealMsg
  L1_2 = true
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetClientUserData
  L2_2 = 0
  L3_2 = 0
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameMapDesc"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Clear
  L0_2(L1_2)
end

ShareArchiveInfoFrame_OnHide = L35_1

function L35_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L1_2 = {}
  L2_2 = "ShareArchiveInfoFrameContributeBtn"
  L3_2 = "ShareArchiveInfoFrameOnlyUploadBtn"
  L1_2[1] = L2_2
  L1_2[2] = L3_2
  L2_2 = 1
  L3_2 = #L1_2
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = getglobal
    L7_2 = L1_2[L5_2]
    L8_2 = "Checked"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = getglobal
    L8_2 = L1_2[L5_2]
    L9_2 = "Name"
    L8_2 = L8_2 .. L9_2
    L7_2 = L7_2(L8_2)
    L9_2 = L7_2
    L8_2 = L7_2.SetTextColor
    L10_2 = 55
    L11_2 = 54
    L12_2 = 49
    L8_2(L9_2, L10_2, L11_2, L12_2)
    L9_2 = L6_2
    L8_2 = L6_2.Hide
    L8_2(L9_2)
  end
  L2_2 = getglobal
  L3_2 = A0_2
  L4_2 = "Checked"
  L3_2 = L3_2 .. L4_2
  L2_2 = L2_2(L3_2)
  L3_2 = getglobal
  L4_2 = A0_2
  L5_2 = "Name"
  L4_2 = L4_2 .. L5_2
  L3_2 = L3_2(L4_2)
  L5_2 = L2_2
  L4_2 = L2_2.Show
  L4_2(L5_2)
  L5_2 = L3_2
  L4_2 = L3_2.SetTextColor
  L6_2 = 55
  L7_2 = 54
  L8_2 = 49
  L4_2(L5_2, L6_2, L7_2, L8_2)
  if A0_2 == "ShareArchiveInfoFrameOnlyUploadBtn" then
    L4_2 = getglobal
    L5_2 = "ShareArchiveInfoFrameSelfTick"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Hide
    L4_2(L5_2)
    L4_2 = getglobal
    L5_2 = "ShareArchiveInfoFrameShareBtnName"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = GetS
    L7_2 = 25803
    L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L6_2(L7_2)
    L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
    L4_2 = getglobal
    L5_2 = "ShareArchiveInfoFrameOnlyUploadDesc"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = GetS
    L7_2 = 25809
    L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L6_2(L7_2)
    L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
  else
    L4_2 = getglobal
    L5_2 = "ShareArchiveInfoFrameSelfTick"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Hide
    L4_2(L5_2)
    L4_2 = getglobal
    L5_2 = "ShareArchiveInfoFrameShareBtnName"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = GetS
    L7_2 = 25802
    L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L6_2(L7_2)
    L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
    L4_2 = getglobal
    L5_2 = "ShareArchiveInfoFrameOnlyUploadDesc"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = GetS
    L7_2 = 25808
    L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L6_2(L7_2)
    L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
  end
end

SetShareArchivePrivacy = L35_1

function L35_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = ReplaceFilterString
  L1_2 = getglobal
  L2_2 = "ShareArchiveInfoFrameMapNameEdit"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetText
  L1_2, L2_2, L3_2 = L1_2(L2_2)
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  L1_2 = getglobal
  L2_2 = "ShareArchiveInfoFrameMapNameEdit"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
end

ShareArchiveInfoFrameMapNameEdit_OnFocusLost = L35_1

function L35_1()
  local L0_2, L1_2, L2_2
  L0_2 = UIFrameMgr
  L1_2 = L0_2
  L0_2 = L0_2.setCurEditBox
  L2_2 = nil
  L0_2(L1_2, L2_2)
end

ShareArchiveInfoFrameMapNameEdit_OnEnterPressed = L35_1

function L35_1()
  local L0_2, L1_2
  L0_2 = SetCurEditBox
  L1_2 = "ShareArchiveInfoFrameMapDescEdit"
  L0_2(L1_2)
end

ShareArchiveInfoFrameMapNameEdit_OnTabPressed = L35_1

function L35_1()
  local L0_2, L1_2, L2_2
  L0_2 = FunctionLimitCtrl
  L1_2 = L0_2
  L0_2 = L0_2.IsNormalBtnClick
  L2_2 = FunctionType
  L2_2 = L2_2.RSET_MAPNAME
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L0_2 = this
    L1_2 = L0_2
    L0_2 = L0_2.enableEdit
    L2_2 = true
    L0_2(L1_2, L2_2)
  else
    L0_2 = this
    L1_2 = L0_2
    L0_2 = L0_2.enableEdit
    L2_2 = false
    L0_2(L1_2, L2_2)
    return
  end
end

ShareArchiveInfoFrameMapNameEdit_OnClick = L35_1

function L35_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = print
  L1_2 = "ShareArchiveInfoFrameMapDescEdit_OnFocusLost(): "
  L0_2(L1_2)
  L0_2 = ReplaceFilterString
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetText
  L1_2, L2_2, L3_2 = L1_2(L2_2)
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  L1_2 = print
  L2_2 = "ShareArchiveInfoFrameMapDescEdit_OnFocusLost(): text = "
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
  if L0_2 == "" then
  else
    L1_2 = getglobal
    L2_2 = "ShareArchiveInfoFrameMapDescEdit"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetText
    L3_2 = L0_2
    L1_2(L2_2, L3_2)
  end
end

ShareArchiveInfoFrameMapDescEdit_OnFocusLost = L35_1

function L35_1()
  local L0_2, L1_2, L2_2
  L0_2 = UIFrameMgr
  L1_2 = L0_2
  L0_2 = L0_2.setCurEditBox
  L2_2 = nil
  L0_2(L1_2, L2_2)
end

ShareArchiveInfoFrameMapDescEdit_OnEnterPressed = L35_1

function L35_1()
  local L0_2, L1_2
  L0_2 = SetCurEditBox
  L1_2 = "ShareArchiveInfoFrameMapNameEdit"
  L0_2(L1_2)
end

ShareArchiveInfoFrameMapDescEdit_OnTabPressed = L35_1

function L35_1()
  local L0_2, L1_2, L2_2
  L0_2 = FunctionLimitCtrl
  L1_2 = L0_2
  L0_2 = L0_2.IsNormalBtnClick
  L2_2 = FunctionType
  L2_2 = L2_2.RSET_MAPNAME
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L0_2 = this
    L1_2 = L0_2
    L0_2 = L0_2.enableEdit
    L2_2 = true
    L0_2(L1_2, L2_2)
    L0_2 = getglobal
    L1_2 = "ShareArchiveInfoFrameMapDescGuide"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  else
    L0_2 = this
    L1_2 = L0_2
    L0_2 = L0_2.enableEdit
    L2_2 = false
    L0_2(L1_2, L2_2)
    return
  end
end

ShareArchiveInfoFrameMapDescEdit_OnFocusGained = L35_1

function L35_1()
  local L0_2, L1_2, L2_2
  L0_2 = ShareArchiveInfoFrameCanShare
  L1_2 = true
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = SetShareArchivePrivacy
    L1_2 = this
    L2_2 = L1_2
    L1_2 = L1_2.GetName
    L1_2, L2_2 = L1_2(L2_2)
    L0_2(L1_2, L2_2)
  end
end

ShareArchiveInfoFrameContributeBtn_OnClick = L35_1

function L35_1()
  local L0_2, L1_2, L2_2
  L0_2 = SetShareArchivePrivacy
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetName
  L1_2, L2_2 = L1_2(L2_2)
  L0_2(L1_2, L2_2)
end

ShareArchiveInfoFrameOnlyUploadBtn_OnClick = L35_1

function L35_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = ShareArchiveInfoFrameCanShare
  L1_2 = true
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "ShareArchiveInfoFrameSelfTickIcon"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.IsShown
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "ShareArchiveInfoFrameSelfTickIcon"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "ShareArchiveInfoFrameOnlyUploadDesc"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.SetText
      L2_2 = GetS
      L3_2 = 1283
      L2_2, L3_2 = L2_2(L3_2)
      L0_2(L1_2, L2_2, L3_2)
    else
      L0_2 = getglobal
      L1_2 = "ShareArchiveInfoFrameSelfTickIcon"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "ShareArchiveInfoFrameOnlyUploadDesc"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.SetText
      L2_2 = GetS
      L3_2 = 1284
      L2_2, L3_2 = L2_2(L3_2)
      L0_2(L1_2, L2_2, L3_2)
    end
  end
end

ShareArchiveInfoFrameSelfTick_OnClick = L35_1

function L35_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  ShareArchiveType = A0_2
  L1_2 = ShareArchiveType
  if L1_2 == 9 then
    L1_2 = getglobal
    L2_2 = "ShareArchiveInfoFrameTypeFrameBtn8"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "ShareArchiveInfoFrameTypeFrameBtn8Check"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "ShareArchiveInfoFrameTypeFrameBtn8Icon"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "ShareArchiveInfoFrameTypeFrameBtn8IconCheck"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  else
    L1_2 = getglobal
    L2_2 = "ShareArchiveInfoFrameTypeFrameBtn8"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = 1
    L2_2 = 7
    L3_2 = 1
    for L4_2 = L1_2, L2_2, L3_2 do
      L5_2 = getglobal
      L6_2 = "ShareArchiveInfoFrameTypeFrameBtn"
      L7_2 = L4_2
      L8_2 = "Check"
      L6_2 = L6_2 .. L7_2 .. L8_2
      L5_2 = L5_2(L6_2)
      L6_2 = getglobal
      L7_2 = "ShareArchiveInfoFrameTypeFrameBtn"
      L8_2 = L4_2
      L9_2 = "Icon"
      L7_2 = L7_2 .. L8_2 .. L9_2
      L6_2 = L6_2(L7_2)
      L7_2 = getglobal
      L8_2 = "ShareArchiveInfoFrameTypeFrameBtn"
      L9_2 = L4_2
      L10_2 = "IconCheck"
      L8_2 = L8_2 .. L9_2 .. L10_2
      L7_2 = L7_2(L8_2)
      L8_2 = getglobal
      L9_2 = "ShareArchiveInfoFrameTypeFrameBtn"
      L10_2 = L4_2
      L9_2 = L9_2 .. L10_2
      L8_2 = L8_2(L9_2)
      L9_2 = L8_2
      L8_2 = L8_2.GetClientID
      L8_2 = L8_2(L9_2)
      if A0_2 == L8_2 then
        L10_2 = L5_2
        L9_2 = L5_2.Show
        L9_2(L10_2)
        L10_2 = L7_2
        L9_2 = L7_2.Show
        L9_2(L10_2)
        L10_2 = L6_2
        L9_2 = L6_2.Hide
        L9_2(L10_2)
      else
        L10_2 = L5_2
        L9_2 = L5_2.Hide
        L9_2(L10_2)
        L10_2 = L7_2
        L9_2 = L7_2.Hide
        L9_2(L10_2)
        L10_2 = L6_2
        L9_2 = L6_2.Show
        L9_2(L10_2)
      end
    end
  end
end

SetShareArchiveTypeState = L35_1

function L35_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L1_2 = GetOptionalLabels2Owtype
  L2_2 = A0_2
  L1_2 = L1_2(L2_2)
  L2_2 = 1
  L3_2 = 7
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = getglobal
    L7_2 = "ShareArchiveInfoFrameTypeFrameBtn"
    L8_2 = L5_2
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Disable
    L8_2 = true
    L6_2(L7_2, L8_2)
  end
  L2_2 = ipairs
  L3_2 = L1_2
  L2_2, L3_2, L4_2 = L2_2(L3_2)
  for L5_2, L6_2 in L2_2, L3_2, L4_2 do
    L7_2 = getglobal
    L8_2 = "ShareArchiveInfoFrameTypeFrameBtn"
    L9_2 = L6_2 - 1
    L8_2 = L8_2 .. L9_2
    L7_2 = L7_2(L8_2)
    L8_2 = L7_2
    L7_2 = L7_2.Enable
    L9_2 = true
    L7_2(L8_2, L9_2)
  end
end

ShareArchiveLabelInit = L35_1

function L35_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = CanUseNet
  L0_2 = L0_2()
  if not L0_2 then
    return
  end
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrameAgreementTickIcon"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 4523
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = getglobal
  L2_2 = "ShareArchiveInfoFrameMapNameEdit"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetText
  L1_2 = L1_2(L2_2)
  if L1_2 == "" then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 181
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = getglobal
  L2_2 = "MessageBoxFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = "ShareArchiveInfoFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetClientUserData
  L4_2 = 0
  L2_2 = L2_2(L3_2, L4_2)
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.getMyWorldList
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.getNumWorld
  L3_2 = L3_2(L4_2)
  if L2_2 > L3_2 then
    return
  end
  L3_2 = GetClientInfo
  L3_2 = L3_2()
  L4_2 = L3_2
  L3_2 = L3_2.getNetworkState
  L3_2 = L3_2(L4_2)
  if L3_2 == 0 then
    L4_2 = ShowGameTips
    L5_2 = GetS
    L6_2 = 18
    L5_2 = L5_2(L6_2)
    L6_2 = 3
    L4_2(L5_2, L6_2)
  elseif L3_2 == 2 then
    if 0 <= L2_2 then
      L4_2 = MessageBox
      L5_2 = 2
      L6_2 = GetS
      L7_2 = 21
      L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2)
      L4_2(L5_2, L6_2, L7_2, L8_2, L9_2)
      L4_2 = isEnableNewLobby
      L4_2 = L4_2()
      if L4_2 then
        L5_2 = L1_2
        L4_2 = L1_2.SetClientUserData
        L6_2 = 0
        L7_2 = L2_2
        L4_2(L5_2, L6_2, L7_2)
      end
      L5_2 = L1_2
      L4_2 = L1_2.SetClientString
      L6_2 = "\231\189\145\231\187\156\230\143\144\231\164\186"
      L4_2(L5_2, L6_2)
    end
  else
    L4_2 = false
    IsNeedReset = L4_2
    L4_2 = 1
    L5_2 = getglobal
    L6_2 = "ShareArchiveInfoFrameOnlyUploadBtnChecked"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.IsShown
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L4_2 = 2
    end
    
    function L5_2()
      local L0_3, L1_3
      L0_3 = getglobal
      L1_3 = "ShareArchiveInfoFrame"
      L0_3 = L0_3(L1_3)
      L1_3 = L0_3
      L0_3 = L0_3.IsShown
      L0_3 = L0_3(L1_3)
      if L0_3 then
        L0_3 = ShareArchiveInfoFrameShareBtn_OnClick
        L0_3()
      end
    end
    
    if L4_2 ~= 2 then
      L6_2 = AccountSafetyCheck
      L7_2 = L6_2
      L6_2 = L6_2.FunCheck
      L8_2 = AccountSafetyCheck
      L8_2 = L8_2.FunType
      L8_2 = L8_2.MAP_SHARE
      L9_2 = L5_2
      L6_2 = L6_2(L7_2, L8_2, L9_2)
      if false == L6_2 then
        L6_2 = IsOverseasVer
        L6_2 = L6_2()
        if not L6_2 then
          L6_2 = isAbroadEvn
          L6_2 = L6_2()
          if not L6_2 then
            goto lbl_122
          end
        end
        L6_2 = ShowGameTips
        L7_2 = "Share Map error at account safe check"
        L8_2 = 3
        L6_2(L7_2, L8_2)
        ::lbl_122::
        return
      end
    end
    L6_2 = MessageBox
    L7_2 = 28
    L8_2 = GetS
    L9_2 = 3639
    L8_2 = L8_2(L9_2)
    
    function L9_2(A0_3)
      local L1_3, L2_3, L3_3, L4_3, L5_3, L6_3
      if A0_3 == "left" then
        L1_3 = isEnableNewLobby
        L1_3 = L1_3()
        if L1_3 then
          L1_3 = GetInst
          L2_3 = "lobbyDataManager"
          L1_3 = L1_3(L2_3)
          L2_3 = L1_3
          L1_3 = L1_3.GetCurSelectedArchiveData
          L1_3 = L1_3(L2_3)
          L2_3 = ShareMap
          L3_3 = L1_3
          L4_3 = getglobal
          L5_3 = "ShareArchiveInfoFrame"
          L4_3 = L4_3(L5_3)
          L5_3 = L4_3
          L4_3 = L4_3.GetClientUserData
          L6_3 = 0
          L4_3, L5_3, L6_3 = L4_3(L5_3, L6_3)
          L2_3(L3_3, L4_3, L5_3, L6_3)
        else
          L1_3 = ShareMap
          L2_3 = archiveIndex
          L3_3 = getglobal
          L4_3 = "ShareArchiveInfoFrame"
          L3_3 = L3_3(L4_3)
          L4_3 = L3_3
          L3_3 = L3_3.GetClientUserData
          L5_3 = 0
          L3_3, L4_3, L5_3, L6_3 = L3_3(L4_3, L5_3)
          L1_3(L2_3, L3_3, L4_3, L5_3, L6_3)
        end
      elseif A0_3 == "right" then
      end
    end
    
    L6_2(L7_2, L8_2, L9_2)
  end
end

ShareArchiveInfoFrameShareBtn_OnClick = L35_1

function L35_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2
  L3_2 = isEnableNewLobby
  L3_2 = L3_2()
  if L3_2 then
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.findWorldDesc
    L5_2 = A0_2
    L3_2 = L3_2(L4_2, L5_2)
    L2_2 = L3_2
  else
    L3_2 = GetOneArchiveData
    L4_2 = A0_2
    L3_2 = L3_2(L4_2)
    L4_2 = AccountManager
    L5_2 = L4_2
    L4_2 = L4_2.getMyWorldList
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.getWorldDesc
    L6_2 = L3_2.index
    L6_2 = L6_2 - 1
    L4_2 = L4_2(L5_2, L6_2)
    L2_2 = L4_2
  end
  L3_2 = getglobal
  L4_2 = "ShareArchiveInfoFrameMapNameEdit"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.GetText
  L3_2 = L3_2(L4_2)
  L4_2 = getglobal
  L5_2 = "ShareArchiveInfoFrameMapDescEdit"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.GetText
  L4_2 = L4_2(L5_2)
  L5_2 = L2_2.fromowid
  if not L5_2 or L5_2 == 0 then
    L5_2 = L2_2.worldid
  end
  L6_2 = BreakLawMapControl
  L7_2 = L6_2
  L6_2 = L6_2.VerifyMapID
  L8_2 = L5_2
  L6_2 = L6_2(L7_2, L8_2)
  if L6_2 == 1 then
    L7_2 = ShowGameTips
    L8_2 = GetS
    L9_2 = 10564
    L8_2 = L8_2(L9_2)
    L9_2 = 3
    L7_2(L8_2, L9_2)
    return
  elseif L6_2 == 2 then
    L7_2 = ShowGameTips
    L8_2 = GetS
    L9_2 = 3634
    L8_2 = L8_2(L9_2)
    L9_2 = 3
    L7_2(L8_2, L9_2)
    return
  end
  L7_2 = CheckFilterString
  L8_2 = L3_2
  L9_2 = " "
  L10_2 = L4_2
  L8_2 = L8_2 .. L9_2 .. L10_2
  L9_2 = false
  L7_2 = L7_2(L8_2, L9_2)
  if not L7_2 then
    L7_2 = FilterMgr
    L7_2 = L7_2.GetFilterScore
    L8_2 = L3_2
    L7_2 = L7_2(L8_2)
    if not L7_2 then
      L7_2 = FilterMgr
      L7_2 = L7_2.GetFilterScore
      L8_2 = L4_2
      L7_2 = L7_2(L8_2)
      if not L7_2 then
        goto lbl_89
      end
    end
  end
  L7_2 = ShowGameTips
  L8_2 = GetS
  L9_2 = 10546
  L8_2 = L8_2(L9_2)
  L9_2 = 3
  L7_2(L8_2, L9_2)
  do return end
  ::lbl_89::
  L7_2 = ModMgr
  if L7_2 then
    L7_2 = ShareArchiveType
    if L7_2 ~= 9 then
      L7_2 = ModMgr
      L8_2 = L7_2
      L7_2 = L7_2.GetTxtDescInModsOfMapAndSave
      L9_2 = L5_2
      L10_2 = true
      L11_2 = L2_2._specialType
      L7_2(L8_2, L9_2, L10_2, L11_2)
    end
  end
  L7_2 = 1
  L8_2 = getglobal
  L9_2 = "ShareArchiveInfoFrameOnlyUploadBtnChecked"
  L8_2 = L8_2(L9_2)
  L9_2 = L8_2
  L8_2 = L8_2.IsShown
  L8_2 = L8_2(L9_2)
  if L8_2 then
    L7_2 = 2
  end
  L8_2 = -1
  L9_2 = mapservice
  L9_2 = L9_2.curActivityId
  if L9_2 ~= nil then
    L9_2 = getglobal
    L10_2 = "ShareArchiveInfoFrameContributeActivityBtnChecked"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.IsShown
    L9_2 = L9_2(L10_2)
    if L9_2 then
      L9_2 = mapservice
      L8_2 = L9_2.curActivityId
    end
  end
  L9_2 = 0
  L10_2 = getglobal
  L11_2 = "ShareArchiveInfoFrameAllowRecordTickIcon"
  L10_2 = L10_2(L11_2)
  L11_2 = L10_2
  L10_2 = L10_2.IsShown
  L10_2 = L10_2(L11_2)
  if L10_2 then
    L9_2 = 1
  end
  L10_2 = curShareMapInfo
  L10_2 = L10_2.multilangname
  L11_2 = curShareMapInfo
  L11_2 = L11_2.multilangdesc
  L12_2 = print
  L13_2 = "ShareMap:clientId="
  L14_2 = A0_2
  L12_2(L13_2, L14_2)
  L12_2 = print
  L13_2 = "ShareMap:multilangname="
  L14_2 = L10_2
  L12_2(L13_2, L14_2)
  L12_2 = print
  L13_2 = "ShareMap:multilangdesc="
  L14_2 = L11_2
  L12_2(L13_2, L14_2)
  L12_2 = UploadMap
  L13_2 = L2_2.worldid
  L14_2 = L7_2
  L15_2 = ShareArchiveType
  L16_2 = L3_2
  L17_2 = L4_2
  L18_2 = L8_2
  L19_2 = L9_2
  L20_2 = L10_2
  L21_2 = L11_2
  L12_2 = L12_2(L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2)
  if L12_2 then
    L12_2 = false
    IsNeedReset = L12_2
    ShareingMapIndex = A0_2
    L12_2 = ShareArchiveType
    if L12_2 == 9 then
      L12_2 = statisticsGameEvent
      L13_2 = 40003
      L14_2 = "%lld"
      L15_2 = L2_2.worldid
      L12_2(L13_2, L14_2, L15_2)
    end
    L12_2 = -1
    L13_2 = L2_2.translate_supportlang
    L14_2 = math
    L14_2 = L14_2.pow
    L15_2 = 2
    L16_2 = get_game_lang
    L16_2, L17_2, L18_2, L19_2, L20_2, L21_2 = L16_2()
    L14_2 = L14_2(L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2)
    if L13_2 > L14_2 then
      L12_2 = L2_2.translate_supportlang
    end
    L13_2 = AccountManager
    L14_2 = L13_2
    L13_2 = L13_2.findWorldDesc
    L15_2 = L2_2.worldid
    L13_2 = L13_2(L14_2, L15_2)
    if L13_2 then
      L13_2 = getglobal
      L14_2 = "ShareArchiveInfoFrame"
      L13_2 = L13_2(L14_2)
      L14_2 = L13_2
      L13_2 = L13_2.GetClientUserData
      L15_2 = 1
      L13_2 = L13_2(L14_2, L15_2)
      if L13_2 == 1 then
        L13_2 = statisticsGameEvent
        L14_2 = 61500
        L15_2 = "%s"
        L16_2 = tostring
        L17_2 = L12_2
        L16_2 = L16_2(L17_2)
        L17_2 = "%s"
        L18_2 = tostring
        L19_2 = L2_2.worldid
        L18_2, L19_2, L20_2, L21_2 = L18_2(L19_2)
        L13_2(L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2)
      else
        L13_2 = getglobal
        L14_2 = "ShareArchiveInfoFrame"
        L13_2 = L13_2(L14_2)
        L14_2 = L13_2
        L13_2 = L13_2.GetClientUserData
        L15_2 = 1
        L13_2 = L13_2(L14_2, L15_2)
        if L13_2 == 2 then
          L13_2 = statisticsGameEvent
          L14_2 = 61501
          L15_2 = "%s"
          L16_2 = tostring
          L17_2 = L12_2
          L16_2 = L16_2(L17_2)
          L17_2 = "%s"
          L18_2 = tostring
          L19_2 = L2_2.worldid
          L18_2, L19_2, L20_2, L21_2 = L18_2(L19_2)
          L13_2(L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2)
        end
      end
    end
    L13_2 = tostring
    L14_2 = L2_2.worldid
    L13_2 = L13_2(L14_2)
    L14_2 = JSON
    L15_2 = L14_2
    L14_2 = L14_2.encode
    L16_2 = {}
    L16_2.open = L7_2
    L16_2.activityid = L8_2
    L14_2 = L14_2(L15_2, L16_2)
    L15_2 = setkv
    L16_2 = L13_2
    L17_2 = L14_2
    L18_2 = "sharemap_option"
    L15_2(L16_2, L17_2, L18_2)
  end
  L12_2 = getglobal
  L13_2 = "ShareArchiveInfoFrame"
  L12_2 = L12_2(L13_2)
  L13_2 = L12_2
  L12_2 = L12_2.Hide
  L12_2(L13_2)
end

ShareMap = L35_1

function L35_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "ShareArchiveInfoFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

ShareArchiveInfoFrameCloseBtn_OnClick = L35_1

function L35_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = ns_data
  if L1_2 then
    L1_2 = ns_data
    L1_2 = L1_2.room_topic
    if L1_2 then
      L1_2 = ns_data
      L1_2 = L1_2.room_topic
      L1_2 = L1_2.map_details
      if L1_2 then
        L1_2 = ns_data
        L1_2 = L1_2.room_topic
        L1_2 = L1_2.map_details
        L2_2 = L1_2.button_open
        if L2_2 == 1 then
          L2_2 = check_apiid_ver_conditions
          L3_2 = L1_2
          L2_2 = L2_2(L3_2)
          if L2_2 then
            L2_2 = L1_2.register_day
            if L2_2 then
              L2_2 = EmailBindingAwardCheckCondition6
              L3_2 = L1_2.register_day
              L2_2 = L2_2(L3_2)
              if L2_2 then
                L2_2 = ShowMiniWorksMapDetail
                L3_2 = A0_2
                L4_2 = nil
                L5_2 = nil
                L6_2 = nil
                L2_2(L3_2, L4_2, L5_2, L6_2)
              else
                L2_2 = GetInst
                L3_2 = "UIManager"
                L2_2 = L2_2(L3_2)
                L3_2 = L2_2
                L2_2 = L2_2.Open
                L4_2 = "MapRoom"
                L5_2 = {}
                L5_2.mapInfo = A0_2
                L2_2(L3_2, L4_2, L5_2)
              end
            else
              L2_2 = ShowMiniWorksMapDetail
              L3_2 = A0_2
              L4_2 = nil
              L5_2 = nil
              L6_2 = nil
              L2_2(L3_2, L4_2, L5_2, L6_2)
            end
          else
            L2_2 = GetInst
            L3_2 = "UIManager"
            L2_2 = L2_2(L3_2)
            L3_2 = L2_2
            L2_2 = L2_2.Open
            L4_2 = "MapRoom"
            L5_2 = {}
            L5_2.mapInfo = A0_2
            L2_2(L3_2, L4_2, L5_2)
          end
        else
          L2_2 = L1_2.button_open
          if L2_2 == 2 then
            L2_2 = ShowMiniWorksMapDetail
            L3_2 = A0_2
            L4_2 = nil
            L5_2 = nil
            L6_2 = nil
            L2_2(L3_2, L4_2, L5_2, L6_2)
          else
            L2_2 = GetInst
            L3_2 = "UIManager"
            L2_2 = L2_2(L3_2)
            L3_2 = L2_2
            L2_2 = L2_2.Open
            L4_2 = "MapRoom"
            L5_2 = {}
            L5_2.mapInfo = A0_2
            L2_2(L3_2, L4_2, L5_2)
          end
        end
    end
  end
  else
    L1_2 = GetInst
    L2_2 = "UIManager"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Open
    L3_2 = "MapRoom"
    L4_2 = {}
    L4_2.mapInfo = A0_2
    L1_2(L2_2, L3_2, L4_2)
  end
end

ShowMapRoomView = L35_1

function L35_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = standReportEvent
  L1_2 = "1003"
  L2_2 = "MINI_GAMEOPEN_GAME_1"
  L3_2 = "SettingButton"
  L4_2 = "click"
  L0_2(L1_2, L2_2, L3_2, L4_2)
  L0_2 = RoomInteractiveData
  L1_2 = L0_2
  L0_2 = L0_2.IsSocialHallRoom
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = standReportEvent
    L1_2 = "1003"
    L2_2 = "SOCIA_HALL_TOP"
    L3_2 = "Close"
    L4_2 = "click"
    L5_2 = {}
    L6_2 = G_GetFromMapid
    L6_2 = L6_2()
    L5_2.cid = L6_2
    L6_2 = EnterSurviveGameInfo
    L6_2 = L6_2.StatisticsData
    L6_2 = L6_2.EnterTime
    L5_2.standby1 = L6_2
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
    L0_2 = GetInst
    L1_2 = "ExitGameMenuInterface"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.ShowExit
    L0_2(L1_2)
  else
    L0_2 = CurWorld
    if L0_2 then
      L0_2 = IsNewbieWorld
      L1_2 = CurWorld
      L2_2 = L1_2
      L1_2 = L1_2.getOWID
      L1_2, L2_2, L3_2, L4_2, L5_2, L6_2 = L1_2(L2_2)
      L0_2 = L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2)
      if L0_2 then
        goto lbl_43
      end
    end
    L0_2 = false
    ::lbl_43::
    if not L0_2 then
      L1_2 = IsRoomOwner
      L1_2 = L1_2()
      if L1_2 then
        L1_2 = MainMenuBtn_OnClick
        L1_2()
    end
    else
      if L0_2 then
        L1_2 = getglobal
        L2_2 = "GuideTargetFrame"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.Hide
        L1_2(L2_2)
      end
      L1_2 = print
      L2_2 = "inMap exitBtn click"
      L1_2(L2_2)
      L1_2 = {}
      L1_2.scene_id = "1003"
      L1_2.card_id = "MINI_GAMEOPEN_GAME_1"
      L1_2.comp_id = "ExitButton"
      L1_2.event_code = "click"
      L2_2 = standReportEvent
      L3_2 = L1_2.scene_id
      L4_2 = L1_2.card_id
      L5_2 = L1_2.comp_id
      L6_2 = L1_2.event_code
      L2_2(L3_2, L4_2, L5_2, L6_2)
      L2_2 = GetInst
      L3_2 = "ReportPathMgr"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.SetJoinOrLeaveCloudServerData
      L4_2 = L1_2
      L2_2(L3_2, L4_2)
      L2_2 = GameSnapshot
      L3_2 = true
      L2_2(L3_2)
      L2_2 = MessageBox
      L3_2 = 70
      L4_2 = GetS
      L5_2 = 55153
      L4_2, L5_2, L6_2 = L4_2(L5_2)
      L2_2(L3_2, L4_2, L5_2, L6_2)
      L2_2 = getglobal
      L3_2 = "MessageBoxFrame"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.SetClientString
      L4_2 = "\229\156\176\229\155\190\233\128\128\229\135\186\230\136\191\233\151\180"
      L2_2(L3_2, L4_2)
      L2_2 = standReportEvent
      L3_2 = "1003"
      L4_2 = "EXIT_POPUP"
      L5_2 = "ExitPopup"
      L6_2 = "view"
      L2_2(L3_2, L4_2, L5_2, L6_2)
    end
  end
end

GongNengFrameExitGNBtn_OnClick = L35_1
L35_1 = nil
L36_1 = 7

function L37_1()
  local L0_2, L1_2
  L0_2 = WorldBackupFrame_CurOwid
  return L0_2
end

G_Lobby_GetWorldBackupFrame_CurOwid = L37_1

function L37_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  WorldBackupFrame_CurOwid = A0_2
  L1_2 = getglobal
  L2_2 = "WorldBackupFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Show
  L1_2(L2_2)
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.setNoviceGuideState
  L3_2 = "guidebackup"
  L4_2 = true
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = UpdateArchiveBackupGuideAll
  L1_2()
end

ShowWorldBackupFrame = L37_1

function L37_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  WorldBackupFrame_CurOwid = A0_2
  L2_2 = WorldBackupMgr
  L3_2 = L2_2
  L2_2 = L2_2.loadWorldBackupInfos
  L4_2 = WorldBackupFrame_CurOwid
  L2_2(L3_2, L4_2)
  L2_2 = 1
  L3_2 = WorldBackupMgr
  L4_2 = L3_2
  L3_2 = L3_2.getWorldBackupInfoNum
  L3_2 = L3_2(L4_2)
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = WorldBackupMgr
    L7_2 = L6_2
    L6_2 = L6_2.getWorldBackupInfo
    L8_2 = L5_2 - 1
    L6_2 = L6_2(L7_2, L8_2)
    L7_2 = L6_2.isOnlineBackup
    if L7_2 then
      L7_2 = WorldBackupMgr
      L8_2 = L7_2
      L7_2 = L7_2.deleteWorldBackup
      L9_2 = L6_2
      L7_2(L8_2, L9_2)
    end
  end
  L2_2 = 3
  WorldBackupMsgBox_Mode = L2_2
  L2_2 = nil
  WorldBackupMsgBox_CurBackupInfo = L2_2
  WorldBackupMsgBox_CurOwid = A0_2
  L2_2 = 0
  L3_2 = WorldBackupMgr
  L4_2 = L3_2
  L3_2 = L3_2.createWorldBackup
  L5_2 = WorldBackupMsgBox_CurOwid
  L6_2 = GetS
  L7_2 = 3732
  L6_2 = L6_2(L7_2)
  L7_2 = true
  L3_2 = L3_2(L4_2, L5_2, L6_2, L7_2)
  if L3_2 then
    L3_2 = ShowGameTips
    L4_2 = GetS
    L5_2 = 4016
    L4_2 = L4_2(L5_2)
    L5_2 = 3
    L3_2(L4_2, L5_2)
    L3_2 = ClientCurGame
    if L3_2 then
      L3_2 = ClientCurGame
      L4_2 = L3_2
      L3_2 = L3_2.isInGame
      L3_2 = L3_2(L4_2)
      if L3_2 then
        L2_2 = 1
      end
    end
  else
    L3_2 = ShowGameTips
    L4_2 = GetS
    L5_2 = 4017
    L4_2 = L4_2(L5_2)
    L5_2 = 3
    L3_2(L4_2, L5_2)
    L3_2 = ClientCurGame
    if L3_2 then
      L3_2 = ClientCurGame
      L4_2 = L3_2
      L3_2 = L3_2.isInGame
      L3_2 = L3_2(L4_2)
      if L3_2 then
        L2_2 = 2
      end
    end
  end
  L3_2 = SingleUpdateOnlineBackup
  L3_2()
  L3_2 = OnlineBackupUpdateWorld
  L4_2 = WorldBackupMsgBox_CurOwid
  L3_2(L4_2)
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.setNoviceGuideState
  L5_2 = "guidebackup"
  L6_2 = true
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = UpdateArchiveBackupGuideAll
  L3_2()
  if A1_2 then
    L3_2 = A1_2
    L4_2 = L2_2
    L3_2(L4_2)
  end
end

OnlineWorldBackup = L37_1

function L37_1()
  local L0_2, L1_2
end

WorldBackupFrame_OnLoad = L37_1

function L37_1()
  local L0_2, L1_2
  L0_2 = GetInst
  L1_2 = "CloudArchiveBackupService"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.StopBackupQueryTimer
  L0_2(L1_2)
end

WorldBackupFrame_OnHide = L37_1

function L37_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = GetInst
  L1_2 = "CloudArchiveBackupService"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetArchiveList
  L0_2 = L0_2(L1_2)
  L1_2 = GetInst
  L2_2 = "CloudArchiveBackupService"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetBackupRoomID
  L1_2 = L1_2(L2_2)
  L2_2 = 0
  L3_2 = 1
  L4_2 = WorldBackupFrame_MaxSlots
  L5_2 = 1
  for L6_2 = L3_2, L4_2, L5_2 do
    L7_2 = getglobal
    L8_2 = "WorldBackupFrameSlot"
    L9_2 = L6_2
    L8_2 = L8_2 .. L9_2
    L7_2 = L7_2(L8_2)
    L8_2 = L0_2[L6_2]
    if L8_2 then
      L8_2 = L0_2[L6_2]
      L2_2 = L2_2 + 1
      L9_2 = L8_2.room_name
      L8_2.name = L9_2
      L9_2 = L8_2.create_time
      L8_2.time = L9_2
      L8_2.clientVer = 0
      L9_2 = L8_2.thumbnail
      L8_2.thumb_path = L9_2
      L8_2.Roomid = L1_2
      L9_2 = UpdateSingleBackupSlot
      L10_2 = L7_2
      L11_2 = L8_2
      L9_2(L10_2, L11_2)
      L10_2 = L7_2
      L9_2 = L7_2.Show
      L9_2(L10_2)
      L9_2 = print
      L10_2 = "UpdateCloudArchiveBackupSlots info.thumbnail"
      L11_2 = L8_2.thumbnail
      L9_2(L10_2, L11_2)
      L9_2 = UpdateCLoudArchiveBackupSlotPic
      L10_2 = L8_2.thumbnail
      
      function L11_2(A0_3)
        local L1_3, L2_3, L3_3, L4_3
        L1_3 = slotui
        L2_3 = L1_3
        L1_3 = L1_3.GetName
        L1_3 = L1_3(L2_3)
        L2_3 = getglobal
        L3_3 = L1_3
        L4_3 = "Pic"
        L3_3 = L3_3 .. L4_3
        L2_3 = L2_3(L3_3)
        L3_3 = L2_3
        L2_3 = L2_3.SetTexture
        L4_3 = A0_3
        L2_3(L3_3, L4_3)
      end
      
      L9_2(L10_2, L11_2)
    else
      L8_2 = UpdateSingleBackupSlot
      L9_2 = L7_2
      L10_2 = nil
      L8_2(L9_2, L10_2)
      L9_2 = L7_2
      L8_2 = L7_2.Hide
      L8_2(L9_2)
    end
  end
  L3_2 = #L0_2
  if L3_2 == 0 then
    L3_2 = getglobal
    L4_2 = "WorldBackupFrameDecorate"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
  else
    L3_2 = getglobal
    L4_2 = "WorldBackupFrameDecorate"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
  end
end

UpdateCloudArchiveBackupSlots = L37_1

function L37_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L2_2 = type
  L3_2 = A0_2
  L2_2 = L2_2(L3_2)
  if L2_2 == "string" then
    L2_2 = string
    L2_2 = L2_2.find
    L3_2 = A0_2
    L4_2 = ".png"
    L2_2 = L2_2(L3_2, L4_2)
    if L2_2 then
      L2_2 = string
      L2_2 = L2_2.find
      L3_2 = A0_2
      L4_2 = "/.png"
      L2_2 = L2_2(L3_2, L4_2)
      if not L2_2 then
        L2_2 = g_download_root
        L3_2 = ns_advert
        L3_2 = L3_2.func
        L3_2 = L3_2.trimUrlFile
        L4_2 = A0_2
        L3_2 = L3_2(L4_2)
        L2_2 = L2_2 .. L3_2
        L3_2 = getFileExt
        L4_2 = L2_2
        L3_2 = L3_2(L4_2)
        if L3_2 == "png" then
          L3_2 = L2_2
          L4_2 = "_"
          L2_2 = L3_2 .. L4_2
        end
        L3_2 = ns_advert
        L3_2 = L3_2.func
        L3_2 = L3_2.trimUrlFile
        L4_2 = A0_2
        L3_2 = L3_2(L4_2)
        L4_2 = DownloadThumbnail
        L5_2 = {}
        L6_2 = A0_2
        L5_2[1] = L6_2
        L6_2 = L2_2
        L7_2 = nil
        L8_2 = nil
        L9_2 = nil
        L10_2 = {}
        
        function L11_2(A0_3, A1_3, A2_3)
          local L3_3, L4_3, L5_3, L6_3
          if A0_3 == 0 then
            L3_3 = updateImageCallback
            if L3_3 then
              L3_3 = updateImageCallback
              L4_3 = A1_3
              L3_3(L4_3)
            end
          else
            L3_3 = updateImageCallback
            L4_3 = "ui/snap_empty.png"
            L3_3(L4_3)
          end
          L3_3 = DebugCloudArchiveLog
          L4_3 = "UpdateCLoudArchiveBackupSlotPic download finish"
          L5_3 = A0_3
          L6_3 = thumbnail_
          L3_3(L4_3, L5_3, L6_3)
        end
        
        L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2)
    end
  end
  else
    L2_2 = A1_2
    L3_2 = "ui/snap_empty.png"
    L2_2(L3_2)
  end
end

UpdateCLoudArchiveBackupSlotPic = L37_1
L37_1 = {}
L38_1 = {}
L39_1 = "uiName"
L40_1 = "WorldBackupFrameOrdinaryBackupBtn"
L38_1[L39_1] = L40_1
L39_1 = "nameID"
L40_1 = 3731
L38_1[L39_1] = L40_1
L39_1 = {}
L40_1 = "uiName"
L41_1 = "WorldBackupFrameOnlineBackupBtn"
L39_1[L40_1] = L41_1
L40_1 = "nameID"
L41_1 = 3732
L39_1[L40_1] = L41_1
L40_1 = {}
L41_1 = "uiName"
L42_1 = "WorldBackupFrameCloudServerBackupBtn"
L40_1[L41_1] = L42_1
L41_1 = "nameID"
L42_1 = 9615
L40_1[L41_1] = L42_1
L37_1[1] = L38_1
L37_1[2] = L39_1
L37_1[3] = L40_1

function L38_1()
  local L0_2, L1_2, L2_2
  L0_2 = Log
  L1_2 = "WorldBackupFrame_OnShow"
  L0_2(L1_2)
  L0_2 = TemplateTabBtn2_SetState
  L1_2 = m_WorldBackupTabBtnInfo
  L2_2 = 1
  L0_2(L1_2, L2_2)
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameOrdinaryBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Checked
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameOnlineBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.DisChecked
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameOnlineBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Enable
  L0_2(L1_2)
  L0_2 = UpdateBackupSlots
  L0_2()
  L0_2 = if_open_rent_server
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "WorldBackupFrameCloudServerBackupBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  else
    L0_2 = getglobal
    L1_2 = "WorldBackupFrameCloudServerBackupBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = IsOverseasVer
  L0_2 = L0_2()
  if not L0_2 then
    L0_2 = isAbroadEvn
    L0_2 = L0_2()
    if not L0_2 then
      goto lbl_59
    end
  end
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameCloudServerBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  goto lbl_64
  ::lbl_59::
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameCloudServerBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  ::lbl_64::
  L0_2 = gIsSingleGame
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "WorldBackupFrameOnlineBackupBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
end

Base_WorldBackupFrame_OnShow = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = Base_WorldBackupFrame_OnShow
  if L0_2 then
    L0_2 = Base_WorldBackupFrame_OnShow
    L0_2()
  end
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameOnlineBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameOrdinaryBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameTitleFrameTitle"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetText
  L2_2 = GetS
  L3_2 = 4000
  L2_2, L3_2 = L2_2(L3_2)
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameNoticeBody"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetText
  L2_2 = GetS
  L3_2 = 4005
  L2_2, L3_2 = L2_2(L3_2)
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = WorldBackupFrame_UpdateAndRefreshBackUpList
  L0_2()
end

WorldBackupFrame_OnShow = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L0_2 = GetInst
  L1_2 = "CloudArchiveService"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetMyCloudArchiveInfo
  L2_2 = G_Lobby_GetWorldBackupFrame_CurOwid
  L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2 = L2_2()
  L0_2 = L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
  if L0_2 then
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameOrdinaryBackupBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameOnlineBackupBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameCloudServerBackupBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameTitleFrameTitle"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetText
    L3_2 = GetS
    L4_2 = 55255
    L3_2, L4_2, L5_2, L6_2, L7_2, L8_2 = L3_2(L4_2)
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameNoticeBody"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetText
    L3_2 = GetS
    L4_2 = 55256
    L3_2, L4_2, L5_2, L6_2, L7_2, L8_2 = L3_2(L4_2)
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
    
    function L1_2(A0_3, A1_3)
      local L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3
      L2_3 = UpdateCloudArchiveBackupSlots
      L2_3()
      L2_3 = GetInst
      L3_3 = "CloudArchiveBackupService"
      L2_3 = L2_3(L3_3)
      L3_3 = L2_3
      L2_3 = L2_3.GetBackupRunnigArchiveList
      L2_3, L3_3, L4_3 = L2_3(L3_3)
      if L2_3 then
        L5_3 = {}
        L6_3 = A1_3.room_id
        L5_3.room_id = L6_3
        L6_3 = L3_3.room_name
        L5_3.room_name = L6_3
        L5_3.query_op = L4_3
        A1_3.query_op = L4_3
        L6_3 = CloudArchiveBackup_LaunchBackupQueryTimer
        L7_3 = L5_3
        L8_3 = A1_3
        L6_3(L7_3, L8_3)
      end
    end
    
    L2_2 = getRoomUinAndRoomID
    L3_2 = L0_2._k_
    L2_2, L3_2 = L2_2(L3_2)
    L4_2 = tostring
    L5_2 = L3_2
    L4_2 = L4_2(L5_2)
    L3_2 = L4_2
    L4_2 = GetInst
    L5_2 = "CloudArchiveBackupService"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.GetBackupNodeList
    L6_2 = {}
    L6_2.room_id = L3_2
    L7_2 = {}
    L7_2.room_id = L3_2
    L8_2 = L1_2
    L4_2(L5_2, L6_2, L7_2, L8_2)
  end
end

WorldBackupFrame_UpdateAndRefreshBackUpList = L38_1

function L38_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "WorldBackupFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

WorldBackupFrameCloseBtn_OnClick = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = getglobal
  L1_2 = "LobbyFrameArchiveFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L0_2 = IsUIFrameShown
    L1_2 = "lobbyMapArchiveList"
    L0_2 = L0_2(L1_2)
    if not L0_2 then
      goto lbl_18
    end
  end
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  ::lbl_18::
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L2_2 = "MapArchiveList"
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "WorldBackupFrameBackupBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
  end
  L0_2 = TemplateTabBtn2_SetState
  L1_2 = m_WorldBackupTabBtnInfo
  L2_2 = 1
  L0_2(L1_2, L2_2)
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameNoticeBody"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.SetText
  L2_2 = GetS
  L3_2 = 4005
  L2_2, L3_2 = L2_2(L3_2)
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = UpdateBackupSlots
  L0_2()
end

WorldBackupFrameOrdinaryBackupBtn_OnClick = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = getglobal
  L1_2 = "LobbyFrameArchiveFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L0_2 = IsUIFrameShown
    L1_2 = "lobbyMapArchiveList"
    L0_2 = L0_2(L1_2)
    if not L0_2 then
      goto lbl_18
    end
  end
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  ::lbl_18::
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L2_2 = "MapArchiveList"
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "WorldBackupFrameBackupBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = GetInst
  L1_2 = "CreationCenterInterface"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L2_2 = L0_2
    L1_2 = L0_2.GetNewCreationCenterIsOpen
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "WorldBackupFrameBackupBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
    end
  end
  if L0_2 then
    L2_2 = L0_2
    L1_2 = L0_2.GetCreationCenter2IsOpen
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "WorldBackupFrameBackupBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
    end
  end
  L1_2 = TemplateTabBtn2_SetState
  L2_2 = m_WorldBackupTabBtnInfo
  L3_2 = 2
  L1_2(L2_2, L3_2)
  L1_2 = getglobal
  L2_2 = "WorldBackupFrameNoticeBody"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = GetS
  L4_2 = 4036
  L3_2, L4_2 = L3_2(L4_2)
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = UpdateOnlineBackupSlots
  L1_2()
end

WorldBackupFrameOnlineBackupBtn_OnClick = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = getglobal
  L1_2 = "LobbyFrameArchiveFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L0_2 = IsUIFrameShown
    L1_2 = "lobbyMapArchiveList"
    L0_2 = L0_2(L1_2)
    if not L0_2 then
      goto lbl_18
    end
  end
  L0_2 = getglobal
  L1_2 = "WorldBackupFrameBackupBtn"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  ::lbl_18::
  L0_2 = GetInst
  L1_2 = "MiniUIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L2_2 = "MapArchiveList"
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "WorldBackupFrameBackupBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = GetInst
  L1_2 = "CreationCenterInterface"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L2_2 = L0_2
    L1_2 = L0_2.GetNewCreationCenterIsOpen
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "WorldBackupFrameBackupBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
    end
  end
  if L0_2 then
    L2_2 = L0_2
    L1_2 = L0_2.GetCreationCenter2IsOpen
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L1_2 = getglobal
      L2_2 = "WorldBackupFrameBackupBtn"
      L1_2 = L1_2(L2_2)
      L2_2 = L1_2
      L1_2 = L1_2.Hide
      L1_2(L2_2)
    end
  end
  L1_2 = TemplateTabBtn2_SetState
  L2_2 = m_WorldBackupTabBtnInfo
  L3_2 = 3
  L1_2(L2_2, L3_2)
  L1_2 = getglobal
  L2_2 = "WorldBackupFrameNoticeBody"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = GetS
  L4_2 = 4036
  L3_2, L4_2 = L3_2(L4_2)
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = UpdateCloudServerBackupSlots
  L1_2()
end

WorldBackupFrameCloudServerBackupBtn_OnClick = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = GetInst
  L1_2 = "CloudArchiveService"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetMyCloudArchiveInfo
  L2_2 = G_Lobby_GetWorldBackupFrame_CurOwid
  L2_2, L3_2 = L2_2()
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  if L0_2 then
    L1_2 = CloudArchiveBackup_Create
    L2_2 = L0_2
    L1_2(L2_2)
  else
    L1_2 = WorldBackupMgr
    L2_2 = L1_2
    L1_2 = L1_2.getWorldOrdinaryBackupInfoNum
    L1_2 = L1_2(L2_2)
    if 3 <= L1_2 then
      L1_2 = ShowGameTips
      L2_2 = GetS
      L3_2 = 9768
      L2_2 = L2_2(L3_2)
      L3_2 = 5
      L1_2(L2_2, L3_2)
      return
    end
    L1_2 = Log
    L2_2 = "ShowBackupConfirm"
    L1_2(L2_2)
    L1_2 = ShowBackupConfirm
    L2_2 = G_Lobby_GetWorldBackupFrame_CurOwid
    L2_2, L3_2 = L2_2()
    L1_2(L2_2, L3_2)
  end
end

WorldBackupFrameBackupBtn_OnClick = L38_1

function L38_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  
  function L1_2(A0_3, A1_3)
    local L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3
    L2_3 = HideNoTransparentLoadLoop
    L2_3()
    L2_3 = A0_3.ret
    L3_3 = ErrorCode
    L3_3 = L3_3.OK
    if L2_3 == L3_3 then
      L2_3 = GetInst
      L3_3 = "CloudArchiveService"
      L2_3 = L2_3(L3_3)
      L3_3 = L2_3
      L2_3 = L2_3.GetArchiveMapInfo
      L4_3 = A1_3.wid
      L2_3 = L2_3(L3_3, L4_3)
      L3_3 = GetInst
      L4_3 = "CloudArchiveBackupService"
      L3_3 = L3_3(L4_3)
      L4_3 = L3_3
      L3_3 = L3_3.ShowDoubleConfirmSize
      L3_3 = L3_3(L4_3)
      L4_3 = 0
      if L2_3 then
        L5_3 = L2_3.size
        L5_3 = L5_3 / 1024
        L4_3 = L5_3 / 1024
      end
      if L3_3 <= L4_3 then
        L5_3 = MessageBox
        L6_3 = 4
        L7_3 = GetS
        L8_3 = 55705
        L7_3, L8_3 = L7_3(L8_3)
        L5_3(L6_3, L7_3, L8_3)
      end
      L5_3 = {}
      L6_3 = A1_3.room_id
      L5_3.room_id = L6_3
      L6_3 = A1_3.room_name
      L5_3.room_name = L6_3
      L5_3.query_op = 0
      A1_3.query_op = 0
      L6_3 = CloudArchiveBackup_LaunchBackupQueryTimer
      L7_3 = L5_3
      L8_3 = A1_3
      L6_3(L7_3, L8_3)
    else
    end
    if A0_3 then
      L2_3 = A0_3.ret
      if L2_3 == 0 then
      else
      end
    end
  end
  
  if A0_2 then
    L2_2 = A0_2.stat
    if L2_2 == 1 then
      L2_2 = ShowGameTips
      L3_2 = GetS
      L4_2 = 9592
      L3_2, L4_2, L5_2, L6_2, L7_2, L8_2 = L3_2(L4_2)
      L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
      return
    end
  end
  
  function L2_2(A0_3)
    local L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3, L9_3
    if A0_3 == "left" then
      L1_3 = getRoomUinAndRoomID
      L2_3 = roomInfo
      L2_3 = L2_3._k_
      L1_3, L2_3 = L1_3(L2_3)
      L3_3 = tostring
      L4_3 = L2_3
      L3_3 = L3_3(L4_3)
      L2_3 = L3_3
      L3_3 = getglobal
      L4_3 = "WorldBackupMsgBoxEdit1"
      L3_3 = L3_3(L4_3)
      L4_3 = L3_3
      L3_3 = L3_3.GetText
      L3_3 = L3_3(L4_3)
      L4_3 = {}
      L4_3.room_id = L2_3
      L4_3.room_name = L3_3
      L5_3 = ShowNoTransparentLoadLoop
      L5_3()
      L5_3 = GetInst
      L6_3 = "CloudArchiveBackupService"
      L5_3 = L5_3(L6_3)
      L6_3 = L5_3
      L5_3 = L5_3.BackupRoomNodeV2
      L7_3 = L4_3
      L8_3 = {}
      L8_3.room_id = L2_3
      L8_3.room_name = L3_3
      L9_3 = roomInfo
      L9_3 = L9_3._k_
      L8_3.room_k = L9_3
      L9_3 = roomInfo
      L9_3 = L9_3.wid
      L8_3.wid = L9_3
      L9_3 = callback
      L5_3(L6_3, L7_3, L8_3, L9_3)
    end
  end
  
  L3_2 = ShowBackupConfirm
  L4_2 = A0_2.wid
  L5_2 = 4
  L6_2 = GetS
  L7_2 = 9695
  L6_2 = L6_2(L7_2)
  L7_2 = A0_2.room_name
  L8_2 = L2_2
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2)
end

CloudArchiveBackup_Create = L38_1

function L38_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2
  L2_2 = GetInst
  L3_2 = "CloudArchiveBackupService"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.LaunchBackupQueryTimer
  L4_2 = A0_2
  L5_2 = A1_2
  
  function L6_2(A0_3, A1_3, A2_3)
    local L3_3, L4_3, L5_3, L6_3
    L3_3 = A1_3.Status
    L4_3 = ErrorCode
    L4_3 = L4_3.OK
    if A0_3 == L4_3 then
      L4_3 = Enum_CloudArchive
      L4_3 = L4_3.BackupServiceStatus
      L4_3 = L4_3.FINISH
      if L3_3 == L4_3 then
        L4_3 = A2_3.query_op
        if L4_3 == 0 then
          L4_3 = ShowGameTips
          L5_3 = GetS
          L6_3 = 4016
          L5_3 = L5_3(L6_3)
          L6_3 = 3
          L4_3(L5_3, L6_3)
          L4_3 = WorldBackupFrame_UpdateAndRefreshBackUpList
          L4_3()
        else
          L4_3 = ShowGameTips
          L5_3 = GetS
          L6_3 = 4018
          L5_3 = L5_3(L6_3)
          L6_3 = 3
          L4_3(L5_3, L6_3)
        end
      else
        L4_3 = Enum_CloudArchive
        L4_3 = L4_3.BackupServiceStatus
        L4_3 = L4_3.ERROR
        if L3_3 == L4_3 then
          L4_3 = A2_3.query_op
          if L4_3 == 0 then
            L4_3 = ShowGameTips
            L5_3 = GetS
            L6_3 = 4017
            L5_3 = L5_3(L6_3)
            L6_3 = 3
            L4_3(L5_3, L6_3)
          else
            L4_3 = ShowGameTips
            L5_3 = GetS
            L6_3 = 4019
            L5_3 = L5_3(L6_3)
            L6_3 = 3
            L4_3(L5_3, L6_3)
          end
        else
          L4_3 = Enum_CloudArchive
          L4_3 = L4_3.BackupServiceStatus
          L4_3 = L4_3.RUNNING
          if L3_3 == L4_3 then
          end
        end
      end
    end
  end
  
  L2_2(L3_2, L4_2, L5_2, L6_2)
end

CloudArchiveBackup_LaunchBackupQueryTimer = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = print
  L2_2 = "BackupSlotCSIDBtn_OnClick"
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
  if 4 < L0_2 then
    L1_2 = 1
    L2_2 = WorldBackupMgr
    L3_2 = L2_2
    L2_2 = L2_2.getWorldBackupInfoNum
    L2_2 = L2_2(L3_2)
    L3_2 = 1
    for L4_2 = L1_2, L2_2, L3_2 do
      L5_2 = WorldBackupMgr
      L6_2 = L5_2
      L5_2 = L5_2.getWorldBackupInfo
      L7_2 = L4_2 - 1
      L5_2 = L5_2(L6_2, L7_2)
      L6_2 = L5_2.isCloudServerBackup
      if L6_2 then
        L6_2 = ShowGameTips
        L7_2 = GetS
        L8_2 = 9700
        L9_2 = L5_2.uin
        L10_2 = "-"
        L11_2 = L5_2.cloudServerID
        L9_2 = L9_2 .. L10_2 .. L11_2
        L7_2, L8_2, L9_2, L10_2, L11_2 = L7_2(L8_2, L9_2)
        L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
        break
      end
    end
  end
end

BackupSlotCSIDBtn_OnClick = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  if L0_2 == 4 then
    L1_2 = 1
    L2_2 = WorldBackupMgr
    L3_2 = L2_2
    L2_2 = L2_2.getWorldBackupInfoNum
    L2_2 = L2_2(L3_2)
    L3_2 = 1
    for L4_2 = L1_2, L2_2, L3_2 do
      L5_2 = WorldBackupMgr
      L6_2 = L5_2
      L5_2 = L5_2.getWorldBackupInfo
      L7_2 = L4_2 - 1
      L5_2 = L5_2(L6_2, L7_2)
      L6_2 = L5_2.isOnlineBackup
      if L6_2 then
        L6_2 = ShowBackupDeleteConfirm
        L7_2 = L5_2
        L6_2(L7_2)
      end
    end
  elseif 4 < L0_2 then
    L1_2 = 4
    L2_2 = 1
    L3_2 = WorldBackupMgr
    L4_2 = L3_2
    L3_2 = L3_2.getWorldBackupInfoNum
    L3_2 = L3_2(L4_2)
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      L6_2 = WorldBackupMgr
      L7_2 = L6_2
      L6_2 = L6_2.getWorldBackupInfo
      L8_2 = L5_2 - 1
      L6_2 = L6_2(L7_2, L8_2)
      L7_2 = L6_2.isCloudServerBackup
      if L7_2 then
        L1_2 = L1_2 + 1
      end
      if L0_2 == L1_2 then
        L7_2 = ShowBackupDeleteConfirm
        L8_2 = L6_2
        L7_2(L8_2)
        break
      end
    end
  else
    L1_2 = 0
    L2_2 = 1
    L3_2 = WorldBackupMgr
    L4_2 = L3_2
    L3_2 = L3_2.getWorldBackupInfoNum
    L3_2 = L3_2(L4_2)
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      L6_2 = WorldBackupMgr
      L7_2 = L6_2
      L6_2 = L6_2.getWorldBackupInfo
      L8_2 = L5_2 - 1
      L6_2 = L6_2(L7_2, L8_2)
      L7_2 = L6_2.isOnlineBackup
      if not L7_2 then
        L7_2 = L6_2.isCloudServerBackup
        if not L7_2 then
          L1_2 = L1_2 + 1
        end
      end
      if L0_2 == L1_2 then
        L7_2 = ShowBackupDeleteConfirm
        L8_2 = L6_2
        L7_2(L8_2)
        break
      end
    end
  end
end

Base_BackupSlotTemplateDeleteBtn_OnClick = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = DebugCloudArchiveLog
  L2_2 = "BackupSlotTemplateDeleteBtn_OnClick"
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
  L1_2 = GetInst
  L2_2 = "CloudArchiveService"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetMyCloudArchiveInfo
  L3_2 = G_Lobby_GetWorldBackupFrame_CurOwid
  L3_2, L4_2, L5_2 = L3_2()
  L1_2 = L1_2(L2_2, L3_2, L4_2, L5_2)
  if L1_2 then
    L2_2 = ShowBackupDeleteConfirm
    L3_2 = {}
    L3_2.roomInfo = L1_2
    L3_2.cellIndex = L0_2
    L4_2 = 4
    
    function L5_2(A0_3)
      local L1_3, L2_3, L3_3
      if A0_3 == "left" then
        L1_3 = BackupSlot_CloudArchiveBackupNodeDoDelete
        L2_3 = roomInfo
        L3_3 = cellIndex
        L1_3(L2_3, L3_3)
      end
    end
    
    L2_2(L3_2, L4_2, L5_2)
    return
  else
    L2_2 = Base_BackupSlotTemplateDeleteBtn_OnClick
    if L2_2 then
      L2_2 = Base_BackupSlotTemplateDeleteBtn_OnClick
      L2_2()
    end
  end
end

BackupSlotTemplateDeleteBtn_OnClick = L38_1

function L38_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  
  function L2_2(A0_3, A1_3)
    local L2_3, L3_3, L4_3, L5_3
    L2_3 = A0_3.ret
    L3_3 = ErrorCode
    L3_3 = L3_3.OK
    if L2_3 == L3_3 then
      L2_3 = WorldBackupFrame_UpdateAndRefreshBackUpList
      L2_3()
    else
      L2_3 = DebugCloudArchiveToast
      L3_3 = "\229\136\160\233\153\164\229\164\177\232\180\165"
      L4_3 = A0_3.ret
      L5_3 = A0_3.msg
      L2_3(L3_3, L4_3, L5_3)
    end
  end
  
  L3_2 = getRoomUinAndRoomID
  L4_2 = A0_2._k_
  L3_2, L4_2 = L3_2(L4_2)
  L5_2 = tostring
  L6_2 = L4_2
  L5_2 = L5_2(L6_2)
  L4_2 = L5_2
  L5_2 = GetInst
  L6_2 = "CloudArchiveBackupService"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.GetArchiveList
  L5_2 = L5_2(L6_2)
  L6_2 = GetInst
  L7_2 = "CloudArchiveBackupService"
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.GetBackupRoomID
  L6_2 = L6_2(L7_2)
  L7_2 = L5_2[A1_2]
  L8_2 = GetInst
  L9_2 = "CloudArchiveBackupService"
  L8_2 = L8_2(L9_2)
  L9_2 = L8_2
  L8_2 = L8_2.DeleteBackupNode
  L10_2 = {}
  L10_2.room_id = L4_2
  L11_2 = L7_2.file_id
  L10_2.file_id = L11_2
  L11_2 = {}
  L12_2 = A0_2._k_
  L11_2.room_k = L12_2
  L12_2 = L2_2
  L8_2(L9_2, L10_2, L11_2, L12_2)
end

BackupSlot_CloudArchiveBackupNodeDoDelete = L38_1

function L38_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = os
  L2_2 = L2_2.time
  L2_2 = L2_2()
  L3_2 = ClientCurGame
  if L3_2 then
    L3_2 = ClientCurGame
    L4_2 = L3_2
    L3_2 = L3_2.isInGame
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 1330
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
      return
    end
  end
  L3_2 = GetInst
  L4_2 = "eventMgr"
  L3_2 = L3_2(L4_2)
  L5_2 = L3_2
  L4_2 = L3_2.dispatch
  L6_2 = EnumGameEvent
  L6_2 = L6_2.MultiGame_OnEnterMap
  L7_2 = A0_2
  L4_2(L5_2, L6_2, L7_2)
  if A0_2 then
    L4_2 = WorksArchiveMsgCheck
    L4_2.isWorksInto = false
    L4_2 = RoomFrame_GetQuickMatchReportInfo
    L4_2 = L4_2()
    if not L4_2 then
      L4_2 = {}
    end
    L5_2 = {}
    L5_2.mapwid = A0_2
    L5_2.filterMapwid = 0
    L5_2.filterHostId = 0
    L6_2 = {}
    L7_2 = L4_2.sID
    L6_2.sceneid = L7_2
    L7_2 = L4_2.cID
    L6_2.cardid = L7_2
    L7_2 = L4_2.oID
    L6_2.compid = L7_2
    L7_2 = L4_2.reportSlot
    L6_2.slot = L7_2
    L5_2.reportGameJoinParam = L6_2
    L5_2.useAiAPI = false
    L5_2.loadingType = 1
    L5_2.roomList = A1_2
    
    function L6_2(A0_3)
      local L1_3, L2_3, L3_3, L4_3
      if not A0_3 then
        L1_3 = ShowGameTips
        L2_3 = GetS
        L3_3 = 26099
        L2_3, L3_3, L4_3 = L2_3(L3_3)
        L1_3(L2_3, L3_3, L4_3)
      end
      L1_3 = callback1
      if L1_3 then
        L1_3 = DebugGuideLog
        L2_3 = "hello time="
        L3_3 = os
        L3_3 = L3_3.time
        L3_3 = L3_3()
        L4_3 = time
        L3_3 = L3_3 - L4_3
        L1_3(L2_3, L3_3)
        L1_3 = callback1
        L2_3 = A0_3
        L1_3(L2_3)
      end
    end
    
    L5_2.callback = L6_2
    L6_2 = GetInst
    L7_2 = "UIManager"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Open
    L8_2 = "RoomMatchNew"
    L9_2 = L5_2
    L6_2(L7_2, L8_2, L9_2)
    L6_2 = InsertStandReportGameJoinParamArg
    L7_2 = {}
    L7_2.sceneid = "32"
    L7_2.cardid = "MINI_OLDGAMEOPEN_GAME_1"
    L7_2.compid = "MultiplePlayer"
    L6_2(L7_2)
  end
  L4_2 = getglobal
  L5_2 = "ComeBackEntrance"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.IsShown
  L4_2 = L4_2(L5_2)
  if L4_2 then
    L4_2 = 1
    mComeBackInlineState = L4_2
  end
  L4_2 = getglobal
  L5_2 = "ArchiveInfoFrameEx"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.IsShown
  L4_2 = L4_2(L5_2)
  if L4_2 then
    L4_2 = GetInst
    L5_2 = "UIManager"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Close
    L6_2 = "ArchiveInfoFrameEx"
    L4_2(L5_2, L6_2)
  end
  L4_2 = SetEnterMainMenuBy
  L5_2 = "FromMiniWorksStartMulitRoom"
  L4_2(L5_2)
  L4_2 = AddMapHistoryByWid
  if L4_2 then
    L4_2 = CurArchiveMap
    if L4_2 then
      L4_2 = CurArchiveMap
      L4_2 = L4_2.owid
      if L4_2 then
        L4_2 = tostring
        L5_2 = CurArchiveMap
        L5_2 = L5_2.owid
        L4_2 = L4_2(L5_2)
        if L4_2 then
          goto lbl_111
        end
      end
    end
    L4_2 = 0
    ::lbl_111::
    L5_2 = AddMapHistoryByWid
    L6_2 = L4_2
    L5_2(L6_2)
  end
end

ArchiveInfoFrameTopFasterEnterOWBtn_OnClickNew = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  if L0_2 == 4 then
    L1_2 = 1
    L2_2 = WorldBackupMgr
    L3_2 = L2_2
    L2_2 = L2_2.getWorldBackupInfoNum
    L2_2 = L2_2(L3_2)
    L3_2 = 1
    for L4_2 = L1_2, L2_2, L3_2 do
      L5_2 = WorldBackupMgr
      L6_2 = L5_2
      L5_2 = L5_2.getWorldBackupInfo
      L7_2 = L4_2 - 1
      L5_2 = L5_2(L6_2, L7_2)
      L6_2 = L5_2.isOnlineBackup
      if L6_2 then
        L6_2 = ShowBackupRestoreConfirm
        L7_2 = L5_2
        L6_2(L7_2)
      end
    end
  elseif 4 < L0_2 then
    L1_2 = 4
    L2_2 = 1
    L3_2 = WorldBackupMgr
    L4_2 = L3_2
    L3_2 = L3_2.getWorldBackupInfoNum
    L3_2 = L3_2(L4_2)
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      L6_2 = WorldBackupMgr
      L7_2 = L6_2
      L6_2 = L6_2.getWorldBackupInfo
      L8_2 = L5_2 - 1
      L6_2 = L6_2(L7_2, L8_2)
      L7_2 = L6_2.isCloudServerBackup
      if L7_2 then
        L1_2 = L1_2 + 1
      end
      if L0_2 == L1_2 then
        L7_2 = ShowBackupRestoreConfirm
        L8_2 = L6_2
        L9_2 = 4
        L10_2 = nil
        L11_2 = 9694
        L7_2(L8_2, L9_2, L10_2, L11_2)
        break
      end
    end
  else
    L1_2 = 0
    L2_2 = 1
    L3_2 = WorldBackupMgr
    L4_2 = L3_2
    L3_2 = L3_2.getWorldBackupInfoNum
    L3_2 = L3_2(L4_2)
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      L6_2 = WorldBackupMgr
      L7_2 = L6_2
      L6_2 = L6_2.getWorldBackupInfo
      L8_2 = L5_2 - 1
      L6_2 = L6_2(L7_2, L8_2)
      L7_2 = L6_2.isOnlineBackup
      if not L7_2 then
        L7_2 = L6_2.isCloudServerBackup
        if not L7_2 then
          L1_2 = L1_2 + 1
        end
      end
      if L0_2 == L1_2 then
        L7_2 = ShowBackupRestoreConfirm
        L8_2 = L6_2
        L7_2(L8_2)
        break
      end
    end
  end
end

Base_BackupSlotTemplateRestoreBtn_OnClick = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientID
  L0_2 = L0_2(L1_2)
  L1_2 = DebugCloudArchiveLog
  L2_2 = "BackupSlotTemplateRestoreBtn_OnClick"
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
  L1_2 = GetInst
  L2_2 = "CloudArchiveService"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetMyCloudArchiveInfo
  L3_2 = G_Lobby_GetWorldBackupFrame_CurOwid
  L3_2, L4_2, L5_2 = L3_2()
  L1_2 = L1_2(L2_2, L3_2, L4_2, L5_2)
  if L1_2 then
    L2_2 = ShowBackupRestoreConfirm
    L3_2 = {}
    L3_2.roomInfo = L1_2
    L3_2.cellIndex = L0_2
    L4_2 = L1_2.room_name
    L3_2.name = L4_2
    L4_2 = 4
    
    function L5_2(A0_3)
      local L1_3, L2_3, L3_3
      if A0_3 == "left" then
        L1_3 = BackupSlot_CloudArchiveBackupNodeDoRestore
        L2_3 = roomInfo
        L3_3 = cellIndex
        L1_3(L2_3, L3_3)
      end
    end
    
    L2_2(L3_2, L4_2, L5_2)
    return
  else
    L2_2 = Base_BackupSlotTemplateRestoreBtn_OnClick
    if L2_2 then
      L2_2 = Base_BackupSlotTemplateRestoreBtn_OnClick
      L2_2()
    end
  end
end

BackupSlotTemplateRestoreBtn_OnClick = L38_1

function L38_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  if A0_2 then
    L2_2 = A0_2.stat
    if L2_2 == 1 then
      L2_2 = ShowGameTips
      L3_2 = GetS
      L4_2 = 9592
      L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2 = L3_2(L4_2)
      L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2)
      return
    end
  end
  
  function L2_2(A0_3, A1_3)
    local L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3
    L2_3 = A0_3.ret
    L3_3 = ErrorCode
    L3_3 = L3_3.OK
    if L2_3 == L3_3 then
      L2_3 = GetInst
      L3_3 = "CloudArchiveService"
      L2_3 = L2_3(L3_3)
      L3_3 = L2_3
      L2_3 = L2_3.GetArchiveMapInfo
      L4_3 = A1_3.wid
      L2_3 = L2_3(L3_3, L4_3)
      L3_3 = GetInst
      L4_3 = "CloudArchiveBackupService"
      L3_3 = L3_3(L4_3)
      L4_3 = L3_3
      L3_3 = L3_3.ShowDoubleConfirmSize
      L3_3 = L3_3(L4_3)
      L4_3 = 0
      if L2_3 then
        L5_3 = L2_3.size
        L5_3 = L5_3 / 1024
        L4_3 = L5_3 / 1024
      end
      if L3_3 <= L4_3 then
        L5_3 = MessageBox
        L6_3 = 4
        L7_3 = GetS
        L8_3 = 55706
        L7_3, L8_3 = L7_3(L8_3)
        L5_3(L6_3, L7_3, L8_3)
      end
      L5_3 = {}
      L6_3 = A1_3.room_id
      L5_3.room_id = L6_3
      L6_3 = A1_3.room_name
      L5_3.room_name = L6_3
      L5_3.query_op = 1
      A1_3.query_op = 1
      L6_3 = CloudArchiveBackup_LaunchBackupQueryTimer
      L7_3 = L5_3
      L8_3 = A1_3
      L6_3(L7_3, L8_3)
    else
      L2_3 = ShowGameTips
      L3_3 = GetS
      L4_3 = 4019
      L3_3 = L3_3(L4_3)
      L4_3 = tostring
      L5_3 = A0_3.ret
      L4_3 = L4_3(L5_3)
      L3_3 = L3_3 .. L4_3
      L4_3 = 3
      L2_3(L3_3, L4_3)
    end
  end
  
  L3_2 = getRoomUinAndRoomID
  L4_2 = A0_2._k_
  L3_2, L4_2 = L3_2(L4_2)
  L5_2 = tostring
  L6_2 = L4_2
  L5_2 = L5_2(L6_2)
  L4_2 = L5_2
  L5_2 = GetInst
  L6_2 = "CloudArchiveBackupService"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.GetArchiveList
  L5_2 = L5_2(L6_2)
  L6_2 = GetInst
  L7_2 = "CloudArchiveBackupService"
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.GetBackupRoomID
  L6_2 = L6_2(L7_2)
  L7_2 = L5_2[A1_2]
  L8_2 = GetInst
  L9_2 = "CloudArchiveBackupService"
  L8_2 = L8_2(L9_2)
  L9_2 = L8_2
  L8_2 = L8_2.ResetBackupNodeV2
  L10_2 = {}
  L10_2.room_id = L4_2
  L11_2 = L7_2.file_id
  L10_2.file_id = L11_2
  L11_2 = {}
  L11_2.room_id = L4_2
  L12_2 = A0_2.room_name
  L11_2.room_name = L12_2
  L12_2 = A0_2._k_
  L11_2.room_k = L12_2
  L12_2 = A0_2.wid
  L11_2.wid = L12_2
  L12_2 = L2_2
  L8_2(L9_2, L10_2, L11_2, L12_2)
end

BackupSlot_CloudArchiveBackupNodeDoRestore = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = WorldBackupMgr
  L1_2 = L0_2
  L0_2 = L0_2.loadWorldBackupInfos
  L2_2 = WorldBackupFrame_CurOwid
  L0_2(L1_2, L2_2)
  L0_2 = 0
  L1_2 = 1
  L2_2 = WorldBackupMgr
  L3_2 = L2_2
  L2_2 = L2_2.getWorldBackupInfoNum
  L2_2 = L2_2(L3_2)
  L3_2 = 1
  for L4_2 = L1_2, L2_2, L3_2 do
    L5_2 = WorldBackupMgr
    L6_2 = L5_2
    L5_2 = L5_2.getWorldBackupInfo
    L7_2 = L4_2 - 1
    L5_2 = L5_2(L6_2, L7_2)
    L6_2 = L5_2.isOnlineBackup
    if not L6_2 then
      L6_2 = L5_2.isCloudServerBackup
      if L6_2 then
      else
        L0_2 = L0_2 + 1
        L6_2 = getglobal
        L7_2 = "WorldBackupFrameSlot"
        L8_2 = L0_2
        L7_2 = L7_2 .. L8_2
        L6_2 = L6_2(L7_2)
        L7_2 = UpdateSingleBackupSlot
        L8_2 = L6_2
        L9_2 = L5_2
        L7_2(L8_2, L9_2)
        L8_2 = L6_2
        L7_2 = L6_2.Show
        L7_2(L8_2)
        if 3 <= L0_2 then
          break
        end
      end
    end
  end
  L1_2 = L0_2 + 1
  L2_2 = WorldBackupFrame_MaxSlots
  L3_2 = 1
  for L4_2 = L1_2, L2_2, L3_2 do
    L5_2 = getglobal
    L6_2 = "WorldBackupFrameSlot"
    L7_2 = L4_2
    L6_2 = L6_2 .. L7_2
    L5_2 = L5_2(L6_2)
    L6_2 = UpdateSingleBackupSlot
    L7_2 = L5_2
    L8_2 = nil
    L6_2(L7_2, L8_2)
    L7_2 = L5_2
    L6_2 = L5_2.Hide
    L6_2(L7_2)
  end
  if L0_2 == 0 then
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameDecorate"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  else
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameDecorate"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
end

UpdateBackupSlots = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = WorldBackupMgr
  L1_2 = L0_2
  L0_2 = L0_2.loadWorldBackupInfos
  L2_2 = WorldBackupFrame_CurOwid
  L0_2(L1_2, L2_2)
  L0_2 = 0
  L1_2 = 1
  L2_2 = WorldBackupMgr
  L3_2 = L2_2
  L2_2 = L2_2.getWorldBackupInfoNum
  L2_2 = L2_2(L3_2)
  L3_2 = 1
  for L4_2 = L1_2, L2_2, L3_2 do
    L5_2 = WorldBackupMgr
    L6_2 = L5_2
    L5_2 = L5_2.getWorldBackupInfo
    L7_2 = L4_2 - 1
    L5_2 = L5_2(L6_2, L7_2)
    L6_2 = L5_2.isCloudServerBackup
    if L6_2 then
      L0_2 = L0_2 + 1
      L6_2 = getglobal
      L7_2 = "WorldBackupFrameSlot"
      L8_2 = L0_2 + 4
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = UpdateSingleBackupSlot
      L8_2 = L6_2
      L9_2 = L5_2
      L7_2(L8_2, L9_2)
      L8_2 = L6_2
      L7_2 = L6_2.Show
      L7_2(L8_2)
      if 3 <= L0_2 then
        break
      end
    end
  end
  L1_2 = 1
  L2_2 = WorldBackupFrame_MaxSlots
  L3_2 = 1
  for L4_2 = L1_2, L2_2, L3_2 do
    if not (L4_2 < 5) then
      L5_2 = L0_2 + 4
      if not (L4_2 > L5_2) then
        goto lbl_55
      end
    end
    L5_2 = getglobal
    L6_2 = "WorldBackupFrameSlot"
    L7_2 = L4_2
    L6_2 = L6_2 .. L7_2
    L5_2 = L5_2(L6_2)
    L6_2 = UpdateSingleBackupSlot
    L7_2 = L5_2
    L8_2 = nil
    L6_2(L7_2, L8_2)
    L7_2 = L5_2
    L6_2 = L5_2.Hide
    L6_2(L7_2)
    ::lbl_55::
  end
  if L0_2 == 0 then
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameDecorate"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  else
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameDecorate"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
end

UpdateCloudServerBackupSlots = L38_1

function L38_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = WorldBackupMgr
  L1_2 = L0_2
  L0_2 = L0_2.loadWorldBackupInfos
  L2_2 = WorldBackupFrame_CurOwid
  L0_2(L1_2, L2_2)
  L0_2 = 0
  L1_2 = 1
  L2_2 = WorldBackupMgr
  L3_2 = L2_2
  L2_2 = L2_2.getWorldBackupInfoNum
  L2_2 = L2_2(L3_2)
  L3_2 = 1
  for L4_2 = L1_2, L2_2, L3_2 do
    L5_2 = WorldBackupMgr
    L6_2 = L5_2
    L5_2 = L5_2.getWorldBackupInfo
    L7_2 = L4_2 - 1
    L5_2 = L5_2(L6_2, L7_2)
    L6_2 = L5_2.isOnlineBackup
    if L6_2 then
      L0_2 = L0_2 + 1
      L6_2 = getglobal
      L7_2 = "WorldBackupFrameSlot"
      L8_2 = L0_2 + 3
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = UpdateSingleBackupSlot
      L8_2 = L6_2
      L9_2 = L5_2
      L7_2(L8_2, L9_2)
      L8_2 = L6_2
      L7_2 = L6_2.Show
      L7_2(L8_2)
      break
    end
  end
  L1_2 = 1
  L2_2 = WorldBackupFrame_MaxSlots
  L3_2 = 1
  for L4_2 = L1_2, L2_2, L3_2 do
    if not (L4_2 < 4) then
      L5_2 = L0_2 + 3
      if not (L4_2 > L5_2) then
        goto lbl_53
      end
    end
    L5_2 = getglobal
    L6_2 = "WorldBackupFrameSlot"
    L7_2 = L4_2
    L6_2 = L6_2 .. L7_2
    L5_2 = L5_2(L6_2)
    L6_2 = UpdateSingleBackupSlot
    L7_2 = L5_2
    L8_2 = nil
    L6_2(L7_2, L8_2)
    L7_2 = L5_2
    L6_2 = L5_2.Hide
    L6_2(L7_2)
    ::lbl_53::
  end
  if L0_2 == 0 then
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameDecorate"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  else
    L1_2 = getglobal
    L2_2 = "WorldBackupFrameDecorate"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  end
end

UpdateOnlineBackupSlots = L38_1

function L38_1()
  local L0_2, L1_2
  L0_2 = UpdateOnlineBackupSlots
  L0_2()
end

SingleUpdateOnlineBackup = L38_1

function L38_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L3_2 = A0_2
  L2_2 = A0_2.GetName
  L2_2 = L2_2(L3_2)
  L3_2 = Log
  L4_2 = "SlotuiName="
  L6_2 = A0_2
  L5_2 = A0_2.GetName
  L5_2 = L5_2(L6_2)
  L4_2 = L4_2 .. L5_2
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = L2_2
  L5_2 = "CSIDBtn"
  L4_2 = L4_2 .. L5_2
  L3_2 = L3_2(L4_2)
  L5_2 = L3_2
  L4_2 = L3_2.Hide
  L4_2(L5_2)
  if A1_2 then
    L4_2 = getglobal
    L5_2 = L2_2
    L6_2 = "Name"
    L5_2 = L5_2 .. L6_2
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = A1_2.name
    L4_2(L5_2, L6_2)
    L4_2 = TimerApi
    L4_2 = L4_2.getLocalTime
    L5_2 = "%Y-%m-%d %H:%M:%S"
    L6_2 = A1_2.time
    L4_2 = L4_2(L5_2, L6_2)
    L5_2 = getglobal
    L6_2 = L2_2
    L7_2 = "Time"
    L6_2 = L6_2 .. L7_2
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = L4_2
    L5_2(L6_2, L7_2)
    L5_2 = string
    L5_2 = L5_2.format
    L6_2 = "%0.2f"
    L7_2 = A1_2.size
    L7_2 = L7_2 / 1048576
    L5_2 = L5_2(L6_2, L7_2)
    L6_2 = "M"
    L5_2 = L5_2 .. L6_2
    L6_2 = getglobal
    L7_2 = L2_2
    L8_2 = "Size"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.SetText
    L8_2 = L5_2
    L6_2(L7_2, L8_2)
    L6_2 = getglobal
    L7_2 = L2_2
    L8_2 = "CltVer"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.SetText
    L8_2 = GetClientInfo
    L8_2 = L8_2()
    L9_2 = L8_2
    L8_2 = L8_2.clientVersionToStr
    L10_2 = A1_2.clientVer
    L8_2, L9_2, L10_2 = L8_2(L9_2, L10_2)
    L6_2(L7_2, L8_2, L9_2, L10_2)
    L6_2 = A1_2.clientVer
    if L6_2 ~= 0 then
      L6_2 = A1_2.clientVer
      if L6_2 ~= nil then
        goto lbl_88
      end
    end
    L6_2 = getglobal
    L7_2 = L2_2
    L8_2 = "CltVer"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Hide
    L6_2(L7_2)
    L6_2 = getglobal
    L7_2 = L2_2
    L8_2 = "StripBkg"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Hide
    L6_2(L7_2)
    goto lbl_102
    ::lbl_88::
    L6_2 = getglobal
    L7_2 = L2_2
    L8_2 = "CltVer"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Show
    L6_2(L7_2)
    L6_2 = getglobal
    L7_2 = L2_2
    L8_2 = "StripBkg"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Show
    L6_2(L7_2)
    ::lbl_102::
    L6_2 = A1_2.thumb_path
    if L6_2 then
      L6_2 = getglobal
      L7_2 = L2_2
      L8_2 = "Pic"
      L7_2 = L7_2 .. L8_2
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.SetTexture
      L8_2 = A1_2.thumb_path
      L6_2(L7_2, L8_2)
    end
    L6_2 = A1_2.cloudServerID
    if L6_2 then
      L6_2 = A1_2.cloudServerID
      if 0 < L6_2 then
        L7_2 = L3_2
        L6_2 = L3_2.Show
        L6_2(L7_2)
        L6_2 = getglobal
        L7_2 = L2_2
        L8_2 = "CSIDBtnName"
        L7_2 = L7_2 .. L8_2
        L6_2 = L6_2(L7_2)
        L7_2 = L6_2
        L6_2 = L6_2.SetText
        L8_2 = A1_2.uin
        L9_2 = "-"
        L10_2 = A1_2.cloudServerID
        L8_2 = L8_2 .. L9_2 .. L10_2
        L6_2(L7_2, L8_2)
      end
    end
  else
    L4_2 = getglobal
    L5_2 = L2_2
    L6_2 = "Pic"
    L5_2 = L5_2 .. L6_2
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetTexture
    L6_2 = ""
    L4_2(L5_2, L6_2)
    L4_2 = getglobal
    L5_2 = L2_2
    L6_2 = "CSIDBtnName"
    L5_2 = L5_2 .. L6_2
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = ""
    L4_2(L5_2, L6_2)
  end
end

UpdateSingleBackupSlot = L38_1
L38_1 = nil
L39_1 = nil
L40_1 = nil
L41_1 = nil

function L42_1()
  local L0_2, L1_2
  L0_2 = WorldBackupMsgBox_Mode
  return L0_2
end

G_Lobby_GetWorldBackupMsgBox_Mode = L42_1

function L42_1()
  local L0_2, L1_2
  L0_2 = WorldBackupMsgBox_CurBackupInfo
  return L0_2
end

G_Lobby_GetWorldBackupMsgBox_CurBackupInfo = L42_1

function L42_1(A0_2, A1_2, A2_2, A3_2)
  local L4_2, L5_2, L6_2, L7_2, L8_2
  L4_2 = 1
  WorldBackupMsgBox_Mode = L4_2
  WorldBackupMsgBox_CurBackupInfo = A0_2
  L4_2 = A0_2.owid
  WorldBackupMsgBox_CurOwid = L4_2
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxNotice1"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Show
  L4_2(L5_2)
  if A1_2 and A1_2 == 4 then
    if A3_2 then
      L4_2 = getglobal
      L5_2 = "WorldBackupMsgBoxNotice1"
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.SetText
      L6_2 = GetS
      L7_2 = A3_2
      L8_2 = A0_2.name
      L6_2, L7_2, L8_2 = L6_2(L7_2, L8_2)
      L4_2(L5_2, L6_2, L7_2, L8_2)
    else
      L4_2 = getglobal
      L5_2 = "WorldBackupMsgBoxNotice1"
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.SetText
      L6_2 = GetS
      L7_2 = 4009
      L8_2 = A0_2.name
      L6_2, L7_2, L8_2 = L6_2(L7_2, L8_2)
      L4_2(L5_2, L6_2, L7_2, L8_2)
    end
    L4_2 = getglobal
    L5_2 = "WorldBackupMsgBoxNotice2"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Hide
    L4_2(L5_2)
  else
    L4_2 = getglobal
    L5_2 = "WorldBackupMsgBoxNotice1"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetText
    L6_2 = GetS
    L7_2 = 4009
    L8_2 = A0_2.name
    L6_2, L7_2, L8_2 = L6_2(L7_2, L8_2)
    L4_2(L5_2, L6_2, L7_2, L8_2)
    L4_2 = getglobal
    L5_2 = "WorldBackupMsgBoxNotice2"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Show
    L4_2(L5_2)
  end
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxNotice3"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Show
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxNotice2"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.SetText
  L6_2 = GetS
  L7_2 = 4010
  L6_2, L7_2, L8_2 = L6_2(L7_2)
  L4_2(L5_2, L6_2, L7_2, L8_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxNotice3"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.SetText
  L6_2 = GetS
  L7_2 = 4011
  L6_2, L7_2, L8_2 = L6_2(L7_2)
  L4_2(L5_2, L6_2, L7_2, L8_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxTitle"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.SetText
  L6_2 = GetS
  L7_2 = 4008
  L6_2, L7_2, L8_2 = L6_2(L7_2)
  L4_2(L5_2, L6_2, L7_2, L8_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxEdit1"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxEditBkg"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxThumb"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxOkBtnLeft"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Show
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxCancelBtnRight"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Show
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxOkBtnRight"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBoxCancelBtnLeft"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Hide
  L4_2(L5_2)
  L4_2 = getglobal
  L5_2 = "WorldBackupMsgBox"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Show
  L4_2(L5_2)
  L4_2 = nil
  WorldBackupMsgBox_CallBack = L4_2
  if A2_2 then
    WorldBackupMsgBox_CallBack = A2_2
  end
end

ShowBackupRestoreConfirm = L42_1

function L42_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2
  L3_2 = A1_2 or nil
  if not A1_2 then
    L3_2 = 2
  end
  WorldBackupMsgBox_Mode = L3_2
  WorldBackupMsgBox_CurBackupInfo = A0_2
  L3_2 = A0_2.owid
  WorldBackupMsgBox_CurOwid = L3_2
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxNotice1"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Show
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxNotice1"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetText
  L5_2 = GetS
  L6_2 = 4014
  L5_2, L6_2 = L5_2(L6_2)
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxNotice2"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Hide
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxNotice3"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Show
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxNotice3"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetText
  L5_2 = GetS
  L6_2 = 4015
  L5_2, L6_2 = L5_2(L6_2)
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxTitle"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetText
  L5_2 = GetS
  L6_2 = 4022
  L5_2, L6_2 = L5_2(L6_2)
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxEdit1"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Hide
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxEditBkg"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Hide
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxThumb"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Hide
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxOkBtnLeft"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Show
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxCancelBtnRight"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Show
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxOkBtnRight"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Hide
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBoxCancelBtnLeft"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Hide
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "WorldBackupMsgBox"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Show
  L3_2(L4_2)
  L3_2 = nil
  WorldBackupMsgBox_CallBack = L3_2
  if A2_2 then
    WorldBackupMsgBox_CallBack = A2_2
  end
end

ShowBackupDeleteConfirm = L42_1

function L42_1(A0_2, A1_2, A2_2, A3_2, A4_2)
  local L5_2, L6_2, L7_2, L8_2
  L5_2 = A1_2 or nil
  if not A1_2 then
    L5_2 = 3
  end
  WorldBackupMsgBox_Mode = L5_2
  L5_2 = nil
  WorldBackupMsgBox_CurBackupInfo = L5_2
  WorldBackupMsgBox_CurOwid = A0_2
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxNotice1"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Hide
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxNotice2"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Hide
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxNotice3"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Hide
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxEdit1"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Show
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxEditBkg"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Show
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxThumb"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Show
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxOkBtnLeft"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Hide
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxCancelBtnRight"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Hide
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxOkBtnRight"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Show
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxCancelBtnLeft"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Show
  L5_2(L6_2)
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBoxTitle"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.SetText
  L7_2 = A2_2 or L7_2
  if not A2_2 then
    L7_2 = GetS
    L8_2 = 4023
    L7_2 = L7_2(L8_2)
  end
  L5_2(L6_2, L7_2)
  if A3_2 then
    L5_2 = getglobal
    L6_2 = "WorldBackupMsgBoxEdit1"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.SetText
    L7_2 = A3_2
    L5_2(L6_2, L7_2)
  else
    L5_2 = getglobal
    L6_2 = "WorldBackupFrameOrdinaryBackupBtn"
    L5_2 = L5_2(L6_2)
    L6_2 = L5_2
    L5_2 = L5_2.IsChecked
    L5_2 = L5_2(L6_2)
    if L5_2 then
      L5_2 = getglobal
      L6_2 = "WorldBackupMsgBoxEdit1"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.SetText
      L7_2 = GetS
      L8_2 = 3731
      L7_2, L8_2 = L7_2(L8_2)
      L5_2(L6_2, L7_2, L8_2)
    else
      L5_2 = getglobal
      L6_2 = "WorldBackupMsgBoxEdit1"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.SetText
      L7_2 = GetS
      L8_2 = 3732
      L7_2, L8_2 = L7_2(L8_2)
      L5_2(L6_2, L7_2, L8_2)
    end
  end
  L5_2 = getglobal
  L6_2 = "WorldBackupMsgBox"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.Show
  L5_2(L6_2)
  L5_2 = Snapshot
  L6_2 = L5_2
  L5_2 = L5_2.getSnapshotTexture
  L7_2 = A0_2
  L5_2 = L5_2(L6_2, L7_2)
  L6_2 = getglobal
  L7_2 = "WorldBackupMsgBoxThumb"
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.SetTextureHuires
  L8_2 = L5_2
  L6_2(L7_2, L8_2)
  L6_2 = nil
  WorldBackupMsgBox_CallBack = L6_2
  if A4_2 then
    WorldBackupMsgBox_CallBack = A4_2
  end
end

ShowBackupConfirm = L42_1

function L42_1()
  local L0_2, L1_2
  WorldBackupMsgBox_Mode = L0_2
  L0_2 = nil
  WorldBackupMsgBox_CurBackupInfo = L0_2
  L0_2 = nil
  WorldBackupMsgBox_CallBack = L0_2
end

WorldBackupFrameMsgBox_OnHide = L42_1

function L42_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L0_2 = WorldBackupMsgBox_CallBack
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "WorldBackupMsgBoxEdit1"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.GetText
    L0_2 = L0_2(L1_2)
    L1_2 = WorldBackupMsgBox_CallBack
    L2_2 = "left"
    L3_2 = L0_2
    L1_2(L2_2, L3_2)
    L1_2 = getglobal
    L2_2 = "WorldBackupMsgBox"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    return
  end
  L0_2 = WorldBackupMsgBox_Mode
  if L0_2 == 1 then
    L0_2 = WorldBackupMgr
    L1_2 = L0_2
    L0_2 = L0_2.restoreWorldBackup
    L2_2 = WorldBackupMsgBox_CurBackupInfo
    L0_2 = L0_2(L1_2, L2_2)
    if L0_2 then
      L0_2 = ShowGameTips
      L1_2 = GetS
      L2_2 = 4018
      L1_2 = L1_2(L2_2)
      L2_2 = 3
      L0_2(L1_2, L2_2)
    else
      L0_2 = ShowGameTips
      L1_2 = GetS
      L2_2 = 4019
      L1_2 = L1_2(L2_2)
      L2_2 = 3
      L0_2(L1_2, L2_2)
    end
  else
    L0_2 = WorldBackupMsgBox_Mode
    if L0_2 == 2 then
      L0_2 = WorldBackupMgr
      L1_2 = L0_2
      L0_2 = L0_2.deleteWorldBackup
      L2_2 = WorldBackupMsgBox_CurBackupInfo
      L0_2(L1_2, L2_2)
      L0_2 = isEnableNewLobby
      if L0_2 then
        L0_2 = isEnableNewLobby
        L0_2 = L0_2()
        if L0_2 then
          L0_2 = GetInst
          L1_2 = "UIManager"
          L0_2 = L0_2(L1_2)
          L1_2 = L0_2
          L0_2 = L0_2.GetCtrl
          L2_2 = "MapDetailInfo"
          L3_2 = "uiCtrlOpenList"
          L0_2 = L0_2(L1_2, L2_2, L3_2)
          if L0_2 then
            L2_2 = L0_2
            L1_2 = L0_2.Refresh
            L1_2(L2_2)
          end
          L1_2 = getglobal
          L2_2 = "WorldBackupFrameOrdinaryBackupBtnCheckedBG"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.IsShown
          L1_2 = L1_2(L2_2)
          if L1_2 then
            L1_2 = UpdateBackupSlots
            L1_2()
          else
            L1_2 = getglobal
            L2_2 = "WorldBackupFrameCloudServerBackupBtnCheckedBG"
            L1_2 = L1_2(L2_2)
            L2_2 = L1_2
            L1_2 = L1_2.IsShown
            L1_2 = L1_2(L2_2)
            if L1_2 then
              L1_2 = UpdateCloudServerBackupSlots
              L1_2()
            else
              L1_2 = UpdateOnlineBackupSlots
              L1_2()
              L1_2 = getglobal
              L2_2 = "WorldBackupFrameSlot4"
              L1_2 = L1_2(L2_2)
              L2_2 = L1_2
              L1_2 = L1_2.Hide
              L1_2(L2_2)
            end
          end
      end
      else
        L0_2 = getglobal
        L1_2 = "WorldBackupFrameOrdinaryBackupBtnCheckedBG"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.IsShown
        L0_2 = L0_2(L1_2)
        if L0_2 then
          L0_2 = UpdateBackupSlots
          L0_2()
          L0_2 = UpdateWorld
          L1_2 = WorldBackupMsgBox_CurOwid
          L0_2(L1_2)
        else
          L0_2 = getglobal
          L1_2 = "WorldBackupFrameCloudServerBackupBtnCheckedBG"
          L0_2 = L0_2(L1_2)
          L1_2 = L0_2
          L0_2 = L0_2.IsShown
          L0_2 = L0_2(L1_2)
          if L0_2 then
            L0_2 = UpdateCloudServerBackupSlots
            L0_2()
            L0_2 = UpdateWorld
            L1_2 = WorldBackupMsgBox_CurOwid
            L0_2(L1_2)
          else
            L0_2 = UpdateOnlineBackupSlots
            L0_2()
            L0_2 = getglobal
            L1_2 = "WorldBackupFrameSlot4"
            L0_2 = L0_2(L1_2)
            L1_2 = L0_2
            L0_2 = L0_2.Hide
            L0_2(L1_2)
            L0_2 = OnlineBackupUpdateWorld
            L1_2 = WorldBackupMsgBox_CurOwid
            L0_2(L1_2)
          end
        end
      end
    else
      L0_2 = WorldBackupMsgBox_Mode
      if L0_2 == 3 then
        L0_2 = getglobal
        L1_2 = "WorldBackupMsgBoxEdit1"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.GetText
        L0_2 = L0_2(L1_2)
        L1_2 = CheckFilterString
        L2_2 = L0_2
        L1_2 = L1_2(L2_2)
        if L1_2 then
          return
        end
        L1_2 = getglobal
        L2_2 = "WorldBackupFrameOrdinaryBackupBtn"
        L1_2 = L1_2(L2_2)
        L2_2 = L1_2
        L1_2 = L1_2.IsChecked
        L1_2 = L1_2(L2_2)
        if L1_2 then
          L1_2 = WorldBackupMgr
          L2_2 = L1_2
          L1_2 = L1_2.createWorldBackup
          L3_2 = WorldBackupMsgBox_CurOwid
          L4_2 = L0_2
          L1_2 = L1_2(L2_2, L3_2, L4_2)
          if L1_2 then
            L1_2 = ShowGameTips
            L2_2 = GetS
            L3_2 = 4016
            L2_2 = L2_2(L3_2)
            L3_2 = 3
            L1_2(L2_2, L3_2)
          else
            L1_2 = ShowGameTips
            L2_2 = GetS
            L3_2 = 4017
            L2_2 = L2_2(L3_2)
            L3_2 = 3
            L1_2(L2_2, L3_2)
          end
          L1_2 = isEnableNewLobby
          if L1_2 then
            L1_2 = isEnableNewLobby
            L1_2 = L1_2()
            if L1_2 then
              L1_2 = GetInst
              L2_2 = "UIManager"
              L1_2 = L1_2(L2_2)
              L2_2 = L1_2
              L1_2 = L1_2.GetCtrl
              L3_2 = "MapDetailInfo"
              L4_2 = "uiCtrlOpenList"
              L1_2 = L1_2(L2_2, L3_2, L4_2)
              if L1_2 then
                L3_2 = L1_2
                L2_2 = L1_2.Refresh
                L2_2(L3_2)
              end
              L2_2 = UpdateBackupSlots
              L2_2()
          end
          else
            L1_2 = UpdateBackupSlots
            L1_2()
            L1_2 = UpdateWorld
            L2_2 = WorldBackupMsgBox_CurOwid
            L1_2(L2_2)
          end
        else
          L1_2 = getglobal
          L2_2 = "WorldBackupFrameCloudServerBackupBtnCheckedBG"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.IsShown
          L1_2 = L1_2(L2_2)
          if L1_2 then
            L1_2 = isEnableNewLobby
            if L1_2 then
              L1_2 = isEnableNewLobby
              L1_2 = L1_2()
              if L1_2 then
                L1_2 = GetInst
                L2_2 = "UIManager"
                L1_2 = L1_2(L2_2)
                L2_2 = L1_2
                L1_2 = L1_2.GetCtrl
                L3_2 = "MapDetailInfo"
                L4_2 = "uiCtrlOpenList"
                L1_2 = L1_2(L2_2, L3_2, L4_2)
                if L1_2 then
                  L3_2 = L1_2
                  L2_2 = L1_2.Refresh
                  L2_2(L3_2)
                end
                L2_2 = UpdateCloudServerBackupSlots
                L2_2()
            end
            else
              L1_2 = UpdateCloudServerBackupSlots
              L1_2()
              L1_2 = UpdateWorld
              L2_2 = WorldBackupMsgBox_CurOwid
              L1_2(L2_2)
            end
          else
            L1_2 = WorldBackupMgr
            L2_2 = L1_2
            L1_2 = L1_2.createWorldBackup
            L3_2 = WorldBackupMsgBox_CurOwid
            L4_2 = L0_2
            L5_2 = true
            L1_2 = L1_2(L2_2, L3_2, L4_2, L5_2)
            if L1_2 then
              L1_2 = ShowGameTips
              L2_2 = GetS
              L3_2 = 4016
              L2_2 = L2_2(L3_2)
              L3_2 = 3
              L1_2(L2_2, L3_2)
            else
              L1_2 = ShowGameTips
              L2_2 = GetS
              L3_2 = 4017
              L2_2 = L2_2(L3_2)
              L3_2 = 3
              L1_2(L2_2, L3_2)
            end
            L1_2 = isEnableNewLobby
            if L1_2 then
              L1_2 = isEnableNewLobby
              L1_2 = L1_2()
              if L1_2 then
                L1_2 = GetInst
                L2_2 = "UIManager"
                L1_2 = L1_2(L2_2)
                L2_2 = L1_2
                L1_2 = L1_2.GetCtrl
                L3_2 = "MapDetailInfo"
                L4_2 = "uiCtrlOpenList"
                L1_2 = L1_2(L2_2, L3_2, L4_2)
                if L1_2 then
                  L3_2 = L1_2
                  L2_2 = L1_2.Refresh
                  L2_2(L3_2)
                end
                L2_2 = UpdateOnlineBackupSlots
                L2_2()
            end
            else
              L1_2 = UpdateOnlineBackupSlots
              L1_2()
              L1_2 = OnlineBackupUpdateWorld
              L2_2 = WorldBackupMsgBox_CurOwid
              L1_2(L2_2)
            end
          end
        end
        L1_2 = Log
        L2_2 = "---------Backup Statistics-----------------"
        L1_2(L2_2)
        L1_2 = GetArchiveData
        L1_2 = L1_2()
        L2_2 = 1
        L3_2 = #L1_2
        L4_2 = 1
        for L5_2 = L2_2, L3_2, L4_2 do
          L6_2 = L1_2[L5_2]
          L6_2 = L6_2.info
          L7_2 = L6_2.worldid
          L8_2 = WorldBackupMsgBox_CurOwid
          if L7_2 == L8_2 then
            L7_2 = ns_LongTimeShareMap
            L7_2 = L7_2.set_backup_time
            L8_2 = L6_2
            L7_2(L8_2)
            L7_2 = Log
            L8_2 = "worldInfo.worldid:"
            L9_2 = L6_2.worldid
            L10_2 = "   "
            L11_2 = "WorldBackupMsgBox_CurOwid:"
            L12_2 = WorldBackupMsgBox_CurOwid
            L13_2 = "  worldInfo.worldtype:"
            L14_2 = L6_2.worldtype
            L8_2 = L8_2 .. L9_2 .. L10_2 .. L11_2 .. L12_2 .. L13_2 .. L14_2
            L7_2(L8_2)
            L7_2 = statisticsGameEvent
            L8_2 = 8005
            L9_2 = "%d"
            L10_2 = L6_2.worldtype
            L7_2(L8_2, L9_2, L10_2)
          end
        end
      end
    end
  end
  L0_2 = getglobal
  L1_2 = "WorldBackupMsgBox"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

WorldBackupMsgBoxOkBtn_OnClick = L42_1

function L42_1()
  local L0_2, L1_2
  L0_2 = WorldBackupMsgBoxOkBtn_OnClick
  L0_2()
end

WorldBackupMsgBoxEdit1_OnEnterPressed = L42_1

function L42_1()
  local L0_2, L1_2
  L0_2 = WorldBackupMsgBox_CallBack
  if L0_2 then
    L0_2 = WorldBackupMsgBox_CallBack
    L1_2 = "right"
    L0_2(L1_2)
  end
  L0_2 = getglobal
  L1_2 = "WorldBackupMsgBox"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

WorldBackupMsgBoxCancelBtn_OnClick = L42_1
L42_1 = {}
L43_1 = "authUin"
L44_1 = 0
L42_1[L43_1] = L44_1
L43_1 = "commentObj"
L44_1 = nil
L42_1[L43_1] = L44_1
L43_1 = "nickName"
L42_1[L43_1] = ""
L43_1 = "black_stat"
L44_1 = 0
L42_1[L43_1] = L44_1

function L43_1()
  local L0_2, L1_2
  L0_2 = t_CommentFuncData
  return L0_2
end

Gett_CommentFuncData = L43_1

function L43_1(A0_2, A1_2, A2_2, A3_2, A4_2)
  local L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L5_2 = Log
  L6_2 = "ShowMiniWorksMapDetail:"
  L5_2(L6_2)
  if A0_2 then
    L5_2 = Log
    L6_2 = "Detail: 111"
    L5_2(L6_2)
    if not A1_2 then
      L5_2 = {}
      A1_2 = L5_2
    end
    L5_2 = CreateWorldDescFromMap
    L6_2 = A0_2
    L5_2 = L5_2(L6_2)
    L6_2 = PrintMapInfo
    L7_2 = A0_2
    L6_2(L7_2)
    ArchiveWorldDesc = L5_2
    CurArchiveMap = A0_2
    CurArchiveMapOptions = A1_2
    CurArchiveConnoisseurUin = A2_2
    L6_2 = {}
    L7_2 = ArchiveWorldDesc
    L6_2.ArchiveWorldDesc = L7_2
    L7_2 = CurArchiveMap
    L6_2.CurArchiveMap = L7_2
    L7_2 = CurArchiveConnoisseurUin
    L6_2.CurArchiveConnoisseurUin = L7_2
    L7_2 = CurArchiveMapOptions
    L6_2.CurArchiveMapOptions = L7_2
    L6_2.AppendReportInfo = A3_2
    L6_2.entrance = A4_2
    L7_2 = print
    L8_2 = "####Ping####: ShowMiniWorksMapDetail param "
    L9_2 = A0_2.owid
    if not L9_2 then
      L9_2 = 0
    end
    L7_2(L8_2, L9_2)
    L7_2 = GetInst
    L8_2 = "CommentSystemInterface"
    L7_2 = L7_2(L8_2)
    L8_2 = GetInst
    L9_2 = "MainV2Config"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.isUseMainV2Module
    L10_2 = G_V2LobbyConstants
    L10_2 = L10_2.EUIType
    L10_2 = L10_2.MultiPlayer
    L8_2 = L8_2(L9_2, L10_2)
    if L8_2 then
      L8_2 = GetInst
      L9_2 = "CommentSystemInterfaceNew"
      L8_2 = L8_2(L9_2)
      L7_2 = L8_2
    end
    L9_2 = L7_2
    L8_2 = L7_2.GetNeedShowArchview
    L8_2 = L8_2(L9_2)
    if L8_2 then
      L9_2 = L7_2
      L8_2 = L7_2.CloseShowArchview
      L8_2(L9_2)
    end
    L8_2 = GetInst
    L9_2 = "mainDataMgr"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.AB_newFrameOfPlatform
    L8_2 = L8_2(L9_2)
    if L8_2 then
      L8_2 = GetInst
      L9_2 = "MiniUIManager"
      L8_2 = L8_2(L9_2)
      if L8_2 then
        L8_2 = GetInst
        L9_2 = "MiniUIManager"
        L8_2 = L8_2(L9_2)
        L9_2 = L8_2
        L8_2 = L8_2.GetCtrl
        L10_2 = "ArchiveInfoDetail"
        L8_2 = L8_2(L9_2, L10_2)
        if L8_2 then
          L8_2 = GetInst
          L9_2 = "MiniUIManager"
          L8_2 = L8_2(L9_2)
          L9_2 = L8_2
          L8_2 = L8_2.CloseUI
          L10_2 = "ArchiveInfoDetailAutoGen"
          L8_2(L9_2, L10_2)
        end
      end
      L8_2 = GetInst
      L9_2 = "MiniUIManager"
      L8_2 = L8_2(L9_2)
      L9_2 = L8_2
      L8_2 = L8_2.AddPackage
      L10_2 = {}
      L11_2 = "miniui/miniworld/common"
      L12_2 = "miniui/miniworld/c_hpm_common"
      L13_2 = "miniui/miniworld/c_hpm_commonicon"
      L14_2 = "miniui/miniworld/common_comp"
      L10_2[1] = L11_2
      L10_2[2] = L12_2
      L10_2[3] = L13_2
      L10_2[4] = L14_2
      L8_2(L9_2, L10_2)
      L8_2 = GetInst
      L9_2 = "MiniUIManager"
      L8_2 = L8_2(L9_2)
      L9_2 = L8_2
      L8_2 = L8_2.OpenUI
      L10_2 = "ArchiveInfoDetail"
      L11_2 = "miniui/miniworld/ArchiveInfoDetail"
      L12_2 = "ArchiveInfoDetailAutoGen"
      L13_2 = L6_2
      L8_2(L9_2, L10_2, L11_2, L12_2, L13_2)
    else
      L8_2 = GetInst
      L9_2 = "UIManager"
      L8_2 = L8_2(L9_2)
      L9_2 = L8_2
      L8_2 = L8_2.Open
      L10_2 = "ArchiveInfoFrameEx"
      L11_2 = L6_2
      L8_2(L9_2, L10_2, L11_2)
    end
    L8_2 = SetMiniWorksMapShare_CurrentMap
    L9_2 = A0_2
    L8_2(L9_2)
  end
end

ShowMiniWorksMapDetail = L43_1

function L43_1()
  local L0_2, L1_2
  L0_2 = MiniWorksMapShare_CurrentMap
  if L0_2 then
    L0_2 = ShowMiniWorksMapDetail
    L1_2 = MiniWorksMapShare_CurrentMap
    L0_2(L1_2)
  end
end

ReLoadMiniWorksMapDetail = L43_1
L43_1 = {}
L44_1 = "MINI_MAP_DETAIL_1"
L45_1 = {}
L46_1 = "Close"
L47_1 = "MiniWorksArchiveInfoFrameCloseBtn"
L45_1[L46_1] = L47_1
L46_1 = "PersonInformation"
L47_1 = "MiniWorksArchiveInfoFrameTopHeadBtn"
L45_1[L46_1] = L47_1
L46_1 = "MiniDuplicate"
L47_1 = "MiniWorksArchiveInfoFrameTopCopyUin"
L45_1[L46_1] = L47_1
L46_1 = "Subscribe"
L47_1 = "MiniWorksArchiveInfoFrameTopTakeBtn01"
L45_1[L46_1] = L47_1
L46_1 = "MapReport"
L47_1 = "MiniWorksArchiveInfoFrameTopReportBtn"
L45_1[L46_1] = L47_1
L46_1 = "MapCollect"
L47_1 = "MiniWorksMapCommentBoxIntroduceCollectBtn"
L45_1[L46_1] = L47_1
L46_1 = "MapShare"
L47_1 = "MiniWorksMapCommentBoxIntroduceShareBtn"
L45_1[L46_1] = L47_1
L46_1 = "MapLike"
L47_1 = "MiniWorksMapCommentBoxIntroduceRewardBtn"
L45_1[L46_1] = L47_1
L46_1 = "ConnectButton"
L47_1 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtn"
L45_1[L46_1] = L47_1
L43_1[L44_1] = L45_1

function L44_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L0_2 = "view"
  L1_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L2_2 = "MINI_MAP_DETAIL_1"
  L3_2 = "-"
  L4_2 = L0_2
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L2_2 = "MINI_MAP_Comment_1"
  L3_2 = "-"
  L4_2 = L0_2
  L1_2(L2_2, L3_2, L4_2)
  L1_2 = pairs
  L2_2 = MiniWorksArchiveInfoFrame_StandReportEventTable
  L1_2, L2_2, L3_2 = L1_2(L2_2)
  for L4_2, L5_2 in L1_2, L2_2, L3_2 do
    L6_2 = pairs
    L7_2 = L5_2
    L6_2, L7_2, L8_2 = L6_2(L7_2)
    for L9_2, L10_2 in L6_2, L7_2, L8_2 do
      L11_2 = IsUIFrameShown
      L12_2 = L10_2
      L11_2 = L11_2(L12_2)
      if L11_2 then
        L11_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
        L12_2 = L4_2
        L13_2 = L9_2
        L14_2 = L0_2
        L11_2(L12_2, L13_2, L14_2)
      end
    end
  end
end

MiniWorksArchiveInfoFrame_StandReportViewEvent = L44_1

function L44_1(A0_2, A1_2, A2_2, A3_2)
  local L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L4_2 = "12"
  L5_2 = standReportEvent
  L6_2 = L4_2
  L7_2 = A0_2
  L8_2 = A1_2
  L9_2 = A2_2
  L10_2 = A3_2
  L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
end

MiniWorksArchiveInfoFrame_StandReportSingleEvent = L44_1

function L44_1()
  local L0_2, L1_2
  L0_2 = MiniWorksArchiveInfoFrameCommentMask_OnClick
  L0_2()
  L0_2 = SetMiniWorksBoxsDealMsg
  L1_2 = true
  L0_2(L1_2)
end

MiniWorksArchiveInfoFrame_OnHide = L44_1

function L44_1()
  local L0_2, L1_2
end

MiniWorksArchiveInfoFrame_OnLoad = L44_1

function L44_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = getglobal
  L1_2 = "PlayerCenterFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "MiniWorksArchiveInfoFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetFrameLevel
    L2_2 = 3000
    L0_2(L1_2, L2_2)
  else
    L0_2 = getglobal
    L1_2 = "MiniWorksArchiveInfoFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetFrameLevel
    L2_2 = 2600
    L0_2(L1_2, L2_2)
  end
  L0_2 = {}
  t_CommentList = L0_2
  L0_2 = 0
  CurCommentTime = L0_2
  L0_2 = {}
  t_GoodCommentList = L0_2
  L0_2 = {}
  t_ConnoisseurCommentList = L0_2
  L0_2 = 0
  MiniWorksMapShare_CurrentWid = L0_2
  L0_2 = ArchiveWorldDesc
  if not L0_2 then
    L0_2 = isEnableNewLobby
    if L0_2 then
      L0_2 = isEnableNewLobby
      L0_2 = L0_2()
      if L0_2 then
        L0_2 = GetInst
        L1_2 = "lobbyDataManager"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.GetCurSelectedArchiveData
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2 or L1_2
        if not L0_2 then
          L1_2 = 0
        end
        MiniWorksMapShare_CurrentWid = L1_2
        L1_2 = AccountManager
        L2_2 = L1_2
        L1_2 = L1_2.findWorldDesc
        L3_2 = MiniWorksMapShare_CurrentWid
        L1_2 = L1_2(L2_2, L3_2)
        L2_2 = L1_2.realowneruin
        if not L2_2 then
          L2_2 = 0
        end
        MiniWorksMapShare_CurrentUserUin = L2_2
    end
  end
  else
    L0_2 = ArchiveWorldDesc
    L0_2 = L0_2.worldid
    if not L0_2 then
      L0_2 = 0
    end
    MiniWorksMapShare_CurrentWid = L0_2
    L0_2 = 0
    MiniWorksMapShare_CurrentUserUin = L0_2
    L0_2 = ArchiveWorldDesc
    L0_2 = L0_2.realowneruin
    if not L0_2 then
      L0_2 = 0
    end
    MiniWorksMapShare_CurrentUserUin = L0_2
  end
  L0_2 = getglobal
  L1_2 = "MiniWorksArchiveInfoFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = getglobal
    L1_2 = "MiniWorksSelfCenterProductionPage"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
  L0_2 = SetMiniWorksBoxsDealMsg
  L1_2 = false
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "MiniWorksMapCommentBox"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.setDealMsg
  L2_2 = true
  L0_2(L1_2, L2_2)
  L0_2 = MiniWorksMapInfoIntroduce
  L0_2()
  L0_2 = MiniWorksCommentInfoLayoutComment
  L0_2()
  L0_2 = MiniWorksLoadCommentList
  L0_2()
  L0_2 = UpdateUI_WaterMark
  L1_2 = "MiniWorksArchiveInfoFrameWaterMarkFrameFont"
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "MiniWorksArchiveInfoFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.setUpdateTime
  L2_2 = 1
  L0_2(L1_2, L2_2)
  L0_2 = MiniWorksArchiveInfoFrame_StandReportViewEvent
  L0_2()
end

MiniWorksArchiveInfoFrame_OnShow = L44_1

function L44_1()
  local L0_2, L1_2
  L0_2 = UpdateUI_WaterMark
  L1_2 = "MiniWorksArchiveInfoFrameWaterMarkFrameFont"
  L0_2(L1_2)
end

MiniWorksArchiveInfoFrame_OnUpdate = L44_1

function L44_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2
  L0_2 = GetCurArchiveMapInfo
  L1_2 = "ArchiveWorldDesc"
  L0_2 = L0_2(L1_2)
  ArchiveWorldDesc = L0_2
  L0_2 = ArchiveWorldDesc
  if L0_2 == nil then
    return
  end
  L0_2 = ArchiveWorldDesc
  L0_2 = L0_2.realModel
  L1_2 = t_exhibition
  L2_2 = L1_2
  L1_2 = L1_2.CheckOtherProfileBlackStat
  L3_2 = ArchiveWorldDesc
  L3_2 = L3_2.realowneruin
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopHeadBtnIcon"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetTextureCentrally
    L3_2 = "ui/snap_jubao.png"
    L1_2(L2_2, L3_2)
  else
    L1_2 = AccountManager
    L2_2 = L1_2
    L1_2 = L1_2.getUin
    L1_2 = L1_2(L2_2)
    L2_2 = ArchiveWorldDesc
    L2_2 = L2_2.realowneruin
    if L1_2 == L2_2 then
      L1_2 = HeadCtrl
      L2_2 = L1_2
      L1_2 = L1_2.CurrentHeadIcon
      L3_2 = "MiniWorksArchiveInfoFrameTopHeadBtnIcon"
      L1_2(L2_2, L3_2)
      L1_2 = HeadFrameCtrl
      L2_2 = L1_2
      L1_2 = L1_2.CurrentHeadFrame
      L3_2 = "MiniWorksArchiveInfoFrameTopHeadBtnIconFrame"
      L1_2(L2_2, L3_2)
    else
      L1_2 = ArchiveWorldDesc
      L1_2 = L1_2.realAVT
      if L1_2 ~= nil then
        L1_2 = ArchiveWorldDesc
        L1_2 = L1_2.realAVT
        if L1_2 ~= "" then
          L1_2 = JSON
          L2_2 = L1_2
          L1_2 = L1_2.decode
          L3_2 = ArchiveWorldDesc
          L3_2 = L3_2.realAVT
          L1_2 = L1_2(L2_2, L3_2)
          L2_2 = HeadCtrl
          L3_2 = L2_2
          L2_2 = L2_2.SetPlayerHead
          L4_2 = "MiniWorksArchiveInfoFrameTopHeadBtnIcon"
          L5_2 = 3
          L6_2 = L1_2
          L2_2(L3_2, L4_2, L5_2, L6_2)
      end
      else
        L1_2 = HeadCtrl
        L2_2 = L1_2
        L1_2 = L1_2.SetPlayerHead
        L3_2 = "MiniWorksArchiveInfoFrameTopHeadBtnIcon"
        L4_2 = 2
        L5_2 = L0_2
        L1_2(L2_2, L3_2, L4_2, L5_2)
      end
      L1_2 = HeadFrameCtrl
      L2_2 = L1_2
      L1_2 = L1_2.SetPlayerheadFrameName
      L3_2 = "MiniWorksArchiveInfoFrameTopHeadBtnIconFrame"
      L4_2 = ArchiveWorldDesc
      L4_2 = L4_2.ownerIconFrame
      L1_2(L2_2, L3_2, L4_2)
    end
  end
  if L0_2 then
    L1_2 = MapRewardClass
    L2_2 = L1_2
    L1_2 = L1_2.SetHeadIcon
    L3_2 = "ui/roleicons/"
    L4_2 = L0_2
    L5_2 = ".png"
    L3_2 = L3_2 .. L4_2 .. L5_2
    L1_2(L2_2, L3_2)
  end
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getUin
  L1_2 = L1_2(L2_2)
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.realowneruin
  if L1_2 == L2_2 then
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopLinkName"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopName"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopName"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetText
    L3_2 = ReplaceFilterString
    L4_2 = ArchiveWorldDesc
    L4_2 = L4_2.realNickName
    L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L3_2(L4_2)
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopReportBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksMapCommentBoxIntroduceCollectBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  else
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopName"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopLinkName"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopLinkName"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.SetText
    L3_2 = ReplaceFilterString
    L4_2 = ArchiveWorldDesc
    L4_2 = L4_2.realNickName
    L3_2 = L3_2(L4_2)
    L4_2 = 61
    L5_2 = 69
    L6_2 = 70
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksArchiveInfoFrameTopReportBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
    L1_2 = getglobal
    L2_2 = "MiniWorksMapCommentBoxIntroduceCollectBtn"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Show
    L1_2(L2_2)
  end
  L1_2 = getShortUin
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.realowneruin
  L1_2 = L1_2(L2_2)
  L2_2 = ""
  L3_2 = L1_2
  L2_2 = L2_2 .. L3_2
  if L1_2 == 1002 then
    L3_2 = L2_2
    L4_2 = GetS
    L5_2 = 6065
    L4_2 = L4_2(L5_2)
    L2_2 = L3_2 .. L4_2
  end
  L3_2 = getglobal
  L4_2 = "MiniWorksArchiveInfoFrameTopMini"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetText
  L5_2 = "("
  L6_2 = L2_2
  L7_2 = ")"
  L5_2 = L5_2 .. L6_2 .. L7_2
  L3_2(L4_2, L5_2)
  L3_2 = CurArchiveMap
  if L3_2 then
    L3_2 = getglobal
    L4_2 = "MiniWorksMapCommentBoxIntroduceMapName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = ReplaceFilterString
    L6_2 = CurArchiveMap
    L6_2 = L6_2.name
    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L5_2(L6_2)
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
  else
    L3_2 = getglobal
    L4_2 = "MiniWorksMapCommentBoxIntroduceMapName"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = ""
    L3_2(L4_2, L5_2)
  end
  L3_2 = ArchiveWorldDesc
  L3_2 = L3_2.memo
  if L3_2 == "" then
    L3_2 = getglobal
    L4_2 = "MiniWorksMapCommentBoxIntroduceInfo"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = GetS
    L6_2 = 178
    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L5_2(L6_2)
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
  else
    L3_2 = getglobal
    L4_2 = "MiniWorksMapCommentBoxIntroduceInfo"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.SetText
    L5_2 = ReplaceFilterString
    L6_2 = ArchiveWorldDesc
    L6_2 = L6_2.memo
    L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L5_2(L6_2)
    L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
  end
  L3_2 = CurArchiveMap
  if L3_2 then
    L3_2 = getglobal
    L4_2 = "MiniWorksMapCommentBoxIntroduceDownIcon"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "MiniWorksMapCommentBoxIntroduceDown"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
    L3_2 = CurArchiveMap
    L3_2 = L3_2.download_count
    if not L3_2 then
      L3_2 = 0
    end
    L4_2 = lang_show_as_K
    L4_2 = L4_2()
    if L4_2 and 1000 < L3_2 then
      L4_2 = getglobal
      L5_2 = "MiniWorksMapCommentBoxIntroduceDown"
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.SetText
      L6_2 = string
      L6_2 = L6_2.format
      L7_2 = "%0.1f"
      L8_2 = L3_2 / 1000
      L6_2 = L6_2(L7_2, L8_2)
      L7_2 = "K"
      L6_2 = L6_2 .. L7_2
      L4_2(L5_2, L6_2)
    elseif 10000 < L3_2 then
      L4_2 = getglobal
      L5_2 = "MiniWorksMapCommentBoxIntroduceDown"
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.SetText
      L6_2 = string
      L6_2 = L6_2.format
      L7_2 = "%0.1f"
      L8_2 = L3_2 / 10000
      L6_2 = L6_2(L7_2, L8_2)
      L7_2 = GetS
      L8_2 = 3841
      L7_2 = L7_2(L8_2)
      L6_2 = L6_2 .. L7_2
      L4_2(L5_2, L6_2)
    else
      L4_2 = getglobal
      L5_2 = "MiniWorksMapCommentBoxIntroduceDown"
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.SetText
      L6_2 = tostring
      L7_2 = L3_2
      L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L6_2(L7_2)
      L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
    end
  else
    L3_2 = getglobal
    L4_2 = "MiniWorksMapCommentBoxIntroduceDownIcon"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "MiniWorksMapCommentBoxIntroduceDown"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
  end
  L3_2 = CurArchiveMap
  if L3_2 then
    L3_2 = CurArchiveMap
    L3_2 = L3_2.play_cc
    if L3_2 then
      goto lbl_296
    end
  end
  L3_2 = 0
  ::lbl_296::
  L4_2 = getglobal
  L5_2 = "MiniWorksMapCommentBoxIntroducePlayCount"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.SetText
  L6_2 = L3_2 or L6_2
  if not L3_2 then
    L6_2 = 0
  end
  L4_2(L5_2, L6_2)
  L4_2 = CurArchiveMap
  if L4_2 then
    L4_2 = CurArchiveMap
    L4_2 = L4_2.push_up3
    if L4_2 then
      L4_2 = CurArchiveMap
      L4_2 = L4_2.push_up3
      if 0 < L4_2 then
        L4_2 = getglobal
        L5_2 = "MiniWorksMapCommentBoxIntroduceLikeIcon"
        L4_2 = L4_2(L5_2)
        L5_2 = L4_2
        L4_2 = L4_2.Show
        L4_2(L5_2)
        L4_2 = getglobal
        L5_2 = "MiniWorksMapCommentBoxIntroduceLike"
        L4_2 = L4_2(L5_2)
        L5_2 = L4_2
        L4_2 = L4_2.Show
        L4_2(L5_2)
        L4_2 = getglobal
        L5_2 = "MiniWorksMapCommentBoxIntroduceLike"
        L4_2 = L4_2(L5_2)
        L5_2 = L4_2
        L4_2 = L4_2.SetText
        L6_2 = GetS
        L7_2 = 1336
        L8_2 = CurArchiveMap
        L8_2 = L8_2.push_up3
        L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L6_2(L7_2, L8_2)
        L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
    end
  end
  else
    L4_2 = getglobal
    L5_2 = "MiniWorksMapCommentBoxIntroduceLikeIcon"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Hide
    L4_2(L5_2)
    L4_2 = getglobal
    L5_2 = "MiniWorksMapCommentBoxIntroduceLike"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Hide
    L4_2(L5_2)
  end
  L4_2 = getglobal
  L5_2 = "MiniWorksMapCommentBoxIntroduceLabelIcon"
  L4_2 = L4_2(L5_2)
  L5_2 = getglobal
  L6_2 = "MiniWorksMapCommentBoxIntroduceLabelName"
  L5_2 = L5_2(L6_2)
  L6_2 = ArchiveWorldDesc
  L6_2 = L6_2.gameLabel
  if L6_2 == 0 then
    L7_2 = GetLabel2Owtype
    L8_2 = ArchiveWorldDesc
    L8_2 = L8_2.worldtype
    L7_2 = L7_2(L8_2)
    L6_2 = L7_2
  end
  L7_2 = SetRoomTag
  L8_2 = L4_2
  L9_2 = L5_2
  L10_2 = L6_2
  L7_2(L8_2, L9_2, L10_2)
  L7_2 = getglobal
  L8_2 = "MiniWorksFrame"
  L7_2 = L7_2(L8_2)
  L8_2 = L7_2
  L7_2 = L7_2.IsShown
  L7_2 = L7_2(L8_2)
  if not L7_2 then
    L7_2 = getglobal
    L8_2 = "MiniWorksArchiveInfoFrame"
    L7_2 = L7_2(L8_2)
    L8_2 = L7_2
    L7_2 = L7_2.IsShown
    L7_2 = L7_2(L8_2)
    if not L7_2 then
      goto lbl_388
    end
  end
  L7_2 = CurArchiveMap
  if L7_2 then
    L7_2 = GetMapThumbnail
    L8_2 = CurArchiveMap
    L9_2 = "MiniWorksMapCommentBoxIntroducePic"
    L7_2(L8_2, L9_2)
  else
    ::lbl_388::
    L7_2 = Snapshot
    L8_2 = L7_2
    L7_2 = L7_2.getSnapshotTexture
    L9_2 = ArchiveWorldDesc
    L9_2 = L9_2.worldid
    L7_2 = L7_2(L8_2, L9_2)
    L8_2 = getglobal
    L9_2 = "MiniWorksMapCommentBoxIntroducePic"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.SetTextureHuires
    L10_2 = L7_2
    L8_2(L9_2, L10_2)
  end
  L7_2 = getglobal
  L8_2 = "MiniWorksMapCommentBoxIntroduceGrade"
  L7_2 = L7_2(L8_2)
  L8_2 = SetArchiveGradeUI
  L9_2 = L7_2
  L10_2 = ArchiveWorldDesc
  L10_2 = L10_2.creditfloat
  if not L10_2 then
    L10_2 = 3
  end
  L8_2(L9_2, L10_2)
  L8_2 = tostring
  L9_2 = ArchiveWorldDesc
  L9_2 = L9_2.shareVersion
  L8_2 = L8_2(L9_2)
  L9_2 = os
  L9_2 = L9_2.date
  L10_2 = "%Y-%m-%d    %H:%M:%S"
  L11_2 = L8_2
  L9_2 = L9_2(L10_2, L11_2)
  L8_2 = L9_2
  L9_2 = getglobal
  L10_2 = "MiniWorksMapCommentBoxIntroduceTime"
  L9_2 = L9_2(L10_2)
  L10_2 = L9_2
  L9_2 = L9_2.SetText
  L11_2 = L8_2
  L9_2(L10_2, L11_2)
  L9_2 = getglobal
  L10_2 = "MiniWorksFrame"
  L9_2 = L9_2(L10_2)
  L10_2 = L9_2
  L9_2 = L9_2.IsShown
  L9_2 = L9_2(L10_2)
  if not L9_2 then
    L9_2 = getglobal
    L10_2 = "MiniWorksArchiveInfoFrame"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.IsShown
    L9_2 = L9_2(L10_2)
    if not L9_2 then
      goto lbl_478
    end
  end
  L9_2 = CurArchiveMap
  if L9_2 then
    L9_2 = CurArchiveMap
    L9_2 = L9_2.fromHttp
    if not L9_2 then
      L9_2 = getglobal
      L10_2 = "MiniWorksMapCommentBoxIntroduceCollectBtn"
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Show
      L9_2(L10_2)
      L9_2 = IsMapCollected
      L10_2 = CurArchiveMap
      L10_2 = L10_2.owid
      L9_2 = L9_2(L10_2)
      if L9_2 then
        L9_2 = getglobal
        L10_2 = "MiniWorksMapCommentBoxIntroduceCollectBtnIcon"
        L9_2 = L9_2(L10_2)
        L10_2 = L9_2
        L9_2 = L9_2.SetTexUV
        L11_2 = "icon_like_h"
        L9_2(L10_2, L11_2)
      else
        L9_2 = getglobal
        L10_2 = "MiniWorksMapCommentBoxIntroduceCollectBtnIcon"
        L9_2 = L9_2(L10_2)
        L10_2 = L9_2
        L9_2 = L9_2.SetTexUV
        L11_2 = "icon_like_n"
        L9_2(L10_2, L11_2)
      end
    else
      L9_2 = getglobal
      L10_2 = "MiniWorksMapCommentBoxIntroduceCollectBtn"
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Hide
      L9_2(L10_2)
    end
  else
    ::lbl_478::
    L9_2 = getglobal
    L10_2 = "MiniWorksMapCommentBoxIntroduceCollectBtn"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.Hide
    L9_2(L10_2)
  end
  L9_2 = getglobal
  L10_2 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtn"
  L9_2 = L9_2(L10_2)
  L10_2 = L9_2
  L9_2 = L9_2.Show
  L9_2(L10_2)
  L9_2 = CurArchiveMap
  L9_2 = L9_2.display_rank
  if L9_2 == 2 then
    L9_2 = getglobal
    L10_2 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtn"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.Show
    L9_2(L10_2)
    L9_2 = getglobal
    L10_2 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtnNormal"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.SetGray
    L11_2 = false
    L9_2(L10_2, L11_2)
    L9_2 = getglobal
    L10_2 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtnPushedBG"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.SetGray
    L11_2 = false
    L9_2(L10_2, L11_2)
  else
    L9_2 = getglobal
    L10_2 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtn"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.Show
    L9_2(L10_2)
    L9_2 = getglobal
    L10_2 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtnNormal"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.SetGray
    L11_2 = false
    L9_2(L10_2, L11_2)
    L9_2 = getglobal
    L10_2 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtnPushedBG"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.SetGray
    L11_2 = false
    L9_2(L10_2, L11_2)
  end
  L9_2 = CurArchiveMap
  L9_2 = L9_2.worldtype
  if L9_2 == 9 then
    L9_2 = getglobal
    L10_2 = "MiniWorksArchiveInfoFrameTopFilterRoomOWBtn"
    L9_2 = L9_2(L10_2)
    L10_2 = L9_2
    L9_2 = L9_2.Hide
    L9_2(L10_2)
  end
  L9_2 = getglobal
  L10_2 = "MiniWorksArchiveInfoFrameTopTakeBtn01"
  L9_2 = L9_2(L10_2)
  L10_2 = getglobal
  L11_2 = "MiniWorksArchiveInfoFrameTopTakeBtn02"
  L10_2 = L10_2(L11_2)
  L12_2 = L9_2
  L11_2 = L9_2.Hide
  L11_2(L12_2)
  L12_2 = L10_2
  L11_2 = L10_2.Hide
  L11_2(L12_2)
  L11_2 = GetMyUin
  L11_2 = L11_2()
  if L1_2 == L11_2 then
  else
    L11_2 = ArchiveWorldDesc
    L11_2 = L11_2.ownerIconParts
    if L11_2 == 2 then
      L11_2 = 0
      L12_2 = 0
      L13_2 = false
      L14_2 = MiniworksGetSubscribeStateByUin
      L15_2 = L1_2
      L14_2, L15_2, L16_2 = L14_2(L15_2)
      L12_2 = L16_2
      L11_2 = L15_2
      L13_2 = L14_2
      L14_2 = tonumber
      L15_2 = string
      L15_2 = L15_2.sub
      L16_2 = getglobal
      L17_2 = "MiniWorksArchiveInfoFrameTopMini"
      L16_2 = L16_2(L17_2)
      L17_2 = L16_2
      L16_2 = L16_2.GetText
      L16_2 = L16_2(L17_2)
      L17_2 = 2
      L18_2 = -2
      L15_2, L16_2, L17_2, L18_2 = L15_2(L16_2, L17_2, L18_2)
      L14_2 = L14_2(L15_2, L16_2, L17_2, L18_2)
      if not L14_2 then
        L14_2 = 0
      end
      L15_2 = CanFollowPlayer
      L16_2 = L14_2
      L15_2 = L15_2(L16_2)
      if L15_2 then
        L16_2 = L9_2
        L15_2 = L9_2.Show
        L15_2(L16_2)
        L16_2 = L10_2
        L15_2 = L10_2.Hide
        L15_2(L16_2)
      else
        L16_2 = L9_2
        L15_2 = L9_2.Hide
        L15_2(L16_2)
        L16_2 = L10_2
        L15_2 = L10_2.Show
        L15_2(L16_2)
      end
    end
  end
  L11_2 = getglobal
  L12_2 = "MiniWorksArchiveInfoFrameTopFuncBtn"
  L11_2 = L11_2(L12_2)
  L12_2 = CurArchiveMap
  if L12_2 then
    L13_2 = L11_2
    L12_2 = L11_2.Show
    L12_2(L13_2)
    L12_2 = UpdateFuncBtnDownloadState
    L13_2 = L11_2
    L14_2 = CurArchiveMap
    L15_2 = "MiniWorksArchiveInfoFrame"
    L12_2(L13_2, L14_2, L15_2)
  else
    L12_2 = L11_2
    L12_2()
  end
  L12_2 = MapIntroduceDeleteOldTranslation
  L12_2()
  L12_2 = if_open_google_translate_worker_shop
  L12_2 = L12_2()
  if L12_2 then
    L12_2 = getglobal
    L13_2 = "MiniWorksMapCommentBoxIntroduceTranslateBtn"
    L12_2 = L12_2(L13_2)
    L13_2 = L12_2
    L12_2 = L12_2.Show
    L12_2(L13_2)
  else
    L12_2 = getglobal
    L13_2 = "MiniWorksMapCommentBoxIntroduceTranslateBtn"
    L12_2 = L12_2(L13_2)
    L13_2 = L12_2
    L12_2 = L12_2.Hide
    L12_2(L13_2)
  end
  L12_2 = getglobal
  L13_2 = "MiniWorksMapCommentBoxIntroduceRewardBtn"
  L12_2 = L12_2(L13_2)
  L13_2 = L12_2
  L12_2 = L12_2.Disable
  L12_2(L13_2)
  L12_2 = getglobal
  L13_2 = "MiniWorksMapCommentBoxIntroduceRewardBtn"
  L12_2 = L12_2(L13_2)
  L13_2 = L12_2
  L12_2 = L12_2.SetGray
  L14_2 = false
  L12_2(L13_2, L14_2)
  L12_2 = getglobal
  L13_2 = "MiniWorksMapCommentBoxIntroduceRewardIcon"
  L12_2 = L12_2(L13_2)
  L13_2 = L12_2
  L12_2 = L12_2.Hide
  L12_2(L13_2)
  L12_2 = getglobal
  L13_2 = "MiniWorksMapCommentBoxIntroduceRewardNum"
  L12_2 = L12_2(L13_2)
  L13_2 = L12_2
  L12_2 = L12_2.Hide
  L12_2(L13_2)
  L12_2 = MapRewardClass
  L13_2 = UpdateWorksArchiveInfoReward
  L12_2.RequestRewardCallBack = L13_2
  L12_2 = ArchiveWorldDesc
  L12_2 = L12_2.fromowid
  if not L12_2 then
    L12_2 = ArchiveWorldDesc
    L12_2 = L12_2.worldid
  end
  L13_2 = CurArchiveMap
  if L13_2 then
    L13_2 = CurArchiveMap
    L13_2 = L13_2.total
    if L13_2 then
      L13_2 = MapRewardClass
      L14_2 = L13_2
      L13_2 = L13_2.SetMapTotlaScore
      L15_2 = CurArchiveMap
      L15_2 = L15_2.total
      L16_2 = CurArchiveMap
      L16_2 = L16_2.owid
      L13_2(L14_2, L15_2, L16_2)
    end
  end
  L13_2 = MapRewardClass
  L14_2 = L13_2
  L13_2 = L13_2.SetMapsReward
  L15_2 = L12_2
  L16_2 = ArchiveWorldDesc
  L16_2 = L16_2.realowneruin
  L17_2 = ArchiveWorldDesc
  L17_2 = L17_2.realNickName
  L18_2 = ArchiveWorldDesc
  L18_2 = L18_2.ownerIconFrame
  L13_2(L14_2, L15_2, L16_2, L17_2, L18_2)
  if 100 <= L6_2 then
    L13_2 = ArchiveWorldDesc
    L13_2 = L13_2.OpenCode
    if L13_2 then
      L13_2 = ArchiveWorldDesc
      L13_2 = L13_2.OpenCode
      if L13_2 == 1 then
        L13_2 = getglobal
        L14_2 = "MiniWorksMapCommentBoxIntroduceCodeBtn"
        L13_2 = L13_2(L14_2)
        L14_2 = L13_2
        L13_2 = L13_2.Show
        L13_2(L14_2)
    end
  end
  else
    L13_2 = getglobal
    L14_2 = "MiniWorksMapCommentBoxIntroduceCodeBtn"
    L13_2 = L13_2(L14_2)
    L14_2 = L13_2
    L13_2 = L13_2.Hide
    L13_2(L14_2)
  end
  L13_2 = getglobal
  L14_2 = "MiniWorksMapCommentBoxIntroduceTraceBtn"
  L13_2 = L13_2(L14_2)
  L14_2 = L13_2
  L13_2 = L13_2.Hide
  L13_2(L14_2)
  L13_2 = {}
  L14_2 = 34407
  L15_2 = 34406
  L13_2[1] = L14_2
  L13_2[2] = L15_2
  L14_2 = CurArchiveMap
  L14_2 = L14_2.temptype
  L14_2 = L13_2[L14_2]
  if L14_2 then
    L15_2 = GetS
    L16_2 = L14_2
    L15_2 = L15_2(L16_2)
    if L15_2 then
      goto lbl_721
    end
  end
  L15_2 = ""
  ::lbl_721::
  L16_2 = getglobal
  L17_2 = "MiniWorksMapCommentBoxIntroduceTempTypeTagText"
  L16_2 = L16_2(L17_2)
  L17_2 = L16_2
  L16_2 = L16_2.SetText
  L18_2 = L15_2
  L16_2(L17_2, L18_2)
  L16_2 = getglobal
  L17_2 = "MiniWorksMapCommentBoxIntroduceTempTypeTagText"
  L16_2 = L16_2(L17_2)
  L17_2 = L16_2
  L16_2 = L16_2.Show
  L16_2(L17_2)
  L16_2 = CurArchiveMap
  if L16_2 then
    L16_2 = CurArchiveMap
    L16_2 = L16_2.temptype
    if L16_2 then
      L16_2 = CurArchiveMap
      L16_2 = L16_2.temptype
      if 0 < L16_2 then
        L16_2 = ArchiveWorldDesc
        L16_2 = L16_2.worldtype
        if L16_2 ~= 9 then
          L16_2 = getglobal
          L17_2 = "MiniWorksMapCommentBoxIntroduceTempTypeTag"
          L16_2 = L16_2(L17_2)
          L17_2 = L16_2
          L16_2 = L16_2.Show
          L16_2(L17_2)
      end
    end
  end
  else
    L16_2 = getglobal
    L17_2 = "MiniWorksMapCommentBoxIntroduceTempTypeTag"
    L16_2 = L16_2(L17_2)
    L17_2 = L16_2
    L16_2 = L16_2.Hide
    L16_2(L17_2)
  end
end

MiniWorksMapInfoIntroduce = L44_1

function L44_1()
  local L0_2, L1_2, L2_2
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetCtrl
  L2_2 = "ArchiveInfoFrameEx"
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L0_2 = GetInst
    L1_2 = "UIManager"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.GetCtrl
    L2_2 = "ArchiveInfoFrameEx"
    L0_2 = L0_2(L1_2, L2_2)
    L1_2 = L0_2
    L0_2 = L0_2.UpdateWorksArchiveInfoReward
    L0_2(L1_2)
  end
end

UpdateWorksArchiveInfoReward = L44_1

function L44_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2
  L2_2 = GetInst
  L3_2 = "UIManager"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetCtrl
  L4_2 = "ArchiveInfoFrameEx"
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "ArchiveInfoFrameEx"
    L2_2 = L2_2(L3_2, L4_2)
    L3_2 = L2_2
    L2_2 = L2_2.UpdateArchiveInfoCollectBtnState
    L4_2 = A0_2
    L5_2 = A1_2
    L2_2(L3_2, L4_2, L5_2)
  end
end

UpdateArchiveInfoCollectBtnState = L44_1

function L44_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = GetInst
  L3_2 = "UIManager"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetCtrl
  L4_2 = "ArchiveInfoFrameEx"
  L5_2 = "uiCtrlOpenList"
  L2_2 = L2_2(L3_2, L4_2, L5_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "ArchiveInfoFrameEx"
    L2_2 = L2_2(L3_2, L4_2)
    L3_2 = L2_2
    L2_2 = L2_2.InitArchiveInfoLikeBtnIconState
    L4_2 = A0_2
    L5_2 = A1_2
    L2_2(L3_2, L4_2, L5_2)
  else
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "MapDetailInfo"
    L5_2 = "uiCtrlOpenList"
    L2_2 = L2_2(L3_2, L4_2, L5_2)
    if L2_2 then
      L2_2 = GetInst
      L3_2 = "UIManager"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.GetCtrl
      L4_2 = "MapDetailInfo"
      L2_2 = L2_2(L3_2, L4_2)
      L3_2 = L2_2
      L2_2 = L2_2.InitArchiveInfoLikeBtnIconState
      L4_2 = A0_2
      L5_2 = A1_2
      L2_2(L3_2, L4_2, L5_2)
    end
  end
  if A0_2 ~= nil and A1_2 ~= nil then
    L2_2 = SandboxLua
    L2_2 = L2_2.eventDispatcher
    L3_2 = L2_2
    L2_2 = L2_2.Emit
    L4_2 = nil
    L5_2 = "INIT_LIKESTATE"
    L6_2 = MNSandbox
    L6_2 = L6_2.SandboxContext
    L6_2 = L6_2()
    L7_2 = L6_2
    L6_2 = L6_2.SetData_Bool
    L8_2 = "like"
    L9_2 = A0_2
    L6_2 = L6_2(L7_2, L8_2, L9_2)
    L7_2 = L6_2
    L6_2 = L6_2.SetData_Bool
    L8_2 = "dislike"
    L9_2 = A1_2
    L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2, L8_2, L9_2)
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  else
    L2_2 = SandboxLua
    L2_2 = L2_2.eventDispatcher
    L3_2 = L2_2
    L2_2 = L2_2.Emit
    L4_2 = nil
    L5_2 = "INIT_LIKESTATE"
    L6_2 = MNSandbox
    L6_2 = L6_2.SandboxContext
    L6_2, L7_2, L8_2, L9_2 = L6_2()
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  end
end

InitArchiveInfoLikeBtnIconState = L44_1

function L44_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = GetInst
  L3_2 = "UIManager"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetCtrl
  L4_2 = "ArchiveInfoFrameEx"
  L5_2 = "uiCtrlOpenList"
  L2_2 = L2_2(L3_2, L4_2, L5_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "ArchiveInfoFrameEx"
    L2_2 = L2_2(L3_2, L4_2)
    L3_2 = L2_2
    L2_2 = L2_2.AddLikeMap
    L4_2 = A0_2
    L5_2 = A1_2
    L2_2(L3_2, L4_2, L5_2)
  else
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "MapDetailInfo"
    L5_2 = "uiCtrlOpenList"
    L2_2 = L2_2(L3_2, L4_2, L5_2)
    if L2_2 then
      L2_2 = GetInst
      L3_2 = "UIManager"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.GetCtrl
      L4_2 = "MapDetailInfo"
      L2_2 = L2_2(L3_2, L4_2)
      L3_2 = L2_2
      L2_2 = L2_2.AddLikeMap
      L4_2 = A0_2
      L5_2 = A1_2
      L2_2(L3_2, L4_2, L5_2)
    end
  end
  L2_2 = SandboxLua
  L2_2 = L2_2.eventDispatcher
  L3_2 = L2_2
  L2_2 = L2_2.Emit
  L4_2 = nil
  L5_2 = "ADD_LIKE"
  L6_2 = MNSandbox
  L6_2 = L6_2.SandboxContext
  L6_2 = L6_2()
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "like_count"
  L9_2 = A0_2
  L6_2 = L6_2(L7_2, L8_2, L9_2)
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "dislike_count"
  L9_2 = A1_2
  L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2, L8_2, L9_2)
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
end

ArchiveInfoAddLikeMap = L44_1

function L44_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = GetInst
  L3_2 = "UIManager"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetCtrl
  L4_2 = "ArchiveInfoFrameEx"
  L5_2 = "uiCtrlOpenList"
  L2_2 = L2_2(L3_2, L4_2, L5_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "ArchiveInfoFrameEx"
    L2_2 = L2_2(L3_2, L4_2)
    L3_2 = L2_2
    L2_2 = L2_2.CancelLikeMap
    L4_2 = A0_2
    L5_2 = A1_2
    L2_2(L3_2, L4_2, L5_2)
  else
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "MapDetailInfo"
    L5_2 = "uiCtrlOpenList"
    L2_2 = L2_2(L3_2, L4_2, L5_2)
    if L2_2 then
      L2_2 = GetInst
      L3_2 = "UIManager"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.GetCtrl
      L4_2 = "MapDetailInfo"
      L2_2 = L2_2(L3_2, L4_2)
      L3_2 = L2_2
      L2_2 = L2_2.CancelLikeMap
      L4_2 = A0_2
      L5_2 = A1_2
      L2_2(L3_2, L4_2, L5_2)
    end
  end
  L2_2 = SandboxLua
  L2_2 = L2_2.eventDispatcher
  L3_2 = L2_2
  L2_2 = L2_2.Emit
  L4_2 = nil
  L5_2 = "CANCEL_LIKE"
  L6_2 = MNSandbox
  L6_2 = L6_2.SandboxContext
  L6_2 = L6_2()
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "like_count"
  L9_2 = A0_2
  L6_2 = L6_2(L7_2, L8_2, L9_2)
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "dislike_count"
  L9_2 = A1_2
  L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2, L8_2, L9_2)
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
end

ArchiveInfoCancelLikeMap = L44_1

function L44_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = GetInst
  L3_2 = "UIManager"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetCtrl
  L4_2 = "ArchiveInfoFrameEx"
  L5_2 = "uiCtrlOpenList"
  L2_2 = L2_2(L3_2, L4_2, L5_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "ArchiveInfoFrameEx"
    L2_2 = L2_2(L3_2, L4_2)
    L3_2 = L2_2
    L2_2 = L2_2.AddDislikeMap
    L4_2 = A0_2
    L5_2 = A1_2
    L2_2(L3_2, L4_2, L5_2)
  else
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "MapDetailInfo"
    L5_2 = "uiCtrlOpenList"
    L2_2 = L2_2(L3_2, L4_2, L5_2)
    if L2_2 then
      L2_2 = GetInst
      L3_2 = "UIManager"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.GetCtrl
      L4_2 = "MapDetailInfo"
      L2_2 = L2_2(L3_2, L4_2)
      L3_2 = L2_2
      L2_2 = L2_2.AddDislikeMap
      L4_2 = A0_2
      L5_2 = A1_2
      L2_2(L3_2, L4_2, L5_2)
    end
  end
  L2_2 = SandboxLua
  L2_2 = L2_2.eventDispatcher
  L3_2 = L2_2
  L2_2 = L2_2.Emit
  L4_2 = nil
  L5_2 = "ADD_DISLIKE"
  L6_2 = MNSandbox
  L6_2 = L6_2.SandboxContext
  L6_2 = L6_2()
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "like_count"
  L9_2 = A0_2
  L6_2 = L6_2(L7_2, L8_2, L9_2)
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "dislike_count"
  L9_2 = A1_2
  L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2, L8_2, L9_2)
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
end

ArchiveInfoAddDislikeMap = L44_1

function L44_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = GetInst
  L3_2 = "UIManager"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetCtrl
  L4_2 = "ArchiveInfoFrameEx"
  L5_2 = "uiCtrlOpenList"
  L2_2 = L2_2(L3_2, L4_2, L5_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "ArchiveInfoFrameEx"
    L2_2 = L2_2(L3_2, L4_2)
    L3_2 = L2_2
    L2_2 = L2_2.CancelDislikeMap
    L4_2 = A0_2
    L5_2 = A1_2
    L2_2(L3_2, L4_2, L5_2)
  else
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "MapDetailInfo"
    L5_2 = "uiCtrlOpenList"
    L2_2 = L2_2(L3_2, L4_2, L5_2)
    if L2_2 then
      L2_2 = GetInst
      L3_2 = "UIManager"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.GetCtrl
      L4_2 = "MapDetailInfo"
      L2_2 = L2_2(L3_2, L4_2)
      L3_2 = L2_2
      L2_2 = L2_2.CancelDislikeMap
      L4_2 = A0_2
      L5_2 = A1_2
      L2_2(L3_2, L4_2, L5_2)
    end
  end
  L2_2 = SandboxLua
  L2_2 = L2_2.eventDispatcher
  L3_2 = L2_2
  L2_2 = L2_2.Emit
  L4_2 = nil
  L5_2 = "CANCEL_DISLIKE"
  L6_2 = MNSandbox
  L6_2 = L6_2.SandboxContext
  L6_2 = L6_2()
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "like_count"
  L9_2 = A0_2
  L6_2 = L6_2(L7_2, L8_2, L9_2)
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "dislike_count"
  L9_2 = A1_2
  L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2, L8_2, L9_2)
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
end

ArchiveInfoCancelDislikeMap = L44_1

function L44_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = tonumber
  L3_2 = A1_2
  L2_2 = L2_2(L3_2)
  A1_2 = L2_2
  if not A1_2 then
    return
  end
  L2_2 = GetInst
  L3_2 = "UIManager"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetCtrl
  L4_2 = "ArchiveInfoFrameEx"
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.GetCtrl
    L4_2 = "ArchiveInfoFrameEx"
    L2_2 = L2_2(L3_2, L4_2)
    L3_2 = L2_2
    L2_2 = L2_2.UpdataShareCountMap
    L4_2 = A0_2
    L5_2 = A1_2
    L2_2(L3_2, L4_2, L5_2)
  end
  L2_2 = SandboxLua
  L2_2 = L2_2.eventDispatcher
  L3_2 = L2_2
  L2_2 = L2_2.Emit
  L4_2 = nil
  L5_2 = "UPDATE_SHARECOUNT"
  L6_2 = MNSandbox
  L6_2 = L6_2.SandboxContext
  L6_2 = L6_2()
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "share_count"
  L9_2 = A0_2
  L6_2 = L6_2(L7_2, L8_2, L9_2)
  L7_2 = L6_2
  L6_2 = L6_2.SetData_Number
  L8_2 = "map_id"
  L9_2 = A1_2
  L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2, L8_2, L9_2)
  L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
end

ArchiveInfoUpdataShareCountMap = L44_1

function L44_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L1_2 = "MINI_MAP_DETAIL_1"
  L2_2 = "Close"
  L3_2 = "click"
  L0_2(L1_2, L2_2, L3_2)
  L0_2 = JsBridge
  L1_2 = L0_2
  L0_2 = L0_2.PopFunction
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "MiniWorksFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.IsShown
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L0_2 = HasUIFrame
    L1_2 = "MiniWorksCommendDetail"
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "MiniWorksCommendDetail"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.IsShown
      L0_2 = L0_2(L1_2)
      if not L0_2 then
        L0_2 = HasUIFrame
        L1_2 = "MapTemplateCommend"
        L0_2 = L0_2(L1_2)
        if L0_2 then
          L0_2 = getglobal
          L1_2 = "MapTemplateCommend"
          L0_2 = L0_2(L1_2)
          L1_2 = L0_2
          L0_2 = L0_2.IsShown
          L0_2 = L0_2(L1_2)
          if L0_2 then
            goto lbl_43
          end
        end
        L0_2 = ShowCurWorksFrame
        L1_2 = true
        L0_2(L1_2)
      end
    end
  end
  ::lbl_43::
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Close
  L2_2 = "ArchiveInfoFrameEx"
  L0_2(L1_2, L2_2)
  L0_2 = PEC_DynamicJumpOut
  if L0_2 == true then
    L0_2 = false
    PEC_DynamicJumpOut = L0_2
    L0_2 = PEC_BackFormOtherFrame
    L0_2()
  end
end

MiniWorksArchiveInfoFrameCloseBtn_OnClick = L44_1

function L44_1()
  local L0_2, L1_2, L2_2
  L0_2 = OpenProductionPage
  L1_2 = ArchiveWorldDesc
  L1_2 = L1_2.realowneruin
  L2_2 = false
  L0_2(L1_2, L2_2)
end

MiniWorksArchiveInfoFrameSelfInfoBtn_OnClick = L44_1

function L44_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2
  L0_2 = ArchiveWorldDesc
  if L0_2 then
    L0_2 = ArchiveWorldDesc
    L0_2 = L0_2.fromowid
    if L0_2 then
      L0_2 = tostring
      L1_2 = ArchiveWorldDesc
      L1_2 = L1_2.fromowid
      L0_2 = L0_2(L1_2)
      if L0_2 then
        goto lbl_15
      end
    end
  end
  L0_2 = "0"
  ::lbl_15::
  L1_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L2_2 = "MINI_MAP_DETAIL_1"
  L3_2 = "MapReport"
  L4_2 = "click"
  L5_2 = {}
  L5_2.cid = L0_2
  L1_2(L2_2, L3_2, L4_2, L5_2)
  L1_2 = ArchiveWorldDesc
  if L1_2 == nil then
    return
  end
  L1_2 = ArchiveWorldDesc
  L1_2 = L1_2.realowneruin
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.realNickName
  L3_2 = ArchiveWorldDesc
  L3_2 = L3_2.fromowid
  L4_2 = InformControl
  L5_2 = L4_2
  L4_2 = L4_2.AddInformInfo
  L6_2 = 101
  L7_2 = L1_2
  L8_2 = L2_2
  L9_2 = L3_2
  L10_2 = GetS
  L11_2 = 10517
  L10_2 = L10_2(L11_2)
  L11_2 = "#c1ec832"
  L12_2 = GetS
  L13_2 = 10556
  L12_2 = L12_2(L13_2)
  L10_2 = L10_2 .. L11_2 .. L12_2
  L4_2 = L4_2(L5_2, L6_2, L7_2, L8_2, L9_2, L10_2)
  L5_2 = L4_2
  L4_2 = L4_2.Enqueue
  L4_2(L5_2)
end

MiniWorksArchiveInfoFrameTopReportBtn_OnClick = L44_1

function L44_1()
  local L0_2, L1_2, L2_2
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetCtrl
  L2_2 = "ArchiveInfoFrameEx"
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 then
    L0_2 = GetInst
    L1_2 = "UIManager"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.GetCtrl
    L2_2 = "ArchiveInfoFrameEx"
    L0_2 = L0_2(L1_2, L2_2)
    L1_2 = L0_2
    L0_2 = L0_2.FuncBtnClicked
    L0_2(L1_2)
  end
end

MiniWorksArchiveInfoFrameTopFuncBtn_OnClick = L44_1
L44_1 = {}
L45_1 = {}
L46_1 = "name"
L47_1 = "MiniWorksMapCommentBoxConnoisseurComment"
L45_1[L46_1] = L47_1
L46_1 = "top_offset"
L47_1 = 26
L45_1[L46_1] = L47_1
L46_1 = "title"
L47_1 = 1304
L45_1[L46_1] = L47_1
L46_1 = "height"
L47_1 = 0
L45_1[L46_1] = L47_1
L46_1 = "commentY"
L47_1 = 106
L45_1[L46_1] = L47_1
L46_1 = "comment_num"
L47_1 = 0
L45_1[L46_1] = L47_1
L46_1 = {}
L47_1 = "name"
L48_1 = "MiniWorksMapCommentBoxWonderfulComment"
L46_1[L47_1] = L48_1
L47_1 = "top_offset"
L48_1 = 26
L46_1[L47_1] = L48_1
L47_1 = "title"
L48_1 = 6061
L46_1[L47_1] = L48_1
L47_1 = "height"
L48_1 = 0
L46_1[L47_1] = L48_1
L47_1 = "commentY"
L48_1 = 106
L46_1[L47_1] = L48_1
L47_1 = "comment_num"
L48_1 = 0
L46_1[L47_1] = L48_1
L47_1 = {}
L48_1 = "name"
L49_1 = "MiniWorksMapCommentBoxNewComment"
L47_1[L48_1] = L49_1
L48_1 = "top_offset"
L49_1 = 26
L47_1[L48_1] = L49_1
L48_1 = "title"
L49_1 = 6062
L47_1[L48_1] = L49_1
L48_1 = "height"
L49_1 = 0
L47_1[L48_1] = L49_1
L48_1 = "commentY"
L49_1 = 106
L47_1[L48_1] = L49_1
L48_1 = "comment_num"
L49_1 = 0
L47_1[L48_1] = L49_1
L44_1[1] = L45_1
L44_1[2] = L46_1
L44_1[3] = L47_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2
  L0_2 = 0
  L1_2 = 0
  L2_2 = 1
  L3_2 = 3
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = g_CommentGroupInfo
    L6_2 = L6_2[L5_2]
    L6_2 = L6_2.name
    L7_2 = g_CommentGroupInfo
    L7_2 = L7_2[L5_2]
    L7_2 = L7_2.top_offset
    L8_2 = g_CommentGroupInfo
    L8_2 = L8_2[L5_2]
    L8_2 = L8_2.title
    L9_2 = g_CommentGroupInfo
    L9_2 = L9_2[L5_2]
    L9_2 = L9_2.commentY
    if L8_2 then
      L10_2 = GetS
      L11_2 = L8_2
      L10_2 = L10_2(L11_2)
      L11_2 = getglobal
      L12_2 = L6_2
      L13_2 = "Title"
      L12_2 = L12_2 .. L13_2
      L11_2 = L11_2(L12_2)
      L12_2 = L11_2
      L11_2 = L11_2.SetText
      L13_2 = L10_2
      L11_2(L12_2, L13_2)
    end
    L10_2 = 1
    L11_2 = 999
    L12_2 = 1
    for L13_2 = L10_2, L11_2, L12_2 do
      L14_2 = L6_2
      L15_2 = "Comment"
      L16_2 = L13_2
      L14_2 = L14_2 .. L15_2 .. L16_2
      L15_2 = HasUIFrame
      L16_2 = L14_2
      L15_2 = L15_2(L16_2)
      if not L15_2 then
        break
      end
      L15_2 = getglobal
      L16_2 = L14_2
      L15_2 = L15_2(L16_2)
      L17_2 = L15_2
      L16_2 = L15_2.SetPoint
      L18_2 = "topleft"
      L19_2 = L6_2
      L20_2 = "topleft"
      L21_2 = L1_2
      L22_2 = L7_2 + L0_2
      L23_2 = L13_2 - 1
      L23_2 = L23_2 * L9_2
      L22_2 = L22_2 + L23_2
      L16_2(L17_2, L18_2, L19_2, L20_2, L21_2, L22_2)
    end
    L10_2 = getglobal
    L11_2 = L6_2
    L10_2 = L10_2(L11_2)
    L11_2 = L10_2
    L10_2 = L10_2.Hide
    L10_2(L11_2)
  end
end

MiniWorksCommentInfoLayoutComment = L45_1

function L45_1()
  local L0_2, L1_2
  L0_2 = {}
  t_GoodCommentList = L0_2
  L0_2 = {}
  t_ConnoisseurCommentList = L0_2
  L0_2 = {}
  t_CommentList = L0_2
  L0_2 = 0
  CurCommentTime = L0_2
  L0_2 = ArchiveInfoFrameCommentBtn_OnClick
  L0_2()
end

MiniWorksLoadCommentList = L45_1

function L45_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L1_2 = getglobal
  L2_2 = "LoadLoopFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L1_2 = ShowLoadLoopFrame
    L2_2 = false
    L1_2(L2_2)
  end
  L1_2 = type
  L2_2 = A0_2
  L1_2 = L1_2(L2_2)
  if L1_2 ~= "table" then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 771
    L2_2 = L2_2(L3_2)
    L3_2 = 3
    L1_2(L2_2, L3_2)
    return
  end
  L1_2 = false
  L2_2 = false
  L3_2 = #A0_2
  if L3_2 <= 0 then
    L3_2 = t_CommentList
    L3_2 = #L3_2
    if 0 < L3_2 then
    else
      L3_2 = getglobal
      L4_2 = "MiniWorksMapCommentBoxNoComment"
      L3_2 = L3_2(L4_2)
      L4_2 = L3_2
      L3_2 = L3_2.Show
      L3_2(L4_2)
    end
  else
    L3_2 = #A0_2
    L4_2 = MiniWorksMap_CommentNumForOnce
    if L3_2 >= L4_2 then
      L1_2 = true
    end
    L3_2 = t_CommentList
    L3_2 = #L3_2
    if L3_2 == 0 then
      L2_2 = true
    end
  end
  L3_2 = A0_2.expert
  if L3_2 then
    L3_2 = A0_2.expert
    L3_2 = #L3_2
    if 0 < L3_2 then
      L3_2 = A0_2.expert
      L4_2 = 1
      L5_2 = #L3_2
      L6_2 = 1
      for L7_2 = L4_2, L5_2, L6_2 do
        L8_2 = L3_2[L7_2]
        L8_2 = L8_2.nickname
        if L8_2 ~= nil then
          L8_2 = table
          L8_2 = L8_2.insert
          L9_2 = t_ConnoisseurCommentList
          L10_2 = {}
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.uin
          L10_2.uin = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.star
          L10_2.star = L11_2
          L11_2 = unescape
          L12_2 = L3_2[L7_2]
          L12_2 = L12_2.msg
          L11_2 = L11_2(L12_2)
          L10_2.msg = L11_2
          L11_2 = unescape
          L12_2 = L3_2[L7_2]
          L12_2 = L12_2.nickname
          L11_2 = L11_2(L12_2)
          L10_2.nickName = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.uin_icon
          L10_2.headIndex = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.head_frame_id
          L10_2.headFrameId = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.HasAvatar
          L10_2.HasAvatar = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.create_time
          L10_2.time = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.prize_count
          L10_2.prize_count = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.tread_count
          L10_2.tread_count = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.black_stat
          L10_2.black_stat = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.tip
          L10_2.tip = L11_2
          L11_2 = A0_2[L7_2]
          if L11_2 then
            L11_2 = A0_2[L7_2]
            L11_2 = L11_2.open_svr
            if L11_2 then
              goto lbl_117
            end
          end
          L11_2 = 1
          ::lbl_117::
          L10_2.audit_tag = L11_2
          L8_2(L9_2, L10_2)
        end
      end
    end
  end
  L3_2 = A0_2.top
  if L3_2 then
    L3_2 = A0_2.top
    L3_2 = #L3_2
    if 0 < L3_2 then
      L3_2 = A0_2.top
      L4_2 = 1
      L5_2 = #L3_2
      L6_2 = 1
      for L7_2 = L4_2, L5_2, L6_2 do
        L8_2 = L3_2[L7_2]
        L8_2 = L8_2.nickname
        if L8_2 ~= nil then
          L8_2 = table
          L8_2 = L8_2.insert
          L9_2 = t_GoodCommentList
          L10_2 = {}
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.uin
          L10_2.uin = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.star
          L10_2.star = L11_2
          L11_2 = unescape
          L12_2 = L3_2[L7_2]
          L12_2 = L12_2.msg
          L11_2 = L11_2(L12_2)
          L10_2.msg = L11_2
          L11_2 = unescape
          L12_2 = L3_2[L7_2]
          L12_2 = L12_2.nickname
          L11_2 = L11_2(L12_2)
          L10_2.nickName = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.uin_icon
          L10_2.headIndex = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.head_frame_id
          L10_2.headFrameId = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.HasAvatar
          L10_2.HasAvatar = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.create_time
          L10_2.time = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.prize_count
          L10_2.prize_count = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.tread_count
          L10_2.tread_count = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.black_stat
          L10_2.black_stat = L11_2
          L11_2 = L3_2[L7_2]
          L11_2 = L11_2.tip
          L10_2.tip = L11_2
          L11_2 = A0_2[L7_2]
          if L11_2 then
            L11_2 = A0_2[L7_2]
            L11_2 = L11_2.open_svr
            if L11_2 then
              goto lbl_188
            end
          end
          L11_2 = 1
          ::lbl_188::
          L10_2.audit_tag = L11_2
          L8_2(L9_2, L10_2)
        end
      end
    end
  end
  L3_2 = 1
  L4_2 = #A0_2
  L5_2 = 1
  for L6_2 = L3_2, L4_2, L5_2 do
    L7_2 = A0_2[L6_2]
    L7_2 = L7_2.nickname
    if L7_2 ~= nil then
      L7_2 = table
      L7_2 = L7_2.insert
      L8_2 = t_CommentList
      L9_2 = {}
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.uin
      L9_2.uin = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.star
      L9_2.star = L10_2
      L10_2 = unescape
      L11_2 = A0_2[L6_2]
      L11_2 = L11_2.msg
      L10_2 = L10_2(L11_2)
      L9_2.msg = L10_2
      L10_2 = unescape
      L11_2 = A0_2[L6_2]
      L11_2 = L11_2.nickname
      L10_2 = L10_2(L11_2)
      L9_2.nickName = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.uin_icon
      L9_2.headIndex = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.head_frame_id
      L9_2.headFrameId = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.HasAvatar
      L9_2.HasAvatar = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.create_time
      L9_2.time = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.prize_count
      L9_2.prize_count = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.tread_count
      L9_2.tread_count = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.black_stat
      L9_2.black_stat = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.tip
      L9_2.tip = L10_2
      L10_2 = A0_2[L6_2]
      L10_2 = L10_2.open_svr
      if not L10_2 then
        L10_2 = 1
      end
      L9_2.audit_tag = L10_2
      L7_2(L8_2, L9_2)
      L7_2 = CurCommentTime
      if L7_2 ~= 0 then
        L7_2 = CurCommentTime
        L8_2 = A0_2[L6_2]
        L8_2 = L8_2.create_time
        if not (L7_2 > L8_2) then
          goto lbl_261
        end
      end
      L7_2 = A0_2[L6_2]
      L7_2 = L7_2.create_time
      CurCommentTime = L7_2
    end
    ::lbl_261::
  end
  L3_2 = MiniWorksDeleteCommentInHistory
  L4_2 = t_ConnoisseurCommentList
  L3_2(L4_2)
  L3_2 = MiniWorksDeleteCommentInHistory
  L4_2 = t_GoodCommentList
  L3_2(L4_2)
  L3_2 = MiniWorksDeleteCommentInHistory
  L4_2 = t_CommentList
  L3_2(L4_2)
  L3_2 = MiniWorksUpdateCommentInfoUI
  L4_2 = t_CommentList
  L5_2 = L1_2
  L6_2 = L2_2
  L3_2(L4_2, L5_2, L6_2)
end

RespNewMapInfoCommentList = L45_1

function L45_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2
  L3_2 = #A0_2
  L4_2 = "Comment"
  L5_2 = 10
  if A1_2 then
    L6_2 = getglobal
    L7_2 = "MiniWorksMapCommentBoxMore"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Show
    L6_2(L7_2)
    L6_2 = Comment_Max_Num
    if L3_2 >= L6_2 then
      L6_2 = getglobal
      L7_2 = "MiniWorksMapCommentBoxMore"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.Hide
      L6_2(L7_2)
    end
  else
    L6_2 = getglobal
    L7_2 = "MiniWorksMapCommentBoxMore"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.Hide
    L6_2(L7_2)
  end
  L6_2 = g_CommentGroupInfo
  L6_2 = L6_2[1]
  L7_2 = t_ConnoisseurCommentList
  L7_2 = #L7_2
  L6_2.comment_num = L7_2
  L6_2 = g_CommentGroupInfo
  L6_2 = L6_2[2]
  L7_2 = t_GoodCommentList
  L7_2 = #L7_2
  L6_2.comment_num = L7_2
  L6_2 = g_CommentGroupInfo
  L6_2 = L6_2[3]
  L6_2.comment_num = L3_2
  L6_2 = 1
  L7_2 = 3
  L8_2 = 1
  for L9_2 = L6_2, L7_2, L8_2 do
    L10_2 = g_CommentGroupInfo
    L10_2 = L10_2[L9_2]
    L10_2 = L10_2.name
    L11_2 = getglobal
    L12_2 = L10_2
    L11_2 = L11_2(L12_2)
    L12_2 = g_CommentGroupInfo
    L12_2 = L12_2[L9_2]
    L12_2 = L12_2.comment_num
    L13_2 = Log
    L14_2 = "comment_num"
    L15_2 = L9_2
    L16_2 = "="
    L17_2 = L12_2
    L14_2 = L14_2 .. L15_2 .. L16_2 .. L17_2
    L13_2(L14_2)
    if L12_2 <= 0 or L12_2 == nil then
      L14_2 = L11_2
      L13_2 = L11_2.Hide
      L13_2(L14_2)
    else
      L14_2 = L11_2
      L13_2 = L11_2.Show
      L13_2(L14_2)
      L13_2 = getglobal
      L14_2 = "MiniWorksMapCommentBoxNoComment"
      L13_2 = L13_2(L14_2)
      L14_2 = L13_2
      L13_2 = L13_2.Hide
      L13_2(L14_2)
    end
    L13_2 = g_CommentGroupInfo
    L13_2 = L13_2[L9_2]
    L14_2 = g_CommentGroupInfo
    L14_2 = L14_2[L9_2]
    L14_2 = L14_2.top_offset
    L15_2 = g_CommentGroupInfo
    L15_2 = L15_2[L9_2]
    L15_2 = L15_2.commentY
    L15_2 = L12_2 * L15_2
    L14_2 = L14_2 + L15_2
    L13_2.height = L14_2
    L13_2 = g_CommentGroupInfo
    L13_2 = L13_2[L9_2]
    L13_2 = L13_2.top_offset
    L14_2 = 1
    L15_2 = 200
    L16_2 = 1
    for L17_2 = L14_2, L15_2, L16_2 do
      L18_2 = L10_2
      L19_2 = L4_2
      L20_2 = L17_2
      L18_2 = L18_2 .. L19_2 .. L20_2
      L19_2 = HasUIFrame
      L20_2 = L18_2
      L19_2 = L19_2(L20_2)
      if not L19_2 then
        break
      end
      L19_2 = getglobal
      L20_2 = L18_2
      L19_2 = L19_2(L20_2)
      if L12_2 >= L17_2 then
        L21_2 = L19_2
        L20_2 = L19_2.Show
        L20_2(L21_2)
        if L9_2 == 1 then
          L20_2 = MiniWorksUpdateGroupComment
          L21_2 = L18_2
          L22_2 = t_ConnoisseurCommentList
          L22_2 = L22_2[L17_2]
          L23_2 = 1
          L20_2(L21_2, L22_2, L23_2)
          L20_2 = print
          L21_2 = "MiniWorksUpdateGroupComment1"
          L22_2 = t_ConnoisseurCommentList
          L22_2 = L22_2[L17_2]
          L20_2(L21_2, L22_2)
        elseif L9_2 == 2 then
          L20_2 = MiniWorksUpdateGroupComment
          L21_2 = L18_2
          L22_2 = t_GoodCommentList
          L22_2 = L22_2[L17_2]
          L23_2 = 2
          L20_2(L21_2, L22_2, L23_2)
          L20_2 = print
          L21_2 = "MiniWorksUpdateGroupComment2"
          L22_2 = t_GoodCommentList
          L22_2 = L22_2[L17_2]
          L20_2(L21_2, L22_2)
        elseif L9_2 == 3 then
          L20_2 = MiniWorksUpdateGroupComment
          L21_2 = L18_2
          L22_2 = A0_2[L17_2]
          L23_2 = 3
          L20_2(L21_2, L22_2, L23_2)
          L20_2 = print
          L21_2 = "MiniWorksUpdateGroupComment3"
          L22_2 = A0_2[L17_2]
          L20_2(L21_2, L22_2)
        end
        L21_2 = L19_2
        L20_2 = L19_2.SetPoint
        L22_2 = "top"
        L23_2 = L10_2
        L24_2 = "top"
        L25_2 = 0
        L26_2 = L13_2
        L20_2(L21_2, L22_2, L23_2, L24_2, L25_2, L26_2)
        L21_2 = L19_2
        L20_2 = L19_2.GetHeight
        L20_2 = L20_2(L21_2)
        L13_2 = L13_2 + L20_2
      else
        L21_2 = L19_2
        L20_2 = L19_2.Hide
        L20_2(L21_2)
      end
    end
    L15_2 = L11_2
    L14_2 = L11_2.SetHeight
    L16_2 = L13_2
    L14_2(L15_2, L16_2)
  end
  L6_2 = {}
  L7_2 = "MiniWorksMapCommentBoxConnoisseurComment"
  L8_2 = "MiniWorksMapCommentBoxWonderfulComment"
  L9_2 = "MiniWorksMapCommentBoxNewComment"
  L10_2 = "MiniWorksMapCommentBoxMore"
  L6_2[1] = L7_2
  L6_2[2] = L8_2
  L6_2[3] = L9_2
  L6_2[4] = L10_2
  if A2_2 then
    L7_2 = getglobal
    L8_2 = "MiniWorksMapCommentBox"
    L7_2 = L7_2(L8_2)
    L8_2 = L7_2
    L7_2 = L7_2.resetOffsetPos
    L7_2(L8_2)
  end
  L7_2 = "MiniWorksMapCommentBoxPlane"
  L8_2 = getglobal
  L9_2 = L7_2
  L8_2 = L8_2(L9_2)
  L9_2 = 10
  L10_2 = 0
  L11_2 = 1
  L12_2 = #L6_2
  L13_2 = 1
  for L14_2 = L11_2, L12_2, L13_2 do
    L15_2 = L6_2[L14_2]
    L16_2 = getglobal
    L17_2 = L15_2
    L16_2 = L16_2(L17_2)
    L18_2 = L16_2
    L17_2 = L16_2.GetHeight
    L17_2 = L17_2(L18_2)
    L19_2 = L16_2
    L18_2 = L16_2.SetPoint
    L20_2 = "top"
    L21_2 = L7_2
    L22_2 = "top"
    L23_2 = 0
    L24_2 = L10_2
    L18_2(L19_2, L20_2, L21_2, L22_2, L23_2, L24_2)
    L19_2 = L16_2
    L18_2 = L16_2.IsShown
    L18_2 = L18_2(L19_2)
    if L18_2 then
      L18_2 = L10_2 + L9_2
      L10_2 = L18_2 + L17_2
    end
  end
  L12_2 = L8_2
  L11_2 = L8_2.GetWidth
  L11_2 = L11_2(L12_2)
  L12_2 = getglobal
  L13_2 = "MiniWorksMapCommentBox"
  L12_2 = L12_2(L13_2)
  L13_2 = L12_2
  L12_2 = L12_2.GetRealHeight
  L12_2 = L12_2(L13_2)
  L13_2 = clamp
  L14_2 = L10_2
  L15_2 = L12_2
  L16_2 = nil
  L13_2 = L13_2(L14_2, L15_2, L16_2)
  L10_2 = L13_2
  L14_2 = L8_2
  L13_2 = L8_2.SetSize
  L15_2 = L11_2
  L16_2 = L10_2
  L13_2(L14_2, L15_2, L16_2)
end

MiniWorksUpdateCommentInfoUI = L45_1

function L45_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2, L31_2, L32_2, L33_2
  if "" ~= A0_2 and nil ~= A0_2 and nil ~= A1_2 then
    L3_2 = getglobal
    L4_2 = A0_2
    L5_2 = "Name"
    L4_2 = L4_2 .. L5_2
    L3_2 = L3_2(L4_2)
    L4_2 = getglobal
    L5_2 = A0_2
    L6_2 = "HeadBtnIcon"
    L5_2 = L5_2 .. L6_2
    L4_2 = L4_2(L5_2)
    L5_2 = getglobal
    L6_2 = A0_2
    L7_2 = "HeadBtnIconFrame"
    L6_2 = L6_2 .. L7_2
    L5_2 = L5_2(L6_2)
    L6_2 = getglobal
    L7_2 = A0_2
    L8_2 = "Time"
    L7_2 = L7_2 .. L8_2
    L6_2 = L6_2(L7_2)
    L7_2 = getglobal
    L8_2 = A0_2
    L9_2 = "Content"
    L8_2 = L8_2 .. L9_2
    L7_2 = L7_2(L8_2)
    L8_2 = getglobal
    L9_2 = A0_2
    L10_2 = "Zan"
    L9_2 = L9_2 .. L10_2
    L8_2 = L8_2(L9_2)
    L9_2 = getglobal
    L10_2 = A0_2
    L11_2 = "Tread"
    L10_2 = L10_2 .. L11_2
    L9_2 = L9_2(L10_2)
    L10_2 = getglobal
    L11_2 = A0_2
    L12_2 = "DeleteBtn"
    L11_2 = L11_2 .. L12_2
    L10_2 = L10_2(L11_2)
    L11_2 = getglobal
    L12_2 = A0_2
    L13_2 = "CheckLogo"
    L12_2 = L12_2 .. L13_2
    L11_2 = L11_2(L12_2)
    L12_2 = getglobal
    L13_2 = A0_2
    L14_2 = "CheckText"
    L13_2 = L13_2 .. L14_2
    L12_2 = L12_2(L13_2)
    L13_2 = getglobal
    L14_2 = A0_2
    L15_2 = "AuditTag"
    L14_2 = L14_2 .. L15_2
    L13_2 = L13_2(L14_2)
    L14_2 = getglobal
    L15_2 = A0_2
    L14_2 = L14_2(L15_2)
    L16_2 = L14_2
    L15_2 = L14_2.SetClientUserData
    L17_2 = 0
    L18_2 = A1_2.uin
    L15_2(L16_2, L17_2, L18_2)
    L16_2 = L14_2
    L15_2 = L14_2.SetClientString
    L17_2 = A1_2.nickName
    L15_2(L16_2, L17_2)
    L16_2 = L14_2
    L15_2 = L14_2.SetClientUserData
    L17_2 = 1
    L18_2 = A2_2
    L15_2(L16_2, L17_2, L18_2)
    L15_2 = ReplaceFilterString
    L16_2 = A1_2.nickName
    L15_2 = L15_2(L16_2)
    L16_2 = A1_2.tip
    if L16_2 ~= 3 then
      L16_2 = A1_2.tip
      if L16_2 ~= 4 then
        goto lbl_95
      end
    end
    L16_2 = G_VipNamePreFixEntrency
    L17_2 = L3_2
    L18_2 = A1_2.uin
    L19_2 = L15_2
    L20_2 = {}
    L20_2.r = 255
    L20_2.g = 109
    L20_2.b = 37
    L16_2(L17_2, L18_2, L19_2, L20_2)
    goto lbl_104
    ::lbl_95::
    L16_2 = G_VipNamePreFixEntrency
    L17_2 = L3_2
    L18_2 = A1_2.uin
    L19_2 = L15_2
    L20_2 = {}
    L20_2.r = 101
    L20_2.g = 116
    L20_2.b = 118
    L16_2(L17_2, L18_2, L19_2, L20_2)
    ::lbl_104::
    L16_2 = A1_2.HasAvatar
    if L16_2 then
      L16_2 = A1_2.HasAvatar
      if 1 <= L16_2 then
        L16_2 = HeadCtrl
        L17_2 = L16_2
        L16_2 = L16_2.SetPlayerHeadByUin
        L19_2 = L4_2
        L18_2 = L4_2.GetName
        L18_2 = L18_2(L19_2)
        L19_2 = A1_2.uin
        L20_2 = A1_2.headIndex
        L21_2 = nil
        L22_2 = A1_2.HasAvatar
        L16_2(L17_2, L18_2, L19_2, L20_2, L21_2, L22_2)
    end
    else
      L16_2 = HeadCtrl
      L17_2 = L16_2
      L16_2 = L16_2.SetPlayerHead
      L19_2 = L4_2
      L18_2 = L4_2.GetName
      L18_2 = L18_2(L19_2)
      L19_2 = 2
      L20_2 = A1_2.headIndex
      L16_2(L17_2, L18_2, L19_2, L20_2)
    end
    L16_2 = HeadFrameCtrl
    L17_2 = L16_2
    L16_2 = L16_2.SetPlayerheadFrameName
    L19_2 = L5_2
    L18_2 = L5_2.GetName
    L18_2 = L18_2(L19_2)
    L19_2 = A1_2.headFrameId
    L16_2(L17_2, L18_2, L19_2)
    L16_2 = string
    L16_2 = L16_2.gsub
    L17_2 = A1_2.msg
    L18_2 = "\n"
    L19_2 = " "
    L16_2 = L16_2(L17_2, L18_2, L19_2)
    L17_2 = MiniWorksComment_CleanContent
    L18_2 = L16_2
    L17_2 = L17_2(L18_2)
    L16_2 = L17_2
    if A1_2 then
      L17_2 = A1_2.black_stat
      if L17_2 == 1 then
        L18_2 = L7_2
        L17_2 = L7_2.Hide
        L17_2(L18_2)
        L18_2 = L11_2
        L17_2 = L11_2.Show
        L17_2(L18_2)
        L18_2 = L12_2
        L17_2 = L12_2.Show
        L17_2(L18_2)
    end
    else
      L17_2 = A1_2.isShowTranslated
      if L17_2 ~= nil then
        L17_2 = A1_2.isShowTranslated
        if L17_2 then
          L17_2 = A1_2.translateText
          if L17_2 ~= "" then
            L17_2 = DefMgr
            L18_2 = L17_2
            L17_2 = L17_2.filterString
            L19_2 = A1_2.translateText
            L17_2 = L17_2(L18_2, L19_2)
            L19_2 = L7_2
            L18_2 = L7_2.SetText
            L20_2 = L17_2
            L21_2 = 61
            L22_2 = 69
            L23_2 = 70
            L18_2(L19_2, L20_2, L21_2, L22_2, L23_2)
        end
      end
      else
        L17_2 = DefMgr
        L18_2 = L17_2
        L17_2 = L17_2.filterString
        L19_2 = L16_2
        L17_2 = L17_2(L18_2, L19_2)
        L16_2 = L17_2
        L18_2 = L7_2
        L17_2 = L7_2.SetText
        L19_2 = L16_2
        L20_2 = 61
        L21_2 = 69
        L22_2 = 70
        L17_2(L18_2, L19_2, L20_2, L21_2, L22_2)
      end
      L18_2 = L11_2
      L17_2 = L11_2.Hide
      L17_2(L18_2)
      L18_2 = L12_2
      L17_2 = L12_2.Hide
      L17_2(L18_2)
    end
    L18_2 = L7_2
    L17_2 = L7_2.GetTextLines
    L17_2 = L17_2(L18_2)
    L18_2 = print
    L19_2 = "lineCount = "
    L20_2 = L17_2
    L18_2(L19_2, L20_2)
    L18_2 = 110
    if 2 < L17_2 then
      L19_2 = L17_2 - 2
      L19_2 = 20 * L19_2
      L18_2 = 110 + L19_2
    end
    L20_2 = L14_2
    L19_2 = L14_2.SetHeight
    L21_2 = L18_2
    L19_2(L20_2, L21_2)
    L19_2 = A1_2.time
    L20_2 = os
    L20_2 = L20_2.date
    L21_2 = "%Y"
    L22_2 = L19_2
    L20_2 = L20_2(L21_2, L22_2)
    L21_2 = "-"
    L22_2 = os
    L22_2 = L22_2.date
    L23_2 = "%m"
    L24_2 = L19_2
    L22_2 = L22_2(L23_2, L24_2)
    L23_2 = "-"
    L24_2 = os
    L24_2 = L24_2.date
    L25_2 = "%d"
    L26_2 = L19_2
    L24_2 = L24_2(L25_2, L26_2)
    L20_2 = L20_2 .. L21_2 .. L22_2 .. L23_2 .. L24_2
    L22_2 = L6_2
    L21_2 = L6_2.SetText
    L23_2 = L20_2
    L21_2(L22_2, L23_2)
    L21_2 = A1_2.prize_count
    if not L21_2 then
      L21_2 = 0
    end
    L22_2 = "("
    L23_2 = L21_2
    L24_2 = ")"
    L22_2 = L22_2 .. L23_2 .. L24_2
    L24_2 = L8_2
    L23_2 = L8_2.SetText
    L25_2 = L22_2
    L23_2(L24_2, L25_2)
    L23_2 = A1_2.tread_count
    if not L23_2 then
      L23_2 = 0
    end
    L24_2 = "("
    L25_2 = L23_2
    L26_2 = ")"
    L24_2 = L24_2 .. L25_2 .. L26_2
    L26_2 = L9_2
    L25_2 = L9_2.SetText
    L27_2 = L24_2
    L25_2(L26_2, L27_2)
    L25_2 = getglobal
    L26_2 = A0_2
    L27_2 = "PrizeBtnNormal"
    L26_2 = L26_2 .. L27_2
    L25_2 = L25_2(L26_2)
    L26_2 = getglobal
    L27_2 = A0_2
    L28_2 = "PrizeBtnPushedBG"
    L27_2 = L27_2 .. L28_2
    L26_2 = L26_2(L27_2)
    L27_2 = get_prize_comment_history
    L28_2 = MiniWorksMapShare_CurrentWid
    L29_2 = A1_2.uin
    L27_2 = L27_2(L28_2, L29_2)
    if L27_2 then
      L28_2 = L8_2
      L27_2 = L8_2.SetTextColor
      L29_2 = 1
      L30_2 = 194
      L31_2 = 16
      L27_2(L28_2, L29_2, L30_2, L31_2)
      L28_2 = L25_2
      L27_2 = L25_2.SetTexUV
      L29_2 = "icon_thumb_h"
      L27_2(L28_2, L29_2)
      L28_2 = L26_2
      L27_2 = L26_2.SetTexUV
      L29_2 = "icon_thumb_h"
      L27_2(L28_2, L29_2)
    else
      L28_2 = L8_2
      L27_2 = L8_2.SetTextColor
      L29_2 = 101
      L30_2 = 116
      L31_2 = 118
      L27_2(L28_2, L29_2, L30_2, L31_2)
      L28_2 = L25_2
      L27_2 = L25_2.SetTexUV
      L29_2 = "icon_thumb_n"
      L27_2(L28_2, L29_2)
      L28_2 = L26_2
      L27_2 = L26_2.SetTexUV
      L29_2 = "icon_thumb_n"
      L27_2(L28_2, L29_2)
    end
    L27_2 = getglobal
    L28_2 = A0_2
    L29_2 = "TreadBtnNormal"
    L28_2 = L28_2 .. L29_2
    L27_2 = L27_2(L28_2)
    L28_2 = getglobal
    L29_2 = A0_2
    L30_2 = "TreadBtnPushedBG"
    L29_2 = L29_2 .. L30_2
    L28_2 = L28_2(L29_2)
    L29_2 = get_prize_comment_history
    L30_2 = MiniWorksMapShare_CurrentWid
    L31_2 = A1_2.uin
    L32_2 = 1
    L29_2 = L29_2(L30_2, L31_2, L32_2)
    if L29_2 then
      L30_2 = L9_2
      L29_2 = L9_2.SetTextColor
      L31_2 = 1
      L32_2 = 194
      L33_2 = 16
      L29_2(L30_2, L31_2, L32_2, L33_2)
      L30_2 = L27_2
      L29_2 = L27_2.SetTexUV
      L31_2 = "icon_thumb_h"
      L29_2(L30_2, L31_2)
      L30_2 = L28_2
      L29_2 = L28_2.SetTexUV
      L31_2 = "icon_thumb_h"
      L29_2(L30_2, L31_2)
    else
      L30_2 = L9_2
      L29_2 = L9_2.SetTextColor
      L31_2 = 101
      L32_2 = 116
      L33_2 = 118
      L29_2(L30_2, L31_2, L32_2, L33_2)
      L30_2 = L27_2
      L29_2 = L27_2.SetTexUV
      L31_2 = "icon_thumb_n"
      L29_2(L30_2, L31_2)
      L30_2 = L28_2
      L29_2 = L28_2.SetTexUV
      L31_2 = "icon_thumb_n"
      L29_2(L30_2, L31_2)
    end
    L29_2 = A1_2.audit_tag
    if L29_2 then
      L29_2 = tonumber
      L30_2 = A1_2.audit_tag
      L29_2 = L29_2(L30_2)
      if L29_2 == 0 then
        L30_2 = L13_2
        L29_2 = L13_2.Show
        L29_2(L30_2)
    end
    else
      L30_2 = L13_2
      L29_2 = L13_2.Hide
      L29_2(L30_2)
    end
  end
end

MiniWorksUpdateGroupComment = L45_1

function L45_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  goto lbl_10
  L1_2 = string
  L1_2 = L1_2.gsub
  L2_2 = A0_2
  L3_2 = "#"
  L4_2 = ""
  L1_2 = L1_2(L2_2, L3_2, L4_2)
  A0_2 = L1_2
  goto lbl_42
  ::lbl_10::
  L1_2 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
  L2_2 = ""
  L3_2 = ""
  L4_2 = 1
  L5_2 = #L1_2
  L6_2 = 1
  for L7_2 = L4_2, L5_2, L6_2 do
    L8_2 = string
    L8_2 = L8_2.sub
    L9_2 = L1_2
    L10_2 = L7_2
    L11_2 = L7_2
    L8_2 = L8_2(L9_2, L10_2, L11_2)
    L2_2 = L8_2
    L8_2 = "#"
    L9_2 = L2_2
    L3_2 = L8_2 .. L9_2
    L8_2 = string
    L8_2 = L8_2.find
    L9_2 = A0_2
    L10_2 = L3_2
    L8_2 = L8_2(L9_2, L10_2)
    if L8_2 then
      L8_2 = string
      L8_2 = L8_2.gsub
      L9_2 = A0_2
      L10_2 = L3_2
      L11_2 = ""
      L8_2 = L8_2(L9_2, L10_2, L11_2)
      A0_2 = L8_2
    end
  end
  ::lbl_42::
  return A0_2
end

MiniWorksComment_CleanContent = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetClientUserData
  L2_2 = 1
  L0_2 = L0_2(L1_2, L2_2)
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  L2_2 = L0_2 * 10
  L2_2 = L2_2 + L1_2
  L3_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L4_2 = "MINI_MAP_Comment_1"
  L5_2 = "PersonInformation"
  L6_2 = "click"
  L7_2 = {}
  L7_2.slot = L2_2
  L3_2(L4_2, L5_2, L6_2, L7_2)
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.isFreeze
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L3_2 = ShowGameTips
    L4_2 = GetS
    L5_2 = 762
    L4_2 = L4_2(L5_2)
    L5_2 = 3
    L3_2(L4_2, L5_2)
    return
  end
  L3_2 = this
  L4_2 = L3_2
  L3_2 = L3_2.GetParentFrame
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.GetClientUserData
  L5_2 = 0
  L3_2 = L3_2(L4_2, L5_2)
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getUin
  L4_2 = L4_2(L5_2)
  if L3_2 == L4_2 then
    L4_2 = ShowGameTips
    L5_2 = GetS
    L6_2 = 775
    L5_2 = L5_2(L6_2)
    L6_2 = 3
    L4_2(L5_2, L6_2)
    return
  end
  L4_2 = GetInst
  L5_2 = "UIManager"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.Close
  L6_2 = "ArchiveInfoFrameEx"
  L4_2(L5_2, L6_2)
  L4_2 = OpenNewPlayerCenter
  L5_2 = L3_2
  L4_2(L5_2)
  SearchWatchUin = L3_2
  L4_2 = getglobal
  L5_2 = "MiniWorksFrame"
  L4_2 = L4_2(L5_2)
  L5_2 = L4_2
  L4_2 = L4_2.IsShown
  L4_2 = L4_2(L5_2)
  if L4_2 then
    L4_2 = MiniWorksFrameCloseBtn_OnClick
    L4_2()
    L4_2 = HasUIFrame
    L5_2 = "MiniWorksCommendDetail"
    L4_2 = L4_2(L5_2)
    if L4_2 then
      L4_2 = getglobal
      L5_2 = "MiniWorksCommendDetail"
      L4_2 = L4_2(L5_2)
      L5_2 = L4_2
      L4_2 = L4_2.IsShown
      L4_2 = L4_2(L5_2)
      if L4_2 then
        L4_2 = getglobal
        L5_2 = "MiniWorksFrame"
        L4_2 = L4_2(L5_2)
        L5_2 = L4_2
        L4_2 = L4_2.Hide
        L4_2(L5_2)
      end
    end
  end
end

MiniWorksCommentName_OnClick = L45_1

function L45_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L3_2 = Log
  L4_2 = "MiniWorksSetPrizeNum:"
  L3_2(L4_2)
  L3_2 = nil
  if A2_2 then
    L4_2 = getglobal
    L5_2 = A0_2
    L6_2 = "Tread"
    L5_2 = L5_2 .. L6_2
    L4_2 = L4_2(L5_2)
    L3_2 = L4_2
  else
    L4_2 = getglobal
    L5_2 = A0_2
    L6_2 = "Zan"
    L5_2 = L5_2 .. L6_2
    L4_2 = L4_2(L5_2)
    L3_2 = L4_2
  end
  L5_2 = L3_2
  L4_2 = L3_2.GetText
  L4_2 = L4_2(L5_2)
  L5_2 = string
  L5_2 = L5_2.sub
  L6_2 = L4_2
  L7_2 = 2
  L8_2 = -2
  L5_2 = L5_2(L6_2, L7_2, L8_2)
  L6_2 = tonumber
  L7_2 = L5_2
  L6_2 = L6_2(L7_2)
  if not L6_2 then
    L6_2 = 0
  end
  L7_2 = print
  L8_2 = "old num = "
  L9_2 = L6_2
  L8_2 = L8_2 .. L9_2
  L7_2(L8_2)
  if A1_2 then
    L6_2 = L6_2 + 1
  else
  end
  L7_2 = "("
  L8_2 = L6_2
  L9_2 = ")"
  L7_2 = L7_2 .. L8_2 .. L9_2
  L9_2 = L3_2
  L8_2 = L3_2.SetText
  L10_2 = L7_2
  L8_2(L9_2, L10_2)
end

MiniWorksSetPrizeNum = L45_1

function L45_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L2_2 = Log
  L3_2 = "(:MiniWorksRespPrizeMap):"
  L2_2(L3_2)
  if A0_2 == nil then
    return
  end
  L2_2 = A0_2.ret
  if nil ~= L2_2 then
    L2_2 = A0_2.ret
    if 0 == L2_2 then
      L2_2 = Log
      L3_2 = "OK, ret = 0"
      L2_2(L3_2)
      if A1_2 then
        L2_2 = A1_2.wid
        if L2_2 then
          L2_2 = A1_2.comment_uin
          if L2_2 then
            L2_2 = A1_2._CommentObj
            if L2_2 then
              L2_2 = A1_2._CommentObj
              L4_2 = L2_2
              L3_2 = L2_2.GetName
              L3_2 = L3_2(L4_2)
              L4_2 = getglobal
              L5_2 = L3_2
              L6_2 = "Zan"
              L5_2 = L5_2 .. L6_2
              L4_2 = L4_2(L5_2)
              L5_2 = getglobal
              L6_2 = L3_2
              L7_2 = "PrizeBtnNormal"
              L6_2 = L6_2 .. L7_2
              L5_2 = L5_2(L6_2)
              L6_2 = getglobal
              L7_2 = L3_2
              L8_2 = "PrizeBtnPushedBG"
              L7_2 = L7_2 .. L8_2
              L6_2 = L6_2(L7_2)
              L7_2 = getglobal
              L8_2 = L3_2
              L9_2 = "Tread"
              L8_2 = L8_2 .. L9_2
              L7_2 = L7_2(L8_2)
              L8_2 = getglobal
              L9_2 = L3_2
              L10_2 = "TreadBtnNormal"
              L9_2 = L9_2 .. L10_2
              L8_2 = L8_2(L9_2)
              L9_2 = getglobal
              L10_2 = L3_2
              L11_2 = "TreadBtnPushedBG"
              L10_2 = L10_2 .. L11_2
              L9_2 = L9_2(L10_2)
              L10_2 = A1_2._dc
              if L10_2 == 1 then
                L10_2 = add_prize_comment_history
                L11_2 = A1_2.wid
                L12_2 = A1_2.comment_uin
                L10_2(L11_2, L12_2)
                L11_2 = L4_2
                L10_2 = L4_2.SetTextColor
                L12_2 = 1
                L13_2 = 194
                L14_2 = 16
                L10_2(L11_2, L12_2, L13_2, L14_2)
                L11_2 = L5_2
                L10_2 = L5_2.SetTexUV
                L12_2 = "icon_thumb_h"
                L10_2(L11_2, L12_2)
                L11_2 = L6_2
                L10_2 = L6_2.SetTexUV
                L12_2 = "icon_thumb_h"
                L10_2(L11_2, L12_2)
                L10_2 = MiniWorksSetPrizeNum
                L11_2 = L3_2
                L12_2 = true
                L10_2(L11_2, L12_2)
              else
                L10_2 = A1_2._dc
                if L10_2 == 2 then
                  L10_2 = add_prize_comment_history
                  L11_2 = A1_2.wid
                  L12_2 = A1_2.comment_uin
                  L13_2 = 1
                  L10_2(L11_2, L12_2, L13_2)
                  L11_2 = L7_2
                  L10_2 = L7_2.SetTextColor
                  L12_2 = 1
                  L13_2 = 194
                  L14_2 = 16
                  L10_2(L11_2, L12_2, L13_2, L14_2)
                  L11_2 = L8_2
                  L10_2 = L8_2.SetTexUV
                  L12_2 = "icon_thumb_h"
                  L10_2(L11_2, L12_2)
                  L11_2 = L9_2
                  L10_2 = L9_2.SetTexUV
                  L12_2 = "icon_thumb_h"
                  L10_2(L11_2, L12_2)
                  L10_2 = MiniWorksSetPrizeNum
                  L11_2 = L3_2
                  L12_2 = true
                  L13_2 = true
                  L10_2(L11_2, L12_2, L13_2)
                else
                end
              end
            end
          end
        end
      end
    else
      L2_2 = A0_2.ret
      if 1 == L2_2 then
        L2_2 = Log
        L3_2 = "OK, ret = 1"
        L2_2(L3_2)
      else
        L2_2 = Log
        L3_2 = "Error, ret = "
        L2_2(L3_2)
      end
    end
  end
end

MiniWorksRespPrizeMap = L45_1

function L45_1(A0_2, A1_2, A2_2, A3_2, A4_2)
  local L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  if A0_2 and A1_2 and A2_2 then
    L5_2 = mapservice
    L5_2 = L5_2.getserver
    L5_2 = L5_2()
    L6_2 = "/miniw/map/?act=prize_map_comment"
    L5_2 = L5_2 .. L6_2
    L6_2 = L5_2
    L7_2 = "&fn="
    L8_2 = A1_2
    L5_2 = L6_2 .. L7_2 .. L8_2
    L6_2 = L5_2
    L7_2 = "&comment_uin="
    L8_2 = A2_2
    L5_2 = L6_2 .. L7_2 .. L8_2
    L6_2 = L5_2
    L7_2 = "&dc="
    L8_2 = A4_2
    L5_2 = L6_2 .. L7_2 .. L8_2
    L6_2 = string
    L6_2 = L6_2.find
    L8_2 = A3_2
    L7_2 = A3_2.GetName
    L7_2 = L7_2(L8_2)
    L8_2 = "ConnoisseurComment"
    L6_2 = L6_2(L7_2, L8_2)
    if L6_2 then
      L6_2 = L5_2
      L7_2 = "&expert=1"
      L5_2 = L6_2 .. L7_2
    end
    L6_2 = UrlAddAuth
    L7_2 = L5_2
    L6_2 = L6_2(L7_2)
    L5_2 = L6_2
    L6_2 = Log
    L7_2 = "(:MiniWorksReqPrizeMap, url = )"
    L8_2 = L5_2
    L7_2 = L7_2 .. L8_2
    L6_2(L7_2)
    if A4_2 and A4_2 == 1 then
      L6_2 = get_prize_comment_history
      L7_2 = A1_2
      L8_2 = A2_2
      L6_2 = L6_2(L7_2, L8_2)
      if L6_2 then
        L6_2 = Log
        L7_2 = "Have Prized! Can`t Prize Again!"
        L6_2(L7_2)
        return
      end
    elseif A4_2 and A4_2 == 2 then
      L6_2 = get_prize_comment_history
      L7_2 = A1_2
      L8_2 = A2_2
      L9_2 = 1
      L6_2 = L6_2(L7_2, L8_2, L9_2)
      if L6_2 then
        L6_2 = Log
        L7_2 = "Have Tread! Can`t Tread Again!"
        L6_2(L7_2)
        return
      else
      end
    end
    L6_2 = {}
    L6_2.wid = A1_2
    L6_2.comment_uin = A2_2
    L6_2._CommentObj = A3_2
    L6_2._dc = A4_2
    L7_2 = ns_http
    L7_2 = L7_2.func
    L7_2 = L7_2.rpc
    L8_2 = L5_2
    L9_2 = MiniWorksRespPrizeMap
    L10_2 = L6_2
    L11_2 = nil
    L12_2 = true
    L7_2(L8_2, L9_2, L10_2, L11_2, L12_2)
  end
end

MiniWorksReqPrizeMap = L45_1

function L45_1(A0_2, A1_2, A2_2, A3_2, A4_2)
  local L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  if A0_2 and A1_2 and A2_2 then
    L5_2 = mapservice
    L5_2 = L5_2.getserver
    L5_2 = L5_2()
    L6_2 = "/miniw/map/?act=prize_map_comment"
    L5_2 = L5_2 .. L6_2
    L6_2 = L5_2
    L7_2 = "&fn="
    L8_2 = A1_2
    L5_2 = L6_2 .. L7_2 .. L8_2
    L6_2 = L5_2
    L7_2 = "&comment_uin="
    L8_2 = A2_2
    L5_2 = L6_2 .. L7_2 .. L8_2
    L6_2 = L5_2
    L7_2 = "&dc="
    L8_2 = A4_2
    L5_2 = L6_2 .. L7_2 .. L8_2
    L6_2 = string
    L6_2 = L6_2.find
    L8_2 = A3_2
    L7_2 = A3_2.GetName
    L7_2 = L7_2(L8_2)
    L8_2 = "ConnoisseurComment"
    L6_2 = L6_2(L7_2, L8_2)
    if L6_2 then
      L6_2 = L5_2
      L7_2 = "&expert=1"
      L5_2 = L6_2 .. L7_2
    end
    L6_2 = UrlAddAuth
    L7_2 = L5_2
    L6_2 = L6_2(L7_2)
    L5_2 = L6_2
    L6_2 = Log
    L7_2 = "(:MiniWorksReqPrizeMapX, url = )"
    L8_2 = L5_2
    L7_2 = L7_2 .. L8_2
    L6_2(L7_2)
    if A4_2 and A4_2 == 1 then
      L6_2 = get_prize_comment_history
      L7_2 = A1_2
      L8_2 = A2_2
      L6_2 = L6_2(L7_2, L8_2)
      if L6_2 then
        L6_2 = Log
        L7_2 = "Have Prized! Can`t Prize Again!"
        L6_2(L7_2)
        return
      end
    elseif A4_2 and A4_2 == 2 then
      L6_2 = get_prize_comment_history
      L7_2 = A1_2
      L8_2 = A2_2
      L9_2 = 1
      L6_2 = L6_2(L7_2, L8_2, L9_2)
      if L6_2 then
        L6_2 = Log
        L7_2 = "Have Tread! Can`t Tread Again!"
        L6_2(L7_2)
        return
      else
      end
    end
    L6_2 = {}
    L6_2.wid = A1_2
    L6_2.comment_uin = A2_2
    L6_2._CommentObj = A3_2
    L6_2._dc = A4_2
    L7_2 = ns_http
    L7_2 = L7_2.func
    L7_2 = L7_2.rpc
    L8_2 = L5_2
    L9_2 = MiniWorksRespPrizeMap
    L10_2 = L6_2
    L11_2 = nil
    L12_2 = true
    L7_2(L8_2, L9_2, L10_2, L11_2, L12_2)
  end
end

MiniWorksReqPrizeMapX = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = ns_data
  L0_2 = L0_2.IsGameFunctionProhibited
  L1_2 = "mc"
  L2_2 = 10583
  L3_2 = 10584
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  if L0_2 then
    return
  end
  L0_2 = MiniWorksMapShare_CurrentMap
  if L0_2 then
    L1_2 = L0_2.black_stat
    if L1_2 then
      L1_2 = L0_2.black_stat
      if L1_2 ~= 1 then
        L1_2 = L0_2.black_stat
        if L1_2 ~= 2 then
          goto lbl_28
        end
      end
      L1_2 = ShowGameTipsWithoutFilter
      L2_2 = GetS
      L3_2 = 10570
      L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2 = L2_2(L3_2)
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2)
      return
    end
  end
  ::lbl_28::
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getUin
  L1_2 = L1_2(L2_2)
  L2_2 = MiniWorksMapShare_CurrentWid
  L3_2 = this
  L4_2 = L3_2
  L3_2 = L3_2.GetParentFrame
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.GetClientUserData
  L5_2 = 0
  L3_2 = L3_2(L4_2, L5_2)
  L4_2 = this
  L5_2 = L4_2
  L4_2 = L4_2.GetParentFrame
  L4_2 = L4_2(L5_2)
  L5_2 = CheckMiniWorksArchiveInfoCommentState
  L6_2 = L3_2
  L5_2 = L5_2(L6_2)
  if L5_2 ~= 0 then
    L5_2 = ShowGameTipsWithoutFilter
    L6_2 = GetS
    L7_2 = 10573
    L6_2, L7_2, L8_2, L9_2, L10_2 = L6_2(L7_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
    return
  end
  L5_2 = MiniWorksReqPrizeMapX
  L6_2 = L1_2
  L7_2 = L2_2
  L8_2 = L3_2
  L9_2 = L4_2
  L10_2 = 1
  L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  L5_2 = this
  L6_2 = L5_2
  L5_2 = L5_2.GetParentFrame
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.GetClientUserData
  L7_2 = 1
  L5_2 = L5_2(L6_2, L7_2)
  L6_2 = this
  L7_2 = L6_2
  L6_2 = L6_2.GetParentFrame
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.GetClientID
  L6_2 = L6_2(L7_2)
  L7_2 = L5_2 * 10
  L7_2 = L7_2 + L6_2
end

MiniWorksCommentPrizeBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = ns_data
  L0_2 = L0_2.IsGameFunctionProhibited
  L1_2 = "mc"
  L2_2 = 10583
  L3_2 = 10584
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  if L0_2 then
    return
  end
  L0_2 = MiniWorksMapShare_CurrentMap
  if L0_2 then
    L1_2 = L0_2.black_stat
    if L1_2 then
      L1_2 = L0_2.black_stat
      if L1_2 ~= 1 then
        L1_2 = L0_2.black_stat
        if L1_2 ~= 2 then
          goto lbl_28
        end
      end
      L1_2 = ShowGameTipsWithoutFilter
      L2_2 = GetS
      L3_2 = 10570
      L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2 = L2_2(L3_2)
      L1_2(L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2)
      return
    end
  end
  ::lbl_28::
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getUin
  L1_2 = L1_2(L2_2)
  L2_2 = MiniWorksMapShare_CurrentWid
  L3_2 = this
  L4_2 = L3_2
  L3_2 = L3_2.GetParentFrame
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.GetClientUserData
  L5_2 = 0
  L3_2 = L3_2(L4_2, L5_2)
  L4_2 = this
  L5_2 = L4_2
  L4_2 = L4_2.GetParentFrame
  L4_2 = L4_2(L5_2)
  L5_2 = CheckMiniWorksArchiveInfoCommentState
  L6_2 = L3_2
  L5_2 = L5_2(L6_2)
  if L5_2 ~= 0 then
    L5_2 = ShowGameTipsWithoutFilter
    L6_2 = GetS
    L7_2 = 10573
    L6_2, L7_2, L8_2, L9_2, L10_2 = L6_2(L7_2)
    L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
    return
  end
  L5_2 = MiniWorksReqPrizeMapX
  L6_2 = L1_2
  L7_2 = L2_2
  L8_2 = L3_2
  L9_2 = L4_2
  L10_2 = 2
  L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  L5_2 = this
  L6_2 = L5_2
  L5_2 = L5_2.GetParentFrame
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.GetClientUserData
  L7_2 = 1
  L5_2 = L5_2(L6_2, L7_2)
  L6_2 = this
  L7_2 = L6_2
  L6_2 = L6_2.GetParentFrame
  L6_2 = L6_2(L7_2)
  L7_2 = L6_2
  L6_2 = L6_2.GetClientID
  L6_2 = L6_2(L7_2)
  L7_2 = L5_2 * 10
  L7_2 = L7_2 + L6_2
end

MiniWorksCommentTreadBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getUin
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    L0_2 = get_default_uin
    L0_2 = L0_2()
  end
  L1_2 = MiniWorksMapShare_CurrentWid
  L2_2 = this
  L3_2 = L2_2
  L2_2 = L2_2.GetParentFrame
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetClientUserData
  L4_2 = 0
  L2_2 = L2_2(L3_2, L4_2)
  L3_2 = this
  L4_2 = L3_2
  L3_2 = L3_2.GetParentFrame
  L3_2 = L3_2(L4_2)
  L4_2 = mapservice
  L4_2 = L4_2.getserver
  L4_2 = L4_2()
  L5_2 = "/miniw/map/?act=rm_map_comment"
  L4_2 = L4_2 .. L5_2
  L5_2 = L4_2
  L6_2 = "&fn="
  L7_2 = L1_2
  L4_2 = L5_2 .. L6_2 .. L7_2
  L5_2 = L4_2
  L6_2 = "&comment_uin="
  L7_2 = L2_2
  L4_2 = L5_2 .. L6_2 .. L7_2
  L5_2 = UrlAddAuth
  L6_2 = L4_2
  L5_2 = L5_2(L6_2)
  L4_2 = L5_2
  L5_2 = ""
  L6_2 = CSOWorld
  L7_2 = L6_2
  L6_2 = L6_2.isGmCommandsEnabled
  L6_2 = L6_2(L7_2)
  if L6_2 then
    L6_2 = L5_2
    L7_2 = L1_2
    L8_2 = "#miniw_op_907#"
    L9_2 = os
    L9_2 = L9_2.time
    L9_2 = L9_2()
    L10_2 = "#"
    L11_2 = L0_2
    L5_2 = L6_2 .. L7_2 .. L8_2 .. L9_2 .. L10_2 .. L11_2
    L6_2 = Log
    L7_2 = "before md5 auth2 = "
    L8_2 = L5_2
    L7_2 = L7_2 .. L8_2
    L6_2(L7_2)
    L6_2 = gFunc_getmd5
    L7_2 = L5_2
    L6_2 = L6_2(L7_2)
    L5_2 = L6_2
    L6_2 = L4_2
    L7_2 = "&auth2="
    L8_2 = L5_2
    L4_2 = L6_2 .. L7_2 .. L8_2
  end
  L6_2 = Log
  L7_2 = "(MiniWorksCommentDeleteBtn_OnClick: url = )"
  L8_2 = L4_2
  L7_2 = L7_2 .. L8_2
  L6_2(L7_2)
  L6_2 = ns_http
  L6_2 = L6_2.func
  L6_2 = L6_2.rpc
  L7_2 = L4_2
  L8_2 = MiniWorksRespDeleteComment
  L9_2 = nil
  L10_2 = nil
  L11_2 = true
  L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
  L6_2 = table
  L6_2 = L6_2.insert
  L7_2 = t_DeleteCommentHistory
  L8_2 = {}
  L8_2.owid = L1_2
  L8_2.uin = L2_2
  L6_2(L7_2, L8_2)
end

MiniWorksCommentDeleteBtn_OnClick = L45_1

function L45_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2
  L2_2 = Log
  L3_2 = "MiniWorksRespDeleteComment:"
  L2_2(L3_2)
  L2_2 = Log
  L3_2 = "ret:"
  L2_2(L3_2)
  if A0_2 then
    L2_2 = A0_2.ret
    if L2_2 then
      L2_2 = A0_2.ret
      if L2_2 == 0 then
        L2_2 = MiniWorksDeleteCommentInHistory
        L3_2 = t_ConnoisseurCommentList
        L2_2(L3_2)
        L2_2 = MiniWorksDeleteCommentInHistory
        L3_2 = t_GoodCommentList
        L2_2(L3_2)
        L2_2 = MiniWorksDeleteCommentInHistory
        L3_2 = t_CommentList
        L2_2(L3_2)
        L2_2 = MiniWorksUpdateCommentInfoUI
        L3_2 = t_CommentList
        L4_2 = nil
        L5_2 = false
        L2_2(L3_2, L4_2, L5_2)
      end
    end
  end
end

MiniWorksRespDeleteComment = L45_1

function L45_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2
  if A0_2 then
    L1_2 = #A0_2
    if 0 < L1_2 then
      L1_2 = t_DeleteCommentHistory
      if L1_2 then
        L1_2 = t_DeleteCommentHistory
        L1_2 = #L1_2
        if 0 < L1_2 then
          L1_2 = Log
          L2_2 = "t_DeleteCommentHistory = "
          L1_2(L2_2)
          L1_2 = #A0_2
          L2_2 = 1
          L3_2 = -1
          for L4_2 = L1_2, L2_2, L3_2 do
            L5_2 = A0_2[L4_2]
            L5_2 = L5_2.uin
            L6_2 = MiniWorksMapShare_CurrentWid
            L7_2 = Log
            L8_2 = "i = "
            L9_2 = L4_2
            L10_2 = ", uin = "
            L11_2 = L5_2
            L8_2 = L8_2 .. L9_2 .. L10_2 .. L11_2
            L7_2(L8_2)
            L7_2 = 1
            L8_2 = t_DeleteCommentHistory
            L8_2 = #L8_2
            L9_2 = 1
            for L10_2 = L7_2, L8_2, L9_2 do
              L11_2 = t_DeleteCommentHistory
              L11_2 = L11_2[L10_2]
              L11_2 = L11_2.uin
              if L5_2 == L11_2 then
                L11_2 = t_DeleteCommentHistory
                L11_2 = L11_2[L10_2]
                L11_2 = L11_2.owid
                if L6_2 == L11_2 then
                  L11_2 = Log
                  L12_2 = "Delete Comment Is: owid = "
                  L13_2 = L6_2
                  L14_2 = ", uin = "
                  L15_2 = L5_2
                  L12_2 = L12_2 .. L13_2 .. L14_2 .. L15_2
                  L11_2(L12_2)
                  L11_2 = table
                  L11_2 = L11_2.remove
                  L12_2 = A0_2
                  L13_2 = L4_2
                  L11_2(L12_2, L13_2)
                  break
                end
              end
            end
          end
        end
      end
    end
  end
end

MiniWorksDeleteCommentInHistory = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetClientUserData
  L2_2 = 1
  L0_2 = L0_2(L1_2, L2_2)
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  L2_2 = L0_2 * 10
  L2_2 = L2_2 + L1_2
  L3_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L4_2 = "MINI_MAP_Comment_1"
  L5_2 = "CommentCard"
  L6_2 = "click"
  L7_2 = {}
  L7_2.slot = L2_2
  L3_2(L4_2, L5_2, L6_2, L7_2)
  L3_2 = this
  L4_2 = L3_2
  L3_2 = L3_2.GetClientUserData
  L5_2 = 0
  L3_2 = L3_2(L4_2, L5_2)
  L4_2 = getglobal
  L5_2 = "MiniWorksMapCommentBoxCommentFuncReportBtn"
  L4_2 = L4_2(L5_2)
  L5_2 = getglobal
  L6_2 = "MiniWorksMapCommentBoxCommentFuncDelBtn"
  L5_2 = L5_2(L6_2)
  L6_2 = getglobal
  L7_2 = "MiniWorksMapCommentBoxCommentFuncCopyBtn"
  L6_2 = L6_2(L7_2)
  L7_2 = getglobal
  L8_2 = "MiniWorksMapCommentBoxCommentFuncTranslateBtn"
  L7_2 = L7_2(L8_2)
  L8_2 = t_CommentFuncData
  L8_2.authUin = L3_2
  L8_2 = t_CommentFuncData
  L9_2 = this
  L8_2.commentObj = L9_2
  L8_2 = t_CommentFuncData
  L8_2 = L8_2.authUin
  L9_2 = AccountManager
  L10_2 = L9_2
  L9_2 = L9_2.getUin
  L9_2 = L9_2(L10_2)
  if L8_2 == L9_2 then
    L8_2 = getglobal
    L9_2 = "MiniWorksMapCommentBoxCommentFuncReportBtnNormal"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.SetGray
    L10_2 = true
    L8_2(L9_2, L10_2)
    L8_2 = getglobal
    L9_2 = "MiniWorksMapCommentBoxCommentFuncReportBtn"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.Disable
    L8_2(L9_2)
  else
    L8_2 = getglobal
    L9_2 = "MiniWorksMapCommentBoxCommentFuncReportBtnNormal"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.SetGray
    L10_2 = false
    L8_2(L9_2, L10_2)
    L8_2 = getglobal
    L9_2 = "MiniWorksMapCommentBoxCommentFuncReportBtn"
    L8_2 = L8_2(L9_2)
    L9_2 = L8_2
    L8_2 = L8_2.Enable
    L8_2(L9_2)
  end
  L8_2 = CheckMiniWorksArchiveInfoCommentState
  L9_2 = L3_2
  L8_2 = L8_2(L9_2)
  if L8_2 == 1 then
    L8_2 = ShowGameTipsWithoutFilter
    L9_2 = GetS
    L10_2 = 10573
    L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2 = L9_2(L10_2)
    L8_2(L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2)
    return
  end
  L8_2 = ArchiveWorldDesc
  if not L8_2 then
    L8_2 = isEnableNewLobby
    if L8_2 then
      L8_2 = isEnableNewLobby
      L8_2 = L8_2()
      if L8_2 then
        L8_2 = GetInst
        L9_2 = "lobbyDataManager"
        L8_2 = L8_2(L9_2)
        L9_2 = L8_2
        L8_2 = L8_2.GetCurSelectedArchiveData
        L8_2 = L8_2(L9_2)
        L9_2 = AccountManager
        L10_2 = L9_2
        L9_2 = L9_2.findWorldDesc
        L11_2 = L8_2
        L9_2 = L9_2(L10_2, L11_2)
        ArchiveWorldDesc = L9_2
        L10_2 = ArchiveWorldDesc
        L10_2 = L10_2.worldid
        ArchiveWorldDescWorldId = L10_2
      end
    end
  end
  L8_2 = CSOWorld
  L9_2 = L8_2
  L8_2 = L8_2.isGmCommandsEnabled
  L8_2 = L8_2(L9_2)
  if not L8_2 then
    L8_2 = ArchiveWorldDesc
    L8_2 = L8_2.realowneruin
    L9_2 = GetMyUin
    L9_2 = L9_2()
    if L8_2 == L9_2 then
      L8_2 = string
      L8_2 = L8_2.find
      L9_2 = this
      L10_2 = L9_2
      L9_2 = L9_2.GetName
      L9_2 = L9_2(L10_2)
      L10_2 = "ConnoisseurComment"
      L8_2 = L8_2(L9_2, L10_2)
      if not L8_2 then
        goto lbl_131
      end
    end
    L8_2 = getExpert
    L8_2 = L8_2()
    L8_2 = L8_2.stat
    if L8_2 ~= 2 then
      goto lbl_238
    end
    L8_2 = GetMyUin
    L8_2 = L8_2()
    if L3_2 ~= L8_2 then
      goto lbl_238
    end
  end
  ::lbl_131::
  L8_2 = getglobal
  L9_2 = "MiniWorksMapCommentBoxMask"
  L8_2 = L8_2(L9_2)
  L9_2 = L8_2
  L8_2 = L8_2.Show
  L8_2(L9_2)
  L8_2 = this
  L9_2 = L8_2
  L8_2 = L8_2.GetName
  L8_2 = L8_2(L9_2)
  L9_2 = getglobal
  L10_2 = "MiniWorksMapCommentBoxCommentFunc"
  L9_2 = L9_2(L10_2)
  L10_2 = L9_2
  L9_2 = L9_2.SetPoint
  L11_2 = "bottomright"
  L12_2 = L8_2
  L13_2 = "top"
  L14_2 = 130
  L15_2 = 20
  L9_2(L10_2, L11_2, L12_2, L13_2, L14_2, L15_2)
  L9_2 = if_open_google_translate_worker_shop
  L9_2 = L9_2()
  if L9_2 then
    L9_2 = t_CommentFuncData
    L9_2.authUin = L3_2
    L9_2 = t_CommentFuncData
    L10_2 = this
    L9_2.commentObj = L10_2
    L9_2 = string
    L9_2 = L9_2.find
    L10_2 = this
    L11_2 = L10_2
    L10_2 = L10_2.GetName
    L10_2 = L10_2(L11_2)
    L11_2 = "ConnoisseurComment"
    L9_2 = L9_2(L10_2, L11_2)
    if L9_2 then
      L9_2 = getglobal
      L10_2 = "MiniWorksMapCommentBoxCommentFunc"
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.SetClientUserData
      L11_2 = 0
      L12_2 = 1
      L9_2(L10_2, L11_2, L12_2)
    else
      L9_2 = getglobal
      L10_2 = "MiniWorksMapCommentBoxCommentFunc"
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.SetClientUserData
      L11_2 = 0
      L12_2 = 0
      L9_2(L10_2, L11_2, L12_2)
    end
    L10_2 = L4_2
    L9_2 = L4_2.Show
    L9_2(L10_2)
    L10_2 = L5_2
    L9_2 = L5_2.Show
    L9_2(L10_2)
    L10_2 = L6_2
    L9_2 = L6_2.SetAnchorOffset
    L11_2 = 25
    L12_2 = 2
    L9_2(L10_2, L11_2, L12_2)
    L10_2 = L6_2
    L9_2 = L6_2.Show
    L9_2(L10_2)
    L10_2 = L7_2
    L9_2 = L7_2.Show
    L9_2(L10_2)
  else
    L9_2 = t_CommentFuncData
    L9_2.authUin = L3_2
    L9_2 = t_CommentFuncData
    L10_2 = this
    L9_2.commentObj = L10_2
    L9_2 = string
    L9_2 = L9_2.find
    L10_2 = this
    L11_2 = L10_2
    L10_2 = L10_2.GetName
    L10_2 = L10_2(L11_2)
    L11_2 = "ConnoisseurComment"
    L9_2 = L9_2(L10_2, L11_2)
    if L9_2 then
      L9_2 = getglobal
      L10_2 = "MiniWorksMapCommentBoxCommentFunc"
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.SetClientUserData
      L11_2 = 0
      L12_2 = 1
      L9_2(L10_2, L11_2, L12_2)
    else
      L9_2 = getglobal
      L10_2 = "MiniWorksMapCommentBoxCommentFunc"
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.SetClientUserData
      L11_2 = 0
      L12_2 = 0
      L9_2(L10_2, L11_2, L12_2)
    end
    L10_2 = L4_2
    L9_2 = L4_2.Show
    L9_2(L10_2)
    L10_2 = L5_2
    L9_2 = L5_2.Show
    L9_2(L10_2)
    L10_2 = L6_2
    L9_2 = L6_2.Show
    L9_2(L10_2)
    L10_2 = L7_2
    L9_2 = L7_2.Hide
    L9_2(L10_2)
  end
  L9_2 = getglobal
  L10_2 = "MiniWorksMapCommentBoxCommentFunc"
  L9_2 = L9_2(L10_2)
  L10_2 = L9_2
  L9_2 = L9_2.Show
  L9_2(L10_2)
  goto lbl_291
  ::lbl_238::
  L8_2 = this
  L9_2 = L8_2
  L8_2 = L8_2.GetName
  L8_2 = L8_2(L9_2)
  L9_2 = getglobal
  L10_2 = "MiniWorksMapCommentBoxCommentFunc"
  L9_2 = L9_2(L10_2)
  L10_2 = L9_2
  L9_2 = L9_2.SetPoint
  L11_2 = "bottomright"
  L12_2 = L8_2
  L13_2 = "top"
  L14_2 = 130
  L15_2 = 20
  L9_2(L10_2, L11_2, L12_2, L13_2, L14_2, L15_2)
  L9_2 = getglobal
  L10_2 = "MiniWorksMapCommentBoxMask"
  L9_2 = L9_2(L10_2)
  L10_2 = L9_2
  L9_2 = L9_2.Show
  L9_2(L10_2)
  L9_2 = getglobal
  L10_2 = "MiniWorksMapCommentBoxCommentFunc"
  L9_2 = L9_2(L10_2)
  L10_2 = L9_2
  L9_2 = L9_2.Show
  L9_2(L10_2)
  L10_2 = L4_2
  L9_2 = L4_2.Show
  L9_2(L10_2)
  L9_2 = if_open_google_translate_worker_shop
  L9_2 = L9_2()
  if L9_2 then
    L9_2 = t_CommentFuncData
    L9_2.authUin = L3_2
    L9_2 = t_CommentFuncData
    L10_2 = this
    L9_2.commentObj = L10_2
    L10_2 = L5_2
    L9_2 = L5_2.Hide
    L9_2(L10_2)
    L10_2 = L6_2
    L9_2 = L6_2.SetAnchorOffset
    L11_2 = -150
    L12_2 = 2
    L9_2(L10_2, L11_2, L12_2)
    L10_2 = L6_2
    L9_2 = L6_2.Show
    L9_2(L10_2)
    L10_2 = L7_2
    L9_2 = L7_2.Show
    L9_2(L10_2)
  else
    L10_2 = L4_2
    L9_2 = L4_2.Show
    L9_2(L10_2)
    L10_2 = L5_2
    L9_2 = L5_2.Hide
    L9_2(L10_2)
    L10_2 = L6_2
    L9_2 = L6_2.Show
    L9_2(L10_2)
    L10_2 = L7_2
    L9_2 = L7_2.Hide
    L9_2(L10_2)
  end
  ::lbl_291::
  L8_2 = {}
  L9_2 = "MiniWorksMapCommentBoxCommentFuncReportBtn"
  L10_2 = "MiniWorksMapCommentBoxCommentFuncDelBtn"
  L11_2 = "MiniWorksMapCommentBoxCommentFuncCopyBtn"
  L12_2 = "MiniWorksMapCommentBoxCommentFuncTranslateBtn"
  L8_2[1] = L9_2
  L8_2[2] = L10_2
  L8_2[3] = L11_2
  L8_2[4] = L12_2
  L9_2 = 0
  L10_2 = 26
  L11_2 = 1
  L12_2 = #L8_2
  L13_2 = 1
  for L14_2 = L11_2, L12_2, L13_2 do
    L15_2 = getglobal
    L16_2 = L8_2[L14_2]
    L15_2 = L15_2(L16_2)
    L17_2 = L15_2
    L16_2 = L15_2.IsShown
    L16_2 = L16_2(L17_2)
    if L16_2 then
      L17_2 = L15_2
      L16_2 = L15_2.SetPoint
      L18_2 = "left"
      L19_2 = "MiniWorksMapCommentBoxCommentFunc"
      L20_2 = "left"
      L21_2 = L10_2
      L22_2 = -16
      L16_2(L17_2, L18_2, L19_2, L20_2, L21_2, L22_2)
      L9_2 = L9_2 + 1
      L17_2 = L15_2
      L16_2 = L15_2.GetWidth
      L16_2 = L16_2(L17_2)
      L16_2 = L10_2 + L16_2
      L10_2 = L16_2 + 26
    end
  end
  L11_2 = isEnableNewLobby
  if L11_2 then
    L11_2 = isEnableNewLobby
    L11_2 = L11_2()
    if L11_2 then
      L11_2 = getglobal
      L12_2 = "MiniWorksMapCommentBoxCommentFunc"
      L11_2 = L11_2(L12_2)
      L12_2 = L11_2
      L11_2 = L11_2.SetSize
      L13_2 = L10_2
      L14_2 = 114
      L11_2(L12_2, L13_2, L14_2)
    end
  end
end

MNGF_CommentTemplate_OnClick = L45_1

function L45_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "MiniWorksMapCommentBoxCommentFunc"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

MiniWorksArchiveInfoFrameCommentMask_OnClick = L45_1

function L45_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "MiniWorksMapCommentBoxMask"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
end

MiniWorksArchiveInfoFrameCommentFunc_OnHide = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  L0_2 = isEnableNewLobby
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = ArchiveWorldDesc
    if L0_2 then
      L0_2 = ArchiveWorldDesc
      L0_2 = L0_2.worldid
      L1_2 = AccountManager
      L2_2 = L1_2
      L1_2 = L1_2.getUin
      L1_2 = L1_2(L2_2)
      if L0_2 ~= L1_2 then
        L0_2 = standReportEvent
        L1_2 = "4"
        L2_2 = "MINI_MAPINFO_NODOWMLOAD_REVIEW"
        L3_2 = "Report"
        L4_2 = "click"
        L5_2 = {}
        L6_2 = tostring
        L7_2 = ArchiveWorldDesc
        L7_2 = L7_2.worldid
        L6_2 = L6_2(L7_2)
        L5_2.cid = L6_2
        L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
      end
    end
  end
  L0_2 = getglobal
  L1_2 = "MiniWorksMapCommentBoxCommentFunc"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = t_CommentFuncData
  L0_2 = L0_2.authUin
  L1_2 = t_CommentFuncData
  L1_2 = L1_2.commentObj
  L2_2 = Log
  L3_2 = "comment_uin = "
  L4_2 = L0_2
  L3_2 = L3_2 .. L4_2
  L2_2(L3_2)
  if L1_2 then
    L2_2 = InformControl
    L3_2 = L2_2
    L2_2 = L2_2.AddInformInfo
    L4_2 = 104
    L5_2 = L0_2
    L7_2 = L1_2
    L6_2 = L1_2.GetClientString
    L6_2 = L6_2(L7_2)
    L7_2 = ArchiveWorldDesc
    L7_2 = L7_2.fromowid
    L8_2 = GetS
    L9_2 = 10517
    L8_2 = L8_2(L9_2)
    L9_2 = "#c1ec832"
    L10_2 = GetS
    L11_2 = 10558
    L10_2 = L10_2(L11_2)
    L8_2 = L8_2 .. L9_2 .. L10_2
    L2_2 = L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2)
    L3_2 = L2_2
    L2_2 = L2_2.Enqueue
    L2_2(L3_2)
  end
  if L1_2 then
    L3_2 = L1_2
    L2_2 = L1_2.GetClientUserData
    L4_2 = 1
    L2_2 = L2_2(L3_2, L4_2)
    if L2_2 then
      goto lbl_70
    end
  end
  L2_2 = 0
  ::lbl_70::
  if L1_2 then
    L4_2 = L1_2
    L3_2 = L1_2.GetClientID
    L3_2 = L3_2(L4_2)
    if L3_2 then
      goto lbl_77
    end
  end
  L3_2 = 0
  ::lbl_77::
  L4_2 = L2_2 * 10
  L4_2 = L4_2 + L3_2
  L5_2 = isEnableNewLobby
  if L5_2 then
    L5_2 = isEnableNewLobby
    L5_2 = L5_2()
    if L5_2 then
      L5_2 = IsUIFrameShown
      L6_2 = "MapDetailInfo"
      L5_2 = L5_2(L6_2)
      if L5_2 then
        L5_2 = GetInst
        L6_2 = "UIManager"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.GetCtrl
        L7_2 = "MapDetailInfo"
        L5_2 = L5_2(L6_2, L7_2)
        L6_2 = L5_2
        L5_2 = L5_2.ReportWithMapId
        L7_2 = "MINI_MAPINFO_UPLOAD_REVIEW"
        L8_2 = "Report"
        L9_2 = "click"
        L5_2(L6_2, L7_2, L8_2, L9_2)
      end
    end
  end
end

MiniWorksArchiveInfoFrameCommentFuncReportBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = MessageBox
  L1_2 = 5
  L2_2 = GetS
  L3_2 = 1333
  L2_2 = L2_2(L3_2)
  
  function L3_2(A0_3)
    local L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3, L9_3, L10_3, L11_3, L12_3, L13_3
    if A0_3 == "left" then
      L1_3 = getglobal
      L2_3 = "MiniWorksMapCommentBoxCommentFunc"
      L1_3 = L1_3(L2_3)
      L2_3 = L1_3
      L1_3 = L1_3.Hide
      L1_3(L2_3)
      L1_3 = nil
      L2_3 = getglobal
      L3_3 = "MiniWorksMapCommentBoxCommentFunc"
      L2_3 = L2_3(L3_3)
      L3_3 = L2_3
      L2_3 = L2_3.GetClientUserData
      L4_3 = 0
      L2_3 = L2_3(L3_3, L4_3)
      if L2_3 == 1 then
        L1_3 = 1
      end
      L2_3 = AccountManager
      L3_3 = L2_3
      L2_3 = L2_3.getUin
      L2_3 = L2_3(L3_3)
      if not L2_3 then
        L2_3 = get_default_uin
        L2_3 = L2_3()
      end
      L3_3 = MiniWorksMapShare_CurrentWid
      L4_3 = t_CommentFuncData
      L4_3 = L4_3.authUin
      L5_3 = t_CommentFuncData
      L5_3 = L5_3.commentObj
      L6_3 = mapservice
      L6_3 = L6_3.getserver
      L6_3 = L6_3()
      L7_3 = "/miniw/map/?act=rm_map_comment"
      L6_3 = L6_3 .. L7_3
      L7_3 = L6_3
      L8_3 = "&fn="
      L9_3 = L3_3
      L6_3 = L7_3 .. L8_3 .. L9_3
      L7_3 = L6_3
      L8_3 = "&comment_uin="
      L9_3 = L4_3
      L6_3 = L7_3 .. L8_3 .. L9_3
      if L1_3 then
        L7_3 = L6_3
        L8_3 = "&expert=1"
        L6_3 = L7_3 .. L8_3
      end
      L7_3 = UrlAddAuth
      L8_3 = L6_3
      L7_3 = L7_3(L8_3)
      L6_3 = L7_3
      L7_3 = ""
      L8_3 = CSOWorld
      L9_3 = L8_3
      L8_3 = L8_3.isGmCommandsEnabled
      L8_3 = L8_3(L9_3)
      if L8_3 then
        L8_3 = L7_3
        L9_3 = L3_3
        L10_3 = "#miniw_op_907#"
        L11_3 = os
        L11_3 = L11_3.time
        L11_3 = L11_3()
        L12_3 = "#"
        L13_3 = L2_3
        L7_3 = L8_3 .. L9_3 .. L10_3 .. L11_3 .. L12_3 .. L13_3
        L8_3 = Log
        L9_3 = "before md5 auth2 = "
        L10_3 = L7_3
        L9_3 = L9_3 .. L10_3
        L8_3(L9_3)
        L8_3 = gFunc_getmd5
        L9_3 = L7_3
        L8_3 = L8_3(L9_3)
        L7_3 = L8_3
        L8_3 = L6_3
        L9_3 = "&auth2="
        L10_3 = L7_3
        L6_3 = L8_3 .. L9_3 .. L10_3
      end
      L8_3 = Log
      L9_3 = "(MiniWorksCommentDeleteBtn_OnClick: url = )"
      L10_3 = L6_3
      L9_3 = L9_3 .. L10_3
      L8_3(L9_3)
      L8_3 = ns_http
      L8_3 = L8_3.func
      L8_3 = L8_3.rpc
      L9_3 = L6_3
      L10_3 = MiniWorksRespDeleteComment
      L11_3 = nil
      L12_3 = nil
      L13_3 = true
      L8_3(L9_3, L10_3, L11_3, L12_3, L13_3)
      L8_3 = table
      L8_3 = L8_3.insert
      L9_3 = t_DeleteCommentHistory
      L10_3 = {}
      L10_3.owid = L3_3
      L10_3.uin = L4_3
      L8_3(L9_3, L10_3)
    end
  end
  
  L0_2(L1_2, L2_2, L3_2)
end

MiniWorksArchiveInfoFrameCommentFuncDelBtn_OnClick = L45_1

function L45_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L1_2 = t_CommentList
  if L1_2 then
    L1_2 = t_CommentList
    L1_2 = #L1_2
    if 0 < L1_2 then
      L1_2 = 1
      L2_2 = t_CommentList
      L2_2 = #L2_2
      L3_2 = 1
      for L4_2 = L1_2, L2_2, L3_2 do
        L5_2 = t_CommentList
        L5_2 = L5_2[L4_2]
        L5_2 = L5_2.uin
        if L5_2 == A0_2 then
          L5_2 = t_CommentList
          L5_2 = L5_2[L4_2]
          L5_2 = L5_2.black_stat
          if L5_2 == 1 then
            L5_2 = 1
            return L5_2
          end
        end
      end
    end
  end
  L1_2 = t_GoodCommentList
  if L1_2 then
    L1_2 = t_GoodCommentList
    L1_2 = #L1_2
    if 0 < L1_2 then
      L1_2 = 1
      L2_2 = t_GoodCommentList
      L2_2 = #L2_2
      L3_2 = 1
      for L4_2 = L1_2, L2_2, L3_2 do
        L5_2 = t_GoodCommentList
        L5_2 = L5_2[L4_2]
        L5_2 = L5_2.uin
        if L5_2 == A0_2 then
          L5_2 = t_GoodCommentList
          L5_2 = L5_2[L4_2]
          L5_2 = L5_2.black_stat
          if L5_2 == 1 then
            L5_2 = 1
            return L5_2
          end
        end
      end
    end
  end
  L1_2 = t_ConnoisseurCommentList
  if L1_2 then
    L1_2 = t_ConnoisseurCommentList
    L1_2 = #L1_2
    if 0 < L1_2 then
      L1_2 = 1
      L2_2 = t_ConnoisseurCommentList
      L2_2 = #L2_2
      L3_2 = 1
      for L4_2 = L1_2, L2_2, L3_2 do
        L5_2 = t_ConnoisseurCommentList
        L5_2 = L5_2[L4_2]
        L5_2 = L5_2.uin
        if L5_2 == A0_2 then
          L5_2 = t_ConnoisseurCommentList
          L5_2 = L5_2[L4_2]
          L5_2 = L5_2.black_stat
          if L5_2 == 1 then
            L5_2 = 1
            return L5_2
          end
        end
      end
    end
  end
  L1_2 = 0
  return L1_2
end

CheckMiniWorksArchiveInfoCommentState = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = isEnableNewLobby
  L0_2 = L0_2()
  if L0_2 then
    L0_2 = ArchiveWorldDesc
    if L0_2 then
      L0_2 = ArchiveWorldDesc
      L0_2 = L0_2.worldid
      L1_2 = AccountManager
      L2_2 = L1_2
      L1_2 = L1_2.getUin
      L1_2 = L1_2(L2_2)
      if L0_2 ~= L1_2 then
        L0_2 = standReportEvent
        L1_2 = "4"
        L2_2 = "MINI_MAPINFO_NODOWMLOAD_REVIEW"
        L3_2 = "Copy"
        L4_2 = "click"
        L5_2 = {}
        L6_2 = tostring
        L7_2 = ArchiveWorldDesc
        L7_2 = L7_2.worldid
        L6_2 = L6_2(L7_2)
        L5_2.cid = L6_2
        L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
      end
    end
  end
  L0_2 = t_CommentFuncData
  L0_2 = L0_2.authUin
  L1_2 = t_CommentFuncData
  L1_2 = L1_2.commentObj
  L2_2 = t_CommentList
  if L2_2 then
    L2_2 = t_CommentList
    L2_2 = #L2_2
    if 0 < L2_2 then
      L2_2 = 1
      L3_2 = t_CommentList
      L3_2 = #L3_2
      L4_2 = 1
      for L5_2 = L2_2, L3_2, L4_2 do
        L6_2 = t_CommentList
        L6_2 = L6_2[L5_2]
        L6_2 = L6_2.uin
        if L6_2 == L0_2 then
          L6_2 = string
          L6_2 = L6_2.gsub
          L7_2 = t_CommentList
          L7_2 = L7_2[L5_2]
          L7_2 = L7_2.msg
          L8_2 = "\n"
          L9_2 = " "
          L6_2 = L6_2(L7_2, L8_2, L9_2)
          L7_2 = GetClientInfo
          L7_2 = L7_2()
          L8_2 = L7_2
          L7_2 = L7_2.clickCopy
          L9_2 = L6_2
          L7_2(L8_2, L9_2)
          L7_2 = ShowGameTips
          L8_2 = GetS
          L9_2 = 739
          L8_2 = L8_2(L9_2)
          L9_2 = 3
          L7_2(L8_2, L9_2)
          L7_2 = getglobal
          L8_2 = "MiniWorksMapCommentBoxCommentFunc"
          L7_2 = L7_2(L8_2)
          L8_2 = L7_2
          L7_2 = L7_2.Hide
          L7_2(L8_2)
          return
        end
      end
    end
  end
  L2_2 = t_GoodCommentList
  if L2_2 then
    L2_2 = t_GoodCommentList
    L2_2 = #L2_2
    if 0 < L2_2 then
      L2_2 = 1
      L3_2 = t_GoodCommentList
      L3_2 = #L3_2
      L4_2 = 1
      for L5_2 = L2_2, L3_2, L4_2 do
        L6_2 = t_GoodCommentList
        L6_2 = L6_2[L5_2]
        L6_2 = L6_2.uin
        if L6_2 == L0_2 then
          L6_2 = string
          L6_2 = L6_2.gsub
          L7_2 = t_GoodCommentList
          L7_2 = L7_2[L5_2]
          L7_2 = L7_2.msg
          L8_2 = "\n"
          L9_2 = " "
          L6_2 = L6_2(L7_2, L8_2, L9_2)
          L7_2 = GetClientInfo
          L7_2 = L7_2()
          L8_2 = L7_2
          L7_2 = L7_2.clickCopy
          L9_2 = L6_2
          L7_2(L8_2, L9_2)
          L7_2 = ShowGameTips
          L8_2 = GetS
          L9_2 = 739
          L8_2 = L8_2(L9_2)
          L9_2 = 3
          L7_2(L8_2, L9_2)
          L7_2 = getglobal
          L8_2 = "MiniWorksMapCommentBoxCommentFunc"
          L7_2 = L7_2(L8_2)
          L8_2 = L7_2
          L7_2 = L7_2.Hide
          L7_2(L8_2)
          return
        end
      end
    end
  end
  L2_2 = t_ConnoisseurCommentList
  if L2_2 then
    L2_2 = t_ConnoisseurCommentList
    L2_2 = #L2_2
    if 0 < L2_2 then
      L2_2 = 1
      L3_2 = t_ConnoisseurCommentList
      L3_2 = #L3_2
      L4_2 = 1
      for L5_2 = L2_2, L3_2, L4_2 do
        L6_2 = t_ConnoisseurCommentList
        L6_2 = L6_2[L5_2]
        L6_2 = L6_2.uin
        if L6_2 == L0_2 then
          L6_2 = string
          L6_2 = L6_2.gsub
          L7_2 = t_ConnoisseurCommentList
          L7_2 = L7_2[L5_2]
          L7_2 = L7_2.msg
          L8_2 = "\n"
          L9_2 = " "
          L6_2 = L6_2(L7_2, L8_2, L9_2)
          L7_2 = GetClientInfo
          L7_2 = L7_2()
          L8_2 = L7_2
          L7_2 = L7_2.clickCopy
          L9_2 = L6_2
          L7_2(L8_2, L9_2)
          L7_2 = ShowGameTips
          L8_2 = GetS
          L9_2 = 739
          L8_2 = L8_2(L9_2)
          L9_2 = 3
          L7_2(L8_2, L9_2)
          L7_2 = getglobal
          L8_2 = "MiniWorksMapCommentBoxCommentFunc"
          L7_2 = L7_2(L8_2)
          L8_2 = L7_2
          L7_2 = L7_2.Hide
          L7_2(L8_2)
          return
        end
      end
    end
  end
  L2_2 = getglobal
  L3_2 = "MiniWorksMapCommentBoxCommentFunc"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Hide
  L2_2(L3_2)
  if L1_2 then
    L3_2 = L1_2
    L2_2 = L1_2.GetClientUserData
    L4_2 = 1
    L2_2 = L2_2(L3_2, L4_2)
    if L2_2 then
      goto lbl_173
    end
  end
  L2_2 = 0
  ::lbl_173::
  if L1_2 then
    L4_2 = L1_2
    L3_2 = L1_2.GetClientID
    L3_2 = L3_2(L4_2)
    if L3_2 then
      goto lbl_180
    end
  end
  L3_2 = 0
  ::lbl_180::
  L4_2 = L2_2 * 10
  L4_2 = L4_2 + L3_2
  L5_2 = isEnableNewLobby
  if L5_2 then
    L5_2 = isEnableNewLobby
    L5_2 = L5_2()
    if L5_2 then
      L5_2 = IsUIFrameShown
      L6_2 = "MapDetailInfo"
      L5_2 = L5_2(L6_2)
      if L5_2 then
        L5_2 = GetInst
        L6_2 = "UIManager"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.GetCtrl
        L7_2 = "MapDetailInfo"
        L5_2 = L5_2(L6_2, L7_2)
        L6_2 = L5_2
        L5_2 = L5_2.ReportWithMapId
        L7_2 = "MINI_MAPINFO_UPLOAD_REVIEW"
        L8_2 = "Copy"
        L9_2 = "click"
        L5_2(L6_2, L7_2, L8_2, L9_2)
      end
    end
  end
end

MiniWorksArchiveInfoFrameCommentFuncCopyBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = t_CommentFuncData
  L0_2 = L0_2.authUin
  L1_2 = t_CommentFuncData
  L1_2 = L1_2.commentObj
  L2_2 = t_CommentList
  if L2_2 then
    L2_2 = t_CommentList
    L2_2 = #L2_2
    if 0 < L2_2 then
      L2_2 = 1
      L3_2 = t_CommentList
      L3_2 = #L3_2
      L4_2 = 1
      for L5_2 = L2_2, L3_2, L4_2 do
        L6_2 = t_CommentList
        L6_2 = L6_2[L5_2]
        L6_2 = L6_2.uin
        if L6_2 == L0_2 then
          L6_2 = t_CommentList
          L6_2 = L6_2[L5_2]
          L6_2 = L6_2.translateText
          if L6_2 ~= nil then
            L6_2 = t_CommentList
            L6_2 = L6_2[L5_2]
            L6_2 = L6_2.translateText
            if L6_2 ~= "" then
              L6_2 = t_CommentList
              L6_2 = L6_2[L5_2]
              L6_2 = L6_2.isShowTranslated
              if L6_2 then
                L6_2 = t_CommentList
                L6_2 = L6_2[L5_2]
                L6_2.isShowTranslated = false
                break
              end
              L6_2 = t_CommentList
              L6_2 = L6_2[L5_2]
              L6_2.isShowTranslated = true
              break
            end
          end
          L6_2 = string
          L6_2 = L6_2.gsub
          L7_2 = t_CommentList
          L7_2 = L7_2[L5_2]
          L7_2 = L7_2.msg
          L8_2 = "\n"
          L9_2 = " "
          L6_2 = L6_2(L7_2, L8_2, L9_2)
          L7_2 = Google_Language_Translate
          L8_2 = L6_2
          L9_2 = get_game_lang_str
          L9_2, L10_2 = L9_2()
          L7_2 = L7_2(L8_2, L9_2, L10_2)
          if L7_2 ~= "" then
            L8_2 = t_CommentList
            L8_2 = L8_2[L5_2]
            L8_2.translateText = L7_2
            L8_2 = t_CommentList
            L8_2 = L8_2[L5_2]
            L8_2.isShowTranslated = true
            break
          end
          L8_2 = ShowGameTips
          L9_2 = GetS
          L10_2 = 2037
          L9_2 = L9_2(L10_2)
          L10_2 = 3
          L8_2(L9_2, L10_2)
          break
        end
      end
    end
  end
  L2_2 = t_GoodCommentList
  if L2_2 then
    L2_2 = t_GoodCommentList
    L2_2 = #L2_2
    if 0 < L2_2 then
      L2_2 = 1
      L3_2 = t_GoodCommentList
      L3_2 = #L3_2
      L4_2 = 1
      for L5_2 = L2_2, L3_2, L4_2 do
        L6_2 = t_GoodCommentList
        L6_2 = L6_2[L5_2]
        L6_2 = L6_2.uin
        if L6_2 == L0_2 then
          L6_2 = t_GoodCommentList
          L6_2 = L6_2[L5_2]
          L6_2 = L6_2.translateText
          if L6_2 ~= nil then
            L6_2 = t_GoodCommentList
            L6_2 = L6_2[L5_2]
            L6_2 = L6_2.translateText
            if L6_2 ~= "" then
              L6_2 = t_GoodCommentList
              L6_2 = L6_2[L5_2]
              L6_2 = L6_2.isShowTranslated
              if L6_2 then
                L6_2 = t_GoodCommentList
                L6_2 = L6_2[L5_2]
                L6_2.isShowTranslated = false
                break
              end
              L6_2 = t_GoodCommentList
              L6_2 = L6_2[L5_2]
              L6_2.isShowTranslated = true
              break
            end
          end
          L6_2 = string
          L6_2 = L6_2.gsub
          L7_2 = t_GoodCommentList
          L7_2 = L7_2[L5_2]
          L7_2 = L7_2.msg
          L8_2 = "\n"
          L9_2 = " "
          L6_2 = L6_2(L7_2, L8_2, L9_2)
          L7_2 = Google_Language_Translate
          L8_2 = L6_2
          L9_2 = get_game_lang_str
          L9_2, L10_2 = L9_2()
          L7_2 = L7_2(L8_2, L9_2, L10_2)
          if L7_2 ~= "" then
            L8_2 = t_GoodCommentList
            L8_2 = L8_2[L5_2]
            L8_2.translateText = L7_2
            L8_2 = t_GoodCommentList
            L8_2 = L8_2[L5_2]
            L8_2.isShowTranslated = true
            break
          end
          L8_2 = ShowGameTips
          L9_2 = GetS
          L10_2 = 2037
          L9_2 = L9_2(L10_2)
          L10_2 = 3
          L8_2(L9_2, L10_2)
          break
        end
      end
    end
  end
  L2_2 = t_ConnoisseurCommentList
  if L2_2 then
    L2_2 = t_ConnoisseurCommentList
    L2_2 = #L2_2
    if 0 < L2_2 then
      L2_2 = 1
      L3_2 = t_ConnoisseurCommentList
      L3_2 = #L3_2
      L4_2 = 1
      for L5_2 = L2_2, L3_2, L4_2 do
        L6_2 = t_ConnoisseurCommentList
        L6_2 = L6_2[L5_2]
        L6_2 = L6_2.uin
        if L6_2 == L0_2 then
          L6_2 = t_ConnoisseurCommentList
          L6_2 = L6_2[L5_2]
          L6_2 = L6_2.translateText
          if L6_2 ~= nil then
            L6_2 = t_ConnoisseurCommentList
            L6_2 = L6_2[L5_2]
            L6_2 = L6_2.translateText
            if L6_2 ~= "" then
              L6_2 = t_ConnoisseurCommentList
              L6_2 = L6_2[L5_2]
              L6_2 = L6_2.isShowTranslated
              if L6_2 then
                L6_2 = t_ConnoisseurCommentList
                L6_2 = L6_2[L5_2]
                L6_2.isShowTranslated = false
                break
              end
              L6_2 = t_ConnoisseurCommentList
              L6_2 = L6_2[L5_2]
              L6_2.isShowTranslated = true
              break
            end
          end
          L6_2 = string
          L6_2 = L6_2.gsub
          L7_2 = t_ConnoisseurCommentList
          L7_2 = L7_2[L5_2]
          L7_2 = L7_2.msg
          L8_2 = "\n"
          L9_2 = " "
          L6_2 = L6_2(L7_2, L8_2, L9_2)
          L7_2 = Google_Language_Translate
          L8_2 = L6_2
          L9_2 = get_game_lang_str
          L9_2, L10_2 = L9_2()
          L7_2 = L7_2(L8_2, L9_2, L10_2)
          if L7_2 ~= "" then
            L8_2 = t_ConnoisseurCommentList
            L8_2 = L8_2[L5_2]
            L8_2.translateText = L7_2
            L8_2 = t_ConnoisseurCommentList
            L8_2 = L8_2[L5_2]
            L8_2.isShowTranslated = true
            break
          end
          L8_2 = ShowGameTips
          L9_2 = GetS
          L10_2 = 2037
          L9_2 = L9_2(L10_2)
          L10_2 = 3
          L8_2(L9_2, L10_2)
          break
        end
      end
    end
  end
  L2_2 = MiniWorksUpdateCommentInfoUI
  L3_2 = t_CommentList
  L4_2 = nil
  L5_2 = false
  L2_2(L3_2, L4_2, L5_2)
  L2_2 = getglobal
  L3_2 = "MiniWorksMapCommentBoxCommentFunc"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Hide
  L2_2(L3_2)
end

MiniWorksArchiveInfoFrameCommentFuncTranslateBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  
  function L0_2()
    local L0_3, L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3, L9_3, L10_3, L11_3, L12_3
    L0_3 = Log
    L1_3 = "MiniWorksMapShare_CurrentUserUin\239\188\154"
    L2_3 = MiniWorksMapShare_CurrentUserUin
    L1_3 = L1_3 .. L2_3
    L0_3(L1_3)
    L0_3 = AccountManager
    L1_3 = L0_3
    L0_3 = L0_3.getUin
    L0_3 = L0_3(L1_3)
    L1_3 = MiniWorksMapShare_CurrentUserUin
    if L0_3 == L1_3 then
      L0_3 = SetShareScene
      L1_3 = "map|1"
      L0_3(L1_3)
    else
      L0_3 = SetShareScene
      L1_3 = "map|2"
      L0_3(L1_3)
    end
    L0_3 = AccountManager
    L1_3 = L0_3
    L0_3 = L0_3.findWorldDesc
    L2_3 = MiniWorksMapShare_CurrentWid
    L0_3 = L0_3(L1_3, L2_3)
    L1_3 = MiniWorksMapShare_CurrentMap
    L2_3 = L1_3.download_thumb_md5
    L3_3 = ".png_"
    L2_3 = L2_3 .. L3_3
    L3_3 = type
    L4_3 = L1_3.download_thumb_url
    L3_3 = L3_3(L4_3)
    if L3_3 == "string" then
      L3_3 = L1_3.download_thumb_url
      L3_3 = #L3_3
      if 10 <= L3_3 then
        L3_3 = ns_advert
        L3_3 = L3_3.func
        L3_3 = L3_3.trimUrlFile
        L4_3 = L1_3.download_thumb_url
        L3_3 = L3_3(L4_3)
        L4_3 = "_"
        L2_3 = L3_3 .. L4_3
      end
    end
    L3_3 = GetClientInfo
    L3_3 = L3_3()
    L4_3 = L3_3
    L3_3 = L3_3.getDataDir
    L3_3 = L3_3(L4_3)
    L4_3 = "data/http/thumbs/"
    L5_3 = L2_3
    L3_3 = L3_3 .. L4_3 .. L5_3
    L4_3 = ClientUrl
    L5_3 = L4_3
    L4_3 = L4_3.GetUrlString
    L6_3 = "HttpOpenMiniWorld"
    L7_3 = ""
    L4_3 = L4_3(L5_3, L6_3, L7_3)
    L5_3 = "type=m&i="
    L6_3 = tostring
    L7_3 = L1_3.owid
    L6_3 = L6_3(L7_3)
    L4_3 = L4_3 .. L5_3 .. L6_3
    L5_3 = ""
    L6_3 = tonumber
    L7_3 = L1_3.push_up3
    L6_3 = L6_3(L7_3)
    L7_3 = ""
    if 0 < L6_3 then
      L8_3 = GetS
      L9_3 = 1501
      L10_3 = L1_3.name
      L11_3 = L1_3.download_count
      L12_3 = L1_3.push_up3
      L8_3 = L8_3(L9_3, L10_3, L11_3, L12_3)
      L7_3 = L8_3
    else
      L8_3 = GetS
      L9_3 = 1500
      L10_3 = L1_3.name
      L11_3 = L1_3.download_count
      L8_3 = L8_3(L9_3, L10_3, L11_3)
      L7_3 = L8_3
    end
    L6_3 = nil
    L8_3 = SetShareData
    L9_3 = L3_3
    L10_3 = L4_3
    L11_3 = L5_3
    L12_3 = L7_3
    L8_3(L9_3, L10_3, L11_3, L12_3)
    L8_3 = {}
    L9_3 = t_share_data
    L9_3 = L9_3.ShareType
    L9_3 = L9_3.MAP
    L8_3.shareType = L9_3
    L9_3 = MiniWorksMapShare_CurrentWid
    L8_3.fromowid = L9_3
    L9_3 = t_share_data
    L10_3 = L9_3
    L9_3 = L9_3.SetMiniShareParameters
    L11_3 = L8_3
    L9_3(L10_3, L11_3)
    L9_3 = SetMiniWorkShareFrame
    L10_3 = L1_3
    L9_3(L10_3)
    L9_3 = ShareToDynamic
    L10_3 = L9_3
    L9_3 = L9_3.SetActionParameter
    L11_3 = 25
    L12_3 = L1_3.owid
    L9_3(L10_3, L11_3, L12_3)
  end
  
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.findWorldDesc
  L3_2 = MiniWorksMapShare_CurrentWid
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.findWorldDesc
    L4_2 = MiniWorksMapShare_CurrentWid
    L2_2 = L2_2(L3_2, L4_2)
    L2_2 = L2_2.owneruin
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.getUin
    L3_2 = L3_2(L4_2)
    if L2_2 == L3_2 then
      L4_2 = ShareArchiveInfoFrameCanShare
      L5_2 = true
      L6_2 = GetS
      L7_2 = 344
      L6_2, L7_2 = L6_2(L7_2)
      L4_2 = L4_2(L5_2, L6_2, L7_2)
      if L4_2 then
        L4_2 = L0_2
        L4_2()
      end
    else
      L4_2 = L0_2
      L4_2()
    end
  else
    L2_2 = L0_2
    L2_2()
  end
  L2_2 = MiniWorksMapShare_CurrentWid
  if L2_2 then
    L2_2 = tostring
    L3_2 = MiniWorksMapShare_CurrentWid
    L2_2 = L2_2(L3_2)
    if L2_2 then
      goto lbl_45
    end
  end
  L2_2 = "0"
  ::lbl_45::
  L3_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L4_2 = "MINI_MAP_DETAIL_1"
  L5_2 = "MapShare"
  L6_2 = "click"
  L7_2 = {}
  L7_2.cid = L2_2
  L3_2(L4_2, L5_2, L6_2, L7_2)
  L3_2 = GetInst
  L4_2 = "UserTaskInterface"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.UserTaskEventReport
  L5_2 = "ShareMaps"
  L6_2 = 1
  L3_2(L4_2, L5_2, L6_2)
end

ArchiveInfoFrameIntroduceShareBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = MapRewardClass
  L1_2 = L0_2
  L0_2 = L0_2.GetRewardState
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.worldid
  L0_2 = L0_2(L1_2, L2_2)
  if L0_2 == 0 then
    L1_2 = MapRewardClass
    L2_2 = L1_2
    L1_2 = L1_2.SetMapsReward
    L3_2 = MiniWorksMapShare_CurrentWid
    L4_2 = MiniWorksMapShare_CurrentUserUin
    L5_2 = ArchiveWorldDesc
    L5_2 = L5_2.realNickName
    L6_2 = ArchiveWorldDesc
    L6_2 = L6_2.ownerIconFrame
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
    L1_2 = ArchiveGradeFrameRewardBtnClicked
    L1_2()
  elseif L0_2 == 1 then
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 21784
    L2_2, L3_2, L4_2, L5_2, L6_2 = L2_2(L3_2)
    L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
  end
  L1_2 = ArchiveWorldDesc
  if L1_2 then
    L1_2 = ArchiveWorldDesc
    L1_2 = L1_2.worldid
    if L1_2 then
      L1_2 = tostring
      L2_2 = ArchiveWorldDesc
      L2_2 = L2_2.worldid
      L1_2 = L1_2(L2_2)
      if L1_2 then
        goto lbl_41
      end
    end
  end
  L1_2 = "0"
  ::lbl_41::
  L2_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L3_2 = "MINI_MAP_DETAIL_1"
  L4_2 = "MapLike"
  L5_2 = "click"
  L6_2 = {}
  L6_2.cid = L1_2
  L2_2(L3_2, L4_2, L5_2, L6_2)
end

ArchiveInfoFrameIntroduceRewardBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2
  L0_2 = getglobal
  L1_2 = "MiniWorksShareMapFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Hide
  L0_2(L1_2)
  L0_2 = t_share_data
  L1_2 = L0_2
  L0_2 = L0_2.ShowNextRewardDisplay
  L0_2(L1_2)
end

MiniWorksShareMapFrameBackBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = MiniWorksShareMapFrame_GetTitle
  L0_2 = L0_2()
  L1_2 = getglobal
  L2_2 = "MiniWorksShareMapFrameTitle"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = L0_2
  L1_2(L2_2, L3_2)
  L1_2 = MiniWorksShareMapLoadFriendInfo
  L1_2()
  L1_2 = getglobal
  L2_2 = "MiniWorksMapCommentBox"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.setDealMsg
  L3_2 = false
  L1_2(L2_2, L3_2)
end

MiniWorksShareMapFrame_OnShow = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = t_share_data
  L0_2 = L0_2.ShareType
  L1_2 = t_share_data
  L2_2 = L1_2
  L1_2 = L1_2.GetMiniShareParameters
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2.shareType
  if not L2_2 then
    L2_2 = L0_2.TEXT
  end
  L1_2.shareType = L2_2
  L2_2 = GetS
  L3_2 = 1070
  L2_2 = L2_2(L3_2)
  L3_2 = L1_2.shareType
  L4_2 = L0_2.MAP
  if L3_2 == L4_2 then
    L3_2 = GetS
    L4_2 = 6057
    L3_2 = L3_2(L4_2)
    L2_2 = L3_2
  else
    L3_2 = L1_2.shareType
    L4_2 = L0_2.SKIN
    if L3_2 ~= L4_2 then
      L3_2 = L1_2.shareType
      L4_2 = L0_2.CHAMELEON
      if L3_2 ~= L4_2 then
        goto lbl_37
      end
    end
    L3_2 = GetS
    L4_2 = 6074
    L3_2 = L3_2(L4_2)
    L4_2 = L2_2
    L2_2 = L3_2 .. L4_2
    goto lbl_103
    ::lbl_37::
    L3_2 = L1_2.shareType
    L4_2 = L0_2.RIDE
    if L3_2 == L4_2 then
      L3_2 = GetS
      L4_2 = 3621
      L3_2 = L3_2(L4_2)
      L4_2 = L2_2
      L2_2 = L3_2 .. L4_2
    else
      L3_2 = L1_2.shareType
      L4_2 = L0_2.ROLE
      if L3_2 == L4_2 then
        L3_2 = GetS
        L4_2 = 3127
        L3_2 = L3_2(L4_2)
        L4_2 = L2_2
        L2_2 = L3_2 .. L4_2
      else
        L3_2 = L1_2.shareType
        L4_2 = L0_2.AVATAR
        if L3_2 == L4_2 then
          L3_2 = GetS
          L4_2 = 3126
          L3_2 = L3_2(L4_2)
          L4_2 = L2_2
          L2_2 = L3_2 .. L4_2
        else
          L3_2 = L1_2.shareType
          L4_2 = L0_2.SCREENSHOT
          if L3_2 == L4_2 then
          else
            L3_2 = L1_2.shareType
            L4_2 = L0_2.BATTLE_VICTORY
            if L3_2 == L4_2 then
              L3_2 = GetS
              L4_2 = 6057
              L3_2 = L3_2(L4_2)
              L2_2 = L3_2
            else
              L3_2 = L1_2.shareType
              L4_2 = L0_2.BATTLE_FAILURE
              if L3_2 == L4_2 then
                L3_2 = GetS
                L4_2 = 6057
                L3_2 = L3_2(L4_2)
                L2_2 = L3_2
              else
                L3_2 = L1_2.shareType
                L4_2 = L0_2.ACHIEVE
                if L3_2 == L4_2 then
                  L3_2 = GetS
                  L4_2 = 20608
                  L3_2 = L3_2(L4_2)
                  L2_2 = L3_2
                else
                  L3_2 = GetS
                  L4_2 = 1070
                  L3_2 = L3_2(L4_2)
                  L2_2 = L3_2
                end
              end
            end
          end
        end
      end
    end
  end
  ::lbl_103::
  return L2_2
end

MiniWorksShareMapFrame_GetTitle = L45_1

function L45_1()
  local L0_2, L1_2, L2_2
  L0_2 = getglobal
  L1_2 = "MiniWorksMapCommentBox"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.setDealMsg
  L2_2 = true
  L0_2(L1_2, L2_2)
  L0_2 = t_share_data
  L1_2 = L0_2
  L0_2 = L0_2.ShowNextRewardDisplay
  L0_2(L1_2)
end

MiniWorksShareMapFrame_OnHide = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2, L20_2, L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2
  L0_2 = _G
  L0_2 = L0_2.getglobal
  L1_2 = 0
  L2_2 = friendservice
  L2_2 = L2_2.enabled
  if L2_2 then
    L2_2 = friendservice
    L2_2 = L2_2.myfriends
    L1_2 = #L2_2
  else
    L2_2 = BuddyManager
    L3_2 = L2_2
    L2_2 = L2_2.getBuddyNum
    L2_2 = L2_2(L3_2)
    L1_2 = L2_2
  end
  L2_2 = L0_2
  L3_2 = "MiniWorksShareMapFrameNoThingBkg"
  L2_2 = L2_2(L3_2)
  L3_2 = L0_2
  L4_2 = "MiniWorksShareMapFrameNoThingTxt"
  L3_2 = L3_2(L4_2)
  if L1_2 <= 0 then
    L5_2 = L2_2
    L4_2 = L2_2.Show
    L4_2(L5_2)
    L5_2 = L3_2
    L4_2 = L3_2.Show
    L4_2(L5_2)
  else
    L5_2 = L2_2
    L4_2 = L2_2.Hide
    L4_2(L5_2)
    L5_2 = L3_2
    L4_2 = L3_2.Hide
    L4_2(L5_2)
  end
  L4_2 = 0
  L5_2 = 10
  L6_2 = 109
  L7_2 = L4_2 + L5_2
  L8_2 = "MiniWorksShareMapFrameBoxPlane"
  L9_2 = 0
  L10_2 = 1
  L11_2 = 200
  L12_2 = 1
  for L13_2 = L10_2, L11_2, L12_2 do
    L14_2 = nil
    L15_2 = nil
    L9_2 = L9_2 + 1
    L16_2 = "MiniWorksShareMapFrame"
    L17_2 = "Archive"
    L18_2 = L13_2
    L14_2 = L16_2 .. L17_2 .. L18_2
    L16_2 = HasUIFrame
    L17_2 = L14_2
    L16_2 = L16_2(L17_2)
    if not L16_2 then
      break
    end
    L16_2 = L0_2
    L17_2 = L14_2
    L16_2 = L16_2(L17_2)
    L15_2 = L16_2
    L16_2 = nil
    L17_2 = friendservice
    L17_2 = L17_2.enabled
    if not L17_2 then
      L17_2 = BuddyManager
      L18_2 = L17_2
      L17_2 = L17_2.getBuddyDetail
      L19_2 = L9_2 - 1
      L17_2 = L17_2(L18_2, L19_2)
      L16_2 = L17_2
    else
      L17_2 = friendservice
      L17_2 = L17_2.myfriends
      L16_2 = L17_2[L9_2]
      if L16_2 then
        L17_2 = L16_2.uin
        if L17_2 == 1000001000 then
          L17_2 = L9_2 + 1
          if L1_2 < L17_2 then
            L16_2 = nil
          else
            L9_2 = L9_2 + 1
            L17_2 = friendservice
            L17_2 = L17_2.myfriends
            L16_2 = L17_2[L9_2]
          end
        end
      end
    end
    if L13_2 <= L1_2 and L16_2 then
      L18_2 = L15_2
      L17_2 = L15_2.Show
      L17_2(L18_2)
      L18_2 = L15_2
      L17_2 = L15_2.SetPoint
      L19_2 = "top"
      L20_2 = "MiniWorksShareMapFrameBoxPlane"
      L21_2 = "top"
      L22_2 = 0
      L23_2 = L7_2
      L17_2(L18_2, L19_2, L20_2, L21_2, L22_2, L23_2)
      L17_2 = L7_2 + L5_2
      L7_2 = L17_2 + L6_2
      L17_2 = L0_2
      L18_2 = L14_2
      L19_2 = "HeadBtn"
      L20_2 = "Icon"
      L18_2 = L18_2 .. L19_2 .. L20_2
      L17_2 = L17_2(L18_2)
      L18_2 = L0_2
      L19_2 = L14_2
      L20_2 = "HeadBtn"
      L21_2 = "IconFrame"
      L19_2 = L19_2 .. L20_2 .. L21_2
      L18_2 = L18_2(L19_2)
      L19_2 = friendservice
      L19_2 = L19_2.enabled
      if not L19_2 then
        L19_2 = L16_2.model
        L20_2 = L16_2.skinid
        if 0 < L20_2 then
          L21_2 = RoleSkinCsv
          L22_2 = L21_2
          L21_2 = L21_2.get
          L23_2 = L20_2
          L21_2 = L21_2(L22_2, L23_2)
          if L21_2 ~= nil then
            L19_2 = L21_2.Head
          end
        end
        L22_2 = L17_2
        L21_2 = L17_2.SetTexture
        L23_2 = "ui/roleicons/"
        L24_2 = L19_2
        L25_2 = ".png"
        L23_2 = L23_2 .. L24_2 .. L25_2
        L21_2(L22_2, L23_2)
      else
        L19_2 = UpdateFriendHead
        L21_2 = L17_2
        L20_2 = L17_2.GetName
        L20_2 = L20_2(L21_2)
        L22_2 = L18_2
        L21_2 = L18_2.GetName
        L21_2 = L21_2(L22_2)
        L22_2 = L16_2
        L19_2(L20_2, L21_2, L22_2)
      end
      L19_2 = L0_2
      L20_2 = L14_2
      L21_2 = "Name"
      L20_2 = L20_2 .. L21_2
      L19_2 = L19_2(L20_2)
      L21_2 = L19_2
      L20_2 = L19_2.SetText
      L22_2 = L16_2.name
      L20_2(L21_2, L22_2)
      L21_2 = L19_2
      L20_2 = L19_2.SetText
      L22_2 = ReplaceFilterString
      L23_2 = L16_2.name
      if not L23_2 then
        L23_2 = ""
      end
      L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2 = L22_2(L23_2)
      L20_2(L21_2, L22_2, L23_2, L24_2, L25_2, L26_2, L27_2, L28_2, L29_2, L30_2)
      L20_2 = L0_2
      L21_2 = L14_2
      L22_2 = "Mini"
      L21_2 = L21_2 .. L22_2
      L20_2 = L20_2(L21_2)
      L22_2 = L20_2
      L21_2 = L20_2.SetText
      L23_2 = "("
      L24_2 = L16_2.uin
      L25_2 = ")"
      L23_2 = L23_2 .. L24_2 .. L25_2
      L21_2(L22_2, L23_2)
      L21_2 = L16_2.gender
      if not L21_2 then
        L21_2 = 0
      end
      L22_2 = friendservice
      L22_2 = L22_2.myfriends
      L23_2 = 1
      L24_2 = #L22_2
      L25_2 = 1
      for L26_2 = L23_2, L24_2, L25_2 do
        L27_2 = L22_2[L26_2]
        L27_2 = L27_2.uin
        if L27_2 then
          L27_2 = L22_2[L26_2]
          L27_2 = L27_2.uin
          L28_2 = L16_2.uin
          if L27_2 == L28_2 then
            L27_2 = print
            L28_2 = "MiniWorksShareMapLoadFriendInfo(): myfriends[i] = "
            L29_2 = L22_2[L26_2]
            L27_2(L28_2, L29_2)
            L27_2 = L22_2[L26_2]
            L27_2 = L27_2.gender
            L21_2 = L27_2 or L21_2
            if not L27_2 then
              L21_2 = 2
            end
          end
        end
      end
      L23_2 = L0_2
      L24_2 = L14_2
      L25_2 = "GenderIcon"
      L24_2 = L24_2 .. L25_2
      L23_2 = L23_2(L24_2)
      if L21_2 == 0 then
        L25_2 = L23_2
        L24_2 = L23_2.SetTexUV
        L26_2 = "icon_male"
        L24_2(L25_2, L26_2)
      elseif L21_2 == 1 then
        L25_2 = L23_2
        L24_2 = L23_2.SetTexUV
        L26_2 = "icon_female"
        L24_2(L25_2, L26_2)
      else
        L25_2 = L23_2
        L24_2 = L23_2.SetTexUV
        L26_2 = "icon_sex"
        L24_2(L25_2, L26_2)
      end
      L24_2 = L14_2
      L25_2 = "ShareBtn"
      L24_2 = L24_2 .. L25_2
      L25_2 = L0_2
      L26_2 = L24_2
      L25_2 = L25_2(L26_2)
      L26_2 = L0_2
      L27_2 = L24_2
      L28_2 = "Normal"
      L27_2 = L27_2 .. L28_2
      L26_2 = L26_2(L27_2)
      L27_2 = L0_2
      L28_2 = L24_2
      L29_2 = "PushedBG"
      L28_2 = L28_2 .. L29_2
      L27_2 = L27_2(L28_2)
      L29_2 = L25_2
      L28_2 = L25_2.Enable
      L28_2(L29_2)
      L29_2 = L26_2
      L28_2 = L26_2.SetGray
      L30_2 = false
      L28_2(L29_2, L30_2)
      L29_2 = L27_2
      L28_2 = L27_2.SetGray
      L30_2 = false
      L28_2(L29_2, L30_2)
    else
      L18_2 = L15_2
      L17_2 = L15_2.Hide
      L17_2(L18_2)
    end
    if 440 < L7_2 then
      L17_2 = L0_2
      L18_2 = L8_2
      L17_2 = L17_2(L18_2)
      L19_2 = L17_2
      L18_2 = L17_2.SetSize
      L21_2 = L17_2
      L20_2 = L17_2.GetWidth
      L20_2 = L20_2(L21_2)
      L21_2 = L7_2
      L18_2(L19_2, L20_2, L21_2)
    end
  end
end

MiniWorksShareMapLoadFriendInfo = L45_1

function L45_1()
  local L0_2, L1_2
  L0_2 = GetClientInfo
  L0_2 = L0_2()
  L1_2 = L0_2
  L0_2 = L0_2.isPC
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    goto lbl_22
    L0_2 = IsAndroidBlockark
    L0_2 = L0_2()
    if not L0_2 then
      goto lbl_22
    end
    L0_2 = IsProtectMode
    L0_2 = L0_2()
    if not L0_2 then
      goto lbl_22
    end
  end
  L0_2 = getglobal
  L1_2 = "MiniWorksShareMapFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  goto lbl_27
  ::lbl_22::
  L0_2 = getglobal
  L1_2 = "ShareOnOptionMenuFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Show
  L0_2(L1_2)
  ::lbl_27::
end

ShowShareFrame = L45_1

function L45_1()
  local L0_2, L1_2
  L0_2 = MiniWorksShareMapArchiveTemplateShareBtn_OnClick
  L0_2()
end

ShareToBuddiesTemplateShareBtn_OnClick = L45_1

function L45_1(A0_2, A1_2, A2_2, A3_2, A4_2)
  local L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L5_2 = ReqSendShareMapMessage
  L6_2 = A0_2
  L7_2 = A1_2
  L8_2 = A2_2
  L9_2 = A3_2
  L10_2 = A4_2
  L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
end

ReqSendShareMessage = L45_1

function L45_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2
  L2_2 = RespSendShareMapMessage
  L3_2 = A0_2
  L4_2 = A1_2
  L2_2(L3_2, L4_2)
end

RespSendShareMessage = L45_1

function L45_1(A0_2)
  local L1_2, L2_2
  L1_2 = RespSendShareMapMessage_UIHandle
  L2_2 = A0_2
  L1_2(L2_2)
end

RespSendShareMessage_UIHandle = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2
  L0_2 = statisticsGameEvent
  L1_2 = 1901
  L2_2 = "%s"
  L3_2 = "fx_game"
  L4_2 = "%s"
  L5_2 = GetShareScene
  L5_2 = L5_2()
  L6_2 = "%s"
  L7_2 = GetShareModelId
  L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2 = L7_2()
  L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2)
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L2_2 = L0_2
  L1_2 = L0_2.GetName
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = L1_2
  L4_2 = "Mini"
  L3_2 = L3_2 .. L4_2
  L2_2 = L2_2(L3_2)
  L4_2 = L2_2
  L3_2 = L2_2.GetText
  L3_2 = L3_2(L4_2)
  L4_2 = string
  L4_2 = L4_2.find
  L5_2 = L3_2
  L6_2 = "%p"
  L4_2 = L4_2(L5_2, L6_2)
  if L4_2 then
    L4_2 = string
    L4_2 = L4_2.sub
    L5_2 = L3_2
    L6_2 = 2
    L7_2 = -2
    L4_2 = L4_2(L5_2, L6_2, L7_2)
    L3_2 = L4_2
  end
  L4_2 = tonumber
  L5_2 = L3_2
  L4_2 = L4_2(L5_2)
  L3_2 = L4_2
  if not L3_2 then
    return
  end
  L4_2 = nil
  L5_2 = t_share_data
  L6_2 = L5_2
  L5_2 = L5_2.GetMiniShareParameters
  L5_2 = L5_2(L6_2)
  L6_2 = JSON
  L7_2 = L6_2
  L6_2 = L6_2.encode
  L8_2 = L5_2
  L6_2 = L6_2(L7_2, L8_2)
  L4_2 = L6_2
  L6_2 = nil
  L7_2 = L5_2.shareType
  L8_2 = t_share_data
  L8_2 = L8_2.ShareType
  L8_2 = L8_2.TEXT
  if L7_2 == L8_2 then
    L6_2 = L5_2.content
  end
  L7_2 = Log
  L8_2 = "ReqSendShareExtendDataMessage(): tostring(tShareParams) = "
  L9_2 = table
  L9_2 = L9_2.tostring
  L10_2 = L5_2
  L9_2 = L9_2(L10_2)
  L8_2 = L8_2 .. L9_2
  L7_2(L8_2)
  L7_2 = ReqSendShareExtendDataMessage
  L8_2 = AccountManager
  L9_2 = L8_2
  L8_2 = L8_2.getUin
  L8_2 = L8_2(L9_2)
  L9_2 = L3_2
  L10_2 = L4_2
  L11_2 = RespSendShareMessage_UIHandle
  L12_2 = L0_2
  L13_2 = L6_2
  L7_2(L8_2, L9_2, L10_2, L11_2, L12_2, L13_2)
end

MiniWorksShareMapArchiveTemplateShareBtn_OnClick = L45_1

function L45_1(A0_2, A1_2, A2_2, A3_2, A4_2, A5_2)
  local L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2
  L6_2 = print
  L7_2 = "ReqSendShareExtendDataMessage"
  L6_2(L7_2)
  L6_2 = print
  L7_2 = "ReqSendShareExtendDataMessage(): jsonExtendData = "
  L8_2 = A2_2
  L7_2 = L7_2 .. L8_2
  L6_2(L7_2)
  L6_2 = ns_http
  L6_2 = L6_2.func
  L6_2 = L6_2.base64_encode
  L7_2 = A2_2
  L6_2 = L6_2(L7_2)
  L7_2 = ns_http
  L7_2 = L7_2.func
  L7_2 = L7_2.url_encode
  L8_2 = L6_2
  L7_2 = L7_2(L8_2)
  L8_2 = print
  L9_2 = "ReqSendShareExtendDataMessage(): encode_jsonStr = "
  L10_2 = L7_2
  L9_2 = L9_2 .. L10_2
  L8_2(L9_2)
  L8_2 = CreateFriendRequest
  L9_2 = "/server/friend"
  L8_2 = L8_2(L9_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "apiid"
  L11_2 = GetClientInfo
  L11_2 = L11_2()
  L12_2 = L11_2
  L11_2 = L11_2.GetAppId
  L11_2, L12_2, L13_2 = L11_2(L12_2)
  L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2, L13_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "cmd"
  L11_2 = "send_chat_msg"
  L8_2 = L8_2(L9_2, L10_2, L11_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "country"
  L11_2 = get_game_country
  L11_2, L12_2, L13_2 = L11_2()
  L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2, L13_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "des_uin"
  L11_2 = A1_2
  L8_2 = L8_2(L9_2, L10_2, L11_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "lang"
  L11_2 = get_game_lang
  L11_2, L12_2, L13_2 = L11_2()
  L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2, L13_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "msg"
  L11_2 = A5_2 or L11_2
  if not A5_2 then
    L11_2 = ""
  end
  L12_2 = true
  L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "extend_data"
  L11_2 = L7_2
  L8_2 = L8_2(L9_2, L10_2, L11_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "src_uin"
  L11_2 = A0_2
  L8_2 = L8_2(L9_2, L10_2, L11_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "ver"
  L11_2 = GetClientInfo
  L11_2 = L11_2()
  L12_2 = L11_2
  L11_2 = L11_2.GetClientVersionStr
  L11_2, L12_2, L13_2 = L11_2(L12_2)
  L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2, L13_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "msgtype"
  L11_2 = 2
  L8_2 = L8_2(L9_2, L10_2, L11_2)
  L9_2 = L8_2
  L8_2 = L8_2.addparam
  L10_2 = "pushchannel"
  L11_2 = get_push_chat_push_channel
  L11_2, L12_2, L13_2 = L11_2()
  L8_2 = L8_2(L9_2, L10_2, L11_2, L12_2, L13_2)
  L9_2 = L8_2
  L8_2 = L8_2.finish
  L8_2 = L8_2(L9_2)
  L9_2 = {}
  L9_2.src_uin = A0_2
  L9_2.des_uin = A1_2
  L9_2.text = A5_2
  L9_2.t_extendData = L7_2
  L9_2._callback = A3_2
  L9_2._userdata = A4_2
  L10_2 = ShowLoadLoopFrame
  L11_2 = true
  L12_2 = "file:lobby -- func:ReqSendShareExtendDataMessage"
  L10_2(L11_2, L12_2)
  L10_2 = print
  L11_2 = "lslsls url = "
  L12_2 = L8_2
  L10_2(L11_2, L12_2)
  L10_2 = ns_http
  L10_2 = L10_2.func
  L10_2 = L10_2.rpc_string_raw
  L11_2 = L8_2
  L12_2 = RespSendShareExtendDataMessage
  L13_2 = L9_2
  L10_2(L11_2, L12_2, L13_2)
end

ReqSendShareExtendDataMessage = L45_1

function L45_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L2_2 = ShowLoadLoopFrame
  L3_2 = false
  L2_2(L3_2)
  L2_2 = Log
  L3_2 = "RespSendShareExtendDataMessage"
  L2_2(L3_2)
  L2_2 = JSON
  L3_2 = L2_2
  L2_2 = L2_2.decode
  L4_2 = A0_2
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L3_2 = L2_2.result
    if L3_2 == 0 then
      L3_2 = {}
      L4_2 = A1_2.src_uin
      L3_2.uin = L4_2
      L4_2 = A1_2.text
      L3_2.text = L4_2
      L4_2 = A1_2.t_extendData
      L3_2.extend_data = L4_2
      L4_2 = tonumber
      L5_2 = L2_2.send_time
      L4_2 = L4_2(L5_2)
      L3_2.time = L4_2
      L4_2 = friendservice
      L4_2 = L4_2.myfriendsLastReadTimes
      L5_2 = A1_2.des_uin
      L6_2 = L3_2.time
      L4_2[L5_2] = L6_2
      L4_2 = AddChatMessage
      L5_2 = A1_2.des_uin
      L6_2 = L3_2
      L4_2(L5_2, L6_2)
      L4_2 = UpdateChatMessages
      L5_2 = true
      L4_2(L5_2)
      L4_2 = friendservice
      L4_2 = L4_2.save
      L4_2()
      L4_2 = Android
      L5_2 = L4_2
      L4_2 = L4_2.Localize
      L6_2 = Android
      L6_2 = L6_2.SITUATION
      L6_2 = L6_2.QRCODE_SCANNER
      L4_2 = L4_2(L5_2, L6_2)
      L5_2 = L4_2
      L6_2 = "share RespSendShareExtendDataMessage"
      L5_2(L6_2)
      L5_2 = ShowGameTips
      L6_2 = GetS
      L7_2 = 1524
      L6_2 = L6_2(L7_2)
      L7_2 = 3
      L5_2(L6_2, L7_2)
      if A1_2 then
        L5_2 = A1_2._callback
        if L5_2 then
          L5_2 = A1_2._userdata
          if L5_2 then
            L5_2 = A1_2._callback
            L6_2 = A1_2._userdata
            L5_2(L6_2)
          end
        end
      end
      L5_2 = GetInst
      L6_2 = "UIManager"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.GetCtrl
      L7_2 = "ArchiveInfoFrameEx"
      L5_2 = L5_2(L6_2, L7_2)
      if L5_2 then
        L5_2 = GetInst
        L6_2 = "UIManager"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.GetCtrl
        L7_2 = "ArchiveInfoFrameEx"
        L5_2 = L5_2(L6_2, L7_2)
        L6_2 = L5_2
        L5_2 = L5_2.ShareSuccess
        L5_2(L6_2)
      end
      L5_2 = GetInst
      L6_2 = "MiniUIManager"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.GetCtrl
      L7_2 = "ExitGameMenu"
      L5_2 = L5_2(L6_2, L7_2)
      if L5_2 then
        L5_2 = GetInst
        L6_2 = "MiniUIManager"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.GetCtrl
        L7_2 = "ExitGameMenu"
        L5_2 = L5_2(L6_2, L7_2)
        L6_2 = L5_2
        L5_2 = L5_2.ShareSuccess
        L5_2(L6_2)
      end
      L5_2 = GetInst
      L6_2 = "MiniUIManager"
      L5_2 = L5_2(L6_2)
      L6_2 = L5_2
      L5_2 = L5_2.GetCtrl
      L7_2 = "ArchiveInfoDetail"
      L5_2 = L5_2(L6_2, L7_2)
      if L5_2 then
        L5_2 = GetInst
        L6_2 = "MiniUIManager"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.GetCtrl
        L7_2 = "ArchiveInfoDetail"
        L5_2 = L5_2(L6_2, L7_2)
        L6_2 = L5_2
        L5_2 = L5_2.ShareSuccess
        L5_2(L6_2)
      end
  end
  elseif L2_2 then
    L3_2 = L2_2.result
    if L3_2 == 29 then
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 100264
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
    else
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 4736
      L4_2 = L4_2(L5_2)
      L5_2 = "("
      L6_2 = L2_2.result
      L7_2 = ")"
      L4_2 = L4_2 .. L5_2 .. L6_2 .. L7_2
      L5_2 = 3
      L3_2(L4_2, L5_2)
    end
  else
    L3_2 = ShowGameTips
    L4_2 = GetS
    L5_2 = 4736
    L4_2 = L4_2(L5_2)
    L5_2 = 3
    L3_2(L4_2, L5_2)
  end
end

RespSendShareExtendDataMessage = L45_1

function L45_1(A0_2, A1_2, A2_2, A3_2, A4_2)
  local L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L5_2 = print
  L6_2 = "ReqSendShareMapMessage"
  L5_2(L6_2)
  L5_2 = CreateFriendRequest
  L6_2 = "/server/friend"
  L5_2 = L5_2(L6_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "apiid"
  L8_2 = GetClientInfo
  L8_2 = L8_2()
  L9_2 = L8_2
  L8_2 = L8_2.GetAppId
  L8_2, L9_2, L10_2 = L8_2(L9_2)
  L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "cmd"
  L8_2 = "send_chat_msg"
  L5_2 = L5_2(L6_2, L7_2, L8_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "country"
  L8_2 = get_game_country
  L8_2, L9_2, L10_2 = L8_2()
  L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "des_uin"
  L8_2 = A1_2
  L5_2 = L5_2(L6_2, L7_2, L8_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "lang"
  L8_2 = get_game_lang
  L8_2, L9_2, L10_2 = L8_2()
  L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "msg"
  L8_2 = A2_2
  L9_2 = true
  L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "src_uin"
  L8_2 = A0_2
  L5_2 = L5_2(L6_2, L7_2, L8_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "ver"
  L8_2 = GetClientInfo
  L8_2 = L8_2()
  L9_2 = L8_2
  L8_2 = L8_2.GetClientVersionStr
  L8_2, L9_2, L10_2 = L8_2(L9_2)
  L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  L6_2 = L5_2
  L5_2 = L5_2.addparam
  L7_2 = "pushchannel"
  L8_2 = get_push_chat_push_channel
  L8_2, L9_2, L10_2 = L8_2()
  L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2, L10_2)
  L6_2 = L5_2
  L5_2 = L5_2.finish
  L5_2 = L5_2(L6_2)
  L6_2 = {}
  L6_2.src_uin = A0_2
  L6_2.des_uin = A1_2
  L6_2.text = A2_2
  L6_2._callback = A3_2
  L6_2._userdata = A4_2
  L7_2 = ShowLoadLoopFrame
  L8_2 = true
  L9_2 = "file:lobby -- func:ReqSendShareMapMessage"
  L7_2(L8_2, L9_2)
  L7_2 = ns_http
  L7_2 = L7_2.func
  L7_2 = L7_2.rpc_string_raw
  L8_2 = L5_2
  L9_2 = RespSendShareMapMessage
  L10_2 = L6_2
  L7_2(L8_2, L9_2, L10_2)
end

ReqSendShareMapMessage = L45_1

function L45_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L2_2 = ShowLoadLoopFrame
  L3_2 = false
  L2_2(L3_2)
  L2_2 = print
  L3_2 = "RespSendShareMapMessage"
  L2_2(L3_2)
  L2_2 = Log
  L3_2 = "RespSendShareMapMessage"
  L2_2(L3_2)
  L2_2 = JSON
  L3_2 = L2_2
  L2_2 = L2_2.decode
  L4_2 = A0_2
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L3_2 = L2_2.result
    if L3_2 == 0 then
      L3_2 = Log
      L4_2 = "Successful!!!"
      L3_2(L4_2)
      L3_2 = {}
      L4_2 = A1_2.src_uin
      L3_2.uin = L4_2
      L4_2 = A1_2.text
      L3_2.text = L4_2
      L4_2 = tonumber
      L5_2 = L2_2.send_time
      L4_2 = L4_2(L5_2)
      L3_2.time = L4_2
      L4_2 = friendservice
      L4_2 = L4_2.myfriendsLastReadTimes
      L5_2 = A1_2.des_uin
      L6_2 = L3_2.time
      L4_2[L5_2] = L6_2
      L4_2 = AddChatMessage
      L5_2 = A1_2.des_uin
      L6_2 = L3_2
      L4_2(L5_2, L6_2)
      L4_2 = UpdateChatMessages
      L5_2 = true
      L4_2(L5_2)
      L4_2 = friendservice
      L4_2 = L4_2.save
      L4_2()
      L4_2 = Log
      L5_2 = "11111"
      L4_2(L5_2)
      if A1_2 then
        L4_2 = A1_2._callback
        if L4_2 then
          L4_2 = A1_2._userdata
          if L4_2 then
            L4_2 = Log
            L5_2 = "Callback!!!"
            L4_2(L5_2)
            L4_2 = A1_2._callback
            L5_2 = A1_2._userdata
            L4_2(L5_2)
          end
        end
      end
  end
  else
    L3_2 = Log
    L4_2 = "Error!!!"
    L3_2(L4_2)
    if L2_2 then
      L3_2 = L2_2.result
      if L3_2 == 29 then
        L3_2 = ShowGameTips
        L4_2 = GetS
        L5_2 = 100264
        L4_2 = L4_2(L5_2)
        L5_2 = 3
        L3_2(L4_2, L5_2)
      else
        L3_2 = ShowGameTips
        L4_2 = GetS
        L5_2 = 4736
        L4_2 = L4_2(L5_2)
        L5_2 = "("
        L6_2 = L2_2.result
        L7_2 = ")"
        L4_2 = L4_2 .. L5_2 .. L6_2 .. L7_2
        L5_2 = 3
        L3_2(L4_2, L5_2)
      end
    else
      L3_2 = ShowGameTips
      L4_2 = GetS
      L5_2 = 4736
      L4_2 = L4_2(L5_2)
      L5_2 = 3
      L3_2(L4_2, L5_2)
    end
  end
end

RespSendShareMapMessage = L45_1

function L45_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  if A0_2 then
    L2_2 = A0_2
    L1_2 = A0_2.GetName
    L1_2 = L1_2(L2_2)
    L2_2 = "ShareBtn"
    L1_2 = L1_2 .. L2_2
    L2_2 = getglobal
    L3_2 = L1_2
    L2_2 = L2_2(L3_2)
    L3_2 = getglobal
    L4_2 = L1_2
    L5_2 = "Normal"
    L4_2 = L4_2 .. L5_2
    L3_2 = L3_2(L4_2)
    L4_2 = getglobal
    L5_2 = L1_2
    L6_2 = "PushedBG"
    L5_2 = L5_2 .. L6_2
    L4_2 = L4_2(L5_2)
    L6_2 = L2_2
    L5_2 = L2_2.Disable
    L5_2(L6_2)
    L6_2 = L3_2
    L5_2 = L3_2.SetGray
    L7_2 = true
    L5_2(L6_2, L7_2)
    L6_2 = L4_2
    L5_2 = L4_2.SetGray
    L7_2 = true
    L5_2(L6_2, L7_2)
  end
end

RespSendShareMapMessage_UIHandle = L45_1

function L45_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L1_2 = getShortUin
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.realowneruin
  L1_2 = L1_2(L2_2)
  L2_2 = TakeOrCancleSubscribeCommonHandle
  L3_2 = A0_2
  L4_2 = L1_2
  L2_2(L3_2, L4_2)
  L2_2 = MiniWorksArchiveInfoFrame_StandReportSingleEvent
  L3_2 = "MINI_MAP_DETAIL_1"
  L4_2 = "Subscribe"
  L5_2 = "click"
  L2_2(L3_2, L4_2, L5_2)
end

MiniWorksArchiveInfoFrameTopTakeBtn_OnClick = L45_1

function L45_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = gIsSingleGame
  if L0_2 then
    return
  end
  L0_2 = Log
  L1_2 = "LobbyFrameViewJumpStore_OnClick:"
  L0_2(L1_2)
  L0_2 = GetInst
  L1_2 = "ShopDataManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.getTabData
  L0_2 = L0_2(L1_2)
  L1_2 = lobbyIsAvtModel
  if not L1_2 then
    L1_2 = ShopJumpTabView
    L2_2 = L0_2.skinLib
    L3_2 = 3
    L1_2(L2_2, L3_2)
    L1_2 = GetInst
    L2_2 = "UIManager"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.GetCtrl
    L3_2 = "ShopSkinLib"
    L1_2 = L1_2(L2_2, L3_2)
    L2_2 = L1_2
    L1_2 = L1_2.ChangeTab
    L3_2 = 2
    L1_2(L2_2, L3_2)
  else
    L1_2 = ShopJumpTabView
    L2_2 = L0_2.customSkinLib
    L3_2 = 3
    L1_2(L2_2, L3_2)
    L1_2 = GetInst
    L2_2 = "UIManager"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.GetCtrl
    L3_2 = "ShopCustomSkinLib"
    L1_2 = L1_2(L2_2, L3_2)
    L2_2 = L1_2
    L1_2 = L1_2.ChangeTab
    L3_2 = 2
    L1_2(L2_2, L3_2)
  end
end

LobbyFrameViewJumpStore_OnClick = L45_1
L45_1 = {}
L46_1 = FastOpenOnLine

function L47_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2
  L0_2 = print
  L1_2 = "MapIntroduceTranslateBtn0"
  L0_2(L1_2)
  L0_2 = getglobal
  L1_2 = "MiniWorksMapCommentBoxIntroduceMapName"
  L0_2 = L0_2(L1_2)
  L1_2 = getglobal
  L2_2 = "MiniWorksMapCommentBoxIntroduceInfo"
  L1_2 = L1_2(L2_2)
  L2_2 = getglobal
  L3_2 = "MiniWorksArchiveInfoFrameTopMini"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetText
  L2_2 = L2_2(L3_2)
  L3_2 = string
  L3_2 = L3_2.find
  L4_2 = L2_2
  L5_2 = "%((%d+)."
  L3_2, L4_2, L5_2 = L3_2(L4_2, L5_2)
  L6_2 = tonumber
  L7_2 = L5_2
  L6_2 = L6_2(L7_2)
  if not L6_2 then
    L6_2 = 0
  end
  if 0 ~= L6_2 then
    L7_2 = m_MapIntroduceTranslateParam
    L7_2 = L7_2[L6_2]
    L9_2 = L0_2
    L8_2 = L0_2.GetText
    L8_2 = L8_2(L9_2)
    L10_2 = L1_2
    L9_2 = L1_2.GetText
    L9_2 = L9_2(L10_2)
    if L7_2 then
      L10_2 = L7_2.bIsShowOriginal
      if L10_2 then
        L10_2 = L7_2.originalName
        if L10_2 then
          L10_2 = L7_2.originalName
          if L10_2 == L8_2 then
            L10_2 = L7_2.originalInfo
            if L10_2 then
              L10_2 = L7_2.originalInfo
              if L10_2 == L9_2 then
                goto lbl_66
              end
            end
          end
        end
      end
      L10_2 = L7_2.bIsShowOriginal
      if not L10_2 then
        L10_2 = L7_2.translatedName
        if L10_2 then
          L10_2 = L7_2.translatedName
          if L10_2 == L8_2 then
            L10_2 = L7_2.translatedInfo
            if L10_2 then
              L10_2 = L7_2.translatedInfo
              if L10_2 == L9_2 then
                ::lbl_66::
                L10_2 = print
                L11_2 = "MapIntroduceTranslateBtn3"
                L10_2(L11_2)
            end
          end
        end
      end
    end
    else
      L10_2 = TranslateOngoing
      if L10_2 then
        return
      end
      L10_2 = true
      TranslateOngoing = L10_2
      L10_2 = Google_Language_Translate
      L11_2 = L8_2
      L12_2 = get_game_lang_str
      L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L12_2()
      L10_2, L11_2 = L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
      L12_2 = Google_Language_Translate
      L13_2 = L9_2
      L14_2 = get_game_lang_str
      L14_2, L15_2, L16_2, L17_2, L18_2 = L14_2()
      L12_2, L13_2 = L12_2(L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
      L14_2 = print
      L15_2 = "MapIntroduceTranslateBtn5 name = "
      L16_2 = L10_2
      L17_2 = ", info="
      L18_2 = L12_2
      L15_2 = L15_2 .. L16_2 .. L17_2 .. L18_2
      L14_2(L15_2)
      L14_2 = m_MapIntroduceTranslateParam
      L15_2 = {}
      L15_2.originalName = L8_2
      L15_2.originalInfo = L9_2
      L15_2.translatedName = L10_2
      L15_2.translatedInfo = L12_2
      L15_2.bIsShowOriginal = true
      L14_2[L6_2] = L15_2
      L14_2 = false
      TranslateOngoing = L14_2
    end
    L10_2 = m_MapIntroduceTranslateParam
    L10_2 = L10_2[L6_2]
    if L10_2 then
      L10_2 = m_MapIntroduceTranslateParam
      L10_2 = L10_2[L6_2]
      L11_2 = L10_2.bIsShowOriginal
      if L11_2 == true then
        L10_2.bIsShowOriginal = false
        L12_2 = L0_2
        L11_2 = L0_2.SetText
        L13_2 = L10_2.translatedName
        L11_2(L12_2, L13_2)
        L12_2 = L1_2
        L11_2 = L1_2.SetText
        L13_2 = L10_2.translatedInfo
        L11_2(L12_2, L13_2)
      else
        L10_2.bIsShowOriginal = true
        L12_2 = L0_2
        L11_2 = L0_2.SetText
        L13_2 = ReplaceFilterString
        L14_2 = L10_2.originalName
        L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L13_2(L14_2)
        L11_2(L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
        L12_2 = L1_2
        L11_2 = L1_2.SetText
        L13_2 = ReplaceFilterString
        L14_2 = L10_2.originalInfo
        L13_2, L14_2, L15_2, L16_2, L17_2, L18_2 = L13_2(L14_2)
        L11_2(L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2)
      end
    end
  end
end

MapIntroduceTranslateBtn = L47_1

function L47_1(A0_2)
  local L1_2, L2_2
  L1_2 = m_MapIntroduceTranslateParam
  L1_2 = L1_2[A0_2]
  if L1_2 then
    L1_2 = m_MapIntroduceTranslateParam
    L1_2[A0_2] = nil
    L1_2 = m_MapIntroduceTranslateParam
    L2_2 = {}
    L1_2[A0_2] = L2_2
  end
end

MapIntroduceDeleteOldTranslation = L47_1

function L47_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2
  L2_2 = Log
  L3_2 = "ShowMiniWorksMapDetailByMapID"
  L2_2(L3_2)
  if A0_2 then
    function L2_2()
      local L0_3, L1_3, L2_3, L3_3
      
      L0_3 = Log
      L1_3 = "ShowMiniWorksMapDetailByMapID: owid = "
      L2_3 = owid
      L1_3 = L1_3 .. L2_3
      L0_3(L1_3)
      L0_3 = CheckSupportAllCloud_HasData
      L1_3 = owid
      L0_3 = L0_3(L1_3)
      if not L0_3 then
        L0_3 = CheckSupportAllCloud_SyncReqCheck
        L1_3 = {}
        L2_3 = owid
        L1_3[1] = L2_3
        L2_3 = 3
        L3_3 = true
        L0_3(L1_3, L2_3, L3_3)
      end
      L0_3 = ReqMapInfo
      L1_3 = {}
      L2_3 = owid
      L1_3[1] = L2_3
      L2_3 = RespShowMiniWorksMapDetailByMapID
      L3_3 = data
      L0_3(L1_3, L2_3, L3_3)
    end
    
    L3_2 = threadpool
    L3_2 = L3_2.running
    if L3_2 then
      L3_2 = L2_2
      L3_2()
    else
      L3_2 = threadpool
      L4_2 = L3_2
      L3_2 = L3_2.work
      L5_2 = L2_2
      L3_2(L4_2, L5_2)
    end
  end
end

ShowMiniWorksMapDetailByMapID = L47_1

function L47_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L2_2 = Log
  L3_2 = "RespShowMiniWorksMapDetailByMapID:"
  L2_2(L3_2)
  if A0_2 then
    L2_2 = #A0_2
    if 0 < L2_2 then
      L2_2 = Log
      L3_2 = "ByMapID: 111"
      L2_2(L3_2)
      L2_2 = A0_2[1]
      L3_2 = IsRoomFrameShown
      if L3_2 then
        L3_2 = IsRoomFrameShown
        L3_2 = L3_2()
        if L3_2 then
          L3_2 = L2_2.open
          if L3_2 == 2 then
            if A1_2 then
              L3_2 = A1_2._bHideTips
            end
            if not L3_2 then
              L3_2 = ShowGameTips
              L4_2 = GetS
              L5_2 = 9170
              L4_2, L5_2, L6_2, L7_2 = L4_2(L5_2)
              L3_2(L4_2, L5_2, L6_2, L7_2)
            end
          else
            L3_2 = ShowMiniWorksMapDetail
            L4_2 = L2_2
            L5_2 = nil
            L6_2 = nil
            L7_2 = A1_2
            L3_2(L4_2, L5_2, L6_2, L7_2)
          end
      end
      else
        L3_2 = ShowMiniWorksMapDetail
        L4_2 = L2_2
        L5_2 = nil
        L6_2 = nil
        L7_2 = A1_2
        L3_2(L4_2, L5_2, L6_2, L7_2)
      end
  end
  else
    if A1_2 then
      L2_2 = A1_2._bHideTips
      if L2_2 then
        goto lbl_56
      end
    end
    L2_2 = ShowGameTips
    L3_2 = GetS
    L4_2 = 9170
    L3_2, L4_2, L5_2, L6_2, L7_2 = L3_2(L4_2)
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
  end
  ::lbl_56::
end

RespShowMiniWorksMapDetailByMapID = L47_1

function L47_1(A0_2)
  local L1_2, L2_2
  L1_2 = Log
  L2_2 = "ShowMapRoomByMapID"
  L1_2(L2_2)
  if A0_2 then
    function L1_2()
      local L0_3, L1_3, L2_3
      
      L0_3 = Log
      L1_3 = "ShowMapRoomByMapID: owid = "
      L2_3 = owid
      L1_3 = L1_3 .. L2_3
      L0_3(L1_3)
      L0_3 = ReqMapInfo
      L1_3 = {}
      L2_3 = owid
      L1_3[1] = L2_3
      L2_3 = RespShowMapRoomByMapID
      L0_3(L1_3, L2_3)
    end
    
    L2_2 = L1_2
    L2_2()
  end
end

ShowMapRoomByMapID = L47_1

function L47_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  L1_2 = Log
  L2_2 = "RespShowMapRoomByMapID:"
  L1_2(L2_2)
  if A0_2 then
    L1_2 = #A0_2
    if 0 < L1_2 then
      L1_2 = Log
      L2_2 = "ByMapID: 111"
      L1_2(L2_2)
      L1_2 = A0_2[1]
      L2_2 = IsRoomFrameShown
      L2_2 = L2_2()
      if L2_2 then
        L2_2 = L1_2.open
        if L2_2 == 2 then
          L2_2 = ShowGameTips
          L3_2 = GetS
          L4_2 = 9170
          L3_2, L4_2 = L3_2(L4_2)
          L2_2(L3_2, L4_2)
        else
          L2_2 = ShowMapRoomView
          L3_2 = L1_2
          L2_2(L3_2)
        end
      else
        L2_2 = ShowMapRoomView
        L3_2 = L1_2
        L2_2(L3_2)
      end
  end
  else
    L1_2 = ShowGameTips
    L2_2 = GetS
    L3_2 = 9170
    L2_2, L3_2, L4_2 = L2_2(L3_2)
    L1_2(L2_2, L3_2, L4_2)
  end
end

RespShowMapRoomByMapID = L47_1

function L47_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2
  L3_2 = Log
  L4_2 = "ShowMapRoomByMapID"
  L3_2(L4_2)
  if A0_2 then
    L3_2 = GetInst
    L4_2 = "CreatorFestivalService"
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L3_2 = GetInst
      L4_2 = "CreatorFestivalService"
      L3_2 = L3_2(L4_2)
      L4_2 = L3_2
      L3_2 = L3_2.IsFindOnlineRoomByOwid
      L5_2 = A0_2
      L3_2 = L3_2(L4_2, L5_2)
      if L3_2 then
        L3_2 = GetInst
        L4_2 = "CreatorFestivalService"
        L3_2 = L3_2(L4_2)
        L4_2 = L3_2
        L3_2 = L3_2.FindOnlineRoomByOwidFailCallBack
        L5_2 = A0_2
        L6_2 = A1_2
        L3_2(L4_2, L5_2, L6_2)
        return
      end
    end
  end
  L3_2 = GetInst
  L4_2 = "lobbyInterface"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.OnekyCloudCheckMapCreateSupport
  L5_2 = A0_2
  L3_2 = L3_2(L4_2, L5_2)
  if L3_2 then
    L4_2 = GetS
    L5_2 = 26099
    L4_2 = L4_2(L5_2)
    A1_2 = L4_2
  end
  if A0_2 then
    L4_2 = Log
    L5_2 = "ShowMapRoomByMapID: owid = "
    L6_2 = A0_2
    L5_2 = L5_2 .. L6_2
    L4_2(L5_2)
    L4_2 = getglobal
    L5_2 = "LoadingFrame"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.IsShown
    L4_2 = L4_2(L5_2)
    if not L4_2 then
      L4_2 = ClientCurGame
      L5_2 = L4_2
      L4_2 = L4_2.isInGame
      L4_2 = L4_2(L5_2)
      if not L4_2 then
        if L3_2 then
          L4_2 = ShowGameTips
          L5_2 = tostring
          L6_2 = A1_2
          L5_2, L6_2, L7_2 = L5_2(L6_2)
          L4_2(L5_2, L6_2, L7_2)
        else
          L4_2 = ReqMapInfo
          L5_2 = {}
          L6_2 = A0_2
          L5_2[1] = L6_2
          L6_2 = RespShowOneKeyFailedByMapID
          L7_2 = {}
          L7_2.tips = A1_2
          L7_2.tipsFailedCode = A2_2
          L4_2(L5_2, L6_2, L7_2)
        end
      end
    end
  else
    L4_2 = ShowGameTips
    L5_2 = tostring
    L6_2 = A1_2
    L5_2, L6_2, L7_2 = L5_2(L6_2)
    L4_2(L5_2, L6_2, L7_2)
  end
end

ShowOneKeyFailedByMapID = L47_1

function L47_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L2_2 = getglobal
  L3_2 = "LoadingFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.IsShown
  L2_2 = L2_2(L3_2)
  if not L2_2 then
    L2_2 = ClientCurGame
    L3_2 = L2_2
    L2_2 = L2_2.isInGame
    L2_2 = L2_2(L3_2)
    if not L2_2 then
      goto lbl_14
    end
  end
  do return end
  ::lbl_14::
  L2_2 = Log
  L3_2 = "RespShowOneKeyFailedByMapID:"
  L2_2(L3_2)
  if not A1_2 then
    L2_2 = {}
    A1_2 = L2_2
  end
  L2_2 = A1_2.tips
  L3_2 = A1_2.tipsFailedCode
  if A0_2 then
    L4_2 = #A0_2
    if 0 < L4_2 then
      L4_2 = A0_2[1]
      L5_2 = IsRoomFrameShown
      L5_2 = L5_2()
      if L5_2 then
        L5_2 = L4_2.open
        if L5_2 == 2 then
          L5_2 = ShowGameTips
          L6_2 = L2_2
          L5_2(L6_2)
        else
          L5_2 = GetInst
          L6_2 = "UIManager"
          L5_2 = L5_2(L6_2)
          L6_2 = L5_2
          L5_2 = L5_2.Open
          L7_2 = "SimpleMapDown"
          L8_2 = {}
          L8_2.mapInfo = L4_2
          L8_2.tipsApdCode = L3_2
          L5_2(L6_2, L7_2, L8_2)
        end
      else
        L5_2 = GetInst
        L6_2 = "UIManager"
        L5_2 = L5_2(L6_2)
        L6_2 = L5_2
        L5_2 = L5_2.Open
        L7_2 = "SimpleMapDown"
        L8_2 = {}
        L8_2.mapInfo = L4_2
        L8_2.tipsApdCode = L3_2
        L5_2(L6_2, L7_2, L8_2)
      end
  end
  else
    L4_2 = ShowGameTips
    L5_2 = L2_2
    L4_2(L5_2)
  end
end

RespShowOneKeyFailedByMapID = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2
  L1_2 = "MultiLangSelectFrameL"
  L2_2 = "MultiLangSelectFrameChenDi"
  L3_2 = 1
  L4_2 = 16
  L5_2 = 1
  for L6_2 = L3_2, L4_2, L5_2 do
    while true do
      if L6_2 == 9 then
        break
      end
      L7_2 = L6_2 - 1
      L8_2 = get_game_lang
      L8_2 = L8_2()
      if L7_2 == L8_2 then
        L7_2 = getglobal
        L8_2 = L1_2
        L9_2 = L6_2
        L10_2 = "Tick"
        L8_2 = L8_2 .. L9_2 .. L10_2
        L7_2 = L7_2(L8_2)
        L8_2 = L7_2
        L7_2 = L7_2.Disable
        L7_2(L8_2)
        L7_2 = getglobal
        L8_2 = L1_2
        L9_2 = L6_2
        L10_2 = "TickIcon"
        L8_2 = L8_2 .. L9_2 .. L10_2
        L7_2 = L7_2(L8_2)
        L8_2 = L7_2
        L7_2 = L7_2.Show
        L7_2(L8_2)
        L7_2 = getglobal
        L8_2 = L1_2
        L9_2 = L6_2
        L10_2 = "TickIcon"
        L8_2 = L8_2 .. L9_2 .. L10_2
        L7_2 = L7_2(L8_2)
        L8_2 = L7_2
        L7_2 = L7_2.SetGray
        L9_2 = true
        L7_2(L8_2, L9_2)
      end
      L7_2 = math
      L7_2 = L7_2.modf
      L8_2 = L6_2 - 1
      L8_2 = L8_2 / 4
      L7_2, L8_2 = L7_2(L8_2)
      L9_2 = math
      L9_2 = L9_2.fmod
      L10_2 = L6_2 - 1
      L11_2 = 4
      L9_2 = L9_2(L10_2, L11_2)
      if 9 < L6_2 then
        L10_2 = math
        L10_2 = L10_2.modf
        L11_2 = L6_2 - 2
        L11_2 = L11_2 / 4
        L10_2, L11_2 = L10_2(L11_2)
        L8_2 = L11_2
        L7_2 = L10_2
        L10_2 = math
        L10_2 = L10_2.fmod
        L11_2 = L6_2 - 2
        L12_2 = 4
        L10_2 = L10_2(L11_2, L12_2)
        L9_2 = L10_2
      end
      L10_2 = getglobal
      L11_2 = L1_2
      L12_2 = L6_2
      L11_2 = L11_2 .. L12_2
      L10_2 = L10_2(L11_2)
      L11_2 = L10_2
      L10_2 = L10_2.Show
      L10_2(L11_2)
      L10_2 = getglobal
      L11_2 = L1_2
      L12_2 = L6_2
      L11_2 = L11_2 .. L12_2
      L10_2 = L10_2(L11_2)
      L11_2 = L10_2
      L10_2 = L10_2.SetPoint
      L12_2 = "topleft"
      L13_2 = L2_2
      L14_2 = "topleft"
      L15_2 = 250 * L9_2
      L15_2 = 30 + L15_2
      L16_2 = 80 * L7_2
      L16_2 = 80 + L16_2
      L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
      L10_2 = getglobal
      L11_2 = L1_2
      L12_2 = L6_2
      L13_2 = "Name"
      L11_2 = L11_2 .. L12_2 .. L13_2
      L10_2 = L10_2(L11_2)
      L11_2 = L10_2
      L10_2 = L10_2.SetText
      L12_2 = GetS
      L13_2 = 2040 + L6_2
      L12_2, L13_2, L14_2, L15_2, L16_2 = L12_2(L13_2)
      L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
      break
    end
  end
  L3_2 = getglobal
  L4_2 = "MultiLangSelectFrameAllBtn"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Show
  L3_2(L4_2)
  L3_2 = getglobal
  L4_2 = "MultiLangSelectFrameAllBtnName"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.SetText
  L5_2 = GetS
  L6_2 = 3798
  L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L5_2(L6_2)
  L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
  L3_2 = {}
  L4_2 = "MultiLangSelectFrameAllTitle"
  L5_2 = "MultiLangSelectFrameTitleFrameTitle"
  L6_2 = "SelectMapLangFrameTitle"
  L3_2[1] = L4_2
  L3_2[2] = L5_2
  L3_2[3] = L6_2
  L4_2 = 1
  L5_2 = #L3_2
  L6_2 = 1
  for L7_2 = L4_2, L5_2, L6_2 do
    L8_2 = getglobal
    L9_2 = L3_2[L7_2]
    L8_2 = L8_2(L9_2)
    L10_2 = L8_2
    L9_2 = L8_2.GetTextExtentWidth
    L12_2 = L8_2
    L11_2 = L8_2.GetText
    L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L11_2(L12_2)
    L9_2 = L9_2(L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
    L11_2 = L8_2
    L10_2 = L8_2.SetWidth
    L12_2 = L9_2
    L10_2(L11_2, L12_2)
    if L7_2 == 2 then
      L10_2 = getglobal
      L11_2 = "MultiLangSelectFrameTitleFrameBkgLeft"
      L10_2 = L10_2(L11_2)
      L11_2 = L10_2
      L10_2 = L10_2.SetWidth
      L12_2 = L9_2 + 105
      L10_2(L11_2, L12_2)
    end
  end
  L4_2 = 1
  L5_2 = 16
  L6_2 = 1
  for L7_2 = L4_2, L5_2, L6_2 do
    L8_2 = getglobal
    L9_2 = "MultiLangSelectFrameL"
    L10_2 = L7_2
    L11_2 = "Name"
    L9_2 = L9_2 .. L10_2 .. L11_2
    L8_2 = L8_2(L9_2)
    L10_2 = L8_2
    L9_2 = L8_2.GetTextExtentWidth
    L12_2 = L8_2
    L11_2 = L8_2.GetText
    L11_2, L12_2, L13_2, L14_2, L15_2, L16_2 = L11_2(L12_2)
    L9_2 = L9_2(L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
    if 190 < L9_2 then
      L10_2 = L8_2
      L9_2 = L8_2.SetAutoWrap
      L11_2 = true
      L9_2(L10_2, L11_2)
    end
  end
end

MultiLangSelectFrame_OnLoad = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L1_2 = 0
  L2_2 = 0
  L3_2 = 15
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = math
    L6_2 = L6_2.pow
    L7_2 = 2
    L8_2 = L5_2
    L6_2 = L6_2(L7_2, L8_2)
    L1_2 = L1_2 + L6_2
  end
  L2_2 = math
  L2_2 = L2_2.pow
  L3_2 = 2
  L4_2 = 8
  L2_2 = L2_2(L3_2, L4_2)
  L1_2 = L1_2 - L2_2
  L2_2 = ArchiveWorldDesc
  if L2_2 then
    L2_2 = ArchiveWorldDesc
    L2_2 = L2_2.translate_supportlang
    if L2_2 ~= L1_2 then
      L2_2 = getglobal
      L3_2 = "MultiLangSelectFrameAllBtnTickIcon"
      L2_2 = L2_2(L3_2)
      L3_2 = L2_2
      L2_2 = L2_2.Hide
      L2_2(L3_2)
    end
  end
end

MultiLangSelectFrame_OnHide = L47_1

function L47_1(...)
  local L1_2
end

MultiLangSelectFrame_OnShow = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L1_2 = getglobal
  L2_2 = this
  L3_2 = L2_2
  L2_2 = L2_2.GetName
  L2_2 = L2_2(L3_2)
  L3_2 = "Icon"
  L2_2 = L2_2 .. L3_2
  L1_2 = L1_2(L2_2)
  L2_2 = this
  L3_2 = L2_2
  L2_2 = L2_2.GetParentFrame
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.GetClientID
  L2_2 = L2_2(L3_2)
  L4_2 = L1_2
  L3_2 = L1_2.IsShown
  L3_2 = L3_2(L4_2)
  if L3_2 then
    L4_2 = L1_2
    L3_2 = L1_2.Hide
    L3_2(L4_2)
  else
    L4_2 = L1_2
    L3_2 = L1_2.Show
    L3_2(L4_2)
  end
  if L2_2 == 999 then
    L3_2 = 1
    L4_2 = 16
    L5_2 = 1
    for L6_2 = L3_2, L4_2, L5_2 do
      while true do
        L7_2 = L6_2 - 1
        L8_2 = get_game_lang
        L8_2 = L8_2()
        if L7_2 ~= L8_2 then
          L7_2 = L6_2 - 1
          if L7_2 == 8 then
            break
          end
          L8_2 = L1_2
          L7_2 = L1_2.IsShown
          L7_2 = L7_2(L8_2)
          if L7_2 then
            L7_2 = getglobal
            L8_2 = "MultiLangSelectFrameL"
            L9_2 = L6_2
            L10_2 = "TickIcon"
            L8_2 = L8_2 .. L9_2 .. L10_2
            L7_2 = L7_2(L8_2)
            L8_2 = L7_2
            L7_2 = L7_2.Show
            L7_2(L8_2)
            break
          end
          L7_2 = getglobal
          L8_2 = "MultiLangSelectFrameL"
          L9_2 = L6_2
          L10_2 = "TickIcon"
          L8_2 = L8_2 .. L9_2 .. L10_2
          L7_2 = L7_2(L8_2)
          L8_2 = L7_2
          L7_2 = L7_2.Hide
          L7_2(L8_2)
        end
        break
      end
    end
  end
end

ArchiveLangSelectTemplateTick_OnClick = L47_1

function L47_1(...)
  local L1_2, L2_2
  L1_2 = getglobal
  L2_2 = "MultiLangSelectFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Hide
  L1_2(L2_2)
end

MultiLangSelectFrameCloseBtn_OnClick = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = getglobal
  L2_2 = "MultiLangSelectHelpFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Show
  L1_2(L2_2)
  L1_2 = getglobal
  L2_2 = "MultiLangSelectHelpFrameBoxContent"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = GetS
  L4_2 = 21648
  L3_2 = L3_2(L4_2)
  L4_2 = 61
  L5_2 = 69
  L6_2 = 70
  L1_2(L2_2, L3_2, L4_2, L5_2, L6_2)
end

MultiLangSelectFrameHelpBtn_OnClick = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetParentFrame
  L1_2 = L1_2(L2_2)
  L3_2 = L1_2
  L2_2 = L1_2.Hide
  L2_2(L3_2)
end

HelpFrameTemplateClose_OnClick = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L1_2 = 0
  L2_2 = ArchiveWorldDesc
  if L2_2 then
    L2_2 = 1
    L3_2 = 16
    L4_2 = 1
    for L5_2 = L2_2, L3_2, L4_2 do
      if L5_2 ~= 9 then
        L6_2 = getglobal
        L7_2 = "MultiLangSelectFrameL"
        L8_2 = L5_2
        L9_2 = "TickIcon"
        L7_2 = L7_2 .. L8_2 .. L9_2
        L6_2 = L6_2(L7_2)
        L7_2 = L6_2
        L6_2 = L6_2.IsShown
        L6_2 = L6_2(L7_2)
        if L6_2 then
          L6_2 = math
          L6_2 = L6_2.pow
          L7_2 = 2
          L8_2 = L5_2 - 1
          L6_2 = L6_2(L7_2, L8_2)
          L1_2 = L1_2 + L6_2
        end
      end
    end
    L2_2 = ArchiveWorldDesc
    L2_2.translate_supportlang = L1_2
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.setSupportLang
    L4_2 = ArchiveWorldDesc
    L4_2 = L4_2.worldid
    L5_2 = L1_2
    L2_2(L3_2, L4_2, L5_2)
    L2_2 = ShowGameTips
    L3_2 = GetS
    L4_2 = 3940
    L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L3_2(L4_2)
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  else
    L2_2 = ShowGameTips
    L3_2 = GetS
    L4_2 = 3941
    L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L3_2(L4_2)
    L2_2(L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  end
  L2_2 = getglobal
  L3_2 = "MultiLangSelectFrame"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Hide
  L2_2(L3_2)
end

MultiLangSelectFrameSaveBtn_OnClick = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2
  L1_2 = 0
  L2_2 = 0
  L3_2 = 0
  L4_2 = 0
  L5_2 = 15
  L6_2 = 1
  for L7_2 = L4_2, L5_2, L6_2 do
    if L7_2 == 8 then
      L8_2 = getglobal
      L9_2 = "SelectMapLangFrameLang"
      L10_2 = L7_2
      L9_2 = L9_2 .. L10_2
      L8_2 = L8_2(L9_2)
      if L8_2 then
        L10_2 = L8_2
        L9_2 = L8_2.Hide
        L9_2(L10_2)
      end
    else
      L8_2 = math
      L8_2 = L8_2.floor
      L9_2 = L3_2 / 3
      L8_2 = L8_2(L9_2)
      L2_2 = L8_2
      L1_2 = L3_2 % 3
      L3_2 = L3_2 + 1
      L8_2 = getglobal
      L9_2 = "SelectMapLangFrameLang"
      L10_2 = L7_2
      L9_2 = L9_2 .. L10_2
      L8_2 = L8_2(L9_2)
      L9_2 = getglobal
      L10_2 = "SelectMapLangFrameLang"
      L11_2 = L7_2
      L12_2 = "Tips"
      L10_2 = L10_2 .. L11_2 .. L12_2
      L9_2 = L9_2(L10_2)
      if L8_2 then
        L11_2 = L8_2
        L10_2 = L8_2.SetPoint
        L12_2 = "left"
        L13_2 = "SelectMapLangFrameChenDi"
        L14_2 = "left"
        L15_2 = L1_2 * 300
        L15_2 = 100 + L15_2
        L16_2 = L2_2 * 100
        L16_2 = L16_2 - 180
        L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
        if L7_2 < 3 then
          L11_2 = L9_2
          L10_2 = L9_2.SetText
          L12_2 = GetS
          L13_2 = 3495 + L7_2
          L12_2, L13_2, L14_2, L15_2, L16_2 = L12_2(L13_2)
          L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
        else
          L11_2 = L9_2
          L10_2 = L9_2.SetText
          L12_2 = GetS
          L13_2 = 972 + L7_2
          L12_2, L13_2, L14_2, L15_2, L16_2 = L12_2(L13_2)
          L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2)
        end
      end
    end
  end
end

SelectMapLangFrame_OnLoad = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L1_2 = ArchiveWorldDesc
  L1_2 = L1_2.translate_supportlang
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.translate_sourcelang
  L3_2 = ArchiveWorldDesc
  L3_2 = L3_2.translate_currentlang
  L4_2 = "SelectMapLangFrameLang"
  L5_2 = 0
  L6_2 = 15
  L7_2 = 1
  for L8_2 = L5_2, L6_2, L7_2 do
    if L8_2 == L3_2 then
      L9_2 = getglobal
      L10_2 = L4_2
      L11_2 = L8_2
      L12_2 = "Normal"
      L10_2 = L10_2 .. L11_2 .. L12_2
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Hide
      L9_2(L10_2)
      L9_2 = getglobal
      L10_2 = L4_2
      L11_2 = L8_2
      L12_2 = "Checked"
      L10_2 = L10_2 .. L11_2 .. L12_2
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Show
      L9_2(L10_2)
    else
      L9_2 = getglobal
      L10_2 = L4_2
      L11_2 = L8_2
      L12_2 = "Normal"
      L10_2 = L10_2 .. L11_2 .. L12_2
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Show
      L9_2(L10_2)
      L9_2 = getglobal
      L10_2 = L4_2
      L11_2 = L8_2
      L12_2 = "Checked"
      L10_2 = L10_2 .. L11_2 .. L12_2
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Hide
      L9_2(L10_2)
    end
    L9_2 = LuaInterface
    L10_2 = L9_2
    L9_2 = L9_2.band
    L11_2 = L1_2
    L12_2 = math
    L12_2 = L12_2.pow
    L13_2 = 2
    L14_2 = L8_2
    L12_2, L13_2, L14_2 = L12_2(L13_2, L14_2)
    L9_2 = L9_2(L10_2, L11_2, L12_2, L13_2, L14_2)
    if L9_2 == 0 then
      L9_2 = getglobal
      L10_2 = L4_2
      L11_2 = L8_2
      L12_2 = "Normal"
      L10_2 = L10_2 .. L11_2 .. L12_2
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.SetGray
      L11_2 = true
      L9_2(L10_2, L11_2)
      L9_2 = getglobal
      L10_2 = L4_2
      L11_2 = L8_2
      L10_2 = L10_2 .. L11_2
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Disable
      L9_2(L10_2)
    else
      L9_2 = getglobal
      L10_2 = L4_2
      L11_2 = L8_2
      L12_2 = "Normal"
      L10_2 = L10_2 .. L11_2 .. L12_2
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.SetGray
      L11_2 = false
      L9_2(L10_2, L11_2)
      L9_2 = getglobal
      L10_2 = L4_2
      L11_2 = L8_2
      L10_2 = L10_2 .. L11_2
      L9_2 = L9_2(L10_2)
      L10_2 = L9_2
      L9_2 = L9_2.Enable
      L9_2(L10_2)
    end
  end
end

SelectMapLangFrame_OnShow = L47_1

function L47_1(...)
  local L1_2, L2_2
  L1_2 = getglobal
  L2_2 = "SelectMapLangFrame"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Hide
  L1_2(L2_2)
end

SelectMapLangFrameCloseBtn_OnClick = L47_1

function L47_1(...)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L1_2 = this
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  L2_2 = ArchiveWorldDesc
  L2_2 = L2_2.translate_currentlang
  if L1_2 ~= L2_2 then
    L3_2 = getglobal
    L4_2 = "SelectMapLangFrameLang"
    L5_2 = L2_2
    L6_2 = "Normal"
    L4_2 = L4_2 .. L5_2 .. L6_2
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "SelectMapLangFrameLang"
    L5_2 = L2_2
    L6_2 = "Checked"
    L4_2 = L4_2 .. L5_2 .. L6_2
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "SelectMapLangFrameLang"
    L5_2 = L1_2
    L6_2 = "Normal"
    L4_2 = L4_2 .. L5_2 .. L6_2
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Hide
    L3_2(L4_2)
    L3_2 = getglobal
    L4_2 = "SelectMapLangFrameLang"
    L5_2 = L1_2
    L6_2 = "Checked"
    L4_2 = L4_2 .. L5_2 .. L6_2
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.Show
    L3_2(L4_2)
  end
  L3_2 = ShowGameTips
  L4_2 = GetS
  L5_2 = 21644
  L6_2 = GetS
  L7_2 = 2041 + L1_2
  L6_2, L7_2 = L6_2(L7_2)
  L4_2, L5_2, L6_2, L7_2 = L4_2(L5_2, L6_2, L7_2)
  L3_2(L4_2, L5_2, L6_2, L7_2)
  L3_2 = ArchiveWorldDesc
  L3_2.translate_currentlang = L1_2
  L3_2 = AccountManager
  L4_2 = L3_2
  L3_2 = L3_2.setArchiveLang
  L5_2 = ArchiveWorldDesc
  L5_2 = L5_2.worldid
  L6_2 = L1_2
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = getglobal
  L4_2 = "SelectMapLangFrame"
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L3_2 = L3_2.Hide
  L3_2(L4_2)
  L3_2 = UpdateShareArchiveInfoIntroduce
  L3_2()
end

SetMapLangTemplate_OnClick = L47_1

function L47_1(...)
  local L1_2
  L1_2 = ArchiveWorldDesc
  if L1_2 ~= nil then
    L1_2 = ArchiveWorldDesc
    return L1_2
  end
  L1_2 = nil
  return L1_2
end

getCurArchiveDesc = L47_1

function L47_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = CreateMapGuideStep
  if L0_2 == 2 then
    L0_2 = getglobal
    L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Show
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1Bkg"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetPoint
    L2_2 = "center"
    L3_2 = "CreateArchiveCreate"
    L4_2 = "center"
    L5_2 = 0
    L6_2 = -136
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2, L6_2)
    L0_2 = GetClientInfo
    L0_2 = L0_2()
    L1_2 = L0_2
    L0_2 = L0_2.isPC
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = getglobal
      L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1ContinueIcon"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1ContinueFont"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1ContinueIconPc"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1ContinueFontPc"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
    else
      L0_2 = getglobal
      L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1ContinueIcon"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1ContinueFont"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Show
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1ContinueIconPc"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
      L0_2 = getglobal
      L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1ContinueFontPc"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
    end
    L0_2 = getglobal
    L1_2 = "LobbyFrameNoviceEnterWorldFrameStep1Content"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.SetText
    L2_2 = GetS
    L3_2 = 974
    L2_2 = L2_2(L3_2)
    L3_2 = 55
    L4_2 = 54
    L5_2 = 49
    L0_2(L1_2, L2_2, L3_2, L4_2, L5_2)
  end
end

NoviceEnterWorldFrame_OnShow = L47_1

function L47_1()
  local L0_2, L1_2
  L0_2 = CreateMapGuideStep
  L0_2 = L0_2 + 1
  CreateMapGuideStep = L0_2
  L0_2 = CreateMapGuide
  L0_2()
end

NoviceEnterWorldFrame_OnClick = L47_1

function L47_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L1_2 = if_open_mapupload_autonymcheck
  L1_2 = L1_2()
  if L1_2 then
    L1_2 = AccountSafetyCheck
    L2_2 = L1_2
    L1_2 = L1_2.MiniAutonymCheckState
    L1_2 = L1_2(L2_2)
    if L1_2 then
      L2_2 = true
      return L2_2
    else
      L2_2 = MessageBoxFrame2
      L3_2 = L2_2
      L2_2 = L2_2.Open
      L4_2 = 1
      L5_2 = GetS
      L6_2 = 100251
      L5_2 = L5_2(L6_2)
      L6_2 = GetS
      L7_2 = 100252
      L6_2 = L6_2(L7_2)
      
      function L7_2(A0_3)
        local L1_3, L2_3, L3_3, L4_3, L5_3, L6_3, L7_3, L8_3, L9_3
        if A0_3 == "left" then
          L1_3 = ArchiveSaveToServers
          L2_3 = mapInfo
          L1_3(L2_3)
        else
          L1_3 = RealNameFunc
          if L1_3 then
            L1_3 = RealNameFunc
            L1_3 = L1_3.isShowIdentityNameAuth
            if L1_3 then
              L1_3 = RealNameFunc
              L2_3 = L1_3
              L1_3 = L1_3.isShowIdentityNameAuth
              L3_3 = 8
              L1_3 = L1_3(L2_3, L3_3)
            end
          end
          if L1_3 then
            L2_3 = ShowIdentityNameAuthFrame
            L3_3 = true
            L4_3 = nil
            L5_3 = nil
            L6_3 = nil
            L7_3 = nil
            L8_3 = L1_3
            L9_3 = true
            L2_3(L3_3, L4_3, L5_3, L6_3, L7_3, L8_3, L9_3)
          else
            L2_3 = ShowIdentityNameAuthFrame
            L3_3 = true
            L2_3(L3_3)
          end
        end
        L1_3 = IdentityNameAuthClass
        L2_3 = L1_3
        L1_3 = L1_3.IdentityNameAuthStatistics
        L3_3 = 3
        L4_3 = {}
        if A0_3 == "left" then
          L5_3 = 2
          if L5_3 then
            goto lbl_40
          end
        end
        L5_3 = 1
        ::lbl_40::
        L4_3.playSelect = L5_3
        L1_3(L2_3, L3_3, L4_3)
      end
      
      L2_2(L3_2, L4_2, L5_2, L6_2, L7_2)
      L2_2 = IdentityNameAuthClass
      L3_2 = L2_2
      L2_2 = L2_2.SPSceneByASCFunType
      L4_2 = AccountSafetyCheck
      L4_2 = L4_2.FunType
      L4_2 = L4_2.MAP_SHARE
      L2_2(L3_2, L4_2)
      L2_2 = false
      return L2_2
    end
  end
  L1_2 = true
  return L1_2
end

ArchiveShareAccountCheck = L47_1

function L47_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2
  if not A0_2 then
    return
  end
  L1_2 = A0_2.worldname
  L2_2 = A0_2.memo
  L3_2 = A0_2.fromowid
  if not L3_2 or L3_2 == 0 then
    L3_2 = A0_2.worldid
  end
  L4_2 = BreakLawMapControl
  L5_2 = L4_2
  L4_2 = L4_2.VerifyMapID
  L6_2 = L3_2
  L4_2 = L4_2(L5_2, L6_2)
  if L4_2 == 1 then
    L5_2 = ShowGameTips
    L6_2 = GetS
    L7_2 = 10564
    L6_2 = L6_2(L7_2)
    L7_2 = 3
    L5_2(L6_2, L7_2)
    return
  elseif L4_2 == 2 then
    L5_2 = ShowGameTips
    L6_2 = GetS
    L7_2 = 3634
    L6_2 = L6_2(L7_2)
    L7_2 = 3
    L5_2(L6_2, L7_2)
    return
  end
  L5_2 = CheckFilterString
  L6_2 = L1_2
  L7_2 = " "
  L8_2 = L2_2
  L6_2 = L6_2 .. L7_2 .. L8_2
  L7_2 = false
  L5_2 = L5_2(L6_2, L7_2)
  if not L5_2 then
    L5_2 = FilterMgr
    L5_2 = L5_2.GetFilterScore
    L6_2 = L1_2
    L5_2 = L5_2(L6_2)
    if not L5_2 then
      L5_2 = FilterMgr
      L5_2 = L5_2.GetFilterScore
      L6_2 = L2_2
      L5_2 = L5_2(L6_2)
      if not L5_2 then
        goto lbl_63
      end
    end
  end
  L5_2 = ShowGameTips
  L6_2 = GetS
  L7_2 = 10546
  L6_2 = L6_2(L7_2)
  L7_2 = 3
  L5_2(L6_2, L7_2)
  do return end
  ::lbl_63::
  L5_2 = -1
  L6_2 = mapservice
  L6_2 = L6_2.curActivityId
  if L6_2 ~= nil then
    L6_2 = mapservice
    L5_2 = L6_2.curActivityId
  end
  L6_2 = A0_2.multilangname
  L7_2 = A0_2.multilangdesc
  L8_2 = 0
  L9_2 = 2
  L10_2 = UploadMap
  L11_2 = A0_2.worldid
  L12_2 = L9_2
  L13_2 = GetLabel2Owtype
  L14_2 = A0_2.worldtype
  L13_2 = L13_2(L14_2)
  L14_2 = L1_2
  L15_2 = L2_2
  L16_2 = L5_2
  L17_2 = L8_2
  L18_2 = L6_2
  L19_2 = L7_2
  L10_2 = L10_2(L11_2, L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2)
  if L10_2 then
    L10_2 = false
    IsNeedReset = L10_2
    L10_2 = isEnableNewLobby
    L10_2 = L10_2()
    if not L10_2 then
      L10_2 = clientId
      ShareingMapIndex = L10_2
    end
    L10_2 = ShareArchiveType
    if L10_2 == 9 then
      L10_2 = statisticsGameEvent
      L11_2 = 40003
      L12_2 = "%lld"
      L13_2 = A0_2.worldid
      L10_2(L11_2, L12_2, L13_2)
    end
    L10_2 = -1
    L11_2 = A0_2.translate_supportlang
    L12_2 = math
    L12_2 = L12_2.pow
    L13_2 = 2
    L14_2 = get_game_lang
    L14_2, L15_2, L16_2, L17_2, L18_2, L19_2 = L14_2()
    L12_2 = L12_2(L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2)
    if L11_2 > L12_2 then
      L10_2 = A0_2.translate_supportlang
    end
    L11_2 = AccountManager
    L12_2 = L11_2
    L11_2 = L11_2.findWorldDesc
    L13_2 = A0_2.worldid
    L11_2 = L11_2(L12_2, L13_2)
    if L11_2 then
      L11_2 = getglobal
      L12_2 = "ShareArchiveInfoFrame"
      L11_2 = L11_2(L12_2)
      L12_2 = L11_2
      L11_2 = L11_2.GetClientUserData
      L13_2 = 1
      L11_2 = L11_2(L12_2, L13_2)
      if L11_2 == 1 then
        L11_2 = statisticsGameEvent
        L12_2 = 61500
        L13_2 = "%s"
        L14_2 = tostring
        L15_2 = L10_2
        L14_2 = L14_2(L15_2)
        L15_2 = "%s"
        L16_2 = tostring
        L17_2 = A0_2.worldid
        L16_2, L17_2, L18_2, L19_2 = L16_2(L17_2)
        L11_2(L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2)
      else
        L11_2 = getglobal
        L12_2 = "ShareArchiveInfoFrame"
        L11_2 = L11_2(L12_2)
        L12_2 = L11_2
        L11_2 = L11_2.GetClientUserData
        L13_2 = 1
        L11_2 = L11_2(L12_2, L13_2)
        if L11_2 == 2 then
          L11_2 = statisticsGameEvent
          L12_2 = 61501
          L13_2 = "%s"
          L14_2 = tostring
          L15_2 = L10_2
          L14_2 = L14_2(L15_2)
          L15_2 = "%s"
          L16_2 = tostring
          L17_2 = A0_2.worldid
          L16_2, L17_2, L18_2, L19_2 = L16_2(L17_2)
          L11_2(L12_2, L13_2, L14_2, L15_2, L16_2, L17_2, L18_2, L19_2)
        end
      end
    end
  end
end

ArchiveSaveToServers = L47_1
L47_1 = _G
L48_1 = "SSTIMER_RUNMODE"
L49_1 = {}
L50_1 = "IDLE"
L51_1 = 0
L49_1[L50_1] = L51_1
L50_1 = "INC"
L51_1 = 1
L49_1[L50_1] = L51_1
L50_1 = "DEC"
L51_1 = 2
L49_1[L50_1] = L51_1
L47_1[L48_1] = L49_1
L47_1 = -1
L48_1 = "_"
L49_1 = SSTIMER_RUNMODE
L50_1 = "IDLE"
L49_1 = L49_1[L50_1]
L50_1 = 0.05

function L51_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L0_2 = math
  L0_2 = L0_2.ceil
  L1_2 = ssTimerTime
  L0_2 = L0_2(L1_2)
  if not (0 < L0_2) or not L0_2 then
    L0_2 = 0
  end
  L1_2 = ssTimerTitle
  L2_2 = tostring
  L3_2 = L0_2
  L2_2 = L2_2(L3_2)
  L1_2 = L1_2 .. L2_2
  L2_2 = getglobal
  L3_2 = "GongNengFrameTimer"
  L2_2 = L2_2(L3_2)
  L3_2 = getglobal
  L4_2 = "GongNengFrameTimerTips"
  L3_2 = L3_2(L4_2)
  L4_2 = assert
  L5_2 = L2_2 or L5_2
  if L2_2 then
    L5_2 = L3_2
  end
  L4_2(L5_2)
  if L2_2 and L3_2 then
    L5_2 = L2_2
    L4_2 = L2_2.Show
    L4_2(L5_2)
    L5_2 = L3_2
    L4_2 = L3_2.SetText
    L6_2 = L1_2
    L4_2(L5_2, L6_2)
  end
end

function L52_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2
  L0_2 = getglobal
  L1_2 = "GongNengFrameTimer"
  L0_2 = L0_2(L1_2)
  L1_2 = getglobal
  L2_2 = "GongNengFrameTimerTips"
  L1_2 = L1_2(L2_2)
  if L0_2 and L1_2 then
    L3_2 = L0_2
    L2_2 = L0_2.Hide
    L2_2(L3_2)
    L3_2 = L1_2
    L2_2 = L1_2.SetText
    L4_2 = ""
    L2_2(L3_2, L4_2)
  end
end

function L53_1()
  local L0_2, L1_2
  L0_2 = math
  L0_2 = L0_2.ceil
  L1_2 = ssTimerTime
  L0_2 = L0_2(L1_2)
  if 0 <= L0_2 then
    L0_2 = ShowSSTimerUI
    L0_2()
  else
    L0_2 = HideSSTimerUI
    L0_2()
  end
end

function L54_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2
  L3_2 = tonumber
  L4_2 = A0_2
  L3_2 = L3_2(L4_2)
  if not L3_2 then
    L3_2 = -1
  end
  ssTimerTime = L3_2
  if A1_2 then
    L3_2 = tostring
    L4_2 = A1_2
    L3_2 = L3_2(L4_2)
    if L3_2 then
      goto lbl_16
    end
  end
  L3_2 = ""
  ::lbl_16::
  ssTimerTitle = L3_2
  L3_2 = A2_2 or L3_2
  if not A2_2 then
    L3_2 = SSTIMER_RUNMODE
    L3_2 = L3_2.IDLE
  end
  ssTimerRunMode = L3_2
  L3_2 = UpdateSSTimerUIShow
  L3_2()
end

SetSSTimerUI = L54_1

function L54_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  L1_2 = ssTimerTime
  if L1_2 < 0 then
    return
  end
  L1_2 = 0
  L2_2 = ssTimerRunMode
  L3_2 = SSTIMER_RUNMODE
  L3_2 = L3_2.INC
  if L2_2 == L3_2 then
    L1_2 = ssTimerSecodePerTick
  else
    L2_2 = ssTimerRunMode
    L3_2 = SSTIMER_RUNMODE
    L3_2 = L3_2.DEC
    if L2_2 == L3_2 then
      L2_2 = ssTimerSecodePerTick
      L1_2 = -L2_2
    else
      return
    end
  end
  L2_2 = ssTimerTime
  L3_2 = ssTimerTime
  L3_2 = L3_2 + L1_2
  ssTimerTime = L3_2
  L3_2 = math
  L3_2 = L3_2.ceil
  L4_2 = L2_2
  L3_2 = L3_2(L4_2)
  L4_2 = math
  L4_2 = L4_2.ceil
  L5_2 = ssTimerTime
  L4_2 = L4_2(L5_2)
  if L3_2 ~= L4_2 then
    L3_2 = UpdateSSTimerUIShow
    L3_2()
  end
end

TickSSTimerUI = L54_1

function L54_1()
  local L0_2, L1_2
  L0_2 = math
  L0_2 = L0_2.ceil
  L1_2 = ssTimerTime
  return L0_2(L1_2)
end

GetSSTimer = L54_1
L54_1 = nil
g_RememberOperateBeforeBuyArchive = L54_1

function L54_1(A0_2)
  local L1_2, L2_2, L3_2
  L1_2 = GetInst
  L2_2 = "UIManager"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.Open
  L3_2 = "ArchiveNotEnough"
  L1_2(L2_2, L3_2)
  g_RememberOperateBeforeBuyArchive = A0_2
end

ShowNotEnoughArchiveWithOperate = L54_1

function L54_1(A0_2)
  local L1_2, L2_2
  L1_2 = GetBoughtArchiveNum
  L1_2 = L1_2()
  L2_2 = GetBuyArchiveNumLimit
  L2_2 = L2_2()
  if L1_2 < L2_2 then
    L1_2 = ShowNotEnoughArchiveWithOperate
    L2_2 = A0_2
    L1_2(L2_2)
    L1_2 = true
    return L1_2
  end
  L1_2 = false
  return L1_2
end

CanShowNotEnoughArchiveWithOperate = L54_1
L54_1 = true

function L55_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2
  L0_2 = checkdelaycd
  if L0_2 == true then
    L0_2 = AccountManager
    L1_2 = L0_2
    L0_2 = L0_2.get_active_days
    L0_2 = L0_2(L1_2)
    L1_2 = nil
    if 2 <= L0_2 then
      L1_2 = 1
    else
      L1_2 = 0
    end
    L2_2 = statisticsGameEventNew
    L3_2 = 56101
    L4_2 = AccountManager
    L5_2 = L4_2
    L4_2 = L4_2.getUin
    L4_2 = L4_2(L5_2)
    L5_2 = L1_2
    L2_2(L3_2, L4_2, L5_2)
    L2_2 = false
    checkdelaycd = L2_2
    L2_2 = threadpool
    L3_2 = L2_2
    L2_2 = L2_2.work
    
    function L4_2()
      local L0_3, L1_3, L2_3
      L0_3 = threadpool
      L1_3 = L0_3
      L0_3 = L0_3.wait
      L2_3 = 300
      L0_3(L1_3, L2_3)
      L0_3 = true
      checkdelaycd = L0_3
    end
    
    L2_2(L3_2, L4_2)
  end
end

LobbyFrame_BuriedDatapoints = L55_1
L55_1 = {}
L56_1 = "IsAngle"
L57_1 = false
L55_1[L56_1] = L57_1
L56_1 = "MaxAngle"
L57_1 = -30
L55_1[L56_1] = L57_1
L56_1 = "Interval"
L57_1 = 0.01
L55_1[L56_1] = L57_1
L56_1 = "OnceAngle"
L57_1 = 0.5
L55_1[L56_1] = L57_1
ActorAnimCtrl = L55_1
L55_1 = ActorAnimCtrl
L56_1 = "ActorAngle"

function L57_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2
  if not A1_2 then
    return
  end
  L2_2 = print
  L3_2 = "ActorAnimCtrl:ActorAngle1"
  L2_2(L3_2)
  L2_2 = threadpool
  L3_2 = L2_2
  L2_2 = L2_2.work
  
  function L4_2()
    local L0_3, L1_3, L2_3, L3_3, L4_3
    L0_3 = 0
    L1_3 = nil
    while true do
      L2_3 = self
      L2_3 = L2_3.MaxAngle
      if not (L0_3 > L2_3) then
        break
      end
      L2_3 = self
      L2_3 = L2_3.IsAngle
      if not L2_3 then
        break
      end
      L2_3 = getglobal
      L3_3 = viewName
      L2_3 = L2_3(L3_3)
      L1_3 = L2_3
      if L1_3 then
        L3_3 = L1_3
        L2_3 = L1_3.IsShown
        L2_3 = L2_3(L3_3)
        if L2_3 then
          L3_3 = L1_3
          L2_3 = L1_3.setRotateAngle
          L4_3 = L0_3
          L2_3(L3_3, L4_3)
          L2_3 = self
          L2_3 = L2_3.OnceAngle
          L0_3 = L0_3 - L2_3
      end
      else
        return
      end
      L2_3 = threadpool
      L3_3 = L2_3
      L2_3 = L2_3.wait
      L4_3 = self
      L4_3 = L4_3.Interval
      L2_3(L3_3, L4_3)
    end
  end
  
  L2_2(L3_2, L4_2)
end

L55_1[L56_1] = L57_1

function L55_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2
  L1_2 = print
  L2_2 = "ActorAnimSwitch"
  L3_2 = A0_2
  L1_2(L2_2, L3_2)
  L1_2 = getglobal
  L2_2 = "LobbyFrameRoleView"
  L1_2 = L1_2(L2_2)
  L3_2 = L1_2
  L2_2 = L1_2.IsShown
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L2_2 = getglobal
    L3_2 = "LobbyFrameRotateView"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.Show
    L2_2(L3_2)
    L3_2 = L1_2
    L2_2 = L1_2.getActorBody
    L2_2 = L2_2(L3_2)
    L3_2 = tolua
    L3_2 = L3_2.cast
    L4_2 = L2_2
    L5_2 = "ActorBody"
    L3_2 = L3_2(L4_2, L5_2)
    L2_2 = L3_2
    if L2_2 and A0_2 == 100108 then
      L3_2 = L2_2.getPlayerIndex
      if L3_2 then
        L4_2 = L2_2
        L3_2 = L2_2.getPlayerIndex
        L3_2 = L3_2(L4_2)
        if 0 < L3_2 then
          L3_2 = ActorAnimCtrl
          L3_2.IsAngle = true
          L4_2 = L2_2
          L3_2 = L2_2.setAnimSwitchIsCall
          L5_2 = false
          L3_2(L4_2, L5_2)
          L4_2 = L2_2
          L3_2 = L2_2.getSkinID
          L3_2 = L3_2(L4_2)
          if L3_2 == 74 or L3_2 == 75 or L3_2 == 76 then
            L4_2 = RoleSkinCsv
            L5_2 = L4_2
            L4_2 = L4_2.get
            L6_2 = L3_2
            L4_2 = L4_2(L5_2, L6_2)
            if L4_2 then
              L5_2 = L4_2.ChangeContact
              if L5_2 then
                L5_2 = L4_2.ChangeContact
                L5_2 = L5_2[0]
                if L5_2 then
                  L5_2 = UIActorBodyManager
                  L6_2 = L5_2
                  L5_2 = L5_2.getHorseBody
                  L7_2 = L4_2.ChangeContact
                  L7_2 = L7_2[0]
                  L7_2 = L7_2 + 0
                  L8_2 = false
                  L5_2 = L5_2(L6_2, L7_2, L8_2)
                  L6_2 = MODELVIEW_DECOUPLE_FROM_ACTORBODY
                  if L6_2 then
                    L7_2 = L1_2
                    L6_2 = L1_2.detachActorBody
                    L8_2 = L2_2
                    L6_2(L7_2, L8_2)
                    L7_2 = L1_2
                    L6_2 = L1_2.attachActorBody
                    L8_2 = L5_2
                    L6_2(L7_2, L8_2)
                  else
                    L7_2 = L2_2
                    L6_2 = L2_2.detachUIModelView
                    L8_2 = L1_2
                    L6_2(L7_2, L8_2)
                    L7_2 = L5_2
                    L6_2 = L5_2.attachUIModelView
                    L8_2 = L1_2
                    L6_2(L7_2, L8_2)
                  end
                  L7_2 = L5_2
                  L6_2 = L5_2.setScale
                  L8_2 = 1.2
                  L6_2(L7_2, L8_2)
                end
              end
            end
          end
          L4_2 = ActorAnimCtrl
          L5_2 = L4_2
          L4_2 = L4_2.ActorAngle
          L6_2 = "LobbyFrameRoleView"
          L4_2(L5_2, L6_2)
        end
      end
    end
  end
  L2_2 = getShedulerTransfer
  L2_2 = L2_2()
  if L2_2 ~= nil and (A0_2 == 100155 or A0_2 == 100170) then
    L2_2 = CharacteractionChangeSkin
    L3_2 = true
    L2_2(L3_2)
  end
  if A0_2 == 100928 then
    L2_2 = AvatarSummonEvent
    L2_2()
  end
end

ActorAnimSwitch = L55_1

function L55_1(A0_2, A1_2, A2_2, A3_2)
  local L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L4_2 = get_game_env
  L4_2 = L4_2()
  if L4_2 < 10 and not A1_2 then
    L5_2 = ReqSyncWorldListFromServer
    L6_2 = AccountManager
    L7_2 = L6_2
    L6_2 = L6_2.getUin
    L6_2 = L6_2(L7_2)
    L7_2 = {}
    L8_2 = A0_2
    L7_2[1] = L8_2
    L5_2(L6_2, L7_2)
  end
  L5_2 = ShareArchive_MapUploadEnd
  L6_2 = A0_2
  L7_2 = A1_2
  L8_2 = A2_2
  L5_2(L6_2, L7_2, L8_2)
  L5_2 = GetInst
  L6_2 = "UIManager"
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L6_2 = GetInst
    L7_2 = "UIManager"
    L6_2 = L6_2(L7_2)
    L7_2 = L6_2
    L6_2 = L6_2.GetCtrl
    L8_2 = "ShareArchive"
    L6_2 = L6_2(L7_2, L8_2)
    if L6_2 then
      L7_2 = L6_2.model
      if L7_2 then
        L7_2 = L6_2.model
        L7_2 = L7_2.SetUploadOfficialTemplate
        if L7_2 then
          L7_2 = L6_2.model
          L8_2 = L7_2
          L7_2 = L7_2.SetUploadOfficialTemplate
          L9_2 = false
          L7_2(L8_2, L9_2)
        end
      end
    end
  end
  if A3_2 then
    L6_2 = string
    L6_2 = L6_2.len
    L7_2 = A3_2
    L6_2 = L6_2(L7_2)
    if 0 < L6_2 then
      L6_2 = GetInst
      L7_2 = "CloudArchiveService"
      L6_2 = L6_2(L7_2)
      L7_2 = L6_2
      L6_2 = L6_2.RecordUploadMapRentResp
      L8_2 = A0_2
      L9_2 = A3_2
      L6_2(L7_2, L8_2, L9_2)
    end
  end
  if not A1_2 then
    L6_2 = WorldArchiveMgr
    L7_2 = L6_2
    L6_2 = L6_2.findWorldDesc
    L8_2 = A0_2
    L6_2 = L6_2(L7_2, L8_2)
    if L6_2 then
      L7_2 = L6_2.TempType
      if L7_2 == 3 then
        L7_2 = GetInst
        L8_2 = "ShareArchiveInterface"
        L7_2 = L7_2(L8_2)
        L8_2 = L7_2
        L7_2 = L7_2.CanUploadOfficialTemplate
        L7_2 = L7_2(L8_2)
        if L7_2 then
          L7_2 = WorldArchiveMgr
          L8_2 = L7_2
          L7_2 = L7_2.uploadDevTempWorldOK
          L9_2 = A0_2
          L7_2(L8_2, L9_2)
        end
      end
    end
  end
end

MapDownLoadSuccessful = L55_1

function L55_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = AccountManager
  L1_2 = L0_2
  L0_2 = L0_2.getRoleSkinModel
  L0_2 = L0_2(L1_2)
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.avatar_seat_current
  L1_2 = L1_2(L2_2)
  if 0 < L0_2 then
    L2_2 = RoleSkinCsv
    L3_2 = L2_2
    L2_2 = L2_2.get
    L4_2 = L0_2
    L2_2 = L2_2(L3_2, L4_2)
    if L2_2 then
      L3_2 = L2_2.Arbody
      if L3_2 == 1 then
        L3_2 = true
        return L3_2
      end
    end
  elseif L1_2 and 0 < L1_2 then
    L2_2 = true
    return L2_2
  else
    L2_2 = AccountManager
    L3_2 = L2_2
    L2_2 = L2_2.getRoleModel
    L2_2 = L2_2(L3_2)
    L3_2 = AccountManager
    L4_2 = L3_2
    L3_2 = L3_2.getAccountData
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.getGenuisLv
    L5_2 = L2_2
    L3_2 = L3_2(L4_2, L5_2)
    L4_2 = DefMgr
    L5_2 = L4_2
    L4_2 = L4_2.getRoleDef
    L6_2 = L2_2
    L7_2 = L3_2
    L4_2 = L4_2(L5_2, L6_2, L7_2)
    if L4_2 then
      L5_2 = L4_2.Arbody
      if L5_2 == 1 then
        L5_2 = true
        return L5_2
      end
    end
  end
  L2_2 = false
  return L2_2
end

CanCurUseRoleSupportARAction = L55_1

function L55_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = GetInst
  L1_2 = "UIManager"
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.Open
  L2_2 = "PlayerArchiveSlots"
  L0_2(L1_2, L2_2)
  L0_2 = getglobal
  L1_2 = "PlayerArchiveSlots"
  L0_2 = L0_2(L1_2)
  if L0_2 then
    L2_2 = L0_2
    L1_2 = L0_2.IsShown
    L1_2 = L1_2(L2_2)
    if not L1_2 then
      L2_2 = L0_2
      L1_2 = L0_2.Show
      L1_2(L2_2)
    end
  end
  L1_2 = statisticsGameEventNew
  L2_2 = 752
  L3_2 = get_game_lang
  L3_2 = L3_2()
  L1_2(L2_2, L3_2)
end

LobbyFrameArchiveSlotBtn_OnClick = L55_1

function L55_1()
  local L0_2, L1_2, L2_2
  L0_2 = getglobal
  L1_2 = "GongNengFramePluginPkgTipsFrame"
  L0_2 = L0_2(L1_2)
  L1_2 = statisticsGameEventNew
  L2_2 = 31023
  L1_2(L2_2)
  L2_2 = L0_2
  L1_2 = L0_2.IsShown
  L1_2 = L1_2(L2_2)
  if L1_2 then
    L2_2 = L0_2
    L1_2 = L0_2.Hide
    L1_2(L2_2)
  else
    L2_2 = L0_2
    L1_2 = L0_2.Show
    L1_2(L2_2)
  end
end

GongNengFramePluginPkgTipsBtn_OnClick = L55_1

function L55_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = ClientCurGame
  if L0_2 then
    L0_2 = ClientCurGame
    L1_2 = L0_2
    L0_2 = L0_2.isInGame
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = "1003"
      L1_2 = "MINI_GAMEOPEN_GAME_1"
      L2_2 = "Plugbug_Restartmap"
      L3_2 = standReportGameExitParam
      if not L3_2 then
        L3_2 = {}
      end
      standReportGameExitParam = L3_2
      L3_2 = standReportGameExitParam
      L3_2.sceneid = L0_2
      L3_2 = standReportGameExitParam
      L3_2.cardid = L1_2
      L3_2 = standReportGameExitParam
      L3_2.compid = L2_2
      L3_2 = InsertStandReportGameOpenParamArg
      L4_2 = {}
      L4_2.sceneid = L0_2
      L4_2.cardid = L1_2
      L4_2.compid = L2_2
      L3_2(L4_2)
      L3_2 = GetInst
      L4_2 = "ReportGameDataManager"
      L3_2 = L3_2(L4_2)
      L4_2 = L3_2
      L3_2 = L3_2.NewGameLoadParam
      L5_2 = L0_2
      L6_2 = L1_2
      L7_2 = L2_2
      L3_2(L4_2, L5_2, L6_2, L7_2)
      L3_2 = EnterMainMenuInfo
      L4_2 = {}
      L3_2.ReLoadGame = L4_2
      L3_2 = EnterMainMenuInfo
      L3_2 = L3_2.ReLoadGame
      L4_2 = CurWorld
      L5_2 = L4_2
      L4_2 = L4_2.getOWID
      L4_2 = L4_2(L5_2)
      L3_2.owid = L4_2
      L3_2 = HideUI2GoMainMenu
      L3_2()
      L3_2 = GetClientGameManagerPtr
      L3_2 = L3_2()
      L4_2 = L3_2
      L3_2 = L3_2.gotoGame
      L5_2 = "MainMenuStage"
      L3_2(L4_2, L5_2)
      L3_2 = statisticsGameEventNew
      L4_2 = 31025
      L3_2(L4_2)
    end
  end
end

GongNengFramePluginPkgTipsReEnterGame_OnClick = L55_1

function L55_1()
  local L0_2, L1_2, L2_2
  L0_2 = CurWorld
  if L0_2 then
    L0_2 = CurWorld
    L1_2 = L0_2
    L0_2 = L0_2.isGameMakerMode
    L0_2 = L0_2(L1_2)
    if L0_2 then
      L0_2 = ModsLib_IsShown
      L0_2 = L0_2()
      if L0_2 then
        L0_2 = GetInst
        L1_2 = "MiniUIManager"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.GetCtrl
        L2_2 = "ModsLib"
        L0_2 = L0_2(L1_2, L2_2)
        L1_2 = L0_2
        L0_2 = L0_2.GetAddModsCount
        L0_2 = L0_2(L1_2)
        if 0 < L0_2 then
          L1_2 = getglobal
          L2_2 = "GongNengFramePluginPkgTipsBtn"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Show
          L1_2(L2_2)
        else
          L1_2 = getglobal
          L2_2 = "GongNengFramePluginPkgTipsBtn"
          L1_2 = L1_2(L2_2)
          L2_2 = L1_2
          L1_2 = L1_2.Hide
          L1_2(L2_2)
        end
      else
        L0_2 = getglobal
        L1_2 = "GongNengFramePluginPkgTipsBtn"
        L0_2 = L0_2(L1_2)
        L1_2 = L0_2
        L0_2 = L0_2.Hide
        L0_2(L1_2)
      end
      L0_2 = getglobal
      L1_2 = "GongNengFramePluginPkgTipsFrame"
      L0_2 = L0_2(L1_2)
      L1_2 = L0_2
      L0_2 = L0_2.Hide
      L0_2(L1_2)
  end
  else
    L0_2 = getglobal
    L1_2 = "GongNengFramePluginPkgTipsFrame"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
    L0_2 = getglobal
    L1_2 = "GongNengFramePluginPkgTipsBtn"
    L0_2 = L0_2(L1_2)
    L1_2 = L0_2
    L0_2 = L0_2.Hide
    L0_2(L1_2)
  end
end

GongNengFramePluginPkgTipsShow = L55_1

function L55_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L0_2 = GetOneArchiveData
  L1_2 = SelectArchiveIndex
  L0_2 = L0_2(L1_2)
  if not L0_2 then
    return
  end
  L1_2 = AccountManager
  L2_2 = L1_2
  L1_2 = L1_2.getMyWorldList
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.getWorldDesc
  L3_2 = L0_2.index
  L3_2 = L3_2 - 1
  L1_2 = L1_2(L2_2, L3_2)
  if L1_2 then
    L2_2 = L1_2.worldid
    if L2_2 then
      goto lbl_20
    end
  end
  do return end
  ::lbl_20::
  L2_2 = L1_2.openpushtype
  if L2_2 == 3 then
    L2_2 = IsNewbieWorld
    L3_2 = L1_2.worldid
    L2_2 = L2_2(L3_2)
    if L2_2 == false then
      L2_2 = L1_2.open
      if L2_2 == 0 then
        L2_2 = GetS
        L3_2 = 159
        L2_2 = L2_2(L3_2)
        L3_2 = IsStandAloneMode
        L4_2 = ""
        L3_2 = L3_2(L4_2)
        if L3_2 then
          L3_2 = GetS
          L4_2 = 15
          L3_2 = L3_2(L4_2)
          L2_2 = L3_2
        end
        L3_2 = MessageBox
        L4_2 = 4
        L5_2 = L2_2
        L3_2(L4_2, L5_2)
        L3_2 = getglobal
        L4_2 = "MessageBoxFrame"
        L3_2 = L3_2(L4_2)
        L4_2 = L3_2
        L3_2 = L3_2.SetClientString
        L5_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190"
        L3_2(L4_2, L5_2)
        return
      else
        L2_2 = L1_2.open
        if 0 < L2_2 then
          L2_2 = GetS
          L3_2 = 160
          L2_2 = L2_2(L3_2)
          L3_2 = MessageBox
          L4_2 = 5
          L5_2 = L2_2
          L3_2(L4_2, L5_2)
          L3_2 = getglobal
          L4_2 = "MessageBoxFrame"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.SetClientUserData
          L5_2 = 0
          L6_2 = SelectArchiveIndex
          L3_2(L4_2, L5_2, L6_2)
          L3_2 = getglobal
          L4_2 = "MessageBoxFrame"
          L3_2 = L3_2(L4_2)
          L4_2 = L3_2
          L3_2 = L3_2.SetClientString
          L5_2 = "\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190"
          L3_2(L4_2, L5_2)
          return
        end
      end
  end
  else
    L2_2 = L1_2.fromowid
    if L2_2 == 0 then
      L2_2 = L1_2.worldid
    end
    L3_2 = BreakLawMapControl
    L4_2 = L3_2
    L3_2 = L3_2.VerifyMapID
    L5_2 = L2_2
    L3_2 = L3_2(L4_2, L5_2)
    if L3_2 == 2 then
      L4_2 = ShowGameTips
      L5_2 = GetS
      L6_2 = 16158
      L5_2 = L5_2(L6_2)
      L6_2 = 3
      L4_2(L5_2, L6_2)
      return
    end
    L4_2 = statisticsGameEventNew
    L5_2 = 1112
    L6_2 = 2
    L4_2(L5_2, L6_2)
    L4_2 = GetInst
    L5_2 = "ResourceDataManager"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetIsFromLobby
    L6_2 = ResourceCenterOpenFrom
    L6_2 = L6_2.FromArchive
    L4_2(L5_2, L6_2)
    L4_2 = GetInst
    L5_2 = "ResourceDataManager"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.SetSelectMapInfo
    L6_2 = L1_2.worldid
    L7_2 = L1_2.realowneruin
    L4_2(L5_2, L6_2, L7_2)
    L4_2 = GetInst
    L5_2 = "UIManager"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Open
    L6_2 = "ResourceCenter"
    L7_2 = {}
    L7_2.UpdateView = true
    L4_2(L5_2, L6_2, L7_2)
    L4_2 = getglobal
    L5_2 = "ArchiveInfoFrame"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Hide
    L4_2(L5_2)
    L4_2 = getglobal
    L5_2 = "LobbyFrame"
    L4_2 = L4_2(L5_2)
    L5_2 = L4_2
    L4_2 = L4_2.Hide
    L4_2(L5_2)
  end
end

ArchiveInfoFrameResourceCenterBtn_OnClick = L55_1
L55_1 = nil
ToolsMapIdHash = L55_1

function L55_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2
  L2_2 = GetInst
  L3_2 = "Triggers2BlocksMgr"
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.Convert
  L4_2 = A0_2
  L2_2(L3_2, L4_2)
  L2_2 = ToolsMapIdHash
  if not L2_2 then
    L2_2 = getkv
    L3_2 = "tools_mapid_hash"
    L4_2 = "tools_mapid_hash"
    L5_2 = 1003
    L2_2 = L2_2(L3_2, L4_2, L5_2)
    if not L2_2 then
      L2_2 = {}
    end
    ToolsMapIdHash = L2_2
  end
  L2_2 = ToolsMapIdHash
  L2_2 = L2_2[A0_2]
  if L2_2 then
    return
  end
  L2_2 = ToolsMapIdHash
  L2_2[A0_2] = A1_2
  L2_2 = setkv
  L3_2 = "tools_mapid_hash"
  L4_2 = ToolsMapIdHash
  L5_2 = "tools_mapid_hash"
  L6_2 = 1003
  L2_2(L3_2, L4_2, L5_2, L6_2)
end

SetToolsMapId = L55_1

function L55_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  L1_2 = ToolsMapIdHash
  if not L1_2 then
    L1_2 = getkv
    L2_2 = "tools_mapid_hash"
    L3_2 = "tools_mapid_hash"
    L4_2 = 1003
    L1_2 = L1_2(L2_2, L3_2, L4_2)
    if not L1_2 then
      L1_2 = {}
    end
    ToolsMapIdHash = L1_2
  end
  L1_2 = ToolsMapIdHash
  L1_2 = L1_2[A0_2]
  if L1_2 then
    return L1_2
  end
  L2_2 = ""
  return L2_2
end

GetToolsMapId = L55_1

function L55_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2
  L1_2 = ToolsMapIdHash
  if not L1_2 then
    L1_2 = getkv
    L2_2 = "tools_mapid_hash"
    L3_2 = "tools_mapid_hash"
    L4_2 = 1003
    L1_2 = L1_2(L2_2, L3_2, L4_2)
    if not L1_2 then
      L1_2 = {}
    end
    ToolsMapIdHash = L1_2
  end
  L1_2 = ToolsMapIdHash
  L1_2 = L1_2[A0_2]
  if not L1_2 then
    return
  end
  L2_2 = ToolsMapIdHash
  L2_2[A0_2] = nil
  L2_2 = setkv
  L3_2 = "tools_mapid_hash"
  L4_2 = ToolsMapIdHash
  L5_2 = "tools_mapid_hash"
  L6_2 = 1003
  L2_2(L3_2, L4_2, L5_2, L6_2)
end

DelToolsMapId = L55_1
L55_1 = {}

function L56_1(A0_2, A1_2)
  local L2_2, L3_2
  L2_2 = archiveItemList
  L2_2 = L2_2[A1_2]
  if L2_2 == nil then
    L2_2 = archiveItemList
    L3_2 = {}
    L2_2[A1_2] = L3_2
  end
  L2_2 = archiveItemList
  L2_2 = L2_2[A1_2]
  L2_2 = L2_2[A0_2]
  return L2_2
end

ArchiveCarry_DataGet = L56_1

function L56_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2
  L3_2 = archiveItemList
  L3_2 = L3_2[A1_2]
  if L3_2 == nil then
    L3_2 = archiveItemList
    L4_2 = {}
    L3_2[A1_2] = L4_2
  end
  L3_2 = archiveItemList
  L3_2 = L3_2[A1_2]
  L3_2[A0_2] = A2_2
end

ArchiveCarry_DataSet = L56_1

function L56_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2
  if A0_2 == nil then
    return
  end
  L4_2 = A0_2
  L3_2 = A0_2.GetName
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L5_2 = "Tick"
  L4_2 = L4_2 .. L5_2
  L5_2 = getglobal
  L6_2 = L4_2
  L5_2 = L5_2(L6_2)
  if A2_2 == true then
    L7_2 = L5_2
    L6_2 = L5_2.IsShown
    L6_2 = L6_2(L7_2)
    A1_2 = not L6_2
  end
  if L5_2 then
    if A1_2 then
      L7_2 = L5_2
      L6_2 = L5_2.Show
      L6_2(L7_2)
    else
      L7_2 = L5_2
      L6_2 = L5_2.Hide
      L6_2(L7_2)
    end
  end
  return A1_2
end

ArchiveCarry_ViewSetCheckBox = L56_1

function L56_1(A0_2, A1_2, A2_2)
  local L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2
  if A0_2 == nil then
    return
  end
  L4_2 = A0_2
  L3_2 = A0_2.GetName
  L3_2 = L3_2(L4_2)
  L4_2 = L3_2
  L5_2 = "SlidingFrameContentResult"
  L4_2 = L4_2 .. L5_2
  L5_2 = getglobal
  L6_2 = L4_2
  L5_2 = L5_2(L6_2)
  if L5_2 then
    L7_2 = L5_2
    L6_2 = L5_2.Show
    L6_2(L7_2)
    if A2_2 then
      L7_2 = L5_2
      L6_2 = L5_2.SetText
      L8_2 = ""
      L9_2 = 0
      L10_2 = 0
      L11_2 = 0
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
    elseif A1_2 == 0 then
      L7_2 = L5_2
      L6_2 = L5_2.SetText
      L8_2 = "\230\144\172\232\191\144\230\136\144\229\138\159\239\188\129"
      L9_2 = 0
      L10_2 = 255
      L11_2 = 0
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
    else
      L7_2 = L5_2
      L6_2 = L5_2.SetText
      L8_2 = "\230\144\172\232\191\144\229\164\177\232\180\165("
      L9_2 = A1_2
      L10_2 = ")"
      L8_2 = L8_2 .. L9_2 .. L10_2
      L9_2 = 255
      L10_2 = 0
      L11_2 = 0
      L6_2(L7_2, L8_2, L9_2, L10_2, L11_2)
    end
  end
end

ArchiveCarry_ViewSetResultText = L56_1

function L56_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L2_2 = getglobal
  L3_2 = "LobbyFrameArchiveFrameProgress"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L4_2 = L2_2
    L3_2 = L2_2.SetText
    L5_2 = "\230\144\172\232\191\144\232\191\155\229\186\166:\229\183\178\230\144\172\232\191\144"
    L6_2 = A0_2
    L7_2 = "/"
    L8_2 = A1_2
    L9_2 = "\229\188\160\229\156\176\229\155\190"
    L5_2 = L5_2 .. L6_2 .. L7_2 .. L8_2 .. L9_2
    L3_2(L4_2, L5_2)
  end
end

ArchiveCarry_ViewSetProgress = L56_1

function L56_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = this
  L1_2 = L0_2
  L0_2 = L0_2.GetParentFrame
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2
  L0_2 = L0_2.GetParent
  L0_2 = L0_2(L1_2)
  L1_2 = getglobal
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.GetClientID
  L1_2 = L1_2(L2_2)
  L2_2 = AccountManager
  L3_2 = L2_2
  L2_2 = L2_2.getMyWorldList
  L2_2 = L2_2(L3_2)
  L3_2 = L2_2
  L2_2 = L2_2.getWorldDesc
  L4_2 = L1_2
  L2_2 = L2_2(L3_2, L4_2)
  if L2_2 then
    L3_2 = L2_2.realowneruin
    if L3_2 ~= 0 then
      L3_2 = L2_2.realowneruin
      if L3_2 ~= 1 then
        L3_2 = L2_2.owneruin
        L4_2 = L2_2.realowneruin
        if L3_2 ~= L4_2 then
          L3_2 = L2_2.worldid
          L4_2 = ArchiveCarry_DataSet
          L5_2 = "check"
          L6_2 = L3_2
          L7_2 = ArchiveCarry_DataGet
          L8_2 = "check"
          L9_2 = L3_2
          L7_2 = L7_2(L8_2, L9_2)
          L7_2 = not L7_2
          L4_2(L5_2, L6_2, L7_2)
          L4_2 = ArchiveCarry_ViewSetCheckBox
          L5_2 = this
          L6_2 = ArchiveCarry_DataGet
          L7_2 = "check"
          L8_2 = L3_2
          L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2, L8_2)
          L4_2(L5_2, L6_2, L7_2, L8_2, L9_2)
      end
    end
    else
      L3_2 = ShowGameTips
      L4_2 = "\228\184\141\232\131\189\233\128\137\232\135\170\229\183\177\231\154\132"
      L5_2 = 3
      L3_2(L4_2, L5_2)
    end
  end
end

ArchiveCarry_SelectMapAllowOnClick = L56_1

function L56_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2
  L0_2 = ArchiveCarry_ViewSetCheckBox
  L1_2 = this
  L2_2 = false
  L3_2 = true
  L0_2 = L0_2(L1_2, L2_2, L3_2)
  L1_2 = GetArchiveData
  L1_2 = L1_2()
  L2_2 = ipairs
  L3_2 = L1_2
  L2_2, L3_2, L4_2 = L2_2(L3_2)
  for L5_2, L6_2 in L2_2, L3_2, L4_2 do
    L7_2 = L6_2.info
    L7_2 = L7_2.worldid
    L8_2 = L6_2.info
    L9_2 = L8_2.realowneruin
    if L9_2 ~= 0 then
      L9_2 = L8_2.realowneruin
      if L9_2 ~= 1 then
        L9_2 = L8_2.owneruin
        L10_2 = L8_2.realowneruin
        if L9_2 ~= L10_2 then
          L9_2 = ArchiveCarry_DataSet
          L10_2 = "check"
          L11_2 = L7_2
          L12_2 = L0_2
          L9_2(L10_2, L11_2, L12_2)
        end
      end
    end
  end
  L2_2 = UpdateArchive
  L2_2()
end

ArchiveCarry_CheckAllOnClick = L56_1

function L56_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2
  L1_2 = GetArchiveData
  L1_2 = L1_2()
  L2_2 = getglobal
  L3_2 = "ArchiveBox"
  L2_2 = L2_2(L3_2)
  L3_2 = nil
  L4_2 = nil
  L5_2 = 1
  L6_2 = #L1_2
  L7_2 = 1
  for L8_2 = L5_2, L6_2, L7_2 do
    L10_2 = L2_2
    L9_2 = L2_2.cellAtIndex
    L11_2 = L8_2 - 1
    L9_2 = L9_2(L10_2, L11_2)
    L3_2 = L9_2
    if L3_2 then
      L10_2 = L3_2
      L9_2 = L3_2.GetClientUserDataLL
      L11_2 = 0
      L9_2 = L9_2(L10_2, L11_2)
      L4_2 = L9_2
      L9_2 = ArchiveCarry_ViewSetResultText
      L10_2 = L3_2
      L11_2 = 0
      L12_2 = true
      L9_2(L10_2, L11_2, L12_2)
    end
  end
  L5_2 = ArchiveCarry_ViewSetProgress
  L6_2 = 0
  L7_2 = A0_2
  L5_2(L6_2, L7_2)
  L5_2 = pairs
  L6_2 = archiveItemList
  L5_2, L6_2, L7_2 = L5_2(L6_2)
  for L8_2, L9_2 in L5_2, L6_2, L7_2 do
    L10_2 = ArchiveCarry_DataSet
    L11_2 = "code"
    L12_2 = L8_2
    L13_2 = nil
    L10_2(L11_2, L12_2, L13_2)
    L10_2 = ArchiveCarry_DataSet
    L11_2 = "check"
    L12_2 = L8_2
    L13_2 = false
    L10_2(L11_2, L12_2, L13_2)
  end
end

ArchiveCarry_DoCarryBefore = L56_1

function L56_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = {}
  L1_2 = GetArchiveData
  L1_2 = L1_2()
  L2_2 = 1
  L3_2 = #L1_2
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = L1_2[L5_2]
    L6_2 = L6_2.info
    L7_2 = ArchiveCarry_DataGet
    L8_2 = "check"
    L9_2 = L6_2.worldid
    L7_2 = L7_2(L8_2, L9_2)
    if L7_2 then
      L7_2 = #L0_2
      L7_2 = L7_2 + 1
      L8_2 = L6_2.worldid
      L0_2[L7_2] = L8_2
    end
  end
  L2_2 = #L0_2
  if L2_2 == 0 then
    L2_2 = ShowGameTips
    L3_2 = "\232\175\183\229\133\136\233\128\137\230\139\169\232\166\129\230\144\172\232\191\144\231\154\132\229\156\176\229\155\190"
    L4_2 = 3
    L2_2(L3_2, L4_2)
    return
  end
  L2_2 = ArchiveCarry_DoCarryBefore
  L3_2 = #L0_2
  L2_2(L3_2)
  L2_2 = threadpool
  L3_2 = L2_2
  L2_2 = L2_2.wait
  L4_2 = 0.2
  L2_2(L3_2, L4_2)
  L2_2 = ArchiveCarry_OneKeyDoCarry
  L3_2 = L0_2
  L2_2(L3_2)
end

ArchiveCarry_OneKeyOnClick = L56_1

function L56_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L1_2 = {}
  L2_2 = math
  L2_2 = L2_2.random
  L3_2 = 1
  L4_2 = 1000
  L2_2 = L2_2(L3_2, L4_2)
  L3_2 = nil
  L4_2 = nil
  L5_2 = #A0_2
  L6_2 = ipairs
  L7_2 = A0_2
  L6_2, L7_2, L8_2 = L6_2(L7_2)
  for L9_2, L10_2 in L6_2, L7_2, L8_2 do
    L11_2 = "TT"
    L12_2 = L2_2
    L3_2 = L11_2 .. L12_2
    L11_2 = AccountManager
    L12_2 = L11_2
    L11_2 = L11_2.createWorldTools
    L13_2 = L10_2
    L14_2 = L3_2
    L11_2 = L11_2(L12_2, L13_2, L14_2)
    L4_2 = L11_2
    L1_2[L10_2] = L4_2
    L11_2 = ArchiveCarry_DataSet
    L12_2 = "code"
    L13_2 = L10_2
    L14_2 = L4_2
    L11_2(L12_2, L13_2, L14_2)
    L2_2 = L2_2 + 1
    L11_2 = ArchiveCarry_ViewSetProgress
    L12_2 = L9_2
    L13_2 = L5_2
    L11_2(L12_2, L13_2)
    L11_2 = threadpool
    L12_2 = L11_2
    L11_2 = L11_2.wait
    L13_2 = 0.8
    L11_2(L12_2, L13_2)
  end
  L6_2 = ArchiveCarry_DoCarryAfter
  L7_2 = L1_2
  L6_2(L7_2)
end

ArchiveCarry_OneKeyDoCarry = L56_1

function L56_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2, L11_2, L12_2, L13_2, L14_2
  L1_2 = 0
  L2_2 = 0
  L3_2 = {}
  L4_2 = GetArchiveData
  L4_2 = L4_2()
  L5_2 = getglobal
  L6_2 = "ArchiveBox"
  L5_2 = L5_2(L6_2)
  L6_2 = nil
  L7_2 = nil
  L8_2 = 1
  L9_2 = #L4_2
  L10_2 = 1
  for L11_2 = L8_2, L9_2, L10_2 do
    L13_2 = L5_2
    L12_2 = L5_2.cellAtIndex
    L14_2 = L11_2 - 1
    L12_2 = L12_2(L13_2, L14_2)
    L6_2 = L12_2
    if L6_2 then
      L13_2 = L6_2
      L12_2 = L6_2.GetClientUserDataLL
      L14_2 = 0
      L12_2 = L12_2(L13_2, L14_2)
      L7_2 = L12_2
      if L7_2 then
        L12_2 = A0_2[L7_2]
        if L12_2 then
          L12_2 = ArchiveCarry_ViewSetResultText
          L13_2 = L6_2
          L14_2 = A0_2[L7_2]
          L12_2(L13_2, L14_2)
        end
      end
    end
  end
  L8_2 = pairs
  L9_2 = A0_2
  L8_2, L9_2, L10_2 = L8_2(L9_2)
  for L11_2, L12_2 in L8_2, L9_2, L10_2 do
    if L12_2 == 0 then
      L2_2 = L2_2 + 1
    else
      L13_2 = #L3_2
      L13_2 = L13_2 + 1
      L3_2[L13_2] = L11_2
      L1_2 = L1_2 + 1
    end
  end
  if L1_2 == 0 then
    L8_2 = MessageBox
    L9_2 = 4
    L10_2 = L2_2
    L11_2 = "\229\188\160\229\133\168\233\131\168\230\144\172\232\191\144\230\136\144\229\138\159\239\188\129"
    L10_2 = L10_2 .. L11_2
    
    function L11_2()
      local L0_3, L1_3
    end
    
    L8_2(L9_2, L10_2, L11_2)
  else
    L8_2 = MessageBox
    L9_2 = 5
    L10_2 = L2_2
    L11_2 = "\229\188\160\230\144\172\232\191\144\230\136\144\229\138\159\239\188\140"
    L12_2 = L1_2
    L13_2 = "\229\188\160\230\144\172\232\191\144\229\164\177\232\180\165\r\n\230\152\175\229\144\166\229\176\157\232\175\149\230\144\172\232\191\144\229\164\177\232\180\165\229\156\176\229\155\190\239\188\159"
    L10_2 = L10_2 .. L11_2 .. L12_2 .. L13_2
    
    function L11_2(A0_3)
      local L1_3, L2_3
      if A0_3 == "left" then
        L1_3 = ArchiveCarry_OneKeyDoCarry
        L2_3 = failList
        L1_3(L2_3)
      else
      end
    end
    
    L8_2(L9_2, L10_2, L11_2)
  end
end

ArchiveCarry_DoCarryAfter = L56_1

function L56_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  L0_2 = {}
  L1_2 = GetArchiveData
  L1_2 = L1_2()
  L2_2 = 1
  L3_2 = #L1_2
  L4_2 = 1
  for L5_2 = L2_2, L3_2, L4_2 do
    L6_2 = L1_2[L5_2]
    L6_2 = L6_2.info
    L7_2 = ArchiveCarry_DataGet
    L8_2 = "check"
    L9_2 = L6_2.worldid
    L7_2 = L7_2(L8_2, L9_2)
    if L7_2 then
      L7_2 = #L0_2
      L7_2 = L7_2 + 1
      L8_2 = {}
      L9_2 = L6_2.worldid
      L8_2.owid = L9_2
      L9_2 = L6_2.fromowid
      L8_2.fromwid = L9_2
      L9_2 = L6_2.openpushtype
      L8_2.openpushtype = L9_2
      L0_2[L7_2] = L8_2
    end
  end
  L2_2 = #L0_2
  if L2_2 == 0 then
    L2_2 = ShowGameTips
    L3_2 = "\232\175\183\229\133\136\233\128\137\230\139\169\232\166\129\230\144\172\232\191\144\231\154\132\229\156\176\229\155\190"
    L4_2 = 3
    L2_2(L3_2, L4_2)
    return
  end
  L2_2 = ipairs
  L3_2 = L0_2
  L2_2, L3_2, L4_2 = L2_2(L3_2)
  for L5_2, L6_2 in L2_2, L3_2, L4_2 do
    L7_2 = ArchiveWorldDesc
    if L7_2 ~= nil then
      L7_2 = ArchiveWorldDesc
      L7_2 = L7_2.worldid
      L8_2 = L6_2.owid
      if L7_2 == L8_2 then
        L7_2 = IsMapDetailInfoShown
        L7_2 = L7_2()
        if L7_2 then
          L7_2 = HideMapDetailInfo
          L7_2()
        end
      end
    end
    L7_2 = L6_2.openpushtype
    if L7_2 == 4 then
      L7_2 = AccountManager
      L8_2 = L7_2
      L7_2 = L7_2.pauseDownloadWorld
      L9_2 = L6_2.owid
      L7_2(L8_2, L9_2)
    end
    L7_2 = AccountManager
    L8_2 = L7_2
    L7_2 = L7_2.requestDeleteWorld
    L9_2 = L6_2.owid
    L7_2(L8_2, L9_2)
    L7_2 = RemoveRecordMapList
    L8_2 = L6_2.fromwid
    L7_2(L8_2)
  end
  L2_2 = SetDefaultArchiveBtn
  L2_2()
  L2_2 = UpdateLobbyFrameArchiveFrameRecordList
  L2_2()
  L2_2 = ShowGameTips
  L3_2 = "\229\136\160\233\153\164\230\136\144\229\138\159"
  L4_2 = 3
  L2_2(L3_2, L4_2)
  L2_2 = pairs
  L3_2 = archiveItemList
  L2_2, L3_2, L4_2 = L2_2(L3_2)
  for L5_2, L6_2 in L2_2, L3_2, L4_2 do
    L7_2 = ArchiveCarry_DataSet
    L8_2 = "code"
    L9_2 = L5_2
    L10_2 = nil
    L7_2(L8_2, L9_2, L10_2)
    L7_2 = ArchiveCarry_DataSet
    L8_2 = "check"
    L9_2 = L5_2
    L10_2 = false
    L7_2(L8_2, L9_2, L10_2)
  end
end

ArchiveCarry_OneKeyDelMap = L56_1

function L56_1()
  local L0_2, L1_2
  L0_2 = GetArchiveData
  L0_2 = L0_2()
  gAchiveDataList = L0_2
end

NewArchiveRefreshLobbyData = L56_1
L56_1 = {}
L57_1 = "nCurIndex"
L58_1 = 0
L56_1[L57_1] = L58_1
L57_1 = "nSumCount"
L58_1 = 0
L56_1[L57_1] = L58_1

function L57_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  if A0_2 then
    L1_2 = getglobal
    L2_2 = "GongNengFrameUILibCheckFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
  else
    L1_2 = getglobal
    L2_2 = "GongNengFrameUILibCheckFrame"
    L1_2 = L1_2(L2_2)
    L2_2 = L1_2
    L1_2 = L1_2.Hide
    L1_2(L2_2)
    L1_2 = GetClientInfo
    L1_2 = L1_2()
    L2_2 = L1_2
    L1_2 = L1_2.GetAppId
    L1_2 = L1_2(L2_2)
    L2_2 = ClientCurGame
    if L2_2 then
      L2_2 = ClientCurGame
      L3_2 = L2_2
      L2_2 = L2_2.isInGame
      L2_2 = L2_2(L3_2)
      if L2_2 then
        if L1_2 ~= 1101 then
          L2_2 = apiid
          if L2_2 ~= 1102 then
            goto lbl_67
          end
        end
        L2_2 = UIProjectLibMgr
        if L2_2 then
          L2_2 = UIProjectLibMgr
          L3_2 = L2_2
          L2_2 = L2_2.GetProjectCount
          L4_2 = UILIBTYPE_MAP
          L2_2 = L2_2(L3_2, L4_2)
          if L2_2 <= 0 then
            L3_2 = getglobal
            L4_2 = "GongNengFrameUILibCheckFrame"
            L3_2 = L3_2(L4_2)
            L4_2 = L3_2
            L3_2 = L3_2.Hide
            L3_2(L4_2)
            return
          else
            L3_2 = UILibCheckFrame
            L3_2.nSumCount = L2_2
            L3_2 = UILibCheckFrame
            L3_2.nCurIndex = 0
            L3_2 = getglobal
            L4_2 = "GongNengFrameUILibCheckFrame"
            L3_2 = L3_2(L4_2)
            L4_2 = L3_2
            L3_2 = L3_2.Show
            L3_2(L4_2)
            L3_2 = getglobal
            L4_2 = "GongNengFrameUILibCheckFrameText"
            L3_2 = L3_2(L4_2)
            L4_2 = L3_2
            L3_2 = L3_2.SetText
            L5_2 = UILibCheckFrame
            L5_2 = L5_2.nCurIndex
            L6_2 = "/"
            L7_2 = UILibCheckFrame
            L7_2 = L7_2.nSumCount
            L5_2 = L5_2 .. L6_2 .. L7_2
            L3_2(L4_2, L5_2)
          end
        end
      end
    end
  end
  ::lbl_67::
end

ShowUILibCheckFrame = L57_1

function L57_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2
  if A0_2 == 1 then
    L1_2 = UILibCheckFrame
    L1_2 = L1_2.nCurIndex
    if L1_2 <= 1 then
      L1_2 = UILibCheckFrame
      L1_2.nCurIndex = 0
      L1_2 = UILibCheckFrameOpenUI
      L2_2 = false
      L1_2(L2_2)
    else
      L1_2 = UILibCheckFrame
      L2_2 = UILibCheckFrame
      L2_2 = L2_2.nCurIndex
      L2_2 = L2_2 - 1
      L1_2.nCurIndex = L2_2
      L1_2 = UILibCheckFrameOpenUI
      L2_2 = true
      L3_2 = UILibCheckFrame
      L3_2 = L3_2.nCurIndex
      L1_2(L2_2, L3_2)
    end
  else
    L1_2 = UILibCheckFrame
    L1_2 = L1_2.nCurIndex
    L2_2 = UILibCheckFrame
    L2_2 = L2_2.nSumCount
    if L1_2 == L2_2 then
      L1_2 = UILibCheckFrameOpenUI
      L2_2 = false
      L1_2(L2_2)
      L1_2 = UILibCheckFrame
      L1_2.nCurIndex = 0
    else
      L1_2 = UILibCheckFrame
      L2_2 = UILibCheckFrame
      L2_2 = L2_2.nCurIndex
      L2_2 = L2_2 + 1
      L1_2.nCurIndex = L2_2
      L1_2 = UILibCheckFrameOpenUI
      L2_2 = true
      L3_2 = UILibCheckFrame
      L3_2 = L3_2.nCurIndex
      L1_2(L2_2, L3_2)
    end
  end
  L1_2 = getglobal
  L2_2 = "GongNengFrameUILibCheckFrameText"
  L1_2 = L1_2(L2_2)
  L2_2 = L1_2
  L1_2 = L1_2.SetText
  L3_2 = UILibCheckFrame
  L3_2 = L3_2.nCurIndex
  L4_2 = "/"
  L5_2 = UILibCheckFrame
  L5_2 = L5_2.nSumCount
  L3_2 = L3_2 .. L4_2 .. L5_2
  L1_2(L2_2, L3_2)
end

UILibCheckFramePageTureBtnOnClick = L57_1

function L57_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2
  if A0_2 then
    L2_2 = UIEditorDef
    L3_2 = L2_2
    L2_2 = L2_2.checkUI
    L4_2 = A1_2
    L2_2(L3_2, L4_2)
  else
    L2_2 = UIEditorDef
    L3_2 = L2_2
    L2_2 = L2_2.checkUI
    L4_2 = 0
    L2_2(L3_2, L4_2)
  end
end

UILibCheckFrameOpenUI = L57_1

function L57_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2
  L1_2 = JSON
  L2_2 = L1_2
  L1_2 = L1_2.decode
  L3_2 = A0_2
  L1_2 = L1_2(L2_2, L3_2)
  L2_2 = FesivialActivity
  L3_2 = L2_2
  L2_2 = L2_2.LoadTianGouData
  L4_2 = L1_2
  L2_2(L3_2, L4_2)
end

WorldMgr_OnLoadData = L57_1

function L57_1()
  local L0_2, L1_2, L2_2, L3_2
  L0_2 = {}
  L1_2 = FesivialActivity
  L2_2 = L1_2
  L1_2 = L1_2.GetTiangouData
  L1_2 = L1_2(L2_2)
  L0_2.tiangouData = L1_2
  L1_2 = JSON
  L2_2 = L1_2
  L1_2 = L1_2.encode
  L3_2 = L0_2
  return L1_2(L2_2, L3_2)
end

WorldMgr_OnSaveData = L57_1

function L57_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = "GongNengFrameMiniBaseDrainageBtn"
  L1_2 = getglobal
  L2_2 = L0_2
  L1_2 = L1_2(L2_2)
  if not L1_2 then
    return
  end
  L2_2 = MiniBaseManager
  L3_2 = L2_2
  L2_2 = L2_2.isMiniBaseGame
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L3_2 = L1_2
    L2_2 = L1_2.Hide
    L2_2(L3_2)
    return
  end
  L2_2 = GetActivityRoomMiniBaseDrainageBtSwitch
  L3_2 = "game"
  L2_2 = L2_2(L3_2)
  if L2_2 then
    L4_2 = L1_2
    L3_2 = L1_2.Show
    L3_2(L4_2)
    L3_2 = standReportEvent
    L4_2 = "1003"
    L5_2 = MINI_GAMEOPEN_GAME_1
    L6_2 = "SkinReward"
    L7_2 = "view"
    L3_2(L4_2, L5_2, L6_2, L7_2)
    L3_2 = getglobal
    L4_2 = "GongNengFrameStartRecordBtn"
    L3_2 = L3_2(L4_2)
    L4_2 = L3_2
    L3_2 = L3_2.IsShown
    L3_2 = L3_2(L4_2)
    if L3_2 then
      L4_2 = L1_2
      L3_2 = L1_2.SetPoint
      L5_2 = "left"
      L6_2 = "GongNengFrameStartRecordBtn"
      L7_2 = "right"
      L8_2 = 15
      L9_2 = 0
      L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
    else
      L4_2 = L1_2
      L3_2 = L1_2.SetPoint
      L5_2 = "center"
      L6_2 = "GongNengFrameStartRecordBtn"
      L7_2 = "center"
      L8_2 = 0
      L9_2 = 0
      L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
    end
  else
    L4_2 = L1_2
    L3_2 = L1_2.Hide
    L3_2(L4_2)
  end
  L3_2 = getglobal
  L4_2 = L0_2
  L5_2 = "Icon"
  L4_2 = L4_2 .. L5_2
  L3_2 = L3_2(L4_2)
  L4_2 = GetActivityRoomMiniBaseDrainageBtIcon
  L4_2 = L4_2()
  if L3_2 and L4_2 then
    L6_2 = L3_2
    L5_2 = L3_2.SetTexUV
    L7_2 = L4_2
    L5_2(L6_2, L7_2)
  end
end

RefreshLobbyMiniBaseDrainageBt = L57_1

function L57_1()
  local L0_2, L1_2
  L0_2 = DownArchiveType
  return L0_2
end

GetDownArchiveType = L57_1

function L57_1(A0_2)
  local L1_2
  DownArchiveType = A0_2
end

SetDownArchiveType = L57_1

function L57_1(A0_2)
  local L1_2
end

Report418Event = L57_1

function L57_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2
  L1_2 = ""
  L2_2 = ""
  L3_2 = ""
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getMultiPlayer
  L4_2 = L4_2(L5_2)
  if L4_2 == 0 then
    L2_2 = 1
  else
    L4_2 = IsArchiveMapCollaborationMode
    L4_2 = L4_2()
    if L4_2 then
      L2_2 = 3
    else
      L2_2 = 2
    end
  end
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.findWorldDesc
  L6_2 = A0_2
  L4_2 = L4_2(L5_2, L6_2)
  if L4_2 then
    L5_2 = L4_2.realowneruin
    if 1 < L5_2 then
      L5_2 = L4_2.owneruin
      L6_2 = L4_2.realowneruin
      if L5_2 ~= L6_2 then
        L1_2 = 2
    end
    else
      L5_2 = L4_2.worldid
      if L5_2 then
        L1_2 = 1
      end
    end
    L5_2 = L4_2.worldtype
    if L5_2 then
      L3_2 = L4_2.worldtype
    end
  end
  L5_2 = L1_2
  L6_2 = L2_2
  L7_2 = L3_2
  L5_2 = L5_2 .. L6_2 .. L7_2
  return L5_2
end

GetReport418Eventstandby1 = L57_1

function L57_1(A0_2, A1_2)
  local L2_2, L3_2, L4_2, L5_2
  L2_2 = print
  L3_2 = "GoToPageByPosId: "
  L4_2 = A0_2
  L5_2 = A1_2
  L2_2(L3_2, L4_2, L5_2)
  if A0_2 then
    L2_2 = ClientCurGame
    if L2_2 then
      L2_2 = ClientCurGame
      L3_2 = L2_2
      L2_2 = L2_2.isInGame
      L2_2 = L2_2(L3_2)
      if L2_2 then
        return
      end
    end
    L2_2 = SetEnterMainMenuBy
    L3_2 = ""
    L2_2(L3_2)
    L2_2 = GetInst
    L3_2 = "MiniUIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.HideAllUI
    L2_2(L3_2)
    L2_2 = GetInst
    L3_2 = "UIManager"
    L2_2 = L2_2(L3_2)
    L3_2 = L2_2
    L2_2 = L2_2.HideAll
    L2_2(L3_2)
    L2_2 = UIFrameMgr
    L3_2 = L2_2
    L2_2 = L2_2.hideAllFrame
    L2_2(L3_2)
    L2_2 = ShowMiniLobby
    L2_2()
    
    function L2_2()
      local L0_3, L1_3, L2_3, L3_3, L4_3, L5_3
      L0_3 = posId
      if L0_3 == "1" then
        L0_3 = JumpToLocalMap
        L0_3()
      else
        L0_3 = posId
        if L0_3 == "2" then
          L0_3 = newlobby_LobbyFrameCreateNewWorldBtn_OnClick
          L0_3()
          L0_3 = CreateWorldTabBtnTemplate_OnClick
          L1_3 = 2
          L0_3(L1_3)
        else
          L0_3 = posId
          if L0_3 ~= "3_1" then
            L0_3 = posId
            if L0_3 ~= "3_2" then
              L0_3 = posId
              if L0_3 ~= "3_3" then
                L0_3 = posId
                if L0_3 ~= "3_4" then
                  L0_3 = posId
                  if L0_3 ~= "3_5" then
                    L0_3 = posId
                    if L0_3 ~= "3_6" then
                      goto lbl_48
                    end
                  end
                end
              end
            end
          end
          L0_3 = {}
          L0_3["3_1"] = 7
          L0_3["3_2"] = 1
          L0_3["3_3"] = 4
          L0_3["3_4"] = 10
          L0_3["3_5"] = 8
          L0_3["3_6"] = 11
          L1_3 = JumpToMiniWorks
          L1_3()
          L1_3 = MiniworksGotoLabel
          L2_3 = posId
          L2_3 = L0_3[L2_3]
          L1_3(L2_3)
          goto lbl_130
          ::lbl_48::
          L0_3 = posId
          if L0_3 == "4" then
            L0_3 = JumpToMiniWorks
            L0_3()
            L0_3 = getOfficialRankTemplateList
            L0_3()
          else
            L0_3 = posId
            if L0_3 == "6" then
              L0_3 = id
              if L0_3 then
                L0_3 = tonumber
                L1_3 = id
                L0_3 = L0_3(L1_3)
                if not L0_3 then
                  L1_3 = ShowGameTips
                  L2_3 = "please check the theme id: "
                  L3_3 = id
                  L2_3 = L2_3 .. L3_3
                  L1_3(L2_3)
                  return
                end
                L1_3 = MiniLobbyFrameCenterMiniWorksResourceShopBt_OnClick
                L1_3()
                L1_3 = GetInst
                L2_3 = "UIManager"
                L1_3 = L1_3(L2_3)
                L2_3 = L1_3
                L1_3 = L1_3.GetCtrl
                L3_3 = "ResourceShop"
                L1_3 = L1_3(L2_3, L3_3)
                L2_3 = L1_3
                L1_3 = L1_3.TabBtnClicked
                L3_3 = 4
                L1_3(L2_3, L3_3)
                L1_3 = GetInst
                L2_3 = "UIManager"
                L1_3 = L1_3(L2_3)
                L2_3 = L1_3
                L1_3 = L1_3.GetCtrl
                L3_3 = "ResourceShopTopic"
                L1_3 = L1_3(L2_3, L3_3)
                if L1_3 then
                  L3_3 = L1_3
                  L2_3 = L1_3.GetIndexByThemeID
                  L4_3 = L0_3
                  L2_3 = L2_3(L3_3, L4_3)
                  if 0 < L2_3 then
                    L4_3 = L1_3
                    L3_3 = L1_3.ShowTopicByThemeID
                    L5_3 = L0_3
                    L3_3(L4_3, L5_3)
                  else
                    L3_3 = ShowGameTips
                    L4_3 = "Failed to open theme, please check the theme id: "
                    L5_3 = id
                    L4_3 = L4_3 .. L5_3
                    L3_3(L4_3)
                  end
                end
            end
            else
              L0_3 = posId
              if L0_3 == "7" then
                L0_3 = GetInst
                L1_3 = "MiniUIManager"
                L0_3 = L0_3(L1_3)
                L1_3 = L0_3
                L0_3 = L0_3.AddPackage
                L2_3 = {}
                L3_3 = "miniui/miniworld/common_comp"
                L4_3 = "miniui/miniworld/c_miniwork"
                L5_3 = "miniui/miniworld/common"
                L2_3[1] = L3_3
                L2_3[2] = L4_3
                L2_3[3] = L5_3
                L0_3(L1_3, L2_3)
                L0_3 = GetInst
                L1_3 = "MiniUIManager"
                L0_3 = L0_3(L1_3)
                L1_3 = L0_3
                L0_3 = L0_3.OpenUI
                L2_3 = "MapUploadDetails"
                L3_3 = "miniui/miniworld/newMapUpload"
                L4_3 = "MapUploadDetailsAutoGen"
                L5_3 = {}
                L5_3.filterType = "NOT_UPLOAD"
                L0_3(L1_3, L2_3, L3_3, L4_3, L5_3)
              end
            end
          end
        end
      end
      ::lbl_130::
    end
    
    L3_2 = threadpool
    L3_2 = L3_2.running
    if L3_2 then
      L3_2 = L2_2
      L3_2()
    else
      L3_2 = threadpool
      L4_2 = L3_2
      L3_2 = L3_2.work
      L5_2 = L2_2
      L3_2(L4_2, L5_2)
    end
  end
end

GoToPageByPosId = L57_1

function L57_1()
  local L0_2, L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2
  L0_2 = GameEventQue
  L1_2 = L0_2
  L0_2 = L0_2.getCurEvent
  L0_2 = L0_2(L1_2)
  L1_2 = L0_2.body
  L1_2 = L1_2.maploadedresult
  L1_2 = L1_2.result
  L2_2 = L0_2.body
  L2_2 = L2_2.maploadedresult
  L2_2 = L2_2.fromowid
  L3_2 = print
  L4_2 = "kekeke GE_MAP_LOADED_RESULT"
  L5_2 = L1_2
  L6_2 = L2_2
  L3_2(L4_2, L5_2, L6_2)
  L3_2 = CheckRecordedFromWidByUin
  L4_2 = AccountManager
  L5_2 = L4_2
  L4_2 = L4_2.getUin
  L4_2, L5_2, L6_2, L7_2, L8_2, L9_2 = L4_2(L5_2)
  L3_2, L4_2 = L3_2(L4_2, L5_2, L6_2, L7_2, L8_2, L9_2)
  if L1_2 == 1 and L2_2 then
    L5_2 = tonumber
    L6_2 = L2_2
    L5_2 = L5_2(L6_2)
    if 1 < L5_2 then
      L5_2 = tostring
      L6_2 = EncodeFromWid
      L7_2 = L2_2
      L6_2, L7_2, L8_2, L9_2 = L6_2(L7_2)
      L5_2 = L5_2(L6_2, L7_2, L8_2, L9_2)
      if L5_2 ~= nil then
        L6_2 = type
        L7_2 = L4_2
        L6_2 = L6_2(L7_2)
        if L6_2 == "table" then
          L6_2 = table
          L6_2 = L6_2.insert
          L7_2 = L4_2.map_time
          L8_2 = L5_2
          L6_2(L7_2, L8_2)
          L6_2 = print
          L7_2 = "kekeke GE_MAP_LOADED_RESULT2:"
          L8_2 = L4_2.map_time
          L9_2 = L5_2
          L6_2(L7_2, L8_2, L9_2)
          L6_2 = print
          L7_2 = "kekeke GE_MAP_LOADED_RESULT3:"
          L8_2 = mapservice
          L8_2 = L8_2.mapFromWidList
          L6_2(L7_2, L8_2)
          L6_2 = SaveMapFromWidFile
          L6_2()
        end
      end
    end
  end
end

onMapLoadedResult = L57_1

function L57_1()
  local L0_2, L1_2, L2_2
  L0_2 = ShowGameTipsWithoutFilter
  L1_2 = GetS
  L2_2 = 34625
  L1_2 = L1_2(L2_2)
  L2_2 = 3
  L0_2(L1_2, L2_2)
end

ArchDataSaved = L57_1

function L57_1(A0_2)
  local L1_2, L2_2, L3_2, L4_2, L5_2, L6_2, L7_2, L8_2, L9_2, L10_2
  if A0_2 == nil then
    L1_2 = false
    return L1_2
  end
  L1_2 = 3600
  L2_2 = os
  L2_2 = L2_2.time
  L2_2 = L2_2()
  L3_2 = WorldBackupMgr
  L4_2 = L3_2
  L3_2 = L3_2.loadWorldBackupInfos
  L5_2 = A0_2
  L3_2(L4_2, L5_2)
  L3_2 = 0
  L4_2 = 1
  L5_2 = WorldBackupMgr
  L6_2 = L5_2
  L5_2 = L5_2.getWorldBackupInfoNum
  L5_2 = L5_2(L6_2)
  L6_2 = 1
  for L7_2 = L4_2, L5_2, L6_2 do
    L8_2 = WorldBackupMgr
    L9_2 = L8_2
    L8_2 = L8_2.getWorldBackupInfo
    L10_2 = L7_2 - 1
    L8_2 = L8_2(L9_2, L10_2)
    L9_2 = L8_2.isOnlineBackup
    if not L9_2 then
      L9_2 = L8_2.isCloudServerBackup
      if not L9_2 then
        L9_2 = L8_2.time
        L10_2 = L2_2 - L9_2
        if L1_2 >= L10_2 then
          L10_2 = true
          return L10_2
        end
      end
    end
  end
  L4_2 = false
  return L4_2
end

HasTodayBackupInfo = L57_1

function L57_1(A0_2)
  local L1_2, L2_2, L3_2
  L1_2 = print
  L2_2 = "SetEnterMainMenuBy \232\174\190\231\189\174\230\186\144\229\133\165\229\143\163 enterance="
  L3_2 = A0_2
  L1_2(L2_2, L3_2)
  L1_2 = EnterMainMenuInfo
  L1_2.EnterMainMenuBy = A0_2
end

SetEnterMainMenuBy = L57_1

function L57_1()
  local L0_2, L1_2
  L0_2 = EnterMainMenuInfo
  L0_2 = L0_2.EnterMainMenuBy
  return L0_2
end

GetEnterMainMenuBy = L57_1
