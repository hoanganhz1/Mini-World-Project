local actionExpressionManager = Class("actionExpressionManager")
local instance

function actionExpressionManager:GetInst()
  if not instance then
    instance = ClassList.actionExpressionManager.instance()
  end
  return instance
end

function actionExpressionManager:Init()
  self.define = {}
  self.define.MAX_ACTION_CUT_NUM = 8
  self.ActionShortCutTable = {}
  self.ActionLibraryTable = {}
  self.UserActionSetData = {
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8
  }
  self.KEY_SKIN_FIRST_USE_INGAME = "KEY_SKIN_FIRST_USE_INGAME"
  self.KEY_SKIN_LAST_USE_INGAME = "KEY_SKIN_LAST_USE_INGAME"
  self.maxPhraseNum = 10
  self.transferCoolTime = 15
  self.schedulerTransfer = nil
  self.bolTransfered = false
  self.recordTransferTime = 0
  self.actHappy2Def = nil
  self.bolReportSpecial = false
  self.isActorInviteBtnCoolingTime = false
  self.nActorInviteBtnCoolingTime = 0
  self.isBeInvite = false
  self.isRefuseCurPlayer = false
  self.actorInviteTable = {}
  self.beInviteTable = {}
  self.briefInfos = {}
  self.isPlayingactorInviteAni = false
  self.nPlayingactorInviteAni = 0
  self.transferIndex = 0
  self.bShowBuyAvatarUI = nil
  self.nShowBuyAvatarUITime = 0
  self.nShowBuyAvatarUITotalTime = 20
  self.nShowBuyAvatarUIResetTime = 3600
end

function actionExpressionManager:IsOpenNew()
  return true
end

function actionExpressionManager:OpenActionExpression()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_ingame"
  })
  GetInst("MiniUIManager"):OpenUI("actionExpression", "miniui/miniworld/actionExpression", "actionExpressionAutoGen")
end

function actionExpressionManager:CloseActionExpression()
  GetInst("MiniUIManager"):CloseUI("actionExpressionAutoGen")
end

function actionExpressionManager:OpenActorInviteTip()
  if self.actorInviteTipParam then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp"
    })
    GetInst("MiniUIManager"):OpenUI("actorInviteTip", "miniui/miniworld/actorInviteTip", "actorInviteTipAutoGen", self.actorInviteTipParam)
  end
end

function actionExpressionManager:OpenActionLibrary()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("actionLibrary", "miniui/miniworld/actionLibrary", "actionLibraryAutoGen")
end

function actionExpressionManager:GetMaxActionCutNum()
  return self.define.MAX_ACTION_CUT_NUM
end

function actionExpressionManager:GetActionShortCutTable()
  return self.ActionShortCutTable
end

function actionExpressionManager:GetActionLibraryTable()
  return self.ActionLibraryTable
end

function actionExpressionManager:GetUserActionSetData()
  return self.UserActionSetData
end

function actionExpressionManager:GetBolReportSpecial()
  return self.bolReportSpecial
end

function actionExpressionManager:AccountIsUsingSkin(skinID)
  return AccountManager:getRoleSkinModel() == skinID
end

function actionExpressionManager:AccountIsFirstTimeUseSkinInGame(skinID)
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  return getkv(self.KEY_SKIN_FIRST_USE_INGAME .. uin .. skinID)
end

function actionExpressionManager:IsAccountLastTimeUsedSkin()
  local curSkinID = 0
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  local lastSkinID = getkv(self.KEY_SKIN_LAST_USE_INGAME .. uin) or 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    curSkinID = GetMyInMapCurSkinId()
  end
  self:setAccountLastTimeUsedSkin(curSkinID)
  return tonumber(curSkinID) ~= tonumber(lastSkinID)
end

function actionExpressionManager:AccountSetUnFirstTimeUseSkinInGame(skinID)
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  setkv(self.KEY_SKIN_FIRST_USE_INGAME .. uin .. skinID, true)
end

