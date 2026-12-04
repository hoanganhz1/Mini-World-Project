local ForceGuideStepControl = Class("ForceGuideStepControl")
ForceGuideStepControl.StepHandleList = {}
ForceGuideStepControl.StepNum = 0
ForceGuideStepControl.SubStepNum = 0
ForceGuideStepControl.OpenForceGuide = true
ForceGuideStepControl.NeedForceGuide = false
ForceGuideStepControl.GuideUIMgr = nil
ForceGuideStepControl.m_IsGuiding = false
ForceGuideStepControl.m_ShortCutIndex = -1
ForceGuideStepControl.EventCallback = nil
ForceGuideStepControl.m_IsShowSightMode = true
local instance
ForceGuideStepControl.arg1 = nil
ForceGuideStepControl.m_Time = 0
ForceGuideStepControl.m_ReportStep = 0
ForceGuideStepControl.m_ReportSubStep = 0

function ForceGuideStepControl:GetInst()
  if instance == nil then
    instance = ClassList.ForceGuideStepControl.instance()
    instance:Init()
  end
  return instance
end

function ForceGuideStepControl:Init()
  self.StepNum = 1
  self.SubStepNum = 0
  self.m_Time = 0
  self.m_ReportStep = 0
  self.m_ReportSubStep = 0
  self.StepHandleList[1] = self.HandleWakeUpStep
  self.StepHandleList[2] = self.HandleRobotStep
  if GetClientInfo():isMobile() then
    self.StepHandleList[3] = self.HandleEatFoodStepMobile
    self.StepHandleList[4] = self.HandleMoveStepMobile
  else
    self.StepHandleList[3] = self.HandleEatFoodStepPC
    self.StepHandleList[4] = self.HandleMoveStepPC
  end
  self.StepHandleList[5] = self.HandleTaskStep
  local value = getkv("isOpenForceGuide") or 1
  self.OpenForceGuide = value == 1
end

function ForceGuideStepControl:DialogCallback()
  self:NextStep()
end

function ForceGuideStepControl:EnterGuide()
  self.StepNum = 1
  self.SubStepNum = 0
  self.m_IsGuiding = true
  self.m_ShortCutIndex = -1
  self.m_ReportStep = 1
  self.m_ReportSubStep = 1
  self.GuideUIMgr = GetInst("ForceGuideUIMgr")
  self.GuideUIMgr:OnGuideBegin()
  self.GuideUIMgr:GuideHideAllUI()
  if AdventureGuideMgr then
    AdventureGuideMgr:setIsEnterInGuide(true)
  end
  self:NextStep()
end

function ForceGuideStepControl:ExitGuide()
  if WorldMgr:getGameMode() == g_WorldType.OWTYPE_CREATE and GetInst("ForceGuideCreateStepControl") then
    GetInst("ForceGuideCreateStepControl"):ExitGuide()
    return
  end
  self.m_IsGuiding = false
  self.NeedForceGuide = false
  self.GuideUIMgr:GuideShowAllUI()
  self.GuideUIMgr:OnGuideEnd()
  if AdventureGuideMgr then
    AdventureGuideMgr:setStep(GUIDEOVER)
  end
  self.m_IsShowSightMode = true
  self.m_ShortCutIndex = -1
  if self.EventCallback then
    UnsubscribeGameEvent(nil, GameEventType.ShortcoutSelected, self.EventCallback)
    UnsubscribeGameEvent(nil, GameEventType.GuideStageover, self.EventCallback)
    UnsubscribeGameEvent(nil, GameEventType.EatFood, self.EventCallback)
    self.EventCallback = nil
  end
  if CurMainPlayer then
    CurMainPlayer:updateTaskSysProcess(TASKSYS_START_GAME)
    local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
    x = math.floor(x / 100)
    z = math.floor(z / 100)
    local biometype = CurWorld:getBiomeType(x, z)
    if biometype <= BIOME_INVALID then
      CurMainPlayer:updateTaskSysProcess(TASKSYS_ARRIVE_BIOME, biometype)
    end
  end
  setkv("isOpenForceGuide", 0)
  self:ReportQuitEvent()
