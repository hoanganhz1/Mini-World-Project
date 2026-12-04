local g_oldmodleInfo = {}

function EnterMusicClub()
  if CurMainPlayer then
    if not g_oldmodleInfo.model then
      g_oldmodleInfo.isOne = true
    else
      g_oldmodleInfo.isOne = false
    end
    g_oldmodleInfo.model = AccountManager:getRoleModel()
    g_oldmodleInfo.geniusLv = AccountManager:getAccountData():getGenuisLv(g_oldmodleInfo.model)
    g_oldmodleInfo.skinmodel = AccountManager:getRoleSkinModel()
    g_oldmodleInfo.seatid = AccountManager:avatar_seat_current()
    g_oldmodleInfo.viewmode = CurMainPlayer:getViewMode()
    if not CurMainPlayer.composePlayerIndex then
      g_oldmodleInfo = {}
      return
    end
    local oldtype = ""
    g_oldmodleInfo.change = false
    g_oldmodleInfo.face = ""
    g_oldmodleInfo.changeface = false
    local needchange = false
    local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
    local seatInfoDef = next(seatInfo or {}) and seatInfo.def or seatInfo
    local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatInfoDef)
    if 0 < skin_id then
      needchange = true
    end
    if ChangeModelManager and ChangeModelManager:HasActorModel(CurMainPlayer:getUin()) and ActorComponentCallModule then
      local face = ActorComponentCallModule(CurMainPlayer, "ClientActorFuncWrapper", "getActorFacade")
      if not string.find(face, "avator") then
        g_oldmodleInfo.face = face
        g_oldmodleInfo.changeface = true
      end
    end
    if needchange then
      local index = CurMainPlayer:composePlayerIndex(g_oldmodleInfo.model, 0, 0)
      CurMainPlayer:changePlayerModel(index, 0, tostring(1))
      threadpool:work(function()
        local addAvatarType = PlayerAddAvatarPart()
        if not addAvatarType then
          local selfInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
          if selfInfo then
            g_MpActorAvatarInfo_Table[AccountManager:getUin()] = selfInfo
          end
          InGameAddAvatarPart(AccountManager:getUin())
          threadpool:wait(2)
          PlayerAddAvatarPart()
        end
      end)
      g_oldmodleInfo.change = true
    end
    local att = CurMainPlayer:getAttrib()
    if att then
      att:setImmuneType(-1, true)
    end
    getglobal("AccRideCallBtn"):Hide()
    getglobal("AccRideChangeBtn"):Hide()
    getglobal("AccSummonBtn"):Hide()
    PlayerHPBar_ShowOrHide(false)
    PlayerHungerBar_ShowOrHide(false)
    getglobal("PlayShortcut"):Hide()
    getglobal("PlayMainFrameBackpack"):Hide()
    getglobal("PlayerExpBarStar"):Hide()
    getglobal("PcGuideKeyTips"):Hide()
    getglobal("PcGuideKeySightMode"):Hide()
    getglobal("PlayerExpBar"):Hide()
    g_oldmodleInfo.levelShow = false
    if getglobal("PlayerLevelBar") and getglobal("PlayerLevelBar"):IsShown() then
      g_oldmodleInfo.levelShow = true
      LevelExpBar_ShowOrHide(false)
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_miniwork",
      "miniui/miniworld/c_minilobby"
    })
    local para = {}
    para.keep = true
    para.leaveFraction = GetInst("clubMainManager"):GetLeavefraction()
    GetInst("MiniUIManager"):OpenUI("clubMain", "miniui/miniworld/musicclub", "clubMainAutoGen", para)
    ClientCurGame:setOperateUI(false)
    if g_oldmodleInfo.isOne then
      ChatContentFrameEvent(nil, 1, "", GetS(111539))
      if g_oldmodleInfo.change then
        ShowGameTipsWithoutFilter(GetS(111542), 3)
      end
    elseif DealMusicClubIns and DealMusicClubIns:isEnableShowEnterTip() then
      ChatContentFrameEvent(nil, 1, "", GetS(111539))
      if g_oldmodleInfo.change then
        ShowGameTipsWithoutFilter(GetS(111542), 3)
      end
    end
    if not GetClientInfo():isPC() and 0 < GetIWorldConfig():getGameData("classical") then
      GetIWorldConfig():setGameData("classical", 0)
      GetIWorldConfig():setGameData("rocker", 1)
      SetControlMoveSwithState()
      ClientMgrAppalyGameSetData()
    end
    CurMainPlayer:setViewMode(3)
    CurMainPlayer:setInMusicClubArea(true)
    MusicClubSyncInArea(true)
    if GetInst("MiniClubInterface") then
      if GetInst("MiniUIManager"):GetCtrl("MiniClubPlayer") and GetInst("MiniUIManager"):GetCtrl("MiniClubPlayer").model:IsPlaying() then
        GetInst("MiniUIManager"):GetCtrl("clubMain"):SetPlayertype(true)
        InAearMusicRuning()
      end
      GetInst("MiniClubInterface"):EnterAreaSwitchPlayer()
      GetIWorldConfig():setGameData("musicopen", 1)
    end
    removeMusicClubHandWeapon()
  end
