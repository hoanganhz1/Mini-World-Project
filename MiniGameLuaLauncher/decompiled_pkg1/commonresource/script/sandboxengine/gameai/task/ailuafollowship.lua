AILuaFollowShip = {}
AILuaFollowShip.iMutex = 3
AILuaFollowShip.m_pMobActor = nil
AILuaFollowShip.m_TickNum = 4
AILuaFollowShip.m_TickCount = 0
AILuaFollowShip.m_bPriority = 0
AILuaFollowShip.m_isRunning = false
AILuaFollowShip.m_ShipID = 0
AILuaFollowShip.m_PathFindTimer = 0
AILuaFollowShip.m_Speed = 0
AILuaFollowShip.m_DelayTick = 0
AILuaFollowShip.m_FollowObj = 0
AILuaFollowShip.livingLocomotion = nil
AILuaStealFishBlock.m_Probability = 0
AILuaFollowShip.m_StopTimer = 0

function AILuaFollowShip:new(pActor, bPriority, tickNum, shipId, speed, probability)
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
  newclass.m_ShipID = shipId
  newclass.m_Probability = probability
  newclass.m_DelayTick = 0
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  newclass.m_StopTimer = 0
  return newclass
end

function AILuaFollowShip:willRun()
  if self.m_pMobActor == nil then
    return false
  end
  if self.m_pMobActor:getAge() - self.m_DelayTick < 1200 then
    return false
  end
  self.m_DelayTick = self.m_pMobActor:getAge()
  if BlockUtil:GenRandomInt(99) > self.m_Probability then
    return false
  end
  local findRange = self.m_pMobActor:getViewDist()
  local objId = AIFunctionMgr:findNearestActor(self.m_pMobActor, 0, findRange / BLOCK_SIZE, 21)
  if 0 < objId then
    self.m_FollowObj = objId
    local boatObj = AIFunctionMgr:getActorByObjId(self.m_pMobActor, objId)
    if boatObj then
      local x, y, z = boatObj:getLocoMotion():getMotion(0, 0, 0)
      if 0 < x or 0 < z then
        return true
      end
    end
  else
    local shipobjId = AIFunctionMgr:findNearestActor(self.m_pMobActor, 0, findRange / BLOCK_SIZE, 49)
    if 0 < shipobjId then
      self.m_FollowObj = shipobjId
      local boatObj = AIFunctionMgr:getActorByObjId(self.m_pMobActor, shipobjId)
      if boatObj then
        local x, y, z = boatObj:getLocoMotion():getMotion(0, 0, 0)
        if 0 < x or 0 < z then
          return true
        end
      end
    end
  end
  return false
end

function AILuaFollowShip:continueRun()
  local boatObj = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_FollowObj)
  if self.m_StopTimer >= 40 and boatObj then
    local x, y, z = boatObj:getLocoMotion():getMotion(0, 0, 0)
    if x <= 0 and z <= 0 then
      return false
    end
  end
  if boatObj == nil then
    return false
  end
  if boatObj:isDead() or boatObj:needClear() then
    return false
  end
  return true
end

function AILuaFollowShip:isInterruptible()
  return true
end

function AILuaFollowShip:start()
  self.m_PathFindTimer = self.m_pMobActor:getAge()
end

function AILuaFollowShip:reset()
  self.m_FollowObj = 0
  self.m_pMobActor:getNavigator():clearPathEntity()
  self.m_PathFindTimer = 0
  self.m_StopTimer = 0
  self.m_DelayTick = self.m_pMobActor:getAge()
end

function AILuaFollowShip:update()
  local boatObj = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_FollowObj)
  if boatObj == nil then
    return false
  end
  if boatObj:isDead() or boatObj:needClear() then
    return false
  end
  self.m_pMobActor:setLookAt(boatObj, 30, self.m_pMobActor:getVerticalFaceSpeed())
  local sqrDist = self.m_pMobActor:getSquareDistToActor(boatObj)
  if sqrDist < 490000 then
    self.m_pMobActor:getNavigator():clearPathEntity()
    self.m_StopTimer = self.m_StopTimer + 1
    if self.m_StopTimer % 5 == 0 then
      local TargetPos = boatObj:getLocoMotion():getPosition()
      self.livingLocomotion.m_HasTarget = true
      self.livingLocomotion.m_MoveTarget.x = TargetPos.x + BlockUtil:GenRandomInt(-7, 7) * 100
      self.livingLocomotion.m_MoveTarget.y = TargetPos.y + BlockUtil:GenRandomInt(2, 10) * 100
      self.livingLocomotion.m_MoveTarget.z = TargetPos.z + BlockUtil:GenRandomInt(-7, 7) * 100
      self.livingLocomotion:setBehaviorOn(2048)
    end
  elseif self.m_pMobActor:getAge() - self.m_PathFindTimer >= 20 then
    local TargetPos = boatObj:getLocoMotion():getPosition()
    self.livingLocomotion.m_HasTarget = true
    self.livingLocomotion.m_MoveTarget.x = TargetPos.x
    self.livingLocomotion.m_MoveTarget.y = TargetPos.y + BlockUtil:GenRandomInt(2, 8) * 100
    self.livingLocomotion.m_MoveTarget.z = TargetPos.z
    self.livingLocomotion:setBehaviorOn(2048)
    self.m_PathFindTimer = self.m_pMobActor:getAge()
  end
end

function AILuaFollowShip:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaFollowShip:getMutexBits()
  return self.iMutex
end

function AILuaFollowShip:canInterruptInteract()
  return false
end

function AILuaFollowShip:canInterruptedByInteract()
  return true
end

function AILuaFollowShip:getMotionType()
  return FOLLOW_OWNER
end
