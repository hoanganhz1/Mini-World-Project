AILuaShipPanic = {}
AILuaShipPanic.iMutex = 7
AILuaShipPanic.m_pMobActor = nil
AILuaShipPanic.m_TickNum = 4
AILuaShipPanic.m_TickCount = 0
AILuaShipPanic.m_bPriority = 0
AILuaShipPanic.m_isRunning = false
AILuaShipPanic.m_LimitHpPercent = 0.2
AILuaShipPanic.m_Speed = 1
AILuaShipPanic.m_Dist = 20
AILuaShipPanic.m_PanicPos = nil

function AILuaShipPanic:new(pActor, bPriority, tickNum, limitHpPercent, speed, dist)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_LimitHpPercent = limitHpPercent
  newclass.m_Speed = speed
  newclass.m_Dist = dist
  newclass.m_PanicPos = WCoord()
  return newclass
end

local function FindPanicPos(actor, target, Dist)
  local actorpos = actor:getLocoMotion():getPosition()
  local panicDir = actorpos - target:getLocoMotion():getPosition()
  panicDir.y = 0
  panicDir = panicDir * Dist / panicDir:length()
  local panicPos = (panicDir + actorpos) / 100
  local panicHalfPos = panicPos - panicDir / 200
  local world = actor:getWorld()
  if not world:isBlockLiquid(panicPos.x, panicPos.y - 1, panicPos.z) or not world:isBlockLiquid(panicHalfPos.x, panicHalfPos.y - 1, panicHalfPos.z) then
    local blockdist = Dist / 100
    local ret, x, y, z = actor:getLocoMotion():findRandTargetBlock(0, 0, 0, blockdist, 0, nil)
    if ret and world:isBlockLiquid(x / 100, y / 100 - 1, z / 100) then
      return true, x, y, z
    end
    return false
  end
  panicPos = panicPos * 100
  return true, panicPos.x, panicPos.y, panicPos.z
end

function AILuaShipPanic:willRun()
  local target = self.m_pMobActor:getBeHurtTarget()
  if target and self.m_pMobActor:getAge() - self.m_pMobActor:getBeHurtTimer() < 100 and self.m_pMobActor:getAttrib():getHP() / self.m_pMobActor:getAttrib():getMaxHP() * 100 <= self.m_LimitHpPercent then
    local ret, x, y, z = FindPanicPos(self.m_pMobActor, target, self.m_Dist)
    if ret then
      self.m_PanicPos.x = x
      self.m_PanicPos.y = y
      self.m_PanicPos.z = z
      return true
    end
  end
  return false
end

function AILuaShipPanic:continueRun()
  if self.m_pMobActor:getAttrib():getHP() / self.m_pMobActor:getAttrib():getMaxHP() * 100 > self.m_LimitHpPercent then
    self.m_pMobActor:getNavigator():clearPathEntity()
    return false
  end
  local target = self.m_pMobActor:getBeHurtTarget()
  if target and self.m_pMobActor:getAge() - self.m_pMobActor:getBeHurtTimer() > 600 then
    return false
  end
  return true
end

function AILuaShipPanic:isInterruptible()
  return true
end

function AILuaShipPanic:start()
  ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
  self.m_pMobActor:getNavigator():tryMoveTo(self.m_PanicPos.x, self.m_PanicPos.y, self.m_PanicPos.z, self.m_Speed, self.m_Dist * 100)
end

function AILuaShipPanic:reset()
  self.m_PanicPos:setElement(0, 0, 0)
end

function AILuaShipPanic:update()
  local target = self.m_pMobActor:getBeHurtTarget()
  if target then
    local Actorpos = self.m_pMobActor:getLocoMotion():getPosition()
    if (self.m_PanicPos.x - Actorpos.x) * (self.m_PanicPos.x - Actorpos.x) + (self.m_PanicPos.z - Actorpos.z) * (self.m_PanicPos.z - Actorpos.z) <= 40000 then
      local ret, x, y, z = FindPanicPos(self.m_pMobActor, target, self.m_Dist)
      if ret then
        self.m_PanicPos.x = x
        self.m_PanicPos.y = y
        self.m_PanicPos.z = z
        self.m_pMobActor:getNavigator():tryMoveTo(self.m_PanicPos.x, self.m_PanicPos.y, self.m_PanicPos.z, self.m_Speed, self.m_Dist * 100)
      end
    end
  end
end

function AILuaShipPanic:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaShipPanic:getMutexBits()
  return self.iMutex
end

function AILuaShipPanic:canInterruptInteract()
  return false
end

function AILuaShipPanic:canInterruptedByInteract()
  return true
end

function AILuaShipPanic:getMotionType()
  return IDLE
end
