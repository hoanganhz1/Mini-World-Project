local Player_Max_Num = 40
Team_Max_Num = 6
local BattleEndAutoGoToMainMenuTime = 0
local ShowPlayer_MaxNum = 6

function BattleFrameCloseBtn_OnClick()
end

IsCustomGameEnd = false
InvitedReopenRoomData = {AgreeInvite = false, HostLoadEnd = false}

function InitInvitedReopenRoomData()
  InvitedReopenRoomData.AgreeInvite = false
  InvitedReopenRoomData.HostLoadEnd = false
end

function IsCurRoomOwner()
  return IsRoomOwner() or IsCloudServerRoomOwner()
end

function BattleEndFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.CustomGameStage, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomGameStage, context)
    arg1 = GameEventType.CustomGameStage
    BattleEndFrame_OnEvent()
  end)
end

function BattleEndFrame_OnEvent()
  if arg1 == "GE_CUSTOMGAME_STAGE" then
    local ge = GameEventQue:getCurEvent()
    local stage = ge.body.cgstage.stage
    local gametime = ge.body.cgstage.gametime
    if stage == 4 then
      UpdateBattleEndInfo(gametime)
      local gameEndCtrl = GetInst("MiniUIManager"):GetCtrl("GameSettlement")
      if gameEndCtrl then
        gameEndCtrl:SetSpectatorModeBtnDisplay(false)
      end
    end
  end
end

function BattleFrameReopenAgainBySigle()
  if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
  end
  HideUI2GoMainMenu()
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    frame:Hide()
  end
  IsCustomGameEnd = false
  ShowLoadingFrame()
  GetClientGameManagerPtr():gotoGame("MainMenuStage", SINGLE_RELOAD)
end

function BattleFrameReopen_OnClick()
  if isAbroadEvn() then
    local reportTb = G_GetGameStandReportDataA()
    if reportTb and IsCloudServerRoomOwner() then
      reportTb.standby4 = GetCloudServerZone()
    end
    standReportEvent("415", "GAME_END", "Restart", "click", reportTb)
  else
    standReportEvent("415", "GAME_END", "Restart", "click", G_GetGameStandReportDataA())
  end
  MiniUI_GameSettlement.CloseUI()
  if AccountManager:getMultiPlayer() == 0 then
    BattleFrameReopenAgainBySigle()
    return
  end
  if not IsCurRoomOwner() then
    return
  end
  if EnterMainMenuInfo.ReopenRoomInfo then
    EnterSurviveGameInfo.NeedInvite = false
    EnterSurviveGameInfo.ReopenRoomInvitePlayers = {}
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo ~= nil then
        table.insert(EnterSurviveGameInfo.ReopenRoomInvitePlayers, briefInfo.uin)
      end
    end
  end
  if EnterSurviveGameInfo.ReopenRoomInvitePlayers then
    print("kekeke ReopenRoomInvitePlayers", EnterSurviveGameInfo.ReopenRoomInvitePlayers)
    for i = 1, #EnterSurviveGameInfo.ReopenRoomInvitePlayers do
      local uin = EnterSurviveGameInfo.ReopenRoomInvitePlayers[i]
      AccountManager:route("InviteJoinRoom", uin, {
        RoomState = "load_begin",
        Msg = GetS(4888),
        PassWorld = EnterSurviveGameInfo.PassWorld
      })
    end
    EnterSurviveGameInfo.NeedInvite = true
  end
  if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
  end
  HideUI2GoMainMenu()
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    frame:Hide()
  end
  IsCustomGameEnd = false
  if not GetInst("TeamVocieManage"):isInTeamVocieRoom() and GYouMeVoiceMgr and GYouMeVoiceMgr.quitRoom then
    GYouMeVoiceMgr:quitRoom()
  end
  ShowLoadingFrame()
  if GetClientInfo():GetClientVersion() < 5888 then
    GetClientGameManagerPtr():gotoGame("MainMenuStage", true)
  else
    GetClientGameManagerPtr():gotoGame("MainMenuStage", MULTI_RELOAD)
  end
end

function BeInviteJoinRoom(from_uin, t_info)
  Log("hh BeInviteJoinRoom")
  local stage = ClientCurGame:getGameStage()
  if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
    if t_info.RoomState == "load_begin" then
      if not MiniUI_GameSettlement.IsShown() then
        if IsQuickUpRentRoom() then
          MessageBox(18, t_info.Msg, OnInviteJoinRoom, from_uin, false, {rightTime = 15})
        end
      else
        GetInst("GameSettlementGData"):SetBeInvite(true)
        SandboxLua.eventDispatcher:Emit(nil, "MAIN_SETTLEMENT_EVENT_BEINVITE", MNSandbox.SandboxContext())
        BattleEndAutoGoToMainMenuTime = 30
        if not IsCurRoomOwner() then
          getglobal("BattleEndFrameJoinBtn"):Show()
        end
        getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
      end
    elseif t_info.RoomState == "load_end" then
      InvitedReopenRoomData.HostLoadEnd = true
      if InvitedReopenRoomData.AgreeInvite then
        ClientBeginReLoadWorld()
      else
        BattleEndAutoGoToMainMenuTime = 30
        if not IsCurRoomOwner() then
          getglobal("BattleEndFrameJoinBtn"):Show()
        end
        getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
      end
    end
  end
end

function ServerBeInviteJoinRoom(from_uin, RoomState, PassWorld, ConnectMode)
  Log("hh ServerBeInviteJoinRoom")
  local stage = ClientCurGame:getGameStage()
  if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
    if RoomState == "load_begin" then
      GetInst("GameSettlementGData"):SetBeInvite(true)
      SandboxLua.eventDispatcher:Emit(nil, "MAIN_SETTLEMENT_EVENT_BEINVITE", MNSandbox.SandboxContext())
    elseif RoomState == "load_end" then
      InvitedReopenRoomData.HostLoadEnd = true
      if InvitedReopenRoomData.AgreeInvite then
        ClientBeginReLoadWorld()
      end
    end
  end
end

function ClientBeginReLoadWorld()
  IsCustomGameEnd = false
  ShowLoadingFrame()
  if GetClientInfo():GetClientVersion() < 5888 then
    GetClientGameManagerPtr():gotoGame("MainMenuStage", true)
  else
    GetClientGameManagerPtr():gotoGame("MainMenuStage", MULTI_RELOAD)
  end
end

function ClientAcceptInviteJoinRoom()
  Log("hh ClientAcceptInviteJoinRoom")
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
  if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
    InvitedReopenRoomData.AgreeInvite = true
    if InvitedReopenRoomData.HostLoadEnd then
      if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
        GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
      end
      HideUI2GoMainMenu()
      for i = 1, #t_UIName do
        local frame = getglobal(t_UIName[i])
        frame:Hide()
      end
      ClientBeginReLoadWorld()
    else
      if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
        GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
      end
      HideUI2GoMainMenu()
      for i = 1, #t_UIName do
        local frame = getglobal(t_UIName[i])
        frame:Hide()
      end
      ShowLoadingFrame(GetS(4889), 10)
    end
  else
  end
  GetInst("GameSettlementGData"):SetAutoGoToMainMenuTime(0)
