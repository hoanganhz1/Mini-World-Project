AILuaHitByWater = {}
AILuaHitByWater.iMutex = 0
AILuaHitByWater.m_pMobActor = nil
AILuaHitByWater.m_TickNum = 4
AILuaHitByWater.m_TickCount = 0
AILuaHitByWater.m_bPriority = 0
AILuaHitByWater.m_isRunning = false
AILuaHitByWater.m_TargetPos = nil

function AILuaHitByWater:new(pActor, bPriority, tickNum)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = tolua.cast(pActor, "ActorSandMan")
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_TargetPos = nil
  return newclass
end

function AILuaHitByWater:willRun()
  if self.m_pMobActor:getAbsorbSandNum() == 0 then
    return false
  end
  local ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, 3, 2)
  if ret == false then
    ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, 4, 2)
  end
  if ret then
    if self.m_TargetPos == nil then
      self.m_TargetPos = WCoord()
    end
    self.m_TargetPos.x = x
    self.m_TargetPos.y = y
    self.m_TargetPos.z = z
    return true
  end
  return false
end

function AILuaHitByWater:continueRun()
  return false
end

function AILuaHitByWater:isInterruptible()
  return true
end

function AILuaHitByWater:start()
  self.m_pMobActor:addAbsorbSandNum(-1)
  self.m_pMobActor:getWorld():destroyBlock(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z, false)
  self.m_pMobActor:getWorld():setBlockAll(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z, 101, 0)
end

function AILuaHitByWater:reset()
end

function AILuaHitByWater:update()
end

function AILuaHitByWater:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaHitByWater:getMutexBits()
  return self.iMutex
end

function AILuaHitByWater:canInterruptInteract()
  return false
end

function AILuaHitByWater:canInterruptedByInteract()
  return true
end

function AILuaHitByWater:getMotionType()
  return IDLE
end
