AILuaProjectileAttack = {}
AILuaProjectileAttack.iMutex = 3
AILuaProjectileAttack.m_pMobActor = nil
AILuaProjectileAttack.m_TickNum = 4
AILuaProjectileAttack.m_TickCount = 0
AILuaProjectileAttack.m_bPriority = 0
AILuaProjectileAttack.m_isRunning = false
AILuaProjectileAttack.m_DelayTick = 5
AILuaProjectileAttack.m_Dist = 0
AILuaProjectileAttack.m_Speed = 0
AILuaProjectileAttack.m_ProjectileId = 0
AILuaProjectileAttack.m_Power = 0
AILuaProjectileAttack.m_BuffId = 0
AILuaProjectileAttack.m_Count = 0
AILuaProjectileAttack.m_Attacking = 0

function AILuaProjectileAttack:new(pActor, bPriority, tickNum, dist, speed, projectileId, power, buffId, count)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Dist = dist
  newclass.AtkTick = 0
  newclass.m_Speed = speed
  newclass.m_ProjectileId = projectileId
  newclass.m_Power = power
  newclass.m_BuffId = buffId
  newclass.m_Count = count
  newclass.m_Attacking = 0
  return newclass
end

function AILuaProjectileAttack:willRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if nil == target or target:isDead() or target:needClear() then
    return false
  end
  if not AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    return false
  end
  return true
end

function AILuaProjectileAttack:continueRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if nil == target or target:isDead() or target:needClear() then
    return false
  end
  if not AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    return false
  end
  local targetpos = target:getLocoMotion():getPosition()
  return self.m_pMobActor:isInHomeDist(targetpos.x, targetpos.y, targetpos.z)
end

function AILuaProjectileAttack:isInterruptible()
  return true
end

function AILuaProjectileAttack:start()
end

function AILuaProjectileAttack:reset()
  self.m_Attacking = 0
  self.m_pMobActor:getBody():setCurAnim(0, 0)
end

function AILuaProjectileAttack:update()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target == nil then
    return
  end
  self.m_pMobActor:setLookAt(target, 30, self.m_pMobActor:getVerticalFaceSpeed())
  local Ticks = self.m_pMobActor:getAge() - self.AtkTick
  if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    if self.m_Attacking > 0 then
      if Ticks > self.m_Attacking then
        self.AtkTick = self.m_pMobActor:getAge()
        self.m_Attacking = 0
        self.m_pMobActor:doProjectileAttack(target, self.m_ProjectileId, self.m_Power, self.m_BuffId, self.m_Count)
        self.m_pMobActor:setBeHurtTarget(nil)
        self.m_pMobActor:playAnim(0)
      end
    elseif 30 <= Ticks then
      local dist = target:getLocoMotion():getPosition() - self.m_pMobActor:getLocoMotion():getPosition()
      if dist:length() <= self.m_Dist then
        self.AtkTick = self.m_pMobActor:getAge()
        self.m_pMobActor:getNavigator():clearPathEntity()
        self.m_Attacking = 7
        self.m_pMobActor:playAnim(SEQ_CAMEL_RANGEDATK)
      end
    end
  end
end

function AILuaProjectileAttack:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaProjectileAttack:getMutexBits()
  return self.iMutex
end

function AILuaProjectileAttack:canInterruptInteract()
  return false
end

function AILuaProjectileAttack:canInterruptedByInteract()
  return true
end

function AILuaProjectileAttack:getMotionType()
  return ATK_MELEE
end