end

function OnInviteJoinRoom(type, data)
  if type == "left" then
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() and GYouMeVoiceMgr and GYouMeVoiceMgr.quitRoom then
      GYouMeVoiceMgr:quitRoom()
    end
    ClientAcceptInviteJoinRoom()
  elseif type == "right" then
    if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
      BattleFrameBackMenu_OnClick()
    end
    GetInst("GameSettlementGData"):SetAutoGoToMainMenuTime(0)
  end
end

function BattleFrameBackMenu_OnClick(isGotoMain)
  if IsRoomOwner() then
    MessageBox(5, GetS(220))
    GetInst("MessageBoxFrameMgr"):SetClientString("\228\184\187\230\156\186\229\133\179\233\151\173\230\136\191\233\151\180")
    return
  end
  if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
  end
  MiniUI_GameSettlement.CloseUI()
  GetInst("MiniUIManager"):CloseUI("main_userinfocardAutoGen")
  GetInst("PlayerInfoCardMgr"):CloseUI()
  if EnterMainMenuInfo.EnterMainMenuBy == "" and not isGotoMain then
    EnterMainMenuInfo.LoginRoomServer = true
  end
  SandboxLua.eventDispatcher:Emit(nil, "MiniBase_PreLeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 0))
  SandboxLua.eventDispatcher:Emit(nil, "MiniBase_LeaveGame", MNSandbox.SandboxContext():SetData_Number("code", 1))
  if CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
    IsFirstEnterNoviceGuide = false
    EnterMainMenuInfo.LoginRoomServer = false
    if NewbieGuideManager and NewbieGuideManager:IsSwitch() then
      NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_FLAG_GO_ALONE, true)
      NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_FLAG_GO_ALONE)
    end
    SetGuideStep(3)
    HideUI2GoMainMenu()
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
    local ctrl = GetInst("UIManager"):GetCtrl("RookieGuide")
    if ctrl then
      ctrl:Refresh()
    end
  else
    HideUI2GoMainMenu()
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
  end
end

local t_WinPlayerInfo = {}
local t_DefeatPlayerInfo = {}

function UpdateBattleEndInfo(gametime)
  if gametime == 0 then
    IsCustomGameEnd = true
    if not MiniUI_GameSettlement.IsShown() then
      if not GetInst("MiniUIManager"):IsShown("BattleEndShadeFrameAutoGen") then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_battleFrame"
        })
        GetInst("MiniUIManager"):OpenUI("battleEndShadeFrame", "miniui/miniworld/ugc_battleFrame", "BattleEndShadeFrameAutoGen", {id = id})
      end
    else
      if G_Battle_UI then
        G_Battle_UI.reopen.isShow = true
      end
      SandboxLua.eventDispatcher:Emit(nil, "MAIN_SETTLE_SHOW_REOPEN", MNSandbox.SandboxContext())
    end
  end
end

function OnBattleEnd()
  print("kekeke OnBattleEnd")
  if not ClientCurGame:isInGame() then
    return
  end
  if GetClientInfo():GetClientVersion() < 6144 then
    if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
      GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
    end
    if not GetInst("MiniUIManager"):IsShown("BattleEndShadeFrameAutoGen") then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_battleFrame"
      })
      GetInst("MiniUIManager"):OpenUI("battleEndShadeFrame", "miniui/miniworld/ugc_battleFrame", "BattleEndShadeFrameAutoGen")
    end
  else
    if MiniUI_GameSettlement.IsShown() then
      return
    end
    local teamId = CurMainPlayer:getTeam()
    if ClientCurGame.getTeamResults and ClientCurGame:getTeamResults(teamId) > 0 or CurMainPlayer ~= nil and CurMainPlayer.getGameResults and 0 < CurMainPlayer:getGameResults() or CurMainPlayer ~= nil and CurMainPlayer.getPlayerGameResults and 0 < CurMainPlayer:getPlayerGameResults() then
      if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
        GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
      end
      if not GetInst("MiniUIManager"):IsShown("BattleEndShadeFrameAutoGen") then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_battleFrame"
        })
        GetInst("MiniUIManager"):OpenUI("battleEndShadeFrame", "miniui/miniworld/ugc_battleFrame", "BattleEndShadeFrameAutoGen")
      end
    end
  end
  if not isAbroadEvn() then
    GetInst("BPCompetitionInterface"):SetBattleResult()
  end
end

function GetPlayerGameResult(briefInfo)
  local result = ClientCurGame.getTeamResults and ClientCurGame:getTeamResults(briefInfo.teamid) or 0
  return 0 < result and result or briefInfo.cgamevar[1]
end

local LogPos = false
local t_PlayerCenterBindPos = {}
local t_PlayAnimIndex = {
  win = {},
  defeat = {}
}
local PlayWinAnimCoolDown = 5
local PlayDefeatAnimCoolDown = 4
local AutoReOpenTime = -1
local AutoReOpenTimeClient = -1
local HighestScore = 0

