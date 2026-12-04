AILuaSnowManFollow = {}
AILuaSnowManFollow.iMutex = 1
AILuaSnowManFollow.m_pMobActor = nil
AILuaSnowManFollow.m_TickNum = 4
AILuaSnowManFollow.m_TickCount = 0
AILuaSnowManFollow.m_bPriority = 0
AILuaSnowManFollow.m_isRunning = false
AILuaSnowManFollow.m_PathFindTimer = 0
AILuaSnowManFollow.m_Speed = 0
AILuaSnowManFollow.m_DelayTick = 0

function AILuaSnowManFollow:new(pActor, bPriority, tickNum, speed)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_PathFindTimer = 0
  newclass.m_Speed = speed
  newclass.m_DelayTick = 2
  return newclass
end

function AILuaSnowManFollow:willRun()
  if self.m_pMobActor == nil then
    return false
  end
  local snowman = tolua.cast(self.m_pMobActor, "ActorSnowMan")
  if snowman and snowman:getSnowManActiveState() then
    return true
  end
  return false
end

function AILuaSnowManFollow:continueRun()
  if self.m_pMobActor:getNavigator():noPath() then
    return false
  end
  return true
end

function AILuaSnowManFollow:isInterruptible()
  return true
end

function AILuaSnowManFollow:start()
  self.m_DelayTick = 0
end

function AILuaSnowManFollow:reset()
end

function AILuaSnowManFollow:update()
  local snowman = tolua.cast(self.m_pMobActor, "ActorSnowMan")
  if snowman then
    local pTarget = snowman:getActiveByPlayer()
    if pTarget then
      local sqrDist = self.m_pMobActor:getSquareDistToActor(pTarget)
      if sqrDist <= 250000 then
        self.m_pMobActor:getNavigator():clearPathEntity()
      elseif self.m_DelayTick <= 0 then
        self.m_DelayTick = 2
        if snowman:getSnowManActiveState() then
          local ret = AIFunctionMgr:findNearActorByAttackType(self.m_pMobActor, 2, 16)
          snowman:setPanicStatu(ret)
        end
        self.m_pMobActor:getNavigator():tryMoveTo(pTarget, self.m_Speed)
      end
    end
  end
  self.m_DelayTick = self.m_DelayTick - 1
end

function AILuaSnowManFollow:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSnowManFollow:getMutexBits()
  return self.iMutex
end

function AILuaSnowManFollow:canInterruptInteract()
  return false
end

function AILuaSnowManFollow:canInterruptedByInteract()
  return true
end

function AILuaSnowManFollow:getMotionType()
  return FOLLOW_OWNER
end
