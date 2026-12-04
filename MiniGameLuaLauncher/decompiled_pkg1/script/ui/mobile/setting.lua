t_DefaultSetData = {
  configure = 2,
  view = 1,
  peacemodel = 0,
  volume = 50,
  musicvolume = 50,
  musicopen = 1,
  soundopen = 1,
  voiceopen = 1,
  sensitivity = 50,
  reversalY = 0,
  lefthanded = 0,
  sight = 0,
  autojump = 1,
  radarSteering = 0,
  camerashake = 1,
  screenbright = 0,
  view_distance = 2,
  fog = 0,
  treeshape = 1,
  vibrate = 1,
  classical = 0,
  rocker = 1,
  reflect = 0,
  shadow = 0,
  limiteFps = 0,
  popups = 1,
  fpsbuttom = 1,
  physxparam = 1,
  cantrace = 1,
  damageswitch = 0,
  bloodswitch = 0,
  botlami = 1,
  graphic_setting = 2,
  high_skyplane = 1,
  godray = 0,
  caustics = 0,
  plantflutter = 0,
  combo_timer = 1
}
t_HighterSetData = {view_distance = 3}
t_MediumSetData = {view_distance = 2}
t_LowSetData = {view_distance = 1}
g_ChangeNameCard = {callback = nil}
local limit_fps_config = {
  PC_LIMIT_ON = 80,
  PC_LIMIT_OFF = 240,
  MOBILE_LIMIT_ON = 30,
  MOBILE_LIMIT_OFF = 60
}

function GetPCLimitOn()
  return limit_fps_config.PC_LIMIT_ON
end

function GetPCLimitOff()
  return limit_fps_config.PC_LIMIT_OFF
end

function GetMobileLimitOn()
  return limit_fps_config.MOBILE_LIMIT_ON
end

function GetMobileLimitOff()
  return limit_fps_config.MOBILE_LIMIT_OFF
end

function CanChangeGameMode()
  if not CurWorld:isCreativeMode() and not CurWorld:isCreateRunMode() and not CurWorld:isGameMakerMode() and not CurWorld:isGameMakerRunMode() then
    return false
  end
  if CurWorld:isNewSandboxNodeGame() then
    return false
  end
  if AccountManager:getMultiPlayer() > 0 then
    return false
  end
  local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
  if worldDesc ~= nil and worldDesc.realowneruin ~= 0 and worldDesc.owneruin ~= worldDesc.realowneruin then
    return false
  end
  return true
end

function CanShowScreenShot()
  return true
end

function CanShowLeftSet()
  local gameType = AccountManager:getMultiPlayer()
  if gameType == 2 then
    return false
  end
  return true
end

local SetMenuFrame_LayoutButtons = {
  "SetMenuFrameContinueBtn",
  "SetMenuFrameContinueBtn2",
  "SetMenuFrameGameSetBtn",
  "SetMenuFrameGameSetBtn2",
  "SetMenuFrameGotoQQForum",
  "SetMenuFrameGotoQQForum2",
  "SetMenuFrameFeedBackBtn",
  "SetMenuFrameFeedBackBtn2",
  "SetMenuFrameMainMenuBtn",
  "SetMenuFrameGameEndBtn"
}
m_TickBtn_UISkinInfo = {
  preUIName = "GameSetFrameBaseLayersScrollUISkinTickBtn",
  {
    nameID = 21751,
    skinId = "1",
    texUV = "board_check_circle"
  },
  {
    nameID = 21752,
    skinId = "2",
    texUV = "board_check_circle"
  },
  {
    nameID = 21753,
    skinId = "3",
    texUV = "board_check_circle"
  },
  {
    nameID = 32301,
    skinId = "4",
    texUV = "board_check_circle"
  }
}

function SetMenuFrame_OnClick()
  getglobal("SetMenuFrame"):Hide()
end

function SetMenuFrame_CanAsTempCreate(pOwid)
  if AccountManager:getMultiPlayer() > 0 then
    return false
  end
  return GetInst("TempMapInterface"):CanAsTempCreate(pOwid)
end

function SetMenuFrame_OnShow()
  getglobal("GameSetFrameBody"):SetPoint("center", "GameSetFrame", "center", 66, 0)
  if ClientCurGame and ClientCurGame:isInGame() then
    standReportEvent("1003", "SETTING_POPUP", "SettingPopup", "view")
  end
  CustomerServiceSDK:SetSDKData()
  if getglobal("HUDTipsFrame") then
    getglobal("HUDTipsFrame"):Hide()
  end
  SetArchiveDealMsg(false)
  local result = GameSnapshot(true)
  local SetMenuFrameChenDi = getglobal("SetMenuFrameChenDi")
  local SetMenuFrameGameEndBtn = getglobal("SetMenuFrameGameEndBtn")
  local SetMenuFrameGameContinueBtn = getglobal("SetMenuFrameGameContinueBtn")
  local SetMenuFrameMainMenuBtn = getglobal("SetMenuFrameMainMenuBtn")
  local leftSet = getglobal("SetMenuFrameLeftSetFrame")
  local buttonDesc = getglobal("SetMenuFrameButtonDesc")
  getglobal("SetMenuFrameAccountSetBtnName"):SetText(IsEnableNewAccountSystem() and GetS(35557) or GetS(3445))
  getglobal("GameSetFrameOtherLayersScrollStandMode"):Show()
  getglobal("GameSetFrameOtherLayersScrollStandModeSwitch"):Show()
  if ClientCurGame and ClientCurGame:isInGame() then
    if 0 < AccountManager:getMultiPlayer() then
      getglobal("GameSetFrameOtherLayersScrollStandMode"):Hide()
      getglobal("GameSetFrameOtherLayersScrollStandModeSwitch"):Hide()
    end
    SetMenuFrameGameEndBtn:Hide()
    SetMenuFrameGameContinueBtn:Hide()
    SetMenuFrameMainMenuBtn:Show()
    standReportEvent("1003", "MINI_QUIT_MANU", "-", "view")
    getglobal("SetMenuFrameAccountSetBtnNormal"):SetGray(true)
    if CanShowLeftSet() then
      SetMenuFrameChenDi:SetPoint("left", "SetMenuFrame", "center", -100, 0)
      leftSet:Show()
      if result == "no_thumb" then
        local huires = Snapshot:getSnapshotTexture(99)
        getglobal("ScreenShotFramePic"):SetTextureHuires(huires)
      else
        local huires = Snapshot:getSnapshotTexture(CurWorld:getOWID())
        getglobal("ScreenShotFramePic"):SetTextureHuires(huires)
      end
      local _isTempMap = SetMenuFrame_CanAsTempCreate(CurWorld:getOWID())
      local modeBtn = getglobal("SetMenuFrameLeftSetFrameChangeGameModeBtn")
      local modeBtnNormal = getglobal("SetMenuFrameLeftSetFrameChangeGameModeBtnNormal")
      local teamupSer = GetInst("TeamupService")
      local isInTeam = teamupSer and teamupSer:IsInTeam(AccountManager:getUin())
      local isGuide = WorldMgr and IsNewbieWorld(WorldMgr:getWorldId()) or false
      modeBtn:Show()
      if (CanChangeGameMode() or _isTempMap) and not isInTeam and not isGuide then
        modeBtn:Enable()
        modeBtnNormal:SetGray(false)
      else
        modeBtn:Disable()
        modeBtnNormal:SetGray(true)
        modeBtn:SetClientUserData(0, 0)
      end
      local changeName = getglobal("SetMenuFrameLeftSetFrameChangeGameModeBtnName")
      if _isTempMap then
        changeName:SetText(GetS(34418))
      elseif CurWorld:isCreativeMode() then
        changeName:SetText(GetS(3193))
      elseif CurWorld:isCreateRunMode() then
        changeName:SetText(GetS(3194))
      elseif CurWorld:isGameMakerMode() then
        changeName:SetText(GetS(719))
      elseif CurWorld:isGameMakerRunMode() then
        changeName:SetText(GetS(720))
      end
      if CurWorld:isExtremityMode() or 0 < AccountManager:getMultiPlayer() then
        getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):Hide()
      else
        getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):Show()
      end
    else
      SetMenuFrameChenDi:SetPoint("center", "SetMenuFrame", "center", 0, 0)
      leftSet:Hide()
    end
    if GetClientInfo():isPC() then
      buttonDesc:Show()
    end
  else
    SetMenuFrameChenDi:SetPoint("center", "SetMenuFrame", "center", 0, 0)
    leftSet:Hide()
    buttonDesc:Hide()
    SetMenuFrameMainMenuBtn:Hide()
    getglobal("SetMenuFrameAccountSetBtnNormal"):SetGray(false)
    if IsIosPlatform() then
      SetMenuFrameGameEndBtn:Hide()
      SetMenuFrameGameContinueBtn:Hide()
    else
      SetMenuFrameGameEndBtn:Show()
    end
  end
  SetMenuFrameGameContinueBtn:Show()
  if IsIosPlatform() and not ClientCurGame:isInGame() then
    SetMenuFrameGameContinueBtn:Hide()
  end
  if GetChannelConfig():getVersionParamInt("FeedBack", 1) == 1 and not gIsSingleGame then
    if isQQGamePc() then
      getglobal("SetMenuFrameFeedBackBtn"):Show()
      getglobal("SetMenuFrameFeedBackBtn2"):Hide()
    else
      getglobal("SetMenuFrameFeedBackBtn"):Hide()
      getglobal("SetMenuFrameFeedBackBtn2"):Show()
    end
  else
    getglobal("SetMenuFrameFeedBackBtn"):Hide()
    getglobal("SetMenuFrameFeedBackBtn2"):Hide()
  end
  if GetChannelConfig():getVersionParamInt("AccountOpBtn", 1) == 1 and not getglobal("LoginScreenFrame"):IsShown() and not getglobal("SelectRoleFrame"):IsShown() and not isAndroidShouQ() then
    getglobal("SetMenuFrameGameSetBtn2"):Hide()
    getglobal("SetMenuFrameAccountSetBtn"):Show()
    getglobal("SetMenuFrameGameSetBtn"):Show()
    if IsStandAloneMode("") then
      getglobal("SetMenuFrameAccountSetBtnNormal"):SetGray(true)
      getglobal("SetMenuFrameAccountSetBtn"):Disable()
    else
      getglobal("SetMenuFrameAccountSetBtnNormal"):SetGray(false)
      getglobal("SetMenuFrameAccountSetBtn"):Enable()
    end
    if ClientCurGame and ClientCurGame:isInGame() then
      getglobal("SetMenuFrameAccountSetBtn"):Hide()
      getglobal("SetMenuFrameInformBtn"):Show()
    else
      getglobal("SetMenuFrameInformBtn"):Hide()
    end
  else
    getglobal("SetMenuFrameAccountSetBtn"):Hide()
    getglobal("SetMenuFrameGameSetBtn"):Hide()
    getglobal("SetMenuFrameGameSetBtn2"):Show()
    getglobal("SetMenuFrameInformBtn"):Hide()
    if ClientCurGame and ClientCurGame:isInGame() then
      getglobal("SetMenuFrameGameSetBtn"):Show()
      getglobal("SetMenuFrameGameSetBtn2"):Hide()
      getglobal("SetMenuFrameInformBtn"):Show()
    else
      getglobal("SetMenuFrameInformBtn"):Hide()
    end
  end
  if GetClientInfo():getApiId() == 60 then
    getglobal("SetMenuFrameGameSetBtn2"):Hide()
    getglobal("SetMenuFrameAccountSetBtn"):Show()
    getglobal("SetMenuFrameGameSetBtn"):Show()
  end
  if isQQGamePc() then
    if GetChannelConfig():getVersionParamInt("FeedBack", 1) == 1 then
      getglobal("SetMenuFrameGotoQQForum2"):Hide()
      getglobal("SetMenuFrameGotoQQForum"):Show()
    else
      getglobal("SetMenuFrameGotoQQForum2"):Hide()
      getglobal("SetMenuFrameGotoQQForum"):Show()
      getglobal("SetMenuFrameQueryData"):Show()
    end
  else
    getglobal("SetMenuFrameGotoQQForum"):Hide()
    if GetClientInfo():getApiId() == 121 or GetClientInfo():getApiId() == 122 then
      getglobal("SetMenuFrameQueryData2"):Show()
    end
  end
  getglobal("GameSetFrameVersionTimeName"):SetText("")
  getglobal("SetMenuFrameFAQBtn"):Hide()
  if isAbroadEvn() then
    getglobal("SetMenuFrameFeedBackBtn2"):Hide()
    getglobal("SetMenuFrameFeedBackBtn"):Show()
    getglobal("SetMenuFrameFeedBackBtn"):SetPoint("topleft", "SetMenuFrameChenDi", "topleft", 42, 181)
    getglobal("SetMenuFrameFAQBtn"):Show()
  end
  if IsStandAloneMode() then
    getglobal("SetMenuFrameFAQBtn"):SetGray(true)
    getglobal("SetMenuFrameFAQBtn"):Disable()
  end
  local frameHeight
  if not ClientCurGame:isInGame() and IsIosPlatform() then
    SetMenuFrameChenDi:SetSize(546, 310)
  else
    SetMenuFrameChenDi:SetSize(524, 428)
  end
  sendEventReports()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("SetMenuFrame"):IsReshow() then
    Log("SetMenuFrame_OnShow: setOperateUI(true)")
    ClientCurGame:setOperateUI(true)
  end
  if CSOWorld:isGmCommandsEnabled() then
    getglobal("ScreenShotFrameScreenshotHighRes"):Show()
  else
    getglobal("ScreenShotFrameScreenshotHighRes"):Hide()
  end
  if IsInIosSpecialReview() then
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):Hide()
  end
  getglobal("SetMenuFrameInformBtnNormal"):SetGray(false)
  getglobal("SetMenuFrameInformBtn"):Enable()
  if gIsSingleGame then
    getglobal("SetMenuFrameAccountSetBtn"):Hide()
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):Hide()
    getglobal("SetMenuFrameInformBtn"):Hide()
  end
  local isGuide = WorldMgr and IsNewbieWorld(WorldMgr:getWorldId()) or false
  if IsStandAloneMode() or isGuide then
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):SetGray(true)
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):Disable()
    SetSwitchBtnState("GameSetFrameOtherLayersScrollStandModeSwitch", 1)
    standReportEvent("29", "OTHER", "offlinemode", "view", {standby1 = 1})
  else
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):SetGray(false)
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtn"):Enable()
    SetSwitchBtnState("GameSetFrameOtherLayersScrollStandModeSwitch", 0)
    standReportEvent("29", "OTHER", "offlinemode", "view", {standby1 = 0})
  end
  local uin = GetMyUin()
  print("----------why----uid" .. uin)
  if uin == 0 then
    getglobal("SetMenuFrameGameSetBtn2"):Disable()
  else
    getglobal("SetMenuFrameGameSetBtn2"):Enable()
  end
  if AccountManager:getMultiPlayer() == 0 then
    getglobal("SetMenuFrameInformBtnName"):SetText(GetS(10553))
  else
    getglobal("SetMenuFrameInformBtnName"):SetText(GetS(9804))
  end
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc == nil then
    return
  end
  if wdesc.realowneruin == AccountManager:getUin() then
    getglobal("SetMenuFrameInformBtnNormal"):SetGray(true)
    getglobal("SetMenuFrameInformBtn"):Disable()
  else
    getglobal("SetMenuFrameInformBtnNormal"):SetGray(false)
    getglobal("SetMenuFrameInformBtn"):Enable()
  end
  print("InitUISkinTickBtnBkg:", ns_version, ns_version.skinlist)
  if ns_version ~= nil and ns_version.skinlist ~= nil then
    for i = 2, #m_TickBtn_UISkinInfo do
      getglobal("GameSetFrameBaseLayersScrollUISkinTickBtn" .. i):Hide()
    end
  else
    for i = 2, #m_TickBtn_UISkinInfo do
      getglobal("GameSetFrameBaseLayersScrollUISkinTickBtn" .. i):Hide()
    end
  end
  if isEducationalVersion then
    SettingFrameOnShow_Edu()
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    InGameDiffcultySwitchBtn_Show()
  end
  standReportEvent("1003", "SETTING_POPUP", "", "view")
  standReportEvent("1003", "ContinueGame", "", "view")
end

function SetMenuFrame_RefreshChangePublicBtn()
  local modeBtn = getglobal("SetMenuFrameLeftSetFrameChangeGameModeBtn")
  local connectMode = RoomInteractiveData.RoomInfoMgr:GetRoomInfoParam("roomConnectMode")
  local changePublicBtn = getglobal("SetMenuFrameLeftSetFrameChangePublicBtn")
  local changePublicBtnNormal = getglobal("SetMenuFrameLeftSetFrameChangePublicBtnNormal")
  local changePublicBtnPushedBG = getglobal("SetMenuFrameLeftSetFrameChangePublicBtnPushedBG")
  local changePublicBtnname = getglobal("SetMenuFrameLeftSetFrameChangePublicBtnName")
  local createSecCloudBtn = getglobal("SetMenuFrameLeftSetFrameCreateSecCloudBtn")
  changePublicBtn:Hide()
  createSecCloudBtn:Hide()
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    if IsCloudServerRoomOwner() then
      createSecCloudBtn:Hide()
      modeBtn:Hide()
      changePublicBtn:Hide()
    else
      createSecCloudBtn:Show()
      modeBtn:Hide()
      changePublicBtn:Hide()
    end
  elseif IsRoomOwner() and (not modeBtn:IsEnable() or not modeBtn:IsShown()) and 0 ~= GetInst("lobbyInterface"):GetEnterSecRoomMode(G_GetFromMapid()) then
    modeBtn:Hide()
    changePublicBtn:Show()
    if 2 == connectMode or 1 == connectMode then
      changePublicBtnname:SetText(GetS(28944))
      changePublicBtn:Disable()
      changePublicBtnNormal:SetGray(true)
    else
      changePublicBtn:Enable()
      changePublicBtnNormal:SetGray(false)
      local publicType = RoomInteractiveData.RoomInfoMgr:GetRoomInfoParam("publicType")
      if publicType == 0 then
        changePublicBtnNormal:SetTextureTemplate("TemplateBkg56")
        changePublicBtnPushedBG:SetTextureTemplate("TemplateBkg56")
        changePublicBtnname:SetText(GetS(28945))
      else
        changePublicBtnNormal:SetTextureTemplate("TemplateBkg57")
        changePublicBtnPushedBG:SetTextureTemplate("TemplateBkg57")
        changePublicBtnname:SetText(GetS(28944))
      end
    end
  end
end

function LeftSetFrame_OnShow(...)
  local ScreenShotBtn = getglobal("ScreenShotFrameLock")
  local RecordSwitchBtn = getglobal("SetMenuFrameLeftSetFrameRecordSwitchBtn")
  local HUDBtn = getglobal("SetMenuFrameLeftSetFrameHUDBtn")
  local roomType = AccountManager:getMultiPlayer()
  if IsNewbieWorld(CurWorld and CurWorld:getOWID() or 0) then
    RecordSwitchBtn:SetGray(true)
    HUDBtn:SetGray(true)
    RecordSwitchBtn:Disable()
    HUDBtn:Disable()
  else
    RecordSwitchBtn:SetGray(false)
    HUDBtn:SetGray(false)
    RecordSwitchBtn:Enable()
    HUDBtn:Enable()
  end
  if 2 ~= roomType then
    ScreenShotBtn:SetPoint("center", "ScreenShotFrame", "bottom", -100, 0)
    RecordSwitchBtn:SetPoint("center", "ScreenShotFrame", "bottom", 0, 2)
    HUDBtn:SetPoint("center", "ScreenShotFrame", "bottom", 100, 2)
  else
    ScreenShotBtn:SetPoint("center", "ScreenShotFrame", "bottom", -50, 0)
    HUDBtn:SetPoint("center", "ScreenShotFrame", "bottom", 50, 2)
    RecordSwitchBtn:Hide()
  end
  if GetIWorldConfig():getGameData("hideui") == 1 then
    getglobal("SetMenuFrameLeftSetFrameHUDBtnOpen"):Hide()
    standReportEvent("1003", "HUDOff", "", "view")
  else
    getglobal("SetMenuFrameLeftSetFrameHUDBtnOpen"):Show()
    standReportEvent("1003", "HUDOn", "", "view")
  end
end

function SetMenuFrameFAQBtn()
  Log("SetMenuFrameFAQBtn:")
  standReportEvent("1003", "SETTING_POPUP", "FAQButton", "click")
  getglobal("SetMenuFrame"):Hide()
  InteractiveBtn_OnClick("faq")
  MyFriendEntryTemplateChatBtn_OnClick(1)
  MiniCaptionTypeBtnTemplate_OnClick(2)
end

function SetArchiveDealMsg(isDeal)
  if HasUIFrame("ArchiveBox") then
    getglobal("ArchiveBox"):setDealMsg(isDeal)
  end
end

function SetMenuFrame_OnHide()
  if ClientCurGame then
    SetArchiveDealMsg(true)
    if ClientCurGame and ClientCurGame:isInGame() and not getglobal("SetMenuFrame"):IsRehide() then
      Log("SetMenuFrame_OnHide: setOperateUI(false)")
      ClientCurGame:setOperateUI(false)
    end
    ClientCurGame:setInSetting(false)
  end
  if isEducationalVersion then
    ShowWebView_Edu()
  end
end

function SetContinueBtn_OnClick()
  getglobal("SetMenuFrame"):Hide()
end

function AccountSet_OnClick()
  statisticsGameEvent(56022)
  if not getkv("reset_password_red") then
    setkv("reset_password_red", true)
    UpdateResetPasswordRedTag()
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(3446), 3)
  else
    getglobal("SetMenuFrame"):Hide()
    if NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() then
      NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_MANAGER, {})
    elseif IsEnableNewAccountSystem() then
      OpenAccountManagePanel("MinilobbyAccountManage")
    else
      getglobal("AccountLoginFrame"):Show()
    end
  end
end

function GameSet_OnClick()
  getglobal("SetMenuFrame"):Hide()
  getglobal("GameSetFrame"):Show()
  standReportEvent("1003", "SETTING_POPUP", "GamesetButton", "click")
end

function GotoQQForum_OnClick()
  SdkManager:BrowserShowWebpage("http://qqgame.qq.com/gameinfo/10610.html")
end

function QueryData_OnClick()
  if isQQGamePc() then
    SdkManager:BrowserShowWebpage("http://mn.qq.com/index.shtml")
  elseif GetClientInfo():GetAppId() == 121 then
    SdkManager:BrowserShowWebpage("http://news.4399.com/mnsj/")
  elseif GetClientInfo():GetAppId() == 122 then
    SdkManager:BrowserShowWebpage("http://news.7k7k.com/mnsj/?ss")
  end
end

t_BackMainMenuNeedHideFrame = {
  "MItemTipsFrame",
  "GameTipsFrame",
  "NickModifyFrame",
  "ChatInputFrame",
  "ChatContentFrame",
  "RoomUIFrame",
  "FriendUIFrame",
  "ActivityFrame",
  "GameRewardFrame",
  "TaskTrackFrame",
  "HomeChestFrame",
  "OverLookArrowFrame",
  "LettersFrame",
  "CameraFrame",
  "SpectatorFrame",
  "SpectatorPlayerName",
  "EncryptFrame",
  "VideoHandleFrame",
  "VideoRecordStringFrame"
}

function MainMenuBtn_OnClick()
  GetInst("OverseaGuideMgr"):ClearLastTime()
  if IsNewbieWorld(gCurrentSelectWorldId) then
    GetInst("OverseaGuideMgr"):ReportCurStepData("Quit_guide", 2)
    GetInst("OverseaGuideMgr"):QuiteGuideMap()
  end
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:IsGuiding() then
    guideControl:ExitGuide()
  end
  if GetInst("MiniUIManager"):IsShown("BotConversationsFrameAutoGen") then
    GetInst("MiniUIManager"):HideUI("BotConversationsFrameAutoGen")
  end
  threadpool:work(function()
    if GetInst("UploadMapMgr") and GetInst("UploadMapMgr"):EnableAutoUploadWhenExit() then
      GetInst("UploadMapMgr"):LoadUnLoadMapList()
      if GetInst("UploadMapMgr"):IsSupportAutoUpdateWhenEnter() then
        GetInst("UploadMapMgr"):StartAutoUploadMapInGame()
      else
        DebugUploadMap("\229\133\179\233\151\173\233\128\128\229\135\186\230\184\184\230\136\143\232\135\170\229\138\168\228\184\138\228\188\160")
      end
    end
    doExitGame()
  end)
end

