local MiniLobbyExCtrl = Class("MiniLobbyExCtrl", ClassList.UIBaseCtrl)

function MiniLobbyExCtrl:Create(param)
  return ClassList.MiniLobbyExCtrl.new(param)
end

function MiniLobbyExCtrl:Init(param)
  self.define.EnvId = get_game_env()
  self.define.ApiId = GetClientInfo():getApiId()
  self.define.RedTagDef = {
    Top = {
      "RoleInfoHeadPosting",
      "RoleInfoHeadAchieve",
      "Setting",
      "Mail",
      "Buddy",
      "Gift",
      "FacebookThumbUp",
      "Community",
      "VideoLive",
      "Subscribe",
      "Match",
      "GuanBanFuliBtn",
      "QQBlueVipBtn",
      "7k7kBlueVipBtn",
      "ShouQBtn",
      "BindQQBtn",
      "ChannelRewardBtn"
    },
    Center = {"HomeChest"},
    Right = {
      "Activity",
      "ARFactory",
      "Shop",
      "BattlePass"
    }
  }
  self.define.monthsDef = {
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
  self.define.noticeBoardChangeAlpha = 0.05
  self.define.NewGuideStep = g_OverseaCusEnum.NewGuideStep
  self.define.FingerScale = 1
  self.define.ScaleSpeed = 0.1
end

function MiniLobbyExCtrl:Start()
  Log("-------- MiniLobbyExFrame Start")
  getglobal("MiniLobbyEx"):setUpdateTime(0.05)
  self:Register()
  self.view:Start()
  Lite:InitInterceptedFunctions()
  if isAbroadEvn() == false and IsOverseasVer() == false then
    ReNameRegisterServiceListeners()
  end
  if self.define.ApiId == 2 then
    ns_a4399.func.downloadLua()
  end
end

function MiniLobbyExCtrl:Refresh()
  Log("-------- MiniLobbyExFrame Refresh")
  self.model:SetChangeAnimCountdown(0)
  self.model:ResetChangeAnimTotalTime()
  local getglobal = _G.getglobal
  if getglobal("StandAloneFrame"):IsShown() then
    getglobal("StandAloneFrame"):Hide()
  end
  if GetClientInfo():isAndroid() and (self.define.ApiId == 13 or self.define.ApiId == 54) then
    threadpool:work(function()
      local uin = AccountManager:getUin()
      local nickname = AccountManager:getNickName()
      if not uin then
        return
      end
      InvocationBuilder():setClassName("org/appplay/platformsdk/TMobileSDK"):setMethodName("ReportUserInfo"):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):addString(tostring(uin)):addString(tostring(nickname)):build():invokeStatic()
    end)
  end
  threadpool:work(function()
    ShopInit()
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
      self:ActiveMiniLobbyRotateNotice()
    end
  end)
  self:CheckVersionParamsLoaded()
  threadpool:work(function()
    if ShareGetMiniBeanType == 0 then
      AccountManager:requestShareGiftInfo()
    end
  end)
  GongNengFrameVipBtnRefresh()
  local bShow = MNSJPC_FirstLoginSetPassWord()
  if not bShow and IsEnableNewLogin and IsEnableNewLogin() then
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_CHECK_OPEN_UPGRADE, {
      uin = AccountManager:getUin()
    })
  end
  if self.model:IsFirstShowLobbyEx() then
    statisticsGameEventNew(730, get_game_lang(), SkinConfigCtrl.getCurUseSkinId() - 1)
    self.model:SetFirstShowLobbyExStatus(false)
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
    if self.define.EnvId ~= 1 then
      ReportWaterInfoAfterLogin()
    end
    if GetClientInfo():isPC() then
      threadpool:work(function()
        if AntiPluginHandle and g_pc_checkantiplugin_thread_onoff and self.define.ApiId ~= 999 then
          threadpool:wait(5)
          AntiPluginHandle:StartAntiPluginThread()
        end
      end)
    end
    local ip = ""
    local accountDelay = 0
    if AccountManager.get_outer_ip_and_delay then
      ip, accountDelay = AccountManager:get_outer_ip_and_delay()
      if ReportMgr and ReportMgr.setIp then
        ReportMgr:setIp(tostring(ip))
      end
    end
    if self.define.ApiId > 300 and ip ~= "" and LoginSuccess == true then
      threadpool:work(function()
        threadpool:wait(10)
        OverseasNetworkInformationCollection(ip, accountDelay)
      end)
      LoginSuccess = false
    else
      Log("ip or accountDelay is nil")
    end
    InitServerUrls()
    MapServiceInit()
    WWW_get_cf_info()
    WWW_get_self_profile()
    if self.define.ApiId < 100 and not IsIosPlatform() then
      ReportCrackToolsInfo()
    end
    if IsShouQChannel(self.define.ApiId) then
      if not AccountManager:getNoviceGuideState("qqvip") then
        Log("kekeke getNoviceGuideState qqvip false")
        self.view:GetRedTagByBtnName("QQBlueVipBtn"):Show()
      end
      StarThreadpoolRemindOpenVip()
    end
    mapservice.searchRecordMap = getkv("works_search") or {}
    
    local function tick_func()
      if isEducationalVersion then
        return
      end
      local chestInfosNum = HomeChestMgr:getChestInfosNum()
      local chestRedTag = self.view:GetRedTagByBtnName("HomeChest")
      chestRedTag:Hide()
      for i = 1, chestInfosNum do
        local chestInfo = HomeChestMgr:getChestInfo(i - 1)
        if nil ~= AccountManager.check_chest_bonus and AccountManager:check_chest_bonus() then
          if GetClientInfo():isEducationLiteGame() == true then
            return
          end
          chestRedTag:Show()
        elseif chestInfo and chestInfo.type ~= 1 and GetFruitRealState(chestInfo) == 2 then
          if GetClientInfo():isEducationLiteGame() == true then
            return
          end
          chestRedTag:Show()
        end
      end
    end
    
    local finish_func = function()
      threadpool:timer(600, 5, tick_func, finish_func)
    end
    threadpool:timer(600, 5, tick_func, finish_func)
    
    local function ingame_announce_tick_func()
      for idx = 1, #ns_notice_by_time do
        if hasDisplayNoticById(ns_notice_by_time[idx].id) == 0 then
          local item_start_time = ns_notice_by_time[idx].start_time
          local item_end_time = ns_notice_by_time[idx].end_time
          local now_time = getServerTime()
          if item_start_time <= now_time and item_end_time >= now_time then
            local inGameAnnounceHandle = getglobal("IngameAnnouncementFrame")
            if inGameAnnounceHandle and not inGameAnnounceHandle:IsShown() and ClientCurGame:isInGame() then
              local content_item = ns_notice_by_time[idx]
              saveInGameAnnounceRecords(ns_notice_by_time[idx].id)
              update_announcement_content(content_item)
              inGameAnnounceHandle:Show()
              statisticsGameEvent(1410, "%d", get_game_lang())
            end
          end
        end
      end
    end
    
    if 0 < #ns_notice_by_time then
      local last_announce_start_time = getLastAnnounceStartTime()
      local max_needed_interval = 0
      if not (last_announce_start_time < getServerTime()) then
        max_needed_interval = last_announce_start_time - getServerTime()
        local ingame_announce_finish_func
        
        function ingame_announce_finish_func()
        end
        
        threadpool:timer(max_needed_interval + 10, 10, ingame_announce_tick_func, ingame_announce_finish_func)
      end
    end
    FunctionLimitCtrl:Init()
    if Android:IsAndroidChannel(self.define.ApiId) then
      js_getUrlParams()
      GetAndroidPrivacyShow()
    end
  else
    check_global_timed_event()
    if GetInst("ComeBackSysConfig"):GetCfgByKey("switchaccount") then
      WWW_file_comeback_status()
      GetInst("ComeBackSysConfig"):SetSwitchAccountStatus(false)
      GetInst("ComeBackSysConfig"):SetAdventurePanelRefreshState(true)
      GetInst("ComeBackSysConfig"):SetRecordPanelRefreshState(true)
    end
  end
  threadpool:work(function()
    threadpool:wait(0.3)
    BreakLawMapControl:LoadBreakLawMapInfo()
  end)
  self.view:Refresh()
  self:SetRoleView()
  self:IsShowBirthSelect()
  AccountGameModeClass:UpGameModeUI()
  if not beginGameJoinInCallback then
    threadpool:work(function()
      self:StandReportViewEvent()
    end)
  else
    beginGameJoinInCallback = false
  end
  if not NewbieGuideManager or not NewbieGuideManager:IsSwitch() then
    CreateMapGuide()
  end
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
  if GetInst("ShopConfig"):CommonCheckRedPointCanShow(true) then
    self.view:GetRedTagByBtnName("Shop"):Show()
  else
    self.view:GetRedTagByBtnName("Shop"):Hide()
  end
  RefreshBattlePassRedPoint(true)
  threadpool:work(function()
    self:TopFiveButton_HandleRedTag("Community")
    self:TopFiveButton_HandleRedTag("VideoLive")
    if self.view:GetBtnByBtnName("Subscribe"):IsShown() then
      self:TopFiveButton_HandleRedTag("Subscribe")
    end
    if self.view:GetBtnByBtnName("FacebookThumbUp"):IsShown() then
      self:TopFiveButton_HandleRedTag("FacebookThumbUp")
    end
    if self.view:GetBtnByBtnName("Match"):IsShown() then
      self:TopFiveButton_HandleRedTag("Match")
    end
  end)
  if (self.define.EnvId == 1 or self.define.EnvId == 10) and AccountManager.get_user_birthday then
    local t_tableInfo = AccountManager:get_user_birthday()
    if t_tableInfo and next(t_tableInfo) ~= nil then
    else
      local netPower = GetClientInfo():getNetworkSignal() or 0
      if GetNetworkState() ~= 0 and 1 < netPower and not IsStandAloneMode("") then
        self.view:SetBirthSelectShow(true)
      end
    end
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
  end)
  local ShouQBtn = self.view:GetBtnByBtnName("ShouQBtn")
  local ShouQBtnRedTag = self.view:GetRedTagByBtnName("ShouQBtn")
  local bindQQBtn = self.view:GetBtnByBtnName("BindQQBtn")
  local bindBtnQQRedTag = self.view:GetRedTagByBtnName("BindQQBtn")
  if isShouQPlatform() then
    bindQQBtn:Hide()
    bindBtnQQRedTag:Hide()
    if iOSShouQConfig(3, true) then
      GetInst("UIManager"):Open("MiniLobbyShouQFriends")
    end
    if isAndroidShouQ() then
      threadpool:work(function()
        local shouq_config = ns_version.qqvip
        if shouq_config and shouq_config.open == 1 then
          ShouQBtn:Show()
          local shouq_config_red = shouq_config.red_mark
          if shouq_config_red then
            local cd = shouq_config_red.cd
            local count = shouq_config_red.count
            local currentTime = os.time()
            local lastTime = getkv("shouq_red_tag") or 0
            if cd <= currentTime - lastTime and 0 < count then
              ShouQBtnRedTag:Show()
              setkv("shouq_red_tag", currentTime)
              shouq_config_red.count = count - 1
            end
          end
        end
      end)
    elseif iOSShouQConfig(8, false) then
      ShouQBtn:Show()
    else
      ShouQBtn:Hide()
      ShouQBtnRedTag:Hide()
    end
  else
    if IsUIFrameShown("MiniLobbyShouQFriends") then
      GetInst("UIManager"):Close("MiniLobbyShouQFriends")
    end
    ShouQBtn:Hide()
    ShouQBtnRedTag:Hide()
    local hasBindedQQ = AccountManager:isbindopenid("qq")
    if iOSBindingQQIcon(1) and not hasBindedQQ and isIOSShouQ() then
      bindQQBtn:Show()
      if iOSBindingQQIcon(2) then
        bindBtnRedTag:Hide()
      else
        bindBtnRedTag:Hide()
      end
    else
      bindQQBtn:Hide()
      bindBtnQQRedTag:Hide()
    end
  end
  if not gLoadOtherUserWorlds then
    LoadOtherUserWorlds()
  end
  MiniLobbyFrame_OnShowCallbackExt(MiniLobbyFrame_FirstShow_EventFlag)
