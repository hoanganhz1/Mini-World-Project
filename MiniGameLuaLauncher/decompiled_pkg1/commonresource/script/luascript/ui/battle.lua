local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
if 7680 <= CltVersion and type(BattleFrameCloseBtn_OnClick) == "function" then
  print("ui/mobile/battle.lua\231\137\136\230\156\172\231\148\159\230\149\136")
  return
end
print("\232\161\165\228\184\129\231\137\136\230\156\172battle.lua\231\148\159\230\149\136 ")
local Player_Max_Num = 40
Team_Max_Num = 6
local BattleEndAutoGoToMainMenuTime = 0
local ShowPlayer_MaxNum = 6

function BattleFrameCloseBtn_OnClick()
  getglobal("BattleFrame"):Hide()
end

function BattleFrame_OnLoad()
  for i = 1, Player_Max_Num do
    local player = getglobal("BattleFrameInfoPlayer" .. i)
    player:SetPoint("top", "BattleFrameInfoPlane", "top", 0, 7 + (i - 1) * 69)
  end
  BattleFrame_AddGameEvent()
end

function BattleFrame_AddGameEvent()
  if SubscribeGameEvent then
    SubscribeGameEvent(nil, GameEventType.CustomGameStage, function(context)
      NewEventBridgeOldEvent(GameEventType.CustomGameStage, context)
      arg1 = GameEventType.CustomGameStage
      BattleFrame_OnEvent()
    end)
  end
end

IsCustomGameEnd = false
InvitedReopenRoomData = {AgreeInvite = false, HostLoadEnd = false}

function InitInvitedReopenRoomData()
  InvitedReopenRoomData.AgreeInvite = false
  InvitedReopenRoomData.HostLoadEnd = false
end

function BattleFrame_OnEvent()
  if arg1 == "GE_CUSTOMGAME_STAGE" then
    local ge = GameEventQue:getCurEvent()
    local stage = ge.body.cgstage.stage
    local gametime = ge.body.cgstage.gametime
    if stage == 4 then
      UpdateBattleEndInfo(gametime)
      getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
    end
    if stage == 4 then
      if gametime == 0 then
        UpdateBattleInfo(stage, gametime)
      end
    elseif getglobal("BattleFrame"):IsShown() then
      UpdateBattleInfo(stage, gametime)
    end
  end
end

