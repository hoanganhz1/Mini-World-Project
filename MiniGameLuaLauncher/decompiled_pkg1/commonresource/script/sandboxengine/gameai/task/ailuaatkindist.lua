AILuaAtkInDist = {}
AILuaAtkInDist.iMutex = 3
AILuaAtkInDist.m_pMobActor = nil
AILuaAtkInDist.m_TickNum = 4
AILuaAtkInDist.m_TickCount = 0
AILuaAtkInDist.m_bPriority = 0
AILuaAtkInDist.m_isRunning = false
AILuaAtkInDist.m_DelayTick = 5
AILuaAtkInDist.m_Dist = 0
AILuaAtkInDist.m_Speed = 0
AILuaAtkInDist.m_ProjectileId = 0
AILuaAtkInDist.m_Power = 0
AILuaAtkInDist.m_BuffId = 0
AILuaAtkInDist.m_Count = 0
AILuaAtkInDist.m_Attacking = 0

function AILuaAtkInDist:new(pActor, bPriority, tickNum, dist, speed, projectileId, power, buffId, count)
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

function AILuaAtkInDist:willRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if nil == target or target:isDead() or target:needClear() then
    return false
  end
  if not AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    return false
  end
  return true
end

function AILuaAtkInDist:continueRun()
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

function AILuaAtkInDist:isInterruptible()
  return true
end

function AILuaAtkInDist:start()
  self.m_DelayTick = 0
end

function AILuaAtkInDist:reset()
  self.m_Attacking = 0
end

function AILuaAtkInDist:update()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target == nil then
    return
  end
  self.m_pMobActor:setLookAt(target, 30, self.m_pMobActor:getVerticalFaceSpeed())
  if self.m_DelayTick <= 0 then
    self.m_DelayTick = 5
    if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) and self.m_pMobActor:getAttrib():getMoveSpeed() * self.m_Speed ~= 0 then
      self.m_pMobActor:getNavigator():tryMoveTo(target, self.m_Speed)
    end
  end
  self.m_DelayTick = self.m_DelayTick - 1
  local Ticks = self.m_pMobActor:getAge() - self.AtkTick
  if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    if 0 < self.m_Attacking then
      if Ticks > self.m_Attacking then
        self.AtkTick = self.m_pMobActor:getAge()
        self.m_Attacking = 0
        self.m_pMobActor:doProjectileAttack(target, self.m_ProjectileId, self.m_Power, self.m_BuffId, self.m_Count)
        self.m_pMobActor:playAnim(0)
      end
    elseif 30 <= Ticks then
      if baseAtkDist(target, self.m_pMobActor) and self.m_pMobActor:getDef().AttackType == 0 then
        self.AtkTick = self.m_pMobActor:getAge()
        self.m_pMobActor:getNavigator():clearPathEntity()
        ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", self.m_pMobActor:getMonsterDef().AttackSound, 1, 1)
        self.m_pMobActor:attackActor(target, 2)
        return
      end
      local dist = target:getLocoMotion():getPosition() - self.m_pMobActor:getLocoMotion():getPosition()
      if dist:length() >= self.m_Dist then
        self.AtkTick = self.m_pMobActor:getAge()
        self.m_Attacking = 8
        self.m_pMobActor:playAnim(SEQ_SANDMAN_RANGEDATK)
      end
    end
  end
end

function AILuaAtkInDist:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAtkInDist:getMutexBits()
  return self.iMutex
end

function AILuaAtkInDist:canInterruptInteract()
  return false
end

function AILuaAtkInDist:canInterruptedByInteract()
  return true
end

function AILuaAtkInDist:getMotionType()
  return ATK_MELEE
end
