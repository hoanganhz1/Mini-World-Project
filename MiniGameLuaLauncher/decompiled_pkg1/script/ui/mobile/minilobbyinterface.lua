local ApiIdsForNewMiniLobby = {
  1,
  79,
  81,
  99,
  199,
  399,
  499
}
local IsFirstShow = true
local IsMiniContentEnter = false
local IsSearchFrameEnter = false
local IsMiniWorksGotoCenter = false
local IsPlayercenterEnter = false
local IsLocalMap = false
local IsLobbyEnter = false
local IsGrayedUI = false
local IsNorecognition = false
local IsTestSwitch = true

function IsNewHomePage()
  return IsGrayedUI
end

function GetIsMiniContentEnter()
  return IsMiniContentEnter
end

function GetIsGrayedUI()
  return IsGrayedUI
end

function SetIsMiniContentEnter(IsStatic)
  IsMiniContentEnter = IsStatic
end

function GetIsSearchFrameEnter()
  return IsSearchFrameEnter
end

function SetIsSearchFrameEnter(IsStatic)
  IsSearchFrameEnter = IsStatic
end

function GetIsMiniWorksGotoCenter()
  return IsMiniWorksGotoCenter
end

function SetIsMiniWorksGotoCenter(IsStatic)
  IsMiniWorksGotoCenter = IsStatic
end

function GetIsPlayercenterEnter()
  return IsPlayercenterEnter
end

function SetIsPlayercenterEnter(IsStatic)
  IsPlayercenterEnter = IsStatic
end

function GetIsLocalMap()
  return IsLocalMap
end

function SetIsLocalMap(IsStatic)
  IsLocalMap = IsStatic
end

function GetIsNorecognition()
  return IsNorecognition
end

function SetIsLobbyEnter(IsStatic)
  IsLobbyEnter = IsStatic
end

function GetIsLobbyEnter()
  return IsLobbyEnter
end

function isEnableNewMiniLobby()
  return false
end

function IsMiniCententShown()
  return IsUIFrameShown("MiniContent")
end

function IsGrayedCountry(country)
  local index = string.find(country, "_0")
  if index then
    country = string.sub(country, 1, index - 1)
  end
  return IsGrayed(country, ns_version.grayed_setting.grayed_country)
end

function IsGrayedLanguage(language)
  return IsGrayed(language, ns_version.grayed_setting.grayed_language)
end

function IsGrayedUin(uin)
  return IsGrayed(uin % 10, ns_version.grayed_setting.grayed_lastIndex)
end

function IsGrayed(grayedType, grayedSettings)
  if grayedSettings then
    for i = 1, #grayedSettings do
      if grayedType == grayedSettings[i] then
        return true
      end
    end
  end
  return false
end

function SelectUIVersion()
  if ns_version.grayed_setting then
    if IsGrayedCountry(get_game_country()) then
      local uin = AccountManager:getUin()
      if not uin then
        IsNorecognition = true
        setkv("UIType", "Normal")
      elseif IsGrayedUin(uin) then
        IsGrayedUI = true
        setkv("UIType", "Creata")
        GetInst("UIManager"):ParseAddedXmlLuaFileListOfNewUI()
      else
        setkv("UIType", "Normal")
      end
    elseif IsGrayedLanguage(get_game_lang()) then
      IsGrayedUI = true
      setkv("UIType", "Creata")
      GetInst("UIManager"):ParseAddedXmlLuaFileListOfNewUI()
    else
      setkv("UIType", "Normal")
    end
  else
    setkv("UIType", "Normal")
    IsNorecognition = true
  end
end

function CloseLoginScenePanel()
  GetInst("MiniUIManager"):CloseUI("MiniUIActivateAccountMain")
  GetInst("MiniUIManager"):CloseUI("MiniUIChannelMain")
  GetInst("MiniUIManager"):CloseUI("MiniUIMobileMain")
  GetInst("MiniUIManager"):CloseUI("MiniUIPwdLoginMain")
  GetInst("MiniUIManager"):CloseUI("MiniUIHomepageMain")
  GetInst("MiniUIManager"):removeAllUI()
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function FguiMainIsVisible()
  if IsShowFguiMain() then
    return GetInst("MiniUIManager"):IsShown("mainAutoGen")
  end
  return false
end

function IsShowFguiMain()
  return GetInst("mainDataMgr") and GetInst("mainDataMgr"):GetSwitch()
end

function IsShowFguiStartMain()
  return GetInst("mainDataMgr") and GetInst("mainDataMgr"):GetStartSwitch() or false
end

function ShowMiniLobby(isFirstEnter, params)
  if not LoginService:IsLoginStatus() then
    print("\233\157\158\231\153\187\229\189\149\231\138\182\230\128\129\228\184\141\230\137\147\229\188\128\233\166\150\233\161\181")
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    print("\229\156\176\229\155\190\229\134\133\228\184\141\230\137\147\229\188\128\233\166\150\233\161\181", debug.traceback())
    return
  end
  print("MNW\229\164\167\229\142\133-\230\137\147\229\188\128ShowMiniLobby isFirstEnter=", isFirstEnter, gDebugTraceback())
  if isFirstEnter then
    local luaRequireInit = GetInst("LuaRequireMgr")
    luaRequireInit:EnterLobbyRequire()
    WWW_get_building_bag_unlock_info(true)
    ReqAllMergeHttp()
    GetInst("CsvEnterManager"):CheckCsvConfig()
    MainLobbyMgr:SetLobbyMgrStatus(G_LobbyMgrStatus.Init)
    GetInst("GuideConfig"):ChooseConfig()
    GetInst("AdService"):GetAdInfo(51)
    NewBPAdvertMgr:LoadAdvertConfig()
  else
    CheckMergeHttpTimeOut()
    GetInst("ShopDataManager"):SyncSkinTasks()
  end
  if DebugMgr and DebugMgr.renderInfoVersion then
    DebugMgr:renderInfoVersion(false)
  end
  SystemTickTestLog("ShowMiniLobby begin")
  GetInst("UserTaskTriggerManager"):InitUserTask()
  pcall(gFunc_LogTimeStamp, "ShowMiniLobby Start")
  StatisticsTools:reportFirebaseAnalytic("homepage", nil)
  SetIsLocalMap(false)
  if GetInst("MainV2Config"):isUseMainV2() then
    DebugGuideLog("\230\150\176\233\166\150\233\161\181\227\128\139\227\128\139\229\164\132\231\144\134\229\188\149\229\175\188\233\133\141\231\189\174")
    SetFirstEnterMainMenuStage(false)
    GetInst("MiniUIGuideMgr"):LoadGuideConfig()
    MainLobbyMgr:ShowMiniLobby(isFirstEnter)
    ClearAllLoginUI()
    if isFirstEnter then
      local costTime = os.time()
      WWW_get_self_profile()
      print("WWW_get_self_profile costTime=", os.time() - costTime)
      g_DelayedTaskMgr:PushTask(function()
        GetInst("ShopDataManager"):InitSkinSeatInfos_Wear()
        GetInst("ShopDataManager"):UpdatePlayerUsingSeatInfo()
      end, "UpdateSkinSeatInfo", g_DelayedTaskMgr.highTaskPriority)
      local ui = GetMainV2LobbyCtrl()
      if ui then
        GetInst("GuideStatus"):InitSceneUIStatus()
        ui:doGuideDisplayUI()
      end
    end
    if RunTeamupFun then
      RunTeamupFun()
    end
  else
    if isFirstEnter then
      DebugGuideLog("\230\151\167\233\166\150\233\161\181\227\128\139\227\128\139\229\164\132\231\144\134\229\188\149\229\175\188\233\133\141\231\189\174")
      GetInst("MiniUIGuideMgr"):LoadGuideConfig()
      HeadCtrl:HeadInit()
      HeadCtrl:LoadAvatarBody()
      HeadCtrl:MiniwMainHead()
      g_DelayedTaskMgr:PushTask(function()
        GetInst("ShopDataManager"):InitSkinSeatInfos_Wear()
        GetInst("ShopDataManager"):UpdatePlayerUsingSeatInfo()
      end, "UpdateSkinSeatInfo", g_DelayedTaskMgr.highTaskPriority)
    end
    if IsFirstShow then
      IsFirstShow = false
      SetFirstEnterMainMenuStage(IsFirstShow)
      if IsGrayedUI then
        standReportEvent("10001", "tech_main_page", "", "page_active")
        ReportEventToAppsFlyerEx("10001", "tech_main_page", "", "page_active", nil, true)
        ClientFirstStartInit()
        ClientLoginInit()
        ShowMiniContent()
        getglobal("LoadLoopFrame2"):Hide()
        getglobal("LoadLoopFrame"):Hide()
        standReportEvent("10001", "CONTENT_PAGE_1", "grouping", "view", {standby3 = "newversion"})
        return
      else
        gShowLobbyStartTime = os.time()
        standReportEvent("9999", "tech_main_page", "", "page_active")
        ReportEventToAppsFlyerEx("9999", "tech_main_page", "", "page_active", nil, true)
        TechRecordUtils.RecordResp("9999", ETechRecordType.Lobby_Enter, ETechRecordCode.OK)
      end
    end
    if IsGrayedUI then
      if IsMiniContentEnter then
        ShowMiniContent()
        return
      end
      if IsOpenMiniCenter() then
        getglobal("LoadLoopFrame"):Hide()
        GetInst("UIManager"):Open("MiniCenter")
        getglobal("MiniLobbyFrame"):Hide()
        return
      end
    else
      getglobal("MiniLobbyFrame"):Show()
    end
    if isFirstEnter and QueryRoomServerIndexFromServer then
      QueryRoomServerIndexFromServer()
    end
    InitMiniLobbyEventMgr()
  end
end

function GetMainV2LobbyCtrl()
  return MainLobbyMgr:GetLobbyUI()
end

function GetMainV2MapDetailCtrl(ignoreShow)
  if not ignoreShow and not GetInst("MiniUIManager"):IsShown("NewMapDetail") then
    return nil
  end
  return GetInst("MiniUIManager"):GetCtrl("NewMapDetail")
end

function InitMiniLobbyEventMgr()
  local eventMgr = GetInst("eventMgr")
  g_DelayedTaskMgr:PushTask(function()
    activity_home_patService:ReqMsg()
    eventMgr:dispatch(EnumGameEvent.MiniLobby_OnShowPushTask)
  end, "ActivityManager:OnEnterLobby")
  SystemTickTestLog("ShowMiniLobby end")
  pcall(gFunc_LogTimeStamp, "ShowMiniLobby End")
  eventMgr:dispatch(EnumGameEvent.MiniLobby_OnShowImmediately)
  print("Hello InitMiniLobbyEventMgr")
end

