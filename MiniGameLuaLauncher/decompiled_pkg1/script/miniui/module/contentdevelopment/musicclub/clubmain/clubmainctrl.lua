local clubMainCtrl = Class("clubMainCtrl", ClassList.UIBaseCtrl)

function clubMainCtrl:Create(param)
  return ClassList.clubMainCtrl.new(param)
end

function clubMainCtrl:Init(param)
  self.super:Init(param)
  self.currentAction = 0
  self.isStar = false
  self.SwicthBack = false
  self.ComboxPlayEcf = false
  self.keyKeysDown = 0
  self.keyKeysUp = 0
  self.ctrlDown = false
  self.actionQueue = {}
  self.actionStar = false
  self.playertype = false
  self.PlayRandMusic = false
end

function clubMainCtrl:SetStart()
  if DealMusicClubIns and DealMusicClubIns:isInClubArea() then
    self.isStar = true
    self.playertype = false
    GetInst("clubMainManager"):ResetLeavefraction()
    self:InitTration()
    if self.currentAction > 0 then
      self:Stopaction(self.currentAction)
    end
  end
  self.model:GetIncomingParam().leaveFraction = 0
  self.isCrazy = false
  self.isPlayCrazy = false
  self.buttonType = {
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal
  }
  self:ResetALLFraction()
  self:StopAllNoteTration()
end

function clubMainCtrl:ResetALLFraction()
  self:PerfectReset()
  self:ResetCombox()
  self:ResetFraction()
  self:ResetCrazyFraction()
end

function clubMainCtrl:SertStopType()
  self.isStar = false
end

function clubMainCtrl:SetPlayertype(type)
  self.playertype = type
end

function clubMainCtrl:PlayAction(pointIndex, noteIndex, id)
  if self.isStar and not self.SwicthBack then
    self.currentPoint = pointIndex
    if not self.isCrazy and self.playertype then
      self:PlayTration(id)
    end
  end
end

function clubMainCtrl:ShowTime(time)
  if self.isStar then
    self.view:SetTimeCount(time)
    local text = GetS(111548, tostring(time))
    local show = false
    if 3 < time then
      show = true
    end
    print("time", time)
    print("time", text)
    self:ShowReadyMsg(text, show)
  end
end

function clubMainCtrl:ShowReadyMsg(text, isVisible)
  if self.view then
    local msgLbl = self.view.root:getChild("ReadyMsgLbl")
    msgLbl:setText(text)
    msgLbl:setVisible(isVisible)
  end
end

function clubMainCtrl:SetStop()
  local fraction = self.model:GetFraction()
  local uin = AccountManager:getUin()
  local nickName = AccountManager:getNickName()
  if not IsIgnoreReplace(nickName, {CheckMiniAccountNick = true}) then
    nickName = ReplaceFilterString(nickName)
  end
  if MusicClubSyncIns then
    if not self.isStar then
      if 0 < fraction then
        MusicClubSyncIns:ClientSendFraction(uin, fraction, nickName)
      end
    else
      MusicClubSyncIns:ClientSendFraction(uin, fraction, nickName)
    end
  end
  if self.isStar then
    if MusicClubSyncIns then
      self.actionQueue = {}
      self.actionStar = false
      MusicClubSyncIns:StopMusicClubAllAnim()
    end
    self.isStar = false
    if self.ComboxPlayEcf then
      self.ComboxPlayEcf = false
      self:StopPlayEffect(self.model:GetCombo30Effect())
    end
  end
  self.model:GetIncomingParam().leaveFraction = -1
end

function clubMainCtrl:ShowFraction(fractions, dataset)
  if not self.playertype then
    return
  end
  local locfraction = safe_string2table(fractions)
  if locfraction and 0 < #locfraction then
    GetInst("MiniUIManager"):OpenUI("ScoreRankMain", "miniui/miniworld/ScoreRank", "ScoreRankMainAutoGen", {playScoreList = locfraction})
    self:PlaySound(self.model:GetShowFractionSound())
    local locdataset = safe_string2table(dataset)
    self:DistributePrizes(locfraction, locdataset)
    if AccountManager:getUin() == locfraction[1].uin then
      self:PlayEffect(self.model:GetTop1Effect())
    end
  end
