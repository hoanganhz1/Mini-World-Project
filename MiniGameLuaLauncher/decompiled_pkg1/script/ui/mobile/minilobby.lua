local tostring = _G.tostring
local type = _G.type
CreateMapGuideStep = 0
local isOffNetworkHint = true
local isQQBlueVipBtnLongPressing = false
local is7k7kBlueVipBtnLongPressing = false
local net_work_power = 0
gNetworkFlag = false
local miniLobbyFrameTopActivity_Num = 0
local miniLobbyFrameTopActivity_OffsetX = 0
local NewGuideStep = g_OverseaCusEnum.NewGuideStep
GPCommodityID = {
  "minicoin_1",
  "minicoin_2",
  "minicoin_3",
  "minicoin_4",
  "minicoin_5",
  "minicoin_6",
  "minicoin_7",
  "minicoin_8",
  "minicoin_9",
  "minicoin_10",
  "minicoin_11",
  "minicoin_12",
  "minicoin_13",
  "minicoin_14",
  "minicoin_15",
  "",
  "minicoin_17",
  "",
  "",
  "minicoin_20",
  "minicoin_21",
  "minicoin_22",
  "minicoin_23"
}
GPVNCommodityID = {
  "minicoin1",
  "minicoin2",
  "minicoin3",
  "minicoin4",
  "minicoin5",
  "minicoin6",
  "minicoin7",
  "minicoin8",
  "minicoin9"
}
local ARDressBtnAnimations = ComplexAnimatorFactory:newScreenEdgeDrawerAnimator()
local getStatistics = {
  activityid,
  lang,
  uin_own
}
is_open_optimize = true
is_room_onshow = false
lobby_request_id = nil
total_cost_time = nil
local mLastFCM_Token, mReportFCMTokenMgr

local function _DebugGuideLog(...)
  DebugGuideLog("minilobbyExt", ...)
end

function GetGPCommodityID()
  if GetClientInfo():getApiId() == 20101 then
    return GPVNCommodityID
  else
    return GPCommodityID
  end
end

function MiniLobbyFrameARDressBtn_OnClick()
  ARDressBtnAnimations:start()
  if getglobal("MiniLobbyFrameARDressDiamondBtnRedTag"):IsShown() then
    getglobal("MiniLobbyFrameARDressDiamondBtnRedTag"):Hide()
    setkv("firstTimeToShowARDressBtn", true)
  end
  if ARDressBtnAnimations.m_bVisible then
    OpenARDressFrame()
  end
end

function OpenARDressFrame()
  if not if_open_ar_factory() then
    ShowGameTips(GetS(100264))
    return
  end
  GetInst("ShopDataManager"):InitSkinPartDefs()
  GetInst("ShopDataManager"):InitSkinSeatInfos()
  local shopCustomSkinLibParam = {tabType = 2}
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.customSkinLib, 0, shopCustomSkinLibParam)
  GetInst("UIManager"):Open("ShopARFactory")
  local ShopARFactoryCtrl = GetInst("UIManager"):GetCtrl("ShopARFactory")
  ShopARFactoryCtrl:DeepLink()
end

function MiniLobbyFrameTopMiniBean_OnClick()
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "MiniBeanTopUp", "click")
  JumpToBeanConvertFrame()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMiniBeanBtn")
end

function MiniLobbyFrameTopMiniCoin_OnClick()
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "MiniCoinTopUp", "click")
  JumpToMiniCoinRechargeFrame()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMiniCoinBtn")
end

function MiniLobbyFrameTopSetting_OnClick()
  local redPoint = getglobal("MiniLobbyFrameTopSettingRedTag")
  local bShown = redPoint and redPoint:IsShown()
  MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_TOP_1", "Setting", "click", bShown)
  JumpToSettingFrame()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbySettingBtn")
end

function MiniLobbyFrameTopMail_OnClick()
  local redPoint = getglobal("MiniLobbyFrameTopMailRedTag")
  local bShown = redPoint and redPoint:IsShown()
  MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_TOP_1", "Email", "click", bShown)
  JumpToMailFrame()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMailBtn")
  statisticsGameEventNew(1201, "", "", 1, "", "", tostring(get_game_lang()))
end

function MiniLobbyFrameTopActivity_OnClick(tabIdx)
  local patService = activity_home_patService:GetInst()
  if not patService:getMsgComplete() then
    return
  end
  local redPoint = getglobal("MiniLobbyFrameTopActivityRedTag")
  local bShown = redPoint and redPoint:IsShown()
  MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_TOP_1", "Activity", "click", bShown)
  if not tabIdx then
    ActivityMainCtrl.DefaultTabType = marketActivityMgr:GetDefaultShowInfo()
    MiniLog("set ActivityMainCtrl.DefaultTabType", ActivityMainCtrl.DefaultTabType)
  end
  JumpToActivityFrame(tabIdx)
  ActivityMainCtrl:RequestWelfareRewardData()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyActivityBtn")
end

local uplaodAppsFlyerEventName = {
  "MiniLobbyFrameTopMiniBean_OnClick",
  "MiniLobbyFrameTopMiniCoin_OnClick",
  "MiniLobbyFrameTopSetting_OnClick",
  "MiniLobbyFrameTopMail_OnClick",
  "MiniLobbyFrameTopActivity_OnClick",
  "MiniLobbyFrameTopGift_OnClick",
  "MiniLobbyFrameCenterLocalMap_OnClick",
  "MiniLobbyFrameCenterMultiplayer_OnClick",
  "MiniLobbyFrameCenterMiniWorks_OnClick",
  "MiniLobbyFrameCenterHomeChest_OnClick",
  "MiniLobbyFrameBottomShrink_OnClick2",
  "MiniLobbyFrameBottomShop_OnClick",
  "MiniLobbyFrameBottomMatch_OnClick",
  "MiniLobbyFrameBottomVideoLive_OnClick",
  "MiniLobbyFrameBottomFacebookThumbUp_OnClick",
  "MiniLobbyFramePlayerCenter_OnClick",
  "AtivityRoomFriensPoint_OnClick",
  "MiniLobbyFrameTopDropDown_OnClick",
  "MiniLobbyFrameBottomBuddy_OnClick"
}

function CheckEventNeedUploadAppsFlyer(funcName)
  for k, v in pairs(uplaodAppsFlyerEventName) do
    local bFound = string.find(funcName, v)
    if bFound then
      MiniLobbyUploadAnyEventToAppFlyer()
    end
  end
end

function MiniLobbyFrameTopGift_OnClick()
  JumpToGiftFrame()
  local redPoint = getglobal("MiniLobbyFrameTopGiftRedTag")
  local bShown = redPoint and redPoint:IsShown()
  MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_TOP_1", "Activity", "click", bShown)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyGiftPackBtn")
  setkv("shop_gift_redpoint_click", getServerNow())
end

function MiniLobbyWholeCreateTest_OnClick()
  local gifts = {}
  local rewards = "10000,10009,24803"
  local rewardInfo1s = string.split(rewards, "|")
  for i, rewardInfo1 in ipairs(rewardInfo1s) do
    local rewardId2s = string.split(rewardInfo1, ",")
    for i, rewardId in ipairs(rewardId2s) do
      table.insert(gifts, rewardId)
    end
  end
  MiniLog("gifts is", table2json(gifts))
  SetGameRewardFrameInfo("\229\165\150\229\138\177\229\188\185\231\170\151", gifts, "\231\137\169\229\147\129\229\188\185\231\170\151")
  SetGameRewardFrameInfo("\229\165\150\229\138\177\229\188\185\231\170\151", gifts, "\231\137\169\229\147\129\229\188\185\231\170\151")
end

function MiniLobbyFrameTopQQBlueVipBtn_OnClick()
  if GetClientInfo():isPC() then
    ShowVipQQFrame()
  elseif isQQBlueVipBtnLongPressing then
    isQQBlueVipBtnLongPressing = false
  else
    ShowVipQQFrame()
  end
end

function MiniLobbyFrameTopQQBlueVipBtn_OnMouseEnter()
  if GetClientInfo():isPC() then
    getglobal("VipQQBtnTipsPC"):Show()
  end
end

function MiniLobbyFrameTopQQBlueVipBtn_OnMouseLeave()
  if GetClientInfo():isPC() then
    getglobal("VipQQBtnTipsPC"):Hide()
  end
end

function MiniLobbyFrameQQBlueVipBtn_OnMouseDown()
  isQQBlueVipBtnLongPressing = false
end

function MiniLobbyFrameQQBlueVipBtn_MouseDownUpdate()
  if arg1 > 0.7 and not isQQBlueVipBtnLongPressing then
    isQQBlueVipBtnLongPressing = true
    getglobal("VipQQHelpTipsMobile"):Show()
  end
end

function ShowGuanBanFuliBtnAndRedFlags()
end

function MiniLobbyFrameTopGuanBanFuliBtn_OnClick()
  JumpToGuanBanFuliFrame()
end

function MiniLobbyFrameTopMiniPointBtn_OnClick()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.advert, 1)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyPointPackBtn")
  standReportEvent("9999", "MINI_HOMEPAGE_TOP_1", "MiniPoint", "click")
end

function MiniLobbyFrameTop7k7kBlueVipBtn_OnClick()
  if GetClientInfo():isPC() then
    ShowVip7k7kFrame()
  else
  end
end

function MiniLobbyFrameTop7k7kBlueVipBtn_OnMouseEnter()
  if GetClientInfo():isPC() then
    getglobal("Vip7k7kBtnTipsPC"):Show()
  end
end

function MiniLobbyFrameTop7k7kBlueVipBtn_OnMouseLeave()
  if GetClientInfo():isPC() then
    getglobal("Vip7k7kBtnTipsPC"):Hide()
  end
end

function MiniLobbyFrame7k7kBlueVipBtn_OnMouseDown()
  is7k7kBlueVipBtnLongPressing = false
end

function MiniLobbyFrame7k7kBlueVipBtn_MouseDownUpdate()
  if arg1 > 0.7 and not is7k7kBlueVipBtnLongPressing then
    is7k7kBlueVipBtnLongPressing = true
  end
end

WaitQQUserInfo = false
WaitQQLoginResult = 0
WaitQQVipRewardState = false

function MiniLobbyFrameTopShouqBtn_OnClick()
  if isShouQPlatform() then
    local redTag = getglobal("MiniLobbyFrameTopShouqBtnRedTag")
    if redTag:IsShown() then
      redTag:Hide()
    end
    JumpToShouQLink()
  elseif isIOSShouQ() then
    local centerTextObj = getglobal("MessageBoxFrame2Desc")
    centerTextObj:setCenterLine(true)
    MessageBoxFrame2:Open(4, GetS(35213), GetS(35225), function(btn)
      if btn == "right" then
        BindingQQBtn_OnClick()
      end
      centerTextObj:setCenterLine(false)
    end)
  end
end

function MiniLobbyFrameTopQQVipBtn_OnClick()
  getglobal("MiniLobbyFrameTopQQVipBtnRedTag"):Hide()
  JumpToQQVIPFrame()
end

function MiniLobbyFrameTop4399LoginBtn_OnClick()
  JumpTo4399LoginFrame()
end

function MiniLobbyFrameTopQQZoneExternalLink_HandleRedTagFlag(bFlag)
  local filename = "QQZoneExternalLinkSaveRedTagFlag"
  local uin = AccountManager:getUin()
  local timestamp = AccountManager:getSvrTime() or os.time()
  local day = math.floor(timestamp / 86400)
  Log("MiniLobbyFrameTopQQZoneExternalLink_HandleRedTagFlag:")
  if uin and day then
    filename = filename .. uin
    Log("filename = " .. filename)
    Log("day = " .. day)
    Log("uin = " .. uin)
    if bFlag then
      Log("Save:")
      container:save_to_file(filename, day)
      getglobal("MiniLobbyFrameTopQQZoneExternalLinkBtnRedTag"):Hide()
    else
      Log("Get:")
      local day_FromFile = container:load_from_file(filename)
      if day_FromFile then
        Log("day_FromFile = " .. day_FromFile)
        if day_FromFile == day then
          getglobal("MiniLobbyFrameTopQQZoneExternalLinkBtnRedTag"):Hide()
        else
          getglobal("MiniLobbyFrameTopQQZoneExternalLinkBtnRedTag"):Show()
        end
      else
        getglobal("MiniLobbyFrameTopQQZoneExternalLinkBtnRedTag"):Show()
      end
    end
  end
end

function MiniLobbyFrameTopQQZoneExternalLink_IsShowRedTag()
  Log("MiniLobbyFrameTopQQZoneExternalLink_IsShowRedTag:")
end

function MiniLobbyFrameTopQQZoneExternalLink_OnClick()
  SdkManager:BrowserShowWebpage(ns_version.qq_hall_btn.url)
  MiniLobbyFrameTopQQZoneExternalLink_HandleRedTagFlag(true)
end

function MiniLobbyFrameTopYYBForumBtn_OnClick()
  JumpToYYBForumLink()
end

function MiniLobbyFrameTopQQBuLuoBtn_OnClick()
  JumpToQQBuLuo()
end

function MiniLobbyFrameTopOppoForumBtn_OnClick()
  SdkManager:sdkForum()
end

function MiniLobbyFrameTopVivoForumBtn_OnClick()
  SdkManager:sdkForum()
end

function UpdateChannelRewardBtn()
  NewUpdateChannelRewardBtn()
end

function MiniLobbyFrameTopChannelRewardBtn_OnClick()
  statisticsGameEvent(51001)
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "Privilege", "click")
  JumpToChannelReward()
  statisticsGameEvent(51003)
end

function MiniLobbyFrameCenterLocalMap_OnClick()
  DebugGuideLog("\231\130\185\229\135\187\228\186\134\229\173\152\230\161\163\228\184\173\229\191\131")
  Log999("call MiniLobbyFrameCenterLocalMap_OnClick")
  if getglobal("MiniLobbyFrameCenterLocalMapFinger"):IsShown() then
    standReportEvent("40", "NEWPLAYER_FILEPAGE_GUIDE", "StartGame", "click")
  end
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "StartGame", "click")
  ReportEventToAppsFlyer("9999", "MINI_HOMEPAGE_MAINFUNCTION_1", "StartGame", "click")
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.Lobby
    })
  end
  JumpToLocalMap()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyLocalMapBtn")
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("lobbyMapArchiveListCtrl", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CloseBtnClicked()
      end
    }, true, true)
  end
end

function MiniLobbyFrameCenterLocalMap_OnMouseDown()
  getglobal("MiniLobbyFrameCenterLocalMapPic"):SetSize(465, 510)
  getglobal("MiniLobbyFrameCenterLocalMapView"):SetSize(462, 510)
end

function MiniLobbyFrameCenterLocalMap_OnMouseUp()
  getglobal("MiniLobbyFrameCenterLocalMapPic"):SetSize(465, 517)
  getglobal("MiniLobbyFrameCenterLocalMapView"):SetSize(462, 517)
end

function MiniLobbyFrameCenterMultiplayer_OnClick()
  MiniLobbyFrameCenterOpeningMultiplayer = true
  threadpool:delay(2, function()
    MiniLobbyFrameCenterOpeningMultiplayer = false
  end)
  total_cost_time = socket:gettime()
  is_room_onshow = false
  local request_id = gen_gid()
  TechRecordUtils.RecordReq("10", ETechRecordType.Multi_Lobby_Enter, nil, {request_id = request_id})
  local request_id_2 = gen_gid()
  SetMultiLobbyDisplayRequestId(request_id_2)
  TechRecordUtils.RecordReq("10", ETechRecordType.Multi_Lobby_Display, nil, {request_id = request_id_2})
  if not ActivityManager:CanOpeateUI() then
    return
  end
  ReportTraceidMgr:setTraceid("lobby")
  StatisticsTools:reportFirebaseAnalytic("homepage_click", nil)
  MiniLog("MiniLobbyFrameCenterMultiplayer_OnClick2")
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "MutiplayerLobby", "click")
  ReportEventToAppsFlyer("9999", "MINI_HOMEPAGE_MAINFUNCTION_1", "MutiplayerLobby", "click")
  if not isEnableNewMiniLobby() and CheckIsNoviceGuide(NewGuideStep.CLICKMULTIPLAYER) then
    NewGuideAddStep()
  end
  if GetInst("MiniUIGuideMgr"):IsNeedLocalCacheMaps() then
    print("Harkey ReqLocalCacheMaps")
    GetInst("MiniUIGuideMgr"):ReqLocalCacheMaps()
  end
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.Lobby
    })
  end
  JumpToMultiplayer()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMultiplayerBtn")
  if GetInst("ExternalRecommendMgr") then
    GetInst("ExternalRecommendMgr"):ClearJumpRoomFrameInfo()
  end
  if getglobal("MiniLobbyFrameNewGuide") then
    getglobal("MiniLobbyFrameNewGuide"):Hide()
  end
  StatisticsTools:reportFirebaseAnalytic("homepage_click_success", nil)
  TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_Enter, ETechRecordCode.OK, nil, nil, {request_id = request_id})
end

t_client_info = {}
local IsStartCollcectionOverseasNetWorkInfo = false

function OverseasNetworkInformationCollection(ip, delay)
  Log("Collect Overseas Network Information")
  local roomip = ""
  local mapip = ""
  local friendip = ""
  local accountip = ""
  ClientDnsMgr:getInstance():getResolveDnsInfo("openroom.miniworldgame.com")
  ClientDnsMgr:getInstance():getResolveDnsInfo("shequ.miniworldgame.com")
  ClientDnsMgr:getInstance():getResolveDnsInfo("friend.miniworldgame.com")
  ClientDnsMgr:getInstance():getResolveDnsInfo("acchm.miniworldgame.com")
  local room_ping = ReceiveRoomPakcageTime - SendPackageTime
  if room_ping < 0 then
    room_ping = 0
  end
  local friend_ping = ReceiveFriendPakcageTime - SendPackageTime
  if friend_ping < 0 then
    friend_ping = 0
  end
  t_client_info = {
    local_ip = ip,
    ip_list = {
      openroom = {ip = roomip, ping = room_ping},
      map = {ip = mapip, ping = 666},
      friend = {ip = friendip, ping = friend_ping},
      acchm = {ip = accountip, ping = delay}
    }
  }
  t_client_info.Operator_NetworkType = gFunc_getOperatorAndNetworkType()
  if Android:IsBlockArt() then
    t_client_info.area = get_game_country()
    t_client_info.system = "android"
  elseif GetClientInfo():GetAppId() == 345 or GetClientInfo():GetAppId() == 346 then
    t_client_info.area = get_game_country()
    t_client_info.system = "ios"
  else
    if GetClientInfo().getCountryFromIpAddress == nil then
      t_client_info.area = ""
    else
      t_client_info.area = GetClientInfo():getCountryFromIpAddress(t_client_info.local_ip)
    end
    t_client_info.system = "windows"
  end
  IsStartCollcectionOverseasNetWorkInfo = true
  if AccountManager.on_network_status_calllback then
    AccountManager:on_network_status_calllback(client_info)
  else
    print("AccountManager.on_network_status_calllback failed", 3)
  end
end

t_traceRoute = {}
local traceRouteRoomIsEnd = false
local traceRouteMapIsEnd = false
local traceRouteFriendIsEnd = false
local traceRouteAccountIsEnd = false

function OnTraceRouteInfoResult(index, info)
  if index == 0 then
    t_traceRoute.room = loadstring("return " .. info)()
    traceRouteRoomIsEnd = true
  elseif index == 1 then
    t_traceRoute.map = loadstring("return " .. info)()
    traceRouteMapIsEnd = true
  elseif index == 2 then
    t_traceRoute.friend = loadstring("return " .. info)()
    traceRouteFriendIsEnd = true
  elseif index == 3 then
    t_traceRoute.account = loadstring("return " .. info)()
    traceRouteAccountIsEnd = true
  end
end

local traceRouteIsEnd = false

function TraceRouteInfoStart()
  traceRouteIsEnd = false
  if IsStartCollcectionOverseasNetWorkInfo then
    if GetGetTraceRouteManager().StartTraceRouteInfo then
      local t_traceRoomInfo = {}
      threadpool:work(function()
        GetGetTraceRouteManager():StartTraceRouteInfo(t_client_info.ip_list.openroom.ip, t_client_info.ip_list.map.ip, t_client_info.ip_list.friend.ip, t_client_info.ip_list.acchm.ip)
        for i = 0, 72 do
          if traceRouteRoomIsEnd == true and traceRouteMapIsEnd == true and traceRouteFriendIsEnd == true and traceRouteAccountIsEnd == true then
            if GetGetTraceRouteManager().EndTraceRoute then
              GetGetTraceRouteManager():EndTraceRoute()
            end
            traceRouteIsEnd = true
            break
          else
            threadpool:wait(5)
          end
        end
        traceRouteRoomIsEnd = false
        traceRouteMapIsEnd = false
        traceRouteFriendIsEnd = false
        traceRouteAccountIsEnd = false
        print("----EndTraceRoute----")
      end)
    else
      print("GetGetTraceRouteManager().StartTraceRouteInfo is nil")
    end
  else
    print("---Insufficient collection condition---")
  end
end

function QueryTraceRouteResult()
  if traceRouteIsEnd and t_traceRoute and next(t_traceRoute) ~= nil then
    return t_traceRoute
  else
    return {}
  end
end

function RequestLoginRoomServer()
  local frame = getglobal("MultiplayerLobbyFrame")
  local roomframe = getglobal("RoomFrame")
  if GetClientInfo():isMobile() and CheckHasCrackTools() then
    return
  end
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  local checker_uin = AccountManager:getUin()
  if IsUserOuterChecker(checker_uin) and not DeveloperAdCheckerUser(checker_uin) then
    ShowGameTips(GetS(100300), 3)
    return
  end
  RoomFrameRequestLoginRoomServer()
end

function MiniLobbyFrameCenterMultiplayer_OnMouseDown()
  getglobal("MiniLobbyFrameCenterMultiplayerPic"):SetSize(356, 510)
  getglobal("MiniLobbyFrameCenterMultiplayerView"):SetSize(352, 493)
end

function MiniLobbyFrameCenterMultiplayer_OnMouseUp()
  getglobal("MiniLobbyFrameCenterMultiplayerPic"):SetSize(356, 517)
  getglobal("MiniLobbyFrameCenterMultiplayerView"):SetSize(352, 500)
end

function MiniLobbyFrameCenterMiniWorksBtnGuide_OnLoad()
  this:setUpdateTime(0.05)
end

local FingerScale = 1
local ScaleSpeed = 0.1

function MiniLobbyFrameCenterMiniWorksBtnGuide_OnUpdate()
  FingerScale = FingerScale + ScaleSpeed
  if 1.3 < FingerScale then
    FingerScale = 1.3
    ScaleSpeed = -0.05
  elseif FingerScale < 1 then
    FingerScale = 1
    ScaleSpeed = 0.05
  end
  local width = 100 * FingerScale
  local height = 100 * FingerScale
  getglobal("MiniLobbyFrameCenterMiniWorksGuideFinger"):SetSize(width, height)
end

function MiniLobbyFrameCenterMiniWorks_OnClick(isNotReport)
  ReqCollectMaps()
  if not isNotReport then
    if ReportMgr and ReportMgr.setTraceid then
      local server = GetInst("TeamupService")
      if not server or not server:IsInTeam(AccountManager:getUin()) then
        ReportMgr:setTraceid("workshop")
      end
    end
    MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "WorkShop", "click")
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMiniWorksBtn")
  end
  JumpToMiniWorks()
  local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(4)
  if adsType then
    ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType)
  end
end

function MiniLobbyFrameCenterMiniWorks_OnMouseDown()
  getglobal("MiniLobbyFrameCenterMiniWorksPic"):SetSize(363, 260)
  local btn = getglobal("MiniLobbyFrameCenterResourceShopBt")
  if btn then
    btn:SetPoint("topright", "MiniLobbyFrameCenterMiniWorks", "topright", -20, 7)
  end
end

function MiniLobbyFrameCenterMiniWorks_OnMouseUp()
  getglobal("MiniLobbyFrameCenterMiniWorksPic"):SetSize(363, 267)
  local btn = getglobal("MiniLobbyFrameCenterResourceShopBt")
  if btn then
    btn:SetPoint("topright", "MiniLobbyFrameCenterMiniWorks", "topright", -20, 0)
  end
end

function MiniLobbyFrameCenterHomeChest_OnClick()
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", "click")
  local csvCfg = GetInst("CsvEnterManager"):GetEnterFitCfg(GameEnum.EnterModule.Homeland)
  if not GetInst("MainV2Config"):isUseMainV2() and csvCfg and type(csvCfg.Button) == "number" then
    if csvCfg.Button == 77 and setReportParamsCache then
      setReportParamsCache("9999", "MINI_HOMEPAGE_MAINFUNCTION_1", "SocialHallButton")
    end
    global_jump_ui(csvCfg.Button)
  elseif IsEnableHomeLand and IsEnableHomeLand() then
    local function callback()
      threadpool:notify("newpalyer.showauthbox")
    end
    
    local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(5)
    if adsType and ShowIdentityNameAuthFrame(nil, nil, nil, callback, callback, adsType) then
      threadpool:wait("newpalyer.showauthbox")
    end
    if setReportParamsCache then
      print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[MiniLobbyFrameCenterHomeChest_OnClick]")
      setReportParamsCache(9999, "MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", g_stat_game_src.lobby_to_home)
    end
    EnterOwnHomeLand()
  else
    JumpToHomeChest()
  end
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyHomeChestBtn")
end

function MiniLobbyFrameCenterSocialHallEnterOnShow()
  _DebugGuideLog("MiniLobbyFrameCenterSocialHallEnterOnShow start")
  local frameName = "MiniLobbyFrameCenterHomeChest"
  local targetNode = getglobal(frameName)
  print("MiniLobbyFrameShowFrameEnterGuide frameName:", frameName)
  GetInst("SimpleGuide_GuideFinger"):AddToNode(targetNode, frameName)
end

function JumpToOppoGameCenter(btn)
  if btn == "left" and GetClientInfo().jumpToOppoGameCenter then
    GetClientInfo():jumpToOppoGameCenter()
  end
end

function MiniLobbyFrameCenterHomeChest_OnMouseDown()
  getglobal("MiniLobbyFrameCenterHomeChestPic"):SetSize(363, 258)
end

function MiniLobbyFrameCenterHomeChest_OnMouseUp()
  getglobal("MiniLobbyFrameCenterHomeChestPic"):SetSize(363, 265)
end

local onNetworkState
local state = 1

function OnNetwork(networkState)
  state = networkState or 1
  onNetworkState = networkState
end

function GetNetworkState()
  if IsStandAloneMode("") then
    return 0
  end
  return GetClientInfo():getNetworkState() or 1
end

function UpdateNetworkSignal()
  if gNetworkFlag then
    return
  end
  gNetworkFlag = true
  
  local function network_refresh_func()
    local LobbyNetworkBkg = getglobal("MiniLobbyFrameBottomNetworkBkg")
    local LobbyNetworkText = getglobal("MiniLobbyFrameBottomNetworkText")
    local LobbyNoNetworkHintBt = getglobal("MiniLobbyFrameBottomNoNetworkHint")
    local LobbyNoNetworkHintTx = getglobal("MiniLobbyFrameBottomNoNetworkHintText")
    local MiniWorksNetworkBkg = getglobal("MiniWorksFrameTopNetworkNetworkWifi")
    local MiniWorksNetworkStateText = getglobal("MiniWorksFrameStateText")
    local MiniWorksNoNetworkHintTx = getglobal("MiniWorksFrameNoNetworkHintText")
    local ShopWorkNetworkBkg = getglobal("ShopworkNetworkWifi")
    local FriendWorkNetworkBkg = getglobal("FriendFrameworkNetworkWifi")
    local RoomWorkNetworkBkg = getglobal("RoomFrameworkNetworkWifi")
    local PlayerWorkNetworkBkg = getglobal("PlayerExhibitionCenterworkNetworkWifi")
    net_work_power = GetClientInfo():getNetworkSignal() or 0
    local isNoNetwork = GetNetworkState()
    if net_work_power == 0 or isNoNetwork ~= 1 and isNoNetwork ~= 2 then
      local accountSocketIsOpen = AccountManager.conn and AccountManager.conn.isSocketOpen and AccountManager.conn:isSocketOpen()
      print("netstate accountSocketIsOpen", accountSocketIsOpen, isNoNetwork, net_work_power)
      if accountSocketIsOpen then
        isNoNetwork = 1
        if net_work_power == 0 then
          net_work_power = 1
        end
      end
    end
    if (isNoNetwork == 1 or isNoNetwork == 2) and net_work_power ~= 0 then
      if net_work_power == 3 then
        isOffNetworkHint = true
        LobbyNetworkBkg:SetTexUV("icon_wifi_green")
        MiniWorksNetworkBkg:SetTexUV("icon_wifi_green")
        ShopWorkNetworkBkg:SetTexUV("icon_wifi_green")
        FriendWorkNetworkBkg:SetTexUV("icon_wifi_green")
        RoomWorkNetworkBkg:SetTexUV("icon_wifi_green")
        PlayerWorkNetworkBkg:SetTexUV("icon_wifi_green")
        MiniWorksNoNetworkHintTx:Hide()
        LobbyNoNetworkHintBt:Hide()
        LobbyNoNetworkHintTx:Hide()
        UpdateMiniWorksStateFrame()
      elseif net_work_power == 2 then
        isOffNetworkHint = true
        LobbyNetworkBkg:SetTexUV("icon_wifi_orange")
        MiniWorksNetworkBkg:SetTexUV("icon_wifi_orange")
        ShopWorkNetworkBkg:SetTexUV("icon_wifi_orange")
        FriendWorkNetworkBkg:SetTexUV("icon_wifi_orange")
        RoomWorkNetworkBkg:SetTexUV("icon_wifi_orange")
        PlayerWorkNetworkBkg:SetTexUV("icon_wifi_orange")
        MiniWorksNoNetworkHintTx:Hide()
        LobbyNoNetworkHintBt:Hide()
        LobbyNoNetworkHintTx:Hide()
        UpdateMiniWorksStateFrame()
      elseif net_work_power == 1 then
        isOffNetworkHint = true
        LobbyNetworkBkg:SetTexUV("icon_wifi_red")
        MiniWorksNetworkBkg:SetTexUV("icon_wifi_red")
        ShopWorkNetworkBkg:SetTexUV("icon_wifi_red")
        FriendWorkNetworkBkg:SetTexUV("icon_wifi_red")
        RoomWorkNetworkBkg:SetTexUV("icon_wifi_red")
        PlayerWorkNetworkBkg:SetTexUV("icon_wifi_red")
        MiniWorksNoNetworkHintTx:Hide()
        LobbyNoNetworkHintBt:Hide()
        LobbyNoNetworkHintTx:Hide()
        UpdateMiniWorksStateFrame()
      end
    else
      LobbyNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      MiniWorksNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      ShopWorkNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      FriendWorkNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      RoomWorkNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      PlayerWorkNetworkBkg:SetTexUV("aaa_icon_wifi_1")
      MiniWorksNetworkStateText:SetText(GetS(7323))
      LobbyNoNetworkHintBt:Hide()
      LobbyNoNetworkHintTx:Hide()
      if isOffNetworkHint and not IsStandAloneMode("") then
        LobbyNoNetworkHintBt:Show()
        LobbyNoNetworkHintTx:Show()
        local lnnhText = GetS(7321)
        LobbyNoNetworkHintTx:SetText(lnnhText, 0, 0, 0)
        LobbyNoNetworkHintTx:ScrollFirst()
      end
      if IsStandAloneMode("") then
        LobbyNetworkText:Show()
        LobbyNetworkBkg:Hide()
      else
        LobbyNetworkText:Hide()
        LobbyNetworkBkg:Show()
      end
    end
  end
  
  threadpool:timer(2592000, 10, network_refresh_func)