end

function ForceGuideStepControl:NextStepCallback()
  GetInst("ForceGuideStepControl"):NextStep()
end

function ForceGuideStepControl:NextStep()
  self.StepHandleList[self.StepNum](self)
  if self.StepHandleList[self.StepNum] == nil then
    self:ExitGuide()
    return
  end
  if self.SubStepNum == 0 then
    self:NextStep()
  end
end

function ForceGuideStepControl:ForceGuideStep_OnEvent()
  local ge = GameEventQue:getCurEvent()
  if self.arg1 == "GE_SHORTCUT_SELECTED" and ge and self.m_ShortCutIndex == ge.body.shortcut.selectgrid + 1 then
    self:NextStep()
  elseif self.arg1 == "GE_EAT_FOOD" and ge and ge.body.eatFood.itemid ~= 0 then
    self:NextStep()
  elseif self.arg1 == "GIE_GUIDE_STAGEOVER" then
    self:NextStep()
  end
end

function ForceGuideStepControl:HandleWakeUpStep()
  self.SubStepNum = self.SubStepNum + 1
  if self.SubStepNum == 1 then
    self.m_IsShowSightMode = false
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(WAKEUP)
    end
    self.GuideUIMgr:ShowEyeOpen(true, "Wink2", 0.16666666666666666, ForceGuideStepControlNextStep)
    if CurMainPlayer then
      local loc = CurMainPlayer:getLocoMotion()
      local locpos = loc:getPosition()
      CurMainPlayer:setCameraRotate(0, locpos.x, locpos.y, locpos.z + 100)
    end
    threadpool:work(function()
      threadpool:wait(5)
      self.GuideUIMgr:SetEyePlaying(true, "Wink2")
    end)
    print("\231\156\168\231\156\1881(\233\187\145\229\177\1435s,\232\167\134\232\167\146\230\173\163\229\140\151,\231\156\168\231\156\1881.6s,1/3)")
  elseif self.SubStepNum == 2 then
    threadpool:work(function()
      threadpool:wait(1)
      if CurMainPlayer then
        local loc = CurMainPlayer:getLocoMotion()
        CurMainPlayer:lerpRotationTo(loc.m_RotateYaw + 30, 2)
      end
      AdventureGuideMgr:robotEnterInPlayerBlink()
      self.GuideUIMgr:ShowEyeOpen(true, "Wink2", 0.125, ForceGuideStepControlNextStep)
      self.GuideUIMgr:SetEyePlaying(true, "Wink2")
    end)
    print("\231\156\168\231\156\1882(\233\187\145\229\177\1431s,\231\156\168\231\156\1882s,1/3,\229\143\179\231\156\13930\229\186\166)")
  elseif self.SubStepNum == 3 then
    if CurMainPlayer then
      CurMainPlayer:lerpRotationTo(-180, 0.5)
    end
    threadpool:work(function()
      threadpool:wait(1)
      AdventureGuideMgr:robotMoveInPlayerBlink()
      AdventureGuideMgr:robotAnxious()
      GetInst("BotConversationsMgr"):TriggerForce(1000000)
      self.GuideUIMgr:ShowEyeOpen(true, "Wink2", 1.25, ForceGuideStepControlNextStep)
      self.GuideUIMgr:SetEyePlaying(true, "Wink2")
    end)
    print("\231\156\168\231\156\1883(\233\187\145\229\177\1431s,\232\167\134\232\167\146\229\155\158\230\173\163,\230\156\186\229\153\168\228\186\186\231\167\187\229\138\168,\229\188\185\229\175\185\232\175\157,\231\156\168\231\156\1880.2s,1/3,\228\191\157\230\140\129\231\157\128\230\128\165\229\138\168\228\189\156)")
  elseif self.SubStepNum == 4 then
    threadpool:work(function()
      threadpool:wait(0.2)
      self.GuideUIMgr:ShowEyeOpen(false, "Wink2")
      self.GuideUIMgr:ShowEyeOpen(true, "Wink", 1, ForceGuideStepControlNextStep)
      self.GuideUIMgr:SetEyePlaying(true, "Wink")
    end)
    print("\231\156\168\231\156\1884(\233\187\145\229\177\1430.2s,\231\156\168\231\156\1880.3s,1/2)")
  elseif self.SubStepNum == 5 then
    threadpool:work(function()
      threadpool:wait(0.3)
      self.GuideUIMgr:ShowEyeOpen(false, "Wink")
      self.GuideUIMgr:ShowEyeOpen(true, "Wink2", 1.25, ForceGuideStepControlNextStep)
      self.GuideUIMgr:SetEyePlaying(true, "Wink2")
    end)
    print("\231\156\168\231\156\1885(\233\187\145\229\177\1430.3s,\231\156\168\231\156\1880.2s,1/3)")
  elseif self.SubStepNum == 6 then
    self.GuideUIMgr:ShowEyeOpen(false, "Wink2")
    self.GuideUIMgr:ShowEyeOpen(true, "EyeOpen", 1.5151515151515151, ForceGuideStepControlNextStep)
    self.GuideUIMgr:SetEyePlaying(true, "EyeOpen")
    print("\231\157\129\231\156\188(0.5s)")
  elseif self.SubStepNum == 7 then
    self.GuideUIMgr:ShowEyeOpen(false, "EyeOpen")
    self.StepNum = self.StepNum + 1
    self.SubStepNum = 0
    self.m_IsShowSightMode = true
  end
