AILuaAtkStatus = {}
AILuaAtkStatus.iMutex = 3
AILuaAtkStatus.m_pMobActor = nil
AILuaAtkStatus.m_TickNum = 4
AILuaAtkStatus.m_TickCount = 0
AILuaAtkStatus.m_bPriority = 0
AILuaAtkStatus.m_isRunning = false
AILuaAtkStatus.m_DelayTick = 5

function AILuaAtkStatus:new(pActor, bPriority, tickNum)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.AtkTick = 0
  return newclass
end

function AILuaAtkStatus:willRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if self.m_pMobActor:getAIAngry() == false or nil == target or target:isDead() or target:needClear() then
    return false
  end
  if not AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    return false
  end
  return true
end

function AILuaAtkStatus:continueRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if self.m_pMobActor:getAIAngry() == false or nil == target or target:isDead() or target:needClear() then
    return false
  end
  if not AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    return false
  end
  local targetpos = target:getLocoMotion():getPosition()
  return self.m_pMobActor:isInHomeDist(targetpos.x, targetpos.y, targetpos.z)
end

function AILuaAtkStatus:isInterruptible()
  return true
end

function AILuaAtkStatus:start()
  self.m_DelayTick = 5
end

function AILuaAtkStatus:reset()
end

function AILuaAtkStatus:update()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target == nil then
    return
  end
  self.m_pMobActor:setLookAt(target, 30, self.m_pMobActor:getVerticalFaceSpeed())
  if self.m_DelayTick <= 0 then
    self.m_DelayTick = 5
    if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
      self.m_pMobActor:playAnim(SEQ_MOBHOWL)
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3120.deal", 1, 1)
    end
  end
  self.m_DelayTick = self.m_DelayTick - 1
end

function AILuaAtkStatus:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAtkStatus:getMutexBits()
  return self.iMutex
end

function AILuaAtkStatus:canInterruptInteract()
  return false
end

function AILuaAtkStatus:canInterruptedByInteract()
  return true
end

function AILuaAtkStatus:getMotionType()
  return IDLE
end
