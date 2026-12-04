AILuaSnowHareSeeMobPanic = {}
AILuaSnowHareSeeMobPanic.iMutex = 3
AILuaSnowHareSeeMobPanic.m_pMobActor = nil
AILuaSnowHareSeeMobPanic.m_TickNum = 4
AILuaSnowHareSeeMobPanic.m_TickCount = 0
AILuaSnowHareSeeMobPanic.m_bPriority = 0
AILuaSnowHareSeeMobPanic.m_isRunning = false
AILuaSnowHareSeeMobPanic.m_DelayTick = 0
AILuaSnowHareSeeMobPanic.m_Range = 0
AILuaSnowHareSeeMobPanic.m_PanicTime = 0
AILuaSnowHareSeeMobPanic.m_PanicTick = 0
AILuaSnowHareSeeMobPanic.m_speed = 0
AILuaSnowHareSeeMobPanic.m_needLookAround = 0
AILuaSnowHareSeeMobPanic.m_ToHideShrubs = false
AILuaSnowHareSeeMobPanic.m_ShrubsFindTick = 0
AILuaSnowHareSeeMobPanic.m_mobid = 0

function AILuaSnowHareSeeMobPanic:new(pActor, bPriority, tickNum, range, time, speed, mobid)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = tolua.cast(pActor, "ActorSnowHare")
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_isRunning = false
  newclass.m_DelayTick = 0
  newclass.m_Range = range
  newclass.m_PanicTime = time
  newclass.m_PanicTick = 0
  newclass.m_ValidPos = WCoord()
  newclass.m_speed = speed
  newclass.m_needLookAround = 0
  newclass.m_ToHideShrubs = false
  newclass.m_ShrubsFindTick = 0
  newclass.m_mobid = mobid
  return newclass
end

local function FindPanicPos(actor, target, Dist)
  local dirWCood = WCoord()
  local pTargetPos = target:getLocoMotion():getPosition()
  local mobPosition = actor:getLocoMotion():getPosition()
  dirWCood:setElement(mobPosition.x - pTargetPos.x, mobPosition.y - pTargetPos.y, mobPosition.z - pTargetPos.z)
  local blockdist = Dist / 100
  local ret, x, y, z = actor:getLocoMotion():findRandTargetBlock(0, 0, 0, blockdist, 0, dirWCood)
  if ret then
    return true, x, y, z
  end
  return false
end

function AILuaSnowHareSeeMobPanic:willRun()
  if self.m_pMobActor == nil then
    return false
  end
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 2
  local objId = AIFunctionMgr:findNearestActor(self.m_pMobActor, self.m_mobid, self.m_Range)
  local actor
  if 0 < objId then
    actor = AIFunctionMgr:getActorByObjId(self.m_pMobActor, objId)
  end
  if actor then
    self.m_pMobActor:setBeHurtTarget(actor)
    self.m_needLookAround = 1
    return true
  end
  return false
end

function AILuaSnowHareSeeMobPanic:continueRun()
  if self.m_PanicTick + self.m_PanicTime < self.m_pMobActor:getAge() then
    return false
  end
  return true
end

function AILuaSnowHareSeeMobPanic:isInterruptible()
  return true
end

function AILuaSnowHareSeeMobPanic:start()
  self.m_DelayTick = 0
  self.m_PanicTick = self.m_pMobActor:getAge()
  self.m_pMobActor:setPanic(true)
  self.m_ValidPos:setElement(0, 0, 0)
  self.m_ShrubsFindTick = 0
  self.m_ToHideShrubs = false
end

function AILuaSnowHareSeeMobPanic:reset()
  self.m_DelayTick = 0
  self.m_pMobActor:setPanic(false)
end