end

function LeaveMusicClub()
  if CurMainPlayer then
    if g_oldmodleInfo.change then
      if g_oldmodleInfo.changeface and g_oldmodleInfo.face then
        if ChangeModelManager and ChangeModelManager.changeCustomModel then
          ChangeModelManager:changeCustomModel(CurMainPlayer:getObjId(), g_oldmodleInfo.face)
        end
      elseif ChangeModelManager and ChangeModelManager.changeCustomModel then
        ChangeModelManager:changeCustomModel(CurMainPlayer:getObjId(), "playerskin_" .. CurMainPlayer:getObjId())
      end
    end
    ChatContentFrameEvent(nil, 1, "", GetS(111537))
    CurMainPlayer:setInMusicClubArea(false)
    if MusicClubSyncIns then
      MusicClubSyncIns:HostSendEnterArea(AccountManager:getUin(), false)
    end
    CurMainPlayer:setViewMode(g_oldmodleInfo.viewmode)
    local att = CurMainPlayer:getAttrib()
    if att then
      print("att:setImmuneType")
      att:setImmuneType(-1, false)
    end
    if GetInst("clubMainManager") then
      GetInst("clubMainManager"):SetLeavefraction()
    end
    GetInst("MiniUIManager"):CloseUI("clubMainAutoGen")
    ClientCurGame:setOperateUI(false)
    if IsNeedShowAccRideCallBtn and IsNeedShowAccRideCallBtn() then
      getglobal("AccRideCallBtn"):Show()
    end
    getglobal("AccRideChangeBtn"):Show()
    getglobal("AccSummonBtn"):Show()
    PlayerHPBar_ShowOrHide(true)
    PlayerHungerBar_ShowOrHide(true)
    getglobal("PlayShortcut"):Show()
    getglobal("PlayMainFrameBackpack"):Show()
    getglobal("PlayerExpBarStar"):Show()
    getglobal("PlayerExpBar"):Show()
    if GetClientInfo():isPC() then
      getglobal("PcGuideKeyTips"):Show()
      getglobal("PcGuideKeySightMode"):Show()
    end
    if g_oldmodleInfo.levelShow then
      LevelExpBar_ShowOrHide(true)
    end
    MusicClubSyncInArea(false)
    recoverMusicClubHandWeapon()
    GetInst("MiniClubInterface"):OutAreaSwitchPlayer()
    GetIWorldConfig():setGameData("musicopen", 0)
  end
end

function PlayerAddAvatarPart()
  local skinSeatInfos = GetInst("ShopDataManager"):GetSkinSeatInfos()
  local addpart = false
  if 0 < #skinSeatInfos then
    local seatInfo = skinSeatInfos[1]
    local var
    local id = {}
    local color = {}
    local body = CurMainPlayer:getBody()
    if 0 < #seatInfo then
      for i = 1, #seatInfo do
        local aSeatInfo = seatInfo[i]
        if aSeatInfo.isOpen and not aSeatInfo.isEmpty then
          seatid = aSeatInfo.def.seatid
          if seatid == 1 then
            local skinDef = aSeatInfo.def
            for k, v in pairs(skinDef.skin) do
              local partId = v.cfg.ModelID
              local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
              if partDef then
                local partType = partDef.Part
                local partId = partDef.ModelID
                if partType then
                  if partType == 2 then
                    local isSuccess = body:exchangePartFace(partId, partType, true)
                    if isSuccess then
                      addpart = true
                    end
                  elseif partType == 9 then
                  else
                    local isSuccess = body:addAvatarPartModel(partId, partType)
                    if isSuccess then
                      addpart = true
                    end
                  end
                end
              end
            end
            break
          end
        end
      end
    end
  end
  return addpart