function BattleEndFrameCloseBtn_OnClick()
  if isAbroadEvn() then
    gSetHideExitUIFlag(0)
  end
  standReportEvent("415", "GAME_END", "GameExit", "click", G_GetGameStandReportDataA())
  if isAbroadEvn() and IsStandAloneMode() then
    GoToMainMenu()
    return
  end
  if not IsCommended and not IsRoomOwner() then
    MessageBox(23, GetS(3860), nil, nil, true)
    GetInst("MessageBoxFrameMgr"):SetClientString("\231\166\187\229\188\128\231\187\147\231\174\151\231\149\140\233\157\162\230\151\182\232\175\132\229\136\134")
  else
    BattleFrameBackMenu_OnClick()
    if isAbroadEvn() then
      if GetFromSocialMapFlag() then
        print("logSocialHall exit from BattleEndFrame")
        GetInst("CommonCompetitionManager"):resetSendActToCloudServer()
        EnterMainMenuInfo.EnterMainMenuBy = ""
        EnterMainMenuInfo.LoginRoomServer = false
        ShowMiniLobby()
        SetFromSocialMapFlag(false)
      else
        SandboxLua.eventDispatcher:Emit(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", MNSandbox.SandboxContext():SetData_Number("code", 0))
      end
    end
  end
  if CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
    standReportEvent("3801", "NEWPLAYER_MAP_FINISH", "Quite", "click")
  end
end

function BattleInfoTemplateAddFriend_OnClick()
  local uin = this:GetParentFrame():GetClientID()
  AddUinAsFriend(uin)
end

function RespMiniWorksExist(ret)
  local fromowid = ""
  if not IsRoomClient() then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc.fromowid and worldDesc.fromowid ~= 0 then
      fromowid = worldDesc.fromowid
    else
      fromowid = worldDesc.worldid
    end
  else
    fromowid = tonumber(DeveloperFromOwid)
  end
  if ret[fromowid] and (ret[fromowid].normal or ret[fromowid].select) then
    local t_mapInfo = {}
    if ret[fromowid].select then
      t_mapInfo = ret[fromowid].select
    elseif ret[fromowid].normal then
      t_mapInfo = ret[fromowid].normal
    end
    SetShareMiniWorksAuthorInfo(t_mapInfo)
    local shareUrl = GetDefaultShareUrl()
    local shareTitle = ""
    local shareContent = GetS(1506, t_mapInfo.name)
    SetShareData("", shareUrl, shareTitle, shareContent)
    local tShareParams = {}
    local tBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
    local nBattleResult = GetPlayerGameResult(tBriefInfo)
    if nBattleResult == 1 then
      tShareParams.shareType = t_share_data.ShareType.BATTLE_VICTORY
    elseif nBattleResult == 2 or nBattleResult == 3 then
      tShareParams.shareType = t_share_data.ShareType.BATTLE_FAILURE
    else
      tShareParams.shareType = t_share_data.ShareType.MAP
    end
    tShareParams.fromowid = fromowid
    t_share_data:SetMiniShareParameters(tShareParams)
    getglobal("GamesharingFrame"):Show()
  else
    ShowGameTips(GetS(9327), 3)
  end
end

function BattleEndFrameShareBtn_OnClick()
  if isAbroadEvn() and IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  standReportEvent("415", "GAME_END", "Share", "click", G_GetGameStandReportDataA())
  local fromowid = ""
  if not IsRoomClient() then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc then
      if worldDesc.fromowid and worldDesc.fromowid ~= 0 then
        fromowid = worldDesc.fromowid
      else
        fromowid = worldDesc.worldid
      end
    end
  else
    fromowid = DeveloperFromOwid
  end
  ShareToDynamic:SetActionParameter(25, fromowid)
  if isAbroadEvn() then
  else
    GetInst("DynamicsDataManager"):SetAction(25, fromowid)
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=get_map_list_info&fn_list=" .. fromowid
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    url = url .. "&cloud=1"
  end
  url = AddPlayableArg(url)
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, RespMiniWorksExist, nil, nil, true)
  local briefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  local result = briefInfo.cgamevar[1]
  if result == 2 then
    SetShareScene("BattleFail")
  else
    SetShareScene("BattleWin")
  end
end

function BattleEndFrameJoinBtn_OnClick()
  OnInviteJoinRoom("left")
end

function SpectatorModeChange()
  if CurMainPlayer == nil then
    return
  end
  if CurMainPlayer:getSpectatorMode() == 1 then
    getglobal("PlayShortcut"):Hide()
    LevelExpBar_ShowOrHide(false)
    local starbkg1 = getglobal("PlayerExpBarStarBkg1")
    starbkg1:Hide()
    getglobal("PlayMainFrameBackpack"):Hide()
    getglobal("SpectatorFrame"):Show()
    getglobal("SpectatorPlayerName"):Show()
    if GetClientInfo():GetClientVersion() >= 6144 then
      if ClientCurGame:isInGame() and ClientCurGame:getRuleOptionVal(41) == 2 then
        getglobal("SpectatorSwitchPlayer"):Show()
        if GetClientInfo():isMobile() then
          getglobal("PlayMainFrameFly"):Show()
        end
      else
        getglobal("SpectatorSwitchPlayer"):Hide()
      end
    end
    if GetClientInfo():GetClientVersion() >= 6144 then
      if ClientCurGame:getRuleOptionVal(41) == 1 then
        SpectatorLastPlayerBtn_OnClick()
      elseif GetClientInfo():isMobile() then
        getglobal("PlayMainFrameFly"):Show()
      end
    end
    if GetClientInfo():isMobile() then
      getglobal("PlayMainFrameSneak"):Hide()
      getglobal("PlayMainFrameRide"):Hide()
    end
    if CurMainPlayer:getSpectatorType() == 0 then
      getglobal("SpectatorPlayerNameContent"):SetText(GetS(6109))
    end
  elseif CurMainPlayer:getSpectatorMode() == 2 then
    getglobal("PlayShortcut"):Hide()
    getglobal("PlayerExpBar"):Hide()
    local starbkg1 = getglobal("PlayerExpBarStarBkg1")
    starbkg1:Hide()
    LevelExpBar_ShowOrHide(false)
    getglobal("PlayMainFrameBackpack"):Hide()
    getglobal("SpectatorFrame"):Show()
    getglobal("SpectatorPlayerName"):Show()
    getglobal("SpectatorSwitchPlayer"):Show()
    if GetClientInfo():isMobile() then
      getglobal("PlayMainFrameSneak"):Hide()
      getglobal("PlayMainFrameRide"):Hide()
    end
    if CurMainPlayer:getSpectatorType() == 0 then
      getglobal("SpectatorPlayerNameContent"):SetText(GetS(6109))
    end
  else
    if (CurWorld:isCreativeMode() or CurWorld:isGameMakerMode()) == false and (not IsInHomeLandMap or not IsInHomeLandMap()) then
      if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.OBJECT) then
        local gameRule = WorldMgr:getGameMakerManager()
        if gameRule and gameRule:isNoExpMode() then
          getglobal("PlayerExpBar"):Hide()
          local starbkg1 = getglobal("PlayerExpBarStarBkg1")
          starbkg1:Hide()
          LevelExpBar_ShowOrHide(false)
        else
          getglobal("PlayerExpBar"):Show()
          local starbkg1 = getglobal("PlayerExpBarStarBkg1")
          starbkg1:Show()
          LevelExpBar_ShowOrHide(true)
        end
      end
    else
      getglobal("PlayerExpBar"):Hide()
      local starbkg1 = getglobal("PlayerExpBarStarBkg1")
      starbkg1:Hide()
      LevelExpBar_ShowOrHide(false)
    end
    if UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.OBJECT) and not IsUGCEditing() then
      getglobal("PlayShortcut"):Show()
      getglobal("PlayMainFrameBackpack"):Show()
    end
    getglobal("SpectatorFrame"):Hide()
    getglobal("SpectatorPlayerName"):Hide()
    getglobal("SpectatorSwitchPlayer"):Hide()
    if CurWorld:isCreativeMode() or CurWorld:isGameMakerMode() then
      if IsNewItemVersionTagMore1() then
        getglobal("PlayMainFrameBackpackRedTag"):Show()
      else
        getglobal("PlayMainFrameBackpackRedTag"):Hide()
      end
    else
      getglobal("PlayMainFrameBackpackRedTag"):Hide()
    end
  end