function HideMiniLobby(isForce, isClear)
  print("MNW\229\164\167\229\142\133-\229\133\179\233\151\173[HideMiniLobby]isForce=", isForce, ",isClear=", isClear, gDebugTraceback())
  if isClear then
    MainLobbyMgr:SetLobbyMgrStatus(G_LobbyMgrStatus.Clear)
  else
    MainLobbyMgr:SetLobbyMgrStatus(isForce and G_LobbyMgrStatus.CloseUI or G_LobbyMgrStatus.HideUI)
  end
  if IsGrayedUI then
    if getglobal("MiniContent"):IsShown() then
      HideMiniContent()
    end
    if IsOpenMiniCenter() then
      GetInst("UIManager"):Close("MiniCenter")
    end
  end
  if GetInst("UIManager"):GetCtrl("MiniLobbyEx", "uiCtrlOpenList") then
    GetInst("UIManager"):Close("MiniLobbyEx")
  end
  if IsUIFrameShown("MiniLobbyFrame") then
    getglobal("MiniLobbyFrame"):Hide()
  end
end

function RefreshMapLobbyAbResult()
  local function callback()
    local mapLobby = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
    
    if mapLobby then
      mapLobby:ResetAbResult()
    end
  end
  
  callback()
end

function IsMiniLobbyShown()
  if GetInst("MainV2Config"):isUseMainV2() then
    local miniUIManager = GetInst("MiniUIManager")
    return miniUIManager:IsShown("MainV2LobbyCtrl")
  end
  if IsGrayedUI and IsOpenMiniCenter and IsOpenMiniCenter() then
    return IsUIFrameShown("MiniCenter")
  end
  if isEnableNewMiniLobby and isEnableNewMiniLobby() then
    return IsUIFrameShown("MiniLobbyEx")
  else
    return IsUIFrameShown("MiniLobbyFrame")
  end
end

function ShowMiniContent()
  if IsSearchFrameEnter then
    IsSearchFrameEnter = false
    GetInst("UIManager"):Open("MiniWorksFrameSearch", {islobby = true})
    return
  end
  IsMiniContentEnter = false
  if GetInst("UIManager"):GetCtrl("MiniContent", "uiCtrlOpenList") then
    GetInst("UIManager"):GetCtrl("MiniContent"):Refresh()
  else
    GetInst("UIManager"):Open("MiniContent")
  end
end

function HideMiniContent()
  if GetInst("UIManager"):GetCtrl("MiniContent", "uiCtrlOpenList") then
    IsMiniContentEnter = true
    GetInst("UIManager"):Close("MiniContent")
  end
end

function ShowMiniLobbyGameMode(sTitle, bShow)
  if isEnableNewMiniLobby() then
    local miniLobbyFrame = getglobal("MiniLobbyEx")
    if miniLobbyFrame ~= nil and miniLobbyFrame:IsShown() then
      local gameModeUI = getglobal("MiniLobbyExGameMode")
      local gameModeText = getglobal("MiniLobbyExGameModeText")
      gameModeText:SetText(sTitle)
      gameModeText:SetTextColor(177, 254, 255)
      if bShow then
        gameModeUI:Show()
      else
        gameModeUI:Hide()
      end
    end
  else
    local miniLobbyFrame = getglobal("MiniLobbyFrame")
    if miniLobbyFrame ~= nil then
      local gameModeUI = getglobal("MiniLobbyFrameNewGameMode")
      local gameModeText = getglobal("MiniLobbyFrameNewGameModeText")
      local oldGameModeUI = getglobal("MiniLobbyFrameGameMode")
      local olgGameModeText = getglobal("MiniLobbyFrameGameModeText")
      if ns_version.opennewauth == 1 then
        gameModeText:SetText(sTitle)
        if bShow then
          gameModeUI:Show()
        else
          gameModeUI:Hide()
          GetInst("UIManager"):Close("CutDownTimer")
        end
        oldGameModeUI:Hide()
      else
        olgGameModeText:SetText(sTitle)
        olgGameModeText:SetTextColor(177, 254, 255)
        if bShow then
          oldGameModeUI:Show()
        else
          oldGameModeUI:Hide()
          GetInst("UIManager"):Close("CutDownTimer")
        end
        gameModeUI:Hide()
      end
    end
  end
end

function SetMiniLobbyGameModeTick(tickStr)
  if isEnableNewMiniLobby() then
    local miniLobbyEx = getglobal("MiniLobbyEx")
    if miniLobbyEx ~= nil and miniLobbyEx:IsShown() then
      local time = getglobal("MiniLobbyExGameModeTime")
      time:SetText(tickStr)
    end
  else
    local miniLobbyFrame = getglobal("MiniLobbyFrame")
    if miniLobbyFrame ~= nil and miniLobbyFrame:IsShown() then
      if ns_version.opennewauth == 1 then
        local time = getglobal("MiniLobbyFrameNewGameModeTime")
        time:SetText(tickStr)
      else
        local time = getglobal("MiniLobbyFrameGameModeTime")
        time:SetText(tickStr)
      end
    end
  end
end

function GetMiniLobbyNoticeTextFrame()
  if isEnableNewMiniLobby() then
    return getglobal("MiniLobbyExNoticeFrameNoticeText")
  else
    return getglobal("MiniLobbyFrameBottomNoticeText")
  end
end

function ActiveMiniLobbyRotateNotice()
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):ActiveMiniLobbyRotateNotice()
    end
  else
    activeMiniLobbyRotateNitice()
  end
end

function ShowMiniLobbyQQVipBtn()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQVipBtn"):Show()
  else
    getglobal("MiniLobbyFrameTopQQVipBtn"):Show()
  end
end

function HideMiniLobbyQQVipBtn()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQVipBtn"):Hide()
  else
    getglobal("MiniLobbyFrameTopQQVipBtn"):Hide()
  end
end

function ShowMiniLobbyQQVipBtnRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQVipBtnRedTag"):Show()
  else
    getglobal("MiniLobbyFrameTopQQVipBtnRedTag"):Show()
  end
end

function HideMiniLobbyQQVipBtnRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQVipBtnRedTag"):Hide()
  else
    getglobal("MiniLobbyFrameTopQQVipBtnRedTag"):Hide()
  end
end

function ShowMiniLobbyQQBuLuoBtn()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQBuLuoBtn"):Show()
  else
    getglobal("MiniLobbyFrameTopQQBuLuoBtn"):Show()
  end
end

function HideMiniLobbyQQBuLuoBtn()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQBuLuoBtn"):Hide()
  else
    getglobal("MiniLobbyFrameTopQQBuLuoBtn"):Hide()
  end
end

function ShowMiniLobbyCommunityBtn()
  if isEnableNewMiniLobby() then
    GetInst("UIManager"):GetCtrl("MiniLobbyEx"):CheckTopCommunityShow(true)
  else
    getglobal("MiniLobbyFrameBottomCommunity"):Show()
    getglobal("MiniLobbyFrameBottomCommunity"):SetPoint("right", "MiniLobbyFrameBottomShop", "left", 0, 0)
  end
end

function CloseMiniLobbyGuide()
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):GuideContentCloseBtn_OnClick()
    end
  elseif MiniLobbyFrameGuideContentCloseBtn_OnClick then
    MiniLobbyFrameGuideContentCloseBtn_OnClick()
  end
end

function ShowMiniLobbyActivityRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExRightActivityRedTag"):Show()
  else
    getglobal("MiniLobbyFrameTopActivityRedTag"):Show()
  end
end

function HideMiniLobbyActivityRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExRightActivityRedTag"):Hide()
  else
    getglobal("MiniLobbyFrameTopActivityRedTag"):Hide()
  end
end

function ShowMiniLobbyChannelRewardRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopChannelRewardBtnRedTag"):Show()
  else
    getglobal("MiniLobbyFrameTopChannelRewardBtnRedTag"):Show()
  end
end

function HideMiniLobbyChannelRewardRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopChannelRewardBtnRedTag"):Hide()
  else
    getglobal("MiniLobbyFrameTopChannelRewardBtnRedTag"):Hide()
  end
end

function ShowMiniLobbyRoomBoxSignRedTag()
  if isEnableNewMiniLobby() or IsShowFguiMain() then
  else
    getglobal("MiniLobbyFrameTopActivityRoomBoxSignBtnRedTag"):Show()
  end
end

function HideMiniLobbyRoomBoxSignRedTag()
  if isEnableNewMiniLobby() or IsShowFguiMain() then
  else
    getglobal("MiniLobbyFrameTopActivityRoomBoxSignBtnRedTag"):Hide()
  end
end

function ShowMiniLobbyRoomBoxTreasuryRedTag()
  if isEnableNewMiniLobby() or IsShowFguiMain() then
  else
    getglobal("MiniLobbyFrameTopActivityRoomBoxTreasuryBtnRedTag"):Show()
  end
end

function HideMiniLobbyRoomBoxTreasuryRedTag()
  if isEnableNewMiniLobby() or IsShowFguiMain() then
  else
    getglobal("MiniLobbyFrameTopActivityRoomBoxTreasuryBtnRedTag"):Hide()
  end
end

function ShowMiniLobbyRoomBoxWelfareRedTag()
  if isEnableNewMiniLobby() then
  else
    getglobal("MiniLobbyFrameTopActivityRoomBoxWelfareBtnRedTag"):Show()
  end
end

function HideMiniLobbyRoomBoxWelfareRedTag()
  if isEnableNewMiniLobby() then
  else
    getglobal("MiniLobbyFrameTopActivityRoomBoxWelfareBtnRedTag"):Hide()
  end
end

function ShowMiniLobbyBuddyRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopBuddyRedTag"):Show()
  else
    getglobal("MiniLobbyFrameBottomBuddyRedTag"):Show()
  end
  GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eAnyRedPoint, true)
end

function HideMiniLobbyBuddyRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopBuddyRedTag"):Hide()
  else
    getglobal("MiniLobbyFrameBottomBuddyRedTag"):Hide()
  end
  GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eAnyRedPoint, false)
end

function CheckMiniLobbyCommunityShow()
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):CheckTopCommunityShow()
    end
  else
    CheckBottomCommunityShow()
  end
end

function CheckMiniLobbySubscribeUpShow()
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):TopSubscribeUpShow()
    end
  else
    MiniLobbyFrameBottomSubscribeUpShow()
  end
end

function ShowMiniLobbyStandAloneMode(status)
  if isEnableNewMiniLobby() then
    local LobbyNetworkText = getglobal("MiniLobbyExBottomNetworkText")
    local LobbyNetworkBkg = getglobal("MiniLobbyExBottomNetworkBkg")
    local LobbyNetwork = getglobal("MiniLobbyExBottomNetwork")
    if status == true then
      LobbyNetworkText:Show()
      LobbyNetworkBkg:Hide()
      LobbyNetwork:Hide()
    else
      LobbyNetworkText:Hide()
      LobbyNetworkBkg:Show()
      LobbyNetwork:Show()
    end
  else
    local LobbyNetworkText = getglobal("MiniLobbyFrameBottomNetworkText")
    local LobbyNetworkBkg = getglobal("MiniLobbyFrameBottomNetworkBkg")
    if status == true then
      LobbyNetworkText:Show()
      LobbyNetworkBkg:Hide()
    else
      LobbyNetworkText:Hide()
      LobbyNetworkBkg:Show()
    end
  end
end