function doExitGame()
  print("doExitGame \233\128\128\229\135\186\230\184\184\230\136\143")
  GetInst("BattleEndFriendListGData"):CacheGamePlayMates()
  if getglobal("AdventureGuideFrame"):IsShown() then
    getglobal("AdventureGuideFrame"):Hide()
  end
  if HasUIFrame("ConcelHUDFrame") then
    getglobal("ConcelHUDFrame"):Hide()
  end
  GetInst("MiniUIManager"):CloseUI("GameSettlementAutoGen", true)
  local worldDesc = AccountManager:getCurWorldDesc()
  local ownMap = 0
  if worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
    ownMap = 1
  end
  local cid = 0
  if worldDesc then
    if worldDesc.fromowid and 0 < worldDesc.fromowid then
      cid = tostring(worldDesc.fromowid)
    elseif worldDesc.owid and 0 < worldDesc.owid then
      cid = tostring(worldDesc.owid)
    elseif worldDesc.wid and 0 < worldDesc.wid then
      cid = tostring(worldDesc.wid)
    elseif worldDesc.map_type then
      cid = worldDesc.map_type
    end
  end
  if isEducationalVersion and not GetClientInfo():isPC() then
    if MCodeMgr then
      local tParam = {0, "go_home"}
      MCodeMgr:miniCodeCallBack(-1001, JSON:encode(tParam))
      getglobal("SetMenuFrame"):Hide()
    end
    return
  end
  local firstMapId = getkv("firstMapId", "statisticsDataFile")
  if CurWorld and CurWorld:getOWID() == NewbieWorldId then
    GuideSkipConfirm()
    statisticsGameEventNew(963, GetClientInfo():getDeviceID()(), 2, not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    IsSkipFromGuideOrFirstMap = true
  else
    if firstMapId and firstMapId == CurWorld:getOWID() then
      if not getkv("alreadyUp963", "statisticsDataFile") then
        statisticsGameEventNew(963, GetClientInfo():getDeviceID()(), 1, not (not IsFirstEnterNoviceGuide or enterGuideAgain) and 1 or 2, GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
        StatisticsTools:send(true, true)
        setkv("alreadyUp963", true, "statisticsDataFile")
      end
      IsSkipFromGuideOrFirstMap = true
    else
      IsSkipFromGuideOrFirstMap = false
    end
    g_IsFirstOpenDeveloperStore = true
    g_IsFirstOpenDeveloperstash = true
    if GetRecordPkgManager():isRecordPlaying() then
      GoToMainMenu()
      return
    end
    print("MainMenuBtn_OnClick", IsRoomOwner())
    if IsRoomOwner() then
      getglobal("SetMenuFrame"):Hide()
      MessageBox(5, GetS(220))
      getglobal("MessageBoxFrame"):SetClientString("\228\184\187\230\156\186\229\133\179\233\151\173\230\136\191\233\151\180")
      ExistGameReport("view")
    elseif not IsCommended then
      getglobal("SetMenuFrame"):Hide()
      if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() and IsRoomOwner() then
        AccountManager:sendToClientKickInfo(2)
      end
      GoToMainMenu()
      OpenEndGamePlayMateList()
      ExistGameReport("view")
    elseif MapRewardClass:GetAuthorUin() ~= AccountManager:getUin() and MapRewardClass:IsOpen() and MapRewardClass:GetRewardState() == 0 then
      getglobal("SetMenuFrame"):Hide()
      MessageBox(33, GetS(21786), nil, nil, true, nil, true)
      getglobal("MessageBoxFrame"):SetClientString("\230\148\175\230\140\129\228\184\128\228\184\139")
      ExistGameReport("view")
    else
      ExistGameReport("click")
      GoToMainMenu()
      OpenEndGamePlayMateList()
      local guideStep = GetGuideStep()
      if true then
        repeat
          do break end -- pseudo-goto
          EnterMainMenuInfo.DelNoviceMap = true
          SetEnterMainMenuBy("NewbieWorld")
          SetGuideStep(3)
        until true
      else
        gb_delayshowPopularRecommendMap_survival_map = true
      end
    end
  end
  if GetFromSocialMapFlag() then
    SetEnterMainMenuBy("")
    local ctrl = GetInst("MiniUIManager"):GetCtrl("CommonCompetition")
    if ctrl then
      print("logSocialHall doExitGame \229\136\164\230\150\173\230\152\175\231\164\190\228\186\164\229\164\167\229\142\133\229\156\176\229\155\190\239\188\140\229\133\179\233\151\173\233\128\154\231\148\168\232\181\155\228\186\139\233\161\181\233\157\162")
      ctrl:Btn_ClosePvpUI()
    else
      print("logSocialHall doExitGame \233\128\154\231\148\168\232\181\155\228\186\139\233\161\181\233\157\162\229\183\178\229\133\179\233\151\173")
    end
    SetFromSocialMapFlag(false)
  end
  standReportEvent("1003", "SETTING_POPUP", "ExitgameButton", "click")
end

function OpenEndGamePlayMateList(delayTime, reportName)
  if not check_apiid_ver_conditions(ns_data.business_def.battle_end_playmate_list) or GetInst("BattleEndFriendListGData"):GetNotFriendNum() == 0 then
    return
  end
  local objName = "BattleEndFriendList"
  local pkgPath = "miniui/miniworld/UIBattleEndFriendList"
  local uiName = "BattleEndFriendListAutoGen"
  local adaptScreenType = true
  reportName = reportName or "\231\166\187\229\188\128\230\184\184\230\136\143"
  if delayTime then
    threadpool:delay(delayTime, function()
      GetInst("MiniUIManager"):OpenUI(objName, pkgPath, uiName, {reportStandby1 = reportName, isFullScreen = adaptScreenType})
    end)
  else
    GetInst("MiniUIManager"):OpenUI(objName, pkgPath, uiName, {reportStandby1 = reportName, isFullScreen = adaptScreenType})
  end
end

function GoToMainMenu()
  gSetHideExitUIFlag(0)
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    SafeCallFunc(function()
      local evtTb = {
        cid = G_GetFromMapid(),
        standby1 = EnterSurviveGameInfo.StatisticsData.EnterTime,
        standby2 = ClientCurGame:getNumPlayerBriefInfo() + 1,
        standby3 = SurviveGame_GetCacheData("SocialWorldPlayerNum") or 0
      }
      local allCount, channles = GetInst("SocialHallDataMgr"):GetSendChatData()
      evtTb.standby4 = allCount
      evtTb.standby5 = table.concat(channles, "|")
      standReportEvent(1003, "SOCIA_HALL_TOP", "GameExit", "view", evtTb)
    end)
  end
  SpamPreventionPresenter:requestClearSettings()
  if CurWorld then
    if not AccountManager:isOWSnapLocked(CurWorld:getOWID()) then
      Snapshot:saveCurSnapshot(99)
    end
    ns_LongTimeShareMap.set_play_time(CurWorld:getOWID())
    if GetIWorldConfig():getGameData("hideui") ~= 0 then
      UnhideAllUI()
    end
  end
  SandboxLua.eventDispatcher:Emit(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", MNSandbox.SandboxContext():SetData_Number("code", 0))
  HideUI2GoMainMenu()
  ClearInstanceData()
  ClearMultiLangEdit()
  HideVehicleTips()
  if AccountManager:getMultiPlayer() == 0 then
    if IsInHomeLandMap and IsInHomeLandMap() and EnterMainMenuInfo.EnterMainMenuBy ~= "HomeLand" then
      SetEnterMainMenuBy("")
    end
  elseif IsInHomeLandMap and IsInHomeLandMap() then
    if EnterMainMenuInfo.EnterMainMenuBy ~= "HomeLand" then
      SetEnterMainMenuBy("")
    end
  elseif EnterMainMenuInfo.EnterMainMenuBy ~= "recentlyOpenedWorldRoomEnter" and EnterMainMenuInfo.EnterMainMenuBy ~= "FromMiniWorksStartMulitRoom" and EnterMainMenuInfo.EnterMainMenuBy ~= "standalone" and EnterMainMenuInfo.EnterMainMenuBy ~= "Friends" then
    if EnterMainMenuInfo.EnterMainMenuBy == "h5BackHome" then
      SetEnterMainMenuBy("")
    else
      SetEnterMainMenuBy("multiplayer")
    end
    if RoomFrameSetOpenRoomShowPingNum then
      RoomFrameSetOpenRoomShowPingNum(0)
    end
    if CreateRoomSetStartGameNum then
      CreateRoomSetStartGameNum(0)
    end
  end
  CheckGamesEvent()
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
  ReportChatCon:ResetUinBlacklist()
  getglobal("SetMenuFrame"):Hide()
  Lite:InterceptFunctionsOutsideOnlineRoom()
  if GetInst("UIManager"):GetCtrl("AccountGameMode", "uiCtrlOpenList") then
    GetInst("UIManager"):GetCtrl("AccountGameMode"):Refresh()
  end
  if GetInst("UIManager"):GetCtrl("MapEdit", "uiCtrlOpenList") then
    GetInst("UIManager"):GetCtrl("MapEdit"):CloseBtnClicked()
  else
    MapEditExitAllState()
    if MapEditManager and MapEditManager.ClearCopyBlocks then
      MapEditManager:ClearCopyBlocks()
    end
  end
  ModsLib_OnLeave()
  MyModsEditorFrame_OnLeave()
  if GetInst("UIManager"):GetCtrl("CloudServerReportingSys", "uiCtrlCloseList") then
    GetInst("UIManager"):GetCtrl("CloudServerReportingSys"):CleanData()
  end
  GetInst("MiniUIGuideMgr"):CheckEntrance("Exit")
end

function ExistGameReport(eventType)
  local cid = "0"
  if DeveloperFromOwid then
    cid = DeveloperFromOwid
  elseif standReportGameExitParam and standReportGameExitParam.cid then
    cid = standReportGameExitParam.cid
  end
  if not standReportGameExitParam then
    standReportGameExitParam = {}
  end
  standReportGameExitParam.cid = cid
  local sceneid = "1003"
  local cardid = "MINI_GAMEOPEN_GAME_1"
  local compid = "Exit"
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    standReportEvent(sceneid, cardid, compid, eventType, {
      cid = tostring(cid)
    })
  else
    cardid = "MINI_GAMEROOM_GAME_1"
    compid = "Exit"
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "Exit", eventType, {
        cid = tostring(cid)
      })
    elseif not IsStandAloneMode() then
      standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "Exit", eventType, {
        cid = tostring(cid)
      })
    end
  end
  if eventType == "click" or eventType == "view" then
    standReportGameExitParam = standReportGameExitParam or {}
    standReportGameExitParam.sceneid = sceneid
    standReportGameExitParam.cardid = cardid
    standReportGameExitParam.compid = compid
    if eventType == "click" then
      local data = {
        scene_id = sceneid,
        card_id = cardid,
        comp_id = compid,
        event_code = eventType
      }
      GetInst("ReportPathMgr"):SetJoinOrLeaveCloudServerData(data)
    end
  end
  if DeathFrameChangeDeathClick then
    DeathFrameChangeDeathClick(4)
  end
end

function HideNoviceGuideUI()
  getglobal("TaskFrame"):Hide()
  getglobal("GuideOperateFrame"):Hide()
  getglobal("NoviceStoryFrame"):Hide()
  getglobal("TaskGetEffectFrame"):Hide()
  getglobal("BlackBorderFrame"):Hide()
  getglobal("GuideHollowShade"):Hide()
  getglobal("GuideTargetFrame"):Hide()
  getglobal("PCGuideOperateFrame"):Hide()
  getglobal("PCInstructionsFrame"):Hide()
  getglobal("NoviceGuideEndFrame"):Hide()
end

function HideUI2GoMainMenu()
  if CurWorld and CurWorld:getOWID() == NewbieWorldId then
    HideNoviceGuideUI()
  end
  for i = 1, #t_BackMainMenuNeedHideFrame do
    local frame = getglobal(t_BackMainMenuNeedHideFrame[i])
    if frame and frame:IsShown() then
      frame:Hide()
    end
  end
  HideAllFrame(nil, false)
end

function GameEndBtn_OnClick()
  if ClientCurGame and ClientCurGame:isInGame() then
    if IsRoomOwner() then
      getglobal("SetMenuFrame"):Hide()
      MessageBox(5, GetS(221))
      getglobal("MessageBoxFrame"):SetClientString("\228\184\187\230\156\186\233\128\128\229\135\186\230\184\184\230\136\143")
    else
      SetOutGameConfirm(2)
    end
  else
    SetOutGameConfirm(2)
  end
end

function GameContinueBtn_OnClick()
  getglobal("SetMenuFrame"):Hide()
  if ClientCurGame and ClientCurGame:isInGame() then
    standReportEvent("1003", "SETTING_POPUP", "ReturngameButton", "click")
  end
end

function Garry_Test()
  local is_debug = LuaInterface and LuaInterface:isdebug() or false
  if not is_debug then
    return
  end
end

function FeedBackBtn_OnClick()
  CustomerServiceSDK:FeedBackBtn_Click()
  standReportEvent("29", "tech_login_page", "contact", "click")
  standReportEvent("1003", "SETTING_POPUP", "FeedbackButton", "click")
end

function GameExit()
  HeadCtrl:removeAvatarHeadUpdateTimer()
  if ClassList.TriggerMapInteractiveInterFace then
    GetInst("TriggerMapInteractiveInterFace"):LeveGameGame()
  end
  if ClassList.NewDeveloperStoreInterface then
    GetInst("NewDeveloperStoreInterface"):LeveaGame()
  end
  check_global_timed_event()
  if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() and AccountManager and AccountManager.isOWSnapLocked and not AccountManager:isOWSnapLocked(CurWorld:getOWID()) and Snapshot and Snapshot.saveCurSnapshot then
    Snapshot:saveCurSnapshot(99)
  end
  setkv("works_search", mapservice.searchRecordMap)
  getglobal("SetMenuFrame"):Hide()
  if GetInst("MiniUIManager"):GetCtrl("ExitGameMenu") then
    GetInst("MiniUIManager"):GetCtrl("ExitGameMenu"):CloseClick()
  end
  if DeleteResourceCenterDownLoadTmpDir then
    DeleteResourceCenterDownLoadTmpDir()
  end
  if DeleteSnapshotTmpDir then
    DeleteSnapshotTmpDir()
  end
  if AccountGameModeClass and AccountGameModeClass.ReportOffLine then
    AccountGameModeClass:ReportOffLine(true)
  end
  if LobbyMusicPlayer then
    LobbyMusicPlayer:StopPlay()
  end
  if UIEditorDef then
    UIEditorDef:GameExit()
  end
  GetInst("UGCCommon"):GameExit()
  GetClientApp():GameExit()
end

function ScreenShotFrame_OnClick()
  if sa_ImagePackerManager:HasCover(CurWorld:getOWID()) then
    MessageBox(28, GetS(25769), function(btn)
      if btn == "left" then
        GameSnapshot()
        GetMusicManager():PlaySound2D("sounds/ui/button/camera.ogg", 1)
        sa_ImagePackerManager:ScreenShot(CurWorld:getOWID())
      elseif btn == "right" then
      end
    end)
  else
    GameSnapshot()
    GetMusicManager():PlaySound2D("sounds/ui/button/camera.ogg", 1)
  end
end

function RecordSwitchBtn_OnClick(...)
  Log("RecordSwitchBtn_OnClick:")
  local stopTexture = getglobal("GongNengFrameStartRecordBtnStop")
  local startTexture = getglobal("GongNengFrameStartRecordBtnStart")
  local bkgTexture = getglobal("GongNengFrameStartRecordBtnBk")
  local timeRecord = getglobal("GongNengFrameStartRecordBtnRecordTime")
  local state = AccountManager:getCurWorldRecordButton()
  local index = 0
  local btn = getglobal("GongNengFrameStartRecordBtn")
  if state == true then
    if stopTexture:IsShown() then
      VideoRecordStop()
    end
    AccountManager:setCurWorldRecordButton(false)
    index = 0
    ShowGameTips(GetS(7537))
  else
    AccountManager:setCurWorldRecordButton(true)
    index = 1
    ShowGameTips(GetS(7538))
  end
  if index == 0 then
    statisticsGameEvent(40004, "%d", 0)
  end
  ShowVideoRecordBtn()
  RefreshLobbyMiniBaseDrainageBt()
end

g_TriggerDebugBtnEventManager = {
  define = {
    roomMode = 1,
    roomModeEnum = {"single", "multi"}
  },
  converBtn_OnClick = function(self)
    print("g_TriggerDebugBtnEventManager:")
    local debugOnOff = ScriptSupportDebug:getDebugOnOff()
    self.define.roomMode = 1
    local bNeedReport = false
    local key = "TriggerDebugBtnClick"
    local cache = getkv(key) or {
      timestamp = os.time(),
      count = 0
    }
    print("old cache:")
    print(cache)
    if debugOnOff then
      cache.count = cache.count or 0
      cache.count = cache.count + 1
      if cache.count <= 0 then
        cache.count = 1
      end
      if cache.count % 5 == 1 then
        bNeedReport = true
      end
    end
    if debugOnOff and bNeedReport then
      print("report:52017:")
      statisticsGameEvent(52017)
      cache.timestamp = os.time()
    end
    print("new cache:")
    print(cache)
    setkv(key, cache)
  end
}

function ChangeGameModeBtn_OnClick()
  local preGameMode = WorldMgr:getGameMode()
  local _isTempMap = SetMenuFrame_CanAsTempCreate(CurWorld:getOWID())
  if this and this.GetName and this:GetName() == "SetMenuFrameLeftSetFrameChangeGameModeBtn" and this.GetClientString and this:GetClientString() and this:GetClientString() ~= "" then
    standReportEvent("1003", "MINI_QUIT_MANU", this:GetClientString(), "click", G_GetGameStandReportDataA())
  end
  if _isTempMap then
    local _owid = CurWorld:getOWID()
    local worlddesc = AccountManager:getMyWorldList():findWorldDesc(_owid)
    if worlddesc then
      GetInst("TempMapInterface"):statisticsUseTempBegin(1, worlddesc.gwid, worlddesc.pwid, worlddesc.fromowid)
    end
    
    local function callback(wid, wid2, ts, sign)
      EnterMainMenuInfo.CreateTempMapInGameOwid = _owid
      EnterMainMenuInfo.CreateTempMapInGameNewWid = wid2
      EnterMainMenuInfo.ts = ts
      EnterMainMenuInfo.sign = sign
      GoToMainMenu()
    end
    
    GetInst("TempMapInterface"):CheckCreateTempCondition(_owid, callback)
    return
  end
  if CurWorld:isCreateRunMode() and CurMainPlayer:getSneaking() then
    CurMainPlayer:setSneaking(false)
    getglobal("PlayMainFrameSneak"):DisChecked()
    BPReportSneaking(false)
  end
  if CurWorld:isCreativeMode() and CurMainPlayer:isFlying() then
    CurMainPlayer:setFlying(false)
    getglobal("PlayMainFrameFly"):DisChecked()
  end
  CurMainPlayer:closeContainer()
  ClientCurGame:changePlayerTeam(AccountManager:getUin(), 0)
  CurMainPlayer:changeGameMode(if_open_scene_fallback())
  if CurWorld:isGodMode() then
    LoadCreateBackpackDef()
  end
  if CurWorld:isGameMakerRunMode() then
    if CurMainPlayer:getCurToolID() == ITEM_COLORED_GUN or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG_SMALL then
      local curOpId = 0
      local val = 0
      curOpId, val = CurWorld:getRuleOptionID(33, curOpId, val)
      if val ~= 0 and CurMainPlayer:getTeam() ~= 0 then
        CurMainPlayer:setSelectedColor(GetTeamColor(CurMainPlayer:getTeam()))
        SetGunMagazine(0, 0)
      end
    end
    g_TriggerDebugBtnEventManager:converBtn_OnClick()
  end
  local hp = MainPlayerAttrib:getHP()
  if CurWorld:isGodMode() and 0 > MainPlayerAttrib:getHP() then
    print("kekeke ChangeGameMode revive")
    ClientCurGame:getMainPlayer():revive(0)
  else
    print("kekeke ChangeGameMode revive hp:" .. hp)
  end
  getglobal("SetMenuFrame"):Hide()
  if getglobal("BattleCountDownFrame"):IsShown() then
    getglobal("BattleCountDownFrame"):Hide()
  end
  UpdateAdvert25Btn()
  if GetInst("QQMusicTriggerManager") then
    GetInst("QQMusicTriggerManager"):StopQQMusic()
  end
  if CurWorld:isGameMakerRunMode() and GetInst("MiniClubPlayerManager") then
    GetInst("MiniClubPlayerManager"):QuitUI()
  end
  if WorldMgr:getGameMode() ~= preGameMode and not HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorldById", G_GetFromMapid()) then
    if preGameMode == g_WorldType.OWTYPE_CREATE then
      if WorldMgr:getGameMode() == g_WorldType.OWTYPE_CREATE_RUNGAME then
        GetInst("ReportGameDataManager"):SetGameSwitchParamStandby1(GetInst("ReportGameDataManager"):GetGameChangeModeDefine().creativeToAdventure)
      end
    elseif preGameMode == g_WorldType.OWTYPE_CREATE_RUNGAME then
      if WorldMgr:getGameMode() == g_WorldType.OWTYPE_CREATE then
        GetInst("ReportGameDataManager"):SetGameSwitchParamStandby1(GetInst("ReportGameDataManager"):GetGameChangeModeDefine().adventureToCreative)
      end
    elseif preGameMode == g_WorldType.OWTYPE_GAMEMAKER then
      if WorldMgr:getGameMode() == g_WorldType.OWTYPE_GAMEMAKER_RUN then
        GetInst("ReportGameDataManager"):SetGameSwitchParamStandby1(GetInst("ReportGameDataManager"):GetGameChangeModeDefine().developEditToPlay)
      end
    elseif preGameMode == g_WorldType.OWTYPE_GAMEMAKER_RUN and WorldMgr:getGameMode() == g_WorldType.OWTYPE_GAMEMAKER then
      GetInst("ReportGameDataManager"):SetGameSwitchParamStandby1(GetInst("ReportGameDataManager"):GetGameChangeModeDefine().developPlayToEdit)
    end
    ReportGamSwitchCall()
  end
  if IsUGCEditMode() then
    local oid = "Turnedit"
    if CurWorld:isGameMakerRunMode() then
      oid = "Turnplay"
    end
    GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_SCENE", oid, "click")
  end
end

function ChangePublicBtn_OnClick()
  local publicType = RoomInteractiveData.RoomInfoMgr:GetRoomInfoParam("publicType")
  if publicType == 0 then
    RoomUIFrames_HostSetPublicType(1)
  else
    RoomUIFrames_HostSetPublicType(0)
  end
  SetMenuFrame_RefreshChangePublicBtn()
end

function CreateSecCloudBtn_OnClick()
  local fromowid = G_GetFromMapid()
  if GetInst("RoomService"):CheckMapSupportQuickupRent(fromowid) then
    GetInst("ExitGameMenuInterface"):SetMapInfo(fromowid)
    GetInst("ExitGameMenuInterface"):StartCreateCloud()
    getglobal("SetMenuFrame"):Hide()
  end
end

local isClassical = false

function GetIsClassical()
  return isClassical
end

function HUDBtn_OnClick()
  AccelKey_HideUIToggle()
  if GetIWorldConfig():getGameData("hideui") == 1 then
    if HasUIFrame("ConcelHUDFrame") then
      getglobal("ConcelHUDFrame"):Show()
    end
    getglobal("SetMenuFrame"):Hide()
    if not getkv("HUDState") or getkv("HUDState") == 0 then
      getglobal("HUDTipsFrame"):Show()
    else
      HideExitAndSettingBtnEffect()
    end
    standReportEvent("1003", "HUDOff", "", "click")
    if 0 < GetIWorldConfig():getGameData("classical") then
      isClassical = true
      GetIWorldConfig():setGameData("classical", 0)
      GetIWorldConfig():setGameData("rocker", 1)
    end
  else
    getglobal("ConcelHUDFrameSettingBtn"):Hide()
    getglobal("ConcelHUDFrame"):Hide()
    getglobal("SetMenuFrameLeftSetFrameHUDBtnOpen"):Show()
    standReportEvent("1003", "HUDOn", "", "click")
    if isClassical then
      GetIWorldConfig():setGameData("classical", 1)
      GetIWorldConfig():setGameData("rocker", 0)
    end
  end
end

function HUDCenterBtn_OnClick()
  getglobal("HUDTipsFrame"):Hide()
  HideExitAndSettingBtnEffect()
end

function HideExitAndSettingBtnEffect()
  local showFrame = getglobal("ConcelHUDFrameSettingBtn")
  local shareBtn = getglobal("UIHideFrameScreenshotBtn")
  local exitBtn = getglobal("UIHideFrameExitBtn")
  local alpha = 1
  while true do
    if alpha < 0 or alpha == 0 then
      if showFrame then
        showFrame:Hide()
      end
      break
    end
    if GetClientInfo():isPC() then
      if showFrame then
        showFrame:SetBlendAlpha(alpha)
      end
    else
      shareBtn:SetBlendAlpha(alpha)
      exitBtn:SetBlendAlpha(alpha)
    end
    alpha = alpha - 0.1
    threadpool:wait(0.1)
  end
end

function HUDTickBtn_OnClick()
  local tick = getglobal("HUDTipsFrameTipsBtnTick")
  if tick:IsShown() then
    tick:Hide()
    setkv("HUDState", 0)
  else
    tick:Show()
    setkv("HUDState", 1)
  end
end

function InGameCreateRoomBtn_Show()
  if IsArchiveMapCollaborationMode() then
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtnName"):SetText(GetS(25825))
  else
    getglobal("SetMenuFrameLeftSetFrameCreateRoomBtnName"):SetText(GetS(3795))
  end
end

function InGameCreateRoomBtn_OnClick()
  if IsStandAloneMode() then
    return
  end
  if IsArchiveMapCollaborationMode() then
    if CollaborationModeIllegalReportTime and AccountManager:getSvrTime() < CollaborationModeIllegalReportTime then
      ShowGameTipsWithoutFilter(GetS(25824, os.date("%Y-%m-%d %H:%M", CollaborationModeIllegalReportTime)), 3)
      return
    end
    if ns_data.IsGameFunctionProhibited("cr", 25824, 25824) then
      return
    end
    FastOnlineWID = CurWorld:getOWID()
    local rptTb = {
      cid = FastOnlineWID,
      sceneid = "1003",
      cardid = "MINI_QUIT_MANU",
      compid = "Friendplay"
    }
    pcall(function()
      local worldDesc = AccountManager:findWorldDesc(FastOnlineWID)
      local standby1 = ""
      if worldDesc ~= nil then
        standby1 = tostring(isMapOwner(worldDesc))
        standby1 = standby1 .. "3"
        standby1 = standby1 .. tostring(getMapWorldType(worldDesc))
      end
      rptTb.standby1 = standby1
    end)
    standReportGameExitParam = table.clone(rptTb)
    InsertStandReportGameOpenParamArg(rptTb)
    standReportEvent("1003", "MINI_QUIT_MANU", "Friendplay", "click", {cid = FastOnlineWID})
    
    local function callback(flag, data)
      if flag == "right" then
        if getglobal("LoadLoopFrame"):IsShown() then
          return
        end
        if setReportParamsCache then
          print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[InGameCreateRoomBtn_OnClick]", g_stat_game_src.multi_create_from_gamesetting2)
          setReportParamsCache("1003", "SETTING_POPUP", "SETTING_POPUP_QUICK_GAME", g_stat_game_src.multi_create_from_gamesetting2)
        end
        if AccountManager:loginRoomServer(false) then
          threadpool:wait(0.1)
          ShowLoadLoopFrame(true, "file:setting -- func:InGameCreateRoomBtn_OnClick")
          IsLanRoom = false
          IsCreatingColloborationModeRoom = true
          OpenRoom()
          getglobal("ActionLibraryFrame"):Hide()
          getglobal("CharacterActionFrame"):Hide()
        else
        end
      end
    end
    
    MessageBox(31, GetS(25821), callback, nil)
  else
    if ns_data.IsGameFunctionProhibited("r", 10572, 10592) then
      return
    end
    SetCreateRoomEntrace(1)
    FastOnlineWID = CurWorld:getOWID()
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(FastOnlineWID)
    if mapIsBreakLaw == 1 then
      ShowGameTips(GetS(10562), 3)
      return
    elseif mapIsBreakLaw == 2 then
      ShowGameTips(GetS(3633), 3)
      return
    end
    if setReportParamsCache then
      print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[InGameCreateRoomBtn_OnClick]", g_stat_game_src.multi_create_from_gamesetting)
      setReportParamsCache("1003", "SETTING_POPUP", "SETTING_POPUP_QUICK_GAME", g_stat_game_src.multi_create_from_gamesetting)
    end
    MultiplayerLobbyFrameRoom()
    getglobal("ActionLibraryFrame"):Hide()
    getglobal("CharacterActionFrame"):Hide()
  end
  if GetInst("MiniUIGuideMgr") then
    GetInst("MiniUIGuideMgr"):SkipCurGuideStep({
      SceneId = EGuideScene.MultiLobby
    })
  end
end

local FeedBackTex = ""

function FeedBackFrameCloseBtn_OnClick()
  getglobal("FeedBackFrame"):Hide()
end

function FeedBackFrameSubmitBtn_OnClick()
  local text = getglobal("FeedBackFrameTextEdit"):GetText()
  if text == "" then
    ShowGameTips(GetS(663), 3)
    return
  end
  local qq = getglobal("FeedBackFrameQQEdit"):GetText()
  local phoneNum = getglobal("FeedBackFramePhoneNumEdit"):GetText()
  AccountManager:initHistoryData()
  if 3 <= AccountManager:getFeedBack() then
    ShowGameTips(GetS(662), 3)
  elseif AccountManager:requestFeedBackReq(text, qq, phoneNum) then
    ShowGameTips(GetS(664), 3)
    ClearFeedBack()
    AccountManager:addFeedBack()
    getglobal("FeedBackFrame"):Hide()
  else
    ShowGameTips(GetS(665), 3)
  end
end

function ClearFeedBack()
  getglobal("FeedBackFrameQQEdit"):Clear()
  getglobal("FeedBackFramePhoneNumEdit"):Clear()
  getglobal("FeedBackFrameTextEdit"):Clear()
  FeedBackTex = ""
end

function FeedBackFrame_OnLoad()
  getglobal("FeedBackFrameContent"):SetText(GetS(656), 150, 161, 157)
end

function FeedBackFrame_OnShow()
  local text = getglobal("FeedBackFrameTextEdit"):GetText()
  if text == "" then
    getglobal("FeedBackFrameContent"):Show()
  else
    getglobal("FeedBackFrameContent"):Hide()
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    Log("FeedBackFrame_OnShow setOperateUI(true)")
    if not getglobal("FeedBackFrame"):IsReshow() then
      ClientCurGame:setOperateUI(true)
    end
  end
  if isAbroadEvn() then
    FeedBackFrameShowEmail()
  end
  ClientCurGame:setInSetting(true)
end

function FeedBackFrameShowEmail()
  local QQIcon = getglobal("FeedBackFrameQQIcon")
  local QQBkg = getglobal("FeedBackFrameQQBkg")
  local QQEdit = getglobal("FeedBackFrameQQEdit")
  local PhoneIcon = getglobal("FeedBackFramePhoneIcon")
  local PhoneBkg = getglobal("FeedBackFramePhoneNumBkg")
  local PhoneEdit = getglobal("FeedBackFramePhoneNumEdit")
  local EmailIcon = getglobal("FeedBackFrameEmailIcon")
  local EmailBkg = getglobal("FeedBackFrameEmailBkg")
  local EmailEdit = getglobal("FeedBackFrameEmailEdit")
  QQIcon:Hide()
  QQBkg:Hide()
  QQEdit:Hide()
  PhoneIcon:Hide()
  PhoneBkg:Hide()
  PhoneEdit:Hide()
  EmailIcon:Show()
  EmailBkg:Show()
  EmailEdit:Show()
end

function FeedBackFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() then
    Log("FeedBackFrame_OnHide setOperateUI(false)")
    if not getglobal("FeedBackFrame"):IsRehide() then
      ClientCurGame:setOperateUI(false)
    end
  end
  ClientCurGame:setInSetting(false)
end

function FeedBackTextEdit_OnFocusLost()
  local text = ReplaceFilterString(this:GetText())
  this:SetText(text)
  if text == "" then
    getglobal("FeedBackFrameContent"):Show()
  else
    getglobal("FeedBackFrameContent"):Hide()
  end
end

function FeedBackTextEdit_OnFocusGained()
  getglobal("FeedBackFrameContent"):Hide()
end

function FeedBackTextEdit_OnTabPressed()
  if isAbroadEvn() then
    SetCurEditBox("FeedBackFrameEmailEdit")
  else
    SetCurEditBox("FeedBackFrameQQEdit")
  end
end

function FeedBackFrameQQEdit_OnTabPressed()
  SetCurEditBox("FeedBackFramePhoneNumEdit")
end

function FeedBackFramePhoneNumEdit_OnTabPressed()
  SetCurEditBox("FeedBackFrameTextEdit")
end

function FeedBackFrameEmailEdit_OnTabPressed()
  SetCurEditBox("FeedBackFrameTextEdit")
end

function CalculateRotateOffset(offsetX, offsetY, angle)
  local rotateOffsetX = offsetX * math.cos(math.rad(angle)) - offsetY * math.sin(math.rad(angle))
  local rotateOffsetY = offsetX * math.sin(math.rad(angle)) - offsetY * math.cos(math.rad(angle))
  return keepTwoDecimalPlaces(rotateOffsetX), keepTwoDecimalPlaces(rotateOffsetY)
end

function keepTwoDecimalPlaces(decimal)
  decimal = decimal * 10
  if decimal % 10 >= 5 then
    decimal = math.ceil(decimal)
  else
    decimal = math.floor(decimal)
  end
  local temp1, temp2
  temp1, temp2 = math.modf(decimal / 10)
  if 0 < decimal and 0.5 <= temp2 then
    temp1 = temp1 + 1
  elseif temp2 <= -0.5 then
    temp1 = temp1 - 1
  end
  return temp1
end

local function SetGameModeRuleSwitchState(ruleId, state)
  local switchName
  if ruleId == GMRULE_SHOW_DAMAGE then
    switchName = "GameSetFrameBaseLayersScrollDamageSwitch"
  elseif ruleId == GMRULE_SHOW_BLOOD_BAR then
    switchName = "GameSetFrameBaseLayersScrollBloodSwitch"
  end
  if CurWorld ~= nil and CurWorld:isGameMakerRunMode() then
    local optionId, val = 0, 0
    optionId, val = CurWorld:getRuleOptionID(ruleId, optionId, val)
    if ruleId == GMRULE_SHOW_DAMAGE then
      if val == 0 then
        if state then
          ShowGameTips(GetS(34255), 3)
        end
        SetSwitchBtnState(switchName, 0)
        return
      end
    elseif val == 2 then
      if state then
        ShowGameTips(GetS(34257), 3)
      end
      SetSwitchBtnState(switchName, 0)
      return
    end
  end
  if state then
    if ruleId == GMRULE_SHOW_DAMAGE then
      GetIWorldConfig():setGameData("damageswitch", state)
    else
      GetIWorldConfig():setGameData("bloodswitch", state)
    end
  elseif ruleId == GMRULE_SHOW_DAMAGE then
    SetSwitchBtnState(switchName, GetIWorldConfig():getGameData("damageswitch"))
  else
    SetSwitchBtnState(switchName, GetIWorldConfig():getGameData("bloodswitch"))
  end
end

local SwitchBtn_OnMouseUp_Listeners = {}

function SwitchBtn_RegMouseDownListen(switchName, cb)
  if switchName and "function" == type(cb) then
    SwitchBtn_OnMouseUp_Listeners[switchName] = cb
  end
end

function SwitchBtn_UnRegMouseDownListen(switchName)
  if switchName then
    SwitchBtn_OnMouseUp_Listeners[switchName] = nil
  end
end

local Player_Max_Num = 40

function SwitchBtn_OnMouseUp()
  local switchName = this:GetName()
  local state = 0
  local bkg = getglobal(this:GetName() .. "Bkg")
  local point = getglobal(switchName .. "Point")
  local treetitle = getglobal("GameSetFrameAdvancedLayersScrollTreeTitle")
  local radarSteeringWarning = getglobal("GameSetFrameControlRadarSteeringWarning")
  if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
    state = 0
  else
    state = 1
  end
  if string.find(switchName, "AllMuteSwitch") then
    return
  end
  if string.find(switchName, "GroupAutoIntoSwitch") then
    local stiem = AccountManager:getSvrTime()
    if stiem - GetChatModel():GetClickAutoIntoTime() > 5 then
      local isOpen = 0
      if friendservice.isOpenAutoEnterGroup == 1 then
        isOpen = 0
      else
        isOpen = 1
      end
      GetChatModel():SetClickAutoIntoTime(stiem)
      if friendservice.isOpenAutoEnterGroup == 0 then
        MessageBox(5, GetS(31030), function(btn)
          if btn == "left" then
            isOpen = 1
            SetSwitchBtnState(switchName, state)
            ReqOpenAutoEnterToGroup(isOpen)
            GetIWorldConfig():setGameData("AutoAddGroup", isOpen)
          end
        end)
      else
        isOpen = 0
        SetSwitchBtnState(switchName, state)
        ReqOpenAutoEnterToGroup(isOpen)
        GetIWorldConfig():setGameData("AutoAddGroup", isOpen)
      end
    else
      ShowGameTipsWithoutFilter(GetS(31028))
    end
    return
  end
  if string.find(switchName, "AuthoritySwitch") then
    local stiem = AccountManager:getSvrTime()
    if GetChatModel():GetGroupManageFrameType() == 1 or 5 < stiem - GetChatModel():GetClickAllowedInviteTime() then
      local groupdata
      local gFrameType = GetChatModel():GetGroupManageFrameType()
      if gFrameType == 1 then
        groupdata = FriendGroupClient.NewCreateInfo
      elseif gFrameType == 2 then
        groupdata = friendservice.group[CurrentGroupIndex]
      end
      GetChatModel():SetClickAllowedInviteTime(stiem)
      local isAllow
      if groupdata.isAllowMemberInvite == 1 then
        isAllow = 0
      else
        isAllow = 1
      end
      if gFrameType == 2 and groupdata and groupdata.groupid then
        ReqAllowGroupMemberInvite(groupdata.groupid, isAllow)
      elseif gFrameType == 1 then
        FriendGroupClient.NewCreateInfo.isAllowMemberInvite = isAllow
      end
      SetSwitchBtnState(switchName, state)
    else
      ShowGameTipsWithoutFilter(GetS(31028))
    end
    return
  end
  if string.find(switchName, "SafetyCheckSwitch") then
    local time = os.time()
    if time - AccountSafetyUIManage.SwitchLastClickTime > AccountSafetyUIManage.SwitchClickInterval then
      AccountSafetyUIManage.SwitchLastClickTime = time
      if IsEnableNewAccountSystem() then
        if NewLoginSystem_SetLoginSafetyCheckSwitchState() then
          SetSwitchBtnState(switchName, state)
        end
      elseif SetLoginSafetyCheckSwitchState() then
        SetSwitchBtnState(switchName, state)
      end
    else
      ShowGameTipsWithoutFilter(GetS(31028))
    end
    return
  end
  if string.find(switchName, "RoomVoiceSwitch") then
    if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.VOICE_ROOM) then
      UpdateRoomVoiceState(state)
    else
      return
    end
    return
  end
  SetSwitchBtnState(switchName, state)
  if string.find(switchName, "ChatBubble") then
    if string.find(switchName, "LocalChatBubbleSwitch") then
      SetGameSetData_LocalChatBubble(state)
    else
      if CurWorld then
        local owId = CurWorld:getOWID()
        local data = getkv("map_chatBubble_switchState")
        data = data or {}
        local mapIdStr = tostring(owId)
        data[mapIdStr] = state
        setkv("map_chatBubble_switchState", data)
      end
      RentPermitCtrl:SetChatBubbleSwitchState(state)
      local roomType = 1
      if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
        roomType = 2
      end
      local eventTb = {
        cid = tostring(G_GetFromMapid()),
        standby1 = roomType,
        button_state = state
      }
      standReportEvent("1003", "MINI_CHAT_BUBBLE_SWITCH", "Switch", "click", eventTb)
    end
  elseif string.find(switchName, "PeaceSwitch") then
    GetIWorldConfig():setGameData("peacemodel", state)
  elseif string.find(switchName, "MusicSwitch") then
    GetIWorldConfig():setGameData("musicopen", state)
  elseif string.find(switchName, "SoundSwitch") then
    GetIWorldConfig():setGameData("soundopen", state)
  elseif string.find(switchName, "BaseVoiceSwitch") then
    GetIWorldConfig():setGameData("voiceopen", state)
  elseif string.find(switchName, "ReversalYSwitch") then
    GetIWorldConfig():setGameData("reversalY", state)
  elseif string.find(switchName, "LeftHandedSwitch") then
    GetIWorldConfig():setGameData("lefthanded", state)
  elseif string.find(switchName, "QHeartSwitch") then
    GetIWorldConfig():setGameData("sight", state)
  elseif string.find(switchName, "AutoJumpSwitch") then
    GetIWorldConfig():setGameData("autojump", state)
  elseif string.find(switchName, "CameraShakeSwitch") then
    GetIWorldConfig():setGameData("camerashake", state)
  elseif string.find(switchName, "RadarSteeringSwitch") then
    if state == 0 then
      radarSteeringWarning:SetText(GetS(3908))
      getglobal("CompassPointer"):SetAngle(0)
    else
      radarSteeringWarning:SetText(GetS(3909))
      getglobal("CompassBkg"):SetAngle(90)
    end
    GetIWorldConfig():setGameData("radarSteering", state)
  elseif string.find(switchName, "HideUISwitch") then
    GetIWorldConfig():setGameData("hideui", state)
    if state == 1 then
      getglobal("GameSetFrame"):Hide()
      HideAllUI()
    elseif state == 0 then
      for i = 1, #t_UIName do
        local frame = getglobal(t_UIName[i])
        frame:Show()
      end
      getglobal("GameSetFrame"):Hide()
      getglobal("UIHideFrame"):Hide()
      CurMainPlayer:setUIHide(false)
    end
  elseif string.find(switchName, "TreeShapeSwitch") then
    if state == 0 then
      treetitle:SetText(GetS(6011))
    else
      treetitle:SetText(GetS(6012))
    end
    GetIWorldConfig():setGameData("treeshape", state)
    if ClientCurGame and ClientCurGame:isInGame() then
      local messageboxframe = getglobal("MessageBoxFrame")
      messageboxframe:SetFrameLevel(6500)
      MessageBox(5, GetS(3899))
      messageboxframe:SetClientString("ReloadMap")
      ReportSettingInfo()
    end
  elseif string.find(switchName, "VibrateSwitch") then
    GetIWorldConfig():setGameData("vibrate", state)
  elseif string.find(switchName, "RoomDisableItemSwitch") then
    UpdateDisableItemSwitchState(state)
    local content = GetS(1228)
    if state == 0 then
      content = GetS(1229)
    end
    ClientCurGame:sendChat(content, 1)
    return
  elseif string.find(switchName, "RandSpawnModeSwitch") then
    UpdateOwnerRandSpawnModeState(state)
    local content = GetS(6123)
    if state == 0 then
      content = GetS(6122)
    end
    ClientCurGame:sendChat(content, 1)
    return
  elseif string.find(switchName, "MicSwitch") then
    UpdateRoomMicState(state)
    return
  elseif string.find(switchName, "SpeakerSwitch") then
    UpdateRoomSpeakerState(state)
    return
  elseif string.find(switchName, "ShadowSwitch") then
    GetIWorldConfig():setGameData("shadow", state)
    TickBtnOnClick_GraphicSettingSet(4)
    ReportSettingInfo()
  elseif string.find(switchName, "ReflectSwitch") then
    GetIWorldConfig():setGameData("reflect", state)
    TickBtnOnClick_GraphicSettingSet(4)
    ReportSettingInfo()
  elseif string.find(switchName, "FogSwitch") then
    GetIWorldConfig():setGameData("fog", state)
    TickBtnOnClick_GraphicSettingSet(4)
  elseif string.find(switchName, "HighSkyPlaneSwitch") then
    GetIWorldConfig():setGameData("high_skyplane", state)
    TickBtnOnClick_GraphicSettingSet(4)
  elseif string.find(switchName, "CausticsSwitch") then
    GetIWorldConfig():setGameData("caustics", state)
    TickBtnOnClick_GraphicSettingSet(4)
  elseif string.find(switchName, "GodRaySwitch") then
    GetIWorldConfig():setGameData("godray", state)
    TickBtnOnClick_GraphicSettingSet(4)
  elseif string.find(switchName, "PlantFlutterSwitch") then
    GetIWorldConfig():setGameData("plantflutter", state)
    TickBtnOnClick_GraphicSettingSet(4)
  elseif string.find(switchName, "LimiteFpsSwitchBtn") then
    local bbkg = getglobal(this:GetName() .. "BBkg")
    if state == 1 then
      bkg:Show()
    else
      bkg:Hide()
      bbkg:Show()
    end
    GetIWorldConfig():setGameData("limiteFps", state)
    ReportSettingInfo()
  elseif string.find(switchName, "PopUpsSwitch") then
    GetIWorldConfig():setGameData("popups", state)
    if state == 0 then
      CliearGamePopUps()
    end
    ReportSettingInfo()
  elseif string.find(switchName, "SwitchFPS") then
    GetIWorldConfig():setGameData("fpsbuttom", state)
  elseif string.find(switchName, "PhysxParamSwitch") then
    GetIWorldConfig():setGameData("physxparam", state)
    DebugMgr:setRenderInfoPhysx(state == 1 and true or false)
  elseif string.find(switchName, "CanTraceSwitch") then
    GetIWorldConfig():setGameData("cantrace", state)
    if ClientCurGame and ClientCurGame:isInGame() then
      ShowGameTips(GetS(5240), 3)
    end
    ReportSettingInfo()
  elseif string.find(switchName, "DeveloperFloatSwitch") then
    GetIWorldConfig():setGameData("developerfloat", state)
  elseif string.find(switchName, "BloodSwitch") then
    SetGameModeRuleSwitchState(GMRULE_SHOW_BLOOD_BAR, state)
  elseif string.find(switchName, "DamageSwitch") then
    SetGameModeRuleSwitchState(GMRULE_SHOW_DAMAGE, state)
  elseif string.find(switchName, "InviteSwitch") then
    local val = state == 0 and 2 or 1
    GetIWorldConfig():setGameData("InviteSwitch", val)
    ReportSettingInfo()
  elseif string.find(switchName, "IgnoreFriendAddSwitch") then
    SetGameSetData_IgnoreFriendAdd(state)
    ReportSettingInfo()
  elseif string.find(switchName, "BotLamiSwitch") then
    GetIWorldConfig():setGameData("botlami", state)
  elseif string.find(switchName, "ComboTimerSwitch") then
    GetIWorldConfig():setGameData("combo_timer", state)
  end
  if string.find(switchName, "TransferFrame") or string.find(switchName, "TransferRuleSetFrame") then
    TransferBlockSwitch_OnClick(switchName, state)
  end
  if string.find(switchName, "SingleEditor") then
    EditorSwitchOnClick(switchName, state)
  elseif string.find(switchName, "MultiOption") then
    EditorMultiSwitchOnClick(switchName, state)
  elseif string.find(switchName, "ModsLibFeatureEdit") then
    GetInst("UIManager"):GetCtrl("ModsLibFeatureEdit"):SwitchBtnClicked(switchName, state)
  elseif string.find(switchName, "ModsLibActorShopItemDetail") then
    GetInst("UIManager"):GetCtrl("ModsLibActorShopItemDetail"):SwitchBtnClicked(switchName, state)
  else
    GetClientInfo():appalyGameSetData()
  end
  if string.find(switchName, "CreateSwitch") then
    CreateSwitchTemplateBtn_OnClick(switchName, state)
  end
  if string.find(switchName, "NPCStoreEditor") then
    NPCStoreEditorRefreshBtn_OnClick(switchName, state)
  end
  if string.find(switchName, "StandMode") then
    SingleModeRecordTechEvent(true, ETechRecordType.Single_Mode_Dlg_Show_Click, ETechRecordCode.OK, {scene_id = "29", state = state})
    standReportEvent("29", "OTHER", "offlinemode", "click", {
      standby1 = IsStandAloneMode() and 1 or 0
    })
    if state == 1 then
      standReportEvent("29", "OTHER", "offlineon", "view")
      standReportEvent("29", "OTHER", "offlineonconfirm", "view")
      standReportEvent("29", "OTHER", "offlineoncancel", "view")
      MessageBox(5, GetS(50211), function(type)
        if type == "left" then
          SingleModeRecordTechEvent(false, ETechRecordType.Single_Mode_Page_Show, nil, {scene_id = "29"})
          standReportEvent("29", "OTHER", "offlineonconfirm", "click")
          standReportEvent("10000", "tech_login_page", "", "single_mode_start", {
            standby1 = {start_type = 1}
          })
          ChangeStandAloneMode(true)
          getglobal("StandAloneFrame"):Show()
          if ClientCurGame and ClientCurGame:isInGame() then
            if IsRoomOwner() then
              AccountManager:sendToClientKickInfo(2)
            end
            GoToMainMenu()
          end
          JumpToLocalMap()
          local archiveNum = AccountManager:getMyWorldList():getNumWorld()
          if archiveNum <= 0 then
            threadpool:delay(0.5, function()
              newlobby_LobbyFrameCreateNewWorldBtn_OnClick()
            end)
          end
          getglobal("StandModeFrame"):Show()
          getglobal("GameSetFrame"):Hide()
          SingleModeRecordTechEvent(true, ETechRecordType.Single_Mode_Page_Show, ETechRecordCode.OK, {scene_id = "29"})
        else
          standReportEvent("29", "OTHER", "offlineoncancel", "click")
          SetSwitchBtnState(switchName, 0)
        end
      end)
    else
      standReportEvent("29", "OTHER", "offlineoff", "view")
      standReportEvent("29", "OTHER", "offlineoffconfirm", "view")
      standReportEvent("29", "OTHER", "offlineoffcancel", "view")
      MessageBox(5, GetS(50212), function(type)
        if type == "left" then
          standReportEvent("29", "OTHER", "offlineoffconfirm", "click")
          ns_hotfix.clearErrorProtectCountPatch()
          threadpool.delay(self, 0.5, function()
            GetClientApp():GameExit()
          end)
        else
          standReportEvent("29", "OTHER", "offlineoffcancel", "click")
          SetSwitchBtnState(switchName, 1)
        end
      end)
    end
  end
  if string.find(switchName, "AutoUploadMap") then
    GetClientInfo():setGameData("AutoUploadMap", state)
    GetClientInfo():setGameData("FirstSetAutoUploadMap", 1)
  elseif string.find(switchName, "UploadMapWithWWAN") then
    GetClientInfo():setGameData("UploadMapWithWWAN", state)
  elseif string.find(switchName, "MicTeamSwitch") then
    GetInst("TeamVocieManage"):UpdateTeamMicState(state)
    return
  elseif string.find(switchName, "SpeakerTeamSwitch") then
    GetInst("TeamVocieManage"):UpdateTeamSpeakerState(state)
    return
  elseif string.find(switchName, "TeamAllVoiceSwitch") then
    GetInst("TeamVocieManage"):TeamAllVoiceSwitch(state)
    return
  end
