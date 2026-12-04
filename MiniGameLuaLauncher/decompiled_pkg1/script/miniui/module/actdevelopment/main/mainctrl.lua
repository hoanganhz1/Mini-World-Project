local mainCtrl = Class("mainCtrl", ClassList.UIBaseCtrl)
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
local bolOnlineHallGuide = false
local ARDressBtnAnimations = ComplexAnimatorFactory:newScreenEdgeDrawerAnimator()
local getStatistics = {
  activityid,
  lang,
  uin_own
}
local getVipRewardInfoCountdown = 3
local getVipRewardInfoTotalTime = 60
local MOVE_WIDTH_TICK = 2
MiniLobbyFrame_FirstShow = true
local MiniLobbyFrame_FirstShow_EventFlag = true

function mainCtrl:Create(param)
  return ClassList.mainCtrl.new(param)
end

function mainCtrl:Init(param)
  self.super:Init(param)
  self.friend_bubble_handle = nil
end

function mainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisterAllEvent()
  self:OnLoad()
  self:SetWelfareIcon()
  standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "-", "view", {standby1 = "1"})
end

function mainCtrl:Refresh()
  self.super:Refresh()
  self.view:RefreshView()
  self:OnShow()
  self:MiniLobbyFrameTopActivityRoomBox_OnShow()
  self:StartUpdate()
  ShowNextTips()
  self:ReportAllViewEvent()
end

function mainCtrl:OnUpdate()
  ARDressBtnAnimations:onUpdate(arg1)
  CheckVersionParamsLoaded()
  CheckSrcPathIsDownComplete()
  self.view:RefreshVersion()
  GetInst("MinilobbyPupTextMgr"):OnUptate()
  local ActivityTriggerBtnUI = "MiniLobbyFrameTopActivityRoomBoxActivityTriggerBtn"
  local ActivityTriggerBtn = self.view.widgets.btn_giftbox
  if ActivityTriggerBtn and ActivityTriggerBtn:isVisible() then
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
        local label_time = self.view.root:getChildByPath("btn_giftbox.time")
        if label_time then
          label_time:setText(str)
        end
      else
        CheckActivityTriggerPackageList[i] = nil
      end
    else
      ActivityTriggerBtn:setVisible(false)
      ActivityRoomBoxSizeRefresh()
      self:RefreshBtnPos()
    end
  end
end

function mainCtrl:StartUpdate()
  local comp = self.view.root:getChild("img_home_background")
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(comp, function()
    self:OnUpdate()
  end, 0, -1, 0.05, false)
end

function mainCtrl:CloseUpdate()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function mainCtrl:OnLoad()
  ARDressBtnAnimations:setIconUI("MiniLobbyFrameARDressDiamondBtn"):setDrawerUI("MiniLobbyFrameARDressBtn"):setSlideInSecond(1):setSlideOutSecond(1):setKeepVisibleSecond(3):fromLeftToRight()
  local getglobal = _G.getglobal
  Lite:InitInterceptedFunctions()
  if isAbroadEvn() == false and IsOverseasVer() == false then
    ReNameRegisterServiceListeners()
  end
  local apiId = GetClientInfo():getApiId()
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
end