end

function MiniLobbyExCtrl:Reset()
  local player
  local roleview = self.view:GetRoleView()
  roleview:stopEffect(1038, 0)
  roleview:detachActorBody()
  if player == nil then
    return
  end
end

function MiniLobbyExCtrl:Update()
  self.model:UpdateChangeAnimCountdown(arg1)
  if self.model:GetChangeAnimCountdown() >= self.model:GetChangeAnimTotalTime() then
    self.model:SetChangeAnimCountdown(0)
    self.model:ResetChangeAnimTotalTime()
    local curAnim = self.model:GetRandomAnim(lobbyIsSkinModel and 2 or lobbyIsAvtModel and 3 or 1)
    if curAnim then
      self.view:GetRoleView():playActorAnim(curAnim, 0)
      self.model:SetCurRoleViewAnimSeqID(curAnim)
    end
  end
  local rich = self.view:GetNoticeText()
  if rich and rich:IsShown() then
    local disx = rich:GetDispPosX() + self.model:GetNoticeMoveWidthTick()
    rich:SetDispPosX(disx)
    if disx - 50 > rich:getLineWidth(0) then
      rich:SetDispPosX(-750)
    end
  end
  if self.model:GetNoticeBoardSlowHideStart() and not self.view:UpdateNoticeBoardAlpha(self.define.noticeBoardChangeAlpha) then
    self.model:SetNoticeBoardSlowHideStart(false)
  end
  self:CheckVersionParamsLoaded()
  if 0 <= self.model:GetcheckVipRewardInfoTotalTime() then
    self.model:SetcheckVipRewardInfoTotalTime(self.model:GetcheckVipRewardInfoTotalTime() - arg1)
    self.model:SetcheckVipRewardInfoCountdown(self.model:GetcheckVipRewardInfoCountdown() - arg1)
    if 0 >= self.model:GetcheckVipRewardInfoCountdown() then
      GongNengFrameVipBtnRefresh()
      SetGuanBanFuliBtnAndRedFlagsShown()
      self.model:SetcheckVipRewardInfoCountdown(3)
      IsShowVip7k7kBtn(self.view:GetBtnByBtnName("7k7kBlueVipBtn"))
    end
  end
  self:CheckSrcPathIsDownComplete()
  UpdateUI_WaterMark("MiniLobbyExWaterMarkFrameFont")
  getglobal("MiniLobbyExWaterMarkFrameFont"):SetBlendAlpha(0.5)
  local FingerScale = self.define.FingerScale
  local ScaleSpeed = self.define.ScaleSpeed
  local finger = self.view:GetLocalMapFinger()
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
    self.define.FingerScale = FingerScale
    self.define.ScaleSpeed = ScaleSpeed
  end
