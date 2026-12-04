AILuaCrabAttack = {}
AILuaCrabAttack.iMutex = 1
AILuaCrabAttack.m_pMobActor = nil
AILuaCrabAttack.m_TickNum = 4
AILuaCrabAttack.m_TickCount = 0
AILuaCrabAttack.m_bPriority = 0
AILuaCrabAttack.m_isRunning = false
AILuaCrabAttack.m_DelayTick = 2
AILuaCrabAttack.m_Speed = false
AILuaCrabAttack.m_ResetTick = 600
AILuaCrabAttack.m_Attacking = false
AILuaCrabAttack.m_RandomAttack = 30
AILuaCrabAttack.m_nextTick = 40

function AILuaCrabAttack:new(pActor, bPriority, tickNum, speed, resetTick, hpRecover)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Speed = speed
  newclass.m_ResetTick = resetTick
  newclass.m_AtkTick = 0
  newclass.m_Attacking = false
  newclass.m_hpRecover = hpRecover
  newclass.m_isRunAway = false
  newclass.m_motion = tolua.cast(pActor:getLocoMotion(), "CrabLocoMotion")
  return newclass
end

function AILuaCrabAttack:willRun()
  local BeHurtTarget = self.m_pMobActor:getBeHurtTarget()
  if not self.m_pMobActor:getAIAngry() and math.random(1, 20) == 1 and not tolua.cast(self.m_pMobActor, "ActorCrab"):getClamp() and not self.m_pMobActor:getBody():hasAnimPlaying(SEQ_CRAB_DIG_BLOCK) and not self.m_pMobActor:getBody():hasAnimPlaying(SEQ_CRAB_CLIMB) then
    self.m_pMobActor:playAnim(SEQ_CRAB_SHOW_HAND, false, -1)
  end
  if self.m_nextTick + 20 >= self.m_pMobActor:getAge() then
    self.m_pMobActor:setBeHurtTarget(nil)
    self.m_pMobActor:setAIAngry(false)
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
    return false
  end
  if BeHurtTarget == nil or math.random(1, 100) > self.m_RandomAttack or baseIsSuitableTarget(BeHurtTarget, self.m_pMobActor) == false or self.m_BeHurtTimer == self.m_pMobActor:getBeHurtTimer() then
    self.m_pMobActor:getAttrib():addHP(self.m_hpRecover)
    return false
  end
  if math.random(1, 100) > self.m_RandomAttack then
    self:reset()
    return false
  end
  self.m_BeHurtTimer = self.m_pMobActor:getBeHurtTimer()
  local BeHurtTargetID = BeHurtTarget:getObjId()
  self.m_pMobActor:setAIAngry(true)
  ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", BeHurtTarget)
  return true
end

function AILuaCrabAttack:continueRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if not (self.m_pMobActor:getAIAngry() ~= false and nil ~= target and not target:isDead() and not target:needClear() and AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) and (not (self.m_pMobActor:getAge() - self.m_AtkTick >= self.m_ResetTick) or self.m_AtkTick == 0) and (not self.m_Attacking or target:isCrabClamp())) or self.m_pMobActor:isInWater() and not target:isInWater() then
    return false
  end
  return true
end

function AILuaCrabAttack:isInterruptible()
  return true
end

function AILuaCrabAttack:start()
  self.m_DelayTick = 5
end

function AILuaCrabAttack:reset()
  self.m_pMobActor:setBeHurtTarget(nil)
  self.m_pMobActor:setAIAngry(false)
  ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
  tolua.cast(self.m_pMobActor, "ActorCrab"):setRidingActor(nil)
  self.m_pMobActor:getBody():stopAnimBySeqId(100892)
  self.m_nextTick = self.m_pMobActor:getAge()
  self.m_Attacking = false
  self.m_pMobActor:setNeedRunAway(true)
end

function AILuaCrabAttack:update()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if self.m_DelayTick <= 0 and not self.m_Attacking then
    self.m_DelayTick = 3
    if self.m_pMobActor:getAttrib():getMoveSpeed() * self.m_Speed ~= 0 then
      self.m_pMobActor:setLookAt(target, 30, self.m_pMobActor:getVerticalFaceSpeed())
      local pos = target:getLocoMotion():getPosition()
      self.m_motion:setTargetPos(pos.x, pos.y, pos.z, self.m_Speed, 1)
    end
  end
  self.m_DelayTick = self.m_DelayTick - 1
  if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    if self.m_Attacking then
      self.m_pMobActor:attackActor(target, 2)
    elseif baseAtkDist(target, self.m_pMobActor) then
      self.m_AtkTick = self.m_pMobActor:getAge()
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", self.m_pMobActor:getMonsterDef().AttackSound, 1, 1)
      tolua.cast(self.m_pMobActor, "ActorCrab"):setRidingActor(target)
      self.m_pMobActor:attackActor(target, 2)
      self.m_Attacking = true
      self.m_pMobActor:getBody():playAnimBySeqId(100892, 0)
    end
  end
end

function AILuaCrabAttack:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaCrabAttack:getMutexBits()
  return self.iMutex
end

function AILuaCrabAttack:canInterruptInteract()
  return false
end

function AILuaCrabAttack:canInterruptedByInteract()
  return true
end

function AILuaCrabAttack:getMotionType()
  return ATK_MELEE
end
