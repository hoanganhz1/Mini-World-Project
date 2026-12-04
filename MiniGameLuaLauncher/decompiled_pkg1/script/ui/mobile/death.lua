Revive_Need_Star = 1
StarConvertByRevive = false
local deathClick = 5
local deathId = 0
local deathStateTime = 60

local function isInValid()
  return CurWorld == nil or ClientCurGame == nil or not ClientCurGame:isInGame()
end

local function ViewHideReset()
  local text = ""
  text = ReplaceFilterString(GetS(464))
  if CurWorld:isExtremityMode() then
    getglobal("ExtremityDeathFrameCause"):SetText(text)
  else
    getglobal("DeathFrameCause"):SetText(text)
  end
end

function UpdateDeath(id, defID, otherName)
  if isInValid() then
    return
  end
  deathId = id
  local text = ""
  if 0 < id then
    text = GetS(id)
    text = string.gsub(text, "@self", ReplaceFilterString(AccountManager:getNickName()))
    local def = MonsterCsv:get(defID)
    if def then
      otherName = def.Name
    end
    if otherName ~= nil and otherName ~= "" then
      text = string.gsub(text, "@other", "#c22FFDD" .. otherName .. "#n")
    else
      text = string.gsub(text, "@other", GetS(465))
    end
  elseif id == 0 then
    text = GetS(464)
    deathId = 464
  end
  text = ReplaceFilterString(text)
  if CurWorld:isExtremityMode() then
    getglobal("ExtremityDeathFrameCause"):SetText(text)
  else
    getglobal("DeathFrameCause"):SetText(text)
  end
end

local function DeathFrameConfirmRevive0()
  print("DeathFrameConfirmRevive0")
  if not ClientCurGame.getMainPlayer or ClientCurGame:getMainPlayer():revive(0) then
    print("DeathFrameConfirmRevive1")
    local deathFrame = getglobal("DeathFrame")
    print("DeathFrameConfirmRevive2")
    deathFrame:Hide()
    print("DeathFrameConfirmRevive3")
    ClientCurGame:setOperateUI(false)
    print("DeathFrameConfirmRevive4")
    ShowHomeMainUI()
    print("DeathFrameConfirmRevive5")
    print("DeathFrameConfirmRevive6")
  end
  print("DeathFrameConfirmRevive7")
end