function SetMiniLobbyMiniCoinNum(num)
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopMiniCoinNum"):SetText(num)
  else
    getglobal("MiniLobbyFrameTopMiniCoinNum"):SetText(num)
  end
end

function SetMiniLobbyMiniBeanNum(num)
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopMiniBeanNum"):SetText(num)
  else
    getglobal("MiniLobbyFrameTopMiniBeanNum"):SetText(num)
  end
end

function UpdateMiniLobbyBottomBtnState()
  if isEnableNewMiniLobby() then
    GetInst("UIManager"):GetCtrl("MiniLobbyEx"):UpdateMiniLobbyExTopBtnState()
  else
    UpdateBottomBtnState()
  end
end

function ShowMiniLobbyRoomBoxBtn()
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):CheckComeBackShow()
    end
  else
    getglobal("MiniLobbyFrameTopActivityRoomBox"):Show()
  end
end

function GetMiniLobbyRoleInfoNameRichTextFrame()
  if isEnableNewMiniLobby() then
    return getglobal("MiniLobbyExTopRoleInfoName")
  else
    return getglobal("MiniLobbyFrameTopRoleInfoName")
  end
end

function GetMiniLobbyRoleInfoIconFrame()
  if GetInst("MainV2Config"):isUseMainV2() and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) then
    local ctrl = GetMainV2MapDetailCtrl()
    if ctrl then
      return ctrl:getHeadIcon()
    end
  end
  if IsShowFguiMain() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main")
    if ctrl then
      return ctrl:GetHeadIcon()
    end
  end
  if isEnableNewMiniLobby() then
    return getglobal("MiniLobbyExTopRoleInfoHeadIcon")
  else
    return getglobal("MiniLobbyFrameTopRoleInfoHeadIcon")
  end
end

function GetFguiMainHeadBoard()
  if IsShowFguiMain() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main")
    if ctrl then
      return ctrl:GetHeadBoard()
    end
  end
end

function SetMiniLobbyRoleInfoIcon(texturePath)
  if GetInst("MainV2Config"):isUseMainV2() then
    DebugV2LobbyLog("[SetMiniLobbyRoleInfoIcon]\232\174\190\231\189\174\229\164\180\229\131\143 texturePath=", texturePath)
    return
  end
  if isEnableNewMiniLobby() then
    return getglobal("MiniLobbyExTopRoleInfoHeadIcon"):SetTexture(texturePath)
  else
    return getglobal("MiniLobbyFrameTopRoleInfoHeadIcon"):SetTexture(texturePath)
  end
end

function GetMiniLobbyRoleInfoIconFrameName()
  if GetInst("MainV2Config"):isUseMainV2() then
    DebugV2LobbyLog("[SetMiniLobbyRoleInfoIcon]\232\142\183\229\143\150\231\142\169\229\174\182\229\164\180\229\131\143icon\230\161\134\229\144\141\229\173\151")
    return
  end
  if isEnableNewMiniLobby() then
    return "MiniLobbyExTopRoleInfoHeadIcon"
  else
    return "MiniLobbyFrameTopRoleInfoHeadIcon"
  end
end

function GetMiniLobbyRoleInfoHeadFrameName()
  if isEnableNewMiniLobby() then
    return "MiniLobbyExTopRoleInfoHead"
  else
    return "MiniLobbyFrameTopRoleInfoHead"
  end
end

function GetMiniLobbyRoleInfoIconNormalFrameName()
  if isEnableNewMiniLobby() then
    return "MiniLobbyExTopRoleInfoHeadNormal"
  else
    return "MiniLobbyFrameTopRoleInfoHeadNormal"
  end
end

function GetMiniLobbyRoleInfoIconPushedBGFrameName()
  if isEnableNewMiniLobby() then
    return "MiniLobbyExTopRoleInfoHeadPushedBG"
  else
    return "MiniLobbyFrameTopRoleInfoHeadPushedBG"
  end
end

function ShowMiniLobbyQQBlueVipBtn()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQBlueVipBtn"):Show()
  else
    getglobal("MiniLobbyFrameTopQQBlueVipBtn"):Show()
  end
end

function HideMiniLobbyQQBlueVipBtn()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQBlueVipBtn"):Hide()
  else
    getglobal("MiniLobbyFrameTopQQBlueVipBtn"):Hide()
  end
end

function SetMiniLobbyQQBlueVipBtnBg(normal, pushedbg)
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopQQBlueVipBtnNormal"):SetTexUV(normal)
    getglobal("MiniLobbyExTopQQBlueVipBtnPushedBG"):SetTexUV(pushedbg)
  else
    getglobal("MiniLobbyFrameTopQQBlueVipBtnNormal"):SetTexUV(normal)
    getglobal("MiniLobbyFrameTopQQBlueVipBtnPushedBG"):SetTexUV(pushedbg)
  end
end

function SetMiniLobbyMailRedTagNumber(notread_mails)
  local notreadMailStr = ""
end

function ShowMiniLobbyMailRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopMailRedTag"):Show()
  else
    getglobal("MiniLobbyFrameTopMailRedTag"):Show()
  end
end

function HideMiniLobbyMailRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopMailRedTag"):Hide()
  else
    getglobal("MiniLobbyFrameTopMailRedTag"):Hide()
  end
end

function ShowMiniLobbyHeadPostingRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopRoleInfoHeadPostingRedTag"):Show()
  else
    getglobal("MiniLobbyFrameTopRoleInfoHeadPostingRedTag"):Show()
  end
end

function HideMiniLobbyHeadPostingRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopRoleInfoHeadPostingRedTag"):Hide()
  else
    getglobal("MiniLobbyFrameTopRoleInfoHeadPostingRedTag"):Hide()
  end
end

function ResetMiniLobbyRoleInfoIcon()
  if GetInst("MainV2Config"):isUseMainV2() then
    return
  end
  if isEnableNewMiniLobby() then
    HeadCtrl:CurrentHeadIcon("MiniLobbyExTopRoleInfoHeadIcon")
    HeadFrameCtrl:CurrentHeadFrame("MiniLobbyExTopRoleInfoHeadNormal")
    HeadFrameCtrl:CurrentHeadFrame("MiniLobbyExTopRoleInfoHeadPushedBG")
  else
    HeadCtrl:CurrentHeadIcon("MiniLobbyFrameTopRoleInfoHeadIcon")
    HeadFrameCtrl:CurrentHeadFrame("MiniLobbyFrameTopRoleInfoHeadNormal")
    HeadFrameCtrl:CurrentHeadFrame("MiniLobbyFrameTopRoleInfoHeadPushedBG")
  end
end

function RefreshMiniLobbyProfileArchiveRedTag(isShow)
  local ui
  if isEnableNewMiniLobby() then
    ui = getglobal("MiniLobbyExTopRoleInfoHeadAchieveRedTag")
  else
    ui = getglobal("MiniLobbyFrameTopRoleInfoHeadAchieveRedTag")
  end
  if ui then
    if isShow then
      ui:Show()
    else
      ui:Hide()
    end
  end
end

function RefreshFguiMainHeadReadTag(isShow)
  if IsShowFguiMain() then
    local node = GetInst("MiniUIManager"):GetUI("mainAutoGen")
    if node and node.ctrl then
      local redTag = node.ctrl.view.root:getChildByPath("personal_avatar_name_id.tips_reddot")
      if redTag then
        redTag:setVisible(isShow)
      end
    end
  end
end

function RefreshFguiMainBattlePassReadTag(isShow)
  if IsShowFguiMain() then
    local node = GetInst("MiniUIManager"):GetUI("mainAutoGen")
    if node and node.ctrl then
      local redTag = node.ctrl.view.root:getChildByPath("btn_battlepass.tips_reddot")
      if redTag then
        redTag:setVisible(isShow)
      end
    end
  end
end

function UpdateMinilobbyMiniCoin()
  if isEnableNewMiniLobby() then
    local ctrl = GetInst("UIManager"):GetCtrl("MiniLobbyEx")
    if ctrl then
      ctrl:UpdateMiniBeanOrCoin("MiniLobbyExTopMiniCoin")
    end
  else
    NewUpdateMiniBeanOrCoin("MiniLobbyFrameTopMiniCoin")
  end
end

function UpdateMinilobbyMiniBean()
  if isEnableNewMiniLobby() then
    local ctrl = GetInst("UIManager"):GetCtrl("MiniLobbyEx")
    if ctrl then
      ctrl:UpdateMiniBeanOrCoin("MiniLobbyExTopMiniBean")
    end
  else
    NewUpdateMiniBeanOrCoin("MiniLobbyFrameTopMiniBean")
  end
end

function HideMiniLobbySkinUpdateTip()
  if isEnableNewMiniLobby() then
  else
    getglobal("MiniLobbyFrameBottomSkinUpdateTip"):Hide()
  end
end

function LayoutMiniLobby7k7kTips()
  if isEnableNewMiniLobby() then
  else
    getglobal("Vip7k7kBtnTipsPC"):SetPoint("topright", "MiniLobbyFrameTop7k7kBlueVipBtn", "center", 0, 0)
  end
end

function GetMiniLobby7k7kBlueBipBtnRedTag()
  if isEnableNewMiniLobby() then
    return getglobal("MiniLobbyExTop7k7kBlueVipBtnRedTag")
  else
    return getglobal("MiniLobbyFrameTop7k7kBlueVipBtnRedTag")
  end
end

function LayoutMiniLobbyQQTips()
  if isEnableNewMiniLobby() then
  else
    getglobal("VipQQHelpTipsMobileCont"):SetPoint("topright", "MiniLobbyFrameTopQQBlueVipBtn", "center", 0, 0)
  end
end

function HideMiniLobbyRoomBoxRealNameBtn()
  if isEnableNewMiniLobby() then
  else
    getglobal("MiniLobbyFrameTopActivityRoomBoxRealNameBtn"):Hide()
  end
end

function HideMiniLobbyGiftRedTag()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExTopGiftRedTag"):Hide()
  else
    getglobal("MiniLobbyFrameTopGiftRedTag"):Hide()
  end
end

function UpdateResetPasswordRedTag()
  local tsSetBtn = getglobal("MiniLobbyFrameTopSettingRedTag")
  if isEnableNewMiniLobby() then
    tsSetBtn = getglobal("MiniLobbyExTopSettingRedTag")
  else
    tsSetBtn = getglobal("MiniLobbyFrameTopSettingRedTag")
  end
  local aSetBtn = getglobal("SetMenuFrameAccountSetBtnRedTag")
  if not getkv("reset_password_red") and not if_close_red_point_tips(1) then
    tsSetBtn:Show()
    aSetBtn:Show()
  else
    tsSetBtn:Hide()
    aSetBtn:Hide()
  end
end

function GetLobbyRoleView()
  if isEnableNewMiniLobby() then
    getglobal("MiniLobbyExRoleView")
  else
    getglobal("LobbyFrameRoleView")
  end
end

function JumpToBeanConvertFrame()
  if IsStandAloneMode() then
    return
  end
  if getglobal("BeanConvertFrame"):IsShown() then
    getglobal("BeanConvertFrame"):Hide()
  else
    getglobal("BeanConvertFrame"):Show()
  end
end