end

function G_GetRecommendationsOpen()
  local value = GetIWorldConfig():getGameData("PersonalizedRecommendations")
  return value ~= 2
end

function G_SetRecommendationsOpen(bv)
  GetIWorldConfig():setGameData("PersonalizedRecommendations", bv and 1 or 2)
end

function SetSwitchBtnState(switchName, state)
  local point = getglobal(switchName .. "Point")
  local uiName = switchName .. "Name"
  if point then
    if state == 1 then
      point:SetPoint("right", switchName, "right", 0, 0)
      if HasUIFrame(uiName) then
        if string.find(switchName, "CanBurn") then
          getglobal(uiName):SetText(GetS(1558))
        else
          getglobal(uiName):SetText(GetS(21742))
        end
      end
    else
      point:SetPoint("left", switchName, "left", 0, 0)
      if HasUIFrame(uiName) then
        if string.find(switchName, "CanBurn") then
          getglobal(uiName):SetText(GetS(1559))
        else
          getglobal(uiName):SetText(GetS(21743))
        end
      end
    end
    getglobal(uiName):SetPoint("center", switchName .. "Point", "center", 0, 0)
  end
end

function GetSwitchBtnState(switchName)
  local state = 0
  local bkg = getglobal(switchName .. "Bkg")
  local point = getglobal(switchName .. "Point")
  if point and bkg then
    if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
      state = 1
    else
      state = 0
    end
  end
  return state
end

