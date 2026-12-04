AILuaSeaSpiritAtkRemote = {}
AILuaSeaSpiritAtkRemote.iMutex = 3
AILuaSeaSpiritAtkRemote.m_pMobActor = nil
AILuaSeaSpiritAtkRemote.m_TickNum = 4
AILuaSeaSpiritAtkRemote.m_TickCount = 0
AILuaSeaSpiritAtkRemote.m_bPriority = 10
AILuaSeaSpiritAtkRemote.m_isRunning = false
AILuaSeaSpiritAtkRemote.m_Range = 16
AILuaSeaSpiritAtkRemote.m_Target = nil
AILuaSeaSpiritAtkRemote.m_AtkCD = 5
AILuaSeaSpiritAtkRemote.m_DelayTick = 0
AILuaSeaSpiritAtkRemote.m_isEnd = false
AILuaSeaSpiritAtkRemote.m_ProjectileId = 15510
AILuaSeaSpiritAtkRemote.m_Power = 0.2

function AILuaSeaSpiritAtkRemote:new(pActor, bPriority, tickNum, range, projectileId, power)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Range = range + 2
  newclass.m_DelayTick = 0
  newclass.m_isEnd = true
  newclass.m_ProjectileId = projectileId
  newclass.m_Power = power
  return newclass
end

function AILuaSeaSpiritAtkRemote:willRun()
  if not self.m_pMobActor or not self.m_pMobActor:getWorld() then
    return false
  end
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target then
    local dist = target:getPosition() - self.m_pMobActor:getPosition()
    if dist:length() <= self.m_Range * BLOCK_SIZE and dist:length() > 5 * BLOCK_SIZE then
      self.m_Target = target
      self.m_DelayTick = self.m_AtkCD
      self.m_isEnd = false
      return true
    end
  end
  return false
end

function AILuaSeaSpiritAtkRemote:start()
  if not self.m_pMobActor or not self.m_pMobActor:getWorld() then
    return
  end
  self.m_pMobActor:playAnim(SEQ_STAND)
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if livingLocomotion then
    livingLocomotion:setBehaviorOff(16)
    livingLocomotion:resetVelocity()
  end
end

function AILuaSeaSpiritAtkRemote:continueRun()
  return not self.m_isEnd
end

function AILuaSeaSpiritAtkRemote:isInterruptible()
  return false
end

function AILuaSeaSpiritAtkRemote:reset()
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if livingLocomotion then
    livingLocomotion:setBehaviorOn(16)
  end
  self.m_Target = nil
  self.m_pMobActor:playAnim(SEQ_STAND)
end

function AILuaSeaSpiritAtkRemote:update()
  self.m_Target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if not (self.m_Target and self.m_pMobActor:getWorld()) or not self.m_pMobActor then
    self.m_isEnd = true
    return
  end
  local _dist = self.m_Target:getPosition() - self.m_pMobActor:getPosition()
  if _dist:length() > self.m_Range * BLOCK_SIZE then
    self.m_isEnd = true
    return
  end
  if self.m_DelayTick == 0 then
    self.m_pMobActor:playAnim(SEQ_SANDWORM_MARACAS)
    local ActorSeaSpiritGuarding = tolua.cast(self.m_pMobActor, "ActorSeaSpiritGuarding")
    ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3224.seaspiritattack2", 2, 1)
    if ActorSeaSpiritGuarding then
      ActorSeaSpiritGuarding:doProjectileAttackLua(self.m_Target, self.m_ProjectileId, self.m_Power, 0, 1)
    end
  elseif self.m_DelayTick < 0 then
    self.m_isEnd = true
  else
    local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
    if livingLocomotion then
      self.m_pMobActor:faceActor(self.m_Target, 100, 100)
    end
  end
  self.m_DelayTick = self.m_DelayTick - 1
end

function AILuaSeaSpiritAtkRemote:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSeaSpiritAtkRemote:getMutexBits()
  return self.iMutex
end

function AILuaSeaSpiritAtkRemote:canInterruptInteract()
  return false
end

function AILuaSeaSpiritAtkRemote:canInterruptedByInteract()
  return true
end

function AILuaSeaSpiritAtkRemote:getMotionType()
  return ATK_REMOTE
end
