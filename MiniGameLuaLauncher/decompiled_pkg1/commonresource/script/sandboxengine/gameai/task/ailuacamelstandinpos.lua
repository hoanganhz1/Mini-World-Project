AILuaCamelStandInPos = {}
AILuaCamelStandInPos.iMutex = 3
AILuaCamelStandInPos.m_pMobActor = nil
AILuaCamelStandInPos.m_TickNum = 4
AILuaCamelStandInPos.m_TickCount = 0
AILuaCamelStandInPos.m_bPriority = 0
AILuaCamelStandInPos.m_isRunning = false
AILuaCamelStandInPos.m_PathFindTimer = 0
AILuaCamelStandInPos.m_Speed = 0
AILuaCamelStandInPos.m_DelayTick = 0

function AILuaCamelStandInPos:new(pActor, bPriority, tickNum, speed)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = tolua.cast(pActor, "ActorPackHorse")
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_PathFindTimer = 0
  newclass.m_Speed = speed
  newclass.m_DelayTick = 2
  return newclass
end

function AILuaCamelStandInPos:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 2
  if self.m_pMobActor:getFollowType() == 0 then
    local gatherpos = self.m_pMobActor:getGatherPos()
    if not gatherpos:isZero() then
      local TargetPos = BlockBottomCenter(gatherpos)
      if TargetPos:squareDistanceTo(self.m_pMobActor:getLocoMotion():getPosition()) < 2500 then
        return false
      end
      return true
    end
  end
  return false
end

function AILuaCamelStandInPos:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  self.m_DelayTick = 2
  if self.m_pMobActor:getFollowType() == 0 then
    local gatherpos = self.m_pMobActor:getGatherPos()
    if not gatherpos:isZero() then
      local TargetPos = BlockBottomCenter(gatherpos)
      if TargetPos:squareDistanceTo(self.m_pMobActor:getLocoMotion():getPosition()) < 2500 then
        return false
      end
      return true
    end
  end
  return false
end

function AILuaCamelStandInPos:isInterruptible()
  return true
end

function AILuaCamelStandInPos:start()
  self.m_PathFindTimer = self.m_pMobActor:getAge()
end

function AILuaCamelStandInPos:reset()
  self.m_pMobActor:getNavigator():clearPathEntity()
end

function AILuaCamelStandInPos:update()
  if self.m_DelayTick > 0 then
    return
  end
  local gatherpos = self.m_pMobActor:getGatherPos()
  local TargetPos = BlockBottomCenter(gatherpos)
  local sqrDist = self.m_pMobActor:getSquareDistToPos(TargetPos.x, TargetPos.y, TargetPos.z)
  if sqrDist < 250 then
    self.m_pMobActor:getNavigator():clearPathEntity()
  elseif self.m_pMobActor:getAge() - self.m_PathFindTimer >= 20 then
    self.m_pMobActor:getNavigator():tryMoveTo(TargetPos.x, TargetPos.y, TargetPos.z, self.m_Speed)
    self.m_PathFindTimer = self.m_pMobActor:getAge()
  end
end

function AILuaCamelStandInPos:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaCamelStandInPos:getMutexBits()
  return self.iMutex
end

function AILuaCamelStandInPos:canInterruptInteract()
  return false
end

function AILuaCamelStandInPos:canInterruptedByInteract()
  return true
end

function AILuaCamelStandInPos:getMotionType()
  return FOLLOW_OWNER
end