function JumpToMiniCoinRechargeFrame()
  if IsStandAloneMode() then
    return
  end
  HideMiniLobby()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge, 1)
  ShopJumpTabView(shoptabDta.recharge)
  if if_check_bind_email_recharge() and AccountManager.hasBindedEmail then
    local result = AccountManager:hasBindedEmail()
    if result == 0 then
      print("luoshun BindingPhoneEmailFrame hasBindedEmail: ", result)
      GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {ShowType = "bind"})
    elseif result == -1 then
      print("BindingPhoneEmailFrame hasBindedEmail: ", result)
    elseif result == 1 then
      print("BindingPhoneEmailFrame hasBindedEmail: ", result)
    end
  end
end

function JumpToSettingFrame()
  getglobal("SetMenuFrame"):Show()
end

function JumpToMailFrame()
  if IsStandAloneMode() then
    return
  end
  if MiniUI_MessageCneter then
    MiniUI_MessageCneter.ShowUI()
  end
end

function JumpToActivityFrame(tabIdx, defaultIdx)
  GetInst("ShopDataManager"):SyncSkinTasks()
  DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\1681", gDebugTraceback())
  if IsStandAloneMode() then
    return
  end
  threadpool:work(function()
    ad_data_new.getAdInfoBySence(ad_data_new.allSenceIdList.activity)
    if AccountManager and type(AccountManager.service) == "table" and not AddListener_AdpointUpdate_Event then
      AddListener_AdpointUpdate_Event = true
      MiniLog("listen to adpoint.update")
      AccountManager.service:listento("adpoint.update", UpdateMiniPointWithTip)
    end
  end)
  local noticeFrame = getglobal("SiftFrame")
  if noticeFrame:IsShown() and not tabIdx then
    DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\1682")
  else
    DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\1683")
    if ActivityMainCtrl.def then
      DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\1684")
      tabIdx = tabIdx or marketActivityMgr:GetDefaultShowInfo()
      if tabIdx then
        DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\1685")
        ActivityMainCtrl:Active(tabIdx, false, defaultIdx)
        if ActivityMainCtrl.view then
          DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\1686")
          ActivityMainCtrl.view:UpdateTab(tabIdx, defaultIdx)
        end
        DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\1687")
      end
    end
    DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\16890")
  end
  local apiId = GetClientInfo():getApiId()
  if (apiId == 13 or apiId == 36 or apiId == 12) and SdkManager:isSdkToStartGame() or apiId == 21 and openYybUrlToGetgift then
    WWW_ma_start_game_out(apiId)
  end
  DebugV2LobbyLog("\232\183\179\232\189\172\229\136\176\230\180\187\229\138\168100")
end

function JumpToGiftFrame()
  if IsStandAloneMode() then
    return
  end
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.preferential2, 1)
end

function JumpToGuanBanFuliFrame()
  if IsStandAloneMode() then
    return
  end
  GetInst("UIManager"):Open("OfficialRewardCenter")
  standReportEvent("8", "PRIVILEGE_TOP", "-", "view")
end

function JumpToShouQLink()
  local shouq_config = ns_version.qqvip
  if shouq_config and shouq_config.open == 1 then
    local url = shouq_config.action_url
    open_http_link(url)
  end
end

function JumpToQQVIPFrame()
  if not AccountManager:getNoviceGuideState("qqvip") then
    AccountManager:setNoviceGuideState("qqvip", true)
  end
  if next(vip.QQUserInfo) == nil then
    ShowLoadLoopFrame3(true, "file:minilobbyinterface -- func:JumpToQQVIPFrame")
    WaitQQUserInfo = true
    WaitQQLoginResult = 0
    WaitQQVipRewardState = true
    local index = 0
    if not SdkManager:checkQQLogin() then
      for i = 1, 10 do
        index = i
        if WaitQQLoginResult > 0 then
          if WaitQQLoginResult == 1 then
            Log("kekeke QQLogin is fail")
            ShowGameTips(GetS(1166), 3)
            ShowVipQQFrame()
            ShowLoadLoopFrame3(false)
            return
          else
            break
          end
        end
        threadpool:wait(0.5)
      end
    end
    Log("kekeke QQLogin success:" .. index)
    index = 0
    for i = 1, 10 do
      index = i
      if not WaitQQUserInfo then
        break
      end
      threadpool:wait(0.5)
    end
    Log("kekeke QQUesrinfo success:" .. index)
    if next(vip.QQUserInfo) == nil then
      ShowGameTips(GetS(1166), 3)
      Log("kekeke QQUesrinfo is nil")
    else
      Log("kekeke Vip is_qq_vip:" .. vip.QQUserInfo.is_qq_vip)
      Log("kekeke Vip is_qq_year_vip:" .. vip.QQUserInfo.is_qq_year_vip)
      Log("kekeke Vip is_svip:" .. vip.QQUserInfo.is_svip)
      index = 0
      if vip.isQQVip then
        for i = 1, 3 do
          index = i
          if not WaitQQVipRewardState then
            break
          end
          threadpool:wait(1)
        end
      end
    end
    ShowVipQQFrame()
    ShowLoadLoopFrame3(false)
  else
    ShowVipQQFrame()
  end
end

function JumpTo4399LoginFrame()
  if AccountManager:isBindTPAccount() or IsTPLogin() then
    getglobal("Login4399Frame"):Show()
  else
    TP4399LoginType = 1
    SdkManager:sdkLogin()
  end
end

function JumpToYYBForumLink()
  local apiId = GetClientInfo():GetAppId()
  local forum_jump = ns_version.forum_jump
  if forum_jump and check_apiid_ver_conditions(forum_jump) and forum_jump[apiId] then
    local url = forum_jump[apiId]
    http_openBrowserUrl(url, 1)
  else
    SdkManager:sdkForum()
  end
end

function JumpToQQBuLuo()
  if SdkManager:openQQBuLuo() then
    WWW_ma_qq_member_action("nil", "qq_member_buluo", 1, ns_ma.func.download_callback_empty)
  end
end

function JumpToChannelReward()
  do
    local apiId = GetClientInfo():GetAppId()
    if (apiId == 13 or apiId == 36 or apiId == 12) and SdkManager:isSdkToStartGame() or apiId == 21 and openYybUrlToGetgift then
      WWW_ma_start_game_out(apiId)
    end
  end
  getglobal("ChannelRewardFrame"):Show()
end

function JumpToLocalMap(param)
  checkS2tAuth()
  if CreateMapGuideStep == 1 then
    CreateMapGuideStep = 2
  end
  local guideStep = GetGuideStep()
  if guideStep == 7 then
    SetGuideStep(nil)
  end
  HideMiniLobby()
  ShowLobby(param)
  if IsFirstEnterNoviceGuide then
    statisticsGameEventNew(963, GetClientInfo():getDeviceID(), 3, 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    setkv("alreadyUp963", true, "statisticsDataFile")
    IsFirstEnterNoviceGuide = false
  end
end

function JumpToMineOfLocalMap()
  JumpToLocalMap()
  local lobbyMapArchiveListCtr = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList")
  if lobbyMapArchiveListCtr then
    lobbyMapArchiveListCtr:MyMapList_Btn(true)
  end
end

function JumpToMultiplayer()
  if IsStandAloneMode() then
    str = GetS(25832)
    ShowGameTips(str)
    return
  end
  checkS2tAuth()
  RequestLoginRoomServer()
  setShowRoomStartTime(os.time())
  setShowRoomReqMapTime(os.time())
  HideMiniLobby()
end

function JumpToMultiplayerWithoutLoading()
  if IsUIFrameShown("LoadingFrame") then
    gb_HideLoadingFrame()
  end
  JumpToMultiplayer()
end

function JumpToMiniWorks()
  if IsStandAloneMode() then
    return
  end
  if HasUIFrame("RoomFrameTimer") then
    getglobal("RoomFrameTimer"):Hide()
  end
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
    if not GetInst("MiniUIManager"):GetCtrl("NewMiniWorks") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/c_hpm_common"
      })
      GetInst("MiniUIManager"):OpenUI("NewMiniWorksFrame", "miniui/miniworld/newMiniWorks", "NewMiniworksAutoGen", {})
    end
  else
    HideMiniLobby()
    if not getglobal("MiniWorksFrame"):IsShown() then
      getglobal("MiniWorksFrame"):Show()
      if WorksArchiveMsgCheck.isdetail then
        GetInst("UIManager"):Open("MiniWorksCommendDetail", {
          commendtype = WorksArchiveMsgCheck.CommendType
        })
        ShowMiniWorksMainDetail(true)
        WorksArchiveMsgCheck.isdetail = false
      elseif HasUIFrame("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetail"):IsShown() then
        ShowMiniWorksMainDetail(true)
      end
    end
    if GetClientInfo():getNetworkState() ~= 0 and ns_data and ns_data.server_map_homepage and ns_data.server_map_homepage.popups then
      GetInst("UIManager"):Open("MiniWorksPopups")
    end
  end
end

function JumpToCreationCenter()
  if IsStandAloneMode() then
    return
  end
  if HasUIFrame("RoomFrameTimer") then
    getglobal("RoomFrameTimer"):Hide()
  end
  
  local function openOldMiniworks()
    HideMiniLobby()
    if not getglobal("MiniWorksFrame"):IsShown() then
      getglobal("MiniWorksFrame"):Show()
      if WorksArchiveMsgCheck.isdetail then
        GetInst("UIManager"):Open("MiniWorksCommendDetail", {
          commendtype = WorksArchiveMsgCheck.CommendType
        })
        ShowMiniWorksMainDetail(true)
        WorksArchiveMsgCheck.isdetail = false
      elseif HasUIFrame("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetail"):IsShown() then
        ShowMiniWorksMainDetail(true)
      end
    end
  end
  
  if IsUserOuterChecker(AccountManager:getUin()) then
    openOldMiniworks()
  else
    GetInst("CreationCenterDataMgr"):ReqCreatorCenterCfg(function(isOpenNewCC)
      if isOpenNewCC then
        GetInst("CreationCenterInterface"):OpenUI()
      else
        openOldMiniworks()
      end
    end)
  end
end

function JumpToHomeChest(uin)
  if IsStandAloneMode() then
    return false
  end
  if HasUIFrame("RoomFrameTimer") then
    getglobal("RoomFrameTimer"):Hide()
  end
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return false
  end
  if GetChannelConfig():getVersionParamInt("HomeChest", 1) ~= 1 then
    ShowGameTips(GetS(780), 3)
    return false
  end
  if GetFcmRate() == 0 then
    ShowAntiAddictionMsg(GetS(3693))
    return false
  end
  if GetClientInfo():GetAppId() == 54 then
    ShowGameTips("\232\175\183\229\137\141\229\190\128OPPO\230\184\184\230\136\143\228\184\173\229\191\131\228\184\139\232\189\189", 3)
    MessageBox(5, "\232\175\183\229\137\141\229\190\128OPPO\230\184\184\230\136\143\228\184\173\229\191\131\228\184\139\232\189\189", JumpToOppoGameCenter)
    return false
  end
  HomeChestFrameOpenTimeOut()
  threadpool:work(function()
    HomeChestMgr:requestChestTreeReq(uin or AccountManager:getUin())
  end)
  ShowLoadLoopFrame(true, "file:minilobbyinterface -- func:JumpToHomeChest")
  return true
