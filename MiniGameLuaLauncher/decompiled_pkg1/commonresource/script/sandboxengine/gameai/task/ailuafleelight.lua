AILuaFleeLight = {}
AILuaFleeLight.iMutex = 1
AILuaFleeLight.m_pMobActor = nil
AILuaFleeLight.m_TickNum = 1
AILuaFleeLight.m_TickCount = 0
AILuaFleeLight.m_bPriority = 0
AILuaFleeLight.m_isRunning = false
AILuaFleeLight.m_TargetPos = nil

function AILuaFleeLight:new(pActor, bPriority, tickNum)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_isRunning = false
  newclass.m_TargetPos = nil
  return newclass
end

function AILuaFleeLight:willRun()
  if not self.m_pMobActor then
    return false
  end
  if self.m_pMobActor:getIsHideStatus() then
    self.m_pMobActor:getNavigator():clearPathEntity()
    return false
  end
  local hour = WorldMgr:getHours()
  if 6 <= hour and hour < 20 then
    return false
  end
  if self.m_pMobActor:getBeHurtTarget() then
    return false
  end
  if ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "hasTarget") then
    return false
  end
  local pos = self.m_pMobActor:getLocoMotion():getPosition()
  local x, y, z = CoordDivBlock(pos.x, pos.y, pos.z)
  local light = self.m_pMobActor:getWorld():getBlockLightValue(x, y, z)
  if light <= 5 then
    return false
  end
  for i = 1, 10 do
    local temx = x + BlockUtil:GenRandomInt(-10, 10)
    local temz = z + BlockUtil:GenRandomInt(-10, 10)
    local temy = y + BlockUtil:GenRandomInt(-3, 3)
    local temlight = self.m_pMobActor:getWorld():getBlockLightValue(temx, temy, temz)
    if temlight <= 5 then
      if self.m_TargetPos == nil then
        self.m_TargetPos = WCoord()
      end
      self.m_TargetPos.x = temx
      self.m_TargetPos.y = temy
      self.m_TargetPos.z = temz
      local TargetPos = BlockBottomCenter(self.m_TargetPos)
      self.m_pMobActor:getNavigator():tryMoveTo(TargetPos.x, TargetPos.y, TargetPos.z, 1)
      return true
    end
  end
  return false
end

function AILuaFleeLight:continueRun()
  local ret = not self.m_pMobActor:getNavigator():noPath()
  return ret
end

function AILuaFleeLight:isInterruptible()
  return true
end

function AILuaFleeLight:start()
end

function AILuaFleeLight:reset()
end

function AILuaFleeLight:update()
end

function AILuaFleeLight:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaFleeLight:getMutexBits()
  return self.iMutex
end

function AILuaFleeLight:canInterruptInteract()
  return false
end

function AILuaFleeLight:canInterruptedByInteract()
  return true
end

function AILuaFleeLight:getMotionType()
  return IDLE
end