end

function clubMainCtrl:DistributePrizes(fractions, dataset)
  if self.model:GetIncomingParam().leaveFraction > -1 then
    return
  end
  local setDate = dataset
  local gain = {}
  local sendChar = false
  for i, v in ipairs(fractions) do
    for k, d in ipairs(setDate) do
      if d.awardWay == 0 then
        local rank = i - 1
        if rank == d.ranking and v.uin == AccountManager:getUin() then
          self:UpdateGainTable(gain, d.awardId)
          sendChar = true
        end
      elseif d.awardWay == 1 and v.fraction >= d.score and v.uin == AccountManager:getUin() then
        self:UpdateGainTable(gain, d.awardId)
        sendChar = true
      end
    end
  end
  local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
  if mode == 1 then
    MusicCluHostGivePrizes(fractions)
  end
  if sendChar then
    for _, v in ipairs(gain) do
      local name = self:GetItemDesc(v.id)
      local song = GetInst("MiniClubPlayerManager"):GetCurSongDetail()
      local musicname = ""
      if song then
        musicname = song.song_name
      end
      local chartstr = GetS(111540, musicname, name, v.num)
      ChatContentFrameEvent(nil, 1, "", chartstr)
    end
    ShowGameTipsWithoutFilter(GetS(111547), 3)
  end
  threadpool:work(function()
    threadpool:wait(0.2)
    removeMusicClubHandWeapon()
  end)
end

function clubMainCtrl:MusicClubSyncPrizes(id, num)
  if MusicClubSyncIns then
    local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
    if 1 == mode then
      ClientBackpack:addItem(id, num)
    end
  end
end

function clubMainCtrl:SetShow(type)
  self.view.root:setVisible(type)
end

function clubMainCtrl:UpdateGainTable(t, id)
  if not self:CheckGainExit(t, id) then
    local var = {}
    var.id = id
    var.num = 1
    table.insert(t, var)
  else
    self:GainTableAddNum(t, id)
  end
end

function clubMainCtrl:CheckGainExit(t, id)
  if t and 0 < #t then
    for _, v in ipairs(t) do
      if v.id == id then
        return true
      end
    end
  end
  return false
end

function clubMainCtrl:GainTableAddNum(t, id)
  if t and 0 < #t then
    for k, v in ipairs(t) do
      if v.id == id then
        local var = v
        var.num = var.num + 1
        t[k] = var
        return
      end
    end
  end
end

function clubMainCtrl:GetItemDesc(itemid)
  local itemdesc = BlockDefCsv:get(itemid, false)
  itemdesc = itemdesc or ItemDefCsv:get(itemid)
  if itemdesc then
    return itemdesc.Name
  end
  return ""
end

function clubMainCtrl:Start()
  self.super:Start()
  self.view:InitViewSet()
  self:RegisterTransitionEvent()
  self:RegisterKeyEvent()
  self.view.b1tiptext:setText("z")
  self.view.b2tiptext:setText("x")
  self.view.b3tiptext:setText("c")
  self.view.b4tiptext:setText("v")
  if GetClientInfo():isPC() then
    self.view.b1tip:setVisible(true)
    self.view.b2tip:setVisible(true)
    self.view.b3tip:setVisible(true)
    self.view.b4tip:setVisible(true)
  end
  self.ctrlDown = false
  self:Report("DanceButton", "view")
  self:PlayMusic()
  self:StopAllNoteTration()
  self.isCrazy = false
  self.isPlayCrazy = false
  self.buttonType = {
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal
  }
  self:ResetALLFraction()
  self:StopAllNoteTration()
  self.isCrazy = false
end

function clubMainCtrl:Refresh()
  self.super:Refresh()
  self.buttonType = {
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal
  }
  self.isCrazy = false
  self.isPlayCrazy = false
  self:RegisterTransitionEvent()
  self.currentActQueque = {}
  self.currentAllPoint = 0
  self.currentPoint = 0
  self.mainTimer = 0
  self.pointTimer = 0
  self.currentRemainder = 0
  self.currentPlayLenth = 0