end

function MiniLobbyExCtrl:Register()
  self:AddGameEvent()
end

function MiniLobbyExCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.UseStashResult, function(context)
    NewEventBridgeOldEvent(GameEventType.UseStashResult, context)
    arg1 = GameEventType.UseStashResult
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.WatchAdResult, function(context)
    NewEventBridgeOldEvent(GameEventType.WatchAdResult, context)
    arg1 = GameEventType.WatchAdResult
    threadpool:work(function()
      self:HandleEvent()
    end)
  end)
  SubscribeGameEvent(nil, GameEventType.TraceRouteParam, function(context)
    NewEventBridgeOldEvent(GameEventType.TraceRouteParam, context)
    arg1 = GameEventType.TraceRouteParam
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniLobbyFrameEnter, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniLobbyFrameEnter, context)
    arg1 = GameEventType.MiniLobbyFrameEnter
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.ActorBodyAnimEnd, function(context)
    NewEventBridgeOldEvent(GameEventType.ActorBodyAnimEnd, context)
    arg1 = GameEventType.ActorBodyAnimEnd
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.LoadDeveloperInfo, function(context)
    NewEventBridgeOldEvent(GameEventType.LoadDeveloperInfo, context)
    arg1 = GameEventType.LoadDeveloperInfo
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.CallLuaString, function(context)
    NewEventBridgeOldEvent(GameEventType.CallLuaString, context)
    arg1 = GameEventType.CallLuaString
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.ScreenImageCapturer, function(context)
    NewEventBridgeOldEvent(GameEventType.ScreenImageCapturer, context)
    arg1 = GameEventType.ScreenImageCapturer
    self:HandleEvent()
  end)