end

function ForceGuideStepControl:HandleRobotStep()
  self.SubStepNum = self.SubStepNum + 1
  if self.SubStepNum == 1 then
    if AdventureGuideMgr then
    end
    print("\230\156\186\229\153\168\228\186\186\231\167\187\229\138\168\229\136\176\232\167\134\233\135\142\229\134\133")
    self:NextStep()
  elseif self.SubStepNum == 2 then
    GetInst("BotConversationsMgr"):TriggerForce(1000001, function()
      self:NextStepCallback()
    end, false)
    self:ReportCheckpointEvent(2, 1)
    print("\230\156\186\229\153\168\228\186\186\229\175\185\232\175\1571")
  elseif self.SubStepNum == 3 then
    self.StepNum = self.StepNum + 1
    self.SubStepNum = 0
  end
end

function ForceGuideStepControl:HandleEatFoodStepPC()
  self.SubStepNum = self.SubStepNum + 1
  if self.SubStepNum == 1 then
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNHEAL)
    end
    AdventureGuideMgr:robotPointHp()
    GetInst("BotConversationsMgr"):TriggerForce(1000011, function()
      self:NextStepCallback()
    end)
    self.GuideUIMgr:ShowHPSelect(true)
    self:ReportCheckpointEvent(3, 1)
  elseif self.SubStepNum == 2 then
    GetInst("BotConversationsMgr"):TriggerForce(1000014, function()
      self:NextStepCallback()
    end)
    self:ReportCheckpointEvent(3, 2)
  elseif self.SubStepNum == 3 then
    GetInst("BotConversationsMgr"):TriggerForce(1000031)
    self.GuideUIMgr:ShowHPSelect(false)
    self.m_ShortCutIndex = self:GetFoodIndex()
    self.GuideUIMgr:ShowItemSelect_PC(true, self.m_ShortCutIndex)
    AdventureGuideMgr:robotPointShortcut()
    self.EventCallback = SubscribeGameEvent(nil, GameEventType.ShortcoutSelected, function(context)
      NewEventBridgeOldEvent(GameEventType.ShortcoutSelected, context)
      self.arg1 = GameEventType.ShortcoutSelected
      self:ForceGuideStep_OnEvent()
    end)
    self:ReportCheckpointEvent(4, 1)
  elseif self.SubStepNum == 4 then
    UnsubscribeGameEvent(nil, GameEventType.ShortcoutSelected, self.EventCallback)
    self.EventCallback = SubscribeGameEvent(nil, GameEventType.EatFood, function(context)
      NewEventBridgeOldEvent(GameEventType.EatFood, context)
      self.arg1 = GameEventType.EatFood
      self:ForceGuideStep_OnEvent()
    end)
    AdventureGuideMgr:robotPlayAnimEmo(SEQ_BOT_IDLE, -1, 1)
    GetInst("BotConversationsMgr"):TriggerForce(1000051)
    self:ReportCheckpointEvent(4, 2)
    self.GuideUIMgr:ShowItemSelect_PC(false)
    self.GuideUIMgr:ShowUseBtn_PC(true)
  elseif self.SubStepNum == 5 then
    self.GuideUIMgr:ShowUseBtn_PC(false)
    self:ReportCheckpointEvent(4, 3)
    UnsubscribeGameEvent(nil, GameEventType.EatFood, self.EventCallback)
    self.StepNum = self.StepNum + 1
    self.SubStepNum = 0
  end