function mainCtrl:OnShow()
  Log("call MiniLobbyFrame_OnShow")
  getglobal("MiniLobbyFrameTopActivityRoomBoxNationalDayBtnRedTag"):Hide()
  ReportTraceidMgr:setTraceid("")
  local getglobal = _G.getglobal
  if getglobal("StandAloneFrame"):IsShown() then
    getglobal("StandAloneFrame"):Hide()
  end
  local szMainlandPath = "ui/mobile/texture0/bigtex/ljdt_qukuaitu03_new.png"
  local szOverseasPath = "ui/mobile/texture0/bigtex/ljdt_qukuaitu03.png"
  local apiId = GetClientInfo():getApiId()
  if GetClientInfo():isAndroid() and (apiId == 13 or apiId == 54) then
    threadpool:work(function()
      local uin = AccountManager:getUin()
      local nickname = AccountManager:getNickName()
      if not uin then
        return
      end
      InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("ReportUserInfo"):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):addString(tostring(uin)):addString(tostring(nickname)):build():invokeStatic()
    end)
  end
  if MiniLobbyFrame_FirstShow then
    local uploadData
    local upload_url = "http://tj3.mini1.cn/miniworld"
    if GetClientInfo():isAndroid() and IsForceRealNameChannel1 and IsForceRealNameChannel1() then
      threadpool:work(function()
        local uin = AccountManager:getUin()
        local nickname = AccountManager:getNickName()
        local env = GetClientInfo():getGameData("game_env")
        if not uin then
          return
        end
        uploadData = InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("UploadUserInfo"):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"):addString(tostring(uin)):addString(tostring(nickname)):addString(tostring(env)):build():invokeStatic():getString()
        if uploadData then
          local https_header = "Content-Type: application/json;charset:utf-8"
          
          local function resultCallback(ret)
          end
          
          ns_http.func.rpc_do_http_post(upload_url, resultCallback, nil, uploadData, https_header)
        end
        if TakeForceRealNameChannelInfoForJava then
          TakeForceRealNameChannelInfoForJava(1)
        end
      end)
    end
    if GetClientInfo():isAndroid() and IsForceRealNameChannel2 and IsForceRealNameChannel2() then
      threadpool:work(function()
        local uin = AccountManager:getUin()
        local nickname = AccountManager:getNickName()
        local env = GetClientInfo():getGameData("game_env")
        if not uin then
          return
        end
        uploadData = InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("UploadUserInfo"):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"):addString(tostring(uin)):addString(tostring(nickname)):addString(tostring(env)):build():invokeStatic():getString()
        if uploadData then
          local https_header = "Content-Type: application/json;charset:utf-8"
          
          local function resultCallback(ret)
          end
          
          ns_http.func.rpc_do_http_post(upload_url, resultCallback, nil, uploadData, https_header)
        end
        if TakeForceRealNameChannelInfoForJava then
          TakeForceRealNameChannelInfoForJava(2)
        end
      end)
    end
    local uin = AccountManager:getUin()
    local nickname = AccountManager:getNickName()
    local env = GetClientInfo():getGameData("game_env")
    if Android:IsAndroidChannel(apiId) then
      threadpool:work(function()
        if not uin then
          return
        end
        uploadData = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("UploadRegistrationId"):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"):addString(tostring(uin)):addString(tostring(nickname)):addString(tostring(env)):build():invokeStatic():getString()
        if uploadData then
          local https_header = "Content-Type: application/json;charset:utf-8"
          
          local function resultCallback(ret)
          end
          
          ns_http.func.rpc_do_http_post(upload_url, resultCallback, nil, uploadData, https_header)
          isupload_regisId = true
        end
      end)
    end
    if SdkManager.uploadRegistrationId then
      local uploadData = SdkManager:uploadRegistrationId(tostring(uin), tostring(nickname), tostring(env))
      if uploadData then
        local https_header = "Content-Type: application/json;charset:utf-8"
        
        local function resultCallback(ret)
        end
        
        ns_http.func.rpc_do_http_post(upload_url, resultCallback, nil, uploadData, https_header)
        isupload_regisId = true
      end
    end
  end
  threadpool:work(function()
    ShopInit()
    MiniLobbyTopGiftShow()
    SetMiniPointBtnShow()
  end)
  threadpool:work(function()
    ReqAdvertUserTag(function(ret, userdata)
      if ret == nil or ret[1] == nil then
        ns_advert.user_tag = {}
      else
        ns_advert.user_tag = ret[1]
      end
    end)
  end)
  threadpool:work(function()
    if GoldenFruitDetailInterface:CheckPrizePlayerInfo() then
      GoldenFruitDetailInterface:PlayNextPrizeInfo()
    else
      activeMiniLobbyRotateNitice()
    end
  end)
  UpdateNetworkSignal()
  getglobal("MiniLobbyFrameBottomAR"):Hide()
  if ns_a4399 and ns_a4399.server_config and ns_a4399.server_config.gift then
    getglobal("MiniLobbyFrameTopActivity4399Btn"):Show()
  end
  if GetClientInfo():getApiId() == 2 then
    Update4399LoginBtn()
  end
  CheckVersionParamsLoaded()
  threadpool:work(function()
    if ShareGetMiniBeanType == 0 then
      ReqOpenGetMiniBeanReward()
    end
  end)
  GongNengFrameVipBtnRefresh()
  local bShow = MNSJPC_FirstLoginSetPassWord()
  if not bShow and NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() then
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_CHECK_OPEN_UPGRADE, {
      uin = AccountManager:getUin()
    })
  end
  if MiniLobbyFrame_FirstShow then
    if not GetInst("AdService"):GetAllAdConfig() then
      GetInst("AdService"):InitAllAdConfig()
    end
    statisticsGameEventNew(730, get_game_lang(), SkinConfigCtrl.getCurUseSkinId() - 1)
    ns_hotfix.clearErrorProtectCountPatch()
    threadpool:work(function()
      if GetInst("NSearchPlatformService") then
      end
    end)
    if GetClientInfo():isPC() and DevConfigurationInfo then
      local ResolutionInfo = DevConfigurationInfo:GetResolutionInfo()
      local SystemInfo = DevConfigurationInfo:GetSystemInfo()
      local CPUInfo = DevConfigurationInfo:GetCPUInfo()
      local MemoryInfo = DevConfigurationInfo:GetMemoryInfo()
      statisticsGameEvent(10200, "%lls", SystemInfo, "%lls", CPUInfo, "%s", ResolutionInfo, "%s", MemoryInfo)
    end
    if GetClientInfo():getNetworkState() == 1 then
      threadpool:work(function()
        threadpool:wait(5)
        GuideOfflineDataUpload()
        OfflineLoginDataUpload()
      end)
    end
    if GetClientInfo():isPC() then
      threadpool:work(function()
        if AntiPluginHandle and g_pc_checkantiplugin_thread_onoff and GetClientInfo():getApiId() ~= 999 then
          threadpool:wait(5)
          AntiPluginHandle:StartAntiPluginThread()
        end
      end)
    end
    MiniLobbyFrame_FirstShow_EventFlag = true
    MiniLobbyFrame_FirstShow = false
    local ip = ""
    local accountDelay = 0
    if AccountManager.get_outer_ip_and_delay then
      ip, accountDelay = AccountManager:get_outer_ip_and_delay()
      if ReportMgr and ReportMgr.setIp then
        ReportMgr:setIp(tostring(ip))
      end
    end
    if GetClientInfo():getApiId() > 300 and ip ~= "" and LoginSuccess == true then
      threadpool:work(function()
        threadpool:wait(10)
        OverseasNetworkInformationCollection(ip, accountDelay)
      end)
      LoginSuccess = false
    else
      Log("ip or accountDelay is nil")
    end
    InitServerUrls()
    if env ~= 1 then
      ReportWaterInfoAfterLogin()
    end
    MapServiceInit()
    WWW_get_cf_info()
    WWW_get_self_profile()
    if GetInst("UserTaskInterface") and not GetInst("UserTaskInterface"):IsFromNewbieGuide() then
      GetInst("UserTaskInterface"):UserTaskReFresh()
    end
    if GetClientInfo():getApiId() < 100 and not IsIosPlatform() then
      ReportCrackToolsInfo()
    end
    if IsShouQChannel(GetClientInfo():getApiId()) then
      if not AccountManager:getNoviceGuideState("qqvip") then
        Log("kekeke getNoviceGuideState qqvip false")
        getglobal("MiniLobbyFrameTopQQVipBtnRedTag"):Show()
      end
      StarThreadpoolRemindOpenVip()
    end
    mapservice.searchRecordMap = getkv("works_search") or {}
    if CheckActivityTriggerConfigEventContent(1002) then
      ActivityTriggerOnLineTimeReport()
    end
    FunctionLimitCtrl:Init()
    local apiid = GetClientInfo():getApiId()
    if Android:IsAndroidChannel(apiid) then
      js_getUrlParams()
      GetAndroidPrivacyShow()
    end
    threadpool:work(function()
      CheckMissChargeOrder()
    end)
    GetInst("TeamupService"):DecodeTeamInviteInfo()
    if GetInst("MusicNumShareManager") then
      GetInst("MusicNumShareManager"):OnResume()
    end
    CSCollectRoom:GetCollectRoomIdList(true)
    if RunTeamupFun then
      RunTeamupFun()
    end
    GetInst("developerDataMgr"):InitPlayerData(function()
      YearVoteOnlineCnt()
    end)
  else
    MiniLobbyFrame_FirstShow_EventFlag = false
    check_global_timed_event()
    if GetInst("ComeBackSysConfig"):GetCfgByKey("switchaccount") then
      WWW_file_comeback_status()
      GetInst("ComeBackSysConfig"):SetSwitchAccountStatus(false)
      GetInst("ComeBackSysConfig"):SetAdventurePanelRefreshState(true)
      GetInst("ComeBackSysConfig"):SetRecordPanelRefreshState(true)
    end
  end
  if Lite:NeedHiding() then
    Lite:HideAllUi()
    return
  end
  threadpool:work(function()
    self:RefreshCommunityRedTag()
  end)
  RefreshActivityAllIcons()
  getglobal("MiniLobbyFrameTopMiniBean"):Show()
  getglobal("MiniLobbyFrameTopMiniCoin"):Show()
  local isShowActivityBtn = Show_MiniLobby_ActivityBtn()
  if isShowActivityBtn then
    getglobal("MiniLobbyFrameTopActivity"):Show()
  else
    getglobal("MiniLobbyFrameTopActivity"):Hide()
  end
  getglobal("MiniLobbyFrameTopMail"):Show()
  getglobal("MiniLobbyFrameCenterHomeChest"):Show()
  getglobal("MiniLobbyFrameBottomNotice"):Show()
  getglobal("MiniLobbyFrameBottomNoticeBkg"):Show()
  RefreshBattlePassRedPoint(true)
  Log("minilobby.lua:7k7k vipbtn")
  IsShowVip7k7kBtn(getglobal("MiniLobbyFrameTop7k7kBlueVipBtn"))
  if GetAdRevenueRedPointState then
    GetAdRevenueRedPointState()
  end
  MNSJPC_FirstLoginSetPassWord()
  threadpool:work(function()
    threadpool:wait(0.4)
    GetClientInfo():loadDeveloerInfo()
  end)
  if not getkv("skin_num") then
    setkv("skin_num", 45)
  end
  local skinPartDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
  if skinPartDefs and getkv("skin_num") and #skinPartDefs > getkv("skin_num") then
    setkv("skin_work_redtag1", false)
    setkv("skin_work_redtag3", false)
    setkv("skin_num", #skinPartDefs)
  end
  threadpool:work(function()
    threadpool:wait(5)
    ArchievementGetInstance().func:checkLoginCount()
  end)
  threadpool:work(function()
    ZoneSetPostingRedTagState(true)
    UIAchievementMgr:GetRedTagState()
  end)
  AccountGameModeClass:UpGameModeUI()
  threadpool:work(function()
    threadpool:wait(0.5)
    RequestBoughtArchiveNum()
  end)
  if getkv("IsShownCharacterActionRedTag") then
    getglobal("CharacterActionRedTag"):Hide()
  else
    getglobal("CharacterActionRedTag"):Show()
  end
  UpdateResetPasswordRedTag()
  threadpool:delay(2, function()
    CheckForStrongPopup()
    CheckBPNewSeasonIsNeedPopUp()
    self:CheckActivityTriggerEntranceIsShow()
    CheckWeekendGiftPopUp()
  end)
  threadpool:work(function()
    if not gLoadOtherUserWorlds then
      LoadOtherUserWorlds()
    end
    WWW_file_rent_advert_config()
  end)
  GameEventQue:postEnterMiniLobbyFrame(MiniLobbyFrame_FirstShow_EventFlag)
  if GetClientInfo().isHarmony and GetClientInfo():isHarmony() then
    getglobal("MiniLobbyFrameARDressDiamondBtn"):Show()
    getglobal("MiniLobbyFrameARDressBtn"):Show()
    local firstTimeToShowARDressBtn = getkv("firstTimeToShowARDressBtn")
    firstTimeToShowARDressBtn = false
    if not firstTimeToShowARDressBtn then
      getglobal("MiniLobbyFrameARDressDiamondBtnRedTag"):Show()
    end
    ARDressBtnAnimations:start()
  end
  self:MiniLobbyFrame_ReqFirstRechargeStatus()
  self:ComeBackBtnRefresh(true)
  MiniLobbyNoviceTaskBtn_OnShow()
  DeepLinkQueue:dequeue()
  SetEnterMainMenuBy("")
  NationalDayOnlineCnt()
  CheckRealNameInfoTips()
  MiniLobbyNewNoviceTaskBtnCheckBubble()
  CheckFriendBubbleNotify()
  CheckAndInitFriendBubbleService()
  self:RefreshBtnPos()
end

function mainCtrl:MiniLobbyFrame_ShowFirstRechargeBtn(charge_status, switchAccount)
  if charge_status.rechargeType == nil or charge_status.isShowRenew == false then
    return
  end
  local firstRechargeBtn = self.view:GetFirstRechargeBtn()
  if charge_status.second_charge_status ~= 2 then
    if switchAccount then
      ActivityRoomRefresh()
    end
    firstRechargeBtn:setVisible(true)
    ActivityRoomBoxSizeRefresh()
    self:RefreshBtnPos()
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
      else
      end
    else
      local now = AccountManager:getSvrTime()
      local redTagTime = getkv("miniLobbyFirstRechargeRedTag") or 0
      if AccountManager:isSameWeek(now, redTagTime) then
      else
      end
    end
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "ExclusiveReward", "view")
  else
    firstRechargeBtn:setVisible(false)
    if switchAccount then
      ActivityRoomRefresh()
    end
    self:RefreshBtnPos()
  end