end

function clubMainCtrl:Reset()
  self.super:Reset()
  self:StopMusic()
  self:removeKeyEventListener()
  self.actionQueue = {}
  self.actionStar = false
end

function clubMainCtrl:UpadteInAreaFraction()
  self:ResetFraction()
  self:AddFraction(self.model:GetIncomingParam().leaveFraction)
  if self.model:GetIncomingParam().leaveFraction >= 0 then
    self.isStar = true
  else
    ShowGameWaitMsg()
  end
end

function clubMainCtrl:FGUIHandleEvent(eventName)
end

function clubMainCtrl:RegisterTransitionEvent()
  GetInst("MiniUIComponents"):setCallback(self.view.t0, "Transition.setHook", function()
    if self.N0ClickTypeChange then
      self:N0ClickTypeChange(self.model.ClubClikedType.good)
    end
  end, "Good")
  GetInst("MiniUIComponents"):setCallback(self.view.t0, "Transition.setHook", function()
    if self.N0ClickTypeChange and self.model.ClubClikedType.perfect == self.buttonType[1] then
      self:N0ClickTypeChange(self.model.ClubClikedType.great)
    end
  end, "Great")
  GetInst("MiniUIComponents"):setCallback(self.view.t0, "Transition.setHook", function()
    if self.N0ClickTypeChange and self.model.ClubClikedType.good == self.buttonType[1] then
      self:N0ClickTypeChange(self.model.ClubClikedType.perfect)
    end
  end, "Perfect")
  GetInst("MiniUIComponents"):setCallback(self.view.t0, "Transition.setHook", function()
    if self.N0ClickTypeChange and self.model.ClubClikedType.great == self.buttonType[1] then
      self:N0ClickTypeChange(self.model.ClubClikedType.miss)
    end
  end, "Miss")
  GetInst("MiniUIComponents"):setCallback(self.view.t1, "Transition.setHook", function()
    if self.N1ClickTypeChange then
      self:N1ClickTypeChange(self.model.ClubClikedType.good)
    end
  end, "Good")
  GetInst("MiniUIComponents"):setCallback(self.view.t1, "Transition.setHook", function()
    if self.N1ClickTypeChange and self.model.ClubClikedType.perfect == self.buttonType[2] then
      self:N1ClickTypeChange(self.model.ClubClikedType.great)
    end
  end, "Great")
  GetInst("MiniUIComponents"):setCallback(self.view.t1, "Transition.setHook", function()
    if self.N1ClickTypeChange and self.model.ClubClikedType.good == self.buttonType[2] then
      self:N1ClickTypeChange(self.model.ClubClikedType.perfect)
    end
  end, "Perfect")
  GetInst("MiniUIComponents"):setCallback(self.view.t1, "Transition.setHook", function()
    if self.N1ClickTypeChange and self.model.ClubClikedType.great == self.buttonType[2] then
      self:N1ClickTypeChange(self.model.ClubClikedType.miss)
    end
  end, "Miss")
  GetInst("MiniUIComponents"):setCallback(self.view.t2, "Transition.setHook", function()
    if self.N2ClickTypeChange then
      self:N2ClickTypeChange(self.model.ClubClikedType.good)
    end
  end, "Good")
  GetInst("MiniUIComponents"):setCallback(self.view.t2, "Transition.setHook", function()
    if self.N2ClickTypeChange and self.model.ClubClikedType.perfect == self.buttonType[3] then
      self:N2ClickTypeChange(self.model.ClubClikedType.great)
    end
  end, "Great")
  GetInst("MiniUIComponents"):setCallback(self.view.t2, "Transition.setHook", function()
    if self.N2ClickTypeChange and self.model.ClubClikedType.good == self.buttonType[3] then
      self:N2ClickTypeChange(self.model.ClubClikedType.perfect)
    end
  end, "Perfect")
  GetInst("MiniUIComponents"):setCallback(self.view.t2, "Transition.setHook", function()
    print("N2ClickTypeChange miss type1,", self.buttonType[3])
    if self.N2ClickTypeChange then
      print("N2ClickTypeChange miss type", self.buttonType[3])
      if self.model.ClubClikedType.great == self.buttonType[3] then
        print("N2ClickTypeChange", miss)
        self:N2ClickTypeChange(self.model.ClubClikedType.miss)
      end
    end
  end, "Miss")
  GetInst("MiniUIComponents"):setCallback(self.view.t3, "Transition.setHook", function()
    if self.N3ClickTypeChange then
      self:N3ClickTypeChange(self.model.ClubClikedType.good)
    end
  end, "Good")
  GetInst("MiniUIComponents"):setCallback(self.view.t3, "Transition.setHook", function()
    if self.N3ClickTypeChange and self.model.ClubClikedType.perfect == self.buttonType[4] then
      self:N3ClickTypeChange(self.model.ClubClikedType.great)
    end
  end, "Great")
  GetInst("MiniUIComponents"):setCallback(self.view.t3, "Transition.setHook", function()
    if self.N3ClickTypeChange and self.model.ClubClikedType.good == self.buttonType[4] then
      self:N3ClickTypeChange(self.model.ClubClikedType.perfect)
    end
  end, "Perfect")
  GetInst("MiniUIComponents"):setCallback(self.view.t3, "Transition.setHook", function()
    if self.N3ClickTypeChange and self.model.ClubClikedType.great == self.buttonType[4] then
      self:N3ClickTypeChange(self.model.ClubClikedType.miss)
    end
  end, "Miss")