end

local MiniLobbyFrameBottomShrink = false

function MiniLobbyFrameBottomShrink_OnClick()
  if MiniLobbyFrameBottomShrink then
    MiniLobbyFrameBottomShrink = false
  else
    MiniLobbyFrameBottomShrink = true
  end
  UpdateBottomBtnState()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyShrinkBtn")
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_BOTTOM_1", "WiFiCheck", "click")
  local networkState = GetNetworkState()
  if (networkState == 1 or networkState == 2) and net_work_power ~= 0 then
    if net_work_power == 3 then
      ShowGameTips(GetS(25836))
    elseif net_work_power == 2 then
      ShowGameTips(GetS(25837))
    else
      ShowGameTips(GetS(25838))
    end
  end
end

local clickwifisupport = true
local shrinkClickStart = 0

function MiniLobbyFrameBottomShrink_OnClick2()
  Log("MiniLobbyFrameBottomShrink_OnClick2")
  local current_time = os.time()
  if current_time - shrinkClickStart <= 1 then
    OpenNetWorkDebugUI()
  end
  shrinkClickStart = current_time
  if IsOverseasVer() or Android:IsBlockArt() then
    if clickwifisupport == true then
      local uin = AccountManager:getUin() or get_default_uin()
      local country = get_game_country()
      local version = GetClientInfo():GetClientVersionStr()
      local apild = GetClientInfo():GetAppId()
      local ip_list = ClientDnsMgr:getInstance():getDNSStaticsStr()
      ip_list = gFunc_urlEscape(ip_list)
      local conn = LoadWWWFile("conn") or "0"
      conn = gFunc_urlEscape(conn)
      
      local function CreateWiftUrl(_path)
        local builder = {
          url = _path,
          authparams = nil,
          addparam = function(self, name, value)
            if value == nil then
              return self
            end
            local param = tostring(name) .. "=" .. value
            if self.authparams then
              self.authparams = self.authparams .. "&" .. param
            else
              self.authparams = param
            end
            return self
          end,
          finish = function(self)
            if self.authparams then
              self.url = self.url .. "?" .. self.authparams
            end
            return self.url
          end
        }
        return builder
      end
      
      local tmpUrl = ClientUrl:GetUrlString("HttpServerReport", "server/report")
      local url = CreateWiftUrl(tmpUrl):addparam("cmd", "net_report"):addparam("uin", uin):addparam("country", country):addparam("version", version):addparam("apiid", apild):addparam("ip_list", ip_list):addparam("conn", conn):finish()
      Log("MiniLobbyFrameBottomShrink_OnClick2\239\188\154" .. url)
      ns_http.func.rpc_string_raw(url, function()
      end)
      MiniLobbyFrameBottomShrink_OnClick()
      threadpool:work(function()
        threadpool:wait(10)
        clickwifisupport = true
      end)
      clickwifisupport = false
    end
  else
    MiniLobbyFrameBottomShrink_OnClick()
  end
end

function MiniLobbyFrameBottomShop_OnClick(entryType)
  GetInst("MinilobbyPupTextMgr"):OnTipsHide("ShopTextTip")
  local redPoint = getglobal("MiniLobbyFrameBottomShopRedTag")
  local bShown = redPoint and redPoint:IsShown()
  MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_BOTTOM_1", "Shop", "click", bShown)
  JumpToShop(nil, entryType)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyStoreBtn")
end

function MiniLobbyFrameBottomAR_OnClick()
  JumpToAR()
end

function MiniLobbyFrameBottomBindUpShow()
  local config = IDGetAllMarketActivity(88887777)
  print("MiniLobbyFrameBottomBindUpShow", config, ns_ma.welfare_config)
  if config and check_apiid_ver_conditions(config) then
    local result
    if AccountManager.hasBindedEmail then
      result = AccountManager:hasBindedEmail()
    else
      result = -2
    end
    local btn = getglobal("MiniLobbyFrameBottomBindMail")
    local red = getglobal(btn:GetName() .. "RedTag")
    if result == 1 then
      btn:Hide()
    else
      if getglobal("MiniLobbyFrameBottomBattlePass"):IsShown() then
        btn:SetPoint("right", "MiniLobbyFrameBottomBattlePass", "left", 0, 0)
      elseif getglobal("MiniLobbyFrameBottomMatch"):IsShown() then
        btn:SetPoint("right", "MiniLobbyFrameBottomMatch", "left", 0, 0)
      elseif getglobal("MiniLobbyFrameBottomSubscribe"):IsShown() then
        btn:SetPoint("right", "MiniLobbyFrameBottomSubscribe", "left", 0, 0)
      elseif getglobal("MiniLobbyFrameBottomVideoLive"):IsShown() then
        btn:SetPoint("right", "MiniLobbyFrameBottomVideoLive", "left", 0, 0)
      elseif getglobal("MiniLobbyFrameBottomFacebookThumbUp"):IsShown() then
        btn:SetPoint("right", "MiniLobbyFrameBottomFacebookThumbUp", "left", 0, 0)
      elseif getglobal("MiniLobbyFrameBottomCommunity"):IsShown() then
        btn:SetPoint("right", "MiniLobbyFrameBottomCommunity", "left", 0, 0)
      elseif getglobal("MiniLobbyFrameBottomShop"):IsShown() then
        btn:SetPoint("right", "MiniLobbyFrameBottomShop", "left", 0, 0)
      end
      btn:Show()
      if config.popup and config.popup == 1 then
        GetInst("UIManager"):Open("BindEmail")
      end
    end
    if config.red_spot and config.red_spot == 1 then
      red:Show()
    else
      red:Hide()
    end
  end
end

function MiniLobbyFrameBottomBuddy_OnClick(clicked)
  if not clicked then
    local redPoint = getglobal("MiniLobbyFrameBottomBuddyRedTag")
    local bShown = redPoint and redPoint:IsShown()
    MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_BOTTOM_1", "Friend", "click", bShown)
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyBuddyBtn")
  end
  JumpToChat()
  InteractiveBtn_OnClick()
  HideMiniLobby()
end

function BattlePassEntry_OnClick()
  GetInst("MinilobbyPupTextMgr"):OnTipsHide("BattlePassTextTip")
  JumpToBattlePass(true)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "BattllePassBtn")
  local param = getglobal("MiniLobbyFrameBottomBattlePassRedTag"):IsShown() and 1 or 0
  standReportEvent(9999, "MINI_HOMEPAGE_BOTTOM_1", "BattlePass", "click", {standby1 = param})
end

function MiniLobbyFrameBottomNotice_OnClick()
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_ANNOUNCEMENT_1", "Announcement", "click")
  GameSetFrameNoticeBtn_OnClick()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyNoticeBtn")
end

function MiniLobbyFrameBottomSubscribe_OnClick()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyFrameBottomSubscribeBtn")
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_BOTTOM_1", "Subscription", "click")
  JumpToSubscribe()
end

function SubscribeFrameCloseBtn_OnClick()
  CloseSubscribe()
end

function SubscribeFrameWeChatBtn_OnClick()
  if JumpToWeChat() then
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "SubscribeFrameWeChatBtn")
  end
end

function SubscribeFrameWeiboBtn_OnClick()
  if JumpToWeibo() then
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "SubscribeFrameWeiboBtn")
  end
end

function MiniLobbyFrameBottomMatch_OnClick()
  local redPoint = getglobal("MiniLobbyFrameBottomMatchRedTag")
  local bShown = redPoint and redPoint:IsShown()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMatchBtn")
  MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_BOTTOM_1", "Competition", "click", bShown)
  JumpToMatch()
end

function MiniLobbyFrameBottomNoticeText_OnClick()
  print("kekeke MiniLobbyFrameBottomNoticeText_OnClick", arg1, arg2)
  if arg1 ~= "LeftButton" then
    SdkManager:BrowserShowWebpage(arg2)
  end
end

function MiniLobbyFrameBottomNoticeText_OnMouseUp()
  print("kekeke MiniLobbyFrameBottomNoticeText_OnMouseUp", arg1, arg2)
end

function MiniLobbyFrameBottomCommunity_OnClick()
  Log("call MiniLobbyFrameBottomCommunity_OnClick")
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "ShequBtn")
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_BOTTOM_1", "Community", "click")
  JumpToCommunity()
end

function MiniLobbyFrameBottomVideoLive_OnClick()
  Log("call MiniLobbyFrameBottomVideoLive_OnClick()")
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyVideoLiveBtn")
  JumpToVideoLive()
end

function MiniLobbyFrameBottomFacebookThumbUp_OnClick()
  Log("MiniLobbyFrameBottomFacebookThumbUp_OnClick")
  JumpToFacebookThumbUp()
end

function MiniLobbyFrameBottomNoNetworkOff_OnClick()
  isOffNetworkHint = false
  getglobal("MiniLobbyFrameBottomNetworkBkg"):SetTexUV("aaa_icon_wifi_1")
  local networkState = getglobal("MiniLobbyFrameBottomNoNetworkHint")
  if networkState:IsShown() then
    networkState:Hide()
    getglobal("MiniLobbyFrameBottomNoNetworkHintText"):Hide()
  end
end

function MiniLobbyFrameBottomCommunity_with_info(shequ_info)
  Log("call MiniLobbyFrameBottomCommunity_with_info")
  if ns_version.shequ and ns_version.shequ.url then
    local url_ = ns_version.shequ.url
    if string.find(url_, "%?") then
      url_ = url_ .. "&"
    else
      url_ = url_ .. "?"
    end
    url_ = url_ .. shequ_info
    open_http_link(url_, "posting")
  end
end

function MiniLobbyFrameBottomUnion_OnClick()
end

function MiniLobbyFrameBottomButton_HandleRedTag(typeName)
  GetInst("RedPointManager"):MiniLobbyFrameBottomBtnRedTag(typeName)
end

function MiniLobbyFrameBottomButton_HandleRedTagClick(typeName)
  setkv(typeName .. "_click", getServerNow())
  CommunityAndSoOnButton_HandleRedTagClick(typeName, getglobal("MiniLobbyFrameBottom" .. typeName .. "RedTag"))
end

function MiniLobbyFrameBottomSkinUpdateTip_OnClick(...)
  getglobal("GameSetFrame"):Show()
  getglobal("MiniLobbyFrameBottomSkinUpdateTip"):Hide()
  SkinConfigCtrl.recordSkinUpdate()
end

local isFirstClickGuide = 0

function MiniLobbyFrameGuideContentCloseBtn_OnClick()
  getglobal("MiniLobbyFrameGuide"):Hide()
  getglobal("MiniLobbyFrameCenterLocalMap"):SetFrameLevel(1000)
  getglobal("MiniLobbyFrameCenterMultiplayer"):SetFrameLevel(1000)
  getglobal("MiniLobbyFrameCenterMiniWorks"):SetFrameLevel(1000)
  getglobal("MiniLobbyFrameCenterHomeChest"):SetFrameLevel(1000)
  GameUIGuideStep = 0
  CreateMapGuideStep = 1
  CreateMapGuide()
end

