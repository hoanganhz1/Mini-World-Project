AILuaSeaSpiritAtkMelee = {}
AILuaSeaSpiritAtkMelee.iMutex = 1
AILuaSeaSpiritAtkMelee.m_pMobActor = nil
AILuaSeaSpiritAtkMelee.m_TickNum = 4
AILuaSeaSpiritAtkMelee.m_TickCount = 0
AILuaSeaSpiritAtkMelee.m_bPriority = 2
AILuaSeaSpiritAtkMelee.m_isRunning = false
AILuaSeaSpiritAtkMelee.m_Range = 3
AILuaSeaSpiritAtkMelee.m_Target = nil
AILuaSeaSpiritAtkMelee.m_AtkCD = 5
AILuaSeaSpiritAtkMelee.m_DelayTick = 0
AILuaSeaSpiritAtkMelee.m_ValidPos = WCoord()
AILuaSeaSpiritAtkMelee.m_Dist = 3
AILuaSeaSpiritAtkMelee.m_isEnd = false
AILuaSeaSpiritAtkMelee.m_Speed = 1.2

function AILuaSeaSpiritAtkMelee:new(pActor, bPriority, tickNum, range, dist, speed)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Range = range
  newclass.m_ValidPos = WCoord()
  newclass.m_Dist = dist
  newclass.m_DelayTick = 0
  newclass.m_isEnd = true
  newclass.m_Speed = speed
  return newclass
end

function AILuaSeaSpiritAtkMelee:willRun()
  if not self.m_pMobActor or not self.m_pMobActor:getWorld() then
    return false
  end
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target then
    self.m_Target = target
    local dist = self.m_Target:getPosition() - self.m_pMobActor:getPosition()
    if dist:length() <= self.m_Dist * BLOCK_SIZE then
      self.m_DelayTick = self.m_AtkCD
      self.m_isEnd = false
      return true
    end
  end
  return false
end

function AILuaSeaSpiritAtkMelee:start()
end

function AILuaSeaSpiritAtkMelee:continueRun()
  return not self.m_isEnd
end

function AILuaSeaSpiritAtkMelee:isInterruptible()
  return true
end

function AILuaSeaSpiritAtkMelee:reset()
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if livingLocomotion then
    livingLocomotion:setBehaviorOn(16)
    livingLocomotion.m_SpeedMultiple = 1
  end
  self.m_Target = nil
  self.m_pMobActor:playAnim(SEQ_STAND)
end

function AILuaSeaSpiritAtkMelee:update()
  self.m_Target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if not (self.m_pMobActor and self.m_pMobActor:getWorld()) or not self.m_Target then
    self.m_isEnd = true
    return
  end
  if self.m_Target:isDead() or self.m_Target:needClear() then
    self.m_isEnd = true
    return
  end
  local _dist = self.m_Target:getPosition() - self.m_pMobActor:getPosition()
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if _dist:length() < self.m_Range * BLOCK_SIZE then
    if livingLocomotion then
      self.m_pMobActor:faceActor(self.m_Target, 20, 20)
    end
    if self.m_DelayTick <= 0 and AIFunctionMgr:canSeeInAICache(self.m_pMobActor, self.m_Target:getObjId()) then
      self.m_pMobActor:attackActor(self.m_Target, SEQ_ATTACK)
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3224.seaspiritattack1", 1, 0.5)
      self.m_isEnd = true
    else
    end
  end
  if _dist:length() > self.m_Range * BLOCK_SIZE then
    if livingLocomotion then
      livingLocomotion.m_SpeedMultiple = self.m_Speed
      livingLocomotion:setBehaviorOn(16)
    end
  else
    livingLocomotion:setBehaviorOff(16)
    livingLocomotion:resetVelocity()
  end
  if self.m_DelayTick < 0 then
    self.m_isEnd = true
  end
  self.m_DelayTick = self.m_DelayTick - 1
end

function AILuaSeaSpiritAtkMelee:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSeaSpiritAtkMelee:getMutexBits()
  return self.iMutex
end

function AILuaSeaSpiritAtkMelee:canInterruptInteract()
  return false
end

function AILuaSeaSpiritAtkMelee:canInterruptedByInteract()
  return true
end

function AILuaSeaSpiritAtkMelee:getMotionType()
  return ATK_MELEE
end