end

function MiniLobbyExCtrl:HandleEvent()
  if not isEnableNewMiniLobby() then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GIE_MINICOIN_CHANGE" then
    self:UpdateMiniBeanOrCoin("NewStoreFrameTopMyMiniCoin")
  elseif eventName == "GIE_MINIBEAN_CHANGE" then
    self:UpdateMiniBeanOrCoin("NewStoreFrameTopMyMiniBean")
  elseif eventName == "GE_CALL_LUA_STRING" then
    local funcLuaString = loadstring(eventData.body.callluastringinfo.luaString)
    funcLuaString()
  elseif eventName == "GE_WATCH_AD_RESULT" then
    OnWatchADResult(eventData.body.watchadresult.result)
  elseif eventName == "GE_TRACE_ROUTE_PARAM" then
    OnTraceRouteInfoResult(eventData.body.traceroute.index, eventData.body.traceroute.traceInfo)
  elseif eventName == "GE_LOAD_DEVELOPER_INFO" then
    loadDeveloperInfo()
  elseif eventName == "TP_SCREEN_IMAGE_CAPTURER" then
    if GetClientInfo():isPC() or IsIosPlatform() then
      SetSnapshottypeValue(101)
      SnapshotForShare:requestSaveSnapshot(1)
    end
  elseif eventName == "GE_USE_STASH_RESULT" then
    local num = eventData.body.useStash.num
    local t_GetItems = {}
    for i = 1, num do
      local itemId = eventData.body.useStash.getitemid[i - 1]
      local itemNum = eventData.body.useStash.getitemnum[i - 1]
      table.insert(t_GetItems, {id = itemId, num = itemNum})
    end
    SetGameRewardFrameInfo(GetS(3160), t_GetItems, "")
  elseif eventName == "GE_ACTORBODY_ANIM_END" then
    if IsMiniLobbyShown() then
      local seqid = eventData.body.animSeqID.seqid
      local curSeqid = self.model:GetCurRoleViewAnimSeqID()
      if curSeqid and curSeqid == seqid and seqid ~= 100108 then
        self.view:GetRoleView():playActorAnim(100100, 0)
        self.model:SetCurRoleViewAnimSeqID(nil)
      end
      local roleview = self.view:GetRoleView()
      if roleview:IsShown() then
        local body = roleview:getActorBody()
        body = tolua.cast(body, "ActorBody")
        if body and seqid == 100108 and body.getPlayerIndex and 0 < body:getPlayerIndex() then
          local skinModel = body:getSkinID()
          if skinModel == 74 or skinModel == 75 or skinModel == 76 then
            local skinDef = RoleSkinCsv:get(skinModel)
            if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
              roleview:playActorAnim(100401, 0)
            end
          end
        end
      end
    end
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
    if not FilterMgr.isAddString then
      threadpool:work(function()
        threadpool:wait(3)
        FilterMgr.AddStringToClient()
        SetRoleInfo()
        AfterSetRoleInfo()
      end)
    end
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
      gFunc_IsCef3CanUse()
      if not GetInst("BrowserReferenceHandle"):HasInitCefBrowser() then
        GetInst("BrowserReferenceHandle"):InitCefBrowser()
      end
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
    local apiId = GetClientInfo():GetAppId()
    if apiId == 57 or apiId == 37 then
      local hasBindedKuaishou = AccountManager:isbindopenid("kuaishou")
      if check_apiid_ver_conditions(ns_version.kuaishou_bind) and ns_version.kuaishou_bind.onshow == 1 and not hasBindedKuaishou and not GetInst("UIManager"):GetCtrl("KuaiShouBindMessageBox") then
        GetInst("UIManager"):Open("KuaiShouBindMessageBox")
      end
    end
  end
end