end

function clubMainCtrl:RegisterKeyEvent()
  if GetClientInfo():isPC() then
    local root = self.view.root:getRoot()
    if not root then
      return
    end
    self.keyKeysDown = GetInst("MiniUIEventDispatcher"):addEventListener(root, UIEventType_KeyDown, function(obj, context)
      if self.view then
        self:KeyDown(obj, context)
      end
    end)
    self.keyKeysUp = GetInst("MiniUIEventDispatcher"):addEventListener(root, UIEventType_KeyUp, function(obj, context)
      if self.view then
        self:KeyUp(obj, context)
      end
    end)
  end
end

function clubMainCtrl:removeKeyEventListener()
  if GetClientInfo():isPC() then
    local root = self.view.root:getRoot()
    if not root then
      return
    end
    if self.keyKeysDown > 0 then
      GetInst("MiniUIEventDispatcher"):removeEventListener(root, self.keyKeysDown)
      self.keyKeysDown = 0
    end
    if 0 < self.keyKeysUp then
      GetInst("MiniUIEventDispatcher"):removeEventListener(root, self.keyKeysUp)
    end
  end
end

function clubMainCtrl:N0ClickTypeChange(type)
  self.buttonType[1] = type
end

function clubMainCtrl:N1ClickTypeChange(type)
  self.buttonType[2] = type
end

function clubMainCtrl:N2ClickTypeChange(type)
  self.buttonType[3] = type
end

function clubMainCtrl:N3ClickTypeChange(type)
  self.buttonType[4] = type
end

function clubMainCtrl:KeyUp(obj, context)
  self:DealKey(false, obj, context)
end

function clubMainCtrl:KeyDown(obj, context)
  self:DealKey(true, obj, context)
end