function MiniLobbyFrameGuideContentNextBtn_OnClick()
  if GameUIGuideStep == 1 then
    statisticsGameEventNew(965, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    standReportEvent("39", "NEWPLAYER_HOMEPAGE_GUIDE", "StartGame", "click")
  elseif GameUIGuideStep == 2 then
    statisticsGameEventNew(966, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    standReportEvent("39", "NEWPLAYER_HOMEPAGE_GUIDE", "MutiplayerLobby", "click")
  elseif GameUIGuideStep == 3 then
    statisticsGameEventNew(967, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    standReportEvent("39", "NEWPLAYER_HOMEPAGE_GUIDE", "WorkShop", "click")
  elseif GameUIGuideStep == 4 then
    statisticsGameEventNew(968, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    standReportEvent("39", "NEWPLAYER_HOMEPAGE_GUIDE", "MyHomeland", "click")
  end
  StatisticsTools:send(true, true)
  if GameUIGuideStep == 4 then
    MiniLobbyFrameGuideContentCloseBtn_OnClick()
    SetGuideStep(7)
  else
    isFirstClickGuide = 0
    GameUIGuideStep = GameUIGuideStep + 1
    SetGuideStep(GetGuideStep() + 1)
    UpdateGameUIGuide()
  end
end

function MiniLobbyFrameNewGuideContent_OnHide()
  getglobal("MiniLobbyFrameCenterMultiplayer"):SetFrameLevel(1000)
end

function CreateMapGuide()
  local listview = getglobal("ArchiveBox")
  local cell = listview:cellAtIndex(0)
  if not cell then
    return
  end
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExCenterLocalMapFinger"):Hide()
  else
    getglobal("MiniLobbyFrameCenterLocalMapFinger"):Hide()
  end
  if CreateMapGuideStep == 1 then
    if isEnableNewMiniLobby() then
      getglobal("MiniLobbyExCenterLocalMapFinger"):Show()
    else
      getglobal("MiniLobbyFrameCenterLocalMapFinger"):Show()
    end
    standReportEvent("40", "NEWPLAYER_FILEPAGE_GUIDE", "StartGame", "view")
  end
  local listview = getglobal("ArchiveBox")
  local cell = listview:cellAtIndex(0)
  if not cell then
    return
  end
  local btnname = cell:GetName()
  getglobal("CreateArchiveCreateFinger"):Hide()
  getglobal("LobbyFrameNoviceEnterWorldFrame"):Hide()
  getglobal(btnname .. "SlidingFrameContentFinger"):Hide()
  getglobal("ArchiveInfoFrameIntroduceStarGameBtnFinger"):Hide()
  getglobal(btnname .. "SlidingFrameContentTipsContent"):Hide()
  getglobal(btnname .. "SlidingFrameContentTipsBkg"):Hide()
  getglobal(btnname .. "SlidingFrameContentArrow"):Hide()
  if CreateMapGuideStep == 1 then
    if isEnableNewMiniLobby() then
      getglobal("MiniLobbyExCenterLocalMapFinger"):Show()
    else
      getglobal("MiniLobbyFrameCenterLocalMapFinger"):Show()
    end
  elseif CreateMapGuideStep == 2 then
    getglobal("LobbyFrameNoviceEnterWorldFrame"):Show()
  elseif CreateMapGuideStep == 3 then
    getglobal(btnname .. "SlidingFrameContentFinger"):Show()
    getglobal(btnname .. "SlidingFrameContentTipsContent"):Show()
    getglobal(btnname .. "SlidingFrameContentTipsBkg"):Show()
    getglobal(btnname .. "SlidingFrameContentArrow"):Show()
    getglobal("ArchiveBtn1SlidingFrameContentTipsContent"):SetText(GetS(973), 55, 54, 49)
  elseif CreateMapGuideStep == 4 then
    getglobal("ArchiveInfoFrameIntroduceStarGameBtnFinger"):Show()
  elseif CreateMapGuideStep == 5 then
  elseif CreateMapGuideStep == 6 then
  end
end

function HideMapSlidingFrameGuide()
  local btnname = ""
  local listview = getglobal("ArchiveBox")
  local cell = listview:cellAtIndex(0)
  if not cell then
    return btnname
  end
  btnname = cell:GetName()
  getglobal(btnname .. "SlidingFrameFingerGuide"):Hide()
  return btnname
end

function saveInGameAnnounceRecords(notic_id)
  local save_key = "IN_GAME_NOTICE"
  local value_tab = {}
  value_tab = getkv(save_key) or {}
  table.sort(value_tab, function(tb1_item, tb2_item)
    return tb2_item < tb1_item
  end)
  if 10 <= #value_tab then
    value_tab[10] = notic_id
  else
    value_tab[#value_tab + 1] = notic_id
  end
  setkv(save_key, value_tab)
end

function hasDisplayNoticById(notice_id)
  local save_key = "IN_GAME_NOTICE"
  local value_tab = {}
  local ret = 0
  value_tab = getkv(save_key) or {}
  for idx = 1, #value_tab do
    local item_id = value_tab[idx]
    if notice_id == item_id then
      ret = 1
      break
    end
  end
  return ret
end

function MiniLobbyFrame_OnLoad()
  this:setUpdateTime(0.05)
  ARDressBtnAnimations:setIconUI("MiniLobbyFrameARDressDiamondBtn"):setDrawerUI("MiniLobbyFrameARDressBtn"):setSlideInSecond(1):setSlideOutSecond(1):setKeepVisibleSecond(3):fromLeftToRight()
  local getglobal = _G.getglobal
  MiniLobbyFrame_AddGameEvent()
  Lite:InitInterceptedFunctions()
  if isAbroadEvn() == false and IsOverseasVer() == false then
    ReNameRegisterServiceListeners()
  end
  local apiId = GetClientInfo():GetAppId()
  if ShowQQVipBtn() then
    getglobal("MiniLobbyFrameTopQQBlueVipBtn"):Show()
  else
    getglobal("MiniLobbyFrameTopQQBlueVipBtn"):Hide()
    getglobal("MiniLobbyFrameTopQQZoneExternalLinkBtn"):Hide()
  end
  MiniLobbyFrameBottomShrink = false
  getglobal("MiniLobbyFrameCenterLocalMapView"):setCameraWidthFov(30)
  getglobal("MiniLobbyFrameCenterLocalMapView"):setCameraLookAt(0, 0, -1800, 0, 200, 0)
  getglobal("MiniLobbyFrameCenterLocalMapView"):setActorPosition(-220, 0, 0)
  getglobal("MiniLobbyFrameCenterMultiplayerView"):setCameraWidthFov(30)
  getglobal("MiniLobbyFrameCenterMultiplayerView"):setCameraLookAt(0, 0, -1800, 0, 200, 0)
  getglobal("MiniLobbyFrameCenterMultiplayerView"):setActorPosition(-220, 0, 0)
  if apiId == 2 then
    getglobal("MiniLobbyFrameTop4399LoginBtn"):Show()
    ns_a4399.func.downloadLua()
  else
    getglobal("MiniLobbyFrameTop4399LoginBtn"):Hide()
  end
  if IsShouQChannel(apiId) then
    if apiId == 47 then
      getglobal("MiniLobbyFrameTopQQVipBtn"):Hide()
      getglobal("MiniLobbyFrameTopQQBlueVipBtn"):SetPoint("right", "MiniLobbyFrameTopActivity", "left", -99, 0)
    else
      getglobal("MiniLobbyFrameTopQQVipBtn"):Show()
    end
    getglobal("MiniLobbyFrameTopQQBuLuoBtn"):Show()
  else
    getglobal("MiniLobbyFrameTopQQVipBtn"):Hide()
    getglobal("MiniLobbyFrameTopQQBuLuoBtn"):Hide()
  end
  if apiId == 21 then
    getglobal("MiniLobbyFrameTopYYBForumBtn"):Show()
  else
    getglobal("MiniLobbyFrameTopYYBForumBtn"):Hide()
  end
  if apiId == 13 then
    getglobal("MiniLobbyFrameTopOppoForumBtn"):Show()
  else
    getglobal("MiniLobbyFrameTopOppoForumBtn"):Hide()
  end
  if Lite:NeedHiding() then
    Lite:HideAllUi()
    return
  end
  getglobal("MiniLobbyFrameTopMiniBean"):Show()
  getglobal("MiniLobbyFrameTopMiniCoin"):Show()
  local isShowActivityBtn = Show_MiniLobby_ActivityBtn()
  if isShowActivityBtn then
    getglobal("MiniLobbyFrameTopActivity"):Show()
  else
    getglobal("MiniLobbyFrameTopActivity"):Hide()
  end
  for key, value in pairs(ActivityInfo) do
    if getglobal(ActivityRoomBox .. value.FrameName) then
      if value.xmlName and value.xmlName ~= "" then
        getglobal(ActivityRoomBox .. value.FrameName .. "Icon"):SetTextureHuiresXml(string.format("ui/mobile/texture0/%s.xml", value.xmlName))
      end
      if value.icon and value.icon ~= "" then
        getglobal(ActivityRoomBox .. value.FrameName .. "Icon"):SetTexUV(value.icon)
      end
      if value.title and value.title ~= "" then
        getglobal(ActivityRoomBox .. value.FrameName .. "Name"):SetText(value.title)
      end
    end
  end
  getglobal("MiniLobbyFrameTopMail"):Show()
  getglobal("MiniLobbyFrameCenterHomeChest"):Show()
  getglobal("MiniLobbyFrameBottomNotice"):Show()
  getglobal("MiniLobbyFrameBottomNoticeBkg"):Show()
  local szMainlandPath = "ui/mobile/texture0/bigtex/ljdt_qukuaitu03_new.png"
  local szOverseasPath = "ui/mobile/texture0/bigtex/ljdt_qukuaitu03.png"
  SetTextureMainlandOrOverseas("MiniLobbyFrameCenterMiniWorksPic", szOverseasPath, szOverseasPath)
  SetMiniLobbyFrameHomePicture()
  SetMiniLobbyFrameWorkshopPicture()
  MiniLobbyFrame_ChangeUpsidePupTextBack()
  if gFunc_IsNewMiniUIEnable and gFunc_IsNewMiniUIEnable() then
    local entryButton = getglobal("MiniLobbyFrameBottomNewUIDemoCpp")
    if entryButton then
      entryButton:Hide()
    end
    local entryButton = getglobal("MiniLobbyFrameBottomNewUIDemoLua")
    if entryButton then
      entryButton:Hide()
    end
  end
end

function MiniLobbyFrame_ChangeUpsidePupTextBack()
  local homelandTextTipBkg = getglobal("MiniLobbyFrameTopActivityRoomBoxHomelandBtnTextTipBkg")
  local homelandTextTipMark = getglobal("MiniLobbyFrameTopActivityRoomBoxHomelandBtnTextTipMark")
  homelandTextTipBkg:SetPoint("topright", homelandTextTipBkg:GetParent(), "center", 0, 0)
  homelandTextTipMark:SetAngle(180)
  homelandTextTipMark:SetPoint("topright", homelandTextTipBkg:GetName(), "topright", -25, -6)
end

function MiniLobbyFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.WatchAdResult, function(context)
    NewEventBridgeOldEvent(GameEventType.WatchAdResult, context)
    arg1 = GameEventType.WatchAdResult
    threadpool:work(function()
      MiniLobbyFrame_OnEvent()
    end)
  end)
  SubscribeGameEvent(nil, GameEventType.TraceRouteParam, function(context)
    NewEventBridgeOldEvent(GameEventType.TraceRouteParam, context)
    arg1 = GameEventType.TraceRouteParam
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.ScreenImageCapturer, function(context)
    NewEventBridgeOldEvent(GameEventType.ScreenImageCapturer, context)
    arg1 = GameEventType.ScreenImageCapturer
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.CallLuaString, function(context)
    NewEventBridgeOldEvent(GameEventType.CallLuaString, context)
    arg1 = GameEventType.CallLuaString
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.LoadDeveloperInfo, function(context)
    NewEventBridgeOldEvent(GameEventType.LoadDeveloperInfo, context)
    arg1 = GameEventType.LoadDeveloperInfo
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnClick, function(context)
    NewEventBridgeOldEvent(GameEventType.OnClick, context)
    arg1 = GameEventType.OnClick
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnFocusLost, function(context)
    NewEventBridgeOldEvent(GameEventType.OnFocusLost, context)
    arg1 = GameEventType.OnFocusLost
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnMouseDown, function(context)
    NewEventBridgeOldEvent(GameEventType.OnMouseDown, context)
    arg1 = GameEventType.OnMouseDown
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.UseStashResult, function(context)
    NewEventBridgeOldEvent(GameEventType.UseStashResult, context)
    arg1 = GameEventType.UseStashResult
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniLobbyFrameEnter, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniLobbyFrameEnter, context)
    arg1 = GameEventType.MiniLobbyFrameEnter
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.CustomEvent, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomEvent, context)
    arg1 = GameEventType.CustomEvent
    MiniLobbyFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.AppBackPressed, function(context)
    NewEventBridgeOldEvent(GameEventType.AppBackPressed, context)
    arg1 = GameEventType.AppBackPressed
    MiniLobbyFrame_OnEvent()
  end)
end

function MiniLobbyFrame_OnEvent()
  if isEnableNewMiniLobby() then
    return
  end
  if arg1 == "GIE_APPBACK_PRESSED" then
    AccelKey_Escape(CurMainPlayer and CurMainPlayer.isDead and CurMainPlayer:isDead())
  elseif arg1 == "GIE_MINICOIN_CHANGE" then
    NewUpdateMiniBeanOrCoin("NewStoreFrameTopMyMiniCoin")
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    NewUpdateMiniBeanOrCoin("NewStoreFrameTopMyMiniBean")
  elseif arg1 == "GE_CALL_LUA_STRING" then
    local funcLuaString = loadstring(GameEventQue:getCurEvent().body.callluastringinfo.luaString)
    funcLuaString()
  elseif arg1 == "GE_WATCH_AD_RESULT" then
    local ge = GameEventQue:getCurEvent()
    OnWatchADResult(ge.body.watchadresult.result)
  elseif arg1 == "GE_TRACE_ROUTE_PARAM" then
    local ge = GameEventQue:getCurEvent()
    OnTraceRouteInfoResult(ge.body.traceroute.index, ge.body.traceroute.traceInfo)
  elseif arg1 == "GE_LOAD_DEVELOPER_INFO" then
    loadDeveloperInfo()
  elseif arg1 == "TP_SCREEN_IMAGE_CAPTURER" then
    if GetClientInfo():isPC() or IsIosPlatform() then
      SetSnapshottypeValue(101)
      SnapshotForShare:requestSaveSnapshot()
    end
  elseif arg1 == "GE_USE_STASH_RESULT" then
    local ge = GameEventQue:getCurEvent()
    local num = ge.body.useStash.num
    local t_GetItems = {}
    for i = 1, num do
      local itemId = ge.body.useStash.getitemid[i - 1]
      local itemNum = ge.body.useStash.getitemnum[i - 1]
      table.insert(t_GetItems, {id = itemId, num = itemNum})
    end
    local bUse = false
    local MafBtnExtend = GameRewardFrameGetMafBtnExtend()
    if MafBtnExtend and MafBtnExtend.task_id and (MafBtnExtend.task_id == "showad27" or MafBtnExtend.task_id == "showad9") then
      bUse = true
    end
    SetGameRewardFrameInfo(GetS(3160), t_GetItems, "", nil, nil, bUse)
  elseif arg1 == "GE_MINILOBBYFRAME_ENTER" then
    local eventData = GameEventQue:getCurEvent()
    local isMiniLobbyFrameFirstShow = eventData.body.enterLobbyFrame.isFirstEnter
    if not eventData then
      return
    end
    MiniLobbyFrame_OnShowCallbackExt(isMiniLobbyFrameFirstShow)
  elseif arg1 == "GE_LUA_CUSTOM_EVENT" then
    local ge = GameEventQue:getCurEvent()
    local key, data = G_GameEvent_Lua_Custom_Event_Decode(ge.body.luaCustomEventData.data)
    if key == "Act_Concert_St_Sefresh" then
      ActivityRoomRefresh()
    end
  end
end

local mSrcPackDownloadParam = {
  checkTime = 0,
  needCkeck = false,
  path = "",
  size = 0
}

function CheckSrcPathIsDownComplete()
  if mSrcPackDownloadParam.checkTime >= 40 then
    mSrcPackDownloadParam.checkTime = 0
    if mSrcPackDownloadParam.needCkeck then
      Log("CheckSrcPathIsDownComplete: 1111")
      if ModFileMgr:IsAllFileDownloadComplete() then
        mSrcPackDownloadParam.needCkeck = false
        Log("XXXXdownload Successful!!!")
        ShowGameTips(GetS(9173), 3)
        statisticsGameEvent(10001, "%d", 4)
      end
    end
  else
    mSrcPackDownloadParam.checkTime = mSrcPackDownloadParam.checkTime + 1
  end
end

local m_bCheckIsHavePackNeedDown_ShowFlag = true

function CheckIsHavePackNeedDownload(bNotPopBox)
  Log("CheckIsHavePackNeedDownload:")
  if GetClientInfo():isPC() then
    Log("isPC, return!")
    return
  end
  if GetClientInfo():getNetworkState() ~= 2 then
    Log("NetworkState ~= 2, return!")
    return
  end
  if m_bCheckIsHavePackNeedDown_ShowFlag then
    m_bCheckIsHavePackNeedDown_ShowFlag = false
  else
    Log("NotFirst, return!")
    return
  end
  local packNum = DefMgr:getFileToLoadNum()
  Log("CheckIsHavePackNeedDownload: packNum = " .. packNum)
  local nSumSize = ModFileMgr:GetAllModFileSumSize()
  local nSize = tonumber(string.format("%0.1f", nSumSize / 1048576)) or 0
  if nSize < 0.1 then
    nSize = 0.1
  end
  local text = GetS(9174, "(" .. nSize .. "M)")
  if nSumSize and 0 < nSumSize then
    statisticsGameEvent(10001, "%d", 1)
    MessageBox(25, text, function(btn)
      if btn == "right" then
        statisticsGameEvent(10001, "%d", 3)
        Log("right: downloading")
        GetClientInfo():BeginDownloadAllFile()
        mSrcPackDownloadParam.checkTime = 0
        mSrcPackDownloadParam.needCkeck = true
        GetClientInfo():setDownloadStop(false)
      elseif btn == "left" then
        statisticsGameEvent(10001, "%d", 2)
        GetClientInfo():setDownloadStop(true)
      end
    end)
  end
end

local getVipRewardInfoCountdown = 3
local getVipRewardInfoTotalTime = 60
local MOVE_WIDTH_TICK = 2

function MiniLobbyFrame_SetNoticeTickStepWidth(width)
  MOVE_WIDTH_TICK = width
end

function MiniLobbyFrame_OnUpdate()
  local eventMgr = GetInst("eventMgr")
  if eventMgr then
    eventMgr:dispatch(EnumGameEvent.MiniLobby_OnUpdate)
  end
  ARDressBtnAnimations:onUpdate(arg1)
  local rich = getglobal("MiniLobbyFrameBottomNoticeText")
  if rich:IsShown() then
    local disx = rich:GetDispPosX() + MOVE_WIDTH_TICK
    rich:SetDispPosX(disx)
    if disx - 50 > rich:getLineWidth(0) then
      rich:SetDispPosX(-750)
      CanViewNoticeStartNotice:SetHasShowBrief()
      rich:Hide()
    end
  end
  if not rich:IsShown() then
    CanViewNoticeStartNotice:CheckCanShowBrief()
  end
  CheckVersionParamsLoaded()
  if 0 <= getVipRewardInfoTotalTime then
    getVipRewardInfoTotalTime = getVipRewardInfoTotalTime - arg1
    getVipRewardInfoCountdown = getVipRewardInfoCountdown - arg1
    if getVipRewardInfoCountdown <= 0 then
      GongNengFrameVipBtnRefresh()
      ShowGuanBanFuliBtnAndRedFlags()
      getVipRewardInfoCountdown = 3
      IsShowVip7k7kBtn(getglobal("MiniLobbyFrameTop7k7kBlueVipBtn"))
    end
  end
  local finger = getglobal("MiniLobbyFrameCenterLocalMapFinger")
  if finger:IsShown() then
    FingerScale = FingerScale + ScaleSpeed
    if 1.3 < FingerScale then
      FingerScale = 1.3
      ScaleSpeed = -0.05
    elseif FingerScale < 1 then
      FingerScale = 1
      ScaleSpeed = 0.05
    end
    local width = 100 * FingerScale
    local height = 100 * FingerScale
    finger:SetSize(width, height)
  end
  CheckSrcPathIsDownComplete()
  UpdateUI_WaterMark("MiniLobbyFrameWaterMarkFrameFont")
  getglobal("MiniLobbyFrameWaterMarkFrameFont"):SetBlendAlpha(0.4)
  GetInst("MinilobbyPupTextMgr"):OnUptate()
  local ActivityTriggerBtnUI = "MiniLobbyFrameTopActivityRoomBoxActivityTriggerBtn"
  local ActivityTriggerBtn = getglobal(ActivityTriggerBtnUI)
  if ActivityTriggerBtn and ActivityTriggerBtn:IsShown() then
    local gift_time = GetActivityTriggerConfig("gift_time")
    if CheckActivityTriggerPackageList and next(CheckActivityTriggerPackageList) and gift_time then
      local i, value, tt = 1, 0, 0
      while true do
        value = CheckActivityTriggerPackageList[i]
        if value and value.timer then
          tt = value.timer + gift_time - getServerTime()
          if tt then
            break
          else
            tt = 0
          end
        end
        i = i + 1
      end
      if 0 < tt then
        local hour = math.floor(tt / 3600)
        local min = math.floor((tt - hour * 60) / 60)
        local sec = tt % 60
        local str = ""
        if 0 < hour then
          str = string.format("%02d:%02d:%02d", hour, min, sec)
        else
          str = string.format("%02d:%02d", min, sec)
        end
        getglobal(ActivityTriggerBtnUI .. "Time"):SetText(str)
      else
        CheckActivityTriggerPackageList[i] = nil
      end
    else
      ActivityTriggerBtn:Hide()
      ActivityRoomBoxSizeRefresh()
    end
  end
end

function activeMiniLobbyRotateNitice()
  MiniLobbyFrame_SetNoticeTickStepWidth(2)
  local brief = ns_start_notice.brief or ""
  if not CanViewNoticeStartNotice:CheckCanShowBrief() then
    brief = ""
  end
  local rich = getglobal("MiniLobbyFrameBottomNoticeText")
  if brief ~= "" then
    rich:Show()
    rich:resizeRect(rich:GetTextExtentWidth(brief), 26)
    rich:SetText(brief, 77, 132, 131)
    rich:ScrollFirst()
    rich:SetDispPosX(-750)
    rich:SetWidth(580)
  else
    rich:Hide()
  end
end

ARMotionCaptureSeatID = 0
local TopGiftRedPointFirstShow = true

function MiniLobbyTopGiftShow()
  local giftConfig = GetInst("ShopConfig"):GetCfgByKey("giftConfig")
  local parentName = "MiniLobbyFrameTopGift"
  if giftConfig and giftConfig.totalSwitch == 1 and giftConfig.iconSwitch == 1 then
    getglobal("MiniLobbyFrameTopGift"):Show()
    GetInst("RedPointManager"):MiniLobbyFrameTopGiftRedTag()
  else
    parentName = "MiniLobbyFrameTopActivity"
    local topParentNames = {
      "QQBlueVipBtn",
      "GuanBanFuliBtn",
      "7k7kBlueVipBtn",
      "Activity4399Btn",
      "YYBForumBtn",
      "QQBuLuoBtn",
      "ChannelRewardBtn"
    }
    for i, v in pairs(topParentNames) do
      getglobal("MiniLobbyFrameTop" .. v):SetPoint("right", parentName, "left", -14, 0)
    end
  end
end

function CheckNeedShowExternalRecommend()
  local state, t_scheme = GetKuaishouIntentState()
  if state == 1 then
    SetKuaishouIntentState(0, nil)
    ExternalRecommendEnterGameReport(t_scheme, function(bValid)
      if bValid then
        externalrecommend_func(t_scheme)
      end
    end)
  end
end

MiniLobbyFrame_FirstShow = true
local MiniLobbyFrame_FirstShow_EventFlag = true

function MiniLobbyFrame_OnShow()
  CheckGuideExecute()
  local firstOnShowTime = MiniLobbyFrame_FirstShow and os.time() or -1
  LastOpenLobbyBaseUI = "MiniLobbyFrame"
  if is_open_optimize then
    if not lobby_request_id then
      lobby_request_id = "Do_Not_Open_Room_" .. tostring(gen_gid())
      TechRecordUtils.RecordReq(10, ETechRecordType.Multi_Lobby_ServerConfig, nil, {request_id = lobby_request_id})
    end
    AccountManager:loginRoomServer(false, 0, lobby_request_id)
  end
  local request_id = gen_gid()
  TechRecordUtils.RecordReq("9999", ETechRecordType.Lobby_Page_Show, nil, {request_id = request_id})
  AreaFlagMgr:SetMineCountrySwitch()
  SystemTickTestLog("MiniLobbyFrame_OnShow begin")
  print("call MiniLobbyFrame_OnShow")
  standReportEvent("9999", "MINI_HOMEPAGE_TOP_1", "-", "view", {})
  ReportTraceidMgr:setTraceid("")
  g_DelayedTaskMgr:PushTask(ReqGoogleGoodsLocalPrice, "ReqGoogleGoodsLocalPrice", g_DelayedTaskMgr.highTaskPriority)
  g_DelayedTaskMgr:PushTask(MinilobbyFrameShowCountStatics, "MinilobbyFrameShowCountStatics", g_DelayedTaskMgr.highTaskPriority)
  g_DelayedTaskMgr:PushTask(MergeCPtartPressureTest, "MergeCPtartPressureTest", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(RefreshSomeUIShowOnMinilobbyShow, "RefreshSomeUIShowOnMinilobbyShow")
  g_DelayedTaskMgr:PushTask(ReportMgrSetTraceid, "ReportMgrSetTraceid")
  g_DelayedTaskMgr:PushTask(ReportUserInfoForSpecialCP, "ReportUserInfoForSpecialCP", g_DelayedTaskMgr.lowTaskPriority)
  ReportUserInfoForFirstShow()
  g_DelayedTaskMgr:PushTask(function()
    ShopInit()
    MiniLobbyTopGiftShow()
    SetMiniPointBtnShow()
  end, "ShopInit")
  g_DelayedTaskMgr:PushTask(ReqAdvertUserTagOnMinilobbyShow, "ReqAdvertUserTagOnMinilobbyShow", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(UpdateMinilobbyRotateNitice, "UpdateMinilobbyRotateNitice", g_DelayedTaskMgr.lowTaskPriority)
  MiniLobbyFrameUpdateSeatInfoCallback("LoadAvatarBody")
  MiniLobbyFrameRegisterGameEvent()
  g_DelayedTaskMgr:PushTask(MinilobbyFrameUpdateCurrency, "MinilobbyFrameUpdateCurrency")
  g_DelayedTaskMgr:PushTask(UpdateNetworkSignal, "UpdateNetworkSignal", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(CheckFor4399OnMinilobby, "CheckFor4399OnMinilobby", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(PreReqOpenGetMiniBeanReward, "PreReqOpenGetMiniBeanReward", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(GongNengFrameVipBtnRefresh, "GongNengFrameVipBtnRefresh", g_DelayedTaskMgr.lowTaskPriority)
  local bShow = MNSJPC_FirstLoginSetPassWord()
  if not bShow and IsEnableNewLogin and IsEnableNewLogin() then
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_CHECK_OPEN_UPGRADE, {
      uin = AccountManager:getUin()
    })
  end
  if MiniLobbyFrame_FirstShow then
    MiniLobby_SetBaseInfoFirst()
    g_DelayedTaskMgr:PushTask(function()
      statisticsGameEventNew(730, get_game_lang(), SkinConfigCtrl.getCurUseSkinId() - 1)
    end, "statisticsGameEventNew 730")
    g_DelayedTaskMgr:PushTask(function()
      ns_hotfix.clearErrorProtectCountPatch()
    end, "clearErrorProtectCountPatch", g_DelayedTaskMgr.lowTaskPriority)
    g_DelayedTaskMgr:PushTask(gRegisterServiceListeners, "RegisterServiceListeners")
    g_DelayedTaskMgr:PushTask(GetPCSystemInfo, "GetPCSystemInfo")
    g_DelayedTaskMgr:PushTask(OfflineDataUploadOnMinilobby, "OfflineDataUploadOnMinilobby")
    g_DelayedTaskMgr:PushTask(CheckForAntiPlugin, "CheckForAntiPlugin")
    MiniLobbyFrame_FirstShow_EventFlag = true
    MiniLobbyFrame_FirstShow = false
    OverseasReportIpAndCountryInit()
    g_DelayedTaskMgr:PushTask(InitServerUrls, "InitServerUrls", g_DelayedTaskMgr.highTaskPriority)
    if env ~= 1 then
      g_DelayedTaskMgr:PushTask(ReportWaterInfoAfterLogin, "ReportWaterInfoAfterLogin", g_DelayedTaskMgr.lowTaskPriority, g_DelayedTaskMgr.lowTaskPriority)
    end
    g_DelayedTaskMgr:PushTask(MapServiceInit, "MapServiceInit")
    g_DelayedTaskMgr:PushTask(WWW_get_cf_info, "WWW_get_cf_info", g_DelayedTaskMgr.highTaskPriority)
    g_DelayedTaskMgr:PushTask(WWW_get_self_profile, "WWW_get_self_profile")
    if GetInst("UserTaskInterface") and not GetInst("UserTaskInterface"):IsFromNewbieGuide() then
      g_DelayedTaskMgr:PushTask(function()
        GetInst("UserTaskInterface"):UserTaskReFresh()
      end, "UserTaskReFresh")
    end
    if GetClientInfo():getApiId() < 100 and not IsIosPlatform() then
      ReportCrackToolsInfo()
    end
    g_DelayedTaskMgr:PushTask(ShouQRemindOpenVip, "ShouQRemindOpenVip")
    g_DelayedTaskMgr:PushTask(function()
      mapservice.searchRecordMap = getkv("works_search") or {}
    end, "mapservice.searchRecordMap")
    if CheckActivityTriggerConfigEventContent(1002) then
      g_DelayedTaskMgr:PushTask(ActivityTriggerOnLineTimeReport, "ActivityTriggerOnLineTimeReport", g_DelayedTaskMgr.lowTaskPriority)
    end
    StartHomeChestTimer()
    StartAnnounceTimer()
    g_DelayedTaskMgr:PushTask(function()
      FunctionLimitCtrl:Init()
    end, "FunctionLimitCtrl:Init")
    DoSomethingForAndroidOnFirstShow()
    g_DelayedTaskMgr:PushTask(function()
      CheckMissChargeOrder()
    end, "CheckMissChargeOrder")
    GetInst("UIEditorModelManager"):initData()
    g_DelayedTaskMgr:PushTask(function()
      GetInst("TeamupService"):DecodeTeamInviteInfo()
      CSCollectRoom:GetCollectRoomIdList(true)
      if RunTeamupFun then
        RunTeamupFun()
      end
    end, "DecodeTeamInviteInfo")
    if ResetSkinSelect then
      ResetSkinSelect()
    end
    if GetInst("UploadMapMgr") then
      GetInst("UploadMapMgr"):LoadData()
    else
      print("UploadMapMgr \230\156\170\229\138\160\232\189\189\229\136\176")
    end
    g_DelayedTaskMgr:PushTask(CheckMobileH5CacheOnFree, "CheckMobileH5CacheOnFree", g_DelayedTaskMgr.lowTaskPriority)
  else
    MiniLobbyFrame_FirstShow_EventFlag = false
    check_global_timed_event()
    UpdateForCombackSysConfig()
    Global_NovicePailian_ABTest()
  end
  if Lite:NeedHiding() then
    Lite:HideAllUi()
    return
  end
  g_DelayedTaskMgr:PushTask(function()
    UpdateBottomBtnState()
  end, "UpdateBottomBtnState")
  g_DelayedTaskMgr:PushTask(RefreshActivityAllIcons, "RefreshActivityAllIcons", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(MinilobbyFrame_UpdateActivityBtn, "MinilobbyFrame_UpdateActivityBtn", g_DelayedTaskMgr.lowTaskPriority)
  
  local function refreshBattlepass()
    RefreshBattlePassRedPoint(true)
  end
  
  g_DelayedTaskMgr:PushTask(refreshBattlepass, "RefreshBattlePassRedPoint", g_DelayedTaskMgr.lowTaskPriority)
  Log("minilobby.lua:7k7k vipbtn")
  IsShowVip7k7kBtn(getglobal("MiniLobbyFrameTop7k7kBlueVipBtn"))
  g_DelayedTaskMgr:PushTask(function()
    MinilobbyFrame_CheckForChannelBtn()
  end, "MinilobbyFrame_CheckForChannelBtn", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(function()
    GetClientInfo():loadDeveloerInfo()
  end, "loadDeveloerInfo", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(MinilobbyFrame_CheckForShop, "MinilobbyFrame_CheckForShop")
  g_DelayedTaskMgr:PushTask(MinilobbyFrame_CheckBirthSelect, "MinilobbyFrame_CheckBirthSelect")
  g_DelayedTaskMgr:PushTask(function()
    ArchievementGetInstance().func:checkLoginCount()
  end, "ArchievementGetInstance().func:checkLoginCount()", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(function()
    ZoneSetPostingRedTagState(true)
    UIAchievementMgr:GetRedTagState()
  end, "ZoneSetPostingRedTagState", g_DelayedTaskMgr.lowTaskPriority)
  AccountGameModeClass:UpGameModeUI()
  g_DelayedTaskMgr:PushTask(function()
    RequestBoughtArchiveNum()
  end, "RequestBoughtArchiveNum")
  g_DelayedTaskMgr:PushTask(function()
    GetInst("RedPointManager"):MiniLobbyFrameSettingRedTag()
  end, "MiniLobbyFrameSettingRedTag", g_DelayedTaskMgr.lowTaskPriority)
  MinilobbyFrame_CheckForShouQBtn()
  g_DelayedTaskMgr:PushTask(function()
    if not gLoadOtherUserWorlds then
      LoadOtherUserWorlds()
    end
    WWW_file_rent_advert_config()
  end, "WWW_file_rent_advert_config", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(function()
    MiniLobbyFrame_OnShowCallbackExt(MiniLobbyFrame_FirstShow_EventFlag)
  end, "MiniLobbyFrame_OnShowCallbackExt", g_DelayedTaskMgr.lowTaskPriority)
  MinilobbyFrame_CheckForAR()
  logForTestServer("binks deepLink MiniLobbyFrame_OnShow 2")
  if GameEnum.eModuleSwitch.eNewDeepLinkJump and strongPopCheckCanPop:GetPopViewOk() then
    logForTestServer("binks deepLink MiniLobbyFrame_OnShow 2.1")
    local jsonstr = GetClientInfo():getSchemeJson()
    logForTestServer("binks deepLink minilobbyExt OnShow jsonstr = ", jsonstr)
    local link = JSON:decode(jsonstr)
    if GetInst("jumpMgr"):getParseDeepLinkParam(link) then
      GetInst("jumpMgr"):reportReferrer(link)
      GetInst("jumpMgr"):parseDeepLink(link)
    end
    GetInst("jumpMgr"):tryExecuteDeepLinkOnLobbyShow()
  else
    logForTestServer("binks deepLink MiniLobbyFrame_OnShow 2.2")
    t_autojump_service.checkScheme()
    MiniLobbyUploadActivityEvent()
    MiniLobbyShowDeeplinkFrame()
    MiniLobbyShowMobPushFrame()
  end
  g_DelayedTaskMgr:PushTask(function()
    MiniLobbyFrame_ReqFirstRechargeStatus()
  end, "MiniLobbyFrame_ReqFirstRechargeStatus", g_DelayedTaskMgr.lowTaskPriority)
  MiniLobbyNoviceTaskBtn_OnShow()
  SystemTickTestLog("MiniLobbyFrame_OnShow end")
  g_DelayedTaskMgr:PushTask(function()
    CheckBPNewSeasonIsNeedPopUp()
    CheckActivityTriggerEntranceIsShow()
    CheckWeekendGiftPopUp()
  end, "CheckForStrongPopup", g_DelayedTaskMgr.lowTaskPriority)
  TechRecordUtils.RecordResp("9999", ETechRecordType.Lobby_Page_Show, ETechRecordCode.OK, nil, nil, {request_id = request_id})
  g_DelayedTaskMgr:PushTask(MinilobbyFrameShowDurationStatics, "MinilobbyFrameShowDurationStatics", g_DelayedTaskMgr.lowTaskPriority)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = GameEnum.eConstant.eForceEndCmdWaitPageFlag
  })
  CheckFriendBubbleNotify()
  CheckAndInitFriendBubbleService()
  g_DelayedTaskMgr:PushTask(function()
    if not getglobal("MiniLobbyFrameTopActivityRoomBox"):IsShown() then
      getglobal("MiniLobbyFrameTopActivityRoomBox"):Show()
    end
    if get_game_env() == 11 then
      getglobal("MiniLobbyFrameBottomCreateWorldTest"):Show()
    end
  end, "show MiniLobbyFrameTopActivityRoomBox")
  g_DelayedTaskMgr:PushTask(function()
    NewBattlePass_CheckIsUpgradeCanShow()
  end, "NewBattlePass_CheckIsUpgradeCanShow")
  UpdateUI_WaterMark("MiniLobbyFrameWaterMarkFrameFont")
  getglobal("MiniLobbyFrameWaterMarkFrameFont"):SetBlendAlpha(0.4)
  GetInst("CloudArchiveService"):ResetData()
  if GetInst("MessageCenterDataMgr") then
    threadpool:work(function()
      GetInst("MessageCenterDataMgr"):RequestTabMsgNewsCount(nil, function()
        UpdateMiniLobbyFrameMailRedTag()
      end)
    end)
  end
  GetInst("CsvEnterManager"):CheckCsvConfig()
  UpdateMiniLobbyFrameEnterDisplayByCsvConfig()
  if firstOnShowTime and 0 < firstOnShowTime then
    threadpool:work(function()
      threadpool:wait(0)
      local showLobbyDuration = os.time() - firstOnShowTime
      standReportEvent("9999", "tech_main_page", "", "page_show", {
        standby1 = {sec_dur = showLobbyDuration}
      })
      TechRecordUtils.RecordResp("9999", ETechRecordType.Lobby_Load_Over, ETechRecordCode.OK)
      if ad_data_new.allSenceIdList then
        ad_data_new.getAdInfoBySence(ad_data_new.allSenceIdList.minilobby)
        if GetClientInfo():isApple() then
          ad_data_new.getAdInfoBySence(ad_data_new.allSenceIdList.h5)
        end
      end
    end)
  end
end

function MiniLobby_SetBaseInfoFirst()
  SetRoleInfo()
  AfterSetRoleInfo()
end

function CheckGuideExecute()
  if GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
    _DebugGuideLog("[CheckGuideExecute]\229\188\149\229\175\188\229\183\178\229\174\140\230\136\144")
    GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
    return
  end
  
  local function doGuide()
    _DebugGuideLog("\230\181\139\232\175\149\233\129\174\231\189\169-\230\137\167\232\161\140\229\188\149\229\175\188")
    if GetInst("MiniUIGuideMgr") then
      _DebugGuideLog("\230\163\128\230\181\139\229\164\167\229\142\133\229\188\149\229\175\188")
      if GetInst("MiniUIGuideMgr"):GetEnterFromCreateRole() then
        _DebugGuideLog("\232\191\155\230\184\184\230\136\143\228\184\173\239\188\140\228\184\141\230\163\128\230\181\139\229\164\167\229\142\133\229\188\149\229\175\188")
        _DebugGuideLog("\229\164\167\229\142\133\231\167\187\233\153\164block1")
        GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
        return
      end
      local ret = GetInst("MiniUIGuideMgr"):U1CheckGuide({
        SceneId = EGuideScene.Lobby
      })
      if not ret then
        _DebugGuideLog("\229\164\167\229\142\133\230\151\160\229\188\149\229\175\188-\231\167\187\233\153\164block")
        GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
      else
        _DebugGuideLog("\230\137\167\232\161\140\229\164\167\229\142\133\229\188\149\229\175\188")
        threadpool:work(function()
          threadpool:wait(0)
          threadpool:wait(2)
          _DebugGuideLog("\229\164\167\229\142\133\231\167\187\233\153\164block2")
          GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
        end)
      end
    else
      _DebugGuideLog("MiniUIGuideMgr \230\156\170\229\138\160\232\189\189")
    end
  end
  
  if GetInst("MiniUIGuideMgr"):IsLoadOver() then
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\229\183\178\229\138\160\232\189\189")
    if GetInst("MiniUIManager"):IsShown("CreateRoleWithSkinMain") then
      _DebugGuideLog("\229\189\147\229\137\141\230\173\163\229\156\168\230\152\190\231\164\186\229\136\155\232\167\146\239\188\140\231\168\141\229\144\142\230\137\167\232\161\140\229\188\149\229\175\188")
      _DebugGuideLog("\229\164\167\229\142\133\230\150\176\229\162\158block2")
      GetInst("MiniUIGuideMgr"):AddGuideBlock(20)
      threadpool:work(function()
        threadpool:wait(0)
        doGuide()
        threadpool:wait(0)
      end)
    else
      doGuide()
    end
  elseif not GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
    _DebugGuideLog("\231\173\137\229\190\133\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189\229\174\140\230\136\1440...")
    threadpool:work(function()
      pcall(function()
        local startTime = os.time()
        local endTime = startTime + 2
        local currentTime
        repeat
          threadpool:wait(0)
          currentTime = os.time()
        until GetInst("MiniUIGuideMgr"):IsLoadOver() or endTime < currentTime
      end)
      if not GetInst("MiniUIGuideMgr"):IsLoadOver() then
        _DebugGuideLog(string.format("\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189\232\182\133\230\151\182\239\188\140\230\148\185\231\148\168\233\187\152\232\174\164\233\133\141\231\189\174; \232\181\183\229\167\139\230\151\182\233\151\180:'%s', \231\187\147\230\157\159\230\151\182\233\151\180:'%s'", os.date("%c", startTime), os.date("%c", currentTime)))
        GetInst("MiniUIGuideMgr"):LoadDefault()
      end
      doGuide()
    end)
  else
    _DebugGuideLog("\229\188\149\229\175\188\229\183\178\229\174\140\230\136\144")
  end
end

function CheckRealNameInfoTips()
  local myUin = AccountManager:getUin()
  local key = "HaveBeenWarnRealNameInfo_" .. myUin
  if getkv(key) then
    return
  end
  if not AccountManager.get_channel_realname_info then
    return
  end
  local retTab = AccountManager:get_channel_realname_info() or {}
  if not retTab.isrealname then
    return
  end
  setkv(key, true)
  if retTab.use_channel_realname then
    MessageBoxFrame2:Open(5, GetS(1000936), GetS(1000931, retTab.channel_name or ""), function(btn)
    end)
  end
end

function CheckMissChargeOrder()
  local apiId = GetClientInfo():GetAppId()
  if apiId == 7 then
    InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("onHwReplenishmentOrder"):setSignature("()V"):build():invokeStatic()
  end
end

function MiniLobbyFrame_OnHide()
  if isShouQPlatform() and GetInst("UIManager"):GetCtrl("MiniLobbyShouQFriends", "uiCtrlOpenList") then
    GetInst("UIManager"):GetCtrl("MiniLobbyShouQFriends", "uiCtrlOpenList"):CloseBtnClicked()
  end
  if getglobal("MiniLobbyFrameCenterMultiplayer") then
    getglobal("MiniLobbyFrameCenterMultiplayer"):SetFrameLevel(1000)
  end
  local eventMgr = GetInst("eventMgr")
  if eventMgr then
    eventMgr:dispatch(EnumGameEvent.MiniLobby_OnHide)
  end
end

function MiniLobbyStandReportRedPointEvent(cID, oID, event, redPointShown)
  local sID = "9999"
  local eventTb = {}
  eventTb.button_state = "0"
  if redPointShown then
    eventTb.button_state = "1"
  end
  standReportEvent(sID, cID, oID, event, eventTb)
end

local strongbullet_pop_new

function CheckForNewerConfigEffect(config)
  print("check config is ", config)
  if config and config.day_user_reg then
    print("config.day_user_reg ", config.day_user_reg)
    print("config.show_by_new ", config.show_by_new)
    if config.day_user_reg.startDay then
      config.day_user_reg.startDay = tonumber(config.day_user_reg.startDay)
    end
    if config.day_user_reg.endDay then
      config.day_user_reg.endDay = tonumber(config.day_user_reg.endDay)
    end
    local isNewer = GetInst("RedPointManager"):IsNewUser(config.day_user_reg)
    if isNewer and config.show_by_new == 0 then
      return false
    end
    if not isNewer and config.show_by_new == 1 then
      return false
    end
  end
  return true
end

function CheckForStrongPopup()
  if IsStandAloneMode() then
    return
  end
  if ns_version and IsMiniLobbyShown() and GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() and GetIsOldGuideFinish() then
    local needLuaConfig = true
    if NoticeMode and NoticeMode.pop_new_config then
      strongbullet_pop_new = NoticeMode.pop_new_config
      needLuaConfig = false
    end
    if (NoticeMode and NoticeMode.noticeType == NoticeType.LuaConfigNotice or needLuaConfig) and not strongbullet_pop_new then
      print("start check pop new ")
      local config = Check_IPAndLangs2(GetInst("LocalLanguageConfig"):GetByKey("StrongBullet_Pop_New"))
      if config then
        strongbullet_pop_new = config
      end
    end
    if not CheckForNewerConfigEffect(strongbullet_pop_new) then
      print("check newer config fail")
      strongbullet_pop_new = nil
    end
    print("strongbullet_pop_new is ", strongbullet_pop_new)
    if strongbullet_pop_new then
      local lastFixNum = getkv("strongpopup_fixnum") or 0
      local fixnum = strongbullet_pop_new.fixnum
      local ignoreCD = false
      if fixnum then
        ignoreCD = lastFixNum < fixnum
      end
      local cd = strongbullet_pop_new.cd or 0
      local now_ = getServerTime()
      local uin = AccountManager:getUin()
      local lastTime = getkv("strongpopuptime", "strongpopup", uin) or 0
      print("((now_ - lastTime) >= cd)", cd <= now_ - lastTime)
      print("(ignoreCD == true)", ignoreCD == true)
      if (ignoreCD == true or cd <= now_ - lastTime) and (IsMiniLobbyShown() or getglobal("MiniContent"):IsShown()) then
        IsNeedShowDeepLink(function(bShow)
          if not bShow then
            GetInst("UIManager"):Open("StrongPopup", strongbullet_pop_new)
            print("open strong popup ")
            if GetInst("UIManager"):GetCtrl("StrongPopup"):hasLocalPicture() then
              setkv("strongpopuptime", now_, "strongpopup", uin)
              setkv("strongpopup_fixnum", fixnum)
            else
              GetInst("UIManager"):Close("StrongPopup")
            end
          end
        end)
      end
    end
  end
end

function MNSJPC_FirstLoginSetPassWord()
  local apiId = GetClientInfo():GetAppId()
  if (apiId == 110 or apiId == 112 or apiId == 113 or apiId == 114 or apiId == 115) and not AccountManager:isBindAccount() then
    SetAccountLoginFrame(1)
    return true
  end
  return false
end

function FirstAntiAddictionTip()
  Log("FirstAntiAddictionTip:")
  AntiAddictionTip()
end

function AntiAddictionTip()
  Log("AntiAddictionTip:")
  if GetClientInfo():getAudit() == 2 then
    Log("AntiAddictionTip: Don`t Audit !!! ApiId = " .. GetClientInfo():GetAppId())
    if isQQGamePc() or GetClientInfo():GetAppId() == 109 or GetClientInfo():GetAppId() == 129 or GetClientInfo():GetAppId() >= 121 and GetClientInfo():GetAppId() <= 127 then
      MessageBox(17, StringDefCsv:get(4837))
      getglobal("MessageBoxFrame"):SetClientString("\231\171\139\229\141\179\232\174\164\232\175\129")
    end
  end
end

function UpdateGameUIGuide()
  GameUIGuideStep = GetGuideStep()
  SetIsSkipGuide(1)
  UpdateGameUIGuide_InLatin()
end

MiniLobbyBottonBtns = {
  {
    "MiniLobbyFrameBottomBuddy",
    true
  },
  {
    "MiniLobbyFrameBottomShop",
    true
  },
  {
    "MiniLobbyFrameBottomCommunity",
    false
  },
  {
    "MiniLobbyFrameBottomFacebookThumbUp",
    false
  },
  {
    "MiniLobbyFrameBottomVideoLive",
    false
  },
  {
    "MiniLobbyFrameBottomSubscribe",
    false
  },
  {
    "MiniLobbyFrameBottomMatch",
    false
  },
  {
    "MiniLobbyFrameBottomBattlePass",
    false
  },
  {
    "MiniLobbyFrameBottomBindEmailReward",
    false
  },
  {
    "MiniLobbyFrameBottomDownload",
    true
  }
}

function SetBottomBtnShowState(btnName, show)
  local btn = getglobal(btnName)
  if btn then
    if show then
      btn:Show()
    else
      btn:Hide()
    end
  end
  for i, tb in ipairs(MiniLobbyBottonBtns) do
    if tb[1] == btnName then
      tb[2] = show
    end
  end
  UpdateBottomBtnPos()
end

function UpdateBottomBtnPos()
  local lastBtn = "MiniLobbyFrameBottomBuddy"
  for i = 2, #MiniLobbyBottonBtns do
    local tb = MiniLobbyBottonBtns[i]
    MiniLog("UpdateBottomBtnPos", tb[1], tb[2])
    local btnName = tb[1]
    local btn = getglobal(btnName)
    if btn and tb[2] then
      btn:SetPoint("right", lastBtn, "left", 0, 0)
      lastBtn = btnName
    end
  end
end

function UpdateBottomBtnState()
  MiniLog("invoke UpdateBottomBtnState")
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2() then
    local ctrl = GetMainV2LobbyCtrl()
    if not ctrl then
      DebugV2LobbyLog("[RefreshMiniLobbyAccountBindBtn]\229\164\167\229\142\133ctrl\230\156\170\229\136\157\229\167\139\229\140\150")
      return
    end
    if not ctrl.activityBarCtrl then
      DebugV2LobbyLog("[RefreshMiniLobbyAccountBindBtn]\229\164\167\229\142\133activityBarCtrl\230\156\170\229\136\157\229\167\139\229\140\150")
      return
    end
    ctrl.activityBarCtrl:onUpdateEmailBinding()
    ctrl.activityBarCtrl:onUpdateMatch()
    ctrl.activityBarCtrl:onUpdateBP()
    ctrl.activityBarCtrl:updateActivity()
    ActivityMainCtrl:ResponseWelfareRewardData()
    GetInst("UserTaskDataManager"):ReqNewNoviceTaskStatus2UpdateConfig()
    return
  end
  MiniLobbyFrameBottomShrink = false
  if MiniLobbyFrameBottomShrink then
    Log("UpdateBottomBtnState Hide")
    getglobal("MiniLobbyFrameBottomShop"):Hide()
    getglobal("MiniLobbyFrameBottomBuddy"):Hide()
    getglobal("MiniLobbyFrameBottomCommunity"):Hide()
    getglobal("MiniLobbyFrameBottomFacebookThumbUp"):Hide()
    getglobal("MiniLobbyFrameBottomSubscribe"):Hide()
    getglobal("MiniLobbyFrameBottomVideoLive"):Hide()
  else
    if IsStandAloneMode("") then
      getglobal("MiniLobbyFrameBottomCommunity"):Hide()
      getglobal("MiniLobbyFrameBottomSubscribe"):Hide()
      getglobal("MiniLobbyFrameBottomVideoLive"):Hide()
      getglobal("MiniLobbyFrameBottomMatch"):Hide()
      getglobal("MiniLobbyFrameBottomBattlePass"):Hide()
      return
    end
    getglobal("MiniLobbyFrameBottomShop"):Show()
    getglobal("MiniLobbyFrameBottomBuddy"):Show()
    if isIOSShouQ() and iOSShouQConfig(2, false) or isAndroidShouQ() then
      getglobal("MiniLobbyFrameBottomBuddyIcon"):SetTexUV("icon_qq_hall")
    else
      getglobal("MiniLobbyFrameBottomBuddyIcon"):SetTexUV("icon_friend_hall")
    end
    CheckBottomCommunityShow()
    CheckBottomFacebookThumbUpShow()
    CheckBottomVideoLiveUpShow()
    MiniLobbyFrameBottomSubscribeUpShow()
    MiniLobbyFrameBottomMatchUpShow()
    MiniLobbyFrameBottomBattlePassUpShow()
    MiniLobbyFrameBottomEmailBindingAwardShow()
    SetBottomBtnShowState("MiniLobbyFrameBottomDownload", _G.IsSmallPkg)
    if _G.IsSmallPkg then
      MiniLobbyFrameDownloadAnim(false)
      ModuleResMgr:OnEnterLobby()
      ShowMiniLobbyBottomDownloadTip(ModuleResMgr:HasUpdate())
    end
    MiniLobbyFrameBottomButton_HandleRedTag("Community")
    MiniLobbyFrameBottomButton_HandleRedTag("VideoLive")
    if getglobal("MiniLobbyFrameBottomSubscribe"):IsShown() then
      MiniLobbyFrameBottomButton_HandleRedTag("Subscribe")
    end
    if getglobal("MiniLobbyFrameBottomFacebookThumbUp"):IsShown() then
      MiniLobbyFrameBottomButton_HandleRedTag("FacebookThumbUp")
    end
    if getglobal("MiniLobbyFrameBottomMatch"):IsShown() then
      MiniLobbyFrameBottomButton_HandleRedTag("Match")
    end
  end
end

function MiniLobbyFrameBottomBindMail_OnClick()
  GetInst("UIManager"):Open("BindEmail")
end

function CheckBottomCommunityShow()
  Log("call CheckBottomCommunityShow")
  if ns_version and ns_version.btn and ns_version.btn.community == 1 then
    local apiId = GetClientInfo():GetAppId()
    if apiId == 999 or 100 < apiId and apiId < 200 or 300 < apiId and apiId < 400 then
      if ns_version.shequ and ns_version.shequ.url_pc2 then
        ns_version.shequ.url = ns_version.shequ.url_pc2
      else
        Log("pc not open")
        return
      end
    elseif ns_version.shequ and ns_version.shequ.url_mb2 then
      ns_version.shequ.url = ns_version.shequ.url_mb2
    else
      Log("mb not open")
      return
    end
    if not check_apiid_ver_conditions(ns_version.shequ) then
      Log("check_apiid_ver_conditions shequ not open")
      return
    end
    local s2, s2t = get_login_sign()
    if s2t and 10 < #s2t then
      SetBottomBtnShowState("MiniLobbyFrameBottomCommunity", true)
    else
      Log("not login s2")
    end
  else
    Log("no community btn")
  end
end

function CheckBottomVideoLiveUpShow()
  local apiids_no = check_apiid_ver_conditions(ns_version.zhibo_btn)
  if apiids_no then
    SetBottomBtnShowState("MiniLobbyFrameBottomVideoLive", true)
  end
end

function CheckBottomFacebookThumbUpShow()
  Log("call CheckBottomFacebookThumbUpShow")
  if if_open_facebook_prize() then
    if not getglobal("MiniLobbyFrameBottomCommunity"):IsShown() then
      SetBottomBtnShowState("MiniLobbyFrameBottomFacebookThumbUp", true)
    end
    if IsProtectMode() then
      SetBottomBtnShowState("MiniLobbyFrameBottomFacebookThumbUp", false)
    end
  else
    Log("facebook_thumbup is not open")
  end
end

function SubscribePictureReq(url, frameName)
  local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
  
  local function finishCb()
    local fsize = gFunc_getStdioFileSize(filePath) / 1000
    if 0 < fsize then
      setkv(url, filePath)
      getglobal(frameName .. "Normal"):SetTexture(filePath)
      getglobal(frameName .. "PushedBG"):SetTexture(filePath)
    end
  end
  
  ns_http.func.downloadPng(url, filePath, nil, nil, finishCb())
end

function MiniLobbyFrameBottomSubscribeUpShow()
  ns_version.qq_share = ns_version.qq_share or {}
  local apiId = GetClientInfo():GetAppId()
  local ns_wx_wb = check_apiid_ver_conditions(ns_version.qq_share.wx_wb_pub)
  if (apiId == 999 or apiId < 300) and ns_wx_wb then
    if ns_version.subscribe and ns_version.subscribe.option1 and ns_version.subscribe.option2 then
      local pic1_url = ns_version.subscribe.option1.pic1_url
      local pic2_url = ns_version.subscribe.option2.pic2_url
      
      local function download_subscribe_pic_cb(picPath, frameName)
        local btnNormal = getglobal(frameName .. "Normal")
        local btnNormal = getglobal(frameName .. "Normal")
      end
      
      if pic1_url then
        SubscribePictureReq(pic1_url, "SubscribeFrameWeChatBtn")
      end
      if pic2_url then
        SubscribePictureReq(pic2_url, "SubscribeFrameWeiboBtn")
      end
    end
    getglobal("MiniLobbyFrameBottomSubscribeName"):SetText(GetS(110102))
    SetBottomBtnShowState("MiniLobbyFrameBottomSubscribe", true)
  end
end

function MiniLobbyFrameBottomMatchUpShow()
  Log("call MiniLobbyFrameBottomMatchUpShow")
  if check_apiid_ver_conditions(ns_version.match) then
    local apiId = GetClientInfo():GetAppId()
    if apiId == 999 or 100 < apiId and apiId < 200 or 400 < apiId and apiId < 500 then
      if ns_version.match and ns_version.match.url_pc then
        ns_version.match.url = ns_version.match.url_pc
      else
        Log("pc not open")
        return
      end
    elseif ns_version.match and ns_version.match.url_mb then
      ns_version.match.url = ns_version.match.url_mb
    else
      Log("mb not open")
      return
    end
    if GetInst("MainV2Config"):isUseMainV2() then
      return
    end
    SetBottomBtnShowState("MiniLobbyFrameBottomMatch", true)
  else
    if GetInst("MainV2Config"):isUseMainV2() then
      return
    end
    SetBottomBtnShowState("MiniLobbyFrameBottomMatch", false)
    Log("no Match btn")
  end
end

function MiniLobbyFrameBottomBattlePassUpShow()
  print("MiniLobbyFrameBottomBattlePassUpShow")
  Log("call MiniLobbyFrameBottomBattlePassUpShow")
  local configCurSeasonId = GetInst("NewBattlePassDataManager"):GetCurSeasonId()
  if ns_shop_config2 and check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) and configCurSeasonId ~= 0 then
    SetBottomBtnShowState("MiniLobbyFrameBottomBattlePass", true)
    BattlePassRedTagClass:SetRedTag()
  else
    SetBottomBtnShowState("MiniLobbyFrameBottomBattlePass", false)
    Log("no BattlePass btn")
  end
end

function MiniLobbyFrameShowFrameEnterGuide(enterFrameID)
  if enterFrameID == 1083 then
    local actInfo = ActivityLocalInfoByID(enterFrameID) or {}
    if next(actInfo) then
      local frameName = actInfo.FrameName or default or ""
      frameName = ActivityRoomBox .. frameName
      local targetNode = getglobal(frameName)
      print("MiniLobbyFrameShowFrameEnterGuide frameName:", frameName)
      GetInst("SimpleGuide_GuideTips"):AddToNode(targetNode, "MiniLobbyFrameTopActivityRoomBoxToHomeScene")
    end
  end
end

function getLeftBottomShowMenuNode()
  for i = #MiniLobbyBottonBtns, 1, -1 do
    local tb = MiniLobbyBottonBtns[i]
    if tb[2] then
      return getglobal(tb[1])
    end
  end
end

function CheckSkinUpdateTipShow(...)
  local text = getglobal("MiniLobbyFrameBottomSkinUpdateTip")
  local leftBottomButton = getLeftBottomShowMenuNode()
  if leftBottomButton then
    local boxNetwork = getglobal("MiniLobbyFrameBottomNetworkBkg"):getAbsRect()
    local boxLeftButton = leftBottomButton:getAbsRect()
    local twidth = boxLeftButton.m_nLeft - boxNetwork.m_nRight - 20
    text:SetWidth(twidth)
    text:resizeRichWidth(twidth)
  end
  if true == checkSkinUpdate() then
    text:SetText(GetS(30037), 255, 255, 255)
    local height = text:GetTotalHeight()
    if 20 < height then
      text:SetHeight(height)
    end
    text:Show()
  else
    text:Hide()
  end
end

local versionLoadChecked = false

function CheckVersionParamsLoaded()
  if versionLoadChecked == false and GetChannelConfig():hasVersionParamsLoaded() then
    Log("VersionParamsLoaded")
    versionLoadChecked = true
    if GetClientInfo():GetAppId() == 2 and GetChannelConfig():getVersionParamInt("Account4399OpBtn", 1) == 1 then
      getglobal("MiniLobbyFrameTop4399LoginBtn"):Show()
    else
      getglobal("MiniLobbyFrameTop4399LoginBtn"):Hide()
    end
  end
end

function Update4399LoginBtn()
  local normal = getglobal("MiniLobbyFrameTop4399LoginBtnNormal")
  local push = getglobal("MiniLobbyFrameTop4399LoginBtnPushedBG")
  if AccountManager:isBindTPAccount() then
    normal:SetTexUV("icon_4399id_h")
    push:SetTexUV("icon_4399id_h")
  else
    normal:SetTexUV("icon_4399id_n")
    push:SetTexUV("icon_4399id_n")
  end
end

function AfterSetRoleInfo()
  local txtUin = getglobal("MiniLobbyFrameTopRoleInfoUin")
  txtUin:SetText(tostring(GetMyUin()))
  local authIcon = getglobal("MiniLobbyFrameTopRoleInfoAuthIcon")
  local authNorm = getglobal("MiniLobbyFrameTopRoleInfoAuthIconNormal")
  local authPush = getglobal("MiniLobbyFrameTopRoleInfoAuthIconPushedBG")
  if not authIcon then
    return
  end
  local isAuthOpened = checkRealNameAuthSwitch()
  if isAuthOpened and t_exhibition.isHost and AccountManager.idcard_info and not UseTpRealNameAuth() then
    authIcon:Hide()
    local idCardInfo = AccountManager:idcard_info()
    local state = AccountManager:realname_state()
    if state ~= 1 then
      if isAuthOpened then
        authNorm:SetTexUV("icon_credit_good01")
        authPush:SetTexUV("icon_credit_good01")
      else
        authIcon:Hide()
      end
    elseif idCardInfo.age < 18 then
      authNorm:SetTexUV("icon_credit_good")
      authPush:SetTexUV("icon_credit_good")
    else
      authNorm:SetTexUV("icon_credit_good")
      authPush:SetTexUV("icon_credit_good")
    end
  else
    authIcon:Hide()
  end
  local uinStr = txtUin:GetText()
  local width = txtUin:GetTextExtentWidth(uinStr)
  authIcon:SetPoint("left", "MiniLobbyFrameTopRoleInfoUin", "left", width + 10, 0)
end

function SetRoleInfo()
  print("SetRoleInfo:")
  HeadCtrl:MiniwMainHead()
  local uin = GetMyUin()
  local nickName = AccountManager:getNickName()
  if not IsIgnoreReplace(nickName, {CheckMiniAccountNick = true}) then
    nickName = ReplaceFilterString(nickName)
  end
  local name = getglobal("MiniLobbyFrameTopRoleInfoName")
  name:SetText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. nickName, 53, 84, 84)
  Set7k7kVipIconBeforName(name, nickName, 53, 84, 84)
  getglobal("MiniLobbyFrameTopRoleInfoUin"):SetText(GetS(359) .. " " .. uin)
end

function SetMiniLobbyFrameHomePicture()
  local localversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  local checkversion = 0
  if ns_shop_config2 and ns_shop_config2.HomePicture_url then
    if ns_shop_config2.version_min then
      checkversion = GetClientInfo():clientVersionFromStr(ns_shop_config2.version_min)
    end
    if localversion < checkversion then
      return
    end
    HomePicture_url = ns_shop_config2.HomePicture_url
    if ns_shop_config2.HWHomePicture_url then
      local config = Check_IPAndLangs(ns_shop_config2.HWHomePicture_url)
      if config and config.pic then
        HomePicture_url = config.pic
      end
    end
    local downloadFilePath = g_download_root .. ns_advert.func.trimUrlFile(HomePicture_url) .. ".tmp"
    local filePath = g_download_root .. ns_advert.func.trimUrlFile(HomePicture_url)
    local existPath = getkv("MiniLobbyHomePicture_cache", nil, 0)
    GetInst("CleanCacheService"):addIgnoreFilePath(filePath)
    if downloadFilePath and gFunc_isFileExist(downloadFilePath) then
      gFunc_deleteStdioFile(downloadFilePath)
    end
    
    local function downloadFinish()
      gFunc_renameStdioPath(downloadFilePath, filePath)
      GetInst("CleanCacheService"):removeIgnoreFilePath(downloadFilePath)
      getglobal("MiniLobbyFrameCenterHomeChestPic"):SetTexture(filePath)
      setkv("MiniLobbyHomePicture_cache", filePath, nil, 0)
    end
    
    if existPath and gFunc_isStdioFileExist(existPath) then
      if existPath ~= filePath then
        gFunc_deleteStdioFile(existPath)
        ns_http.func.downloadPng(HomePicture_url, downloadFilePath, nil, nil, downloadFinish)
      else
        local picSize = gFunc_getStdioFileSize(filePath)
        if 1024 < picSize then
          getglobal("MiniLobbyFrameCenterHomeChestPic"):SetTexture(filePath)
        else
          gFunc_deleteStdioFile(filePath)
          ns_http.func.downloadPng(HomePicture_url, downloadFilePath, nil, nil, downloadFinish)
        end
      end
    else
      ns_http.func.downloadPng(HomePicture_url, downloadFilePath, nil, nil, downloadFinish)
    end
  end
end

function SetMiniLobbyFrameWorkshopPicture()
  local localversion = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  local checkversion = 0
  if ns_shop_config2 and ns_shop_config2.WorkshopPicture_url then
    if ns_shop_config2.version_min then
      checkversion = GetClientInfo():clientVersionFromStr(ns_shop_config2.version_min)
    end
    if localversion < checkversion then
      return
    end
    local WorkshopPicture_url = ns_shop_config2.WorkshopPicture_url
    if ns_shop_config2.HWWorkshopPicture_url then
      local config = Check_IPAndLangs(ns_shop_config2.HWWorkshopPicture_url)
      if config and config.pic then
        WorkshopPicture_url = config.pic
      end
    end
    local downloadFilePath = g_download_root .. ns_advert.func.trimUrlFile(WorkshopPicture_url) .. ".tmp"
    local filePath = g_download_root .. ns_advert.func.trimUrlFile(WorkshopPicture_url)
    local existPath = getkv("MiniLobbyWorkshopPicture_cache", nil, 0)
    GetInst("CleanCacheService"):addIgnoreFilePath(filePath)
    if downloadFilePath and gFunc_isFileExist(downloadFilePath) then
      gFunc_deleteStdioFile(downloadFilePath)
    end
    
    local function downloadFinish()
      gFunc_renameStdioPath(downloadFilePath, filePath)
      GetInst("CleanCacheService"):removeIgnoreFilePath(downloadFilePath)
      getglobal("MiniLobbyFrameCenterMiniWorksPic"):SetTexture(filePath)
      setkv("MiniLobbyWorkshopPicture_cache", filePath, nil, 0)
    end
    
    if existPath and gFunc_isStdioFileExist(existPath) then
      if existPath ~= filePath then
        gFunc_deleteStdioFile(existPath)
        ns_http.func.downloadPng(WorkshopPicture_url, downloadFilePath, nil, nil, downloadFinish)
      else
        local picSize = gFunc_getStdioFileSize(filePath)
        if 1024 < picSize then
          getglobal("MiniLobbyFrameCenterMiniWorksPic"):SetTexture(filePath)
        else
          gFunc_deleteStdioFile(filePath)
          ns_http.func.downloadPng(WorkshopPicture_url, downloadFilePath, nil, nil, downloadFinish)
        end
      end
    else
      ns_http.func.downloadPng(WorkshopPicture_url, downloadFilePath, nil, nil, downloadFinish)
    end
  end
end

function UpdateMiniLobbyFrameEnterDisplayByCsvConfig()
  local moduleList = {
    {
      moduleName = GameEnum.EnterModule.Homeland,
      TextObj = getglobal("MiniLobbyFrameCenterHomeChestName"),
      ImageObj = getglobal("MiniLobbyFrameCenterHomeChestPic")
    }
  }
  for index, moduleV in ipairs(moduleList) do
    local csvCfg = GetInst("CsvEnterManager"):GetEnterFitCfg(moduleV.moduleName)
    if csvCfg then
      local enterStrID = csvCfg.String
      DebugCsvLoaderLog("UpdateMiniLobbyFrameEnterDisplayByCsvConfig SetText:", GetS(enterStrID))
      moduleV.TextObj:SetText(GetS(enterStrID))
      GetInst("CsvEnterManager"):SetEnterObjTexture(moduleV.ImageObj, moduleV.moduleName)
      if moduleV.moduleName == GameEnum.EnterModule.Homeland then
        g_HaveSocialHallEnter = true
      end
    end
  end
end

function IsMinilobbyFrameFirstShow()
  if getkv("minilobbyFrameShowCount") == 1 then
    return true
  end
  return false
end

function MiniLobbyFramePlayerCenter_OnClick()
  Log("call MiniLobbyFramePlayerCenter_OnClick")
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "PersonInformation", "click")
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyPlayerCenterBtn")
  DoRealNameAuthWithCheck(function()
    local function callback()
      threadpool:notify("newpalyer.showauthbox")
    end
    
    local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(6)
    if adsType and ShowIdentityNameAuthFrame(nil, nil, nil, callback, callback, adsType) then
      threadpool:wait("newpalyer.showauthbox")
    end
  end)
  JumpToPlayerCenter(nil, AccountManager:getUin())
end

function GameHelpFrameClose_OnClick()
  getglobal("GameHelpFrame"):Hide()
end

function SetGameHelpFrame(title, content)
  getglobal("GameHelpFrameTitle"):SetText(title)
  getglobal("GameHelpBoxContent"):SetText(content, 140, 103, 84)
  local lines = getglobal("GameHelpBoxContent"):GetTextLines()
  if lines <= 14 then
    getglobal("GameHelpBoxPlane"):SetSize(890, 370)
  else
    getglobal("GameHelpBoxPlane"):SetSize(890, lines * 27 + 25)
  end
  getglobal("GameHelpBox"):resetOffsetPos()
  getglobal("GameHelpFrame"):Show()
end

function GameHelpFrame_OnShow()
end

function GameHelpFrame_OnHide()
end

function ShowCloseAccountBtn()
  Log("ShowCloseAccountBtn:")
  getglobal("CloseAccountFrameEdit"):Clear()
  getglobal("CloseAccountFrameAgreeBtn"):Disable()
  getglobal("CloseAccountFrameAgreeBtnNormal"):SetGray(true)
  getglobal("CloseAccountFrameAgreeBtnPushedBG"):SetGray(true)
  if IsEnableNewAccountSystem() then
    getglobal("GameSetFrameOtherLayersScrollCloseAccountTitle"):Hide()
    getglobal("GameSetFrameOtherLayersScrollCloseAccountBtn"):Hide()
  else
    getglobal("GameSetFrameOtherLayersScrollCloseAccountTitle"):Show()
    getglobal("GameSetFrameOtherLayersScrollCloseAccountBtn"):Show()
  end
  getglobal("CloseAccountFrameContentText"):SetText(GetS(9222), 61, 69, 70)
end

function OverseaPolisyFrameEdit_OnFinishChar()
  local text = getglobal("CloseAccountFrameEdit"):GetText()
  Log("OverseaPolisyFrameEdit_OnFinishChar: text = " .. text)
  if text == "DELETE" then
    getglobal("CloseAccountFrameAgreeBtn"):Enable()
    getglobal("CloseAccountFrameAgreeBtnNormal"):SetGray(false)
    getglobal("CloseAccountFrameAgreeBtnPushedBG"):SetGray(false)
  else
    getglobal("CloseAccountFrameAgreeBtn"):Disable()
    getglobal("CloseAccountFrameAgreeBtnNormal"):SetGray(true)
    getglobal("CloseAccountFrameAgreeBtnPushedBG"):SetGray(true)
  end
end

function OverseaPolisyFrameEdit_OnFocusLost()
  Log("OverseaPolisyFrameEdit_OnFocusLost:")
  OverseaPolisyFrameEdit_OnFinishChar()
end

function GameSetFrameOtherCloseAccountBtn_OnClick()
  Log("GameSetFrameOtherCloseAccountBtn_OnClick:")
  getglobal("GameSetFrame"):Hide()
  local env = get_game_env()
  if env == 10 then
    getglobal("ForeignCloseAccountFrame"):Show()
  else
    GetInst("UIManager"):Open("Logout", {frameType = 1})
  end
  statisticsGameEvent(10021, "%d", 1)
end

function CloseForeignAccountFrameCloseBtn_OnClick()
  getglobal("ForeignCloseAccountFrame"):Hide()
end

function CloseAccountFrameCloseBtn_OnClick()
  getglobal("CloseAccountFrame"):Hide()
end

function CloseAccountFrame_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(true)
  end
end

function CloseAccountFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(false)
  end
end

function CloseAccountFrameRefuseBtn_OnClick()
  Log("CloseAccountFrameRefuseBtn_OnClick:")
  CloseAccountFrameCloseBtn_OnClick()
  statisticsGameEvent(10021, "%d", 2)
end

function CloseAccountFrameAgreeBtn_OnClick()
  Log("CloseAccountFrameAgreeBtn_OnClick:")
  local text = getglobal("CloseAccountFrameEdit"):GetText()
  if text == "DELETE" then
    if AccountManager.write_off then
      local code = AccountManager:write_off()
      Log("code = " .. code)
      CloseAccountFrameCloseBtn_OnClick()
      MessageBox(26, GetS(9227), function()
        GetClientApp():GameExit(false)
      end)
    end
    statisticsGameEvent(10021, "%d", 3)
  end
end

function MiniLobbyFrameBirthSelect_OnLoad(...)
  local name1 = "MiniLobbyFrameBirthSelectMonthListM"
  local name2 = "MiniLobbyFrameBirthSelectYearListY"
  local base = -11
  local months_btn = {
    GetS(4861),
    GetS(4860),
    GetS(4859),
    GetS(4858),
    GetS(4857),
    GetS(4856),
    GetS(4855),
    GetS(4854),
    GetS(4853),
    GetS(4852),
    GetS(4851),
    GetS(4850)
  }
  for i = 1, 12 do
    getglobal(name1 .. i):SetPoint("bottom", "MiniLobbyFrameBirthSelectMonthListPlane", "bottom", 0, base - 51 * (i - 1))
    getglobal(name1 .. i .. "Num"):SetText(months_btn[i])
  end
  getglobal("MiniLobbyFrameBirthSelectTitle2"):SetText(GetS(4845))
  local base_year = os.date("%Y") - 38
  for i = 1, 40 do
    getglobal(name2 .. i):SetPoint("bottom", "MiniLobbyFrameBirthSelectYearListPlane", "bottom", 0, base - 51 * (i - 1))
    if i == 1 then
      getglobal(name2 .. i .. "Num"):SetText(GetS(4862) .. tostring(base_year))
    else
      getglobal(name2 .. i .. "Num"):SetText(tostring(base_year + i - 2))
    end
  end
end

function BirthSelectOKBtn_OnClick(...)
  local index = 0
  local month_number = {
    GetS(4861),
    GetS(4860),
    GetS(4859),
    GetS(4858),
    GetS(4857),
    GetS(4856),
    GetS(4855),
    GetS(4854),
    GetS(4853),
    GetS(4852),
    GetS(4851),
    GetS(4850)
  }
  local user_birth = {year = 0, month = 0}
  local frame = "MiniLobbyFrameBirthSelect"
  local user_month = getglobal(frame .. "MonthTitleName"):GetText()
  local user_year = getglobal(frame .. "YearTitleName"):GetText()
  if user_year == GetS(4843) or user_month == GetS(4844) then
    local duration = 0.5
    local interval = 0.25
    if not AnimMgr.playing or next(AnimMgr.playing) == nil then
      AnimMgr:playBlink("MiniLobbyFrameBirthSelectYearTitle", duration, interval)
      AnimMgr:playBlink("MiniLobbyFrameBirthSelectMonthTitle", duration, interval)
    end
    return
  else
    for i = 1, 12 do
      if month_number[i] == user_month then
        index = i
        break
      end
    end
    local u_year = tonumber(user_year)
    if u_year == nil then
      user_birth.year = tonumber(os.date("%Y") - 39)
    else
      user_birth.year = u_year
    end
    user_birth.month = tonumber(index)
    if AccountManager.set_user_birthday then
      AccountManager:set_user_birthday(user_birth)
    end
    getglobal("MiniLobbyFrameBirthSelect"):Hide()
  end
end

function MonthSelect_OnClick(...)
  local name = this:GetName()
  if name == "MiniLobbyFrameBirthSelectMonthTitle" then
    getglobal("MiniLobbyFrameBirthSelectMonthList"):setCurOffsetY(-151)
    getglobal("MiniLobbyFrameBirthSelectMonthBar"):SetValue(151)
  elseif name == "MiniLobbyFrameBirthSelectYearTitle" then
    getglobal("MiniLobbyFrameBirthSelectYearList"):setCurOffsetY(-865)
    getglobal("MiniLobbyFrameBirthSelectYearBar"):SetValue(865)
  end
  local parent_name = this:GetParentFrame():GetName()
  if getglobal(name .. "Down"):IsShown() then
    getglobal(name .. "Down"):Hide()
    getglobal(name .. "Up"):Show()
    getglobal(parent_name .. "List"):Show()
    getglobal(parent_name .. "ListBkg"):Show()
    getglobal(parent_name .. "Bar"):Show()
  else
    getglobal(name .. "Up"):Hide()
    getglobal(name .. "Down"):Show()
    getglobal(parent_name .. "List"):Hide()
    getglobal(parent_name .. "ListBkg"):Hide()
    getglobal(parent_name .. "Bar"):Hide()
  end
end

function BirthTime_OnClick(...)
  local name = this:GetName()
  local parent = this:GetParentFrame():GetName()
  local time = getglobal(name .. "Num"):GetText()
  if parent == "MiniLobbyFrameBirthSelectMonthList" then
    getglobal("MiniLobbyFrameBirthSelectMonthTitleName"):SetText(time)
    getglobal(parent):Hide()
    getglobal(parent .. "Bkg"):Hide()
    getglobal("MiniLobbyFrameBirthSelectMonthBar"):Hide()
    getglobal("MiniLobbyFrameBirthSelectMonthTitleDown"):Show()
    getglobal("MiniLobbyFrameBirthSelectMonthTitleUp"):Hide()
  else
    getglobal("MiniLobbyFrameBirthSelectYearTitleName"):SetText(time)
    getglobal(parent):Hide()
    getglobal("MiniLobbyFrameBirthSelectYearBar"):Hide()
    getglobal(parent .. "Bkg"):Hide()
    getglobal("MiniLobbyFrameBirthSelectYearTitleDown"):Show()
    getglobal("MiniLobbyFrameBirthSelectYearTitleUp"):Hide()
  end
end

function MonthBar_OnValueChanged(...)
  local value = this:GetValue()
  local bar = getglobal("MiniLobbyFrameBirthSelectMonthBar")
  if 299 <= value then
    value = 303
    bar:SetValue(value)
  elseif value <= 4 then
    value = 0
    bar:SetValue(value)
  end
  local sliderFrame = getglobal("MiniLobbyFrameBirthSelectMonthList")
  sliderFrame:setCurOffsetY(-value)
end

function YearBar_OnValueChanged(...)
  local value = this:GetValue()
  local bar = getglobal("MiniLobbyFrameBirthSelectYearBar")
  if 1729 <= value then
    value = 1731
    bar:SetValue(value)
  elseif value <= 4 then
    value = 0
    bar:SetValue(value)
  end
  local sliderFrame = getglobal("MiniLobbyFrameBirthSelectYearList")
  sliderFrame:setCurOffsetY(-value)
end

function MonthSlide_OnMouseWheel(...)
  local sliderFrame = getglobal("MiniLobbyFrameBirthSelectMonthList")
  local bar = getglobal("MiniLobbyFrameBirthSelectMonthBar")
  local offsetY = sliderFrame:getCurOffsetY()
  bar:SetValue(-offsetY)
end

function YearSlide_OnMouseWheel(...)
  local sliderFrame = getglobal("MiniLobbyFrameBirthSelectYearList")
  local bar = getglobal("MiniLobbyFrameBirthSelectYearBar")
  local offsetY = sliderFrame:getCurOffsetY()
  bar:SetValue(-offsetY)
end

function MonthSlide_OnClick(...)
end

BreakLawMapControl = {
  BLMapInfo = {},
  m_bHasRequested = false,
  SetBLMapInfo = function(self, info)
    self.BLMapInfo = copy_table(info)
  end,
  GetBLMapInfo = function(self)
    return self.BLMapInfo
  end,
  LoadBreakLawMapInfo = function(self, notuse_cache)
    local blMapInfo = getkv("blMap_info", "blMap_info")
    local version = 0
    if blMapInfo and blMapInfo.version and 0 < blMapInfo.version then
      version = blMapInfo.version
    end
    if self.m_bHasRequested then
      return
    end
    
    function LSetBLMapInfo(ret, usecache)
      self.m_bHasRequested = false
      print("LoadBreakLawMapInfo info", ret)
      if not usecache then
        if not g_HttpMergeData.get_black_map_list then
          g_HttpMergeData.get_black_map_list = {}
        end
        g_HttpMergeData.get_black_map_list.data = ret
        g_HttpMergeData.get_black_map_list.time = os.time()
      end
      if ret and ret.result == 0 then
        setkv("blMap_info", ret, "blMap_info")
        self:SetBLMapInfo(ret)
      else
        print("LSetBLMapInfo result", blMapInfo)
        self:SetBLMapInfo(blMapInfo)
      end
    end
    
    if g_HttpMergeData.get_black_map_list and g_HttpMergeData.get_black_map_list.data and not notuse_cache then
      if type(g_HttpMergeData.get_black_map_list.data) == "string" then
        g_HttpMergeData.get_black_map_list.data = safe_string2table(g_HttpMergeData.get_black_map_list.data)
      end
      LSetBLMapInfo(g_HttpMergeData.get_black_map_list.data)
    else
      local myuin = AccountManager:getUin()
      local url = g_http_root_map .. "miniw/map/?act=get_black_map_list&version=" .. version .. "&" .. http_getS1Map(myuin)
      print("LoadBreakLawMapInfo", url)
      self.m_bHasRequested = true
      ns_http.func.rpc(url, LSetBLMapInfo, nil, nil, true)
    end
  end,
  IsMapBreakLaw = function(self, fromowid)
    local bl = self:VerifyMapID(fromowid)
    return bl and (bl == 1 or bl == 2) or false
  end,
  VerifyMapID = function(self, fromowid)
    local blMapInfo = self.BLMapInfo
    if fromowid and blMapInfo then
      if blMapInfo.wids then
        for k, v in pairs(blMapInfo.wids) do
          if tostring(fromowid) == tostring(k) and 0 < v then
            return 2
          end
        end
      end
      if blMapInfo.checking then
        for k, v in pairs(blMapInfo.checking) do
          if tostring(fromowid) == tostring(k) and 0 < v then
            return 1
          end
        end
      end
    end
    return 0
  end
}
WorksArchiveMsgCheck = {
  isWorksInto = false,
  archindex = 0,
  mapinfo
}

function GoBackInfoFrame()
  JumpToMiniWorks()
  local archindex = WorksArchiveMsgCheck.archindex
  local map = WorksArchiveMsgCheck.mapinfo
  if map then
    local verify = BreakLawMapControl:VerifyMapID(map.owid)
    if verify == 1 then
      ShowGameTips(GetS(10565), 3)
      return
    elseif verify == 2 then
      ShowGameTips(GetS(3636), 3)
      return
    end
  end
  ShowMiniWorksMapDetail(map, {fromUiLabel = CurLabel, fromUiPart = nil})
  MapDownloadReportMgr:SetMiniWorkHomepageSubType(this:GetName())
  local downBtnUI = this:GetName() .. "FuncBtn"
  MiniworkDownBtnReporePostion(downBtnUI, map)
  WorksArchiveMsgCheck.isWorksInto = false
  WorksArchiveMsgCheck.archindex = 0
end

function NewUpdateMiniBeanOrCoin(btnUI)
  Log("NewUpdateMiniBeanOrCoin: btnUI = " .. btnUI)
  local num = 0
  local oldNum = 0
  local uva, font
  if string.find(btnUI, "MiniBean") then
    num = AccountManager:getAccountData():getMiniBean()
    font = getglobal("MiniLobbyFrameTopMiniBeanNum")
    uva = getglobal("MiniLobbyFrameTopMiniBeanUvA")
    if font then
      oldNum = tonumber(font:GetText()) or 0
      font:SetText(num)
    end
  else
    num = AccountManager:getAccountData():getMiniCoin()
    font = getglobal("MiniLobbyFrameTopMiniCoinNum")
    if font then
      oldNum = tonumber(font:GetText()) or 0
      font:SetText(num)
    end
    uva = getglobal("MiniLobbyFrameTopMiniCoinUvA")
    if (0 < oldNum or 0 < num) and oldNum ~= num then
      if num < oldNum then
        activityRechargeRewardMgr:PullMsg()
        ActivityTriggerReportEvent(2003, oldNum - num)
      else
        MiniLog("trigger recharge success")
        ActivityTriggerReportEvent(2004, num - oldNum)
      end
    end
  end
  if IsMiniLobbyShown() and 0 < oldNum and num > oldNum and uva then
    uva:SetUVAnimation(60, false)
  end
end

function ShowTemplateDisplayBtn()
  local apiid = GetClientInfo():GetAppId()
  local game_env = get_game_env()
  if 999 == apiid and 1 == game_env then
    getglobal("MiniLobbyFrameBottomTempDisplayBtn"):Show()
  end
end

function CodeInjectForDebug()
  package.loaded["ui.mobile.codeInjectionDebug"] = nil
  require("ui.mobile.codeInjectionDebug")
end

function MiniLobbyFrameBottomTempDisplayBtn_OnClick()
  GetInst("TemplateDisplayMgr"):Show()
end

function GetAndroidPrivacyShow()
end

function common_activity_box_click(id, fromeStrongPop, entryId)
  local activity_box_clickFunc = {
    [1] = ActivityRoomPrizeDrawBtn_OnClick,
    [2] = ActivityRoomSignBtn_OnClick,
    [3] = AtivityRoomWelfareBtn_OnClick,
    [4] = AtivityRoomTreasuryBtn_OnClick,
    [5] = AtivityRoomRealNameBtn_OnClick,
    [6] = JumpToHomeChest,
    [7] = MiniLobbyFrameNationalDayBtn_OnShow,
    [8] = MiniLobbyNoviceWelfareBtn_OnClick,
    [9] = MiniLobbyFrameFirstRechargeBtn_OnClick,
    [10] = ActivityRoomBirthdayPartyBtn_OnClick,
    [11] = function()
      ClassList.MainV2ActivityCtrl:openH5Activity(11)
    end,
    [12] = function()
      ClassList.MainV2ActivityCtrl:openH5Activity(12)
    end,
    [13] = function()
      ClassList.MainV2ActivityCtrl:openH5Activity(13)
    end,
    [14] = function()
      ClassList.MainV2ActivityCtrl:openH5Activity(14)
    end,
    [15] = function()
      ClassList.MainV2ActivityCtrl:openH5Activity(15)
    end,
    [16] = MiniLobbyNewComeBackBtn_OnClick,
    [17] = MiniLobbyFrameActivityTriggerBtn_OnClick,
    [19] = MiniLobbyFrameMainGuardBtn_OnClick,
    [21] = MiniLobbyFrameTreasureBtn_OnClick,
    [22] = MiniLobbyFrameFestivaBtn_OnClick,
    [26] = MiniLobbyFrameNewYearBtn_OnClick,
    [27] = MiniLobbyFramePvpCompetitionBtn_OnClick,
    [28] = MiniLobbyTreasureActivityBtn_OnClick,
    [29] = MiniLobbyWholeCreateBtn_OnClick,
    [34] = MiniLobbyFrameDouluoBtn_OnClick,
    [1080] = MiniLobbyJumpToStrongPop,
    [1082] = MiniLobbyFrameCommonCompetitionBtn_OnClick,
    [1083] = EnterOwnHomeLand,
    [1084] = function()
      g_jump_ui_switch[33]()
    end,
    [1085] = function(...)
      activityRechargeRewardMgr:OpenCanViewRechargeView(...)
    end,
    [1086] = function()
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.recharge)
    end,
    [1087] = function()
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.preferential)
    end,
    [1088] = function()
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.weapon)
    end,
    [1089] = function()
      GongNengFrameActivityGNBtn_OnClick()
      OpenActivityFrame()
      local frame_name = "LuckSquare"
      local btn_name = frame_name .. "Btn"
      ActivitBtnFunc(frame_name)
      getglobal(btn_name):SetChecked(true)
    end,
    [1090] = function()
      GetInst("MagicForgeActInterface"):openMainView()
      NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.DuanZaoTaiPush)
      NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.DuanZaoTaiPush, true)
    end,
    [1091] = function()
      SocialHallActivityManager:ShowPuzzel()
      NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.PuzzlePush)
      NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.PuzzlePush, true)
    end,
    [1095] = function()
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/guideu1"
      })
      GetInst("MiniUIManager"):OpenUI("MisraDiscountMallMain", "miniui/miniworld/MisraDiscountMall", "MisraDiscountMallAutoGen", {})
      NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.MisiraPush)
      NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.MisiraPush, true)
    end,
    [10000] = MiniLobbyNewNoviceTaskBtn_OnClick,
    [10001] = MiniLobbyNewComeBackBtn_OnClick,
    [10002] = function()
      ClassList.MainV2ActivityCtrl.openEmailBinding()
    end,
    [10003] = function()
      ClassList.MainV2ActivityCtrl.openBP()
    end,
    [10004] = MiniLobbyFrameCenterHomeChest_OnClick,
    [10005] = function()
      ClassList.MainV2ActivityCtrl.openTotalMatch()
    end
  }
  if not id then
    error("invalid activity ID")
    return
  end
  CanViewActivity:StandByClick(id, fromeStrongPop)
  activity_box_clickFunc[id](entryId)