function MiniLobbyExCtrl:ResourceShop_OnClick()
  if IsStandAloneMode() then
    return
  end
  GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromLobby)
  local ret = OpenResShop()
  if ret then
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
    if not ctrl then
      GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
      GetInst("UIManager"):Close("ResourceCenter")
    end
    statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyResources")
  end
end

function MiniLobbyExCtrl:ResourceShop_OnMouseUp()
end

function MiniLobbyExCtrl:ResourceShop_OnMouseDown()
end

function MiniLobbyExCtrl:MiniWorks_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "WorkShop", "click")
  JumpToMiniWorks()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyMiniWorksBtn")
end

function MiniLobbyExCtrl:MiniWorks_OnMouseUp()
end

function MiniLobbyExCtrl:MiniWorks_OnMouseDown()
end

function MiniLobbyExCtrl:LocalMap_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "StartGame", "click")
  ReportEventToAppsFlyer("9999", "MINI_HOMEPAGE_MAINFUNCTION_1", "StartGame", "click")
  JumpToLocalMap()
  if GameUIGuideStep == 1 then
    SetGuideStep(GetGuideStep() + 1)
  end
  self:DoMapArchiveGuide()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyLocalMapBtn")
  if self.view.LocalMapFinger:IsShown() then
    standReportEvent("39", "NEWPLAYER_HOMEPAGE_GUIDE", "StartGame", "click")
  end
end

function MiniLobbyExCtrl:LocalMap_OnMouseUp()
  getglobal("MiniLobbyFrameCenterLocalMapPic"):SetSize(465, 517)
end

function MiniLobbyExCtrl:LocalMap_OnMouseDown()
  getglobal("MiniLobbyFrameCenterLocalMapPic"):SetSize(465, 510)
end

function MiniLobbyExCtrl:Multiplayer_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "MutiplayerLobby", "click")
  JumpToMultiplayer()
  if GameUIGuideStep == self.define.NewGuideStep.CLICKMULTIPLAYER then
    SetIsGuideMode(true)
    NewGuideAddStep()
  end
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyMultiplayerBtn")
end

function MiniLobbyExCtrl:Multiplayer_OnMouseUp()
  getglobal("MiniLobbyFrameCenterMultiplayerPic"):SetSize(356, 517)
end

function MiniLobbyExCtrl:Multiplayer_OnMouseDown()
  getglobal("MiniLobbyFrameCenterMultiplayerPic"):SetSize(356, 510)
end

function MiniLobbyExCtrl:HomeChest_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", "click")
  if IsEnableHomeLand and IsEnableHomeLand() then
    EnterOwnHomeLand()
  else
    JumpToHomeChest()
  end
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyHomeChestBtn")
end

function MiniLobbyExCtrl:HomeChest_OnMouseUp()
end

function MiniLobbyExCtrl:HomeChest_OnMouseDown()
end

function MiniLobbyExCtrl:PlayerCenter_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "PersonInformation", "click")
  JumpToPlayerCenter(nil, AccountManager:getUin())
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyPlayerCenterBtn")
end

function MiniLobbyExCtrl:MiniCoin_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "MiniCoinTopUp", "click")
  JumpToMiniCoinRechargeFrame()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyMiniCoinBtn")
end

function MiniLobbyExCtrl:MiniBean_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "MiniBeanTopUp", "click")
  JumpToBeanConvertFrame()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyMiniBeanBtn")
end

function MiniLobbyExCtrl:UpdateMiniBeanOrCoin(btnUI)
  Log("MiniLobbyEx UpdateMiniBeanOrCoin: btnUI = " .. btnUI)
  self.view:SetMiniMoneyInfo(btnUI, true)
end

function MiniLobbyExCtrl:GuanBanFuliBtn_OnClick()
  JumpToGuanBanFuliFrame()
end

function MiniLobbyExCtrl:Setting_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "Setting", "click")
  JumpToSettingFrame()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbySettingBtn")
end

function MiniLobbyExCtrl:Mail_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "Email", "click")
  JumpToMailFrame()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyMailBtn")
end

function MiniLobbyExCtrl:Buddy_OnClick()
  JumpToChat()
  InteractiveBtn_OnClick()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyBuddyBtn")
end

function MiniLobbyExCtrl:Community_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "Community", "click")
  standReportEvent("58", "MINI_COMMUNITY_CONTAINER", "Enter", "click")
  if not GetClientInfo():isPC() then
    g_community_enter_stamp = os.time()
  end
  JumpToCommunity()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "ShequBtn")
end

function MiniLobbyExCtrl:VideoLive_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "Broadcast", "click")
  JumpToVideoLive()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyVideoLiveBtn")
end

function MiniLobbyExCtrl:Match_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "Competition", "click")
  JumpToMatch()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyMatchBtn")
end

function MiniLobbyExCtrl:Subscribe_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "Subscription", "click")
  JumpToSubscribe()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyFrameBottomSubscribeBtn")
end

function MiniLobbyExCtrl:Gift_OnClick()
  JumpToGiftFrame()
end

function MiniLobbyExCtrl:FacebookThumbUp_OnClick()
  JumpToFacebookThumbUp()
end