end

function BattleEndFrameSpectatorModeBtn_OnClick()
  CurMainPlayer:setSpectatorMode(1)
  if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
  end
  getglobal("BattleEndFrame"):Hide()
  GetInst("MiniUIManager"):CloseUI("main_userinfocardAutoGen")
  SpectatorModeChange()
  GetInst("PlayerInfoCardMgr"):CloseUI()
end

local usePlayAgain = false

local function checkCanUsePlayAgain(playAgainCfg)
  if check_apiid_ver_conditions(playAgainCfg) then
    if playAgainCfg.noVersion then
      local finder_ = "," .. GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) .. ","
      local ret = string.find("," .. playAgainCfg.noVersion .. ",", finder_)
      if ret then
        return false
      end
    end
    return true
  end
  return false
end

function BattleEndFrame_OnLoad()
  if not ClientCurGame then
    return
  end
  BattleEndFrame_AddGameEvent()
  if not ClientCurGame:isInGame() then
    return
  end
  this:setUpdateTime(0.05)
  getglobal("BattleEndFrameJoinBtnTips"):SetText("(" .. GetS(4888) .. ")")
  local t_pos = {
    {
      x = 0,
      y = -15,
      z = 500
    },
    {
      x = -130,
      y = -15,
      z = 500
    },
    {
      x = 130,
      y = -15,
      z = 500
    },
    {
      x = -245,
      y = 30,
      z = 560
    },
    {
      x = 245,
      y = 30,
      z = 560
    },
    {
      x = 370,
      y = 30,
      z = 550
    }
  }
  for i = 1, ShowPlayer_MaxNum do
    getglobal("BattleEndFrameView"):setActorPosition(t_pos[i].x, t_pos[i].y, t_pos[i].z, i - 1)
  end
  local file_name_, download_ = getLuaConfigFileInfo("room_topic")
  
  local function resp(ret)
    print("get battle end ret is", ret)
    if ret and ret.play_again then
      usePlayAgain = checkCanUsePlayAgain(ret.play_again)
      if not usePlayAgain then
        return
      end
      if ret.play_again.host_time then
        hostReOpenTime = ret.play_again.host_time
      end
      if ret.play_again.guest_time then
        gustReOpenTime = ret.play_again.guest_time
      end
    end
  end
  
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.room_topic, resp, "cdn")
end

local SetBattleEndUIDelayTime = 0
local BattleScoreRollTime = 0.5
local t_CupIconEffectInfo = {curScale = 1, scaleRange = 0.015}
local WaitWinPlayerEffectTime = 0
local WaitDefeatPlayerShow = 0