end

ActivityRoomBox = "MiniLobbyFrameTopActivityRoomBox"
ActivityInfo = {
  {
    ID = 1,
    FrameName = "PrizeDrawBtn",
    icon = "",
    clickFunc = function()
      ActivityRoomPrizeDrawBtn_OnClick()
    end
  },
  {
    ID = 2,
    FrameName = "SignBtn",
    icon = "",
    clickFunc = function()
      common_activity_box_click(2)
    end
  },
  {
    ID = 3,
    FrameName = "WelfareBtn",
    icon = "ui://mainV2common/common/icon_new",
    clickFunc = function()
      AtivityRoomWelfareBtn_OnClick()
    end
  },
  {
    ID = 4,
    FrameName = "TreasuryBtn",
    icon = "",
    clickFunc = function()
      AtivityRoomTreasuryBtn_OnClick()
    end
  },
  {
    ID = 5,
    FrameName = "RealNameBtn",
    icon = "",
    clickFunc = function()
      AtivityRoomRealNameBtn_OnClick()
    end
  },
  {
    ID = 6,
    FrameName = "HomelandBtn",
    icon = "ui://mainV2common/common/icon_HomeFruit_cm",
    clickFunc = function()
      JumpToHomeChest()
    end
  },
  {
    ID = 11,
    FrameName = "JumpToH511",
    clickFunc = function()
      GetMainV2LobbyCtrl().activityBarCtrl:openH5Activity(11)
    end
  },
  {
    ID = 12,
    FrameName = "JumpToH512",
    clickFunc = function()
      GetMainV2LobbyCtrl().activityBarCtrl:openH5Activity(12)
    end
  },
  {
    ID = 13,
    FrameName = "JumpToH513",
    clickFunc = function()
      GetMainV2LobbyCtrl().activityBarCtrl:openH5Activity(13)
    end
  },
  {
    ID = 14,
    FrameName = "JumpToH514",
    clickFunc = function()
      GetMainV2LobbyCtrl().activityBarCtrl:openH5Activity(14)
    end
  },
  {
    ID = 15,
    FrameName = "JumpToH515",
    clickFunc = function()
      GetMainV2LobbyCtrl().activityBarCtrl:openH5Activity(15)
    end
  },
  {
    ID = 7,
    FrameName = "NationalDayBtn",
    clickFunc = function()
      MiniLobbyFrameNationalDayBtn_OnClick()
    end,
    showFunc = function()
      MiniLobbyFrameNationalDayBtn_OnShow()
    end
  },
  {
    ID = 19,
    FrameName = "MainGuardBtn",
    clickFunc = function()
      MiniLobbyFrameMainGuardBtn_OnClick()
    end,
    showFunc = function()
      MiniLobbyFrameMainGuardBtn_OnShow()
    end
  },
  {
    ID = 8,
    FrameName = "NoviceWelfareBtn",
    icon = "ui://mainV2common/common/icon_new",
    clickFunc = function()
      MiniLobbyNoviceWelfareBtn_OnClick()
    end
  },
  {
    ID = 9,
    FrameName = "FirstRechargeBtn",
    icon = "",
    clickFunc = function()
      MiniLobbyFrameFirstRechargeBtn_OnClick()
    end
  },
  {
    ID = 10,
    FrameName = "BirthdayPartyBtn",
    clickFunc = function()
      ActivityRoomBirthdayPartyBtn_OnClick()
    end
  },
  {
    ID = 16,
    FrameName = "ComeBackBtn",
    icon = "ui://mainV2common/common/icon_back",
    clickFunc = function()
      MiniLobbyNewComeBackBtn_OnClick()
    end
  },
  {
    ID = 17,
    FrameName = "ActivityTriggerBtn",
    clickFunc = function()
      MiniLobbyFrameActivityTriggerBtn_OnClick()
    end
  },
  {
    ID = 21,
    FrameName = "TreasureBtn",
    icon = "",
    clickFunc = function()
      MiniLobbyFrameTreasureBtn_OnClick()
    end,
    showFunc = function()
      MiniLobbyFrameTreasureBtn_OnShow()
    end
  },
  {
    ID = 22,
    FrameName = "FestivaBtn",
    icon = "icon_return_home",
    clickFunc = function()
      MiniLobbyFrameFestivaBtn_OnClick()
    end,
    showFunc = function()
      MiniLobbyFrameFestivaBtn_OnShow()
    end
  },
  {
    ID = 26,
    FrameName = "NewYearBtn",
    clickFunc = function()
      MiniLobbyFrameNewYearBtn_OnClick()
    end,
    showFunc = function()
      MiniLobbyFrameNewYearBtn_OnShow()
    end
  },
  {
    ID = 27,
    FrameName = "PvpCompetitionBtn",
    icon = "ui://mainV2common/common/icon_pvp",
    clickFunc = function()
      MiniLobbyFramePvpCompetitionBtn_OnClick()
    end,
    showFunc = function()
      MiniLobbyFramePvpCompetitionBtn_OnShow()
    end
  },
  {
    ID = 34,
    FrameName = "DouluoBtn",
    clickFunc = function()
      MiniLobbyFrameDouluoBtn_OnClick()
    end,
    showFunc = function()
      MiniLobbyFrameDouluoBtn_OnShow()
    end
  },
  {
    ID = 28,
    FrameName = "TreasureActivityBtn",
    icon = "ui://mainV2common/common/icon_pack_hall",
    clickFunc = function()
      MiniLobbyTreasureActivityBtn_OnClick()
    end
  },
  {
    ID = 29,
    FrameName = "WholeCreateActivityBtn",
    icon = "ui://mainV2common/common/icon_create_festival",
    clickFunc = function()
      MiniLobbyWholeCreateBtn_OnClick()
    end
  },
  {
    ID = 1080,
    FrameName = "JumpStrongPop",
    icon = "",
    clickFunc = function()
      MiniLobbyJumpToStrongPop()
    end
  },
  {
    ID = 1082,
    FrameName = "CommonCompetitionBtn",
    icon = "",
    clickFunc = function()
      MiniLobbyFrameCommonCompetitionBtn_OnClick()
    end,
    showFunc = function()
      MiniLobbyFrameCommonCompetitionBtn_OnShow()
    end
  },
  {
    ID = 1084,
    FrameName = "AdJumpBtn",
    icon = "",
    clickFunc = function()
      g_jump_ui_switch[33]()
    end
  },
  {
    ID = 1085,
    FrameName = "RechargeBtn",
    icon = "",
    clickFunc = function(...)
      activityRechargeRewardMgr:OpenCanViewRechargeView(...)
    end
  },
  {
    ID = 1083,
    FrameName = "ToHomeScene",
    icon = "",
    clickFunc = function()
      EnterOwnHomeLand()
    end
  },
  {
    ID = 1086,
    FrameName = "ShopRechargeBtn",
    icon = "",
    clickFunc = function()
      common_activity_box_click(1086)
    end
  },
  {
    ID = 1087,
    FrameName = "ShopPreferentialBtn",
    icon = "",
    clickFunc = function()
      common_activity_box_click(1087)
    end
  },
  {
    ID = 1088,
    FrameName = "ShopWeaponBtn",
    icon = "",
    clickFunc = function()
      common_activity_box_click(1088)
    end
  },
  {
    ID = 1089,
    FrameName = "LuckSquareBtn",
    icon = "",
    clickFunc = function()
      common_activity_box_click(1089)
    end
  },
  {
    ID = 1090,
    FrameName = "MagicForgBtn",
    icon = "",
    clickFunc = function()
      common_activity_box_click(1090)
    end
  },
  {
    ID = 1091,
    FrameName = "SocialHallPuzzle",
    icon = "",
    clickFunc = function()
      common_activity_box_click(1091)
    end
  },
  {
    ID = 1095,
    FrameName = "MisraDiscountMall",
    icon = "",
    clickFunc = function()
      common_activity_box_click(1095)
    end
  }
}
local getStatistics = {
  activityid,
  lang,
  uin_own
}
local roomInfo = {
  Frame,
  Icon,
  Name,
  NameBkg,
  nameString,
  PushedIcon
}
local MOVE_TICK = 10
local boxwidth = 0
local FrameTable = {}