end

function mainCtrl:MiniLobbyFrame_ReqFirstRechargeStatus()
  if get_game_env() >= 10 then
    return
  elseif if_show_first_pay() and newfirstrecharge_status.isShowRenew and newfirstrecharge_status.rechargeType == nil then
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
        self:MiniLobbyFrame_ShowFirstRechargeBtn(charge_status)
      end
    end)
  end
end

function mainCtrl:Reset()
  self.view:DetachAllUIModel()
  if self.friend_bubble_handle then
    threadpool:kick(self.friend_bubble_handle)
    self.friend_bubble_handle = nil
  end
  self:CloseUpdate()
  self.super:Reset()
end

function mainCtrl:RegisterAllEvent()
  self:RegisterEvent("GIE_MINICOIN_CHANGE")
  self:RegisterEvent("GIE_MINIBEAN_CHANGE")
  self:RegisterEvent("GE_WATCH_AD_RESULT")
  self:RegisterEvent("GE_TRACE_ROUTE_PARAM")
  self:RegisterEvent("TP_SCREEN_IMAGE_CAPTURER")
  self:RegisterEvent("GE_CALL_LUA_STRING")
  self:RegisterEvent("GE_LOAD_DEVELOPER_INFO")
  self:RegisterEvent("GE_ON_CLICK")
  self:RegisterEvent("GE_ON_FOCUS_LOST")
  self:RegisterEvent("GIE_APPBACK_PRESSED")
  self:RegisterEvent("GE_ON_MOUSE_DOWN")
  self:RegisterEvent("GE_USE_STASH_RESULT")
  self:RegisterEvent("GE_PLAYER_DIG_BLOCK_END")
  self:RegisterEvent("GE_MINILOBBYFRAME_ENTER")
  self:RegisterEvent("GE_LUA_CUSTOM_EVENT")
