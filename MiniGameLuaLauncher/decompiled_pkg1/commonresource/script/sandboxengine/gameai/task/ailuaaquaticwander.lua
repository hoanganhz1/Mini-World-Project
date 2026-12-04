AILuaAquaticWander = {}
AILuaAquaticWander.iMutex = 3
AILuaAquaticWander.m_pMobActor = nil
AILuaAquaticWander.m_TickNum = 4
AILuaAquaticWander.m_updateCount = 0
AILuaAquaticWander.m_bPriority = 0
AILuaAquaticWander.m_isRunning = false
AILuaAquaticWander.m_ValidPos = WCoord()
AILuaAquaticWander.m_Speed = false
AILuaAquaticWander.m_tickMax = 10
AILuaAquaticWander.m_TickCount = 0
AILuaAquaticWander.m_wanderAction = 16
AILuaAquaticWander.m_targetPos = WCoord()

function AILuaAquaticWander:new(pActor, bPriority, tickNum, percent, addHp, tickMax)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_tickMax = tickmax
  newclass.m_Percent = percent
  newclass.m_addHp = addHp or 0
  newclass.m_continueTick = 0
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaAquaticWander:setAction(action, isOpen)
  if isOpen then
    if not self.livingLocomotion:isBehaviorOn(action) then
      self.livingLocomotion:setBehaviorOn(action)
    end
  else
    self.livingLocomotion:setBehaviorOff(action)
  end
end

function AILuaAquaticWander:willRun()
  if (self.m_pMobActor:getDefID() == 3623 or self.m_pMobActor:getDefID() == 3624) and tolua.cast(self.m_pMobActor, "ActorHippocampus"):checkIsBind() then
    return false
  end
  if self.m_pMobActor:getBeHurtTarget() or math.random(1, 100) >= self.m_Percent then
    return false
  end
  return true
end

function AILuaAquaticWander:start()
  local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, 20, 5, nil)
  local id = self.m_pMobActor:getWorld():getBlockID(x / BLOCK_SIZE, y / BLOCK_SIZE, z / BLOCK_SIZE)
  if id ~= 2 and id ~= 3 then
    self:reset()
    ret = false
  end
  if ret and self.m_targetPos:length() == 0 then
    self.m_targetPos:setElement(x, y, z)
    self.livingLocomotion:tryMovoTo(x, y, z)
  end
end

function AILuaAquaticWander:continueRun()
  local finish = self.m_targetPos:distanceTo(self.m_pMobActor:getPosition()) <= 150
  if self.m_pMobActor:getBeHurtTarget() or finish or self.m_targetPos:length() == 0 or self.m_continueTick >= 30 then
    return false
  end
  self.m_continueTick = self.m_continueTick + 1
  return true
end

function AILuaAquaticWander:isInterruptible()
  return true
end

function AILuaAquaticWander:reset()
  self.m_targetPos:setElement(0, 0, 0)
  self.livingLocomotion:resetVelocity()
  self.m_continueTick = 0
end

function AILuaAquaticWander:update()
  if self.m_addHp > 0 then
    self.m_pMobActor:getAttrib():addHP(self.m_addHp)
  end
end

function AILuaAquaticWander:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAquaticWander:getMutexBits()
  return self.iMutex
end

function AILuaAquaticWander:canInterruptInteract()
  return false
end

function AILuaAquaticWander:canInterruptedByInteract()
  return true
end

function AILuaAquaticWander:getMotionType()
  return ATK_MELEE
end