function MiniLobbyFrameTopActivityRoomBox_OnLoad()
  this:setUpdateTime(1)
  getStatistics.lang = get_game_lang()
  getglobal("MiniLobbyFrameTopActivityRoomBoxDropDown"):setUpdateTime(0.01)
  getStatistics.uin_own = AccountManager:getUin()
end

function DownloadPicAndSet(icon, url, Frame, pushedIcon)
  if "string" == type(url) and 0 < #url then
    local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
    
    local function downloadFinish()
      local fsize = gFunc_getStdioFileSize(filePath) / 1000
      if 0 < fsize then
        setkv(url, filePath)
        icon:SetTexture(filePath)
        IconFit(icon)
        if pushedIcon then
          pushedIcon:SetTexture(filePath)
          IconFit(pushedIcon)
        end
        Frame:Show()
      end
    end
    
    ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
  end
end

function GetFrame(ID, default)
  local actInfo = ActivityLocalInfoByID(ID) or {}
  if next(actInfo) then
    local frameName = actInfo.FrameName or default or ""
    frameName = ActivityRoomBox .. frameName
    roomInfo.Frame = getglobal(frameName)
    roomInfo.Icon = getglobal(frameName .. "Icon")
    roomInfo.PushedIcon = nil
    if getglobal(frameName .. "PushedIcon") then
      roomInfo.PushedIcon = getglobal(frameName .. "PushedIcon")
    end
    roomInfo.Name = getglobal(frameName .. "Name")
    roomInfo.NameBkg = getglobal(frameName .. "NameBkg")
    roomInfo.ID = ID
    return roomInfo
  end
  return nil
end

function SetFrameV2(ID)
  local bShow = true
  if roomInfo.NameBkg then
    roomInfo.NameBkg:Hide()
  end
  if roomInfo.Name then
    roomInfo.Name:Hide()
  end
  roomInfo.Frame:SetClientID(ID)
  table.insert(MiniLobbyGetFrameTable(), {
    frame = roomInfo.Frame,
    ID = ID
  })
  roomInfo.Frame:Show()
  if ID == 6 and roomInfo.Frame:IsShown() then
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "MyHomeLandFruit", "view")
  end
  if ID == 5 and roomInfo.Frame:IsShown() then
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "RealNameAuthentication", "view")
  end
  return bShow
end

function SetFrame(ID, index)
  local bShow = true
  roomInfo.Frame:SetClientID(ID)
  if action_conf[index].color then
    local red = action_conf[index].color.red
    local blue = action_conf[index].color.blue
    local green = action_conf[index].color.green
    roomInfo.Name:SetColor(red, blue, green)
  end
  if get_game_env() >= 10 then
    if roomInfo.NameBkg then
      roomInfo.NameBkg:Hide()
    end
    if roomInfo.Name then
      roomInfo.Name:Hide()
    end
  end
  if ID == 5 and (AccountSafetyCheck:MiniAutonymCheckState() or get_game_env() >= 10) then
    roomInfo.Frame:Hide()
    bShow = false
  elseif roomInfo.Name then
    table.insert(MiniLobbyGetFrameTable(), {
      frame = roomInfo.Frame,
      ID = ID
    })
    roomInfo.Frame:Show()
    bShow = true
  else
    return false
  end
  if ID == 6 and roomInfo.Frame:IsShown() then
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "MyHomeLandFruit", "view")
  end
  if ID == 5 and roomInfo.Frame:IsShown() then
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "RealNameAuthentication", "view")
  end
  return bShow
end

function SortFrameTable()
  local resultTable = {}
  for _, v in pairs(ActivityInfo) do
    for _, frame in ipairs(MiniLobbyGetFrameTable()) do
      if v.ID == frame.ID then
        table.insert(resultTable, frame)
      end
    end
  end
  print("set framTable is ", resultTable)
  MiniLobbySetFrameTable(resultTable)
end

function InitFrameTable()
  FrameTable = {}
end

function GetRoomInfo()
  return roomInfo
end

function GetStatistics()
  return getStatistics
end

function MiniLobbyGetFrameTable()
  return FrameTable
end

function MiniLobbySetFrameTable(newFrameTable)
  FrameTable = newFrameTable
end

function MiniLobbyFrameTopActivityRoomBox_OnShow()
  RefreshActivityAllIcons()
end

function MiniLobbyFrameTopActivityRoomBox_OnShowV2()
  if not CanViewActivity or not CanViewActivity.activityConfig then
    return
  end
  if not GetInst("MainV2Config"):isUseMainV2() then
    getglobal(ActivityRoomBox):Show()
  end
end

function MiniLobbyFrameDouluoBtn_OnClick()
  GetInst("ActivityDouluoManager"):OpenMainUI()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "MiniDouluo", "click")
end