end

function mainCtrl:FGUIHandleEvent(eventName)
  local node = GetInst("MiniUIManager"):GetUI("mainAutoGen")
  if not node and not node.ctrl then
    return
  end
  local self = node.ctrl
  if arg1 == "GIE_MINICOIN_CHANGE" then
    if self.view then
      self.view:RefreshMeans()
    end
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    if self.view then
      self.view:RefreshMeans()
    end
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
    threadpool:work(function()
      WWW_get_building_bag_unlock_info()
    end)
    if isMiniLobbyFrameFirstShow then
      threadpool:work(function()
        WWW_GetMuteData()
      end)
      threadpool:work(function()
        WWWGetArchiveList()
      end)
      threadpool:work(function()
        if CheckUinLogin(true) then
          ReqGetMailList(false)
        end
      end)
      threadpool:work(function()
        loadActionBarData()
      end)
    end
    if isMiniLobbyFrameFirstShow then
      threadpool:work(function()
        threadpool:wait(1)
        BreakLawMapControl:LoadBreakLawMapInfo()
      end)
    else
    end
    threadpool:work(function()
      local hascheck = false
      math.randomseed(os.time())
      if math.random(2) == 1 then
        CheckSkinUpdateTipShow()
        hascheck = true
      end
      if hascheck == false then
        math.randomseed(os.time())
        if math.random(3) == 1 then
          CheckSkinUpdateTipShow()
          hascheck = true
        end
      end
    end)
    threadpool:work(function()
      threadpool:wait(2)
      if SingleEditorFrame_Switch_New then
        CustomModelMgr:copyEquipCustomModel2StudioPath()
        CustomModelMgr:loadEquipCustomModel()
        FullyCustomModelMgr:loadEquipFullyCustomModel()
      end
    end)
    threadpool:work(function()
      if isMiniLobbyFrameFirstShow == true then
        threadpool:wait(3)
        VehicleMgr:loadPhysicsPartsConnectInfo()
      end
    end)
    if GetClientInfo():isPC() and isMiniLobbyFrameFirstShow == true then
      GetClientInfo():IsCef3CanUse()
      if not GetInst("BrowserReferenceHandle"):HasInitCefBrowser() then
        GetInst("BrowserReferenceHandle"):InitCefBrowser()
      end
    end
    threadpool:work(function()
      MiniLobbyStandReportViewEvent()
    end)
    if not FilterMgr.isAddString then
      threadpool:work(function()
        threadpool:wait(3)
        FilterMgr.AddStringToClient()
        if self.view then
          self.view:RefreshHead()
          self.view:RefreshName()
          self.view:RefreshUin()
          self.view:RefreshCertification()
        end
      end)
    end
    threadpool:work(function()
      ARMotionCapture:Init()
      ARMotionCapture:LoadMotionSeatConfig()
      ARMotionCapture:LoadSelfSeatData()
      ARMotionCapture:SetSeatDataNeedUp(true)
      if not ARMotionCapture:GetSeatOpenState() then
        local curSeatId = ARMotionCapture:GetCurUseSeatID()
        if curSeatId and 0 < curSeatId then
          ARMotionCapture:UseMotionSeat(0)
        end
      elseif IsLobbyShown() then
        getglobal("LobbyFrameUseActionBtn"):Show()
      end
      if GetInst("UIManager"):GetCtrl("ArchiveUseAction", "uiCtrlOpenList") then
        GetInst("UIManager"):GetCtrl("ArchiveUseAction"):Refresh()
      end
    end)
    CheckNeedShowExternalRecommend()
    GetInst("ExternalRecommendMgr"):ClearJumpRoomFrameInfo()
    local apiId = GetClientInfo():getApiId()
    if apiId == 57 then
      local hasBindedKuaishou = AccountManager:isbindopenid("kuaishou")
      if check_apiid_ver_conditions(ns_version.kuaishou_bind) and ns_version.kuaishou_bind.onshow == 1 and not hasBindedKuaishou and not GetInst("UIManager"):GetCtrl("KuaiShouBindMessageBox") then
        GetInst("UIManager"):Open("KuaiShouBindMessageBox")
      end
    end
  elseif arg1 == "GE_LUA_CUSTOM_EVENT" then
    local ge = GameEventQue:getCurEvent()
    local key, data = G_GameEvent_Lua_Custom_Event_Decode(ge.body.luaCustomEventData.data)
    if key == "Act_Concert_St_Sefresh" then
      ActivityRoomRefresh()
    end
  elseif arg1 == "GIE_APPBACK_PRESSED" then
    if getglobal("GameSetFrame"):IsShown() then
      getglobal("GameSetFrame"):Hide()
    elseif getglobal("FeedBackFrame"):IsShown() then
      getglobal("FeedBackFrame"):Hide()
    elseif getglobal("SetMenuFrame"):IsShown() then
      getglobal("SetMenuFrame"):Hide()
    elseif CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
      PlayMainFrameGuideSkip_OnClick()
    else
      getglobal("SetMenuFrame"):Show()
    end
  end