end

function JumpToShop(notHandleRedTag, type)
  if IsStandAloneMode() then
    return
  end
  local groupSkinData = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  if not groupSkinData or not next(groupSkinData) then
    ShowGameTips(GetS(9262))
    return
  end
  if IsOverseasVer() then
    threadpool:work(SaveRegionCurrencyRate)
  end
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  HideMiniLobby()
  IsResetTempSeta = true
  ShopJumpTabView(nil, type or 1)
  JsBridge:PopFunction()
  if not notHandleRedTag and GetInst("ShopConfig"):CommonCheckRedPointCanShow(true) then
    GetInst("ShopConfig"):CommonSaveRedPointTime(true, 0, os.time())
    if isEnableNewMiniLobby() then
      getglobal("MiniLobbyExRightShopRedTag"):Hide()
    else
      getglobal("MiniLobbyFrameBottomShopRedTag"):Hide()
    end
  end
end

function CheckMobileH5CacheOnFree()
  if GetClientInfo():isAndroid() then
    InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("OnFreeTimeCallback"):setSignature("()V"):build():invokeStatic()
  elseif GetClientInfo():isApple() then
    luaoc.callStaticMethod("AppCenterManager", "OnFreeTimeCallback")
  end
end

function JumpToBattlePass(isClick, param)
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    ShowGameTipsWithoutFilter(GetS(55788))
    GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
      pageName = "StrongPopup"
    })
    return
  end
  if not getglobal("NewBattlePass"):IsShown() and NewBattlePass_IsCanOpenBP(isClick) then
    GetInst("UIManager"):Open("NewBattlePass")
    GetInst("UIManager"):GetCtrl("NewBattlePass"):OnDefaultTab()
    if param and param.from == "mobpush_battlepass_interface" then
      standReportEvent("9923", "BACKFLOW", "Battlepass", "view", {standby1 = 1, standby2 = 0})
    end
  else
    GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
      pageName = "StrongPopup"
    })
  end
end

function JumpToAR()
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  if ARControl and ARControl.SetARInletTag and IsMiniLobbyShown() then
    ARControl:SetARInletTag(1)
    ARControl:SetSeatType(2)
    HideMiniLobby()
  end
  InitAvatarStoreFrameUI(2)
end

function JumpToChat()
  GetInst("UIManager"):Open("Chat")
end

function JumpToWeChat()
  local ret = false
  if ns_version.subscribe and ns_version.subscribe.option1 then
    local option = ns_version.subscribe.option1
    local apiId = GetClientInfo():GetAppId()
    if option then
      local action = option.action
      local url = option.action_url
      if action and action == 0 and url then
        g_openBrowserUrlAuth(url)
        ret = true
      elseif action then
        if GetClientInfo().openMiniProgramWithType then
          ret = GetClientInfo():openMiniProgramWithType(action)
          if ret == false then
            ShowGameTipsWithoutFilter("\229\190\174\228\191\161\229\156\136\229\173\144\229\144\141\231\167\176\229\164\141\229\136\182\230\136\144\229\138\159\239\188\140\232\175\183\230\137\147\229\188\128\229\190\174\228\191\161\230\144\156\231\180\162\229\133\179\230\179\168")
            GetClientInfo():clickCopy("\232\191\183\228\189\160\228\184\150\231\149\140")
          end
        end
      elseif action and action == 1 and GetClientInfo().openMiniProgram then
        ret = GetClientInfo():openMiniProgram()
        if ret == false then
          ShowGameTipsWithoutFilter("\229\190\174\228\191\161\229\156\136\229\173\144\229\144\141\231\167\176\229\164\141\229\136\182\230\136\144\229\138\159\239\188\140\232\175\183\230\137\147\229\188\128\229\190\174\228\191\161\230\144\156\231\180\162\229\133\179\230\179\168")
          GetClientInfo():clickCopy("\232\191\183\228\189\160\228\184\150\231\149\140")
        end
      end
    end
  end
  return ret
end

function JumpToWeibo()
  local ret = false
  if ns_version.subscribe and ns_version.subscribe.option2 then
    local option = ns_version.subscribe.option2
    local apiId = GetClientInfo():GetAppId()
    if option then
      local action = option.action
      local url = option.action_url
      if action and action == 0 and url then
        g_openBrowserUrlAuth(url)
        return true
      elseif action then
        if GetClientInfo().openMiniProgramWithType then
          ret = GetClientInfo():openMiniProgramWithType(action)
          if ret == false then
            ShowGameTipsWithoutFilter("\229\190\174\228\191\161\229\156\136\229\173\144\229\144\141\231\167\176\229\164\141\229\136\182\230\136\144\229\138\159\239\188\140\232\175\183\230\137\147\229\188\128\229\190\174\228\191\161\230\144\156\231\180\162\229\133\179\230\179\168")
            GetClientInfo():clickCopy("\232\191\183\228\189\160\228\184\150\231\149\140")
          end
        end
      elseif action and action == 1 and GetClientInfo().openMiniProgram then
        ret = GetClientInfo():openMiniProgram()
        if ret == false then
          ShowGameTipsWithoutFilter("\229\190\174\228\191\161\229\156\136\229\173\144\229\144\141\231\167\176\229\164\141\229\136\182\230\136\144\229\138\159\239\188\140\232\175\183\230\137\147\229\188\128\229\190\174\228\191\161\230\144\156\231\180\162\229\133\179\230\179\168")
          GetClientInfo():clickCopy("\232\191\183\228\189\160\228\184\150\231\149\140")
        end
      end
    end
  end
  return ret
end

function JumpToSubscribe()
  standReportEvent("17", "SUBSCRIBE_TOP", "-", "view")
  getglobal("SubscribeFrame"):Show()
  getglobal("SubscribeFrameTitleFrameTitle"):SetText(GetS(110102))
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):TopFiveButton_HandleRedTagClick("Subscribe")
      getglobal("MiniLobbyExTopSubscribeRedTag"):Hide()
    end
  else
    MiniLobbyFrameBottomButton_HandleRedTagClick("Subscribe")
    getglobal("MiniLobbyFrameBottomSubscribeRedTag"):Hide()
  end
end

function CloseSubscribe()
  standReportEvent("17", "SUBSCRIBE_TOP", "close", "click")
  getglobal("SubscribeFrame"):Hide()
end

function JumpToMatch()
  if ns_version.match and ns_version.match.url then
    open_http_link(ns_version.match.url, "posting")
  end
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):TopFiveButton_HandleRedTagClick("Match")
      getglobal("MiniLobbyExTopMatchRedTag"):Hide()
    end
  else
    MiniLobbyFrameBottomButton_HandleRedTagClick("Match")
    getglobal("MiniLobbyFrameBottomMatchRedTag"):Hide()
  end
end

function JumpToAntiFraud()
  local url = ClientUrl:GetUrlString("HttpAntiFraud", "")
  open_http_link(url)
end

function JumpToCommunity()
  if ns_version.shequ and ns_version.shequ.url then
    local url = ns_version.shequ.url
    if GetClientInfo():isApple() and MINIW__CheckHasPermission then
      local b_ret = MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) or false
      url = url .. "&hasAuthor=" .. tostring(b_ret)
    end
    open_http_link(url, "posting")
  end
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):TopFiveButton_HandleRedTagClick("Community")
      getglobal("MiniLobbyExTopCommunityRedTag"):Hide()
    end
  else
    MiniLobbyFrameBottomButton_HandleRedTagClick("Community")
    getglobal("MiniLobbyFrameBottomCommunityRedTag"):Hide()
  end
end

function JumpToVideoLive()
  local szSharePlatforms = ""
  ns_version.qq_share = ns_version.qq_share or {}
  if check_apiid_ver_conditions(ns_version.qq_share.qq) then
    szSharePlatforms = szSharePlatforms .. "fx_qq,"
  end
  if check_apiid_ver_conditions(ns_version.qq_share.wx) then
    szSharePlatforms = szSharePlatforms .. "fx_wx,"
  end
  if check_apiid_ver_conditions(ns_version.qq_share.wb) then
    szSharePlatforms = szSharePlatforms .. "fx_wb,"
  end
  if check_apiid_ver_conditions(ns_version.qq_share.wxfriends) then
    szSharePlatforms = szSharePlatforms .. "fx_pyq,"
  end
  if check_apiid_ver_conditions(ns_version.qq_share.qzone) then
    szSharePlatforms = szSharePlatforms .. "fx_qqkj,"
  end
  if check_apiid_ver_conditions(ns_version.qq_share.facebook) and GetClientInfo():CheckAppInstall("fx_fb") then
    szSharePlatforms = szSharePlatforms .. "fx_fb,"
  end
  if check_apiid_ver_conditions(ns_version.qq_share.twitter) and GetClientInfo():CheckAppInstall("fx_tw") then
    szSharePlatforms = szSharePlatforms .. "fx_tw,"
  end
  if GetClientInfo():isAndroid() and JavaMethodInvokerFactory and JavaMethodInvokerFactory.obtain then
    InvocationBuilder():setClassName("org/appplay/lib/AbsMiniShare"):setMethodName("setSharePlatforms"):setSignature("(Ljava/lang/String;)V"):addString(szSharePlatforms):build():invokeStatic()
  end
  if ns_version.zhibo_btn then
    if GetClientInfo():isPC() and ns_version.zhibo_btn.url_pc then
      open_http_link(ns_version.zhibo_btn.url_pc)
    elseif ns_version.zhibo_btn.url_mb then
      open_http_link(ns_version.zhibo_btn.url_mb)
    end
  end
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):TopFiveButton_HandleRedTagClick("VideoLive")
      getglobal("MiniLobbyExTopVideoLiveRedTag"):Hide()
    end
  else
    MiniLobbyFrameBottomButton_HandleRedTagClick("VideoLive")
    getglobal("MiniLobbyFrameBottomVideoLiveRedTag"):Hide()
  end
end

function JumpToFacebookThumbUp()
  if if_open_facebook_prize() then
    g_openBrowserUrlAuth(ns_version.facebook_prize.url)
  end
  if isEnableNewMiniLobby() then
    if GetInst("UIManager"):GetCtrl("MiniLobbyEx") then
      GetInst("UIManager"):GetCtrl("MiniLobbyEx"):TopFiveButton_HandleRedTagClick("FacebookThumbUp")
      getglobal("MiniLobbyExTopFacebookThumbUpRedTag"):Hide()
    end
  else
    MiniLobbyFrameBottomButton_HandleRedTagClick("FacebookThumbUp")
    getglobal("MiniLobbyFrameBottomFacebookThumbUpRedTag"):Hide()
  end
end

function JumpToPlayerCenter(from, uin)
  if IsStandAloneMode() then
    return
  end
  OpenNewPlayerCenter(uin or t_exhibition.uin or AccountManager:getUin(), from)
end

