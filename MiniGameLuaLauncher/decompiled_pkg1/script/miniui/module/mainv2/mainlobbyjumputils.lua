local MainLobbyJumpUtils = Class("MainLobbyJumpUtils")

local function _DebugV2LobbyLog(...)
  DebugV2LobbyLog("[MainLobbyJumpUtils]", ...)
end

function MainLobbyJumpUtils:openSurvival(params)
  params = params or {}
  local ui = MainLobbyMgr:GetLobbyUI()
  params.noReqShop = ui and ui:IsGotoMyWorld() or false
  _DebugV2LobbyLog("\230\137\147\229\188\128\231\148\159\229\173\152\229\134\146\233\153\169\230\136\150\229\173\152\230\161\163\228\184\173\229\191\131")
  standReportEvent("9999", "HOME_PAGE_INFO", "MyWorlds", "click")
  JumpToLocalMap(params)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyLocalMapBtn")
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.Survival)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Survival, true)
end

function MainLobbyJumpUtils:openMultiPlayer(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\232\129\148\230\156\186\229\164\167\229\142\133")
  ReportTraceidMgr:setTraceid("lobby")
  standReportEvent("9999", "HOME_PAGE_INFO", "Multiplay", "click")
  JumpToMultiplayer()
  GetInst("ExternalRecommendMgr"):ClearJumpRoomFrameInfo()
  local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(3)
  if adsType then
    ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType)
  end
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.MultiPlayer)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.MultiPlayer, true)
end

function MainLobbyJumpUtils:openSocialHall(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\231\164\190\228\186\164\229\164\167\229\142\133")
  local standby1 = GetInst("SimpleGuide_GuideFinger"):IsGuidePass() and 1 or 0
  standReportEvent("9999", "MINI_HOMEPAGE_MAINFUNCTION_1", "SocialHallButton", "click", {standby1 = standby1})
  if setReportParamsCache then
    setReportParamsCache("9999", "HOME_PAGE_INFO", "SocialHallButton")
  end
  GetInst("SocialHallDataMgr"):JumpToSocialScene(function(isOK)
    SetEnterMainMenuBy("socialhall")
  end)
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.SocialHall)
end

function MainLobbyJumpUtils:openSetting(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\232\174\190\231\189\174")
  standReportEvent("9999", "HOME_PAGE_INFO", "SettingBtn", "click")
  JumpToSettingFrame()
end

function MainLobbyJumpUtils:openEmail(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\233\130\174\228\187\182")
  standReportEvent("9999", "HOME_PAGE_INFO", "ConfigBtn", "click", {
    standby1 = G_V2LobbyConstants.EUIType.Email
  })
  JumpToMailFrame()
end

function MainLobbyJumpUtils:openWelfare()
  _DebugV2LobbyLog("\230\137\147\229\188\128\231\166\143\229\136\169")
  local patService = activity_home_patService:GetInst()
  if not patService:getMsgComplete() then
    return
  end
  threadpool:work(function()
    standReportEvent("9999", "HOME_PAGE_INFO", "ConfigBtn", "click", {
      standby1 = G_V2LobbyConstants.EUIType.Welfare
    })
    ActivityMainCtrl:RequestWelfareRewardData()
    JumpToActivityFrame(3, 2)
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.WelfarePush)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.WelfarePush, true)
  end)
end

function MainLobbyJumpUtils:openActivity()
  _DebugV2LobbyLog("\230\137\147\229\188\128\230\180\187\229\138\168")
  threadpool:work(function()
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyActivityBtn")
    MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_TOP_1", "Activity", "click", false)
    ActivityMainCtrl:RequestWelfareRewardData()
    JumpToActivityFrame(2, 2)
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.WelfarePush)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.WelfarePush, true)
  end)
end

function MainLobbyJumpUtils:openDownload(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\232\181\132\230\186\144\228\184\139\232\189\189")
  standReportEvent("9999", "HOME_PAGE_INFO", "DownloadBtn", "click", {
    standby1 = G_V2LobbyConstants.EUIType.Download
  })
  ShowModuleResDownloader({})
  MainLobbyMgr:UpdateLobbyView({downloadTipsStatus = 0})
end

function MainLobbyJumpUtils:openShop(params)
  ShowLoadLoopFrame2(true, "LobbyFrame")
  
  local function checkOpenShop()
    _DebugV2LobbyLog("\230\137\147\229\188\128\229\149\134\229\159\142")
    GetInst("MinilobbyPupTextMgr"):OnTipsHide("ShopTextTip")
    standReportEvent("9999", "HOME_PAGE_INFO", "Shop", "click")
    JumpToShop()
  end
  
  threadpool:work(function()
    _DebugV2LobbyLog("\232\175\183\230\177\130\229\149\134\229\159\142\230\149\176\230\141\174 from openShop")
    ShopInit()
    checkOpenShop()
    ShowLoadLoopFrame2(false, "LobbyFrame")
  end)
end

function MainLobbyJumpUtils:openFriend(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\229\165\189\229\143\139")
  MiniLobbyStandReportSingleEvent("HOME_PAGE_INFO", "Friend", "click")
  JumpToChat()
  InteractiveBtn_OnClick()
  HideMiniLobby()
end

function MainLobbyJumpUtils:openDressUp(params)
  threadpool:work(function()
    threadpool:wait(0)
    standReportEvent("9999", "HOME_PAGE_INFO", "RoleModel", "click")
    CheckLobbyAvtMode()
    _DebugV2LobbyLog("\230\137\147\229\188\128\232\163\133\230\137\174 lobbyIsAvtModel=", lobbyIsAvtModel, ",lobbyIsSkinModel=", lobbyIsSkinModel)
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    local inst = GetInst("SkinShopRecommendConfig")
    if lobbyIsAvtModel and inst then
      local tabData = inst:getTabData()
      ShopJumpTabView(shoptabDta.customSkinLib, nil, {
        tabType = tabData.ownedCustomSkinLib.index
      })
    elseif lobbyIsSkinModel then
      ShopJumpTabView(shoptabDta.skinLib, nil, {tabType = 2})
    else
      ShopJumpTabView(shoptabDta.role)
    end
  end)
end

function MainLobbyJumpUtils:openProfile(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\228\184\170\228\186\186\228\184\173\229\191\131")
  MiniLobbyStandReportSingleEvent("HOME_PAGE_INFO", "UserInfoBar", "click")
  DoRealNameAuthWithCheck(function()
    local function callback()
      threadpool:notify("newpalyer.showauthbox")
    end
    
    local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(6)
    if adsType and ShowIdentityNameAuthFrame(nil, nil, nil, callback, callback, adsType) then
      threadpool:wait("newpalyer.showauthbox")
    end
  end)
  JumpToPlayerCenter("MainV2Lobby", AccountManager:getUin())
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.Profile)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Profile, true)
end

function MainLobbyJumpUtils:openMoreGame(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\229\183\165\229\157\138")
  standReportEvent("9999", "HOME_PAGE_INFO", "MoreWorlds", "click")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/c_hpm_common"
    })
    GetInst("MiniUIManager"):OpenUI("NewMiniWorksFrame", "miniui/miniworld/newMiniWorks", "NewMiniworksAutoGen", {})
  else
    MiniLobbyFrameCenterMiniWorks_OnClick(true)
  end
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.MoreGame)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.MoreGame, true)
end