function AILuaSnowHareSeeMobPanic:update()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 0
  if 0 < self.m_needLookAround then
    local target = self.m_pMobActor:getBeHurtTarget()
    if target and self.m_needLookAround == 1 then
      self.m_pMobActor:getNavigator():clearPathEntity()
      self.m_pMobActor:faceActor(target, 360, 30)
      self.m_needLookAround = 2
      self.m_DelayTick = 1
      return
    end
    self.m_pMobActor:playAnim(SEQ_SNOWHARE_LOOKAROUND)
    self.m_needLookAround = 0
    self.m_DelayTick = 2
    return
  end
  if self.m_ToHideShrubs then
    local Actorpos = self.m_pMobActor:getLocoMotion():getPosition()
    if (self.m_ValidPos.x - Actorpos.x) * (self.m_ValidPos.x - Actorpos.x) + (self.m_ValidPos.z - Actorpos.z) * (self.m_ValidPos.z - Actorpos.z) <= 40000 and not self.m_pMobActor:HideInThick(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z) then
      self.m_ToHideShrubs = false
    end
    return
  end
  if self.m_ShrubsFindTick == 0 or self.m_ShrubsFindTick + 20 < self.m_pMobActor:getAge() then
    self.m_ShrubsFindTick = self.m_pMobActor:getAge()
    local ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, 763, self.m_Range)
    if ret and not self.m_pMobActor:IsThickHasHare(x, y, z) then
      self.m_ValidPos:setElement(x * 100 + 50, y * 100, z * 100 + 50)
      self.m_pMobActor:getNavigator():tryMoveTo(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z, self.m_speed)
      self.m_ToHideShrubs = true
      return
    end
  end
  if self.m_ValidPos:isZero() then
    local target = self.m_pMobActor:getBeHurtTarget()
    if target and target:isDead() == false and target:needClear() == false and self.m_pMobActor:getAge() - self.m_pMobActor:getBeHurtTimer() < self.m_PanicTime * 20 then
      local isFind, x, y, z = FindPanicPos(self.m_pMobActor, target, self.m_Range * 100)
      if isFind then
        self.m_ValidPos:setElement(x, y, z)
        self.m_pMobActor:getNavigator():tryMoveTo(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z, self.m_speed)
        return
      end
    else
      local objId = AIFunctionMgr:findNearestActor(self.m_pMobActor, self.m_mobid, self.m_Range)
      local actor
      if 0 < objId then
        actor = AIFunctionMgr:getActorByObjId(self.m_pMobActor, objId)
      end
      if actor then
        self.m_pMobActor:setBeHurtTarget(actor)
        local isFind, x, y, z = FindPanicPos(self.m_pMobActor, actor, self.m_Range * 100)
        if isFind then
          self.m_ValidPos:setElement(x, y, z)
          self.m_pMobActor:getNavigator():tryMoveTo(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z, self.m_speed)
          return
        end
      else
        self.m_pMobActor:setBeHurtTarget(nil)
      end
    end
  else
    local target = self.m_pMobActor:getBeHurtTarget()
    if target then
      local pTargetPos = target:getLocoMotion():getPosition()
      local mobPosition = self.m_pMobActor:getLocoMotion():getPosition()
      local x1 = pTargetPos.x - mobPosition.x
      local y1 = pTargetPos.y - mobPosition.y
      local x2 = self.m_ValidPos.x - mobPosition.x
      local y2 = self.m_ValidPos.y - mobPosition.y
      if 0 <= x1 * x2 + y1 * y2 then
        self.m_ValidPos:setElement(0, 0, 0)
      end
    end
  end
  if self.m_pMobActor:getNavigator():noPath() then
    self.m_ValidPos:setElement(0, 0, 0)
    self.m_ToHideShrubs = false
  end
end

function AILuaSnowHareSeeMobPanic:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSnowHareSeeMobPanic:getMutexBits()
  return self.iMutex
end

function AILuaSnowHareSeeMobPanic:canInterruptInteract()
  return false
end

function AILuaSnowHareSeeMobPanic:canInterruptedByInteract()
  return true
end

function AILuaSnowHareSeeMobPanic:getMotionType()
  return IDLE
end