end

function mainCtrl:Btn_home_startthegameClick()
  if GetInst("mainDataMgr"):BolInGuide() then
    return
  end
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "StartGame", "click")
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyLocalMapBtn")
    GetInst("MiniUIManager"):HideUI("mainAutoGen")
    JumpToLocalMap()
  end)
end

function mainCtrl:Btn_home_gameslobbyClick()
  if GetInst("mainDataMgr"):BolInGuide() then
    return
  end
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "MutiplayerLobby", "click")
    MiniLobbyFrameCenterMultiplayer_OnClick()
  end)
end

function mainCtrl:Btn_home_creationcenterClick()
  if GetInst("mainDataMgr"):BolInGuide() then
    return
  end
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "WorkShop", "click")
    MiniLobbyFrameCenterMiniWorks_OnClick()
  end)
end

function mainCtrl:Btn_resource_shopClick()
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "ResourceShop", "click")
    MiniLobbyFrameCenterMiniWorksResourceShopBt_OnClick()
  end)
end

function mainCtrl:Btn_home_minimall()
  if GetInst("mainDataMgr"):BolInGuide() then
    return
  end
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "Shop", "click")
    MiniLobbyFrameBottomShop_OnClick()
  end)
end

function mainCtrl:Btn_HeadClick()
  threadpool:work(function()
    local redVisibleCode = self:ReportRedTipsIsVisible("personal_avatar_name_id.tips_reddot")
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "PersonInformation", "click", {standby2 = redVisibleCode})
    MiniLobbyFramePlayerCenter_OnClick()
  end)
end

function mainCtrl:Btn_BeanAddClick()
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "MiniBeanTopUp", "click")
    MiniLobbyFrameTopMiniBean_OnClick()
  end)
end

function mainCtrl:Btn_CoinAddClick()
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "MiniCoinTopUp", "click")
    MiniLobbyFrameTopMiniCoin_OnClick()
  end)
end

function mainCtrl:GetHeadIcon()
  return self.view:GetHeadIcon()
end

function mainCtrl:GetHeadBoard()
  return self.view:GetHeadBoard()
end

function mainCtrl:Btn_luckybagClick()
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "ExclusiveReward", "click")
    MiniLobbyFrameFirstRechargeBtn_OnClick()
  end)
end

function mainCtrl:Btn_WelfareClick()
  if self.isSpecialIcon then
    if ns_data and ns_data.business_def and ns_data.business_def.main_config and ns_data.business_def.main_config.welfare then
      local welfare_config = ns_data.business_def.main_config.welfare
      local standby1 = GetTipsState(welfare_config.tips_priority, "welfare_tips") and 3 or 2
      local redVisibleCode = self:ReportRedTipsIsVisible("btn_welfare.tips_reddot")
      standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Activity", "click", {standby1 = standby1, standby2 = redVisibleCode})
      setkv(welfare_config.img_md5, true)
      RemoveTips(welfare_config.tips_priority, "welfare_tips")
      if welfare_config.jump_id and welfare_config.jump_id ~= "" then
        global_jump_ui(tonumber(welfare_config.jump_id))
      else
        MiniLobbyFrameTopActivity_OnClick()
      end
    end
    self.isSpecialIcon = false
    self.view.widgets.btn_welfare_icon:setVisible(true)
    self.view.widgets.btn_welfare_specialicon:setVisible(false)
  else
    threadpool:work(function()
      local redVisibleCode = self:ReportRedTipsIsVisible("btn_welfare.tips_reddot")
      standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Activity", "click", {standby1 = 1, standby2 = redVisibleCode})
      MiniLobbyFrameTopActivity_OnClick()
    end)
  end
end

function mainCtrl:Btn_vipClick()
  threadpool:work(function()
    local redVisibleCode = self:ReportRedTipsIsVisible("btn_vip.tips_reddot")
    standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "VipEntry", "click", {standby2 = redVisibleCode})
    MiniLobbyFrameMiniVipBtn_OnClick()
  end)
end

function mainCtrl:Btn_BattlepassClick()
  threadpool:work(function()
    local param = self.view.root:getChildByPath("btn_battlepass.tips_reddot"):isVisible() and 1 or 0
    local redVisibleCode = self:ReportRedTipsIsVisible("btn_battlepass.tips_reddot")
    standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "BattlePass", "click", {standby1 = param, standby2 = redVisibleCode})
    BattlePassEntry_OnClick()
  end)
end

function mainCtrl:Btn_fruitClick()
  threadpool:work(function()
    local redVisibleCode = self:ReportRedTipsIsVisible("btn_fruit.tips_reddot")
    standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "MyHomeLandFruit", "click", {standby2 = redVisibleCode})
    local id = 6
    local actInfo = ActivityLocalInfoByID(id) or {}
    local frameName = actInfo.FrameName or ""
    frameName = ActivityRoomBox .. frameName
    local redtag = self.view.root:getChildByPath("btn_fruit.tips_reddot")
    if redtag and redtag:isVisible() then
      redtag:setVisible(false)
      local now_ = getServerTime()
      setkv("activity" .. id .. "time", now_, "activity" .. id, AccountManager:getUin())
    end
    GetInst("MinilobbyPupTextMgr"):OnTipsHide("HomelandBtnTextTip")
    JumpToHomeChest()
  end)
end

