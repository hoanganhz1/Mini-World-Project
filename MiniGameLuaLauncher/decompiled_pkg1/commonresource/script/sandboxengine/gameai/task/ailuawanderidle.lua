AILuaWanderIdle = {}
local class = AILuaWanderIdle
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

function class:new(pActor, bPriority, aniName, prob, frequency, duration)
  local newIns = {}
  setmetatable(newIns, self)
  self.__index = self
  newIns.m_pMobActor = pActor
  newIns.m_bPriority = bPriority
  newIns.m_AniName = aniName
  newIns.m_prob = prob or 100
  newIns.m_frequency = (frequency or 1) * 1000
  newIns.m_duration = (duration or 1) * 1000
  newIns.cur_checkPoint = CommonUtil:getSystemTick()
  newIns.cur_continuePoint = 0
  return newIns
end

function class:willRun()
  if CommonUtil:getSystemTick() - self.cur_checkPoint < self.m_frequency or self.m_pMobActor:isInQuite() or self.m_pMobActor:isInWater() or not self.m_pMobActor:getLocoMotion():getOnGround() then
    return false
  end
  if math.random(100) <= self.m_prob then
    return true
  else
    return false
  end
end

function class:start()
  self.cur_continuePoint = CommonUtil:getSystemTick()
  ActorMotionSwitchToAnim_Begin(self.m_pMobActor, self.m_AniName, math.ceil(self.m_duration * 0.02))
end

function class:continueRun()
  if CommonUtil:getSystemTick() - self.cur_continuePoint >= self.m_duration or self.m_pMobActor:isInWater() or not self.m_pMobActor:getLocoMotion():getOnGround() then
    return false
  else
    return true
  end
end

function class:update()
end

function class:reset()
  self.cur_checkPoint = CommonUtil:getSystemTick()
  self.cur_continuePoint = 0
  ActorMotionSwitchToAnim_End(self.m_pMobActor, self.m_AniName)
end