function JumpToComeBack(isNew)
  if isNew then
    local NewComeBackMissionInfo = GetInst("UserTaskDataManager").NewComeBackMissions
    if NewComeBackMissionInfo and NewComeBackMissionInfo.ret == 0 then
      GetInst("UIManager"):Open("NewComeBackEntrance")
    else
      ShowGameTips(GetS(12603))
    end
  else
    GetInst("UIManager"):Open("ComeBackEntrance")
  end
end

function NewUpdateChannelRewardBtn()
  local apiId = GetClientInfo():GetAppId()
  local task = ns_ma.server_config_start_game_out
  local ChannelRewardBtn, ChannelRewardBtnNormal, ChannelRewardBtnPushedBG
  if isEnableNewMiniLobby() then
    ChannelRewardBtn = getglobal("MiniLobbyExTopChannelRewardBtn")
    ChannelRewardBtnNormal = getglobal("MiniLobbyExTopChannelRewardBtnNormal")
    ChannelRewardBtnPushedBG = getglobal("MiniLobbyExTopChannelRewardBtnPushedBG")
  else
    ChannelRewardBtn = getglobal("MiniLobbyFrameTopChannelRewardBtn")
    ChannelRewardBtnNormal = getglobal("MiniLobbyFrameTopChannelRewardBtnNormal")
    ChannelRewardBtnPushedBG = getglobal("MiniLobbyFrameTopChannelRewardBtnPushedBG")
  end
  print("UpdateChannelRewardBtn(): task = ", task)
  if task.task_conditions and task.task_conditions.start_game_out and task.task_conditions.start_game_out == apiId then
    if apiId == 13 then
      ChannelRewardBtn:Show()
      ChannelRewardBtnNormal:SetTexUV("icon_oppo")
      ChannelRewardBtnPushedBG:SetTexUV("icon_oppo")
    elseif apiId == 36 then
      ChannelRewardBtn:Show()
      ChannelRewardBtnNormal:SetTexUV("icon_vivo")
      ChannelRewardBtnPushedBG:SetTexUV("icon_vivo")
    elseif apiId == 21 then
      ChannelRewardBtn:Show()
      ChannelRewardBtn:SetPoint("right", "MiniLobbyFrameTopYYBForumBtn", "left", -14, 0)
      ChannelRewardBtnNormal:SetTexUV("icon_tencentappvip")
      ChannelRewardBtnPushedBG:SetTexUV("icon_tencentappvip")
    elseif apiId == 12 then
      ChannelRewardBtn:Show()
      ChannelRewardBtnNormal:SetTexUV("icon_xiaomi")
      ChannelRewardBtnPushedBG:SetTexUV("icon_xiaomi")
    else
      return
    end
    ChannelRewardPresenter:requestShowChannelRewardFrame()
  end
end

function CommunityAndSoOnButton_HandleRedTag(typeName, redTag, fguiRedTag)
  Log("call CommunityAndSoOnButton_HandleRedTag : " .. typeName)
  local nameMap = {
    Community = "shequ",
    VideoLive = "live",
    Subscribe = "subsp",
    FacebookThumbUp = "prize",
    Match = "match"
  }
  if not nameMap[typeName] then
    return
  end
  local name = nameMap[typeName]
  ns_version.red_marks = ns_version.red_marks or {}
  local config = ns_version.red_marks[name]
  if not config or not check_apiid_ver_conditions(config) then
    return
  end
  local ver_ = "red_tag_ver_" .. name
  local data_ = "red_tag_data_" .. name
  local verIsShow = false
  local dataIsShow = false
  if not getkv(ver_) then
    setkv(ver_, 888)
  end
  if config.ver then
    if getkv(ver_) and config.ver ~= getkv(ver_) then
      verIsShow = true
    end
  elseif GetClientInfo():isPC() and getkv(ver_) and config.pc_ver and config.pc_ver ~= getkv(ver_) then
    verIsShow = true
  elseif GetClientInfo():isMobile() and getkv(ver_) and config.mb_ver and config.mb_ver ~= getkv(ver_) then
    verIsShow = true
  end
  if config.data then
    dataIsShow = config.data.isShow
  else
    local now = getServerNow() + 1600
    config.data = getkv(data_) or {
      t = 0,
      c = 0,
      isShow = false
    }
    if config.cd and config.data and config.cd and now - config.data.t >= config.cd then
      config.data.c = 0
      config.data.t = now
      config.data.isShow = not verIsShow
      setkv(data_, config.data)
    end
    if config.data and config.data.c and config.count and tonumber(config.data.c) < tonumber(config.count) then
      config.data.isShow = true
      dataIsShow = true
    end
  end
  if verIsShow and dataIsShow and config.data then
    config.data.c = config.count
    config.data.isShow = false
    setkv(data_, config.data)
  end
  if verIsShow or dataIsShow then
    if redTag then
      redTag:Show()
    end
    if fguiRedTag then
      fguiRedTag:setVisible(true)
    end
  else
    if redTag then
      redTag:Hide()
    end
    if fguiRedTag then
      fguiRedTag:setVisible(false)
    end
  end
end

function CommunityAndSoOnButton_HandleRedTagClick(typeName, redTag, fguiRedTag)
  Log("call CommunityAndSoOnButton_HandleRedTagClick : " .. typeName)
  local nameMap = {
    Community = "shequ",
    VideoLive = "live",
    Subscribe = "subsp",
    FacebookThumbUp = "prize",
    Match = "match"
  }
  if not nameMap[typeName] then
    return
  end
  local name = nameMap[typeName]
  ns_version.red_marks = ns_version.red_marks or {}
  local config = ns_version.red_marks[name]
  if not config or not check_apiid_ver_conditions(config) then
    return
  end
  local ver_ = "red_tag_ver_" .. name
  local data_ = "red_tag_data_" .. name
  if config and config.ver then
    setkv(ver_, config.ver)
  elseif GetClientInfo():isPC() and config and config.pc_ver then
    setkv(ver_, config.pc_ver)
  elseif GetClientInfo():isMobile() and config and config.mb_ver then
    setkv(ver_, config.mb_ver)
  end
  if getkv(data_) then
    config.data = getkv(data_)
    if config.data and config.data.c and config.count and tonumber(config.data.c) < tonumber(config.count) and (redTag and redTag:IsShown() or fguiRedTag and fguiRedTag:isVisible()) then
      config.data.c = config.data.c + 1
      config.data.isShow = false
      setkv(data_, config.data)
    end
  end
end

function IsGuanBanFuliBtnCanShowInFguiMain()
  if IsShowFguiMain() and IsGuanBanFuliBtnCanShow() then
    return true
  end
  return false
end

function IsGuanBanFuliBtnCanShow()
  if ns_ma.server_ma_apiid1 and ns_ma.server_ma_apiid1[1] and ns_ma.reward_list and type(ns_ma.reward_list) == "table" and next(ns_ma.reward_list) then
    if iOSShouQConfig(8, false) or isAndroidShouQ() and ns_version.qqvip and ns_version.qqvip.open and ns_version.qqvip.open == 1 then
      return false
    else
      return true
    end
  end
  return false
end

function SetGuanBanFuliBtnAndRedFlagsShown()
  local btn, redTag, pointBtn
  pointBtn = getglobal("MiniLobbyFrameTopMiniPointBtn")
  if isEnableNewMiniLobby() then
    btn = getglobal("MiniLobbyExTopGuanBanFuliBtn")
    redTag = getglobal("MiniLobbyExTopGuanBanFuliBtnRedTag")
  else
    btn = getglobal("MiniLobbyFrameTopGuanBanFuliBtn")
    redTag = getglobal("MiniLobbyFrameTopGuanBanFuliBtnRedTag")
  end
  if ns_ma.server_ma_apiid1 and ns_ma.server_ma_apiid1[1] and ns_ma.reward_list and next(ns_ma.reward_list) then
    if iOSShouQConfig(8, false) or isAndroidShouQ() and ns_version.qqvip and ns_version.qqvip.open and ns_version.qqvip.open == 1 then
      btn:Hide()
    else
      btn:Show()
      pointBtn:SetPoint("right", btn:GetName(), "left", -17, 0)
    end
    for k = 1, 2 do
      local item_data = ns_ma.server_ma_apiid1[k]
      if item_data == nil then
        break
      end
      for kk = 1, #item_data do
        local r_item = ns_ma.reward_list[item_data[kk].id]
        if r_item and r_item.stat == 1 then
          redTag:Show()
          return
        end
      end
    end
    redTag:Hide()
  end
  btn:Hide()
end

function SetMiniPointBtnShow()
  local lang = get_game_lang()
  local pointBtn = getglobal("MiniLobbyFrameTopMiniPointBtn")
  if GetInst("ShopConfig"):isShowMiniPoint() then
    pointBtn:Show()
  else
    pointBtn:Hide()
  end
end

function RefreshMiniLobbyExRoleView()
  if GetInst("MainV2Config"):isUseMainV2() then
    return
  end
  if GetInst("UIManager"):GetCtrl("MiniContent", "uiCtrlOpenList") then
    GetInst("UIManager"):GetCtrl("MiniContent"):Refresh()
  end
  if IsUIFrameShown("MiniCenter") then
    GetInst("UIManager"):GetCtrl("MiniCenter"):UpdatePlayerModel()
  end
end

function RefreshMapArchiveListRoleView()
  if getglobal("lobbyMapArchiveList"):IsShown() then
    GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):SetRoleView()
  end
end

function RefreshBattlePassRedPoint(notuse_cache)
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  
  local function callback(ret, usecache)
    if not usecache then
      if not g_HttpMergeData.get_season_info then
        g_HttpMergeData.get_season_info = {}
      end
      g_HttpMergeData.get_season_info.data = ret
      g_HttpMergeData.get_season_info.time = os.time()
    end
    if type(ret) == "string" then
      ret = safe_string2table(ret)
    end
    if ret and ret.ret and ret.ret == 0 then
      local nType = 0
      if ret.redpoint and 0 < ret.redpoint then
        nType = 1
      elseif ret.missionpoint and 0 < ret.missionpoint then
        nType = 2
      end
      GetInst("MinilobbyPupTextMgr"):CheckBattlePassTextTip(nType)
      if 0 < nType then
        RefreshFguiMainBattlePassReadTag(true)
      else
        RefreshFguiMainBattlePassReadTag(false)
      end
    else
      Log("LoadBattlePassSeasonInfo_error")
    end
  end
  
  if g_HttpMergeData.get_season_info and g_HttpMergeData.get_season_info.data and not notuse_cache then
    if type(g_HttpMergeData.get_season_info.data) == "string" then
      g_HttpMergeData.get_season_info.data = safe_string2table(g_HttpMergeData.get_season_info.data)
    end
    callback(g_HttpMergeData.get_season_info.data, true)
  else
    local url = g_http_root .. "/miniw/battlepass?&act=get_season_info&" .. http_getS1()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function SetBattlePassRedPointView(nType)
  if isEnableNewMiniLobby() then
    if 0 < nType then
      getglobal("MiniLobbyExRightBattlePass"):Show()
    else
      getglobal("MiniLobbyExRightBattlePass"):Hide()
    end
  else
    local parentName = "MiniLobbyFrameBottomBattlePass"
    if nType == 0 then
      getglobal(parentName .. "RedTagTip"):Hide()
      getglobal(parentName .. "RedTag"):Hide()
    elseif nType == 1 then
      getglobal(parentName .. "RedTagTip"):Show()
      getglobal(parentName .. "RedTag"):Show()
    elseif nType == 2 then
      getglobal(parentName .. "RedTagTip"):Show()
      getglobal(parentName .. "RedTag"):Show()
    end
  end
