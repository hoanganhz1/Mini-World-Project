AILuaPirateShipRushStrikeBoat = {}
AILuaPirateShipRushStrikeBoat.iMutex = 3
AILuaPirateShipRushStrikeBoat.m_pMobActor = nil
AILuaPirateShipRushStrikeBoat.m_TickNum = 4
AILuaPirateShipRushStrikeBoat.m_TickCount = 0
AILuaPirateShipRushStrikeBoat.m_bPriority = 0
AILuaPirateShipRushStrikeBoat.m_isRunning = false
AILuaPirateShipRushStrikeBoat.m_Speed = 0
AILuaPirateShipRushStrikeBoat.m_Dist = 0
AILuaPirateShipRushStrikeBoat.m_targetUID = 0
AILuaPirateShipRushStrikeBoat.m_DelayTick = 5

function AILuaPirateShipRushStrikeBoat:new(pActor, bPriority, tickNum, speed, dist)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = tolua.cast(pActor, "ActorPirateShip")
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Speed = speed
  newclass.m_Dist = dist
  newclass.m_targetUID = 0
  newclass.m_DelayTick = 5
  return newclass
end

function AILuaPirateShipRushStrikeBoat:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if self.m_pMobActor == nil or self.m_pMobActor:isDead() or self.m_pMobActor:needClear() then
    return false
  end
  self.m_targetUID = AIFunctionMgr:findNearestActor(self.m_pMobActor, 0, self.m_Dist / 100, 21)
  if self.m_targetUID ~= 0 then
    return true
  end
  return false
end

function AILuaPirateShipRushStrikeBoat:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  self.m_DelayTick = 2
  if self.m_targetUID == 0 then
    return false
  end
  local target = self.m_pMobActor:getWorld():getActorMgr():findActorByWID(self.m_targetUID)
  if target then
    return true
  end
  return false
end

function AILuaPirateShipRushStrikeBoat:isInterruptible()
  return true
end

function AILuaPirateShipRushStrikeBoat:start()
  self.m_PathFindTimer = 0
  self.m_pMobActor.m_IsRushing = true
  self.m_pMobActor.m_RushTarget = self.m_targetUID
end

function AILuaPirateShipRushStrikeBoat:reset()
  self.m_targetUID = 0
end

function AILuaPirateShipRushStrikeBoat:update()
  local pTarget = self.m_pMobActor:getActorMgr():findActorByWID(self.m_targetUID)
  if pTarget then
    self.m_pMobActor:setLookAt(pTarget, 30, self.m_pMobActor:getVerticalFaceSpeed())
  end
  local sqrDist = self.m_pMobActor:getSquareDistToActor(pTarget)
  local sqrSize = self.m_pMobActor:getLocoMotion().m_BoundSize
  sqrSize = sqrSize * sqrSize
  if pTarget and sqrDist <= sqrSize then
    self.m_pMobActor.m_IsRushing = false
    self.m_pMobActor.m_RushTarget = 0
    self.m_targetUID = 0
    pTarget:kill()
  elseif pTarget == nil or sqrDist > self.m_Dist * self.m_Dist then
    self.m_pMobActor:getNavigator():clearPathEntity()
    self.m_targetUID = 0
  elseif self.m_pMobActor:getAge() - self.m_PathFindTimer >= BlockUtil:GenRandomInt(20, 40) then
    self.m_pMobActor:getNavigator():tryMoveTo(pTarget, self.m_Speed, self.m_Dist)
    self.m_PathFindTimer = self.m_pMobActor:getAge()
  end
end

function AILuaPirateShipRushStrikeBoat:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaPirateShipRushStrikeBoat:getMutexBits()
  return self.iMutex
end

function AILuaPirateShipRushStrikeBoat:canInterruptInteract()
  return false
end

function AILuaPirateShipRushStrikeBoat:canInterruptedByInteract()
  return true
end

function AILuaPirateShipRushStrikeBoat:getMotionType()
  return IDLE
end
