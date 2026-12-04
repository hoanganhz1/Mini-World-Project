AILuaTempt = {}
AILuaTempt.iMutex = 0
AILuaTempt.m_pMobActor = nil
AILuaTempt.m_TickNum = 4
AILuaTempt.m_TickCount = 0
AILuaTempt.m_bPriority = 0
AILuaTempt.m_isRunning = false
AILuaTempt.m_StartPos = nil
AILuaTempt.m_SeedID = 0
AILuaTempt.m_Scared = 0
AILuaTempt.m_DelayTemptCounter = 0
AILuaTempt.m_OldAvoidWater = 0
AILuaTempt.m_Speed = 0
AILuaTempt.m_PathFindTimer = 0
AILuaTempt.m_Target = 0

function AILuaTempt:new(pActor, bPriority, tickNum, speed, SeedID, Scared)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_SeedID = SeedID
  newclass.m_Scared = Scared
  newclass.m_DelayTemptCounter = 0
  newclass.m_Speed = speed
  newclass.iMutex = 3
  newclass.m_OldAvoidWater = true
  newclass.m_Target = 0
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_Tickcount = 0
  newclass.m_isRunning = false
  return newclass
end

function AILuaTempt:willRun()
  if self.m_DelayTemptCounter > 0 then
    self.m_DelayTemptCounter = self.m_DelayTemptCounter - 1
    return false
  end
  local pTarget = self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.m_pMobActor:getLocoMotion():getPosition(), 1000)
  if pTarget and pTarget:getCurToolID() == self.m_SeedID then
    self.m_Target = pTarget:getObjId()
    return true
  else
    return false
  end
end

function AILuaTempt:continueRun()
  local pTarget = self.m_pMobActor:getActorMgr():findPlayerByUin(self.m_Target)
  if nil == pTarget or pTarget:getCurToolID() ~= self.m_SeedID then
    return false
  end
  if self.m_Scared then
    if self.m_pMobActor:getSquareDistToActor(pTarget) < 360000 then
      local vec1 = self.m_StartPos - pTarget:getLocoMotion():getPosition()
      if vec1.length() > 10 then
        return false
      end
    else
      self.m_StartPos = pTarget:getLocoMotion():getPosition()
    end
  end
  return true
end

function AILuaTempt:isInterruptible()
  return true
end

function AILuaTempt:start()
  if ActorComponentCallModule then
    self.m_OldAvoidWater = ActorComponentCallModule(self.m_pMobActor, "ClientActorFuncWrapper", "getAvoidWater")
  else
    self.m_OldAvoidWater = self.m_pMobActor:getAvoidWater()
  end
  local pTarget = self.m_pMobActor:getActorMgr():findPlayerByUin(self.m_Target)
  if pTarget then
    self.m_StartPos = pTarget:getLocoMotion():getPosition()
    if ActorComponentCallModule then
      ActorComponentCallModule(self.m_pMobActor, "ClientActorFuncWrapper", "setAvoidWater", false)
    else
      self.m_pMobActor:setAvoidWater(false)
    end
  end
  self.m_PathFindTimer = 0
  self.m_TickCount = 0
end

function AILuaTempt:reset()
  self.m_pMobActor:getNavigator():clearPathEntity()
  if ActorComponentCallModule then
    ActorComponentCallModule(self.m_pMobActor, "ClientActorFuncWrapper", "setAvoidWater", self.m_OldAvoidWater)
  else
    self.m_pMobActor:setAvoidWater(self.m_OldAvoidWater)
  end
  self.m_DelayTemptCounter = 20
  self.m_TickCount = 0
end

function AILuaTempt:update()
  local pTarget = self.m_pMobActor:getActorMgr():findPlayerByUin(self.m_Target)
  if pTarget then
    self.m_pMobActor:setLookAt(pTarget, 30, self.m_pMobActor:getVerticalFaceSpeed())
  end
  if pTarget == nil or self.m_pMobActor:getSquareDistToActor(pTarget) < 62500 then
    self.m_pMobActor:getNavigator():clearPathEntity()
  elseif self.m_pMobActor:getAge() - self.m_PathFindTimer >= BlockUtil:GenRandomInt(20, 40) then
    self.m_PathFindTimer = self.m_PathFindTimer - 1
    self.m_pMobActor:getNavigator():tryMoveTo(pTarget, self.m_Speed)
    self.m_PathFindTimer = self.m_pMobActor:getAge()
  end
end

function AILuaTempt:setMutexBits(iMutexnum)
  self.iMutex = iMutexnum
end

function AILuaTempt:getMutexBits()
  return self.iMutex
end

function AILuaTempt:canInterruptInteract()
  return false
end

function AILuaTempt:canInterruptedByInteract()
  return true
end

function AILuaTempt:getMotionType()
  return BE_ATTRACTED
end
