AILuaLittleHippocampusFollow = {}
AILuaLittleHippocampusFollow.iMutex = 3
AILuaLittleHippocampusFollow.m_pMobActor = nil
AILuaLittleHippocampusFollow.m_TickNum = 4
AILuaLittleHippocampusFollow.m_TickCount = 0
AILuaLittleHippocampusFollow.m_bPriority = 0
AILuaLittleHippocampusFollow.m_isRunning = false
AILuaLittleHippocampusFollow.m_Speed = 1
AILuaLittleHippocampusFollow.m_BackDist = 0
AILuaLittleHippocampusFollow.m_Attacking = false
AILuaLittleHippocampusFollow.m_action = 16
AILuaLittleHippocampusFollow.m_followObj = nil
AILuaLittleHippocampusFollow.m_lastPos = WCoord()
AILuaLittleHippocampusFollow.m_lastTick = 0
AILuaLittleHippocampusFollow.m_curMode = 1

function AILuaLittleHippocampusFollow:new(pActor, bPriority, tickNum, followId, percent)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.AtkTick = 0
  newclass.m_Attacking = false
  newclass.m_followId = followId
  newclass.m_percent = percent
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaLittleHippocampusFollow:setAction(action, isOpen)
  if isOpen then
    if not self.livingLocomotion:isBehaviorOn(action) then
      self.livingLocomotion:setBehaviorOn(action)
    end
  else
    self.livingLocomotion:setBehaviorOff(action)
  end
end

function AILuaLittleHippocampusFollow:attack(idx)
  self.m_pMobActor:doProjectileAttack(target, self.m_ProjectileId, self.m_Power, self.m_BuffId, self.m_Count)
end

function AILuaLittleHippocampusFollow:stopMove()
  self.livingLocomotion:resetVelocity()
  self:setAction(self.m_action, false)
end

function AILuaLittleHippocampusFollow:willRun()
  if math.random(1, 100) >= self.m_percent or tolua.cast(self.m_pMobActor, "ActorHippocampus"):checkIsBind() then
    return false
  end
  return self:checkRunMode()
end

function AILuaLittleHippocampusFollow:checkRunMode()
  local findRange = 10
  local objId = 0
  if 0 < self.m_pMobActor:getMasterObjId() then
    objId = self.m_pMobActor:getMasterObjId()
  end
  if objId <= 0 then
    self.m_curMode = 1
    return true
  elseif 0 < objId and not self.m_pMobActor:getBeHurtTarget() then
    self.m_curMode = 2
    if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, objId) then
      self.m_followObj = AIFunctionMgr:getActorByObjId(self.m_pMobActor, objId)
      if self.m_followObj then
        return true
      end
    end
  end
  return false
end

function AILuaLittleHippocampusFollow:start()
end

function AILuaLittleHippocampusFollow:continueRun()
  if self.success then
    return false
  end
  self:checkRunMode()
  local master = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_pMobActor:getMasterObjId())
  if self.m_curMode == 2 and not self.m_pMobActor:getBeHurtTarget() and master and not master:isDead() and not master:needClear() and master:isInWater() then
    return true
  end
  if self.m_curMode == 1 and not master then
    return true
  end
  return false
end

function AILuaLittleHippocampusFollow:isInterruptible()
  return true
end

function AILuaLittleHippocampusFollow:reset()
  self.success = false
  self.m_followObj = nil
end

function AILuaLittleHippocampusFollow:moveTo(target)
  local needMove = true
  if self.m_lastPos.x ~= 0 and self.m_lastPos.y ~= 0 and self.m_lastPos.z ~= 0 and self.m_pMobActor:getAttrib():getMoveSpeed() * self.m_Speed ~= 0 then
    needMove = self.m_lastPos:distanceTo(target) > 200
  end
  if needMove then
    self.m_lastPos:setElement(target.x, target.y, target.z)
    self.livingLocomotion:tryMovoTo(self.m_lastPos.x, self.m_lastPos.y, self.m_lastPos.z)
  end
end

function AILuaLittleHippocampusFollow:update()
  if not self.m_followObj then
    return
  end
  local goal = WCoord()
  if self.m_curMode == 2 then
    local pos = self.m_followObj:getPosition()
    local offset = math.random(-500, 500)
    local mode = math.random(1, 3)
    if mode == 1 then
      goal:setElement(pos.x + offset, pos.y, pos.z)
    elseif mode == 2 then
      goal:setElement(pos.x, pos.y, pos.z + offset)
    else
      goal:setElement(pos.x + offset, pos.y, pos.z + offset)
    end
    self:moveTo(goal)
  else
    local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, 16, 5, nil)
    if ret then
      goal:setElement(x, y, z)
      self:moveTo(goal)
    end
  end
  self.success = true
end

function AILuaLittleHippocampusFollow:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaLittleHippocampusFollow:getMutexBits()
  return self.iMutex
end

function AILuaLittleHippocampusFollow:canInterruptInteract()
  return false
end

function AILuaLittleHippocampusFollow:canInterruptedByInteract()
  return true
end

function AILuaLittleHippocampusFollow:getMotionType()
  return FOLLOW_OWNER
end