function DeathReviveBtn_OnClick()
  print("DeathReviveBtn_OnClick1")
  if isInValid() then
    print("DeathReviveBtn_OnClick2")
    return
  end
  print("DeathReviveBtn_OnClick3")
  if hideOtherUI() then
    print("DeathReviveBtn_OnClick4")
    showOtherUI()
  end
  print("DeathReviveBtn_OnClick5")
  local reviveAdPositionId, authorUin, mapId = GetReviveAdPositionId()
  print("DeathReviveBtn_OnClick6")
  DeathFrame_StandReportEvent("RESURRECTION_POPUP", "RestartButton", "click", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    ReportEventToAppsFlyer("1003", "RESURRECTION_POPUP", "RestartButton", "click")
  end
  print("DeathReviveBtn_OnClick7")
  standReportEvent("412", "GAME_DIE_CHOICE", "TryAgain", "click", G_GetGameStandReportDataA())
  ReportEventToAppsFlyer("412", "GAME_DIE_CHOICE", "TryAgain", "click")
  print("DeathReviveBtn_OnClick8")
  deathClick = 1
  print("DeathReviveBtn_OnClick9")
  if not CurWorld:isGameMakerRunMode() then
    print("DeathReviveBtn_OnClick10")
    MessageBox(5, GetS(968), function(btn)
      if btn == "left" then
        print("DeathReviveBtn_OnClick12")
        DeathFrameConfirmRevive0()
        print("DeathReviveBtn_OnClick13")
      end
    end)
  else
    print("DeathReviveBtn_OnClick11")
    DeathFrameConfirmRevive0()
    print("DeathReviveBtn_OnClick14")
  end
  print("DeathReviveBtn_OnClick15")
end

function HideNewAdBtn(bHide, ad_position)
  if bHide then
    getglobal("DeathFrameNewAdBtn"):Hide()
    getglobal("DeathFrameRewardTips"):Hide()
    local reviveBtn = getglobal("DeathFrameReviveBtn")
    reviveBtn:SetPoint("bottomright", "DeathFrame", "bottom", -55, -61)
    print("DeathFrameNewAdBtn is hide now")
    print(gDebugTraceback())
  else
    getglobal("DeathFrameNewAdBtn"):Show()
    if ad_position and ad_position ~= 105 then
      getglobal("DeathFrameRewardTips"):Show()
    else
      getglobal("DeathFrameRewardTips"):Hide()
    end
    local reviveBtn = getglobal("DeathFrameReviveBtn")
    reviveBtn:SetPoint("bottomright", "DeathFrame", "bottom", -205, -61)
    print("DeathFrameNewAdBtn is show now")
    print(gDebugTraceback())
  end
end

function DeathContinueRevice()
  if isInValid() then
    return
  end
  local reviveAdPositionId, authorUin, mapId = GetReviveAdPositionId()
  DeathFrame_StandReportEvent("RESURRECTION_POPUP", "StarResurrectionButton", "click", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  standReportEvent("412", "GAME_DIE_CHOICE", "Continue", "click", G_GetGameStandReportDataA())
  deathClick = 2
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  if starNum < Revive_Need_Star then
    if IsStandAloneMode() then
      ShowGameTips(GetS(25832), 3)
      return
    end
    local needNum = Revive_Need_Star - starNum
    local lackNum = math.ceil(needNum / MiniCoin_Star_Ratio)
    local text = GetS(466, needNum, lackNum)
    StoreMsgBox(5, text, GetS(469), -2, lackNum, Revive_Need_Star)
    getglobal("StoreMsgboxFrame"):SetClientString("\229\164\141\230\180\187\230\152\159\230\152\159\228\184\141\232\182\179")
    SetStatisticRechargeSrc(5003, "\229\164\141\230\180\187")
  elseif ClientCurGame and ClientCurGame:getMainPlayer():revive(1) then
    local deathFrame = getglobal("DeathFrame")
    deathFrame:Hide()
  end
  if hideOtherUI() then
    showOtherUI()
  end
end

function DeathMiniCoinConvertStar()
  if isInValid() then
    return
  end
  StarConvertByRevive = false
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  if starNum < Revive_Need_Star then
    local needNum = math.ceil((Revive_Need_Star - starNum) / MiniCoin_Star_Ratio)
    local hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum <= hasNum then
      if AccountManager:getAccountData():notifyServerConsumeMiniCoin(needNum) ~= 0 then
        return
      end
      ClientCurGame:getMainPlayer():starConvert(needNum * MiniCoin_Star_Ratio)
      if AccountManager:getMultiPlayer() == 2 then
        StarConvertByRevive = true
      elseif ClientCurGame and ClientCurGame:getMainPlayer():revive(1) then
        local deathFrame = getglobal("DeathFrame")
        deathFrame:Hide()
      end
    else
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
    end
  elseif ClientCurGame and ClientCurGame:getMainPlayer():revive(1) then
    local deathFrame = getglobal("DeathFrame")
    deathFrame:Hide()
  end
end

function RevivePointMiniCoinConvertStar()
  if isInValid() then
    return
  end
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  if starNum < Revive_Need_Star then
    local needNum = math.ceil((Revive_Need_Star - starNum) / MiniCoin_Star_Ratio)
    local hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum <= hasNum then
      if AccountManager:getAccountData():notifyServerConsumeMiniCoin(needNum) ~= 0 then
        return
      end
      ClientCurGame:getMainPlayer():starConvert(needNum * MiniCoin_Star_Ratio)
      ClientCurGame:getMainPlayer():ResetRevivePoint()
      local answerDef = {FuncType = ANSWER_CONTINUE}
      NpcInteractAnswerOnClick(answerDef)
    else
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
    end
  else
    ClientCurGame:getMainPlayer():ResetRevivePoint()
    local answerDef = {FuncType = ANSWER_CONTINUE}
    NpcInteractAnswerOnClick(answerDef)
  end
end

function DeathMainMenuBtn_OnClick()
  if isInValid() then
    return
  end
  local deathFrame = getglobal("DeathFrame")
  deathFrame:Hide()
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
end

function DeathBackMainMenuBtn_OnClick()
  if isInValid() then
    return
  end
  local deathFrame = getglobal("DeathFrame")
  deathFrame:Hide()
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
end

function DeathFrame_OnLoad()
  DeathFrame_AddGameEvent()
end

local DeathTime = 0

function DeathFrame_AddGameEvent()
  local deathFrame = getglobal("DeathFrame")
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    arg1 = GameEventType.PlayerAttrChange
    DeathFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MainPlayerIde, function(context)
    NewEventBridgeOldEvent(GameEventType.MainPlayerIde, context)
    arg1 = GameEventType.MainPlayerIde
    DeathFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.CustomGameStage, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomGameStage, context)
    arg1 = GameEventType.CustomGameStage
    DeathFrame_OnEvent()
  end)
end

