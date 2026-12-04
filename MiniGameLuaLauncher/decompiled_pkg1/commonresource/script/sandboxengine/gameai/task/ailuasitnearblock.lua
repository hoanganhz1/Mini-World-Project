AILuaSitNearBlock = {}
AILuaSitNearBlock.iMutex = 3
AILuaSitNearBlock.m_pMobActor = nil
AILuaSitNearBlock.m_TickNum = 4
AILuaSitNearBlock.m_TickCount = 0
AILuaSitNearBlock.m_bPriority = 0
AILuaSitNearBlock.m_isRunning = false
AILuaSitNearBlock.m_DelayTick = 5
AILuaSitNearBlock.m_Dist = 0
AILuaSitNearBlock.m_BlockId = 0
AILuaSitNearBlock.m_Probability = 0
AILuaSitNearBlock.m_TargetPos = nil
AILuaSitNearBlock.m_SitTime = 0

function AILuaSitNearBlock:new(pActor, bPriority, tickNum, dist, blockId, probability)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_DelayTick = 5
  newclass.m_Dist = dist
  newclass.m_BlockId = blockId
  newclass.m_Probability = probability
  newclass.m_TargetPos = nil
  newclass.m_SitTime = 0
  return newclass
end

function AILuaSitNearBlock:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if BlockUtil:GenRandomInt(99) <= self.m_Probability then
    local dist = math.ceil(self.m_Dist / BLOCK_SIZE)
    local ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, self.m_BlockId, dist)
    if ret then
      if self.m_TargetPos == nil then
        self.m_TargetPos = WCoord()
      end
      self.m_TargetPos.x = x
      self.m_TargetPos.y = y
      self.m_TargetPos.z = z
      local TargetPos = BlockBottomCenter(self.m_TargetPos)
      self.m_pMobActor:getNavigator():tryMoveTo(TargetPos.x, TargetPos.y, TargetPos.z, 1)
    else
      self.m_TargetPos = nil
      self.m_pMobActor:setSitting(true)
    end
    return true
  end
  return false
end

function AILuaSitNearBlock:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  if self.m_TargetPos then
    local blockid = self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos)
    if blockid ~= self.m_BlockId then
      return false
    end
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
    local dist = disPos:length()
    if dist > self.m_Dist * 1.5 then
      return false
    end
  elseif self.m_SitTime == 0 then
    return false
  end
  return true
end

function AILuaSitNearBlock:isInterruptible()
  return true
end

function AILuaSitNearBlock:start()
  self.m_SitTime = 10
  self.m_DelayTick = 3
end

function AILuaSitNearBlock:reset()
  self.m_SitTime = 0
  self.m_DelayTick = 5
  self.m_pMobActor:setSitting(false)
  self.m_pMobActor:playAnim(0)
end

function AILuaSitNearBlock:update()
  if self.m_TargetPos then
    local BLOCK_SIZE = 100
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
    local dist = disPos:length()
    if dist <= BLOCK_SIZE * 2 and self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos) == self.m_BlockId then
      self.m_pMobActor:setSitting(true)
      self.m_TargetPos = nil
    end
  else
    self.m_SitTime = self.m_SitTime - 1
  end
end

function AILuaSitNearBlock:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSitNearBlock:getMutexBits()
  return self.iMutex
end

function AILuaSitNearBlock:canInterruptInteract()
  return false
end

function AILuaSitNearBlock:canInterruptedByInteract()
  return true
end

function AILuaSitNearBlock:getMotionType()
  return IDLE
end
