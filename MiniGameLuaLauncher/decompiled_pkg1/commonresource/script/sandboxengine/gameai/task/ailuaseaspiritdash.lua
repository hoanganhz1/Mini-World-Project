AILuaSeaSpiritDash = {}
AILuaSeaSpiritDash.iMutex = 2
AILuaSeaSpiritDash.m_pMobActor = nil
AILuaSeaSpiritDash.m_TickNum = 4
AILuaSeaSpiritDash.m_TickCount = 0
AILuaSeaSpiritDash.m_bPriority = 0
AILuaSeaSpiritDash.m_isRunning = false
AILuaSeaSpiritDash.m_RangeNear = 6
AILuaSeaSpiritDash.m_RangeFar = 10
AILuaSeaSpiritDash.m_Target = nil
AILuaSeaSpiritDash.m_isEnd = false
AILuaSeaSpiritDash.m_SkillCD = 15
AILuaSeaSpiritDash.m_DashTime = 1
AILuaSeaSpiritDash.m_SavePowerTime = 1.5
AILuaSeaSpiritDash.m_Age = 0
AILuaSeaSpiritDash.m_Stage = 1
AILuaSeaSpiritDash.m_ValidPos = WCoord()

function AILuaSeaSpiritDash:new(pActor, bPriority, tickNum, rangeNear, rangeFar, savePowerTime, dashTime, skillCD, damage)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_RangeNear = rangeNear + 1
  newclass.m_RangeFar = rangeFar + 1
  newclass.m_Age = 0
  newclass.m_SavePowerTime = savePowerTime
  newclass.m_DashTime = dashTime
  newclass.m_SkillCD = skillCD
  local ActorSeaSpiritGuarding = tolua.cast(self.m_pMobActor, "ActorSeaSpiritGuarding")
  if ActorSeaSpiritGuarding then
    ActorSeaSpiritGuarding:setDashDamage(damage)
  end
  newclass.m_Stage = 1
  newclass.m_ValidPos = WCoord()
  return newclass
end

function AILuaSeaSpiritDash:willRun()
  if not self.m_pMobActor or not self.m_pMobActor:getWorld() then
    return false
  end
  if self.m_pMobActor:getAge() - self.m_Age < self.m_SkillCD * 20 then
    return false
  end
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target then
    local dist = target:getPosition() - self.m_pMobActor:getPosition()
    if dist:length() > self.m_RangeNear * BLOCK_SIZE and math.random(0, 1) > 0.5 then
      self.m_Target = target
      self.m_Age = self.m_pMobActor:getAge()
      self.m_Stage = 1
      self.m_isEnd = false
      return true
    end
  end
  return false
end

function AILuaSeaSpiritDash:continueRun()
  return not self.m_isEnd
end

function AILuaSeaSpiritDash:isInterruptible()
  return false
end

function AILuaSeaSpiritDash:start()
  if not self.m_pMobActor or not self.m_pMobActor:getWorld() then
    return
  end
  self.m_pMobActor:playAnim(SEQ_VACANT1_ANNIM3)
  self.m_pMobActor:faceActor(self.m_Target, 100, 100)
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if livingLocomotion then
    livingLocomotion:setBehaviorOff(16)
    livingLocomotion:resetVelocity()
  end
end

function AILuaSeaSpiritDash:reset()
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if livingLocomotion then
    livingLocomotion:setBehaviorOn(16)
    livingLocomotion.m_SpeedMultiple = 1
  end
  self.m_Target = nil
  self.m_pMobActor:stopAnim(SEQ_VACANT1_ANNIM3)
  self.m_pMobActor:stopAnim(SEQ_VACANT1_ANNIM4)
  self.m_pMobActor:playAnim(SEQ_STAND)
end

function AILuaSeaSpiritDash:update()
  self.m_Target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if not (self.m_pMobActor and self.m_pMobActor:getWorld()) or not self.m_Target then
    self.m_isEnd = true
    return
  end
  if self.m_Target:isDead() or self.m_Target:needClear() then
    self.m_isEnd = true
  end
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  local age = self.m_pMobActor:getAge() - self.m_Age
  if self.m_Stage == 1 then
    local attr = self.m_pMobActor:getAttrib()
    if attr and (attr:getBuffEffectBankInfo(2018) or attr:getBuffEffectBankInfo(2034) or attr:getBuffEffectBankInfo(2037)) then
      self.m_isEnd = true
      return
    end
    if age > self.m_SavePowerTime * 20 then
      self.m_Stage = 2
      self.m_pMobActor:stopAnim(SEQ_VACANT1_ANNIM3)
      self.m_pMobActor:playAnim(SEQ_VACANT1_ANNIM4)
      self.m_ValidPos = self.m_Target:getPosition()
      self.m_Age = self.m_pMobActor:getAge()
      local dist = self.m_ValidPos - self.m_pMobActor:getPosition()
      local length = dist:length()
      if length > (self.m_RangeFar - 2) * BLOCK_SIZE then
        length = self.m_RangeFar * BLOCK_SIZE
      elseif length < self.m_RangeNear * BLOCK_SIZE then
        length = self.m_RangeNear * BLOCK_SIZE
      end
      self.m_ValidPos = self.m_pMobActor:getPosition() + dist * length / dist:length()
      if livingLocomotion then
        livingLocomotion.m_SpeedMultiple = 8 / self.m_DashTime
        livingLocomotion.m_MoveTarget = self.m_ValidPos
        livingLocomotion:setBehaviorOn(16)
      end
      local ActorSeaSpiritGuarding = tolua.cast(self.m_pMobActor, "ActorSeaSpiritGuarding")
      if ActorSeaSpiritGuarding then
        ActorSeaSpiritGuarding:setDash(true)
      end
    elseif livingLocomotion then
      livingLocomotion:resetVelocity()
      self.m_pMobActor:faceActor(self.m_Target, 100, 100)
    end
  elseif self.m_Stage == 2 and age > self.m_DashTime * 20 then
    self.m_isEnd = true
    self.m_Age = self.m_pMobActor:getAge()
    if livingLocomotion then
      livingLocomotion.m_SpeedMultiple = 1
    end
    local ActorSeaSpiritGuarding = tolua.cast(self.m_pMobActor, "ActorSeaSpiritGuarding")
    if ActorSeaSpiritGuarding then
      ActorSeaSpiritGuarding:setDash(false)
    end
  end
end

function AILuaSeaSpiritDash:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSeaSpiritDash:getMutexBits()
  return self.iMutex
end

function AILuaSeaSpiritDash:canInterruptInteract()
  return false
end

function AILuaSeaSpiritDash:canInterruptedByInteract()
  return true
end

function AILuaSeaSpiritDash:getMotionType()
  return ATK_MELEE
end