function VolumeBar_OnValueChanged()
  local value = getglobal("GameSetFrameBaseLayersScrollVolumeBar"):GetValue()
  local ratio = value / 100
  local width = math.floor(292 * ratio)
  getglobal("GameSetFrameBaseLayersScrollVolumeBkg1"):ChangeTexUVWidth(width)
  getglobal("GameSetFrameBaseLayersScrollVolumeBkg1"):SetWidth(width)
  GetIWorldConfig():setGameData("musicvolume", value)
  GetClientInfo():appalyGameSetData()
  SetSoundVolume(value)
end

function SoundVolumeBar_OnValueChanged()
  local prefix = "GameSetFrameBaseLayersScrollSoundVolume"
  local value = getglobal(prefix .. "Bar"):GetValue()
  local ratio = value / 100
  local width = math.floor(292 * ratio)
  getglobal(prefix .. "Bkg1"):ChangeTexUVWidth(width)
  getglobal(prefix .. "Bkg1"):SetWidth(width)
  GetIWorldConfig():setGameData("volume", value)
  GetClientInfo():appalyGameSetData()
  SetSoundVolume(value)
end

function SensitivityBar_OnValueChanged()
  local value = getglobal("GameSetFrameControlSensitivityBar"):GetValue()
  local ratio = value / 100
  local width = math.floor(292 * ratio)
  getglobal("GameSetFrameControlSensitivityBarVolumeBkg1"):ChangeTexUVWidth(width)
  getglobal("GameSetFrameControlSensitivityBarVolumeBkg1"):SetWidth(width)
  GetIWorldConfig():setGameData("sensitivity", value)
  GetClientInfo():appalyGameSetData()
end

function BrightnessBar_OnValueChanged(changeValue, changeByInput)
  local value = getglobal("GameSetFrameBaseLayersScrollBrightnessBar"):GetValue()
  local ratio = value / 100
  local width = math.floor(292 * ratio)
  getglobal("GameSetFrameBaseLayersScrollBrightnessBkg1"):ChangeTexUVWidth(width)
  getglobal("GameSetFrameBaseLayersScrollBrightnessBkg1"):SetWidth(width)
  if changeByInput == 1 then
    GetIWorldConfig():setGameData("screenbright", value)
    GetClientInfo():applyScreenBright()
  end
end

local m_TickBtn_ViewInfo = {
  preUIName = "GameSetFrameBaseLayersScrollViewTickBtn",
  {nameID = 52},
  {nameID = 51},
  {nameID = 50},
  {nameID = 80302}
}

function SetFrameTickBtnTemplate_OnClick()
  local isGuide = WorldMgr and IsNewbieWorld(WorldMgr:getWorldId()) or false
  if isGuide then
    return
  end
  local btnName = this:GetName()
  local id = this:GetClientID() or 1
  print("btnName = ", btnName, ", id = ", id)
  if string.find(btnName, "BaseLayersScrollView") then
    TickBtnOnClick_ViewSet(id)
  elseif string.find(btnName, "AdvancedLayersScrollVDistance") then
    TickBtnOnClick_VDistanceSet(id)
    TickBtnOnClick_GraphicSettingSet(4)
  elseif string.find(btnName, "AdvancedLayersScrollTreeShape") then
    TickBtnOnClick_TreeShapeSet(id)
  elseif string.find(btnName, "OtherLayersScrollBlockShape") then
    TickBtnOnClick_BlockShapeSet(id)
  elseif string.find(btnName, "UISkin") then
    print("\230\141\162\232\130\164:")
    TickBtnOnClick_UISkinSet(id)
  elseif string.find(btnName, "AdvancedLayersScrollGraphicSetting") then
    TickBtnOnClick_GraphicSettingSet(id)
  end
end

function TickBtnOnClick_ViewSet(id)
  print("TickBtnOnClick_ViewSet:", id)
  if ClientCurGame and ClientCurGame:isInGame() and CurMainPlayer and CurMainPlayer:isShapeShift() then
    ShowGameTips(GetS(4897), 3)
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld ~= nil and CurWorld:isGameMakerRunMode() and (3 <= ClientCurGame:getRuleOptionVal(9) and ClientCurGame:getRuleOptionVal(9) ~= 8 or ClientCurGame:isLockViewMode()) then
    ShowGameTips(GetS(4897), 3)
    return
  end
  TemplateTickBtn_SingleSelect(m_TickBtn_ViewInfo, id)
  if CurMainPlayer and CurMainPlayer:getGunLogical():getZoom() then
    CurMainPlayer:getGunLogical():setZoom(false)
  end
  local old_view = GetIWorldConfig():getGameData("view")
  if id == 2 then
    GetIWorldConfig():setGameData("view", 3)
  elseif id == 3 then
    GetIWorldConfig():setGameData("view", 2)
  else
    GetIWorldConfig():setGameData("view", id)
  end
  local viewChange = old_view ~= GetIWorldConfig():getGameData("view")
  GetClientInfo():appalyGameSetData(viewChange)
  ChangeViewIcon(GetIWorldConfig():getGameData("view"))
  ReportSettingInfo()
end

function SetFrameOnGetViewChange(id)
  TemplateTickBtn_SingleSelect(m_TickBtn_ViewInfo, id)
  ChangeViewIcon(id)
end

function ChangeViewIcon(old_view)
  for i = 1, 5 do
    local viewIcon = getglobal("ChangeViewBtnView" .. i)
    if i == old_view then
      viewIcon:Show()
    else
      viewIcon:Hide()
    end
  end
end

local m_TickBtn_GraphicSettingInfo = {
  preUIName = "GameSetFrameAdvancedLayersScrollGraphicSettingTickBtn",
  {
    nameID = 5243,
    descID = 3554,
    descID_mobile = 858
  },
  {
    nameID = 5244,
    descID = 3553,
    descID_mobile = 859
  },
  {
    nameID = 5245,
    descID = 3552,
    descID_mobile = 860
  },
  {
    nameID = 5246,
    descID = 5252,
    descID_mobile = 5252
  }
}

function GetGraphicSettingInfo()
  return m_TickBtn_GraphicSettingInfo
end

local m_GraphicSettingList = {
  {
    view_dist = 1,
    fog = 0,
    high_skyplane = 0,
    godray = 0,
    caustics = 0,
    shadow = 0,
    reflect = 0,
    plantflutter = 0
  },
  {
    view_dist = 2,
    fog = 1,
    high_skyplane = 1,
    godray = 0,
    caustics = 0,
    shadow = 0,
    reflect = 0,
    plantflutter = 0
  },
  {
    view_dist = 3,
    fog = 1,
    high_skyplane = 1,
    godray = 1,
    caustics = 1,
    shadow = 1,
    reflect = 1,
    plantflutter = 1
  }
}

function TickBtnOnClick_GraphicSettingSet(id)
  print("TickBtnOnClick_GraphicSettingSet:", id)
  TemplateTickBtn_SingleSelect(m_TickBtn_GraphicSettingInfo, id)
  local old = GetIWorldConfig():getGameData("graphic_setting")
  if id == 0 or 4 < id then
    return
  end
  local desc = getglobal("GameSetFrameAdvancedLayersScrollVDistanceDesc")
  GetIWorldConfig():setGameData("graphic_setting", id)
  desc:SetText(GetS(m_TickBtn_GraphicSettingInfo[id].descID))
  local select = getglobal("GameSetFrameAdvancedLayersScrollGraphicSelect")
  select:SetPoint("bottom", "GameSetFrameAdvancedLayersScrollGraphicBoard", "top", -328 + 150 * (id - 1), 0)
  if id < 4 then
    local info = m_GraphicSettingList[id]
    TickBtnOnClick_VDistanceSet(info.view_dist)
    GetIWorldConfig():setGameData("fog", info.fog)
    GetIWorldConfig():setGameData("high_skyplane", info.high_skyplane)
    GetIWorldConfig():setGameData("godray", info.godray)
    GetIWorldConfig():setGameData("caustics", info.caustics)
    GetIWorldConfig():setGameData("shadow", info.shadow)
    GetIWorldConfig():setGameData("reflect", info.reflect)
    GetIWorldConfig():setGameData("plantflutter", info.plantflutter)
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollShadowSwitch", GetIWorldConfig():getGameData("shadow"))
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollReflectSwitch", GetIWorldConfig():getGameData("reflect"))
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollFogSwitch", GetIWorldConfig():getGameData("fog"))
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollHighSkyPlaneSwitch", GetIWorldConfig():getGameData("high_skyplane"))
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollCausticsSwitch", GetIWorldConfig():getGameData("caustics"))
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollGodRaySwitch", GetIWorldConfig():getGameData("godray"))
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollPlantFlutterSwitch", GetIWorldConfig():getGameData("plantflutter"))
  end
  GetClientInfo():appalyGameSetData(true)
end

local m_TickBtn_VDistanceInfo = {
  preUIName = "GameSetFrameAdvancedLayersScrollVDistanceTickBtn",
  {
    nameID = 21745,
    descID = 3554,
    descID_mobile = 858
  },
  {
    nameID = 21746,
    descID = 3553,
    descID_mobile = 859
  },
  {
    nameID = 21747,
    descID = 3552,
    descID_mobile = 860
  },
  {
    nameID = 21748,
    descID = 3551,
    descID_mobile = 856
  },
  {
    nameID = 21749,
    descID = 3550,
    descID_mobile = 857
  }
}

function GetVDistanceInfoBtn()
  return m_TickBtn_VDistanceInfo
end

function TickBtnOnClick_VDistanceSet(id)
  print("TickBtnOnClick_VDistanceSet:", id)
  TemplateTickBtn_SingleSelect(m_TickBtn_VDistanceInfo, id)
  local old_view = GetIWorldConfig():getGameData("view_distance")
  if id == 1 then
    GetIWorldConfig():setGameData("view_distance", 1)
  elseif id == 2 then
    GetIWorldConfig():setGameData("view_distance", 2)
  elseif id == 3 then
    GetIWorldConfig():setGameData("view_distance", 3)
  elseif id == 4 then
    GetIWorldConfig():setGameData("view_distance", 5)
  elseif id == 5 then
    GetIWorldConfig():setGameData("view_distance", 8)
  end
  local viewChange = old_view ~= GetIWorldConfig():getGameData("view_distance")
  GetClientInfo():appalyGameSetData(viewChange)
end

local m_TickBtn_FogInfo = {
  preUIName = "GameSetFrameAdvancedLayersScrollFogTickBtn",
  {nameID = 875},
  {nameID = 876},
  {nameID = 877}
}

function GetFogInfoBtn()
  return m_TickBtn_FogInfo
end

function TickBtnOnClick_FogSet(id)
  print("TickBtnOnClick_FogSet:", id)
  TemplateTickBtn_SingleSelect(m_TickBtn_FogInfo, id)
  local old_view = GetIWorldConfig():getGameData("fog")
  if id == 1 then
    GetIWorldConfig():setGameData("fog", 0)
  elseif id == 2 then
    GetIWorldConfig():setGameData("fog", 1)
  elseif id == 3 then
    GetIWorldConfig():setGameData("fog", 2)
  end
  local viewChange = old_view ~= GetIWorldConfig():getGameData("fog")
  GetClientInfo():appalyGameSetData(viewChange)
  ReportSettingInfo()
end

local m_TickBtn_TreeShapeInfo = {
  preUIName = "GameSetFrameAdvancedLayersScrollTreeShapeTickBtn",
  {nameID = 6011},
  {nameID = 6012}
}
local m_TickBtn_BlockInfo = {
  preUIName = "GameSetFrameOtherLayersScrollBlockShapeTickBtn",
  {nameID = 86025},
  {nameID = 86026}
}

function GetTreeShapeInfoBtn()
  return m_TickBtn_TreeShapeInfo
end

function GetBlockShapeInfoBtn()
  return m_TickBtn_BlockInfo
end

function TickBtnOnClick_TreeShapeSet(id)
  print("TickBtnOnClick_TreeShapeSet:", id)
  TemplateTickBtn_SingleSelect(m_TickBtn_TreeShapeInfo, id)
  local old_view = GetIWorldConfig():getGameData("treeshape")
  if id == 1 then
    GetIWorldConfig():setGameData("treeshape", 0)
  elseif id == 2 then
    GetIWorldConfig():setGameData("treeshape", 1)
  end
  local viewChange = old_view ~= GetIWorldConfig():getGameData("treeshape")
  GetClientInfo():appalyGameSetData(viewChange)
  if viewChange and ClientCurGame:isInGame() and (not IsInHomeLandMap or not IsInHomeLandMap()) then
    local messageboxframe = getglobal("MessageBoxFrame")
    MessageBox(5, GetS(3899))
    messageboxframe:SetClientString("ReloadMap")
  end
end

function TickBtnOnClick_BlockShapeSet(id)
  TemplateTickBtn_SingleSelect(m_TickBtn_BlockInfo, id)
  local old_view = GetIWorldConfig():getGameData("blockshape")
  if id == 1 then
    GetIWorldConfig():setGameData("blockshape", 0)
  elseif id == 2 then
    GetIWorldConfig():setGameData("blockshape", 1)
  end
  local viewChange = old_view ~= GetIWorldConfig():getGameData("blockshape")
  GetClientInfo():appalyGameSetData(viewChange)
  if viewChange and ClientCurGame:isInGame() and (not IsInHomeLandMap or not IsInHomeLandMap()) then
    local messageboxframe = getglobal("MessageBoxFrame")
    MessageBox(5, GetS(3899))
    messageboxframe:SetClientString("ReloadMap")
  end
end

function InitUISkinTickBtnBkg()
  for i = 1, #m_TickBtn_UISkinInfo do
    getglobal("GameSetFrameBaseLayersScrollUISkinTickBtn" .. i .. "Bkg"):SetTexUV(m_TickBtn_UISkinInfo[i].texUV)
  end
end

function UpdateUISkinTickBtnTitle()
  local strUpdate = ""
  local pUpdateTip = getglobal("GameSetFrameBaseLayersScrollUISkinUpdateTip")
  pUpdateTip:Hide()
  for i = 1, #m_TickBtn_UISkinInfo do
    local skininfo = m_TickBtn_UISkinInfo[i]
    local strTip = ""
    if true == SkinConfigCtrl.isSkinNeedUpdate(skininfo.skinId + 1) then
      strTip = GetS(30041)
      if strUpdate ~= "" then
        strUpdate = strUpdate .. "\227\128\129" .. GetS(skininfo.nameID)
      else
        strUpdate = strUpdate .. GetS(skininfo.nameID)
      end
    end
    getglobal("GameSetFrameBaseLayersScrollUISkinTickBtn" .. i .. "Name"):SetText(GetS(skininfo.nameID) .. strTip)
  end
  if strUpdate ~= "" then
    strUpdate = string.format(GetS(30038), strUpdate)
    pUpdateTip:Show()
  end
  pUpdateTip:SetText(strUpdate)
end

function GetUISkinNameDescBySkinId(skinId)
  for i = 1, #m_TickBtn_UISkinInfo do
    local skininfo = m_TickBtn_UISkinInfo[i]
    if skinId == skininfo.skinId + 1 then
      return GetS(skininfo.nameID)
    end
  end
  return ""
end

local skinId = 1
local skinSetId = 1

function TickBtnOnClick_UISkinSet(id)
  print("TickBtnOnClick_UISkinSet:", id)
  skinSetId = id
  local env = get_game_env()
  local skininfo = m_TickBtn_UISkinInfo[id]
  skinId = tonumber(skininfo.skinId) or 1
  skinId = skinId + 1
  SkinConfigCtrl.refreshCfgList()
  print("SkinConfigCtrl.data.skinlist1:", SkinConfigCtrl.data.skinlist)
  local skininfo = SkinConfigCtrl.getSkinInfoById(skinId)
  local needdownsize = skininfo.size
  local skinname = GetS(skininfo.desc)
  local skinnamestr = skininfo.skinname
  local updateSkinName = skinnamestr .. "_update"
  local tips = GetS(30007)
  if string.find(skinnamestr, "bulitin") == nil and 0 < needdownsize then
    local savePath = "data/http/skins/" .. tostring(updateSkinName) .. ".zip"
    if not gFunc_isStdioFileExist(savePath) then
      savePath = "data/http/skins/" .. tostring(skinnamestr) .. ".zip"
    end
    local md5 = SkinConfigCtrl.getSkinMd5(skininfo)
    print("exist md5:", gFunc_getSmallFileMd5(savePath), md5)
    if IsLocalUISkin() == true then
    elseif gFunc_isStdioFileExist(savePath) and gFunc_getSmallFileMd5(savePath) == md5 then
    else
      gFunc_deleteStdioFile(savePath)
      tips = GetS(30012) .. string.format(" %s(%.1fM)", skinname, needdownsize)
    end
  else
  end
  getglobal("SkinDownloadMessageBox"):Show()
  getglobal("SkinDownloadMessageBoxRightBtnName"):SetText(GetS(3018))
  getglobal("SkinDownloadMessageBoxLeftBtnName"):SetText(GetS(3010))
  getglobal("SkinDownloadMessageBoxCenterBtnName"):SetText(GetS(3010))
  getglobal("SkinDownloadMessageBoxDesc"):SetText(tips, 55, 54, 49)
  getglobal("SkinDownloadMessageBoxRightBtn"):Show()
  getglobal("SkinDownloadMessageBoxLeftBtn"):Show()
  getglobal("SkinDownloadMessageBoxCenterBtn"):Hide()
  getglobal("SkinDownloadMessageBoxProgressText"):Hide()
  getglobal("SkinDownloadMessageBoxProgressBarBkg"):Hide()
  getglobal("SkinDownloadMessageBoxProgressTex"):Hide()
end

function SkinTickUseSingleSelect(obj)
  if obj == "default" then
    TemplateTickBtn_SingleSelect(m_TickBtn_UISkinInfo, 1)
  else
    TemplateTickBtn_SingleSelect(m_TickBtn_UISkinInfo, skinSetId)
  end
end

function SkinDownloadMessageBoxLeftBtn_OnClick()
  local skininfo = SkinConfigCtrl.getSkinInfoById(skinId)
  local skinnamestr = skininfo.skinname
  local updateSkinName = skinnamestr .. "_update"
  if string.find(skinnamestr, "bulitin") == nil then
    local savePath = "data/http/skins/" .. tostring(updateSkinName) .. ".zip"
    if not gFunc_isStdioFileExist(savePath) then
      savePath = "data/http/skins/" .. tostring(skinnamestr) .. ".zip"
    end
    local md5 = SkinConfigCtrl.getSkinMd5(skininfo)
    if IsLocalUISkin() == true or gFunc_isStdioFileExist(savePath) and gFunc_getSmallFileMd5(savePath) == md5 then
      local old = SkinConfigCtrl.getCurUseSkinId() - 1
      statisticsGameEventNew(731, get_game_lang(), old, skinSetId)
      print("exist skin:", savePath, skinId)
      SkinConfigCtrl.useSkinId(skinId)
      local tips = GetS(30007)
      getglobal("SkinDownloadMessageBoxDesc"):SetText(tips, 55, 54, 49)
      getglobal("SkinDownloadMessageBox"):Hide()
      SkinTickUseSingleSelect()
      print("skin111111")
    else
      getglobal("SkinDownloadMessageBoxDesc"):SetText("")
      getglobal("SkinDownloadMessageBoxProgressBarBkg"):Show()
      getglobal("SkinDownloadMessageBoxProgressTex"):Show()
      getglobal("SkinDownloadMessageBoxProgressTex"):SetWidth(1)
      getglobal("SkinDownloadMessageBoxProgressText"):Show()
      local ssdowntips = GetS(30014) .. string.format(":%s%%", "0")
      getglobal("SkinDownloadMessageBoxProgressText"):SetText(ssdowntips)
      getglobal("SkinDownloadMessageBoxRightBtn"):Hide()
      getglobal("SkinDownloadMessageBoxLeftBtn"):Hide()
      getglobal("SkinDownloadMessageBoxCenterBtn"):Show()
      SkinConfigCtrl.useSkinId(skinId)
      getglobal("GameSetFrameBaseLayersScrollProgressBarBkg"):Show()
      getglobal("GameSetFrameBaseLayersScrollProgressTex"):Show()
      getglobal("GameSetFrameBaseLayersScrollProgressTex"):SetWidth(1)
      getglobal("GameSetFrameBaseLayersScrollProgressText"):Show()
      local sskinname = GetUISkinNameDescBySkinId(skininfo.id)
      ssdowntips = GetS(30039) .. string.format(":%s%%", "0")
      getglobal("GameSetFrameBaseLayersScrollProgressText"):SetText(sskinname .. ssdowntips)
      getglobal("GameSetFrameBaseLayersScrollUISkinUpdateTip"):Hide()
    end
  else
    print("skin22222222")
    local old = SkinConfigCtrl.getCurUseSkinId() - 1
    statisticsGameEventNew(731, get_game_lang(), old, skinSetId)
    print("skinId = ", skinId)
    SkinConfigCtrl.useSkinId(skinId)
    getglobal("SkinDownloadMessageBox"):Hide()
    SkinTickUseSingleSelect()
  end
end

function SkinDownloadMessageBoxRightBtn_OnClick()
  getglobal("SkinDownloadMessageBox"):Hide()
end

function SkinDownloadMessageBoxCenterBtn_OnClick()
  getglobal("SkinDownloadMessageBox"):Hide()
end

function checkSkinUpdate()
  local length = 0
  local skinrecordstr = gFunc_readBinaryFile("data/skinupdaterecord.data", length)
  skinrecordstr = skinrecordstr and JSON:decode(skinrecordstr)
  local needUpdate = false
  for _, v in ipairs(m_TickBtn_UISkinInfo) do
    local skinId = v.skinId + 1
    if true == SkinConfigCtrl.isSkinNeedUpdate(skinId) then
      if skinrecordstr then
        local hasRecord = false
        for _, v in ipairs(skinrecordstr) do
          if v == SkinConfigCtrl.getSkinMd5(SkinConfigCtrl.getSkinInfoById(skinId)) then
            hasRecord = true
            break
          end
        end
        if not hasRecord then
          needUpdate = true
          break
        end
      else
        needUpdate = true
        break
      end
    end
  end
  return needUpdate
end

function SeedCopyBtn_OnClick()
  local text = getglobal("GameSetFrameAdvancedLayersScrollSeed"):GetText()
  if text == "" or text == nil then
    return
  end
  GetClientInfo():clickCopy(text)
  ShowGameTips(GetS(739), 3)
end

function GameSetFrameResetBtn_OnClick()
  if getglobal("GameSetFrameHotkey"):IsShown() then
    RecoveryDefaultHotKey()
  else
    if getglobal("GameSetFrameBase"):IsShown() then
      GetIWorldConfig():setGameData("configure", t_DefaultSetData.configure)
      GetIWorldConfig():setGameData("view", t_DefaultSetData.view)
      GetIWorldConfig():setGameData("peacemodel", t_DefaultSetData.peacemodel)
      GetIWorldConfig():setGameData("musicopen", t_DefaultSetData.musicopen)
      GetIWorldConfig():setGameData("soundopen", t_DefaultSetData.soundopen)
      GetIWorldConfig():setGameData("voiceopen", t_DefaultSetData.voiceopen)
      GetIWorldConfig():setGameData("damageswitch", t_DefaultSetData.damageswitch)
      GetIWorldConfig():setGameData("bloodswitch", t_DefaultSetData.bloodswitch)
      GetIWorldConfig():setGameData("volume", t_DefaultSetData.volume)
      GetIWorldConfig():setGameData("musicvolume", t_DefaultSetData.musicvolume)
      UpdateBaseSet()
      SetSoundVolume(t_DefaultSetData.volume)
    elseif getglobal("GameSetFrameControl"):IsShown() then
      GetIWorldConfig():setGameData("sensitivity", t_DefaultSetData.sensitivity)
      GetIWorldConfig():setGameData("reversalY", t_DefaultSetData.reversalY)
      GetIWorldConfig():setGameData("lefthanded", t_DefaultSetData.lefthanded)
      GetIWorldConfig():setGameData("sight", t_DefaultSetData.sight)
      GetIWorldConfig():setGameData("autojump", t_DefaultSetData.autojump)
      GetIWorldConfig():setGameData("camerashake", t_DefaultSetData.camerashake)
      GetIWorldConfig():setGameData("vibrate", t_DefaultSetData.vibrate)
      GetIWorldConfig():setGameData("classical", t_DefaultSetData.classical)
      GetIWorldConfig():setGameData("rocker", t_DefaultSetData.rocker)
      GetIWorldConfig():setGameData("radarSteering", t_DefaultSetData.radarSteering)
      getglobal("CompassPointer"):SetAngle(0)
      UpdateControlSet()
    elseif getglobal("GameSetFrameAdvancedLayersScroll"):IsShown() or GetInst("gameSetAdvancedManager"):IsOpenNew() and GetInst("MiniUIManager"):IsShown("gameSetAdvanced") then
      if GetInst("gameSetAdvancedManager"):IsOpenNew() then
        GetInst("gameSetAdvancedManager"):RestoreDefaultConfig(t_DefaultSetData)
      else
        GetIWorldConfig():setGameData("screenbright", t_DefaultSetData.screenbright)
        GetIWorldConfig():setGameData("view_distance", t_DefaultSetData.view_distance)
        GetIWorldConfig():setGameData("shadow", t_DefaultSetData.shadow)
        GetIWorldConfig():setGameData("reflect", t_DefaultSetData.reflect)
        GetIWorldConfig():setGameData("limiteFps", t_DefaultSetData.limiteFps)
        GetIWorldConfig():setGameData("fog", t_DefaultSetData.fog)
        GetIWorldConfig():setGameData("treeshape", t_DefaultSetData.treeshape)
        GetIWorldConfig():setGameData("graphic_setting", t_DefaultSetData.graphic_setting)
        GetIWorldConfig():setGameData("high_skyplane", t_DefaultSetData.high_skyplane)
        GetIWorldConfig():setGameData("caustics", t_DefaultSetData.caustics)
        GetIWorldConfig():setGameData("godray", t_DefaultSetData.godray)
        GetIWorldConfig():setGameData("plantflutter", t_DefaultSetData.plantflutter)
        GetIWorldConfig():setGameData("vibrate", t_DefaultSetData.vibrate)
        UpdateAdvancedSet()
      end
    elseif getglobal("GameSetFrameOther"):IsShown() then
      print("#@#GameSetFrameOther show")
      GetIWorldConfig():setGameData("popups", t_DefaultSetData.popups)
      GetIWorldConfig():setGameData("fpsbuttom", t_DefaultSetData.fpsbuttom)
      GetIWorldConfig():setGameData("physxparam", t_DefaultSetData.physxparam)
      GetIWorldConfig():setGameData("cantrace", t_DefaultSetData.cantrace)
      GetIWorldConfig():setGameData("botlami", t_DefaultSetData.botlami)
      GetIWorldConfig():setGameData("combo_timer", t_DefaultSetData.combo_timer)
      UpdateOtherSet()
    end
    GetClientInfo():appalyGameSetData()
  end
