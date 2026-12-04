AILuaTargetAngry = {}
AILuaTargetAngry.iMutex = 0
AILuaTargetAngry.m_pMobActor = nil
AILuaTargetAngry.m_TickNum = 4
AILuaTargetAngry.m_TickCount = 0
AILuaTargetAngry.m_bPriority = 0
AILuaTargetAngry.m_isRunning = false
AILuaTargetAngry.m_BeHurtTarget = {}
AILuaTargetAngry.m_BeHurtTimer = 0
AILuaTargetAngry.m_BeHurtcount = 0
AILuaTargetAngry.m_CheckSight = 0

function AILuaTargetAngry:new(pActor, bPriority, tickNum, count)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_BeHurtTarget = {}
  newclass.m_BeHurtTimer = 0
  newclass.m_BeHurtcount = count
  newclass.m_CheckSight = 0
  return newclass
end

function AILuaTargetAngry:willRun()
  local BeHurtTarget = self.m_pMobActor:getBeHurtTarget()
  if BeHurtTarget == nil or baseIsSuitableTarget(BeHurtTarget, self.m_pMobActor) == false or self.m_BeHurtTimer == self.m_pMobActor:getBeHurtTimer() then
    return false
  end
  self.m_BeHurtTimer = self.m_pMobActor:getBeHurtTimer()
  local BeHurtTargetID = BeHurtTarget:getObjId()
  self.m_BeHurtTarget[BeHurtTargetID] = 1
  if self.m_BeHurtTarget[BeHurtTargetID] >= self.m_BeHurtcount then
    self.m_pMobActor:setAIAngry(true)
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", BeHurtTarget)
    return true
  else
    self.m_pMobActor:setAIAngry(false)
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", BeHurtTarget)
    return true
  end
end

function AILuaTargetAngry:continueRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if nil == target then
    return false
  end
  if target:isDead() or target:isInvulnerable(self.m_pMobActor) then
    return false
  end
  local targetpos = target:getLocoMotion():getPosition()
  local vec = targetpos - self.m_pMobActor:getLocoMotion():getPosition()
  local dist = vec:length()
  if dist > self.m_pMobActor:getTraceDist() then
    return false
  else
    self.m_CheckSight = self.m_CheckSight + 1
    if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
      self.m_CheckSight = 0
    elseif self.m_CheckSight > 10 then
      return false
    end
    return true
  end
end

function AILuaTargetAngry:isInterruptible()
  return true
end

function AILuaTargetAngry:start()
  self.m_CheckSight = 0
end

function AILuaTargetAngry:reset()
  ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
  self.m_BeHurtTarget = {}
  self.m_pMobActor:setAIAngry(false)
  self.m_CheckSight = 0
end

function AILuaTargetAngry:update()
  local BeHurtTarget = self.m_pMobActor:getBeHurtTarget()
  if self.m_pMobActor:getAIAngry() == true or BeHurtTarget == nil or baseIsSuitableTarget(BeHurtTarget, self.m_pMobActor) == false or self.m_BeHurtTimer == self.m_pMobActor:getBeHurtTimer() then
    return
  end
  self.m_BeHurtTimer = self.m_pMobActor:getBeHurtTimer()
  local BeHurtTargetID = BeHurtTarget:getObjId()
  if self.m_BeHurtTarget[BeHurtTargetID] then
    self.m_BeHurtTarget[BeHurtTargetID] = self.m_BeHurtTarget[BeHurtTargetID] + 1
  else
    self.m_BeHurtTarget[BeHurtTargetID] = 1
  end
  if self.m_BeHurtTarget[BeHurtTargetID] >= self.m_BeHurtcount then
    self.m_pMobActor:setAIAngry(true)
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", BeHurtTarget)
    return
  else
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", BeHurtTarget)
    self.m_pMobActor:setAIAngry(false)
    return
  end
end

function AILuaTargetAngry:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaTargetAngry:getMutexBits()
  return self.iMutex
end

function AILuaTargetAngry:canInterruptInteract()
  return false
end

function AILuaTargetAngry:canInterruptedByInteract()
  return true
end

function AILuaTargetAngry:getMotionType()
  return IDLE
end