function MiniLobbyExCtrl:CheckVersionParamsLoaded()
  if not self.model:GetVersionLoadChecked() and GetChannelConfig():hasVersionParamsLoaded() then
    self.model:SetVersionLoadChecked(true)
    if GetClientInfo():GetAppId() == 2 and GetChannelConfig():getVersionParamInt("Account4399OpBtn", 1) == 1 then
      self.view:Set4399LoginBtnShown(true)
    else
      self.view:Set4399LoginBtnShown(false)
    end
  end
end

function MiniLobbyExCtrl:CheckComeBackShow()
  self.view:CheckComeBackShow()
end

function MiniLobbyExCtrl:ComeBackBtn_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_CHANGEDFUNCTION_1", "ReturnGift", "click")
  JumpToComeBack()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyReturnSystem")
end

function MiniLobbyExCtrl:Activity_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_UNCHANGEDFUNCTION_1", "Activity", "click")
  JumpToActivityFrame()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyActivityBtn")
end

function MiniLobbyExCtrl:ARFactory_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_UNCHANGEDFUNCTION_1", "StarShop", "click")
  if not GetInst("UIManager"):GetCtrl("ShopCustomSkinLib") then
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.customSkinLib, 1)
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
  GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):ARFactoryBtnClicked()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbySkinAR")
end

function MiniLobbyExCtrl:Shop_OnClick()
  self:StandReportSingleEvent("MINI_HOMEPAGE_UNCHANGEDFUNCTION_1", "Shop", "click")
  JumpToShop()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyStoreBtn")
end

function MiniLobbyExCtrl:BattlePass_OnClick()
  JumpToBattlePass()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "BattllePassBtn")
end

function MiniLobbyExCtrl:SetRoleView()
  local player = GetPlayer2Model()
  if player == nil then
    return
  end
  local enterAnimID = self.model:GetEnterRandomAnim(lobbyIsSkinModel and 2 or lobbyIsAvtModel and 3 or 1)
  self.model:SetCurRoleViewAnimSeqID(enterAnimID)
  local roleview = self.view:GetRoleView()
  local actorBody = roleview:getActorBody(0)
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleview:detachActorBody(actorBody)
    else
      actorBody:detachUIModelView(roleview)
    end
  end
  if lobbyIsAvtModel then
    player = UIActorBodyManager:getAvatarBody(97, false)
  end
  player:stopAnimBySeqId(100108)
  player:stopAnimBySeqId(100100)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleview:attachActorBody(player, 0, false)
  else
    player:attachUIModelView(roleview, 0, false)
  end
  player:setScale(1)
  if player and t_exhibition.mood_icon and t_exhibition.mood_icon ~= "" then
    print("mood_icon = " .. t_exhibition.mood_icon)
    local id, effect = ZoneGetModeViewAnimId(t_exhibition.mood_icon)
    if lobbyIsAvtModel then
      player = UIActorBodyManager:getAvatarBody(97, false)
    else
      player = GetPlayer2Model()
    end
    if player == nil then
      return
    end
    player:stopAnimBySeqId(id)
    if effect and "" ~= effect then
      print("ZoneStopPlayAnim:222:" .. ", effect = " .. effect)
      local exhibitionCenterRoleView = getglobal(t_exhibition:getModelViewUiName())
      if exhibitionCenterRoleView:IsShown() then
        exhibitionCenterRoleView:stopEffect(effect, 0)
      end
    end
  end
  roleview:setRotateAngle(0)
  roleview:playActorAnim(enterAnimID, 0)
  player:setAnimSwitchIsCall(true)
  roleview:playEffect(1038, 0)
  local skinModel = AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      if skinDef.ShowTimeEffect ~= nil and enterAnimID == 100108 then
        roleview:playEffect(skinDef.ShowTimeEffect, 0)
      end
      roleview:setBackground("")
    end
  end
end

function MiniLobbyExCtrl:RoleRotateView_OnMouseDown()
  self.model:SetModelViewAngle(self.view:GetRoleView():getRotateAngle())
end

function MiniLobbyExCtrl:RoleRotateView_OnMouseUp()
end

function MiniLobbyExCtrl:RoleRotateView_OnMouseMove()
  local posX = self.view:GetRoleView():getActorPosX()
  local posY = self.view:GetRoleView():getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + self.model:GetModelViewAngle()
    ActorAnimCtrl.IsAngle = false
    self.view:GetRoleView():setRotateAngle(angle)
  end
end

function MiniLobbyExCtrl:ChangeView_OnClick()
  local curTime = AccountManager:getSvrTime()
  if curTime - self.model:GetChangeAnimLastClickTime() >= self.model:GetChangeAnimOffsetTime() then
    self.model:SetChangeAnimLastClickTime(curTime)
    self.model:SetChangeAnimCountdown(0)
    local curAnim = self.model:GetClickRandomAnim(lobbyIsSkinModel and 2 or lobbyIsAvtModel and 3 or 1)
    if curAnim then
      self.view:GetRoleView():playActorAnim(curAnim, 0)
      self.model:SetCurRoleViewAnimSeqID(curAnim)
    end
  end
  self:StandReportSingleEvent("MINI_HOMEPAGE_MODELINTERACTION_1", "Interact", "click")
end

local clickwifisupport = true