function DeathFrame_OnEvent()
  if isInValid() then
    return
  end
  local deathFrame = getglobal("DeathFrame")
  if arg1 == "GE_MAINPLAYER_DIE" then
    if ClientCurGame and ClientCurGame:isInGame() and (ClientCurGame:getGameStage() == 4 or CurMainPlayer ~= nil and CurMainPlayer:getGameResults() > 0) then
      return
    end
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if not CurWorld:isExtremityMode() and reviveMode == 0 then
      DeathTime = s
      if not deathFrame:IsShown() then
        deathFrame:Show()
      end
      if DeathTime <= 0 then
        DeathFrame_CanClick()
      else
        DeathFrame_StartTime()
      end
    end
  elseif arg1 == "GE_PLAYERATTR_CHANGE" then
    local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    local continueBtnStarNum = getglobal("DeathFrameContinueBtnStarNum")
    if starNum < Revive_Need_Star then
      continueBtnStarNum:SetTextColor(255, 0, 0)
    else
      continueBtnStarNum:SetTextColor(51, 55, 55)
    end
    if 0 < MainPlayerAttrib:getHP() then
      if deathFrame:IsShown() then
        deathFrame:Hide()
      end
      if getglobal("BattleDeathFrame") and getglobal("BattleDeathFrame"):IsShown() then
        getglobal("BattleDeathFrame"):Hide()
      end
    end
  elseif arg1 == "GE_CUSTOMGAME_STAGE" and getglobal("DeathFrame"):IsShown() then
    local s = DeathTime
    getglobal("DeathFrameRBtnMessageTime"):SetText(s .. "s")
    if DeathTime <= 0 then
      DeathFrame_CanClick()
    end
    DeathTime = DeathTime - 1
  end
end

t_DeathNeedHideFrame = {
  "MItemTipsFrame",
  "GameTipsFrame",
  "NickModifyFrame",
  "ChatInputFrame",
  "ChatContentFrame",
  "RoomUIFrame",
  "FriendUIFrame",
  "ActivityFrame",
  "GameRewardFrame",
  "SetMenuFrame",
  "GameSetFrame",
  "FeedBackFrame",
  "AchievementFinishTipsFrame",
  "CreateRoomFrame"
}

function DeathFrame_StartTime()
  if isInValid() then
    return
  end
  getglobal("DeathFrameReviveBtn"):Disable(true)
  getglobal("DeathFrameContinueBtn"):Disable(true)
  getglobal("DeathFrameADContinueBtn"):Disable(true)
  getglobal("DeathFrameReviveBtnText"):SetPoint("center", "DeathFrameReviveBtn", "center", 0, -12)
  getglobal("DeathFrameRBtnMessageTime"):Show()
  getglobal("DeathFrameRBtnMessageTime"):SetText(DeathTime .. "s")
end

function DeathFrame_CanClick()
  if isInValid() then
    return
  end
  getglobal("DeathFrameReviveBtn"):Enable(false)
  getglobal("DeathFrameContinueBtn"):Enable(false)
  getglobal("DeathFrameADContinueBtn"):Enable(false)
  getglobal("DeathFrameReviveBtnText"):SetPoint("center", "DeathFrameReviveBtn", "center", 0, 0)
  getglobal("DeathFrameRBtnMessageTime"):Hide()
end

local function onFirstDayDie()
  local now = AccountManager:getSvrTime()
  local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
  local isSameDay = 0
  if IsSameDay(now, createTime) then
    isSameDay = 1
  end
  local IsPc = 2
  if GetClientInfo():isPC() then
    IsPc = 1
  end
  local gameType = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
  local ownMap = "0"
  local worldDesc = AccountManager:getCurWorldDesc()
  if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
    ownMap = "1"
  end
  local worldtype = worldDesc and worldDesc.worldtype or 0
  local mapId = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    if worldDesc then
      mapId = worldDesc.fromowid
      if worldDesc.fromowid == 0 then
        mapId = worldDesc.worldid
      end
    end
  else
    mapId = DeveloperFromOwid
  end
  deathStateTime = 60
  threadpool:work(function()
    local frameDeath = getglobal("DeathFrame")
    while frameDeath:IsShown() and 0 <= deathStateTime do
      if deathStateTime == 0 then
        deathClick = 5
      end
      deathStateTime = deathStateTime - 1
      threadpool:wait(1)
    end
    statisticsGameEventNew(969, GetClientInfo():getDeviceID(), ownMap, worldtype, gameType, mapId, tostring(get_game_lang()), isSameDay, deathId, IsPc, deathClick)
    deathId = 464
  end)
end

function DeathFrameChangeDeathClick(num)
  if deathClick then
    deathClick = num
  end
end