function MainLobbyJumpUtils:JumpByConfig()
  local csvCfg = GetInst("CsvEnterManager"):GetEnterFitCfg(GameEnum.EnterModule.Homeland)
  if csvCfg and type(csvCfg.Button) == "number" then
    if setReportParamsCache then
      setReportParamsCache("9999", "HOME_PAGE_INFO", "SocialHallButton")
    end
    local standby1 = GetInst("SimpleGuide_GuideFinger"):IsGuidePass() and 1 or 0
    standReportEvent("9999", "MINI_HOMEPAGE_MAINFUNCTION_1", "SocialHallButton", "click", {standby1 = standby1})
    global_jump_ui(csvCfg.Button)
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.SocialHall)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.SocialHall, true)
  elseif IsEnableHomeLand and IsEnableHomeLand() then
    standReportEvent("9999", "MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", "click")
    
    local function callback()
      threadpool:notify("newpalyer.showauthbox")
    end
    
    local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(5)
    if adsType and ShowIdentityNameAuthFrame(nil, nil, nil, callback, callback, adsType) then
      threadpool:wait("newpalyer.showauthbox")
    end
    if setReportParamsCache then
      setReportParamsCache(9999, "MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", g_stat_game_src.lobby_to_home)
    end
    EnterOwnHomeLand()
  else
    standReportEvent("9999", "MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", "click")
    JumpToHomeChest()
  end
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyHomeChestBtn")
end

function MainLobbyJumpUtils:doAddMiniBean(params)
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "MiniBeanTopUp", "click")
  JumpToBeanConvertFrame()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMiniBeanBtn")
end

function MainLobbyJumpUtils:doAddMiniCoin(params)
  MiniLobbyStandReportSingleEvent("MINI_HOMEPAGE_TOP_1", "MiniCoinTopUp", "click")
  JumpToMiniCoinRechargeFrame()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMiniCoinBtn")
end

function MainLobbyJumpUtils:doAddMiniPoint(params)
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.advert, 1)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyPointPackBtn")
  standReportEvent("9999", "MINI_HOMEPAGE_TOP_1", "MiniPoint", "click")
end

function MainLobbyJumpUtils:openActivityNotice()
  threadpool:work(function()
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyActivityBtn")
    standReportEvent(9999, "MINI_HOMEPAGE_TOP_1", "Activity", "click", false)
    ActivityMainCtrl:RequestWelfareRewardData()
    JumpToActivityFrame(4, 2)
  end)
end

function MainLobbyJumpUtils:openBP(params)
  GetInst("MinilobbyPupTextMgr"):OnTipsHide("BattlePassTextTip")
  JumpToBattlePass(true)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "BattllePassBtn")
  standReportEvent(9999, "MINI_HOMEPAGE_BOTTOM_1", "BattlePass", "click", {standby1 = 0})
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BpPush)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.BpPush, true)
end

function MainLobbyJumpUtils:openMatch(params)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMatchBtn")
  standReportEvent(9999, "MINI_HOMEPAGE_BOTTOM_1", "Competition", "click", false)
  JumpToMatch()
end

function MainLobbyJumpUtils:openHomeLand(params, isHomeLand)
  standReportEvent(9999, "MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", "click")
  if isHomeLand and IsEnableHomeLand and IsEnableHomeLand() then
    local function callback()
      threadpool:notify("newpalyer.showauthbox")
    end
    
    local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(5)
    if adsType and ShowIdentityNameAuthFrame(nil, nil, nil, callback, callback, adsType) then
      threadpool:wait("newpalyer.showauthbox")
    end
    if setReportParamsCache then
      setReportParamsCache(9999, "MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", g_stat_game_src.lobby_to_home)
    end
    InsertStandReportGameOpenParamArg({
      sceneid = "9999",
      cardid = "MINI_HOMEPAGE_MAINFUNCTION_1",
      compid = "MyHomeland",
      isReportAppsFlyer = true
    })
    EnterOwnHomeLand()
  else
    JumpToHomeChest()
  end
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyHomeChestBtn")
end