end

function GameSetFrameNoticeBtn_OnClick()
  if ns_start_notice.txt and #ns_start_notice.txt > 0 then
    getglobal("GameSetFrame"):Hide()
    SetNoticeInfoLua()
  else
    ShowGameTips(GetS(242), 3)
  end
end

function GameSetOfficialWebBtn_OnClick()
  if ns_advert and ns_advert.server_config and ns_advert.server_config.official_web then
    g_openBrowserUrlAuth(ns_advert.server_config.official_web)
  end
end

function setOfficialWeb()
  local apiid = GetClientInfo():GetAppId()
  if ns_advert and ns_advert.server_config and ns_advert.server_config.official_web then
  else
    local web_jump_url = ""
    if ns_advert and ns_advert.server_config and ns_advert.server_config.web then
      if ns_advert.server_config.web[apiid] then
        web_jump_url = ns_advert.server_config.web[apiid]
      else
        web_jump_url = ns_advert.server_config.web.all or ""
      end
    end
    if type(web_jump_url) == "string" and 5 < #web_jump_url then
      ns_advert.server_config.official_web = web_jump_url
      getglobal("GameSetFrameOfficialWebBtn"):Show()
    else
      getglobal("GameSetFrameOfficialWebBtn"):Hide()
    end
  end
end

g_OtherSetItems = {
  {
    title = "PopUpsTitle",
    switch = "PopUpsSwitch"
  },
  {
    title = "CanTrace",
    switch = "CanTraceSwitch"
  },
  {
    title = "PhysxParam",
    switch = "PhysxParamSwitch"
  },
  {title = "TitleFPS", switch = "SwitchFPS"},
  {
    title = "DeveloperFloat",
    switch = "DeveloperFloatSwitch"
  },
  {
    title = "InviteTitle",
    switch = "InviteSwitch"
  },
  {
    title = "LocalChatBubbleTitle",
    switch = "LocalChatBubbleSwitch"
  },
  {
    title = "BotLamiTitle",
    switch = "BotLamiSwitch",
    wholeLine = true
  },
  {
    title = "ComboTimerTitle",
    switch = "ComboTimerSwitch"
  },
  {title = "ShowPing", switch = "PingSwitch"},
  {
    title = "StandMode",
    switch = "StandModeSwitch"
  },
  {
    title = "AutoUploadMapTitle",
    switch = "AutoUploadMapSwitch"
  },
  {
    title = "UploadMapWithWWANTitle",
    switch = "UploadMapWithWWANSwitch"
  },
  {
    title = "IgnoreFriendAddTitle",
    switch = "IgnoreFriendAddSwitch"
  }
}

function GameSetFrame_DeveloperFloatSwitchShow()
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld and CurWorld:isGameMakerMode() and AccountManager:getMultiPlayer() == 0 then
    getglobal("GameSetFrameOtherLayersScrollDeveloperFloat"):Show()
    getglobal("GameSetFrameOtherLayersScrollDeveloperFloatSwitch"):Show()
    getglobal("GameSetFrameOtherLayersScrollLine3"):Show()
  else
    getglobal("GameSetFrameOtherLayersScrollDeveloperFloat"):Hide()
    getglobal("GameSetFrameOtherLayersScrollDeveloperFloatSwitch"):Hide()
    getglobal("GameSetFrameOtherLayersScrollLine3"):Hide()
  end
end

function GameSetFrame_QQPlayerShow()
  if ClientCurGame and ClientCurGame:isInGame() and GetInst("QQMusicPlayerManager") and GetInst("QQMusicPlayerManager"):IsMusicPlayerOpened() then
    getglobal("GameSetFrameOtherLayersScrollQQPlayer"):Show()
    getglobal("GameSetFrameOtherLayersScrollQQPlayerSwitch"):Show()
    getglobal("GameSetFrameOtherLayersScrollLine3"):Show()
    if ClientCurGame and ClientCurGame:isInGame() and CurWorld and CurWorld:isGameMakerMode() and AccountManager:getMultiPlayer() == 0 then
      getglobal("GameSetFrameOtherLayersScrollQQPlayer"):SetPoint("topleft", "GameSetFrameOtherLayersScroll", "topleft", 551, 203)
      getglobal("GameSetFrameOtherLayersScrollQQPlayerSwitch"):SetPoint("left", "GameSetFrameOtherLayersScrollQQPlayer", "left", 124, 0)
    else
      getglobal("GameSetFrameOtherLayersScrollQQPlayer"):SetPoint("topleft", "GameSetFrameOtherLayersScroll", "topleft", 31, 203)
      getglobal("GameSetFrameOtherLayersScrollQQPlayerSwitch"):SetPoint("left", "GameSetFrameOtherLayersScrollQQPlayer", "left", 124, 0)
    end
  else
    getglobal("GameSetFrameOtherLayersScrollQQPlayer"):Hide()
    getglobal("GameSetFrameOtherLayersScrollQQPlayerSwitch"):Hide()
    getglobal("GameSetFrameOtherLayersScrollLine3"):Hide()
  end
  if GetInst("MiniClubPlayerManager") and GetInst("MiniClubPlayerManager"):IsOpen() then
    getglobal("GameSetFrameOtherLayersScrollQQPlayer"):Hide()
    getglobal("GameSetFrameOtherLayersScrollQQPlayerSwitch"):Hide()
    getglobal("GameSetFrameOtherLayersScrollLine3"):Hide()
  end
end

function GameSetFrame_InviteSwitchShow()
  SetSwitchBtnState("GameSetFrameOtherLayersScrollInviteSwitch", GetIWorldConfig():getGameData("InviteSwitch"))
end

function GameSetFrame_LocalChatBubbleSwitchShow()
  local title = getglobal("GameSetFrameOtherLayersScrollLocalChatBubbleTitle")
  local switch = getglobal("GameSetFrameOtherLayersScrollLocalChatBubbleSwitch")
  local isSingleGame = false
  if CurWorld and AccountManager:getMultiPlayer() == 0 then
    isSingleGame = true
  end
  if if_cfg_switch_open_chat_bubble() and not isSingleGame then
    title:Show()
    switch:Show()
  else
    title:Hide()
    switch:Hide()
  end
end

function GameSetFrame_BotLamiSwitchShow()
  local title = getglobal("GameSetFrameOtherLayersScrollBotLamiTitle")
  local switch = getglobal("GameSetFrameOtherLayersScrollBotLamiSwitch")
  local isShow = not ClientCurGame or not ClientCurGame:isInGame()
  if ClientCurGame and WorldMgr and ClientCurGame:isInGame() and WorldMgr:getGameMode() == g_WorldType.OWTYPE_SINGLE then
    isShow = true
  end
  if isShow then
    title:Show()
    switch:Show()
  else
    title:Hide()
    switch:Hide()
  end
end

function GameSetFrameOther_ReLayoutItems()
  GameSetFrame_DeveloperFloatSwitchShow()
  GameSetFrame_QQPlayerShow()
  GameSetFrame_InviteSwitchShow()
  GameSetFrame_LocalChatBubbleSwitchShow()
  GameSetFrame_BotLamiSwitchShow()
  local insertIdx = -1
  local lastInfo = g_OtherSetItems[#g_OtherSetItems]
  local cnt = 0
  for i, v in ipairs(g_OtherSetItems) do
    local uiName = "GameSetFrameOtherLayersScroll" .. v.title
    if getglobal(uiName) and getglobal(uiName):IsShown() then
      if (v.wholeLine or v.title == "AutoUploadMapTitle") and cnt % 2 == 1 then
        insertIdx = i
        break
      end
      cnt = cnt + 1
    end
  end
  if 0 < insertIdx then
    for i = #g_OtherSetItems - 1, insertIdx, -1 do
      g_OtherSetItems[i + 1] = g_OtherSetItems[i]
    end
    g_OtherSetItems[insertIdx] = lastInfo
  end
  local cnt = 1
  local offsetX = -415
  local offsetY = 84
  for index, value in ipairs(g_OtherSetItems) do
    local switchName = "GameSetFrameOtherLayersScroll" .. value.switch
    local titleName = "GameSetFrameOtherLayersScroll" .. value.title
    local switch = getglobal(switchName)
    local title = getglobal(titleName)
    if title and title:IsShown() then
      local isOdd = cnt % 2 == 1
      local h = (title:GetHeight() - 20) / 2
      local posX = 180
      local posY = 35 - h + math.floor((cnt - 1) / 2) * offsetY
      if isOdd then
        switch:SetPoint("topleft", "GameSetFrameOtherLayersScroll", "topleft", posX, posY)
        title:SetPoint("topRight", switchName, "topRight", -124, 8)
      else
        posX = (isOdd and 0 or 1) * offsetX + 160
        switch:SetPoint("topRight", "GameSetFrameOtherLayersScroll", "topRight", posX, posY)
        title:SetPoint("topRight", switchName, "topRight", -124, 8)
      end
      print("\232\174\190\231\189\174\233\161\181\233\157\162\229\184\131\229\177\128\233\135\141\230\150\176\230\142\146\229\136\151 value.title=", value.title, ",x=", posX, ",y=", posY)
      cnt = cnt + 1
    end
  end
  for index = 1, 4 do
    local line = getglobal("GameSetFrameOtherLayersScrollLine" .. index)
    if line then
      if index < cnt / 2 then
        line:Show()
      else
        line:Hide()
      end
    end
  end
end

function GameSetFrame_OnShow()
  print("GameSetFrame_OnShow:")
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(true)
  end
  SetFrameTabBtnTemplate_OnClick(0)
  press_btn("GameSetFrameBaseBtn")
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  getglobal("GameSetFrameOfficialWebBtn"):Hide()
  ClientCurGame:setInSetting(true)
  local apiid = GetClientInfo():GetAppId()
  if ns_version and ns_version.btn and ns_version.btn.langbtn == 1 or apiid == 999 then
    getglobal("GameSetFrameChangeLangBtn"):Show()
  end
  UpdateUISkinTickBtnTitle()
  GameSetFrame_DeveloperFloatSwitchShow()
  GameSetFrame_QQPlayerShow()
  GameSetFrame_InviteSwitchShow()
end

function GameSetFrame_OnLoad()
  print("GameSetFrame_OnLoad:")
  UITemplateBaseFuncMgr:registerFunc("GameSetFrameBodyCloseBtn", GameSetFrameCloseBtn_OnClick, "\232\174\190\231\189\174\233\161\181\233\157\162\229\133\179\233\151\173\230\140\137\233\146\174")
  TemplateTickBtn_Init(m_TickBtn_GraphicSettingInfo)
  TemplateTickBtn_Init(m_TickBtn_ViewInfo)
  TemplateTickBtn_Init(m_TickBtn_VDistanceInfo)
  TemplateTickBtn_Init(m_TickBtn_FogInfo)
  TemplateTickBtn_Init(m_TickBtn_TreeShapeInfo)
  TemplateTickBtn_Init(m_TickBtn_BlockInfo)
  TemplateTickBtn_Init(m_TickBtn_UISkinInfo)
  InitUISkinTickBtnBkg()
end

function InitUIBlockInfo()
  getglobal("GameSetFrameOtherLayersScrollBlockTitle"):Hide()
  getglobal("GameSetFrameOtherLayersScrollBlockShapeTickBtn1"):Hide()
  getglobal("GameSetFrameOtherLayersScrollBlockShapeTickBtn2"):Hide()
  local block_switch = ns_version.block_switch or {}
  if block_switch.showBlock and block_switch.showBlock == 0 then
    getglobal("GameSetFrameOtherLayersScrollBlockTitle"):Show()
    getglobal("GameSetFrameOtherLayersScrollBlockShapeTickBtn1"):Show()
    getglobal("GameSetFrameOtherLayersScrollBlockShapeTickBtn2"):Show()
  end
end

function GameSetFrameCloseBtn_OnClick()
  getglobal("GameSetFrame"):Hide()
end

function GameSetFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrame"):IsRehide() then
    Log("GameSetFrame_OnShow setOperateUI(false)")
    ClientCurGame:setOperateUI(false)
  end
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(false)
  end
  ClientCurGame:setInSetting(false)
  ClearHotkey()
  if GetInst("gameSetAdvancedManager"):IsOpenNew() then
    GetInst("gameSetAdvancedManager"):Close()
  end
end

local m_SetFrameTabBtnInfo = {
  {
    nameID = 587,
    uiName = "GameSetFrameBaseBtn",
    pageUI = "GameSetFrameBase"
  },
  {
    nameID = 588,
    uiName = "GameSetFrameControlBtn",
    pageUI = "GameSetFrameControl"
  },
  {
    nameID = 589,
    uiName = "GameSetFrameAdvancedBtn",
    pageUI = "GameSetFrameAdvanced"
  },
  {
    nameID = 3963,
    uiName = "GameSetFrameOtherBtn",
    pageUI = "GameSetFrameOther"
  },
  {
    nameID = 3584,
    uiName = "GameSetFrameHotkeyBtn",
    pageUI = "GameSetFrameHotkey"
  }
}

function SetFrameTabBtnTemplate_OnClick(id)
  if id then
  else
    id = this:GetClientID()
  end
  print("id = ", id)
  TemplateTabBtn2_SetState(m_SetFrameTabBtnInfo, id)
  if id == 0 then
    return
  end
  if m_SetFrameTabBtnInfo[id] then
    local pageUI = m_SetFrameTabBtnInfo[id].pageUI
    if getglobal(pageUI):IsShown() then
      print("is in current page, return:")
    end
    for i = 1, #m_SetFrameTabBtnInfo do
      if i == id then
        if m_SetFrameTabBtnInfo[i].pageUI == "GameSetFrameAdvanced" and GetInst("gameSetAdvancedManager"):IsOpenNew() then
          GetInst("gameSetAdvancedManager"):Open()
        else
          getglobal(m_SetFrameTabBtnInfo[i].pageUI):Show()
        end
      elseif m_SetFrameTabBtnInfo[i].pageUI == "GameSetFrameAdvanced" and GetInst("gameSetAdvancedManager"):IsOpenNew() then
        GetInst("gameSetAdvancedManager"):Close()
        getglobal(m_SetFrameTabBtnInfo[i].pageUI):Hide()
      else
        getglobal(m_SetFrameTabBtnInfo[i].pageUI):Hide()
      end
    end
  end
end

function GameSetFrameBase_OnShow()
  print("GameSetFrameBase_OnShow:")
  getglobal("GameSetFrameBodyTitleName"):SetText(GetS(584))
  UpdateBaseSet()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameBase"):IsReshow() then
    Log("GameSetFrameBase_OnShow setOperateUI(true)")
    ClientCurGame:setOperateUI(true)
  end
  HideMiniLobbySkinUpdateTip()
  if gIsSingleGame then
    getglobal("GameSetFrameBaseLayersScrollMotifyName"):Hide()
  end
end

function GameSetFrameBase_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameBase"):IsRehide() then
    Log("GameSetFrameBase_OnHide setOperateUI(false)")
    ClientCurGame:setOperateUI(false)
  end
end

function BaseMotifyName_OnClick()
  if AccountManager:getUin() == 0 then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(125), 3)
  elseif isAbroadEvn() or IsOverseasVer() then
    getglobal("NickModifyFrame"):Show()
  else
    local renameState = AccountManager.get_rename_review and AccountManager.get_rename_review() or 0
    if renameState == 3 then
      ShowGameTips(GetS(20670), 3)
    elseif checkModifyHeadNameSignatureOpened() then
      getglobal("NickModifyFrame"):Show()
    end
  end
end

function CheckCanAlterName()
  if not if_open_alter_name() then
    ShowGameTips(GetS(3995))
    return false
  end
  return true
end

function UpdateBaseSet()
  print("UpdateBaseSet")
  local uin = GetMyUin()
  if uin ~= 0 then
    getglobal("GameSetFrameBaseLayersScrollMini"):SetText(uin)
  else
    getglobal("GameSetFrameBaseLayersScrollMini"):SetText("")
  end
  uin = tonumber(uin)
  if uin and 0 < uin then
    local name = AccountManager:getNickName()
    if CheckFilterString(name) then
      getglobal("GameSetFrameBaseLayersScrollName"):SetText(ReplaceFilterString(name))
    else
      getglobal("GameSetFrameBaseLayersScrollName"):SetText(name)
    end
  else
    getglobal("GameSetFrameBaseLayersScrollName"):SetText("")
  end
  local GameSetFrameBaseViewTitle = getglobal("GameSetFrameBaseLayersScrollViewTitle")
  local viewVal = GetIWorldConfig():getGameData("view")
  local GameSetFrameBaseHideUITitle = getglobal("GameSetFrameBaseLayersScrollHideUITitle")
  local GameSetFrameBaseHideUISwitch = getglobal("GameSetFrameBaseLayersScrollHideUISwitch")
  if CurWorld ~= nil and CurWorld:isGameMakerRunMode() and CurMainPlayer and CurMainPlayer.getViewMode ~= nil then
    local vmode = CurMainPlayer:getViewMode()
    local vi = 0
    if vmode == 0 then
      vi = 1
    elseif vmode == 2 then
      vi = 2
    elseif vmode == 1 then
      vi = 3
    elseif vmode == 3 then
      vi = 4
    end
    TemplateTickBtn_SingleSelect(m_TickBtn_ViewInfo, vi)
  elseif viewVal == 1 then
    TemplateTickBtn_SingleSelect(m_TickBtn_ViewInfo, 1)
  elseif viewVal == 2 then
    TemplateTickBtn_SingleSelect(m_TickBtn_ViewInfo, 3)
  elseif viewVal == 4 then
    TemplateTickBtn_SingleSelect(m_TickBtn_ViewInfo, 4)
  else
    TemplateTickBtn_SingleSelect(m_TickBtn_ViewInfo, 2)
  end
  SetGameModeRuleSwitchState(GMRULE_SHOW_DAMAGE)
  SetGameModeRuleSwitchState(GMRULE_SHOW_BLOOD_BAR)
  local uiskin = SkinConfigCtrl.getCurUseSkinId() - 1
  print("load_uiskin = ", uiskin)
  if uiskin == 2 then
    TemplateTickBtn_SingleSelect(m_TickBtn_UISkinInfo, 2)
  elseif uiskin == 3 then
    TemplateTickBtn_SingleSelect(m_TickBtn_UISkinInfo, 3)
  elseif uiskin == 4 then
    TemplateTickBtn_SingleSelect(m_TickBtn_UISkinInfo, 4)
  else
    TemplateTickBtn_SingleSelect(m_TickBtn_UISkinInfo, 1)
  end
  if not isAbroadEvn() then
    if ClientCurGame and ClientCurGame:isInGame() and not CanShowLeftSet() then
      GameSetFrameBaseHideUISwitch:Show()
      GameSetFrameBaseHideUITitle:Show()
      SetSwitchBtnState("GameSetFrameBaseLayersScrollHideUISwitch", GetIWorldConfig():getGameData("hideui"))
    else
      GameSetFrameBaseHideUISwitch:Hide()
      GameSetFrameBaseHideUITitle:Hide()
    end
  end
  local bright = GetIWorldConfig():getGameData("screenbright")
  if GetClientInfo():isAndroid() then
    bright = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getScreenBrightness"):setSignature("()F"):build():invokeStatic():getFloat()
    bright = bright * 100
  elseif GetClientInfo():isApple() and SdkManager.getScreenBrightness then
    bright = SdkManager:getScreenBrightness()
    bright = bright * 100
  end
  getglobal("GameSetFrameBaseLayersScrollBrightnessBar"):SetValue(bright)
  getglobal("GameSetFrameBaseLayersScrollVolumeBar"):SetValue(GetIWorldConfig():getGameData("musicvolume"))
  getglobal("GameSetFrameBaseLayersScrollSoundVolumeBar"):SetValue(GetIWorldConfig():getGameData("volume"))
  SetSoundVolume(GetIWorldConfig():getGameData("volume"))
  SetSwitchBtnState("GameSetFrameBaseLayersScrollMusicSwitch", GetIWorldConfig():getGameData("musicopen"))
  SetSwitchBtnState("GameSetFrameBaseLayersScrollSoundSwitch", GetIWorldConfig():getGameData("soundopen"))
  SetSwitchBtnState("GameSetFrameBaseLayersScrollVoiceSwitch", GetIWorldConfig():getGameData("voiceopen"))
  SetSwitchBtnState("GameSetFrameBaseLayersScrollHideUISwitch", GetIWorldConfig():getGameData("hideui"))
  SettingFrameIsShowSwitchEnvBtn()
end

function UpdateScreenBright()
  local brightnessBar = getglobal("GameSetFrameBaseLayersScrollBrightnessBar")
  if brightnessBar and brightnessBar:IsShown() then
    brightnessBar:SetValue(GetIWorldConfig():getGameData("screenbright"))
  end
end

function UpdateUITypeBtnName()
  local normalName = getglobal("GameSetFrameBaseLayersScrollUINormalBtnName")
  local creataName = getglobal("GameSetFrameBaseLayersScrollUICreataBtnName")
  normalName:SetText(GetS(1000041))
  creataName:SetText(GetS(1000042))
end

function UpdateUITypeBtnState()
  local state = getkv("UIType")
  if state == "Normal" or GetIsNorecognition() and state == "None" then
    getglobal("GameSetFrameBaseLayersScrollUINormalBtnTick"):Show()
    getglobal("GameSetFrameBaseLayersScrollUICreataBtnTick"):Hide()
  else
    getglobal("GameSetFrameBaseLayersScrollUINormalBtnTick"):Hide()
    getglobal("GameSetFrameBaseLayersScrollUICreataBtnTick"):Show()
  end
end

function SetUITypeBtnClick()
  local id = this:GetClientID()
  if id == 1 then
    getglobal("GameSetFrameBaseLayersScrollUINormalBtnTick"):Show()
    getglobal("GameSetFrameBaseLayersScrollUICreataBtnTick"):Hide()
  else
    getglobal("GameSetFrameBaseLayersScrollUINormalBtnTick"):Hide()
    getglobal("GameSetFrameBaseLayersScrollUICreataBtnTick"):Show()
  end
  
  local function callback()
    if id == 1 then
      setkv("UIType", "Normal")
    else
      setkv("UIType", "Creata")
    end
    standReportEvent(2901, "BASIC_SETTINGS_TOP", "Confirm", "click", {standby1 = id})
    if IsIosPlatform() then
      getglobal("MessageBoxFrame"):Hide()
    else
      GameExit()
    end
  end
  
  local text = GetS(1000043)
  if IsIosPlatform() then
    text = GetS(1000044)
  end
  standReportEvent(2901, "BASIC_SETTINGS_TOP", "Confirm", "view")
  MessageBox(4, text, callback, nil, nil, nil, true)
  getglobal("MessageBoxFrame"):SetClientString("SetUIType")
end

function GameSetFrameControl_OnLoad()
  if GetClientInfo():isPC() then
    getglobal("GameSetFrameControlClassicalTitle"):Hide()
    getglobal("GameSetFrameControlClassicalSwitch"):Hide()
    getglobal("GameSetFrameControlRockerTitle"):Hide()
    getglobal("GameSetFrameControlRockerSwitch"):Hide()
    getglobal("GameSetFrameControlSensitivityTitle"):SetPoint("topleft", "GameSetFrameControl", "topleft", 31, 35)
  else
    getglobal("GameSetFrameControlClassicalTitle"):Show()
    getglobal("GameSetFrameControlClassicalSwitch"):Show()
    getglobal("GameSetFrameControlRockerTitle"):Show()
    getglobal("GameSetFrameControlRockerSwitch"):Show()
    getglobal("GameSetFrameControlSensitivityTitle"):SetPoint("topleft", "GameSetFrameControl", "topleft", 31, 35)
  end
end

function GameSetFrameControl_OnShow()
  getglobal("GameSetFrameBodyTitleName"):SetText(GetS(585))
  UpdateControlSet()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameControl"):IsReshow() then
    Log("GameSetFrameControl_OnShow setOperateUI(true)")
    ClientCurGame:setOperateUI(true)
  end
  if GetClientInfo():isMobile() then
    getglobal("GameSetFrameControlQHeartTitle"):Show()
    getglobal("GameSetFrameControlQHeartSwitch"):Show()
  else
    getglobal("GameSetFrameControlQHeartTitle"):Hide()
    getglobal("GameSetFrameControlQHeartSwitch"):Hide()
  end
  if GetClientInfo():isMobile() then
    if UGCModeMgr and UGCModeMgr.IsUGCMode and UGCModeMgr:IsUGCMode() then
      getglobal("GameSetFrameControlClassicalTitle"):Hide()
      getglobal("GameSetFrameControlClassicalSwitch"):Hide()
      getglobal("GameSetFrameControlRockerTitle"):Hide()
      getglobal("GameSetFrameControlRockerSwitch"):Hide()
    else
      getglobal("GameSetFrameControlClassicalTitle"):Show()
      getglobal("GameSetFrameControlClassicalSwitch"):Show()
      getglobal("GameSetFrameControlRockerTitle"):Show()
      getglobal("GameSetFrameControlRockerSwitch"):Show()
    end
  end
end

