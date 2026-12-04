AILuaLayEggInNest = {}
AILuaLayEggInNest.iMutex = 3
AILuaLayEggInNest.m_pMobActor = nil
AILuaLayEggInNest.m_TickNum = 4
AILuaLayEggInNest.m_TickCount = 0
AILuaLayEggInNest.m_bPriority = 0
AILuaLayEggInNest.m_isRunning = false
AILuaLayEggInNest.m_DelayTick = 5
AILuaLayEggInNest.m_BlockId = 0
AILuaLayEggInNest.m_Probability = 0
AILuaLayEggInNest.m_TargetPos = nil
AILuaLayEggInNest.m_SitTime = 0
AILuaLayEggInNest.m_isSitting = false
AILuaLayEggInNest.m_CoolingTick = 0

function AILuaLayEggInNest:new(pActor, bPriority, tickNum, blockId, probability)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_DelayTick = 5
  newclass.m_BlockId = blockId
  newclass.m_Probability = probability
  newclass.m_TargetPos = nil
  newclass.m_SitTime = 0
  newclass.m_isSitting = false
  newclass.m_CoolingTick = 0
  return newclass
end

function AILuaLayEggInNest:willRun()
  if self.m_CoolingTick ~= 0 and self.m_pMobActor:getAge() - self.m_CoolingTick < 24000 then
    return false
  end
  if 0 < self.m_DelayTick then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if BlockUtil:GenRandomInt(99) <= self.m_Probability then
    local ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, 1019, 5)
    if ret then
      if self.m_TargetPos == nil then
        self.m_TargetPos = WCoord()
      end
      self.m_TargetPos.x = x
      self.m_TargetPos.y = y
      self.m_TargetPos.z = z
      local TargetPos = BlockBottomCenter(self.m_TargetPos)
      self.m_pMobActor:getNavigator():tryMoveTo(TargetPos.x, TargetPos.y, TargetPos.z, 1)
    end
    return true
  end
  return false
end

function AILuaLayEggInNest:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  self.m_DelayTick = 3
  if self.m_isSitting == true and self.m_SitTime == 0 then
    return false
  end
  if self.m_TargetPos then
    local blockid = self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos)
    if blockid ~= 1019 then
      return false
    end
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
    local dist = disPos:length()
    if 750 < dist then
      return false
    end
  else
    return false
  end
  return true
end

function AILuaLayEggInNest:isInterruptible()
  return true
end

function AILuaLayEggInNest:start()
  self.m_SitTime = 10
  self.m_DelayTick = 3
  self.m_isSitting = false
end

function AILuaLayEggInNest:reset()
  self.m_SitTime = 0
  self.m_DelayTick = 5
  self.m_pMobActor:setSitting(false)
  self.m_pMobActor:playAnim(0)
  self.m_isSitting = false
end

function AILuaLayEggInNest:update()
  if self.m_TargetPos then
    if self.m_isSitting == true then
      self.m_SitTime = self.m_SitTime - 1
      if self.m_SitTime == 0 then
        self.m_pMobActor:getWorld():destroyBlock(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z, false)
        self.m_pMobActor:placeBlock(self.m_BlockId, self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z, 6)
        self.m_CoolingTick = self.m_pMobActor:getAge()
      end
    else
      local BLOCK_SIZE = 100
      local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
      local dist = disPos:length()
      if dist <= BLOCK_SIZE * 2 and self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos) == 1019 then
        self.m_pMobActor:setSitting(true)
        self.m_isSitting = true
      end
    end
  end
end

function AILuaLayEggInNest:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaLayEggInNest:getMutexBits()
  return self.iMutex
end

function AILuaLayEggInNest:canInterruptInteract()
  return false
end

function AILuaLayEggInNest:canInterruptedByInteract()
  return true
end

function AILuaLayEggInNest:getMotionType()
  return COPULATION
end
