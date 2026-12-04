AILuaLittleHippocampusAttack = {}
AILuaLittleHippocampusAttack.iMutex = 8
AILuaLittleHippocampusAttack.m_pMobActor = nil
AILuaLittleHippocampusAttack.m_TickNum = 4
AILuaLittleHippocampusAttack.m_TickCount = 0
AILuaLittleHippocampusAttack.m_bPriority = 0
AILuaLittleHippocampusAttack.m_isRunning = false
AILuaLittleHippocampusAttack.m_Speed = 1
AILuaLittleHippocampusAttack.m_BackDist = 0
AILuaLittleHippocampusAttack.m_Attacking = false
AILuaLittleHippocampusAttack.m_action = 16
AILuaLittleHippocampusAttack.m_followObj = nil
AILuaLittleHippocampusAttack.m_lastPos = WCoord()

function AILuaLittleHippocampusAttack:new(pActor, bPriority, tickNum)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.AtkTick = 0
  newclass.m_Attacking = false
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaLittleHippocampusAttack:setAction(action, isOpen)
  if isOpen then
    if not self.livingLocomotion:isBehaviorOn(action) then
      self.livingLocomotion:setBehaviorOn(action)
    end
  else
    self.livingLocomotion:setBehaviorOff(action)
  end
end

function AILuaLittleHippocampusAttack:attack(idx)
  self.m_pMobActor:doProjectileAttack(target, self.m_ProjectileId, self.m_Power, self.m_BuffId, self.m_Count)
end

function AILuaLittleHippocampusAttack:stopMove()
  self.livingLocomotion:resetVelocity()
  self:setAction(self.m_action, false)
end

function AILuaLittleHippocampusAttack:willRun()
  local beHurtTarget = self.m_pMobActor:getBeHurtTarget()
  local followId = self.m_pMobActor:getMasterObjId()
  if not beHurtTarget or followId <= 0 then
    return false
  end
  if AIFunctionMgr:getActorByObjId(self.m_pMobActor, followId) then
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", beHurtTarget)
    return true
  else
    self.m_pMobActor:setMasterObjId(0)
    return false
  end
end

function AILuaLittleHippocampusAttack:start()
end

function AILuaLittleHippocampusAttack:continueRun()
  local monster = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_pMobActor:getMasterObjId())
  local target = self.m_pMobActor:getBeHurtTarget()
  local dist = 0
  if target then
    dist = target:getPosition() - self.m_pMobActor:getPosition()
  end
  if not (target and monster and not target:isDead() and not target:needClear() and target:isInWater() and not (self.m_pMobActor:getMasterObjId() <= 0) and AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId())) or dist:length() > 10 * BLOCK_SIZE or tolua.cast(self.m_pMobActor, "ActorHippocampus"):checkIsBind() then
    return false
  end
  return true
end

function AILuaLittleHippocampusAttack:isInterruptible()
  return true
end

function AILuaLittleHippocampusAttack:reset()
  self.m_pMobActor:stopAnim(SEQ_SHARK_BITE_1)
  self.m_pMobActor:playAnim(SEQ_WALK)
  self.m_pMobActor:setBeHurtTarget(nil)
end

function AILuaLittleHippocampusAttack:moveTo(target)
  if target then
    local pos = target:getPosition()
    local needMove = true
    if self.m_lastPos.x ~= 0 and self.m_lastPos.y ~= 0 and self.m_lastPos.z ~= 0 then
      needMove = self.m_lastPos:distanceTo(pos) > 300
    end
    if needMove then
      local offset = math.random(-400, 400)
      self.m_lastPos:setElement(pos.x + offset, pos.y, pos.z + offset)
      self.livingLocomotion:tryMovoTo(self.m_lastPos.x, self.m_lastPos.y, self.m_lastPos.z)
    else
      self:stopMove()
    end
  end
end

function AILuaLittleHippocampusAttack:update()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target and AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    self:stopMove()
    self.m_pMobActor:faceActor(target, 20, 20)
    self.m_pMobActor:playAnim(SEQ_SHARK_BITE_1)
    threadpool:delay(0.5, function()
      if not tolua.isnull(self.m_pMobActor) then
        tolua.cast(self.m_pMobActor, "ActorHippocampus"):attackActorEx(target, 2)
        self.m_pMobActor:playAnim(SEQ_WALK, 1)
      end
    end)
  else
    self:moveTo(target)
  end
end

function AILuaLittleHippocampusAttack:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaLittleHippocampusAttack:getMutexBits()
  return self.iMutex
end

function AILuaLittleHippocampusAttack:canInterruptInteract()
  return false
end

function AILuaLittleHippocampusAttack:canInterruptedByInteract()
  return true
end

function AILuaLittleHippocampusAttack:getMotionType()
  return ATK_MELEE
end
