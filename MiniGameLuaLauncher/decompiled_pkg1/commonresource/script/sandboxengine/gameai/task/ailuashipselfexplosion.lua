AILuaShipSelfExplosion = {}
AILuaShipSelfExplosion.iMutex = 0
AILuaShipSelfExplosion.m_pMobActor = nil
AILuaShipSelfExplosion.m_TickNum = 4
AILuaShipSelfExplosion.m_TickCount = 0
AILuaShipSelfExplosion.m_bPriority = 0
AILuaShipSelfExplosion.m_isRunning = false
AILuaShipSelfExplosion.m_LiveTick = 0
AILuaShipSelfExplosion.m_LiveCount = 0
AILuaShipSelfExplosion.m_EplodeRange = 0
AILuaShipSelfExplosion.m_EplodeDamage = 0
AILuaShipSelfExplosion.m_FireAttckCount = 0

function AILuaShipSelfExplosion:new(pActor, bPriority, tickNum, ExplodeRange, ExplodeDamage, LiveTick, FireAttckCount)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = tolua.cast(pActor, "ActorPirateShip")
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_LiveCount = 0
  newclass.m_LiveTick = LiveTick
  newclass.m_EplodeRange = ExplodeRange
  newclass.m_EplodeDamage = ExplodeDamage
  newclass.m_FireAttckCount = FireAttckCount
  return newclass
end

function AILuaShipSelfExplosion:willRun()
  return true
end

function AILuaShipSelfExplosion:continueRun()
  return true
end

function AILuaShipSelfExplosion:isInterruptible()
  return true
end

function AILuaShipSelfExplosion:start()
  self.m_LiveCount = self.m_pMobActor:getAge()
end

function AILuaShipSelfExplosion:reset()
end

function AILuaShipSelfExplosion:update()
  if self.m_pMobActor:getAge() - self.m_LiveCount >= self.m_LiveTick then
    self.m_pMobActor:doExplosion(self.m_EplodeRange, self.m_EplodeDamage)
    return
  end
  if self.m_pMobActor:getCountFireAttack() >= self.m_FireAttckCount then
    self.m_pMobActor:doExplosion(self.m_EplodeRange, self.m_EplodeDamage)
    return
  end
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target then
    self.m_pMobActor:setLookAt(target, 30, self.m_pMobActor:getVerticalFaceSpeed())
    if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) and self.m_pMobActor:getAttrib():getMoveSpeed() ~= 0 then
      self.m_pMobActor:getNavigator():tryMoveTo(target, 1)
    end
    local Actorpos = self.m_pMobActor:getLocoMotion():getPosition()
    local Targetpos = target:getLocoMotion():getPosition()
    if (Actorpos - Targetpos):length() <= 200 then
      self.m_pMobActor:doExplosion(self.m_EplodeRange, self.m_EplodeDamage)
      return
    end
  end
end

function AILuaShipSelfExplosion:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaShipSelfExplosion:getMutexBits()
  return self.iMutex
end

function AILuaShipSelfExplosion:canInterruptInteract()
  return false
end

function AILuaShipSelfExplosion:canInterruptedByInteract()
  return true
end

function AILuaShipSelfExplosion:getMotionType()
  return IDLE
end