function MiniLobbyFrameDouluoBtn_OnShow()
  getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnIcon"):Hide()
  getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnUVAnimationTex"):Show()
  getglobal("MiniLobbyFrameTopActivityRoomBoxDouluoBtnUVAnimationTex"):SetUVAnimation(90, true)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "MiniDouluo", "view")
  GetInst("ActivityDouluoManager"):SetActivityIcon()
  GetInst("RedPointManager"):RedPointMiniLobbyDouLuoDaLu()
end

NewComeBackAwardTips = false

function ComeBackBtnRefresh(callBy)
  if not strongPopCheckCanPop:GetPopViewOk() then
    return
  end
  local comebackBtnName = "MiniLobbyFrameTopActivityRoomBoxComeBackBtn"
  local comebackBtn = getglobal(comebackBtnName)
  comebackBtn:Hide()
  local newComeBackBtnUIName = "MiniLobbyFrameTopNewComeBackBtn"
  local newComeBackBtn = getglobal(newComeBackBtnUIName)
  newComeBackBtn:Hide()
  local redTag = getglobal(newComeBackBtnUIName .. "RedTag")
  local rewardCount = getglobal(newComeBackBtnUIName .. "Reward")
  local remainTime = getglobal(newComeBackBtnUIName .. "TaskTime")
  redTag:Hide()
  rewardCount:Hide()
  remainTime:Hide()
  local oldcomeback_status = GetInst("ComeBackSysConfig"):GetCfgByKey("comeback_status")
  local newComeBackRes = GetInst("UserTaskDataManager").NewComeBackMissions
  if newComeBackRes and newComeBackRes.msg then
    if newComeBackRes.msg.old_or_new then
      DisplayNewComeBack(callBy)
    elseif oldcomeback_status then
      DisplayOldComeBack(callBy)
    end
  end
  ActivityRoomBoxSizeRefresh()
  boxwidth = getglobal("MiniLobbyFrameTopActivityRoomBox"):GetWidth()
end

local IsNewComeBackSlapface = true

function CheckNewComeBackSlapface()
  return IsNewComeBackSlapface
end

function SetNewComeBackSlapfaceFinish()
  IsNewComeBackSlapface = false
end

function DisplayNewComeBack(callBy)
  local newComeBackBtnUIName = "MiniLobbyFrameTopNewComeBackBtn"
  local newComeBackBtn = getglobal(newComeBackBtnUIName)
  newComeBackBtn:Show()
  local redTag = getglobal(newComeBackBtnUIName .. "RedTag")
  local rewardCount = getglobal(newComeBackBtnUIName .. "Reward")
  local remainTime = getglobal(newComeBackBtnUIName .. "TaskTime")
  local newComeBackBtnName = getglobal(newComeBackBtnUIName .. "Name")
  if newComeBackBtnName then
    newComeBackBtnName:Show()
  end
  local newComeBackRes = GetInst("UserTaskDataManager").NewComeBackMissions
  local flag = newComeBackRes and newComeBackRes.msg and newComeBackRes.msg.slapface or false
  DebugMissionLog("\229\155\158\230\181\129-\232\181\176\230\150\176\229\155\158\230\181\129 flag=", flag)
  if newComeBackRes.msg.slapface and CheckNewComeBackSlapface() then
    GetInst("UIManager"):Open("NewComeBackFrame")
    SetNewComeBackSlapfaceFinish()
  end
  remainTime:Show()
  remainTime:SetText(GetInst("UserTaskDataManager"):GetRemainTimeStr(newComeBackRes.msg.end_time))
  local tipsBg = getglobal("MiniLobbyFrameTopNewComeBackBtnTipsBg")
  local tipsBgArrow = getglobal("MiniLobbyFrameTopNewComeBackBtnTipsBgArrow")
  local tips = getglobal("MiniLobbyFrameTopNewComeBackBtnTips")
  tipsBg:Hide()
  tipsBgArrow:Hide()
  tips:Hide()
  local hasTips = false
  local canGetRewardCount = GetInst("UserTaskDataManager"):GetNewComeBackCanGetRewardCount()
  if 0 < canGetRewardCount then
    rewardCount:Show()
    rewardCount:SetText(canGetRewardCount)
    redTag:Show()
    hasTips = hasTips or DisplayNewComeBackTips(newComeBackRes.msg.task[7])
  end
  if callBy then
    RecordNewComeBackEntry()
  end
end

function DisplayNewComeBackTips(mission)
  local hasTips = false
  local tipsBg = getglobal("MiniLobbyFrameTopNewComeBackBtnTipsBg")
  local tipsBgArrow = getglobal("MiniLobbyFrameTopNewComeBackBtnTipsBgArrow")
  local tips = getglobal("MiniLobbyFrameTopNewComeBackBtnTips")
  tipsBg:Hide()
  tipsBgArrow:Hide()
  tips:Hide()
  if not getglobal("MiniLobbyFrame"):IsShown() then
    return false
  end
  local text
  local skinTips = getkv("NewComeBackSkinTips") or 0
  local now = getServerTime()
  if mission.target_bonus[1].status == 1 and math.floor(skinTips / 86400) ~= math.floor(now / 86400) then
    text = GetTextByID(50164, "\230\129\173\229\150\156\230\130\168\229\183\178\229\174\140\230\136\144\231\180\175\232\174\161\228\187\187\229\138\161\239\188\140\229\191\171\233\162\134\229\143\150\232\163\133\230\137\174\229\144\167!")
    setkv("NewComeBackSkinTips", now)
  elseif not NewComeBackAwardTips then
    text = GetTextByID(50163, "\232\191\152\230\156\137\229\165\150\229\138\177\229\190\133\233\162\134\229\143\150\229\147\166~")
    NewComeBackAwardTips = true
  end
  print("hanwo>>\230\181\139\232\175\149\229\155\158\230\181\129  text=", text)
  if text then
    tips:SetText(text)
    tips:Show()
    
    local function callback()
      tipsBg:Show()
      tipsBgArrow:Show()
      tips:Show()
      local renderRect = tips:getVirtualRenderRect()
      local renderDesignRect = {
        left = renderRect.m_nLeft / UIFrameMgr:GetScreenScaleX(),
        right = renderRect.m_nRight / UIFrameMgr:GetScreenScaleX(),
        top = renderRect.m_nTop / UIFrameMgr:GetScreenScaleY(),
        bottom = renderRect.m_nBottom / UIFrameMgr:GetScreenScaleY()
      }
      local height = math.abs(renderDesignRect.top - renderDesignRect.bottom)
      local width = math.abs(renderDesignRect.left - renderDesignRect.right)
      print("hanwo>>\230\181\139\232\175\149\229\155\158\230\181\129  height=", height)
      print("hanwo>>\230\181\139\232\175\149\229\155\158\230\181\129  width=", width)
      if height <= 0 then
        height = 135
      end
      tips:SetHeight(height)
      threadpool.delay(this, 5, function()
        tipsBg:Hide()
        tipsBgArrow:Hide()
        tips:Hide()
      end)
    end
    
    local lastTick = GetClientApp():GetFrameCount()
    local count = 200
    threadpool:work(function()
      while 0 < count do
        threadpool:wait(0.01)
        local curTick = GetClientApp():GetFrameCount()
        if curTick > lastTick then
          callback()
          return
        end
        count = count - 1
      end
    end)
    NewComeBackAwardTips = true
    return true
  end
  return hasTips
end

function BindEmailReward_OnClick()
  ShowEmailBindingAwardFrame(true)
  standReportEvent("9999", "MINI_HOMEPAGE_BOTTOM_1", "AccSafe", "click", {
    standby2 = EmailBindingAwardGetBottomRedState()
  })
end

function MiniLobbyFrameBottomEmailBindingAwardShow()
  if EmailBindingAwardClass then
    local config = IDGetAllMarketActivity(EmailBindingAwardClass.maid)
    print("MiniLobbyFrameBottomBindUpShow", config, ns_ma.welfare_config)
    if config and check_apiid_ver_conditions(config) then
      local btn = getglobal("MiniLobbyFrameBottomBindEmailReward")
      local red = getglobal(btn:GetName() .. "RedTag")
      local bindedState = EmailBindingAwardGetBindingState()
      local awardState = EmailBindingAwardGetAwardState()
      print("EmailBindingAwardCtrl awardState: ", awardState)
      EmailBindingAwardClass:SetMaConfig(config)
      if awardState == 6 and AccountManager.getOldBindedReward then
        local code, msg = AccountManager:getOldBindedReward(AccountManager:getUin() or 0)
        if code == ErrorCode.OK then
          ActivityMainCtrl:RequestWelfareRewardData()
        end
      end
      local checkRegisterDay = EmailBindingAwardCheckCondition6(config.register_day)
      if (bindedState == 1 or bindedState == 2 or bindedState == 3) and awardState == 5 or not checkRegisterDay then
        SetBottomBtnShowState("MiniLobbyFrameBottomBindEmailReward", false)
      else
        SetBottomBtnShowState("MiniLobbyFrameBottomBindEmailReward", true)
      end
      if config.popup and config.popup == 1 then
        ShowEmailBindingAwardFrame(true)
      end
      EmailBindingAwardClass:UpdateEmailBindingRedTag()
      standReportEvent("9999", "MINI_HOMEPAGE_BOTTOM_1", "AccSafe", "view", {
        standby2 = EmailBindingAwardGetBottomRedState()
      })
    end
  end
end

local module_res_downloading

function MiniLobbyFrameDownloadAnim(start)
  if start == module_res_downloading then
    return
  end
  local uvanim = getglobal("MiniLobbyFrameBottomDownloadUVAnimationTex")
  if uvanim then
    if start then
      uvanim:SetUVAnimation(300, true)
    else
      uvanim:SetUVAnimation(999999999, true)
    end
  end
  local v2lobby = GetMainV2LobbyCtrl()
  if v2lobby then
    v2lobby:getView():ShowDownloadAnim(start)
  end
  module_res_downloading = start
end

function ShowMiniLobbyBottomDownloadTip(show)
  local tip = getglobal("MiniLobbyFrameBottomDownloadTextTip")
  if show then
    tip:Show()
  else
    tip:Hide()
  end
end

function MiniLobbyFrameBottomDownload_OnClick()
  standReportEvent("9999", "MINI_HOMEPAGE_BOTTOM_1", "Download", "click", {})
  ShowModuleResDownloader({})
  ShowMiniLobbyBottomDownloadTip(false)
end

function ShowModuleResDownloader(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/daily_check_in",
    "miniui/miniworld/common_universe",
    "miniui/miniworld/module_res"
  })
  GetInst("MiniUIManager"):OpenUI("module_res", "miniui/miniworld/module_res", "module_resAutoGen", param)
end

function updateMiniLobbyFrameTopCoinAndBeanPos()
  if GetClientInfo():isApple() and get_game_lang() == gb_enumLang.LANGUAGE_THA then
    getglobal("MiniLobbyFrameTopMiniBeanNum"):SetSize(160, 48)
    getglobal("MiniLobbyFrameTopMiniCoinNum"):SetSize(160, 48)
    getglobal("MiniLobbyFrameTopMiniBeanNum"):SetPoint("center", "MiniLobbyFrameTopMiniBean", "center", 0, 0)
    getglobal("MiniLobbyFrameTopMiniCoinNum"):SetPoint("center", "MiniLobbyFrameTopMiniCoin", "center", 0, 0)
  end
end

local recordOnce = false

function RecordNewComeBackEntry()
  if recordOnce then
    return
  end
  recordOnce = true
  local redDot = GetInst("UserTaskDataManager"):GetNewComeBackCanGetRewardCount() > 0 and 1 or 2
  local newComeBackMissions = GetInst("UserTaskDataManager").NewComeBackMissions
  local interval = (newComeBackMissions and newComeBackMissions.msg and newComeBackMissions.msg.end_time) - getServerTime()
  local remainDay = math.floor((interval or 0) / 86400)
  standReportEvent(9999, "MINI_HOMEPAGE_GAP1", "ReturnSystemEntry", "view", {
    standby1 = redDot,
    standby2 = hasTips and 1 or 2,
    standby3 = remainDay
  })
end

function DisplayOldComeBack(callBy)
  DebugMissionLog("\229\155\158\230\181\129-\232\181\176\230\151\167\229\155\158\230\181\129")
  local comebackBtnName = "MiniLobbyFrameTopActivityRoomBoxComeBackBtn"
  local comebackBtn = getglobal(comebackBtnName)
  comebackBtn:Show()
  if IsOverseasVer() or isAbroadEvn() then
    getglobal(comebackBtnName .. "NameBkg"):Hide()
    getglobal(comebackBtnName .. "Name"):Hide()
  end
  if GetInst("ComeBackSysConfig"):GetCfgByKey("comeback_active") then
    DebugMissionLog("\229\155\158\230\181\129-\230\151\167\229\155\158\230\181\129\230\139\141\232\132\184")
    GetInst("ComeBackSysConfig"):SetCfgByKey("comeback_active", false)
  end
  if callBy then
    standReportEvent(9999, "MINI_HOMEPAGE_TELESCOPICLIST_1", "OldReturnSystemEntry", "view")
  end
end

function ActivityRoomRefresh()
  CanViewActivity:SetUIShow()
  local number = 0
  local ActivityRoomBox = "MiniLobbyFrameTopActivityRoomBox"
  local FrameTable = MiniLobbyGetFrameTable()
  for index = 1, #FrameTable do
    if FrameTable[index] and FrameTable[index].frame:IsShown() then
      if number < CanViewActivity:getMaxCfg() then
        number = number + 1
      else
        FrameTable[index].frame:Hide()
      end
    end
  end
  ComeBackBtnRefresh(true)
  local noviceWelfareBtn = getglobal(ActivityRoomBox .. "NoviceWelfareBtn")
  local noviceWelfareBtnName = getglobal(ActivityRoomBox .. "NoviceWelfareBtnName")
  local noviceWelfareRedTag = getglobal(ActivityRoomBox .. "NoviceWelfareBtnRedTag")
  
  local function checkWelfareSwitch()
    local isHasApiid = true
    local switch_apiids
    if ns_shop_config2 and ns_shop_config2.newplay_welfare then
      switch_apiids = ns_shop_config2.newplay_welfare.switch_apiids_no
    end
    if switch_apiids then
      local finder_ = "," .. GetClientInfo():getApiId() .. ","
      local ret = string.find("," .. switch_apiids .. ",", finder_)
      if ret then
        isHasApiid = false
      end
    end
    return isHasApiid
  end
  
  local isnovice, isShowNoviceWelfare = MiniLobby_IsNoviceWelfare()
  if checkWelfareSwitch() and isShowNoviceWelfare then
    noviceWelfareBtn:Show()
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "NewUserWelfare", "view")
    local now = AccountManager:getSvrTime()
    local redTagTime = getkv("miniLobbyNovice") or 0
    if IsSameDay(now, redTagTime) then
      noviceWelfareRedTag:Hide()
    else
      noviceWelfareRedTag:Show()
    end
    local data = ns_shop_config2.newplay_welfare
    if data then
      if isnovice == 1 then
        if data.title_all then
          noviceWelfareBtnName:SetText(GetS(data.title_all))
        end
      elseif isnovice == 2 and data.title then
        noviceWelfareBtnName:SetText(GetS(data.title))
      end
    end
    if data and data.power and data.power == 1 then
      local now = AccountManager:getSvrTime()
      local uin = AccountManager:getUin()
      local noviceWelfareTime = getkv("noviceWelfare_strongpopup", "noviceWelfare_uin", uin) or 0
      if not IsSameDay(now, noviceWelfareTime) then
        threadpool:delay(1, function()
          if IsMiniLobbyShown() then
            GetInst("UIManager"):Open("noviceWelfare")
            local now_ = AccountManager:getSvrTime()
            if noviceWelfareRedTag:IsShown() then
              noviceWelfareRedTag:Hide()
              setkv("miniLobbyNovice", now_)
            end
            setkv("noviceWelfare_strongpopup", now_, "noviceWelfare_uin", uin)
          end
        end)
      end
    end
  else
    noviceWelfareBtn:Hide()
  end
  local birthdayPartyBtn = getglobal(ActivityRoomBox .. "BirthdayPartyBtn")
  if birthdayPartyBtn then
    if CheckActivityRoomBirthdayPartyBtnShow() then
      standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Birthday", "view")
      birthdayPartyBtn:Show()
      RefreshActivityRoomBirthdayPartyBtn(birthdayPartyBtn)
      RefreshActivityRoomBirthdayPartyBtnRedTagShow(birthdayPartyBtn)
    else
      birthdayPartyBtn:Hide()
    end
  end
  local concertBtn = getglobal(ActivityRoomBox .. "ConcertBtn")
  if concertBtn then
    if CheckActivityRoomConcertBtnShow() then
      standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Concert", "view")
      concertBtn:Show()
      RefreshActivityRoomConcertBtn(concertBtn)
    else
      concertBtn:Hide()
    end
  end
  RefreshActivityRoomMiniBaseDrainageBt()
  RefreshActivityLobbyMiniBaseDownLoaderBtn()
  ActivityRoomBoxSizeRefresh()
  boxwidth = getglobal("MiniLobbyFrameTopActivityRoomBox"):GetWidth()
end

function ActivityRoomBoxSizeRefresh()
  if not getglobal(ActivityRoomBox):IsShown() or not CanViewActivity.canUseCfg then
    return
  end
  local offsetY = -15
  local offsetX = -8
  local number = 0
  if get_game_env() >= 10 then
    offsetY = 1
  end
  local btn
  for key, value in ipairs(CanViewActivity:GetUseCfg()) do
    btn = getglobal(ActivityRoomBox .. value.FrameName)
    if btn and btn:IsShown() then
      btn:SetPoint("right", ActivityRoomBox, "right", offsetX, offsetY)
      offsetX = offsetX - 75
      number = number + 1
    end
  end
  local miniLobbyFrameTopActivity_Num = number
  SetTopActivity_Num(number)
  SetTopActivity_OffsetX(offsetX)
  if miniLobbyFrameTopActivity_Num <= 0 then
    getglobal(ActivityRoomBox):Hide()
  else
    getglobal(ActivityRoomBox):SetSize(30 + 75 * miniLobbyFrameTopActivity_Num, 36)
  end
  MiniLobbyRefreshLeftIconPos()
end

function MiniLobbyFrameTopComeBackBtn_OnClick()
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyReturnSystem")
  standReportEvent(9999, "MINI_HOMEPAGE_TELESCOPICLIST_1", "OldReturnSystemEntry", "click")
  JumpToComeBack(false)
end

function MiniLobbyFrameTopComeBackBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 16})
end

function MiniLobbyNewComeBackBtn_OnClick()
  local redDot = GetInst("UserTaskDataManager"):GetNewComeBackCanGetRewardCount() > 0 and 1 or 2
  local newComeBackMissions = GetInst("UserTaskDataManager").NewComeBackMissions
  local interval = (newComeBackMissions and newComeBackMissions.msg and newComeBackMissions.msg.end_time) - getServerTime()
  local remainDay = math.floor((interval or 0) / 86400)
  standReportEvent(9999, "MINI_HOMEPAGE_GAP1", "ReturnSystemEntry", "click", {
    standby1 = redDot,
    standby2 = 2,
    standby3 = remainDay
  })
  JumpToComeBack(true)
end

function AtivityRoomTemplate_OnClick()
  local id = this:GetClientID()
  local now_ = getServerTime()
  if getglobal("MiniLobbyFrameTopActivityRoomBoxJumpToH5" .. id .. "RedTag"):IsShown() then
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id, button_state = "1"})
    getglobal("MiniLobbyFrameTopActivityRoomBoxJumpToH5" .. id .. "RedTag"):Hide()
  else
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id, button_state = "0"})
  end
  common_activity_box_click(tonumber(id))
  getStatistics.activityid = id
  statisticsGameEventNew(820, getStatistics.activityid, getStatistics.lang)
end

function ActivityRoomPrizeDrawBtn_OnClick()
  GetInst("UIManager"):Open("Shop", {entryType = 0, tabType = 8})
  local ID = this:GetClientID()
  local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  shopCtrl:ChangeTab(shopCtrl.define.tabType.gashaponExpensive)
  local actInfo = ActivityLocalInfoByID(ID) or {}
  local frameName = actInfo.FrameName or ""
  frameName = ActivityRoomBox .. frameName
  local redtag = getglobal(frameName .. "RedTag")
  if redtag and redtag:IsShown() then
    redtag:Hide()
  end
  getStatistics.activityid = ID
  statisticsGameEventNew(820, getStatistics.activityid, getStatistics.lang)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = ID})
end

function ActivityRoomPrizeDrawBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 1})
end

function ActivityRoomSignBtn_OnClick()
  getglobal("ActivityMainFrame"):Show()
  ActivityMainFrame:TypeBtnOnClick(2)
  local frame_name = "LoginReward"
  local btn_name = frame_name .. "Btn"
  ActivitBtnFunc(frame_name)
  MiniLog("ActivitBtnFunc invoke")
  getglobal(btn_name):SetChecked(true)
  local ID = this:GetClientID()
  getStatistics.activityid = ID
  statisticsGameEventNew(820, getStatistics.activityid, getStatistics.lang)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = ID})
end

function ActivityRoomSignBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 2})
end

function AtivityRoomWelfareBtn_OnClick()
  if not CanViewMarketActivityMgr.taskCfg then
    return
  end
  getglobal("ActivityMainFrame"):Show()
  ActivityMainFrame:TypeBtnOnClick(3)
  local ID = this:GetClientID()
  getStatistics.activityid = ID
  statisticsGameEventNew(820, getStatistics.activityid, getStatistics.lang)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = ID})
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.WelfarePush)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.WelfarePush, true)
end

function AtivityRoomWelfareBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 3})
end

function AtivityRoomTreasuryBtn_OnClick()
  OpenActivityFrame()
  ActivitBtnFunc("MiniTreasury")
  press_btn("MiniTreasuryBtn")
  local ID = this:GetParent():GetClientID()
  getStatistics.activityid = ID
  statisticsGameEventNew(820, getStatistics.activityid, getStatistics.lang)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = ID})
end

function AtivityRoomTreasuryBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 4})
end

function AtivityRoomRealNameBtn_OnClick()
  local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(10)
  if adsType then
    ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType, true)
  else
    ShowIdentityNameAuthFrame()
  end
  local ID = this:GetClientID()
  getStatistics.activityid = ID
  statisticsGameEventNew(820, getStatistics.activityid, getStatistics.lang)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "RealNameAuthentication", "click")
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = ID})
end

function AtivityRoomHomelandBtn_OnClick()
  local id = this:GetClientID()
  local actInfo = ActivityLocalInfoByID(id) or {}
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  local frameName = actInfo.FrameName or ""
  frameName = ActivityRoomBox .. frameName
  local redtag = getglobal(frameName .. "RedTag")
  if redtag and redtag:IsShown() then
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "MyHomeLandFruit", "click", {button_state = "1"})
    redtag:Hide()
    local now_ = getServerTime()
    setkv("activity" .. id .. "time", now_, "activity" .. id, GetStatistics().uin_own)
    setkv("MiniLobbyFrameHomelandRedTag", getServerNow())
  else
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "MyHomeLandFruit", "click", {button_state = "0"})
  end
  GetInst("MinilobbyPupTextMgr"):OnTipsHide("HomelandBtnTextTip")
  JumpToHomeChest()
end

function AtivityRoomHomelandBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 6})
end

function MiniLobbyFrameTopDropDown_OnClick()
  local room = getglobal("MiniLobbyFrameTopActivityRoomBox")
  local icon1 = getglobal("MiniLobbyFrameTopActivityRoomBoxDropDownIcon1")
  local icon2 = getglobal("MiniLobbyFrameTopActivityRoomBoxDropDownIcon2")
  if icon1:IsShown() then
    icon1:Hide()
    icon2:Show()
  else
    icon2:Hide()
    icon1:Show()
  end
  boxwidth = getglobal("MiniLobbyFrameTopActivityRoomBox"):GetWidth()
  local edge = UIFrameMgr:GetScreenEdge()
  local scale = UIFrameMgr:GetScreenScaleX()
  boxwidth = boxwidth + edge / scale
end

function MiniLobbyFrameTopDropDown_OnUpdate()
  local icon1 = getglobal("MiniLobbyFrameTopActivityRoomBoxDropDownIcon1")
  local room = getglobal("MiniLobbyFrameTopActivityRoomBox")
  local posx = room:GetAnchorOffsetX()
  if icon1:IsShown() then
    if 0 < posx then
      posx = posx - MOVE_TICK
      if posx < 0 then
        posx = 0
      end
      room:SetAnchorOffset(posx, 93)
    end
  elseif posx < boxwidth - 36 then
    posx = posx + MOVE_TICK
    if posx > boxwidth - 36 then
      posx = boxwidth - 36
    end
    room:SetAnchorOffset(posx, 93)
  end
end

function ReNameRegisterServiceListeners()
  if AccountManager and type(AccountManager.service) == "table" then
    AccountManager.service:listento("renameresult.update", OnReNameUpdate)
  end
end

function OnReNameUpdate(data)
  if data and data.result then
    if AccountManager.data_update then
      AccountManager:data_update()
    end
    PEC_RefleshNick(data)
    local isReview = tonumber(data.result) == 3
    PEC_ShowRenameReviewUI(isReview)
    PEC_RefreshNewHomePage()
  end
end

function ShopRefreshRegisterServiceListeners()
  if AccountManager and type(AccountManager.service) == "table" then
    AccountManager.service:listento("refresh_item_notify", OnShopRefreshUpdate)
  end
end

function OnShopRefreshUpdate(data)
  local refreshList = {}
  if data and data.items_list then
    for key, value in pairs(data.items_list) do
      local itemId = value.id or value.itemid
      local itemDef = ItemDefCsv:get(itemId)
      if itemDef and itemDef.ShowType > 0 then
        refreshList[itemDef.ShowType] = itemDef.ShowType
      end
    end
  end
  for key, value in pairs(refreshList) do
    if key == 1 then
      local code = AccountManager:data_update()
      local skinLab = GetInst("UIManager"):GetCtrl("ShopSkinLib")
      if skinLab then
        skinLab.model:OrganizeSkinListData()
        skinLab:RefreshForUseSkin()
        skinLab:RefreshForBuySkin()
      end
    elseif key == 2 then
    elseif key == 3 then
      local function refreshCall()
        local skinLab = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
        
        if skinLab then
          skinLab:RefreshForUseSkin()
        end
      end
      
      local ShopServiceInst = GetInst("ShopService")
      ShopServiceInst:ReqOwnedPartInfo(refreshCall)
    elseif key == 6 then
      local function refreshCall()
        if if_show_shop_weaponStyle() then
          if GetInst("UIManager"):GetCtrl("ShopWeapon") then
            GetInst("UIManager"):GetCtrl("ShopWeapon"):UpdateWeaponListView()
          end
        elseif GetInst("UIManager"):GetCtrl("ShopCustomSkinLib") then
          GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):UpdateWeaponListView()
        end
      end
      
      GetInst("ShopService"):ReqAllWeaponSkin(refreshCall)
    elseif key == 9 then
      local function refreshCall()
        local ShopSprayPaint = GetInst("UIManager"):GetCtrl("ShopSprayPaint")
        
        if ShopSprayPaint then
          ShopSprayPaint:UpdateListview()
        end
      end
      
      GetInst("ShopPaintDataManager"):RequestOwnedInfo(true, refreshCall)
    end
  end
end

local minilobbyStandReportEventTable = {
  MINI_HOMEPAGE_TOP_1 = {
    PersonInformation = "MiniLobbyFrameTopRoleInfo",
    MiniBeanTopUp = "MiniLobbyFrameTopMiniBean",
    MiniCoinTopUp = "MiniLobbyFrameTopMiniCoin",
    Privilege = "MiniLobbyFrameTopChannelRewardBtn",
    Activity = "MiniLobbyFrameTopActivity",
    Email = "MiniLobbyFrameTopMail",
    Setting = "MiniLobbyFrameTopSetting"
  },
  MINI_HOMEPAGE_MAINFUNCTION_1 = {
    StartGame = "MiniLobbyFrameCenterLocalMap",
    WorkShop = "MiniLobbyFrameCenterMiniWorks",
    MutiplayerLobby = "MiniLobbyFrameCenterMultiplayer",
    MyHomeland = "MiniLobbyFrameCenterHomeChest"
  },
  MINI_HOMEPAGE_ANNOUNCEMENT_1 = {
    Announcement = "MiniLobbyFrameBottomNotice"
  },
  MINI_HOMEPAGE_BOTTOM_1 = {
    WiFiCheck = "MiniLobbyFrameBottomShrink",
    Competition = "MiniLobbyFrameBottomMatch",
    Subscription = "MiniLobbyFrameBottomSubscribe",
    Community = "MiniLobbyFrameBottomCommunity",
    Shop = "MiniLobbyFrameBottomShop",
    Friend = "MiniLobbyFrameBottomBuddy",
    ResourceShop = "MiniLobbyFrameCenterResourceShopBt"
  }
}

function MiniLobbyStandReportViewEvent()
  local event = "view"
  for cID, oTable in pairs(minilobbyStandReportEventTable) do
    MiniLobbyStandReportSingleEvent(cID, "-", event)
    for oID, frameName in pairs(oTable) do
      if IsUIFrameShown(frameName) then
        MiniLobbyStandReportSingleEvent(cID, oID, event)
      end
    end
  end
