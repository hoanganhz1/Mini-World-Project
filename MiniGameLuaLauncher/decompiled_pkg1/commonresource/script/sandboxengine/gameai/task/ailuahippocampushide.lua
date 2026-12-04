AILuaHippocampusHide = {}
AILuaHippocampusHide.iMutex = 8
AILuaHippocampusHide.m_pMobActor = nil
AILuaHippocampusHide.m_TickNum = 4
AILuaHippocampusHide.m_TickCount = 0
AILuaHippocampusHide.m_bPriority = 0
AILuaHippocampusHide.m_isRunning = false
AILuaHippocampusHide.m_Speed = 1
AILuaHippocampusHide.m_BackDist = 0
AILuaHippocampusHide.m_Attacking = false
AILuaHippocampusHide.m_action = 16
AILuaHippocampusHide.m_followObj = nil
AILuaHippocampusHide.m_lastPos = WCoord()
AILuaHippocampusHide.m_lastTick = 0
AILuaHippocampusHide.m_lastMode = 1

function AILuaHippocampusHide:new(pActor, bPriority, tickNum, percent, checkIdList, checkRange)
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
  newclass.m_checkIdList = checkIdList
  newclass.m_percent = percent
  newclass.m_checkRange = checkRange
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaHippocampusHide:setAction(action, isOpen)
  if isOpen then
    if not self.livingLocomotion:isBehaviorOn(action) then
      self.livingLocomotion:setBehaviorOn(action)
    end
  else
    self.livingLocomotion:setBehaviorOff(action)
  end
end

function AILuaHippocampusHide:stopMove()
  self.livingLocomotion:resetVelocity()
  self:setAction(self.m_action, false)
end

function AILuaHippocampusHide:willRun()
  if math.random(1, 100) >= self.m_percent or tolua.cast(self.m_pMobActor, "ActorHippocampus"):checkIsBind() or self.m_lastTick ~= 0 and self.m_lastTick + 6000 > self.m_pMobActor:getAge() or tolua.cast(self.m_pMobActor, "ActorHippocampus"):getCurModel() == 3 then
    return false
  end
  local find = false
  for index, value in ipairs(self.m_checkIdList) do
    local objId = AIFunctionMgr:findNearestActor(self.m_pMobActor, value, self.m_checkRange, OBJ_TYPE_AQUATICMONSTER)
    if not find and 0 < objId then
      find = true
    end
  end
  if not find then
    local objId = AIFunctionMgr:findNearestActor(self.m_pMobActor, 0, self.m_checkRange, OBJ_TYPE_BOSS)
    if 0 < objId then
      find = true
    end
  end
  return find
end

function AILuaHippocampusHide:start()
end

function AILuaHippocampusHide:continueRun()
  local mode = tolua.cast(self.m_pMobActor, "ActorHippocampus"):getCurModel()
  if self.m_lastTick ~= 0 and self.m_lastTick + 600 <= self.m_pMobActor:getAge() or self.m_pMobActor:getBeHurtTarget() then
    return false
  end
  return true
end

function AILuaHippocampusHide:isInterruptible()
  return true
end

function AILuaHippocampusHide:reset()
  self.m_pMobActor:showSkin("necklace04", true)
  tolua.cast(self.m_pMobActor, "ActorHippocampus"):setCurModel(self.m_lastMode)
  self.m_pMobActor:setIsHideStatus(false)
  self.m_lastMode = 1
end

function AILuaHippocampusHide:update()
  if tolua.cast(self.m_pMobActor, "ActorHippocampus"):getCurModel() ~= 3 then
    self.m_lastMode = tolua.cast(self.m_pMobActor, "ActorHippocampus"):getCurModel()
    tolua.cast(self.m_pMobActor, "ActorHippocampus"):setCurModel(3)
    self.m_pMobActor:showSkin("necklace04", false)
    self.m_pMobActor:setIsHideStatus(true)
    self.m_lastTick = self.m_pMobActor:getAge()
  end
end

function AILuaHippocampusHide:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaHippocampusHide:getMutexBits()
  return self.iMutex
end

function AILuaHippocampusHide:canInterruptInteract()
  return false
end

function AILuaHippocampusHide:canInterruptedByInteract()
  return true
end

function AILuaHippocampusHide:getMotionType()
  return ATK_MELEE
end