function MiniLobbyExCtrl:Shrink_OnClick()
  if (IsOverseasVer() or Android:IsBlockArt()) and clickwifisupport == true then
    local uin = AccountManager:getUin() or get_default_uin()
    local country = get_game_country()
    local version = GetClientInfo():GetClientVersionStr()
    local apild = GetClientInfo():GetAppId()
    local ip_list = ClientDnsMgr:getInstance():getDNSStaticsStr()
    ip_list = gFunc_urlEscape(ip_list)
    local conn = loadwwwcache("conn") or "0"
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
    ns_http.func.rpc_string_raw(url, function()
    end)
    threadpool:work(function()
      threadpool:wait(10)
      clickwifisupport = true
    end)
    clickwifisupport = false
  end
  self.view:UpdateTopAreaBtnState()
  statisticsGameEvent(702, "%s", "OnClick", "%lls", "MiniLobbyShrinkBtn")
  local networkState = GetNetworkState()
  if IsStandAloneMode("") then
    ChangeStandAloneMode(false)
  else
    local net_work_power = GetClientInfo():getNetworkSignal() or 0
    if (networkState == 1 or networkState == 2) and net_work_power ~= 0 then
      if net_work_power == 3 then
        ShowGameTips(GetS(25836))
      elseif net_work_power == 2 then
        ShowGameTips(GetS(25837))
      else
        ShowGameTips(GetS(25838))
      end
    else
      MessageBox(5, GetS(25834), function(str)
        if str == "left" then
          ChangeStandAloneMode(true)
        end
      end)
    end
  end
end

function MiniLobbyExCtrl:CheckSrcPathIsDownComplete()
  if self.model:GetSrcPackDownloadParam("checkTime") >= 40 then
    self.model:SetSrcPackDownloadParam("checkTime", 0)
    if self.model:GetSrcPackDownloadParam("needCkeck") then
      Log("MiniLobbyEx ---- CheckSrcPathIsDownComplete !!!")
      if ModFileMgr:IsAllFileDownloadComplete() then
        self.model:SetSrcPackDownloadParam("needCkeck", false)
        Log("MiniLobbyEx ---- XXXXdownload Successful !!!")
        ShowGameTips(GetS(9173), 3)
        statisticsGameEvent(10001, "%d", 4)
      end
    end
  else
    self.model:SetSrcPackDownloadParam("checkTime", self.model:GetSrcPackDownloadParam("checkTime") + 1)
  end
end

function MiniLobbyExCtrl:ActiveMiniLobbyRotateNotice()
  self.model:SetNoticeMoveWidthTick(2)
  local brief = ns_start_notice.brief or ""
  local rich = self.view:GetNoticeText()
  if brief ~= "" then
    rich:Show()
    self.view:SetNoticeText(brief)
    self.model:SetNoticeBoardSlowHideStart(false)
  else
    rich:Hide()
    self.model:SetNoticeBoardSlowHideStart(true)
  end
end

function MiniLobbyExCtrl:CheckTopCommunityShow(isShow)
  if self.view:IsShowCommunity() or isShow then
    self.view:GetBtnByBtnName("Community"):Show()
  else
    self.view:GetBtnByBtnName("Community"):Hide()
  end
  self.view:UpdateTopAreaBtnPosX()
end

function MiniLobbyExCtrl:TopSubscribeUpShow()
  if self.view:IsShowSubscribe() then
    self.view:GetBtnByBtnName("Subscribe"):Show()
  else
    self.view:GetBtnByBtnName("Subscribe"):Hide()
  end
  self.view:UpdateTopAreaBtnPosX()
end

function MiniLobbyExCtrl:TopFiveButton_HandleRedTag(typeName)
  CommunityAndSoOnButton_HandleRedTag(typeName, self.view:GetRedTagByBtnName(typeName))
end

function MiniLobbyExCtrl:TopFiveButton_HandleRedTagClick(typeName)
  CommunityAndSoOnButton_HandleRedTagClick(typeName, self.view:GetRedTagByBtnName(typeName))
end

function MiniLobbyExCtrl:UpdateMiniLobbyExTopBtnState()
  self.view:UpdateTopAreaBtnState()
end

local minilobbyStandReportEventTable = {
  MINI_HOMEPAGE_TOP_1 = {
    PersonInformation = "MiniLobbyExTopRoleInfo",
    Privilege = "MiniLobbyExTopChannelRewardBtn",
    MiniBeanTopUp = "MiniLobbyExTopMiniBean",
    MiniCoinTopUp = "MiniLobbyExTopMiniCoin",
    Email = "MiniLobbyExTopMail",
    Setting = "MiniLobbyExTopSetting",
    Broadcast = "MiniLobbyExTopVideoLive",
    Competition = "MiniLobbyExTopMatch",
    Community = "MiniLobbyExTopCommunity",
    Subscription = "MiniLobbyExTopSubscribe"
  },
  MINI_HOMEPAGE_MAINFUNCTION_1 = {
    StartGame = "MiniLobbyExCenterLocalMap",
    WorkShop = "MiniLobbyExCenterMiniWorks",
    MutiplayerLobby = "MiniLobbyExCenterMultiplayer",
    MyHomeland = "MiniLobbyExCenterHomeChest",
    ResourceShop = "MiniLobbyExCenterResourceShop"
  },
  MINI_HOMEPAGE_MODELINTERACTION_1 = {
    Interact = "MiniLobbyExCenterRoleRotateView"
  },
  MINI_HOMEPAGE_CHANGEDFUNCTION_1 = {
    RealNameRegistration = "MiniLobbyExActivityBoxRealNameBtn",
    ReturnGift = "MiniLobbyExActivityBoxComeBackBtn"
  },
  MINI_HOMEPAGE_UNCHANGEDFUNCTION_1 = {
    Activity = "MiniLobbyExRightActivity",
    Shop = "MiniLobbyExRightShop",
    StarShop = "MiniLobbyExRightARFactory"
  },
  MINI_HOMEPAGE_FRIENDLIST_1 = {}
}

