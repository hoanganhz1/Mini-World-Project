AILuaSnowManPanic = {}
AILuaSnowManPanic.iMutex = 2
AILuaSnowManPanic.m_pMobActor = nil
AILuaSnowManPanic.m_TickNum = 4
AILuaSnowManPanic.m_TickCount = 0
AILuaSnowManPanic.m_bPriority = 0
AILuaSnowManPanic.m_isRunning = false
AILuaSnowManPanic.m_Prob = 100
AILuaAbsorbSand.m_DelayTick = 0

function AILuaSnowManPanic:new(pActor, bPriority, tickNum, prob)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Prob = prob
  newclass.m_isRunning = false
  newclass.m_DelayTick = 0
  return newclass
end

function AILuaSnowManPanic:willRun()
  if self.m_pMobActor == nil then
    return false
  end
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 2
  local snowman = tolua.cast(self.m_pMobActor, "ActorSnowMan")
  if snowman and snowman:getSnowManActiveState() then
    local ret = AIFunctionMgr:findNearActorByAttackType(self.m_pMobActor, 2, 16)
    snowman:setPanicStatu(ret)
    return ret
  end
  return false
end

function AILuaSnowManPanic:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  return false
end

function AILuaSnowManPanic:isInterruptible()
  return true
end

function AILuaSnowManPanic:start()
  self.m_DelayTick = 2
end

function AILuaSnowManPanic:reset()
  self.m_DelayTick = 2
end

function AILuaSnowManPanic:update()
end

function AILuaSnowManPanic:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSnowManPanic:getMutexBits()
  return self.iMutex
end

function AILuaSnowManPanic:canInterruptInteract()
  return false
end

function AILuaSnowManPanic:canInterruptedByInteract()
  return true
end

function AILuaSnowManPanic:getMotionType()
  return IDLE
end