function clubMainCtrl:DealKey(isDown, obj, context)
  if not GetClientInfo():isPC() then
    return
  end
  if context:getType() ~= UIEventType_KeyDown and context:getType() ~= UIEventType_KeyUp then
    return
  end
  local keyCode = context:getDataValue()
  if InputKeyCode.SDLK_ESCAPE == keyCode then
  elseif InputKeyCode.SDLK_RCTRL == keyCode or InputKeyCode.SDLK_LCTRL == keyCode then
    if isDown then
      self.ctrlDown = true
    else
      self.ctrlDown = false
    end
  elseif InputKeyCode.SDLK_z == keyCode then
    print("DealKey keyCode0")
    context:preventDefault()
    print("DealKey keyCode1")
    if self.ctrlDown then
      return
    end
    print("DealKey keyCode2")
    self.view:KeyTouch(self.view.widgets.n21N0N0, isDown)
    if isDown then
      self:N21N0N0Click(self.view.widgets.n21N0N0, nil)
    end
  elseif InputKeyCode.SDLK_x == keyCode then
    context:preventDefault()
    if self.ctrlDown then
      return
    end
    self.view:KeyTouch(self.view.widgets.n21N1N0, isDown)
    if isDown then
      self:N21N1N0Click(self.view.widgets.n21N1N0, nil)
    end
  elseif InputKeyCode.SDLK_c == keyCode then
    context:preventDefault()
    if self.ctrlDown then
      return
    end
    self.view:KeyTouch(self.view.widgets.n21N2N0, isDown)
    if isDown then
      self:N21N2N0Click(self.view.widgets.n21N2N0, nil)
    end
  elseif InputKeyCode.SDLK_v == keyCode then
    context:preventDefault()
    if self.ctrlDown then
      return
    end
    self.view:KeyTouch(self.view.widgets.n21N3N0, isDown)
    if isDown then
      self:N21N3N0Click(self.view.widgets.n21N3N0, nil)
    end
  elseif InputKeyCode.SDLK_h == keyCode then
    context:preventDefault()
    print("clubMainCtrl:DealKeyH")
  end
end

function clubMainCtrl:N21N0N0Click(obj, context)
  self:Click(1, obj, self.model:GetActions(1))
end

function clubMainCtrl:N21N1N0Click(obj, context)
  self:Click(2, obj, self.model:GetActions(2))
end

function clubMainCtrl:N21N2N0Click(obj, context)
  self:Click(3, obj, self.model:GetActions(3))
end

function clubMainCtrl:N21N3N0Click(obj, context)
  self:Click(4, obj, self.model:GetActions(4))
end

function clubMainCtrl:N20Click(obj, context)
  self:Report("SwitchButton", "click")
  if self.SwicthBack then
    getglobal("PlayShortcut"):Hide()
    getglobal("PlayMainFrameBackpack"):Hide()
    getglobal("PlayerExpBarStar"):Hide()
    getglobal("PlayerExpBar"):Hide()
    getglobal("PhraseLibraryFrameUnFold"):Hide()
    self.view.widgets.n21N0:setVisible(true)
    self.view.widgets.n21N1:setVisible(true)
    self.view.widgets.n21N2:setVisible(true)
    self.view.widgets.n21N3:setVisible(true)
    removeMusicClubHandWeapon()
  else
    getglobal("PlayShortcut"):Show()
    getglobal("PlayMainFrameBackpack"):Show()
    getglobal("PlayerExpBarStar"):Show()
    getglobal("PlayerExpBar"):Show()
    self.view.widgets.n21N0:setVisible(false)
    self.view.widgets.n21N1:setVisible(false)
    self.view.widgets.n21N2:setVisible(false)
    self.view.widgets.n21N3:setVisible(false)
    self:StopAllNoteTration()
    if self.currentAction > 0 then
      self:Stopaction(self.currentAction)
    end
    recoverMusicClubHandWeapon()
  end
  self.SwicthBack = not self.SwicthBack
end

function clubMainCtrl:Click(index, obj, action)
  if self.SwicthBack then
    return
  end
  if self.isStar and self.playertype then
    local isNeedStopTration = false
    local type = self.buttonType[index]
    local needSend = false
    if self.isCrazy then
      if not self.isPlayCrazy then
        self:Playaction(self.model:GetActions(5))
        self.isPlayCrazy = true
      end
      self:Crazy()
    else
      local transitions = {
        self.view.t0,
        self.view.t1,
        self.view.t2,
        self.view.t3
      }
      if self.model:GetGMMode() == "good" then
        if transitions[index]:isPlaying() then
          self:Good(obj, index, action)
        end
      elseif self.model:GetGMMode() == "great" then
        if transitions[index]:isPlaying() then
          self:Great(obj, index, action)
        end
      elseif self.model:GetGMMode() == "perfect" then
        if transitions[index]:isPlaying() then
          self:Perfect(obj, index, action)
        end
      elseif self.model:GetGMMode() == "normal" then
        if type == self.model.ClubClikedType.good then
          self:Good(obj, index, action)
          needSend = true
        elseif type == self.model.ClubClikedType.great then
          self:Great(obj, index, action)
          needSend = true
        elseif type == self.model.ClubClikedType.perfect then
          self:Perfect(obj, index, action)
          needSend = true
        elseif type == self.model.ClubClikedType.miss then
          self:Miss(obj, index)
        end
      end
    end
  else
    self:Playaction(action)
  end