function BattleEndFrame_OnUpdate()
  if LogPos then
    local ScreenX = 0
    local ScreenY = 0
    local ScreenZ = 0
    local body = getglobal("BattleEndFrameView"):getActorBody(0)
    if body then
      ScreenX, ScreenY, ScreenZ = body:getBindPointPos(109, ScreenX, ScreenY, ScreenZ)
    end
    local posX = getglobal("BattleEndFrameShadow1"):GetLeft()
    local posY = getglobal("BattleEndFrameShadow1"):GetTop()
  end
  if 0 < BattleEndAutoGoToMainMenuTime then
    BattleEndAutoGoToMainMenuTime = BattleEndAutoGoToMainMenuTime - arg1
    if BattleEndAutoGoToMainMenuTime <= 0 then
      BattleFrameBackMenu_OnClick()
    end
  end
  if 0 < WaitWinPlayerEffectTime then
    WaitWinPlayerEffectTime = WaitWinPlayerEffectTime - arg1
    if WaitWinPlayerEffectTime <= 0 then
      WaitWinPlayerEffectTime = 0
      for i = 1, #t_WinPlayerInfo do
        if i <= ShowPlayer_MaxNum then
          local briefInfo = t_WinPlayerInfo[i]
          getglobal("BattleEndFrameView"):playEffect("scene_halo", i - 1)
          local teamId = briefInfo.teamid + 1
          local playerInfo = getglobal("BattleEndFramePlayerInfo" .. i)
          local data = {}
          data.uiName = playerInfo:GetName()
          data.uin = briefInfo.uin
          EndBattleAchievePanel:ShowAchieveOnBattleEnd(data)
          local nickName = getglobal("BattleEndFramePlayerInfo" .. i .. "NickName")
          local offsetX = nickName:GetTextExtentWidth(briefInfo.nickname) / 2
          nickName:SetPoint("topleft", playerInfo:GetName(), "top", -offsetX, 11)
          if t_TeamInfo[teamId] ~= nil then
            nickName:SetText(AccountManager:getBlueVipIconStr(briefInfo.uin) .. briefInfo.nickname, t_TeamInfo[teamId].r, t_TeamInfo[teamId].g, t_TeamInfo[teamId].b)
          end
          local hostIcon = getglobal("BattleEndFramePlayerInfo" .. i .. "HostIcon")
          if GetIsHost(briefInfo.uin) then
            hostIcon:Show()
          else
            hostIcon:Hide()
          end
        end
      end
    end
  end
  if 0 < WaitDefeatPlayerShow then
    WaitDefeatPlayerShow = WaitDefeatPlayerShow - arg1
    if WaitDefeatPlayerShow <= 0 then
      WaitDefeatPlayerShow = 0
      SetBattleEndUIDelayTime = 0.5
      local view = getglobal("BattleEndFrameView")
      local t_angle = {
        0,
        0,
        0,
        -25,
        25,
        20
      }
      PlayDefeatAnimCoolDown = 4
      for i = 1, #t_DefeatPlayerInfo do
        local index = i + #t_WinPlayerInfo
        if index <= ShowPlayer_MaxNum then
          local briefInfo = t_DefeatPlayerInfo[i]
          table.insert(t_PlayAnimIndex.defeat, index - 1)
          local seatSkinDef
          if briefInfo.customjson and 0 < string.len(briefInfo.customjson) and g_MpActorAvatarInfo_Table[briefInfo.uin] then
            seatSkinDef = g_MpActorAvatarInfo_Table[briefInfo.uin]
          end
          local body
          if seatSkinDef and seatSkinDef.skin then
            body = Zone_SeatInfoGetAvatarBody(briefInfo.skinid + i, seatSkinDef, briefInfo.uin)
          else
            body = UIActorBodyManager:getPlayerBody(briefInfo.model, briefInfo.skinid, briefInfo.geniuslv, false, false, "")
          end
          if body then
            if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
              view:attachActorBody(body, index - 1)
            else
              body:attachUIModelView(view, index - 1)
            end
            view:playActorAnim(100130, index - 1)
            view:setRotateAngle(t_angle[index], index - 1)
            local teamId = briefInfo.teamid + 1
            local playerInfo = getglobal("BattleEndFramePlayerInfo" .. index)
            local data = {}
            data.uiName = playerInfo:GetName()
            data.uin = briefInfo.uin
            EndBattleAchievePanel:ShowAchieveOnBattleEnd(data)
            local nickName = getglobal("BattleEndFramePlayerInfo" .. index .. "NickName")
            local offsetX = nickName:GetTextExtentWidth(briefInfo.nickname) / 2
            nickName:SetPoint("topleft", playerInfo:GetName(), "top", -offsetX, 11)
            nickName:SetText(AccountManager:getBlueVipIconStr(briefInfo.uin) .. briefInfo.nickname, t_TeamInfo[teamId].r, t_TeamInfo[teamId].g, t_TeamInfo[teamId].b)
            local hostIcon = getglobal("BattleEndFramePlayerInfo" .. index .. "HostIcon")
            if GetIsHost(briefInfo.uin) then
              hostIcon:Show()
            else
              hostIcon:Hide()
            end
          end
        end
      end
    end
  end
  if 0 < AutoReOpenTime and arg1 and tonumber(arg1) then
    AutoReOpenTime = AutoReOpenTime - tonumber(arg1)
    if AutoReOpenTime < 0 then
      BattleFrameReopen_OnClick()
    else
      local time = math.ceil(AutoReOpenTime)
      local text = GetS("4886") .. "(" .. time .. ")"
      getglobal("BattleEndFrameReopenName"):SetText(text)
    end
  end
  if 0 < AutoReOpenTimeClient and arg1 and tonumber(arg1) then
    AutoReOpenTimeClient = AutoReOpenTimeClient - tonumber(arg1)
    if AutoReOpenTimeClient < 0 then
      BattleEndFrameJoinBtn_OnClick()
    else
      local time = math.ceil(AutoReOpenTimeClient)
      local text = GetS("4887") .. "(" .. time .. ")"
      getglobal("BattleEndFrameJoinBtnName"):SetText(text)
    end
  end
  if 0 < SetBattleEndUIDelayTime and arg1 and tonumber(arg1) then
    SetBattleEndUIDelayTime = SetBattleEndUIDelayTime - tonumber(arg1)
    if SetBattleEndUIDelayTime < 0 then
      SetBattleEndUIPosition()
    end
  end
  t_CupIconEffectInfo.curScale = t_CupIconEffectInfo.curScale - t_CupIconEffectInfo.scaleRange
  for i = 1, ShowPlayer_MaxNum do
    local playerInfo = getglobal("BattleEndFramePlayerInfo" .. i)
    local len = playerInfo:GetClientUserData(1)
    if playerInfo:IsShown() and 0 < len then
      local score = playerInfo:GetClientUserData(0)
      BattleScoreRollTime = BattleScoreRollTime - tonumber(arg1)
      if BattleScoreRollTime < 0 then
        BattleScoreRollTime = 0.5
        playerInfo:SetClientUserData(1, len - 1)
        if len == 1 then
          getglobal("BattleEndFramePlayerInfo" .. i .. "Score"):SetText(score)
          return
        else
          len = len - 1
        end
      end
      local fixedScore = score - math.mod(score, math.pow(10, len))
      local randomStart = math.pow(10, len - 1)
      local randomEnd = math.pow(10, len) - 1
      score = fixedScore + math.random(randomStart, randomEnd)
      getglobal("BattleEndFramePlayerInfo" .. i .. "Score"):SetText(score)
    end
    local view = getglobal("BattleEndFrameView")
    local body = view:getActorBody(i - 1)
    if getglobal("BattleEndFrameShadow" .. i):IsShown() and body and t_PlayerCenterBindPos[i] then
      local x = 0
      local y = 0
      local z = 0
      x, y, z = body:getBindPointPos(105, x, y, z)
      shadowScale = t_PlayerCenterBindPos[i].y / ((y - t_PlayerCenterBindPos[i].y) * 0.2 + t_PlayerCenterBindPos[i].y)
      getglobal("BattleEndFrameShadow" .. i):SetSize(125 * shadowScale, 24 * shadowScale)
      local ScreenX = 0
      local ScreenY = 0
      ScreenX, ScreenY = view:getPointToScreen(ScreenX, ScreenY, body, 109, i - 1)
      local scale = UIFrameMgr:GetScreenScale()
      ScreenX = math.ceil(ScreenX / scale)
      ScreenY = math.ceil((ScreenY - 0) / scale)
      getglobal("BattleEndFrameShadow" .. i):SetPoint("center", "BattleEndFrame", "topleft", ScreenX, ScreenY)
    end
  end
  if t_CupIconEffectInfo.curScale < 0.9 then
    t_CupIconEffectInfo.scaleRange = -0.03
  elseif 1 < t_CupIconEffectInfo.curScale then
    t_CupIconEffectInfo.scaleRange = 0.015
  end
  if arg1 and tonumber(arg1) then
    PlayWinAnimCoolDown = PlayWinAnimCoolDown - tonumber(arg1)
    if PlayWinAnimCoolDown < 0 then
      PlayWinAnimCoolDown = 5
      for i = 1, #t_PlayAnimIndex.win do
        if i <= ShowPlayer_MaxNum then
          getglobal("BattleEndFrameView"):playActorAnim(100100, t_PlayAnimIndex.win[i])
          getglobal("BattleEndFrameView"):playActorAnim(100155, t_PlayAnimIndex.win[i])
        end
      end
    end
    PlayDefeatAnimCoolDown = PlayDefeatAnimCoolDown - tonumber(arg1)
    if PlayDefeatAnimCoolDown < 0 then
      PlayDefeatAnimCoolDown = 4
      for i = 1, #t_PlayAnimIndex.defeat do
        if i <= ShowPlayer_MaxNum then
          getglobal("BattleEndFrameView"):playActorAnim(100130, t_PlayAnimIndex.defeat[i])
        end
      end
    end
  end
  local alpha = getglobal("BattleEndFrameBkg"):GetBlendAlpha()
  if alpha < 1 then
    alpha = alpha + 0.12
    if 1 < alpha then
      alpha = 1
      getglobal("BattleEndFrameBkg"):SetBlendAlpha(alpha)
      BattleEndFrameInit()
    else
      getglobal("BattleEndFrameBkg"):SetBlendAlpha(alpha)
    end
  end
end

