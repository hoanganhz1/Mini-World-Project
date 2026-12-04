function MultiplayerLobbyFrameHelpBtn_OnClick()
  SetGameHelpFrame(GetS(3748), GetS(3749))
end

function MultiplayerLobbyFrameCloseBtn_OnClick()
  getglobal("MultiplayerLobbyFrame"):Hide()
  ShowMiniLobby()
end

function MultiplayerLobbyFrameLanRoom()
  if getglobal("LoadLoopFrame"):IsShown() then
    return
  end
  if AccountManager:loginRoomServer(true) then
    ShowLoadLoopFrame(true, "file:multiplayerlobby -- func:MultiplayerLobbyFrameLanRoom")
    IsLanRoom = true
  else
    ShowGameTips(GetS(506), 3)
  end
end

function MultiplayerLobbyFrameRoom()
  print("MultiplayerLobbyFrameRoom:")
  local checker_uin = AccountManager:getUin()
  if IsUserOuterChecker(checker_uin) and not DeveloperAdCheckerUser(checker_uin) then
    ShowGameTips(GetS(100300), 3)
    return
  end
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  if AccountManager:loginRoomServer(false) then
    if getglobal("LoadLoopFrame3"):IsShown() then
      getglobal("LoadLoopFrame3"):Hide()
    end
    ShowLoadLoopFrame(true, "file:multiplayerlobby -- func:MultiplayerLobbyFrameRoom")
    IsLanRoom = false
  end
end

function MultiplayerLobbyFrame_OnLoad()
  MultiplayerLobbyFrame_AddGameEvents()
  getglobal("MultiplayerLobbyFrameTips"):SetText(GetS(361) .. GetClientInfo():GetClientVersionStr())
end

function MultiplayerLobbyFrame_AddGameEvents()
  SubscribeGameEvent(nil, GameEventType.RsconnectResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RsconnectResult, context)
    arg1 = GameEventType.RsconnectResult
    local ge = GameEventQue:getCurEvent()
    MultiplayerLobbyFrame_OnEvent(arg1, ge)
  end)
end

function MultiplayerLobbyFrame_OnEvent(arg1, _ge)
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  if _ge and _ge.genid and tostring(_ge.genid) ~= "" and is_open_optimize and _ge.genid == lobby_request_id then
    return
  end
  if arg1 == "GIE_RSCONNECT_RESULT" then
    print("kekeke GIE_RSCONNECT_RESULT", t_autojump_service.play_together.anchorUin)
    if t_autojump_service.play_together.anchorUin > 0 then
      local ge = GameEventQue:getCurEvent()
      t_autojump_service.play_together.OnRespLoginRoomServer(ge.body.roomseverdata.result, ge.body.roomseverdata.detailreason)
    elseif getglobal("FriendFrame"):IsShown() then
    elseif IsUIFrameShown("ComeBackFrame") then
    elseif IsUIFrameShown("CreatorFestival") then
    elseif getglobal("MultiplayerLobbyFrame"):IsShown() or IsMiniLobbyShown() then
      Log("MultiplayerLobbyFrame_OnEvent: GIE_RSCONNECT_RESULT")
      if getglobal("LoadLoopFrame"):IsShown() then
        ShowLoadLoopFrame(false)
      end
      local ge = GameEventQue:getCurEvent()
      if ge.body.roomseverdata.result == 3 then
        Log("MultiplayerLobbyFrame_OnEvent: ")
        
        local function callBack()
          getglobal("MultiplayerLobbyFrame"):Hide()
          ReqRoomByOwId()
          local openmapBtnChecked = getglobal("RoomFrameOpenmapBtnChecked")
          local viewType = 0
          if openmapBtnChecked:IsShown() then
            viewType = 3
          elseif openmapBtnChecked:IsShown() then
            viewType = 1
          end
          local language = get_game_lang()
          statisticsGameEventNew(9500, 0, viewType, language)
        end
        
        if GetMiniWorksOneKeyEnterRoomState() ~= 1 and not isSocialHallReconnect and not IsRoomFrameShown() then
          OpenRoomFrame(callBack)
        end
      elseif ge.body.roomseverdata.result == 5 then
        if ClientCurGame and ClientCurGame:isInGame() then
          if IsRoomOwner() then
            MessageBox(8, GetS(219))
            getglobal("MessageBoxFrame"):SetClientString("\228\184\187\230\156\186\230\150\173\232\191\158")
          end
        else
          ShowGameTips(GetS(146), 3)
          isNoNetwork = false
        end
      elseif ge.body.roomseverdata.result < 5 then
        ShowGameTips(GetS(146), 3)
        isNoNetwork = false
      end
    end
  end
end

function MultiplayerLobbyFrame_OnShow()
  AccountManager:logoutRoomServer()
end