end

function removeMusicClubHandWeapon()
  local itemid = CurMainPlayer:getCurToolID()
  if itemid ~= 0 and MusicClubSyncIns then
    MusicClubSyncIns:sysncEquipWeapon(AccountManager:getUin(), 0)
    g_oldmodleInfo.itemid = itemid
  end
end

function recoverMusicClubHandWeapon()
  if g_oldmodleInfo.itemid and MusicClubSyncIns then
    MusicClubSyncIns:sysncEquipWeapon(AccountManager:getUin(), g_oldmodleInfo.itemid)
    g_oldmodleInfo.itemid = nil
  end
end

function MusicClubSyncInArea(inArea)
  if MusicClubSyncIns then
    local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
    if 2 == mode then
      if IsRoomOwner() then
        MusicClubSyncIns:HostEnterClubArea(AccountManager:getUin(), inArea)
        if GetInst("clubMainManager") then
          GetInst("clubMainManager"):AddEnertUin(AccountManager:getUin())
          if GetMusicRunType() then
            InAearMusicRuning()
          end
        end
      else
        MusicClubSyncIns:ClienEnterClubArea(AccountManager:getUin(), inArea)
      end
    elseif 3 == mode then
      MusicClubSyncIns:ClienEnterClubArea(AccountManager:getUin(), inArea)
    elseif 1 == mode and GetMusicRunType() then
      InAearMusicRuning()
    end
  end
end

function MusicClubExitLeaveWorld()
  g_oldmodleInfo = {}
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):CloseUI("clubMainAutoGen")
  end
  if GetInst("clubMainManager") then
    GetInst("clubMainManager"):EntWorldInit()
  end
end

function MusicClubStartPlay()
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):SetStart()
  end
end

function MusicClubStopPlay()
  if GetInst("clubMainManager") then
    GetInst("clubMainManager"):ResetLeavefraction()
  end
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):SetStop()
  end
end

function MusicClubPlayAction(pointIndex, noteIndex, id)
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):PlayAction(pointIndex, noteIndex, id)
  end
end

function MusicClubShowFraction(result, dataset)
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):ShowFraction(result, dataset)
  end
end

function MusicCluShowTime(time)
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):ShowTime(time)
  end
end

function MusicCluAddFraction(uin, fraction, name)
  if GetInst("clubMainManager") then
    local mode = GetInst("QQMusicPlayerManager"):GetGameMode()
    if 2 == mode and IsRoomOwner() and uin == AccountManager:getUin() then
      return
    end
    GetInst("clubMainManager"):AddFraction(uin, fraction, name)
  end
end

function MusicCluHostGivePrizes(fraction)
  local tbList
  if type(fraction) == "table" then
    tbList = fraction
  else
    tbList = safe_string2table(fraction)
  end
  local dataset = MusicClubGetDataSet()
  local awardSet = safe_string2table(dataset)
  if not CurWorld then
    print("cur world is nil!!!!!!")
    return
  end
  for i, v in ipairs(tbList) do
    local player = CurWorld:getActorMgr():findPlayerByUin(v.uin)
    for k, d in ipairs(awardSet) do
      if d.awardWay == 0 then
        local rank = i - 1
        if rank == d.ranking then
          player:gainItems(d.awardId, 1)
        end
      elseif d.awardWay == 1 and v.fraction >= d.score then
        player:gainItems(d.awardId, 1)
      end
    end
  end
end

function MusicClubPlaySyncAction(uin, id)
  local player = WorldMgr:getPlayerByUin(uin)
  local body = player:getBody()
  body:playAnimBySeqId(clubMainActions[id])
end

function MusicClubLastTime(lastTime)
  local str = GetS(111536, lastTime)
  local cubCtrl = GetInst("MiniUIManager"):GetCtrl("clubMain")
  if cubCtrl then
    cubCtrl:ShowReadyMsg(str, true)
  end
  if lastTime == 15 then
    if ClientCurGame and GetInst("MiniClubPlayerManager") then
      local songDetail = GetInst("MiniClubPlayerManager"):GetNextSongDetail()
      if songDetail then
        local nextSongName = songDetail.song_name
        local chatStr = GetS(111541, nextSongName, 15)
        ClientCurGame:sendChat(chatStr, 1)
      end
    end
  elseif lastTime == 0 and cubCtrl then
    cubCtrl:ShowReadyMsg("", false)
  end
