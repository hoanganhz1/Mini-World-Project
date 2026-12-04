AILuaFollowActor = {}
AILuaFollowActor.iMutex = 3
AILuaFollowActor.m_pMobActor = nil
AILuaFollowActor.m_TickNum = 4
AILuaFollowActor.m_TickCount = 0
AILuaFollowActor.m_bPriority = 0
AILuaFollowActor.m_isRunning = false
AILuaFollowActor.m_OwnerDefID = 0
AILuaFollowActor.m_PathFindTimer = 0
AILuaFollowActor.m_OwnerID = 0
AILuaFollowActor.m_Speed = 0
AILuaFollowActor.m_DelayTick = 0

function AILuaFollowActor:new(pActor, bPriority, tickNum, speed)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_OwnerID = 0
  newclass.m_PathFindTimer = 0
  newclass.m_Speed = speed
  newclass.m_DelayTick = 2
  return newclass
end

function AILuaFollowActor:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 2
  local OwnerID = self.m_pMobActor:getMasterObjId()
  if OwnerID ~= 0 then
    local OwnerMob = self.m_pMobActor:getActorMgr():findMobByWID(OwnerID)
    if nil == OwnerMob or OwnerMob:isDead() or OwnerMob:needClear() then
      return false
    end
    self.m_OwnerID = OwnerID
    local ownerBusiness = tolua.cast(OwnerMob, "ActorDesertBusInessMan")
    if ownerBusiness then
      if ownerBusiness:isToEnd() then
        return false
      else
        return true
      end
    end
    return true
  end
  return false
end

function AILuaFollowActor:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  self.m_DelayTick = 2
  local OwnerID = self.m_pMobActor:getMasterObjId()
  if OwnerID == 0 then
    return false
  end
  local OwnerMob = self.m_pMobActor:getActorMgr():findMobByWID(OwnerID)
  if nil == OwnerMob or OwnerMob:isDead() or OwnerMob:needClear() then
    return false
  end
  local ownerBusiness = tolua.cast(OwnerMob, "ActorDesertBusInessMan")
  if ownerBusiness then
    if ownerBusiness:isToEnd() then
      return false
    else
      return true
    end
  end
  return true
end

function AILuaFollowActor:isInterruptible()
  return true
end

function AILuaFollowActor:start()
  self.m_PathFindTimer = self.m_pMobActor:getAge()
end

function AILuaFollowActor:reset()
  self.m_pMobActor:getNavigator():clearPathEntity()
end

function AILuaFollowActor:update()
  if self.m_DelayTick > 0 then
    return
  end
  local OwnerMob = self.m_pMobActor:getActorMgr():findMobByWID(self.m_OwnerID)
  if OwnerMob == nil then
    return
  end
  self.m_pMobActor:setLookAt(OwnerMob, 30, self.m_pMobActor:getVerticalFaceSpeed())
  local sqrDist = self.m_pMobActor:getSquareDistToActor(OwnerMob)
  if sqrDist < 62500 then
    self.m_pMobActor:getNavigator():clearPathEntity()
  elseif 9000000 < sqrDist then
    local locomotion = self.m_pMobActor:getLocoMotion()
    locomotion:gotoPosition(OwnerMob:getLocoMotion():getPosition(), locomotion.m_RotateYaw, locomotion.m_RotationPitch)
  elseif self.m_pMobActor:getAge() - self.m_PathFindTimer >= 20 then
    self.m_pMobActor:getNavigator():tryMoveTo(OwnerMob, self.m_Speed)
    self.m_PathFindTimer = self.m_pMobActor:getAge()
  end
end

function AILuaFollowActor:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaFollowActor:getMutexBits()
  return self.iMutex
end

function AILuaFollowActor:canInterruptInteract()
  return false
end

function AILuaFollowActor:canInterruptedByInteract()
  return true
end

function AILuaFollowActor:getMotionType()
  return FOLLOW_OWNER
end
