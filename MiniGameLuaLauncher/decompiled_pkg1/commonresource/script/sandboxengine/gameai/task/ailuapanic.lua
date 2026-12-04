AILuaPanic = {}
local class = AILuaPanic
class.m_MutexBits = 1
class.m_pMobActor = nil
class.m_bPriority = 0
class.m_TickNum = 1
class.m_TickCount = 0
class.m_isRunning = false

function class:setMutexBits(iMutex)
  self.m_MutexBits = iMutex
end

function class:getMutexBits()
  return self.m_MutexBits
end

function class:isInterruptible()
  return true
end

function class:canInterruptInteract()
  return false
end

function class:canInterruptedByInteract()
  return true
end

function class:getMotionType()
  return INJURED_PANIC
end

function class:new(pActor, bPriority, duration, speed)
  local newIns = {}
  setmetatable(newIns, self)
  self.__index = self
  newIns.m_pMobActor = pActor
  newIns.m_bPriority = bPriority
  newIns.m_duration = (duration or 1) * 20
  newIns.m_speed = speed or 2
  newIns.m_ValidPos = WCoord()
  return newIns
end

function class:willRun()
  local can_run = false
  local target = self.m_pMobActor:getBeHurtTarget()
  if target and not target:isDead() and not target:needClear() and self.m_pMobActor:getAge() - self.m_pMobActor:getBeHurtTimer() < self.m_duration then
    local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, 10, 7, nil)
    if ret then
      self.m_ValidPos:setElement(x, y, z)
    end
    can_run = ret
  end
  self.m_pMobActor:setPanic(can_run)
  return can_run
end

function class:start()
  self.m_pMobActor:getNavigator():tryMoveTo(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z, self.m_speed)
end

function class:continueRun()
  return not self.m_pMobActor:getNavigator():noPath()
end

function class:update()
end

function class:reset()
  self.m_pMobActor:setPanic(false)
  self.m_pMobActor:getNavigator():clearPathEntity()
end