end

function InAearMusicRuning()
  local cubCtrl = GetInst("MiniUIManager"):GetCtrl("clubMain")
  if cubCtrl then
    cubCtrl:UpadteInAreaFraction()
  end
end

function ShowGameWaitMsg()
  local str = GetS(111538)
  local cubCtrl = GetInst("MiniUIManager"):GetCtrl("clubMain")
  if cubCtrl then
    cubCtrl:ShowReadyMsg(str, true)
  end
end

function MusicClubUins()
  if GetInst("clubMainManager") then
    return GetInst("clubMainManager"):GetEnterUins()
  end
  return ""
end

function MusicClubAddAreaUin(uin)
  if GetInst("clubMainManager") then
    GetInst("clubMainManager"):AddEnertUin(uin)
  end
  local player = MusicClubGetPlayer(uin)
  if player then
    player:setInMusicClubArea(true)
    local att = player:getAttrib()
    if att then
      att:setImmuneType(-1, true)
    end
  end
end

function MusicClubRemoveAreaUin(uin)
  if GetInst("clubMainManager") then
    GetInst("clubMainManager"):RemoveEnterUin(uin)
    if 0 == #GetInst("clubMainManager").enterUins and WorldMgr and WorldMgr.setGameRule then
      WorldMgr:setGameRule(GMRULE_ATTACKPLAYER, 57, 0)
    end
  end
  local player = MusicClubGetPlayer(uin)
  if player then
    if player.setInMusicClubArea then
      player:setInMusicClubArea(false)
    end
    if player.getAttrib then
      local att = player:getAttrib()
      if att and att.setImmuneType then
        att:setImmuneType(-1, false)
      end
    end
  end
end

function MusicClubSynsUins(uins)
  print("MusicClubSynsUins uins", uins)
  local suin = uins
  
  local function tendcall()
    local tuins = safe_string2table(suin)
    for k, v in ipairs(tuins) do
      MusicClubSynsAreaUin(tuins[k])
    end
  end
  
  threadpool:timer(3, 3, nil, tendcall)
end

function MusicClubSynsAreaUin(uin)
  local player = MusicClubGetPlayer(uin)
  if player then
    player:setInMusicClubArea(true)
    local att = player:getAttrib()
    if att then
      att:setImmuneType(-1, true)
    end
    threadpool:work(function()
      if uin ~= AccountManager:getUin() then
        local code, info = AddGetAvatarOtherSeatInfoQueue(uin, seatID)
        if code == 0 and info then
          local selfInfo = info
          g_MpActorAvatarInfo_Table[uin] = selfInfo
          if InGameAddAvatarPart then
            InGameAddAvatarPart(uin)
          end
        end
      end
    end)
  end
end

function MusicClubGetPlayer(uin)
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(uin)
  elseif CurWorld and CurWorld:getActorMgr() then
    player = CurWorld:getActorMgr():findPlayerByUin(uin)
  end
  return player
end

function MusicClubGetDataSet()
  local setDate = GetMiniClubAwardSet()
  if setDate then
    return table_tostring(setDate)
  end
  return "{}"
end

function GetMusicRunType()
  if GetInst("clubMainManager") then
    return GetInst("clubMainManager"):GetRunType()
  end
  return false
end

function MusicClubDownMount()
  PlayMainFrameRideBtn_OnClick()
  ShowGameTipsWithoutFilter(GetS(111546), 3)
end

function MusicClubStarPlay(id, lenth)
  if GetInst("clubMainManager") then
    GetInst("clubMainManager"):StartPlayMusic(lenth)
  end
  if GetInst("MiniUIManager") then
    local cubCtrl = GetInst("MiniUIManager"):GetCtrl("clubMain")
    if cubCtrl then
      cubCtrl:ShowReadyMsg("", false)
    end
  end
end

function MusicClubDanceSetGMMode(mode)
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):SetGMMode(mode)
  end
end

function ClientMgrAppalyGameSetData()
  GetClientInfo():appalyGameSetData()
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    CurMainPlayer:setViewMode(3)
  end
end