end

function ForceGuideStepControl:HandleEatFoodStepMobile()
  self.SubStepNum = self.SubStepNum + 1
  if self.SubStepNum == 1 then
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNHEAL)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000011, function()
      self:NextStepCallback()
    end)
    AdventureGuideMgr:robotPointHp()
    self.GuideUIMgr:ShowHPSelect(true)
    self:ReportCheckpointEvent(3, 1)
  elseif self.SubStepNum == 2 then
    GetInst("BotConversationsMgr"):TriggerForce(1000014, function()
      self:NextStepCallback()
    end)
    self:ReportCheckpointEvent(3, 2)
  elseif self.SubStepNum == 3 then
    GetInst("BotConversationsMgr"):TriggerForce(1000021)
    self.GuideUIMgr:ShowHPSelect(false)
    self.m_ShortCutIndex = self:GetFoodIndex()
    self.GuideUIMgr:ShowItemSelect_Mobile(true, self.m_ShortCutIndex)
    AdventureGuideMgr:robotPointShortcut()
    self.EventCallback = SubscribeGameEvent(nil, GameEventType.ShortcoutSelected, function(context)
      NewEventBridgeOldEvent(GameEventType.ShortcoutSelected, context)
      self.arg1 = GameEventType.ShortcoutSelected
      self:ForceGuideStep_OnEvent()
    end)
    self:ReportCheckpointEvent(4, 1)
  elseif self.SubStepNum == 4 then
    UnsubscribeGameEvent(nil, GameEventType.ShortcoutSelected, self.EventCallback)
    self.EventCallback = SubscribeGameEvent(nil, GameEventType.EatFood, function(context)
      NewEventBridgeOldEvent(GameEventType.EatFood, context)
      self.arg1 = GameEventType.EatFood
      self:ForceGuideStep_OnEvent()
    end)
    AdventureGuideMgr:robotPlayAnimEmo(SEQ_BOT_IDLE, -1, 1)
    GetInst("BotConversationsMgr"):TriggerForce(1000041)
    self.GuideUIMgr:ShowItemSelect_Mobile(false)
    self.GuideUIMgr:ShowUseBtn_Mobile(true)
    self:ReportCheckpointEvent(4, 2)
  elseif self.SubStepNum == 5 then
    self.GuideUIMgr:ShowUseBtn_Mobile(false)
    UnsubscribeGameEvent(nil, GameEventType.EatFood, self.EventCallback)
    self:ReportCheckpointEvent(4, 3)
    self.StepNum = self.StepNum + 1
    self.SubStepNum = 0
  end
end