function DeathFrame_OnShow()
  if isInValid() then
    return
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    DeathFrameConfirmRevive0()
    return
  end
  local reviveAdPositionId, authorUin, mapId = GetReviveAdPositionId()
  DeathFrame_StandReportEvent("RESURRECTION_POPUP", "-", "view", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  if reviveAdPositionId ~= 105 then
    threadpool:delay(1, function()
      if getglobal("DeathFrame"):IsShown() then
        ShowNativeAd(GetClientInfo():getApiId(), 17, getglobal("DeathFrameNativeAd"):GetRealWidth(), getglobal("DeathFrameNativeAd"):GetRealHeight(), 22, 0)
      end
    end)
  end
  HideAllFrame("DeathFrame", false)
  getglobal("GongNengFrame"):Hide()
  if GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):OpenUI()
  end
  for i = 1, #t_DeathNeedHideFrame do
    local frame = getglobal(t_DeathNeedHideFrame[i])
    if frame:IsShown() then
      frame:Hide()
    end
  end
  if MainPlayerAttrib then
    local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    local continueBtnStarNum = getglobal("DeathFrameContinueBtnStarNum")
    if starNum < Revive_Need_Star then
      continueBtnStarNum:SetTextColor(255, 0, 0)
    else
      continueBtnStarNum:SetTextColor(51, 55, 55)
    end
  end
  if not getglobal("DeathFrame"):IsReshow() then
    if ClientCurGame.setOperateUI ~= nil then
      ClientCurGame:setOperateUI(true)
    end
    standReportEvent("412", "GAME_DIE_CHOICE", "-", "view", G_GetGameStandReportDataA())
  end
  GetMusicManager():PlaySound2D("sounds/ui/info/death.ogg", 1)
  if IsAdUseNewLogic(reviveAdPositionId) then
    HandleShowADBtnView(false)
    if not GetClientInfo():isPC() then
      GetInst("AdService"):IsAdCanShow(reviveAdPositionId, function(result, ad_info)
        if result then
          HandleShowADBtnView(result)
        else
          local ad_info = ad_info
          threadpool:work(function()
            for i = 1, 3 do
              if ad_data_new.canShow(reviveAdPositionId, ad_info) then
                HandleShowADBtnView(true)
                break
              end
              threadpool:wait(1)
            end
          end)
        end
      end)
    end
  else
    threadpool:work(function()
      for i = 1, 3 do
        if GetClientInfo():isPC() then
          HandleShowADBtnView(false)
          break
        elseif t_ad_data.canShow(reviveAdPositionId) then
          HandleShowADBtnView(true)
          break
        else
          HandleShowADBtnView(false)
        end
        threadpool:wait(1)
      end
    end)
  end
  onFirstDayDie()
  if isEducationalVersion then
    BattleDeathFrameOnShow_Edu()
  end
  if IsOpenWikiBtnShow(WikiConfigEnum.DeadPopup) then
    getglobal("DeathFrameOpenWikiBtn"):Show()
  end
end