function mainCtrl:Btn_communityClick()
  threadpool:work(function()
    local redVisibleCode = self:ReportRedTipsIsVisible("btn_community.tips_reddot")
    standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Community", "click", {standby2 = redVisibleCode})
    MiniLobbyFrameBottomCommunity_OnClick()
    CommunityAndSoOnButton_HandleRedTagClick("Community", nil, self.view.root:getChildByPath("btn_community.tips_reddot"))
    self.view.root:getChildByPath("btn_community.tips_reddot"):setVisible(false)
  end)
end

function mainCtrl:RefreshCommunityRedTag()
  CommunityAndSoOnButton_HandleRedTag("Community", nil, self.view.root:getChildByPath("btn_community.tips_reddot"))
end

function mainCtrl:Btn_mailClick()
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Email", "click")
    MiniLobbyFrameTopMail_OnClick()
  end)
end

function mainCtrl:Btn_setupClick()
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Setting", "click")
    MiniLobbyFrameTopSetting_OnClick()
  end)
end

function mainCtrl:Btn_homeClick()
  if GetInst("mainDataMgr"):BolInGuide() then
    return
  end
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "MyHomeland", "click")
    MiniLobbyFrameCenterHomeChest_OnClick()
  end)
end

function mainCtrl:StartGuide()
  return self.view:StartGuide()
end

function mainCtrl:Btn_SkipClick()
  self.view:UpdateGuide(2)
end

function mainCtrl:Img_maskClick()
  self.view:UpdateGuide(1)
end

function mainCtrl:UpdateGuide()
  self.view:UpdateGuide(1)
end

function mainCtrl:ShowActivityTriggerMainFrame(ret, isClick)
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
  local ActivityTriggerBtn = self.view:GetActivityTriggerBtn()
  if ActivityTriggerBtn then
    if isShow then
      ActivityTriggerBtn:setVisible(true)
      standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Surprise", "view")
    else
      ActivityTriggerBtn:setVisible(false)
    end
    ActivityRoomBoxSizeRefresh()
    self:RefreshBtnPos()
  end
end

function mainCtrl:CheckActivityTriggerEntranceIsShow(isClick)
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
      self:ShowActivityTriggerMainFrame(ret, isClick)
    end, nil, nil, true, true)
  end)
end

function mainCtrl:Btn_giftboxClick()
  threadpool:work(function()
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Surprise", "click")
    self:CheckActivityTriggerEntranceIsShow(true)
  end)
end

function mainCtrl:Btn_FriendClick(obj, context)
  local friendBubbleType = GetFriendBubbleTypeJustForReport()
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Friend", "click", {standby1 = friendBubbleType})
  JumpToChat()
  InteractiveBtn_OnClick()
end

function mainCtrl:ShowFriendBubble()
  local txt = FriendMgr:GetFriendCommonBubbleTxt()
  if txt then
    self.view:ShowFriendBubble(txt)
    local friendBubbleType = GetFriendBubbleTypeJustForReport()
    standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Friend", "view", {standby1 = friendBubbleType})
    self.friend_bubble_handle = FriendMgr:StartBubbleHandle(self.friend_bubble_handle, function()
      RemoveTipsForFriendBubble()
    end)
  else
    RemoveTipsForFriendBubble()
  end
end

function mainCtrl:HideFriendBubble()
  self.friend_bubble_handle = FriendMgr:ClearBubbleHandle(self.friend_bubble_handle)
  self.view:HideFriendBubble()
end

function mainCtrl:SetWelfareIcon()
  self.isSpecialIcon = false
  if ns_data and ns_data.business_def and ns_data.business_def.main_config and ns_data.business_def.main_config.welfare then
    local welfare_config = ns_data.business_def.main_config.welfare
    local startTime = self:GetTimeStamp(welfare_config.startTime)
    local endTime = self:GetTimeStamp(welfare_config.endTime)
    local now = getServerTime()
    if startTime < now and endTime > now and welfare_config.img_md5 ~= "" and not getkv(welfare_config.img_md5) then
      self:DownloadWelfareIcon(function(filePath)
        self.view.widgets.btn_welfare_specialicon:setIcon(filePath)
      end)
      self.isSpecialIcon = true
      if welfare_config.tips_str and type(welfare_config.tips_str) == "string" and welfare_config.tips_str ~= "" then
        PushTips(function()
          local redVisibleCode = self:ReportRedTipsIsVisible("btn_welfare.tips_reddot")
          standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Activity", "view", {standby1 = 3, standby2 = redVisibleCode})
          self.view:ShowWelfareNotice(welfare_config.tips_str)
          threadpool:delay(welfare_config.tips_duration, function()
            RemoveTips(welfare_config.tips_priority, "welfare_tips")
          end)
        end, function()
          self.view:HideWelfareNotice(welfare_config.tips_str)
        end, welfare_config.tips_priority, "welfare_tips")
      end
    end
  end
  local redVisibleCode = self:ReportRedTipsIsVisible("btn_welfare.tips_reddot")
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Activity", "view", {
    standby1 = self.isSpecialIcon and 2 or 1,
    standby2 = redVisibleCode
  })
  self.view.widgets.btn_welfare_specialicon:setVisible(self.isSpecialIcon)
  self.view.widgets.btn_welfare_icon:setVisible(not self.isSpecialIcon)
end

function mainCtrl:SetWelfareRedDot(redDotCount)
  self.view:SetWelfareRedDot(redDotCount)
end

function mainCtrl:DownloadWelfareIcon(finishCb)
  local loadingDir = "data/http/main/"
  if not gFunc_isStdioDirExist(loadingDir) then
    gFunc_makeStdioDir(loadingDir)
  end
  if ns_data and ns_data.business_def and ns_data.business_def.main_config and ns_data.business_def.main_config.welfare then
    local welfare_config = ns_data.business_def.main_config.welfare
    local Md5 = welfare_config.img_md5
    local filePath = loadingDir .. Md5 .. ".png_"
    if gFunc_isStdioFileExist(filePath) then
      if finishCb then
        finishCb(filePath)
      end
    else
      local function downloadFinish()
        if filePath and Md5 and gFunc_isStdioFileExist(filePath) and finishCb then
          finishCb(filePath)
        end
      end
      
      ns_http.func.downloadPng(welfare_config.img_url, filePath, nil, nil, downloadFinish)
    end
  end