end

function clubMainCtrl:StopTration(index)
  if index == 1 then
    self:N0ClickTypeChange(self.model.ClubClikedType.nomal)
    self.view.t0:stop(true, false)
  elseif index == 2 then
    self:N1ClickTypeChange(self.model.ClubClikedType.nomal)
    self.view.t1:stop(true, false)
  elseif index == 3 then
    self:N2ClickTypeChange(self.model.ClubClikedType.nomal)
    self.view.t2:stop(true, false)
  elseif index == 4 then
    self:N3ClickTypeChange(self.model.ClubClikedType.nomal)
    self.view.t3:stop(true, false)
  end
end

function clubMainCtrl:Playaction(id)
  if self.isPlayCrazy and self.isCrazy then
    return
  end
  if self.isStar and self.playertype then
    if not self.actionStar then
      if #self.actionQueue > 0 then
        self.actionQueue[1] = id
      else
        table.insert(self.actionQueue, id)
      end
      self.actionStar = true
      
      local function workfun()
        while #self.actionQueue > 0 do
          self.currentAction = self.actionQueue[1]
          table.remove(self.actionQueue, 1)
          CurMainPlayer:MusicClubPlayAnim(self.currentAction)
          threadpool:wait(2)
          if #self.actionQueue == 0 then
            self.actionStar = false
            return
          end
        end
        self.actionStar = false
      end
      
      local type, errinfo = threadpool:work(workfun)
    elseif #self.actionQueue > 0 then
      self.actionQueue[1] = id
    else
      table.insert(self.actionQueue, id)
    end
  else
    if self.currentAction == id then
      local body = CurMainPlayer:getBody()
      if body and body:hasAnimPlaying(id) then
        return
      end
    end
    CurMainPlayer:MusicClubPlayAnim(id)
    self.currentAction = id
  end
end

function clubMainCtrl:Stopaction(id)
  if MusicClubSyncIns then
    self.actionQueue = {}
    self.actionStar = false
    self.isPlayCrazy = false
    MusicClubSyncIns:SysStopPlayerAnim(AccountManager:getUin(), id)
  end
end

function clubMainCtrl:PlayEffect(effectName, scale)
  ActorComponentCallModule(CurMainPlayer, "EffectComponent", "playBodyEffectByName", effectName)
  if not scale then
    ActorComponentCallModule(CurMainPlayer, "EffectComponent", "setBodyEffectScale", effectName, 2)
  else
    ActorComponentCallModule(CurMainPlayer, "EffectComponent", "setBodyEffectScale", effectName, scale)
  end
end

function clubMainCtrl:StopPlayEffect(effectName)
  ActorComponentCallModule(CurMainPlayer, "EffectComponent", "stopBodyEffectByName", effectName)
end

function clubMainCtrl:PlaySound(soundPath)
  if DealMusicClubIns and DealMusicClubIns.PlaySound then
    DealMusicClubIns:PlaySound(soundPath)
  else
    GetMusicManager():PlayTriggerSound2D(soundPath)
  end
end

function clubMainCtrl:Good(obj, index, action)
  self:StopTration(index)
  self:Playaction(action)
  GetInst("MiniUIComponents"):run(obj:getTransition("Good"), "Transition.play", nil, 1, 0)
  self:AddFraction(111)
  self:ComboxAdd()
  self:PerfectReset()
  self:PlaySound(self.model:GetClikedSound())
end

function clubMainCtrl:Great(obj, index, action)
  self:StopTration(index)
  self:Playaction(action)
  GetInst("MiniUIComponents"):run(obj:getTransition("Great"), "Transition.play", nil, 1, 0)
  self:AddFraction(222)
  self:ComboxAdd()
  self:PerfectReset()
  self:PlaySound(self.model:GetClikedSound())