function ForceGuideStepControl:HandleMoveStepPC()
  self.SubStepNum = self.SubStepNum + 1
  if self.SubStepNum == 1 then
    GetInst("BotConversationsMgr"):TriggerForce(1000071, function()
      self:NextStepCallback()
    end, false)
    self.EventCallback = SubscribeGameEvent(nil, GameEventType.GuideStageover, function(context)
      NewEventBridgeOldEvent(GameEventType.GuideStageover, context)
      self.arg1 = GameEventType.GuideStageover
      self:ForceGuideStep_OnEvent()
    end)
  elseif self.SubStepNum == 2 then
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNMOVEFORWARD)
    end
    self.GuideUIMgr:ShowDirBtn_PC(true, 0)
    GetInst("BotConversationsMgr"):TriggerForce(1000072)
  elseif self.SubStepNum == 3 then
    self:ReportCheckpointEvent(5, 1)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNMOVEBACK)
    end
    self.GuideUIMgr:ShowDirBtn_PC(true, 1)
    GetInst("BotConversationsMgr"):TriggerForce(1000073)
  elseif self.SubStepNum == 4 then
    self:ReportCheckpointEvent(5, 2)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNMOVELEFT)
    end
    self.GuideUIMgr:ShowDirBtn_PC(true, 2)
    GetInst("BotConversationsMgr"):TriggerForce(1000074)
  elseif self.SubStepNum == 5 then
    self:ReportCheckpointEvent(5, 3)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNMOVERIGHT)
    end
    self.GuideUIMgr:ShowDirBtn_PC(true, 3)
    GetInst("BotConversationsMgr"):TriggerForce(1000075)
  elseif self.SubStepNum == 6 then
    self:ReportCheckpointEvent(5, 4)
    self.GuideUIMgr:ShowDirBtn_PC(false)
    GetInst("BotConversationsMgr"):TriggerForce(1000091, function()
      self:NextStepCallback()
    end)
  elseif self.SubStepNum == 7 then
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNJUMP)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000092)
    self.GuideUIMgr:ShowJumpBtn_PC(true)
  elseif self.SubStepNum == 8 then
    self:ReportCheckpointEvent(5, 5)
    self.GuideUIMgr:ShowJumpBtn_PC(false)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNSNEAK)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000093)
    self.GuideUIMgr:ShowSneakBtn_PC(true)
  elseif self.SubStepNum == 9 then
    self:ReportCheckpointEvent(5, 6)
    self.GuideUIMgr:ShowSneakBtn_PC(false)
    GetInst("BotConversationsMgr"):TriggerForce(1000111, self.NextStepCallback, false)
  elseif self.SubStepNum == 10 then
    self.GuideUIMgr:ShowTurnTo(true, 0)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNLEFT)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000114)
  elseif self.SubStepNum == 11 then
    self:ReportCheckpointEvent(6, 1)
    self.GuideUIMgr:ShowTurnTo(true, 2)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNRIGHT)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000115)
  elseif self.SubStepNum == 12 then
    self:ReportCheckpointEvent(6, 2)
    self.GuideUIMgr:ShowTurnTo(true, 1)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNUP)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000116)
  elseif self.SubStepNum == 13 then
    self:ReportCheckpointEvent(6, 3)
    self.GuideUIMgr:ShowTurnTo(true, 3)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNDOWN)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000117)
  elseif self.SubStepNum == 14 then
    self:ReportCheckpointEvent(6, 4)
    self.GuideUIMgr:ShowTurnTo(true, 2)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNROUND)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000118)
  elseif self.SubStepNum == 15 then
    self:ReportCheckpointEvent(6, 5)
    self.GuideUIMgr:ShowTurnTo(false, 2)
    UnsubscribeGameEvent(nil, GameEventType.GuideStageover, self.EventCallback)
    self.StepNum = self.StepNum + 1
    self.SubStepNum = 0
  end
end