function DeathFrame_OnHide()
  if isInValid() then
    return
  end
  RemoveNativeAd(GetClientInfo():getApiId(), 17)
  threadpool:delay(1, function()
    RemoveNativeAd(GetClientInfo():getApiId(), 17)
  end)
  ViewHideReset()
  if not getglobal("DeathFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc and worldDesc.worldtype == 9 then
  else
    if IsInHomeLandMap and IsInHomeLandMap() then
      getglobal("GongNengFrame"):Hide()
    else
      getglobal("GongNengFrame"):Show()
    end
    GetInst("MiniUIManager"):ShowUI("DeveloperUIRoot")
  end
end

function GetReviveAdPositionId()
  if isInValid() then
    return
  end
  local reviveAdPositionId = 2
  local mapId, uin, authorUin = 0, AccountManager:getUin(), 0
  if CurWorld and CurWorld:isGameMakerRunMode() then
    if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc then
        mapId = wdesc.fromowid
        if wdesc.fromowid == 0 then
          mapId = wdesc.worldid
        end
        authorUin = getFromOwid(mapId)
        local isSelfDeveloper = false
        if authorUin == uin then
          local ddiRet = AccountManager:dev_developer_info(uin)
          isSelfDeveloper = ddiRet == ErrorCode.OK
          if isSelfDeveloper then
            reviveAdPositionId = 105
          end
        elseif wdesc.passportflag ~= nil then
          local ret = AccountManager:dev_developer_info(authorUin)
          if ret == ErrorCode.OK then
            reviveAdPositionId = 105
          end
        end
      end
    else
      mapId = DeveloperFromOwid
      local developerflag = CurWorld:getDeveloperFlag()
      if developerflag == 1 or developerflag == 0 then
        authorUin = getFromOwid(mapId)
        local ret = AccountManager:dev_developer_info(authorUin)
        if ret == ErrorCode.OK then
          reviveAdPositionId = 105
        end
      end
    end
  end
  return reviveAdPositionId, authorUin, mapId
end

function ShowDeathFrameADContinueBtn(isShow)
  if isInValid() then
    return
  end
  local DeathFrameReviveBtn = getglobal("DeathFrameReviveBtn")
  local DeathFrameContinueBtn = getglobal("DeathFrameContinueBtn")
  local DeathFrameADContinueBtn = getglobal("DeathFrameADContinueBtn")
  if isShow then
    if not DeathFrameADContinueBtn:IsShown() then
      DeathFrameADContinueBtn:Show()
      DeathFrameReviveBtn:SetPoint("bottomright", "DeathFrame", "bottom", -114, -140)
      DeathFrameContinueBtn:SetPoint("left", "DeathFrameReviveBtn", "right", 30, 0)
    end
    local reviveAdPositionId, authorUin, mapId = GetReviveAdPositionId()
    if IsAdUseNewLogic(reviveAdPositionId) then
      if reviveAdPositionId == 105 then
        StatisticsADNew("show", reviveAdPositionId, nil, nil, authorUin, mapId)
      else
        StatisticsADNew("show", reviveAdPositionId)
      end
      if IsAdReportUseNewLogic(reviveAdPositionId) then
        GetInst("AdService"):Ad_Show(reviveAdPositionId)
      elseif AccountManager.ad_show then
        AccountManager:ad_show(reviveAdPositionId)
      end
    else
      if reviveAdPositionId == 105 then
        StatisticsAD("show", reviveAdPositionId, nil, authorUin, mapId)
      else
        StatisticsAD("show", reviveAdPositionId)
      end
      if AccountManager.ad_show then
        AccountManager:ad_show(reviveAdPositionId)
      end
    end
    AD_StandReportEventShow(tostring(mapId), reviveAdPositionId, false)
  else
    DeathFrameADContinueBtn:Hide()
    DeathFrameReviveBtn:SetPoint("bottomright", "DeathFrame", "bottom", -60, -140)
    DeathFrameContinueBtn:SetPoint("left", "DeathFrameReviveBtn", "right", 125, 0)
  end
end

function DeathChooseFrameADContinueBtn_OnClick()
  if isInValid() then
    return
  end
  deathClick = 3
  local reviveAdPositionId, authorUin, mapId = GetReviveAdPositionId()
  AD_StandReportEventShow(tostring(mapId), reviveAdPositionId, true)
  if IsAdUseNewLogic(reviveAdPositionId) then
    if reviveAdPositionId == 105 then
      StatisticsADNew("onclick", reviveAdPositionId, nil, nil, authorUin, mapId)
    else
      StatisticsADNew("onclick", reviveAdPositionId)
    end
  elseif reviveAdPositionId == 105 then
    StatisticsAD("onclick", reviveAdPositionId, nil, authorUin, mapId)
  else
    StatisticsAD("onclick", reviveAdPositionId)
  end
  local reviveAdPositionData = {
    position = reviveAdPositionId,
    authorUin = authorUin,
    mapId = mapId
  }
  if WatchADNetworkTips(OnReqWatchADRevive, reviveAdPositionData) then
    OnReqWatchADRevive(reviveAdPositionData)
  end
end

function ExtremityDeathFrame_OnLoad()
  ExtremityDeathFrame_AddGameEvent()
end

function ExtremityDeathFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MainPlayerIde, function(context)
    NewEventBridgeOldEvent(GameEventType.MainPlayerIde, context)
    arg1 = GameEventType.MainPlayerIde
    ExtremityDeathFrame_OnEvent()
  end)
end

function ExtremityDeathFrame_OnEvent()
  if isInValid() then
    return
  end
  if arg1 == "GE_MAINPLAYER_DIE" then
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if CurWorld:isExtremityMode() and reviveMode == 0 then
      getglobal("ExtremityDeathFrame"):Show()
    end
  end
end

