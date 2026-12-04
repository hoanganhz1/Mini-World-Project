local NewGuideStep = g_OverseaCusEnum.NewGuideStep
local IsGuideMode = false

function NewGuideAddStep()
  DebugGuideLog("NewGuideAddStep", GameUIGuideStep)
  if GameUIGuideStep == NewGuideStep.CLICKFASTENTERBTN then
    getglobal("RoomFrameBottomFastEnterBtnFinger"):Hide()
    SetGuideStep(nil)
    statisticsGameEventNew_InLatin(974)
  else
    SetGameUIGuideStep(NewGuideStep.CLICKFASTENTERBTN)
    UpdateGameUIGuide_InLatin()
  end
end

function UpdateGameUIGuide_InLatin()
  getglobal("MiniLobbyFrameCenterMultiplayerFinger"):Hide()
  getglobal("MiniLobbyFrameGuideContent"):Hide()
  getglobal("MiniLobbyFrameGuide"):Hide()
  if GameUIGuideStep == NewGuideStep.CLICKMULTIPLAYER then
    getglobal("MiniLobbyFrameGuide"):Show()
    getglobal("MiniLobbyFrameCenterMultiplayerFinger"):Show()
    getglobal("MiniLobbyFrameCenterMultiplayer"):SetFrameLevel(2100)
    statisticsGameEventNew_InLatin(971)
    SetIsGuideMode(true)
    threadpool:work(UpdateFinger, getglobal("MiniLobbyFrameCenterMultiplayerFinger"), GameUIGuideStep)
  elseif GameUIGuideStep == NewGuideStep.CLICKFASTENTERBTN and GetIsGuideMode() then
    getglobal("RoomFrameBottomFastEnterBtnFinger"):Show()
    standReportEvent("39", "NEWPLAYER_HOMEPAGE_GUIDE_OVS", "FastJoin", "view")
    getglobal("MiniLobbyFrameCenterMultiplayer"):SetFrameLevel(1000)
    threadpool:work(UpdateFinger, getglobal("RoomFrameBottomFastEnterBtnFinger"), GameUIGuideStep)
    statisticsGameEventNew_InLatin(972)
    SetIsGuideMode(false)
  end
end

function UpdateFinger(finger, step)
  DebugGuideLog("UpdateFinger", finger, step, GameUIGuideStep)
  local FingerScale = 1
  local ScaleSpeed = 0.1
  while true do
    if GameUIGuideStep == step then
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
    else
      return
    end
    threadpool:wait(0)
  end
end

function statisticsGameEventNew_InLatin(event_Id)
  local deviveID = GetClientInfo():getDeviceID() or "0"
  local IsSkipGuide = getkv("IsSkipGuide")
  statisticsGameEventNew(event_Id, deviveID, IsSkipGuide, get_game_lang())
end

function SetIsSkipGuide(isSkip)
  if not getkv("IsSkipGuide") then
    setkv("IsSkipGuide", isSkip)
  end
end

function SetIsGuideMode(isGuidemode)
  IsGuideMode = isGuidemode
end

function GetIsGuideMode()
  return IsGuideMode
end

function CheckIsNoviceGuide(guide)
  if guide and GetGuideStep() == guide then
    return true
  end
  return false
end

function SetGameUIGuideStep(step)
  GameUIGuideStep = step
  SetGuideStep(step)
end