function ForceGuideStepControl:HandleMoveStepMobile()
  self.SubStepNum = self.SubStepNum + 1
  if self.SubStepNum == 1 then
    GetInst("BotConversationsMgr"):TriggerForce(1000061, function()
      self:NextStepCallback()
    end, false)
    self.EventCallback = SubscribeGameEvent(nil, GameEventType.GuideStageover, function(context)
      NewEventBridgeOldEvent(GameEventType.GuideStageover, context)
      self.arg1 = GameEventType.GuideStageover
      self:ForceGuideStep_OnEvent()
    end)
  elseif self.SubStepNum == 2 then
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNMOVEFORWARD)
    end
    self.GuideUIMgr:ShowDirBtn_Mobile(true)
    GetInst("BotConversationsMgr"):TriggerForce(1000062)
  elseif self.SubStepNum == 3 then
    self:ReportCheckpointEvent(5, 1)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNMOVEBACK)
    end
    self.GuideUIMgr:ShowDirBtn_Mobile(true)
    GetInst("BotConversationsMgr"):TriggerForce(1000063)
  elseif self.SubStepNum == 4 then
    self:ReportCheckpointEvent(5, 2)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNMOVELEFT)
    end
    self.GuideUIMgr:ShowDirBtn_Mobile(true)
    GetInst("BotConversationsMgr"):TriggerForce(1000064)
  elseif self.SubStepNum == 5 then
    self:ReportCheckpointEvent(5, 3)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNMOVERIGHT)
    end
    self.GuideUIMgr:ShowDirBtn_Mobile(true)
    GetInst("BotConversationsMgr"):TriggerForce(1000065)
  elseif self.SubStepNum == 6 then
    self:ReportCheckpointEvent(5, 4)
    self.GuideUIMgr:ShowDirBtn_Mobile(false)
    GetInst("BotConversationsMgr"):TriggerForce(1000081, function()
      self:NextStepCallback()
    end)
  elseif self.SubStepNum == 7 then
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNJUMP)
    end
    self.GuideUIMgr:ShowJumpBtn_Mobile(true)
    GetInst("BotConversationsMgr"):TriggerForce(1000082)
  elseif self.SubStepNum == 8 then
    self:ReportCheckpointEvent(5, 5)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNSNEAK)
    end
    self.GuideUIMgr:ShowJumpBtn_Mobile(false)
    self.GuideUIMgr:ShowSneakBtn_Mobile(true)
    GetInst("BotConversationsMgr"):TriggerForce(1000083)
  elseif self.SubStepNum == 9 then
    self:ReportCheckpointEvent(5, 6)
    self.GuideUIMgr:ShowSneakBtn_Mobile(false)
    GetInst("BotConversationsMgr"):TriggerForce(1000101, self.NextStepCallback, false)
  elseif self.SubStepNum == 10 then
    self.GuideUIMgr:ShowTurnTo(true, 0)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNLEFT)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000104)
  elseif self.SubStepNum == 11 then
    self:ReportCheckpointEvent(6, 1)
    self.GuideUIMgr:ShowTurnTo(true, 2)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNRIGHT)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000105)
  elseif self.SubStepNum == 12 then
    self:ReportCheckpointEvent(6, 2)
    self.GuideUIMgr:ShowTurnTo(true, 1)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNUP)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000106)
  elseif self.SubStepNum == 13 then
    self:ReportCheckpointEvent(6, 3)
    self.GuideUIMgr:ShowTurnTo(true, 3)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNDOWN)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000107)
  elseif self.SubStepNum == 14 then
    self:ReportCheckpointEvent(6, 4)
    self.GuideUIMgr:ShowTurnTo(true, 2)
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(LEARNTURNROUND)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000108)
  elseif self.SubStepNum == 15 then
    self:ReportCheckpointEvent(6, 5)
    self.GuideUIMgr:ShowTurnTo(false, 2)
    UnsubscribeGameEvent(nil, GameEventType.GuideStageover, self.EventCallback)
    self.StepNum = self.StepNum + 1
    self.SubStepNum = 0
  end
end