end

function SystemTickTestLog(desc)
end

function MinilobbyFrameShowCountStatics()
  local minilobbyFrameShowCount = getkv("minilobbyFrameShowCount") or 0
  if minilobbyFrameShowCount <= 1 then
    minilobbyFrameShowCount = minilobbyFrameShowCount + 1
    setkv("minilobbyFrameShowCount", minilobbyFrameShowCount)
  end
end

local isFirstReport = true

function MinilobbyFrameShowDurationStatics()
  if gShowLobbyStartTime and isFirstReport then
    isFirstReport = false
    local showLobbyDuration = os.time() - gShowLobbyStartTime
    standReportEvent("9999", "tech_main_page", "", "config_get", {
      standby1 = {
        sec_dur = showLobbyDuration,
        adid = MINIW__GetIDFA and MINIW__GetIDFA() or ""
      }
    })
    gShowLobbyStartTime = nil
    TechRecordUtils.RecordResp("9999", ETechRecordType.Lobby_Load_Over, ETechRecordCode.OK)
  end
end

function ReqGoogleGoodsLocalPrice()
  if not GetClientInfo():isAndroid() then
    return
  end
  InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("RequestGoogleGoodsLocalPrice"):setSignature("(Ljava/lang/String;)V"):addString(JSON:encode(GetGPCommodityID())):build():invokeStatic()
end

function MergeCPtartPressureTest()
  if not GetClientInfo():isAndroid() then
    return
  end
  if ns_shop_config2 and ns_shop_config2.mergeCP and ns_shop_config2.mergeCP == 1 then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/GameBaseActivity"):setMethodName("startPressureTest"):setSignature("()V"):build():invokeStatic()
    end)
  end
end

function RefreshSomeUIShowOnMinilobbyShow()
  getglobal("MiniLobbyFrameTopActivityRoomBoxNationalDayBtnRedTag"):Hide()
  if getglobal("StandAloneFrame"):IsShown() then
    getglobal("StandAloneFrame"):Hide()
  end
  getglobal("MiniLobbyFrameBottomAR"):Hide()
  getglobal("MiniLobbyFrameTopMiniBean"):Show()
  getglobal("MiniLobbyFrameTopMiniCoin"):Show()
  getglobal("MiniLobbyFrameTopMail"):Show()
  getglobal("MiniLobbyFrameCenterHomeChest"):Show()
  getglobal("MiniLobbyFrameBottomNotice"):Show()
  getglobal("MiniLobbyFrameBottomNoticeBkg"):Show()
  if getkv("IsShownCharacterActionRedTag") then
    getglobal("CharacterActionRedTag"):Hide()
  else
    getglobal("CharacterActionRedTag"):Show()
  end
end

function ReportMgrSetTraceid()
  if ReportMgr and ReportMgr.setTraceid then
    local server = GetInst("TeamupService")
    if not server or not server:IsInTeam(AccountManager:getUin()) then
      ReportMgr:setTraceid("")
    end
  end
end

function ReportUserInfoForSpecialCP()
  if not GetClientInfo():isAndroid() then
    return
  end
  local apiId = GetClientInfo():getApiId()
  if apiId == 13 or apiId == 54 then
    threadpool:work(function()
      local uin = AccountManager:getUin()
      local nickname = AccountManager:getNickName()
      if not uin then
        return
      end
      InvocationBuilder():setClassName("org/appplay/platformsdk/TMobileSDK"):setMethodName("ReportUserInfo"):setSignature("(Ljava/lang/String;Ljava/lang/String;)V"):addString(tostring(uin)):addString(tostring(nickname)):build():invokeStatic()
    end)
  end
end