function actionExpressionManager:setAccountLastTimeUsedSkin(skinID)
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  setkv(self.KEY_SKIN_LAST_USE_INGAME .. uin, skinID)
end

function actionExpressionManager:sortActionShortTableByWeight(bol)
  local MAX_ACTION_CUT_NUM = self:GetMaxActionCutNum()
  local arrTemp = {}
  for index, value in ipairs(self.ActionLibraryTable) do
    table.insert(arrTemp, value)
  end
  table.sort(arrTemp, function(a, b)
    if a.SortWeight == b.SortWeight then
      return a.ID < b.ID
    else
      return a.SortWeight < b.SortWeight
    end
  end)
  for i = 1, MAX_ACTION_CUT_NUM do
    table.insert(self.ActionShortCutTable, arrTemp[i])
  end
end

function actionExpressionManager:UpdataActionLibraryTable()
  self.ActionLibraryTable = {}
  local skinID = 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    skinID = GetMyInMapCurSkinId()
  end
  local num = DefMgr:getPlayActDefNum()
  for i = 1, num do
    local def = DefMgr:getPlayActDefByIndex(i - 1)
    if def and def.InGame == 1 and (def.SkinType and 0 == def.SkinType and def.SkinID and 0 ~= def.SkinID and skinID == def.SkinID or 0 == def.SkinID) then
      if def.ID == 26 then
        self.actHappy2Def = def
      else
        table.insert(self.ActionLibraryTable, def)
      end
    end
  end
end