function SetBattleEndUIPosition()
  local view = getglobal("BattleEndFrameView")
  for i = 1, ShowPlayer_MaxNum do
    local body = view:getActorBody(i - 1)
    if body then
      local ScreenX = 0
      local ScreenY = 0
      ScreenX, ScreenY = view:getPointToScreen(ScreenX, ScreenY, body, 0, i - 1)
      local scale = UIFrameMgr:GetScreenScale()
      ScreenX = math.ceil(ScreenX / scale)
      ScreenY = math.ceil((ScreenY - 105) / scale)
      getglobal("BattleEndFramePlayerInfo" .. i):SetPoint("center", "BattleEndFrame", "topleft", ScreenX, ScreenY)
      getglobal("BattleEndFramePlayerInfo" .. i):Show()
      ScreenX, ScreenY = view:getPointToScreen(ScreenX, ScreenY, body, 109, i - 1)
      ScreenX = math.ceil(ScreenX / scale)
      ScreenY = math.ceil((ScreenY - 0) / scale)
      getglobal("BattleEndFrameShadow" .. i):SetPoint("center", "BattleEndFrame", "topleft", ScreenX, ScreenY)
      getglobal("BattleEndFrameShadow" .. i):Show()
      local x = 0
      local y = 0
      local z = 0
      x, y, z = body:getBindPointPos(105, x, y, z)
      t_PlayerCenterBindPos[i] = {y = y}
    end
  end
end