end

function clubMainCtrl:Perfect(obj, index, action)
  self:StopTration(index)
  self:Playaction(action)
  GetInst("MiniUIComponents"):run(obj:getTransition("Perfect"), "Transition.play", nil, 1, 0)
  self:AddFraction(333)
  self:PerfectAdd()
  self:ComboxAdd()
  self:PlaySound(self.model:GetClikedSound())
end

function clubMainCtrl:Miss(obj, index)
  self:StopTration(index)
  GetInst("MiniUIComponents"):run(obj:getTransition("Miss"), "Transition.play", nil, 1, 0)
  self:ResetCombox()
  self:PerfectReset()
  self:PlaySound(self.model:GetMisssSound())
end

function clubMainCtrl:PerfectAdd()
  self.model:PerfectAdd()
  local PerfectCount = self.model:GetPerfect()
  print("Dance Perfect current count", PerfectCount)
  if PerfectCount % self.model:GetCrazyPerfect() == 0 and not self.isCrazy then
    self:CrazyModel()
  end
end

function clubMainCtrl:CrazyModel()
  self:StopAllNoteTration()
  self:ResetCrazyFraction()
  self.isCrazy = true
  self:Stopaction(self.currentAction)
  if not self.isPlayCrazy then
    self:Playaction(self.model:GetActions(5))
    self.isPlayCrazy = true
  end
  self:PlayEffect(self.model:GetCrazyClikedEffect(), 1)
  
  local function toNoCrazy()
    self.isCrazy = false
    self.isPlayCrazy = false
    self.view:SwictichButtonCrazy(false)
    self:StopPlayEffect(self.model:GetCrazyClikedEffect())
  end
  
  threadpool:delay(5, toNoCrazy)
  self.view:SwictichButtonCrazy(true)
  self:Report("CrazyTime", "view")
end

function clubMainCtrl:StopAllNoteTration()
  local transitions = {
    self.view.t0,
    self.view.t1,
    self.view.t2,
    self.view.t3
  }
  for i = 1, #transitions do
    if transitions[i]:isPlaying() then
      transitions[i]:stop(true, false)
    end
  end
  self.buttonType = {
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal,
    self.model.ClubClikedType.nomal
  }
end

function clubMainCtrl:ResetCrazyFraction()
  self.model:ResetCrazyFraction()
  self.view.widgets.crazy:setText(tostring(0))
end

function clubMainCtrl:CrazyFractionAdd()
  print("clubMainCtrl:CrazyFractionAdd", debug.traceback())
  if self.view.comboxTration:isPlaying() then
    self.view.comboxTration:stop(true, false)
  end
  self.model:CrazyFractionAdd()
  self.view.widgets.crazy:setText(tostring(self.model:GetCrazyFraction()))
  if self.view.crazyTration then
    GetInst("MiniUIComponents"):run(self.view.crazyTration, "Transition.play", nil, 1, 0)
  end
end

function clubMainCtrl:PerfectReset()
  self.model:ResetPerfect()
end

function clubMainCtrl:Crazy()
  self:AddFraction(10)
  self:CrazyFractionAdd()
  self:PlaySound(self.model:GetCrazyclikedSound())
end

function clubMainCtrl:ComboxAdd()
  self.model:ComboxAdd()
  local comboxCount = self.model:GetCombox()
  print("Dance Combox current count", comboxCount)
  if 1 < comboxCount and not self.isCrazy then
    GetInst("MiniUIComponents"):run(self.view.comboxTration, "Transition.play", nil, 1, 0)
    self.view.widgets.combo:setText(tostring(comboxCount))
  end
  if comboxCount % self.model:GetComboCountAddFraction() == 0 then
    self:AddFraction(500)
  end
  if comboxCount % self.model:GetCrazyCombo() == 0 then
    self.ComboxPlayEcf = true
    self:PlayEffect(self.model:GetCombo30Effect())
  elseif self.ComboxPlayEcf and comboxCount < 30 then
    self.ComboxPlayEcf = false
    self:StopPlayEffect(self.model:GetCombo30Effect())
  end
  if comboxCount % self.model:GetCrazyCombo() == 0 and not self.isCrazy then
    self:CrazyModel()
  end