function ExtremityDeathFrame_OnShow()
  if isInValid() then
    return
  end
  HideAllFrame("ExtremityDeathFrame", false)
  getglobal("GongNengFrame"):Hide()
  for i = 1, #t_DeathNeedHideFrame do
    local frame = getglobal(t_DeathNeedHideFrame[i])
    if frame:IsShown() then
      frame:Hide()
    end
  end
  local score = AccountManager:getAccountData():getOWScore(CurWorld:getOWID())
  local highestScore = AccountManager:getAccountData():getOWHighestScore()
  getglobal("ExtremityDeathFrameTheScore"):SetText(GetS(3176) .. "\239\188\154" .. "#cffffff" .. score .. "#n", 235, 182, 68)
  getglobal("ExtremityDeathFrameHighestScore"):SetText(GetS(3177) .. "\239\188\154" .. "#cffffff" .. highestScore .. "#n", 235, 182, 68)
  if score == highestScore then
    getglobal("ExtremityDeathFrameDescTitle"):Show()
  else
    getglobal("ExtremityDeathFrameDescTitle"):Hide()
  end
  GetMusicManager():PlaySound2D("sounds/ui/info/death.ogg", 1)
  EnterMainMenuInfo.t_RestarExtremity = {}
  if AccountManager:getMultiPlayer() == 0 then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc ~= nil then
      table.insert(EnterMainMenuInfo.t_RestarExtremity, {
        worldType = worldDesc.worldtype,
        name = worldDesc.worldname,
        terrType = worldDesc.createdata.terrtype,
        seed = worldDesc.createdata.seedstr,
        roleModel = AccountManager:getRoleModel()
      })
    end
    AccountManager:requestLockOWorld(CurWorld:getOWID())
  else
  end
  if not getglobal("ExtremityDeathFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  onFirstDayDie()
end

function ExtremityDeathFrame_OnHide()
  if isInValid() then
    return
  end
  ViewHideReset()
  if not getglobal("GongNengFrame"):IsShown() then
    if IsInHomeLandMap and IsInHomeLandMap() then
      getglobal("GongNengFrame"):Hide()
      ShowHomeMainUI()
    else
      getglobal("GongNengFrame"):Show()
    end
  end
  if not getglobal("ExtremityDeathFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function ExtremityDeathFrameBackMainMenuBtn_OnClick()
  if isInValid() then
    return
  end
  EnterMainMenuInfo.t_RestarExtremity = {}
  getglobal("ExtremityDeathFrame"):Hide()
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
end

function ExtremityDeathFrameRestartBtn_OnClick()
  if isInValid() then
    return
  end
  if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
    if CanShowNotEnoughArchiveWithOperate(function()
      ExtremityDeathFrameRestartBtn_OnClick()
    end) then
      return
    end
    MessageBox(4, GetS(10))
    getglobal("MessageBoxFrame"):SetClientString("\229\136\155\229\187\186\229\156\176\229\155\190\228\184\138\233\153\144")
    return
  end
  getglobal("ExtremityDeathFrame"):Hide()
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
end

local advert_resid = -1
local advert_resnum = 0

function HandleShowADBtnView(visible)
  local adConfig = ns_version.revive
  local reviveAdPositionId, authorUin, mapId = GetReviveAdPositionId()
  print("testAd HandleShowADBtnView visible ", visible)
  print("testAd HandleShowADBtnView ", adConfig)
  print("testAd HandleShowADBtnView reviveAdPositionId", reviveAdPositionId)
  if not adConfig and reviveAdPositionId ~= 105 then
    return
  end
  
  local function hideNewADFrameFunc()
    getglobal("DeathFrameNewADFrame"):Hide()
    local light2 = getglobal("DeathFrameNewADFrameBoxBtnLight2")
    if light2 then
      light2:StopUVAnim()
    end
    local light3 = getglobal("DeathFrameNewADFrameGetRewardBtnLight3")
    if light3 then
      light3:StopUVAnim()
    end
  end
  
  local adFrame = getglobal("DeathFrameNewAdBtn")
  if adFrame then
    local btnRevive = getglobal("DeathFrameReviveBtn")
    local btnContinue = getglobal("DeathFrameContinueBtn")
    local mTombstone = getglobal("DeathFrameTombstone")
    if visible and (check_apiid_ver_conditions(adConfig) or reviveAdPositionId == 105) then
      AD_StandReportEventShow(mapId, reviveAdPositionId, false)
      local isShowNewAdBtn = false
      local isShowNewAdBtnItem = false
      local isShow2023AdBtn = true
      if isShowNewAdBtn then
        HideNewAdBtn(true, reviveAdPositionId)
      end
      local num = math.random()
      local item = getglobal("DeathFrameRewardTipsItemBkg")
      local icon = getglobal("DeathFrameRewardTipsItemIcon")
      local liveDay = CurMainPlayer:getSurviveDay(CurWorld:getCurMapID())
      local index = 1
      local idx = 1
      while adConfig["reward" .. index] do
        local min = adConfig["reward" .. index].day_min or 0
        local max = adConfig["reward" .. index].day_max or math.huge
        if liveDay >= min and liveDay <= max then
          while adConfig["reward" .. index]["item" .. idx] do
            idx = idx + 1
          end
          break
        end
        index = index + 1
      end
      if adConfig["reward" .. index] or reviveAdPositionId == 105 then
        if IsAdUseNewLogic(reviveAdPositionId) then
          if reviveAdPositionId == 105 then
            StatisticsADNew("show", reviveAdPositionId, nil, nil, authorUin, mapId)
          else
            StatisticsADNew("show", reviveAdPositionId)
          end
          if IsAdReportUseNewLogic(reviveAdPositionId) then
            GetInst("AdService"):Ad_Show(reviveAdPositionId)
          elseif AccountManager.ad_show then
            AccountManager:ad_show(reviveAdPositionId)
          end
        else
          if reviveAdPositionId == 105 then
            StatisticsAD("show", reviveAdPositionId, nil, authorUin, mapId)
          else
            StatisticsAD("show", reviveAdPositionId)
          end
          if AccountManager.ad_show then
            AccountManager:ad_show(reviveAdPositionId)
          end
        end
        local isShowItem = math.random()
        isShowItem = isShowItem < (adConfig.revive_probability or 0)
        if isShowItem and reviveAdPositionId ~= 105 then
          if isShowNewAdBtnItem then
            item:Show()
            icon:Show()
          end
          local totalNum = 0
          local itemID = -1
          local itemNum = 0
          for i = 1, idx - 1 do
            if num > totalNum and num <= totalNum + (adConfig["reward" .. index]["item" .. i][3] or 0) then
              itemID = adConfig["reward" .. index]["item" .. i][1] or -1
              itemNum = adConfig["reward" .. index]["item" .. i][2] or 0
              break
            end
            totalNum = totalNum + (adConfig["reward" .. index]["item" .. i][3] or 0)
          end
          if 0 < itemID then
            local detailsIcon = getglobal("DeathFrameNewAdDetailsIcon")
            local detailsName = getglobal("DeathFrameNewAdDetailsName")
            local detailsType = getglobal("DeathFrameNewAdDetailsType")
            local detailsDesc = getglobal("DeathFrameNewAdDetailsDesc")
            local itemDef = ItemDefCsv:get(itemID)
            if itemDef then
              detailsName:SetText(itemDef.Name)
              detailsType:SetText(itemDef.TypeDesc)
              detailsDesc:SetText(itemDef.Desc)
            end
            SetItemIcon(detailsIcon, itemID)
            adFrame:SetClientUserData(0, itemID)
            adFrame:SetClientUserData(1, itemNum)
            adFrame:SetClientUserData(2, reviveAdPositionId or 2)
            advert_resid = itemID
            advert_resnum = itemNum
          else
            adFrame:SetClientUserData(0, -1)
            adFrame:SetClientUserData(1, 0)
            adFrame:SetClientUserData(2, reviveAdPositionId or 2)
            advert_resid = -1
            advert_resnum = 0
          end
        else
          item:Hide()
          icon:Hide()
          adFrame:SetClientUserData(0, -1)
          adFrame:SetClientUserData(1, 0)
          adFrame:SetClientUserData(2, reviveAdPositionId)
          advert_resid = -1
          advert_resnum = 0
          if reviveAdPositionId == 105 then
            hideNewADFrameFunc()
          end
        end
        if AccountManager.ad_show then
          AccountManager:ad_show(reviveAdPositionId)
        end
        if adConfig and adConfig.ad_reward_switch and adConfig.ad_reward_switch == 1 and reviveAdPositionId ~= 105 then
        else
          hideNewADFrameFunc()
        end
      else
        HideNewAdBtn(true)
        hideNewADFrameFunc()
      end
      if isShow2023AdBtn then
        adFrame:Hide()
        HideNewAdBtn(true, reviveAdPositionId)
        hideNewADFrameFunc()
        local adBtnMode = reviveAdPositionId == 105 and 2 or 1
        local adTipsStr = ""
        if reviveAdPositionId == 105 then
          adTipsStr = GetS(50704)
        else
          adTipsStr = GetS(50703)
        end
        DeathFrame_2023ReviveADShow(adBtnMode, adTipsStr)
      end
    else
      HideNewAdBtn(true)
      hideNewADFrameFunc()
      DeathFrame_2023ReviveADHide()
    end
    if reviveAdPositionId == 105 then
      print("testAD reviveAdPositionId 105 ")
      getglobal("DeathFrameTombstone"):SetTexture("ui/mobile/texture0/bigtex/img_Resurrection_AD01.png")
    else
      print("testAD reviveAdPositionId 105 else ")
      getglobal("DeathFrameTombstone"):SetTexture("ui/mobile/texture0/bigtex/img_Resurrection_AD02.png")
    end
  end
end

function DeathChooseFrameNewADContinueBtn_OnClick()
  local adFrame = getglobal("DeathFrameNewAdBtn")
  if isInValid() then
    return
  end
  deathClick = 3
  local reviveAdPositionId, authorUin, mapId = GetReviveAdPositionId()
  reviveAdPositionId = reviveAdPositionId or 2
  if IsAdUseNewLogic(reviveAdPositionId) then
    if reviveAdPositionId == 105 then
      StatisticsADNew("onclick", reviveAdPositionId, nil, nil, authorUin, mapId)
    else
      StatisticsADNew("onclick", reviveAdPositionId)
    end
  elseif reviveAdPositionId == 105 then
    StatisticsAD("onclick", reviveAdPositionId, nil, authorUin, mapId)
  else
    StatisticsAD("onclick", reviveAdPositionId)
  end
  DeathFrame_StandReportEvent("RESURRECTION_POPUP", "AdPlayResurrectionButton", "click", {
    cid = tostring(mapId),
    standby3 = reviveAdPositionId
  })
  AD_StandReportEventShow(tostring(mapId), reviveAdPositionId, true)
  local reviveAdPositionData = {
    position = reviveAdPositionId,
    authorUin = authorUin,
    mapId = mapId,
    resid = advert_resid or -1,
    resnum = advert_resnum or 0
  }
  if WatchADNetworkTips(OnReqWatchADRevive, reviveAdPositionData) then
    OnReqWatchADRevive(reviveAdPositionData)
  end
end

function DeathChooseFrameADContinueBtn_OnEnter()
  print("DeathChooseFrameADContinueBtn_OnEnter call")
  local details = getglobal("DeathFrameNewAdDetails")
  if details then
    details:Show()
  end
end

function DeathChooseFrameADContinueBtn_OnLeave()
  print("DeathChooseFrameADContinueBtn_OnLeave call")
  local details = getglobal("DeathFrameNewAdDetails")
  if details then
    details:Hide()
  end
end

function DeathChooseFrameADContinueBtn_OnMouseDown()
  local details = getglobal("DeathFrameNewAdDetails")
  if details then
    details:Show()
  end
end

function DeathChooseFrameADContinueBtn_OnMouseUp()
  local details = getglobal("DeathFrameNewAdDetails")
  if details then
    details:Hide()
  end
end

function DeathFrame_StandReportEvent(cID, oID, event, eventTb)
  eventTb = eventTb or {}
  if not eventTb.cid then
    eventTb.cid = tostring(G_GetFromMapid())
  end
  standReportEvent("1003", cID, oID, event, eventTb)
end

function DeathOpenWikiBtn_OnClick()
  OpenWiki(WikiConfigEnum.DeadPopup)
end

function DeathFrame_2023ReviveADShow(mode, adTipsStr)
  print("DeathFrame_Show2023AD mode:", mode)
  local DeathFrame2023AdBtnStr = "DeathFrame2023ReviveAdBtn"
  local DeathFrame2023AdBtn = getglobal(DeathFrame2023AdBtnStr)
  local DeathFrame2023AdBtnText = getglobal(DeathFrame2023AdBtnStr .. "Text")
  local DeathFrame2023Crystalbox = getglobal(DeathFrame2023AdBtnStr .. "Crystalbox")
  local DeathFrame2023Revive_tmm = getglobal(DeathFrame2023AdBtnStr .. "Revive_tmm")
  local DeathFrame2023Effect_star = getglobal(DeathFrame2023AdBtnStr .. "Effect_star")
  local DeathFrame2023Clapstick = getglobal(DeathFrame2023AdBtnStr .. "Clapstick")
  DeathFrame2023AdBtn:Show()
  DeathFrame2023Clapstick:Show()
  DeathFrame2023Clapstick:SetUVAnimation(40, true)
  DeathFrame2023AdBtnText:SetText(adTipsStr)
  if mode == 1 then
    DeathFrame2023Crystalbox:Show()
    DeathFrame2023Effect_star:Show()
    DeathFrame2023Effect_star:SetUVAnimation(70, true)
    DeathFrame2023Revive_tmm:Hide()
  else
    DeathFrame2023Revive_tmm:Show()
    DeathFrame2023Crystalbox:Hide()
    DeathFrame2023Effect_star:Hide()
  end
end

function DeathFrame_2023ReviveADHide()
  local DeathFrame2023AdBtnStr = "DeathFrame2023ReviveAdBtn"
  local DeathFrame2023AdBtn = getglobal(DeathFrame2023AdBtnStr)
  DeathFrame2023AdBtn:Hide()
end