function BattleEndFrame_OnShow()
  local getglobal = _G.getglobal
  if not getglobal("BattleEndFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
    standReportEvent("415", "GAME_END", "-", "view", G_GetGameStandReportDataA())
  end
  for i = 1, ShowPlayer_MaxNum do
    getglobal("BattleEndFramePlayerInfo" .. i):Hide()
    getglobal("BattleEndFrameShadow" .. i):Hide()
    getglobal("BattleEndFramePlayerInfo" .. i .. "CupIcon"):Hide()
    getglobal("BattleEndFrameView"):stopEffect("scene_halo", i - 1)
  end
  getglobal("BattleEndFrameResultBkg"):Hide()
  getglobal("BattleEndFrameResult"):SetText("")
  t_PlayAnimIndex = {
    win = {},
    defeat = {}
  }
  HighestScore = 0
  t_WinPlayerInfo = {}
  t_DefeatPlayerInfo = {}
  AutoReOpenTime = -1
  getglobal("BattleEndFrameReopen"):Hide()
  if IsCurRoomOwner() or BattleEndAutoGoToMainMenuTime <= 0 then
    getglobal("BattleEndFrameJoinBtn"):Hide()
  end
  getglobal("BattleEndFrameCloseBtn"):Hide()
  getglobal("BattleEndFrameScoreboardBtn"):Hide()
  getglobal("BattleEndFrameView"):deleteBackgroundEffect("particles/Ribbon.ent")
  getglobal("BattleEndFrameView"):deleteBackgroundEffect("particles/Ribbon_h.ent")
  PlayMainFrameUIHide()
  getglobal("ScreenEffectFrame"):Hide()
  getglobal("BattleEndFrameBkg"):SetBlendAlpha(0.1)
  if CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
    getglobal("BattleEndFrameScoreboardBtn"):Hide()
    getglobal("BattleEndFrameShareBtn"):Hide()
    getglobal("BattleEndFrameCloseBtn"):SetPoint("bottom", "BattleEndFrame", "bottom", 5, -45)
    standReportEvent("3801", "NEWPLAYER_MAP_FINISH", "Quite", "view")
  else
    getglobal("BattleEndFrameScoreboardBtn"):Show()
    getglobal("BattleEndFrameShareBtn"):Show()
    getglobal("BattleEndFrameCloseBtn"):SetPoint("bottom", "BattleEndFrame", "bottom", -160, -45)
    standReportEvent("415", "GAME_END", "Share", "view", G_GetGameStandReportDataA())
    standReportEvent("415", "GAME_END", "Restart", "view", G_GetGameStandReportDataA())
  end
  AddReviveAd(1)
end

function AddReviveAd(adType)
  local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
  if reviveAdPositionId ~= 105 then
    if adType == 1 then
      ShowNativeAd(61, getglobal("BattleEndFrameNativeAd"):GetRealWidth(), getglobal("BattleEndFrameNativeAd"):GetRealHeight(), 22, GetScreenHeight() - getglobal("BattleEndFrameNativeAd"):GetRealHeight())
    elseif adType == 2 and GetInst("BattleDeathFrameManager") then
      local battleDeathFrameCtrl = GetInst("BattleDeathFrameManager"):GetCtrl()
      if battleDeathFrameCtrl then
        local w, h, rootW, rootH = battleDeathFrameCtrl:getNativeAdWH()
        ShowNativeAd(60, GetScreenWidth() * w / rootW, GetScreenHeight() * h / rootH, GetScreenWidth() * 22 / 1560, 0)
      end
    end
  end
end

function BattleEndFrameInit()
  GetMusicManager():PlaySound2D("sounds/pvp/end.ogg", 1)
  ScaleRange = 0.015
  t_CupIconEffectInfo = {curScale = 1, scaleRange = 0.015}
  PlayDefeatAnimCoolDown = 10
  WaitWinPlayerEffectTime = 0
  SetBattleEndUIDelayTime = 0.5
  local teamNum = ClientCurGame:getNumTeam()
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local t = {}
  local uin_list = {}
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo ~= nil then
      table.insert(t, briefInfo)
      table.insert(uin_list, briefInfo.uin)
    end
  end
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo ~= nil then
    table.insert(t, myBriefInfo)
    table.insert(uin_list, myBriefInfo.uin)
  end
  table.sort(t, function(a, b)
    if GetClientInfo():GetClientVersion() < 5888 then
      return a.cgamevar[0] > b.cgamevar[0]
    else
      return LuaInterface:band(a.cgamevar[0], 16777215) > LuaInterface:band(b.cgamevar[0], 16777215)
    end
  end)
  print("kekeke AllPlayerInfo", t)
  if teamNum <= 1 then
    if GetClientInfo():GetClientVersion() < 5888 then
      HighestScore = t[1].cgamevar[0]
    else
      HighestScore = LuaInterface:band(t[1].cgamevar[0], 16777215)
    end
    print("kekeke HighestScore", HighestScore)
    local totalNum = 0
    local t_Defeat = {}
    for i = 1, #t do
      local result = GetPlayerGameResult(t[i])
      if totalNum < 6 and result == 1 then
        table.insert(t_WinPlayerInfo, t[i])
        totalNum = totalNum + 1
      end
      if result == 2 or result == 3 then
        table.insert(t_Defeat, t[i])
      end
    end
    local showDefeatNum = 6 - totalNum
    for i = 1, showDefeatNum do
      table.insert(t_DefeatPlayerInfo, t_Defeat[i])
    end
    if #t_WinPlayerInfo == 0 and #t_DefeatPlayerInfo == 0 then
      for i = 1, 6 do
        if i <= #t then
          table.insert(t_WinPlayerInfo, t[i])
        end
      end
    end
  else
    local t_Defeat = {}
    for i = 1, #t do
      local result = GetPlayerGameResult(t[i])
      print("kekeke t_Defeat ", i, result)
      if result == 1 then
        table.insert(t_WinPlayerInfo, t[i])
        if not getglobal("BattleEndFrameResultBkg"):IsShown() then
          getglobal("BattleEndFrameResultBkg"):Show()
          local teamId = t[i].teamid + 1
          local text = GetS(t_TeamInfo[teamId].name) .. GetS(270)
          getglobal("BattleEndFrameResult"):SetText(text)
          getglobal("BattleEndFrameResult"):SetTextColor(t_TeamInfo[teamId].r, t_TeamInfo[teamId].g, t_TeamInfo[teamId].b)
        end
      elseif result == 2 or result == 3 then
        table.insert(t_Defeat, t[i])
      end
    end
    print("kekeke t_Defeat", t_Defeat)
    if 0 < #t_WinPlayerInfo then
      if GetClientInfo():GetClientVersion() < 5888 then
        HighestScore = t_WinPlayerInfo[1].cgamevar[0]
      else
        HighestScore = LuaInterface:band(t_WinPlayerInfo[1].cgamevar[0], 16777215)
      end
    end
    if num <= 6 then
      local showDefeatNum = 6 - #t_WinPlayerInfo
      for i = 1, showDefeatNum do
        table.insert(t_DefeatPlayerInfo, t_Defeat[i])
      end
      table.sort(t_DefeatPlayerInfo, function(a, b)
        return a.teamid < b.teamid
      end)
    end
  end
  local view = getglobal("BattleEndFrameView")
  local t_angle = {
    0,
    0,
    0,
    -25,
    25,
    20
  }
  if 0 < #t_WinPlayerInfo then
    WaitWinPlayerEffectTime = 0.5
    WaitDefeatPlayerShow = 1.5
  else
    WaitDefeatPlayerShow = 0.05
  end
  print("kekeke t_WinPlayerInfo-------------------------")
  for i = 1, #t_WinPlayerInfo do
    print("kekeke t_WinPlayerInfo uin", i, t_WinPlayerInfo[i].uin)
  end
  print("kekeke t_DefeatPlayerInfo1-------------------------")
  for i = 1, #t_DefeatPlayerInfo do
    print("kekeke t_DefeatPlayerInfo uin", i, t_DefeatPlayerInfo[i].uin)
  end
  for i = 1, #t_WinPlayerInfo do
    if i <= ShowPlayer_MaxNum then
      local seatSkinDef
      local briefInfo = t_WinPlayerInfo[i]
      if 0 < string.len(briefInfo.customjson) and g_MpActorAvatarInfo_Table[briefInfo.uin] then
        seatSkinDef = g_MpActorAvatarInfo_Table[briefInfo.uin]
      end
      local body
      if seatSkinDef and seatSkinDef.skin then
        body = Zone_SeatInfoGetAvatarBody(t_WinPlayerInfo[i].skinid + i, seatSkinDef, uin)
      else
        body = UIActorBodyManager:getPlayerBody(t_WinPlayerInfo[i].model, t_WinPlayerInfo[i].skinid, t_WinPlayerInfo[i].geniuslv, false, false, "")
      end
      if body then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          view:attachActorBody(body, i - 1)
        else
          body:attachUIModelView(view, i - 1)
        end
        PlayWinAnimCoolDown = 0
        view:setRotateAngle(t_angle[i], i - 1)
        table.insert(t_PlayAnimIndex.win, i - 1)
      end
    end
  end
  if CurWorld:isGameMakerRunMode() and IsCurRoomOwner() and ClientCurGame:getGameStage() == 4 then
    if CurWorld and CurWorld:getOWID() ~= NewbieWorldId2 then
      getglobal("BattleEndFrameReopen"):Show()
    end
    AutoReOpenTime = hostReOpenTime or 15
    local text = GetS("4886") .. "(" .. AutoReOpenTime .. ")"
    getglobal("BattleEndFrameReopenName"):SetText(text)
  end
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and usePlayAgain then
    if CurWorld:isGameMakerRunMode() and not IsCurRoomOwner() and AccountManager:getMultiPlayer() ~= 0 and ClientCurGame:getGameStage() == 4 then
      if CurWorld and CurWorld:getOWID() ~= NewbieWorldId2 then
        getglobal("BattleEndFrameJoinBtn"):Show()
      end
      AutoReOpenTimeClient = gustReOpenTime or 5
      local text = GetS("4887") .. "(" .. AutoReOpenTimeClient .. ")"
      getglobal("BattleEndFrameJoinBtnName"):SetText(text)
    end
  else
    getglobal("BattleEndFrameJoinBtnName"):SetText(GetS("4887"))
  end
  if CurWorld:isGameMakerRunMode() and AccountManager:getMultiPlayer() == 0 and ClientCurGame:getGameStage() == 4 then
    if CurWorld and CurWorld:getOWID() ~= NewbieWorldId2 then
      getglobal("BattleEndFrameReopen"):Show()
    end
    getglobal("BattleEndFrameReopenName"):SetText(GetS("4886"))
  end
  if isAbroadEvn() then
    local isShowReOpen = getglobal("BattleEndFrameReopen") and getglobal("BattleEndFrameReopen"):IsShown()
    if gIsHideExitUI() and isShowReOpen then
      getglobal("BattleEndFrameCloseBtn"):Hide()
      getglobal("BattleEndFrameReopen"):SetPoint("bottom", "BattleEndFrame", "bottom", 0, -28)
    else
      getglobal("BattleEndFrameCloseBtn"):Show()
      standReportEvent("415", "GAME_END", "GameExit", "view", G_GetGameStandReportDataA())
      if not isShowReOpen then
        getglobal("BattleEndFrameCloseBtn"):SetPoint("bottom", "BattleEndFrame", "bottom", 0, -28)
      else
        getglobal("BattleEndFrameReopen"):SetPoint("bottom", "BattleEndFrame", "bottom", 160, -28)
      end
    end
  else
    getglobal("BattleEndFrameCloseBtn"):Show()
    standReportEvent("415", "GAME_END", "GameExit", "view", G_GetGameStandReportDataA())
  end
  if CurWorld and CurWorld:getOWID() ~= NewbieWorldId2 then
    getglobal("BattleEndFrameScoreboardBtn"):Show()
  end
  if HasUIFrame("BattleEndFrameScoreboardBtnUvA") then
    getglobal("BattleEndFrameScoreboardBtnUvA"):Hide()
    if not AccountManager:getNoviceGuideState("scoreboardbtnuva") then
      getglobal("BattleEndFrameScoreboardBtnUvA"):SetUVAnimation(50, true)
      getglobal("BattleEndFrameScoreboardBtnUvA"):Show()
      AccountManager:setNoviceGuideState("scoreboardbtnuva", true)
    end
  end
  if CurMainPlayer ~= nil and CurMainPlayer.getGameResults and CurMainPlayer:getGameResults() ~= 2 then
    getglobal("BattleEndFrameView"):addBackgroundEffect("particles/Ribbon.ent", 0, 80, 150)
  end
  if 0 < #t_WinPlayerInfo then
    getglobal("BattleEndFrameView"):addBackgroundEffect("particles/Ribbon_h.ent", 0, 140, 600)
  end
  PlayMainFrameUIShow()
  getglobal("BattleBtn"):SetFrameStrataInt(4)
  getglobal("BattleBtn"):SetFrameLevel(6100)
  getglobal("BattleBtnTime"):Hide()
  if not GetInst("MiniUIManager"):IsShown("BattleEndShadeFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("BattleEndShadeFrameAutoGen")
  end
  local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
  local briefInfo
  if IsRoomOwner() or 0 >= AccountManager:getMultiPlayer() then
    briefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  elseif ClientCurGame and ClientCurGame.getHostUin then
    briefInfo = ClientCurGame:findPlayerInfoByUin(ClientCurGame:getHostUin())
  end
  print("kekeke battle MapDesc", worldDesc, briefInfo)
  if worldDesc and briefInfo then
    local text = GetS(1223, worldDesc.worldname, worldDesc.realNickName .. "(" .. worldDesc.realowneruin .. ")", briefInfo.nickname .. "(" .. briefInfo.uin .. ")")
    if HasUIFrame("BattleEndFrameMapDesc") then
      getglobal("BattleEndFrameMapDesc"):SetText(text)
    end
  end
  if G_Battle_UI then
    for k, v in pairs(G_Battle_UI) do
      if v.text then
        if v.text ~= "" and HasUIFrame(v.uiName) then
          getglobal(v.uiName):Show()
          getglobal(v.uiName):SetText(v.text)
        else
          getglobal(v.uiName):Hide()
        end
      end
      if v.isShow ~= nil then
        print("kekeke AutoReOpenTime v.uiName", v.uiName, v.isShow)
      end
      if v.isShow ~= nil and v.isShow == false then
        if getglobal(v.uiName):IsShown() and v.uiName == "BattleEndFrameReopen" then
          print("kekeke AutoReOpenTime")
          AutoReOpenTime = 0
        end
        getglobal(v.uiName):Hide()
      end
    end
  end
  if WorldMgr and WorldMgr.getFromWorldID and ns_version.outman and type(ns_version.outman.time == "table") and type(ns_version.outman.mapId == "table") then
    local startTime = ns_version.outman.time[1]
    local endTime = ns_version.outman.time[2]
    if startTime and endTime and os.time() >= tonumber(startTime) and os.time() <= tonumber(endTime) then
      local id = WorldMgr:getFromWorldID()
      for _, _id in ipairs(ns_version.outman.mapId) do
        if id == tonumber(_id) then
          for _, info in ipairs(t_WinPlayerInfo) do
            if info.uin == AccountManager:getUin() then
              GetInst("UserTaskService"):ReqOutmanUpload({id = id}, function(result, user_data)
                print("ReqOutmanUpload ret", result)
              end, {})
              break
            end
          end
          break
        end
      end
    end
  end
end

function canShowPlayerByIndex(index, num)
  local t_index = {
    3,
    4,
    2,
    5,
    1,
    6
  }
  for i = 1, num do
    if i <= #t_index and t_index[i] == index then
      return true
    end
  end
  return false
end

function BattleEndFrame_OnHide()
  if not ClientCurGame then
    return
  end
  if not getglobal("BattleEndFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  local view = getglobal("BattleEndFrameView")
  for i = 1, 6 do
    local body = view:getActorBody(i - 1)
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        view:detachActorBody(body, i - 1)
      else
        body:detachUIModelView(view, i - 1)
      end
    end
  end
  getglobal("BattleBtnTime"):Show()
  if G_Battle_UI then
    for k, v in pairs(G_Battle_UI) do
      if v.text then
        v.text = ""
      end
      if v.isShow ~= nil then
        v.isShow = true
      end
    end
  end
  GetInst("GameSettlementGData"):SetAutoGoToMainMenuTime(0)
  AutoReOpenTimeClient = 0
  AutoReOpenTime = 0
  RemoveNativeAd(61)
end

EndBattleAchievePanel = {
  AchieveDataList = {},
  ReqUseAchieveByUinlist = function(self, uinList)
    local achieveCanShow = UIAchievementMgr:AchieveModuleCanShow()
    if achieveCanShow == false then
      return
    end
    print("PEC_EndBattleAchievePanel:ReqUseAchieveByUinlist()")
    if uinList == nil or next(uinList) == nil then
      return
    end
    local uinStr = ""
    local num = #uinList
    for i = 1, num do
      if i == num then
        uinStr = uinStr .. uinList[i]
      else
        uinStr = uinStr .. uinList[i] .. ","
      end
    end
    local url_ = g_http_common .. "/miniw/achieve?act=query_others_achieve_task&op_uin=" .. uinStr .. "&" .. http_getS1()
    Log(url_)
    ns_http.func.rpc(url_, self.RespUseAchieveByUinlist, nil, nil, true)
  end,
  RespUseAchieveByUinlist = function(ret)
    print("PEC_EndBattleAchievePanel:RespUseAchieveByUinlist()", ret)
    if ret and ret.ret == 0 then
      for k, v in pairs(ret.data) do
        EndBattleAchievePanel.AchieveDataList[v.uin] = v.used_achieve
      end
    end
  end,
  ShowAchieveOnBattleEnd = function(self, data)
    print("PEC_EndBattleAchievePanel:ShowAchieveOnBattleEnd()")
    local ui_icon = getglobal(data.uiName .. "Icon")
    local ui_frame = getglobal(data.uiName .. "Frame")
    local ui_effect = getglobal(data.uiName .. "Mask")
    ui_icon:Hide()
    ui_frame:Hide()
    local uin_str = tostring(data.uin)
    local achieveData = self.AchieveDataList[uin_str] or {}
    if achieveData == nil or next(achieveData) == nil then
      return
    end
    UIAchievementMgr.t_data:InitAchieveResources()
    local icon_Res = UIAchievementMgr:GetIconResources(achieveData.id)
    local frame_Res = UIAchievementMgr:GetFrameResources(achieveData.level)
    ui_effect:Hide()
    if achieveData.level == 4 then
      ui_effect:Show()
      ui_effect:SetTexture("ui/mobile/effect/ico_medalf_4.png")
      ui_effect:SetUVAnimation(100, true)
    elseif achieveData.level == 5 then
      ui_effect:Show()
      ui_effect:SetTexture("ui/mobile/effect/ico_medalf_5.png")
      ui_effect:SetUVAnimation(100, true)
    end
    if icon_Res ~= nil then
      ui_icon:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
      ui_icon:SetTexUV(icon_Res.icon_name)
      ui_icon:Show()
    end
    if frame_Res ~= nil then
      ui_frame:SetTextureHuiresXml("ui/mobile/texture2/achievement.xml")
      ui_frame:SetTexUV(frame_Res)
      ui_frame:Show()
    end
  end
}
