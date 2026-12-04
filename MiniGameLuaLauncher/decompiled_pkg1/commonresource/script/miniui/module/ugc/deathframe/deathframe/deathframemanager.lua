local DeathFrameManager = Class("DeathFrameManager")
local instance

function DeathFrameManager:GetInst()
  if instance == nil then
    instance = ClassList.DeathFrameManager.instance()
  end
  return instance
end

function DeathFrameManager:Init()
  self.Revive_Need_Star = 1
  self.StarConvertByRevive = false
  self.deathClick = 5
  self.deathStateTime = 60
  self.deathId = 0
  self.t_DeathNeedHideFrame = {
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
end

function DeathFrameManager:InitUI(param)
  self.param = param or {}
  if not self.eventReged then
    self.eventReged = true
    self.RegEvent()
  end
end

function DeathFrameManager:RegEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    local arg1 = GameEventType.PlayerAttrChange
    local theCtrl = DeathFrameManager:GetInst():GetCtrl()
    if theCtrl then
      theCtrl:FGUIHandleEvent(arg1)
    end
  end)
  SubscribeGameEvent(nil, GameEventType.MainPlayerIde, function(context)
    NewEventBridgeOldEvent(GameEventType.MainPlayerIde, context)
    local arg1 = GameEventType.MainPlayerIde
    if ClientCurGame and ClientCurGame:isInGame() and (ClientCurGame:getGameStage() == 4 or CurMainPlayer ~= nil and CurMainPlayer:getGameResults() > 0) then
      return
    end
    if not CurWorld then
      return
    end
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if not CurWorld:isExtremityMode() and reviveMode == 0 then
      local theCtrl = DeathFrameManager:GetInst():CreateCtrl()
      local param = DeathFrameManager:GetInst().param
      if theCtrl then
        theCtrl.model:SetIncomingParam(param)
        theCtrl:FGUIHandleEvent(arg1)
      end
    end
  end)
  SubscribeGameEvent(nil, GameEventType.CustomGameStage, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomGameStage, context)
    local arg1 = GameEventType.CustomGameStage
    local theCtrl = DeathFrameManager:GetInst():GetCtrl()
    if theCtrl then
      theCtrl:FGUIHandleEvent(arg1)
    end
  end)
end

function DeathFrameManager:CreateCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("DeathFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_DeathFrame"
    })
    GetInst("MiniUIManager"):OpenUI("DeathFrame", "miniui/miniworld/ugc_DeathFrame", "DeathFrameAutoGen", {})
    local autogen = GetInst("MiniUIManager"):GetUI("DeathFrameAutoGen")
    if autogen and autogen.ctrl then
      autogen.ctrl:Hide()
      return autogen.ctrl
    end
  end
  return nil
end

function DeathFrameManager:GetCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("DeathFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function DeathFrameManager:isInValid()
  return CurWorld == nil or ClientCurGame == nil or not ClientCurGame:isInGame()
end

function DeathFrameManager:DeathMiniCoinConvertStar()
  if self:isInValid() then
    return
  end
  self.StarConvertByRevive = false
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  local Revive_Need_Star_new = self.Revive_Need_Star
  if self:GetCtrl() then
    Revive_Need_Star_new = self:GetCtrl():checkReviveStar()
  end
  if starNum < Revive_Need_Star_new then
    local needNum = math.ceil((Revive_Need_Star_new - starNum) / MiniCoin_Star_Ratio)
    local hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum <= hasNum then
      local function callback(success)
        if not success then
          return
        end
        ClientCurGame:getMainPlayer():revive(1)
        GetInst("MiniUIManager"):CloseUI("DeathFrameAutoGen")
      end
      
      AccountManager:getAccountData():coinConvertStar(needNum, callback)
    else
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
    end
  else
    ClientCurGame:getMainPlayer():revive(1)
    GetInst("MiniUIManager"):CloseUI("DeathFrameAutoGen")
  end
end

function DeathFrameManager:RevivePointMiniCoinConvertStar()
  if self:isInValid() then
    return
  end
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  if starNum < self.Revive_Need_Star then
    local needNum = math.ceil((self.Revive_Need_Star - starNum) / MiniCoin_Star_Ratio)
    local hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum <= hasNum then
      local function callback(success)
        if success then
          ClientCurGame:getMainPlayer():ResetRevivePoint()
          
          local answerDef = {FuncType = ANSWER_CONTINUE}
          NpcInteractAnswerOnClick(answerDef)
        end
      end
      
      AccountManager:getAccountData():coinConvertStar(needNum, callback)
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

function DeathFrameManager:onFirstDayDie()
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
  self.deathStateTime = 60
  threadpool:work(function()
    while GetInst("MiniUIManager"):IsShown("DeathFrameAutoGen") and self.deathStateTime >= 0 do
      if self.deathStateTime == 0 then
        self.deathClick = 5
      end
      self.deathStateTime = self.deathStateTime - 1
      threadpool:wait(1)
    end
    self.deathId = 464
  end)
end

function DeathFrameManager:DeathFrameChangeDeathClick(num)
  if self.deathClick then
    self.deathClick = num
  end
end

function DeathFrameManager:checkSpecialAttackType(buff, id)
  local buffTable = {
    ["1033001"] = 86039,
    ["1051001"] = 86041
  }
  if buffTable[buff] then
    return true, buffTable[buff]
  end
  buff = tonumber(buff)
  if buff and 0 < buff then
    local data = DefMgr:getBuffDef(buff)
    if data and (data.Nature == 5 or data.Nature == 6) then
      return true, 86040
    end
  end
  return false, 0
end

function UpdateDeath(id, defID, otherName, buff)
  if GetInst("DeathFrameManager"):isInValid() then
    return
  end
  local tempBuff = buff or 0
  local replace, newId = GetInst("DeathFrameManager"):checkSpecialAttackType(tempBuff, id)
  if replace then
    id = newId
  end
  GetInst("DeathFrameManager").deathId = id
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
    if CurMainPlayer and CurMainPlayer:getLastAttackedType() == ATTACK_ICE then
      text = GetS(86040)
      text = string.gsub(text, "@self", ReplaceFilterString(AccountManager:getNickName()))
      GetInst("DeathFrameManager").deathId = 86040
    else
      text = GetS(464)
      GetInst("DeathFrameManager").deathId = 464
    end
  end
  text = ReplaceFilterString(text)
  text = GenerateUBBStr(text)
  if CurWorld:isExtremityMode() then
    if GetInst("ExtremityDeathFrameManager") then
      GetInst("ExtremityDeathFrameManager"):InitUI({textCause = text})
    end
  else
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if reviveMode and reviveMode == 1 then
      if GetInst("BattleDeathFrameManager") then
        GetInst("BattleDeathFrameManager"):InitUI()
      end
    elseif GetInst("DeathFrameManager") then
      GetInst("DeathFrameManager"):InitUI({textCause = text})
    end
  end
end

function DeathFrameManager:GetReviveAdPositionId(isNotCheckGameMode)
  if self:isInValid() then
    return
  end
  local reviveAdPositionId = 2
  local mapId, uin, authorUin = 0, AccountManager:getUin(), 0
  if isNotCheckGameMode or CurWorld and CurWorld:isGameMakerRunMode() then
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

function DeathFrameManager:DeathFrame_StandReportEvent(cID, oID, event, eventTb)
  eventTb = eventTb or {}
  if not eventTb.cid then
    eventTb.cid = tostring(G_GetFromMapid())
  end
  standReportEvent("1003", cID, oID, event, eventTb)
end