function actionExpressionManager:loadActionBarData(bolShow)
  local MAX_ACTION_CUT_NUM = self:GetMaxActionCutNum()
  local data = getkv("user_action_set")
  local skinID = 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    skinID = GetMyInMapCurSkinId()
  end
  self.ActionShortCutTable = {}
  if data == nil then
    self:sortActionShortTableByWeight(bolShow)
  else
    local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
    if bolShow and getkv("user_action_transfer" .. uin) == nil then
      data[1] = 25
      setkv("user_action_transfer" .. uin, 1)
    end
    for i = 1, MAX_ACTION_CUT_NUM do
      if i <= #data then
        local actDef = DefMgr:getPlayActDef(data[i])
        if actDef and (actDef.SkinType and 0 == actDef.SkinType and actDef.SkinID and 0 ~= actDef.SkinID and skinID == actDef.SkinID or 0 == actDef.SkinID) then
          table.insert(self.ActionShortCutTable, actDef)
        end
      end
    end
    if MAX_ACTION_CUT_NUM > #self.ActionShortCutTable then
      local tempAc = {}
      for i = 1, #self.ActionLibraryTable do
        local isHas = false
        for j = 1, #self.ActionShortCutTable do
          if self.ActionShortCutTable[j].ActID == self.ActionLibraryTable[i].ActID then
            isHas = true
          end
        end
        if not isHas then
          table.insert(tempAc, self.ActionLibraryTable[i].ID)
        end
      end
      if tempAc and 0 < #tempAc then
        for i = #self.ActionShortCutTable + 1, MAX_ACTION_CUT_NUM do
          table.insert(self.ActionShortCutTable, DefMgr:getPlayActDef(tempAc[i - #self.ActionShortCutTable]))
        end
      end
    end
    if self:IsAccountLastTimeUsedSkin() then
      local index = 0
      for k, v in ipairs(self.ActionLibraryTable) do
        if 0 < v.SkinID2 then
          index = index + 1
          table.remove(self.ActionShortCutTable, index)
          table.insert(self.ActionShortCutTable, index, v)
          break
        end
      end
      for i = 1, MAX_ACTION_CUT_NUM do
        self.UserActionSetData[i] = self.ActionShortCutTable[i].ID
      end
      setkv("user_action_set", self.UserActionSetData)
    end
  end
end

function actionExpressionManager:getReportSceneID()
  local sceneID = "1003"
  return sceneID
end

function actionExpressionManager:reportCharacteractionStandData(oID, evCode)
  standReportEvent(self:getReportSceneID(), "MINI_TOOL_BAR", oID, evCode)
end

function actionExpressionManager:GetMaxPhraseNum()
  return self.maxPhraseNum
end

function actionExpressionManager:PhraseLibraryFrameUnFold_UseClientStr()
  local PhraseList = {
    15271,
    15272,
    15273,
    15274,
    15275,
    15276,
    15277,
    15278,
    15279,
    15280
  }
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    local customPhraseCnt = self:GetMaxPhraseNum() - 1
    if "table" == type(ns_data.social_phrase_list) and customPhraseCnt == #ns_data.social_phrase_list then
      return true, ns_data.social_phrase_list
    end
  end
  return false, PhraseList
end

function actionExpressionManager:isPC()
  return GetClientInfo():isPC()
end

function actionExpressionManager:getShedulerTransfer()
  return self.schedulerTransfer
end

function actionExpressionManager:OpenScheduler()
  if self.schedulerTransfer == nil then
    self.schedulerTransfer = GetInst("MiniUIScheduler"):regGloabel(function()
      if CurWorld == nil then
        self:CloseScheduler()
        SandboxLua.eventDispatcher:Emit(nil, "actorInviteTip_close", MNSandbox.SandboxContext())
      end
      if self.bolTransfered == true then
        self.recordTransferTime = self.recordTransferTime + 1
      end
      if self.isActorInviteBtnCoolingTime then
        self.nActorInviteBtnCoolingTime = self.nActorInviteBtnCoolingTime - 1
        if self.nActorInviteBtnCoolingTime <= 0 then
          self:SetIsActorInviteBtnCoolingTime(false)
        end
        SandboxLua.eventDispatcher:Emit(nil, "actionExpression_ShowInviteCoolingTime", MNSandbox.SandboxContext())
      end
      if self.isPlayingactorInviteAni then
        self.nPlayingactorInviteAni = self.nPlayingactorInviteAni - 1
        if 0 >= self.nPlayingactorInviteAni then
          self:SetIsPlayingactorInviteAni(false)
          SandboxLua.eventDispatcher:Emit(nil, "actorInviteTip_close", MNSandbox.SandboxContext())
        end
      end
      self:UpdateBeInviteTableCountDown(1)
      if self.bShowBuyAvatarUI then
        self.nShowBuyAvatarUITime = self.nShowBuyAvatarUITime + 1
        if self.nShowBuyAvatarUITime == self.nShowBuyAvatarUITotalTime then
          SandboxLua.eventDispatcher:Emit(nil, "actionExpression_SetBuyAvatarGuideVisible", MNSandbox.SandboxContext():SetData_Bool("isVisible", false))
        end
        if self.nShowBuyAvatarUITime >= self.nShowBuyAvatarUIResetTime then
          if self:CheckHaveDressNumsNotEnough() then
            self.nShowBuyAvatarUITime = 0
            SandboxLua.eventDispatcher:Emit(nil, "actionExpression_SetBuyAvatarGuideVisible", MNSandbox.SandboxContext():SetData_Bool("isVisible", true))
          else
            self.bShowBuyAvatarUI = nil
            SandboxLua.eventDispatcher:Emit(nil, "actionExpression_SetBuyAvatarGuideVisible", MNSandbox.SandboxContext():SetData_Bool("isVisible", false))
          end
        end
      end
    end, 1, nil, 0, false)
  end
end

function actionExpressionManager:CloseScheduler()
  if self.schedulerTransfer then
    GetInst("MiniUIScheduler"):unreg(self.schedulerTransfer)
    self.schedulerTransfer = nil
  end
  self.bLimitSendPhrase = false
  if self.sendPhraseschedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.sendPhraseschedulerKey)
    self.sendPhraseschedulerKey = nil
  end
end

function actionExpressionManager:CharacteractionStartScedelerTransfer()
  self:OpenScheduler()
end

function actionExpressionManager:CharacteractionPlayTransferAct(actionTable)
  self:CharacteractionStartScedelerTransfer()
  local actorbody = CurMainPlayer:getBody()
  local bolCanTransfer = false
  if self.bolTransfered == false then
    self.bolTransfered = true
    bolCanTransfer = true
  elseif self.recordTransferTime > self.transferCoolTime then
    bolCanTransfer = true
  end
  if bolCanTransfer then
    self.recordTransferTime = 0
    actorbody:setAnimSwitchIsCall(true)
    if actorbody:isAvatarModel() then
      local ID = actionTable.ID
      if ID == 25 then
        ID = 26
      end
      CurMainPlayer:playAct(ID)
    elseif self.actHappy2Def ~= nil then
      self.bolReportSpecial = true
      CurMainPlayer:playAct(self.actHappy2Def.ID)
      NewBattlePassEventOnTrigger("playact", self.actHappy2Def.ID)
    end
    ActorComponentCallModule(CurMainPlayer, "SoundComponent", "playSound", actionTable.Sound, 1, 1, 4)
  else
    local leftTime = self.transferCoolTime - self.recordTransferTime
    if 0 < leftTime then
      self.bolTransfered = true
      ShowGameTips(string.format(GetS(15306), leftTime))
    end
  end
end

function actionExpressionManager:CheckOtherSkinIdByActId(targetUin, actId)
  local hasTargetSkin = false
  local targetSkinId = 0
  local otherPlayer = CurWorld:getActorMgr():findPlayerByUin(targetUin)
  if otherPlayer ~= nil and otherPlayer.getSkinID then
    targetSkinId = otherPlayer:getSkinID()
  end
  local num = DefMgr:getPlayActDefNum()
  for i = 1, num do
    local def = DefMgr:getPlayActDefByIndex(i - 1)
    if def and def.ID == actId and (def.SkinID2 == targetSkinId or def.SkinID2 == 1) then
      hasTargetSkin = true
      break
    end
  end
  return hasTargetSkin
end

function actionExpressionManager:GetInviteCoolingTimeRate()
  return self.nActorInviteBtnCoolingTime / MAX_ACTION_INVITE_TIME
end

function actionExpressionManager:GetIsActorInviteBtnCoolingTime()
  return self.isActorInviteBtnCoolingTime, self.nActorInviteBtnCoolingTime
end

function actionExpressionManager:SetIsActorInviteBtnCoolingTime(bl)
  self.isActorInviteBtnCoolingTime = bl
  if bl then
    self.nActorInviteBtnCoolingTime = MAX_ACTION_INVITE_TIME
    self:OpenScheduler()
  end
end

function actionExpressionManager:GetActorInviteTable()
  return self.actorInviteTable
end

function actionExpressionManager:GetBeInviteTable()
  return self.beInviteTable
end

function actionExpressionManager:GetIsBeInvite()
  return self.isBeInvite
end

function actionExpressionManager:SetIsBeInvite(bl)
  self.isBeInvite = bl
end

function actionExpressionManager:GetIsRefuseCurPlayer()
  return self.isRefuseCurPlayer
end

function actionExpressionManager:SetIsRefuseCurPlayer(bl)
  self.isRefuseCurPlayer = bl
end

function actionExpressionManager:GetBriefInfos()
  return self.briefInfos
end

function actionExpressionManager:SetBriefInfos(tbl)
  self.briefInfos = tbl
end

function actionExpressionManager:checkActorInviteState(info)
  if not CurMainPlayer then
    return false
  end
  local otherPlayer = CurWorld:getActorMgr():findPlayerByUin(info.targetUin)
  local checkOtherPlayer = otherPlayer and otherPlayer:checkCanPlaySkinAct() or nil
  local checkCurPlayer = CurMainPlayer.checkCanPlaySkinAct and CurMainPlayer:checkCanPlaySkinAct() or nil
  if not checkCurPlayer or not checkOtherPlayer then
    ShowGameTips(GetS(15285), 3)
    return false
  end
  if CurMainPlayer.checkHasEnoughSpace2SkinAct and not CurMainPlayer:checkHasEnoughSpace2SkinAct(info.actId) then
    ShowGameTips(GetS(15286), 3)
    return false
  end
  local otherIsDivide = otherPlayer.checkIsDivideByBlock and otherPlayer:checkIsDivideByBlock(CurMainPlayer:getUin()) or false
  local selfIsDivide = CurMainPlayer.checkIsDivideByBlock and CurMainPlayer:checkIsDivideByBlock(info.targetUin) or false
  if selfIsDivide or otherIsDivide then
    ShowGameTips(GetS(15288), 3)
    return false
  end
  if CurMainPlayer.checkNearEnough2SkinAct and not CurMainPlayer:checkNearEnough2SkinAct(info.targetUin) then
    ShowGameTips(GetS(15287), 3)
    return false
  end
  return true
end

function actionExpressionManager:GetIsPlayingactorInviteAni()
  return self.isPlayingactorInviteAni
end

function actionExpressionManager:SetIsPlayingactorInviteAni(bl)
  self.isPlayingactorInviteAni = bl
  if bl then
    self.nPlayingactorInviteAni = MAX_ACTION_INVITE_TIME
    self:OpenScheduler()
  end
end

function actionExpressionManager:ActorInviteBtnTimeout(info)
  for index, value in ipairs(self.beInviteTable) do
    if info.targetUin == value.targetUin then
      if CurMainPlayer and CurMainPlayer.sendActorInvite then
        CurMainPlayer:sendActorInvite(3, info.targetUin, info.actId)
      end
      self:removeActorInviteInfo(info)
      break
    end
  end
end

function actionExpressionManager:UpdateBeInviteTableCountDown(delta)
  if 0 < delta and 0 < #self.beInviteTable then
    for index, value in pairs(self.beInviteTable) do
      local lefttime = value.lastTime - os.time()
      if 0 < lefttime then
        value.lastTime = lefttime + os.time()
        SandboxLua.eventDispatcher:Emit(nil, "actionExpression_RefreshBeInviteTime", MNSandbox.SandboxContext():SetData_Number("index", index))
      else
        self:ActorInviteBtnTimeout(value)
      end
    end
  end
end

function actionExpressionManager:setActorInviteInfo(ge)
  table.insert(self.beInviteTable, ge)
  SandboxLua.eventDispatcher:Emit(nil, "actionExpression_RefreshActorBeInvite", MNSandbox.SandboxContext())
end

function actionExpressionManager:removeActorInviteInfo(info)
  local needRefsh = false
  for index, value in ipairs(self.beInviteTable) do
    if info.targetUin == value.targetUin then
      table.remove(self.beInviteTable, index)
      needRefsh = true
      break
    end
  end
  if needRefsh then
    if #self.beInviteTable == 0 then
      self:SetIsPlayingactorInviteAni(false)
      SandboxLua.eventDispatcher:Emit(nil, "actionExpression_PhraseLibraryFrameShowPharse", MNSandbox.SandboxContext():SetData_Bool("bShow", false))
    else
      SandboxLua.eventDispatcher:Emit(nil, "actionExpression_UpdataActorInviteData", MNSandbox.SandboxContext())
    end
  end
end

function actionExpressionManager:getActInviteDefById(Id)
  local actInviteDef
  local num = DefMgr:getPlayActDefNum()
  for i = 1, num do
    local def = DefMgr:getPlayActDefByIndex(i - 1)
    if def and def.ID == Id then
      actInviteDef = def
      break
    end
  end
  return actInviteDef
end

function actionExpressionManager:HangleUpdateActorInviteEvent()
  local ge = GameEventQue:getCurEvent()
  local info = {
    targetUin = ge.body.actorInvite.targetuin,
    actId = ge.body.actorInvite.actId,
    inviteType = ge.body.actorInvite.inviteType,
    lastTime = MAX_ACTION_INVITE_TIME + os.time()
  }
  if info.inviteType == 0 then
    local refuseTime = getkv("ActorInviteRefuseTime" .. info.targetUin) or nil
    local timeSpace = 180
    local time = getServerTime() - timeSpace * 60
    if refuseTime and tonumber(refuseTime) > tonumber(time) then
      return
    end
    ShowGameTips(GetS(15292))
    local actInviteDef = self:getActInviteDefById(info.actId)
    if actInviteDef then
      self:SetIsPlayingactorInviteAni(true)
    end
    if isAbroadEvn() then
      SandboxLua.eventDispatcher:Emit(nil, "actorInviteTip_close", MNSandbox.SandboxContext())
      if actInviteDef then
        self.actorInviteTipParam = {
          actId = actInviteDef.ActID
        }
        self:OpenActorInviteTip()
      end
      self:setActorInviteInfo(info)
    else
      GetInst("PlayerExpressionManager"):OpenActionInviteAccept(info)
    end
  elseif info.inviteType == 1 then
    local uin = CurMainPlayer:getUin()
    local targetUin = info.targetUin
    CurMainPlayer:playSkinAct(info.actId, uin, targetUin)
  elseif info.inviteType == 2 then
    ShowGameTips(GetS(15289))
  elseif info.inviteType == 3 then
    ShowGameTips(GetS(15290))
  end
end

function actionExpressionManager:GetSkins()
  local skinModel = AccountManager:getRoleSkinModel()
  local seatInfoUsing = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  local skinDefs = GetInst("ShopDataManager"):GetSkinDefs()
  local tblSkinList = {}
  local lenSkin = 0
  local bVip = GetInst("MembersSysMgr"):IsMember()
  for i = 1, #skinDefs do
    local skinDef = skinDefs[i]
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime ~= 0 then
      if 0 < skinModel then
        if skinDef.ID ~= skinModel then
          table.insert(tblSkinList, skinDef)
          lenSkin = lenSkin + 1
        end
      else
        table.insert(tblSkinList, skinDef)
        lenSkin = lenSkin + 1
      end
    end
  end
  local seatInfos = GetInst("ShopDataManager"):GetSkinSeatInfos()
  for i = 1, #seatInfos do
    local aTypeSeatInfos = seatInfos[i]
    for j = 1, #aTypeSeatInfos do
      local aSeatInfo = aTypeSeatInfos[j]
      if aSeatInfo.isOpen and not aSeatInfo.isEmpty then
        if seatInfoUsing then
          if seatInfoUsing.seatid ~= aSeatInfo.def.seatid then
            if aSeatInfo.vip then
              if bVip then
                table.insert(tblSkinList, aSeatInfo)
              end
            else
              table.insert(tblSkinList, aSeatInfo)
            end
          end
        elseif aSeatInfo.vip then
          if bVip then
            table.insert(tblSkinList, aSeatInfo)
          end
        else
          table.insert(tblSkinList, aSeatInfo)
        end
      end
    end
  end
  return tblSkinList, lenSkin
end

function actionExpressionManager:CheckHaveDressNumsNotEnough()
  if isAbroadEvn() then
    return false
  end
  local tblSkinList, lenSkin = self:GetSkins()
  local len = #tblSkinList
  if len == 0 then
    return false
  end
  local haveDressNums = len + 1
  local leastDressNums = 3
  if haveDressNums <= leastDressNums then
    return true
  else
    return false
  end
end

function actionExpressionManager:CheckBuyAvatarGuide()
  if isAbroadEvn() then
    return false
  end
  if self:CheckHaveDressNumsNotEnough() and self.nShowBuyAvatarUITime < self.nShowBuyAvatarUITotalTime and not isEducationalVersion then
    self.bShowBuyAvatarUI = true
    self:OpenScheduler()
    return true
  else
    return false
  end
end

function actionExpressionManager:CharacteractionChangeSkin(bolChange)
  local tblSkinList, lenSkin = self:GetSkins()
  local len = #tblSkinList
  if len == 0 then
    return
  end
  if bolChange then
    local index = math.random(#tblSkinList)
    local skinDef, aSkinSeatInfo, avatrName
    
    local function callback(ret)
      if ret == 0 then
        self.transferIndex = index
        local player = MusicClubGetPlayer(AccountManager:getUin())
        if player then
          local aname = "&N&A&M&E$1" .. avatrName
          if 24 < #aname then
            aname = string.sub(aname, 1, 32)
          end
          player:tickNewChat(aname)
        end
        UpdataActionShow()
      else
        ShowGameTips(GetS(15307))
      end
    end
    
    if 0 < lenSkin and lenSkin >= index then
      skinDef = tblSkinList[index]
      avatrName = skinDef.Name
      threadpool:work(function()
        threadpool:wait(0.01)
        if ClientCurGame:isInGame() then
          local model = AccountManager:getRoleModel()
          local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinDef.ID)
          local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
          if player then
            CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
            callback(0)
          end
        end
      end)
    else
      aSkinSeatInfo = tblSkinList[index]
      avatrName = aSkinSeatInfo.def.name
      if avatrName == nil or avatrName == "" then
        avatrName = GetS(15305)
      end
      GetInst("ShopHelper"):UseSkin(3, {
        skinSeatInfo = aSkinSeatInfo,
        noTips = nil,
        callback = callback
      })
    end
    if AccountManager:avatar_seat_current() then
      self.transferIndex = index
      threadpool:work(function()
        self:OnTransferSendData()
      end)
    end
  end
end

function actionExpressionManager:OnTransferSendData()
  local tblSkinList, lenSkin = self:GetSkins()
  local len = #tblSkinList
  if len == 0 then
    return
  end
  if self.transferIndex ~= 0 then
    local index = self.transferIndex
    local skinDef, aSkinSeatInfo, avatrName
    if 0 < lenSkin and lenSkin >= index then
      skinDef = tblSkinList[index]
      avatrName = skinDef.Name
      if AccountManager:useRoleSkinModel(skinDef.ID) then
        GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
        RefreshMapArchiveListRoleView()
      end
    end
    self.transferIndex = 0
  end
end

function actionExpressionManager:PlayActionExpression(n)
  if CurMainPlayer ~= nil then
    local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
    if getkv("user_action_transfer" .. uin) == nil then
      self:sortActionShortTableByWeight(true)
    end
    if self.ActionShortCutTable[n].SkinID2 and 0 < self.ActionShortCutTable[n].SkinID2 then
      if 0 < #self.actorInviteTable then
        self:OpenActionExpression()
        local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
        if ctrl and ctrl.checkAndShowInviteList then
          ctrl:checkAndShowInviteList(n)
        end
      end
    else
      if self.ActionShortCutTable[n].ID == 25 then
        self:CharacteractionPlayTransferAct(self.ActionShortCutTable[n])
      else
        CurMainPlayer:playAct(self.ActionShortCutTable[n].ID)
      end
      if CurWorld:isGameMakerRunMode() and ClientCurGame:getRuleOptionVal(9) == 3 then
        ShowGameTips(GetS(4897), 3)
      end
    end
  end
end

function actionExpressionManager:SendPhrase(curIndex)
  if not self.bLimitSendPhrase then
    self.bLimitSendPhrase = false
    if self.sendPhraseschedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.sendPhraseschedulerKey)
      self.sendPhraseschedulerKey = nil
    end
    self.sendPhraseschedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self.bLimitSendPhrase = false
    end, 0.5, -1, nil, false)
  end
  if self.bLimitSendPhrase then
    ShowGameTipsWithoutFilter(GetS(1129))
    return
  end
  self.bLimitSendPhrase = true
  local useClientStr, phlist = GetInst("actionExpressionManager"):PhraseLibraryFrameUnFold_UseClientStr()
  if useClientStr and phlist[curIndex] and not curIndex ~= 10 then
    SpamPreventionPresenter:requestSendChat(phlist[curIndex])
  else
    local key = "&"
    local text = key .. curIndex
    SpamPreventionPresenter:requestSendChat(text)
    Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseShow", "click", {})
  end
end

return actionExpressionManager