function GameSetFrameControl_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameControl"):IsRehide() then
    Log("GameSetFrameControl_OnHide setOperateUI(false)")
    ClientCurGame:setOperateUI(false)
  end
end

function UpdateControlSet()
  getglobal("GameSetFrameControlSensitivityBar"):SetValue(GetIWorldConfig():getGameData("sensitivity"))
  SetSwitchBtnState("GameSetFrameControlReversalYSwitch", GetIWorldConfig():getGameData("reversalY"))
  SetSwitchBtnState("GameSetFrameControlLeftHandedSwitch", GetIWorldConfig():getGameData("lefthanded"))
  SetSwitchBtnState("GameSetFrameControlQHeartSwitch", GetIWorldConfig():getGameData("sight"))
  SetSwitchBtnState("GameSetFrameControlAutoJumpSwitch", GetIWorldConfig():getGameData("autojump"))
  SetSwitchBtnState("GameSetFrameControlCameraShakeSwitch", GetIWorldConfig():getGameData("camerashake"))
  SetSwitchBtnState("GameSetFrameControlRadarSteeringSwitch", GetIWorldConfig():getGameData("radarSteering"))
  SetControlMoveSwithState()
end

function ControlMoveSwitch_OnClick()
  if GetIWorldConfig():getGameData("classical") > 0 then
    GetIWorldConfig():setGameData("classical", 0)
    GetIWorldConfig():setGameData("rocker", 1)
  else
    GetIWorldConfig():setGameData("classical", 1)
    GetIWorldConfig():setGameData("rocker", 0)
  end
  SetControlMoveSwithState()
  GetClientInfo():appalyGameSetData()
end

function SetControlMoveSwithState()
  local classicalCheck = getglobal("GameSetFrameControlClassicalSwitchCheck")
  local rockerCheck = getglobal("GameSetFrameControlRockerSwitchCheck")
  if GetIWorldConfig():getGameData("classical") > 0 then
    rockerCheck:Hide()
    classicalCheck:Show()
  else
    classicalCheck:Hide()
    rockerCheck:Show()
  end
  local radarSteeringVal = GetIWorldConfig():getGameData("radarSteering")
  local radarSteeringWarning = getglobal("GameSetFrameControlRadarSteeringWarning")
  if radarSteeringVal == 0 then
    radarSteeringWarning:SetText("(" .. GetS(3908) .. ")")
  else
    radarSteeringWarning:SetText("(" .. GetS(3909) .. ")")
  end
end

function GameSetFrameAdvanced_OnShow()
  getglobal("GameSetFrameBodyTitleName"):SetText(GetS(586))
  InitUIBlockInfo()
  UpdateAdvancedSet()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameAdvanced"):IsReshow() then
    Log("GameSetFrameAdvanced_OnShow setOperateUI(true)")
    ClientCurGame:setOperateUI(true)
  end
end

function GameSetFrameAdvanced_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameAdvanced"):IsRehide() then
    Log("GameSetFrameAdvanced_OnHide setOperateUI(false)")
    ClientCurGame:setOperateUI(false)
  end
end

function UpdateAdvancedSet()
  print("UpdateAdvancedSet:")
  local graphicval = GetIWorldConfig():getGameData("graphic_setting")
  TickBtnOnClick_GraphicSettingSet(graphicval)
  local m_TickBtn_VDistanceInfo = GetVDistanceInfoBtn()
  local viewDval = GetIWorldConfig():getGameData("view_distance")
  if viewDval == 1 then
    TemplateTickBtn_SingleSelect(m_TickBtn_VDistanceInfo, 1)
  elseif viewDval == 2 then
    TemplateTickBtn_SingleSelect(m_TickBtn_VDistanceInfo, 2)
  elseif viewDval == 3 then
    TemplateTickBtn_SingleSelect(m_TickBtn_VDistanceInfo, 3)
  elseif viewDval == 5 then
    TemplateTickBtn_SingleSelect(m_TickBtn_VDistanceInfo, 4)
  elseif viewDval == 8 then
    TemplateTickBtn_SingleSelect(m_TickBtn_VDistanceInfo, 5)
  end
  local m_TickBtn_TreeShapeInfo = GetTreeShapeInfoBtn()
  local treeShapeVal = GetIWorldConfig():getGameData("treeshape")
  if treeShapeVal == 0 then
    TemplateTickBtn_SingleSelect(m_TickBtn_TreeShapeInfo, 1)
  else
    TemplateTickBtn_SingleSelect(m_TickBtn_TreeShapeInfo, 2)
  end
  if GetClientInfo():isMobile() then
    getglobal("GameSetFrameAdvancedLayersScrollVibrateTitle"):Show()
    getglobal("GameSetFrameAdvancedLayersScrollVibrateSwitch"):Show()
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollVibrateSwitch", GetIWorldConfig():getGameData("vibrate"))
    getglobal("GameSetFrameAdvancedLayersScrollShadowTitle"):Show()
    getglobal("GameSetFrameAdvancedLayersScrollReflectTitle"):Show()
    getglobal("GameSetFrameAdvancedLayersScrollShadowSwitch"):Show()
    getglobal("GameSetFrameAdvancedLayersScrollReflectSwitch"):Show()
  else
    repeat
      getglobal("GameSetFrameAdvancedLayersScrollVibrateTitle"):Hide()
      getglobal("GameSetFrameAdvancedLayersScrollVibrateSwitch"):Hide()
      getglobal("GameSetFrameAdvancedLayersScrollShadowTitle"):Show()
      getglobal("GameSetFrameAdvancedLayersScrollReflectTitle"):Show()
      getglobal("GameSetFrameAdvancedLayersScrollShadowSwitch"):Show()
      getglobal("GameSetFrameAdvancedLayersScrollReflectSwitch"):Show()
      do break end -- pseudo-goto
      getglobal("GameSetFrameAdvancedLayersScrollShadowTitle"):Hide()
      getglobal("GameSetFrameAdvancedLayersScrollReflectTitle"):Hide()
      getglobal("GameSetFrameAdvancedLayersScrollShadowSwitch"):Hide()
      getglobal("GameSetFrameAdvancedLayersScrollReflectSwitch"):Hide()
    until true
  end
  SetSwitchBtnState("GameSetFrameAdvancedLayersScrollShadowSwitch", GetIWorldConfig():getGameData("shadow"))
  SetSwitchBtnState("GameSetFrameAdvancedLayersScrollReflectSwitch", GetIWorldConfig():getGameData("reflect"))
  SetSwitchBtnState("GameSetFrameAdvancedLayersScrollFogSwitch", 0 < GetIWorldConfig():getGameData("fog") and 1 or 0)
  SetSwitchBtnState("GameSetFrameAdvancedLayersScrollHighSkyPlaneSwitch", 0 < GetIWorldConfig():getGameData("high_skyplane") and 1 or 0)
  SetSwitchBtnState("GameSetFrameAdvancedLayersScrollCausticsSwitch", GetIWorldConfig():getGameData("caustics"))
  SetSwitchBtnState("GameSetFrameAdvancedLayersScrollGodRaySwitch", GetIWorldConfig():getGameData("godray"))
  SetSwitchBtnState("GameSetFrameAdvancedLayersScrollPlantFlutterSwitch", GetIWorldConfig():getGameData("plantflutter"))
  if GetIWorldConfig():hasGameData("limiteFps") == true then
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollLimiteFpsSwitchBtn", GetIWorldConfig():getGameData("limiteFps"))
  else
    SetSwitchBtnState("GameSetFrameAdvancedLayersScrollLimiteFpsSwitchBtn", 0)
    GetIWorldConfig():setGameData("limiteFps", 0)
  end
  local seedFont = getglobal("GameSetFrameAdvancedLayersScrollSeed")
  local seedBkg = getglobal("GameSetFrameAdvancedLayersScrollSeedBkg")
  local seedTitle = getglobal("GameSetFrameAdvancedLayersScrollSeedTitle")
  local seedCopyBtn = getglobal("GameSetFrameAdvancedLayersScrollCopyBtn")
  seedFont:Show()
  seedBkg:Show()
  seedTitle:Show()
  if ClientCurGame and ClientCurGame:isInGame() then
    local gameType = AccountManager:getMultiPlayer()
    if gameType == 2 then
      seedFont:Hide()
      seedBkg:Hide()
      seedTitle:Hide()
      seedCopyBtn:Hide()
    end
    local seed = AccountManager:getCurWorldSeed()
    if seed ~= "" then
      seedFont:SetText(seed)
      seedCopyBtn:Show()
    else
      seedFont:SetText(GetS(58))
    end
  else
    seedFont:SetText(GetS(3592))
  end
end

function SeedNetworkDiagnose_OnClick()
  if GetClientInfo():isAndroid() and Android:IsBlockArt() then
    InvocationBuilder():setClassName("org/appplay/lib/AppPlayNetwork"):setMethodName("networkDiagnose"):setSignature("()V"):build():invokeStatic()
  end
  SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeAll", MNSandbox.SandboxContext())
end

function FPS_OnClick()
  DebugMgr:renderInfoSwitchFPS()
end

function Physx_OnClick(...)
  DebugMgr:renderInfoSwitchPhysx()
end

function GameSetFrameOther_OnLoad()
  local appid = GetClientInfo():getApiId()
  if appid < 300 then
    getglobal("GameSetFrameOtherLayersScrollAgreement"):SetText(GetS(3866))
    getglobal("GameSetFrameOtherLayersScrollAgreement3"):SetText(GetS(3868))
    getglobal("GameSetFrameOtherLayersScrollAgreement"):Show()
    getglobal("GameSetFrameOtherLayersScrollAgreement2"):Hide()
    getglobal("GameSetFrameOtherLayersScrollAgreement3"):Show()
    getglobal("GameSetFrameOtherLayersScrollAgreement4"):Hide()
  elseif 300 < appid then
    getglobal("GameSetFrameOtherLayersScrollAgreement"):SetText(GetS(9225))
    getglobal("GameSetFrameOtherLayersScrollAgreement"):Show()
    getglobal("GameSetFrameOtherLayersScrollAgreement2"):Hide()
    getglobal("GameSetFrameOtherLayersScrollAgreement3"):Hide()
    getglobal("GameSetFrameOtherLayersScrollAgreement4"):Hide()
  end
  if GetIWorldConfig():getGameData("fpsbuttom") == 1 then
    DebugMgr:setRenderInfoFPS(false)
  else
    DebugMgr:setRenderInfoFPS(true)
  end
  if GetIWorldConfig():getGameData("physxparam") == 1 then
    DebugMgr:setRenderInfoPhysx(true)
  else
    DebugMgr:setRenderInfoPhysx(false)
  end
end

function GameSetFrameOther_OnShow()
  getglobal("GameSetFrameBodyTitleName"):SetText(GetS(6212))
  UpdateOtherSet()
  if GetClientInfo():getApiId() == 6 then
    getglobal("GameSetFrameOtherLayersScrollAbout"):Show()
    local version = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion())
    getglobal("GameSetFrameOtherLayersScrollAboutTitle"):SetText("\232\191\183\228\189\160\228\184\150\231\149\140(" .. version .. ")")
    local text = "\232\182\133\229\165\189\231\142\169\230\178\153\231\155\146\229\136\155\233\128\160\230\137\139\230\184\184\239\188\140\233\154\143\230\151\182\233\154\143\229\156\176\232\129\148\230\156\186\229\164\167\230\136\152\n\232\129\148\231\179\187\229\174\162\230\156\141\239\188\154\229\174\152\230\150\185QQ\231\190\164  238888083\n\230\156\172\230\184\184\230\136\143\231\137\136\230\157\131\229\189\146\230\183\177\229\156\179\229\184\130\232\191\183\228\189\160\231\142\169\231\167\145\230\138\128\230\156\137\233\153\144\229\133\172\229\143\184\230\137\128\230\156\137\239\188\140\230\184\184\230\136\143\228\184\173\231\154\132\230\150\135\229\173\151\227\128\129\229\155\190\231\137\135\231\173\137\229\134\133\229\174\185\229\157\135\228\184\186\230\184\184\230\136\143\231\137\136\230\157\131\230\137\128\230\156\137\232\128\133\231\154\132\228\184\170\228\186\186\230\128\129\229\186\166\230\136\150\231\171\139\229\156\186\239\188\140\231\130\171\229\189\169\228\186\146\229\138\168\239\188\136\228\184\173\229\155\189\231\148\181\228\191\161\239\188\137\229\175\185\230\173\164\228\184\141\230\137\191\230\139\133\228\187\187\228\189\149\230\179\149\229\190\139\232\180\163\228\187\187\227\128\130"
    getglobal("GameSetFrameOtherLayersScrollAboutContent"):SetText(text, 255, 255, 255)
  else
    getglobal("GameSetFrameOtherLayersScrollAbout"):Hide()
  end
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameOther"):IsReshow() then
    Log("GameSetFrameOther setOperateUI(true)")
    ClientCurGame:setOperateUI(true)
  end
  getglobal("GameSetFrameOtherLayersScrollNetworkDiagnose"):Hide()
  if if_open_show_fps() then
    getglobal("GameSetFrameOtherLayersScrollSwitchFPS"):Show()
    getglobal("GameSetFrameOtherLayersScrollTitleFPS"):Show()
  else
    getglobal("GameSetFrameOtherLayersScrollSwitchFPS"):Hide()
    getglobal("GameSetFrameOtherLayersScrollTitleFPS"):Hide()
  end
  ShowCloseAccountBtn()
  ShowOverseaPolisyFrameFont()
  GameSetFrameOther_ReLayoutItems()
end

function GameSetFrameOther_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameOther"):IsRehide() then
    Log("GameSetFrameOther_OnHide setOperateUI(false)")
    ClientCurGame:setOperateUI(false)
  end
end

function GameSetFrameOtherAboutMoreGameBtn_OnClick()
  SdkManager:moreGameEgame()
end

function GameSetFrameOther_OnClickCleanCache()
  GetInst("CleanCacheService"):PopupCleanCacheDlg({standby2 = 2})
end

function GetGameSetData_LocalChatBubble()
  local state = GetIWorldConfig():getGameData("LocalChatBubble")
  return (state == 0 or state == 1) and 1 or 2
end

function SetGameSetData_LocalChatBubble(state)
  if state == 0 then
    state = 2
  end
  GetIWorldConfig():setGameData("LocalChatBubble", state)
end

function GetGameSetData_IgnoreFriendAdd()
  local state = getkv("IgnoreFriendAdd") or 0
  if state == 0 then
    return 2
  end
  return state
end

function SetGameSetData_IgnoreFriendAdd(state)
  if state == 0 then
    state = 2
  end
  setkv("IgnoreFriendAdd", state)
end

function UpdateOtherSet()
  SetSwitchBtnState("GameSetFrameOtherLayersScrollPopUpsSwitch", GetIWorldConfig():getGameData("popups"))
  SetSwitchBtnState("GameSetFrameOtherLayersScrollSwitchFPS", GetIWorldConfig():getGameData("fpsbuttom"))
  SetSwitchBtnState("GameSetFrameOtherLayersScrollPhysxParamSwitch", GetIWorldConfig():getGameData("physxparam"))
  SetSwitchBtnState("GameSetFrameOtherLayersScrollCanTraceSwitch", GetIWorldConfig():getGameData("cantrace"))
  SetSwitchBtnState("GameSetFrameOtherLayersScrollDeveloperFloatSwitch", GetIWorldConfig():getGameData("developerfloat"))
  SetSwitchBtnState("GameSetFrameOtherBotLamiSwitch", GetIWorldConfig():getGameData("botlami"))
  local musicMgr = GetInst("QQMusicPlayerManager")
  if musicMgr then
    local openstatus = GetInst("QQMusicPlayerManager"):GetOpenStatus()
    SetSwitchBtnState("GameSetFrameOtherLayersScrollQQPlayerSwitch", openstatus)
  end
  SetSwitchBtnState("GameSetFrameOtherLayersScrollInviteSwitch", GetIWorldConfig():getGameData("InviteSwitch"))
  SetSwitchBtnState("GameSetFrameOtherLayersScrollLocalChatBubbleSwitch", GetGameSetData_LocalChatBubble())
  SetSwitchBtnState("GameSetFrameOtherLayersScrollIgnoreFriendAddSwitch", GetGameSetData_IgnoreFriendAdd())
  SetSwitchBtnState("GameSetFrameOtherComboTimerSwitch", GetIWorldConfig():getGameData("combo_timer"))
  if GetInst("CleanCacheService"):checkIsOpened() then
    getglobal("GameSetFrameOtherLayersScrollCleanCache"):Show()
  else
    getglobal("GameSetFrameOtherLayersScrollCleanCache"):Hide()
  end
  local isSupportAutoUpload = GetInst("UploadMapMgr") and GetInst("UploadMapMgr"):IsSupportMapUploadV2() or false
  if isSupportAutoUpload then
    DebugUploadMap("\229\144\142\229\143\176\233\133\141\231\189\174\228\184\141\231\172\166\229\144\136")
    getglobal("GameSetFrameOtherLayersScrollAutoUploadMapTitle"):Show()
    getglobal("GameSetFrameOtherLayersScrollAutoUploadMapSwitch"):Show()
    getglobal("GameSetFrameOtherLayersScrollUploadMapWithWWANTitle"):Show()
    getglobal("GameSetFrameOtherLayersScrollUploadMapWithWWANSwitch"):Show()
    SetSwitchBtnState("GameSetFrameOtherLayersScrollAutoUploadMapSwitch", GetClientInfo():getGameData("AutoUploadMap"))
    if GetClientInfo():getGameData("FirstSetAutoUploadMap") ~= 1 then
      SetSwitchBtnState("GameSetFrameOtherLayersScrollAutoUploadMapSwitch", 1)
    end
    SetSwitchBtnState("GameSetFrameOtherLayersScrollUploadMapWithWWANSwitch", GetClientInfo():getGameData("UploadMapWithWWAN"))
  else
    getglobal("GameSetFrameOtherLayersScrollAutoUploadMapTitle"):Hide()
    getglobal("GameSetFrameOtherLayersScrollAutoUploadMapSwitch"):Hide()
    getglobal("GameSetFrameOtherLayersScrollUploadMapWithWWANTitle"):Hide()
    getglobal("GameSetFrameOtherLayersScrollUploadMapWithWWANSwitch"):Hide()
  end
  local m_TickBtn_BlockInfo = GetBlockShapeInfoBtn()
  local treeShapeVal = GetIWorldConfig():getGameData("blockshape")
  if treeShapeVal == 0 then
    TemplateTickBtn_SingleSelect(m_TickBtn_BlockInfo, 1)
  else
    TemplateTickBtn_SingleSelect(m_TickBtn_BlockInfo, 2)
  end
end

local Hotkey_Type_Max_Num = 5
local Hotkey_Item_Max_Num = 19
local t_HotKeyType = {}
local t_HotKey = {}
local CurSetHotKey

function ModifyKey(keycode)
  if keycode == 27 and ClientCurGame:isInModifyKey() then
    ClearHotkey()
    return
  end
  local keyName = DefMgr:getKeyName(keycode)
  if keyName == "" then
    ShowGameTips(GetS(3586), 3)
  else
    local keyName = getglobal(CurSetHotKey):GetClientString()
    local conflictKeyName = GetClientInfo():getHotkeyName(keycode)
    if conflictKeyName ~= "" and keyName ~= conflictKeyName then
      local hotkeyDef = DefMgr:getHotkeyDefByKey(conflictKeyName)
      if hotkeyDef ~= nil then
        ShowGameTips(GetS(3587) .. hotkeyDef.Name)
        GetClientInfo():setOneKeyBindCode(conflictKeyName, 0)
      end
    end
    GetClientInfo():setOneKeyBindCode(keyName, keycode)
    UpdateHotkeyBox()
    ClearHotkey()
  end
end

function HotkeyItemTemplateChooseBtn_OnClick()
  local checkBkg = getglobal(this:GetName() .. "CheckBkg")
  local name = getglobal(this:GetName() .. "Name")
  if ClientCurGame and ClientCurGame:isInModifyKey() then
    print("111:")
    local frameName = CurSetHotKey
    ClearHotkey()
    if frameName == nil or this:GetParent() ~= frameName then
      checkBkg:Show()
      name:SetTextColor(55, 54, 49)
      ShowGameTips(GetS(3591), 3)
      ClientCurGame:setInModifyKey(true)
      CurSetHotKey = this:GetParent()
    end
  else
    print("222:")
    checkBkg:Show()
    name:SetTextColor(55, 54, 49)
    ShowGameTips(GetS(3591), 3)
    ClientCurGame:setInModifyKey(true)
    CurSetHotKey = this:GetParent()
  end
end

function RecoveryDefaultHotKey()
  local num = DefMgr:getHotkeyNum()
  for i = 1, num do
    local hotkeyDef = DefMgr:getHotkeyDef(i)
    if hotkeyDef ~= nil then
      GetClientInfo():setOneKeyBindCode(hotkeyDef.FuncName, hotkeyDef.DefaultCode)
    end
  end
  UpdateHotkeyBox()
end

function UpdateHotkeyBox()
  print("UpdateHotkeyBox:")
  local height = 10
  local typeNum = #t_HotKeyType
  for i = 1, Hotkey_Type_Max_Num do
    local type = getglobal("HotkeyBoxType" .. i)
    if i <= typeNum then
      type:Show()
      local title = getglobal(type:GetName() .. "Title")
      title:SetText(t_HotKeyType[i].Name)
      height = height + UpdateHotkey2Type(t_HotKeyType[i].Type, i)
      print("i = ", i, ", height = ", height)
    else
      type:Hide()
    end
  end
  if height < 441 then
    getglobal("HotkeyBoxPlane"):SetHeight(441)
  else
    getglobal("HotkeyBoxPlane"):SetHeight(height)
  end
end

function GetHotkey2Type(type)
  local t_hotkey = {}
  for i = 1, #t_HotKey do
    if t_HotKey[i].Type == type then
      table.insert(t_hotkey, t_HotKey[i])
    end
  end
  return t_hotkey
end

function UpdateHotkey2Type(type, index)
  local typeName = getglobal("HotkeyBoxType" .. index)
  local t_hotkey = GetHotkey2Type(type)
  local num = #t_hotkey
  for i = 1, Hotkey_Item_Max_Num do
    local hotkeyItem = getglobal(typeName:GetName() .. "Item" .. i)
    if i <= num then
      hotkeyItem:Show()
      hotkeyItem:SetClientString(t_hotkey[i].FuncName)
      local desc = getglobal(hotkeyItem:GetName() .. "Desc")
      local chooseName = getglobal(hotkeyItem:GetName() .. "ChooseBtnName")
      desc:SetText(t_hotkey[i].Name)
      local code = GetGameInfo():GetGameHotkey(t_hotkey[i].FuncName)
      if code < 0 then
        code = t_hotkey[i].DefaultCode
      end
      local keyName = DefMgr:getKeyName(code)
      if keyName == "" then
        chooseName:SetText(GetS(3585))
      else
        chooseName:SetText(keyName)
      end
    else
      hotkeyItem:SetClientString("")
      hotkeyItem:Hide()
    end
  end
  local height = 0
  local row = math.ceil(num / 3)
  height = row * 62 + 73
  typeName:SetHeight(height)
  return height
end

function GameSetFrameHotkey_OnLoad()
  for i = 1, Hotkey_Type_Max_Num do
    local type = getglobal("HotkeyBoxType" .. i)
    if i == 1 then
      type:SetPoint("top", "HotkeyBoxPlane", "top", 0, 0)
    else
      local index = i - 1
      local preType = getglobal("HotkeyBoxType" .. index)
      type:SetPoint("top", preType:GetName(), "bottom", 0, 0)
    end
  end
  LoadHotkeyTable()
end

function GameSetFrameHotkey_OnShow()
  getglobal("GameSetFrameBodyTitleName"):SetText(GetS(1338))
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameHotkey"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  SetArchiveDealMsg(false)
  ClearHotkey()
  if #t_HotKey == 0 then
    GameSetFrameHotkey_OnLoad()
  end
  getglobal("HotkeyBox"):resetOffsetPos()
  UpdateHotkeyBox()
end

function ClearHotkey()
  if CurSetHotKey ~= nil then
    local bkg = getglobal(CurSetHotKey .. "ChooseBtnCheckBkg")
    local name = getglobal(CurSetHotKey .. "ChooseBtnName")
    bkg:Hide()
    name:SetTextColor(255, 216, 0)
  end
  ClientCurGame:setInModifyKey(false)
  CurSetHotKey = nil
end