end

function clubMainCtrl:ResetCombox()
  local comboxCount = self.model:GetCombox()
  if 30 <= comboxCount then
    self:StopPlayEffect(self.model:GetCombo30Effect())
  end
  self.model:ResetCombox()
end

function clubMainCtrl:AddFraction(num)
  self.model:AddFraction(num)
  self.view.widgets.fraction:setText(tostring(self.model:GetFraction()))
end

function clubMainCtrl:ResetFraction()
  self.model:ResetFraction()
  self.view.widgets.fraction:setText(tostring(0))
end

function clubMainCtrl:InitTration()
  local transitions = {
    self.view.t0,
    self.view.t1,
    self.view.t2,
    self.view.t3
  }
  for i = 1, #transitions do
    transitions[i]:setTimeScale(self.model.noteLenth / 3)
    transitions[i]:stop(true, false)
  end
end

function clubMainCtrl:PlayTration(var)
  local transitions = {
    self.view.t0,
    self.view.t1,
    self.view.t2,
    self.view.t3
  }
  local t = transitions[var]
  local playcall
  if 1 == var then
    function playcall()
      self:T0Call()
    end
  elseif 2 == var then
    function playcall()
      self:T1Call()
    end
  elseif 3 == var then
    function playcall()
      self:T2Call()
    end
  elseif 4 == var then
    function playcall()
      self:T3Call()
    end
  end
  if playcall and t and not t:isPlaying() then
    GetInst("MiniUIComponents"):run(t, "Transition.play", playcall, 1, 0)
  end
end

function clubMainCtrl:T0Call()
  if self.buttonType[1] == self.model.ClubClikedType.miss then
    self:DealTrationCall(1)
  end
end

function clubMainCtrl:T1Call()
  if self.buttonType[2] == self.model.ClubClikedType.miss then
    self:DealTrationCall(2)
  end
end

function clubMainCtrl:T2Call()
  if self.buttonType[3] == self.model.ClubClikedType.miss then
    self:DealTrationCall(3)
  end
end

function clubMainCtrl:T3Call()
  if self.buttonType[4] == self.model.ClubClikedType.miss then
    self:DealTrationCall(4)
  end
end

function clubMainCtrl:PlayMusic()
  self.PlayRandMusic = true
  threadpool:work(function()
    local index = 1
    while self.PlayRandMusic do
      print("PlayMusic")
      GetMusicManager():PlayMusic(self.model:GetRandMusic(index))
      threadpool:wait(16)
      index = index + 1
      if index == #self.model.randMusic + 1 then
        index = 1
      end
    end
  end)
end

function clubMainCtrl:StopMusic()
  self.PlayRandMusic = false
  GetMusicManager():StopMusic()
end

function clubMainCtrl:DealTrationCall(index)
  if self.buttonType[index] ~= self.model.ClubClikedType.miss then
    return
  end
  self.buttonType[index] = self.model.ClubClikedType.nomal
  local buttons = {
    self.view.widgets.n21N0N0,
    self.view.widgets.n21N1N0,
    self.view.widgets.n21N2N0,
    self.view.widgets.n21N3N0
  }
  if self.model:GetGMMode() == "good" then
    self:Good(buttons[index], index, self.model:GetActions(index))
  elseif self.model:GetGMMode() == "great" then
    self:Great(buttons[index], index, self.model:GetActions(index))
  elseif self.model:GetGMMode() == "perfect" then
    self:Perfect(buttons[index], index, self.model:GetActions(index))
  else
    self:Miss(buttons[index], index)
  end
end

function clubMainCtrl:Report(button, type)
  local extra = {
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("411", "MINICLUB_DANCE", button, type, extra)
end

function clubMainCtrl:SetGMMode(mode)
  print("clubMainCtrl:SetGMMode", mode)
  self.model:SetGMMode(mode)
end
