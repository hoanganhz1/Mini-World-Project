AILuaTargetOnSea = {}
AILuaTargetOnSea.iMutex = 4
AILuaTargetOnSea.m_pMobActor = nil
AILuaTargetOnSea.m_TickNum = 4
AILuaTargetOnSea.m_TickCount = 0
AILuaTargetOnSea.m_bPriority = 0
AILuaTargetOnSea.m_isRunning = false
AILuaTargetOnSea.m_Target = 0
AILuaTargetOnSea.m_TickUnderWater = 0
AILuaTargetOnSea.m_TickCount = 0
AILuaTargetOnSea.m_DelayTick = 0

function AILuaTargetOnSea:new(pActor, bPriority, tickNum, UnderWaterTick)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Target = 0
  newclass.m_TickUnderWater = UnderWaterTick
  newclass.m_TickCount = 0
  newclass.m_DelayTick = 0
  return newclass
end

function AILuaTargetOnSea:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if CurWorld and CurWorld:isGodMode() then
    return false
  end
  local target = self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.m_pMobActor:getLocoMotion():getPosition(), self.m_pMobActor:getViewDist())
  if target and (not target:getLocoMotion():isInsideNoOxygenBlock() or not target:isInWater()) then
    self.m_Target = target:getObjId()
    return true
  end
  return false
end

function AILuaTargetOnSea:continueRun()
  if self.m_Target == 0 then
    return false
  end
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target == nil then
    return false
  end
  if CurWorld and CurWorld:isGodMode() then
    return false
  end
  return true
end

function AILuaTargetOnSea:isInterruptible()
  return true
end

function AILuaTargetOnSea:start()
  local Player = self.m_pMobActor:getActorMgr():findPlayerByUin(self.m_Target)
  if Player then
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", Player)
  end
end

function AILuaTargetOnSea:reset()
  ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
end

function AILuaTargetOnSea:update()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return
  end
  self.m_DelayTick = 5
  local Player = self.m_pMobActor:getActorMgr():findPlayerByUin(self.m_Target)
  if Player then
    if Player:getLocoMotion():isInsideNoOxygenBlock() and Player:isInWater() then
      if self.m_pMobActor:getAge() - self.m_TickCount > self.m_TickUnderWater then
        self.m_Target = 0
      end
    else
      self.m_TickCount = self.m_pMobActor:getAge()
    end
  end
end

function AILuaTargetOnSea:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaTargetOnSea:getMutexBits()
  return self.iMutex
end

function AILuaTargetOnSea:canInterruptInteract()
  return false
end

function AILuaTargetOnSea:canInterruptedByInteract()
  return true
end

function AILuaTargetOnSea:getMotionType()
  return IDLE
end