function GameSetFrameHotkey_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("GameSetFrameHotkey"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  SetArchiveDealMsg(true)
  ClearHotkey()
end

function GetHotkeyType(type)
  for i = 1, #t_HotKeyType do
    if t_HotKeyType[i].Type == type then
      return i, true
    end
  end
  return 0, false
end

function HasHotkey(index, id)
  for i = 1, #t_HotKeyType[index].KeyIDs do
    if id == t_HotKeyType[index].KeyIDs[i] then
      return true
    end
  end
  return false
end

function LoadHotkeyType(hotkeyDef)
  local index, hasType = GetHotkeyType(hotkeyDef.Type)
  if not hasType then
    table.insert(t_HotKeyType, {
      Type = hotkeyDef.Type,
      Name = hotkeyDef.TypeName,
      KeyIDs = {
        hotkeyDef.ID
      }
    })
  elseif not HasHotkey(index, hotkeyDef.ID) then
    table.insert(t_HotKeyType[index].KeyIDs, hotkeyDef.ID)
  end
end

function LoadHotkeyTable()
  t_HotKeyType = {}
  t_HotKey = {}
  local num = DefMgr:getHotkeyNum()
  for i = 1, num do
    local hotkeyDef = DefMgr:getHotkeyDef(i)
    if hotkeyDef ~= nil then
      LoadHotkeyType(hotkeyDef)
      table.insert(t_HotKey, hotkeyDef)
    end
  end
end

local Free_Modify_Num = 1

function NickModifyFrame_OnShow()
  local edit = getglobal("NickModifyFrameContentNameEdit")
  local costFont = getglobal("NickModifyFrameContentNeedCost")
  local modifyNum = AccountManager:getAccountData():getNickModify()
  edit:Clear()
  local enablealternick = if_open_alter_name()
  edit:enableEdit(enablealternick)
  local env = get_game_env()
  local is_debug = LuaInterface and LuaInterface:isdebug() or false
  local is_UseChangeNameCard = g_ChangeNameCard.callback and true or false
  if env == 1 or is_debug == true or is_UseChangeNameCard then
    edit:enableEdit(true)
  end
  local cost = 0
  if modifyNum < Free_Modify_Num or g_ChangeNameCard.callback then
    costFont:SetText(0)
    cost = 0
  else
    local renameCost = AccountManager:getAccountData():getNickModifyCost()
    costFont:SetText(renameCost)
    cost = renameCost
  end
  local hasMini = AccountManager:getAccountData():getMiniCoin()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("NickModifyFrame"):IsReshow() then
    Log("NickModifyFrame_OnShow setOperateUI(true)")
    ClientCurGame:setOperateUI(true)
  end
  SetCurEditBox("NickModifyFrameContentNameEdit")
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("NickModifyFrame", {enableEscapeClose = true, onAccelKey_Escape = NickModifyFrameCancelBtn_OnClick}, true, true)
  end
  costFont:Hide()
  getglobal("NickModifyFrameContentNeedCostBkg"):Hide()
  getglobal("NickModifyFrameContentCostIcon"):Hide()
  getglobal("NickModifyFrameContentNeedCostTitle"):Hide()
end

function NickModifyFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("NickModifyFrame"):IsRehide() then
    Log("NickModifyFrame_OnHide setOperateUI(false)")
    ClientCurGame:setOperateUI(false)
  end
  g_ChangeNameCard.callback = nil
end

function NickModifyNameEdit_OnEnterPressed()
  local edit = getglobal("NickModifyFrameContentNameEdit")
  edit:enableEdit(false)
  NickModifyFrameModifyBtn_OnClick()
end

function NickModifyFrameModifyBtn_OnClickCallbackAbroad()
  local isChangeCard = g_ChangeNameCard.callback and true or false
  if not isChangeCard and not CheckCanAlterName() then
    return
  end
  local costMini = 0
  local modifyNum = AccountManager:getAccountData():getNickModify()
  if modifyNum < Free_Modify_Num then
    costMini = 0
  else
    costMini = AccountManager:getAccountData():getNickModifyCost()
  end
  local hasMini = AccountManager:getAccountData():getMiniCoin()
  if costMini <= hasMini or isChangeCard then
    local edit = getglobal("NickModifyFrameContentNameEdit")
    local editText = edit:GetText()
    local appid = GetClientInfo():GetAppId()
    if (GetClientInfo():GetAppId() < 300 or GetClientInfo():GetAppId() == 999) and string.find(editText, "%s") then
      ShowGameTips(GetS(20664), 3)
      return
    end
    local res, msg = CheckNameLawful(editText)
    if not res then
      if msg then
        ShowGameTips(msg, 3)
      end
      return
    end
    if AccountManager:getAccountData():notifyServerAddNickModify(costMini) ~= 0 then
      return
    end
    if AccountManager:requestModifyRole(editText, AccountManager:getRoleModel(), AccountManager:getRoleSkinModel(), false, nil, isChangeCard, isChangeCard) then
      if AccountManager.data_update then
        AccountManager:data_update()
      end
      ShowGameTips(GetS(126) .. editText, 3)
      PEC_ShowRenameReviewUI(true)
      PEC_RefreshNewHomePage()
      if 0 < costMini then
        local name = "\228\191\174\230\148\185\229\144\141\229\173\151"
        StatisticsTools:expenseMiniCoin(name, 1, costMini)
      end
      threadpool:delay(0.5, function()
        if GetInst("UIManager"):GetCtrl("ShopWareInfo") then
          GetInst("UIManager"):GetCtrl("ShopWareInfo"):OnUpdateUI()
        end
      end)
      getglobal("NickModifyFrame"):Hide()
      local strName = ReplaceFilterString(AccountManager:getNickName())
      getglobal("LobbyFrameHeadInfoRoleName"):SetText(strName)
      local nameFrame = GetMiniLobbyRoleInfoNameRichTextFrame()
      if nameFrame then
        nameFrame:SetText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. strName, 53, 84, 84)
      end
      getglobal("PlayerExhibitionCenterRoleInfoName"):SetText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. strName, 61, 69, 70)
      getglobal("GameSetFrameBaseLayersScrollName"):SetText(strName)
      PlayerCenterFrame_dataChange(2)
      if 0 < costMini then
        local name = "\228\191\174\230\148\185\229\144\141\229\173\151"
        StatisticsTools:expenseMiniCoin(name, 1, costMini)
      end
    end
  else
    local lackMiniNum = costMini - hasMini
    local cost, buyNum = GetPayRealCost(lackMiniNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -1, lackMiniNum, costMini, nil, NotEnoughMiniCoinCharge, cost)
  end
end

function NickModifyFrameModifyBtn_OnClickCallback()
  local isChangeCard = g_ChangeNameCard.callback and true or false
  if not isChangeCard and not CheckCanAlterName() then
    return
  end
  local costMini = 0
  local modifyNum = AccountManager:getAccountData():getNickModify()
  if modifyNum < Free_Modify_Num then
    costMini = 0
  else
    costMini = AccountManager:getAccountData():getNickModifyCost()
  end
  local edit = getglobal("NickModifyFrameContentNameEdit")
  local editText = edit:GetText()
  local ret = AccountManager:requestModifyRole(editText, AccountManager:getRoleModel(), AccountManager:getRoleSkinModel(), false, nil, isChangeCard, isChangeCard)
  if AccountManager.data_update then
    AccountManager:data_update()
  end
  if ret then
    ShowGameTips(GetS(20668), 3)
    PEC_ShowRenameReviewUI(true)
    PEC_RefreshNewHomePage()
    threadpool:delay(0.5, function()
      if GetInst("UIManager"):GetCtrl("ShopWareInfo") then
        GetInst("UIManager"):GetCtrl("ShopWareInfo"):OnUpdateUI()
      end
    end)
    getglobal("NickModifyFrame"):Hide()
    local strName = ReplaceFilterString(AccountManager:getNickName())
    getglobal("LobbyFrameHeadInfoRoleName"):SetText(strName)
    local nameFrame = GetMiniLobbyRoleInfoNameRichTextFrame()
    if nameFrame then
      nameFrame:SetText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. strName, 53, 84, 84)
    end
    getglobal("PlayerExhibitionCenterRoleInfoName"):SetText(AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. strName, 61, 69, 70)
    getglobal("GameSetFrameBaseLayersScrollName"):SetText(strName)
    PlayerCenterFrame_dataChange(2)
    if 0 < costMini then
      local name = "\228\191\174\230\148\185\229\144\141\229\173\151"
      StatisticsTools:expenseMiniCoin(name, 1, costMini)
    end
  else
    edit:Clear()
    local renameState = tonumber(AccountManager.get_rename_review and AccountManager.get_rename_review() or 0)
    if renameState == 3 then
      ShowGameTips(GetS(20670), 3)
    end
  end
end

function NickModifyFrameModifyRepetitionNameCheck()
  local edit = getglobal("NickModifyFrameContentNameEdit")
  local isChangeCard = g_ChangeNameCard.callback and true or false
  if not isChangeCard and not CheckCanAlterName() then
    return
  end
  local costMini = 0
  local modifyNum = AccountManager:getAccountData():getNickModify()
  if modifyNum < Free_Modify_Num then
    costMini = 0
  else
    costMini = AccountManager:getAccountData():getNickModifyCost()
  end
  local hasMini = AccountManager:getAccountData():getMiniCoin()
  if costMini <= hasMini or isChangeCard then
    local editText = edit:GetText()
    local appid = GetClientInfo():GetAppId()
    if (GetClientInfo():GetAppId() < 300 or GetClientInfo():GetAppId() == 999) and string.find(editText, "%s") then
      ShowGameTips(GetS(20663), 3)
      edit:Clear()
      return
    end
    if CheckFilterString(editText) then
      return
    end
    if editText == "" then
      ShowGameTips(GetS(45), 3)
      return
    end
    if not AccountManager:requestCheckNickname(editText) then
      ShowGameTips(GetS(46), 3)
      return
    end
    if string.find(editText, "#") then
      ShowGameTips(GetS(358), 3)
      edit:Clear()
      return
    end
    if AccountManager:getAccountData():notifyServerAddNickModify(costMini) ~= 0 then
      return
    end
    MessageBox(5, GetS(32107, editText), function(btn)
      if btn == "left" then
        NickModifyFrameModifyBtn_OnClickCallback()
      end
      edit:enableEdit(true)
    end)
  else
    local lackMiniNum = costMini - hasMini
    local cost, buyNum = GetPayRealCost(lackMiniNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -1, lackMiniNum, costMini, nil, NotEnoughMiniCoinCharge, cost)
    edit:Clear()
  end
end

function NickModifyFrameModifyBtn_OnClick()
  local edit = getglobal("NickModifyFrameContentNameEdit")
  local editText = edit:GetText()
  if CheckFilterString(editText) then
    MessageBox(4, GetS(55718), function(btn)
      edit:SetText("")
    end)
    return
  end
  if IsOverseasVer() or isAbroadEvn() then
    MessageBox(5, GetS(32107, editText), function(btn)
      if btn == "left" then
        NickModifyFrameModifyBtn_OnClickCallbackAbroad()
      end
      edit:enableEdit(true)
      getglobal("NickModifyFrame"):Hide()
    end)
  else
    if DefMgr:checkFilterString(editText) then
      ShowGameTips(GetS(121), 3)
      edit:Clear()
      return
    end
    NickModifyFrameModifyRepetitionNameCheck()
  end
end

function NickModifyFrameCancelBtn_OnClick()
  local edit = getglobal("NickModifyFrameContentNameEdit")
  local editText = edit:GetText()
  if string.find(editText, "#") then
    local cmdText = "#mini" .. "w1006"
    local cmdTextLog = "#mini" .. "log1000"
    if editText == cmdText then
      getglobal("GameSetFrame"):Hide()
      getglobal("JumpEnvFrame"):Show()
    elseif editText == cmdTextLog then
      getglobal("GameSetFrame"):Hide()
      GetInst("UIManager"):Open("Enterlog")
    elseif string.find(editText, "#server") == 1 then
      if string.find(editText, "self") ~= nil then
        _G.UseTestServerIp = "127.0.0.1"
      else
        _G.UseTestServerIp = string.match(editText, "#server(%d+%.%d+%.%d+%.%d+)")
      end
      ShowGameTips("use s ip " .. tostring(_G.UseTestServerIp), 3)
      if GetClientInfo():isAndroid() then
        AccelKey_F5()
      end
    elseif editText == "#miniw1007" and get_game_env() == 11 then
      GetInst("MiniUIManager"):OpenUI("localTestTool", "miniui/miniworld/localTestTool", "localTestToolAutoGen")
    else
      local msg_ = GetClientInfo():checkCmd(editText)
      if msg_ and 0 < #msg_ then
        ShowGameTips(msg_, 3)
      end
    end
  end
  getglobal("NickModifyFrame"):Hide()
end

local OutGameTypeFor4399 = 2

function SetOutGameConfirmFor4399()
  getglobal("SetMenuFrame"):Hide()
  getglobal("OutGameConfirmFrameFor4399"):Show()
end

function OutGameConfirmFrameLeftBtnFor4399_OnClick()
  if OutGameTypeFor4399 == 1 then
    GoToMainMenu()
  elseif OutGameTypeFor4399 == 2 then
    GameExit()
  end
end

function OutGameConfirmFrameRightBtnFor4399_OnClick()
  getglobal("OutGameConfirmFrameFor4399"):Hide()
  threadpool:wait(0.1)
  GetClientInfo():login4399NewSDK()
end

function OutGameConfirmFrameFor4399_OnLoad()
  this:setUpdateTime(1)
  getglobal("OutGameConfirmFrameFor4399Desc"):SetText(GetS(3590), 37, 36, 31)
end

function OutGameConfirmFrameFor4399_OnShow()
  getglobal("OutGameConfirmFrameFor4399CloseTips"):Hide()
  StatisticsTools:send(false, true)
  if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() and not getglobal("OutGameConfirmFrameFor4399"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  if GetInst("UIEditorModelManager") then
    GetInst("UIEditorModelManager"):saveEditorProject()
  end
end

function OutGameConfirmFrameFor4399_OnHide()
  if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() and not getglobal("OutGameConfirmFrameFor4399"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function OutGameConfirmFrameFor4399_OnUpdate()
end

local WaitTimeOutGameConfirm = 10
local OutGameType

function SetOutGameConfirm(type)
  local ispc = LuaInterface:ispc()
  if ispc then
    GTextInput:doKillFocus()
  end
  OutGameType = type
  local apiId = GetClientInfo():GetAppId()
  if apiId == 3 or apiId == 34 or apiId == 13 or apiId == 54 then
    GameDelayExit()
  else
    getglobal("SetMenuFrame"):Hide()
    getglobal("OutGameConfirmFrame"):Show()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushNoMvcUIViewTemplateToHistory("OutGameConfirmFrame")
    end
  end
end

local _TestToolCondtionCache = {tickSecond = 0, clicked = 0}

function OutGameConfirmFrameDesc_OnClick()
  if PlatformUtility:isDevBuild() and PlatformUtility:isPC() or get_game_env() == 1 and AccountManager:getUin() == 1000043025 or get_game_env() == 1 and AccountManager:getUin() == 1000088654 then
    local curTime = os.time()
    if _TestToolCondtionCache.tickSecond ~= curTime then
      _TestToolCondtionCache.tickSecond = curTime
      _TestToolCondtionCache.clicked = 0
    end
    _TestToolCondtionCache.clicked = _TestToolCondtionCache.clicked + 1
    if _TestToolCondtionCache.clicked == 3 then
      threadpool:work(function()
        if not GetInst("MiniUIManager"):IsShown("localTestTool") then
          GetInst("MiniUIManager"):OpenUI("localTestTool", "miniui/miniworld/localTestTool", "localTestToolAutoGen")
        end
      end)
    end
  end
end

function OutGameConfirmFrameLeftBtn_OnClick()
  if OutGameType == 1 then
    GoToMainMenu()
  elseif OutGameType == 2 then
    GameDelayExit()
  end
end

function OutGameConfirmFrameRightBtn_OnClick()
  getglobal("OutGameConfirmFrame"):Hide()
  if GetInst("MiniUIManager"):IsShown("DeveloperScriptEditorAutoGen") and gFunc_ShowCefBrowser then
    gFunc_ShowCefBrowser(true)
  end
end

function OutGameConfirmFrame_OnLoad()
  this:setUpdateTime(1)
  getglobal("OutGameConfirmFrameDesc"):SetText(GetS(3590), 55, 54, 47)
end

function OutGameConfirmFrame_OnShow()
  WaitTimeOutGameConfirm = 10
  getglobal("OutGameConfirmFrame"):AddLevelRecursive()
  local text = GetS(3588, WaitTimeOutGameConfirm)
  getglobal("OutGameConfirmFrameCloseTips"):SetText(text)
  StatisticsTools:send(false, true)
  if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() and not getglobal("OutGameConfirmFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  if GetInst("UIEditorModelManager") then
    GetInst("UIEditorModelManager"):saveEditorProject()
  end
end

function OutGameConfirmFrame_OnHide()
  if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() and not getglobal("OutGameConfirmFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function OutGameConfirmFrame_OnUpdate()
  WaitTimeOutGameConfirm = WaitTimeOutGameConfirm - arg1
  if WaitTimeOutGameConfirm <= 0 then
    this:Hide()
    local apiId = GetClientInfo():GetAppId()
    if apiId == 57 or apiId == 37 then
      SdkManager:sdkLogin()
    end
  else
    local text = GetS(3588, WaitTimeOutGameConfirm)
    getglobal("OutGameConfirmFrameCloseTips"):SetText(text)
  end
end

local WaitTimeCrashToolsOutGameConfirm = 10

function CrashToolsOutGame(str)
  WaitTimeCrashToolsOutGameConfirm = 10
  local text = GetS(3588, WaitTimeCrashToolsOutGameConfirm)
  local desc = GetS(3724)
  getglobal("CrashToolsOutGameFrameDesc"):SetText(desc, 98, 65, 48)
  getglobal("CrashToolsOutGameFrameCloseTips"):SetText(text)
  getglobal("CrashToolsOutGameFrame"):Show()
  StatisticsTools:send(false, true)
  GetInst("MiniUIScheduler"):regGloabel(function()
    ReportCrackToolsInfo()
    GameDelayExit()
  end, 1, 1, WaitTimeCrashToolsOutGameConfirm, false)
end

function CrashToolsOutGameFrame_OnLoad()
  this:setUpdateTime(1)
end

function CrashToolsOutGameFrame_OnUpdate()
  WaitTimeCrashToolsOutGameConfirm = WaitTimeCrashToolsOutGameConfirm - arg1
  if 0 <= WaitTimeCrashToolsOutGameConfirm then
    local text = GetS(3588, WaitTimeCrashToolsOutGameConfirm)
    getglobal("CrashToolsOutGameFrameCloseTips"):SetText(text)
  end
end

function CrashToolsOutGameFrame_OnShow()
end

function CrashToolsOutGameFrame_OnHide()
end

function QQGameLogoFrame_OnLoad()
  this:setUpdateTime(0.1)
end

function QQGameLogoFrame_OnShow()
end

function QQGameLogoFrame_OnHide()
end

function QQGameLogoFrame_OnUpdate()
  if isQQGamePc() then
    if ClientCurGame and ClientCurGame:isInGame() then
      getglobal("QQGameLogoFrame"):SetPoint("bottomleft", "GongNengFrame", "bottomleft", 0, 0)
    else
      getglobal("QQGameLogoFrame"):SetPoint("top", "GongNengFrame", "top", 0, 26)
    end
  end
end

function ScreenshotHighRes_OnClick()
  if ClientCurGame and ClientCurGame:isInGame() and CSOWorld:isGmCommandsEnabled() then
    Snapshot:requestSnapshot(674, 377, true)
  end
end

function SettingFrameLangBtn_OnClick()
  getglobal("GameSetFrame"):Hide()
  getglobal("SwitchLangFrame"):Show()
end

function SettingFrameIsIosVersion()
  local apiid = GetClientInfo():GetAppId()
  Log("SettingFrameIsIosVersion: apiid = " .. apiid)
  if apiid == 45 or apiid == 345 or apiid == 346 or apiid == 999 then
    return true
  else
    return false
  end
end

function SettingFrameIsShowSwitchEnvBtn()
  Log("SettingFrameIsShowSwitchEnvBtn:")
  local btn = getglobal("GameSetFrameChangeEnvBtn")
  btn:Hide()
end

function SettingFrameSwitchEnvBtn_OnClick()
  Log("SettingFrameSwitchEnvBtn_OnClick:")
  ShowSwitchEvnConfirmBox()
end

function GetEnvInfoOfSwitch()
  local env = get_game_env()
  local text = GetS(1117)
  if env == 0 or env == 1 then
    env = 10
    text = GetS(1118)
  else
    if env == 10 then
      env = 0
      text = GetS(1117)
    else
    end
  end
  return env, text
end

function ShowSwitchEvnConfirmBox()
  Log("ShowSwitchEvnConfirmBox:")
  local env = -1
  local text = ""
  env, text = GetEnvInfoOfSwitch()
  Log("env=" .. env .. "text=" .. text)
  
  local function Fun(btn)
    if btn == "left" then
      SwitchEvnBtnConfirmEvent()
      set_game_env(env)
      if IsIosPlatform() then
        if 10 <= env and get_game_lang() == 0 then
          GetIWorldConfig():setGameData("lang", 2)
        elseif env < 10 and get_game_lang() ~= 0 then
          GetIWorldConfig():setGameData("lang", 0)
        end
      end
      GetClientApp():GameExit()
    end
  end
  
  if 0 <= env then
    getglobal("GameSetFrame"):Hide()
    MessageBox(5, GetS(1116, text), Fun)
  end
end

function SwitchEvnBtnConfirmEvent()
  Log("SwitchEvnBtnConfirmEvent:")
  local isNew = 0
  local t = AccountManager:getSvrTime() - CSMgr:getAccountCreateTime()
  if 0 < t and t < 86400 then
    Log("new!")
    isNew = 1
  end
  Log("isNew = " .. isNew .. ", time = " .. t)
  statisticsGameEvent(9010, "%d", isNew)
  StatisticsTools:send(false, true)
  local tag
  local switchEvnDatas = container.load_from_file_by_account and container:load_from_file_by_account("switch_evn") or nil
  if switchEvnDatas then
    print("kekeke load_from_file_by_account:", switchEvnDatas)
    if AccountManager:isSameDay(switchEvnDatas.last_switch_time, os.time()) then
      print("kekeke load_from_file is isSameDay")
      if switchEvnDatas.tag == "switched" then
        tag = "statistics"
        statisticsGameEvent(9011)
        StatisticsTools:send(false, true)
      end
    else
      tag = "switched"
    end
  else
    print("kekeke load_from_file_by_account is nil")
    tag = "switched"
  end
  if tag then
    switchEvnDatas = {
      last_switch_time = os.time(),
      tag = tag
    }
    print("kekeke save_to_file_by_account:", switchEvnDatas)
    if container.save_to_file_by_account then
      container:save_to_file_by_account("switch_evn", switchEvnDatas)
    end
  end
end

function ShowSwitchEnvAndMailFrame(nType)
  Log("SwitchMiniFailed_ShowSwitchEnvFrame: nType = " .. nType)
  if SettingFrameIsIosVersion() then
    do return end
    local frame = getglobal("SwitchEnvAndMailFrame")
    local leftBtn = getglobal("SwitchEnvAndMailFrameLeftBtnName")
    local rightBtn = getglobal("SwitchEnvAndMailFrameRightBtnName")
    local desc = getglobal("SwitchEnvAndMailFrameDesc")
    if nType == 1 then
      frame:SetClientString("\229\175\134\231\160\129\233\148\153\232\175\175")
      leftBtn:SetText(GetS(1115))
      rightBtn:SetText(GetS(3018))
      desc:SetText(GetS(1113))
    elseif nType == 2 then
      frame:SetClientString("\232\180\166\229\143\183\228\184\141\229\173\152\229\156\168\230\136\150\230\156\141\229\138\161\229\153\168\233\148\153\232\175\175")
      leftBtn:SetText(GetS(1115))
      rightBtn:SetText(GetS(3018))
      desc:SetText(GetS(1114))
    else
      frame:SetClientString("\229\175\134\231\160\129\233\148\153\232\175\175")
      leftBtn:SetText(GetS(1115))
      rightBtn:SetText(GetS(3018))
      desc:SetText(GetS(1113))
    end
    getglobal("SwitchEnvAndMailFrame"):Show()
  end
end

function SwitchEnvAndMailFrame_Show()
  getglobal("SwitchEnvAndMailFrameTitleFrameName"):SetText(GetS(3422))
end

function SwitchEnvAndMailFrameLeftBtn_OnClick()
  getglobal("SwitchEnvAndMailFrame"):Hide()
  ShowSwitchEvnConfirmBox()
end

function SwitchEnvAndMailFrameRightBtn_OnClick()
  getglobal("SwitchEnvAndMailFrame"):Hide()
  local frame = getglobal("SwitchEnvAndMailFrame")
  local clientString = frame:GetClientString()
  if clientString == "\229\175\134\231\160\129\233\148\153\232\175\175" then
  else
    if clientString == "\232\180\166\229\143\183\228\184\141\229\173\152\229\156\168\230\136\150\230\156\141\229\138\161\229\153\168\233\148\153\232\175\175" then
    else
    end
  end
end

function SwitchEnvAndMailFrameCloseBtn_OnClick()
  getglobal("SwitchEnvAndMailFrame"):Hide()
end

InformCode = {FriendGroupTID = 105}
InformDef = {
  {
    tid = 101,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10701},
      {type = 6, stringid = 10702},
      {type = 7, stringid = 10703},
      {type = 8, stringid = 10704},
      {type = 9, stringid = 10705}
    },
    transformer = {
      [106] = {
        [1] = 1,
        [2] = 2,
        [3] = 3
      }
    }
  },
  {
    tid = 102,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10702},
      {type = 6, stringid = 10704},
      {type = 7, stringid = 10701}
    }
  },
  {
    tid = 103,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10701},
      {type = 6, stringid = 10702},
      {type = 7, stringid = 10703},
      {type = 8, stringid = 10704},
      {type = 9, stringid = 10705}
    }
  },
  {
    tid = 104,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10702},
      {type = 6, stringid = 10704}
    }
  },
  {
    tid = InformCode.FriendGroupTID,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10702},
      {type = 6, stringid = 10704}
    }
  },
  {
    tid = 106,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10701},
      {type = 6, stringid = 10702},
      {type = 7, stringid = 10703},
      {type = 8, stringid = 10704},
      {type = 9, stringid = 10705}
    }
  },
  {
    tid = 107,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10702},
      {type = 6, stringid = 10704}
    }
  },
  {
    tid = 108,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10702},
      {type = 6, stringid = 10704}
    }
  },
  {
    tid = 109,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10702},
      {type = 5, stringid = 10706},
      {type = 6, stringid = 10701}
    }
  },
  {
    tid = 111,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571}
    }
  },
  {
    tid = 114,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10701},
      {type = 6, stringid = 10702},
      {type = 7, stringid = 10703},
      {type = 8, stringid = 10704},
      {type = 9, stringid = 10705}
    }
  },
  {
    tid = 115,
    content = {
      {type = 1, stringid = 10531},
      {type = 2, stringid = 10532},
      {type = 3, stringid = 10571},
      {type = 4, stringid = 10700},
      {type = 5, stringid = 10702},
      {type = 6, stringid = 10704}
    }
  }
}