end

function MiniLobbyStandReportSingleEvent(cID, oID, event)
  local sID = "9999"
  local eventTb
  standReportEvent(sID, cID, oID, event, eventTb)
end

function MiniLobbyFrameCenterMiniWorksResourceShopBt_OnClick()
  if IsStandAloneMode() then
    return
  end
  statisticsGameEventNew(1113, 1)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyResources")
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_BOTTOM_1", "ResourceShop", "click")
  GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromLobby)
  local ret = OpenResShop({isFromLobby = true})
  if ret then
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
    if not ctrl then
      GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
      GetInst("UIManager"):Close("ResourceCenter")
    end
    local frame = getglobal("ResourceShop")
    if frame and not frame:IsShown() then
      frame:Show()
    end
  end
end

function MiniLobbyFrameCenterMiniWorksResourceShopBt_OnMouseDown()
  local pic = getglobal("MiniLobbyFrameCenterResourceShopBtPic")
  if pic then
    pic:SetSize(70, 70)
  end
  local txt = getglobal("MiniLobbyFrameCenterResourceShopBtText")
  if txt then
    txt:SetPoint("top", "MiniLobbyFrameCenterResourceShopBt", "top", 0, 40)
  end
end

function MiniLobbyFrameCenterMiniWorksResourceShopBt_OnMouseUp()
  local pic = getglobal("MiniLobbyFrameCenterResourceShopBtPic")
  if pic then
    pic:SetSize(70, 80)
  end
  local txt = getglobal("MiniLobbyFrameCenterResourceShopBtText")
  if txt then
    txt:SetPoint("top", "MiniLobbyFrameCenterResourceShopBt", "top", 0, 45)
  end
end

function MiniLobbyNoviceWelfareBtn_OnClick()
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  local noviceWelfareRedTag = getglobal("MiniLobbyFrameTopActivityRoomBoxNoviceWelfareBtnRedTag")
  if noviceWelfareRedTag:IsShown() then
    noviceWelfareRedTag:Hide()
    local now = getServerTime()
    setkv("miniLobbyNovice", now)
  end
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "NewUserWelfare", "click")
  GetInst("UIManager"):Open("noviceWelfare")
end

function MiniLobbyNoviceWelfareBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 8})
end

function MiniLobby_IsNoviceWelfare()
  local isnovice = 0
  local isShowNoviceWelfare = false
  if ns_shop_config2 and ns_shop_config2.newplay_welfare then
    local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
    local now = getServerTime()
    local HOUR24 = 86400
    local start_time = 0
    local end_time = 0
    ns_shop_config2.newplay_welfare.apiids = nil
    if check_apiid_ver_conditions(ns_shop_config2.newplay_welfare) and MiniLobby_CheckNoviceWelfare_NewAppIDs() then
      if createTime < MiniLobby_NoviceWelfare_GetStartTime() then
        isnovice = 1
        start_time = MiniLobby_GetTodayTimeStamp(MiniLobby_NoviceWelfare_GetStartTime())
      elseif createTime >= MiniLobby_NoviceWelfare_GetStartTime() then
        isnovice = 2
        start_time = MiniLobby_GetTodayTimeStamp(createTime)
      end
      end_time = start_time + MiniLobby_NoviceWelfare_GetDays() * HOUR24
      if now >= start_time and now <= end_time then
        isShowNoviceWelfare = true
      else
        isShowNoviceWelfare = false
      end
    else
      isShowNoviceWelfare = false
    end
  end
  return isnovice, isShowNoviceWelfare
end

local NoviceTaskParam = {}
NoviceTaskParam.bNeedBubbleTips = false
NoviceTaskParam.day = nil
NoviceTaskParam.hasReward = nil

function MiniLobbyNoviceTaskBtn_Show(bshow, param)
  getglobal("MiniLobbyFrameTopNoviceTaskBtn"):Hide()
  if bshow then
    param = param or {}
    if not param.activateTime or not param.durationTime then
      return
    end
    local nextday = os.date("*t", param.activateTime + 86400)
    local nextday_morrning = os.time({
      day = nextday.day,
      month = nextday.month,
      year = nextday.year,
      hour = 0,
      minute = 0,
      second = 0
    })
    local task_deadline = nextday_morrning + param.durationTime
    local day = (task_deadline - os.time()) / 86400
    if 1 <= day then
      local strFmt = GetTextByID(50152, "\229\137\169\228\189\153%s\229\164\169")
      getglobal("MiniLobbyFrameTopNoviceTaskBtnTaskTime"):SetText(string.format(strFmt, math.floor(day)))
    else
      local hours = (task_deadline - os.time()) / 3600
      local strFmt = GetTextByID(50153, "\229\137\169\228\189\153%s\229\176\143\230\151\182")
      getglobal("MiniLobbyFrameTopNoviceTaskBtnTaskTime"):SetText(string.format(strFmt, math.ceil(hours)))
    end
    NoviceTaskParam.day = day
    if not getglobal("MiniLobbyFrameTopNoviceTaskBtn"):IsShown() then
      local m_param = {}
      m_param.standby1 = param.hasReward and 1 or 0
      m_param.standby2 = math.floor(day)
      print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161[MiniLobbyNoviceTaskBtn_Show]\230\140\137\233\146\174\230\155\157\229\133\137")
      standReportEvent("9999", "MINI_HOMEPAGE_GAP1", "NoviceTaskEntry", "view", m_param)
    end
    getglobal("MiniLobbyFrameTopNoviceTaskBtn"):Show()
    if not param.hasReward then
      MiniLobbyNoviceTask_ShowRewardRedTag(false)
    else
      MiniLobbyNoviceTask_ShowRewardRedTag(true)
      NoviceTaskParam.bNeedBubbleTips = true
      if getglobal("MiniLobbyFrame"):IsShown() then
        MiniLobbyNoviceTaskBtn_OnShow()
      end
    end
    Global_NovicePailian_ABTest()
  end
end

function MiniLobbyNoviceTaskBtn_OnShow()
  if NoviceTaskParam.bNeedBubbleTips then
    local ret, param = GetInst("UserTaskInterface"):CheckOpenNoviceTask()
    if ret and param.hasReward then
      MiniLobbyNoviceTask_ShowRewardBubbleTips(true)
      threadpool:work(function()
        threadpool:wait(3)
        MiniLobbyNoviceTask_ShowRewardBubbleTips(false)
        NoviceTaskParam.bNeedBubbleTips = false
      end)
    end
  end
end

local Global_NoviceTask_Cache = -1

function MiniLobbyNoviceTaskBtn_OnClick()
  Global_OpenNoviceTask()
  MiniLobbyNoviceTask_ShowRewardBubbleTips(false)
  local param = {}
  param.standby1 = getglobal("MiniLobbyFrameTopNoviceTaskBtnRedTag"):IsShown() and 1 or 0
  NoviceTaskParam = GetNoviceTaskParam()
  if NoviceTaskParam.day then
    param.standby2 = math.floor(NoviceTaskParam.day)
  end
  standReportEvent("9999", "MINI_HOMEPAGE_GAP1", "NoviceTaskEntry", "click", param)
end

function MiniLobbyNoviceTask_ShowRewardRedTag(bshow)
  if not bshow then
    getglobal("MiniLobbyFrameTopNoviceTaskBtnRedTag"):Hide()
  else
    getglobal("MiniLobbyFrameTopNoviceTaskBtnRedTag"):Show()
  end
end

function MiniLobbyNoviceTask_ShowRewardBubbleTips(bshow)
  if not bshow then
    getglobal("MiniLobbyFrameTopNoviceTaskBtnTipBg"):Hide()
    getglobal("MiniLobbyFrameTopNoviceTaskBtnTipBgArrow"):Hide()
    getglobal("MiniLobbyFrameTopNoviceTaskBtnTip"):Hide()
  else
    getglobal("MiniLobbyFrameTopNoviceTaskBtnTipBg"):Show()
    getglobal("MiniLobbyFrameTopNoviceTaskBtnTipBgArrow"):Show()
    getglobal("MiniLobbyFrameTopNoviceTaskBtnTip"):Show()
  end
end

function MiniLobbyNewNoviceTaskBtn_OnClick()
  local taskdata = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  if not taskdata then
    return
  end
  if GetInst("UserTaskDataManager").data.NewNoviceTaskData.notice_flag == 0 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_universe",
      "miniui/miniworld/newNoviceTask",
      "miniui/miniworld/c_newNoviceTask"
    })
    GetInst("MiniUIManager"):OpenUI("skin_try_on", "miniui/miniworld/newNoviceTask", "skin_try_onAutoGen")
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_universe",
    "miniui/miniworld/newNoviceTask",
    "miniui/miniworld/c_newNoviceTask"
  })
  GetInst("MiniUIManager"):OpenUI("NewNoviceTaskLanding", "miniui/miniworld/newNoviceTask", "NewNoviceTaskLandingAutoGen")
  local redDot = 2
  local interval = taskdata.notice_end_time - getServerTime()
  local remainDay = math.floor(interval / 86400)
  if remainDay < 1 then
    remainDay = 0
  end
  if taskdata.final_award_status == 1 or GetInst("UserTaskDataManager"):GetNewNoviceTaskByStatus(1) then
    redDot = 1
  end
  standReportEvent("9999", "MINI_HOMEPAGE_GAP1", "NoviceTaskEntry2", "click", {standby1 = redDot, standby3 = remainDay})
end

function MiniLobbyNewNoviceTaskBtn_OnShow()
  local redDot = 2
  local taskdata = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  if not taskdata or not taskdata.notice_end_time then
    return
  end
  local interval = taskdata.notice_end_time - getServerTime()
  if taskdata.notice_flag == 1 and interval <= 0 then
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtn"):Hide()
    MiniLobbyRefreshLeftIconPos()
    return
  end
  local remainDay = math.floor(interval / 86400)
  if remainDay < 1 then
    remainDay = 0
  end
  if taskdata and taskdata.final_award_status == 1 then
    redDot = 1
  elseif GetInst("UserTaskDataManager"):GetNewNoviceTaskByStatus(1) then
    redDot = 1
  end
  MiniLobbyNewNoviceTaskBtnCheckBubble()
  standReportEvent("9999", "MINI_HOMEPAGE_GAP1", "NoviceTaskEntry2", "view", {standby1 = redDot, standby3 = remainDay})
  getglobal("MiniLobbyFrameTopNewNoviceTaskBtnIcon"):SetUVAnimation(60, true)
end

function MiniLobbyNewNoviceTaskBtnCheckBubble()
  local taskdata = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  if not taskdata then
    return
  end
  if getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips2"):IsShown() then
    return
  end
  local box = getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBg")
  local text = getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips")
  if taskdata and taskdata.final_award_status == 1 and not taskdata.flag1 then
    taskdata.flag1 = true
    MiniLobbyNewNoviceTask_ShowRewardBubbleTips(true)
    box:Hide()
    threadpool:work(function()
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips"):SetText(GetS(1001207))
      MiniLobbyNewNoviceTask_DelayTick2FixTextBoundingBox(text, box)
      threadpool:wait(3)
      MiniLobbyNewNoviceTask_ShowRewardBubbleTips(false)
    end)
  elseif GetInst("UserTaskDataManager"):GetNewNoviceTaskByStatus(1) and not taskdata.flag2 then
    taskdata.flag2 = true
    MiniLobbyNewNoviceTask_ShowRewardBubbleTips(true)
    box:Hide()
    threadpool:work(function()
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips"):SetText(GetS(1001208))
      MiniLobbyNewNoviceTask_DelayTick2FixTextBoundingBox(text, box)
      threadpool:wait(3)
      MiniLobbyNewNoviceTask_ShowRewardBubbleTips(false)
    end)
  elseif taskdata.notice_flag == 0 and not taskdata.flag3 then
    taskdata.flag3 = true
    MiniLobbyNewNoviceTask_ShowRewardBubbleTips(true)
    box:Hide()
    threadpool:work(function()
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips"):SetText(GetS(1001207))
      MiniLobbyNewNoviceTask_DelayTick2FixTextBoundingBox(text, box)
      threadpool:wait(3)
      MiniLobbyNewNoviceTask_ShowRewardBubbleTips(false)
    end)
  end
end

function MiniLobbyNewNoviceTask_DelayTick2FixTextBoundingBox(text, box)
  local function callback()
    if text:IsShown() then
      MiniLobbyNewNoviceTask_FixTextBoundingBoxRelation(text, box, ltOffsetX, ltOffsetY, rbOffsetX, rbOffsetY)
    end
  end
  
  local lastTick = GetClientApp():GetFrameCount()
  local count = 100
  threadpool:work(function()
    while 0 < count do
      threadpool:wait(0.01)
      local curTick = GetClientApp():GetFrameCount()
      if curTick > lastTick then
        callback()
        return
      end
      count = count - 1
    end
  end)
end

function MiniLobbyNewNoviceTask_FixTextBoundingBoxRelation(text, box)
  local ltOffsetX = -8
  local ltOffsetY = -8
  local rbOffsetX = 8
  local rbOffsetY = 8
  local renderRect = text:getVirtualRenderRect()
  local absRect = text:getAbsRect()
  local renderDesignRect = {
    left = renderRect.m_nLeft / UIFrameMgr:GetScreenScaleX(),
    right = renderRect.m_nRight / UIFrameMgr:GetScreenScaleX(),
    top = renderRect.m_nTop / UIFrameMgr:GetScreenScaleY(),
    bottom = renderRect.m_nBottom / UIFrameMgr:GetScreenScaleY()
  }
  local absDesignRect = {
    left = absRect.m_nLeft / UIFrameMgr:GetScreenScaleX(),
    right = absRect.m_nRight / UIFrameMgr:GetScreenScaleX(),
    top = absRect.m_nTop / UIFrameMgr:GetScreenScaleY(),
    bottom = absRect.m_nBottom / UIFrameMgr:GetScreenScaleY()
  }
  local designOffset = absDesignRect.right - renderDesignRect.right
  if 30 < designOffset then
    rbOffsetX = rbOffsetX + (designOffset - 30)
    ltOffsetX = ltOffsetX - (designOffset - 30)
  end
  box:SetAnchorOffsetByIndex(ltOffsetX + renderDesignRect.left - absDesignRect.left, ltOffsetY + renderDesignRect.top - absDesignRect.top, 1)
  box:SetAnchorOffsetByIndex(rbOffsetX + renderDesignRect.right - absDesignRect.right, rbOffsetY + renderDesignRect.bottom - absDesignRect.bottom, 0)
  box:Show()
end

function MiniLobbyNewNoviceTask_ShowRewardBubbleTips(bshow)
  if not bshow then
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBg"):Hide()
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBgArrow"):Hide()
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips"):Hide()
  else
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBg"):Show()
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBgArrow"):Show()
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips"):Show()
  end
end

function RefreshMiniLobbyNewNoviceTaskBtn()
  local taskdata = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  if taskdata.tasks then
    if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2() then
      local ctrl = GetMainV2LobbyCtrl()
      if not ctrl then
        DebugV2LobbyLog("[RefreshMiniLobbyAccountBindBtn]\229\164\167\229\142\133ctrl\230\156\170\229\136\157\229\167\139\229\140\150")
        return
      end
      if not ctrl.activityBarCtrl then
        DebugV2LobbyLog("[RefreshMiniLobbyAccountBindBtn]\229\164\167\229\142\133activityBarCtrl\230\156\170\229\136\157\229\167\139\229\140\150")
        return
      end
      ctrl.activityBarCtrl:RefreshNoviceTask()
      ctrl.activityBarCtrl:updateActivity()
      return
    end
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtn"):Show()
    RefreshNewNoviceTaskBtnRedTag()
    MiniLobbyRefreshLeftIconPos()
    if GetInst("UserTaskDataManager").data.NewNoviceTaskData.notice_flag == 1 then
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTaskTime"):SetText(GetS(1001224) .. GetInst("UserTaskDataManager"):GetRemainTimeStr(taskdata.notice_end_time))
    else
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTaskTime"):SetText("")
    end
  else
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtn"):Hide()
  end
end

function RefreshNewNoviceTaskBtnRedTag()
  if GetInst("MainV2Config"):isUseMainV2() then
    return
  end
  local taskdata = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  if not taskdata or not taskdata.tasks then
    return
  end
  local rewardCount = 0
  for k, v in pairs(taskdata.tasks) do
    if v.status == 1 then
      rewardCount = rewardCount + 1
    end
  end
  if taskdata.final_award_status == 1 then
    rewardCount = rewardCount + 1
  end
  if 0 < rewardCount then
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnRedTag"):Show()
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnReward"):SetText(rewardCount)
  else
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnRedTag"):Hide()
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtnReward"):SetText("")
  end
end

function RefreshNewNoviceTaskBubbleTips()
end

function MiniLobby_CheckNoviceWelfare_NewAppIDs()
  local hasNewApiid = false
  local new_apiids
  if ns_shop_config2 and ns_shop_config2.newplay_welfare then
    new_apiids = ns_shop_config2.newplay_welfare.new_apiids
  end
  if new_apiids then
    local finder_ = "," .. GetClientInfo():GetAppId() .. ","
    local ret = string.find("," .. new_apiids .. ",", finder_)
    if ret then
      hasNewApiid = true
    end
  end
  return hasNewApiid
end

function MiniLobby_NoviceWelfare_GetStartTime()
  local curApiId = GetClientInfo():GetAppId()
  if ns_shop_config2.newplay_welfare.new_apiid_cfg and ns_shop_config2.newplay_welfare.new_apiid_cfg[curApiId] then
    return ns_shop_config2.newplay_welfare.new_apiid_cfg[curApiId].starttime or 0
  end
  return ns_shop_config2.newplay_welfare.default_starttime or 0
end

function MiniLobby_NoviceWelfare_GetDays()
  local curApiId = GetClientInfo():GetAppId()
  if ns_shop_config2.newplay_welfare.new_apiid_cfg and ns_shop_config2.newplay_welfare.new_apiid_cfg[curApiId] then
    return ns_shop_config2.newplay_welfare.new_apiid_cfg[curApiId].days or 0
  end
  return ns_shop_config2.newplay_welfare.days or 0
end

function MiniLobby_GetLimitSkinDiscount()
  local limitDiscountData
  if ns_shop_config2 and ns_shop_config2.newplay_welfare then
    limitDiscountData = ns_shop_config2.newplay_welfare.skin_discount
  end
  return limitDiscountData
end

function MiniLobby_FindLimitSkinDiscount(skinid)
  local discount = 0
  local days = 0
  local startTime = 0
  local endTime = 0
  local islimitDicount = false
  local isnovice = 0
  isnovice, islimitDicount = MiniLobby_IsNoviceWelfare()
  local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  local curTime = AccountManager:getSvrTime()
  if islimitDicount then
    if isnovice == 1 then
      startTime = MiniLobby_GetTodayTimeStamp(MiniLobby_NoviceWelfare_GetStartTime())
    elseif isnovice == 2 then
      startTime = MiniLobby_GetTodayTimeStamp(createTime)
    end
    local limitDiscountData = MiniLobby_GetLimitSkinDiscount()
    if limitDiscountData then
      for i = 1, #limitDiscountData do
        local skinTab = limitDiscountData[i]
        if skinTab[1] == skinid then
          endTime = startTime + skinTab[3] * 86400
          local leftTime = endTime - curTime
          if 0 < leftTime then
            discount = skinTab[2]
            days = skinTab[3]
          end
        end
      end
    end
  end
  return discount, days, startTime
end

function MiniLobby_GetTodayTimeStamp(curTime)
  local cDateCurrectTime = os.date("*t", curTime)
  local cDateTodayTime = os.time({
    year = cDateCurrectTime.year,
    month = cDateCurrectTime.month,
    day = cDateCurrectTime.day,
    hour = 0,
    min = 0,
    sec = 0
  })
  return cDateTodayTime
end

function MiniLobbyFrameTopActivityRoomBox_OnUpdate()
  MiniLobby_CheckNoviceWelfareIsExpire()
end

function MiniLobby_CheckNoviceWelfareIsExpire()
  local noviceWelfareBtn = getglobal("MiniLobbyFrameTopActivityRoomBoxNoviceWelfareBtn")
  if noviceWelfareBtn:IsShown() and ns_shop_config2 and ns_shop_config2.newplay_welfare then
    local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
    local now = getServerTime()
    local start_time = 0
    local end_time = 0
    local cDateCurrectTime = 0
    if createTime < MiniLobby_NoviceWelfare_GetStartTime() then
      cDateCurrectTime = os.date("*t", MiniLobby_NoviceWelfare_GetStartTime())
    elseif createTime >= MiniLobby_NoviceWelfare_GetStartTime() then
      cDateCurrectTime = os.date("*t", createTime)
    end
    start_time = os.time({
      year = cDateCurrectTime.year,
      month = cDateCurrectTime.month,
      day = cDateCurrectTime.day,
      hour = 0,
      min = 0,
      sec = 0
    })
    end_time = start_time + MiniLobby_NoviceWelfare_GetDays() * 86400
    if now > end_time then
      RefreshActivityAllIcons()
    end
  end
end

function MiniLobbyFrameNewUIDemo_OnClick()
  Log("new UI cpp demo click")
  if gFunc_IsNewMiniUIEnable and gFunc_IsNewMiniUIEnable() and gFunc_ShowNewUIDemo then
    Log("new UI cpp demo show")
    gFunc_ShowNewUIDemo()
  end
end

function MiniLobbyFrameNewUIDemoLua_OnClick()
  Log("new UI lua demo click")
  if gFunc_IsNewMiniUIEnable and gFunc_IsNewMiniUIEnable() then
    Log("new UI lua demo show")
    GetInst("MiniUISceneMgr"):loadScene("MenuScene", {})
    HideMiniLobby()
  end
end

function MiniLobbyFrame_ReqFirstRechargeStatus()
  if if_show_first_pay() and newfirstrecharge_status.isShowRenew and newfirstrecharge_status.rechargeType == nil then
    GetInst("ShopService"):ReqFirstRechargeStatus(function(ret)
      if ret and ret.ret == ErrorCode.OK then
        local charge_status = {
          rechargeType = ret.type,
          first_charge_status = ret.first_charge_status,
          second_charge_status = ret.second_charge_status,
          amount = ret.amount,
          isShowRenew = true
        }
        newfirstrecharge_status = charge_status
        MiniLobbyFrame_ShowFirstRechargeBtn(charge_status)
      end
    end)
  end
end

function MiniLobbyFrameFirstRechargeBtn_OnClick()
  local firstRechargeRedTag = getglobal("MiniLobbyFrameTopActivityRoomBoxFirstRechargeBtnRedTag")
  if newfirstrecharge_status and next(newfirstrecharge_status) and newfirstrecharge_status.rechargeType ~= nil then
    local isPayed = false
    if newfirstrecharge_status.rechargeType == 0 and newfirstrecharge_status.first_charge_status ~= 0 or newfirstrecharge_status.rechargeType == 1 and newfirstrecharge_status.second_charge_status ~= 0 then
      isPayed = true
    end
    if not isPayed and firstRechargeRedTag:IsShown() then
      firstRechargeRedTag:Hide()
      local now = getServerTime()
      setkv("miniLobbyFirstRechargeRedTag", now)
    end
    GetInst("UIManager"):Open("ShopFirstRecharge")
  else
    GetInst("ShopService"):ReqFirstRechargeStatus(function(ret)
      if ret and ret.ret == ErrorCode.OK then
        local charge_status = {
          rechargeType = ret.type,
          first_charge_status = ret.first_charge_status,
          second_charge_status = ret.second_charge_status,
          amount = ret.amount,
          isShowRenew = true
        }
        newfirstrecharge_status = charge_status
        local isPayed = false
        if charge_status.rechargeType == 0 and charge_status.first_charge_status ~= 0 or charge_status.rechargeType == 1 and charge_status.second_charge_status ~= 0 then
          isPayed = true
        end
        if not isPayed and firstRechargeRedTag:IsShown() then
          firstRechargeRedTag:Hide()
          local now = getServerTime()
          setkv("miniLobbyFirstRechargeRedTag", now)
        end
        GetInst("UIManager"):Open("ShopFirstRecharge")
      end
    end)
  end
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "ExclusiveReward", "click")
end

function MiniLobbyFrameFirstRechargeBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 9})
end

function MiniLobbyFrame_HideFirstRechargeBtn()
  local firstRechargeBtn = getglobal("MiniLobbyFrameTopActivityRoomBoxFirstRechargeBtn")
  firstRechargeBtn:Hide()
  ActivityRoomRefresh()
end

function MiniLobbyFrame_ShowFirstRechargeBtn(charge_status, switchAccount)
  if charge_status.rechargeType == nil or charge_status.isShowRenew == false then
    return
  end
  local firstRechargeBtn = getglobal("MiniLobbyFrameTopActivityRoomBoxFirstRechargeBtn")
  local firstRechargeRedTag = getglobal("MiniLobbyFrameTopActivityRoomBoxFirstRechargeBtnRedTag")
  if charge_status.second_charge_status ~= 2 then
    if switchAccount then
      ActivityRoomRefresh()
    end
    firstRechargeBtn:Show()
    ActivityRoomBoxSizeRefresh()
    local isPayed = false
    local isRecieveAward = false
    if charge_status.rechargeType == 0 and charge_status.first_charge_status ~= 0 or charge_status.rechargeType == 1 and charge_status.second_charge_status ~= 0 then
      isPayed = true
    end
    if charge_status.rechargeType == 0 and charge_status.first_charge_status == 1 or charge_status.rechargeType == 1 and charge_status.second_charge_status == 1 then
      isRecieveAward = true
    end
    if isPayed then
      if isRecieveAward then
        firstRechargeRedTag:Show()
      else
        firstRechargeRedTag:Hide()
      end
    else
      local now = AccountManager:getSvrTime()
      local redTagTime = getkv("miniLobbyFirstRechargeRedTag") or 0
      if AccountManager:isSameWeek(now, redTagTime) then
        firstRechargeRedTag:Hide()
      else
        firstRechargeRedTag:Show()
      end
    end
    if miniLobbyFrameTopActivity_Num <= 0 then
      getglobal("MiniLobbyFrameTopActivityRoomBox"):Hide()
    else
      getglobal("MiniLobbyFrameTopActivityRoomBox"):SetSize(30 + 75 * miniLobbyFrameTopActivity_Num, 36)
      boxwidth = getglobal("MiniLobbyFrameTopActivityRoomBox"):GetWidth()
    end
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "ExclusiveReward", "view")
  else
    firstRechargeBtn:Hide()
    if switchAccount then
      ActivityRoomRefresh()
    end
  end
end

function ActivityLocalInfoByID(id)
  for _, value in pairs(ActivityInfo) do
    if id == value.ID then
      return value
    end
  end
  return {}
end

function RefreshActivityAllIcons()
  ActivityRoomRefresh()
  MiniLobbyFrame_ShowFirstRechargeBtn(newfirstrecharge_status)
end

function CheckActivityRoomConcertBtnShow()
  return false
end

function RefreshActivityRoomConcertBtn(bt)
  if not bt then
    return
  end
  GetFrame(nil, "ConcertBtn")
  local iconUrl = ""
  if ActivityConcertMgr then
    iconUrl = ActivityConcertMgr:GetIconUrl()
  end
  if roomInfo.Name then
    roomInfo.Name:SetText(ActivityConcertMgr:GetIconName())
  end
  DownloadPicAndSet(roomInfo.Icon, iconUrl, roomInfo.Frame, roomInfo.PushedIcon)
end

function ActivityRoomConcertBtn_OnClick()
  local concertBtn = this
  if concertBtn and concertBtn:IsShown() and ActivityConcertMgr then
    ActivityConcertMgr:ShowActivityPaper()
  end
end

function ActivityRoomConcertBtn_OnShow()
  getglobal("MiniLobbyFrameTopActivityRoomBoxConcertBtnIcon"):Hide()
  getglobal("MiniLobbyFrameTopActivityRoomBoxConcertBtnUVAnimationTex"):Show()
  getglobal("MiniLobbyFrameTopActivityRoomBoxConcertBtnUVAnimationTex"):SetUVAnimation(40, true)
end

function CheckActivityRoomBirthdayPartyBtnShow()
  return BirthdayPartyMgr and BirthdayPartyMgr:IsSwitch()
end

function RefreshActivityRoomBirthdayPartyBtn(bt)
  if not bt then
    return
  end
  GetFrame(nil, "BirthdayPartyBtn")
  local iconUrl = ""
  if BirthdayPartyMgr then
    iconUrl = BirthdayPartyMgr:GetPartyConfig().icon or ""
  end
  DownloadPicAndSet(roomInfo.Icon, iconUrl, roomInfo.Frame, roomInfo.PushedIcon)
end

function RefreshActivityRoomBirthdayPartyBtnRedTagShow(bt)
  if not bt then
    return
  end
  local bShow = BirthdayPartyMgr:GetIconRedTagShow() or false
  local redTag = getglobal(bt:GetName() .. "RedTag")
  if redTag then
    bShow = bShow or false
    if bShow and not redTag:IsShown() then
      redTag:Show()
    elseif not bShow and redTag:IsShown() then
      redTag:Hide()
    end
  end
end

