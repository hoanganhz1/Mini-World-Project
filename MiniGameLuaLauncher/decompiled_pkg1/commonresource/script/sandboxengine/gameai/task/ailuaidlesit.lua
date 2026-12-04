AILuaIdleSit = {}
AILuaIdleSit.iMutex = 1
AILuaIdleSit.m_pMobActor = nil
AILuaIdleSit.m_TickNum = 4
AILuaIdleSit.m_TickCount = 0
AILuaIdleSit.m_bPriority = 0
AILuaIdleSit.m_isRunning = false
AILuaIdleSit.m_DelayTick = 5
AILuaIdleSit.m_SitTick = 0
AILuaIdleSit.m_IdleTick = 0
AILuaIdleSit.m_IdlePos = nil
AILuaIdleSit.m_IdleDir = nil
AILuaIdleSit.m_Probability = 0
AILuaIdleSit.m_SitTime = 0
AILuaIdleSit.m_IdleTime = 0

function AILuaIdleSit:new(pActor, bPriority, tickNum, sitTime, idleTime, probability)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.iMutex = 5
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_SitTick = 0
  newclass.m_IdleTick = 0
  newclass.m_IdlePos = nil
  newclass.m_IdleDir = nil
  newclass.m_DelayTick = 5
  newclass.m_SitTime = sitTime
  newclass.m_IdleTime = idleTime
  newclass.m_Probability = probability
  return newclass
end

function AILuaIdleSit:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if self.m_pMobActor:getTamed() == true or self.m_pMobActor:getMasterObjId() ~= 0 then
    local NowPos = self.m_pMobActor:getLocoMotion():getPosition()
    local NowDir = self.m_pMobActor:getLocoMotion():getLookDir()
    local NowTick = CommonUtil:getSystemTick()
    if self.m_IdlePos == nil then
      self.m_IdlePos = NowPos
      self.m_IdleDir = NowDir
      self.m_IdleTick = NowTick
    elseif not self.m_IdlePos == NowPos or not self.m_IdleDir == NowDir then
      self.m_IdlePos = NowPos
      self.m_IdleDir = NowDir
      self.m_IdleTick = NowTick
    elseif NowTick - self.m_IdleTick >= self.m_IdleTime then
      self.m_SitTick = CommonUtil:getSystemTick()
      return true
    end
  elseif self.m_pMobActor:getMobAttrib():getHungryStatus() == false and BlockUtil:GenRandomInt(99) <= self.m_Probability then
    local NowPos = self.m_pMobActor:getLocoMotion():getPosition()
    local NowDir = self.m_pMobActor:getLocoMotion():getLookDir()
    self.m_IdlePos = NowPos
    self.m_IdleDir = NowDir
    self.m_SitTick = CommonUtil:getSystemTick()
    return true
  end
  return false
end

function AILuaIdleSit:continueRun()
  local BeHurtTarget = self.m_pMobActor:getBeHurtTarget()
  if BeHurtTarget ~= nil and self.m_pMobActor:getAge() < self.m_pMobActor:getBeHurtTimer() + 20 then
    return false
  end
  if not self.m_pMobActor:getSitting() then
    return false
  end
  local NowPos = self.m_pMobActor:getLocoMotion():getPosition()
  local NowDir = self.m_pMobActor:getLocoMotion():getLookDir()
  if not self.m_IdlePos == NowPos or not self.m_IdleDir == NowDir then
    return false
  end
  if self.m_SitTick == 0 then
    return false
  end
  if CommonUtil:getSystemTick() - self.m_SitTick < self.m_SitTime then
    return true
  else
    return false
  end
end

function AILuaIdleSit:isInterruptible()
  return true
end

function AILuaIdleSit:start()
  self.m_pMobActor:getNavigator():clearPathEntity()
  self.m_pMobActor:setSitting(true)
end

function AILuaIdleSit:reset()
  self.m_pMobActor:setSitting(false)
  self.m_pMobActor:getBody():setCurAnim(0, 0)
  self.m_SitTick = 0
  self.m_IdleTick = 0
  self.m_IdlePos = nil
end

function AILuaIdleSit:update()
end

function AILuaIdleSit:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaIdleSit:getMutexBits()
  return self.iMutex
end

function AILuaIdleSit:canInterruptInteract()
  return false
end

function AILuaIdleSit:canInterruptedByInteract()
  return true
end

function AILuaIdleSit:getMotionType()
  return IDLE
end
