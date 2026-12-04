AILuaFearItem = {}
AILuaFearItem.iMutex = 1
AILuaFearItem.m_pMobActor = nil
AILuaFearItem.m_TickNum = 1
AILuaFearItem.m_TickCount = 0
AILuaFearItem.m_bPriority = 0
AILuaFearItem.m_isRunning = false
AILuaFearItem.m_BlockId = 0
AILuaFearItem.m_Range = 1600
AILuaFearItem.playerTarget = nil

function AILuaFearItem:new(pActor, bPriority, tickNum, blockid, range)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_BlockId = blockid
  newclass.m_Range = range
  newclass.m_isRunning = false
  newclass.playerTarget = nil
  newclass.m_ValidPos = WCoord()
  return newclass
end

function AILuaFearItem:willRun()
  if not self.m_pMobActor then
    return false
  end
  if self.m_pMobActor:getBeHurtTarget() then
    return false
  end
  if ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "hasTarget") then
    return false
  end
  local mobPosition = self.m_pMobActor:getLocoMotion():getPosition()
  local pTarget = self.m_pMobActor:getActorMgr():selectNearPlayerDefault(mobPosition, self.m_Range)
  if pTarget then
    self.playerTarget = pTarget
    if pTarget:getCurToolID() == self.m_BlockId then
      local originDist = self.m_pMobActor:getSquareDistToActor(pTarget)
      local dirWCood = WCoord()
      local pTargetPos = pTarget:getLocoMotion():getPosition()
      dirWCood:setElement(mobPosition.x - pTargetPos.x, mobPosition.y - pTargetPos.y, mobPosition.z - pTargetPos.z)
      local viewDistance = self.m_pMobActor:getViewDist() / 100
      local ret, x, y, z = pTarget:getLocoMotion():findRandTargetBlock(0, 0, 0, viewDistance, 7, dirWCood, 20)
      local currentDist = pTarget:getSquareDistToPos(x, y, z)
      local tempDist = 0
      if ret then
        ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
        if originDist < currentDist then
          tempDist = currentDist
          self.m_ValidPos:setElement(x, y, z)
        else
          tempDist = pTarget:getSquareDistToPos(2 * mobPosition.x - x, y, 2 * mobPosition.z - z)
          self.m_ValidPos:setElement(2 * mobPosition.x - x, y, 2 * mobPosition.z - z)
        end
        if originDist < tempDist then
          self.m_pMobActor:getNavigator():tryMoveTo(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z, 2)
        end
        return true
      end
    end
  end
  return false
end

function AILuaFearItem:continueRun()
  if self.playerTarget then
    local dist = self.m_pMobActor:getSquareDistToActor(self.playerTarget)
    if dist <= 2560000 then
      return false
    end
  end
  return true
end

function AILuaFearItem:isInterruptible()
  return true
end

function AILuaFearItem:start()
end

function AILuaFearItem:reset()
end

function AILuaFearItem:update()
end

function AILuaFearItem:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaFearItem:getMutexBits()
  return self.iMutex
end

function AILuaFearItem:canInterruptInteract()
  return false
end

function AILuaFearItem:canInterruptedByInteract()
  return true
end

function AILuaFearItem:getMotionType()
  return IDLE
end
