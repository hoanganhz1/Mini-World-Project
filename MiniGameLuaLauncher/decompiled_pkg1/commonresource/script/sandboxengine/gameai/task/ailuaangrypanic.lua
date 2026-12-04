AILuaAngryPanic = {}
AILuaAngryPanic.iMutex = 3
AILuaAngryPanic.m_pMobActor = nil
AILuaAngryPanic.m_TickNum = 4
AILuaAngryPanic.m_TickCount = 0
AILuaAngryPanic.m_bPriority = 0
AILuaAngryPanic.m_isRunning = false
AILuaAngryPanic.m_Speed = 0
AILuaAngryPanic.m_PinicPos = nil

function AILuaAngryPanic:new(pActor, bPriority, tickNum, speed)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Speed = speed
  newclass.m_PinicPos = nil
  newclass.m_ValidPos = WCoord()
  return newclass
end

function AILuaAngryPanic:willRun()
  local target = self.m_pMobActor:getBeHurtTarget()
  if self.m_pMobActor:getAIAngry() == false or nil == target or self.m_pMobActor:getAge() - self.m_pMobActor:getBeHurtTimer() > 500 or target:isDead() or target:needClear() then
    return false
  end
  local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, 5, 4, nil)
  self.m_ValidPos:setElement(x, y, z)
  return ret
end

function AILuaAngryPanic:continueRun()
  if self.m_pMobActor:getAIAngry() == false or self.m_pMobActor:getNavigator():noPath() then
    return false
  end
  return true
end

function AILuaAngryPanic:isInterruptible()
  return true
end

function AILuaAngryPanic:start()
  self.m_DelayTick = 5
  ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
  self.m_pMobActor:getNavigator():tryMoveTo(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z, self.m_Speed)
  self.m_pMobActor:setPanic(true)
end

function AILuaAngryPanic:reset()
  self.m_pMobActor:setPanic(false)
end

function AILuaAngryPanic:update()
end

function AILuaAngryPanic:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAngryPanic:getMutexBits()
  return self.iMutex
end

function AILuaAngryPanic:canInterruptInteract()
  return false
end

function AILuaAngryPanic:canInterruptedByInteract()
  return true
end

function AILuaAngryPanic:getMotionType()
  return INJURED_PANIC
end