function ActivityRoomBirthdayPartyBtn_OnClick()
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  local birthdayPartyBtn = this
  if birthdayPartyBtn and birthdayPartyBtn:IsShown() and BirthdayPartyMgr then
    standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Birthday", "click")
    local bShow = BirthdayPartyMgr:ShowRightView()
    local bRedTagShow = BirthdayPartyMgr:GetIconRedTagShow() or false
    if bShow and bRedTagShow then
      BirthdayPartyMgr:SetIconRedTagShow(false)
      BirthdayPartyMgr:SetBirhDayIconRedTime()
      RefreshActivityRoomBirthdayPartyBtnRedTagShow(birthdayPartyBtn)
      local delayTime = BirthdayPartyMgr:GetPartyConfig().red_day or 0
      BirthdayPartyMgr:RemoveThreadDelay(1)
      local gid = threadpool:delay(delayTime, function()
        BirthdayPartyMgr:SetIconRedTagShow(true)
        RefreshActivityRoomBirthdayPartyBtnRedTagShow(birthdayPartyBtn)
      end)
      BirthdayPartyMgr:SetThreadDelayID(1, gid)
    end
  end
end

function ActivityRoomBirthdayPartyBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 10})
end

function MiniLobbyFrameWholePeopleCreateBtn_OnClick()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Creative2021", "click")
  local checkVersion
  if action_conf and #action_conf > 0 then
    for index = 1, #action_conf do
      if action_conf[index].id and action_conf[index].id == 7 then
        checkVersion = action_conf[index].check_version
      end
    end
  end
  if not checkVersion then
    ShowGameTips(GetS(41474), 3)
    return
  end
  local checkVersionNumber = GetClientInfo():clientVersionFromStr(checkVersion)
  local gameVersion = LuaInterface:getCltVersion()
  if checkVersionNumber > gameVersion then
    ShowGameTips(GetS(110001), 3)
    return
  end
  local id = this:GetClientID()
  local actInfo = ActivityLocalInfoByID(id) or {}
  local frameName = actInfo.FrameName or ""
  frameName = ActivityRoomBox .. frameName
  local redtag = getglobal(frameName .. "RedTag")
  if redtag and redtag:IsShown() then
    redtag:Hide()
    local now_ = getServerTime()
    setkv("activity" .. id .. "time", now_, "activity" .. id, getStatistics.uin_own)
  end
  GetInst("UIManager"):Open("CreatorFestival")
end

function MiniLobbyFrameMainGuardBtn_OnClick()
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Guard2021", "click")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/signin",
    "miniui/miniworld/c_activity"
  })
  GetInst("MiniUIManager"):OpenUI("main_guard", "miniui/miniworld/signin", "main_guardAutoGen")
end

function MiniLobbyFrameMainGuardBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Guard2021", "view")
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 19})
  GetInst("MainGuardManager"):init()
end

function MiniLobbyFrameNationalDayBtn_OnClick()
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Garden2021", "click")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activitychinesestyle",
    "miniui/miniworld/c_activity"
  })
  GetInst("MiniUIManager"):OpenUI("main", "miniui/miniworld/activitychinesestyle", "MiniUINationalDayMain")
end

function MiniLobbyFrameNationalDayBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 7})
  standReportEvent("9802", "NATIONAL_DAY_TOP", "", "view")
end

function MiniLobbyFrameWholePeopleCreateBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Creative2021", "view")
end

function MiniLobbyFrameTreasureBtn_OnClick()
  GetInst("countryTreasureDataMgr"):InitPlayerData()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Reprint2021", "click")
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
end

function MiniLobbyFrameTreasureBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Reprint2021", "view")
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 21})
end

function MiniLobbyFrameFestivaBtn_OnClick()
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Carnival2021", "click")
  GetInst("MiNiMusicFestivalService"):OpenUI()
end

function MiniLobbyFrameFestivaBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 22})
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Carnival2021", "view")
  getglobal("MiniLobbyFrameTopActivityRoomBoxFestivaBtnIcon"):Hide()
  getglobal("MiniLobbyFrameTopActivityRoomBoxFestivaBtnUVAnimationTex"):Show()
  getglobal("MiniLobbyFrameTopActivityRoomBoxFestivaBtnUVAnimationTex"):SetUVAnimation(40, true)
end

function MiniLobbyFrame_TryToDressUpCreateRoleGift()
  local needToDressUp = getkv("need_to_dressup_createrolegift")
  local giftid = getkv("need_to_dressup_createrolegift_id")
  local ret
  if needToDressUp ~= nil then
    if needToDressUp == 1 then
      ret = AccountManager:avatar_seat_use(1)
      local seatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(1)
      if seatInfo and seatInfo.def and seatInfo.def.ts then
        setkv("seatInfo_ts_createrole" .. AccountManager:getUin(), seatInfo.def.ts)
      end
    elseif needToDressUp == 2 then
      ret = AccountManager:useRoleSkinModel(giftid)
    elseif needToDressUp == 3 then
      ret = AccountManager:avatar_seat_use(1)
    end
    print("TryToDressUpCreateRoleGift ret:", ret)
    if ret == true or ret == 0 then
      setkv("need_to_dressup_createrolegift", nil)
      setkv("need_to_dressup_createrolegift_id", nil)
      return true
    else
      ShowGameTips(GetS(3865))
    end
  end
  return false
end

function MiniLobbyFrame_RoleNickNameProtect()
  local resultNickName = AccountManager:getNickName()
  if resultNickName == nil or string.len(resultNickName) == 0 then
    print("albert comfirmSettings requestModifyRole fail nickName result ==", tostring(resultNickName))
    local name2 = getkv("protectNickName")
    if name2 then
      LoginManager.protectNickName = name2
    end
    if LoginManager.protectNickName and LoginManager.protectNickName ~= "" then
      print("albert MiniLobbyFrame_RoleNickNameProtect retry requestModifyRole", LoginManager.protectNickName)
      local result = AccountManager:requestModifyRole(LoginManager.protectNickName, 2, 0)
      DebugGuideLog("[MiniLobbyFrame_RoleNickNameProtect]result=", result)
    end
  end
end

function MiniLobbyFrameActivityTriggerBtn_OnClick()
  local id = this:GetClientID()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "click", {cid = id})
  standReportEvent(9999, "MINI_HOMEPAGE_TELESCOPICLIST_1", "Surprise", "click")
  CheckActivityTriggerEntranceIsShow(true)
end

function MiniLobbyFrameActivityTriggerBtn_OnShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "activity_event", "view", {cid = 17})
end

function ShowActivityTriggerMainFrame(ret, isClick)
  if not getglobal("MiniLobbyFrame"):IsShown() then
    return
  end
  local isShow = false
  if ret and ret.ret == 0 then
    if ret.data and next(ret.data) then
      if isClick and not ClientCurGame:isInGame() then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/common_comp",
          "miniui/miniworld/c_activity"
        })
        GetInst("MiniUIManager"):OpenUI("main_avtivitytigger", "miniui/miniworld/activitytrigger", "ActivityTriggerMain", ret.data)
      else
        local index, count = 0, 0
        if CheckActivityTriggerPackageList then
          local list = CheckActivityTriggerPackageList
          for key, value in pairs(ret.data) do
            count = count + 1
            for i = 1, #list do
              if list[i] and list[i].id and key == list[i].id then
                index = index + 1
                break
              end
            end
          end
        end
        if (index ~= count or CheckActivityTriggerPackageList == nil) and not ClientCurGame:isInGame() then
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/common",
            "miniui/miniworld/common_comp",
            "miniui/miniworld/c_activity"
          })
          GetInst("MiniUIManager"):OpenUI("main_avtivitytigger", "miniui/miniworld/activitytrigger", "ActivityTriggerMain", ret.data)
        end
      end
      isShow = true
      local i, info = 0, {}
      for key, value in pairs(ret.data) do
        i = i + 1
        info[i] = {id = key, timer = value}
      end
      table.sort(info, function(a, b)
        return a.timer < b.timer
      end)
      CheckActivityTriggerPackageList = info
    else
      CheckActivityTriggerPackageList = nil
    end
  else
    CheckActivityTriggerPackageList = nil
  end
  local ActivityTriggerBtn = getglobal("MiniLobbyFrameTopActivityRoomBoxActivityTriggerBtn")
  if ActivityTriggerBtn then
    if isShow then
      ActivityTriggerBtn:Show()
      standReportEvent(9999, "MINI_HOMEPAGE_TELESCOPICLIST_1", "Surprise", "view")
    else
      ActivityTriggerBtn:Hide()
    end
    ActivityRoomBoxSizeRefresh()
  end
end

function CheckActivityTriggerEntranceIsShow(isClick)
  threadpool:work(function()
    if not ns_shop_config2 or not ns_shop_config2.Pushactivity then
      return
    end
    if not check_apiid_ver_conditions(ns_shop_config2.Pushactivity) then
      return
    end
    if not ns_shop_config2.Pushactivity.switch == 1 then
      return
    end
    if isClick then
      ShowLoadLoopFrame(true, "CheckActivityTriggerEntranceIsShow business?act=pushactivity_gift_query_new")
    end
    local url = g_http_root .. "/miniw/business?"
    local reqParams = {
      act = "pushactivity_gift_query_new"
    }
    local paramStr, md5 = http_getParamMD5(reqParams)
    url = url .. paramStr .. "&md5=" .. md5
    ns_http.func.rpc(url, function(ret)
      if isClick then
        ShowLoadLoopFrame(false)
      end
      ShowActivityTriggerMainFrame(ret, isClick)
    end, nil, nil, true, true)
  end)
end

function ActivityTriggerReportEvent(eventId, value, id)
  threadpool:work(function()
    if not CheckActivityTriggerConfigEventContent(eventId) then
      return
    end
    local url = g_http_root .. "/miniw/business?"
    local reqParams = {
      act = "pushactivity_event_update_new",
      event = eventId,
      value = value,
      param_id = id or 0
    }
    local paramStr, md5 = http_getParamMD5(reqParams)
    url = url .. paramStr .. "&md5=" .. md5
    ns_http.func.rpc(url, function(ret)
    end, nil, nil, true, true)
  end)
end

function GetActivityTriggerConfigByIndex(index)
  if ns_shop_config2 and ns_shop_config2.Pushactivity and ns_shop_config2.Pushactivity.switch == 1 and check_apiid_ver_conditions(ns_shop_config2.Pushactivity) and index and ns_shop_config2.Pushactivity.gift_list then
    return copy_table(ns_shop_config2.Pushactivity.gift_list[index])
  end
  return nil
end

function CheckActivityTriggerConfigEventContent(eventid, id)
  local enabled = false
  if ns_shop_config2 and ns_shop_config2.Pushactivity and ns_shop_config2.Pushactivity.event_list then
    local eventList = ns_shop_config2.Pushactivity.event_list[eventid]
    if eventList then
      if id then
        for index, value in ipairs(eventList) do
          if value.id and value.id[id] then
            enabled = true
            break
          end
        end
      else
        enabled = true
      end
    end
  end
  return enabled
end

function GetActivityTriggerConfig(param)
  if ns_shop_config2 and ns_shop_config2.Pushactivity and ns_shop_config2.Pushactivity.switch == 1 and check_apiid_ver_conditions(ns_shop_config2.Pushactivity) then
    return ns_shop_config2.Pushactivity[param]
  end
  return nil
end

function ActivityTriggerOnLineTimeReport()
  if ActivityTriggerOnLineTimeReportTimer then
    threadpool:kick(ActivityTriggerOnLineTimeReportTimer)
    ActivityTriggerOnLineTimeReportTimer = nil
  end
  ActivityTriggerOnLineTimeReportTimer = threadpool:work(function()
    local interval = 600
    while true do
      threadpool:wait(interval)
      if AccountManager.get_time_since_online then
        ActivityTriggerReportEvent(1002, interval)
      end
    end
  end)
end

function NationalDayOnlineCnt()
  threadpool:work(function()
    local cnt = 1
    while true do
      if #GetInst("UserTaskDataManager").nationalDayMissions > 0 then
        local inCompleteTask = GetInst("UserTaskDataManager"):GetInCompleteNationalMission(22)
        if not inCompleteTask then
          return
        end
        if 60 <= cnt then
          local param = {}
          param.event = 22
          GetInst("UserTaskDataManager"):ReqNationalMissionEvent(param)
          cnt = 0
        end
        cnt = cnt + 1
      end
      threadpool:wait(1)
    end
  end)
end

function InitWeekSign()
  GetInst("activity_home_patService"):Init()
end

function GetActivityRoomMiniBaseDrainageBtSwitch(sceneStr)
  local bShow = false
  if ns_version and ns_version.mini_base_drainage_cfg and ns_version.mini_base_drainage_cfg[sceneStr] then
    bShow = check_apiid_ver_conditions(ns_version.mini_base_drainage_cfg[sceneStr])
  end
  print("GetActivityRoomMiniBaseDrainageBtSwitch mini_base_drainage_cfg", ns_version.mini_base_drainage_cfg or {})
  return bShow
end

function GetActivityRoomMiniBaseDrainageBtIcon()
  local textureRes = "icon_prize_b"
  local curTime = AccountManager:getSvrTime() or os.time()
  local tb = os.date("*t", curTime)
  if not AccountManager or not AccountManager.get_week_day then
    return
  end
  local wday = AccountManager:get_week_day(tonumber(tb.wday))
  if wday and 1 == wday % 2 then
    textureRes = "icon_prize_g"
  end
  return textureRes
end

function RefreshActivityRoomMiniBaseDrainageBt()
  local miniBaseBtName = "MiniLobbyFrameTopMiniBaseDrainageBtn"
  local miniBaseBt = getglobal(miniBaseBtName)
  if not miniBaseBt then
    return
  end
  local bShow = GetActivityRoomMiniBaseDrainageBtSwitch("lobby")
  if bShow then
    miniBaseBt:Show()
    MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TELESCOPICLIST_1", "SkinReward", "view")
  else
    miniBaseBt:Hide()
  end
  local Icon = getglobal(miniBaseBtName .. "Icon")
  local textureRes = GetActivityRoomMiniBaseDrainageBtIcon()
  if Icon and textureRes then
    Icon:SetTexUV(textureRes)
  end
end

function MiniLobbyMiniBaseDrainageBtn_OnClick(src)
  src = src or 1
  local bShow = GetActivityRoomMiniBaseDrainageBtSwitch(src == 2 and "game" or "lobby")
  if bShow and ns_version.mini_base_drainage_cfg.http then
    local jumpHttp = ns_version.mini_base_drainage_cfg.http or ""
    if src == 1 then
      jumpHttp = jumpHttp .. "?from=home"
    elseif src == 2 then
      jumpHttp = jumpHttp .. "?from=detail"
    end
    open_http_link(jumpHttp, "posting")
    if src == 2 then
      standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "SkinReward", "view")
    else
      MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TELESCOPICLIST_1", "SkinReward", "click")
    end
  end
end

function MiniLobbyMiniBaseDownloadManagerBtn_OnClick()
end

function RefreshActivityLobbyMiniBaseDownLoaderBtn()
end

function MiniLobbyRefreshLeftIconPos()
  local leftIconBts = {
    getglobal("MiniLobbyFrameTopNoviceTaskBtn"),
    getglobal("MiniLobbyFrameTopNewNoviceTaskBtn"),
    getglobal("MiniLobbyFrameTopNewComeBackBtn"),
    getglobal("MiniLobbyFrameTopMiniBaseDrainageBtn")
  }
  local posX = -10
  for index = 1, #leftIconBts do
    if leftIconBts[index] and leftIconBts[index]:IsShown() then
      leftIconBts[index]:SetPoint("right", "MiniLobbyFrameTopActivityRoomBox", "left", posX, -17)
      posX = posX - leftIconBts[index]:GetWidth() - 15
    end
  end
end

function UpLoadPressureResult()
  if not GetClientInfo():isAndroid() then
    return
  end
  local uploadData
  threadpool:work(function()
    uploadData = InvocationBuilder():setClassName("org/appplay/lib/GameBaseActivity"):setMethodName("getPressureData"):setSignature("()Ljava/lang/String;"):build():invokeStatic():getString()
    if uploadData then
      local https_header = "Content-Type: application/json;charset:utf-8"
      
      local function resultCallback(ret)
      end
      
      ns_http.func.rpc_do_http_post(upload_url, resultCallback, nil, uploadData, https_header)
    end
  end)
end

function CheckWeekendGiftPopUp()
  local code, info = AccountManager:realname_get_age()
  if code == ErrorCode.OK and info.age and info.age < 18 then
  else
    return
  end
  WeekendGiftReqGiftStatus(function(retstr)
    ShowLoadLoopFrame(false)
    local ret = safe_string2table(retstr)
    if ret.ret == 0 then
      GetInst("WeekendGiftDataMgr"):OnDataCallback(ret.msg)
    else
      return
    end
    local time = AccountManager:getSvrTime()
    local w = tonumber(os.date("%w", time))
    local h = tonumber(os.date("%H", time))
    if (w == 5 or w == 6 or w == 0) and 20 <= h and h < 22 then
      local popUpTime = tonumber(getkv("weekendgiftpopup") or "0")
      if IsSameDay(popUpTime, time) then
        return
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/weekend_package",
        "miniui/miniworld/c_weekend_package"
      })
      GetInst("MiniUIManager"):OpenUI("WeekendGift", "miniui/miniworld/weekend_package", "WeekendGiftAutoGen", {from = "popup"})
      setkv("weekendgiftpopup", time)
    end
  end)
end

function CheckNewNoviceTask()
  if strongPopCheckCanPop:CheckCanPopNewerTask() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_universe",
      "miniui/miniworld/newNoviceTask",
      "miniui/miniworld/c_newNoviceTask"
    })
    GetInst("MiniUIManager"):OpenUI("skin_try_on", "miniui/miniworld/newNoviceTask", "skin_try_onAutoGen")
  end
end

function GetTopActivity_Num()
  return miniLobbyFrameTopActivity_Num
end

function SetTopActivity_Num(value)
  miniLobbyFrameTopActivity_Num = value
end

function GetTopActivity_OffsetX()
  return miniLobbyFrameTopActivity_OffsetX
end

function SetTopActivity_OffsetX(value)
  miniLobbyFrameTopActivity_OffsetX = value
end

function SetNoviceTaskParam(val)
  NoviceTaskParam = val
end

function GetNoviceTaskParam()
  return NoviceTaskParam
end

function Global_OpenNoviceTask(entry)
  entry = entry or 1
  local status = GetInst("UserTaskDataManager"):GetNoviceTaskPailianStatus()
  if status ~= 0 then
    print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-[Global_OpenNoviceTask]\230\137\147\229\188\128\230\150\176\230\137\139\228\187\187\229\138\161 entry:", entry)
    if ActivityMainCtrl.def and ActivityMainCtrl.def.type.novicetask then
      MiniLobbyFrameTopActivity_OnClick(ActivityMainCtrl.def.type.novicetask)
    end
    standReportEvent("21", "NOVICE_CONTENT", "", "view", {standby1 = entry})
  else
    print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-[Global_OpenNoviceTask]\230\137\147\229\188\128\230\150\176\230\137\139\228\187\187\229\138\161-\230\149\176\230\141\174\230\156\170\229\136\157\229\167\139\229\140\150 entry:", entry)
    Global_NoviceTask_Cache = entry
  end
end

function Check_NoviceTask_Cache()
  if 0 < Global_NoviceTask_Cache then
    print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-[Check_NoviceTask_Cache]\230\150\176\230\137\139\228\187\187\229\138\161\230\149\176\230\141\174\230\157\165\228\186\134 entry:", Global_NoviceTask_Cache)
    Global_OpenNoviceTask(Global_NoviceTask_Cache)
    Global_NoviceTask_Cache = -1
  end
end

Is_OpenPailian = false
Is_EnGame = false

function Global_NovicePailian_ABTest()
  if false == GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
    print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161 \230\150\176\230\137\139\229\188\149\229\175\188\230\156\170\230\137\167\232\161\140\229\174\140\239\188\140\228\184\141\229\188\185\230\150\176\230\137\139\228\187\187\229\138\161\230\139\141\232\132\184")
    return
  end
  local ignoreUIs = {
    "lobbyMapArchiveList",
    "MiniWorksFrame",
    "Shop",
    "RoomFrame",
    "FriendFrame",
    "PlayerExhibitionCenter"
  }
  for i, uiName in ipairs(ignoreUIs) do
    if getglobal(uiName) and getglobal(uiName):IsShown() then
      print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-[Global_NovicePailian_ABTest]\229\189\147\229\137\141\230\152\190\231\164\186\231\154\132\229\166\130\230\158\156\228\184\141\230\152\175\229\164\167\229\142\133\239\188\140\229\136\153\228\184\141\229\129\154\230\150\176\230\137\139\230\139\141\232\132\184ABTest")
      return
    end
  end
  local status = GetInst("UserTaskDataManager"):GetNoviceTaskPailianStatus()
  print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-[Global_NovicePailian_ABTest]\230\139\141\232\132\184AB\230\181\139\232\175\149\231\138\182\230\128\129 status:", status)
  if status == 1 then
    if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() and ActivityMainCtrl.AddNoviceTask then
      ActivityMainCtrl:AddNoviceTask()
    end
  elseif status == 2 then
    if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() and ActivityMainCtrl.AddNoviceTask then
      print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-\230\150\176\229\162\158tab")
      ActivityMainCtrl:AddNoviceTask()
    end
    local saveValue = getkv("ShowNoviceTaskPanel")
    print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161 ShowNoviceTaskPanel:", saveValue)
    if saveValue and saveValue == 1 then
      if true == Is_EnGame then
        print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-\230\184\184\230\136\143\228\184\173\228\184\141\230\137\147\229\188\128\230\150\176\230\137\139\230\139\141\232\132\184")
        return
      else
        setkv("ShowNoviceTaskPanel", 2)
      end
      print("hanwo>>\230\150\176\230\137\139\228\187\187\229\138\161-\230\150\176\230\137\139\230\139\141\232\132\184")
      Is_OpenPailian = true
      ActivityMainCtrl:SelectType(ActivityMainCtrl.def.type.novicetask)
      if ActivityMainCtrl.view then
        TemplateTabBtn2_SetState(ActivityMainCtrl.view.tabInfo, ActivityMainCtrl.def.type.novicetask)
      end
      Global_OpenNoviceTask(2)
    elseif ActivityMainCtrl.view then
      TemplateTabBtn2_SetState(ActivityMainCtrl.view.tabInfo, ActivityMainCtrl.def.type.novicetask)
    end
  elseif getglobal("MiniLobbyFrameTop") and getglobal("MiniLobbyFrameTop"):IsShown() then
    getglobal("MiniLobbyFrameTopNoviceTaskBtn"):Hide()
  end
  if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() then
    ActivityMainCtrl.view:UpdateTab(ActivityMainCtrl.data.curType)
  end
end

function Global_OpenNoviceTask()
  GetInst("UserTaskInterface"):OpenNoviceTask()
end

function MiniLobbyFrameNewYearBtn_OnShow()
  getglobal("MiniLobbyFrameTopActivityRoomBoxNewYearBtnIcon"):Hide()
  getglobal("MiniLobbyFrameTopActivityRoomBoxNewYearBtnUVAnimationTex"):Show()
  getglobal("MiniLobbyFrameTopActivityRoomBoxNewYearBtnUVAnimationTex"):SetUVAnimation(40, true)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "TangYear2022", "view")
end

function MiniLobbyFrameNewYearBtn_OnClick()
  local find = false
  for i, v in ipairs(action_conf) do
    if v.id == 26 then
      global_jump_ui(v.jump)
      find = true
      break
    end
  end
  if not find then
    GetInst("chinesenewyearMgr"):openMainMapUI()
  end
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "TangYear2022", "click")
end

function MiniLobbyFrameCommonCompetitionBtn_OnShow()
  if not action_conf then
    return
  end
  local commonItemConfig
  for i, v in ipairs(action_conf) do
    if v.id == 1082 then
      commonItemConfig = v
      break
    end
  end
  if not commonItemConfig then
    return
  end
  if GetInst("CommonCompetitionManager") then
    GetInst("CommonCompetitionManager"):getCommonCacheConfigFile(commonItemConfig.http)
  end
end

function MiniLobbyFrameCommonCompetitionBtn_OnClick()
  local cfg = CanViewActivity:GetCfgById(1082)
  local url = CanViewActivity:GetCfgJumpUrl(cfg)
  if GetInst("UIManager"):CheckUINeedPkg("comCompetition_homepage") then
    ShowNoTransparentLoadLoop()
    GetInst("CommonCompetitionManager"):openPvpEventByNotice(url)
  end
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.CompetitionPush)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.CompetitionPush, true)
end

function MiniLobbyFrameRegisterGameEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.Player_Seat_Info_Refresh, function()
    MiniLobbyFrameUpdateSeatInfoCallback()
  end, nil)
end

function MiniLobbyFrameUpdateSeatInfoCallback(taskName)
  taskName = taskName or "UpdateSeatInfo"
  g_DelayedTaskMgr:PushTask(function()
    local ret = MiniLobbyFrame_TryToDressUpCreateRoleGift()
    MiniLobbyFrame_RoleNickNameProtect()
    HeadCtrl:initAvatarHeadUpdateTimer()
    HeadCtrl:LoadAvatarBody()
    SetRoleInfo()
    AfterSetRoleInfo()
    if ret == true then
      GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
    end
  end, taskName)
end

function MiniLobbyFramePvpCompetitionBtn_OnShow()
  local cfg = CanViewActivity:GetCfgById(27)
  local jumpUrl = CanViewActivity:GetCfgJumpUrl(cfg)
  GetInst("PvpCompetitionManager"):getPvpCacheConfigFile(jumpUrl)
end

function MiniLobbyFramePvpCompetitionBtn_OnClick()
  if not GetInst("UIManager"):CheckUINeedPkg("pvp_homepage") then
    return
  end
  ShowNoTransparentLoadLoop()
  local cfg = CanViewActivity:GetCfgById(27)
  local jumpUrl = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "Fight_Activity", "click")
  GetInst("PvpCompetitionManager"):openPvpEventByNotice(jumpUrl)
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.PvpPush)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.PvpPush, true)
end

function MiniLobbyTreasureActivityBtn_OnClick()
  local activityTreasureMgr = activityTreasureMgr
  if activityTreasureMgr then
    activityTreasureMgr:MiniLobbyTreasureActivityBtn_OnClick()
  end
  GetInst("ShopDataManager"):SyncSkinTasks()
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BaoKuPush)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.BaoKuPush, true)
end

function MiniLobbyJumpToStrongPop()
  local strongPopId
  local cfg = CanViewActivity:GetCfgById(1080)
  local strongPopId = CanViewActivity:GetCfgJumpUrl(cfg)
  if strongPopId then
    g_jump_ui_switch[1080](strongPopId)
  else
    print("not have jump id")
  end
end

function MiniLobbyWholeCreateBtn_OnClick()
  local activityWholeCreateMgr = GetInst("activityWholeCreateMgr")
  if activityWholeCreateMgr then
    activityWholeCreateMgr:JumpWholeCreateView(url_)
  end
end

local isFirstLoadDeeplinkData = true

function MiniLobbyShowDeeplinkFrame()
  if t_autojump_service and t_autojump_service.deeplink and t_autojump_service.deeplink.af_status == "Non-organic" then
    ExternalRecommendSetReportPublicParamByDeepLink(t_autojump_service.deeplink)
  end
  if t_autojump_service and t_autojump_service.deeplink and t_autojump_service.deeplink.type == "deeplink" and t_autojump_service.deeplink.cid then
    CheckNeedShowDeepLinkMap()
  elseif isFirstLoadDeeplinkData then
    t_autojump_service.checkScheme()
    CheckNeedShowDeepLinkMap()
    isFirstLoadDeeplinkData = false
  end
end

local isFirstLoadMobPushData = true

function MiniLobbyShowMobPushFrame()
  if t_autojump_service and t_autojump_service.mobpushData and t_autojump_service.mobpushData.type then
    local frameType = t_autojump_service.mobpushData.type
    if Execute_uicommonExt_gameNewIntentDispatcher then
      Execute_uicommonExt_gameNewIntentDispatcher(frameType, t_autojump_service.mobpushData)
    end
  elseif isFirstLoadMobPushData then
    t_autojump_service.checkScheme()
    CheckNeedShowDeepLinkMap()
    isFirstLoadMobPushData = false
  end
end

function MiniLobbyUploadActivityEvent()
  if t_autojump_service and t_autojump_service.deeplink and t_autojump_service.deeplink.uploadMsg then
    local t_scheme = t_autojump_service.deeplink.uploadMsg
    local share_uin = t_scheme.share_uin
    local code = t_scheme.code
    local id = t_scheme.active_id
    UploadEventThirdShare(code, share_uin, id)
    if t_scheme.af_status == "Non-organic" then
      ExternalRecommendSetReportPublicParamByDeepLink(t_scheme)
    end
    t_autojump_service.deeplink.uploadMsg = nil
    t_autojump_service.deeplink.type = nil
  end
end

local isAlreadyReport = false

function MiniLobbyUploadAnyEventToAppFlyer()
  print("AppFlyerEvent oldLobby homepage_anywhere_click", gIsNewMachine, isAlreadyReport)
  
  local function uploadEvent()
    if gIsNewMachine and not isAlreadyReport then
      StatisticsTools:appsFlyer("homepage_anywhere_click")
      isAlreadyReport = true
      print("AppFlyerEvent homepage_anywhere_click report_success")
    end
  end
  
  if gIsNewMachine == nil then
    uploadEvent()
  else
    uploadEvent()
  end
end