function GetInformDef(tid)
  if not tid or tid == 0 then
    return nil
  end
  for k, v in pairs(InformDef) do
    if v.tid == tid then
      return v.content
    end
  end
  return nil
end

InformControl = {
  ERROR_CODE = {
    OK = 0,
    TID_ERROR = 1,
    UIN_ERROR = 2
  },
  TID = nil,
  GetTID = function(self)
    return self.TID or self.InformInfoList and self.InformInfoList[1] and self.InformInfoList[1].tid or nil
  end,
  SetTID = function(self, tid)
    self.TID = tid
  end,
  TypeUIID = 0,
  GetTypeUIID = function(self)
    return self.TypeUIID
  end,
  SetTypeUIID = function(self, id)
    self.TypeUIID = id
  end,
  GetTypeID = function(self)
    local tid = InformControl:GetTID()
    local content = GetInformDef(tid)
    return content[self.TypeUIID].type
  end,
  SelectId = 0,
  GetSelectId = function(self)
    return self.SelectId
  end,
  SetSelectId = function(self, id)
    self.SelectId = id or 0
    if self.CurInformInfo and self.CurInformInfo.selectId then
      self.CurInformInfo.selectId = id
    end
  end,
  Content = "",
  GetContent = function(self)
    return self.Content
  end,
  SetContent = function(self, content)
    self.Content = content
  end,
  InformInfoList = {},
  CurInformInfo = nil,
  GetCurInformInfo = function(self)
    return self.CurInformInfo
  end,
  IllegalInformAll = function(self)
    local informInfoList = self.InformInfoList
    if #informInfoList <= 0 then
      return
    end
    local firstTypeID = self:GetTypeID()
    if informInfoList[1] then
      informInfoList[1].type = firstTypeID
    end
    for i = 2, #informInfoList do
      if informInfoList[i] and informInfoList[i].tid then
        for j = 1, #InformDef do
          if InformDef[j] and InformDef[j].tid and InformDef[j].transformer and informInfoList[1] and informInfoList[1].tid and InformDef[j].transformer[informInfoList[1].tid] then
            informInfoList[i].type = InformDef[j].transformer[informInfoList[1].tid][firstTypeID]
          end
        end
      end
    end
    for i = 1, #informInfoList do
      local tb = {
        cid = tostring(informInfoList[i].wid),
        ctype = "1",
        standby1 = tostring(informInfoList[i].type),
        standby2 = tostring(informInfoList[i].op_uin)
      }
      standReportEvent("42", "REPORT_CENTER", "ReportButton", "click", tb)
      self:IllegalInform(informInfoList[i])
    end
    self:ClearAllInformInfo()
  end,
  ClearAllInformInfo = function(self)
    for i = 1, #self.InformInfoList do
      local InformInfo = self.InformInfoList[i]
      InformInfo.wid = 0
      InformInfo.op_uin = 0
      InformInfo.nickname = ""
      InformInfo.title = ""
      InformInfo.custom = ""
      InformInfo.pid = nil
      InformInfo.op_create_time = nil
      InformInfo.selectId = 0
      InformInfo.petId = ""
      InformInfo.petName = ""
      self.InformInfoList[i] = nil
    end
    self.CurInformInfo = nil
  end,
  AddDynamicInformInfo = function(self, pid, opcreatetime)
    self.InformInfo.pid = pid
    self.InformInfo.op_create_time = opcreatetime
  end,
  NewInformInfoBuilder = function(self)
    local InformInfoBuilder = {
      m_clsInformControl = self,
      m_tInformInfo = {
        tid = 0,
        op_uin = 0,
        wid = 0,
        nickname = "",
        title = "",
        custom = "",
        pid = nil,
        op_create_time = nil,
        type = nil,
        selectId = 0,
        voiceId = "",
        id2 = nil,
        id3 = nil,
        comentMsg = nil,
        petId = "",
        petName = ""
      }
    }
    
    function InformInfoBuilder:SetTid(tid)
      self.m_tInformInfo.tid = tid or self.m_tInformInfo.tid or 0
      return self
    end
    
    function InformInfoBuilder:SetOpUin(op_uin)
      self.m_tInformInfo.op_uin = op_uin or 0
      return self
    end
    
    function InformInfoBuilder:SetWid(wid)
      self.m_tInformInfo.wid = wid or 0
      return self
    end
    
    function InformInfoBuilder:SetNickname(nickname)
      self.m_tInformInfo.nickname = nickname or ""
      return self
    end
    
    function InformInfoBuilder:SetTitle(title)
      self.m_tInformInfo.title = title or ""
      return self
    end
    
    function InformInfoBuilder:SetCustom(...)
      local custom = (...)
      local tid = self.m_tInformInfo.tid
      local hasTid = false
      for k, v in pairs(InformDef) do
        if v.tid == tid then
          hasTid = true
          break
        end
      end
      if not hasTid then
        return self
      end
      if tid == 104 then
        custom = "&type=map_comment"
      elseif tid == 106 then
        custom = "&type=room"
      elseif tid == 103 then
        custom = "&type=chat&content=" .. custom
      elseif tid == 105 then
      elseif tid == 115 then
        custom = "&type=" .. custom
      else
        custom = ""
      end
      self.m_tInformInfo.custom = custom
      return self
    end
    
    function InformInfoBuilder:SetPid(pid)
      self.m_tInformInfo.pid = pid
      return self
    end
    
    function InformInfoBuilder:SetOpCreateTime(op_create_time)
      self.m_tInformInfo.op_create_time = op_create_time
      return self
    end
    
    function InformInfoBuilder:SetSelectId(id)
      self.m_tInformInfo.selectId = id or 0
      return self
    end
    
    function InformInfoBuilder:SetSelectId2(id)
      self.m_tInformInfo.id2 = id
      return self
    end
    
    function InformInfoBuilder:SetSelectId3(id)
      self.m_tInformInfo.id3 = id
      return self
    end
    
    function InformInfoBuilder:SetCommentMsg(comentMsg)
      self.m_tInformInfo.comentMsg = comentMsg
      return self
    end
    
    function InformInfoBuilder:SetPetId(petId)
      self.m_tInformInfo.petId = petId
      return self
    end
    
    function InformInfoBuilder:SetPetName(petName)
      self.m_tInformInfo.petName = petName
      return self
    end
    
    function InformInfoBuilder:Enqueue()
      local informInfoList = self.m_clsInformControl.InformInfoList or {}
      informInfoList[#informInfoList + 1] = self.m_tInformInfo
      self.m_clsInformControl.InformInfoList = informInfoList
      self.m_clsInformControl.CurInformInfo = informInfoList[#informInfoList]
      getglobal("InformFrame"):Show()
      return self.m_clsInformControl
    end
    
    return InformInfoBuilder
  end,
  AddInformInfo = function(self, tid, op_uin, nickname, wid, title, selectId, id2, id3, comentMsg, petId, petName)
    return self:NewInformInfoBuilder():SetTid(tid):SetOpUin(op_uin):SetNickname(nickname):SetWid(wid):SetTitle(title):SetSelectId(selectId):SetSelectId2(id2):SetSelectId3(id3):SetCommentMsg(comentMsg):SetPetId(petId):SetPetName(petName)
  end,
  IllegalInform = function(self, informInfo)
    informInfo = informInfo or {}
    local op_uin = informInfo.op_uin
    local wid = informInfo.wid
    local tid = informInfo.tid
    local id = informInfo.type or InformControl:GetTypeID()
    local msg = InformControl:GetContent()
    local dynamicInfo = ""
    local voiceId = ""
    if tid == 114 and informInfo.voiceId and informInfo.voiceId ~= "" then
      voiceId = informInfo.voiceId
    end
    if informInfo.op_uin ~= nil and informInfo.op_create_time ~= nil then
      dynamicInfo = "&type=posting&pid=" .. informInfo.pid .. "&op_create_time=" .. informInfo.op_create_time
    elseif informInfo.pid ~= nil then
      dynamicInfo = "&type=posting&pid=" .. informInfo.pid
    end
    local widKey = "&wid="
    if tid == 109 then
      widKey = "&uin_goods_id="
    end
    local voiceKey = ""
    if tid == 114 then
      local roomType = 3
      print("Yome Room type: ", AllRoomManager.RoomType.CloudServer)
      if cache ~= nil and AllRoomManager.RoomType.CloudServer == cache.type then
        local roomInfo = AllRoomManager.CSRoomsList[cache.roomid]
        print("Yome Room info: ", roomInfo)
        if roomInfo then
          roomType = roomInfo.isServer and 2 or 1
        end
      end
      local ismaster = ClientCurGame:getHostUin() == AccountManager:getUin() and 1 or 0
      local node = informInfo.node or ""
      local dir = informInfo.dir or ""
      voiceKey = "&ismaster=" .. ismaster .. "&roomid=" .. YouMeVoiceMgr:getChanelID() .. "&scene=" .. roomType .. "&voiceid=" .. voiceId .. "&type=voice" .. "&node=" .. node .. "&dir=" .. dir
    end
    local url = g_http_root_map .. "miniw/profile?act=player_report2" .. "&op_uin=" .. op_uin .. widKey .. wid .. "&tid=" .. tid .. "&id=" .. id .. "&msg=" .. ns_http.func.url_encode(msg) .. "&" .. http_getS1Map()
    if informInfo.id2 then
      url = url .. "&id2=" .. informInfo.id2
    end
    if informInfo.id3 then
      url = url .. "&id3=" .. informInfo.id3
    end
    if informInfo.comentMsg then
      url = url .. "&content=" .. ns_http.func.url_encode(informInfo.comentMsg)
    end
    if informInfo.petId then
      url = url .. "&petId=" .. ns_http.func.url_encode(informInfo.petId)
    end
    if informInfo.petName then
      url = url .. "&petName=" .. ns_http.func.url_encode(informInfo.petName)
    end
    local custom = informInfo.custom
    if custom and 0 < string.len(custom) then
      url = url .. custom
    end
    if dynamicInfo and 0 < string.len(dynamicInfo) then
      url = url .. dynamicInfo
    end
    if tid == 114 and 0 < string.len(voiceKey) then
      url = url .. voiceKey
    end
    print("IllegalInform", url)
    ns_http.func.rpc(url, function(ret)
      if ret then
        if ret.ret == 0 then
          InformControl:ClearAllInformInfo()
          getglobal("InformFrame"):Hide()
          if InformControl:GetTID() ~= 103 and ClientCurGame and ClientCurGame:isInGame() and not getglobal("InformFrame"):IsReshow() then
            ClientCurGame:setOperateUI(false)
          end
          ShowGameTips(GetS(4745), 3)
        elseif ret.ret == 103 then
          ShowGameTips(GetS(10537), 3)
        elseif ret.ret then
          ShowGameTipsWithoutFilter(GetS(4729) .. "(" .. ret.ret .. ")", 3)
        else
          ShowGameTipsWithoutFilter(GetS(4729), 3)
        end
        if ret.ret ~= 0 then
          InformControl:ClearAllInformInfo()
          getglobal("InformFrame"):Hide()
        end
      else
        InformControl:ClearAllInformInfo()
        getglobal("InformFrame"):Hide()
        ShowGameTipsWithoutFilter(GetS(4729), 3)
      end
    end, nil, nil, true)
  end
}

function SetMenuFrameInform_OnClick()
  SetContinueBtn_OnClick()
  local uin = 0
  local wid = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc == nil then
      return
    end
    uin = wdesc.realowneruin
    wid = wdesc.fromowid
    InformControl:AddInformInfo(101, uin, "", wid, GetS(10517) .. "#c1ec832" .. GetS(10556)):Enqueue()
  else
    local roomDesc = AccountManager:getCurHostRoom()
    if roomDesc and not roomDesc.isServer then
      local title1 = GetS(10517)
      local title2 = "#c1ec832" .. GetS(10569)
      local title = title1 .. title2
      InformControl:AddInformInfo(106, roomDesc.owneruin, nil, roomDesc.map_type, title):Enqueue()
      return
    end
    wid = DeveloperFromOwid
    local roomid
    uin, roomid = getRoomUinAndRoomID(CloudServerRoomAuthorityMgr.CurrentKey)
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and (not uin or not roomid) then
      uin = uin or 0
      roomid = RentPermitCtrl:GetRentRoomID()
    end
    if uin then
      GetInst("UIManager"):Open("CloudServerReportingSys", {
        tid = 110,
        opUin = uin,
        nickname = "",
        wid = wid,
        roomId = roomid,
        title = GetS(10517) .. "#c1ec832" .. GetS(10569),
        showScreenShot = true
      })
    else
      uin = getFromOwid(wid)
      InformControl:AddInformInfo(101, uin, "", wid, GetS(10517) .. "#c1ec832" .. GetS(10569)):Enqueue()
    end
  end
  standReportEvent("1003", "SETTING_POPUP", "ReportButton", "click")
end

function InformFrame_OnShow()
  local TID = InformControl:GetTID()
  local tb = {
    "-",
    "Input",
    "ReportButton",
    "CloseButton"
  }
  for _, value in ipairs(tb) do
    standReportEvent("42", "REPORT_CENTER", value, "view")
  end
  if TID and 0 < TID then
    if 0 < InformControl:GetTypeUIID() then
      getglobal("InformFrameTickedBtn" .. InformControl:GetTypeUIID() .. "Tick"):Hide()
      InformControl:SetTypeUIID(0)
    end
    local def = GetInformDef(TID)
    local cnum = #def
    local lHeight = 60
    local tickeName = "InformFrameTickedBtn"
    getglobal("InformFrameContextEdit"):SetText("")
    getglobal("InformFrameContextEditHint"):Show()
    local infomantInfo = {}
    if infomantInfo.title and 0 < string.len(infomantInfo.title) then
      getglobal("InformFrameTitle2"):SetText(infomantInfo.title)
    else
      getglobal("InformFrameTitle2"):SetText(GetS(10517))
    end
    for i = 1, 9 do
      local tobj = getglobal(tickeName .. i)
      getglobal(tickeName .. i .. "Name"):Hide()
      if cnum >= i then
        getglobal(tickeName .. i .. "Content"):SetText(GetS(def[i].stringid))
        getglobal(tickeName .. i):Show()
      else
        tobj:Hide()
      end
    end
    if TID == 103 and YouMeVoiceMgr and YouMeVoiceMgr:isJoinRoom() and GetChannelConfig():YouMeVocieEnable() then
      getglobal("InformFrameChenDi"):SetHeight(433 + (cnum / 3 + cnum % 3) * 60)
      getglobal("InformFrameTickedBtn1"):SetPoint("topleft", "InformFrameLine", "topleft", 93, 137)
      getglobal("InformFrameTitle2"):SetPoint("left", "InformFrameIcon", "right", 60, 115)
      getglobal("InformFrameLine"):Hide()
      getglobal("InformFrameSelectFrame"):Show()
      getglobal("InformFrameSelectFrameTickedBtn1Name"):Hide()
      getglobal("InformFrameSelectFrameTickedBtn2Name"):Hide()
      InformFrameSelectFrameTicked_OnClick(1)
    else
      getglobal("InformFrameSelectFrame"):Hide()
      getglobal("InformFrameChenDi"):SetHeight(333 + (cnum / 3 + cnum % 3) * 60)
      getglobal("InformFrameTickedBtn1"):SetPoint("topleft", "InformFrameLine", "topleft", 93, 25)
      getglobal("InformFrameTitle2"):SetPoint("left", "InformFrameIcon", "right", 60, 2)
      getglobal("InformFrameLine"):Hide()
    end
  end
  if TID ~= 103 and ClientCurGame and ClientCurGame:isInGame() and not getglobal("InformFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function InformFrameClose_OnClick()
  standReportEvent("42", "REPORT_CENTER", "CloseButton", "click")
  if InformControl:GetTID() ~= 103 and ClientCurGame and ClientCurGame:isInGame() and not getglobal("InformFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  InformControl:ClearAllInformInfo()
  getglobal("InformFrame"):Hide()
end

function InformFrameTicked_OnClick()
  local btnName = "InformFrameTickedBtn"
  local id = this:GetClientID()
  local oldId = InformControl:GetTypeUIID()
  if id == oldId then
    return
  else
    InformControl:SetTypeUIID(id)
    getglobal(btnName .. id .. "Tick"):Show()
    if 0 < oldId then
      getglobal(btnName .. oldId .. "Tick"):Hide()
    end
  end
end

function InformFrameSubmitBtn_OnClick()
  local typeID = InformControl:GetTypeUIID()
  if typeID and 0 < typeID then
    local tid = InformControl:GetTID()
    local text = getglobal("InformFrameContextEdit"):GetText()
    InformControl:SetContent(text)
    if tid == InformCode.FriendGroupTID then
      ReqGroupChatReport(GetChatModel():GetNowInformInfo())
    end
    if InformControl:GetSelectId() == 2 then
      local info = InformControl:GetCurInformInfo()
      if info and info.selectId and info.selectId == 2 then
        if not IsRoomOwner() then
          if YouMeVoiceMgr and YouMeVoiceMgr.notifyVoiceInformToHost then
            YouMeVoiceMgr:notifyVoiceInformToHost(info.op_uin)
          end
        elseif YouMeVoiceMgr and YouMeVoiceMgr.notifyVoiceInformToClient then
          YouMeVoiceMgr:notifyVoiceInformToClient(info.op_uin)
        end
        getglobal("InformFrame"):Hide()
      end
    else
      InformControl:IllegalInformAll()
    end
  else
    ShowGameTips(GetS(10554))
  end
end

function InformFrameContext_OnFocusGained()
  standReportEvent("42", "REPORT_CENTER", "Input", "click")
  getglobal("InformFrameContextEditHint"):Hide()
end

function InformFrameContext_OnTabPressed()
  getglobal("InformFrameContextEditHint"):Hide()
end

function InformFrameSelectFrameTicked_OnClick(id)
  local btnName = "InformFrameSelectFrameTickedBtn"
  local id = id or this:GetClientID()
  local oldId = InformControl:GetSelectId()
  if id == oldId then
    return
  else
    local info = InformControl:GetCurInformInfo()
    if info == nil then
      return
    end
    if id == 2 then
      if InformFrameCheckViceInformPlayer(info.op_uin) then
        ShowGameTips(GetS(10537), 3)
      else
        InformControl:SetSelectId(id)
        info.tid = 114
        getglobal(btnName .. id .. "Tick"):Show()
        if 0 < oldId then
          getglobal(btnName .. oldId .. "Tick"):Hide()
        end
      end
    else
      InformControl:SetSelectId(id)
      info.tid = 103
      getglobal(btnName .. id .. "Tick"):Show()
      if 0 < oldId then
        getglobal(btnName .. oldId .. "Tick"):Hide()
      end
    end
  end
end

local VoiceInformPlayerList = {}

function InformFrameClearVoiceInformPlayerList()
  VoiceInformPlayerList = {}
end

function InformFrameRecordPlayerUin(uin)
  for k, v in pairs(VoiceInformPlayerList) do
    if v and v == uin then
      return
    end
  end
  table.insert(VoiceInformPlayerList, uin)
end

function InformFrameCheckViceInformPlayer(uin)
  for k, v in pairs(VoiceInformPlayerList) do
    if v and v == uin then
      return true
    end
  end
  return false
end

function InformFrameReportVoice(uin, voiceId, node, dir)
  if uin and voiceId and node and dir then
    print("InformFrameReportVoice:voiceid=" .. voiceId .. "--uin=" .. uin .. "--node=" .. node .. "--dir=" .. dir)
    if voiceId ~= "" then
      local info = InformControl:GetCurInformInfo()
      if info and info.op_uin == uin then
        info.voiceId = voiceId
        info.node = node
        info.dir = dir
        InformControl:IllegalInformAll()
        InformFrameRecordPlayerUin(uin)
      end
    else
      InformControl:ClearAllInformInfo()
      getglobal("InformFrame"):Hide()
      ShowGameTips(GetS(10726))
    end
  else
    InformControl:ClearAllInformInfo()
    getglobal("InformFrame"):Hide()
    ShowGameTips(GetS(10726))
  end
end

function InformFrameUpLoadReportVoiceFile(path, voiceId)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    return
  end
  if path and path ~= "" then
    print("path-----------" .. path)
    
    local function callback_pos(ret_)
      print("callback_pos:", ret_)
      if ret_ and string.sub(ret_, 1, 3) == "ok:" then
        local upload_url_ = string.sub(ret_, 4)
        upload_url_ = string_trim(upload_url_)
        print("[" .. upload_url_ .. "]")
        
        local function callback_up(ret, token_)
          print("callback_up: 300")
          print(ret)
          print(token_)
          if ret == 200 then
            print("successful:200:")
          elseif ret == nil or ret < 0 then
          end
        end
        
        local filename = path
        print("filename = " .. filename)
        upload_url_ = upload_url_ .. "&voiceid=" .. voiceId
        ns_http.func.upload_md5_absolute_file(filename, upload_url_, callback_up)
        local urlList = parseUrl(upload_url_)
        print(urlList)
        print(urlList.node)
        if YouMeVoiceMgr then
          YouMeVoiceMgr:setUploadVoiceParam(urlList.node, urlList.dir)
        end
      else
        Log("InformFrameUpLoadReportVoiceFile = false")
        if ret_ == nil or ret_ < 0 then
        end
      end
    end
    
    UploadVoicePre(callback_pos)
  end
end

function IsLocalUISkin()
  if GetClientInfo():GetClientVersion() >= GetClientInfo():clientVersionFromStr("0.39.2") then
    return true
  end
  return false
end

function OnCollaborationModeProfileReport(msgData)
  print("OnCollaborationModeProfileReport 111", msgData)
  CollaborationModeIllegalReportTime = tonumber(msgData.end_time)
  if ClientCurGame and ClientCurGame:isInGame() and IsRoomOwner() then
    print("OnCollaborationModeProfileReport 222")
    
    local function callback(flag, data)
      AccountManager:sendToClientKickInfo(2)
      LeaveRoomType = 1
      SendMsgWaitTime = 0.5
    end
    
    MessageBox(4, GetS(25824, os.date("%Y-%m-%d %H:%M", CollaborationModeIllegalReportTime)), callback, nil)
  end
end

function GameDelayExit()
  if ClientCurGame and ClientCurGame.isInGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() ~= 0 and IsRoomOwner() then
    AccountManager:sendToClientKickInfo(2)
    LeaveRoomType = 2
    SendMsgWaitTime = 0.5
  else
    GameExit()
  end
end

function SetSoundVolume(value)
  if FmodSoundSystemEX and FmodSoundSystemEX:GetSingletonPtr() then
    FmodSoundSystemEX:GetSingletonPtr():setSoundVolume(value)
  end
end

function g_VersionCfg_IgnoreFriendAdd(mapid)
  mapid = tonumber(mapid)
  if ns_version.friend_pop_list then
    for index, value in ipairs(ns_version.friend_pop_list) do
      if value == mapid then
        return true
      end
    end
  end
  return false
end

function ResetSkinSelect()
  local hasReset = getkv("skin_reset", "skin_config", 10000)
  if not hasReset then
    SkinConfigCtrl.useSkinId(2)
    setkv("skin_reset", true, "skin_config", 10000)
  end
end

function InGameDiffcultySwitchBtn_Show()
  if not WorldMgr then
    return
  end
  local isAdvantureMode = WorldMgr:isSurviveMode() and not WorldMgr:isExtremityMode()
  local otherPlayerNum = ClientCurGame and ClientCurGame.getNumPlayerBriefInfo and ClientCurGame:getNumPlayerBriefInfo() or 0
  local isSingleGame = AccountManager and AccountManager.getMultiPlayer and AccountManager:getMultiPlayer() == 0
  local bShowSwitchDiffBtn = isAdvantureMode and (isSingleGame or IsRoomOwner()) and otherPlayerNum == 0
  local chgModeBtn = getglobal("SetMenuFrameLeftSetFrameChangeGameModeBtn")
  local btn = getglobal("SetMenuFrameLeftSetFrameDifficultySwitchBtn")
  local lbl = getglobal("SetMenuFrameLeftSetFrameDifficultySwitchBtnName")
  local bChgModeBtnVisible = chgModeBtn:IsShown()
  if bShowSwitchDiffBtn then
    btn:Show()
    chgModeBtn:Hide()
    if WorldMgr:isEasyMode() then
      lbl:SetText(GetS(86060))
    else
      lbl:SetText(GetS(86059))
    end
  else
    btn:Hide()
    if bChgModeBtnVisible then
      chgModeBtn:Show()
    else
      chgModeBtn:Hide()
    end
  end
end

function InGameDiffcultySwitchBtn_OnClick()
  if not WorldMgr then
    return
  end
  local str = ""
  if WorldMgr:isEasyMode() then
    str = GetS(86061)
  elseif WorldMgr:isSurviveMode() then
    str = GetS(86062)
  end
  GetInst("MessageBoxInterface"):dualBtnBox(str, nil, nil, function(userData, btnType)
    if btnType == 1 then
      local isAdvantureMode = WorldMgr:isSurviveMode() and not WorldMgr:isExtremityMode()
      local otherPlayerNum = ClientCurGame and ClientCurGame.getNumPlayerBriefInfo and ClientCurGame:getNumPlayerBriefInfo() or 0
      local isSingleGame = AccountManager and AccountManager.getMultiPlayer and AccountManager:getMultiPlayer() == 0
      local bShowSwitchDiffBtn = isAdvantureMode and (isSingleGame or IsRoomOwner()) and otherPlayerNum == 0
      if bShowSwitchDiffBtn then
        WorldMgr:surviveGameToggleDiffMode()
        RefreshStrengthConsumptionCfg()
        ShowGameTips(GetS(86058))
      else
        ShowGameTips("\232\175\183\230\136\191\228\184\187\229\156\168\229\141\149\230\156\186\230\136\150\229\141\149\228\186\186\230\168\161\229\188\143\228\184\139\229\136\135\230\141\162\230\168\161\229\188\143")
      end
      getglobal("SetMenuFrame"):Hide()
    end
  end, nil, true, false)
end