end

function mainCtrl:GetTimeStamp(timeStr)
  local function split(str, reps)
    local resultStrList = {}
    
    string.gsub(str, "[^" .. reps .. "]+", function(w)
      table.insert(resultStrList, w)
    end)
    return resultStrList
  end
  
  local timeArr = split(timeStr, " ")
  local YMD = split(timeArr[1], "-")
  local HMS = split(timeArr[2], ":")
  return os.time({
    year = YMD[1],
    month = YMD[2],
    day = YMD[3],
    hour = HMS[1],
    min = HMS[2],
    sec = HMS[3]
  })
end

NewComeBackAwardTips = false

function mainCtrl:ComeBackBtnRefresh(callBy)
  local comebackBtnName = "MiniLobbyFrameTopActivityRoomBoxComeBackBtn"
  local comebackBtn = self.view.widgets.btn_comeback
  comebackBtn:setVisible(false)
  local newComeBackBtnName = "MiniLobbyFrameTopNewComeBackBtn"
  local newComeBackBtn = self.view.widgets.btn_comeback
  newComeBackBtn:setVisible(false)
  local redTag = self.view.root:getChildByPath("btn_comeback.tips_reddot.icon_tips")
  local rewardCount = self.view.root:getChildByPath("btn_comeback.tips_reddot.text")
  local remainTime = getglobal(newComeBackBtnName .. "TaskTime")
  redTag:setVisible(false)
  rewardCount:setVisible(false)
  local oldcomeback_status = GetInst("ComeBackSysConfig"):GetCfgByKey("comeback_status")
  local newComeBackRes = GetInst("UserTaskDataManager").NewComeBackMissions
  if newComeBackRes and newComeBackRes.msg then
    if newComeBackRes.msg.old_or_new then
      newComeBackBtn:setVisible(true)
      local redVisibleCode = self:ReportRedTipsIsVisible("btn_task.tips_reddot")
      standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Task", "view", {standby1 = 1, standby2 = redVisibleCode})
      if IsOverseasVer() or isAbroadEvn() then
        getglobal(newComeBackBtnName .. "NameBkg"):Hide()
        getglobal(newComeBackBtnName .. "Name"):Hide()
      end
      if newComeBackRes.msg.slapface then
        GetInst("UIManager"):Open("NewComeBackFrame")
        newComeBackRes.msg.slapface = false
      end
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
        rewardCount:setText(canGetRewardCount)
        redTag:setVisible(true)
        if getglobal("MiniLobbyFrame"):IsShown() then
          local function showTips()
            local skinTips = getkv("NewComeBackSkinTips") or 0
            
            local now = getServerTime()
            local mission = newComeBackRes.msg.task[7]
            if mission.target_bonus[1].status == 1 and math.floor(skinTips / 86400) ~= math.floor(now / 86400) then
              tips:SetWidth(360)
              tipsBg:SetWidth(364)
              tips:SetText("\230\129\173\229\150\156\230\130\168\229\183\178\229\174\140\230\136\144\231\180\175\232\174\161\228\187\187\229\138\161\239\188\140\229\191\171\233\162\134\229\143\150\232\163\133\230\137\174\229\144\167!")
              setkv("NewComeBackSkinTips", now)
              return true
            elseif not NewComeBackAwardTips then
              tips:SetWidth(180)
              tipsBg:SetWidth(184)
              tips:SetText("\232\191\152\230\156\137\229\165\150\229\138\177\229\190\133\233\162\134\229\143\150\229\147\166~")
              NewComeBackAwardTips = true
              return true
            end
            return false
          end
          
          if showTips() then
            tipsBg:Show()
            tipsBgArrow:Show()
            tips:Show()
            hasTips = true
            threadpool.delay(this, 5, function()
              tipsBg:Hide()
              tipsBgArrow:Hide()
              tips:Hide()
            end)
          end
        end
      end
      if callBy then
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
    elseif oldcomeback_status then
      comebackBtn:setVisible(true)
      local redVisibleCode = self:ReportRedTipsIsVisible("btn_task.tips_reddot")
      standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Task", "view", {standby1 = 1, standby2 = redVisibleCode})
      if IsOverseasVer() or isAbroadEvn() then
        getglobal(comebackBtnName .. "NameBkg"):Hide()
        getglobal(comebackBtnName .. "Name"):Hide()
      end
      if GetInst("ComeBackSysConfig"):GetCfgByKey("comeback_active") then
        GetInst("UIManager"):Open("ComeBackFrame")
        GetInst("ComeBackSysConfig"):SetCfgByKey("comeback_active", false)
      end
      if callBy then
        local redIsShow = getglobal("MiniLobbyFrameTopActivityRoomBoxComeBackBtnRedTag"):IsShown()
        local eventTab = {
          standby2 = redIsShow and 1 or 0
        }
        MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TELESCOPICLIST_1", "OldReturnSystemEntry", "view", eventTab)
      end
    end
  end
  ActivityRoomBoxSizeRefresh()
  self:RefreshBtnPos()
  boxwidth = getglobal("MiniLobbyFrameTopActivityRoomBox"):GetWidth()
end

function mainCtrl:RefreshMiniLobbyNewNoviceTaskBtn()
  local redTag = self.view.root:getChildByPath("btn_task.tips_reddot.icon_tips")
  local rewardCount = self.view.root:getChildByPath("btn_task.tips_reddot.text")
  redTag:setVisible(false)
  rewardCount:setVisible(false)
  local taskdata = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  if taskdata.tasks then
    self.view.widgets.btn_task:setVisible(true)
    local redVisibleCode = self:ReportRedTipsIsVisible("btn_task.tips_reddot")
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Task", "view", {standby1 = 2, standby2 = redVisibleCode})
    self:RefreshNewNoviceTaskBtnRedTag()
    if GetInst("UserTaskDataManager").data.NewNoviceTaskData.notice_flag == 1 then
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTaskTime"):SetText(GetS(1001224) .. GetInst("UserTaskDataManager"):GetRemainTimeStr(taskdata.notice_end_time))
    else
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTaskTime"):SetText("")
    end
  else
    self.view.widgets.btn_task:setVisible(false)
  end
  self:RefreshBtnPos()