function BattleFrame_OnShow()
  if not getglobal("BattleFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function BattleFrame_OnHide()
  if not getglobal("BattleFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

local t_TeamInfo = {
  {
    name = 748,
    r = 255,
    g = 249,
    b = 235
  },
  {
    name = 713,
    r = 237,
    g = 73,
    b = 22
  },
  {
    name = 714,
    r = 4,
    g = 255,
    b = 246
  },
  {
    name = 715,
    r = 26,
    g = 238,
    b = 22
  },
  {
    name = 717,
    r = 237,
    g = 223,
    b = 22
  },
  {
    name = 718,
    r = 237,
    g = 144,
    b = 22
  },
  {
    name = 716,
    r = 194,
    g = 22,
    b = 237
  }
}

function UpdateBattleInfo(stage, gametime)
  if not ClientCurGame.getNumPlayerBriefInfo then
    return
  end
  local t_BriefInfo = {}
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo ~= nil and myBriefInfo.teamid ~= 999 then
    table.insert(t_BriefInfo, myBriefInfo)
  end
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo ~= nil and briefInfo.teamid ~= 999 then
      table.insert(t_BriefInfo, briefInfo)
    end
  end
  if 1 < #t_BriefInfo then
    table.sort(t_BriefInfo, function(a, b)
      return a.teamid > b.teamid
    end)
  end
  local myTeamId = 0
  for i = 1, Player_Max_Num do
    local player = getglobal("BattleFrameInfoPlayer" .. i)
    if i <= #t_BriefInfo then
      player:Show()
      local normal = getglobal(player:GetName() .. "Normal")
      local my = getglobal(player:GetName() .. "My")
      local head = getglobal(player:GetName() .. "Head")
      local name = getglobal(player:GetName() .. "Name")
      local team = getglobal(player:GetName() .. "Team")
      local killNum = getglobal(player:GetName() .. "KillNum")
      local addFriend = getglobal(player:GetName() .. "AddFriend")
      addFriend:Hide()
      if t_BriefInfo[i].uin == AccountManager:getUin() then
        normal:Hide()
        my:Show()
        myTeamId = t_BriefInfo[i].teamid
      else
        my:Hide()
        normal:Show()
        if not IsMyFriend(t_BriefInfo[i].uin) then
          addFriend:Show()
          addFriend:SetClientID(t_BriefInfo[i].uin)
        end
      end
      local skinid = t_BriefInfo[i].skinid
      if skinid <= 0 or 10 < skinid then
        head:SetTexture("ui/roleicons/" .. t_BriefInfo[i].model .. ".png")
      else
        local skinDef = DefMgr:getRoleSkinDef(skinid)
        if skinDef ~= nil then
          head:SetTexture("ui/roleicons/" .. skinDef.Head .. ".png")
        else
          head:SetTexture("ui/roleicons/" .. briefInfo.model .. ".png")
        end
      end
      local teamId = t_BriefInfo[i].teamid + 1
      name:SetText(t_BriefInfo[i].nickname)
      name:SetTextColor(t_TeamInfo[teamId].r, t_TeamInfo[teamId].g, t_TeamInfo[teamId].b)
      team:SetText(GetS(t_TeamInfo[teamId].name))
      team:SetTextColor(t_TeamInfo[teamId].r, t_TeamInfo[teamId].g, t_TeamInfo[teamId].b)
      if GetClientInfo():GetClientVersion() < 5888 then
        killNum:SetText(t_BriefInfo[i].cgamevar[0])
      else
        killNum:SetText(LuaInterface:band(t_BriefInfo[i].cgamevar[0], 16777215))
      end
      killNum:SetTextColor(t_TeamInfo[teamId].r, t_TeamInfo[teamId].g, t_TeamInfo[teamId].b)
    else
      player:Hide()
    end
  end
  local height = 418
  if 6 < num then
    height = 418 + 68 * (num + 1 - 6)
  end
  getglobal("BattleFrameInfoPlane"):SetSize(561, height)
  if (stage == 4 or IsCustomGameEnd) and myBriefInfo.teamid ~= 999 then
    if gametime == 0 then
      if CurWorld:isGameMakerRunMode() and IsRoomOwner() then
        getglobal("BattleFrameBackMenu"):SetPoint("bottom", "BattleFrameChenDi", "bottom", 165, -9)
        getglobal("BattleFrameReopen"):SetPoint("bottom", "BattleFrameChenDi", "bottom", -165, -9)
      else
        getglobal("BattleFrameBackMenu"):SetPoint("bottom", "BattleFrameChenDi", "bottom", 0, -9)
        getglobal("BattleFrameReopen"):Hide()
      end
      getglobal("BattleFrameDecorate1"):Hide()
      getglobal("BattleFrameDecorate2"):Hide()
      local t_TeamScore = {}
      local teamNum = ClientCurGame:getNumTeam()
      local result = myBriefInfo.cgamevar[1]
      if result == 0 then
      elseif result == 1 then
        getglobal("BattleFrameTitle"):SetText(GetS(270))
        getglobal("BattleFrameTitle"):SetTextColor(239, 93, 93)
      elseif result == 2 then
        getglobal("BattleFrameTitle"):SetText(GetS(271))
        getglobal("BattleFrameTitle"):SetTextColor(239, 93, 93)
        getglobal("BattleFrameDecorate1"):Show()
        getglobal("BattleFrameDecorate2"):Show()
      elseif result == 3 then
        getglobal("BattleFrameTitle"):SetText(GetS(272))
        getglobal("BattleFrameTitle"):SetTextColor(255, 255, 255)
      end
    elseif gametime ~= 300 or not InvitedReopenRoomData.AgreeInvite then
    end
  else
    getglobal("BattleFrameBackMenu"):Hide()
    getglobal("BattleFrameReopen"):Hide()
    getglobal("BattleFrameTitle"):SetText(GetS(208))
    getglobal("BattleFrameTitle"):SetTextColor(255, 255, 255)
    getglobal("BattleFrameDecorate1"):Hide()
    getglobal("BattleFrameDecorate2"):Hide()
  end
  getglobal("BattleFrameCloseBtn"):Show()
end

function BattlePlayerInfoTemplateAddFriend_OnClick()
  local uin = this:GetClientID()
  AddUinAsFriend(uin)
end

function BattleFrameReopen_OnClick()
  if not IsRoomOwner() then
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
  getglobal("BattleFrame"):Hide()
  HideUI2GoMainMenu()
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    frame:Hide()
  end
  IsCustomGameEnd = false
  if not GetInst("TeamVocieManage"):isInTeamVocieRoom() and GVoiceMgr and GVoiceMgr.quitRoom then
    GVoiceMgr:quitRoom()
  end
  ShowLoadingFrame()
  if GetClientInfo():GetClientVersion() < 5888 then
    GetClientGameManagerPtr():gotoGame("MainMenuStage", true)
  else
    GetClientGameManagerPtr():gotoGame("MainMenuStage", MULTI_RELOAD)
  end
end

function BeInviteJoinRoom(from_uin, t_info)
  local stage = ClientCurGame:getGameStage()
  if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
    if t_info.RoomState == "load_begin" then
      if not getglobal("BattleEndFrame"):IsShown() then
        MessageBox(18, t_info.Msg, OnInviteJoinRoom, from_uin, false, {rightTime = 15})
      else
        BattleEndAutoGoToMainMenuTime = 30
        getglobal("BattleEndFrameJoinBtn"):Show()
        getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
      end
    elseif t_info.RoomState == "load_end" then
      InvitedReopenRoomData.HostLoadEnd = true
      if InvitedReopenRoomData.AgreeInvite then
        ClientBeginReLoadWorld()
      end
    end
  end
end

function ServerBeInviteJoinRoom(from_uin, RoomState, PassWorld)
  Log("ServerBeInviteJoinRoom")
  local stage = ClientCurGame:getGameStage()
  if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
    if RoomState == "load_begin" then
      BattleEndAutoGoToMainMenuTime = 30
      getglobal("BattleEndFrameJoinBtn"):Show()
      getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
      Log("ServerBeInviteJoinRoom2")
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
  if getglobal("LoadLoopFrame"):IsShown() then
    getglobal("LoadLoopFrame"):Hide()
  end
  if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
    InvitedReopenRoomData.AgreeInvite = true
    if InvitedReopenRoomData.HostLoadEnd then
      getglobal("BattleFrame"):Hide()
      HideUI2GoMainMenu()
      for i = 1, #t_UIName do
        local frame = getglobal(t_UIName[i])
        frame:Hide()
      end
      ClientBeginReLoadWorld()
    else
      getglobal("BattleFrame"):Hide()
      HideUI2GoMainMenu()
      for i = 1, #t_UIName do
        local frame = getglobal(t_UIName[i])
        frame:Hide()
      end
      ShowLoadingFrame(GetS(4889), 10)
    end
  else
  end
  BattleEndAutoGoToMainMenuTime = 0
end

function OnInviteJoinRoom(type, data)
  if type == "left" then
    if ClientCurGame:getRuleOptionVal(38) == 0 and AccountManager.ReqReEnterRoom then
      getglobal("LoadLoopFrame"):Show()
      if ClientCurGame.getHostUin then
        AccountManager:ReqReEnterRoom(ClientCurGame:getHostUin())
      end
    else
      if GVoiceMgr and GVoiceMgr.quitRoom then
        GVoiceMgr:quitRoom()
      end
      ClientAcceptInviteJoinRoom()
    end
  elseif type == "right" then
    if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
      BattleFrameBackMenu_OnClick()
    end
    BattleEndAutoGoToMainMenuTime = 0
  end
end

function BattleFrameBackMenu_OnClick()
  if IsRoomOwner() then
    MessageBox(5, GetS(220))
    GetInst("MessageBoxFrameMgr"):SetClientString("\228\184\187\230\156\186\229\133\179\233\151\173\230\136\191\233\151\180")
    return
  end
  getglobal("BattleFrame"):Hide()
  getglobal("BattleEndFrame"):Hide()
  getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
  HideUI2GoMainMenu()
  EnterMainMenuInfo.LoginRoomServer = true
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
end

local t_WinPlayerInfo = {}
local t_DefeatPlayerInfo = {}

function UpdateBattleEndInfo(gametime)
  if gametime == 0 then
    IsCustomGameEnd = true
    getglobal("BattleFrame"):Hide()
    if not getglobal("BattleEndFrame"):IsShown() then
      print("kekeke UpdateBattleEndInfo BattleEndShadeFrame show")
      getglobal("BattleEndShadeFrame"):Show()
    else
      if G_Battle_UI then
        G_Battle_UI.reopen.isShow = true
      end
      if CurWorld:isGameMakerRunMode() and IsRoomOwner() and ClientCurGame:getGameStage() == 4 then
        getglobal("BattleEndFrameReopen"):Show()
        AutoReOpenTime = 15
        local text = GetS("4886") .. "(" .. AutoReOpenTime .. ")"
        getglobal("BattleEndFrameReopenName"):SetText(text)
      end
    end
  end
end

function OnBattleEnd()
  print("kekeke OnBattleEnd")
  if GetClientInfo():GetClientVersion() < 6144 then
    getglobal("BattleFrame"):Hide()
    getglobal("BattleEndShadeFrame"):Show()
  else
    if getglobal("BattleEndFrame"):IsShown() then
      return
    end
    local teamId = CurMainPlayer:getTeam()
    if ClientCurGame.getTeamResults and ClientCurGame:getTeamResults(teamId) > 0 or CurMainPlayer ~= nil and CurMainPlayer.getGameResults and 0 < CurMainPlayer:getGameResults() or CurMainPlayer ~= nil and CurMainPlayer.getPlayerGameResults and 0 < CurMainPlayer:getPlayerGameResults() then
      getglobal("BattleFrame"):Hide()
      getglobal("BattleEndShadeFrame"):Show()
    end
  end
end

function GetPlayerGameResult(briefInfo)
  local result = ClientCurGame.getTeamResults and ClientCurGame:getTeamResults(briefInfo.teamid) or 0
  return 0 < result and result or briefInfo.cgamevar[1]
end

function BattleEndShadeFrame_OnLoad()
  this:setUpdateTime(0.05)
end

local BattleResultChangeNum = 0
local BattleEndShadeFrameShowTime = 0
local forceBattleEndShadeFrameUpdate = false

function BattleEndShadeFrame_OnUpdate()
  local alpha = getglobal("BattleEndShadeFrameBkg"):GetBlendAlpha() + 0.03
  if 0.5 <= alpha and BattleResultChangeNum == -1 then
    BattleResultChangeNum = 0
    if ClientCurGame.getPlayerBriefInfo then
      local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
      if myBriefInfo.teamid ~= 999 then
        if myBriefInfo ~= nil and myBriefInfo.cgamevar[1] == 1 then
          getglobal("BattleEndShadeFrameResult"):SetText(GetS(270))
          getglobal("BattleEndShadeFrameView"):addBackgroundEffect("particles/Ribbon_1.ent", 0, 80, 150)
        else
          getglobal("BattleEndShadeFrameResult"):SetText(GetS(749))
          getglobal("BattleEndShadeFrameView"):addBackgroundEffect("particles/Ribbon_2.ent", 0, 80, 150)
        end
      else
        local playernum = ClientCurGame:getNumPlayerBriefInfo()
        local team_win = {}
        local count = 0
        for i = 1, playernum do
          local BriefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
          if BriefInfo ~= nil and myBriefInfo.cgamevar[1] == 1 then
            table.insert(team_win, BriefInfo)
          end
        end
        count = #team_win
        if count == playernum then
          getglobal("BattleEndShadeFrameResult"):SetText(GetS(270))
          getglobal("BattleEndShadeFrameView"):addBackgroundEffect("particles/Ribbon_1.ent", 0, 80, 150)
        elseif 0 < count then
          if 0 < team_win[1].teamid then
            getglobal("BattleEndShadeFrameResult"):SetText(KillInfoFrame_TeamInfo[team_win[1].teamid].name .. GetS(270))
            getglobal("BattleEndShadeFrameView"):addBackgroundEffect("particles/Ribbon_1.ent", 0, 80, 150)
          elseif count == 1 then
            getglobal("BattleEndShadeFrameResult"):SetText(team_win[1].nickname .. GetS(270))
            getglobal("BattleEndShadeFrameView"):addBackgroundEffect("particles/Ribbon_1.ent", 0, 80, 150)
          end
        else
          getglobal("BattleEndShadeFrameResult"):SetText(GetS(749))
          getglobal("BattleEndShadeFrameView"):addBackgroundEffect("particles/Ribbon_2.ent", 0, 80, 150)
        end
      end
    end
  end
  if 0.75 <= alpha then
    getglobal("BattleEndShadeFrameBkg"):SetBlendAlpha(0.75)
    if not getglobal("BattleEndShadeFrameResult"):IsShown() and not getglobal("BattleEndFrame"):IsShown() then
      getglobal("BattleEndShadeFrameResult"):Show()
    end
    if BattleResultChangeNum == 0 then
      getglobal("BattleEndShadeFrameResult"):SetScale(1)
      BattleResultChangeNum = 1
    elseif BattleResultChangeNum == 1 then
      BattleResultChangeNum = 2
      getglobal("BattleEndShadeFrameResult"):SetScale(0.9)
    elseif BattleResultChangeNum == 2 then
      BattleResultChangeNum = 3
      getglobal("BattleEndShadeFrameResult"):SetScale(1)
    end
  else
    getglobal("BattleEndShadeFrameBkg"):SetBlendAlpha(alpha)
  end
  if 0 < BattleEndShadeFrameShowTime or forceBattleEndShadeFrameUpdate == true then
    BattleEndShadeFrameShowTime = BattleEndShadeFrameShowTime - arg1
    if BattleEndShadeFrameShowTime <= 0 and not getglobal("BattleEndFrame"):IsShown() then
      getglobal("BattleEndShadeFrameResult"):Hide()
      getglobal("BattleEndShadeFrameView"):Hide()
      getglobal("BattleEndFrame"):Show()
      if GetClientInfo():GetClientVersion() >= 6144 then
        if ClientCurGame:getRuleOptionVal(40) == 1 and 1 <= ClientCurGame:getRuleOptionVal(31) and ClientCurGame:isInGame() and (ClientCurGame:getGameStage() == 4 or CurMainPlayer ~= nil and 0 < CurMainPlayer:getGameResults()) then
          getglobal("BattleEndFrameSpectatorModeBtn"):Show()
        else
          getglobal("BattleEndFrameSpectatorModeBtn"):Hide()
        end
      end
    end
  end
end

function BattleEndShadeFrame_OnShow()
  getglobal("BattleEndShadeFrameBkg"):SetBlendAlpha(0)
  getglobal("BattleEndShadeFrameResult"):Hide()
  BattleResultChangeNum = -1
  getglobal("BattleEndShadeFrameResult"):SetScale(1)
  BattleEndShadeFrameShowTime = 3
  getglobal("BattleEndShadeFrameView"):Show()
  getglobal("BattleEndShadeFrameView"):deleteBackgroundEffect("particles/Ribbon_1.ent")
  getglobal("BattleEndShadeFrameView"):deleteBackgroundEffect("particles/Ribbon_2.ent")
  local myBriefInfo
  if ClientCurGame.getPlayerBriefInfo then
    myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  end
  if myBriefInfo ~= nil and myBriefInfo.cgamevar[1] == 1 then
    GetMusicManager():PlaySound2D("sounds/pvp/win.ogg", 1)
  else
    GetMusicManager():PlaySound2D("sounds/pvp/defeat.ogg", 1)
  end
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
local HighestScore = 0

function BattleEndFrameCloseBtn_OnClick()
  BattleFrameBackMenu_OnClick()
end

function BattleInfoTemplateAddFriend_OnClick()
  local uin = this:GetParentFrame():GetClientID()
  AddUinAsFriend(uin)
end

function BattleEndFrameShareBtn_OnClick()
  local id = CurWorld:getOWID()
  local worldDesc = AccountManager:findWorldDesc(id)
  local shareUrl = GetDefaultShareUrl()
  local worldname = worldDesc and worldDesc.worldname and ""
  local shareContent = GetS(1506, worldname)
  StartShareOnScreenshot("battle", id, 5, shareUrl, "", shareContent)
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
    getglobal("PlayerExpBar"):Hide()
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
    if (CurWorld:isCreativeMode() or CurWorld:isGameMakerMode()) == false then
      getglobal("PlayerExpBar"):Show()
      local starbkg1 = getglobal("PlayerExpBarStarBkg1")
      starbkg1:Show()
    else
      getglobal("PlayerExpBar"):Hide()
      local starbkg1 = getglobal("PlayerExpBarStarBkg1")
      starbkg1:Hide()
    end
    getglobal("PlayShortcut"):Show()
    getglobal("PlayMainFrameBackpack"):Show()
    getglobal("SpectatorFrame"):Hide()
    getglobal("SpectatorPlayerName"):Hide()
    getglobal("SpectatorSwitchPlayer"):Hide()
  end
end

function BattleEndFrameSpectatorModeBtn_OnClick()
  CurMainPlayer:setSpectatorMode(1)
  getglobal("BattleFrame"):Hide()
  getglobal("BattleEndFrame"):Hide()
  SpectatorModeChange()
end

function BattleEndFrame_OnLoad()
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
          local nickName = getglobal("BattleEndFramePlayerInfo" .. i .. "NickName")
          local offsetX = nickName:GetTextExtentWidth(briefInfo.nickname) / 2
          nickName:SetPoint("topleft", playerInfo:GetName(), "top", -offsetX, 11)
          nickName:SetText(AccountManager:getBlueVipIconStr(briefInfo.uin) .. briefInfo.nickname, t_TeamInfo[teamId].r, t_TeamInfo[teamId].g, t_TeamInfo[teamId].b)
          local hostIcon = getglobal("BattleEndFramePlayerInfo" .. i .. "HostIcon")
          if ClientCurGame:isHost(briefInfo.uin) then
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
            body = UIActorBodyManager:getPlayerBody(briefInfo.model, briefInfo.skinid, briefInfo.geniuslv, false, false, 40 + i)
            SetDefaultAvatarModel(body)
            SeatInfoSetAvatarBody(body, seatSkinDef, briefInfo.uin)
          else
            body = UIActorBodyManager:getPlayerBody(briefInfo.model, briefInfo.skinid, briefInfo.geniuslv, false, false, "")
          end
          if body then
            body:attachUIModelView(view, index - 1)
            view:playActorAnim(100130, index - 1)
            view:setRotateAngle(t_angle[index], index - 1)
            local teamId = briefInfo.teamid + 1
            local playerInfo = getglobal("BattleEndFramePlayerInfo" .. index)
            local nickName = getglobal("BattleEndFramePlayerInfo" .. index .. "NickName")
            local offsetX = nickName:GetTextExtentWidth(briefInfo.nickname) / 2
            nickName:SetPoint("topleft", playerInfo:GetName(), "top", -offsetX, 11)
            nickName:SetText(AccountManager:getBlueVipIconStr(briefInfo.uin) .. briefInfo.nickname, t_TeamInfo[teamId].r, t_TeamInfo[teamId].g, t_TeamInfo[teamId].b)
            local hostIcon = getglobal("BattleEndFramePlayerInfo" .. index .. "HostIcon")
            if ClientCurGame:isHost(briefInfo.uin) then
              hostIcon:Show()
            else
              hostIcon:Hide()
            end
          end
        end
      end
    end
  end
  if 0 < AutoReOpenTime then
    AutoReOpenTime = AutoReOpenTime - arg1
    if AutoReOpenTime < 0 then
      BattleFrameReopen_OnClick()
    else
      local time = math.ceil(AutoReOpenTime)
      local text = GetS("4886") .. "(" .. time .. ")"
      getglobal("BattleEndFrameReopenName"):SetText(text)
    end
  end
  if 0 < SetBattleEndUIDelayTime then
    SetBattleEndUIDelayTime = SetBattleEndUIDelayTime - arg1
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
      BattleScoreRollTime = BattleScoreRollTime - arg1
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
  PlayWinAnimCoolDown = PlayWinAnimCoolDown - arg1
  if PlayWinAnimCoolDown < 0 then
    PlayWinAnimCoolDown = 5
    for i = 1, #t_PlayAnimIndex.win do
      if i <= ShowPlayer_MaxNum then
        getglobal("BattleEndFrameView"):playActorAnim(100155, t_PlayAnimIndex.win[i])
      end
    end
  end
  PlayDefeatAnimCoolDown = PlayDefeatAnimCoolDown - arg1
  if PlayDefeatAnimCoolDown < 0 then
    PlayDefeatAnimCoolDown = 4
    for i = 1, #t_PlayAnimIndex.defeat do
      if i <= ShowPlayer_MaxNum then
        getglobal("BattleEndFrameView"):playActorAnim(100130, t_PlayAnimIndex.defeat[i])
      end
    end
  end
  local alpha = getglobal("BattleEndFrameBkg"):GetBlendAlpha()
  if alpha < 1 then
    alpha = alpha + 0.12
    if 1 < alpha then
      alpha = 1
      BattleEndFrameInit()
    end
    getglobal("BattleEndFrameBkg"):SetBlendAlpha(alpha)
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
  if not getglobal("BattleEndFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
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
  if IsRoomOwner() or BattleEndAutoGoToMainMenuTime <= 0 then
    getglobal("BattleEndFrameJoinBtn"):Hide()
  end
  getglobal("BattleEndFrameShareBtn"):Hide()
  getglobal("BattleEndFrameCloseBtn"):Hide()
  getglobal("BattleEndFrameScoreboardBtn"):Hide()
  getglobal("BattleEndFrameView"):deleteBackgroundEffect("particles/Ribbon.ent")
  getglobal("BattleEndFrameView"):deleteBackgroundEffect("particles/Ribbon_h.ent")
  PlayMainFrameUIHide()
  getglobal("ScreenEffectFrame"):Hide()
  getglobal("BattleEndFrameBkg"):SetBlendAlpha(0.1)
end

function BattleEndFrameInit()
  GetMusicManager():PlaySound2D("sounds/pvp/end.ogg", 1)
  ScaleRange = 0.015
  t_CupIconEffectInfo = {curScale = 1, scaleRange = 0.015}
  PlayWinAnimCoolDown = 5
  PlayDefeatAnimCoolDown = 10
  WaitWinPlayerEffectTime = 0
  SetBattleEndUIDelayTime = 0.5
  local teamNum = ClientCurGame:getNumTeam()
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local t = {}
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo ~= nil then
      table.insert(t, briefInfo)
    end
  end
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo ~= nil then
    table.insert(t, myBriefInfo)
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
      local uin = t_WinPlayerInfo[i].uin
      local seatSkinDef
      if 0 < string.len(t_WinPlayerInfo[i].customjson) and g_MpActorAvatarInfo_Table[uin] then
        seatSkinDef = g_MpActorAvatarInfo_Table[uin]
      end
      local body
      if seatSkinDef and seatSkinDef.skin then
        body = UIActorBodyManager:getPlayerBody(t_WinPlayerInfo[i].model, t_WinPlayerInfo[i].skinid, t_WinPlayerInfo[i].geniuslv, false, false, i)
        SetDefaultAvatarModel(body)
        SeatInfoSetAvatarBody(body, seatSkinDef, uin)
      else
        body = UIActorBodyManager:getPlayerBody(t_WinPlayerInfo[i].model, t_WinPlayerInfo[i].skinid, t_WinPlayerInfo[i].geniuslv, false, false, "")
      end
      if body then
        body:attachUIModelView(view, i - 1)
        view:playActorAnim(100155, i - 1)
        view:setRotateAngle(t_angle[i], i - 1)
        table.insert(t_PlayAnimIndex.win, i - 1)
      end
    end
  end
  if CurWorld:isGameMakerRunMode() and IsRoomOwner() and ClientCurGame:getGameStage() == 4 then
    getglobal("BattleEndFrameReopen"):Show()
    AutoReOpenTime = 15
    local text = GetS("4886") .. "(" .. AutoReOpenTime .. ")"
    getglobal("BattleEndFrameReopenName"):SetText(text)
  end
  if SdkManager:isShareEnabled() then
    getglobal("BattleEndFrameShareBtn"):Show()
  end
  getglobal("BattleEndFrameCloseBtn"):Show()
  getglobal("BattleEndFrameScoreboardBtn"):Show()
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
  getglobal("BattleEndShadeFrame"):Hide()
  local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
  local briefInfo
  if IsRoomOwner() or 0 >= AccountManager:getMultiPlayer() then
    briefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  elseif ClientCurGame.getHostUin then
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
  if not getglobal("BattleEndFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  local view = getglobal("BattleEndFrameView")
  for i = 1, 6 do
    local body = view:getActorBody(i - 1)
    if body then
      body:detachUIModelView(view, i - 1)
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
  BattleEndAutoGoToMainMenuTime = 0
end
