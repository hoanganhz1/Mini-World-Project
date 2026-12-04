AILuaSeaGullPanic = {}
AILuaSeaGullPanic.iMutex = 3
AILuaSeaGullPanic.m_pMobActor = nil
AILuaSeaGullPanic.m_TickNum = 4
AILuaSeaGullPanic.m_TickCount = 0
AILuaSeaGullPanic.m_bPriority = 0
AILuaSeaGullPanic.m_isRunning = false
AILuaSeaGullPanic.m_Speed = 0
AILuaSeaGullPanic.m_PinicPos = nil
AILuaSeaGullPanic.m_Probability = 0
AILuaSeaGullPanic.m_DropNum = 0
AILuaSeaGullPanic.m_DropSum = 0
AILuaSeaGullPanic.m_ItemID = 0
AILuaSeaGullPanic.m_LastBehurtAge = 0
AILuaSeaGullPanic.livingLocomotion = nil
AILuaSeaGullPanic.m_birdHp = 30

function AILuaSeaGullPanic:new(pActor, bPriority, tickNum, speed, itemID, probability, dropSum)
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
  newclass.m_birdHp = 30
  newclass.m_DropSum = dropSum
  newclass.m_ValidPos = WCoord()
  newclass.m_LastBehurtAge = 0
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaSeaGullPanic:willRun()
  local target = self.m_pMobActor:getBeHurtTarget()
  if nil == target or target:isDead() or target:needClear() then
    return false
  end
  if self.m_pMobActor:getAttrib():getHP() == self.m_birdHp then
    return false
  end
  local Behurttime = self.m_pMobActor:getBeHurtTimer()
  ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3622.chirp3", 1, 1)
  if BlockUtil:GenRandomInt(100) < self.m_Probability and self.m_DropNum < self.m_DropSum then
    ActorComponentCallModule(self.m_pMobActor, "DropItemComponent", "dropItem", self.m_ItemID, 1)
    self.m_DropNum = self.m_DropNum + 1
  end
  self.m_birdHp = self.m_pMobActor:getAttrib():getHP()
  return false
end

function AILuaSeaGullPanic:continueRun()
  local target = self.m_pMobActor:getBeHurtTarget()
  if nil == target or target:isDead() or target:needClear() then
    return false
  end
  if self.m_pMobActor:getAttrib():getHP() == self.m_birdHp then
    return false
  end
  return false
end

function AILuaSeaGullPanic:isInterruptible()
  return true
end

function AILuaSeaGullPanic:start()
end

function AILuaSeaGullPanic:reset()
end

function AILuaSeaGullPanic:update()
end

function AILuaSeaGullPanic:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSeaGullPanic:getMutexBits()
  return self.iMutex
end

function AILuaSeaGullPanic:canInterruptInteract()
  return false
end

function AILuaSeaGullPanic:canInterruptedByInteract()
  return true
end

function AILuaSeaGullPanic:getMotionType()
  return INJURED_PANIC
end