end

function mainCtrl:RefreshNewNoviceTaskBtnRedTag()
  local taskdata = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  local rewardCount = 0
  for k, v in pairs(taskdata.tasks) do
    if v.status == 1 then
      rewardCount = rewardCount + 1
    end
  end
  local redTag = self.view.root:getChildByPath("btn_task.tips_reddot.icon_tips")
  if 0 < rewardCount then
    redTag:setVisible(true)
  else
    redTag:setVisible(false)
  end
end

function mainCtrl:Btn_comebackClick()
  threadpool:work(function()
    local redVisibleCode = self:ReportRedTipsIsVisible("btn_task.tips_reddot")
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Task", "click", {standby1 = 1, standby2 = redVisibleCode})
    MiniLobbyNewComeBackBtn_OnClick()
  end)
end

function mainCtrl:Btn_taskClick()
  threadpool:work(function()
    local redVisibleCode = self:ReportRedTipsIsVisible("btn_task.tips_reddot")
    standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Task", "click", {standby1 = 2, standby2 = redVisibleCode})
    MiniLobbyNewNoviceTaskBtn_OnClick()
  end)
end

function mainCtrl:Btn_downloadingClick()
end

function mainCtrl:RefreshActivityLobbyMiniBaseDownLoaderBtn()
end

function mainCtrl:Btn_searchdClick()
  standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Search", "click")
  GetInst("NSearchPlatformService"):ShowSearchPlatform()
end

local roomInfo = {
  Frame,
  Icon,
  Name,
  NameBkg,
  nameString
}

function mainCtrl:MiniLobbyFrameTopActivityRoomBox_OnShow()
  local ID = 1
  FrameTable = {}
  if action_conf and #action_conf > 0 then
    for index = 1, #action_conf do
      if action_conf[index] and check_apiid_ver_conditions(action_conf[index], true) then
        ID = action_conf[index].id
        local actInfo = ActivityLocalInfoByID(ID)
        if actInfo and next(actInfo) ~= nil then
          local frameName = actInfo.FrameName or ""
          frameName = ActivityRoomBox .. frameName
          if action_conf[index].http then
            actInfo.http = action_conf[index].http
          end
          local redtag
          if ID == 6 then
            redtag = self.view.root:getChildByPath("btn_fruit.tips_reddot")
          end
          local now_ = getServerTime()
          local lastTime = getkv("activity" .. ID .. "time", "activity" .. ID, getStatistics.uin_own) or 0
          local cd = action_conf[index].cd
          print("MiniLobbyFrameTopActivityRoomBox_OnShow", now_, lastTime, cd)
          if cd and redtag then
            if cd <= now_ - lastTime then
              redtag:setVisible(true)
            else
              redtag:setVisible(false)
            end
          end
        end
      end
    end
  end
end

function mainCtrl:RefreshBtnPos()
  local chargeBtn = self.view:GetFirstRechargeBtn()
  local giftBtn = self.view:GetActivityTriggerBtn()
  self.baseBtnPosTbl = self.baseBtnPosTbl or {
    chargeBtn:getPosition(),
    giftBtn:getPosition()
  }
  self.baseBtnTbl = self.baseBtnTbl or {chargeBtn, giftBtn}
  local index = 1
  for k, v in ipairs(self.baseBtnTbl) do
    if v:isVisible() then
      v:setPosition(self.baseBtnPosTbl[index].x, self.baseBtnPosTbl[index].y)
      index = index + 1
    end
  end
  local btn_task = self.view.widgets.btn_task
  local btn_comeback = self.view.widgets.btn_comeback
  local btn_downloading = self.view.widgets.btn_downloading
  self.baseDownloadingPos = self.baseDownloadingPos or btn_downloading:getPosition()
  if btn_task:isVisible() or btn_comeback:isVisible() then
    btn_downloading:setPosition(self.baseDownloadingPos.x, self.baseDownloadingPos.y)
  else
    local pos = btn_comeback:getPosition()
    btn_downloading:setPosition(pos.x, pos.y)
  end
end

function mainCtrl:ReportAllViewEvent()
  local redVisibleCode = self:ReportRedTipsIsVisible("personal_avatar_name_id.tips_reddot")
  standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "PersonInformation", "view", {standby2 = redVisibleCode})
  standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "MiniBeanTopUp", "view")
  standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "MiniCoinTopUp", "view")
  standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Email", "view")
  standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Search", "view")
  standReportEvent("1", "MINI_HOMEPAGE_TOP_1", "Setting", "view")
  standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "-", "view")
  standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "WorkShop", "view")
  standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "ResourceShop", "view")
  standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "MutiplayerLobby", "view")
  standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "Shop", "view")
  standReportEvent("1", "MINI_HOMEPAGE_MAINFUNCTION_1", "StartGame", "view")
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "-", "view")
  local friendBubbleType = GetFriendBubbleTypeJustForReport()
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Friend", "view", {standby1 = friendBubbleType})
  local redVisibleCode = self:ReportRedTipsIsVisible("btn_community.tips_reddot")
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "Community", "view", {standby2 = redVisibleCode})
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "MyHomeland", "view")
  local redVisibleCode = self:ReportRedTipsIsVisible("btn_fruit.tips_reddot")
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "MyHomeLandFruit", "view", {standby2 = redVisibleCode})
  local param = self.view.root:getChildByPath("btn_battlepass.tips_reddot"):isVisible() and 1 or 0
  local redVisibleCode = self:ReportRedTipsIsVisible("btn_battlepass.tips_reddot")
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "BattlePass", "view", {standby1 = param, standby2 = redVisibleCode})
  local redVisibleCode = self:ReportRedTipsIsVisible("btn_vip.tips_reddot")
  standReportEvent("1", "MINI_HOMEPAGE_BOTTOM_1", "VipEntry", "view", {standby2 = redVisibleCode})
end

return mainCtrl