function MiniLobbyExCtrl:StandReportViewEvent()
  local event = "view"
  self:StandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "-", event)
  self:StandReportSingleEvent("MINI_HOMEPAGE_MAINFUNCTION_1", "-", event)
  self:StandReportSingleEvent("MINI_HOMEPAGE_MODELINTERACTION_1", "-", event)
  for cID, oTable in pairs(minilobbyStandReportEventTable) do
    for oID, frameName in pairs(oTable) do
      if IsUIFrameShown(frameName) then
        self:StandReportSingleEvent(cID, oID, event)
      end
    end
  end
end

function MiniLobbyExCtrl:StandReportSingleEvent(cID, oID, event)
  local sID = "1"
  local eventTb
  standReportEvent(sID, cID, oID, event, eventTb)
end

function MiniLobbyExCtrl:GuideContentCloseBtn_OnClick()
  self.view:HideGuidePanel()
  GameUIGuideStep = 0
  CreateMapGuideStep = 1
  CreateMapGuide()
end

function MiniLobbyExCtrl:DoMapArchiveGuide()
  if GameUIGuideStep == 1 or GameUIGuideStep == 2 then
    local ctrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
    if ctrl then
      ctrl.model:SetGuideStep(1)
      ctrl:DoGuide()
    end
  end
end

function MiniLobbyExCtrl:GuideContentNextBtn_OnClick()
  if GameUIGuideStep == 1 then
    statisticsGameEventNew(965, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    self:DoMapArchiveGuide()
  elseif GameUIGuideStep == 2 then
    statisticsGameEventNew(966, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
  elseif GameUIGuideStep == 3 then
    statisticsGameEventNew(967, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
  elseif GameUIGuideStep == 4 then
    statisticsGameEventNew(984, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
  elseif GameUIGuideStep == 5 then
    statisticsGameEventNew(968, GetClientInfo():getDeviceID(), not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, IsSkipFromGuideOrFirstMap and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
  end
  StatisticsTools:send(true, true)
  if GameUIGuideStep == 5 then
    self:GuideContentCloseBtn_OnClick()
    SetGuideStep(7)
  else
    GameUIGuideStep = GameUIGuideStep + 1
    SetGuideStep(GetGuideStep() + 1)
    self.view:UpdateGameGuideUI()
  end
end

function MiniLobbyExCtrl:IsShowBirthSelect()
  if (self.define.EnvId == 1 or self.define.EnvId == 10) and AccountManager.get_user_birthday then
    local t_tableInfo = AccountManager:get_user_birthday()
    if not t_tableInfo or next(t_tableInfo) == nil then
      print("t_tableInfo is empty()--")
      local netPower = GetClientInfo():getNetworkSignal() or 0
      if GetNetworkState() ~= 0 and 1 < netPower and not IsStandAloneMode("") then
        if not self.model:GetIsInitBirthSelectUI() then
          self.view:InitBirthSelectUI()
          self.model:SetIsInitBirthSelectUI(true)
        end
        self.view:SetBirthSelectShow(true)
      end
    end
  end
end

function MiniLobbyExCtrl:BirthSelectOKBtn_OnClick(...)
  local user_birth = self.view:GetSelectBirth()
  if user_birth then
    if AccountManager.set_user_birthday then
      AccountManager:set_user_birthday(user_birth)
    end
    self.view:SetBirthSelectShow(false)
  end
end

function MiniLobbyExCtrl:MonthSelect_OnClick(...)
  local name = this:GetName()
  local parentName = this:GetParentFrame():GetName()
  self.view:MonthSelectUpdateUI(name, parentName)
end

function MiniLobbyExCtrl:BirthTime_OnClick(...)
  local name = this:GetName()
  local parentName = this:GetParentFrame():GetName()
  self.view:ChangeSelectMonthOrYear(name, parentName)
end

function MiniLobbyExCtrl:MonthBar_OnValueChanged(...)
  self.view:UpdateMonthSliderFrame(this:GetValue())
end

function MiniLobbyExCtrl:YearBar_OnValueChanged(...)
  self.view:UpdateYearSliderFrame(this:GetValue())
end

function MiniLobbyExCtrl:MonthSlide_OnMouseWheel(...)
  self.view:UpdateMonthBar()
end

function MiniLobbyExCtrl:YearSlide_OnMouseWheel(...)
  self.view:UpdateYearBar()
end
