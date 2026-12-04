AILuaShedPanic = {}
AILuaShedPanic.iMutex = 3
AILuaShedPanic.m_pMobActor = nil
AILuaShedPanic.m_TickNum = 4
AILuaShedPanic.m_TickCount = 0
AILuaShedPanic.m_bPriority = 0
AILuaShedPanic.m_isRunning = false
AILuaShedPanic.m_Speed = 0
AILuaShedPanic.m_PinicPos = nil
AILuaShedPanic.m_Probability = 0
AILuaShedPanic.m_DropNum = 0
AILuaShedPanic.m_DropSum = 0
AILuaShedPanic.m_ItemID = 0

function AILuaShedPanic:new(pActor, bPriority, tickNum, speed, itemID, probability, dropSum)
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
  newclass.m_ItemID = itemID
  newclass.m_Probability = probability
  newclass.m_DropNum = 0
  newclass.m_DropSum = dropSum
  newclass.m_ValidPos = WCoord()
  return newclass
end

function AILuaShedPanic:willRun()
  local target = self.m_pMobActor:getBeHurtTarget()
  if nil == target or self.m_pMobActor:getAge() - self.m_pMobActor:getBeHurtTimer() > 100 or target:isDead() or target:needClear() then
    return false
  end
  local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, 5, 4, nil)
  self.m_ValidPos:setElement(x, y, z)
  return ret
end

function AILuaShedPanic:continueRun()
  if self.m_pMobActor:getNavigator():noPath() then
    return false
  end
  return true
end

function AILuaShedPanic:isInterruptible()
  return true
end

function AILuaShedPanic:start()
  self.m_DelayTick = 5
  self.m_pMobActor:getNavigator():tryMoveTo(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z, self.m_Speed)
  self.m_pMobActor:setPanic(true)
  if BlockUtil:GenRandomInt(99) < self.m_Probability and self.m_DropNum < self.m_DropSum then
    ActorComponentCallModule(self.m_pMobActor, "DropItemComponent", "dropItem", self.m_ItemID, 1)
    self.m_DropNum = self.m_DropNum + 1
  end
end

function AILuaShedPanic:reset()
  self.m_pMobActor:setPanic(false)
end

function AILuaShedPanic:update()
end

function AILuaShedPanic:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaShedPanic:getMutexBits()
  return self.iMutex
end

function AILuaShedPanic:canInterruptInteract()
  return false
end

function AILuaShedPanic:canInterruptedByInteract()
  return true
end

function AILuaShedPanic:getMotionType()
  return INJURED_PANIC
end