function ForceGuideStepControl:HandleTaskStep()
  self.SubStepNum = self.SubStepNum + 1
  if self.SubStepNum == 1 then
    if AdventureGuideMgr then
      AdventureGuideMgr:setStep(ULTIMATE)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000121, function()
      self:NextStepCallback()
    end, false)
    AdventureGuideMgr:robotRotateByYaw(180)
    AdventureGuideMgr:robotPlayAnimEmo(SEQ_BOT_IDLE, -1, 1)
  elseif self.SubStepNum == 2 then
    if CurMainPlayer then
      local loc = CurMainPlayer:getLocoMotion()
      AdventureGuideMgr:robotRotateToYaw(loc.m_RotateYaw + 180)
    end
    GetInst("BotConversationsMgr"):TriggerForce(1000131, function()
      self:NextStepCallback()
    end)
    AdventureGuideMgr:robotPlayAnimEmo(SEQ_BOT_IDLE, -1, 1)
  elseif self.SubStepNum == 3 then
    self.GuideUIMgr:ShowTaskSelect(true)
    GetInst("BotConversationsMgr"):TriggerForce(1000141, function()
      self:NextStepCallback()
    end)
    AdventureGuideMgr:robotPointTask()
  elseif self.SubStepNum == 4 then
    GetInst("BotConversationsMgr"):TriggerForce(1000144, function()
      self:NextStepCallback()
    end)
  elseif self.SubStepNum == 5 then
    self.GuideUIMgr:ShowTaskSelect(false)
    self:ReportCheckpointEvent(7, 1)
    self.StepNum = self.StepNum + 1
    self.SubStepNum = 0
  end
end

function ForceGuideStepControl:GetFoodIndex()
  for i = 1, 8 do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local Def = DefMgr:getFoodDef(itemId)
    if Def then
      return i
    end
  end
  return 0
end

function ForceGuideStepControl:SetNeedForceGuide(value)
  self.NeedForceGuide = value
end

function ForceGuideStepControl:GetNeedForceGuide()
  return self.NeedForceGuide
end

function ForceGuideStepControl:SetOpenForceGuide(value, save)
  self.OpenForceGuide = value
  if save then
    setkv("isOpenForceGuide", value == true and 1 or 0)
  end
end

function ForceGuideStepControl:GetOpenForceGuide()
  return self.OpenForceGuide
end

function ForceGuideStepControl:IsGuiding()
  return self.m_IsGuiding
end

function ForceGuideStepControl:GetShortCutIndex()
  return self.m_ShortCutIndex
end

function GetNeedForceGuide()
  return GetInst("ForceGuideStepControl"):GetNeedForceGuide()
end

function ForceGuideStepControlNextStep()
  return GetInst("ForceGuideStepControl"):NextStep()
end

function ForceGuideStepControl:ReportCheckpointEvent(step, substep)
  local time = 0
  local nowtime = os.time()
  if step == 0 then
    time = 0
  else
    time = nowtime - self.m_Time
  end
  self.m_ReportStep = step
  self.m_ReportSubStep = substep
  self.m_Time = nowtime
  standReportEvent("420", "MINI_NEW_GUIDE_MODE", "Checkpoint", "active", {
    cid = G_GetFromMapid(),
    standby1 = step,
    standby2 = substep,
    standby3 = time,
    game_session_id = get_game_session_id() or "nil"
  })
end

function ForceGuideStepControl:ReportQuitEvent()
  local time = 0
  local nowtime = os.time()
  if self.m_Time == 0 then
    time = 0
  else
    time = nowtime - self.m_Time
  end
  self.m_Time = nowtime
  standReportEvent("420", "MINI_NEW_GUIDE_MODE", "Quit_guide", "active", {
    cid = G_GetFromMapid(),
    standby1 = self.m_ReportStep,
    standby2 = self.m_ReportSubStep,
    standby3 = time,
    game_session_id = get_game_session_id() or "nil"
  })
end