function ReportUserInfoForFirstShow()
  if not GetClientInfo():isAndroid() then
    return
  end
  if MiniLobbyFrame_FirstShow then
    g_DelayedTaskMgr:PushTask(function()
      local uploadData
      local upload_url = ClientUrl:GetUrlString("HttpReport", "/miniworld")
      if IsForceRealNameChannel1 and IsForceRealNameChannel1() then
        threadpool:work(function()
          local uin = AccountManager:getUin()
          local nickname = AccountManager:getNickName()
          local env = GetIWorldConfig():getGameData("game_env")
          if not uin then
            return
          end
          uploadData = InvocationBuilder():setClassName("org/appplay/platformsdk/TMobileSDK"):setMethodName("UploadUserInfo"):setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"):addString(tostring(uin)):addString(tostring(nickname)):addString(tostring(env)):build():invokeStatic():getString()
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
      if IsForceRealNameChannel2 and IsForceRealNameChannel2() then
        threadpool:work(function()
          local uin = AccountManager:getUin()
          local nickname = AccountManager:getNickName()
          local env = GetIWorldConfig():getGameData("game_env")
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
      if Android:IsAndroidChannel(apiId) then
        threadpool:work(function()
          local uin = AccountManager:getUin()
          local nickname = AccountManager:getNickName()
          local env = GetIWorldConfig():getGameData("game_env")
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
    end, "ReportUserInfoForFirstShow", g_DelayedTaskMgr.lowTaskPriority)
  end
end

function ReqAdvertUserTagOnMinilobbyShow()
  ReqAdvertUserTag(function(ret, userdata)
    if ret == nil or ret[1] == nil then
      ns_advert.user_tag = {}
    else
      ns_advert.user_tag = ret[1]
    end
  end)
end

function UpdateMinilobbyRotateNitice()
  if GoldenFruitDetailInterface:CheckPrizePlayerInfo() then
    GoldenFruitDetailInterface:PlayNextPrizeInfo()
  else
    activeMiniLobbyRotateNitice()
  end
end

local forceRecharge_in_minilobby_Once = false

function MinilobbyFrameUpdateCurrency()
  local mini_coin = 0
  local mini_bean = 0
  if not IsStandAloneMode("") then
    mini_bean = AccountManager:getAccountData():getMiniBean()
    mini_coin = AccountManager:getAccountData():getMiniCoin()
  end
  getglobal("MiniLobbyFrameTopMiniCoinNum"):SetText(mini_coin)
  getglobal("MiniLobbyFrameTopMiniBeanNum"):SetText(mini_bean)
  DebugRechargePrint("MinilobbyFrameUpdateCurrency Recharge_Force_Retry_Btn_Click")
  if not forceRecharge_in_minilobby_Once and CheckIsGoogleBilling40Enable and CheckIsGoogleBilling40Enable() and GoogleOrderConsume then
    Recharge_Force_Retry_Btn_Click()
    forceRecharge_in_minilobby_Once = true
  end
end

function CheckFor4399OnMinilobby()
  if ns_a4399 and ns_a4399.server_config and ns_a4399.server_config.gift then
    getglobal("MiniLobbyFrameTopActivity4399Btn"):Show()
  end
  if GetClientInfo():getApiId() == 2 then
    Update4399LoginBtn()
  end
  CheckVersionParamsLoaded()
end

function PreReqOpenGetMiniBeanReward()
  if ShareGetMiniBeanType == 0 then
    ReqOpenGetMiniBeanReward()
  end
end

function GetPCSystemInfo()
  if GetClientInfo():isPC() and DevConfigurationInfo then
    local ResolutionInfo = DevConfigurationInfo:GetResolutionInfo()
    local SystemInfo = DevConfigurationInfo:GetSystemInfo()
    local CPUInfo = DevConfigurationInfo:GetCPUInfo()
    local MemoryInfo = DevConfigurationInfo:GetMemoryInfo()
    statisticsGameEvent(10200, "%lls", SystemInfo, "%lls", CPUInfo, "%s", ResolutionInfo, "%s", MemoryInfo)
  end
end

function OfflineDataUploadOnMinilobby()
  if GetClientInfo():getNetworkState() == 1 then
    threadpool:work(function()
      threadpool:wait(5)
      GuideOfflineDataUpload()
      OfflineLoginDataUpload()
    end)
  end
end

function CheckForAntiPlugin()
  if GetClientInfo():isPC() then
    threadpool:work(function()
      if AntiPluginHandle and g_pc_checkantiplugin_thread_onoff and GetClientInfo():getApiId() ~= 999 then
        threadpool:wait(5)
        AntiPluginHandle:StartAntiPluginThread()
      end
    end)
  end
end

function OverseasReportIpAndCountryInit()
  local ip = ""
  local accountDelay = 0
  if AccountManager.get_outer_ip_and_delay then
    ip, accountDelay = AccountManager:get_outer_ip_and_delay()
    if ReportMgr and ReportMgr.setIp then
      ReportMgr:setIp(tostring(ip))
    end
  end
  if AccountManager.get_country_code then
    local country_code = AccountManager:get_country_code()
    if ReportMgr and ReportMgr.setCountry and country_code and country_code ~= "" then
      ReportMgr:setCountry(tostring(country_code))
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
end

function ShouQRemindOpenVip()
  if IsShouQChannel(GetClientInfo():getApiId()) then
    if not AccountManager:getNoviceGuideState("qqvip") then
      Log("kekeke getNoviceGuideState qqvip false")
      getglobal("MiniLobbyFrameTopQQVipBtnRedTag"):Show()
    end
    StarThreadpoolRemindOpenVip()
  end
end

function StartHomeChestTimer()
  local function tick_func()
    if isEducationalVersion then
      return
    end
    local chestInfosNum = HomeChestMgr:getChestInfosNum()
    getglobal("MiniLobbyFrameCenterHomeChestRedTag"):Hide()
  end
  
  local finish_func
  
  function finish_func()
    threadpool:timer(600, 5, tick_func, finish_func)
  end
  
  threadpool:timer(600, 5, tick_func, finish_func)
end

function StartAnnounceTimer()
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
  
  if #ns_notice_by_time > 0 then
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
end

function DoSomethingForAndroidOnFirstShow()
  local apiid = GetClientInfo():getApiId()
  if Android:IsAndroidChannel(apiid) then
    js_getUrlParams()
    GetAndroidPrivacyShow()
  end
end

function UpdateForCombackSysConfig()
  if GetInst("ComeBackSysConfig"):GetCfgByKey("switchaccount") then
    WWW_file_comeback_status()
    GetInst("ComeBackSysConfig"):SetSwitchAccountStatus(false)
    GetInst("ComeBackSysConfig"):SetAdventurePanelRefreshState(true)
    GetInst("ComeBackSysConfig"):SetRecordPanelRefreshState(true)
  end
end

function MinilobbyFrame_UpdateActivityBtn()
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
end

function MinilobbyFrame_CheckForChannelBtn()
  if ShowQQVipBtn() then
    MiniLobbyFrameTopQQZoneExternalLink_HandleRedTagFlag(false)
  end
  if if_show_qq_hall_btn() then
    Log("show1")
    getglobal("MiniLobbyFrameTopQQZoneExternalLinkBtn"):Show()
  else
    Log("show2")
    getglobal("MiniLobbyFrameTopQQZoneExternalLinkBtn"):Hide()
  end
  if GetClientInfo():getApiId() == 36 then
    getglobal("MiniLobbyFrameTopVivoForumBtn"):Show()
  else
    getglobal("MiniLobbyFrameTopVivoForumBtn"):Hide()
  end
end

function MinilobbyFrame_CheckForShop()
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
    getglobal("MiniLobbyFrameBottomShopRedTag"):Show()
  else
    getglobal("MiniLobbyFrameBottomShopRedTag"):Hide()
  end
end

function MinilobbyFrame_CheckBirthSelect()
  if isAbroadEvn and isAbroadEvn() and AccountManager.get_user_birthday then
    local t_tableInfo = AccountManager:get_user_birthday()
    if t_tableInfo and next(t_tableInfo) ~= nil then
    else
      print("t_tableInfo is empty()--")
      local netPower = GetClientInfo():getNetworkSignal() or 0
      if GetNetworkState() ~= 0 and 1 < netPower and not IsStandAloneMode("") then
        getglobal("MiniLobbyFrameBirthSelect"):Show()
      end
    end
  end
end

function MinilobbyFrame_CheckForShouQBtn()
  local bindQQBtn = getglobal("MiniLobbyFrameTopBindQQBtn")
  local bindBtnQQRedTag = getglobal("MiniLobbyFrameTopBindQQBtnRedTag")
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
          getglobal("MiniLobbyFrameTopShouqBtn"):Show()
          local shouq_config_red = shouq_config.red_mark
          if shouq_config_red then
            local cd = shouq_config_red.cd
            local count = shouq_config_red.count
            local currentTime = os.time()
            local lastTime = getkv("shouq_red_tag") or 0
            if cd <= currentTime - lastTime and 0 < count then
              getglobal("MiniLobbyFrameTopShouqBtnRedTag"):Show()
              setkv("shouq_red_tag", currentTime)
              shouq_config_red.count = count - 1
            end
          end
        end
      end)
    elseif iOSShouQConfig(8, false) and not isIOSShouQ() then
      getglobal("MiniLobbyFrameTopShouqBtn"):Show()
    else
      getglobal("MiniLobbyFrameTopShouqBtn"):Hide()
      getglobal("MiniLobbyFrameTopShouqBtnRedTag"):Hide()
    end
  else
    if IsUIFrameShown("MiniLobbyShouQFriends") then
      GetInst("UIManager"):Close("MiniLobbyShouQFriends")
    end
    getglobal("MiniLobbyFrameTopShouqBtn"):Hide()
    getglobal("MiniLobbyFrameTopShouqBtnRedTag"):Hide()
    local hasBindedQQ = AccountManager.isbindopenid and AccountManager:isbindopenid("qq") or false
    if iOSBindingQQIcon(1) and not hasBindedQQ and isIOSShouQ() then
      bindQQBtn:Show()
      if iOSBindingQQIcon(2) then
        bindBtnQQRedTag:Hide()
      else
        bindBtnQQRedTag:Hide()
      end
    else
      bindQQBtn:Hide()
      bindBtnQQRedTag:Hide()
    end
  end
end

function MinilobbyFrame_CheckForUserWorlds()
  if not gLoadOtherUserWorlds then
    LoadOtherUserWorlds()
  end
  WWW_file_rent_advert_config()
end

function MinilobbyFrame_CheckForAR()
  if GetClientInfo():isHarmony() then
    getglobal("MiniLobbyFrameARDressDiamondBtn"):Show()
    getglobal("MiniLobbyFrameARDressBtn"):Show()
    local firstTimeToShowARDressBtn = getkv("firstTimeToShowARDressBtn")
    firstTimeToShowARDressBtn = false
    if not firstTimeToShowARDressBtn then
      getglobal("MiniLobbyFrameARDressDiamondBtnRedTag"):Show()
    end
    ARDressBtnAnimations:start()
  end
end

function MiniLobbyFrame_OnShowCallbackExt(isMiniLobbyFrameFirstShow)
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
    gFunc_IsCef3CanUse()
    if not GetInst("BrowserReferenceHandle"):HasInitCefBrowser() then
      GetInst("BrowserReferenceHandle"):InitCefBrowser()
    end
  end
  if IsUIFrameShown("MinilobbyFrame") then
    threadpool:work(function()
      MiniLobbyStandReportViewEvent()
    end)
  end
  if not FilterMgr.isAddString then
    threadpool:work(function()
      threadpool:wait(3)
      FilterMgr.AddStringToClient()
      if GetInst("MainV2Config"):isUseMainV2() then
      elseif not getglobal("LoginScreenFrame"):IsShown() then
        SetRoleInfo()
        AfterSetRoleInfo()
        print("MiniLobbyFrame_OnShowCallbackExt SetRoleInfo not in LoginScreenFrame")
      else
        print("MiniLobbyFrame_OnShowCallbackExt dont SetRoleInfo in LoginScreenFrame")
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
end

function UpdateFriendBubbleInfo()
  UpdateFriendBubbleInfoForIM()
  UpdateFriendBubbleInfoForAddMsg()
end

function UpdateFriendBubbleInfoForPlayingGame()
  friendservice.friendBubbleInfo[1] = 1
  friendservice.friendBubbleDisplayFlag[1] = true
end

function UpdateFriendBubbleInfoForIM()
  local unreadMsgCnt = GetUnreadMsgCount()
  friendservice.friendBubbleInfo[2] = unreadMsgCnt
  print("LwtaoP111 unreadMsgCnt = " .. unreadMsgCnt)
  if 0 < unreadMsgCnt then
    friendservice.friendBubbleDisplayFlag[2] = true
  end
end

function UpdateFriendBubbleInfoForAddMsg()
  local unreadAskingAddMsgCnt = GetUnreadAskingAddMsgCount()
  friendservice.friendBubbleInfo[3] = unreadAskingAddMsgCnt
  print("LwtaoP111 unreadAskingAddMsgCnt = " .. unreadAskingAddMsgCnt)
  if 0 < unreadAskingAddMsgCnt then
    friendservice.friendBubbleDisplayFlag[3] = true
  end
end

function GetFriendBubbleTypeJustForReport()
  friendservice.friendBubbleInfo = friendservice.friendBubbleInfo or {
    0,
    0,
    0
  }
  friendservice.friendBubbleDisplayFlag = friendservice.friendBubbleDisplayFlag or {
    false,
    false,
    false
  }
  local idx = 1
  for i, v in pairs(friendservice.friendBubbleInfo or {}) do
    if 0 < v and friendservice.friendBubbleDisplayFlag[i] then
      idx = i + 1
      break
    end
  end
  local indexTab = {
    1,
    3,
    2,
    4
  }
  return indexTab[idx]
end

function CheckFriendBubbleNotify()
  local show = false
  local index = 0
  for i, v in pairs(friendservice.friendBubbleInfo or {}) do
    if 0 < v and friendservice.friendBubbleDisplayFlag[i] then
      show = true
      index = i
      break
    end
  end
  if show and 0 < index then
    PushTipsForOldFriendBubble()
  else
    RemoveTipsForOldFriendBubble()
  end
end

function PushTipsForOldFriendBubble()
  RemoveTipsForOldFriendBubble()
  PushTips(handler(FriendMgr, FriendMgr.ShowFriendBubble), handler(FriendMgr, FriendMgr.HideFriendBubble), "p2", "FriendBubble")
end

function RemoveTipsForOldFriendBubble()
  RemoveTips("p2", "FriendBubble")
end

function PushTipsForFriendBubble()
  local mainCtrl = GetInst("MiniUIManager"):GetCtrl("main")
  if mainCtrl then
    RemoveTipsForFriendBubble()
    PushTips(handler(mainCtrl, mainCtrl.ShowFriendBubble), handler(mainCtrl, mainCtrl.HideFriendBubble), "p2", "FriendBubble")
  end
end

function RemoveTipsForFriendBubble()
  RemoveTips("p2", "FriendBubble")
end

function ReportReadMsgTimeForFriendAndGroup(desid, destype)
  if not IsShowFguiMain() then
    return
  end
  if not desid or not destype then
    return
  end
  if desid == -1 then
    return
  end
  if not BuddyManager.reportread then
    return
  end
  threadpool:work(function()
    local code, ret = BuddyManager:reportread(desid, destype)
  end)
end

function PushTips(callback_show, callback_hide, type, key)
  if ns_data and ns_data.business_def and ns_data.business_def.main_config and ns_data.business_def.main_config.tips then
    local tips_config = ns_data.business_def.main_config.tips
    local pIndex = tips_config[type]
    if not pIndex then
      return
    end
    if not TipsList then
      TipsList = {}
    end
    if not TipsList[pIndex] then
      TipsList[pIndex] = {}
    end
    table.insert(TipsList[pIndex], {
      callback_show = callback_show,
      callback_hide = callback_hide,
      type = type,
      key = key,
      isShowing = false
    })
    ShowNextTips()
  end
end

function RemoveTips(type, key)
  if ns_data and ns_data.business_def and ns_data.business_def.main_config and ns_data.business_def.main_config.tips then
    local tips_config = ns_data.business_def.main_config.tips
    local pIndex = tips_config[type]
    if not (pIndex and TipsList) or not TipsList[pIndex] then
      return
    end
    for k, v in pairs(TipsList[pIndex]) do
      if v and v.type == type and v.key == key then
        if v.callback_hide then
          v.callback_hide()
        end
        if v.isShowing then
          IsShowingTips = false
        end
        TipsList[pIndex][k] = false
        threadpool:delay(1, ShowNextTips)
        break
      end
    end
  end
end

function ShowNextTips()
  if not IsShowingTips and ns_data and ns_data.business_def and ns_data.business_def.main_config and ns_data.business_def.main_config.tips then
    local tips_config = ns_data.business_def.main_config.tips
    local values = {}
    for key, value in pairs(tips_config) do
      table.insert(values, value)
    end
    table.sort(values, function(a, b)
      return a - b
    end)
    for type, pIndex in pairs(values) do
      if TipsList and TipsList[pIndex] then
        for k, v in ipairs(TipsList[pIndex]) do
          if v and v.callback_show then
            v.callback_show()
            IsShowingTips = true
            v.isShowing = true
            return
          end
        end
      end
    end
  end
end

function GetTipsState(type, key)
  if ns_data and ns_data.business_def and ns_data.business_def.main_config and ns_data.business_def.main_config.tips then
    local tips_config = ns_data.business_def.main_config.tips
    local pIndex = tips_config[type]
    if not (pIndex and TipsList) or not TipsList[pIndex] then
      return false
    end
    for k, v in pairs(TipsList[pIndex]) do
      if v and v.type == type and v.key == key then
        return v.isShowing
      end
    end
  end
end

MiniLog("load minilobbyinterface.lua")
